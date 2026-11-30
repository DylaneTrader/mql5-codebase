//+------------------------------------------------------------------+
//|                                                OrderWatchdog.mq5 |
//|   Read-only watchdog: reports strange positions/orders on the    |
//|   account. It never closes, modifies or opens anything live.     |
//|                                        Manit Chin (manuay.17)    |
//+------------------------------------------------------------------+
#property copyright   "Manit Chin"
#property link        "https://www.mql5.com/en/users/manuay.17"
#property version     "1.00"
#property description "Watches the whole account and alerts you: unknown magic numbers, duplicate positions, positions without SL, stop outs, bad SL slippage, and trades that happened while it was offline."
#property description "On a live or demo chart it never sends any trade request. Strategy Tester only: InpTesterDemo opens example trades so you can see the alerts."
#property description "Works on your own PC or on an MQL5 VPS. Alerts: MT5 mobile push, Telegram (optional), CSV log."

#include <Trade\Trade.mqh>

/*
   WHAT MUST ALWAYS BE TRUE
   1. Outside the Strategy Tester the watchdog sends NO trade request at all.
      The only trade calls are in DemoOpen()/TesterDemo(); both return at once
      unless MQLInfoInteger(MQL_TESTER) is true (and InpTesterDemo is true).
   2. Truth comes from the account (positions, orders, deal history).
      Alerted issues and the "last seen" time survive a restart (state file +
      terminal global variable), so a restart neither re-alerts old issues nor
      forgets what happened while the watchdog was off.
   3. One alert per issue until the issue goes away. Alerts are merged into one
      message per scan: one push, one Telegram message. No alert storms, and
      the MT5 push limit (10 per minute) is never reached.
   4. Network calls (Telegram) are only made from OnTimer, never from OnTick or
      OnTradeTransaction.
   5. Invalid inputs -> the EA refuses to start. No silent defaults.
*/

//--- inputs
input group "What is yours"
input string InpMagics         = "";      // InpMagics: your EAs' magic numbers, e.g. "12345, 500000-500063" (empty = report every EA trade)
input bool   InpManualIsOK     = true;    // InpManualIsOK: true = manual trades (magic 0) are normal
input string InpSymbols        = "";      // InpSymbols: watch only these symbols, exact names e.g. "XAUUSDm, BTCUSDm" (empty = all)
input group "Checks"
input int    InpMaxPerMagic    = 0;       // InpMaxPerMagic: max open positions per magic, symbol and direction (0 = do not check)
input bool   InpRequireSL      = false;   // InpRequireSL: alert when one of your positions has no SL
input int    InpNoSLGraceSec   = 60;      // InpNoSLGraceSec: seconds after opening before "no SL" is reported
input int    InpSlipAlertPts   = 0;       // InpSlipAlertPts: alert when an SL fills this many points worse (0 = off)
input bool   InpWatchPending   = true;    // InpWatchPending: also report pending orders with unknown magic
input int    InpScanSec        = 60;      // InpScanSec: scan every N seconds (10-3600)
input int    InpOfflineMaxDays = 7;       // InpOfflineMaxDays: on start, check history for at most N days of downtime (0 = off)
input int    InpRunWhere       = 0;       // InpRunWhere: 0 = anywhere, 1 = only on MQL5 VPS, 2 = only on this PC
input group "Alerts"
input bool   InpPush           = true;    // InpPush: push notification to the MT5 mobile app
input bool   InpTgOn           = false;   // InpTgOn: Telegram (add https://api.telegram.org to Allow WebRequest)
input string InpTgToken        = "";      // InpTgToken: Telegram bot token
input string InpTgChatId       = "";      // InpTgChatId: Telegram chat id
input bool   InpCsvLog         = true;    // InpCsvLog: write MQL5\Files\Watchdog_log.csv
input bool   InpShowPanel      = true;    // InpShowPanel: show status in the chart corner
input bool   InpRunSelfTest    = false;   // InpRunSelfTest: run the self-test at start (writes Watchdog_selftest.txt)
input group "Strategy Tester only"
input bool   InpTesterDemo     = true;    // InpTesterDemo: TESTER ONLY - opens example trades so you can see the alerts

#define WD_TIMER_SEC   5
#define WD_MAX_QUEUE   200

//--- inputs parsed
long     g_lo[], g_hi[];
int      g_nRanges = 0;
string   g_syms[];
int      g_nSyms   = 0;
//--- state
bool     g_active      = true;      // false = InpRunWhere says "not here"
bool     g_inited      = false;
bool     g_tester      = false;
string   g_pfx         = "";
string   g_stateFile   = "";
datetime g_lastScan    = 0;
int      g_timerCalls  = 0;
int      g_scanEvery   = 12;
bool     g_offlineDone = false;
ulong    g_startMs     = 0;
ulong    g_connMs      = 0;         // when the terminal became connected (0 = not connected)
datetime g_startSrv    = 0;         // server time when this run started
ulong    g_lastSendMs  = 0;
ulong    g_lastFlushGv = 0;
//--- alert keys: key, last value (e.g. alerted count), seen in this scan
string   g_keys[];
int      g_keyVal[];
bool     g_keySeen[];
int      g_nKeys       = 0;
bool     g_keysDirty   = false;
//--- deals whose history was not readable yet (retried from the timer)
ulong    g_retryDeal[];
int      g_retryLeft[];
int      g_nRetry      = 0;
//--- alert queue (sent from OnTimer, merged)
string   g_queue[];
int      g_nQueue      = 0;
//--- counters
int      g_cntUnknown = 0, g_cntDup = 0, g_cntNoSL = 0, g_cntStopOut = 0, g_cntSlip = 0, g_cntOffline = 0;
int      g_tgFail = 0, g_pushFail = 0, g_fileFail = 0, g_dropped = 0;
bool     g_pushWarned = false;
string   g_lastAlert = "";
//--- tester demo
CTrade   g_trade;
datetime g_demoDay  = 0;
int      g_demoStep = 0;

//+------------------------------------------------------------------+
//| Pure helpers (covered by the self-test)                          |
//+------------------------------------------------------------------+
bool WD_IsDigits(const string s)
  {
   int n=StringLen(s);
   if(n==0 || n>18) return false;
   for(int i=0;i<n;i++)
     {
      ushort c=StringGetCharacter(s,i);
      if(c<'0' || c>'9') return false;
     }
   return true;
  }

// "100, 200-210; 300 400" -> ranges. Spaces separate entries, except around '-'.
// bad = number of invalid entries.
int WD_ParseMagics(const string list,long &lo[],long &hi[],int &bad)
  {
   ArrayResize(lo,0); ArrayResize(hi,0);
   bad=0;
   string s=list;
   StringReplace(s,"\t"," "); StringReplace(s,"\r",","); StringReplace(s,"\n",","); StringReplace(s,";",",");
   while(StringReplace(s," -","-")>0) {}
   while(StringReplace(s,"- ","-")>0) {}
   StringReplace(s," ",",");
   string parts[];
   int n=StringSplit(s,',',parts);
   for(int i=0;i<n;i++)
     {
      string p=parts[i];
      if(StringLen(p)==0) continue;
      long a=0,b=0;
      int dash=StringFind(p,"-");
      if(dash<0)
        {
         if(!WD_IsDigits(p)) { bad++; continue; }
         a=StringToInteger(p); b=a;
        }
      else
        {
         string l=StringSubstr(p,0,dash), r=StringSubstr(p,dash+1);
         if(!WD_IsDigits(l) || !WD_IsDigits(r)) { bad++; continue; }
         a=StringToInteger(l); b=StringToInteger(r);
         if(b<a) { bad++; continue; }
        }
      int k=ArraySize(lo);
      ArrayResize(lo,k+1); ArrayResize(hi,k+1);
      lo[k]=a; hi[k]=b;
     }
   return ArraySize(lo);
  }

bool WD_InList(const long magic,const long &lo[],const long &hi[])
  {
   int n=ArraySize(lo);
   for(int i=0;i<n;i++)
      if(magic>=lo[i] && magic<=hi[i]) return true;
   return false;
  }

// true = this magic does not belong to the user's EAs.
// Magic 0 (manual) follows InpManualIsOK, unless 0 is listed in InpMagics.
bool WD_IsUnknown(const long magic,const bool manual_ok,const long &lo[],const long &hi[])
  {
   if(WD_InList(magic,lo,hi)) return false;
   if(magic==0) return !manual_ok;
   return true;
  }

// Points the fill was WORSE than the SL. dir=+1 buy position, -1 sell position.
double WD_SlipPoints(const int dir,const double sl,const double fill,const double point)
  {
   if(point<=0.0 || sl<=0.0 || fill<=0.0) return 0.0;
   if(dir>0) return (sl-fill)/point;
   return (fill-sl)/point;
  }

string WD_UrlEncode(const string str)
  {
   uchar b[];
   int n=StringToCharArray(str,b,0,WHOLE_ARRAY,CP_UTF8);
   if(n>0 && b[n-1]==0) n--;                      // drop only a real trailing null
   string out="";
   for(int i=0;i<n;i++)
     {
      uchar c=b[i];
      if((c>='A'&&c<='Z')||(c>='a'&&c<='z')||(c>='0'&&c<='9')||c=='-'||c=='_'||c=='.'||c=='~')
         out+=CharToString(c);
      else
         out+=StringFormat("%%%02X",c);
     }
   return out;
  }

bool WD_SymbolWatched(const string sym,const string &list[],const int n)
  {
   if(n==0) return true;
   for(int i=0;i<n;i++)
      if(StringCompare(list[i],sym,false)==0) return true;
   return false;
  }

// make a text safe for one CSV cell (no separators, no spreadsheet formulas)
string WD_CsvCell(const string s)
  {
   string d=s;
   StringReplace(d,",",";"); StringReplace(d,"\"","'"); StringReplace(d,"\r"," "); StringReplace(d,"\n"," | ");
   if(StringLen(d)>0)
     {
      ushort c=StringGetCharacter(d,0);
      if(c=='=' || c=='+' || c=='-' || c=='@') d="'"+d;
     }
   return d;
  }

string WD_Hash(const string s)
  {
   uint h=5381;
   int n=StringLen(s);
   for(int i=0;i<n;i++) h=((h<<5)+h)+(uint)StringGetCharacter(s,i);
   return IntegerToString((long)h);
  }

//+------------------------------------------------------------------+
//| Alert keys: one alert per issue, persisted across restarts       |
//+------------------------------------------------------------------+
int KeyFind(const string k)
  {
   for(int i=0;i<g_nKeys;i++) if(g_keys[i]==k) return i;
   return -1;
  }
int KeyAdd(const string k,const int v)
  {
   ArrayResize(g_keys,g_nKeys+1); ArrayResize(g_keyVal,g_nKeys+1); ArrayResize(g_keySeen,g_nKeys+1);
   g_keys[g_nKeys]=k; g_keyVal[g_nKeys]=v; g_keySeen[g_nKeys]=true; g_nKeys++;
   g_keysDirty=true;
   return g_nKeys-1;
  }
// true = new issue (alert now). Marks the key as seen in this scan.
bool KeyNew(const string k)
  {
   int i=KeyFind(k);
   if(i>=0) { g_keySeen[i]=true; return false; }
   KeyAdd(k,0);
   return true;
  }
void KeysBeginScan() { for(int i=0;i<g_nKeys;i++) g_keySeen[i]=false; }
// forget issues that went away, so a new occurrence alerts again
void KeysEndScan()
  {
   int w=0;
   for(int i=0;i<g_nKeys;i++)
     {
      if(!g_keySeen[i]) { g_keysDirty=true; continue; }
      g_keys[w]=g_keys[i]; g_keyVal[w]=g_keyVal[i]; g_keySeen[w]=true; w++;
     }
   g_nKeys=w;
   ArrayResize(g_keys,w); ArrayResize(g_keyVal,w); ArrayResize(g_keySeen,w);
  }
void KeysReset() { g_nKeys=0; ArrayResize(g_keys,0); ArrayResize(g_keyVal,0); ArrayResize(g_keySeen,0); g_keysDirty=false; }

// state file: one "key<TAB>value" per line. Written to a temp file, then moved over.
void StateSave()
  {
   if(g_tester || !g_keysDirty || g_stateFile=="") return;
   string tmp=g_stateFile+".tmp";
   int h=FileOpen(tmp,FILE_WRITE|FILE_TXT|FILE_ANSI);
   if(h==INVALID_HANDLE) { g_fileFail++; return; }
   for(int i=0;i<g_nKeys;i++) FileWriteString(h,g_keys[i]+"\t"+IntegerToString(g_keyVal[i])+"\r\n");
   FileClose(h);
   if(!FileMove(tmp,0,g_stateFile,FILE_REWRITE)) { g_fileFail++; return; }
   g_keysDirty=false;
  }
void StateLoad()
  {
   KeysReset();
   if(g_tester || g_stateFile=="") return;
   int h=FileOpen(g_stateFile,FILE_READ|FILE_TXT|FILE_ANSI);
   if(h==INVALID_HANDLE) return;
   while(!FileIsEnding(h))
     {
      string ln=FileReadString(h);
      string p[];
      if(StringSplit(ln,'\t',p)!=2) continue;
      if(StringLen(p[0])==0 || KeyFind(p[0])>=0) continue;
      KeyAdd(p[0],(int)StringToInteger(p[1]));
     }
   FileClose(h);
   g_keysDirty=false;
  }

//+------------------------------------------------------------------+
//| Logging and alerts                                               |
//+------------------------------------------------------------------+
void LogCsv(const string ev,const string detail)
  {
   if(!InpCsvLog) return;
   int h=FileOpen("Watchdog_log.csv",FILE_READ|FILE_WRITE|FILE_TXT|FILE_ANSI|FILE_SHARE_READ|FILE_SHARE_WRITE);
   if(h==INVALID_HANDLE) { g_fileFail++; return; }
   if(FileSize(h)==0) FileWriteString(h,"server_time,event,detail,balance,equity\r\n");
   FileSeek(h,0,SEEK_END);
   FileWriteString(h,StringFormat("%s,%s,%s,%.2f,%.2f\r\n",TimeToString(TimeTradeServer(),TIME_DATE|TIME_SECONDS),ev,WD_CsvCell(detail),
                   AccountInfoDouble(ACCOUNT_BALANCE),AccountInfoDouble(ACCOUNT_EQUITY)));
   FileFlush(h);
   FileClose(h);
  }

// Printed + logged now, pushed/sent (merged) from OnTimer.
void Raise(const string ev,const string msg)
  {
   Print("Watchdog: ",ev," | ",msg);
   LogCsv(ev,msg);
   g_lastAlert=TimeToString(TimeTradeServer(),TIME_DATE|TIME_MINUTES)+" "+ev;
   if(g_nQueue>=WD_MAX_QUEUE) { g_dropped++; return; }
   ArrayResize(g_queue,g_nQueue+1);
   g_queue[g_nQueue++]=ev+": "+msg;
  }

bool TgSend(const string text)
  {
   if(!InpTgOn || g_tester) return true;
   string url ="https://api.telegram.org/bot"+InpTgToken+"/sendMessage";
   string body="chat_id="+WD_UrlEncode(InpTgChatId)+"&text="+WD_UrlEncode(text);
   char post[],result[]; string rh;
   int m=StringToCharArray(body,post,0,WHOLE_ARRAY,CP_UTF8);
   if(m>0 && post[m-1]==0) m--;
   ArrayResize(post,m);
   ResetLastError();
   int code=WebRequest("POST",url,"Content-Type: application/x-www-form-urlencoded\r\n",5000,post,result,rh);
   if(code==200) return true;
   int err=GetLastError();
   g_tgFail++;
   if(g_tgFail<=5)
      Print("Watchdog: Telegram failed code=",code," error=",err,
            (err==4014 ? " - add https://api.telegram.org in Tools > Options > Expert Advisors > Allow WebRequest" : ""));
   return false;
  }

// One push + one Telegram message per scan, containing every queued alert.
void FlushQueue()
  {
   if(g_nQueue==0 && g_dropped==0) return;
   string head="Watchdog "+IntegerToString(AccountInfoInteger(ACCOUNT_LOGIN))+": ";
   int n=g_nQueue;
   //--- push: max 255 characters -> first alert + how many more
   if(InpPush && !g_tester && n>0)
     {
      string p=head+(n>1?IntegerToString(n)+" alerts. ":"")+g_queue[0];
      if(n>1) p=StringSubstr(p,0,200)+" (+"+IntegerToString(n-1)+" more, see log)";
      ResetLastError();
      if(!SendNotification(StringSubstr(p,0,255)))
        {
         g_pushFail++;
         if(!g_pushWarned)
           {
            g_pushWarned=true;
            int e=GetLastError();
            Print("Watchdog: push failed, error ",e,(e==4517?" - set your MetaQuotes ID in Tools > Options > Notifications":""));
           }
        }
     }
   //--- Telegram: one message, up to ~3500 characters
   if(InpTgOn && !g_tester)
     {
      string t=head;
      int used=0;
      for(int i=0;i<n;i++)
        {
         string line="\n- "+g_queue[i];
         if(StringLen(t)+StringLen(line)>3500) break;
         t+=line; used++;
        }
      if(used<n)      t+="\n(+"+IntegerToString(n-used)+" more in Watchdog_log.csv)";
      if(g_dropped>0) t+="\n("+IntegerToString(g_dropped)+" alerts were dropped: queue full)";
      TgSend(t);
     }
   ArrayResize(g_queue,0);
   g_nQueue=0;
   g_dropped=0;
  }

//+------------------------------------------------------------------+
//| Unknown items found in one scan: alert one by one, or grouped    |
//+------------------------------------------------------------------+
string g_newTxt[];
long   g_newMagic[];
int    g_nNew = 0;
void NewUnknown(const string txt,const long magic)
  {
   ArrayResize(g_newTxt,g_nNew+1); ArrayResize(g_newMagic,g_nNew+1);
   g_newTxt[g_nNew]=txt; g_newMagic[g_nNew]=magic; g_nNew++;
  }
void FlushUnknown()
  {
   if(g_nNew==0) return;
   g_cntUnknown+=g_nNew;
   if(g_nNew<=5)
     {
      for(int i=0;i<g_nNew;i++) Raise("UNKNOWN",g_newTxt[i]);
     }
   else
     {
      //--- many at once (e.g. an EA not in your list): one summary grouped by magic
      long m[]; int c[]; int nm=0;
      for(int i=0;i<g_nNew;i++)
        {
         int j=-1;
         for(int k=0;k<nm;k++) if(m[k]==g_newMagic[i]) { j=k; break; }
         if(j<0) { ArrayResize(m,nm+1); ArrayResize(c,nm+1); m[nm]=g_newMagic[i]; c[nm]=0; j=nm; nm++; }
         c[j]++;
        }
      string s=IntegerToString(g_nNew)+" new positions/orders with unknown magic:";
      for(int k=0;k<nm && k<10;k++) s+=" magic "+IntegerToString(m[k])+" x"+IntegerToString(c[k])+";";
      if(nm>10) s+=" ...";
      s+=" Not touched. If these are yours, add the magic to InpMagics.";
      Raise("UNKNOWN",s);
      for(int i=0;i<g_nNew;i++) LogCsv("UNKNOWN_DETAIL",g_newTxt[i]);
     }
   ArrayResize(g_newTxt,0); ArrayResize(g_newMagic,0); g_nNew=0;
  }

//+------------------------------------------------------------------+
//| The scan: read-only                                              |
//+------------------------------------------------------------------+
void Scan()
  {
   KeysBeginScan();
   datetime now=TimeTradeServer();
   int total=PositionsTotal();
   string dupKey[]; int dupCnt[]; int nd=0;
   for(int i=0;i<total;i++)
     {
      ulong tk=PositionGetTicket(i);
      if(tk==0) continue;
      string sym=PositionGetString(POSITION_SYMBOL);
      if(!WD_SymbolWatched(sym,g_syms,g_nSyms)) continue;
      long   mg =PositionGetInteger(POSITION_MAGIC);
      int    dir=(PositionGetInteger(POSITION_TYPE)==POSITION_TYPE_BUY)?1:-1;
      double vol=PositionGetDouble(POSITION_VOLUME);
      double sl =PositionGetDouble(POSITION_SL);
      datetime t0=(datetime)PositionGetInteger(POSITION_TIME);
      string tks=IntegerToString((long)tk);

      if(WD_IsUnknown(mg,InpManualIsOK,g_lo,g_hi))
        {
         //--- position id = ticket of the order that opened it -> an already reported pending order that filled is not reported again
         ulong pid=(ulong)PositionGetInteger(POSITION_IDENTIFIER);
         bool fromPending=(KeyFind("unko|"+IntegerToString((long)pid))>=0);
         if(KeyNew("unk|"+tks) && !fromPending)
            NewUnknown(StringFormat("position #%I64u %s %s %.2f lots, magic %I64d, comment '%s'. Not touched - check it yourself.",
                       tk,sym,(dir>0?"BUY":"SELL"),vol,mg,PositionGetString(POSITION_COMMENT)),mg);
         continue;
        }
      if(!WD_InList(mg,g_lo,g_hi)) continue;       // allowed manual trade
      //--- one of your EAs' positions
      if(InpMaxPerMagic>0)
        {
         string dk=sym+"|"+IntegerToString(mg)+"|"+(dir>0?"B":"S");
         int j=-1;
         for(int k=0;k<nd;k++) if(dupKey[k]==dk) { j=k; break; }
         if(j<0) { ArrayResize(dupKey,nd+1); ArrayResize(dupCnt,nd+1); dupKey[nd]=dk; dupCnt[nd]=0; j=nd; nd++; }
         dupCnt[j]++;
        }
      if(InpRequireSL && sl<=0.0 && now-t0>=InpNoSLGraceSec && KeyNew("nosl|"+tks))
        {
         g_cntNoSL++;
         Raise("NO_SL",StringFormat("position #%I64u %s %s %.2f lots (magic %I64d) has NO stop loss",tk,sym,(dir>0?"BUY":"SELL"),vol,mg));
        }
     }
   //--- duplicates: alert when the count goes above the max, and again only if it grows further
   for(int k=0;k<nd;k++)
     {
      if(dupCnt[k]<=InpMaxPerMagic) continue;
      string key="dup|"+dupKey[k];
      int i=KeyFind(key);
      if(i<0) i=KeyAdd(key,0);
      g_keySeen[i]=true;
      if(dupCnt[k]>g_keyVal[i])
        {
         g_keyVal[i]=dupCnt[k]; g_keysDirty=true;
         g_cntDup++;
         string p[]; StringSplit(dupKey[k],'|',p);
         Raise("DUPLICATE",StringFormat("%s magic %s has %d %s positions (max %d). Possible duplicate order after a reconnect. Not touched - check it yourself.",
               p[0],p[1],dupCnt[k],(p[2]=="B"?"BUY":"SELL"),InpMaxPerMagic));
        }
     }
   //--- pending orders with unknown magic
   if(InpWatchPending)
      for(int i=OrdersTotal()-1;i>=0;i--)
        {
         ulong ot=OrderGetTicket(i);
         if(ot==0) continue;
         string sym=OrderGetString(ORDER_SYMBOL);
         if(!WD_SymbolWatched(sym,g_syms,g_nSyms)) continue;
         long mg=OrderGetInteger(ORDER_MAGIC);
         if(WD_IsUnknown(mg,InpManualIsOK,g_lo,g_hi) && KeyNew("unko|"+IntegerToString((long)ot)))
            NewUnknown(StringFormat("pending order #%I64u %s %.2f lots, magic %I64d. Not touched.",ot,sym,OrderGetDouble(ORDER_VOLUME_CURRENT),mg),mg);
        }
   //--- keep "unko" keys of orders that just filled for one more scan (the position check above uses them)
   for(int i=0;i<g_nKeys;i++)
      if(!g_keySeen[i] && StringFind(g_keys[i],"unko|")==0)
        {
         string pid=StringSubstr(g_keys[i],5);
         if(KeyFind("unk|"+pid)>=0) g_keySeen[i]=true;
        }
   FlushUnknown();
   KeysEndScan();
   StateSave();
   g_lastScan=now;
  }

//+------------------------------------------------------------------+
//| Deals: unknown opens (instant), stop outs, SL slippage           |
//+------------------------------------------------------------------+
// false = deal history not readable yet (retry later)
bool CheckDeal(const ulong deal)
  {
   if(!HistoryDealSelect(deal)) return false;
   long type=HistoryDealGetInteger(deal,DEAL_TYPE);
   if(type!=DEAL_TYPE_BUY && type!=DEAL_TYPE_SELL) return true;
   string sym=HistoryDealGetString(deal,DEAL_SYMBOL);
   if(!WD_SymbolWatched(sym,g_syms,g_nSyms)) return true;
   long e  =HistoryDealGetInteger(deal,DEAL_ENTRY);
   long mg =HistoryDealGetInteger(deal,DEAL_MAGIC);
   long rsn=HistoryDealGetInteger(deal,DEAL_REASON);
   ulong pos=(ulong)HistoryDealGetInteger(deal,DEAL_POSITION_ID);
   double px=HistoryDealGetDouble(deal,DEAL_PRICE);
   int dg=(int)SymbolInfoInteger(sym,SYMBOL_DIGITS);

   //--- unknown magic adds to / opens / reverses a position (also catches netting accounts)
   if((e==DEAL_ENTRY_IN || e==DEAL_ENTRY_INOUT) && WD_IsUnknown(mg,InpManualIsOK,g_lo,g_hi))
     {
      string kp="unk|"+IntegerToString((long)pos);
      bool ownPos=(PositionSelectByTicket(pos) && WD_InList(PositionGetInteger(POSITION_MAGIC),g_lo,g_hi));
      string key=ownPos ? "unkd|"+IntegerToString((long)deal) : kp;
      if(KeyFind("unko|"+IntegerToString((long)pos))<0 && KeyNew(key))
        {
         g_cntUnknown++;
         Raise("UNKNOWN",StringFormat("deal #%I64u %s %s %.2f lots, magic %I64d%s. Not touched.",deal,sym,
               (type==DEAL_TYPE_BUY?"BUY":"SELL"),HistoryDealGetDouble(deal,DEAL_VOLUME),mg,
               ownPos?" was added to one of YOUR positions (netting)":""));
        }
     }
   if(e!=DEAL_ENTRY_OUT && e!=DEAL_ENTRY_OUT_BY && e!=DEAL_ENTRY_INOUT) return true;
   double pnl=HistoryDealGetDouble(deal,DEAL_PROFIT)+HistoryDealGetDouble(deal,DEAL_SWAP)+HistoryDealGetDouble(deal,DEAL_COMMISSION);
   if(rsn==DEAL_REASON_SO)
     {
      g_cntStopOut++;
      Raise("STOP_OUT",StringFormat("broker closed position #%I64u %s at %s, P/L %.2f (margin level too low)",pos,sym,DoubleToString(px,dg),pnl));
      return true;
     }
   if(rsn==DEAL_REASON_SL && InpSlipAlertPts>0)
     {
      //--- exit deals carry the position's SL at the moment of closing
      double sl=HistoryDealGetDouble(deal,DEAL_SL);
      int dir=(type==DEAL_TYPE_SELL)?1:-1;          // a SELL deal closes a BUY position
      double slip=WD_SlipPoints(dir,sl,px,SymbolInfoDouble(sym,SYMBOL_POINT));
      if(sl>0.0 && slip>=InpSlipAlertPts)
        {
         g_cntSlip++;
         Raise("SL_SLIPPAGE",StringFormat("SL of #%I64u %s filled %.0f points worse: SL %s, filled %s, P/L %.2f",
               pos,sym,slip,DoubleToString(sl,dg),DoubleToString(px,dg),pnl));
        }
     }
   return true;
  }

void RetryDeals()
  {
   int w=0;
   for(int i=0;i<g_nRetry;i++)
     {
      if(CheckDeal(g_retryDeal[i])) continue;
      if(--g_retryLeft[i]<=0) { LogCsv("DEAL_UNREADABLE","deal #"+IntegerToString((long)g_retryDeal[i])); continue; }
      g_retryDeal[w]=g_retryDeal[i]; g_retryLeft[w]=g_retryLeft[i]; w++;
     }
   g_nRetry=w;
   ArrayResize(g_retryDeal,w); ArrayResize(g_retryLeft,w);
  }

//+------------------------------------------------------------------+
//| What happened while the watchdog was off.                        |
//| Runs once, after the terminal is connected (history synced).     |
//+------------------------------------------------------------------+
void OfflineCheck()
  {
   g_offlineDone=true;
   if(InpOfflineMaxDays<=0 || !GlobalVariableCheck(g_pfx+"SEEN")) return;   // first run: nothing to compare
   datetime seen=(datetime)(long)GlobalVariableGet(g_pfx+"SEEN");
   datetime now =TimeTradeServer();
   if(seen<=0 || seen>=now) return;
   datetime from=(datetime)MathMax((long)seen,(long)now-(long)InpOfflineMaxDays*86400);
   if(!HistorySelect(from,now+60)) { Print("Watchdog: cannot read deal history for the offline check"); return; }
   int nUnk=0,nSO=0,nClose=0;
   string lines="";
   int n=HistoryDealsTotal();
   for(int i=0;i<n;i++)
     {
      ulong d=HistoryDealGetTicket(i);
      if(d==0) continue;
      long type=HistoryDealGetInteger(d,DEAL_TYPE);
      if(type!=DEAL_TYPE_BUY && type!=DEAL_TYPE_SELL) continue;
      string sym=HistoryDealGetString(d,DEAL_SYMBOL);
      if(!WD_SymbolWatched(sym,g_syms,g_nSyms)) continue;
      if((datetime)HistoryDealGetInteger(d,DEAL_TIME)>=g_startSrv) continue;   // after start: reported live by OnTradeTransaction
      long e=HistoryDealGetInteger(d,DEAL_ENTRY);
      long mg=HistoryDealGetInteger(d,DEAL_MAGIC);
      ulong pos=(ulong)HistoryDealGetInteger(d,DEAL_POSITION_ID);
      string ps=IntegerToString((long)pos);
      if((e==DEAL_ENTRY_IN || e==DEAL_ENTRY_INOUT) && WD_IsUnknown(mg,InpManualIsOK,g_lo,g_hi))
        {
         if(KeyFind("unk|"+ps)>=0 || KeyFind("unko|"+ps)>=0) continue;          // already reported before
         nUnk++;
         KeyNew("unk|"+ps);                           // reported here -> the scan will not report it again
         if(nUnk<=5) lines+=StringFormat("; opened %s %s magic %I64d",TimeToString((datetime)HistoryDealGetInteger(d,DEAL_TIME),TIME_DATE|TIME_MINUTES),sym,mg);
        }
      if(e==DEAL_ENTRY_OUT || e==DEAL_ENTRY_OUT_BY || e==DEAL_ENTRY_INOUT)
        {
         nClose++;
         if(HistoryDealGetInteger(d,DEAL_REASON)==DEAL_REASON_SO) nSO++;
        }
     }
   g_cntOffline+=nUnk+nSO;
   if(nUnk>0 || nSO>0)
      Raise("OFFLINE_EVENTS",StringFormat("while the watchdog was off (since %s server time): %d unknown-magic opens, %d stop outs, %d closes in total%s",
            TimeToString(seen,TIME_DATE|TIME_MINUTES),nUnk,nSO,nClose,lines));
   else
      LogCsv("OFFLINE_OK",StringFormat("since %s: %d closes, nothing strange",TimeToString(seen,TIME_DATE|TIME_MINUTES),nClose));
  }

void SaveSeen(const bool flush)
  {
   if(g_tester || !g_offlineDone || g_pfx=="" || !TerminalInfoInteger(TERMINAL_CONNECTED)) return;
   GlobalVariableSet(g_pfx+"SEEN",(double)(long)TimeTradeServer());
   if(flush) GlobalVariablesFlush();
  }

//+------------------------------------------------------------------+
//| STRATEGY TESTER ONLY: example trades so the alerts can be seen   |
//| Day cycle: 0 = unknown-magic trade, 1 = two trades with your     |
//| first magic (duplicate, no SL), 2 = close the example trades.    |
//+------------------------------------------------------------------+
long DemoUnknownMagic()
  {
   for(long m=777;m<1777;m++)
      if(!WD_InList(m,g_lo,g_hi)) return m;
   return 0;
  }

bool DemoSessionOpen()
  {
   MqlDateTime t; TimeToStruct(TimeCurrent(),t);
   int secs=t.hour*3600+t.min*60+t.sec;
   datetime from,to;
   bool any=false;
   for(uint s=0;s<10;s++)
     {
      if(!SymbolInfoSessionTrade(_Symbol,(ENUM_DAY_OF_WEEK)t.day_of_week,s,from,to)) break;
      any=true;
      int f=(int)((long)from%86400), e=(int)((long)to%86400);
      if(e==0) e=86400;
      if(secs>=f && secs<e-60) return true;          // keep a minute before the session ends
     }
   return !any;                                     // no session data at all: a tick arrived, so trade
  }

bool DemoOpen(const long magic,const bool buy)
  {
   if(!MQLInfoInteger(MQL_TESTER)) return false;    // hard guard: never trade outside the tester
   double lot=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN);
   double price=buy?SymbolInfoDouble(_Symbol,SYMBOL_ASK):SymbolInfoDouble(_Symbol,SYMBOL_BID);
   double margin=0.0;
   if(lot<=0.0 || price<=0.0) return false;
   if(!OrderCalcMargin(buy?ORDER_TYPE_BUY:ORDER_TYPE_SELL,_Symbol,lot,price,margin)) return false;
   if(margin>0.9*AccountInfoDouble(ACCOUNT_MARGIN_FREE)) return false;
   g_trade.SetExpertMagicNumber(magic);
   if(!g_trade.SetTypeFillingBySymbol(_Symbol)) Print("Watchdog demo: filling mode not readable, using default");
   bool ok=buy?g_trade.Buy(lot,_Symbol,0.0,0.0,0.0,"Watchdog tester example")
              :g_trade.Sell(lot,_Symbol,0.0,0.0,0.0,"Watchdog tester example");
   return (ok && g_trade.ResultRetcode()==TRADE_RETCODE_DONE);
  }

void TesterDemo()
  {
   if(!MQLInfoInteger(MQL_TESTER) || !InpTesterDemo || !g_inited) return;
   if(SymbolInfoInteger(_Symbol,SYMBOL_TRADE_MODE)!=SYMBOL_TRADE_MODE_FULL) return;
   datetime day=iTime(_Symbol,PERIOD_D1,0);
   if(day==0 || day==g_demoDay || !DemoSessionOpen()) return;
   long unk=DemoUnknownMagic();
   long own=(g_nRanges>0)?g_lo[0]:0;
   int step=g_demoStep%3;
   bool done=true;
   if(step==0)
      done=(unk>0 && DemoOpen(unk,true));
   else if(step==1)
     {
      if(own>0)
        {
         int have=0;                                // open up to 2 (duplicate, no SL), never more
         for(int i=PositionsTotal()-1;i>=0;i--)
           {
            ulong tk=PositionGetTicket(i);
            if(tk!=0 && PositionGetString(POSITION_SYMBOL)==_Symbol && PositionGetInteger(POSITION_MAGIC)==own) have++;
           }
         while(have<2 && DemoOpen(own,true)) have++;
         done=(have>=2);
        }
     }
   else
     {
      for(int i=PositionsTotal()-1;i>=0;i--)
        {
         ulong tk=PositionGetTicket(i);
         if(tk==0 || PositionGetString(POSITION_SYMBOL)!=_Symbol) continue;
         long mg=PositionGetInteger(POSITION_MAGIC);
         if(mg!=unk && mg!=own) continue;
         if(!g_trade.PositionClose(tk)) done=false;
        }
     }
   if(done) { g_demoDay=day; g_demoStep++; }       // otherwise try again on a later tick today
  }

//+------------------------------------------------------------------+
void ShowPanel()
  {
   if(!InpShowPanel) return;
   string s="Order Watchdog (read-only)\n";
   if(!g_active) s+="NOT ACTIVE here (InpRunWhere) - another copy should be watching\n";
   s+="Your magics: "+(g_nRanges>0?InpMagics:"none listed - every EA trade is reported")+"\n";
   s+="Symbols: "+(g_nSyms>0?InpSymbols:"all")+"\n";
   if(g_active && !g_offlineDone) s+="Waiting for connection to check what happened while off...\n";
   s+=StringFormat("Unknown %d  Duplicate %d  No SL %d  Stop out %d  Slip %d  Offline %d\n",
                   g_cntUnknown,g_cntDup,g_cntNoSL,g_cntStopOut,g_cntSlip,g_cntOffline);
   s+="Last scan: "+(g_lastScan>0?TimeToString(g_lastScan,TIME_DATE|TIME_SECONDS):"-")+"\n";
   s+="Last alert: "+(g_lastAlert!=""?g_lastAlert:"-")+"\n";
   if(g_tgFail>0 || g_pushFail>0 || g_fileFail>0)
      s+=StringFormat("Failures: Telegram %d  Push %d  File %d\n",g_tgFail,g_pushFail,g_fileFail);
   if(g_tester && InpTesterDemo) s+="TESTER DEMO trades are on (tester only)\n";
   Comment(s);
  }

//+------------------------------------------------------------------+
//| Input validation                                                 |
//+------------------------------------------------------------------+
bool ValidateInputs(string &why)
  {
   int bad=0;
   g_nRanges=WD_ParseMagics(InpMagics,g_lo,g_hi,bad);
   if(bad>0) { why="InpMagics has "+IntegerToString(bad)+" invalid entr"+(bad==1?"y":"ies")+" (use numbers and ranges like 100-120)"; return false; }
   if(InpMaxPerMagic<0)              { why="InpMaxPerMagic cannot be negative"; return false; }
   if(InpNoSLGraceSec<0)             { why="InpNoSLGraceSec cannot be negative"; return false; }
   if(InpSlipAlertPts<0)             { why="InpSlipAlertPts cannot be negative"; return false; }
   if(InpScanSec<10 || InpScanSec>3600) { why="InpScanSec must be 10-3600"; return false; }
   if(InpOfflineMaxDays<0 || InpOfflineMaxDays>60) { why="InpOfflineMaxDays must be 0-60"; return false; }
   if(InpRunWhere<0 || InpRunWhere>2) { why="InpRunWhere must be 0, 1 or 2"; return false; }
   if(g_nRanges==0 && (InpMaxPerMagic>0 || InpRequireSL))
     { why="InpMaxPerMagic and InpRequireSL check YOUR positions: list your magic numbers in InpMagics first"; return false; }
   if(InpTgOn && (StringLen(InpTgToken)<20 || StringLen(InpTgChatId)<3)) { why="InpTgOn is true but InpTgToken / InpTgChatId are empty"; return false; }
   //--- symbols: exact names, must exist (catches a missing suffix such as XAUUSD vs XAUUSDm)
   ArrayResize(g_syms,0); g_nSyms=0;
   string s=InpSymbols; StringReplace(s,";",","); StringReplace(s," ","");
   string parts[]; int n=StringSplit(s,',',parts);
   for(int i=0;i<n;i++)
     {
      if(StringLen(parts[i])==0) continue;
      bool custom=false;
      if(!SymbolExist(parts[i],custom)) { why="symbol '"+parts[i]+"' does not exist on this account (check the suffix, e.g. XAUUSDm)"; return false; }
      ArrayResize(g_syms,g_nSyms+1); g_syms[g_nSyms++]=parts[i];
     }
   return true;
  }

//+------------------------------------------------------------------+
//| Self-test: known answers, including cases that must NOT match    |
//+------------------------------------------------------------------+
int g_stP=0,g_stF=0,g_stH=INVALID_HANDLE;
void ST(const string name,const bool ok)
  {
   if(ok) g_stP++; else g_stF++;
   string r=(ok?"PASS  ":"FAIL  ")+name;
   if(g_stH!=INVALID_HANDLE) FileWrite(g_stH,r);
   if(!ok) Print("Watchdog self-test ",r);
  }
bool Near(const double a,const double b) { return MathAbs(a-b)<1e-6; }

bool RunSelfTest()
  {
   g_stP=0; g_stF=0;
   g_stH=FileOpen("Watchdog_selftest.txt",FILE_WRITE|FILE_TXT|FILE_ANSI);
   long lo[],hi[]; int bad=0;
   //--- parser
   ST("parse: single",                      WD_ParseMagics("123",lo,hi,bad)==1 && lo[0]==123 && hi[0]==123 && bad==0);
   ST("parse: range",                       WD_ParseMagics("500000-500063",lo,hi,bad)==1 && lo[0]==500000 && hi[0]==500063 && bad==0);
   ST("parse: spaces around '-' keep range",WD_ParseMagics(" 1, 5 - 7 ;9\n10",lo,hi,bad)==4 && lo[1]==5 && hi[1]==7 && bad==0);
   ST("parse: space separates numbers",     WD_ParseMagics("100 200",lo,hi,bad)==2 && lo[0]==100 && lo[1]==200 && bad==0);
   ST("parse: 10-digit magic",              WD_ParseMagics("5012345678",lo,hi,bad)==1 && lo[0]==5012345678 && bad==0);
   ST("parse: empty list",                  WD_ParseMagics("",lo,hi,bad)==0 && bad==0);
   ST("parse: letters = invalid",           WD_ParseMagics("12a",lo,hi,bad)==0 && bad==1);
   ST("parse: reversed range = invalid",    WD_ParseMagics("20-10",lo,hi,bad)==0 && bad==1);
   ST("parse: negative = invalid",          WD_ParseMagics("-5",lo,hi,bad)==0 && bad==1);
   ST("parse: one bad entry is counted",    WD_ParseMagics("1, x, 3",lo,hi,bad)==2 && bad==1);
   //--- membership / unknown
   WD_ParseMagics("100, 200-210",lo,hi,bad);
   ST("list: exact magic is yours",         WD_IsUnknown(100,true,lo,hi)==false);
   ST("list: range start is yours",         WD_IsUnknown(200,true,lo,hi)==false);
   ST("list: range end is yours",           WD_IsUnknown(210,true,lo,hi)==false);
   ST("list: just outside range = UNKNOWN", WD_IsUnknown(211,true,lo,hi)==true);
   ST("list: 101 = UNKNOWN",                WD_IsUnknown(101,true,lo,hi)==true);
   ST("manual: allowed when ManualIsOK",    WD_IsUnknown(0,true,lo,hi)==false);
   ST("manual: UNKNOWN when not allowed",   WD_IsUnknown(0,false,lo,hi)==true);
   WD_ParseMagics("0, 100",lo,hi,bad);
   ST("manual: listed 0 is always yours",   WD_IsUnknown(0,false,lo,hi)==false);
   WD_ParseMagics("",lo,hi,bad);
   ST("empty list: every EA magic UNKNOWN", WD_IsUnknown(500001,true,lo,hi)==true);
   //--- slippage
   ST("slip: buy SL filled 30 pts lower",   Near(WD_SlipPoints(1,1.10000,1.09970,0.00001),30));
   ST("slip: sell SL filled 30 pts higher", Near(WD_SlipPoints(-1,1.10000,1.10030,0.00001),30));
   ST("slip: buy filled better = negative", WD_SlipPoints(1,1.10000,1.10010,0.00001)<0);
   ST("slip: no SL known = 0",              Near(WD_SlipPoints(1,0.0,1.1,0.00001),0));
   //--- url-encode (an old bug cut the last character of the chat id)
   ST("url: 10-digit chat id kept whole",   WD_UrlEncode("1234567890")=="1234567890");
   ST("url: space and colon encoded",       WD_UrlEncode("a b:")=="a%20b%3A");
   ST("url: Thai text is UTF-8 encoded",    WD_UrlEncode("ก")=="%E0%B8%81");
   //--- csv
   ST("csv: comma removed",                 WD_CsvCell("a,b")=="a;b");
   ST("csv: formula neutralised",           WD_CsvCell("=1+1")=="'=1+1");
   //--- symbols
   string sy[]; ArrayResize(sy,1); sy[0]="XAUUSDm";
   ST("symbols: empty list = watch all",    WD_SymbolWatched("EURUSD",sy,0)==true);
   ST("symbols: listed, case-insensitive",  WD_SymbolWatched("xauusdm",sy,1)==true);
   ST("symbols: not listed = ignored",      WD_SymbolWatched("EURUSD",sy,1)==false);
   //--- hash
   ST("hash: differs by server",            WD_Hash("Broker-Demo")!=WD_Hash("Broker-Real"));
   //--- alert keys
   KeysReset();
   KeysBeginScan(); bool k1=KeyNew("unk|1"); KeysEndScan();
   KeysBeginScan(); bool k2=KeyNew("unk|1"); KeysEndScan();
   KeysBeginScan(); KeysEndScan();                        // issue went away
   KeysBeginScan(); bool k3=KeyNew("unk|1"); KeysEndScan();
   ST("keys: first time alerts",            k1==true);
   ST("keys: same issue NOT alerted again", k2==false);
   ST("keys: alerts again after it cleared",k3==true);
   KeysReset();

   string sum="TOTAL: "+IntegerToString(g_stP)+" PASS, "+IntegerToString(g_stF)+" FAIL";
   if(g_stH!=INVALID_HANDLE) { FileWrite(g_stH,sum); FileClose(g_stH); g_stH=INVALID_HANDLE; }
   Print("Watchdog self-test ",sum);
   return (g_stF==0);
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   g_inited=false; g_demoDay=0; g_demoStep=0; g_timerCalls=0; g_lastScan=0;
   g_tester=(MQLInfoInteger(MQL_TESTER)!=0);
   g_nQueue=0; ArrayResize(g_queue,0); g_dropped=0;
   g_nRetry=0; ArrayResize(g_retryDeal,0); ArrayResize(g_retryLeft,0);
   g_nNew=0; ArrayResize(g_newTxt,0); ArrayResize(g_newMagic,0);
   KeysReset();

   string why="";
   if(!ValidateInputs(why))
     {
      Print("Watchdog: not started - ",why);
      Alert("Watchdog: not started - ",why);
      return INIT_PARAMETERS_INCORRECT;
     }
   if(InpRunSelfTest && !RunSelfTest())
     {
      Alert("Watchdog: self-test FAILED - see Watchdog_selftest.txt");
      return INIT_FAILED;
     }
   string login=IntegerToString(AccountInfoInteger(ACCOUNT_LOGIN));
   g_pfx="WD_"+login+"_"+WD_Hash(AccountInfoString(ACCOUNT_SERVER))+"_";
   g_stateFile="Watchdog_state_"+login+"_"+WD_Hash(AccountInfoString(ACCOUNT_SERVER))+".txt";

   bool onVps=(TerminalInfoInteger(TERMINAL_VPS)!=0);
   g_active=g_tester || !((InpRunWhere==1 && !onVps) || (InpRunWhere==2 && onVps));
   if(!g_active)
      Print("Watchdog: InpRunWhere=",InpRunWhere," and this terminal is ",(onVps?"an MQL5 VPS":"your PC")," -> not watching here");

   g_scanEvery=(int)MathMax(1,InpScanSec/WD_TIMER_SEC);
   g_offlineDone=g_tester;                          // the offline check waits for the connection
   g_startMs=GetTickCount64();
   g_connMs=0; g_lastSendMs=0;
   g_startSrv=TimeTradeServer();
   if(!EventSetTimer(WD_TIMER_SEC))
     {
      Print("Watchdog: cannot start timer, error ",GetLastError());
      return INIT_FAILED;
     }
   StateLoad();                                     // alerted issues survive a restart
   LogCsv("START",StringFormat("magics '%s' symbols '%s' active=%d on_vps=%d",InpMagics,InpSymbols,(g_active?1:0),(onVps?1:0)));
   ShowPanel();
   g_inited=true;
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   if(g_active) { FlushQueue(); SaveSeen(true); StateSave(); }
   LogCsv("STOP","reason "+IntegerToString(reason));
   Comment("");
  }

void OnTimer()
  {
   if(g_active)
     {
      bool connected=(g_tester || TerminalInfoInteger(TERMINAL_CONNECTED)!=0);
      ulong ms=GetTickCount64();
      if(!connected) g_connMs=0;
      else if(g_connMs==0) g_connMs=ms;
      //--- offline check: once, after the connection has been up for ~15 s (history synced)
      if(!g_offlineDone && connected && ms-g_connMs>=15000)
         OfflineCheck();
      RetryDeals();
      //--- scan only when connected and after the offline check
      //    (a scan of an account that is not loaded yet would wipe the saved alert keys)
      if(g_offlineDone && connected)
        {
         g_timerCalls++;
         if(g_timerCalls==1 || g_timerCalls%g_scanEvery==0)
           {
            Scan();
            bool flush=(ms-g_lastFlushGv>=300000);  // write "last seen" to disk every 5 minutes
            if(flush) g_lastFlushGv=ms;
            SaveSeen(flush);
           }
        }
      //--- send queued alerts (also instant ones from OnTradeTransaction): at most one message per 10 s
      if(g_nQueue>0 && (g_tester || ms-g_lastSendMs>=10000))
        {
         FlushQueue();                              // network only from the timer
         g_lastSendMs=ms;
        }
     }
   ShowPanel();
  }

void OnTick()
  {
   TesterDemo();                                    // returns at once outside the Strategy Tester
  }

void OnTradeTransaction(const MqlTradeTransaction &trans,const MqlTradeRequest &req,const MqlTradeResult &res)
  {
   if(!g_active || trans.type!=TRADE_TRANSACTION_DEAL_ADD) return;
   if(!CheckDeal(trans.deal) && g_nRetry<500)      // history not ready: retry from the timer
     {
      ArrayResize(g_retryDeal,g_nRetry+1); ArrayResize(g_retryLeft,g_nRetry+1);
      g_retryDeal[g_nRetry]=trans.deal; g_retryLeft[g_nRetry]=12; g_nRetry++;
     }
  }
//+------------------------------------------------------------------+

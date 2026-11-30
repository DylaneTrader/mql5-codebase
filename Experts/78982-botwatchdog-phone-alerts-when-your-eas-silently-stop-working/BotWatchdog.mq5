//+------------------------------------------------------------------+
//|                                                  BotWatchdog.mq5 |
//|                  Copyright 2026, Istvan Schuch (Prospra IQ)      |
//|                         https://www.mql5.com/en/users/istvan-demo |
//+------------------------------------------------------------------+
//| Phone alerts when your automated setup silently stops working.   |
//| Places NO trades. Attach to any one chart of the terminal that   |
//| runs your Expert Advisors. Push alerts (SendNotification) when:  |
//|  - the terminal loses / regains its broker connection            |
//|  - algo trading is switched off / on                             |
//|  - a watched EA is missing from every chart                      |
//|  - the terminal is logged into a different account               |
//|  - an open position has had no stop-loss for N minutes           |
//|  - equity falls a set % below the day's starting balance         |
//|  - margin level drops below a set %                              |
//| Plus a daily "all OK" heartbeat: if it does not arrive, the PC   |
//| or the terminal is down.                                         |
//| Setup: Tools > Options > Notifications > enable and enter your   |
//| MetaQuotes ID from the MetaTrader mobile app.                    |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Istvan Schuch (Prospra IQ)"
#property link      "https://www.mql5.com/en/users/istvan-demo"
#property version   "1.10"
#property description "Push alerts when connection, algo trading, your EAs, stop-losses, equity or margin need attention. Places no trades."

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
input string WatchBots       = "";     // EA names that must be on a chart (comma list, empty = skip)
input long   ExpectedLogin   = 0;      // 0 = remember the account seen at start
input int    HeartbeatHour   = 7;      // daily heartbeat hour (PC clock), -1 = off
input int    CheckSeconds    = 60;     // how often to check
input int    NoStopMinutes   = 5;      // alert if a position has no SL this long, 0 = off
input double DailyLossPct    = 4.0;    // alert if equity is this % below today's start, 0 = off
input double MinMarginLevel  = 200.0;  // alert if margin level (%) falls below this, 0 = off
input bool   AlsoPopupAlert  = false;  // also show a terminal Alert() window

long     gLogin=0;
int      sConn=-1, sAlgo=-1, sBots=-1, sAcct=-1, sNoSL=-1, sLoss=-1, sMarg=-1;
int      lastBeatDay=-1, dayOfStart=-1;
double   dayStartBal=0;
datetime noSLsince=0;

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void Push(string msg)
  {
   string m=StringFormat("[%s %I64d] %s",AccountInfoString(ACCOUNT_SERVER),AccountInfoInteger(ACCOUNT_LOGIN),msg);
   Print("WATCHDOG ",m);
   if(AlsoPopupAlert)
      Alert(m);
   if(!SendNotification(m))
      Print("WATCHDOG push failed (enable notifications + MetaQuotes ID), error ",GetLastError());
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
bool BotsPresent(string &missing)
  {
   missing="";
   if(WatchBots=="")
      return true;
   string list[];
   int n=StringSplit(WatchBots,',',list);
   bool all=true;
   for(int i=0;i<n;i++)
     {
      string b=list[i];
      StringTrimLeft(b);
      StringTrimRight(b);
      if(b=="")
         continue;
      bool found=false;
      long c=ChartFirst();
      while(c>=0)
        {
         if(StringFind(ChartGetString(c,CHART_EXPERT_NAME),b)>=0)
           {
            found=true;
            break;
           }
         c=ChartNext(c);
        }
      if(!found)
        {
         all=false;
         missing+=(missing==""?"":", ")+b;
        }
     }
   return all;
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void Check(bool startup)
  {
   MqlDateTime pc;
   TimeToStruct(TimeLocal(),pc);
   if(pc.day_of_year!=dayOfStart)
     {
      dayOfStart=pc.day_of_year;
      dayStartBal=AccountInfoDouble(ACCOUNT_BALANCE);
      sLoss=-1;
     }

   int conn=(int)TerminalInfoInteger(TERMINAL_CONNECTED);
   int algo=(int)(TerminalInfoInteger(TERMINAL_TRADE_ALLOWED) && AccountInfoInteger(ACCOUNT_TRADE_EXPERT));
   string missing;
   int bots=BotsPresent(missing)?1:0;
   int acct=(AccountInfoInteger(ACCOUNT_LOGIN)==gLogin)?1:0;

   bool noSL=false;
   for(int i=0;i<PositionsTotal();i++)
     {
      ulong t=PositionGetTicket(i);
      if(t>0 && PositionGetDouble(POSITION_SL)==0)
        {
         noSL=true;
         break;
        }
     }
   if(noSL)
     {
      if(noSLsince==0)
         noSLsince=TimeCurrent();
     }
   else
      noSLsince=0;
   int nosl=(NoStopMinutes>0 && noSL && TimeCurrent()-noSLsince>NoStopMinutes*60)?1:0;

   double eq=AccountInfoDouble(ACCOUNT_EQUITY);
   int loss=(DailyLossPct>0 && dayStartBal>0 && eq<dayStartBal*(1-DailyLossPct/100.0))?1:0;
   double ml=AccountInfoDouble(ACCOUNT_MARGIN_LEVEL);
   int marg=(MinMarginLevel>0 && AccountInfoDouble(ACCOUNT_MARGIN)>0 && ml<MinMarginLevel)?1:0;

   if(conn!=sConn && sConn!=-1)
      Push(conn?"Broker connection restored.":"LOST broker connection - EAs cannot trade.");
   if(algo!=sAlgo && sAlgo!=-1)
      Push(algo?"Algo trading is ON again.":"Algo trading switched OFF - EAs are paused!");
   if(bots!=sBots && (sBots!=-1 || !bots))
      Push(bots?"All watched EAs are back on their charts.":"EA missing from charts: "+missing+"!");
   if(acct!=sAcct && sAcct!=-1)
      Push(acct?"Back on the expected account.":"Terminal switched to ANOTHER account!");
   if(nosl!=sNoSL && nosl)
      Push(StringFormat("An open position has had NO stop-loss for over %d minutes.",NoStopMinutes));
   if(loss!=sLoss && loss)
      Push(StringFormat("Equity %.2f is more than %.1f%% below today's start balance %.2f.",eq,DailyLossPct,dayStartBal));
   if(marg!=sMarg && marg)
      Push(StringFormat("Margin level %.0f%% is below %.0f%%.",ml,MinMarginLevel));
   sConn=conn;
   sAlgo=algo;
   sBots=bots;
   sAcct=acct;
   sNoSL=nosl;
   sLoss=loss;
   sMarg=marg;

   if(startup || (HeartbeatHour>=0 && pc.hour==HeartbeatHour && pc.day_of_year!=lastBeatDay))
     {
      lastBeatDay=pc.day_of_year;
      Push(StringFormat("%s: %s | algo %s | EAs %s | balance %.2f, equity %.2f, %d open",
                        startup?"Watchdog started":"Daily check",
                        conn?"connected":"DISCONNECTED", algo?"ON":"OFF", bots?"OK":"MISSING "+missing,
                        AccountInfoDouble(ACCOUNT_BALANCE),eq,PositionsTotal()));
     }
   Comment(StringFormat("BotWatchdog v1.10 | %s | algo %s | EAs %s | no-SL %s | day loss %s | margin %s",
                        conn?"connected":"DISCONNECTED",algo?"ON":"OFF",bots?"OK":"MISSING",nosl?"ALERT":"ok",loss?"ALERT":"ok",marg?"ALERT":"ok"));
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
int OnInit()
  {
   gLogin=(ExpectedLogin>0)?ExpectedLogin:AccountInfoInteger(ACCOUNT_LOGIN);
   EventSetTimer(MathMax(10,CheckSeconds));
   Check(true);
   return INIT_SUCCEEDED;
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   Comment("");
   if(reason==REASON_REMOVE || reason==REASON_CHARTCLOSE || reason==REASON_TEMPLATE || reason==REASON_CLOSE)
      Push("Watchdog stopped (reason "+IntegerToString(reason)+") - nothing is watching the EAs now.");
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void OnTimer() { Check(false); }
void OnTick() {}
//+------------------------------------------------------------------+

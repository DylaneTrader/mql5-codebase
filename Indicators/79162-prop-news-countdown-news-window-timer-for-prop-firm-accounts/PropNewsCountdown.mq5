//+------------------------------------------------------------------+
//|                                           PropNewsCountdown.mq5  |
//|                                     Copyright 2026, Manit Chin   |
//|                         https://www.mql5.com/en/users/manuay.17  |
//+------------------------------------------------------------------+
// Countdown to the next important news from the MT5 economic calendar,
// with a "news window" warning for prop-firm traders.
// It never opens, closes or changes trades. Display and alerts only.
//
// Must always be true:
//  1. Never says "no news" when the calendar could not be read.
//     Calendar error -> red "calendar not available, check news manually".
//  2. All times come from the calendar in trade-server time and are compared
//     with TimeTradeServer() (keeps running on weekends, unlike TimeCurrent).
//  3. Events without an exact time (all day / tentative / no time) are listed
//     but never used for the news-window state.
//  4. Each alert fires at most once per event while the indicator runs.
//  5. In the Strategy Tester (no calendar there) it shows a message and
//     still loads without error.
//  6. All objects use the prefix "PNC_<x>_<y>_" and are removed on exit.
//  7. An empty calendar or unreadable entries count as "not available", never as "no news".
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Manit Chin"
#property link        "https://www.mql5.com/en/users/manuay.17"
#property version     "1.01"
#property description "Countdown to the next high-impact news from the MT5 economic calendar."
#property description "Shows a red NEWS WINDOW warning before/after each event (set the minutes of your prop firm's rule)."
#property description "Alerts before the news. It never opens, closes or changes trades."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

enum ENUM_PNC_IMPORTANCE
  {
   PNC_HIGH=0,        // High impact only
   PNC_MODERATE=1     // Moderate and high impact
  };

input group "1. News filter"
input string              InpCurrencies     = "AUTO";    // InpCurrencies: AUTO = currencies of this chart, or a list e.g. USD,EUR,GBP,JPY
input ENUM_PNC_IMPORTANCE InpImportance     = PNC_HIGH;  // InpImportance: which news to show
input int                 InpLookAheadHours = 48;        // InpLookAheadHours: how far ahead to look (1-168)
input group "2. News window (use your prop firm's rule)"
input int                 InpMinBefore      = 2;         // InpMinBefore: window starts this many minutes before the news
input int                 InpMinAfter       = 2;         // InpMinAfter: window ends this many minutes after the news
input group "3. Alerts"
input int                 InpAlertMin       = 15;        // InpAlertMin: alert this many minutes before the news (0 = off)
input bool                InpAlertWindow    = true;      // InpAlertWindow: alert when the news window starts
input bool                InpPush           = false;     // InpPush: also send a push notification to MT5 mobile
input group "4. Display"
input int                 InpShowCount      = 5;         // InpShowCount: how many upcoming events to list (1-10)
input bool                InpDrawLines      = true;      // InpDrawLines: vertical line on the chart at each news time
input int                 InpX              = 10;        // InpX: panel distance from the left edge (pixels)
input int                 InpY              = 25;        // InpY: panel distance from the top edge (pixels)
input int                 InpFontSize       = 10;        // InpFontSize: panel font size

#define PNC_PFX      "PNC_"            // every object name starts with this
#define PNC_MAXROWS  16

struct PncEvent
  {
   ulong    vid;          // calendar value id
   datetime t;            // event time (trade server time)
   string   cur;          // currency
   string   name;         // event name
   int      imp;          // ENUM_CALENDAR_EVENT_IMPORTANCE
   bool     exact;        // true = exact time (CALENDAR_TIMEMODE_DATETIME)
   bool     alertPre;     // pre-news alert already sent
   bool     alertWin;     // window alert already sent
  };

PncEvent g_ev[];
string   g_cur[];             // currency filter
string   g_curAll[];          // AUTO: all currencies of the symbol (before the calendar check)
bool     g_auto=false;        // InpCurrencies = AUTO
bool     g_curChecked=false;  // currency check against the calendar succeeded
string   g_unknownCur="";     // currencies not found in the calendar
bool     g_tester=false;
bool     g_calOK=false;       // last calendar read succeeded
int      g_calErr=0;          // last calendar error code
datetime g_lastTry=0;         // last read attempt (server time)
int      g_lastDay=-1;
int      g_skipEv=0;          // values whose event/country could not be read
int      g_showCount=5, g_minBefore=2, g_minAfter=2, g_lookH=48, g_alertMin=15;
bool     g_pushWarned=false;
string   g_pfx="PNC_";            // object prefix of this copy (PNC_<x>_<y>_)
bool     g_allUnknown=false;      // no currency of the filter exists in the calendar
int      g_rows=0;

//+------------------------------------------------------------------+
//| Small helpers (pure, tested by the self-test)                   |
//+------------------------------------------------------------------+
int PNC_ParseList(const string s,string &out[])
  {
   ArrayResize(out,0);
   string parts[];
   int n=StringSplit(s,',',parts);
   for(int i=0;i<n;i++)
     {
      string p=parts[i];
      StringTrimLeft(p);
      StringTrimRight(p);
      StringToUpper(p);
      if(StringLen(p)==0) continue;
      bool dup=false;
      for(int k=0;k<ArraySize(out);k++) if(out[k]==p) { dup=true; break; }
      if(dup) continue;
      int m=ArraySize(out);
      ArrayResize(out,m+1);
      out[m]=p;
     }
   return ArraySize(out);
  }

// keep only the items of in[] that are in known[] (order kept)
int PNC_FilterKnown(const string &in[],const string &known[],string &out[])
  {
   ArrayResize(out,0);
   for(int i=0;i<ArraySize(in);i++)
     {
      bool ok=false;
      for(int k=0;k<ArraySize(known);k++) if(known[k]==in[i]) { ok=true; break; }
      if(!ok) continue;
      int m=ArraySize(out);
      ArrayResize(out,m+1);
      out[m]=in[i];
     }
   return ArraySize(out);
  }

bool PNC_InList(const string v,const string &list[])
  {
   for(int i=0;i<ArraySize(list);i++) if(list[i]==v) return true;
   return false;
  }

// 1 = inside the news window, 0 = not
bool PNC_InWindow(const datetime ev,const datetime now,const int before_min,const int after_min)
  {
   return (now>=ev-(datetime)(before_min*60) && now<ev+(datetime)(after_min*60));
  }

string PNC_FmtLeft(long s)
  {
   if(s<0) s=0;
   long d=s/86400; s-=d*86400;
   long h=s/3600;  s-=h*3600;
   long m=s/60;    s-=m*60;
   if(d>0) return StringFormat("%dd %02dh %02dm",(int)d,(int)h,(int)m);
   return StringFormat("%02d:%02d:%02d",(int)h,(int)m,(int)s);
  }

string PNC_FmtOffset(long sec)
  {
   string sg=(sec<0 ? "-" : "+");
   long a=(sec<0 ? -sec : sec);
   long h=a/3600, m=(a%3600)/60;
   if(m==0) return sg+IntegerToString(h)+"h";
   return sg+IntegerToString(h)+"h"+StringFormat("%02d",(int)m);
  }

void PNC_Sort(PncEvent &a[])
  {
   int n=ArraySize(a);
   for(int i=1;i<n;i++)
     {
      PncEvent x=a[i];
      int j=i-1;
      while(j>=0 && (a[j].t>x.t || (a[j].t==x.t && a[j].vid>x.vid))) { a[j+1]=a[j]; j--; }
      a[j+1]=x;
     }
  }

string PNC_Day(const datetime t)
  {
   static const string dn[7]={"Sun","Mon","Tue","Wed","Thu","Fri","Sat"};
   MqlDateTime s;
   TimeToStruct(t,s);
   return dn[s.day_of_week];
  }

//+------------------------------------------------------------------+
//| Settings                                                         |
//+------------------------------------------------------------------+
void BuildCurrencies()
  {
   string src=InpCurrencies;
   StringTrimLeft(src);
   StringTrimRight(src);
   string up=src;
   StringToUpper(up);
   g_auto=(up=="" || up=="AUTO");
   if(g_auto)
     {
      src=SymbolInfoString(_Symbol,SYMBOL_CURRENCY_BASE)+","+
          SymbolInfoString(_Symbol,SYMBOL_CURRENCY_PROFIT)+","+
          SymbolInfoString(_Symbol,SYMBOL_CURRENCY_MARGIN);
     }
   if(PNC_ParseList(src,g_cur)==0)
     {
      ArrayResize(g_cur,1);
      g_cur[0]="USD";
     }
   ArrayResize(g_curAll,ArraySize(g_cur));
   for(int i=0;i<ArraySize(g_cur);i++) g_curAll[i]=g_cur[i];
  }

void CheckCurrencies()
  {
   if(g_tester) return;
   MqlCalendarCountry c[];
   int n=CalendarCountries(c);
   if(n<=0) { g_curChecked=false; return; }   // cannot check now: keep the last result, retry later
   g_curChecked=true;
   g_unknownCur="";
   g_allUnknown=false;
   if(g_auto)
     {
      // AUTO: silently drop symbol currencies that have no calendar news (XAU, XAG, BTC ...)
      string known[];
      ArrayResize(known,n);
      for(int k=0;k<n;k++) known[k]=c[k].currency;
      PNC_FilterKnown(g_curAll,known,g_cur);
      g_allUnknown=(ArraySize(g_cur)==0);
      return;
     }
   for(int i=0;i<ArraySize(g_cur);i++)
     {
      bool found=false;
      for(int k=0;k<n;k++) if(c[k].currency==g_cur[i]) { found=true; break; }
      if(!found)
         g_unknownCur+=(g_unknownCur=="" ? "" : ",")+g_cur[i];
     }
   string u[];
   g_allUnknown=(PNC_ParseList(g_unknownCur,u)==ArraySize(g_cur));
  }

//+------------------------------------------------------------------+
//| Calendar read                                                    |
//+------------------------------------------------------------------+
bool LoadCalendar()
  {
   datetime now=TimeTradeServer();
   g_lastTry=now;
   datetime from=now-86400;                       // keep all-day events of today in the list
   datetime to=now+(datetime)(g_lookH*3600);
   MqlCalendarValue v[];
   ResetLastError();
   int n=CalendarValueHistory(v,from,to,NULL,NULL);
   if(n<0)
     {
      g_calOK=false;
      g_calErr=GetLastError();
      return false;
     }
   if(n==0)
     {
      // more than a day of the whole world calendar is never empty: not synced yet
      g_calOK=false;
      g_calErr=-2;
      return false;
     }
   int minImp=(InpImportance==PNC_HIGH ? (int)CALENDAR_IMPORTANCE_HIGH : (int)CALENDAR_IMPORTANCE_MODERATE);
   PncEvent fresh[];
   int skip=0;
   for(int i=0;i<n;i++)
     {
      MqlCalendarEvent ev;
      if(!CalendarEventById(v[i].event_id,ev)) { skip++; continue; }
      if((int)ev.importance<minImp) continue;
      MqlCalendarCountry c;
      if(!CalendarCountryById(ev.country_id,c)) { skip++; continue; }
      if(!PNC_InList(c.currency,g_cur)) continue;
      int m=ArraySize(fresh);
      ArrayResize(fresh,m+1);
      fresh[m].vid=v[i].id;
      fresh[m].t=v[i].time;
      fresh[m].cur=c.currency;
      fresh[m].name=(StringLen(ev.name)>34 ? StringSubstr(ev.name,0,33)+"…" : ev.name);
      fresh[m].imp=(int)ev.importance;
      fresh[m].exact=(ev.time_mode==CALENDAR_TIMEMODE_DATETIME);
      fresh[m].alertPre=false;
      fresh[m].alertWin=false;
      for(int k=0;k<ArraySize(g_ev);k++)          // keep alert flags across reloads
         if(g_ev[k].vid==fresh[m].vid)
           {
            fresh[m].alertPre=g_ev[k].alertPre;
            fresh[m].alertWin=g_ev[k].alertWin;
            break;
           }
     }
   if(skip>0 && ArraySize(fresh)==0)
     {
      g_calOK=false;                              // could not read the entries: never show "no news"
      g_calErr=-3;
      g_skipEv=skip;
      return false;
     }
   PNC_Sort(fresh);
   ArrayResize(g_ev,ArraySize(fresh));
   for(int i=0;i<ArraySize(fresh);i++) g_ev[i]=fresh[i];
   g_skipEv=skip;
   g_calOK=true;
   g_calErr=0;
   DrawLines();
   return true;
  }

//+------------------------------------------------------------------+
//| Alerts                                                           |
//+------------------------------------------------------------------+
void Notify(const string msg)
  {
   Alert(msg);
   if(InpPush && !SendNotification(msg) && !g_pushWarned)
     {
      g_pushWarned=true;
      Print("PNC: push notification failed (error ",GetLastError(),"). Check Tools > Options > Notifications.");
     }
  }

string AlertKey(const ulong vid,const string kind) { return "PNC_A_"+IntegerToString((long)vid)+"_"+kind; }

bool AlertDone(const ulong vid,const string kind)
  {
   return GlobalVariableCheck(AlertKey(vid,kind));
  }

void AlertMark(const ulong vid,const string kind,const datetime t)
  {
   GlobalVariableSet(AlertKey(vid,kind),(double)(long)t);   // value = event time, for cleanup
  }

void AlertCleanup(const datetime now)
  {
   for(int i=GlobalVariablesTotal()-1;i>=0;i--)
     {
      string nm=GlobalVariableName(i);
      if(StringFind(nm,"PNC_A_")!=0) continue;
      if((datetime)(long)GlobalVariableGet(nm)<now-2*86400) GlobalVariableDel(nm);
     }
  }

void CheckAlerts(const datetime now)
  {
   for(int i=0;i<ArraySize(g_ev);i++)
     {
      if(!g_ev[i].exact) continue;
      long left=(long)(g_ev[i].t-now);
      if(!g_ev[i].alertPre && AlertDone(g_ev[i].vid,"p")) g_ev[i].alertPre=true;   // sent before a restart
      if(!g_ev[i].alertWin && AlertDone(g_ev[i].vid,"w")) g_ev[i].alertWin=true;
      if(g_alertMin>0 && !g_ev[i].alertPre && left>0 && left<=(long)g_alertMin*60)
        {
         g_ev[i].alertPre=true;
         AlertMark(g_ev[i].vid,"p",g_ev[i].t);
         Notify(StringFormat("News in %d min: %s %s at %s (server time)",(int)((left+59)/60),
                g_ev[i].cur,g_ev[i].name,TimeToString(g_ev[i].t,TIME_MINUTES)));
        }
      if(InpAlertWindow && !g_ev[i].alertWin && PNC_InWindow(g_ev[i].t,now,g_minBefore,g_minAfter))
        {
         g_ev[i].alertWin=true;
         AlertMark(g_ev[i].vid,"w",g_ev[i].t);
         Notify(StringFormat("NEWS WINDOW started: %s %s at %s (server time)",
                g_ev[i].cur,g_ev[i].name,TimeToString(g_ev[i].t,TIME_MINUTES)));
        }
     }
  }

//+------------------------------------------------------------------+
//| Drawing                                                          |
//+------------------------------------------------------------------+
void SetLabel(const string name,const int x,const int y,const string text,const color c,const bool right)
  {
   if(ObjectFind(0,name)<0)
     {
      ObjectCreate(0,name,OBJ_LABEL,0,0,0);
      ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
      ObjectSetString(0,name,OBJPROP_FONT,"Tahoma");
      ObjectSetString(0,name,OBJPROP_TOOLTIP,"\n");
     }
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,right ? ANCHOR_RIGHT_UPPER : ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,InpFontSize);
   ObjectSetInteger(0,name,OBJPROP_COLOR,c);
   ObjectSetString(0,name,OBJPROP_TEXT,(text=="" ? " " : text));
  }

void DrawPanel()
  {
   string L[PNC_MAXROWS], R[PNC_MAXROWS];
   color  CL[PNC_MAXROWS], CR[PNC_MAXROWS];
   color white=C'230,236,242', grey=C'150,162,175', red=C'240,80,80', orange=C'245,170,60', green=C'90,200,120';
   for(int i=0;i<PNC_MAXROWS;i++) { L[i]=""; R[i]=""; CL[i]=white; CR[i]=white; }
   int r=0;
   string curs="";
   for(int i=0;i<ArraySize(g_cur);i++) curs+=(i>0 ? "," : "")+g_cur[i];
   if(curs=="") curs="-";
   L[r]="Prop News Countdown"; R[r]=curs+" · "+(InpImportance==PNC_HIGH ? "high impact" : "moderate + high"); CR[r]=grey; r++;

   datetime now=TimeTradeServer();
   int nextIdx=-1, winIdx=-1;
   for(int i=0;i<ArraySize(g_ev);i++)
     {
      if(!g_ev[i].exact) continue;
      if(winIdx<0 && PNC_InWindow(g_ev[i].t,now,g_minBefore,g_minAfter)) winIdx=i;
      if(nextIdx<0 && g_ev[i].t>now) nextIdx=i;
     }

   if(g_tester)
     {
      L[r]="The economic calendar is not available in the Strategy Tester."; CL[r]=orange; r++;
      L[r]="Attach the indicator to a live chart to see the news."; CL[r]=grey; r++;
     }
   else if(!g_calOK)
     {
      L[r]="CALENDAR NOT AVAILABLE - check the news manually!"; CL[r]=red; r++;
      string why=(g_calErr==-2 ? "calendar is empty / not synced yet" : (g_calErr==-3 ? "calendar entries could not be read" : "error "+IntegerToString(g_calErr)));
      L[r]=why+" · retrying every 30 s"; CL[r]=grey; r++;
     }
   else
     {
      if(winIdx>=0)
        {
         long endIn=(long)(g_ev[winIdx].t+(datetime)(g_minAfter*60)-now);
         L[r]="NEWS WINDOW NOW: "+g_ev[winIdx].cur+" "+g_ev[winIdx].name; CL[r]=red;
         R[r]="ends in "+PNC_FmtLeft(endIn); CR[r]=red; r++;
        }
      if(nextIdx>=0)
        {
         L[r]="Next: "+g_ev[nextIdx].cur+" "+g_ev[nextIdx].name;
         R[r]="in "+PNC_FmtLeft((long)(g_ev[nextIdx].t-now));
         long toWin=(long)(g_ev[nextIdx].t-(datetime)(g_minBefore*60)-now);
         CL[r]=(toWin<=(long)g_alertMin*60 ? orange : white); CR[r]=CL[r]; r++;
        }
      else if(winIdx<0 && g_allUnknown)
        {
         L[r]=(g_auto ? "AUTO: no calendar currency for this symbol - set InpCurrencies (e.g. USD)"
                      : "No known currency in InpCurrencies - fix the list"); CL[r]=orange; r++;
        }
      else if(winIdx<0)
        {
         L[r]="No exact-time news for these currencies in the next "+IntegerToString(g_lookH)+" h"; CL[r]=green; r++;
        }
      L[r]="News window: "+IntegerToString(g_minBefore)+" min before to "+IntegerToString(g_minAfter)+" min after"; CL[r]=grey;
      long off=(long)(TimeLocal()-TimeTradeServer());
      off=(long)MathRound(off/900.0)*900;
      R[r]="times = server · your PC "+PNC_FmtOffset(off); CR[r]=grey; r++;

      int shown=0;
      for(int i=0;i<ArraySize(g_ev) && shown<g_showCount && r<PNC_MAXROWS-2;i++)
        {
         if(g_ev[i].exact && g_ev[i].t+(datetime)(g_minAfter*60)<=now) continue;   // already over
         if(!g_ev[i].exact && g_ev[i].t+86400<=now) continue;
         string tm=PNC_Day(g_ev[i].t)+" "+TimeToString(g_ev[i].t,TIME_MINUTES);
         if(!g_ev[i].exact) tm=PNC_Day(g_ev[i].t)+" (time not exact)";
         L[r]=tm+"   "+g_ev[i].cur+"  "+g_ev[i].name;
         CL[r]=(g_ev[i].imp>=(int)CALENDAR_IMPORTANCE_HIGH ? white : grey);
         if(g_ev[i].exact)
            R[r]=(g_ev[i].t>now ? "in "+PNC_FmtLeft((long)(g_ev[i].t-now)) : "now");
         CR[r]=grey;
         r++; shown++;
        }
      if(g_unknownCur!="")
        { L[r]="Unknown currency in InpCurrencies: "+g_unknownCur; CL[r]=orange; r++; }
      if(g_skipEv>0 && r<PNC_MAXROWS)
        { L[r]=IntegerToString(g_skipEv)+" calendar entries could not be read"; CL[r]=orange; r++; }
     }

   int lh=(int)MathRound(InpFontSize*2.0);
   int w=(int)MathRound(InpFontSize*52.0);
   string bg=g_pfx+"BG";
   if(ObjectFind(0,bg)<0)
     {
      ObjectCreate(0,bg,OBJ_RECTANGLE_LABEL,0,0,0);
      ObjectSetInteger(0,bg,OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,bg,OBJPROP_BORDER_TYPE,BORDER_FLAT);
      ObjectSetInteger(0,bg,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,bg,OBJPROP_HIDDEN,true);
      ObjectSetString(0,bg,OBJPROP_TOOLTIP,"\n");
     }
   bool alarm=(!g_tester && (!g_calOK || winIdx>=0));
   ObjectSetInteger(0,bg,OBJPROP_XDISTANCE,InpX);
   ObjectSetInteger(0,bg,OBJPROP_YDISTANCE,InpY);
   ObjectSetInteger(0,bg,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,bg,OBJPROP_YSIZE,r*lh+12);
   ObjectSetInteger(0,bg,OBJPROP_BGCOLOR,alarm ? C'70,22,26' : C'22,30,40');
   ObjectSetInteger(0,bg,OBJPROP_COLOR,alarm ? red : C'60,198,176');

   for(int i=0;i<PNC_MAXROWS;i++)
     {
      string nl=g_pfx+"L"+IntegerToString(i), nr=g_pfx+"R"+IntegerToString(i);
      if(i<r)
        {
         SetLabel(nl,InpX+10,InpY+6+i*lh,L[i],CL[i],false);
         SetLabel(nr,InpX+w-10,InpY+6+i*lh,R[i],CR[i],true);
        }
      else
        {
         ObjectDelete(0,nl);
         ObjectDelete(0,nr);
        }
     }
   g_rows=r;
  }

void DrawLines()
  {
   // remove lines of events that are no longer in the list
   for(int i=ObjectsTotal(0,0,OBJ_VLINE)-1;i>=0;i--)
     {
      string nm=ObjectName(0,i,0,OBJ_VLINE);
      if(StringFind(nm,g_pfx+"V")!=0) continue;
      bool keep=false;
      if(InpDrawLines)
         for(int k=0;k<ArraySize(g_ev);k++)
            if(nm==g_pfx+"V"+IntegerToString((long)g_ev[k].vid)) { keep=true; break; }
      if(!keep) ObjectDelete(0,nm);
     }
   if(!InpDrawLines) return;
   for(int k=0;k<ArraySize(g_ev);k++)
     {
      if(!g_ev[k].exact) continue;
      string nm=g_pfx+"V"+IntegerToString((long)g_ev[k].vid);
      if(ObjectFind(0,nm)<0)
        {
         ObjectCreate(0,nm,OBJ_VLINE,0,g_ev[k].t,0);
         ObjectSetInteger(0,nm,OBJPROP_STYLE,STYLE_DOT);
         ObjectSetInteger(0,nm,OBJPROP_BACK,true);
         ObjectSetInteger(0,nm,OBJPROP_SELECTABLE,false);
         ObjectSetInteger(0,nm,OBJPROP_HIDDEN,true);
        }
      ObjectSetInteger(0,nm,OBJPROP_TIME,0,g_ev[k].t);
      ObjectSetInteger(0,nm,OBJPROP_COLOR,g_ev[k].imp>=(int)CALENDAR_IMPORTANCE_HIGH ? C'240,80,80' : C'245,170,60');
      ObjectSetString(0,nm,OBJPROP_TOOLTIP,g_ev[k].cur+" "+g_ev[k].name+" "+TimeToString(g_ev[k].t,TIME_DATE|TIME_MINUTES));
     }
  }

//+------------------------------------------------------------------+
//| Main refresh (timer)                                             |
//+------------------------------------------------------------------+
void Refresh()
  {
   if(!g_tester)
     {
      datetime now=TimeTradeServer();
      MqlDateTime s;
      TimeToStruct(now,s);
      bool due=(g_lastTry==0) || (now-g_lastTry>=300) || (!g_calOK && now-g_lastTry>=30) || (s.day_of_year!=g_lastDay);
      if(due)
        {
         if(g_lastDay!=s.day_of_year || !g_curChecked) CheckCurrencies();
         g_lastDay=s.day_of_year;
         if(LoadCalendar()) AlertCleanup(now);
        }
      if(g_calOK) CheckAlerts(now);
     }
   DrawPanel();
   ChartRedraw();
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   g_tester=(bool)MQLInfoInteger(MQL_TESTER);
   g_showCount=(int)MathMax(1,MathMin(10,InpShowCount));
   g_minBefore=(int)MathMax(0,MathMin(240,InpMinBefore));
   g_minAfter=(int)MathMax(0,MathMin(240,InpMinAfter));
   g_lookH=(int)MathMax(1,MathMin(168,InpLookAheadHours));
   g_alertMin=(int)MathMax(0,MathMin(1440,InpAlertMin));
   g_pfx=PNC_PFX+IntegerToString(InpX)+"_"+IntegerToString(InpY)+"_";
   BuildCurrencies();
   IndicatorSetString(INDICATOR_SHORTNAME,"Prop News Countdown");
   if(!EventSetTimer(1))
      Print("PNC: timer could not start (error ",GetLastError(),"), the panel updates on new ticks only");
   Refresh();
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0,g_pfx);
   ChartRedraw();
  }

void OnTimer()
  {
   Refresh();
  }

int OnCalculate(const int rates_total,const int prev_calculated,const int begin,const double &price[])
  {
   if(prev_calculated==0)
      Refresh();
   return rates_total;
  }
//+------------------------------------------------------------------+

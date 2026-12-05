//+------------------------------------------------------------------+
//|                                        GoldConditionsMonitor.mq5 |
//|                 Copyright 2026, Blessing Samuel Olasunkanmi      |
//|          https://www.mql5.com/en/users/samuelolasunkan/seller    |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Blessing Samuel Olasunkanmi"
#property link        "https://www.mql5.com/en/users/samuelolasunkan/seller"
#property version     "1.10"
#property description "Gold Trading Conditions Monitor: is it a good moment to trade gold?"
#property description "Spread (now / today average / today max), session and rollover countdown,"
#property description "volatility, today's range vs average daily range and the next high-impact USD news,"
#property description "combined into one GOOD / CAUTION / AVOID status. Tuned for XAUUSD; works on forex,"
#property description "and on 24/7 synthetic indices (spread and volatility only)."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//--- inputs
input group "=== Spread ==="
input double InpGoldMaxSpread = 0.50;   // Gold: max spread in PRICE (0.50 = 50 cents)
input int    InpMaxSpreadPts  = 30;     // Forex / other symbols: max spread in points (24/7 synthetics: spike above 2x today's average)
input group "=== Session and rollover ==="
input int    InpLondonOpen    = 7;      // London open (GMT hour)
input int    InpLondonClose   = 16;     // London close (GMT hour)
input int    InpNYOpen        = 12;     // New York open (GMT hour)
input int    InpNYClose       = 21;     // New York close (GMT hour)
input int    InpRolloverMin   = 20;     // Rollover caution window (minutes each side of server midnight)
input group "=== Volatility ==="
input int    InpATRPeriod     = 14;     // ATR period (chart timeframe)
input int    InpATRAvgBars    = 100;    // Bars for average ATR
input double InpSpikeRatio    = 2.0;    // ATR above average x this = spike (AVOID)
input double InpDeadRatio     = 0.6;    // ATR below average x this = dead market (CAUTION)
input int    InpADRDays       = 14;     // Days for average daily range
input group "=== News (MQL5 economic calendar) ==="
input bool   InpUseNews       = true;   // Check high-impact news
input string InpNewsCurrency  = "";     // Currencies to watch, e.g. "USD" or "EUR,USD" (empty = both currencies of the symbol)
input int    InpNewsBefore    = 30;     // AVOID this many minutes before high-impact news
input int    InpNewsAfter     = 15;     // AVOID this many minutes after high-impact news
input group "=== Panel ==="
input int    InpX             = 20;     // Panel X position (pixels)
input int    InpY             = 30;     // Panel Y position (pixels)
input int    InpWidth         = 300;    // Panel width (pixels)
input bool   InpAlertChange   = true;   // Alert when the status changes

//--- colours
#define C_CARD    C'24,27,34'
#define C_HEAD    C'30,34,43'
#define C_LINE    C'48,54,66'
#define C_TRACK   C'40,45,56'
#define C_GOLD    C'212,175,105'
#define C_TEXT    C'230,232,236'
#define C_MUTED   C'140,147,160'
#define C_GOOD    C'38,166,154'
#define C_BAD     C'239,83,80'
#define C_WARN    C'230,150,80'
#define FONT      "Segoe UI"
#define FONT_B    "Segoe UI Semibold"
#define PFX       "GCM_"

//--- state
int      hATR=INVALID_HANDLE;
bool     g_isGold=false;
bool     g_is247=false;           // synthetic / 24-7 symbol: no sessions, rollover or news
string   g_newsCur[];             // currencies watched for news
double   g_k=1.0;
int      g_x,g_y,g_w,g_pad,g_cur;
//--- spread statistics for today
datetime g_day=0;
double   g_sprSum=0.0,g_sprMax=0.0;
long     g_sprCount=0;
//--- news cache
datetime g_newsTime=0;
string   g_newsName="";
datetime g_lastNewsCheck=0;
bool     g_newsOK=true;
//--- status
int      g_lastStatus=-1;   // 0 good, 1 caution, 2 avoid

//+------------------------------------------------------------------+
//| Drawing helpers                                                  |
//+------------------------------------------------------------------+
int S(const int v) { return((int)MathRound(v*g_k)); }

void MakeRect(const string key,int x,int y,int w,int h,color bg,color border)
  {
   string n=PFX+key;
   if(ObjectFind(0,n)<0)
      ObjectCreate(0,n,OBJ_RECTANGLE_LABEL,0,0,0);
   ObjectSetInteger(0,n,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,n,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,n,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,n,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,n,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,n,OBJPROP_BGCOLOR,bg);
   ObjectSetInteger(0,n,OBJPROP_BORDER_TYPE,BORDER_FLAT);
   ObjectSetInteger(0,n,OBJPROP_COLOR,border);
   ObjectSetInteger(0,n,OBJPROP_BACK,false);
   ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,n,OBJPROP_HIDDEN,true);
  }

void MakeText(const string key,int x,int y,string text,color clr,int size,
              const string font,ENUM_ANCHOR_POINT anchor)
  {
   string n=PFX+key;
   if(ObjectFind(0,n)<0)
      ObjectCreate(0,n,OBJ_LABEL,0,0,0);
   if(text=="")
      text=" ";
   ObjectSetInteger(0,n,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,n,OBJPROP_ANCHOR,anchor);
   ObjectSetInteger(0,n,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,n,OBJPROP_YDISTANCE,y);
   ObjectSetString(0,n,OBJPROP_TEXT,text);
   ObjectSetString(0,n,OBJPROP_FONT,font);
   ObjectSetInteger(0,n,OBJPROP_FONTSIZE,size);
   ObjectSetInteger(0,n,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,n,OBJPROP_BACK,false);
   ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,n,OBJPROP_HIDDEN,true);
  }

void SetText(const string key,string text,color clr)
  {
   string n=PFX+key;
   if(text=="")
      text=" ";
   if(ObjectGetString(0,n,OBJPROP_TEXT)!=text)
      ObjectSetString(0,n,OBJPROP_TEXT,text);
   if((color)ObjectGetInteger(0,n,OBJPROP_COLOR)!=clr)
      ObjectSetInteger(0,n,OBJPROP_COLOR,clr);
  }

void SetRectColor(const string key,color clr)
  {
   string n=PFX+key;
   if((color)ObjectGetInteger(0,n,OBJPROP_BGCOLOR)!=clr)
     {
      ObjectSetInteger(0,n,OBJPROP_BGCOLOR,clr);
      ObjectSetInteger(0,n,OBJPROP_COLOR,clr);
     }
  }

void SetBar(const string key,double pct,color clr)
  {
   string n=PFX+key;
   int tw=g_w-2*g_pad;
   pct=MathMax(0.0,MathMin(100.0,pct));
   int w=(int)MathMax(1,MathRound(tw*pct/100.0));
   if((int)ObjectGetInteger(0,n,OBJPROP_XSIZE)!=w)
      ObjectSetInteger(0,n,OBJPROP_XSIZE,w);
   SetRectColor(key,clr);
  }

void Section(const string key,const string title)
  {
   string t=title;
   StringToUpper(t);
   g_cur+=S(6);
   MakeText("sec_"+key,g_x+g_pad,g_cur,t,C_GOLD,8,FONT_B,ANCHOR_LEFT_UPPER);
   MakeRect("secl_"+key,g_x+g_pad,g_cur+S(19),g_w-2*g_pad,1,C_LINE,C_LINE);
   g_cur+=S(28);
  }

void Row(const string key,const string label)
  {
   MakeText("lbl_"+key,g_x+g_pad,g_cur,label,C_MUTED,9,FONT,ANCHOR_LEFT_UPPER);
   MakeText("val_"+key,g_x+g_w-g_pad,g_cur,"-",C_TEXT,9,FONT_B,ANCHOR_RIGHT_UPPER);
   g_cur+=S(21);
  }

void Bar(const string key)
  {
   MakeRect(key+"_trk",g_x+g_pad,g_cur,g_w-2*g_pad,S(6),C_TRACK,C_TRACK);
   MakeRect(key,g_x+g_pad,g_cur,1,S(6),C_GOLD,C_GOLD);
   g_cur+=S(14);
  }

//+------------------------------------------------------------------+
//| Symbol type and news currencies                                  |
//+------------------------------------------------------------------+
bool Is247Symbol(void)
  {
   string s=_Symbol;
   StringToUpper(s);
   string keys[]={"VOLATILITY","BOOM","CRASH","JUMP","STEP","RANGE BREAK","DEX","DRIFT","MULTI STEP","SKEW"};
   for(int i=0; i<ArraySize(keys); i++)
      if(StringFind(s,keys[i])>=0)
         return(true);
   //--- crypto also trades 24/7
   string base=SymbolInfoString(_Symbol,SYMBOL_CURRENCY_BASE);
   string crypto[]={"BTC","ETH","LTC","XRP","SOL","BNB","DOGE","ADA"};
   for(int i=0; i<ArraySize(crypto); i++)
      if(base==crypto[i] || StringFind(s,crypto[i])==0)
         return(true);
   return(false);
  }

void SetupCurrencies(void)
  {
   ArrayResize(g_newsCur,0);
   string list=InpNewsCurrency;
   StringReplace(list," ","");
   if(list=="")
     {
      string b=SymbolInfoString(_Symbol,SYMBOL_CURRENCY_BASE);
      string q=SymbolInfoString(_Symbol,SYMBOL_CURRENCY_PROFIT);
      if(g_isGold || b=="XAU")
         list="USD";                              // gold reacts mainly to USD news
      else
         if(b!="" && q!="" && b!=q)
            list=b+","+q;
         else
            list=(q!="") ? q : "USD";
     }
   StringToUpper(list);
   string parts[];
   int n=StringSplit(list,',',parts);
   for(int i=0; i<n; i++)
      if(StringLen(parts[i])==3)
        {
         int k=ArraySize(g_newsCur);
         ArrayResize(g_newsCur,k+1);
         g_newsCur[k]=parts[i];
        }
   if(ArraySize(g_newsCur)==0)
     {
      ArrayResize(g_newsCur,1);
      g_newsCur[0]="USD";
     }
  }

string NewsCurrenciesText(void)
  {
   if(g_is247)
      return("not used");
   string t="";
   for(int i=0; i<ArraySize(g_newsCur); i++)
      t+=(i>0 ? ", " : "")+g_newsCur[i];
   return(t);
  }

//+------------------------------------------------------------------+
//| Build the panel                                                  |
//+------------------------------------------------------------------+
void BuildPanel(void)
  {
   g_k  =MathMax(1.0,TerminalInfoInteger(TERMINAL_SCREEN_DPI)/96.0);
   g_x  =S(InpX);
   g_y  =S(InpY);
   g_w  =S(InpWidth);
   g_pad=S(14);
   g_cur=g_y;

   MakeRect("card",g_x,g_y,g_w,S(10),C_CARD,C_LINE);
   int hh=S(52);
   MakeRect("hdr",g_x+1,g_y+1,g_w-2,hh,C_HEAD,C_HEAD);
   MakeRect("hdr_bar",g_x+1,g_y+1,S(4),hh,C_GOLD,C_GOLD);
   MakeText("hdr_t",g_x+g_pad+S(4),g_y+S(9),"GOLD CONDITIONS MONITOR",C_TEXT,12,FONT_B,ANCHOR_LEFT_UPPER);
   MakeText("hdr_s",g_x+g_pad+S(4),g_y+S(31),_Symbol+"  |  by Olasunkanmi LegendFX",C_MUTED,8,FONT,ANCHOR_LEFT_UPPER);
   g_cur+=hh+S(10);

//--- status pill + reason
   int ph=S(32);
   MakeRect("pill",g_x+g_pad,g_cur,g_w-2*g_pad,ph,C_LINE,C_LINE);
   MakeText("pill_t",g_x+g_w/2,g_cur+ph/2,"CHECKING...",clrWhite,12,FONT_B,ANCHOR_CENTER);
   g_cur+=ph+S(6);
   MakeText("reason",g_x+g_w/2,g_cur,"-",C_MUTED,8,FONT,ANCHOR_UPPER);
   g_cur+=S(18);

   Section("spr","Spread");
   Row("spr_now","Now");
   Row("spr_avg","Today average");
   Row("spr_max","Today maximum");

   Section("ses","Session");
   Row("ses_now","Current session");
   Row("ses_next","Next session");
   Row("roll","Rollover (server midnight)");

   Section("vol","Volatility");
   Row("atr","ATR vs average");
   Bar("atr_bar");
   Row("adr","Today's range vs average day");
   Bar("adr_bar");

   Section("news","High-impact news ("+NewsCurrenciesText()+")");
   Row("news_next","Next");
   Row("news_in","Time to release");

   g_cur+=S(4);
   MakeText("note",g_x+g_pad,g_cur,"Information only - not a trading signal.",C_MUTED,7,FONT,ANCHOR_LEFT_UPPER);
   g_cur+=S(20);
   ObjectSetInteger(0,PFX+"card",OBJPROP_YSIZE,g_cur-g_y);
  }

//+------------------------------------------------------------------+
//| Helpers                                                          |
//+------------------------------------------------------------------+
string Dur(int secs)
  {
   if(secs<0)
      secs=0;
   int h=secs/3600, m=(secs%3600)/60;
   if(h>=24)
      return(IntegerToString(h/24)+"d "+IntegerToString(h%24)+"h");
   if(h>0)
      return(IntegerToString(h)+"h "+IntegerToString(m)+"m");
   return(IntegerToString(m)+"m");
  }

bool InHours(const int hour,const int open,const int close)
  {
   if(open<=close)
      return(hour>=open && hour<close);
   return(hour>=open || hour<close);          // wraps over midnight
  }

//--- seconds from now (GMT) until the given GMT hour on the next trading day (Mon-Fri)
int SecondsToHour(const datetime gmt,const int hour)
  {
   MqlDateTime t;
   TimeToStruct(gmt,t);
   datetime dayStart=gmt-(t.hour*3600+t.min*60+t.sec);
   for(int d=0; d<8; d++)
     {
      datetime target=dayStart+d*86400+hour*3600;
      MqlDateTime tt;
      TimeToStruct(target,tt);
      if(tt.day_of_week==0 || tt.day_of_week==6)
         continue;                              // no session opens on Saturday / Sunday
      if(target>gmt)
         return((int)(target-gmt));
     }
   return(0);
  }

//--- spread as text and "too high" flag
string SpreadText(double &value,bool &tooHigh)
  {
   double ask=SymbolInfoDouble(_Symbol,SYMBOL_ASK);
   double bid=SymbolInfoDouble(_Symbol,SYMBOL_BID);
   value=ask-bid;
   long pts=SymbolInfoInteger(_Symbol,SYMBOL_SPREAD);
   if(g_isGold)
     {
      tooHigh=(InpGoldMaxSpread>0.0 && value>InpGoldMaxSpread+1e-9);
      return(DoubleToString(value,2)+"  ("+IntegerToString(pts)+" pts)");
     }
   tooHigh=(InpMaxSpreadPts>0 && pts>InpMaxSpreadPts);
   return(IntegerToString(pts)+" pts");
  }

string SpreadValueText(const double v)
  {
   if(g_isGold)
      return(DoubleToString(v,2));
   return(DoubleToString(v/_Point,0)+" pts");
  }

//--- refresh the cached next high-impact news (once a minute)
void UpdateNews(void)
  {
   if(!InpUseNews)
      return;
   datetime now=TimeTradeServer();
   if(now-g_lastNewsCheck<60 && g_lastNewsCheck>0)
      return;
   g_lastNewsCheck=now;
   g_newsTime=0;
   g_newsName="";
   g_newsOK=false;
   for(int c=0; c<ArraySize(g_newsCur); c++)
     {
      MqlCalendarValue vals[];
      ResetLastError();
      int n=CalendarValueHistory(vals,now-InpNewsAfter*60,now+7*86400,NULL,g_newsCur[c]);
      if(n<0)
         continue;                              // calendar not available (e.g. Strategy Tester)
      g_newsOK=true;
      for(int i=0; i<n; i++)
        {
         MqlCalendarEvent ev;
         if(!CalendarEventById(vals[i].event_id,ev))
            continue;
         if(ev.importance!=CALENDAR_IMPORTANCE_HIGH)
            continue;
         if(vals[i].time<now-InpNewsAfter*60)
            continue;
         if(g_newsTime==0 || vals[i].time<g_newsTime)
           {
            g_newsTime=vals[i].time;
            g_newsName=g_newsCur[c]+": "+ev.name;
           }
        }
     }
  }

//+------------------------------------------------------------------+
//| Main update                                                      |
//+------------------------------------------------------------------+
void Refresh(void)
  {
   int    status=0;               // 0 good, 1 caution, 2 avoid
   string reason="";

//--- 1. spread
   double spr=0.0;
   bool   sprHigh=false;
   string sprTxt=SpreadText(spr,sprHigh);
   datetime srv=TimeTradeServer();
   datetime today=srv-(srv%86400);
   if(today!=g_day)
     {
      g_day=today;
      g_sprSum=0.0;
      g_sprMax=0.0;
      g_sprCount=0;
     }
   if(spr>0.0)
     {
      g_sprSum+=spr;
      g_sprCount++;
      if(spr>g_sprMax)
         g_sprMax=spr;
     }
//--- 24/7 synthetic symbols have their own normal spread: flag only spikes above 2x today's average
   if(g_is247)
      sprHigh=(g_sprCount>=30 && spr>2.0*(g_sprSum/g_sprCount));
   SetText("val_spr_now",sprTxt,sprHigh ? C_BAD : C_GOOD);
   SetText("val_spr_avg",g_sprCount>0 ? SpreadValueText(g_sprSum/g_sprCount) : "-",C_TEXT);
   SetText("val_spr_max",g_sprCount>0 ? SpreadValueText(g_sprMax) : "-",C_TEXT);
   if(sprHigh)
     {
      status=2;
      reason="Spread too high";
     }

//--- 2. session (GMT) and rollover (server time) - not used on 24/7 symbols
   if(g_is247)
     {
      SetText("val_ses_now","24/7 market",C_GOOD);
      SetText("val_ses_next","no sessions",C_MUTED);
      SetText("val_roll","not used",C_MUTED);
     }
   else
     {
   datetime gmt=TimeGMT();
   MqlDateTime g;
   TimeToStruct(gmt,g);
   bool weekend=(g.day_of_week==0 || g.day_of_week==6);
   bool lon=InHours(g.hour,InpLondonOpen,InpLondonClose);
   bool ny =InHours(g.hour,InpNYOpen,InpNYClose);
   string ses="Asia / off hours";
   color  sc =C_MUTED;
   if(lon && ny)  { ses="London + New York"; sc=C_GOLD; }
   else if(lon)   { ses="London";            sc=C_GOOD; }
   else if(ny)    { ses="New York";          sc=C_GOOD; }
   if(weekend)    { ses="Weekend";           sc=C_MUTED; }
   SetText("val_ses_now",ses,sc);

   int toLon=SecondsToHour(gmt,InpLondonOpen);
   int toNY =SecondsToHour(gmt,InpNYOpen);
   string next=(toLon<toNY) ? "London in "+Dur(toLon) : "New York in "+Dur(toNY);
   SetText("val_ses_next",next,C_TEXT);

   int secOfDay=(int)(srv%86400);
   int toMid   =86400-secOfDay;
   int fromMid =secOfDay;
   bool inRoll =(InpRolloverMin>0 && (toMid<=InpRolloverMin*60 || fromMid<=InpRolloverMin*60));
   SetText("val_roll",inRoll ? "NOW - wide spreads" : "in "+Dur(toMid),inRoll ? C_BAD : C_TEXT);
   if(inRoll && status<2)
     {
      status=2;
      reason="Rollover window";
     }
   if(!lon && !ny && !weekend && status==0)
     {
      status=1;
      reason="Outside London / New York";
     }
   if(weekend)
     {
      status=2;
      reason="Market closed (weekend)";
     }
     }

//--- 3. volatility: ATR vs average
   int n=MathMax(10,InpATRAvgBars);
   double atr[];
   if(CopyBuffer(hATR,0,1,n,atr)==n)
     {
      double sum=0.0;
      for(int i=0; i<n; i++)
         sum+=atr[i];
      double avg  =sum/n;
      double ratio=(avg>0.0) ? atr[n-1]/avg : 1.0;
      color  vc   =C_GOOD;
      string vt   ="NORMAL";
      if(ratio>=InpSpikeRatio)     { vc=C_BAD;   vt="SPIKE"; }
      else if(ratio<=InpDeadRatio) { vc=C_MUTED; vt="QUIET"; }
      else if(ratio>1.3)           { vc=C_WARN;  vt="HIGH";  }
      SetText("val_atr",vt+"  ("+DoubleToString(ratio,2)+"x)",vc);
      SetBar("atr_bar",ratio/InpSpikeRatio*100.0,vc);
      if(ratio>=InpSpikeRatio && status<2)
        {
         status=2;
         reason="Volatility spike";
        }
      else
         if(ratio<=InpDeadRatio && status==0)
           {
            status=1;
            reason="Very quiet market";
           }
     }

//--- 4. today's range vs average daily range
   double sumR=0.0;
   int    cnt=0;
   for(int d=1; d<=InpADRDays; d++)
     {
      double h=iHigh(_Symbol,PERIOD_D1,d), l=iLow(_Symbol,PERIOD_D1,d);
      if(h>0.0 && l>0.0)
        {
         sumR+=h-l;
         cnt++;
        }
     }
   double todayR=iHigh(_Symbol,PERIOD_D1,0)-iLow(_Symbol,PERIOD_D1,0);
   if(cnt>0 && sumR>0.0)
     {
      double adr=sumR/cnt;
      double pct=todayR/adr*100.0;
      color  ac =(pct>=100.0) ? C_WARN : C_GOOD;
      SetText("val_adr",DoubleToString(pct,0)+"% of "+DoubleToString(adr,_Digits),ac);
      SetBar("adr_bar",pct,ac);
      if(pct>=100.0 && status==0)
        {
         status=1;
         reason="Average daily range already reached";
        }
     }

//--- 5. news (not used on 24/7 synthetic symbols)
   if(InpUseNews && !g_is247)
     {
      UpdateNews();
      if(!g_newsOK)
        {
         SetText("val_news_next","calendar not available",C_MUTED);
         SetText("val_news_in","-",C_MUTED);
        }
      else
         if(g_newsTime==0)
           {
            SetText("val_news_next","none in the next 7 days",C_MUTED);
            SetText("val_news_in","-",C_MUTED);
           }
         else
           {
            string nm=g_newsName;
            if(StringLen(nm)>28)
               nm=StringSubstr(nm,0,27)+"...";
            int dt=(int)(g_newsTime-srv);
            bool danger=(dt<=InpNewsBefore*60 && dt>=-InpNewsAfter*60);
            SetText("val_news_next",nm,danger ? C_BAD : C_TEXT);
            SetText("val_news_in",dt>=0 ? Dur(dt) : "released "+Dur(-dt)+" ago",danger ? C_BAD : C_GOLD);
            if(danger && status<2)
              {
               status=2;
               reason="High-impact news";
              }
           }
     }
   else
     {
      SetText("val_news_next",g_is247 ? "not used (24/7 symbol)" : "news check off",C_MUTED);
      SetText("val_news_in","-",C_MUTED);
     }

//--- 6. status pill
   string st="GOOD CONDITIONS";
   color  pc=C_GOOD;
   if(status==1) { st="CAUTION"; pc=C_WARN; }
   if(status==2) { st="AVOID TRADING"; pc=C_BAD; }
   if(reason=="")
      reason=g_is247 ? "Spread and volatility are OK" : "Spread, session, volatility and news are OK";
   SetRectColor("pill",pc);
   SetText("pill_t",st,clrWhite);
   SetText("reason",reason,C_MUTED);

   if(InpAlertChange && g_lastStatus>=0 && status!=g_lastStatus)
      Alert(_Symbol," Gold Conditions Monitor: ",st," - ",reason);
   g_lastStatus=status;

   ChartRedraw();
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   g_isGold=(StringFind(_Symbol,"XAU")>=0 || StringFind(_Symbol,"GOLD")>=0);
   g_is247 =Is247Symbol();
   SetupCurrencies();
   hATR=iATR(_Symbol,_Period,InpATRPeriod);
   if(hATR==INVALID_HANDLE)
      return(INIT_FAILED);
   ObjectsDeleteAll(0,PFX);
   BuildPanel();
   EventSetTimer(1);
   Refresh();
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0,PFX);
   if(hATR!=INVALID_HANDLE)
      IndicatorRelease(hATR);
   ChartRedraw();
  }

void OnTimer()
  {
   Refresh();
  }

int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
  {
   return(rates_total);
  }
//+------------------------------------------------------------------+
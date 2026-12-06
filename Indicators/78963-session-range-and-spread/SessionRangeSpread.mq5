//+------------------------------------------------------------------+
//|                                           SessionRangeSpread.mq5 |
//|                                          Maniya Hem Bhadreshbhai |
//|                          https://www.mql5.com/en/users/hemgaming |
//+------------------------------------------------------------------+
#property copyright   "Maniya Hem Bhadreshbhai"
#property link        "https://www.mql5.com/en/users/hemgaming"
#property version     "1.00"
#property description "Session high/low boxes for Asia, London and New York with each session's range,"
#property description "plus a live spread and open-sessions panel. Works on any symbol, H1 and lower timeframes."
#property description "Session times are entered in UTC. The broker offset is detected automatically."
#property indicator_chart_window
#property indicator_plots 0
//+------------------------------------------------------------------+
//| Units used for the range labels                                  |
//+------------------------------------------------------------------+
enum ENUM_RANGE_UNITS
  {
   UNITS_AUTO=0,   // Auto (pips for FX, price for others)
   UNITS_PRICE=1,  // Price
   UNITS_POINTS=2, // Points
   UNITS_PIPS=3    // Pips (10 points on 3/5-digit symbols)
  };
//--- input parameters
input group "Sessions (UTC, HH:MM)"
input bool             InpShowAsia=true;                // Show Asia session
input string           InpAsiaStart="00:00";            // Asia start
input string           InpAsiaEnd="09:00";              // Asia end
input color            InpAsiaColor=C'205,222,245';     // Asia color
input bool             InpShowLondon=true;              // Show London session
input string           InpLondonStart="07:00";          // London start
input string           InpLondonEnd="16:00";            // London end
input color            InpLondonColor=C'204,236,210';   // London color
input bool             InpShowNY=true;                  // Show New York session
input string           InpNYStart="12:00";              // New York start
input string           InpNYEnd="21:00";                // New York end
input color            InpNYColor=C'250,222,200';       // New York color
input group "Broker time"
input int              InpBrokerUTCOffset=-99;          // Broker UTC offset in hours (-99 = auto)
input group "Display"
input ENUM_RANGE_UNITS InpUnits=UNITS_AUTO;             // Range units in labels
input int              InpDays=10;                      // Calendar days to draw
input bool             InpFill=true;                    // Fill boxes
input bool             InpShowLabels=true;              // Show session range labels
input bool             InpShowPanel=true;               // Show spread / open-sessions panel
input ENUM_BASE_CORNER InpCorner=CORNER_RIGHT_UPPER;    // Panel corner
input color            InpTextColor=clrDimGray;         // Label and panel text color
input int              InpFontSize=9;                   // Font size
//--- object name prefix
#define PREFIX "SRS_"
//+------------------------------------------------------------------+
//| Session settings                                                 |
//+------------------------------------------------------------------+
struct SSession
  {
   string            name;       // full name for the panel
   string            tag;        // short name for the box label
   bool              enabled;    // draw this session
   int               start_min;  // start, minutes after 00:00 UTC
   int               end_min;    // end, minutes after 00:00 UTC
   color             clr;        // box color
   bool              label_low;  // label below the box instead of above
  };
//--- global variables
SSession ExtSessions[3];
int      ExtOffsetSec=0;         // broker time minus UTC, seconds
datetime ExtLastBar=0;           // open time of the last fully redrawn bar
int      ExtUnits=UNITS_PRICE;   // resolved range units
//+------------------------------------------------------------------+
//| Parse "HH:MM" into minutes after midnight                        |
//+------------------------------------------------------------------+
bool ParseTime(const string text,int &minutes)
  {
   string parts[];
   if(StringSplit(text,':',parts)!=2)
      return(false);
   int h=(int)StringToInteger(parts[0]);
   int m=(int)StringToInteger(parts[1]);
   if(StringLen(parts[0])<1 || StringLen(parts[1])!=2 || h<0 || h>23 || m<0 || m>59)
      return(false);
   minutes=h*60+m;
   return(true);
  }
//+------------------------------------------------------------------+
//| Fill one session slot and validate its times                     |
//+------------------------------------------------------------------+
bool SetSession(const int index,const string name,const string tag,const bool label_low,
                const bool enabled,const string start,const string end,const color clr)
  {
   ExtSessions[index].name=name;
   ExtSessions[index].tag=tag;
   ExtSessions[index].label_low=label_low;
   ExtSessions[index].enabled=enabled;
   ExtSessions[index].clr=clr;
   if(!ParseTime(start,ExtSessions[index].start_min) || !ParseTime(end,ExtSessions[index].end_min) ||
      ExtSessions[index].start_min==ExtSessions[index].end_min)
     {
      PrintFormat("%s session times are invalid (use HH:MM, start different from end): '%s' - '%s'",name,start,end);
      return(false);
     }
   return(true);
  }
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- London label goes above its box, Asia and New York labels below, so overlapping boxes stay readable
   if(!SetSession(0,"Asia","AS",true,InpShowAsia,InpAsiaStart,InpAsiaEnd,InpAsiaColor))
      return(INIT_PARAMETERS_INCORRECT);
   if(!SetSession(1,"London","LDN",false,InpShowLondon,InpLondonStart,InpLondonEnd,InpLondonColor))
      return(INIT_PARAMETERS_INCORRECT);
   if(!SetSession(2,"New York","NY",true,InpShowNY,InpNYStart,InpNYEnd,InpNYColor))
      return(INIT_PARAMETERS_INCORRECT);
   if(InpDays<1 || InpDays>365)
     {
      Print("Calendar days to draw must be 1..365");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpBrokerUTCOffset!=-99 && (InpBrokerUTCOffset<-12 || InpBrokerUTCOffset>14))
     {
      Print("Broker UTC offset must be -12..14, or -99 for automatic");
      return(INIT_PARAMETERS_INCORRECT);
     }
//--- broker offset
   if(InpBrokerUTCOffset!=-99)
      ExtOffsetSec=InpBrokerUTCOffset*3600;
   else
      if(MQLInfoInteger(MQL_TESTER))
        {
         ExtOffsetSec=0;
         Print("Strategy Tester: the broker offset cannot be detected, using 0. Set 'Broker UTC offset' manually.");
        }
      else
         ExtOffsetSec=(int)MathRound((double)(TimeTradeServer()-TimeGMT())/3600.0)*3600;
//--- range units
   ExtUnits=InpUnits;
   if(ExtUnits==UNITS_AUTO)
     {
      string base=SymbolInfoString(_Symbol,SYMBOL_CURRENCY_BASE);
      long   mode=SymbolInfoInteger(_Symbol,SYMBOL_TRADE_CALC_MODE);
      bool   forex=(mode==SYMBOL_CALC_MODE_FOREX || mode==SYMBOL_CALC_MODE_FOREX_NO_LEVERAGE);
      bool   metal=(StringFind(base,"XAU")==0 || StringFind(base,"XAG")==0 ||
                    StringFind(base,"XPT")==0 || StringFind(base,"XPD")==0);
      ExtUnits=(forex && !metal && (_Digits==5 || _Digits==3)) ? UNITS_PIPS : UNITS_PRICE;
     }
   IndicatorSetString(INDICATOR_SHORTNAME,"Session Range and Spread");
   ExtLastBar=0;
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0,PREFIX);
   Comment("");
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//| First index with time[i] >= t (array in ascending order)         |
//+------------------------------------------------------------------+
int LowerBound(const datetime &time[],const int total,const datetime t)
  {
   int lo=0;
   int hi=total;
   while(lo<hi)
     {
      int mid=(lo+hi)/2;
      if(time[mid]<t)
         lo=mid+1;
      else
         hi=mid;
     }
   return(lo);
  }
//+------------------------------------------------------------------+
//| Format a price range in the selected units                       |
//+------------------------------------------------------------------+
string RangeText(const double range)
  {
   if(ExtUnits==UNITS_POINTS)
      return(IntegerToString((long)MathRound(range/_Point))+" pts");
   if(ExtUnits==UNITS_PIPS)
     {
      double pip=(_Digits==5 || _Digits==3) ? _Point*10 : _Point;
      return(DoubleToString(range/pip,1)+" pips");
     }
   return(DoubleToString(range,_Digits));
  }
//+------------------------------------------------------------------+
//| Create or update one session box and its label                   |
//+------------------------------------------------------------------+
void DrawBox(const string name,const datetime t1,const datetime t2,const double high,const double low,
             const color clr,const string text,const bool label_low)
  {
//--- box
   if(ObjectFind(0,name)<0)
     {
      ObjectCreate(0,name,OBJ_RECTANGLE,0,t1,high,t2,low);
      ObjectSetInteger(0,name,OBJPROP_BACK,true);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
     }
   else
     {
      ObjectMove(0,name,0,t1,high);
      ObjectMove(0,name,1,t2,low);
     }
   ObjectSetInteger(0,name,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,name,OBJPROP_FILL,InpFill);
   ObjectSetInteger(0,name,OBJPROP_WIDTH,1);
//--- label
   string label=name+"_t";
   if(!InpShowLabels)
     {
      ObjectDelete(0,label);
      return;
     }
   double price=label_low ? low : high;
   if(ObjectFind(0,label)<0)
     {
      ObjectCreate(0,label,OBJ_TEXT,0,t1,price);
      ObjectSetInteger(0,label,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,label,OBJPROP_HIDDEN,true);
     }
   else
      ObjectMove(0,label,0,t1,price);
   ObjectSetInteger(0,label,OBJPROP_ANCHOR,label_low ? ANCHOR_LEFT_UPPER : ANCHOR_LEFT_LOWER);
   ObjectSetString(0,label,OBJPROP_TEXT,text);
   ObjectSetString(0,label,OBJPROP_FONT,"Arial");
   ObjectSetInteger(0,label,OBJPROP_FONTSIZE,InpFontSize);
   ObjectSetInteger(0,label,OBJPROP_COLOR,InpTextColor);
  }
//+------------------------------------------------------------------+
//| Draw all enabled sessions that start on the given UTC day        |
//+------------------------------------------------------------------+
void DrawDay(const datetime day_utc,const datetime &time[],const double &high[],const double &low[],const int total)
  {
   int period_sec=PeriodSeconds();
   for(int k=0; k<3; k++)
     {
      string name=PREFIX+IntegerToString(k)+"_"+IntegerToString((long)day_utc);
      if(!ExtSessions[k].enabled)
         continue;
      //--- session window in broker time; sessions may cross midnight
      int length=ExtSessions[k].end_min-ExtSessions[k].start_min;
      if(length<=0)
         length+=1440;
      datetime start=day_utc+ExtSessions[k].start_min*60+ExtOffsetSec;
      datetime end=start+length*60;
      int first=LowerBound(time,total,start);
      if(first>=total || time[first]>=end)
        {
         ObjectDelete(0,name);
         ObjectDelete(0,name+"_t");
         continue;
        }
      //--- high and low of the bars inside the window
      double hi=high[first];
      double lo=low[first];
      int    j=first;
      for(; j<total && time[j]<end; j++)
        {
         if(high[j]>hi)
            hi=high[j];
         if(low[j]<lo)
            lo=low[j];
        }
      datetime right=MathMin(end,time[j-1]+period_sec);
      string   text=ExtSessions[k].tag+" "+RangeText(hi-lo)+(right<end ? " *" : "");
      DrawBox(name,start,right,hi,lo,ExtSessions[k].clr,text,ExtSessions[k].label_low);
     }
  }
//+------------------------------------------------------------------+
//| True if the session is open at the given UTC time                |
//+------------------------------------------------------------------+
bool IsSessionOpen(const int k,const datetime now_utc)
  {
   int m=(int)((now_utc%86400)/60);
   int a=ExtSessions[k].start_min;
   int b=ExtSessions[k].end_min;
   return(a<b ? (m>=a && m<b) : (m>=a || m<b));
  }
//+------------------------------------------------------------------+
//| Spread and open-sessions panel                                   |
//+------------------------------------------------------------------+
void DrawPanel(const datetime now_utc)
  {
   string name=PREFIX+"panel";
   if(!InpShowPanel)
     {
      ObjectDelete(0,name);
      return;
     }
   string open="";
   for(int k=0; k<3; k++)
      if(ExtSessions[k].enabled && IsSessionOpen(k,now_utc))
         open+=(open=="" ? "" : ", ")+ExtSessions[k].name;
   if(open=="")
      open="none";
   string text=StringFormat("Spread %d pts  |  Open: %s",(int)SymbolInfoInteger(_Symbol,SYMBOL_SPREAD),open);
   if(ObjectFind(0,name)<0)
     {
      ObjectCreate(0,name,OBJ_LABEL,0,0,0);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
     }
   bool right=(InpCorner==CORNER_RIGHT_UPPER || InpCorner==CORNER_RIGHT_LOWER);
   bool lower=(InpCorner==CORNER_LEFT_LOWER || InpCorner==CORNER_RIGHT_LOWER);
   ENUM_ANCHOR_POINT anchor=right ? (lower ? ANCHOR_RIGHT_LOWER : ANCHOR_RIGHT_UPPER)
                                  : (lower ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_CORNER,InpCorner);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,anchor);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,10);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,lower ? 10 : 40);
   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetString(0,name,OBJPROP_FONT,"Consolas");
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,InpFontSize+1);
   ObjectSetInteger(0,name,OBJPROP_COLOR,InpTextColor);
  }
//+------------------------------------------------------------------+
//| Delete all session boxes and labels                              |
//+------------------------------------------------------------------+
void DeleteBoxes()
  {
   for(int k=0; k<3; k++)
      ObjectsDeleteAll(0,PREFIX+IntegerToString(k)+"_");
  }
//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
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
   if(rates_total<2)
      return(0);
   ArraySetAsSeries(time,false);
   ArraySetAsSeries(high,false);
   ArraySetAsSeries(low,false);
   datetime now=time[rates_total-1];
   datetime now_utc=now-ExtOffsetSec;
   datetime today_utc=now_utc-now_utc%86400;
//--- boxes are drawn on H1 and lower timeframes only
   if(PeriodSeconds()>3600)
     {
      DeleteBoxes();
      DrawPanel(now_utc);
      Comment("Session Range and Spread: session boxes are drawn on H1 and lower timeframes.");
      return(rates_total);
     }
//--- full redraw on first run and on every new bar, otherwise update the latest days only
   if(prev_calculated==0 || now!=ExtLastBar)
     {
      if(prev_calculated==0)
         Comment("");
      DeleteBoxes();
      for(int d=InpDays-1; d>=0; d--)
         DrawDay(today_utc-d*86400,time,high,low,rates_total);
      //--- a session that crosses midnight may have started on the day before the first drawn day
      DrawDay(today_utc-InpDays*86400,time,high,low,rates_total);
      ExtLastBar=now;
     }
   else
     {
      DrawDay(today_utc-86400,time,high,low,rates_total);
      DrawDay(today_utc,time,high,low,rates_total);
     }
   DrawPanel(now_utc);
   ChartRedraw();
   return(rates_total);
  }
//+------------------------------------------------------------------+

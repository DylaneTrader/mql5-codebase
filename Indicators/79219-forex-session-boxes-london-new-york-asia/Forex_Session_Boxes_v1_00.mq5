//+------------------------------------------------------------------+
//| Forex Session Boxes London New York Asia         XPro by Xander  |
//| Version 1.0  |  2026-10-25  |  MetaTrader 5                      |
//| Developer: Cristhian Gaibor (Xander)                             |
//| Profile:   https://www.mql5.com/en/users/09151993a               |
//+------------------------------------------------------------------+
// XPro by Xander. Tested code, compiles clean and runs on demo and
// live accounts as it is. Built from more than 10 years of trading
// and coding experience, so you can use it today or take it as the
// base for your own EA or indicator. You will find more tools like
// this one on my profile. If something is not clear, ask in the
// comments and I will answer. Results depend on your settings, your
// broker and your risk management, so test your configuration first.
// Provided as is, use at your own risk.
// Updates and new tools first on my MQL5 channel:
// https://www.mql5.com/en/channels/xander
//+------------------------------------------------------------------+
// CHANGELOG
// v1.0 - 2026-10-25 - Initial release
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Cristhian Gaibor (Xander)"
#property link        "https://www.mql5.com/en/users/09151993a"
#property version     "1.00"
#property description "XPro by Xander. Tested code, compiles clean, ready for demo and live accounts."
#property description "Use it as it is or as the base for your own EA or indicator. 10+ years of experience behind it."
#property description "More tools on my profile. Updates first on my MQL5 channel: mql5.com/en/channels/xander"

#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input string sep0            = "★ Forex Session Boxes";              // ══ XPro by Xander ══
input string sep1            = "══════ SESSIONS ══════";             // ─────────────────────
input int    InpDaysBack     = 10;       // Days to draw back from today
input bool   InpShowAsia     = true;     // Asian session
input int    InpAsiaStart    = 0;        // Asia start hour (server time)
input int    InpAsiaEnd      = 9;        // Asia end hour (server time)
input bool   InpShowLondon   = true;     // London session
input int    InpLondonStart  = 8;        // London start hour (server time)
input int    InpLondonEnd    = 17;       // London end hour (server time)
input bool   InpShowNewYork  = true;     // New York session
input int    InpNYStart      = 13;       // New York start hour (server time)
input int    InpNYEnd        = 22;       // New York end hour (server time)

input string sep2            = "══════ DISPLAY ══════";              // ─────────────────────
input color  InpAsiaColor    = C'28,42,66';     // Asia box color
input color  InpLondonColor  = C'26,56,44';     // London box color
input color  InpNYColor      = C'60,34,60';     // New York box color
input bool   InpFillBoxes    = true;     // Fill the boxes
input bool   InpExtendLines  = true;     // Extend the high and low of each session to the right
input int    InpExtendBars   = 24;       // Bars to extend the lines
input bool   InpShowNames    = true;     // Show the session name inside the box
input bool   InpShowRange    = true;     // Show the range of the session in points
input string InpFont         = "Arial";  // Font
input int    InpFontSize     = 8;        // Font size
input color  InpTextColor    = clrSilver;       // Text color

input string sep3            = "══════ INDICATOR SETTINGS ══════";   // ─────────────────────
input string InpPrefix       = "XP_SES_"; // Object prefix (change it to run two copies)

//+------------------------------------------------------------------+
//| Globals                                                          |
//+------------------------------------------------------------------+
#define XP_NAME "Forex Session Boxes"
datetime XP_lastBuild = 0;

//+------------------------------------------------------------------+
//| Init                                                             |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpDaysBack<1)
     {
      Print("[", XP_NAME, "] Days to draw back must be 1 or more.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   IndicatorSetString(INDICATOR_SHORTNAME,XP_NAME);
   XP_lastBuild=0;
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Deinit: remove only our objects                                  |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0,InpPrefix);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Rebuild once per bar                                             |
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
   if(rates_total<10) return(0);
   datetime lastBar=time[rates_total-1];
   if(lastBar==XP_lastBuild && prev_calculated>0) return(rates_total);
   XP_lastBuild=lastBar;

   ObjectsDeleteAll(0,InpPrefix);
   datetime today=XP_DayStart(TimeCurrent());
   for(int d=0;d<InpDaysBack;d++)
     {
      datetime day=today-(datetime)(d*86400);
      if(InpShowAsia)    XP_DrawSession(day,"ASIA",   InpAsiaStart,  InpAsiaEnd,  InpAsiaColor,  rates_total,time,high,low);
      if(InpShowLondon)  XP_DrawSession(day,"LONDON", InpLondonStart,InpLondonEnd,InpLondonColor,rates_total,time,high,low);
      if(InpShowNewYork) XP_DrawSession(day,"NEW YORK",InpNYStart,   InpNYEnd,    InpNYColor,    rates_total,time,high,low);
     }
   ChartRedraw();
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Midnight of the day that contains t, in server time              |
//+------------------------------------------------------------------+
datetime XP_DayStart(const datetime t)
  {
   MqlDateTime s;
   TimeToStruct(t,s);
   s.hour=0; s.min=0; s.sec=0;
   return(StructToTime(s));
  }

//+------------------------------------------------------------------+
//| One session of one day: box, optional lines and labels           |
//+------------------------------------------------------------------+
void XP_DrawSession(const datetime day,const string name,const int startHour,const int endHour,
                    const color clr,const int rates_total,const datetime &time[],
                    const double &high[],const double &low[])
  {
   datetime from=day+(datetime)(startHour*3600);
   datetime to  =day+(datetime)(endHour*3600);
   if(endHour<=startHour) to=day+(datetime)((endHour+24)*3600);   // crosses midnight
   if(from>=time[rates_total-1]) return;

   double hi=0.0,lo=0.0;
   int    firstIdx=-1,lastIdx=-1;
   for(int i=0;i<rates_total;i++)
     {
      if(time[i]<from) continue;
      if(time[i]>=to) break;
      if(firstIdx<0) { firstIdx=i; hi=high[i]; lo=low[i]; }
      lastIdx=i;
      if(high[i]>hi) hi=high[i];
      if(low[i]<lo)  lo=low[i];
     }
   if(firstIdx<0 || lastIdx<0 || hi<=0.0) return;

   string id=InpPrefix+name+"_"+IntegerToString((long)day);
   StringReplace(id," ","");

   ObjectCreate(0,id,OBJ_RECTANGLE,0,time[firstIdx],hi,time[lastIdx],lo);
   ObjectSetInteger(0,id,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,id,OBJPROP_FILL,InpFillBoxes);
   ObjectSetInteger(0,id,OBJPROP_BACK,true);
   ObjectSetInteger(0,id,OBJPROP_WIDTH,1);
   ObjectSetInteger(0,id,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,id,OBJPROP_HIDDEN,true);

   if(InpExtendLines)
     {
      datetime end=time[lastIdx]+(datetime)(PeriodSeconds()*InpExtendBars);
      XP_Line(id+"_H",time[lastIdx],hi,end,clr);
      XP_Line(id+"_L",time[lastIdx],lo,end,clr);
     }

   if(InpShowNames || InpShowRange)
     {
      double point=SymbolInfoDouble(_Symbol,SYMBOL_POINT);
      string txt="";
      if(InpShowNames) txt=name;
      if(InpShowRange && point>0.0)
        {
         string r=DoubleToString((hi-lo)/point,0)+" pts";
         txt=(txt=="" ? r : txt+"  "+r);
        }
      string lid=id+"_T";
      ObjectCreate(0,lid,OBJ_TEXT,0,time[firstIdx],hi);
      ObjectSetString(0,lid,OBJPROP_TEXT,txt);
      ObjectSetString(0,lid,OBJPROP_FONT,InpFont);
      ObjectSetInteger(0,lid,OBJPROP_FONTSIZE,InpFontSize);
      ObjectSetInteger(0,lid,OBJPROP_COLOR,InpTextColor);
      ObjectSetInteger(0,lid,OBJPROP_ANCHOR,ANCHOR_LEFT_LOWER);
      ObjectSetInteger(0,lid,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,lid,OBJPROP_HIDDEN,true);
     }
  }

//+------------------------------------------------------------------+
//| A short horizontal line                                          |
//+------------------------------------------------------------------+
void XP_Line(const string id,const datetime t1,const double price,const datetime t2,const color clr)
  {
   ObjectCreate(0,id,OBJ_TREND,0,t1,price,t2,price);
   ObjectSetInteger(0,id,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,id,OBJPROP_STYLE,STYLE_DOT);
   ObjectSetInteger(0,id,OBJPROP_WIDTH,1);
   ObjectSetInteger(0,id,OBJPROP_RAY_RIGHT,false);
   ObjectSetInteger(0,id,OBJPROP_RAY_LEFT,false);
   ObjectSetInteger(0,id,OBJPROP_BACK,true);
   ObjectSetInteger(0,id,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,id,OBJPROP_HIDDEN,true);
  }
//+------------------------------------------------------------------+

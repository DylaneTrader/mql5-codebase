//+------------------------------------------------------------------+
//| Candle Timer Countdown                           XPro by Xander  |
//| Version 1.1  |  2026-11-20  |  MetaTrader 5                      |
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
// v1.1 - 2026-11-20 - MN1 fix: the monthly candle now counts down to the
//                     first day of the next month, not a fixed 30 days
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Cristhian Gaibor (Xander)"
#property link        "https://www.mql5.com/en/users/09151993a"
#property version     "1.10"
#property description "XPro by Xander. Tested code, compiles clean, ready for demo and live accounts."
#property description "Use it as it is or as the base for your own EA or indicator. 10+ years of experience behind it."
#property description "More tools on my profile. Updates first on my MQL5 channel: mql5.com/en/channels/xander"

#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//--- enums
enum ENUM_XP_PLACE
  {
   XP_PLACE_PRICE  = 0,  // Next to the current price
   XP_PLACE_CORNER = 1   // Fixed corner of the chart
  };

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input string sep0            = "★ Candle Timer Countdown";           // ══ XPro by Xander ══
input string sep1            = "══════ DISPLAY ══════";              // ─────────────────────
input ENUM_XP_PLACE InpPlace = XP_PLACE_PRICE;   // Where to show the timer
input ENUM_BASE_CORNER InpCorner = CORNER_RIGHT_UPPER; // Corner (when fixed corner is chosen)
input int    InpXOffset      = 10;       // Horizontal offset from the corner (pixels)
input int    InpYOffset      = 30;       // Vertical offset from the corner (pixels)
input int    InpPriceShift   = 2;        // Bars to the right of the last candle (next to price)
input bool   InpShowSpread   = true;     // Show the spread next to the timer
input bool   InpShowSymbol   = false;    // Show symbol and timeframe before the timer
input string InpFont         = "Arial";  // Font
input int    InpFontSize     = 10;       // Font size
input color  InpColor        = clrSilver;      // Text color
input color  InpWarnColor    = clrOrangeRed;   // Text color in the last seconds
input int    InpWarnSeconds  = 10;       // Last seconds that change the color (0 = off)

input string sep2            = "══════ ALERTS ══════";               // ─────────────────────
input int    InpAlertSeconds = 0;        // Alert this many seconds before the close (0 = off)
input bool   InpAlertPopup   = false;    // Pop-up alert
input bool   InpAlertSound   = false;    // Sound alert
input string InpAlertSoundFile = "alert.wav"; // Sound file

input string sep3            = "══════ INDICATOR SETTINGS ══════";   // ─────────────────────
input string InpPrefix       = "XP_CTC_"; // Object prefix (change it to run two copies)

//+------------------------------------------------------------------+
//| Globals                                                          |
//+------------------------------------------------------------------+
#define XP_NAME "Candle Timer Countdown"
string   XP_obj;
datetime XP_alertedBar = 0;

//+------------------------------------------------------------------+
//| Init                                                             |
//+------------------------------------------------------------------+
int OnInit()
  {
   XP_obj=InpPrefix+"timer";
   XP_CreateObject();
   EventSetMillisecondTimer(500);
   IndicatorSetString(INDICATOR_SHORTNAME,XP_NAME);
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Deinit                                                           |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0,InpPrefix);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| The buffers are empty, everything happens on the timer           |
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
   XP_Update();
   return(rates_total);
  }

void OnTimer() { XP_Update(); }

//+------------------------------------------------------------------+
//| One object, created once, moved and rewritten every half second  |
//+------------------------------------------------------------------+
void XP_CreateObject()
  {
   ObjectsDeleteAll(0,InpPrefix);
   if(InpPlace==XP_PLACE_CORNER)
     {
      ObjectCreate(0,XP_obj,OBJ_LABEL,0,0,0);
      ObjectSetInteger(0,XP_obj,OBJPROP_CORNER,InpCorner);
      ObjectSetInteger(0,XP_obj,OBJPROP_XDISTANCE,InpXOffset);
      ObjectSetInteger(0,XP_obj,OBJPROP_YDISTANCE,InpYOffset);
      ENUM_ANCHOR_POINT a=ANCHOR_LEFT_UPPER;
      if(InpCorner==CORNER_RIGHT_UPPER) a=ANCHOR_RIGHT_UPPER;
      if(InpCorner==CORNER_LEFT_LOWER)  a=ANCHOR_LEFT_LOWER;
      if(InpCorner==CORNER_RIGHT_LOWER) a=ANCHOR_RIGHT_LOWER;
      ObjectSetInteger(0,XP_obj,OBJPROP_ANCHOR,a);
     }
   else
     {
      ObjectCreate(0,XP_obj,OBJ_TEXT,0,TimeCurrent(),SymbolInfoDouble(_Symbol,SYMBOL_BID));
      ObjectSetInteger(0,XP_obj,OBJPROP_ANCHOR,ANCHOR_LEFT);
     }
   ObjectSetString(0,XP_obj,OBJPROP_FONT,InpFont);
   ObjectSetInteger(0,XP_obj,OBJPROP_FONTSIZE,InpFontSize);
   ObjectSetInteger(0,XP_obj,OBJPROP_COLOR,InpColor);
   ObjectSetInteger(0,XP_obj,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,XP_obj,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,XP_obj,OBJPROP_BACK,false);
  }

//+------------------------------------------------------------------+
//| Seconds left, text, position, color, alert                       |
//+------------------------------------------------------------------+
void XP_Update()
  {
   datetime barOpen=iTime(_Symbol,_Period,0);
   if(barOpen==0) return;
   int period=PeriodSeconds();
   datetime barClose=XP_BarClose(barOpen);  // real close time, MN1 has no fixed length
   long span=(long)(barClose-barOpen);
   datetime now=TimeTradeServer();          // moves with the clock even without ticks
   long left=(long)(barClose-now);
   if(left<0) left=0;
   if(left>span) left=span;

   string txt=XP_Format(left);
   if(InpShowSpread)
     {
      long sp=SymbolInfoInteger(_Symbol,SYMBOL_SPREAD);
      txt+="  |  "+IntegerToString(sp);
     }
   if(InpShowSymbol) txt=_Symbol+" "+XP_TF()+"  "+txt;

   ObjectSetString(0,XP_obj,OBJPROP_TEXT,txt);
   bool warn=(InpWarnSeconds>0 && left<=InpWarnSeconds);
   ObjectSetInteger(0,XP_obj,OBJPROP_COLOR,(warn ? InpWarnColor : InpColor));

   if(InpPlace==XP_PLACE_PRICE)
     {
      datetime t=barOpen+(datetime)(period*InpPriceShift);
      double   p=SymbolInfoDouble(_Symbol,SYMBOL_BID);
      ObjectSetInteger(0,XP_obj,OBJPROP_TIME,0,t);
      ObjectSetDouble(0,XP_obj,OBJPROP_PRICE,0,p);
     }

   if(InpAlertSeconds>0 && left<=InpAlertSeconds && XP_alertedBar!=barOpen)
     {
      XP_alertedBar=barOpen;
      string msg=StringFormat("[%s] %s %s closes in %d seconds",XP_NAME,_Symbol,XP_TF(),(int)left);
      if(InpAlertPopup) Alert(msg);
      if(InpAlertSound) PlaySound(InpAlertSoundFile);
     }
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Close time of the current candle. PeriodSeconds() gives a fixed  |
//| 30 days for MN1, so the monthly close is taken from the calendar |
//+------------------------------------------------------------------+
datetime XP_BarClose(const datetime barOpen)
  {
   if(_Period!=PERIOD_MN1) return(barOpen+(datetime)PeriodSeconds());
   MqlDateTime dt;
   TimeToStruct(barOpen,dt);
   dt.mon++;
   if(dt.mon>12) { dt.mon=1; dt.year++; }
   dt.day=1; dt.hour=0; dt.min=0; dt.sec=0;
   return(StructToTime(dt));
  }

//+------------------------------------------------------------------+
//| 00:00 for intraday, HH:MM:SS from H1, Dd HH:MM for D1 and above  |
//+------------------------------------------------------------------+
string XP_Format(const long secs)
  {
   long d=secs/86400, h=(secs%86400)/3600, m=(secs%3600)/60, s=secs%60;
   if(d>0)             return(StringFormat("%dd %02d:%02d",(int)d,(int)h,(int)m));
   if(PeriodSeconds()>=3600) return(StringFormat("%02d:%02d:%02d",(int)h,(int)m,(int)s));
   return(StringFormat("%02d:%02d",(int)(h*60+m),(int)s));
  }

//+------------------------------------------------------------------+
//| Timeframe as text without the PERIOD_ prefix                     |
//+------------------------------------------------------------------+
string XP_TF()
  {
   string s=EnumToString(_Period);
   StringReplace(s,"PERIOD_","");
   return(s);
  }
//+------------------------------------------------------------------+

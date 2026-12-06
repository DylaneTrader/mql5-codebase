//+------------------------------------------------------------------+
//| Opening Range Breakout Box.mq5 - XPro by Xander                  |
//| Version 1.00 - 2026.11.12 - MetaTrader 5                         |
//| Developer: Cristhian Gaibor (Xander)                             |
//| Profile: https://www.mql5.com/en/users/09151993a                 |
//+------------------------------------------------------------------+
// XPro by Xander. Tested code, compiles clean and runs on demo and live
// accounts as it is. Built from more than 10 years of trading and coding
// experience, so you can use it today or take it as the base for your own
// EA or indicator. You will find more tools like this one on my profile.
// If something is not clear, ask in the comments and I will answer.
// Results depend on your settings, your broker and your risk management,
// so test your configuration first. Provided as is, use at your own risk.
// Updates and new tools first on my MQL5 channel:
// https://www.mql5.com/en/channels/xander
//
// CHANGELOG
// 1.00 (2026.11.12) First release: opening range box for up to three
//                   sessions, breakout levels, two targets by range
//                   height, arrows and alerts on the closed candle.
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Cristhian Gaibor (Xander)"
#property link      "https://www.mql5.com/en/users/09151993a"
#property version   "1.00"
#property description "XPro by Xander. Tested code, compiles clean, ready for demo and live accounts."
#property description "Use it as it is or as the base for your own EA or indicator. 10+ years of experience behind it."
#property description "More tools on my profile. Updates first on my MQL5 channel: mql5.com/en/channels/xander"

#property indicator_chart_window
#property indicator_buffers 4
#property indicator_plots   4

#property indicator_label1  "Range high"
#property indicator_type1   DRAW_NONE

#property indicator_label2  "Range low"
#property indicator_type2   DRAW_NONE

#property indicator_label3  "Breakout up"
#property indicator_type3   DRAW_ARROW
#property indicator_color3  clrLimeGreen
#property indicator_width3  2

#property indicator_label4  "Breakout down"
#property indicator_type4   DRAW_ARROW
#property indicator_color4  clrTomato
#property indicator_width4  2

//--- inputs
input string InpBrand         = "★ Opening Range Breakout Box";        // ══ XPro by Xander ══
input string InpSecRange      = "══════ OPENING RANGE ══════";         // ------------------------------
input int    InpRangeMinutes  = 30;                                    // Range length (minutes)
input int    InpExtendMinutes = 240;                                   // Levels stay active after the range (minutes)
input int    InpDaysBack      = 10;                                    // Days of history to draw
input string InpSecSessions   = "══════ SESSIONS (SERVER TIME) ══════"; // ------------------------------
input bool   InpS1On          = true;                                  // Session 1 on
input string InpS1Name        = "London";                              // Session 1 name
input string InpS1Start       = "10:00";                               // Session 1 start (HH:MM, server time)
input color  InpS1Color       = clrSteelBlue;                          // Session 1 colour
input bool   InpS2On          = true;                                  // Session 2 on
input string InpS2Name        = "New York";                            // Session 2 name
input string InpS2Start       = "16:30";                               // Session 2 start (HH:MM, server time)
input color  InpS2Color       = clrDarkOrange;                         // Session 2 colour
input bool   InpS3On          = false;                                 // Session 3 on
input string InpS3Name        = "Asia";                                // Session 3 name
input string InpS3Start       = "02:00";                               // Session 3 start (HH:MM, server time)
input color  InpS3Color       = clrMediumPurple;                       // Session 3 colour
input string InpSecLevels     = "══════ LEVELS ══════";                // ------------------------------
input int    InpBufferPoints  = 0;                                     // Breakout buffer beyond the range (points)
input bool   InpShowTargets   = true;                                  // Show target lines
input double InpTarget1       = 1.0;                                   // Target 1 (multiples of the range height)
input double InpTarget2       = 2.0;                                   // Target 2 (multiples of the range height)
input bool   InpFillBox       = true;                                  // Fill the range box
input bool   InpShowLabels    = true;                                  // Show text labels
input string InpSecAlerts     = "══════ SIGNALS AND ALERTS ══════";    // ------------------------------
input bool   InpShowArrows    = true;                                  // Arrow on the candle that closes outside the range
input bool   InpAlertPopup    = true;                                  // Popup alert on the breakout candle close
input bool   InpAlertPush     = false;                                 // Push notification to the phone
input bool   InpAlertSound    = false;                                 // Play a sound
input string InpSoundFile     = "alert.wav";                           // Sound file

#define XP_NAME     "Opening Range Breakout Box"
#define XP_PREFIX   "XPORB_"
#define XP_SESSIONS 3
#define XP_DAY      86400

//--- one opening range being tracked
struct XP_Session
  {
   bool              on;          // session enabled in the inputs
   string            name;        // name shown in labels and alerts
   int               startMin;    // start, minutes from midnight (server time)
   color             clr;         // colour of box and lines
   datetime          start;       // start time of the range being tracked
   double            hi;          // range high
   double            lo;          // range low
   bool              hasRange;    // at least one candle inside the window
   bool              skip;        // window only partly loaded, not drawn
   bool              levelsDrawn; // breakout and target lines already drawn
   bool              brokeUp;     // a candle already closed above the range
   bool              brokeDn;     // a candle already closed below the range
  };

//--- buffers
double XP_RangeHigh[];
double XP_RangeLow[];
double XP_UpArrow[];
double XP_DnArrow[];

//--- globals
XP_Session XP_s[XP_SESSIONS];
int        XP_rangeSec  = 0;
int        XP_extendSec = 0;
bool       XP_tfOk      = true;

//+------------------------------------------------------------------+
//| Reads HH:MM into minutes from midnight                           |
//+------------------------------------------------------------------+
bool XP_ParseTime(const string text, int &minutes)
  {
   string parts[];
   if(StringSplit(text, StringGetCharacter(":", 0), parts) != 2)
      return(false);
   int h = (int)StringToInteger(parts[0]);
   int m = (int)StringToInteger(parts[1]);
   if(h < 0 || h > 23 || m < 0 || m > 59)
      return(false);
   minutes = h * 60 + m;
   return(true);
  }

//+------------------------------------------------------------------+
//| Clears the tracking state of one session                         |
//+------------------------------------------------------------------+
void XP_ResetSession(const int s)
  {
   XP_s[s].start       = 0;
   XP_s[s].hi          = 0.0;
   XP_s[s].lo          = 0.0;
   XP_s[s].hasRange    = false;
   XP_s[s].skip        = false;
   XP_s[s].levelsDrawn = false;
   XP_s[s].brokeUp     = false;
   XP_s[s].brokeDn     = false;
  }

//+------------------------------------------------------------------+
//| Object name: prefix + session + start time + tag                 |
//+------------------------------------------------------------------+
string XP_ObjName(const int s, const string tag)
  {
   return(XP_PREFIX + IntegerToString(s) + "_" + IntegerToString((long)XP_s[s].start) + "_" + tag);
  }

//+------------------------------------------------------------------+
//| Creates or moves a rectangle                                     |
//+------------------------------------------------------------------+
void XP_SetRect(const string name, const datetime t1, const double p1,
                const datetime t2, const double p2, const color clr)
  {
   if(ObjectFind(0, name) < 0)
     {
      if(!ObjectCreate(0, name, OBJ_RECTANGLE, 0, t1, p1, t2, p2))
         return;
      ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, name, OBJPROP_FILL, InpFillBox);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   ObjectMove(0, name, 0, t1, p1);
   ObjectMove(0, name, 1, t2, p2);
  }

//+------------------------------------------------------------------+
//| Creates or moves a horizontal segment                            |
//+------------------------------------------------------------------+
void XP_SetLine(const string name, const datetime t1, const datetime t2,
                const double price, const color clr, const ENUM_LINE_STYLE style)
  {
   if(ObjectFind(0, name) < 0)
     {
      if(!ObjectCreate(0, name, OBJ_TREND, 0, t1, price, t2, price))
         return;
      ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, name, OBJPROP_STYLE, style);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
      ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
      ObjectSetInteger(0, name, OBJPROP_RAY_LEFT, false);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   ObjectMove(0, name, 0, t1, price);
   ObjectMove(0, name, 1, t2, price);
  }

//+------------------------------------------------------------------+
//| Creates or moves a text label                                    |
//+------------------------------------------------------------------+
void XP_SetText(const string name, const datetime t, const double price,
                const string text, const color clr, const ENUM_ANCHOR_POINT anchor)
  {
   if(!InpShowLabels)
      return;
   if(ObjectFind(0, name) < 0)
     {
      if(!ObjectCreate(0, name, OBJ_TEXT, 0, t, price))
         return;
      ObjectSetString(0, name, OBJPROP_FONT, "Arial");
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 8);
      ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectMove(0, name, 0, t, price);
  }

//+------------------------------------------------------------------+
//| Box of the opening range, it grows while the window is open      |
//+------------------------------------------------------------------+
void XP_DrawBox(const int s)
  {
   datetime t1 = XP_s[s].start;
   datetime t2 = XP_s[s].start + XP_rangeSec;
   XP_SetRect(XP_ObjName(s, "BOX"), t1, XP_s[s].hi, t2, XP_s[s].lo, XP_s[s].clr);
   XP_SetText(XP_ObjName(s, "NAME"), t1, XP_s[s].hi, XP_s[s].name + " range",
              XP_s[s].clr, ANCHOR_LEFT_LOWER);
  }

//+------------------------------------------------------------------+
//| Breakout levels and targets, drawn once the range is complete    |
//+------------------------------------------------------------------+
void XP_DrawLevels(const int s)
  {
   datetime t1     = XP_s[s].start + XP_rangeSec;
   datetime t2     = t1 + XP_extendSec;
   double   height = XP_s[s].hi - XP_s[s].lo;
   double   upLvl  = XP_s[s].hi + InpBufferPoints * _Point;
   double   dnLvl  = XP_s[s].lo - InpBufferPoints * _Point;
   color    clr    = XP_s[s].clr;

   XP_SetLine(XP_ObjName(s, "UP"), t1, t2, upLvl, clr, STYLE_SOLID);
   XP_SetLine(XP_ObjName(s, "DN"), t1, t2, dnLvl, clr, STYLE_SOLID);
   XP_SetText(XP_ObjName(s, "UPT"), t2, upLvl, "Break high " + DoubleToString(upLvl, _Digits),
              clr, ANCHOR_RIGHT_LOWER);
   XP_SetText(XP_ObjName(s, "DNT"), t2, dnLvl, "Break low " + DoubleToString(dnLvl, _Digits),
              clr, ANCHOR_RIGHT_UPPER);

   if(!InpShowTargets || height <= 0.0)
      return;

   if(InpTarget1 > 0.0)
     {
      double up1 = XP_s[s].hi + InpTarget1 * height;
      double dn1 = XP_s[s].lo - InpTarget1 * height;
      string txt = "Target " + DoubleToString(InpTarget1, 1) + "x";
      XP_SetLine(XP_ObjName(s, "T1U"), t1, t2, up1, clr, STYLE_DOT);
      XP_SetLine(XP_ObjName(s, "T1D"), t1, t2, dn1, clr, STYLE_DOT);
      XP_SetText(XP_ObjName(s, "T1UT"), t2, up1, txt, clr, ANCHOR_RIGHT_LOWER);
      XP_SetText(XP_ObjName(s, "T1DT"), t2, dn1, txt, clr, ANCHOR_RIGHT_UPPER);
     }
   if(InpTarget2 > 0.0)
     {
      double up2 = XP_s[s].hi + InpTarget2 * height;
      double dn2 = XP_s[s].lo - InpTarget2 * height;
      string txt = "Target " + DoubleToString(InpTarget2, 1) + "x";
      XP_SetLine(XP_ObjName(s, "T2U"), t1, t2, up2, clr, STYLE_DOT);
      XP_SetLine(XP_ObjName(s, "T2D"), t1, t2, dn2, clr, STYLE_DOT);
      XP_SetText(XP_ObjName(s, "T2UT"), t2, up2, txt, clr, ANCHOR_RIGHT_LOWER);
      XP_SetText(XP_ObjName(s, "T2DT"), t2, dn2, txt, clr, ANCHOR_RIGHT_UPPER);
     }
  }

//+------------------------------------------------------------------+
//| Removes the objects of ranges older than the days to draw        |
//+------------------------------------------------------------------+
void XP_Cleanup(const datetime now)
  {
   long limit = (long)now - (long)(InpDaysBack + 1) * XP_DAY;
   for(int k = ObjectsTotal(0, 0, -1) - 1; k >= 0; k--)
     {
      string name = ObjectName(0, k, 0, -1);
      if(StringFind(name, XP_PREFIX) != 0)
         continue;
      string parts[];
      if(StringSplit(name, StringGetCharacter("_", 0), parts) < 4)
         continue;
      if(StringToInteger(parts[2]) < limit)
         ObjectDelete(0, name);
     }
  }

//+------------------------------------------------------------------+
//| Sends the alerts chosen in the inputs                            |
//+------------------------------------------------------------------+
void XP_Notify(const int s, const bool isUp, const double closePrice, const datetime barTime)
  {
   string msg = StringFormat("[%s] %s %s: %s opening range broken %s on the closed candle of %s. Close %s, range %s to %s",
                             XP_NAME, _Symbol, EnumToString((ENUM_TIMEFRAMES)_Period),
                             XP_s[s].name, isUp ? "UP" : "DOWN",
                             TimeToString(barTime, TIME_DATE | TIME_MINUTES),
                             DoubleToString(closePrice, _Digits),
                             DoubleToString(XP_s[s].lo, _Digits),
                             DoubleToString(XP_s[s].hi, _Digits));
   if(InpAlertPopup)
      Alert(msg);
   else
      Print(msg);
   if(InpAlertPush)
      SendNotification(msg);
   if(InpAlertSound)
      PlaySound(InpSoundFile);
  }

//+------------------------------------------------------------------+
//| Init                                                             |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpRangeMinutes < 1 || InpRangeMinutes > 1440 || InpExtendMinutes < 0 ||
      InpDaysBack < 1 || InpBufferPoints < 0 || InpTarget1 < 0.0 || InpTarget2 < 0.0)
     {
      Print("[", XP_NAME, "] Wrong inputs: range 1 to 1440 minutes, active minutes 0 or more, days 1 or more, buffer and targets 0 or more.");
      return(INIT_PARAMETERS_INCORRECT);
     }

   XP_s[0].on   = InpS1On;
   XP_s[0].name = InpS1Name;
   XP_s[0].clr  = InpS1Color;
   XP_s[1].on   = InpS2On;
   XP_s[1].name = InpS2Name;
   XP_s[1].clr  = InpS2Color;
   XP_s[2].on   = InpS3On;
   XP_s[2].name = InpS3Name;
   XP_s[2].clr  = InpS3Color;

   string starts[XP_SESSIONS];
   starts[0] = InpS1Start;
   starts[1] = InpS2Start;
   starts[2] = InpS3Start;
   for(int s = 0; s < XP_SESSIONS; s++)
     {
      XP_s[s].startMin = 0;
      XP_ResetSession(s);
      if(!XP_s[s].on)
         continue;
      int minutes = 0;
      if(!XP_ParseTime(starts[s], minutes))
        {
         Print("[", XP_NAME, "] Wrong start time for session ", s + 1, ": ", starts[s], ". Use HH:MM, for example 16:30.");
         return(INIT_PARAMETERS_INCORRECT);
        }
      XP_s[s].startMin = minutes;
     }

   XP_rangeSec  = InpRangeMinutes * 60;
   XP_extendSec = InpExtendMinutes * 60;

   //--- the range is built from candles that open inside the window
   XP_tfOk = (PeriodSeconds() <= XP_rangeSec);
   if(!XP_tfOk)
      Print("[", XP_NAME, "] The chart timeframe is longer than the range (", InpRangeMinutes,
            " minutes). Use a lower timeframe. Nothing is drawn on this chart.");

   SetIndexBuffer(0, XP_RangeHigh, INDICATOR_DATA);
   SetIndexBuffer(1, XP_RangeLow,  INDICATOR_DATA);
   SetIndexBuffer(2, XP_UpArrow,   INDICATOR_DATA);
   SetIndexBuffer(3, XP_DnArrow,   INDICATOR_DATA);

   ArraySetAsSeries(XP_RangeHigh, false);
   ArraySetAsSeries(XP_RangeLow,  false);
   ArraySetAsSeries(XP_UpArrow,   false);
   ArraySetAsSeries(XP_DnArrow,   false);

   for(int p = 0; p < 4; p++)
      PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetInteger(2, PLOT_ARROW, 233);
   PlotIndexSetInteger(3, PLOT_ARROW, 234);
   PlotIndexSetInteger(2, PLOT_ARROW_SHIFT, 12);
   PlotIndexSetInteger(3, PLOT_ARROW_SHIFT, -12);

   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);
   IndicatorSetString(INDICATOR_SHORTNAME, StringFormat("%s (%d min)", XP_NAME, InpRangeMinutes));
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Deinit                                                           |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, XP_PREFIX);
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Calculation                                                      |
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
   if(rates_total < 3)
      return(0);

   ArraySetAsSeries(time,  false);
   ArraySetAsSeries(high,  false);
   ArraySetAsSeries(low,   false);
   ArraySetAsSeries(close, false);

   bool fullRun = (prev_calculated <= 0 || prev_calculated > rates_total);
   int  start   = prev_calculated - 1;

   if(fullRun)
     {
      ArrayInitialize(XP_RangeHigh, EMPTY_VALUE);
      ArrayInitialize(XP_RangeLow,  EMPTY_VALUE);
      ArrayInitialize(XP_UpArrow,   EMPTY_VALUE);
      ArrayInitialize(XP_DnArrow,   EMPTY_VALUE);
      ObjectsDeleteAll(0, XP_PREFIX);
      for(int s = 0; s < XP_SESSIONS; s++)
         XP_ResetSession(s);

      //--- only the last days are processed
      long lastTime = (long)time[rates_total - 1];
      long cutoff   = lastTime - (lastTime % XP_DAY) - (long)InpDaysBack * XP_DAY;
      start = 0;
      while(start < rates_total - 1 && (long)time[start] < cutoff)
         start++;
     }
   if(!XP_tfOk)
      return(rates_total);
   if(start < 0)
      start = 0;

   for(int i = start; i < rates_total; i++)
     {
      long     t         = (long)time[i];
      bool     closedBar = (i < rates_total - 1);
      double   bufHigh   = EMPTY_VALUE;
      double   bufLow    = EMPTY_VALUE;
      datetime bestStart = 0;

      XP_UpArrow[i] = EMPTY_VALUE;
      XP_DnArrow[i] = EMPTY_VALUE;

      for(int s = 0; s < XP_SESSIONS; s++)
        {
         if(!XP_s[s].on)
            continue;

         //--- most recent start of this session at or before the candle
         long sessStart = t - (t % XP_DAY) + (long)XP_s[s].startMin * 60;
         if(t < sessStart)
            sessStart -= XP_DAY;

         if((datetime)sessStart != XP_s[s].start)
           {
            XP_ResetSession(s);
            XP_s[s].start = (datetime)sessStart;
            //--- window already running before the first candle processed
            XP_s[s].skip  = (i > 0 && (long)time[i - 1] >= sessStart);
            if(!fullRun)
               XP_Cleanup(time[i]);
           }
         if(XP_s[s].skip)
            continue;

         //--- inside the window: the range grows
         if(t < sessStart + XP_rangeSec)
           {
            if(!XP_s[s].hasRange)
              {
               XP_s[s].hi       = high[i];
               XP_s[s].lo       = low[i];
               XP_s[s].hasRange = true;
              }
            else
              {
               if(high[i] > XP_s[s].hi)
                  XP_s[s].hi = high[i];
               if(low[i] < XP_s[s].lo)
                  XP_s[s].lo = low[i];
              }
            XP_DrawBox(s);
            continue;
           }

         //--- after the window: levels stay active for the minutes set
         if(!XP_s[s].hasRange)
            continue;
         if(t >= sessStart + XP_rangeSec + XP_extendSec)
            continue;

         if(!XP_s[s].levelsDrawn)
           {
            XP_DrawLevels(s);
            XP_s[s].levelsDrawn = true;
           }
         if(XP_s[s].start > bestStart)
           {
            bestStart = XP_s[s].start;
            bufHigh   = XP_s[s].hi;
            bufLow    = XP_s[s].lo;
           }

         //--- breakout: first closed candle beyond each side, once per side
         if(!closedBar)
            continue;
         double upLvl = XP_s[s].hi + InpBufferPoints * _Point;
         double dnLvl = XP_s[s].lo - InpBufferPoints * _Point;
         bool   live  = (!fullRun && i == rates_total - 2);
         if(!XP_s[s].brokeUp && close[i] > upLvl)
           {
            XP_s[s].brokeUp = true;
            if(InpShowArrows)
               XP_UpArrow[i] = low[i];
            if(live && (InpAlertPopup || InpAlertPush || InpAlertSound))
               XP_Notify(s, true, close[i], time[i]);
           }
         if(!XP_s[s].brokeDn && close[i] < dnLvl)
           {
            XP_s[s].brokeDn = true;
            if(InpShowArrows)
               XP_DnArrow[i] = high[i];
            if(live && (InpAlertPopup || InpAlertPush || InpAlertSound))
               XP_Notify(s, false, close[i], time[i]);
           }
        }

      XP_RangeHigh[i] = bufHigh;
      XP_RangeLow[i]  = bufLow;
     }

   ChartRedraw(0);
   return(rates_total);
  }
//+------------------------------------------------------------------+

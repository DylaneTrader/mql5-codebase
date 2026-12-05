//+------------------------------------------------------------------+
//| PDH PDL Sweep Levels                             XPro by Xander  |
//| Version 1.0  |  2026-11-20  |  MetaTrader 5                      |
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
// v1.0 - 2026-11-20 - Initial release
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Cristhian Gaibor (Xander)"
#property link        "https://www.mql5.com/en/users/09151993a"
#property version     "1.00"
#property description "XPro by Xander. Tested code, compiles clean, ready for demo and live accounts."
#property description "Use it as it is or as the base for your own EA or indicator. 10+ years of experience behind it."
#property description "More tools on my profile. Updates first on my MQL5 channel: mql5.com/en/channels/xander"

#property indicator_chart_window
#property indicator_buffers 6
#property indicator_plots   6

#property indicator_label1  "Previous day high"
#property indicator_type1   DRAW_NONE
#property indicator_label2  "Previous day low"
#property indicator_type2   DRAW_NONE
#property indicator_label3  "Previous week high"
#property indicator_type3   DRAW_NONE
#property indicator_label4  "Previous week low"
#property indicator_type4   DRAW_NONE

#property indicator_label5  "Sweep of the low (bullish)"
#property indicator_type5   DRAW_ARROW
#property indicator_color5  clrLimeGreen
#property indicator_width5  2

#property indicator_label6  "Sweep of the high (bearish)"
#property indicator_type6   DRAW_ARROW
#property indicator_color6  clrTomato
#property indicator_width6  2

//--- inputs
input string InpBrand        = "★ PDH PDL Sweep Levels";              // ══ XPro by Xander ══
input string InpSecLevels    = "══════ LEVELS ══════";                // ------------------------------
input bool   InpShowDay      = true;                                  // Previous day high and low
input bool   InpShowWeek     = true;                                  // Previous week high and low
input bool   InpShowOpens    = true;                                  // Today open and this week open
input int    InpExtendBars   = 10;                                    // Bars the lines extend to the right
input color  InpDayColor     = clrDodgerBlue;                         // Previous day colour
input color  InpWeekColor    = clrOrange;                             // Previous week colour
input color  InpOpenColor    = clrSilver;                             // Opens colour
input bool   InpShowLabels   = true;                                  // Show text labels
input string InpSecSweeps    = "══════ SWEEPS ══════";                // ------------------------------
input bool   InpSweepDay     = true;                                  // Mark sweeps of the previous day high and low
input bool   InpSweepWeek    = true;                                  // Mark sweeps of the previous week high and low
input int    InpBufferPoints = 0;                                     // Minimum poke beyond the level (points)
input string InpSecAlerts    = "══════ ALERTS ══════";                // ------------------------------
input bool   InpAlertPopup   = false;                                 // Popup on a sweep (closed candle)
input bool   InpAlertPush    = false;                                 // Push notification to the phone
input bool   InpAlertSound   = false;                                 // Play a sound
input string InpSoundFile    = "alert.wav";                           // Sound file

#define XP_NAME   "PDH PDL Sweep Levels"
#define XP_PREFIX "XPPDH_"

//--- buffers
double XP_PDH[];
double XP_PDL[];
double XP_PWH[];
double XP_PWL[];
double XP_Up[];
double XP_Dn[];

//--- globals
datetime XP_lastAlertBar = 0;

//+------------------------------------------------------------------+
//| Init                                                             |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpExtendBars < 0 || InpBufferPoints < 0)
     {
      Print("[", XP_NAME, "] Extension and buffer cannot be negative.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   SetIndexBuffer(0, XP_PDH, INDICATOR_DATA);
   SetIndexBuffer(1, XP_PDL, INDICATOR_DATA);
   SetIndexBuffer(2, XP_PWH, INDICATOR_DATA);
   SetIndexBuffer(3, XP_PWL, INDICATOR_DATA);
   SetIndexBuffer(4, XP_Up,  INDICATOR_DATA);
   SetIndexBuffer(5, XP_Dn,  INDICATOR_DATA);
   for(int b = 0; b < 6; b++)
      PlotIndexSetDouble(b, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetInteger(4, PLOT_ARROW, 233);
   PlotIndexSetInteger(5, PLOT_ARROW, 234);
   IndicatorSetString(INDICATOR_SHORTNAME, XP_NAME);
   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);
   if(PeriodSeconds() >= PeriodSeconds(PERIOD_D1))
      Print("[", XP_NAME, "] Use a timeframe below D1 to see the levels during the day.");
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Deinit: remove only our own objects                              |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, XP_PREFIX);
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| High and low of the previous D1 or W1 bar for a chart bar time.  |
//| Returns false while that history is not loaded yet.              |
//+------------------------------------------------------------------+
bool XP_Prev(const ENUM_TIMEFRAMES tf, const datetime t, double &hi, double &lo)
  {
   int shift = iBarShift(_Symbol, tf, t, false);
   if(shift < 0)
      return(false);
   hi = iHigh(_Symbol, tf, shift + 1);
   lo = iLow(_Symbol, tf, shift + 1);
   return(hi > 0.0 && lo > 0.0);
  }

//+------------------------------------------------------------------+
//| Main calculation                                                 |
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
   if(rates_total < 3 || PeriodSeconds() >= PeriodSeconds(PERIOD_D1))
      return(rates_total);

   int from = (prev_calculated > 1 ? prev_calculated - 1 : 0);
   double buf = InpBufferPoints * _Point;

   for(int i = from; i < rates_total; i++)
     {
      double dh, dl, wh, wl;
      bool okD = XP_Prev(PERIOD_D1, time[i], dh, dl);
      bool okW = XP_Prev(PERIOD_W1, time[i], wh, wl);
      if(!okD || !okW)
        {
         //--- higher timeframe history still loading, try again on the next call
         if(i >= rates_total - 2)
            return(prev_calculated > 0 ? i : 0);
         XP_PDH[i] = EMPTY_VALUE;
         XP_PDL[i] = EMPTY_VALUE;
         XP_PWH[i] = EMPTY_VALUE;
         XP_PWL[i] = EMPTY_VALUE;
         XP_Up[i]  = EMPTY_VALUE;
         XP_Dn[i]  = EMPTY_VALUE;
         continue;
        }
      XP_PDH[i] = dh;
      XP_PDL[i] = dl;
      XP_PWH[i] = wh;
      XP_PWL[i] = wl;
      XP_Up[i]  = EMPTY_VALUE;
      XP_Dn[i]  = EMPTY_VALUE;

      //--- sweeps only on closed candles: poke beyond the level, close back inside
      if(i > rates_total - 2)
         continue;
      bool sweepLow  = (InpSweepDay  && low[i]  < dl - buf && close[i] > dl) ||
                       (InpSweepWeek && low[i]  < wl - buf && close[i] > wl);
      bool sweepHigh = (InpSweepDay  && high[i] > dh + buf && close[i] < dh) ||
                       (InpSweepWeek && high[i] > wh + buf && close[i] < wh);
      if(sweepLow)
         XP_Up[i] = low[i] - 10 * _Point;
      if(sweepHigh)
         XP_Dn[i] = high[i] + 10 * _Point;

      //--- alert for the candle that just closed, once
      if(prev_calculated > 0 && i == rates_total - 2 && (sweepLow || sweepHigh) && XP_lastAlertBar != time[i])
        {
         XP_lastAlertBar = time[i];
         XP_Notify(sweepLow ? "low swept, close back above" : "high swept, close back below", close[i]);
        }
     }

   if(prev_calculated == 0 || rates_total != prev_calculated)
      XP_Draw(rates_total, time);
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Lines for the current day and week                               |
//+------------------------------------------------------------------+
void XP_Draw(const int total, const datetime &time[])
  {
   ObjectsDeleteAll(0, XP_PREFIX);
   int i = total - 1;
   datetime dayStart  = iTime(_Symbol, PERIOD_D1, 0);
   datetime weekStart = iTime(_Symbol, PERIOD_W1, 0);
   datetime t2 = time[i] + (datetime)(PeriodSeconds() * InpExtendBars);
   if(dayStart == 0 || weekStart == 0)
      return;

   if(InpShowDay && XP_PDH[i] != EMPTY_VALUE)
     {
      XP_Line("pdh", dayStart, t2, XP_PDH[i], InpDayColor, STYLE_SOLID, "PDH");
      XP_Line("pdl", dayStart, t2, XP_PDL[i], InpDayColor, STYLE_SOLID, "PDL");
     }
   if(InpShowWeek && XP_PWH[i] != EMPTY_VALUE)
     {
      XP_Line("pwh", weekStart, t2, XP_PWH[i], InpWeekColor, STYLE_DASH, "PWH");
      XP_Line("pwl", weekStart, t2, XP_PWL[i], InpWeekColor, STYLE_DASH, "PWL");
     }
   if(InpShowOpens)
     {
      double dOpen = iOpen(_Symbol, PERIOD_D1, 0);
      double wOpen = iOpen(_Symbol, PERIOD_W1, 0);
      if(dOpen > 0.0) XP_Line("dop", dayStart,  t2, dOpen, InpOpenColor, STYLE_DOT, "Day open");
      if(wOpen > 0.0) XP_Line("wop", weekStart, t2, wOpen, InpOpenColor, STYLE_DOT, "Week open");
     }
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| One horizontal level with its label (standard objects only)      |
//+------------------------------------------------------------------+
void XP_Line(const string id, const datetime t1, const datetime t2, const double price,
             const color clr, const ENUM_LINE_STYLE style, const string text)
  {
   string name = XP_PREFIX + id;
   if(ObjectCreate(0, name, OBJ_TREND, 0, t1, price, t2, price))
     {
      ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, name, OBJPROP_STYLE, style);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
      ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   if(!InpShowLabels)
      return;
   string lbl = name + "_t";
   if(ObjectCreate(0, lbl, OBJ_TEXT, 0, t2, price))
     {
      ObjectSetString(0, lbl, OBJPROP_TEXT, text + "  " + DoubleToString(price, _Digits));
      ObjectSetString(0, lbl, OBJPROP_FONT, "Arial");
      ObjectSetInteger(0, lbl, OBJPROP_FONTSIZE, 8);
      ObjectSetInteger(0, lbl, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, lbl, OBJPROP_ANCHOR, ANCHOR_RIGHT_LOWER);
      ObjectSetInteger(0, lbl, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, lbl, OBJPROP_HIDDEN, true);
     }
  }

//+------------------------------------------------------------------+
//| Alerts                                                           |
//+------------------------------------------------------------------+
void XP_Notify(const string what, const double price)
  {
   if(!InpAlertPopup && !InpAlertPush && !InpAlertSound)
      return;
   string tf = EnumToString(_Period);
   StringReplace(tf, "PERIOD_", "");
   string msg = StringFormat("[%s] %s %s %s at %s", XP_NAME, _Symbol, tf, what, DoubleToString(price, _Digits));
   if(InpAlertPopup) Alert(msg);
   if(InpAlertPush)  SendNotification(msg);
   if(InpAlertSound) PlaySound(InpSoundFile);
  }
//+------------------------------------------------------------------+

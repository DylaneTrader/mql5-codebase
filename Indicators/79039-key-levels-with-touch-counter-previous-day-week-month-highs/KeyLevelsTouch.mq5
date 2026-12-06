//+------------------------------------------------------------------+
//|                                            KeyLevelsTouch.mq5    |
//|  Key Levels with Touch Counter: previous day / week / month high |
//|  and low plus automatic round-number levels. Every level shows   |
//|  how many times price touched it and how many times a bar swept  |
//|  it and closed back. Non-repainting (closed bars only), optional |
//|  alerts, levels and counts exposed in buffers. Read-only: it     |
//|  never trades, no DLL, no web requests.                          |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Connect Funded - Jefry Rodriguez"
#property version   "1.00"
#property description "Previous day / week / month high and low plus round-number levels, each with a touch counter and a sweep counter."
#property description "A sweep is a closed bar that pierced the level and closed back on the original side. Counts use closed bars only: no repainting."
#property description "Optional alerts (popup, push, email, sound). 12 buffers for EAs via iCustom(). Works on any timeframe up to H4."
#property indicator_chart_window
#property indicator_buffers 12
#property indicator_plots   12

//--- Buffers (also the iCustom buffer numbers). Read SHIFT 0: the value is calculated
//    at the open of the bar from closed bars only and is never changed afterwards.
//  0 PDH  1 PDL  2 PWH  3 PWL  4 PMH  5 PML      (level prices)
//  6..11  touch count of the same level (same order)
#property indicator_label1  "PDH"
#property indicator_label2  "PDL"
#property indicator_label3  "PWH"
#property indicator_label4  "PWL"
#property indicator_label5  "PMH"
#property indicator_label6  "PML"
#property indicator_label7  "PDH touches"
#property indicator_label8  "PDL touches"
#property indicator_label9  "PWH touches"
#property indicator_label10 "PWL touches"
#property indicator_label11 "PMH touches"
#property indicator_label12 "PML touches"
#property indicator_type1   DRAW_NONE
#property indicator_type2   DRAW_NONE
#property indicator_type3   DRAW_NONE
#property indicator_type4   DRAW_NONE
#property indicator_type5   DRAW_NONE
#property indicator_type6   DRAW_NONE
#property indicator_type7   DRAW_NONE
#property indicator_type8   DRAW_NONE
#property indicator_type9   DRAW_NONE
#property indicator_type10  DRAW_NONE
#property indicator_type11  DRAW_NONE
#property indicator_type12  DRAW_NONE

//--- Levels
input bool   InpShowDay      = true;           // Previous day high / low
input bool   InpShowWeek     = true;           // Previous week high / low
input bool   InpShowMonth    = true;           // Previous month high / low
input bool   InpShowRound    = true;           // Round-number levels
input double InpRoundStep    = 0.0;            // Round step in price units (0 = automatic)
input int    InpRoundCount   = 3;              // Round levels above and below price (1-10)
input int    InpRoundLookback = 300;           // Bars used to count touches of round levels
//--- Touch definition
input double InpTolPoints    = 0.0;            // Tolerance in points (0 = use ATR fraction)
input double InpTolATR       = 0.10;           // Tolerance as a fraction of ATR
input int    InpATRPeriod    = 14;             // ATR period (closed bars, chart timeframe)
input int    InpMaxScanBars  = 5000;           // Maximum bars scanned per level
//--- Look
input bool   InpShowLabels   = true;           // Show text labels (price, touches, sweeps)
input int    InpLineWidth    = 1;              // Line width
input color  InpDayColor     = clrDodgerBlue;  // Day colour
input color  InpWeekColor    = clrDarkOrange;  // Week colour
input color  InpMonthColor   = clrCrimson;     // Month colour
input color  InpRoundColor   = clrGray;        // Round number colour
//--- Alerts
input bool   InpAlertSweep   = true;           // Alert when a closed bar sweeps a level and closes back
input bool   InpAlertTouch   = false;          // Alert when a closed bar starts a new touch
input bool   InpAlertPopup   = true;           // Alert: popup window
input bool   InpAlertPush    = false;          // Alert: push notification
input bool   InpAlertEmail   = false;          // Alert: email
input bool   InpAlertSound   = false;          // Alert: sound
input string InpSoundFile    = "alert.wav";    // Alert: sound file

const string PFX      = "KLT_";
const int    MAX_LVL  = 26;                    // 6 previous-period + up to 20 round levels

struct Level
  {
   string   tag;        // PDH, PDL, ..., R1, R2...
   double   price;
   datetime start;      // first bar time counted
   color    clr;
   ENUM_LINE_STYLE style;
   int      touches;
   int      sweeps;
   bool     touchNow;   // a new touch started on the last closed bar
   bool     sweepNow;   // the last closed bar swept this level and closed back
  };

Level    g_lv[];
int      g_n = 0;
double   g_buf[12];
datetime g_lastBar = 0;
datetime g_alertedBar = 0;
bool     g_retry = false;
int      g_total = 0;      // rates_total of the last OnCalculate call (used by the retry timer)

//--- Buffers
double B0[], B1[], B2[], B3[], B4[], B5[], B6[], B7[], B8[], B9[], B10[], B11[];

//+------------------------------------------------------------------+
bool     g_tfUnsupported = false;   // timeframe above H4: stay idle instead of failing

int OnInit()
  {
   if(PeriodSeconds(_Period) > PeriodSeconds(PERIOD_H4))
     {
      Print("KeyLevelsTouch: timeframes above H4 are not supported. The indicator stays idle on this chart.");
      g_tfUnsupported = true;
      return(INIT_SUCCEEDED);
     }
   SetIndexBuffer(0, B0, INDICATOR_DATA);
   SetIndexBuffer(1, B1, INDICATOR_DATA);
   SetIndexBuffer(2, B2, INDICATOR_DATA);
   SetIndexBuffer(3, B3, INDICATOR_DATA);
   SetIndexBuffer(4, B4, INDICATOR_DATA);
   SetIndexBuffer(5, B5, INDICATOR_DATA);
   SetIndexBuffer(6, B6, INDICATOR_DATA);
   SetIndexBuffer(7, B7, INDICATOR_DATA);
   SetIndexBuffer(8, B8, INDICATOR_DATA);
   SetIndexBuffer(9, B9, INDICATOR_DATA);
   SetIndexBuffer(10, B10, INDICATOR_DATA);
   SetIndexBuffer(11, B11, INDICATOR_DATA);
   for(int k = 0; k < 12; k++)
      PlotIndexSetDouble(k, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   ArrayResize(g_lv, MAX_LVL);
   IndicatorSetString(INDICATOR_SHORTNAME, "KeyLevelsTouch");
   EventSetTimer(2);
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0, PFX);
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Daily / weekly / monthly history may still be loading at the     |
//| first calculation. Without new ticks (weekend, quiet market)     |
//| OnCalculate would not run again, so the timer retries with its   |
//| own copy of the chart bars until the levels can be built.        |
//+------------------------------------------------------------------+
void OnTimer()
  {
   if(!g_retry || g_total < InpATRPeriod + 5)
      return;
   datetime t[];
   double h[], l[], c[];
   int n = g_total;
   if(CopyTime(_Symbol, _Period, 0, n, t) != n || CopyHigh(_Symbol, _Period, 0, n, h) != n ||
      CopyLow(_Symbol, _Period, 0, n, l) != n || CopyClose(_Symbol, _Period, 0, n, c) != n)
      return;
   if(t[n - 1] != g_lastBar)
      return;                                   // a new bar arrived: OnCalculate handles it
   BuildLevels(n, t, c);
   CountTouches(n, t, h, l, c);
   FillBufferValues();
   Draw(n, t);
   WriteBuffers(n - 1);
  }

//+------------------------------------------------------------------+
//| Add a level to the list                                          |
//+------------------------------------------------------------------+
void AddLevel(const string tag, const double price, const datetime start, const color clr,
              const ENUM_LINE_STYLE style)
  {
   if(g_n >= MAX_LVL)
      return;
   g_lv[g_n].tag = tag;
   g_lv[g_n].price = price;
   g_lv[g_n].start = start;
   g_lv[g_n].clr = clr;
   g_lv[g_n].style = style;
   g_lv[g_n].touches = 0;
   g_lv[g_n].sweeps = 0;
   g_lv[g_n].touchNow = false;
   g_lv[g_n].sweepNow = false;
   g_n++;
  }

//+------------------------------------------------------------------+
//| Previous period high / low (period index 1 of a higher timeframe)|
//+------------------------------------------------------------------+
bool AddPrevPeriod(const ENUM_TIMEFRAMES tf, const string hiTag, const string loTag, const color clr,
                   const ENUM_LINE_STYLE style)
  {
   double hi = iHigh(_Symbol, tf, 1);
   double lo = iLow(_Symbol, tf, 1);
   datetime st = iTime(_Symbol, tf, 0);
   if(hi <= 0.0 || lo <= 0.0 || st == 0)
      return(false);
   AddLevel(hiTag, hi, st, clr, style);
   AddLevel(loTag, lo, st, clr, style);
   return(true);
  }

//+------------------------------------------------------------------+
//| Automatic round step: 1/100 of the price's power of ten          |
//|  EURUSD 1.08 -> 0.01, USDJPY 150 -> 1, XAUUSD 4000 -> 10,        |
//|  US100 20000 -> 100                                              |
//+------------------------------------------------------------------+
double RoundStep(const double price)
  {
   if(InpRoundStep > 0.0)
      return(InpRoundStep);
   if(price <= 0.0)
      return(0.0);
   return(MathPow(10.0, MathFloor(MathLog10(price))) / 100.0);
  }

//+------------------------------------------------------------------+
//| Build the level list from closed data                            |
//+------------------------------------------------------------------+
void BuildLevels(const int rates_total, const datetime &time[], const double &close[])
  {
   g_n = 0;
   g_retry = false;
   int last = rates_total - 2;                  // last closed bar
   if(InpShowDay && !AddPrevPeriod(PERIOD_D1, "PDH", "PDL", InpDayColor, STYLE_SOLID))
      g_retry = true;
   if(InpShowWeek && !AddPrevPeriod(PERIOD_W1, "PWH", "PWL", InpWeekColor, STYLE_DASH))
      g_retry = true;
   if(InpShowMonth && !AddPrevPeriod(PERIOD_MN1, "PMH", "PML", InpMonthColor, STYLE_DASHDOT))
      g_retry = true;
   if(InpShowRound)
     {
      double step = RoundStep(close[last]);
      if(step > 0.0)
        {
         int cnt = (int)MathMax(1, MathMin(10, InpRoundCount));
         double base = MathFloor(close[last] / step) * step;
         int from = (int)MathMax(0, last - MathMax(1, InpRoundLookback) + 1);
         datetime st = time[from];
         int idx = 1;
         for(int k = 0; k < cnt; k++)
           {
            AddLevel("R" + IntegerToString(idx++), NormalizeDouble(base - k * step, _Digits), st, InpRoundColor, STYLE_DOT);
            AddLevel("R" + IntegerToString(idx++), NormalizeDouble(base + (k + 1) * step, _Digits), st, InpRoundColor, STYLE_DOT);
           }
        }
     }
  }

//+------------------------------------------------------------------+
//| Tolerance: fixed points or a fraction of ATR (closed bars)       |
//+------------------------------------------------------------------+
double Tolerance(const int rates_total, const double &high[], const double &low[], const double &close[])
  {
   if(InpTolPoints > 0.0)
      return(InpTolPoints * _Point);
   int last = rates_total - 2;
   int p = (int)MathMax(1, InpATRPeriod);
   if(last - p < 1)
      return(0.0);
   double sum = 0.0;
   for(int i = last; i > last - p; i--)
     {
      double tr = MathMax(high[i], close[i - 1]) - MathMin(low[i], close[i - 1]);
      sum += tr;
     }
   return(InpTolATR * sum / p);
  }

//+------------------------------------------------------------------+
//| Count touches and sweeps of every level on closed bars           |
//+------------------------------------------------------------------+
void CountTouches(const int rates_total, const datetime &time[], const double &high[],
                  const double &low[], const double &close[])
  {
   int last = rates_total - 2;
   // eps makes the tolerance band inclusive: a bar exactly at the band edge always counts as a
   // touch (without it, rounding noise in the prices and in the ATR decides those cases at random)
   double tol = Tolerance(rates_total, high, low, close) + _Point * 0.001;
   for(int n = 0; n < g_n; n++)
     {
      double L = g_lv[n].price;
      int i = last;
      while(i >= 0 && time[i] >= g_lv[n].start && last - i < InpMaxScanBars)
         i--;
      int first = i + 1;
      bool prev = false;
      for(int j = first; j <= last; j++)
        {
         bool t = (low[j] <= L + tol && high[j] >= L - tol);
         bool sw = (high[j] > L + tol && close[j] < L) || (low[j] < L - tol && close[j] > L);
         if(t && !prev)
            g_lv[n].touches++;
         if(sw)
            g_lv[n].sweeps++;
         if(j == last)
           {
            g_lv[n].touchNow = (t && !prev);
            g_lv[n].sweepNow = sw;
           }
         prev = t;
        }
     }
  }

//+------------------------------------------------------------------+
//| Draw lines and labels (full rebuild, called once per new bar)    |
//+------------------------------------------------------------------+
void Draw(const int rates_total, const datetime &time[])
  {
   ObjectsDeleteAll(0, PFX);
   datetime tEnd = time[rates_total - 1];
   for(int n = 0; n < g_n; n++)
     {
      string ln = PFX + "L_" + g_lv[n].tag;
      datetime t1 = (g_lv[n].start < tEnd) ? g_lv[n].start : time[rates_total - 2];
      ObjectCreate(0, ln, OBJ_TREND, 0, t1, g_lv[n].price, tEnd, g_lv[n].price);
      ObjectSetInteger(0, ln, OBJPROP_COLOR, g_lv[n].clr);
      ObjectSetInteger(0, ln, OBJPROP_STYLE, g_lv[n].style);
      ObjectSetInteger(0, ln, OBJPROP_WIDTH, InpLineWidth);
      ObjectSetInteger(0, ln, OBJPROP_RAY_RIGHT, true);
      ObjectSetInteger(0, ln, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, ln, OBJPROP_HIDDEN, true);
      if(InpShowLabels)
        {
         string tn = PFX + "T_" + g_lv[n].tag;
         string txt = StringFormat("%s %s  T%d S%d", g_lv[n].tag, DoubleToString(g_lv[n].price, _Digits),
                                   g_lv[n].touches, g_lv[n].sweeps);
         ObjectCreate(0, tn, OBJ_TEXT, 0, tEnd, g_lv[n].price);
         ObjectSetString(0, tn, OBJPROP_TEXT, txt);
         ObjectSetInteger(0, tn, OBJPROP_COLOR, g_lv[n].clr);
         ObjectSetInteger(0, tn, OBJPROP_FONTSIZE, 8);
         ObjectSetInteger(0, tn, OBJPROP_ANCHOR, ANCHOR_RIGHT_LOWER);
         ObjectSetInteger(0, tn, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, tn, OBJPROP_HIDDEN, true);
        }
     }
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Alerts for the last closed bar (once per bar)                    |
//+------------------------------------------------------------------+
void Notify(const string msg)
  {
   if(InpAlertPopup)
      Alert(msg);
   else
      Print(msg);
   if(InpAlertPush)
      SendNotification(msg);
   if(InpAlertEmail)
      SendMail("KeyLevelsTouch", msg);
   if(InpAlertSound)
      PlaySound(InpSoundFile);
  }

void RaiseAlerts(const datetime closedBarTime)
  {
   for(int n = 0; n < g_n; n++)
     {
      if(InpAlertSweep && g_lv[n].sweepNow)
         Notify(StringFormat("%s %s: bar %s swept %s %s and closed back (touches %d, sweeps %d)",
                _Symbol, EnumToString(_Period), TimeToString(closedBarTime), g_lv[n].tag,
                DoubleToString(g_lv[n].price, _Digits), g_lv[n].touches, g_lv[n].sweeps));
      else if(InpAlertTouch && g_lv[n].touchNow)
         Notify(StringFormat("%s %s: bar %s touched %s %s (touch %d)",
                _Symbol, EnumToString(_Period), TimeToString(closedBarTime), g_lv[n].tag,
                DoubleToString(g_lv[n].price, _Digits), g_lv[n].touches));
     }
  }

//+------------------------------------------------------------------+
//| Value for buffer k (0-5 level price, 6-11 touches)               |
//+------------------------------------------------------------------+
void FillBufferValues()
  {
   for(int k = 0; k < 12; k++)
      g_buf[k] = EMPTY_VALUE;
   string tags[6] = {"PDH", "PDL", "PWH", "PWL", "PMH", "PML"};
   for(int n = 0; n < g_n; n++)
      for(int k = 0; k < 6; k++)
         if(g_lv[n].tag == tags[k])
           {
            g_buf[k] = g_lv[n].price;
            g_buf[6 + k] = (double)g_lv[n].touches;
           }
  }

void WriteBuffers(const int idx)
  {
   B0[idx] = g_buf[0];   B1[idx] = g_buf[1];   B2[idx] = g_buf[2];   B3[idx] = g_buf[3];
   B4[idx] = g_buf[4];   B5[idx] = g_buf[5];   B6[idx] = g_buf[6];   B7[idx] = g_buf[7];
   B8[idx] = g_buf[8];   B9[idx] = g_buf[9];   B10[idx] = g_buf[10]; B11[idx] = g_buf[11];
  }

//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[],
                const double &open[], const double &high[], const double &low[], const double &close[],
                const long &tick_volume[], const long &volume[], const int &spread[])
  {
   if(g_tfUnsupported)
      return(rates_total);
   if(rates_total < InpATRPeriod + 5)
      return(0);
   bool first = (prev_calculated == 0);
   if(first)
     {
      ArrayInitialize(B0, EMPTY_VALUE);  ArrayInitialize(B1, EMPTY_VALUE);
      ArrayInitialize(B2, EMPTY_VALUE);  ArrayInitialize(B3, EMPTY_VALUE);
      ArrayInitialize(B4, EMPTY_VALUE);  ArrayInitialize(B5, EMPTY_VALUE);
      ArrayInitialize(B6, EMPTY_VALUE);  ArrayInitialize(B7, EMPTY_VALUE);
      ArrayInitialize(B8, EMPTY_VALUE);  ArrayInitialize(B9, EMPTY_VALUE);
      ArrayInitialize(B10, EMPTY_VALUE); ArrayInitialize(B11, EMPTY_VALUE);
      g_lastBar = 0;
     }
   datetime cur = time[rates_total - 1];
   bool newBar = (cur != g_lastBar);
   if(newBar || g_retry)
     {
      BuildLevels(rates_total, time, close);
      CountTouches(rates_total, time, high, low, close);
      FillBufferValues();
      Draw(rates_total, time);
      if(newBar && !first && time[rates_total - 2] > g_alertedBar)
         RaiseAlerts(time[rates_total - 2]);
      if(newBar)
        {
         g_lastBar = cur;
         g_alertedBar = time[rates_total - 2];
        }
     }
   WriteBuffers(rates_total - 1);
   g_total = rates_total;
   return(rates_total);
  }
//+------------------------------------------------------------------+

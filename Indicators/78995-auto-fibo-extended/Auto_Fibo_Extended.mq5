//+------------------------------------------------------------------+
//|                                                AutoFiboExtended  |
//|                        Copyright 2025, MetaQuotes Software Corp. |
//|                                       https://www.mql5.com       |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, MetaQuotes Software Corp."
#property link      "https://www.mql5.com"
#property version   "1.70"
#property description "Automatic Fibonacci (retracement / extension) drawn on the highest high and lowest low of the last N bars, for two selectable timeframes (low + high). MT5 version."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//-------------------- TIMEFRAME SELECTOR ----------------------
enum ENUM_TF
  {
   tf_Current   = 0,      // Current
   tf_M1        = 1,      // 1 Minute
   tf_M5        = 2,      // 5 Minutes
   tf_M15       = 3,      // 15 Minutes
   tf_M30       = 4,      // 30 Minutes
   tf_H1        = 5,      // 1 Hour
   tf_H4        = 6,      // 4 Hours
   tf_D1        = 7,      // Daily
   tf_W1        = 8,      // Weekly
   tf_MN1       = 9,      // Monthly
   tf_Off       = 10      // Off (disabled)
  };

//-------------------- DIRECTION SELECTOR ----------------------
enum ENUM_FIBO_DIR
  {
   dir_Auto      = 0,    // Auto (by which extreme is more recent)
   dir_LowHigh   = 1,    // Low -> High
   dir_HighLow   = 2     // High -> Low
  };

//-------------------- COLOR LIST (drop-down, text names) ----------------------
enum ENUM_FIBO_COLOR
  {
   fc_Yellow      = 0,    // Yellow
   fc_Gold        = 1,    // Gold
   fc_Orange      = 2,    // Orange
   fc_OrangeRed   = 3,    // Orange Red
   fc_Red         = 4,    // Red
   fc_Crimson     = 5,    // Crimson
   fc_Maroon      = 6,    // Maroon
   fc_Brown       = 7,    // Brown
   fc_Chocolate   = 8,    // Chocolate
   fc_HotPink     = 9,    // Hot Pink
   fc_Magenta     = 10,   // Magenta
   fc_Purple      = 11,   // Purple
   fc_BlueViolet  = 12,   // Blue Violet
   fc_Blue        = 13,   // Blue
   fc_DodgerBlue  = 14,   // Dodger Blue
   fc_DeepSkyBlue = 15,   // Deep Sky Blue
   fc_Aqua        = 16,   // Aqua
   fc_Teal        = 17,   // Teal
   fc_SpringGreen = 18,   // Spring Green
   fc_Lime        = 19,   // Lime
   fc_LimeGreen   = 20,   // Lime Green
   fc_Green       = 21,   // Green
   fc_White       = 22,   // White
   fc_Silver      = 23,   // Silver
   fc_Gray        = 24,   // Gray
   fc_Black       = 25    // Black
  };

//-------------------- INPUTS ----------------------
input int              LookbackBars = 240;          // Number of bars analysed (min 50)
input ENUM_TF          TimeFrame_Low  = tf_Current; // Fibonacci 1 - LOW timeframe (Current = chart timeframe)
input ENUM_TF          TimeFrame_High = tf_H1;      // Fibonacci 2 - HIGH timeframe (Off = disabled)
input ENUM_LINE_STYLE  FibLineStyle = STYLE_SOLID;  // Fibonacci line style
input int              FibLineWidth = 1;            // Fibonacci line width
input bool             ShowLevels   = true;         // Show the level labels (boxes on the right side)
input ENUM_FIBO_DIR    FiboDirection = dir_Auto;    // Direction: Auto / Low -> High / High -> Low

//-------------------- COLORS (text drop-down list) ----------------------
input ENUM_FIBO_COLOR Color_Low  = fc_Yellow;      // Fibonacci 1 color (LOW timeframe)
input ENUM_FIBO_COLOR Color_High = fc_DodgerBlue;  // Fibonacci 2 color (HIGH timeframe)

//-------------------- LEVEL LABEL BOXES ----------------------
input int     LabelFontSize     = 16;          // Label font size
input color   LabelBg_Low       = clrYellow;   // Label background - LOW timeframe
input color   LabelBg_High      = clrOrange;   // Label background - HIGH timeframe
input color   LabelTextColor    = clrNavy;     // Label text color
input color   LabelBorderColor  = clrGreen;    // Label border color
input int     LabelOffsetRight  = 80;          // Distance from the right edge (px) - increase if the price scale covers the boxes

//-------------------- FIBONACCI LEVELS (percent) ----------------------
const double FibLevels[] =
  {
   -100.0, -61.8, -38.2, -23.6,
   0.0, 23.6, 38.2, 50.0, 61.8, 78.6, 100.0,
   127.2, 161.8, 200.0, 261.8, 423.6
  };

//-------------------- STATE ----------------------
#define SLOTS 2                      // 0 = low timeframe, 1 = high timeframe
string          g_obj[SLOTS];
string          g_tfName[SLOTS];
ENUM_TIMEFRAMES g_tf[SLOTS];
color           g_color[SLOTS];
bool            g_active[SLOTS];
int             g_lookback = 240;
ulong           g_lastTick = 0;
bool            g_closing  = false;          // true while the indicator is being removed
#define         OBJ_PREFIX "AutoFiboExt_"
double          g_p1[SLOTS];                 // Fibonacci anchor 1 price (level 100.0)
double          g_p2[SLOTS];                 // Fibonacci anchor 2 price (level 0.0)
bool            g_have[SLOTS];               // anchors known
int             g_lblW[SLOTS];               // label box width (px)

//-------------------- PERFORMANCE CACHES ----------------------
#define NLEV 16                              // must equal ArraySize(FibLevels)
bool            g_cValid[SLOTS];             // last full computation was complete (exact extreme times known)
datetime        g_cT0[SLOTS];                // forming candle of the slot timeframe at the last computation
double          g_cH0[SLOTS];
double          g_cL0[SLOTS];
int             g_cBars[SLOTS];              // number of candles of the slot timeframe at the last computation
datetime        g_tHi[SLOTS];                // cached exact time of the highest high
datetime        g_tLo[SLOTS];                // cached exact time of the lowest low
datetime        g_kHiT[SLOTS];               // key of the cached high (candle time + price)
double          g_kHiP[SLOTS];
datetime        g_kLoT[SLOTS];
double          g_kLoP[SLOTS];
bool            g_lblDirty[SLOTS];           // anchors changed -> label boxes must be re-aligned
int             g_sigW[SLOTS];               // chart geometry at the last label pass (width, height, price range)
int             g_sigH[SLOTS];
double          g_sigMax[SLOTS];
double          g_sigMin[SLOTS];
int             g_ls[SLOTS * NLEV];          // label state: -1 unknown, 0 hidden, 1 visible
int             g_lx[SLOTS * NLEV];          // label position last written
int             g_ly[SLOTS * NLEV];
bool            g_fast      = true;          // first second(s): short timer, then relaxed to 1 s
int             g_fastTicks = 0;

//-------------------- HELPERS ----------------------
ENUM_TIMEFRAMES ToPeriod(const ENUM_TF t)
  {
   switch(t)
     {
      case tf_M1:   return PERIOD_M1;
      case tf_M5:   return PERIOD_M5;
      case tf_M15:  return PERIOD_M15;
      case tf_M30:  return PERIOD_M30;
      case tf_H1:   return PERIOD_H1;
      case tf_H4:   return PERIOD_H4;
      case tf_D1:   return PERIOD_D1;
      case tf_W1:   return PERIOD_W1;
      case tf_MN1:  return PERIOD_MN1;
     }
   return (ENUM_TIMEFRAMES)Period();   // tf_Current
  }

string TFtoStr(const ENUM_TIMEFRAMES tf)
  {
   string s = EnumToString(tf);               // "PERIOD_H1" -> "H1"
   return StringSubstr(s, 7);
  }

color ToColor(const ENUM_FIBO_COLOR c)
  {
   switch(c)
     {
      case fc_Yellow:      return clrYellow;
      case fc_Gold:        return clrGold;
      case fc_Orange:      return clrOrange;
      case fc_OrangeRed:   return clrOrangeRed;
      case fc_Red:         return clrRed;
      case fc_Crimson:     return clrCrimson;
      case fc_Maroon:      return clrMaroon;
      case fc_Brown:       return clrBrown;
      case fc_Chocolate:   return clrChocolate;
      case fc_HotPink:     return clrHotPink;
      case fc_Magenta:     return clrMagenta;
      case fc_Purple:      return clrPurple;
      case fc_BlueViolet:  return clrBlueViolet;
      case fc_Blue:        return clrBlue;
      case fc_DodgerBlue:  return clrDodgerBlue;
      case fc_DeepSkyBlue: return clrDeepSkyBlue;
      case fc_Aqua:        return clrAqua;
      case fc_Teal:        return clrTeal;
      case fc_SpringGreen: return clrSpringGreen;
      case fc_Lime:        return clrLime;
      case fc_LimeGreen:   return clrLimeGreen;
      case fc_Green:       return clrGreen;
      case fc_White:       return clrWhite;
      case fc_Silver:      return clrSilver;
      case fc_Gray:        return clrGray;
      case fc_Black:       return clrBlack;
     }
   return clrYellow;
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   if(ArraySize(FibLevels) != NLEV)
     {
      Print("AutoFiboExtended: NLEV does not match the number of Fibonacci levels.");
      return(INIT_FAILED);
     }

   g_closing  = false;
   g_lookback = (int)MathMax(50, MathMin(5000, LookbackBars));

   ENUM_TF sel[SLOTS];
   sel[0] = TimeFrame_Low;
   sel[1] = TimeFrame_High;

   string title = "";
   for(int i = 0; i < SLOTS; i++)
     {
      g_active[i] = (sel[i] != tf_Off);
      g_tf[i]     = ToPeriod(sel[i]);
      g_tfName[i] = TFtoStr(g_tf[i]);
      g_obj[i]    = "AutoFiboExt_" + g_tfName[i];
      g_color[i]  = (i == 0) ? ToColor(Color_Low) : ToColor(Color_High);
      g_have[i]   = false;
      // widest label text is "-100.0% (TF)"
      g_lblW[i]   = StringLen("-100.0% (" + g_tfName[i] + ")") * (int)MathRound(LabelFontSize * 0.78) + 16;

      g_cValid[i] = false;  g_cT0[i] = 0;  g_cH0[i] = 0.0;  g_cL0[i] = 0.0;  g_cBars[i] = 0;
      g_tHi[i] = 0;  g_tLo[i] = 0;  g_kHiT[i] = 0;  g_kLoT[i] = 0;  g_kHiP[i] = 0.0;  g_kLoP[i] = 0.0;
      g_lblDirty[i] = true;  g_sigW[i] = 0;  g_sigH[i] = 0;  g_sigMax[i] = 0.0;  g_sigMin[i] = 0.0;
      g_p1[i] = 0.0;  g_p2[i] = 0.0;
      for(int j = 0; j < NLEV; j++)
        {
         g_ls[i * NLEV + j] = -1;
         g_lx[i * NLEV + j] = -1000000;
         g_ly[i * NLEV + j] = -1000000;
        }
     }
   // both selections resolve to the same timeframe -> a single Fibonacci is enough
   if(g_active[0] && g_active[1] && g_tf[0] == g_tf[1])
      g_active[1] = false;

   for(int i = 0; i < SLOTS; i++)
      if(g_active[i])
         title += (title == "" ? "" : " + ") + g_tfName[i];
   if(title == "") title = "off";

   IndicatorSetString(INDICATOR_SHORTNAME, "AutoFiboExtended (" + title + ")");

   // clean slate: leftovers of a crash or of the previous timeframe (one native call)
   DeleteAllObjects();

   // Nothing is drawn inside OnInit: the first drawing happens on the first (short) timer event, after the
   // terminal finished switching the timeframe, so the switch itself is never delayed by this indicator.
   g_lastTick  = GetTickCount64();
   g_fast      = true;
   g_fastTicks = 0;
   if(!EventSetMillisecondTimer(60))
     {
      g_fast = false;
      EventSetTimer(1);
     }
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   g_closing = true;                      // no more drawing from timer / chart events
   EventKillTimer();
   DeleteAllObjects();
   if(reason != REASON_CHARTCHANGE)       // on a timeframe switch the terminal repaints anyway
      ChartRedraw(0);
  }

//+------------------------------------------------------------------+
// Removes every object created by this indicator (Fibonacci + label boxes)
void DeleteAllObjects()
  {
   // 1) by name prefix, all sub-windows, all object types (single native call, no scan of foreign objects)
   ObjectsDeleteAll(0, OBJ_PREFIX, -1, -1);

   // 2) safety net: known names of each slot (cheap: no scan of the whole object list)
   for(int k = 0; k < SLOTS; k++)
     {
      if(g_obj[k] == "") continue;
      if(ObjectFind(0, g_obj[k]) >= 0) ObjectDelete(0, g_obj[k]);
      for(int j = 0; j < NLEV; j++)
        {
         string nm = g_obj[k] + "_L" + IntegerToString(j);
         if(ObjectFind(0, nm) >= 0) ObjectDelete(0, nm);
        }
     }
  }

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
   // at most 4 updates per second, whatever the tick rate (each update is cheap: see UpdateFibo fast path)
   ulong now = GetTickCount64();
   if(!g_closing && now - g_lastTick >= 250)
     {
      g_lastTick = now;
      UpdateAll();
     }
   return(rates_total);
  }

//+------------------------------------------------------------------+
void OnTimer()
  {
   UpdateAll();
   if(g_fast)
     {
      bool ready = true;
      for(int i = 0; i < SLOTS; i++)
         if(g_active[i] && !g_have[i]) ready = false;
      if(ready || ++g_fastTicks > 40)    // drawn (or history still missing after ~2.5 s): relax to 1 s
        {
         g_fast = false;
         EventKillTimer();
         EventSetTimer(1);
        }
     }
  }

//+------------------------------------------------------------------+
void UpdateAll()
  {
   if(g_closing) return;
   bool any = false;
   for(int i = 0; i < SLOTS; i++)
      if(g_active[i])
        {
         if(UpdateFibo(i)) any = true;
         if(UpdateLabels(i)) any = true;
        }
   if(any)
      ChartRedraw(0);
  }

//+------------------------------------------------------------------+
// scroll / zoom / resize / vertical scale change -> re-anchor the label boxes
// (UpdateLabels returns immediately when the chart geometry did not really change)
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(g_closing || id != CHARTEVENT_CHART_CHANGE) return;
   bool any = false;
   for(int i = 0; i < SLOTS; i++)
      if(g_active[i] && UpdateLabels(i))
         any = true;
   if(any)
      ChartRedraw(0);
  }

//+------------------------------------------------------------------+
// Draws one box per Fibonacci level on the right side of the chart, at the level price.
// Slot 0 (low TF) is the right-most column, slot 1 (high TF) is placed to its left.
// Cost: 3 chart queries when nothing moved; 5 GUI-synchronous calls when the chart geometry changed
// (the old version made 32 ChartTimePriceToXY calls on every pass). Object properties are only
// written when they really differ from what was written last time.
// Returns true when something changed (chart needs a redraw).
bool UpdateLabels(const int k)
  {
   if(!g_active[k] || !g_have[k]) return false;

   int    w    = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
   int    h    = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);
   double pmax = ChartGetDouble(0, CHART_PRICE_MAX, 0);
   double pmin = ChartGetDouble(0, CHART_PRICE_MIN, 0);
   if(w <= 0 || h <= 0 || pmax <= pmin) return false;

   // same anchors, same chart size, same visible price range -> nothing to do
   if(!g_lblDirty[k] && g_sigW[k] == w && g_sigH[k] == h && g_sigMax[k] == pmax && g_sigMin[k] == pmin)
      return false;

   // price -> pixel: two reference points taken from the terminal itself (the price scale is linear)
   double yTop = 0.0, yBot = (double)h;
   int    first = (int)ChartGetInteger(0, CHART_FIRST_VISIBLE_BAR);
   datetime tRef = iTime(_Symbol, (ENUM_TIMEFRAMES)Period(), (int)MathMax(first, 0));
   if(tRef != 0)
     {
      int cx = 0, cy1 = 0, cy2 = 0;
      if(ChartTimePriceToXY(0, 0, tRef, pmax, cx, cy1) &&
         ChartTimePriceToXY(0, 0, tRef, pmin, cx, cy2) && cy2 != cy1)
        {
         yTop = (double)cy1;
         yBot = (double)cy2;
        }
     }
   double span = pmax - pmin;

   int boxW = g_lblW[k];
   int boxH = (int)MathRound(LabelFontSize * 1.9);
   int x    = w - LabelOffsetRight - boxW;
   for(int j = 0; j < k; j++)
      if(g_active[j]) x -= g_lblW[j] + 6;

   color bg = (k == 0) ? LabelBg_Low : LabelBg_High;
   bool changed = false;

   for(int i = 0; i < NLEV; i++)
     {
      int ci = k * NLEV + i;
      // MT5 OBJ_FIBO convention: level 0.0 = anchor 2 (end of the swing), level 100.0 = anchor 1 (start)
      double price = g_p2[k] + (g_p1[k] - g_p2[k]) * FibLevels[i] / 100.0;
      double fy    = yTop + (pmax - price) / span * (yBot - yTop);
      bool   vis   = ShowLevels && fy >= 0.0 && fy <= (double)h;
      int    y     = (int)MathRound(fy) - boxH / 2;
      string name  = g_obj[k] + "_L" + IntegerToString(i);

      if(ObjectFind(0, name) < 0)
        {
         g_ls[ci] = -1;
         if(!vis) continue;
         if(!ObjectCreate(0, name, OBJ_EDIT, 0, 0, 0)) continue;
         ObjectSetString (0, name, OBJPROP_TEXT, DoubleToString(FibLevels[i], 1) + "% (" + g_tfName[k] + ")");
         ObjectSetString (0, name, OBJPROP_FONT, "Arial");
         ObjectSetInteger(0, name, OBJPROP_FONTSIZE,     LabelFontSize);
         ObjectSetInteger(0, name, OBJPROP_COLOR,        LabelTextColor);
         ObjectSetInteger(0, name, OBJPROP_BGCOLOR,      bg);
         ObjectSetInteger(0, name, OBJPROP_BORDER_COLOR, LabelBorderColor);
         ObjectSetInteger(0, name, OBJPROP_ALIGN,        ALIGN_CENTER);
         ObjectSetInteger(0, name, OBJPROP_READONLY,     true);
         ObjectSetInteger(0, name, OBJPROP_CORNER,       CORNER_LEFT_UPPER);
         ObjectSetInteger(0, name, OBJPROP_XSIZE,        boxW);
         ObjectSetInteger(0, name, OBJPROP_YSIZE,        boxH);
         ObjectSetInteger(0, name, OBJPROP_SELECTABLE,   false);
         ObjectSetInteger(0, name, OBJPROP_HIDDEN,       true);
         ObjectSetInteger(0, name, OBJPROP_ZORDER,       10);
         ObjectSetInteger(0, name, OBJPROP_TIMEFRAMES,   OBJ_NO_PERIODS);
         g_ls[ci] = 0;
         g_lx[ci] = -1000000;
         g_ly[ci] = -1000000;
         changed  = true;
        }

      int want = vis ? 1 : 0;
      if(g_ls[ci] != want)
        {
         ObjectSetInteger(0, name, OBJPROP_TIMEFRAMES, vis ? OBJ_ALL_PERIODS : OBJ_NO_PERIODS);
         g_ls[ci] = want;
         changed  = true;
        }
      if(!vis) continue;

      if(g_lx[ci] != x || g_ly[ci] != y)
        {
         ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
         ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
         g_lx[ci] = x;
         g_ly[ci] = y;
         changed  = true;
        }
     }

   g_sigW[k] = w;  g_sigH[k] = h;  g_sigMax[k] = pmax;  g_sigMin[k] = pmin;
   g_lblDirty[k] = false;
   return changed;
  }

//+------------------------------------------------------------------+
void ApplyStyle(const int k)
  {
   string obj = g_obj[k];
   ObjectSetInteger(0, obj, OBJPROP_COLOR,     g_color[k]);
   ObjectSetInteger(0, obj, OBJPROP_STYLE,     FibLineStyle);
   ObjectSetInteger(0, obj, OBJPROP_WIDTH,     FibLineWidth);
   ObjectSetInteger(0, obj, OBJPROP_RAY_RIGHT, true);
   ObjectSetInteger(0, obj, OBJPROP_TIMEFRAMES, OBJ_ALL_PERIODS);   // visible on every chart timeframe
   ObjectSetInteger(0, obj, OBJPROP_HIDDEN,    false);

   int n = ArraySize(FibLevels);
   ObjectSetInteger(0, obj, OBJPROP_LEVELS, n);

   for(int i = 0; i < n; i++)
     {
      ObjectSetDouble (0, obj, OBJPROP_LEVELVALUE, i, FibLevels[i] / 100.0);
      ObjectSetInteger(0, obj, OBJPROP_LEVELCOLOR, i, g_color[k]);
      ObjectSetInteger(0, obj, OBJPROP_LEVELSTYLE, i, FibLineStyle);
      ObjectSetInteger(0, obj, OBJPROP_LEVELWIDTH, i, FibLineWidth);
      ObjectSetString (0, obj, OBJPROP_LEVELTEXT,  i, "");   // text is shown in the right-side boxes (UpdateLabels)
     }
  }

//+------------------------------------------------------------------+
// A high-timeframe candle (e.g. H1) is only anchored at its OPEN time, but its
// High / Low happened somewhere inside it. When the chart is on a lower timeframe
// (M1..M30) this function looks inside that candle, on the CHART timeframe, and returns
// the time of the exact bar that holds the extreme, so the Fibonacci point lands
// precisely on the high / low of the real candle you see on the chart.
// exact = false when the chart history was not available (the candle open is returned as a
// temporary fallback and the caller must NOT cache it).
datetime ExactExtremeTime(const ENUM_TIMEFRAMES tf, const int shift,
                          const datetime tfBarTime, const bool isHigh, bool &exact)
  {
   exact = true;
   ENUM_TIMEFRAMES chartTf = (ENUM_TIMEFRAMES)Period();
   if(PeriodSeconds(tf) <= PeriodSeconds(chartTf))
      return tfBarTime;                       // chart is the same or coarser -> bar time already maps to the right candle

   // end of the high-timeframe candle = start of the next one (works for W1 / MN1 too)
   datetime tEnd;
   if(shift > 0)
     {
      datetime tNext = iTime(_Symbol, tf, shift - 1);
      tEnd = (tNext > tfBarTime) ? tNext - 1 : tfBarTime + PeriodSeconds(tf) - 1;
     }
   else
      tEnd = TimeCurrent();

   MqlRates r[];
   int n = CopyRates(_Symbol, chartTf, tfBarTime, tEnd, r);
   if(n <= 0)
     {
      exact = false;                          // chart history not available -> fall back to the candle open
      return tfBarTime;
     }

   int best = 0;
   for(int i = 1; i < n; i++)
     {
      if(isHigh) { if(r[i].high > r[best].high) best = i; }
      else       { if(r[i].low  < r[best].low)  best = i; }
     }
   return r[best].time;
  }

//+------------------------------------------------------------------+
// Finds the highest high / lowest low of slot k and creates the Fibonacci object,
// or moves its anchors only when they really changed (no flicker).
// Fast path: while the forming candle of the slot timeframe has the same time / high / low and the
// candle count did not change, nothing can have changed -> one 1-bar CopyRates and out.
// Returns true when the object was created or moved (chart needs a redraw).
bool UpdateFibo(const int k)
  {
   ENUM_TIMEFRAMES tf  = g_tf[k];
   string          obj = g_obj[k];

   // CopyRates also forces the terminal to load / build the history of another timeframe;
   // until it is ready it returns <= 0 and the timer simply retries.
   MqlRates r0[];
   if(CopyRates(_Symbol, tf, 0, 1, r0) != 1) return false;
   int bars = Bars(_Symbol, tf);

   if(g_cValid[k] && g_have[k] &&
      g_cT0[k] == r0[0].time && g_cH0[k] == r0[0].high && g_cL0[k] == r0[0].low &&
      g_cBars[k] == bars && ObjectFind(0, obj) >= 0)
      return false;

   MqlRates rt[];
   ArraySetAsSeries(rt, true);                            // index 0 = newest candle
   int copied = CopyRates(_Symbol, tf, 0, g_lookback, rt);
   if(copied < 2) return false;                           // history not ready yet
   int lb = copied;

   int hiShift = 0, loShift = 0;
   for(int i = 1; i < lb; i++)
     {
      if(rt[i].high > rt[hiShift].high) hiShift = i;      // strict ">" keeps the most recent on ties
      if(rt[i].low  < rt[loShift].low)  loShift = i;
     }

   double hi = rt[hiShift].high;
   double lo = rt[loShift].low;
   if(hi <= 0.0 || lo <= 0.0 || hi <= lo) return false;

   // exact time of each extreme (looks inside the candle when tf is higher than the chart).
   // Cached per (candle, price): the expensive lookup only runs when the extreme itself changed.
   bool     exHi = true, exLo = true;
   datetime tHi, tLo;
   if(g_tHi[k] != 0 && g_kHiT[k] == rt[hiShift].time && g_kHiP[k] == hi)
      tHi = g_tHi[k];
   else
     {
      tHi = ExactExtremeTime(tf, hiShift, rt[hiShift].time, true, exHi);
      if(exHi && tHi != 0) { g_tHi[k] = tHi; g_kHiT[k] = rt[hiShift].time; g_kHiP[k] = hi; }
     }
   if(g_tLo[k] != 0 && g_kLoT[k] == rt[loShift].time && g_kLoP[k] == lo)
      tLo = g_tLo[k];
   else
     {
      tLo = ExactExtremeTime(tf, loShift, rt[loShift].time, false, exLo);
      if(exLo && tLo != 0) { g_tLo[k] = tLo; g_kLoT[k] = rt[loShift].time; g_kLoP[k] = lo; }
     }
   if(tHi == 0 || tLo == 0) return false;

   double   price1, price2;
   datetime time1,  time2;
   // Auto: the older extreme is the start of the swing. Low came first -> up-move (Low -> High),
   // High came first -> down-move (High -> Low). Evaluated separately for each timeframe.
   bool lowToHigh;
   if(FiboDirection == dir_LowHigh)      lowToHigh = true;
   else if(FiboDirection == dir_HighLow) lowToHigh = false;
   else                                  lowToHigh = (tLo < tHi);

   // inverted proportions: 0% = start of the move (anchor 2), 100% = end of the move (anchor 1)
   if(lowToHigh) { price1 = hi; time1 = tHi; price2 = lo; time2 = tLo; }
   else          { price1 = lo; time1 = tLo; price2 = hi; time2 = tHi; }

   if(!g_have[k] || g_p1[k] != price1 || g_p2[k] != price2)
      g_lblDirty[k] = true;                                // label boxes must follow the new anchors
   g_p1[k] = price1;  g_p2[k] = price2;  g_have[k] = true;   // used by UpdateLabels

   // the fast path may be used again only when the result is complete (exact extreme times known)
   g_cValid[k] = (exHi && exLo);
   g_cT0[k] = r0[0].time;  g_cH0[k] = r0[0].high;  g_cL0[k] = r0[0].low;  g_cBars[k] = bars;

   if(ObjectFind(0, obj) >= 0)
     {
      double half = _Point * 0.5;
      bool same =
         (datetime)ObjectGetInteger(0, obj, OBJPROP_TIME, 0) == time1 &&
         (datetime)ObjectGetInteger(0, obj, OBJPROP_TIME, 1) == time2 &&
         MathAbs(ObjectGetDouble(0, obj, OBJPROP_PRICE, 0) - price1) < half &&
         MathAbs(ObjectGetDouble(0, obj, OBJPROP_PRICE, 1) - price2) < half;
      if(same) return false;

      ObjectSetInteger(0, obj, OBJPROP_TIME,  0, time1);
      ObjectSetDouble (0, obj, OBJPROP_PRICE, 0, price1);
      ObjectSetInteger(0, obj, OBJPROP_TIME,  1, time2);
      ObjectSetDouble (0, obj, OBJPROP_PRICE, 1, price2);
     }
   else
     {
      if(!ObjectCreate(0, obj, OBJ_FIBO, 0, time1, price1, time2, price2))
        {
         PrintFormat("AutoFiboExtended: ObjectCreate failed for %s (err=%d).", obj, GetLastError());
         g_cValid[k] = false;                              // retry on the next pass
         return false;
        }
      ApplyStyle(k);
     }
   return true;
  }
//+------------------------------------------------------------------+

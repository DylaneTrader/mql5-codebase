//+------------------------------------------------------------------+
//|                                   IntradayVolatilityProfile.mq5  |
//|                                   Copyright 2026, Dario Cadeddu  |
//|                       https://www.mql5.com/en/users/dario.cadeddu |
//+------------------------------------------------------------------+
//| Shows, for every bar, the TYPICAL range of that time of day      |
//| (median of the same time slot over the previous N days) next to  |
//| the ACTUAL range of the bar. You see at a glance when the market |
//| really moves (London open, US data) and whether the current bar  |
//| is quieter or busier than usual for its time.                    |
//|                                                                  |
//| - Uses only past days: no look-ahead, no repainting.             |
//| - Works on M1, M5, M15, M30 and H1.                              |
//| - Values in pips (3/5-digit symbols) or points (other symbols).  |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Dario Cadeddu"
#property link        "https://www.mql5.com/en/users/dario.cadeddu"
#property version     "1.00"
#property description "Typical range of each time of day (median of the previous N days) versus the actual range of the bar."
#property description "No look-ahead, no repainting. M1 to H1."

#property indicator_separate_window
#property indicator_buffers 3
#property indicator_plots   2
#property indicator_minimum 0

#property indicator_label1  "Typical range"
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_color1  C'45,90,130',C'46,196,182'
#property indicator_style1  STYLE_SOLID
#property indicator_width1  3

#property indicator_label2  "Actual range"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrDarkOrange
#property indicator_style2  STYLE_SOLID
#property indicator_width2  1

//--- inputs
input int    InpDays        = 20;          // Days used for the typical range
input bool   InpUseMedian   = true;        // Use median (true) or mean (false)
input double InpBusyRatio   = 1.5;         // Highlight slots at least this times the daily average
input bool   InpShowActual  = true;        // Show the actual range line
input bool   InpShowInfo    = true;        // Show the info text
input color  InpInfoColor   = clrGray;     // Info text color
input int    InpInfoSize    = 9;           // Info text size

//--- buffers
double BufTypical[];
double BufColor[];
double BufActual[];

//--- state
int      g_tfMin    = 0;      // timeframe in minutes
int      g_slots    = 0;      // slots per day
double   g_unit     = 0.0;    // price per pip / point
string   g_unitName = "pips";
double   g_hist[];            // per-slot ring buffer: g_slots * InpDays values
int      g_count[];           // values stored per slot
int      g_head[];            // next write position per slot
int      g_lastDone = -1;     // last closed bar already pushed into the ring buffers
datetime g_lastTime = 0;      // time of that bar (detects history reloads)
bool     g_ok       = false;
string   g_prefix   = "IVP_";
double   g_prof[];            // cached profile of all slots (refreshed once per new bar)
double   g_dayAvg   = 0.0;
int      g_busiest  = -1, g_quietest = -1;
int      g_profAt   = -2;     // g_lastDone when the profile was last computed


//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
   SetIndexBuffer(0, BufTypical, INDICATOR_DATA);
   SetIndexBuffer(1, BufColor,   INDICATOR_COLOR_INDEX);
   SetIndexBuffer(2, BufActual,  INDICATOR_DATA);
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetInteger(1, PLOT_DRAW_TYPE, InpShowActual ? DRAW_LINE : DRAW_NONE);
   IndicatorSetInteger(INDICATOR_DIGITS, 1);

   g_tfMin = PeriodSeconds(_Period) / 60;
   g_ok = (g_tfMin >= 1 && g_tfMin <= 60 && 1440 % g_tfMin == 0 && InpDays >= 3);
   IndicatorSetString(INDICATOR_SHORTNAME, "Intraday Volatility Profile (" + IntegerToString(InpDays) + "d)");
   if(!g_ok)
   {
      Print("Intraday Volatility Profile: use M1, M5, M15, M30 or H1 and at least 3 days");
      return(INIT_SUCCEEDED);   // stays on the chart and shows a message
   }
   g_slots = 1440 / g_tfMin;

   const int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   const double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   if(digits == 3 || digits == 5) { g_unit = point * 10.0; g_unitName = "pips"; }
   else                           { g_unit = point;        g_unitName = "points"; }
   if(g_unit <= 0.0) g_unit = 1.0;

   ResetState();
   return(INIT_SUCCEEDED);
}


//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   ObjectsDeleteAll(0, g_prefix);
}


//+------------------------------------------------------------------+
//| Clear the per-slot history (first run or history reload)         |
//+------------------------------------------------------------------+
void ResetState()
{
   ArrayResize(g_hist, g_slots * InpDays);
   ArrayResize(g_count, g_slots);
   ArrayResize(g_head, g_slots);
   ArrayInitialize(g_hist, 0.0);
   ArrayInitialize(g_count, 0);
   ArrayInitialize(g_head, 0);
   g_lastDone = -1;
   g_lastTime = 0;
   g_profAt   = -2;
}


//+------------------------------------------------------------------+
//| Profile of all slots, computed once per closed bar               |
//+------------------------------------------------------------------+
void RefreshProfile()
{
   if(g_profAt == g_lastDone) return;
   g_profAt = g_lastDone;
   ArrayResize(g_prof, g_slots);
   double sum = 0.0;
   int nOk = 0;
   g_busiest = -1; g_quietest = -1;
   for(int s = 0; s < g_slots; s++)
   {
      g_prof[s] = Typical(s);
      if(g_prof[s] == EMPTY_VALUE) continue;
      sum += g_prof[s]; nOk++;
      if(g_busiest < 0  || g_prof[s] > g_prof[g_busiest])  g_busiest = s;
      if(g_quietest < 0 || g_prof[s] < g_prof[g_quietest]) g_quietest = s;
   }
   g_dayAvg = (nOk > 0 ? sum / nOk : 0.0);
}


//+------------------------------------------------------------------+
//| Time slot of the day (0 .. slots-1) for a bar time               |
//+------------------------------------------------------------------+
int SlotOf(const datetime t)
{
   MqlDateTime d;
   TimeToStruct(t, d);
   return((d.hour * 60 + d.min) / g_tfMin);
}


//+------------------------------------------------------------------+
//| Typical range of a slot from previous days only                  |
//+------------------------------------------------------------------+
double Typical(const int slot)
{
   const int n = g_count[slot];
   if(n < 3) return(EMPTY_VALUE);
   double v[];
   ArrayResize(v, n);
   const int base = slot * InpDays;
   double sum = 0.0;
   for(int k = 0; k < n; k++) { v[k] = g_hist[base + k]; sum += v[k]; }
   if(!InpUseMedian) return(sum / n);
   ArraySort(v);
   return((n % 2 == 1) ? v[n / 2] : 0.5 * (v[n / 2 - 1] + v[n / 2]));
}

//+------------------------------------------------------------------+
//| Store a closed bar range in the slot ring buffer                 |
//+------------------------------------------------------------------+
void Push(const int slot, const double value)
{
   const int base = slot * InpDays;
   g_hist[base + g_head[slot]] = value;
   g_head[slot] = (g_head[slot] + 1) % InpDays;
   if(g_count[slot] < InpDays) g_count[slot]++;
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
   if(!g_ok)
   {
      ShowInfo("Intraday Volatility Profile: use M1, M5, M15, M30 or H1", "", "");
      return(rates_total);
   }
   if(rates_total < 2) return(0);

   //--- full recalculation on first run or when history changed
   if(prev_calculated == 0 || g_lastDone >= rates_total ||
      (g_lastDone >= 0 && time[g_lastDone] != g_lastTime))
   {
      ResetState();
      ArrayInitialize(BufTypical, EMPTY_VALUE);
      ArrayInitialize(BufActual, EMPTY_VALUE);
      ArrayInitialize(BufColor, 0.0);
   }

   //--- closed bars: typical from previous days, then store the bar's range
   const int lastClosed = rates_total - 2;
   for(int i = g_lastDone + 1; i <= lastClosed; i++)
   {
      const int slot = SlotOf(time[i]);
      const double rng = (high[i] - low[i]) / g_unit;
      BufTypical[i] = Typical(slot);
      BufActual[i]  = rng;
      Push(slot, rng);
   }
   if(lastClosed > g_lastDone)
   {
      g_lastDone = lastClosed;
      g_lastTime = time[lastClosed];
   }

   //--- forming bar: typical only from stored days, live actual range
   const int cur = rates_total - 1;
   const int curSlot = SlotOf(time[cur]);
   BufTypical[cur] = Typical(curSlot);
   BufActual[cur]  = (high[cur] - low[cur]) / g_unit;

   //--- daily average of the typical profile, used to highlight busy slots
   RefreshProfile();
   const double dayAvg = g_dayAvg;

   //--- color: turquoise when the typical range of the slot is a busy one
   const int from = (prev_calculated == 0 ? 0 : MathMax(0, prev_calculated - 2));
   for(int i = from; i < rates_total; i++)
      BufColor[i] = (dayAvg > 0.0 && BufTypical[i] != EMPTY_VALUE && BufTypical[i] >= InpBusyRatio * dayAvg) ? 1.0 : 0.0;

   //--- info text
   if(InpShowInfo)
   {
      string l1, l2, l3;
      if(BufTypical[cur] == EMPTY_VALUE)
         l1 = "Collecting data: needs at least 3 days of history for this time";
      else
         l1 = StringFormat("Now %s: typical %.1f %s | current bar %.1f %s (%.2fx)",
                           SlotText(curSlot), BufTypical[cur], g_unitName,
                           BufActual[cur], g_unitName, BufActual[cur] / MathMax(BufTypical[cur], 1e-10));
      l2 = (g_busiest >= 0) ? StringFormat("Busiest time: %s (%.1f %s)   Quietest: %s (%.1f %s)",
                                           SlotText(g_busiest), g_prof[g_busiest], g_unitName,
                                           SlotText(g_quietest), g_prof[g_quietest], g_unitName) : "";
      l3 = StringFormat("%s of the last %d days, server time", InpUseMedian ? "Median" : "Mean", InpDays);
      ShowInfo(l1, l2, l3);
   }
   return(rates_total);
}


//+------------------------------------------------------------------+
//| Slot start time as HH:MM                                         |
//+------------------------------------------------------------------+
string SlotText(const int slot)
{
   const int m = slot * g_tfMin;
   return(StringFormat("%02d:%02d", m / 60, m % 60));
}

//+------------------------------------------------------------------+
//| Info text in the indicator window                                |
//+------------------------------------------------------------------+
void ShowInfo(const string l1, const string l2, const string l3)
{
   if(!InpShowInfo) return;
   const int win = ChartWindowFind();
   if(win < 0) return;
   string lines[3];
   lines[0] = l1; lines[1] = l2; lines[2] = l3;
   for(int k = 0; k < 3; k++)
   {
      const string name = g_prefix + IntegerToString(k);
      if(ObjectFind(0, name) < 0)
      {
         ObjectCreate(0, name, OBJ_LABEL, win, 0, 0);
         ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
         ObjectSetInteger(0, name, OBJPROP_XDISTANCE, 8);
         ObjectSetInteger(0, name, OBJPROP_YDISTANCE, 16 + k * (InpInfoSize + 7));
         ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
         ObjectSetString(0, name, OBJPROP_FONT, "Arial");
      }
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpInfoSize);
      ObjectSetInteger(0, name, OBJPROP_COLOR, InpInfoColor);
      ObjectSetString(0, name, OBJPROP_TEXT, lines[k] == "" ? " " : lines[k]);
   }
}
//+------------------------------------------------------------------+

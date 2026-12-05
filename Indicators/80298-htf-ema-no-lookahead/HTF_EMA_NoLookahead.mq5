//+------------------------------------------------------------------+
//|                                          HTF_EMA_NoLookahead.mq5 |
//|  Higher-timeframe EMA on a lower-timeframe chart, using only     |
//|  higher-timeframe bars that are already closed. No repaint.      |
//+------------------------------------------------------------------+
#property copyright   "Andrii Lysenko"
#property link        "https://www.mql5.com/en/users/lap1108"
#property version     "1.00"
#property description "Higher-timeframe EMA (fast and slow) drawn on the current chart."
#property description "Each chart bar uses only the last higher-timeframe bar that closed"
#property description "strictly before the chart bar ends, so values never change later."
#property description "Buffer 2 = trend for Expert Advisors: +1 fast above slow, -1 below."
#property indicator_chart_window
#property indicator_buffers 3
#property indicator_plots   3

#property indicator_label1  "HTF EMA fast"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrDodgerBlue
#property indicator_width1  2
#property indicator_label2  "HTF EMA slow"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrOrangeRed
#property indicator_width2  2
#property indicator_label3  "HTF trend"
#property indicator_type3   DRAW_NONE

input ENUM_TIMEFRAMES    InpTF     = PERIOD_H4;     // Higher timeframe
input int                InpFast   = 50;            // Fast EMA period (0 = off)
input int                InpSlow   = 200;           // Slow EMA period (0 = off)
input ENUM_APPLIED_PRICE InpPrice  = PRICE_CLOSE;   // Applied price

double BufFast[], BufSlow[], BufTrend[];

ENUM_TIMEFRAMES g_tf;
bool     g_same;              // higher TF is not higher than the chart: plain EMA on chart bars
int      h_fast = INVALID_HANDLE, h_slow = INVALID_HANDLE;
datetime h_time[];            // open times of higher-TF bars, oldest first
double   h_fast_v[], h_slow_v[];
int      h_count = 0;
int      h_bars  = 0;         // higher-TF bar count at the last load (history may grow later)
datetime h_last  = 0;         // open time of the newest higher-TF bar at the last load
bool     g_pending = false;   // data not complete yet: the timer asks the chart to recalculate

//+------------------------------------------------------------------+
int OnInit()
  {
   SetIndexBuffer(0, BufFast,  INDICATOR_DATA);
   SetIndexBuffer(1, BufSlow,  INDICATOR_DATA);
   SetIndexBuffer(2, BufTrend, INDICATOR_DATA);
   for(int p = 0; p < 3; p++)
      PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);

   g_tf   = InpTF;
   g_same = (PeriodSeconds(g_tf) <= PeriodSeconds(_Period));
   if(g_same)
      g_tf = _Period;

   if(InpFast > 0)
      h_fast = iMA(_Symbol, g_tf, InpFast, 0, MODE_EMA, InpPrice);
   if(InpSlow > 0)
      h_slow = iMA(_Symbol, g_tf, InpSlow, 0, MODE_EMA, InpPrice);
   if((InpFast > 0 && h_fast == INVALID_HANDLE) || (InpSlow > 0 && h_slow == INVALID_HANDLE))
      return(INIT_FAILED);
   if(InpFast <= 0 && InpSlow <= 0)
      return(INIT_PARAMETERS_INCORRECT);

   IndicatorSetString(INDICATOR_SHORTNAME,
                      StringFormat("HTF EMA %s (%d, %d)", StringSubstr(EnumToString(g_tf), 7), InpFast, InpSlow));
   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);
   EventSetTimer(1);
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Higher-TF history can arrive after the first calculation (and    |
//| there may be no ticks, e.g. at the weekend): force a recalc.     |
//+------------------------------------------------------------------+
void OnTimer()
  {
   int n = (int)SeriesInfoInteger(_Symbol, g_tf, SERIES_BARS_COUNT);
   if(g_pending || (n > 0 && n != h_bars))
      ChartSetSymbolPeriod(0, _Symbol, _Period);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   if(h_fast != INVALID_HANDLE)
      IndicatorRelease(h_fast);
   if(h_slow != INVALID_HANDLE)
      IndicatorRelease(h_slow);
  }

//+------------------------------------------------------------------+
//| Load higher-TF times and EMA values. false = data not ready yet  |
//+------------------------------------------------------------------+
bool LoadHigher()
  {
   int n = (int)SeriesInfoInteger(_Symbol, g_tf, SERIES_BARS_COUNT);
   if(n <= 0)
      return(false);
   if(h_fast != INVALID_HANDLE && BarsCalculated(h_fast) < n)
      return(false);
   if(h_slow != INVALID_HANDLE && BarsCalculated(h_slow) < n)
      return(false);

   ArraySetAsSeries(h_time, false);
   int got = CopyTime(_Symbol, g_tf, 0, n, h_time);
   if(got <= 0)
      return(false);
   if(h_fast != INVALID_HANDLE && CopyBuffer(h_fast, 0, 0, got, h_fast_v) != got)
      return(false);
   if(h_slow != INVALID_HANDLE && CopyBuffer(h_slow, 0, 0, got, h_slow_v) != got)
      return(false);
   h_count = got;
   h_bars  = n;
   h_last  = h_time[got - 1];
   return(true);
  }

//+------------------------------------------------------------------+
//| Index of the last higher-TF bar with open time <= target, or -1  |
//+------------------------------------------------------------------+
int HigherIndex(const datetime target)
  {
   int lo = 0, hi = h_count - 1, res = -1;
   while(lo <= hi)
     {
      int mid = (lo + hi) / 2;
      if(h_time[mid] <= target)
        {
         res = mid;
         lo  = mid + 1;
        }
      else
         hi = mid - 1;
     }
   return(res);
  }

//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[], const double &high[],
                const double &low[], const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   ArraySetAsSeries(time, false);
   datetime newest = iTime(_Symbol, g_tf, 0);
   int  nbars  = (int)SeriesInfoInteger(_Symbol, g_tf, SERIES_BARS_COUNT);
   bool reload = (prev_calculated == 0 || h_count == 0 || newest != h_last || nbars != h_bars);
   if(reload && !LoadHigher())
     {
      g_pending = true;               // higher TF still loading: the timer will retry
      return(0);
     }
   g_pending = false;

   int start = (reload || prev_calculated == 0) ? 0 : prev_calculated - 1;
   int psec  = PeriodSeconds(_Period);
   int hsec  = PeriodSeconds(g_tf);

   for(int i = start; i < rates_total; i++)
     {
      int k;
      if(g_same)
         k = HigherIndex(time[i]);    // chart timeframe itself: the bar's own EMA, as usual
      else
        {
         // the higher-TF bar must close strictly before this chart bar ends:
         // open + hsec < time + psec  ->  open <= time + psec - hsec - 1
         k = HigherIndex(time[i] + psec - hsec - 1);
        }
      double f = (k >= 0 && h_fast != INVALID_HANDLE) ? h_fast_v[k] : EMPTY_VALUE;
      double s = (k >= 0 && h_slow != INVALID_HANDLE) ? h_slow_v[k] : EMPTY_VALUE;
      if(f == 0.0)
         f = EMPTY_VALUE;
      if(s == 0.0)
         s = EMPTY_VALUE;
      BufFast[i] = f;
      BufSlow[i] = s;
      BufTrend[i] = 0.0;
      if(f != EMPTY_VALUE && s != EMPTY_VALUE)
         BufTrend[i] = (f > s) ? 1.0 : ((f < s) ? -1.0 : 0.0);
     }
   return(rates_total);
  }
//+------------------------------------------------------------------+

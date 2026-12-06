//+------------------------------------------------------------------+
//|                                          ADX Auto Range.mq5      |
//|                                        Copyright 2026, phade     |
//+------------------------------------------------------------------+
#property copyright "phade 2026"
#property version   "1.86"
#property indicator_chart_window
#property indicator_buffers 3
#property indicator_plots   0
#property description "Filled rectangle around the candle highs and lows that opens"
#property description "when the ADX slope turns negative and ends when a"
#property description "candle closes beyond the range, or when trend strength rises again"


input group "ADX"
input ENUM_TIMEFRAMES InpAdxTimeframe = PERIOD_CURRENT; // ADX timeframe
input int             InpAdxPeriod    = 14;             // ADX period
input int             InpSlopeBars    = 2;              // Bars used for the ADX slope
input int             InpDeclineBars  = 1;              // Consecutive declining bars to open a range
input bool            InpEndOnStrengthRise = false;      // End the range when trend strength rises

input group "Range boxes"
input bool   InpDrawRectangles  = true;         // Draw range boxes
input bool   InpFillRectangles  = true;        // Box color filled
input color  InpRectColor       = clrGray;      // Box colour
input double InpBreakoutPercent = 10.0;         // Breakout margin (% of the breakout candle range)
input int    InpMinRangeBars    = 2;            // Minimum bars for a range to be drawn
input int    InpMaxBars         = 500;          // Max recent bars processed


#define RECT_PREFIX "ADXRG_"

//--- ADX handle and the timeframe actually used
int             g_adx_handle = INVALID_HANDLE;
ENUM_TIMEFRAMES g_adx_tf     = PERIOD_CURRENT;

//--- calculation buffers (index 0 = oldest bar, like the candles)
double g_adx_data[];   // chart aligned view of the ADX used on that bar
double g_neg[];        // 1.0 = trend strength weakening on that bar
double g_rise[];       // 1.0 = trend strength rising on that bar

//--- ADX scratch copies, series ordered (index 0 = newest bar):
//--- a bound indicator buffer cannot be used for a partial CopyBuffer
double g_adx_now[];    // chart timeframe copy
double g_adx_htf[];    // higher timeframe copy

//--- recalculation state
datetime g_last_bar_time     = 0;
datetime g_last_htf_bar_time = 0;

//--- rectangle name counter
int g_rect_seq = 0;


//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpAdxPeriod < 1)
     {
      Print("ADX Range Boxes: ADX period must be >= 1.");
      return(INIT_PARAMETERS_INCORRECT);
     }

   g_adx_tf = InpAdxTimeframe;
   if(g_adx_tf == PERIOD_CURRENT)
      g_adx_tf = (ENUM_TIMEFRAMES)Period();

//--- this indicator is intended for the chart time or a higher one
   if(g_adx_tf < _Period)
     {
      PrintFormat("ADX Range Boxes: ADX timeframe %s is lower than the chart timeframe %s. Using the chart timeframe instead.",
                  EnumToString(g_adx_tf), EnumToString((ENUM_TIMEFRAMES)Period()));
      g_adx_tf = (ENUM_TIMEFRAMES)Period();
     }

   g_adx_handle = iADX(_Symbol, g_adx_tf, InpAdxPeriod);
   if(g_adx_handle == INVALID_HANDLE)
     {
      Print("ADX Range Boxes: failed to create the iADX handle. Error ", GetLastError());
      return(INIT_FAILED);
     }

//--- bind the calculation buffers; the terminal sizes them on every call
   if(!SetIndexBuffer(0, g_adx_data, INDICATOR_CALCULATIONS) ||
      !SetIndexBuffer(1, g_neg,      INDICATOR_CALCULATIONS) ||
      !SetIndexBuffer(2, g_rise,     INDICATOR_CALCULATIONS))
     {
      Print("ADX Range Boxes: failed to bind the indicator buffers. Error ", GetLastError());
      return(INIT_FAILED);
     }

   g_last_bar_time     = 0;
   g_last_htf_bar_time = 0;
   g_rect_seq          = 0;

   ArraySetAsSeries(g_adx_htf, true);

   IndicatorSetString(INDICATOR_SHORTNAME,
                      StringFormat("ADX Range Boxes(%s, %d)", EnumToString(g_adx_tf), InpAdxPeriod));

   return(INIT_SUCCEEDED);
  }


//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   if(g_adx_handle != INVALID_HANDLE)
     {
      IndicatorRelease(g_adx_handle);
      g_adx_handle = INVALID_HANDLE;
     }

   ObjectsDeleteAll(0, RECT_PREFIX);
   g_rect_seq = 0;
   ChartRedraw(0);
  }


//+------------------------------------------------------------------+
//| Get starting LTF bar index based on HTF lookback depth           |
//+------------------------------------------------------------------+
int GetLtfStartBar(ENUM_TIMEFRAMES htf_period, int htf_lookback_bars, int total_ltf_bars, int prev_calc)
  {
   if(prev_calc == 0)
      return 0;

   datetime htf_time = iTime(_Symbol, htf_period, htf_lookback_bars);

   if(htf_time == 0)
      return MathMax(0, prev_calc - 1);

   int ltf_shift = iBarShift(_Symbol, (ENUM_TIMEFRAMES)Period(), htf_time, false);

   if(ltf_shift == -1)
      return MathMax(0, prev_calc - 1);

   int start_index = (total_ltf_bars - 1) - ltf_shift;

   return MathMax(0, start_index);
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
   if(rates_total < 2)
      return(0);

   if(BarsCalculated(g_adx_handle) < iBars(_Symbol, g_adx_tf))
      return(prev_calculated);

   int slope   = (int)MathMax(1, InpSlopeBars);
   int decline = (int)MathMax(1, InpDeclineBars);

   if(g_adx_tf == (ENUM_TIMEFRAMES)Period())
     {
      // --- CURRENT TIMEFRAME BLOCK ---
      int lookback = slope + decline;
      int start    = (prev_calculated == 0) ? 0 : prev_calculated - 1;
      if(start < 0)
         start = 0;
    
     int to_copy = rates_total - prev_calculated + 1;
      if(to_copy > rates_total)
         to_copy = rates_total;
      if(to_copy < lookback + 1)
         to_copy = (lookback + 1 > rates_total) ? rates_total : rates_total - prev_calculated + lookback + 1;

      int copied = CopyBuffer(g_adx_handle, 0, 0, to_copy, g_adx_now);
      if(copied <= 0)
         return(prev_calculated);

      int base = rates_total - copied;

      for(int i = start; i < rates_total; i++)
        {
         int shift = i - base;

         if(shift < 0 || shift >= copied)
           {
            g_neg[i]  = 0.0;
            g_rise[i] = 0.0;
            continue;
           }

         g_adx_data[i] = g_adx_now[shift];

         bool neg = true;
         for(int c = 0; c < decline; c++)
           {
            int a = shift - c;      // newer bar
            int b = a - slope;      // older bar

            if(b < 0)
              {
               neg = false;
               break;
              }

            if(g_adx_now[a] <= 0.0 || g_adx_now[b] <= 0.0)
              {
               neg = false;
               break;
              }

            if(g_adx_now[a] >= g_adx_now[b])
              {
               neg = false;
               break;
              }
           }
         g_neg[i] = neg ? 1.0 : 0.0;

         bool rising = false;
         int  ra     = shift;           // newer bar
         int  rb     = shift - slope;   // older bar
         if(rb >= 0 && g_adx_now[ra] > 0.0 && g_adx_now[rb] > 0.0)
            rising = (g_adx_now[ra] > g_adx_now[rb]);

         g_rise[i] = rising ? 1.0 : 0.0;
        }
     }
   else
     {
      // --- HIGHER TIMEFRAME BLOCK ---
      int htf_bars = iBars(_Symbol, g_adx_tf);
      if(htf_bars <= 0)
         htf_bars = BarsCalculated(g_adx_handle);
      if(htf_bars < 2)
         return(prev_calculated);

      int start_index = GetLtfStartBar(g_adx_tf, slope + decline + 1, rates_total, prev_calculated);

      int oldest_shift = iBarShift(_Symbol, g_adx_tf, time[start_index], false);
      int copy_bars    = htf_bars;
      if(oldest_shift >= 0 && oldest_shift + 2 < copy_bars)
         copy_bars = oldest_shift + 2;

      int copied = CopyBuffer(g_adx_handle, 0, 0, copy_bars, g_adx_htf);
      if(copied <= 0)
         return(prev_calculated);

      for(int i = start_index; i < rates_total; i++)
        {
         int raw_shift = iBarShift(_Symbol, g_adx_tf, time[i], false);

         if(raw_shift < 0)
           {
            g_neg[i]  = 0.0;
            g_rise[i] = 0.0;
            continue;
           }

         int shift = raw_shift + 1; //--- add 1 to reference the last CLOSED HTF bar (to avoid repaint)

         if(shift >= copied)
           {
            g_neg[i]  = 0.0;
            g_rise[i] = 0.0;
            continue;
           }

         //--- chart aligned view of the HTF ADX
         g_adx_data[i] = g_adx_htf[shift];

         bool neg = true;
         for(int c = 0; c < decline; c++)
           {
            int a = shift - c;      // newer HTF bar
            int b = a - slope;      // older HTF bar

            if(b < 0)
              {
               neg = false;
               break;
              }

            if(g_adx_htf[a] <= 0.0 || g_adx_htf[b] <= 0.0)
              {
               neg = false;
               break;
              }

            if(g_adx_htf[a] >= g_adx_htf[b])
              {
               neg = false;
               break;
              }
           }
         g_neg[i] = neg ? 1.0 : 0.0;

         bool rising = false;
         int  ra     = shift;           // newer HTF bar
         int  rb     = shift - slope;   // older HTF bar
         if(rb >= 0 && g_adx_htf[ra] > 0.0 && g_adx_htf[rb] > 0.0)
            rising = (g_adx_htf[ra] > g_adx_htf[rb]);

         g_rise[i] = rising ? 1.0 : 0.0;
        }
     }


   datetime last_bar = time[rates_total - 1];
   datetime htf_bar  = (g_adx_tf == (ENUM_TIMEFRAMES)Period()) ? 0 : iTime(_Symbol, g_adx_tf, 0);
   bool     new_bar  = (prev_calculated == 0) || (last_bar != g_last_bar_time) ||
                       (htf_bar != 0 && htf_bar != g_last_htf_bar_time);

   if(!InpDrawRectangles)
     {
      g_last_bar_time     = last_bar;
      g_last_htf_bar_time = htf_bar;
      return(rates_total);
     }

   if(!new_bar)
      return(rates_total);

   int last_closed = rates_total - 2;
   if(last_closed < 1)
      return(rates_total);

   int max_bars  = (InpMaxBars < 2) ? 2 : InpMaxBars;
   int first_bar = last_closed - (max_bars - 1);
   if(first_bar < 0)
      first_bar = 0;

   int scan_floor = first_bar - max_bars;
   if(scan_floor < 0)
      scan_floor = 0;
   while(first_bar > scan_floor && g_neg[first_bar - 1] > 0.5)
      first_bar--;

   //--- rebuild from scratch
   ObjectsDeleteAll(0, RECT_PREFIX);
   g_rect_seq = 0;

   BuildBoxes(first_bar, last_closed, time, open, high, low, close);

   g_last_bar_time     = last_bar;
   g_last_htf_bar_time = htf_bar;

   return(rates_total);
  }


//+------------------------------------------------------------------+
//| Manage the range boxes.                                          |
//+------------------------------------------------------------------+
void BuildBoxes(const int first_bar, const int last_bar,
                const datetime &time[], const double &open[],
                const double &high[], const double &low[], const double &close[])
  {
   int    min_bars = (InpMinRangeBars < 1) ? 1 : InpMinRangeBars;
   double pct      = (InpBreakoutPercent < 0.0) ? 0.0 : InpBreakoutPercent;

   bool      in_zone = false;
   datetime z_start = 0, z_end = 0;
   double    z_high  = 0.0, z_low = 0.0;
   int       z_bars  = 0;

   for(int i = first_bar; i <= last_bar; i++)
     {
      if(!in_zone)
        {
         if(g_neg[i] > 0.5)
           {
            in_zone = true;
            z_start = time[i];
            z_end   = time[i];
            z_high  = high[i];
            z_low   = low[i];
            z_bars  = 1;
           }
         continue;
        }

      double margin = (high[i] - low[i]) * pct / 100.0;
      bool   bear_break = (close[i] < open[i]) && (close[i] <= z_low  - margin);
      bool   bull_break = (close[i] > open[i]) && (close[i] >= z_high + margin);

      if(bear_break || bull_break || (InpEndOnStrengthRise && g_rise[i] > 0.5))
        {
         if(z_bars >= min_bars)
            DrawBox(z_start, z_end, z_high, z_low); // leave the box drawn after breaking out of the range
         in_zone = false;
         continue;
        }

      z_end = time[i];
      if(high[i] > z_high)
         z_high = high[i];
      if(low[i] < z_low)
         z_low = low[i];
      z_bars++;
     }

   if(in_zone && z_bars >= min_bars)
      DrawBox(z_start, z_end, z_high, z_low); // start drawing
  }


//+------------------------------------------------------------------+
//| Draw one filled rectangle around a group of bars                 |
//+------------------------------------------------------------------+
void DrawBox(const datetime t_start, const datetime t_end,
             const double high_price, const double low_price)
  {
   int ps = PeriodSeconds(PERIOD_CURRENT);
   if(ps <= 0)
      ps = 60;

   datetime left  = (datetime)((long)t_start - ps / 2);
   datetime right = (datetime)((long)t_end    + ps / 2);
   if(right <= left)
      right = left + ps;

   string name = RECT_PREFIX + (string)g_rect_seq;
   g_rect_seq++;

   if(!ObjectCreate(0, name, OBJ_RECTANGLE, 0, left, high_price, right, low_price))
     {
      Print("ADX Range Boxes: failed to create rectangle ", name, ". Error ", GetLastError());
      return;
     }

   ObjectSetInteger(0, name, OBJPROP_COLOR,      InpRectColor);
   ObjectSetInteger(0, name, OBJPROP_STYLE,      STYLE_SOLID);
   ObjectSetInteger(0, name, OBJPROP_WIDTH,      1);
   ObjectSetInteger(0, name, OBJPROP_FILL,       InpFillRectangles);
   ObjectSetInteger(0, name, OBJPROP_BACK,       true);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_SELECTED,   false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN,     true);
  }

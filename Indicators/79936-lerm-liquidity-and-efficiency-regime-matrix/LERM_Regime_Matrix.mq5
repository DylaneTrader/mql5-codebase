//+------------------------------------------------------------------+
//|                                           LERM_Regime_Matrix.mq5 |
//|                      Liquidity & Efficiency Regime Matrix (LERM) |
//|                                   Copyright 2026, Dario Cadeddu  |
//|                          https://www.mql5.com/en/users/dario.cadeddu |
//+------------------------------------------------------------------+
//| Classifies every bar into one of five market regimes by          |
//| combining three measurements:                                    |
//|  - Fractal Efficiency Ratio (FER): how directional price was     |
//|    over the last N bars (net move / total path).                 |
//|  - Compression Pressure: 1 - ATR(short)/ATR(long), clamped 0..1. |
//|  - Time-adjusted volume Z-Score: tick volume compared ONLY with  |
//|    bars from the same time-of-day slot over the previous days,   |
//|    so the normal session volume cycle does not create false      |
//|    spikes.                                                       |
//|                                                                  |
//| Regime_ID (buffer 3):                                            |
//|   0 = Noise                                                      |
//|  +1 = Bullish trend       -1 = Bearish trend                     |
//|  +2 = Bullish exhaustion  -2 = Bearish exhaustion                |
//|   5 = Compression (non-directional: do not use its sign)         |
//|                                                                  |
//| NOTE FOR EAs: bar 0 (still forming) uses partial tick volume and |
//| therefore REPAINTS. Read the buffers from shift >= 1 only.       |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Dario Cadeddu"
#property link      "https://www.mql5.com/en/users/dario.cadeddu"
#property version   "1.20"
#property description "Liquidity & Efficiency Regime Matrix: classifies bars into trend, compression, exhaustion and noise"
#property description "using Fractal Efficiency, ATR compression and a time-of-day adjusted volume Z-Score."
#property description "Bar 0 repaints: EAs should read buffers from shift 1."
#property indicator_separate_window
#property indicator_buffers 8
#property indicator_plots   2

//--- Plot 0: colored regime histogram
#property indicator_label1  "LERM Regime"
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_color1  clrDimGray, clrGoldenrod, clrLimeGreen, clrCrimson, clrDodgerBlue
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//--- Plot 1: efficiency curve (FER)
#property indicator_label2  "Efficiency Curve"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrSilver
#property indicator_style2  STYLE_SOLID
#property indicator_width2  1

//--- Volume filter used by the compression regime
enum ENUM_COMP_VOL_FILTER
  {
   COMP_VOL_IGNORE = 0, // Ignore volume
   COMP_VOL_LOW    = 1, // Volume Z <= threshold (quiet compression)
   COMP_VOL_HIGH   = 2  // Volume Z >= threshold (active accumulation)
  };

//--- Inputs
input int                  InpEfficiencyPeriod      = 14;    // Fractal Efficiency Ratio period
input int                  InpATRShortPeriod        = 7;     // Short ATR period (recent volatility)
input int                  InpATRLongPeriod         = 50;    // Long ATR period (reference volatility)
input int                  InpLookbackDays          = 25;    // Volume profile lookback in days (D1+: bars)
input int                  InpMinVolSamples         = 10;    // Minimum samples for the volume Z-Score
input double               InpTrendEffThreshold     = 0.42;  // FER threshold for trend regime [0..1]
input double               InpCompPressureMin       = 0.45;  // Minimum compression pressure [0..1]
input ENUM_COMP_VOL_FILTER InpCompVolFilter         = COMP_VOL_LOW; // Volume filter for compression
input double               InpCompVolZ              = 0.0;   // Volume Z-Score threshold for compression
input double               InpVolZSpikeThreshold    = 1.50;  // Volume Z-Score threshold for exhaustion
input double               InpMinWickRatio          = 0.45;  // Minimum wick/range ratio for rejection [0..1]
input double               InpMaxExhaustionFER      = 0.75;  // Maximum FER allowed for exhaustion [0..1]
input int                  InpExhaustionExtremeBars = 10;    // Exhaustion only at an N-bar extreme (0 = off)
input bool                 InpMatchDayOfWeek        = false; // Compare volume with same weekday only

//--- Buffers
// 0: Histogram value (INDICATOR_DATA)
// 1: Histogram color index (INDICATOR_COLOR_INDEX)
// 2: FER curve (INDICATOR_DATA)
// 3: Regime_ID for EAs (INDICATOR_CALCULATIONS)
// 4: Time-adjusted volume Z-Score for EAs (INDICATOR_CALCULATIONS)
// 5: Compression pressure [0..1] for EAs (INDICATOR_CALCULATIONS)
// 6: Short ATR (internal)
// 7: Long ATR (internal)
double ExtHistBuffer[];
double ExtHistColorBuffer[];
double ExtEffCurveBuffer[];
double ExtRegimeIDBuffer[];
double ExtVolZScoreBuffer[];
double ExtCompPressureBuffer[];
double ExtATRShortBuffer[];
double ExtATRLongBuffer[];

//--- Handles
int    g_atr_short_handle = INVALID_HANDLE;
int    g_atr_long_handle  = INVALID_HANDLE;

//--- Timeframe configuration
bool   g_intraday_subhour = false;
bool   g_intraday_hourly  = false;
int    g_min_bars         = 0;

//--- "Previous bar in the same time slot" chain
#define LERM_SLOT_KEYS 10080           // 7 days * 1440 minutes
int    g_prev_same_slot[];             // index of previous bar with the same slot (-1 = none)
int    g_last_idx_for_slot[LERM_SLOT_KEYS];
int    g_chain_built = 0;              // number of bars already linked

//--- Regime codes (sign = direction)
enum ENUM_LERM_REGIME
  {
   REGIME_EXHAUSTION_BEAR = -2,
   REGIME_TREND_BEAR      = -1,
   REGIME_NOISE           =  0,
   REGIME_TREND_BULL      =  1,
   REGIME_EXHAUSTION_BULL =  2,
   REGIME_COMPRESSION     =  5
  };

//+------------------------------------------------------------------+
//| True if the value is a valid, non-empty number                   |
//+------------------------------------------------------------------+
bool IsValidValue(const double val)
  {
   return (MathIsValidNumber(val) && val < EMPTY_VALUE / 2.0 && val > -EMPTY_VALUE / 2.0);
  }

//+------------------------------------------------------------------+
//| Clear all buffers and the time-slot chain                        |
//+------------------------------------------------------------------+
void ResetAll()
  {
   ArrayInitialize(ExtHistBuffer, 0.0);
   ArrayInitialize(ExtHistColorBuffer, 0.0);
   ArrayInitialize(ExtEffCurveBuffer, 0.0);
   ArrayInitialize(ExtRegimeIDBuffer, 0.0);
   ArrayInitialize(ExtVolZScoreBuffer, 0.0);
   ArrayInitialize(ExtCompPressureBuffer, 0.0);
   ArrayInitialize(ExtATRShortBuffer, 0.0);
   ArrayInitialize(ExtATRLongBuffer, 0.0);

   ArrayInitialize(g_last_idx_for_slot, -1);
   g_chain_built = 0;
  }

//+------------------------------------------------------------------+
//| Initialization                                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpEfficiencyPeriod < 2 || InpATRShortPeriod < 2 || InpATRLongPeriod <= InpATRShortPeriod ||
      InpLookbackDays < 1 || InpMinVolSamples < 3 ||
      InpExhaustionExtremeBars < 0 || InpExhaustionExtremeBars > 500 ||
      !MathIsValidNumber(InpTrendEffThreshold) || InpTrendEffThreshold < 0.0 || InpTrendEffThreshold > 1.0 ||
      !MathIsValidNumber(InpCompPressureMin) || InpCompPressureMin < 0.0 || InpCompPressureMin > 1.0 ||
      !MathIsValidNumber(InpCompVolZ) || MathAbs(InpCompVolZ) >= 100.0 ||
      !MathIsValidNumber(InpVolZSpikeThreshold) || MathAbs(InpVolZSpikeThreshold) >= 100.0 ||
      !MathIsValidNumber(InpMinWickRatio) || InpMinWickRatio < 0.0 || InpMinWickRatio > 1.0 ||
      !MathIsValidNumber(InpMaxExhaustionFER) || InpMaxExhaustionFER < 0.0 || InpMaxExhaustionFER > 1.0)
     {
      Print("LERM: invalid input parameters.");
      return(INIT_PARAMETERS_INCORRECT);
     }

   SetIndexBuffer(0, ExtHistBuffer, INDICATOR_DATA);
   SetIndexBuffer(1, ExtHistColorBuffer, INDICATOR_COLOR_INDEX);
   SetIndexBuffer(2, ExtEffCurveBuffer, INDICATOR_DATA);
   SetIndexBuffer(3, ExtRegimeIDBuffer, INDICATOR_CALCULATIONS);
   SetIndexBuffer(4, ExtVolZScoreBuffer, INDICATOR_CALCULATIONS);
   SetIndexBuffer(5, ExtCompPressureBuffer, INDICATOR_CALCULATIONS);
   SetIndexBuffer(6, ExtATRShortBuffer, INDICATOR_CALCULATIONS);
   SetIndexBuffer(7, ExtATRLongBuffer, INDICATOR_CALCULATIONS);

   ArraySetAsSeries(ExtHistBuffer, false);
   ArraySetAsSeries(ExtHistColorBuffer, false);
   ArraySetAsSeries(ExtEffCurveBuffer, false);
   ArraySetAsSeries(ExtRegimeIDBuffer, false);
   ArraySetAsSeries(ExtVolZScoreBuffer, false);
   ArraySetAsSeries(ExtCompPressureBuffer, false);
   ArraySetAsSeries(ExtATRShortBuffer, false);
   ArraySetAsSeries(ExtATRLongBuffer, false);

   g_atr_short_handle = iATR(_Symbol, _Period, InpATRShortPeriod);
   g_atr_long_handle  = iATR(_Symbol, _Period, InpATRLongPeriod);

   if(g_atr_short_handle == INVALID_HANDLE || g_atr_long_handle == INVALID_HANDLE)
     {
      Print("LERM: unable to create iATR handles.");
      return(INIT_FAILED);
     }

   int sec_per_bar    = PeriodSeconds(_Period);
   g_intraday_subhour = (sec_per_bar > 0 && sec_per_bar < 3600);
   g_intraday_hourly  = (sec_per_bar > 0 && sec_per_bar < 86400);

   g_min_bars = MathMax(InpEfficiencyPeriod + 1, InpATRLongPeriod + 2);
   g_min_bars = MathMax(g_min_bars, InpExhaustionExtremeBars + 1);

   PlotIndexSetInteger(0, PLOT_DRAW_BEGIN, g_min_bars);
   PlotIndexSetInteger(1, PLOT_DRAW_BEGIN, g_min_bars);

   ArrayInitialize(g_last_idx_for_slot, -1);
   g_chain_built = 0;

   IndicatorSetInteger(INDICATOR_DIGITS, 4);
   string short_name = StringFormat("LERM (%d, %d/%d, %dd)",
                                    InpEfficiencyPeriod, InpATRShortPeriod, InpATRLongPeriod, InpLookbackDays);
   IndicatorSetString(INDICATOR_SHORTNAME, short_name);

   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Deinitialization                                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   if(g_atr_short_handle != INVALID_HANDLE)
      IndicatorRelease(g_atr_short_handle);
   if(g_atr_long_handle != INVALID_HANDLE)
      IndicatorRelease(g_atr_long_handle);
  }

//+------------------------------------------------------------------+
//| Time-slot key of a timestamp [0..LERM_SLOT_KEYS-1]               |
//+------------------------------------------------------------------+
int SlotKey(const datetime t)
  {
   MqlDateTime dt;
   TimeToStruct(t, dt);

   int key = 0;
   if(g_intraday_subhour)
      key = dt.hour * 60 + dt.min;
   else
      if(g_intraday_hourly)
         key = dt.hour;

   if(InpMatchDayOfWeek)
      key += dt.day_of_week * 1440;

   return key;
  }

//+------------------------------------------------------------------+
//| Extend the same-slot chain up to rates_total                     |
//+------------------------------------------------------------------+
void BuildSlotChain(const int rates_total, const datetime &time[])
  {
   if(ArraySize(g_prev_same_slot) < rates_total)
      ArrayResize(g_prev_same_slot, rates_total, 1000);

   for(int i = g_chain_built; i < rates_total; i++)
     {
      int key = SlotKey(time[i]);
      g_prev_same_slot[i]      = g_last_idx_for_slot[key];
      g_last_idx_for_slot[key] = i;
     }
   g_chain_built = rates_total;
  }

//+------------------------------------------------------------------+
//| Tick volume Z-Score versus the same time slot (Welford, sample   |
//| variance). Uses only bars before idx: no look-ahead.             |
//+------------------------------------------------------------------+
double CalcVolumeZScore(const int idx,
                        const datetime &time[],
                        const long &tick_volume[])
  {
// Intraday: calendar-day window. D1 and above: sample-count window.
   bool     by_time     = g_intraday_hourly;
   datetime min_time    = time[idx] - (datetime)((long)InpLookbackDays * 86400LL);
   int      max_samples = by_time ? INT_MAX : MathMax(InpLookbackDays, InpMinVolSamples);

   int    count = 0;
   double mean  = 0.0;
   double m2    = 0.0;

   int j = g_prev_same_slot[idx];
   while(j >= 0)
     {
      if(by_time && time[j] < min_time)
         break;

      double x = (double)tick_volume[j];
      count++;
      double delta = x - mean;
      mean += delta / count;
      m2   += delta * (x - mean);

      if(count >= max_samples)
         break;

      j = g_prev_same_slot[j];
     }

   if(count < InpMinVolSamples)
      return 0.0;

   double variance = m2 / (count - 1);
   double stddev   = (variance > 0.0) ? MathSqrt(variance) : 0.0;
   stddev = MathMax(1.0, stddev);  // tick volume is an integer: 1 tick is the minimum resolution

   double z = ((double)tick_volume[idx] - mean) / stddev;
   return MathMax(-3.0, MathMin(5.0, z));
  }

//+------------------------------------------------------------------+
//| Fractal Efficiency Ratio over [idx - period + 1 .. idx]          |
//+------------------------------------------------------------------+
double CalcFER(const int idx, const int period, const double &close[])
  {
   if(idx < period || period < 1)
      return 0.0;

   int start = idx - period + 1;
   double net_move = MathAbs(close[idx] - close[start - 1]);
   double path_sum = 0.0;

   for(int k = start; k <= idx; k++)
      path_sum += MathAbs(close[k] - close[k - 1]);

   if(path_sum <= _Point)
      return 0.0;

   return MathMin(1.0, net_move / path_sum);
  }

//+------------------------------------------------------------------+
//| Compression pressure [0..1]: high = compressed volatility        |
//+------------------------------------------------------------------+
double CalcCompressionPressure(const double atr_short, const double atr_long)
  {
   if(!IsValidValue(atr_short) || !IsValidValue(atr_long))
      return 0.0;

   if(atr_short <= 0.0 || atr_long <= _Point)
      return 0.0;

   double pressure = 1.0 - (atr_short / atr_long);
   return MathMax(0.0, MathMin(1.0, pressure));
  }

//+------------------------------------------------------------------+
//| True if high[idx] is the highest of the previous n bars          |
//+------------------------------------------------------------------+
bool IsLocalHigh(const int idx, const int n, const double &high[])
  {
   if(n <= 0)
      return true;
   for(int k = idx - n; k < idx; k++)
      if(high[k] > high[idx])
         return false;
   return true;
  }

//+------------------------------------------------------------------+
//| True if low[idx] is the lowest of the previous n bars            |
//+------------------------------------------------------------------+
bool IsLocalLow(const int idx, const int n, const double &low[])
  {
   if(n <= 0)
      return true;
   for(int k = idx - n; k < idx; k++)
      if(low[k] < low[idx])
         return false;
   return true;
  }

//+------------------------------------------------------------------+
//| Volume condition for the compression regime                      |
//+------------------------------------------------------------------+
bool CompressionVolumeOK(const double vol_z)
  {
   switch(InpCompVolFilter)
     {
      case COMP_VOL_LOW:
         return (vol_z <= InpCompVolZ);
      case COMP_VOL_HIGH:
         return (vol_z >= InpCompVolZ);
      default:
         return true;
     }
  }

//+------------------------------------------------------------------+
//| Copy the last `count` bars of an ATR handle into the             |
//| chronological buffer `dest` (0 = oldest bar)                     |
//+------------------------------------------------------------------+
bool UpdateATRBufferSeries(const int handle,
                           const int count_from_current,
                           const int rates_total,
                           double &dest[])
  {
   if(count_from_current <= 0)
      return true;

   if(BarsCalculated(handle) < rates_total)
      return false;

   int count = MathMin(count_from_current, rates_total);

   double temp[];
   ArraySetAsSeries(temp, true);
   int copied = CopyBuffer(handle, 0, 0, count, temp);
   if(copied != count)
      return false;

   for(int shift = 0; shift < count; shift++)
     {
      int chron_idx = (rates_total - 1) - shift;
      double v = temp[shift];
      dest[chron_idx] = IsValidValue(v) ? v : 0.0;
     }

   return true;
  }

//+------------------------------------------------------------------+
//| Main calculation (incremental)                                   |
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
   if(rates_total < g_min_bars)
      return 0;

   int effective_prev = (rates_total < prev_calculated) ? 0 : prev_calculated;
   int new_bars = (effective_prev > 0) ? (rates_total - effective_prev) : rates_total;

   int start_idx;
   int copy_count;

   if(effective_prev <= 0 || new_bars > 2)
     {
      start_idx  = g_min_bars;
      copy_count = rates_total;
      ResetAll();
     }
   else
      if(new_bars > 0)
        {
         start_idx  = MathMax(g_min_bars, effective_prev - 2);
         copy_count = new_bars + 2;
        }
      else
        {
         start_idx  = MathMax(g_min_bars, rates_total - 1);
         copy_count = 1;
        }

   if(!UpdateATRBufferSeries(g_atr_short_handle, copy_count, rates_total, ExtATRShortBuffer))
      return (effective_prev > 0 && new_bars > 2) ? 0 : effective_prev;

   if(!UpdateATRBufferSeries(g_atr_long_handle, copy_count, rates_total, ExtATRLongBuffer))
      return (effective_prev > 0 && new_bars > 2) ? 0 : effective_prev;

   BuildSlotChain(rates_total, time);

   for(int i = start_idx; i < rates_total; i++)
     {
      double fer        = CalcFER(i, InpEfficiencyPeriod, close);
      double vol_z      = CalcVolumeZScore(i, time, tick_volume);
      double comp_press = CalcCompressionPressure(ExtATRShortBuffer[i], ExtATRLongBuffer[i]);

      double vol_weight     = MathMax(0.25, MathMin(2.5, 1.0 + (vol_z * 0.35)));
      double weighted_score = fer * vol_weight;

      // Direction over the same window as the FER (not the single candle)
      double direction = close[i] - close[i - InpEfficiencyPeriod];
      double net_move  = MathAbs(direction);

      // Current candle geometry (used for exhaustion only)
      double raw_range  = high[i] - low[i];
      double upper_wick = MathMax(0.0, high[i] - MathMax(open[i], close[i]));
      double lower_wick = MathMax(0.0, MathMin(open[i], close[i]) - low[i]);
      double max_wick_ratio = (raw_range > 0.0) ? (MathMax(upper_wick, lower_wick) / raw_range) : 0.0;

      int regime_id = REGIME_NOISE;
      int color_idx = 0; // 0: Noise, 1: Compression, 2: Bull trend, 3: Bear trend, 4: Exhaustion

      bool exhaustion = false;
      if(vol_z >= InpVolZSpikeThreshold && max_wick_ratio >= InpMinWickRatio && fer <= InpMaxExhaustionFER)
        {
         if(upper_wick >= lower_wick && IsLocalHigh(i, InpExhaustionExtremeBars, high))
           {
            regime_id      = REGIME_EXHAUSTION_BEAR;
            weighted_score = -MathAbs(weighted_score);
            exhaustion     = true;
           }
         else
            if(lower_wick > upper_wick && IsLocalLow(i, InpExhaustionExtremeBars, low))
              {
               regime_id      = REGIME_EXHAUSTION_BULL;
               weighted_score = MathAbs(weighted_score);
               exhaustion     = true;
              }
         if(exhaustion)
            color_idx = 4;
        }

      if(!exhaustion)
        {
         if(fer >= InpTrendEffThreshold && net_move > _Point)
           {
            if(direction > 0.0)
              {
               regime_id      = REGIME_TREND_BULL;
               weighted_score = MathAbs(weighted_score);
               color_idx      = 2;
              }
            else
              {
               regime_id      = REGIME_TREND_BEAR;
               weighted_score = -MathAbs(weighted_score);
               color_idx      = 3;
              }
           }
         else
            if(comp_press >= InpCompPressureMin && CompressionVolumeOK(vol_z))
              {
               regime_id      = REGIME_COMPRESSION;
               weighted_score = MathAbs(weighted_score) * 0.5;
               color_idx      = 1;
              }
            else
              {
               regime_id      = REGIME_NOISE;
               weighted_score = (direction >= 0.0 ? 1.0 : -1.0) * (fer * 0.25);
               color_idx      = 0;
              }
        }

      ExtHistBuffer[i]         = weighted_score;
      ExtHistColorBuffer[i]    = (double)color_idx;
      ExtEffCurveBuffer[i]     = fer;
      ExtRegimeIDBuffer[i]     = (double)regime_id;
      ExtVolZScoreBuffer[i]    = vol_z;
      ExtCompPressureBuffer[i] = comp_press;
     }

   return(rates_total);
  }
//+------------------------------------------------------------------+

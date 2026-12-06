//+------------------------------------------------------------------+
//|                              RollingVWAPDeviationRegimeFilter.mq5 |
//|                                  Copyright 2026, Habeeb Olamide Abdulazeez |
//|                                    https://www.mql5.com/en/users/ |
//+------------------------------------------------------------------+
#property copyright "Habeeb Olamide Abdulazeez"
#property link      "https://www.mql5.com/en/users/"
#property version   "1.00"
#property description "Classifies the market into trending vs ranging regimes by "
#property description "measuring how far and how persistently price deviates (in "
#property description "standard-deviation units) from a rolling, volume-weighted VWAP."

#property indicator_separate_window
#property indicator_buffers 4
#property indicator_plots   2
#property indicator_level1  0.0

//--- Plot 1: raw Z-Score line
#property indicator_label1  "VWAP Deviation Z-Score"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrDodgerBlue
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//--- Plot 2: regime-colored histogram (same value as Z-Score, colored by regime state)
#property indicator_label2  "Regime"
#property indicator_type2   DRAW_COLOR_HISTOGRAM
#property indicator_color2  clrLimeGreen,clrSilver,clrCrimson
#property indicator_style2  STYLE_SOLID
#property indicator_width2  3

//--- Applied price choices for the VWAP typical-price calculation
enum ENUM_VWAP_PRICE
  {
   VWAP_PRICE_TYPICAL = 0, // Typical (H+L+C)/3
   VWAP_PRICE_CLOSE   = 1, // Close
   VWAP_PRICE_MEDIAN  = 2, // Median (H+L)/2
   VWAP_PRICE_WEIGHTED= 3  // Weighted (H+L+2*C)/4
  };

//--- Inputs
input int             InpVWAPPeriod      = 50;                  // Rolling VWAP lookback (bars)
input int             InpStdDevPeriod    = 50;                  // Std-dev lookback for the Z-Score (bars)
input double          InpZThreshold      = 1.5;                 // Z-Score threshold that defines a "breach"
input int             InpConsecutiveBars = 3;                   // Bars beyond threshold required to confirm a trend regime
input ENUM_VWAP_PRICE InpAppliedPrice    = VWAP_PRICE_TYPICAL;   // Price source for VWAP calculation
input bool            InpUseRealVolume   = false;                // Use real volume instead of tick volume

//--- Indicator buffers
double ZScoreBuffer[];       // Plot 0 — raw Z-Score line
double RegimeValueBuffer[];  // Plot 1 — histogram value (mirrors Z-Score)
double RegimeColorBuffer[];  // Plot 1 — color index: 0=bull trend, 1=range, 2=bear trend
double DevBuffer[];          // Calculation-only — raw deviation (close - rolling VWAP)

int MinBars;

//+------------------------------------------------------------------+
//| Custom indicator initialization function                          |
//+------------------------------------------------------------------+
int OnInit()
  {
   SetIndexBuffer(0, ZScoreBuffer,      INDICATOR_DATA);
   SetIndexBuffer(1, RegimeValueBuffer, INDICATOR_DATA);
   SetIndexBuffer(2, RegimeColorBuffer, INDICATOR_COLOR_INDEX);
   SetIndexBuffer(3, DevBuffer,         INDICATOR_CALCULATIONS);

   ArraySetAsSeries(ZScoreBuffer,      false);
   ArraySetAsSeries(RegimeValueBuffer, false);
   ArraySetAsSeries(RegimeColorBuffer, false);
   ArraySetAsSeries(DevBuffer,         false);

   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);

   PlotIndexSetString(0, PLOT_LABEL, "VWAP Deviation Z-Score");
   PlotIndexSetString(1, PLOT_LABEL, "Regime");

   IndicatorSetString(INDICATOR_SHORTNAME,
      StringFormat("RollingVWAPDeviationRegimeFilter(%d,%d,%.2f)",
                   InpVWAPPeriod, InpStdDevPeriod, InpZThreshold));
   IndicatorSetInteger(INDICATOR_DIGITS, 3);

   MinBars = MathMax(InpVWAPPeriod, InpStdDevPeriod);

   if(InpVWAPPeriod < 2 || InpStdDevPeriod < 2)
     {
      Print("RollingVWAPDeviationRegimeFilter: periods must be >= 2.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpConsecutiveBars < 1)
     {
      Print("RollingVWAPDeviationRegimeFilter: InpConsecutiveBars must be >= 1.");
      return(INIT_PARAMETERS_INCORRECT);
     }

   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Returns the applied price for bar i based on InpAppliedPrice       |
//+------------------------------------------------------------------+
double GetAppliedPrice(const int i,
                        const double &open[],
                        const double &high[],
                        const double &low[],
                        const double &close[])
  {
   switch(InpAppliedPrice)
     {
      case VWAP_PRICE_CLOSE:
         return(close[i]);
      case VWAP_PRICE_MEDIAN:
         return((high[i] + low[i]) / 2.0);
      case VWAP_PRICE_WEIGHTED:
         return((high[i] + low[i] + 2.0 * close[i]) / 4.0);
      case VWAP_PRICE_TYPICAL:
      default:
         return((high[i] + low[i] + close[i]) / 3.0);
     }
  }

//+------------------------------------------------------------------+
//| Custom indicator iteration function                                |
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
   if(rates_total < MinBars + 1)
      return(0);

   int start = (prev_calculated == 0) ? MinBars : prev_calculated - 1;
   if(start < MinBars)
      start = MinBars;

   for(int i = start; i < rates_total; i++)
     {
      //--- rolling, volume-weighted VWAP over the last InpVWAPPeriod bars
      double sumPV = 0.0;
      double sumV  = 0.0;
      for(int j = i - InpVWAPPeriod + 1; j <= i; j++)
        {
         double price = GetAppliedPrice(j, open, high, low, close);
         double vol   = InpUseRealVolume ? (double)volume[j] : (double)tick_volume[j];
         if(vol <= 0.0)
            vol = 1.0; // guard against symbols that report zero volume
         sumPV += price * vol;
         sumV  += vol;
        }
      double vwap = (sumV > 0.0) ? sumPV / sumV : close[i];

      //--- deviation of close from the rolling VWAP
      DevBuffer[i] = close[i] - vwap;

      //--- rolling standard deviation of that deviation series
      double sumDev   = 0.0;
      double sumDevSq = 0.0;
      for(int k = i - InpStdDevPeriod + 1; k <= i; k++)
        {
         sumDev   += DevBuffer[k];
         sumDevSq += DevBuffer[k] * DevBuffer[k];
        }
      double meanDev  = sumDev / InpStdDevPeriod;
      double variance = sumDevSq / InpStdDevPeriod - meanDev * meanDev;
      if(variance < 0.0)
         variance = 0.0;
      double stdDev = MathSqrt(variance);

      double zscore = (stdDev > 0.0000001) ? DevBuffer[i] / stdDev : 0.0;
      ZScoreBuffer[i] = zscore;

      //--- regime classification: count consecutive bars beyond the threshold
      int consBull = 0;
      int consBear = 0;
      for(int k = 0; k < InpConsecutiveBars; k++)
        {
         int idx = i - k;
         if(idx < MinBars)
            break;
         if(ZScoreBuffer[idx] > InpZThreshold)
            consBull++;
         if(ZScoreBuffer[idx] < -InpZThreshold)
            consBear++;
        }

      int regimeColor;
      if(consBull >= InpConsecutiveBars)
         regimeColor = 0; // bull trend regime
      else if(consBear >= InpConsecutiveBars)
         regimeColor = 2; // bear trend regime
      else
         regimeColor = 1; // ranging / mean-reverting regime

      RegimeValueBuffer[i] = zscore;
      RegimeColorBuffer[i] = (double)regimeColor;
     }

   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                         |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   Comment("");
  }
//+------------------------------------------------------------------+

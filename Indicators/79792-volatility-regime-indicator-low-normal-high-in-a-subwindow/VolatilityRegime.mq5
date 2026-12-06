//+------------------------------------------------------------------+
//|                                               VolatilityRegime.mq5 |
//|                                         Copyright 2026, Author   |
//|                                         https://www.mql5.com     |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Author"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Volatility Regime indicator: Low, Normal or High volatility."
#property description "The current ATR is ranked against its own recent history (percent rank);"
#property description "the rank is plotted as a histogram colored by the regime."

#property indicator_separate_window
#property indicator_buffers 6
#property indicator_plots   1

//--- plot 1: percent rank of the volatility, 3 colors:
//--- 0 = Low regime, 1 = Normal regime, 2 = High regime
#property indicator_label1  "Volatility Rank"
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_color1  clrDodgerBlue,clrGray,clrOrangeRed
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//--- inputs
input group "Volatility"
input int    InpATRPeriod        = 14;          // ATR period (2 or more)
input bool   InpNormalize        = true;        // Measure ATR as % of the close (false = in price units)

input group "Regime"
input int    InpLookback         = 100;         // History for the percent rank, bars (10 or more)
input double InpLowPercentile    = 25.0;        // Rank at or below this value = Low regime (0-100)
input double InpHighPercentile   = 75.0;        // Rank at or above this value = High regime (0-100)

input group "Alerts"
input bool   InpAlertOnChange    = false;       // Alert when the regime changes on a closed bar

input group "Display"
input bool   InpShowInfoLabel    = true;        // Show label with regime, rank and ATR
input color  InpLabelColor       = clrSilver;   // Info label color

//--- indicator buffers
double BufRank[];     // percent rank of the volatility, 0..100 (histogram)
double BufColor[];    // regime / color index: 0 Low, 1 Normal, 2 High
double CalcTR[];      // true range of every bar
double CalcATR[];     // ATR (Wilder smoothing)
double CalcVol[];     // volatility measure: ATR or ATR in % of the close
double CalcCount[];   // number of consecutive bars in the same regime

//--- globals
int      g_firstATR  = 0;   // first bar with a valid ATR
int      g_firstRank = 0;   // first bar with a valid percent rank
datetime g_alertTime = 0;   // time of the bar that was alerted last
string   g_prefix    = "";  // prefix of the chart objects created by this instance

//+------------------------------------------------------------------+
//| Returns the name of a regime                                     |
//+------------------------------------------------------------------+
string RegimeName(const int regime)
  {
   if(regime <= 0)
      return("LOW");
   if(regime == 1)
      return("NORMAL");
   return("HIGH");
  }
//+------------------------------------------------------------------+
//| Creates/updates the info label in the indicator subwindow        |
//+------------------------------------------------------------------+
void UpdateInfoLabel(const int last)
  {
   int win = ChartWindowFind();
   if(win < 0)
      return;

   string name = g_prefix + "Info";
   if(ObjectFind(0, name) < 0)
     {
      if(!ObjectCreate(0, name, OBJ_LABEL, win, 0, 0))
         return;
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_XDISTANCE, 8);
      ObjectSetInteger(0, name, OBJPROP_YDISTANCE, 18);
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 8);
      ObjectSetString(0, name, OBJPROP_FONT, "Arial");
      ObjectSetInteger(0, name, OBJPROP_COLOR, InpLabelColor);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }

   string text = "Regime: n/a";
   if(BufRank[last] != EMPTY_VALUE)
     {
      string atr = InpNormalize ? DoubleToString(CalcVol[last], 3) + "%"
                   : DoubleToString(CalcVol[last] / _Point, 0) + " pts";
      text = StringFormat("Regime %s (%d bars) | Rank %.0f | ATR %s",
                          RegimeName((int)BufColor[last]), (int)CalcCount[last], BufRank[last], atr);
     }
   ObjectSetString(0, name, OBJPROP_TEXT, text);
  }
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- validate inputs
   if(InpATRPeriod < 2 || InpLookback < 10)
     {
      Print("InpATRPeriod must be 2 or more and InpLookback 10 or more.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpLowPercentile <= 0.0 || InpHighPercentile >= 100.0 || InpLowPercentile >= InpHighPercentile)
     {
      Print("Percentiles must satisfy: 0 < InpLowPercentile < InpHighPercentile < 100.");
      return(INIT_PARAMETERS_INCORRECT);
     }

   g_firstATR  = InpATRPeriod - 1;
   g_firstRank = g_firstATR + InpLookback;

//--- indicator buffers
   SetIndexBuffer(0, BufRank,   INDICATOR_DATA);
   SetIndexBuffer(1, BufColor,  INDICATOR_COLOR_INDEX);
   SetIndexBuffer(2, CalcTR,    INDICATOR_CALCULATIONS);
   SetIndexBuffer(3, CalcATR,   INDICATOR_CALCULATIONS);
   SetIndexBuffer(4, CalcVol,   INDICATOR_CALCULATIONS);
   SetIndexBuffer(5, CalcCount, INDICATOR_CALCULATIONS);

   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetInteger(0, PLOT_DRAW_BEGIN, g_firstRank);

//--- fixed scale 0..100 with dotted levels at the two percentiles
   IndicatorSetInteger(INDICATOR_DIGITS, 1);
   IndicatorSetDouble(INDICATOR_MINIMUM, 0.0);
   IndicatorSetDouble(INDICATOR_MAXIMUM, 100.0);
   IndicatorSetInteger(INDICATOR_LEVELS, 2);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 0, InpLowPercentile);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 1, InpHighPercentile);
   for(int k = 0; k < 2; k++)
     {
      IndicatorSetInteger(INDICATOR_LEVELCOLOR, k, clrDimGray);
      IndicatorSetInteger(INDICATOR_LEVELSTYLE, k, STYLE_DOT);
     }

   IndicatorSetString(INDICATOR_SHORTNAME,
                      "Volatility Regime (ATR " + IntegerToString(InpATRPeriod) +
                      ", Rank " + IntegerToString(InpLookback) + ")");

   g_prefix = "VOLR_" + IntegerToString((long)GetMicrosecondCount()) + "_";
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//--- remove every object created by this instance
   ObjectsDeleteAll(0, g_prefix);
   ChartRedraw(0);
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
   if(rates_total < g_firstRank + 3)
      return(0);

   int start;
   if(prev_calculated == 0)
     {
      //--- full recalculation: clear all buffers and objects
      ArrayInitialize(BufRank,  EMPTY_VALUE);
      ArrayInitialize(BufColor, 0.0);
      ArrayInitialize(CalcTR,   0.0);
      ArrayInitialize(CalcATR,  0.0);
      ArrayInitialize(CalcVol,  0.0);
      ArrayInitialize(CalcCount, 0.0);
      ObjectsDeleteAll(0, g_prefix);
      start = 0;
     }
   else
     {
      //--- incremental update: only the forming bar and new bars
      start = prev_calculated - 1;
     }

   for(int i = start; i < rates_total && !IsStopped(); i++)
     {
      //--- 1) true range
      double tr = high[i] - low[i];
      if(i > 0)
         tr = MathMax(high[i], close[i - 1]) - MathMin(low[i], close[i - 1]);
      CalcTR[i] = tr;

      if(i < g_firstATR)
         continue;

      //--- 2) ATR with Wilder smoothing: the first value is a simple average of the first TRs
      if(i == g_firstATR)
        {
         double sum = 0.0;
         for(int k = 0; k <= i; k++)
            sum += CalcTR[k];
         CalcATR[i] = sum / InpATRPeriod;
        }
      else
         CalcATR[i] = (CalcATR[i - 1] * (InpATRPeriod - 1) + tr) / InpATRPeriod;

      //--- 3) volatility measure: ATR in price units or in percent of the close
      CalcVol[i] = InpNormalize ? CalcATR[i] / close[i] * 100.0 : CalcATR[i];

      if(i < g_firstRank)
         continue;

      //--- 4) percent rank: share of the previous InpLookback values below the current one
      int below = 0;
      for(int k = i - InpLookback; k < i; k++)
         if(CalcVol[k] < CalcVol[i])
            below++;
      double rank = 100.0 * (double)below / (double)InpLookback;

      //--- 5) regime from the rank
      int regime = 1;
      if(rank <= InpLowPercentile)
         regime = 0;
      else
         if(rank >= InpHighPercentile)
            regime = 2;

      BufRank[i]  = rank;
      BufColor[i] = (double)regime;

      //--- number of consecutive bars in the same regime
      CalcCount[i] = (i > g_firstRank && (int)BufColor[i - 1] == regime) ? CalcCount[i - 1] + 1.0 : 1.0;
     }

//--- alert: regime change between the two last closed bars (never for the history at start)
   int last = rates_total - 1;
   if(InpAlertOnChange && last - 2 > g_firstRank)
     {
      datetime closedTime = time[last - 1];
      if(prev_calculated == 0)
         g_alertTime = closedTime;
      else
         if(closedTime > g_alertTime)
           {
            g_alertTime = closedTime;
            int now  = (int)BufColor[last - 1];
            int then = (int)BufColor[last - 2];
            if(now != then)
               Alert(_Symbol, " ", StringSubstr(EnumToString((ENUM_TIMEFRAMES)_Period), 7),
                     ": volatility regime changed from ", RegimeName(then), " to ", RegimeName(now));
           }
     }

//--- info label refers to the last (forming) bar
   if(InpShowInfoLabel)
     {
      UpdateInfoLabel(last);
      ChartRedraw(0);
     }

   return(rates_total);
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//|                                                     AtrBands.mq5 |
//|                                     Copyright 2026, Your Name    |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Your Name"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "ATR Dynamic Support and Resistance Bands."
#property description "Upper/lower bands = moving average +/- Multiplier x ATR (Wilder)."

#property indicator_chart_window
#property indicator_buffers 4
#property indicator_plots   3

//--- plot 1: upper band (dynamic resistance)
#property indicator_label1  "ATR Upper"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrWhite
#property indicator_style1  STYLE_DASH
#property indicator_width1  1
//--- plot 2: lower band (dynamic support)
#property indicator_label2  "ATR Lower"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrSilver
#property indicator_style2  STYLE_DASH
#property indicator_width2  1
//--- plot 3: basis line
#property indicator_label3  "ATR Basis"
#property indicator_type3   DRAW_LINE
#property indicator_color3  clrGray
#property indicator_style3  STYLE_DOT
#property indicator_width3  1

//--- Types ----------------------------------------------------------
enum ENUM_BASIS_METHOD
  {
   BASIS_SMA,                           // Simple moving average
   BASIS_EMA                            // Exponential moving average
  };

//--- Inputs ---------------------------------------------------------
input group "Basis line"
input int               InpBasisPeriod = 20;          // Basis moving average period (2 and above)
input ENUM_BASIS_METHOD InpBasisMethod = BASIS_SMA;   // Basis moving average method

input group "ATR bands"
input int               InpAtrPeriod   = 14;          // ATR period (1 and above)
input double            InpMultiplier  = 2.0;         // ATR multiplier (band distance from basis)

input group "Appearance"
input color             InpUpperColor  = clrWhite;    // Upper band color
input color             InpLowerColor  = clrSilver;   // Lower band color
input color             InpBasisColor  = clrGray;     // Basis line color
input ENUM_LINE_STYLE   InpBandStyle   = STYLE_DASH;  // Upper/lower band line style
input ENUM_LINE_STYLE   InpBasisStyle  = STYLE_DOT;   // Basis line style
input int               InpLineWidth   = 1;           // Line width (1-5)
input bool              InpShowBasis   = true;        // Show basis line

input group "Info label"
input bool              InpShowInfo    = true;        // Show info label in the chart corner
input color             InpInfoColor   = clrWhite;    // Info label color

//--- Constants and globals -------------------------------------------
#define PREFIX "AtrBands_"              // prefix of all chart objects created

double g_bufUpper[];                    // plot buffer: upper band
double g_bufLower[];                    // plot buffer: lower band
double g_bufBasis[];                    // plot buffer: basis line
double g_bufAtr[];                      // calculation buffer: ATR

int    g_basisPeriod = 20;              // validated copy of InpBasisPeriod
int    g_atrPeriod   = 14;              // validated copy of InpAtrPeriod
int    g_firstBand   = 20;              // first bar index where both bands are valid
double g_alpha       = 0.0;             // EMA smoothing factor

//+------------------------------------------------------------------+
//| True range of bar i (uses the previous close for gap handling)   |
//+------------------------------------------------------------------+
double TrueRange(const int i, const double &high[], const double &low[],
                 const double &close[])
  {
   if(i == 0)
      return high[0] - low[0];
   return MathMax(high[i], close[i - 1]) - MathMin(low[i], close[i - 1]);
  }

//+------------------------------------------------------------------+
//| Simple average of 'period' prices ending at index 'end'         |
//+------------------------------------------------------------------+
double SimpleAverage(const double &price[], const int end, const int period)
  {
   double sum = 0.0;
   for(int k = end - period + 1; k <= end; k++)
      sum += price[k];
   return sum / period;
  }

//+------------------------------------------------------------------+
//| Creates/updates the info label with the latest values            |
//+------------------------------------------------------------------+
void UpdateInfo(const int last)
  {
   string name = PREFIX + "Info";
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_XDISTANCE, 10);
      ObjectSetInteger(0, name, OBJPROP_YDISTANCE, 20);
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 9);
      ObjectSetInteger(0, name, OBJPROP_COLOR, InpInfoColor);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   if(g_bufAtr[last] == EMPTY_VALUE)
      return;
   string text = StringFormat("ATR(%d) x %.1f = %s", g_atrPeriod, InpMultiplier,
                              DoubleToString(g_bufAtr[last], _Digits));
   ObjectSetString(0, name, OBJPROP_TEXT, text);
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- input validation
   if(InpBasisPeriod < 2 || InpAtrPeriod < 1)
     {
      Print("AtrBands: InpBasisPeriod must be >= 2 and InpAtrPeriod >= 1");
      return INIT_PARAMETERS_INCORRECT;
     }
   if(InpMultiplier <= 0.0)
     {
      Print("AtrBands: InpMultiplier must be greater than zero");
      return INIT_PARAMETERS_INCORRECT;
     }
   if(InpLineWidth < 1 || InpLineWidth > 5)
     {
      Print("AtrBands: InpLineWidth must be between 1 and 5");
      return INIT_PARAMETERS_INCORRECT;
     }

   g_basisPeriod = InpBasisPeriod;
   g_atrPeriod   = InpAtrPeriod;
   g_firstBand   = MathMax(g_basisPeriod - 1, g_atrPeriod);
   g_alpha       = 2.0 / (g_basisPeriod + 1.0);

//--- buffers
   SetIndexBuffer(0, g_bufUpper, INDICATOR_DATA);
   SetIndexBuffer(1, g_bufLower, INDICATOR_DATA);
   SetIndexBuffer(2, g_bufBasis, INDICATOR_DATA);
   SetIndexBuffer(3, g_bufAtr, INDICATOR_CALCULATIONS);

//--- plot appearance taken from the inputs
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, InpUpperColor);
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, InpLowerColor);
   PlotIndexSetInteger(2, PLOT_LINE_COLOR, InpBasisColor);
   PlotIndexSetInteger(0, PLOT_LINE_STYLE, InpBandStyle);
   PlotIndexSetInteger(1, PLOT_LINE_STYLE, InpBandStyle);
   PlotIndexSetInteger(2, PLOT_LINE_STYLE, InpBasisStyle);
   for(int p = 0; p < 3; p++)
     {
      PlotIndexSetInteger(p, PLOT_LINE_WIDTH, InpLineWidth);
      PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);
     }
   PlotIndexSetInteger(2, PLOT_DRAW_TYPE, InpShowBasis ? DRAW_LINE : DRAW_NONE);

//--- do not draw bars without enough history
   PlotIndexSetInteger(0, PLOT_DRAW_BEGIN, g_firstBand);
   PlotIndexSetInteger(1, PLOT_DRAW_BEGIN, g_firstBand);
   PlotIndexSetInteger(2, PLOT_DRAW_BEGIN, g_basisPeriod - 1);

   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);
   IndicatorSetString(INDICATOR_SHORTNAME,
                      StringFormat("AtrBands(%d,%d,%.1f)", g_basisPeriod, g_atrPeriod, InpMultiplier));
   return INIT_SUCCEEDED;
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
//--- not enough bars for the first ATR value and the first basis value
   if(rates_total <= MathMax(g_basisPeriod, g_atrPeriod))
      return 0;

//--- first call: calculate everything; later: only the new bar(s) and
//--- the last bar again, because it is still forming
   int start = (prev_calculated > 0) ? prev_calculated - 1 : 0;

   for(int i = start; i < rates_total; i++)
     {
      //--- 1) ATR with Wilder smoothing
      if(i < g_atrPeriod)
         g_bufAtr[i] = EMPTY_VALUE;
      else
         if(i == g_atrPeriod)
           {
            //--- seed: simple average of the first 'period' true ranges
            double sum = 0.0;
            for(int k = 1; k <= i; k++)
               sum += TrueRange(k, high, low, close);
            g_bufAtr[i] = sum / g_atrPeriod;
           }
         else
            g_bufAtr[i] = (g_bufAtr[i - 1] * (g_atrPeriod - 1) + TrueRange(i, high, low, close))
                          / g_atrPeriod;

      //--- 2) basis line (SMA, or EMA seeded with an SMA)
      if(i < g_basisPeriod - 1)
         g_bufBasis[i] = EMPTY_VALUE;
      else
         if(InpBasisMethod == BASIS_SMA || i == g_basisPeriod - 1)
            g_bufBasis[i] = SimpleAverage(close, i, g_basisPeriod);
         else
            g_bufBasis[i] = g_bufBasis[i - 1] + g_alpha * (close[i] - g_bufBasis[i - 1]);

      //--- 3) bands = basis +/- multiplier x ATR
      if(i < g_firstBand)
        {
         g_bufUpper[i] = EMPTY_VALUE;
         g_bufLower[i] = EMPTY_VALUE;
        }
      else
        {
         g_bufUpper[i] = g_bufBasis[i] + InpMultiplier * g_bufAtr[i];
         g_bufLower[i] = g_bufBasis[i] - InpMultiplier * g_bufAtr[i];
        }
     }

//--- info label is refreshed once per call, not per bar
   if(InpShowInfo)
      UpdateInfo(rates_total - 1);

   return rates_total;
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, PREFIX);         // remove the info label
   ChartRedraw();
  }
//+------------------------------------------------------------------+

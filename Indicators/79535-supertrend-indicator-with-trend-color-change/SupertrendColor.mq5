//+------------------------------------------------------------------+
//|                                               SupertrendColor.mq5|
//|                                     Copyright 2026, Your Name    |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Your Name"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Supertrend with trend color change, signal arrows and alerts."
#property description "ATR (Wilder) is calculated inside the indicator, no handles needed."

#property indicator_chart_window
#property indicator_buffers 8
#property indicator_plots   4

//--- plot 1: line in an up-trend (below price)
#property indicator_label1  "Supertrend Up"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrWhite
#property indicator_style1  STYLE_SOLID
#property indicator_width1  1
//--- plot 2: line in a down-trend (above price)
#property indicator_label2  "Supertrend Down"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrGray
#property indicator_style2  STYLE_DASH
#property indicator_width2  1
//--- plot 3: buy arrow (trend flips up)
#property indicator_label3  "Buy Signal"
#property indicator_type3   DRAW_ARROW
#property indicator_color3  clrWhite
#property indicator_width3  1
//--- plot 4: sell arrow (trend flips down)
#property indicator_label4  "Sell Signal"
#property indicator_type4   DRAW_ARROW
#property indicator_color4  clrSilver
#property indicator_width4  1

//--- Types ----------------------------------------------------------
enum ENUM_ST_SOURCE
  {
   ST_SRC_MEDIAN,                       // Median price (High + Low) / 2
   ST_SRC_CLOSE                         // Close price
  };

//--- Inputs ---------------------------------------------------------
input group "Supertrend"
input int             InpAtrPeriod    = 10;             // ATR period (1 and above)
input double          InpMultiplier   = 3.0;            // ATR multiplier (greater than 0)
input ENUM_ST_SOURCE  InpPriceSource  = ST_SRC_MEDIAN;  // Price used as the center of the bands

input group "Appearance"
input color           InpUpColor      = clrWhite;       // Up-trend line color
input color           InpDownColor    = clrGray;        // Down-trend line color
input ENUM_LINE_STYLE InpUpStyle      = STYLE_SOLID;    // Up-trend line style
input ENUM_LINE_STYLE InpDownStyle    = STYLE_DASH;     // Down-trend line style
input int             InpLineWidth    = 1;              // Line width (1-5; dash/dot styles need 1)

input group "Signals"
input bool            InpShowArrows   = true;           // Show arrows when the trend changes
input color           InpBuyColor     = clrWhite;       // Buy arrow color
input color           InpSellColor    = clrSilver;      // Sell arrow color
input bool            InpAlerts       = false;          // Alert when a closed bar changes the trend

input group "Info label"
input bool            InpShowInfo     = true;           // Show trend info label in the chart corner
input color           InpInfoColor    = clrWhite;       // Info label color

//--- Constants and globals -------------------------------------------
#define PREFIX "Supertrend_"            // prefix of all chart objects created

double g_up[];                          // plot buffer: up-trend line
double g_down[];                        // plot buffer: down-trend line
double g_buy[];                         // plot buffer: buy arrows
double g_sell[];                        // plot buffer: sell arrows
double g_trend[];                       // calc buffer: +1 up, -1 down, 0 undefined
double g_finalUpper[];                  // calc buffer: final upper band
double g_finalLower[];                  // calc buffer: final lower band
double g_atr[];                         // calc buffer: ATR

int      g_atrPeriod = 10;              // validated copy of InpAtrPeriod
datetime g_lastAlert = 0;               // time of the last bar checked for alerts
string   g_cacheInfo = "";              // last text shown in the info label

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
//| Price used as the center of the bands                            |
//+------------------------------------------------------------------+
double SourcePrice(const int i, const double &high[], const double &low[],
                   const double &close[])
  {
   if(InpPriceSource == ST_SRC_CLOSE)
      return close[i];
   return (high[i] + low[i]) / 2.0;
  }

//+------------------------------------------------------------------+
//| Creates/updates the info label with the current trend            |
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
   if(g_trend[last] == 0.0)
      return;
   string text = StringFormat("Supertrend(%d, %.1f): %s", g_atrPeriod, InpMultiplier,
                              (g_trend[last] > 0.0) ? "UP" : "DOWN");
   if(text != g_cacheInfo)                                  // write only when changed
     {
      ObjectSetString(0, name, OBJPROP_TEXT, text);
      g_cacheInfo = text;
     }
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpAtrPeriod < 1 || InpMultiplier <= 0.0 || InpLineWidth < 1 || InpLineWidth > 5)
     {
      Print("SupertrendColor: check InpAtrPeriod (>= 1), InpMultiplier (> 0), InpLineWidth (1-5)");
      return INIT_PARAMETERS_INCORRECT;
     }
   g_atrPeriod = InpAtrPeriod;
   g_lastAlert = 0;
   g_cacheInfo = "";

//--- buffers
   SetIndexBuffer(0, g_up, INDICATOR_DATA);
   SetIndexBuffer(1, g_down, INDICATOR_DATA);
   SetIndexBuffer(2, g_buy, INDICATOR_DATA);
   SetIndexBuffer(3, g_sell, INDICATOR_DATA);
   SetIndexBuffer(4, g_trend, INDICATOR_CALCULATIONS);
   SetIndexBuffer(5, g_finalUpper, INDICATOR_CALCULATIONS);
   SetIndexBuffer(6, g_finalLower, INDICATOR_CALCULATIONS);
   SetIndexBuffer(7, g_atr, INDICATOR_CALCULATIONS);

//--- line appearance from the inputs
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, InpUpColor);
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, InpDownColor);
   PlotIndexSetInteger(0, PLOT_LINE_STYLE, InpUpStyle);
   PlotIndexSetInteger(1, PLOT_LINE_STYLE, InpDownStyle);
   PlotIndexSetInteger(0, PLOT_LINE_WIDTH, InpLineWidth);
   PlotIndexSetInteger(1, PLOT_LINE_WIDTH, InpLineWidth);

//--- arrows: Wingdings 233 = up arrow, 234 = down arrow
   PlotIndexSetInteger(2, PLOT_ARROW, 233);
   PlotIndexSetInteger(3, PLOT_ARROW, 234);
   PlotIndexSetInteger(2, PLOT_ARROW_SHIFT, 10);            // below the line
   PlotIndexSetInteger(3, PLOT_ARROW_SHIFT, -10);           // above the line
   PlotIndexSetInteger(2, PLOT_LINE_COLOR, InpBuyColor);
   PlotIndexSetInteger(3, PLOT_LINE_COLOR, InpSellColor);
   PlotIndexSetInteger(2, PLOT_DRAW_TYPE, InpShowArrows ? DRAW_ARROW : DRAW_NONE);
   PlotIndexSetInteger(3, PLOT_DRAW_TYPE, InpShowArrows ? DRAW_ARROW : DRAW_NONE);

   for(int p = 0; p < 4; p++)
     {
      PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);
      PlotIndexSetInteger(p, PLOT_DRAW_BEGIN, g_atrPeriod);
     }

   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);
   IndicatorSetString(INDICATOR_SHORTNAME,
                      StringFormat("Supertrend(%d,%.1f)", g_atrPeriod, InpMultiplier));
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
//--- not enough bars for the first ATR value
   if(rates_total <= g_atrPeriod)
      return 0;

//--- first call: all bars; later: the new bar(s) and the last bar again,
//--- because it is still forming
   int start = (prev_calculated > 0) ? prev_calculated - 1 : 0;

   for(int i = start; i < rates_total; i++)
     {
      //--- 1) ATR with Wilder smoothing
      if(i < g_atrPeriod)
        {
         //--- not enough data yet: clear everything for this bar
         g_atr[i]        = EMPTY_VALUE;
         g_finalUpper[i] = EMPTY_VALUE;
         g_finalLower[i] = EMPTY_VALUE;
         g_trend[i]      = 0.0;
         g_up[i]         = EMPTY_VALUE;
         g_down[i]       = EMPTY_VALUE;
         g_buy[i]        = EMPTY_VALUE;
         g_sell[i]       = EMPTY_VALUE;
         continue;
        }
      if(i == g_atrPeriod)
        {
         //--- seed: simple average of the first 'period' true ranges
         double sum = 0.0;
         for(int k = 1; k <= i; k++)
            sum += TrueRange(k, high, low, close);
         g_atr[i] = sum / g_atrPeriod;
        }
      else
         g_atr[i] = (g_atr[i - 1] * (g_atrPeriod - 1) + TrueRange(i, high, low, close))
                    / g_atrPeriod;

      //--- 2) basic bands around the source price
      double src        = SourcePrice(i, high, low, close);
      double basicUpper = src + InpMultiplier * g_atr[i];
      double basicLower = src - InpMultiplier * g_atr[i];

      //--- 3) final bands: a band may only move toward price, unless
      //---    the previous close broke through it
      if(i == g_atrPeriod)
        {
         g_finalUpper[i] = basicUpper;
         g_finalLower[i] = basicLower;
         g_trend[i]      = 1.0;                             // start in an up-trend
        }
      else
        {
         double prevUpper = g_finalUpper[i - 1];
         double prevLower = g_finalLower[i - 1];

         g_finalUpper[i] = (basicUpper < prevUpper || close[i - 1] > prevUpper) ? basicUpper : prevUpper;
         g_finalLower[i] = (basicLower > prevLower || close[i - 1] < prevLower) ? basicLower : prevLower;

         //--- 4) trend flips when the close crosses the opposite band
         g_trend[i] = g_trend[i - 1];
         if(close[i] > prevUpper)
            g_trend[i] = 1.0;
         else
            if(close[i] < prevLower)
               g_trend[i] = -1.0;
        }

      //--- 5) fill the plot buffers: lower band in an up-trend, upper in a down-trend
      g_buy[i]  = EMPTY_VALUE;
      g_sell[i] = EMPTY_VALUE;
      if(g_trend[i] > 0.0)
        {
         g_up[i]   = g_finalLower[i];
         g_down[i] = EMPTY_VALUE;
         if(i > g_atrPeriod && g_trend[i - 1] < 0.0)
            g_buy[i] = g_finalLower[i];                     // trend changed down -> up
        }
      else
        {
         g_down[i] = g_finalUpper[i];
         g_up[i]   = EMPTY_VALUE;
         if(i > g_atrPeriod && g_trend[i - 1] > 0.0)
            g_sell[i] = g_finalUpper[i];                    // trend changed up -> down
        }
     }

//--- alert once per bar, only for a bar that is already closed
   int bar = rates_total - 2;
   if(InpAlerts && bar > g_atrPeriod && time[bar] != g_lastAlert)
     {
      if(prev_calculated > 0 && g_trend[bar] != g_trend[bar - 1])
         Alert(StringFormat("Supertrend %s signal on %s %s",
                            (g_trend[bar] > 0.0) ? "BUY" : "SELL",
                            _Symbol, StringSubstr(EnumToString(_Period), 7)));
      g_lastAlert = time[bar];                              // history is never alerted
     }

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

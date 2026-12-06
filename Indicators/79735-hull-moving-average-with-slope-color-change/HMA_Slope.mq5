//+------------------------------------------------------------------+
//|                                                    HMA_Slope.mq5 |
//|                       Hull Moving Average with slope color change |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026"
#property link      "https://www.mql5.com"
#property version   "1.00"
#property description "Hull Moving Average: HMA = WMA(2*WMA(price,n/2) - WMA(price,n), sqrt(n))."
#property description "The line changes color with its slope (up, down, flat)."
#property description "Optional arrows mark the bars where the slope turns up or down."

#property indicator_chart_window
#property indicator_buffers 7
#property indicator_plots   3

//--- plot 1: HMA colored line (colors are set from the inputs)
#property indicator_label1  "HMA"
#property indicator_type1   DRAW_COLOR_LINE
#property indicator_color1  clrGray,clrDodgerBlue,clrRed
#property indicator_style1  STYLE_SOLID
#property indicator_width1  3

//--- plot 2: arrow where the slope turns up
#property indicator_label2  "HMA Turn Up"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  clrDodgerBlue
#property indicator_width2  1

//--- plot 3: arrow where the slope turns down
#property indicator_label3  "HMA Turn Down"
#property indicator_type3   DRAW_ARROW
#property indicator_color3  clrRed
#property indicator_width3  1

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Hull moving average"
input int                InpPeriod         = 21;               // HMA period (n), at least 2
input ENUM_APPLIED_PRICE InpPrice          = PRICE_CLOSE;      // Applied price

input group "Slope"
input double             InpMinSlopePoints = 0.0;              // Minimum slope per bar (points) to count as up/down

input group "Colors and signals"
input color              InpColorUp        = clrDodgerBlue;    // Line and arrow color: slope up
input color              InpColorDown      = clrRed;           // Line and arrow color: slope down
input color              InpColorFlat      = clrGray;          // Line color: flat (slope below the minimum)
input bool               InpShowArrows     = true;             // Show arrows where the slope turns
input bool               InpClosedBarsOnly = true;             // Arrows only on closed bars (no repainting)
input bool               InpShowLabel      = true;             // Show the text label with the current slope state
input color              InpLabelColor     = clrGray;          // Text label color

//+------------------------------------------------------------------+
//| Indicator buffers                                                |
//+------------------------------------------------------------------+
double BufHma[];           // 0: HMA values
double BufColor[];         // 1: color index of the HMA line: 0 flat, 1 up, 2 down
double BufUp[];            // 2: "turn up" arrows
double BufDown[];          // 3: "turn down" arrows
double BufPrice[];         // 4: applied price of each bar        (calculation buffer)
double BufRaw[];           // 5: 2*WMA(n/2) - WMA(n)              (calculation buffer)
double BufDir[];           // 6: slope direction: 0 flat, 1 up, -1 down (calculation buffer)

//+------------------------------------------------------------------+
//| Global state                                                     |
//+------------------------------------------------------------------+
int    g_half;             // length of the short WMA: n/2
int    g_sqrt;             // length of the final smoothing WMA: sqrt(n)
int    g_firstHma;         // index of the first bar with a valid HMA value
double g_minSlope;         // minimum slope per bar in price units
string g_shortName;        // indicator short name
string g_labelName;        // name of the text label object
string g_lastText;         // last text written to the label

//+------------------------------------------------------------------+
//| Applied price of a bar                                           |
//+------------------------------------------------------------------+
double AppliedPrice(const int i, const double &open[], const double &high[],
                    const double &low[], const double &close[])
  {
   switch(InpPrice)
     {
      case PRICE_OPEN:
         return(open[i]);
      case PRICE_HIGH:
         return(high[i]);
      case PRICE_LOW:
         return(low[i]);
      case PRICE_MEDIAN:
         return((high[i] + low[i]) / 2.0);
      case PRICE_TYPICAL:
         return((high[i] + low[i] + close[i]) / 3.0);
      case PRICE_WEIGHTED:
         return((high[i] + low[i] + 2.0 * close[i]) / 4.0);
      default:
         return(close[i]);
     }
  }

//+------------------------------------------------------------------+
//| Linear weighted moving average of len values ending at pos       |
//| The newest value has the largest weight (len), the oldest 1.     |
//+------------------------------------------------------------------+
double Wma(const double &arr[], const int pos, const int len)
  {
   double sum = 0.0;
   for(int k = 0; k < len; k++)
      sum += arr[pos - k] * (len - k);
   return(sum / (0.5 * len * (len + 1)));  // weights sum: len*(len+1)/2
  }

//+------------------------------------------------------------------+
//| Create or refresh the text label in the main chart window        |
//+------------------------------------------------------------------+
void UpdateLabel(const int rates_total)
  {
   if(!InpShowLabel)
      return;

   if(ObjectFind(0, g_labelName) < 0)
     {
      if(!ObjectCreate(0, g_labelName, OBJ_LABEL, 0, 0, 0))
         return;
      ObjectSetInteger(0, g_labelName, OBJPROP_CORNER, CORNER_LEFT_LOWER);
      ObjectSetInteger(0, g_labelName, OBJPROP_ANCHOR, ANCHOR_LEFT_LOWER);
      ObjectSetInteger(0, g_labelName, OBJPROP_XDISTANCE, 10);
      ObjectSetInteger(0, g_labelName, OBJPROP_YDISTANCE, 10);
      ObjectSetInteger(0, g_labelName, OBJPROP_COLOR, InpLabelColor);
      ObjectSetInteger(0, g_labelName, OBJPROP_FONTSIZE, 9);
      ObjectSetString(0, g_labelName, OBJPROP_FONT, "Arial");
      ObjectSetInteger(0, g_labelName, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, g_labelName, OBJPROP_HIDDEN, true);
      g_lastText = "";
     }

//--- state of the last closed bar
   string text = g_shortName + ": n/a";
   int    idx  = rates_total - 2;
   if(idx >= 1 && BufHma[idx] != EMPTY_VALUE && BufHma[idx - 1] != EMPTY_VALUE)
     {
      double slope_points = (BufHma[idx] - BufHma[idx - 1]) / _Point;
      string state = "FLAT";
      if(BufDir[idx] > 0.5)
         state = "UP";
      else
         if(BufDir[idx] < -0.5)
            state = "DOWN";
      text = g_shortName + " slope: " + state + " (" + DoubleToString(slope_points, 1) +
             " pts/bar, last closed bar)";
     }

   if(text != g_lastText)
     {
      ObjectSetString(0, g_labelName, OBJPROP_TEXT, text);
      g_lastText = text;
     }
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- validate inputs
   if(InpPeriod < 2)
     {
      Print("HMA: the period must be at least 2.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpMinSlopePoints < 0.0)
     {
      Print("HMA: the minimum slope must not be negative.");
      return(INIT_PARAMETERS_INCORRECT);
     }

//--- derived lengths
   g_half     = MathMax(1, InpPeriod / 2);
   g_sqrt     = MathMax(1, (int)MathRound(MathSqrt((double)InpPeriod)));
   g_firstHma = InpPeriod - 1 + g_sqrt - 1;   // WMA(n) is valid from n-1, then WMA(sqrt(n)) over it
   g_minSlope = InpMinSlopePoints * _Point;

//--- bind buffers (plot buffers first, then calculation buffers)
   SetIndexBuffer(0, BufHma, INDICATOR_DATA);
   SetIndexBuffer(1, BufColor, INDICATOR_COLOR_INDEX);
   SetIndexBuffer(2, BufUp, INDICATOR_DATA);
   SetIndexBuffer(3, BufDown, INDICATOR_DATA);
   SetIndexBuffer(4, BufPrice, INDICATOR_CALCULATIONS);
   SetIndexBuffer(5, BufRaw, INDICATOR_CALCULATIONS);
   SetIndexBuffer(6, BufDir, INDICATOR_CALCULATIONS);

//--- chronological indexing (0 = oldest bar), same as the OnCalculate() arrays
   ArraySetAsSeries(BufHma, false);
   ArraySetAsSeries(BufColor, false);
   ArraySetAsSeries(BufUp, false);
   ArraySetAsSeries(BufDown, false);
   ArraySetAsSeries(BufPrice, false);
   ArraySetAsSeries(BufRaw, false);
   ArraySetAsSeries(BufDir, false);

//--- line colors: index 0 flat, 1 up, 2 down
   PlotIndexSetInteger(0, PLOT_COLOR_INDEXES, 3);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 0, InpColorFlat);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 1, InpColorUp);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 2, InpColorDown);
   PlotIndexSetInteger(0, PLOT_DRAW_BEGIN, g_firstHma);

//--- arrows: Wingdings 233 = up arrow (below the low), 234 = down arrow (above the high)
   PlotIndexSetInteger(1, PLOT_ARROW, 233);
   PlotIndexSetInteger(1, PLOT_ARROW_SHIFT, 10);
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, InpColorUp);
   PlotIndexSetInteger(2, PLOT_ARROW, 234);
   PlotIndexSetInteger(2, PLOT_ARROW_SHIFT, -10);
   PlotIndexSetInteger(2, PLOT_LINE_COLOR, InpColorDown);
   if(!InpShowArrows)
     {
      PlotIndexSetInteger(1, PLOT_DRAW_TYPE, DRAW_NONE);
      PlotIndexSetInteger(2, PLOT_DRAW_TYPE, DRAW_NONE);
     }

   for(int p = 0; p < 3; p++)
      PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);

//--- names and precision
   g_shortName = "HMA(" + IntegerToString(InpPeriod) + ")";
   g_labelName = "HMA_Label_" + g_shortName;
   g_lastText  = "";
   IndicatorSetString(INDICATOR_SHORTNAME, g_shortName);
   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);

   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//--- remove the text label (it is created again on the next start)
   ObjectDelete(0, g_labelName);
   ChartRedraw();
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

//--- first call: calculate everything; later: only the last (still changing) bar and new bars
   int start = (prev_calculated > 0) ? prev_calculated - 1 : 0;

   for(int i = start; i < rates_total; i++)
     {
      //--- default state of the bar
      BufPrice[i] = AppliedPrice(i, open, high, low, close);
      BufHma[i]   = EMPTY_VALUE;
      BufColor[i] = 0;
      BufDir[i]   = 0.0;
      BufUp[i]    = EMPTY_VALUE;
      BufDown[i]  = EMPTY_VALUE;
      BufRaw[i]   = 0.0;

      //--- not enough history for WMA(n)
      if(i < InpPeriod - 1)
         continue;

      //--- step 1: raw = 2*WMA(price, n/2) - WMA(price, n)
      BufRaw[i] = 2.0 * Wma(BufPrice, i, g_half) - Wma(BufPrice, i, InpPeriod);

      //--- step 2: HMA = WMA(raw, sqrt(n))
      if(i < g_firstHma)
         continue;
      BufHma[i] = Wma(BufRaw, i, g_sqrt);

      //--- step 3: slope direction (the first valid bar has no previous value)
      if(i == g_firstHma)
         continue;
      double slope = BufHma[i] - BufHma[i - 1];
      if(slope > g_minSlope)
        {
         BufDir[i]   = 1.0;
         BufColor[i] = 1;
        }
      else
         if(slope < -g_minSlope)
           {
            BufDir[i]   = -1.0;
            BufColor[i] = 2;
           }

      //--- step 4: arrows where the direction changes to up or down
      if(!InpShowArrows)
         continue;
      if(InpClosedBarsOnly && i == rates_total - 1)
         continue;                         // the live bar can still change its direction
      if(BufDir[i] > 0.5 && BufDir[i - 1] < 0.5)
         BufUp[i] = low[i];
      else
         if(BufDir[i] < -0.5 && BufDir[i - 1] > -0.5)
            BufDown[i] = high[i];
     }

   UpdateLabel(rates_total);

   return(rates_total);
  }
//+------------------------------------------------------------------+

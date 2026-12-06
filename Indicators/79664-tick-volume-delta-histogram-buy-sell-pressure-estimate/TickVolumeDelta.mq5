//+------------------------------------------------------------------+
//|                                              TickVolumeDelta.mq5 |
//|                                         Copyright 2026, Author   |
//|                                         https://www.mql5.com     |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Author"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Tick Volume Delta Histogram (buy/sell pressure estimate)."
#property description "Splits the tick volume of every bar into an estimated buy part and"
#property description "sell part and plots the difference (delta) as a colored histogram."

#property indicator_separate_window
#property indicator_buffers 4
#property indicator_plots   2

//--- plot 1: delta histogram, 4 colors:
//--- 0 = strong buy, 1 = buy, 2 = sell, 3 = strong sell
#property indicator_label1  "Tick Volume Delta"
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_color1  clrLime,clrGreen,clrFireBrick,clrRed
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2
//--- plot 2: smoothed delta (EMA)
#property indicator_label2  "Delta EMA"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrGold
#property indicator_style2  STYLE_DASH
#property indicator_width2  1
//--- zero level
#property indicator_level1  0.0
#property indicator_levelcolor clrDimGray
#property indicator_levelstyle STYLE_DOT

//+------------------------------------------------------------------+
//| Method used to estimate the buy/sell split of a bar              |
//+------------------------------------------------------------------+
enum ENUM_TVD_METHOD
  {
   TVD_METHOD_CLV   = 0, // Close location value: ((C-L)-(H-C))/(H-L)
   TVD_METHOD_BODY  = 1, // Body to range: (C-O)/(H-L)
   TVD_METHOD_CLOSE = 2  // Close vs previous close: +1 / -1
  };
//+------------------------------------------------------------------+
//| Units of the plotted delta                                       |
//+------------------------------------------------------------------+
enum ENUM_TVD_MODE
  {
   TVD_MODE_ABSOLUTE = 0, // Absolute delta (ticks)
   TVD_MODE_PERCENT  = 1  // Percent of tick volume (-100..100)
  };

//--- inputs
input group "Delta estimation"
input ENUM_TVD_METHOD InpMethod        = TVD_METHOD_CLV;      // Buy/sell split method
input ENUM_TVD_MODE   InpMode          = TVD_MODE_ABSOLUTE;   // Histogram units
input double          InpStrongPercent = 60.0;                // Strong bar threshold, |delta| as % of volume (0-100)

input group "Smoothing"
input int             InpSmoothPeriod  = 14;                  // EMA period of the delta (0 = no line)

input group "Display"
input bool            InpShowInfoLabel = true;                // Show label with delta, buy % and sell %
input color           InpLabelColor    = clrSilver;           // Info label color

//--- indicator buffers
double BufDelta[];   // histogram values
double BufColor[];   // histogram color index (0..3)
double BufSignal[];  // EMA of the delta
double CalcRatio[];  // buy/sell ratio of every bar, -1 (all sell) .. +1 (all buy)

//--- globals
double g_alpha  = 0.0;  // EMA smoothing factor
string g_prefix = "";   // prefix of the chart objects created by this instance

//+------------------------------------------------------------------+
//| Creates/updates the info label in the indicator subwindow        |
//+------------------------------------------------------------------+
void UpdateInfoLabel(const double ratio, const double ticks)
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

//--- buy part = V*(1+r)/2, sell part = V*(1-r)/2, delta = buy - sell = V*r
   double buyPct  = (1.0 + ratio) * 50.0;
   double sellPct = (1.0 - ratio) * 50.0;
   string text = StringFormat("Delta %+.0f | Buy %.0f%% | Sell %.0f%% | Ticks %.0f",
                              ticks * ratio, buyPct, sellPct, ticks);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
  }
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- validate inputs
   if(InpStrongPercent < 0.0 || InpStrongPercent > 100.0)
     {
      Print("InpStrongPercent must be between 0 and 100.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpSmoothPeriod < 0)
     {
      Print("InpSmoothPeriod must be zero or positive.");
      return(INIT_PARAMETERS_INCORRECT);
     }

//--- indicator buffers
   SetIndexBuffer(0, BufDelta,  INDICATOR_DATA);
   SetIndexBuffer(1, BufColor,  INDICATOR_COLOR_INDEX);
   SetIndexBuffer(2, BufSignal, INDICATOR_DATA);
   SetIndexBuffer(3, CalcRatio, INDICATOR_CALCULATIONS);

   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);

//--- units: percent mode has a fixed scale, absolute mode is auto-scaled
   if(InpMode == TVD_MODE_PERCENT)
     {
      IndicatorSetInteger(INDICATOR_DIGITS, 1);
      IndicatorSetDouble(INDICATOR_MINIMUM, -100.0);
      IndicatorSetDouble(INDICATOR_MAXIMUM, 100.0);
     }
   else
      IndicatorSetInteger(INDICATOR_DIGITS, 0);

//--- EMA factor
   g_alpha = 2.0 / ((double)InpSmoothPeriod + 1.0);

//--- short name
   string methodName = "CLV";
   if(InpMethod == TVD_METHOD_BODY)
      methodName = "Body";
   if(InpMethod == TVD_METHOD_CLOSE)
      methodName = "Close";
   string modeName = (InpMode == TVD_MODE_PERCENT) ? "%" : "Abs";
   IndicatorSetString(INDICATOR_SHORTNAME,
                      "Tick Volume Delta (" + methodName + ", " + modeName +
                      ", EMA " + IntegerToString(InpSmoothPeriod) + ")");

//--- unique object prefix for this instance
   g_prefix = "TVD_" + IntegerToString((long)GetMicrosecondCount()) + "_";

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
   if(rates_total < 2)
      return(0);

   int start;
   if(prev_calculated == 0)
     {
      //--- first call or full recalculation
      start = 0;
      ObjectsDeleteAll(0, g_prefix);
     }
   else
     {
      //--- incremental update: only the forming bar and new bars
      start = prev_calculated - 1;
     }

   for(int i = start; i < rates_total && !IsStopped(); i++)
     {
      double vol   = (double)tick_volume[i];
      double range = high[i] - low[i];
      double ratio = 0.0;

      //--- ratio r in [-1; +1]: share of the volume attributed to buyers minus sellers
      switch(InpMethod)
        {
         case TVD_METHOD_CLV:
            //--- close near the high -> buyers, near the low -> sellers
            if(range > 0.0)
               ratio = ((close[i] - low[i]) - (high[i] - close[i])) / range;
            break;
         case TVD_METHOD_BODY:
            //--- candle body relative to the full range
            if(range > 0.0)
               ratio = (close[i] - open[i]) / range;
            break;
         default:
            //--- bar-level tick rule: the whole volume follows the close-to-close move
            if(i > 0)
              {
               if(close[i] > close[i - 1])
                  ratio = 1.0;
               else
                  if(close[i] < close[i - 1])
                     ratio = -1.0;
              }
            break;
        }
      ratio = MathMax(-1.0, MathMin(1.0, ratio));
      CalcRatio[i] = ratio;

      //--- delta = buy volume - sell volume = V * r
      BufDelta[i] = (InpMode == TVD_MODE_PERCENT) ? ratio * 100.0 : vol * ratio;

      //--- color: sign decides buy/sell, magnitude decides strong/normal
      bool strong = (MathAbs(ratio) * 100.0 >= InpStrongPercent);
      if(ratio >= 0.0)
         BufColor[i] = strong ? 0.0 : 1.0;
      else
         BufColor[i] = strong ? 3.0 : 2.0;

      //--- EMA of the plotted delta (depends only on the previous bar)
      if(InpSmoothPeriod == 0)
         BufSignal[i] = EMPTY_VALUE;
      else
         if(i == 0)
            BufSignal[i] = BufDelta[i];
         else
            BufSignal[i] = g_alpha * BufDelta[i] + (1.0 - g_alpha) * BufSignal[i - 1];
     }

//--- info label refers to the last (forming) bar
   if(InpShowInfoLabel)
     {
      UpdateInfoLabel(CalcRatio[rates_total - 1], (double)tick_volume[rates_total - 1]);
      ChartRedraw(0);
     }

   return(rates_total);
  }
//+------------------------------------------------------------------+

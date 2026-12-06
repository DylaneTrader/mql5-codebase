//+------------------------------------------------------------------+
//|                                              SqueezeMomentum.mq5 |
//|                                         Copyright 2026, Author   |
//|                                         https://www.mql5.com     |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Author"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Squeeze Momentum: Bollinger Bands inside the Keltner Channel."
#property description "Dots on the zero line show the squeeze state, the histogram shows"
#property description "the momentum (linear regression of the price deviation from the mid-line)."

#property indicator_separate_window
#property indicator_buffers 7
#property indicator_plots   2

//--- plot 1: momentum histogram, 4 colors:
//--- 0 = positive and rising, 1 = positive and falling, 2 = negative and falling, 3 = negative and rising
#property indicator_label1  "Momentum"
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_color1  clrLime,clrGreen,clrRed,clrFireBrick
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2
//--- plot 2: squeeze state dots on the zero line, 3 colors:
//--- 0 = squeeze ON (BB inside KC), 1 = squeeze OFF (BB outside KC), 2 = neither
#property indicator_label2  "Squeeze"
#property indicator_type2   DRAW_COLOR_ARROW
#property indicator_color2  clrRed,clrLime,clrGray
#property indicator_width2  2
//--- zero level
#property indicator_level1  0.0
#property indicator_levelcolor clrDimGray
#property indicator_levelstyle STYLE_DOT

//--- inputs
input group "Bollinger Bands"
input int    InpBBLength      = 20;          // Bollinger Bands period (2 or more)
input double InpBBMult        = 2.0;         // Bollinger Bands standard deviation multiplier (> 0)

input group "Keltner Channel"
input int    InpKCLength      = 20;          // Keltner Channel and momentum period (2 or more)
input double InpKCMult        = 1.5;         // Keltner Channel range multiplier (> 0)
input bool   InpUseTrueRange  = true;        // Channel width: true = True Range, false = High-Low

input group "Alerts"
input bool   InpAlert         = false;       // Alert when a squeeze is released on a closed bar

input group "Display"
input bool   InpShowInfoLabel = true;        // Show label with squeeze state and momentum
input color  InpLabelColor    = clrSilver;   // Info label color

//--- indicator buffers
double BufMom[];       // momentum histogram
double BufMomColor[];  // histogram color index (0..3)
double BufDots[];      // squeeze dots (always 0.0 where defined)
double BufDotColor[];  // dot color index (0..2)
double CalcDelta[];    // price deviation from the mid-line, input of the regression
double CalcSqz[];      // 1.0 when the squeeze is ON, otherwise 0.0
double CalcCount[];    // number of consecutive squeeze bars

//--- globals
int      g_minBars   = 0;   // minimum number of bars required
datetime g_alertTime = 0;   // time of the last closed bar that was checked for an alert
string   g_prefix    = "";  // prefix of the chart objects created by this instance

//+------------------------------------------------------------------+
//| Returns the range of bar k used for the Keltner Channel width    |
//+------------------------------------------------------------------+
double BarRange(const int k, const double &high[], const double &low[], const double &close[])
  {
   if(!InpUseTrueRange || k == 0)
      return(high[k] - low[k]);
//--- True Range = max(High, previous Close) - min(Low, previous Close)
   return(MathMax(high[k], close[k - 1]) - MathMin(low[k], close[k - 1]));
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

   string state = "n/a";
   if(BufDots[last] != EMPTY_VALUE)
     {
      if(BufDotColor[last] < 0.5)
         state = "ON (" + IntegerToString((int)CalcCount[last]) + " bars)";
      else
         state = (BufDotColor[last] < 1.5) ? "OFF" : "none";
     }
   string mom = (BufMom[last] != EMPTY_VALUE) ? DoubleToString(BufMom[last], _Digits + 1) : "n/a";
   ObjectSetString(0, name, OBJPROP_TEXT, "Squeeze " + state + " | Momentum " + mom);
  }
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- validate inputs
   if(InpBBLength < 2 || InpKCLength < 2)
     {
      Print("InpBBLength and InpKCLength must be 2 or more.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpBBMult <= 0.0 || InpKCMult <= 0.0)
     {
      Print("InpBBMult and InpKCMult must be greater than zero.");
      return(INIT_PARAMETERS_INCORRECT);
     }

//--- the momentum needs KC bars for each of KC deviation values
   g_minBars = MathMax(InpBBLength, 2 * InpKCLength - 1);

//--- indicator buffers
   SetIndexBuffer(0, BufMom,      INDICATOR_DATA);
   SetIndexBuffer(1, BufMomColor, INDICATOR_COLOR_INDEX);
   SetIndexBuffer(2, BufDots,     INDICATOR_DATA);
   SetIndexBuffer(3, BufDotColor, INDICATOR_COLOR_INDEX);
   SetIndexBuffer(4, CalcDelta,   INDICATOR_CALCULATIONS);
   SetIndexBuffer(5, CalcSqz,     INDICATOR_CALCULATIONS);
   SetIndexBuffer(6, CalcCount,   INDICATOR_CALCULATIONS);

//--- plot properties
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetInteger(0, PLOT_DRAW_BEGIN, 2 * InpKCLength - 2);
   PlotIndexSetInteger(1, PLOT_DRAW_BEGIN, MathMax(InpBBLength, InpKCLength) - 1);
   PlotIndexSetInteger(1, PLOT_ARROW, 159);   // small dot

   IndicatorSetInteger(INDICATOR_DIGITS, _Digits + 1);
   IndicatorSetString(INDICATOR_SHORTNAME,
                      "Squeeze Momentum (BB " + IntegerToString(InpBBLength) + "/" +
                      DoubleToString(InpBBMult, 1) + ", KC " + IntegerToString(InpKCLength) + "/" +
                      DoubleToString(InpKCMult, 1) + ")");

   g_prefix = "SQZ_" + IntegerToString((long)GetMicrosecondCount()) + "_";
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
   if(rates_total < g_minBars + 1)
      return(0);

   int start;
   if(prev_calculated == 0)
     {
      //--- full recalculation: clear all buffers and objects
      ArrayInitialize(BufMom,      EMPTY_VALUE);
      ArrayInitialize(BufMomColor, 0.0);
      ArrayInitialize(BufDots,     EMPTY_VALUE);
      ArrayInitialize(BufDotColor, 2.0);
      ArrayInitialize(CalcDelta,   0.0);
      ArrayInitialize(CalcSqz,     0.0);
      ArrayInitialize(CalcCount,   0.0);
      ObjectsDeleteAll(0, g_prefix);
      start = 0;
     }
   else
     {
      //--- incremental update: only the forming bar and new bars
      start = prev_calculated - 1;
     }

   int firstKC  = InpKCLength - 1;        // first bar with a complete Keltner window
   int firstMom = 2 * InpKCLength - 2;    // first bar with a complete regression window
   int nKC = InpKCLength;
   int nBB = InpBBLength;

   for(int i = MathMax(start, firstKC); i < rates_total && !IsStopped(); i++)
     {
      //--- 1) Keltner Channel: SMA of Close, SMA of range, highest high, lowest low
      double sumC = 0.0, sumR = 0.0;
      double hh = high[i], ll = low[i];
      for(int k = i - nKC + 1; k <= i; k++)
        {
         sumC += close[k];
         sumR += BarRange(k, high, low, close);
         hh = MathMax(hh, high[k]);
         ll = MathMin(ll, low[k]);
        }
      double smaKC   = sumC / nKC;
      double rangeMA = sumR / nKC;
      double kcUpper = smaKC + InpKCMult * rangeMA;
      double kcLower = smaKC - InpKCMult * rangeMA;

      //--- deviation of the close from the mid-line:
      //--- mid-line = average of (middle of the high-low range) and the SMA
      CalcDelta[i] = close[i] - ((hh + ll) / 2.0 + smaKC) / 2.0;

      //--- 2) Bollinger Bands (population standard deviation, two passes for accuracy)
      bool bbReady = (i >= nBB - 1);
      bool sqzOn   = false;
      bool sqzOff  = false;
      if(bbReady)
        {
         double sum = 0.0;
         for(int k = i - nBB + 1; k <= i; k++)
            sum += close[k];
         double basis = sum / nBB;

         double sumSq = 0.0;
         for(int k = i - nBB + 1; k <= i; k++)
            sumSq += (close[k] - basis) * (close[k] - basis);
         double dev = MathSqrt(sumSq / nBB);

         double bbUpper = basis + InpBBMult * dev;
         double bbLower = basis - InpBBMult * dev;

         //--- squeeze ON: both Bollinger Bands are inside the Keltner Channel
         sqzOn  = (bbLower > kcLower && bbUpper < kcUpper);
         //--- squeeze OFF: both Bollinger Bands are outside the Keltner Channel
         sqzOff = (bbLower < kcLower && bbUpper > kcUpper);

         BufDots[i]     = 0.0;
         BufDotColor[i] = sqzOn ? 0.0 : (sqzOff ? 1.0 : 2.0);
        }

      CalcSqz[i]   = sqzOn ? 1.0 : 0.0;
      CalcCount[i] = sqzOn ? ((i > 0 ? CalcCount[i - 1] : 0.0) + 1.0) : 0.0;

      //--- 3) momentum: value at the last point of the linear regression of the
      //---    last KC deviation values (x = 0..KC-1)
      if(i >= firstMom)
        {
         double sumY = 0.0, sumXY = 0.0;
         for(int m = 0; m < nKC; m++)
           {
            double y = CalcDelta[i - nKC + 1 + m];
            sumY  += y;
            sumXY += (double)m * y;
           }
         double sumX  = (double)nKC * (nKC - 1) / 2.0;
         double sumXX = (double)(nKC - 1) * nKC * (2 * nKC - 1) / 6.0;
         double slope     = ((double)nKC * sumXY - sumX * sumY) / ((double)nKC * sumXX - sumX * sumX);
         double intercept = (sumY - slope * sumX) / nKC;
         double mom       = intercept + slope * (double)(nKC - 1);

         BufMom[i] = mom;

         //--- color: sign decides the side, comparison with the previous bar decides rising/falling
         double prev = (i > firstMom) ? BufMom[i - 1] : 0.0;
         if(mom > 0.0)
            BufMomColor[i] = (mom > prev) ? 0.0 : 1.0;
         else
            BufMomColor[i] = (mom < prev) ? 2.0 : 3.0;
        }
     }

//--- alert: the squeeze was ON on the bar before the last closed bar and is not ON on the last closed bar
   int last = rates_total - 1;
   if(InpAlert && last >= 2)
     {
      datetime closedTime = time[last - 1];
      if(prev_calculated == 0)
         g_alertTime = closedTime;           // do not alert for history
      else
         if(closedTime > g_alertTime)
           {
            g_alertTime = closedTime;
            if(CalcSqz[last - 2] > 0.5 && CalcSqz[last - 1] < 0.5)
              {
               string side = (BufMom[last - 1] != EMPTY_VALUE && BufMom[last - 1] > 0.0) ? "bullish" : "bearish";
               Alert(_Symbol, " ", StringSubstr(EnumToString((ENUM_TIMEFRAMES)_Period), 7),
                     ": squeeze released, momentum is ", side);
              }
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

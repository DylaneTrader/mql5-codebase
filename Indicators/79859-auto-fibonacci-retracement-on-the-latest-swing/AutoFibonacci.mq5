//+------------------------------------------------------------------+
//|                                                  AutoFibonacci.mq5 |
//|                                         Copyright 2026, Author   |
//|                                         https://www.mql5.com     |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Author"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Auto Fibonacci Retracement on the latest swing."
#property description "Swing highs and lows are detected automatically; the Fibonacci levels are"
#property description "drawn on the latest completed swing leg and move when a new swing is confirmed."

#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots   2

//--- plot 1: swing highs (dot above the bar)
#property indicator_label1  "Swing High"
#property indicator_type1   DRAW_ARROW
#property indicator_color1  clrTomato
#property indicator_width1  3
//--- plot 2: swing lows (dot below the bar)
#property indicator_label2  "Swing Low"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  clrLimeGreen
#property indicator_width2  3

//--- inputs
input group "Swing detection"
input int    InpSwingLeft      = 5;                           // Bars to the left that must be lower/higher (1 or more)
input int    InpSwingRight     = 5;                           // Bars to the right that must be lower/higher (1 or more)
input int    InpMinLegPoints   = 0;                           // Minimum size of a swing leg in points (0 = no filter)
input int    InpHistoryBars    = 3000;                        // Bars searched for swings on load (100 or more)

input group "Fibonacci levels"
input string InpLevels         = "0,23.6,38.2,50,61.8,78.6,100"; // Levels in percent, comma separated (up to 12)
input bool   InpExtendRight    = true;                        // Extend the level lines to the right
input bool   InpShowLabels     = true;                        // Show a label (level and price) for every line
input color  InpLevelColor     = clrGoldenrod;                // Color of the level lines and labels
input color  InpLegColor       = clrGray;                     // Color of the line that joins the two swing points

input group "Display"
input bool   InpShowPivots     = true;                        // Mark the swing highs and lows with dots
input bool   InpShowInfoLabel  = true;                        // Show label with the swing and the current retracement
input color  InpLabelColor     = clrSilver;                   // Info label color

//--- constants
const int MAX_LEVELS = 12;

//--- indicator buffers
double BufPivHigh[];   // price of a swing high at the bar of the swing
double BufPivLow[];    // price of a swing low at the bar of the swing

//--- the last two alternating swing points: index 0 = start of the leg, 1 = end of the leg
double   g_pivPrice[2];  // swing prices
datetime g_pivTime[2];   // swing bar times
int      g_pivType[2];   // +1 swing high, -1 swing low
int      g_pivCount = 0; // number of swing points stored (0..2)

//--- run-time data
double   g_level[12];     // levels as ratios (38.2 -> 0.382)
string   g_levelText[12]; // level texts as typed by the user
int      g_levelCount = 0;
int      g_lastCand   = 0;     // last bar that was checked as a swing candidate
bool     g_changed    = false; // the leg changed and the objects must be redrawn
string   g_prefix     = "";    // prefix of the chart objects created by this instance

//+------------------------------------------------------------------+
//| Parses InpLevels into g_level / g_levelText                      |
//+------------------------------------------------------------------+
bool ParseLevels()
  {
   string parts[];
   int n = StringSplit(InpLevels, ',', parts);
   if(n < 1 || n > MAX_LEVELS)
      return(false);

   for(int k = 0; k < n; k++)
     {
      StringTrimLeft(parts[k]);
      StringTrimRight(parts[k]);
      if(StringLen(parts[k]) == 0)
         return(false);
      g_levelText[k] = parts[k];
      g_level[k]     = StringToDouble(parts[k]) / 100.0;
     }
   g_levelCount = n;
   return(true);
  }
//+------------------------------------------------------------------+
//| Adds a swing point; keeps the swings alternating (high/low)      |
//+------------------------------------------------------------------+
void AddPivot(const int type, const double price, const datetime t)
  {
//--- first swing point
   if(g_pivCount == 0)
     {
      g_pivType[0]  = type;
      g_pivPrice[0] = price;
      g_pivTime[0]  = t;
      g_pivCount    = 1;
      return;
     }

   int li = g_pivCount - 1;   // index of the latest swing point

   if(type == g_pivType[li])
     {
      //--- same type as the latest swing: keep only the more extreme one
      bool moreExtreme = (type > 0) ? (price > g_pivPrice[li]) : (price < g_pivPrice[li]);
      if(moreExtreme)
        {
         g_pivPrice[li] = price;
         g_pivTime[li]  = t;
         g_changed      = true;
        }
      return;
     }

//--- opposite type: a new leg starts; ignore legs that are too small
   if(InpMinLegPoints > 0 && MathAbs(price - g_pivPrice[li]) / _Point < (double)InpMinLegPoints)
      return;

   if(g_pivCount == 1)
     {
      g_pivType[1]  = type;
      g_pivPrice[1] = price;
      g_pivTime[1]  = t;
      g_pivCount    = 2;
     }
   else
     {
      //--- shift: the old end of the leg becomes the new start
      g_pivType[0]  = g_pivType[1];
      g_pivPrice[0] = g_pivPrice[1];
      g_pivTime[0]  = g_pivTime[1];
      g_pivType[1]  = type;
      g_pivPrice[1] = price;
      g_pivTime[1]  = t;
     }
   g_changed = true;
  }
//+------------------------------------------------------------------+
//| Creates or moves a trend line                                    |
//+------------------------------------------------------------------+
void SetLine(const string name, const datetime t1, const double p1, const datetime t2, const double p2,
             const color clr, const ENUM_LINE_STYLE style, const bool rayRight)
  {
   if(ObjectFind(0, name) < 0)
     {
      if(!ObjectCreate(0, name, OBJ_TREND, 0, t1, p1, t2, p2))
         return;
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_RAY_LEFT, false);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
     }
   ObjectSetInteger(0, name, OBJPROP_TIME, 0, t1);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 0, p1);
   ObjectSetInteger(0, name, OBJPROP_TIME, 1, t2);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 1, p2);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_STYLE, style);
   ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, rayRight);
  }
//+------------------------------------------------------------------+
//| Creates or moves a text label                                    |
//+------------------------------------------------------------------+
void SetText(const string name, const datetime t, const double price, const string text, const color clr)
  {
   if(ObjectFind(0, name) < 0)
     {
      if(!ObjectCreate(0, name, OBJ_TEXT, 0, t, price))
         return;
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT);
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 8);
      ObjectSetString(0, name, OBJPROP_FONT, "Arial");
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, name, OBJPROP_TIME, 0, t);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 0, price);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
  }
//+------------------------------------------------------------------+
//| Draws the Fibonacci levels on the latest leg                     |
//+------------------------------------------------------------------+
void DrawFibo(const datetime lastTime)
  {
   if(g_pivCount < 2)
      return;

   double   startPrice = g_pivPrice[0];
   double   endPrice   = g_pivPrice[1];
   datetime startTime  = g_pivTime[0];
   datetime endTime    = g_pivTime[1];

//--- the swing leg itself
   SetLine(g_prefix + "Leg", startTime, startPrice, endTime, endPrice, InpLegColor, STYLE_DOT, false);

//--- labels are placed to the right of the last bar (or at the end of the leg without extension)
   datetime labelTime = InpExtendRight ? lastTime + (datetime)(2 * PeriodSeconds()) : endTime;

   for(int k = 0; k < g_levelCount; k++)
     {
      //--- 0% is the end of the leg, 100% is its start; ratios above 100% or below 0% are allowed
      double price = NormalizeDouble(endPrice + (startPrice - endPrice) * g_level[k], _Digits);
      string id    = IntegerToString(k);

      //--- 0% and 100% solid, inner levels dashed
      ENUM_LINE_STYLE style = (g_level[k] == 0.0 || g_level[k] == 1.0) ? STYLE_SOLID : STYLE_DASH;
      SetLine(g_prefix + "L" + id, startTime, price, endTime, price, InpLevelColor, style, InpExtendRight);

      if(InpShowLabels)
         SetText(g_prefix + "T" + id, labelTime, price,
                 g_levelText[k] + "%  " + DoubleToString(price, _Digits), InpLevelColor);
     }
  }
//+------------------------------------------------------------------+
//| Creates/updates the info label in the chart window               |
//+------------------------------------------------------------------+
void UpdateInfoLabel(const double lastClose)
  {
   string name = g_prefix + "Info";
   if(ObjectFind(0, name) < 0)
     {
      if(!ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0))
         return;
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_XDISTANCE, 10);
      ObjectSetInteger(0, name, OBJPROP_YDISTANCE, 20);
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 9);
      ObjectSetString(0, name, OBJPROP_FONT, "Arial");
      ObjectSetInteger(0, name, OBJPROP_COLOR, InpLabelColor);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }

   string text = "Auto Fibo: waiting for two swings";
   if(g_pivCount == 2)
     {
      double startPrice = g_pivPrice[0];
      double endPrice   = g_pivPrice[1];
      //--- how far price has moved back from the end of the leg towards its start
      double retr = (lastClose - endPrice) / (startPrice - endPrice) * 100.0;
      text = StringFormat("Auto Fibo | %s swing %s > %s | Retracement %.1f%%",
                          (g_pivType[1] > 0) ? "UP" : "DOWN",
                          DoubleToString(startPrice, _Digits),
                          DoubleToString(endPrice, _Digits),
                          retr);
     }
   ObjectSetString(0, name, OBJPROP_TEXT, text);
  }
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- validate inputs
   if(InpSwingLeft < 1 || InpSwingRight < 1 || InpMinLegPoints < 0 || InpHistoryBars < 100)
     {
      Print("InpSwingLeft and InpSwingRight must be 1 or more, InpMinLegPoints 0 or more, InpHistoryBars 100 or more.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(!ParseLevels())
     {
      Print("InpLevels must contain 1 to 12 numbers separated by commas, for example: 0,38.2,50,61.8,100");
      return(INIT_PARAMETERS_INCORRECT);
     }

//--- indicator buffers
   SetIndexBuffer(0, BufPivHigh, INDICATOR_DATA);
   SetIndexBuffer(1, BufPivLow,  INDICATOR_DATA);
   for(int p = 0; p < 2; p++)
      PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetInteger(0, PLOT_ARROW, 159);        // dot
   PlotIndexSetInteger(1, PLOT_ARROW, 159);
   PlotIndexSetInteger(0, PLOT_ARROW_SHIFT, -8);   // above the high
   PlotIndexSetInteger(1, PLOT_ARROW_SHIFT, 8);    // below the low

   IndicatorSetString(INDICATOR_SHORTNAME,
                      "Auto Fibonacci (" + IntegerToString(InpSwingLeft) + "/" + IntegerToString(InpSwingRight) + ")");

   g_prefix = "AFIB_" + IntegerToString((long)GetMicrosecondCount()) + "_";
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//--- remove every object created by this instance (leg, levels, labels)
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
   int left  = InpSwingLeft;
   int right = InpSwingRight;
   if(rates_total < left + right + 3)
      return(0);

   if(prev_calculated == 0)
     {
      //--- full recalculation: clear buffers, swings and objects
      ArrayInitialize(BufPivHigh, EMPTY_VALUE);
      ArrayInitialize(BufPivLow,  EMPTY_VALUE);
      ObjectsDeleteAll(0, g_prefix);
      g_pivCount = 0;
      g_changed  = false;
      g_lastCand = MathMax(left, rates_total - InpHistoryBars) - 1;
     }

//--- last candidate whose right-hand bars are all closed (the forming bar never decides a swing)
   int lastCandidate = rates_total - 2 - right;

//--- each candidate is checked once: later bars cannot change the result
   for(int c = g_lastCand + 1; c <= lastCandidate && !IsStopped(); c++)
     {
      int count = left + right + 1;
      bool isHigh = (ArrayMaximum(high, c - left, count) == c);
      bool isLow  = (ArrayMinimum(low,  c - left, count) == c);

      if(isHigh && InpShowPivots)
         BufPivHigh[c] = high[c];
      if(isLow && InpShowPivots)
         BufPivLow[c] = low[c];

      //--- a bar that is both a swing high and a swing low: assume the intrabar move follows the candle
      if(isHigh && isLow)
        {
         if(close[c] >= open[c])
           {
            AddPivot(-1, low[c], time[c]);
            AddPivot(1, high[c], time[c]);
           }
         else
           {
            AddPivot(1, high[c], time[c]);
            AddPivot(-1, low[c], time[c]);
           }
        }
      else
        {
         if(isHigh)
            AddPivot(1, high[c], time[c]);
         if(isLow)
            AddPivot(-1, low[c], time[c]);
        }
     }
   g_lastCand = MathMax(g_lastCand, lastCandidate);

//--- redraw when the leg has changed, and on every new bar (to move the labels)
   int last = rates_total - 1;
   if(g_changed || rates_total > prev_calculated)
     {
      DrawFibo(time[last]);
      g_changed = false;
     }

//--- info label follows every tick
   if(InpShowInfoLabel)
     {
      UpdateInfoLabel(close[last]);
      ChartRedraw(0);
     }

   return(rates_total);
  }
//+------------------------------------------------------------------+

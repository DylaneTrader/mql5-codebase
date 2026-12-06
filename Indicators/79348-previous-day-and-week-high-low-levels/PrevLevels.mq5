// Prev Levels
// Previous day high/low, previous week high/low and today's open as
// horizontal lines with small labels. Works on any timeframe.

#property copyright   "Copyright 2026, DuoFX"
#property link        "https://www.mql5.com/en/users/dragos27"
#property version     "1.00"
#property description "Previous day and week highs and lows plus today's open, as labelled lines on any timeframe."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input color           DayColor   = clrDodgerBlue;  // Previous day high/low colour
input color           WeekColor  = clrGoldenrod;   // Previous week high/low colour
input color           OpenColor  = clrSilver;      // Today's open colour
input bool            ShowWeek   = true;           // Show previous week
input bool            ShowOpen   = true;           // Show today's open
input ENUM_LINE_STYLE LineStyle  = STYLE_DOT;      // Line style
input int             LineWidth  = 1;              // Line width
input bool            ShowLabels = true;           // Show labels
input int             LabelSize  = 8;              // Label font size

#define PREFIX "PrevLevels_"

datetime lastDay = 0;
datetime lastBar = 0;
string   keys[5]   = {"PDH", "PDL", "PWH", "PWL", "Open"};
double   prices[5];

void OnDeinit(const int reason)
{
   ObjectsDeleteAll(0, PREFIX);
   ChartRedraw();
}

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
   if(rates_total < 1)
      return 0;

   datetime day = iTime(_Symbol, PERIOD_D1, 0);
   if(day != 0 && day != lastDay)
     {
      MqlRates d[], w[];
      // d1/w1 history might still be loading, just try again on the next tick
      if(CopyRates(_Symbol, PERIOD_D1, 0, 2, d) < 2 || CopyRates(_Symbol, PERIOD_W1, 0, 2, w) < 2)
         return rates_total;
      // copied oldest first, so [0] is the finished bar and [1] the current one
      prices[0] = d[0].high;
      prices[1] = d[0].low;
      prices[2] = w[0].high;
      prices[3] = w[0].low;
      prices[4] = d[1].open;

      DrawLine(0, DayColor);
      DrawLine(1, DayColor);
      if(ShowWeek)
        {
         DrawLine(2, WeekColor);
         DrawLine(3, WeekColor);
        }
      if(ShowOpen)
         DrawLine(4, OpenColor);
      lastDay = day;
      lastBar = 0;
     }

   datetime bar = iTime(_Symbol, _Period, 0);
   if(ShowLabels && bar != lastBar)
     {
      // keep the labels a couple of bars right of the last candle
      datetime at = bar + 2 * PeriodSeconds();
      for(int i = 0; i < 5; i++)
         if(ObjectFind(0, PREFIX + keys[i]) >= 0)
            ObjectMove(0, PREFIX + keys[i] + " label", 0, at, prices[i]);
      lastBar = bar;
     }
   return rates_total;
}

void DrawLine(int i, color clr)
{
   string name = PREFIX + keys[i];
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_HLINE, 0, 0, prices[i]);
      ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, name, OBJPROP_STYLE, LineStyle);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, LineWidth);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   ObjectSetDouble(0, name, OBJPROP_PRICE, prices[i]);

   if(!ShowLabels)
      return;
   string label = name + " label";
   if(ObjectFind(0, label) < 0)
     {
      ObjectCreate(0, label, OBJ_TEXT, 0, TimeCurrent(), prices[i]);
      ObjectSetInteger(0, label, OBJPROP_ANCHOR, ANCHOR_LEFT_LOWER);
      ObjectSetInteger(0, label, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, label, OBJPROP_FONTSIZE, LabelSize);
      ObjectSetString(0, label, OBJPROP_FONT, "Arial");
      ObjectSetInteger(0, label, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, label, OBJPROP_HIDDEN, true);
     }
   ObjectSetString(0, label, OBJPROP_TEXT, keys[i] + " " + DoubleToString(prices[i], _Digits));
}

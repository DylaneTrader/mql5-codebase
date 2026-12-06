//+------------------------------------------------------------------+
//|                                                DailyOpenLine.mq5 |
//|                                     Copyright 2026, Your Name    |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Your Name"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Daily Open Line with Distance in Points."
#property description "Draws the open of each day and shows how far the price is from today's open."

#property indicator_chart_window
#property indicator_plots   0

//--- Inputs ---------------------------------------------------------
input group "Daily open"
input int             InpDaysBack    = 3;            // Number of days to draw, including today (1-30)
input bool            InpExtendRight = true;         // Extend today's line to the right

input group "Line"
input color           InpLineColor   = clrWhite;     // Line color
input ENUM_LINE_STYLE InpLineStyle   = STYLE_DASH;   // Line style
input int             InpLineWidth   = 1;            // Line width (1-5)

input group "Distance label"
input bool            InpShowLabel   = true;         // Show label with open price and distance
input color           InpAboveColor  = clrWhite;     // Label color when the price is above the open
input color           InpBelowColor  = clrGray;      // Label color when the price is below the open
input int             InpLabelSize   = 9;            // Label font size (6-40)

//--- Constants and globals -------------------------------------------
#define PREFIX "DailyOpen_"             // prefix of all chart objects created

int      g_days      = 3;               // validated InpDaysBack
datetime g_lastDay   = 0;               // open time of the D1 bar used at the last build
bool     g_built     = false;           // true once the lines were drawn successfully
double   g_open      = 0.0;             // today's open price
datetime g_labelTime = 0;               // bar time at which the label is currently anchored
string   g_cacheText = "";              // last text shown in the label
color    g_cacheClr  = clrNONE;         // last color of the label

//+------------------------------------------------------------------+
//| Builds the lines of all days. Called on the first calculation    |
//| and when a new daily bar appears, never on every tick.           |
//| Returns false if daily data is not available yet.                |
//+------------------------------------------------------------------+
bool BuildLines()
  {
   MqlRates rates[];
   ArraySetAsSeries(rates, true);                           // index 0 = today, 1 = yesterday, ...
   int copied = CopyRates(_Symbol, PERIOD_D1, 0, g_days, rates);
   if(copied < 1)
      return false;                                         // history not ready, retry later

   ObjectsDeleteAll(0, PREFIX);                             // remove the old set of objects
   g_labelTime = 0;                                         // the label is recreated on demand
   g_cacheText = "";
   g_cacheClr  = clrNONE;

   for(int d = 0; d < copied; d++)
     {
      string name = PREFIX + "Line_" + IntegerToString(d);
      datetime t1 = rates[d].time;                          // start of the day
      datetime t2 = t1 + PeriodSeconds(PERIOD_D1);          // end of the day
      double   p  = rates[d].open;                          // the daily open price

      if(ObjectCreate(0, name, OBJ_TREND, 0, t1, p, t2, p))
        {
         ObjectSetInteger(0, name, OBJPROP_COLOR, InpLineColor);
         ObjectSetInteger(0, name, OBJPROP_STYLE, InpLineStyle);
         ObjectSetInteger(0, name, OBJPROP_WIDTH, InpLineWidth);
         ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, (d == 0 && InpExtendRight));
         ObjectSetInteger(0, name, OBJPROP_BACK, true);
         ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
        }
     }

   g_open    = rates[0].open;
   g_lastDay = rates[0].time;
   ChartRedraw();
   return true;
  }

//+------------------------------------------------------------------+
//| Creates/updates the label with the open price and the distance   |
//| from the current price to the open, in points                    |
//+------------------------------------------------------------------+
void UpdateLabel(const datetime lastBarTime, const double lastClose)
  {
   string name = PREFIX + "Label";
   if(ObjectFind(0, name) < 0)
     {
      if(!ObjectCreate(0, name, OBJ_TEXT, 0, lastBarTime, g_open))
         return;
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpLabelSize);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_RIGHT_LOWER);   // text ends at the last bar
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      g_labelTime = lastBarTime;
     }

//--- follow the last bar; this changes only once per bar
   if(lastBarTime != g_labelTime)
     {
      ObjectSetInteger(0, name, OBJPROP_TIME, lastBarTime);
      g_labelTime = lastBarTime;
     }

//--- current price: Bid, or the last close if there is no quote yet
   double price = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   if(price <= 0.0)
      price = lastClose;

   double points = (price - g_open) / _Point;               // signed distance in points
   string text   = StringFormat("DO %s  %+.0f pts", DoubleToString(g_open, _Digits), points);
   color  clr    = (points >= 0.0) ? InpAboveColor : InpBelowColor;

   if(text == g_cacheText && clr == g_cacheClr)
      return;                                               // nothing changed, no redraw
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   g_cacheText = text;
   g_cacheClr  = clr;
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpDaysBack < 1 || InpDaysBack > 30 || InpLineWidth < 1 || InpLineWidth > 5 ||
      InpLabelSize < 6 || InpLabelSize > 40)
     {
      Print("DailyOpenLine: check InpDaysBack (1-30), InpLineWidth (1-5), InpLabelSize (6-40)");
      return INIT_PARAMETERS_INCORRECT;
     }
   g_days      = InpDaysBack;
   g_lastDay   = 0;
   g_built     = false;
   g_labelTime = 0;
   g_cacheText = "";
   g_cacheClr  = clrNONE;
   IndicatorSetString(INDICATOR_SHORTNAME, "DailyOpenLine");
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
   if(rates_total < 1)
      return 0;

//--- cheap check: open time of the current daily bar (no history scan)
   datetime currentDay = iTime(_Symbol, PERIOD_D1, 0);
   if(currentDay == 0)
      return prev_calculated;                               // daily data not loaded yet

//--- rebuild only on the first run, after a failed build, or on a new day
   if(prev_calculated == 0 || !g_built || currentDay != g_lastDay)
      g_built = BuildLines();

//--- the distance changes on every tick, so only the label is refreshed
   if(g_built && InpShowLabel)
      UpdateLabel(time[rates_total - 1], close[rates_total - 1]);

   return rates_total;
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, PREFIX);         // remove all lines and the label
   ChartRedraw();
  }
//+------------------------------------------------------------------+

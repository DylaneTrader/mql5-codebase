//+------------------------------------------------------------------+
//|                                                PrevDayLevels.mq5 |
//|                                     Copyright 2026, Your Name    |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Your Name"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Draws the previous day High, Low and Close as horizontal"
#property description "levels on the chart, with optional history and price labels."

#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//--- Inputs ---------------------------------------------------------
input group "Levels"
input bool            InpShowHigh    = true;        // Show previous day High
input bool            InpShowLow     = true;        // Show previous day Low
input bool            InpShowClose   = true;        // Show previous day Close
input int             InpDaysBack    = 3;           // Number of days to draw (1-100)
input bool            InpExtendRight = true;        // Extend today's levels to the right

input group "Lines"
input color           InpHighColor   = clrWhite;    // High line color
input color           InpLowColor    = clrSilver;   // Low line color
input color           InpCloseColor  = clrGray;     // Close line color
input ENUM_LINE_STYLE InpLineStyle   = STYLE_DASH;  // High/Low line style
input ENUM_LINE_STYLE InpCloseStyle  = STYLE_DOT;   // Close line style
input int             InpLineWidth   = 1;           // Line width (1-5)

input group "Labels"
input bool            InpShowLabels  = true;        // Show text labels with price
input color           InpLabelColor  = clrWhite;    // Label color
input int             InpLabelSize   = 8;           // Label font size

//--- Constants and globals -------------------------------------------
#define PREFIX "PrevDayLvl_"            // common prefix of all objects created

int      g_days    = 1;                 // validated number of days to draw
datetime g_lastDay = 0;                 // open time of the D1 bar used at last build
bool     g_built   = false;             // true once levels were drawn successfully

//+------------------------------------------------------------------+
//| Creates one horizontal level (trend line segment)                |
//+------------------------------------------------------------------+
void DrawLevel(const string name, const datetime t1, const datetime t2,
               const double price, const color clr,
               const ENUM_LINE_STYLE style, const bool rayRight)
  {
   if(ObjectCreate(0, name, OBJ_TREND, 0, t1, price, t2, price))
     {
      ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, name, OBJPROP_STYLE, style);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, InpLineWidth);
      ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, rayRight);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
  }

//+------------------------------------------------------------------+
//| Creates a text label anchored at the left end of a level         |
//+------------------------------------------------------------------+
void DrawLabel(const string name, const datetime t, const double price,
               const string caption)
  {
   if(ObjectCreate(0, name, OBJ_TEXT, 0, t, price))
     {
      ObjectSetString(0, name, OBJPROP_TEXT, caption + " " + DoubleToString(price, _Digits));
      ObjectSetInteger(0, name, OBJPROP_COLOR, InpLabelColor);
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpLabelSize);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_LOWER);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
  }

//+------------------------------------------------------------------+
//| Rebuilds all levels. Called only on the first calculation and    |
//| when a new daily bar appears, never on every tick.               |
//| Returns false if daily data is not available yet.                |
//+------------------------------------------------------------------+
bool BuildLevels()
  {
   MqlRates rates[];
   ArraySetAsSeries(rates, true);       // index 0 = current day, 1 = yesterday, ...

   //--- one extra bar: day d takes its levels from bar d+1
   int copied = CopyRates(_Symbol, PERIOD_D1, 0, g_days + 1, rates);
   if(copied < 2)
      return false;                     // history not ready, retry on next call

   ObjectsDeleteAll(0, PREFIX);         // remove the old set of levels
   int days = MathMin(g_days, copied - 1);

   for(int d = 0; d < days; d++)
     {
      //--- the segment spans the day on which the levels are "active"
      datetime tStart = rates[d].time;
      datetime tEnd   = (d == 0) ? rates[0].time + PeriodSeconds(PERIOD_D1)
                        : rates[d - 1].time;
      bool     ray    = (d == 0 && InpExtendRight);
      string   id     = IntegerToString(d);

      //--- levels come from the PREVIOUS daily bar (d + 1)
      if(InpShowHigh)
        {
         DrawLevel(PREFIX + "H_" + id, tStart, tEnd, rates[d + 1].high,
                   InpHighColor, InpLineStyle, ray);
         if(InpShowLabels)
            DrawLabel(PREFIX + "HT_" + id, tStart, rates[d + 1].high, "PDH");
        }
      if(InpShowLow)
        {
         DrawLevel(PREFIX + "L_" + id, tStart, tEnd, rates[d + 1].low,
                   InpLowColor, InpLineStyle, ray);
         if(InpShowLabels)
            DrawLabel(PREFIX + "LT_" + id, tStart, rates[d + 1].low, "PDL");
        }
      if(InpShowClose)
        {
         DrawLevel(PREFIX + "C_" + id, tStart, tEnd, rates[d + 1].close,
                   InpCloseColor, InpCloseStyle, ray);
         if(InpShowLabels)
            DrawLabel(PREFIX + "CT_" + id, tStart, rates[d + 1].close, "PDC");
        }
     }

   g_lastDay = rates[0].time;           // remember which day the levels belong to
   ChartRedraw();
   return true;
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpDaysBack < 1 || InpDaysBack > 100)
     {
      Print("PrevDayLevels: InpDaysBack must be between 1 and 100");
      return INIT_PARAMETERS_INCORRECT;
     }
   if(InpLineWidth < 1 || InpLineWidth > 5)
     {
      Print("PrevDayLevels: InpLineWidth must be between 1 and 5");
      return INIT_PARAMETERS_INCORRECT;
     }

   g_days    = InpDaysBack;
   g_lastDay = 0;
   g_built   = false;

   IndicatorSetString(INDICATOR_SHORTNAME, "PrevDayLevels");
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
      return prev_calculated;           // daily data not loaded yet

   //--- rebuild only on first run, after a failed build, or on a new day
   if(prev_calculated == 0 || !g_built || currentDay != g_lastDay)
      g_built = BuildLevels();

   return rates_total;
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, PREFIX);         // remove every object created by the indicator
   ChartRedraw();
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//|                                        RoundNumberMagnet.mq5     |
//|                            Copyright 2026, Omowumi Deborah Adebayo|
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Omowumi Deborah Adebayo"
#property link      "https://www.mql5.com"
#property version   "1.00"
#property description "Auto-scaled round-number / psychological level grid with a nearest-magnet readout"
#property indicator_chart_window
#property indicator_plots 0

//--- input group: levels
input group "Levels";
input double InpManualStep        = 0.0;   // Manual level spacing in price units; 0 = auto-detect from price magnitude
input int    InpLevelsEachSide    = 6;      // Big-figure levels drawn above and below the current price
input bool   InpShowHalfLevels    = true;   // Also draw the half-level (50%) line between each pair of big figures
input double InpRecenterThreshold = 0.70;   // Recenter the grid once price drifts this fraction of the half-band width (0-1)

//--- input group: alerts
input group "Alerts";
input bool InpAlertOnApproach = false; // Fire a one-shot alert when price nears any magnet level
input int  InpApproachPoints  = 50;    // Distance, in points, that counts as "near" a magnet
input int  InpRearmPoints     = 100;   // Must move back out this many points before it can alert again

//--- input group: panel
input group "Panel";
input ENUM_BASE_CORNER InpCorner = CORNER_LEFT_UPPER; // Readout panel corner
input int InpCornerX = 20; // Panel X offset, pixels
input int InpCornerY = 20; // Panel Y offset, pixels

//--- input group: line style
input group "Line style";
input color InpBigColor  = clrSilver;   // Big-figure line color
input color InpHalfColor = clrDimGray;  // Half-level line color

//--- globals
string g_prefix;          // object-name prefix, unique per chart instance
double g_step    = 0.0;   // currently built grid spacing, 0 = not built yet
double g_center  = 0.0;   // currently built grid center price
bool   g_armed   = false; // approach-alert latch
double g_lastClose = 0.0; // last processed close, cheap re-entry guard

//+------------------------------------------------------------------+
//| log10 via natural log - MQL5 has no built-in MathLog10            |
//+------------------------------------------------------------------+
double Log10(const double x)
  {
   return MathLog(x) / MathLog(10.0);
  }

//+------------------------------------------------------------------+
//| Pick a sensible round-number step from the price's own magnitude |
//| e.g. ~1.10 EURUSD -> 0.0100, ~150 USDJPY -> 1.00, ~1950 XAUUSD   |
//| -> 10.00 - matches how traders actually talk about "figures"     |
//+------------------------------------------------------------------+
double AutoStep(const double price)
  {
   if(price <= 0.0)
      return 0.0001;
   double step = MathPow(10.0, MathFloor(Log10(price)) - 2.0);
   if(step <= 0.0)
      return 0.0001;
   return step;
  }

//+------------------------------------------------------------------+
//| Tear down and redraw the level grid around a new center price   |
//+------------------------------------------------------------------+
void RebuildGrid(const double price, const double step)
  {
   ObjectsDeleteAll(ChartID(), g_prefix + "Lvl_");

   double center = MathRound(price / step) * step;
   int digits = (int)MathMax(0.0, MathCeil(-Log10(step)) + 2.0);

   for(int i = -InpLevelsEachSide; i <= InpLevelsEachSide; i++)
     {
      double big = center + i * step;

      string bigName = g_prefix + "Lvl_Big_" + IntegerToString(i + InpLevelsEachSide);
      ObjectCreate(ChartID(), bigName, OBJ_HLINE, 0, 0, big);
      ObjectSetDouble(ChartID(), bigName, OBJPROP_PRICE, 0, big);
      ObjectSetInteger(ChartID(), bigName, OBJPROP_COLOR, InpBigColor);
      ObjectSetInteger(ChartID(), bigName, OBJPROP_STYLE, STYLE_DASH);
      ObjectSetInteger(ChartID(), bigName, OBJPROP_WIDTH, 1);
      ObjectSetInteger(ChartID(), bigName, OBJPROP_BACK, true);
      ObjectSetInteger(ChartID(), bigName, OBJPROP_SELECTABLE, false);
      ObjectSetString(ChartID(), bigName, OBJPROP_TEXT, DoubleToString(big, digits));

      if(InpShowHalfLevels && i < InpLevelsEachSide)
        {
         double half = big + step / 2.0;
         string halfName = g_prefix + "Lvl_Half_" + IntegerToString(i + InpLevelsEachSide);
         ObjectCreate(ChartID(), halfName, OBJ_HLINE, 0, 0, half);
         ObjectSetDouble(ChartID(), halfName, OBJPROP_PRICE, 0, half);
         ObjectSetInteger(ChartID(), halfName, OBJPROP_COLOR, InpHalfColor);
         ObjectSetInteger(ChartID(), halfName, OBJPROP_STYLE, STYLE_DOT);
         ObjectSetInteger(ChartID(), halfName, OBJPROP_WIDTH, 1);
         ObjectSetInteger(ChartID(), halfName, OBJPROP_BACK, true);
         ObjectSetInteger(ChartID(), halfName, OBJPROP_SELECTABLE, false);
        }
     }

   g_center = center;
   ChartRedraw(ChartID());
  }

//+------------------------------------------------------------------+
//| Refresh the nearest-magnet readout - pure arithmetic, no object  |
//| scan needed: every magnet (big or half) is a multiple of step/2, |
//| so rounding to that unit always lands on the true nearest one.   |
//+------------------------------------------------------------------+
void UpdatePanel(const double price, const double step)
  {
   double halfStep = step / 2.0;
   double magnet   = MathRound(price / halfStep) * halfStep;
   double dist     = price - magnet;
   double distPts  = MathAbs(dist) / _Point;
   int digits = (int)MathMax(0.0, MathCeil(-Log10(step)) + 2.0);

   string txt = StringFormat("Magnet: %s   Dist: %.0f pts", DoubleToString(magnet, digits), distPts);

   string name = g_prefix + "Panel";
   if(ObjectFind(ChartID(), name) < 0)
     {
      ObjectCreate(ChartID(), name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(ChartID(), name, OBJPROP_CORNER, InpCorner);
      ObjectSetInteger(ChartID(), name, OBJPROP_XDISTANCE, InpCornerX);
      ObjectSetInteger(ChartID(), name, OBJPROP_YDISTANCE, InpCornerY);
      ObjectSetString(ChartID(), name, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(ChartID(), name, OBJPROP_FONTSIZE, 9);
     }
   ObjectSetString(ChartID(), name, OBJPROP_TEXT, txt);
   ObjectSetInteger(ChartID(), name, OBJPROP_COLOR, distPts <= InpApproachPoints ? clrOrange : clrSilver);
  }

//+------------------------------------------------------------------+
//| One-shot alert when price comes within InpApproachPoints of any  |
//| magnet, re-armed only once it pulls back past InpRearmPoints     |
//+------------------------------------------------------------------+
void CheckApproachAlert(const double price, const double step)
  {
   if(!InpAlertOnApproach)
      return;

   double halfStep = step / 2.0;
   double magnet    = MathRound(price / halfStep) * halfStep;
   double distPts   = MathAbs(price - magnet) / _Point;

   if(!g_armed && distPts <= InpApproachPoints)
     {
      g_armed = true;
      int digits = (int)MathMax(0.0, MathCeil(-Log10(step)) + 2.0);
      string msg = StringFormat("%s: price %s is %.0f pts from magnet %s",
                                 _Symbol, DoubleToString(price, digits), distPts,
                                 DoubleToString(magnet, digits));
      Print("RoundNumberMagnet: ", msg);
      Alert(msg);
     }
   else if(g_armed && distPts >= InpRearmPoints)
      g_armed = false;
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                        |
//+------------------------------------------------------------------+
int OnInit()
  {
   g_prefix = "RNMagnet_" + IntegerToString((int)ChartID()) + "_";
   g_step   = 0.0;
   g_center = 0.0;
   g_armed  = false;

   IndicatorSetString(INDICATOR_SHORTNAME, "RoundNumberMagnet");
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
      return rates_total;

   double price = close[rates_total - 1];
   if(price == g_lastClose && g_step > 0.0)
      return rates_total; // nothing changed since the last tick's work
   g_lastClose = price;

   double step = (InpManualStep > 0.0) ? InpManualStep : AutoStep(price);

   bool needRebuild = (g_step <= 0.0) || (MathAbs(step - g_step) > 0.0000001);
   if(!needRebuild)
     {
      double halfBand = step * InpLevelsEachSide;
      double drift = MathAbs(price - g_center);
      if(halfBand > 0.0 && drift > halfBand * InpRecenterThreshold)
         needRebuild = true;
     }

   if(needRebuild)
     {
      RebuildGrid(price, step);
      g_step = step;
     }

   UpdatePanel(price, step);
   CheckApproachAlert(price, step);

   return rates_total;
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                      |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(ChartID(), g_prefix);
   ChartRedraw(ChartID());
  }
//+------------------------------------------------------------------+

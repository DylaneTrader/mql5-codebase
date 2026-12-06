//+------------------------------------------------------------------+
//|                                                  FvgDetector.mq5 |
//|                                     Copyright 2026, Your Name    |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Your Name"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Fair Value Gap (FVG) detector with auto-removal when filled."
#property description "Bullish and bearish gaps are drawn as boxes that disappear"
#property description "once the price fills them."

#property indicator_chart_window
#property indicator_plots   0

//--- Types ----------------------------------------------------------
enum ENUM_FVG_FILL
  {
   FVG_FILL_TOUCH,                      // Touch: price enters the gap
   FVG_FILL_HALF,                       // Half: price reaches the middle of the gap
   FVG_FILL_FULL                        // Full: price crosses the whole gap
  };

struct FvgZone
  {
   string            name;              // name of the rectangle object
   bool              bull;              // true = bullish gap, false = bearish gap
   double            top;               // upper edge of the gap
   double            bottom;            // lower edge of the gap
  };

//--- Inputs ---------------------------------------------------------
input group "Detection"
input int             InpMinGapPoints = 10;            // Minimum gap size in points (0 = any gap)
input int             InpLookbackBars = 500;           // Bars scanned at start (10-5000)
input int             InpMaxZones     = 30;            // Maximum number of zones kept (1-200)

input group "Fill rule"
input ENUM_FVG_FILL   InpFillMode     = FVG_FILL_FULL; // When is a gap considered filled
input bool            InpDeleteFilled = true;          // Delete filled zones (false = keep them as gray boxes)
input color           InpFilledColor  = clrDimGray;    // Color of filled zones when they are kept

input group "Appearance"
input color           InpBullColor    = clrWhite;      // Bullish gap color
input color           InpBearColor    = clrGray;       // Bearish gap color
input ENUM_LINE_STYLE InpZoneStyle    = STYLE_DASH;    // Zone border style
input int             InpZoneWidth    = 1;             // Zone border width (1-5)
input bool            InpFillZones    = false;         // Fill zones with color
input int             InpExtendBars   = 20;            // Bars the zones extend to the right of the last bar (0-200)

input group "Alerts"
input bool            InpAlertNew     = false;         // Alert when a new gap forms on a closed bar

//--- Constants and globals -------------------------------------------
#define PREFIX "Fvg_"                   // prefix of all chart objects created

FvgZone  g_zones[];                     // active (unfilled) zones, oldest first
int      g_count   = 0;                 // number of active zones
string   g_ghosts[];                    // names of filled zones kept on the chart
int      g_nGhosts = 0;                 // number of kept filled zones
int      g_nextBar = 0;                 // index of the next closed bar to process
datetime g_endTime = 0;                 // right edge of the boxes of active zones
bool     g_dirty   = false;             // true when the chart needs a redraw

//+------------------------------------------------------------------+
//| Deletes all objects and clears the state                         |
//+------------------------------------------------------------------+
void ResetState()
  {
   ObjectsDeleteAll(0, PREFIX);
   ArrayResize(g_zones, 0);
   ArrayResize(g_ghosts, 0);
   g_count   = 0;
   g_nGhosts = 0;
   g_dirty   = true;
  }

//+------------------------------------------------------------------+
//| Removes the zone at index idx from the active list               |
//+------------------------------------------------------------------+
void RemoveZoneAt(const int idx)
  {
   for(int k = idx; k < g_count - 1; k++)
      g_zones[k] = g_zones[k + 1];                          // shift to keep the time order
   g_count--;
   ArrayResize(g_zones, g_count);
  }

//+------------------------------------------------------------------+
//| Stores a name in the list of kept filled zones (oldest dropped)  |
//+------------------------------------------------------------------+
void AddGhost(const string name)
  {
   ArrayResize(g_ghosts, g_nGhosts + 1);
   g_ghosts[g_nGhosts++] = name;
   if(g_nGhosts > InpMaxZones)
     {
      ObjectDelete(0, g_ghosts[0]);                         // drop the oldest one
      for(int k = 0; k < g_nGhosts - 1; k++)
         g_ghosts[k] = g_ghosts[k + 1];
      g_nGhosts--;
      ArrayResize(g_ghosts, g_nGhosts);
     }
  }

//+------------------------------------------------------------------+
//| Checks all active zones against the High/Low of bar j            |
//+------------------------------------------------------------------+
void CheckFills(const int j, const datetime &time[], const double &high[],
                const double &low[])
  {
   for(int z = g_count - 1; z >= 0; z--)
     {
      double mid    = (g_zones[z].top + g_zones[z].bottom) / 2.0;
      bool   filled = false;

      if(g_zones[z].bull)
        {
         //--- bullish gap is filled from above: the Low moves down into it
         double level = (InpFillMode == FVG_FILL_TOUCH) ? g_zones[z].top
                        : (InpFillMode == FVG_FILL_HALF) ? mid : g_zones[z].bottom;
         filled = (low[j] <= level);
        }
      else
        {
         //--- bearish gap is filled from below: the High moves up into it
         double level = (InpFillMode == FVG_FILL_TOUCH) ? g_zones[z].bottom
                        : (InpFillMode == FVG_FILL_HALF) ? mid : g_zones[z].top;
         filled = (high[j] >= level);
        }

      if(!filled)
         continue;

      string name = g_zones[z].name;
      if(InpDeleteFilled)
         ObjectDelete(0, name);                             // auto-removal
      else
        {
         //--- keep the box, but stop it at the fill time and make it gray
         ObjectSetInteger(0, name, OBJPROP_TIME, 1, time[j]);
         ObjectSetInteger(0, name, OBJPROP_COLOR, InpFilledColor);
         ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_DOT);
         ObjectSetInteger(0, name, OBJPROP_FILL, false);
         AddGhost(name);
        }
      RemoveZoneAt(z);
      g_dirty = true;
     }
  }

//+------------------------------------------------------------------+
//| Looks for a new gap whose third candle is bar j                  |
//+------------------------------------------------------------------+
void DetectFvg(const int j, const datetime &time[], const double &high[],
               const double &low[], const bool notify)
  {
   bool   bull = false;
   double top = 0.0, bottom = 0.0;

   if(low[j] > high[j - 2])                                 // bullish: gap above candle j-2
     {
      bull   = true;
      top    = low[j];
      bottom = high[j - 2];
     }
   else
      if(high[j] < low[j - 2])                              // bearish: gap below candle j-2
        {
         bull   = false;
         top    = low[j - 2];
         bottom = high[j];
        }
      else
         return;                                            // no gap

   double points = (top - bottom) / _Point;
   if(points < InpMinGapPoints)
      return;                                               // gap is too small

//--- keep at most InpMaxZones active zones: drop the oldest one
   if(g_count >= InpMaxZones)
     {
      ObjectDelete(0, g_zones[0].name);
      RemoveZoneAt(0);
     }

   string name = PREFIX + (bull ? "B_" : "S_") + IntegerToString((long)time[j - 2]);
   if(ObjectCreate(0, name, OBJ_RECTANGLE, 0, time[j - 2], top, g_endTime, bottom))
     {
      ObjectSetInteger(0, name, OBJPROP_COLOR, bull ? InpBullColor : InpBearColor);
      ObjectSetInteger(0, name, OBJPROP_STYLE, InpZoneStyle);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, InpZoneWidth);
      ObjectSetInteger(0, name, OBJPROP_FILL, InpFillZones);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetString(0, name, OBJPROP_TOOLTIP,
                      StringFormat("%s FVG, %.0f pts", bull ? "Bullish" : "Bearish", points));

      ArrayResize(g_zones, g_count + 1);
      g_zones[g_count].name   = name;
      g_zones[g_count].bull   = bull;
      g_zones[g_count].top    = top;
      g_zones[g_count].bottom = bottom;
      g_count++;
      g_dirty = true;

      if(notify && InpAlertNew)
         Alert(StringFormat("%s %s: %s FVG %s - %s", _Symbol,
                            StringSubstr(EnumToString(_Period), 7),
                            bull ? "Bullish" : "Bearish",
                            DoubleToString(bottom, _Digits), DoubleToString(top, _Digits)));
     }
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpMinGapPoints < 0 || InpLookbackBars < 10 || InpLookbackBars > 5000 ||
      InpMaxZones < 1 || InpMaxZones > 200 || InpZoneWidth < 1 || InpZoneWidth > 5 ||
      InpExtendBars < 0 || InpExtendBars > 200)
     {
      Print("FvgDetector: check InpMinGapPoints (>= 0), InpLookbackBars (10-5000), "
            "InpMaxZones (1-200), InpZoneWidth (1-5), InpExtendBars (0-200)");
      return INIT_PARAMETERS_INCORRECT;
     }
   g_count   = 0;
   g_nGhosts = 0;
   g_nextBar = 0;
   IndicatorSetString(INDICATOR_SHORTNAME, "FvgDetector");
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
   if(rates_total < 4)
      return 0;

   int last = rates_total - 1;                              // index of the forming bar
   g_endTime = time[last] + (datetime)(InpExtendBars * PeriodSeconds());

//--- first call (or history reload): start from scratch, scan a limited history
   bool full = (prev_calculated == 0 || last < g_nextBar);
   if(full)
     {
      ResetState();
      g_nextBar = MathMax(2, last - InpLookbackBars);
     }

//--- closed bars only, in time order: fills first, then new gaps
   int processed = 0;
   for(int j = g_nextBar; j <= last - 1; j++)
     {
      CheckFills(j, time, high, low);                       // zones created before bar j
      DetectFvg(j, time, high, low, !full);                 // gap whose third candle is bar j
      processed++;
     }
   g_nextBar = MathMax(g_nextBar, last);

//--- the forming bar can only fill gaps, it never creates one
   CheckFills(last, time, high, low);

//--- after new bars, move the right edge of the active zones
   if(processed > 0 && !full)
     {
      for(int z = 0; z < g_count; z++)
         ObjectSetInteger(0, g_zones[z].name, OBJPROP_TIME, 1, g_endTime);
      g_dirty = true;
     }

   if(g_dirty)
     {
      ChartRedraw();
      g_dirty = false;
     }
   return rates_total;
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, PREFIX);         // remove all zones
   ChartRedraw();
  }
//+------------------------------------------------------------------+

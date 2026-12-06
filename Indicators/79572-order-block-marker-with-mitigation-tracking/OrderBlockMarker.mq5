//+------------------------------------------------------------------+
//|                                              OrderBlockMarker.mq5|
//|                                     Copyright 2026, Your Name    |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Your Name"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Order Block Marker with Mitigation Tracking."
#property description "Marks the last opposite candle before a strong impulse and tracks"
#property description "its state: fresh, mitigated (price returned) or broken (removed)."

#property indicator_chart_window
#property indicator_plots   0

//--- Types ----------------------------------------------------------
enum ENUM_OB_ZONE
  {
   OB_ZONE_RANGE,                       // Full candle range (High - Low)
   OB_ZONE_BODY                         // Candle body (Open - Close)
  };

enum ENUM_OB_MIT
  {
   OB_MIT_TOUCH,                        // Touch: price enters the zone
   OB_MIT_HALF                          // Half: price reaches the middle of the zone
  };

struct ObZone
  {
   string            name;              // name of the rectangle object
   string            label;             // name of the text object (may not exist)
   bool              bull;              // true = bullish order block, false = bearish
   bool              mitigated;         // false = fresh, true = mitigated (price returned)
   double            top;               // upper edge of the zone
   double            bottom;            // lower edge of the zone
  };

//--- Inputs ---------------------------------------------------------
input group "Detection"
input int             InpImpulseBars  = 3;             // Bars after the block that must show the impulse (2-10)
input double          InpImpulseMult  = 2.0;           // Minimum impulse size in average candle ranges (0.5-10)
input int             InpAvgPeriod    = 14;            // Period of the average candle range (2-100)
input ENUM_OB_ZONE    InpZoneMode     = OB_ZONE_RANGE; // Zone height: full range or body
input int             InpLookbackBars = 500;           // Bars scanned at start (30-5000)
input int             InpMaxZones     = 20;            // Maximum number of zones kept (1-200)

input group "Mitigation"
input ENUM_OB_MIT     InpMitigation   = OB_MIT_TOUCH;  // When is a block considered mitigated
input bool            InpShowMitigated = true;         // Keep mitigated blocks (false = delete them)
input color           InpMitigatedColor = clrDimGray;  // Color of mitigated blocks

input group "Appearance"
input color           InpBullColor    = clrWhite;      // Bullish order block color
input color           InpBearColor    = clrGray;       // Bearish order block color
input ENUM_LINE_STYLE InpZoneStyle    = STYLE_DASH;    // Border style of fresh blocks
input int             InpZoneWidth    = 1;             // Border width (1-5)
input bool            InpFillZones    = false;         // Fill fresh blocks with color
input int             InpExtendBars   = 20;            // Bars the zones extend to the right of the last bar (0-200)
input bool            InpShowLabels   = true;          // Show a text label at the left edge of each block
input int             InpLabelSize    = 8;             // Label font size (6-20)

input group "Alerts"
input bool            InpAlertNew     = false;         // Alert when a new order block is confirmed

//--- Constants and globals -------------------------------------------
#define PREFIX "OrdBlk_"                // prefix of all chart objects created

ObZone   g_zones[];                     // active zones (fresh and mitigated), oldest first
int      g_count   = 0;                 // number of zones in the list
int      g_nextBar = 0;                 // index of the next closed bar to process
datetime g_endTime = 0;                 // right edge of the boxes
bool     g_dirty   = false;             // true when the chart needs a redraw

//+------------------------------------------------------------------+
//| Deletes all objects and clears the state                         |
//+------------------------------------------------------------------+
void ResetState()
  {
   ObjectsDeleteAll(0, PREFIX);
   ArrayResize(g_zones, 0);
   g_count = 0;
   g_dirty = true;
  }

//+------------------------------------------------------------------+
//| Deletes the objects of zone idx and removes it from the list     |
//+------------------------------------------------------------------+
void RemoveZoneAt(const int idx)
  {
   ObjectDelete(0, g_zones[idx].name);
   ObjectDelete(0, g_zones[idx].label);                     // harmless if it does not exist
   for(int k = idx; k < g_count - 1; k++)
      g_zones[k] = g_zones[k + 1];                          // shift to keep the time order
   g_count--;
   ArrayResize(g_zones, g_count);
   g_dirty = true;
  }

//+------------------------------------------------------------------+
//| Average High-Low range of 'period' bars ending at bar k         |
//+------------------------------------------------------------------+
double AvgRange(const int k, const double &high[], const double &low[])
  {
   double sum = 0.0;
   for(int t = k - InpAvgPeriod + 1; t <= k; t++)
      sum += high[t] - low[t];
   return sum / InpAvgPeriod;
  }

//+------------------------------------------------------------------+
//| True if a bar with this High/Low has entered the zone            |
//| (the entry level depends on InpMitigation)                       |
//+------------------------------------------------------------------+
bool Entered(const bool bull, const double top, const double bottom,
             const double hi, const double lo)
  {
   double mid = (top + bottom) / 2.0;
   if(bull)                                                 // price returns from above
      return (lo <= ((InpMitigation == OB_MIT_TOUCH) ? top : mid));
   return (hi >= ((InpMitigation == OB_MIT_TOUCH) ? bottom : mid));   // price returns from below
  }

//+------------------------------------------------------------------+
//| True if a close is beyond the far side of the zone (block broken)|
//+------------------------------------------------------------------+
bool Broken(const bool bull, const double top, const double bottom, const double cl)
  {
   return bull ? (cl < bottom) : (cl > top);
  }

//+------------------------------------------------------------------+
//| Restyles a zone that has just been mitigated                     |
//+------------------------------------------------------------------+
void MarkMitigated(const int z)
  {
   string tip = (g_zones[z].bull ? "Bullish" : "Bearish") + " order block, mitigated";
   ObjectSetInteger(0, g_zones[z].name, OBJPROP_COLOR, InpMitigatedColor);
   ObjectSetInteger(0, g_zones[z].name, OBJPROP_STYLE, STYLE_DOT);
   ObjectSetInteger(0, g_zones[z].name, OBJPROP_FILL, false);
   ObjectSetString(0, g_zones[z].name, OBJPROP_TOOLTIP, tip);
   if(ObjectFind(0, g_zones[z].label) >= 0)
     {
      ObjectSetInteger(0, g_zones[z].label, OBJPROP_COLOR, InpMitigatedColor);
      ObjectSetString(0, g_zones[z].label, OBJPROP_TEXT,
                      (g_zones[z].bull ? "Bull OB" : "Bear OB") + " (mitigated)");
     }
  }

//+------------------------------------------------------------------+
//| Updates the state of all zones with bar j.                       |
//| 'closed' = false for the forming bar: only wick entries are      |
//| evaluated, because a close is not final yet.                     |
//+------------------------------------------------------------------+
void CheckStates(const int j, const double &high[], const double &low[],
                 const double &close[], const bool closed)
  {
   for(int z = g_count - 1; z >= 0; z--)
     {
      //--- broken: a closed bar finished beyond the far side of the block
      if(closed && Broken(g_zones[z].bull, g_zones[z].top, g_zones[z].bottom, close[j]))
        {
         RemoveZoneAt(z);
         continue;
        }
      if(g_zones[z].mitigated)
         continue;                                          // already mitigated

      //--- mitigated: price came back into the block
      if(Entered(g_zones[z].bull, g_zones[z].top, g_zones[z].bottom, high[j], low[j]))
        {
         if(!InpShowMitigated)
            RemoveZoneAt(z);
         else
           {
            g_zones[z].mitigated = true;
            MarkMitigated(z);
            g_dirty = true;
           }
        }
     }
  }

//+------------------------------------------------------------------+
//| Looks for an order block whose impulse is confirmed at bar j.    |
//| The block candle is k = j - InpImpulseBars.                      |
//+------------------------------------------------------------------+
void DetectBlock(const int j, const datetime &time[], const double &open[],
                 const double &high[], const double &low[], const double &close[],
                 const bool notify)
  {
   int k = j - InpImpulseBars;
   if(k < InpAvgPeriod)
      return;                                               // not enough history for the average

   //--- 1) block candle k, then a displacement candle k+1 that closes beyond it
   bool bull = false;
   if(close[k] < open[k] && close[k + 1] > open[k + 1] && close[k + 1] > high[k])
      bull = true;                                          // last down candle before an up move
   else
      if(close[k] > open[k] && close[k + 1] < open[k + 1] && close[k + 1] < low[k])
         bull = false;                                      // last up candle before a down move
      else
         return;

   //--- 2) impulse size measured from the block to the extreme of bars k+1..j
   double move;
   if(bull)
     {
      double hh = high[k + 1];
      for(int t = k + 2; t <= j; t++)
         hh = MathMax(hh, high[t]);
      move = hh - low[k];
     }
   else
     {
      double ll = low[k + 1];
      for(int t = k + 2; t <= j; t++)
         ll = MathMin(ll, low[t]);
      move = high[k] - ll;
     }
   double avg = AvgRange(k, high, low);
   if(avg <= 0.0 || move < InpImpulseMult * avg)
      return;                                               // impulse is too weak

   //--- 3) zone edges
   double top, bottom;
   if(InpZoneMode == OB_ZONE_RANGE)
     {
      top    = high[k];
      bottom = low[k];
     }
   else
     {
      top    = MathMax(open[k], close[k]);
      bottom = MathMin(open[k], close[k]);
     }
   if(top - bottom <= 0.0)
      return;                                               // empty body (doji)

   //--- 4) skip blocks already mitigated or broken before the impulse was confirmed
   for(int t = k + 2; t <= j; t++)
      if(Broken(bull, top, bottom, close[t]) || Entered(bull, top, bottom, high[t], low[t]))
         return;

   //--- 5) keep at most InpMaxZones zones: drop the oldest one
   if(g_count >= InpMaxZones)
      RemoveZoneAt(0);

   string key   = (bull ? "B_" : "S_") + IntegerToString((long)time[k]);
   string name  = PREFIX + key;
   string label = PREFIX + "T_" + key;
   color  clr   = bull ? InpBullColor : InpBearColor;

   if(!ObjectCreate(0, name, OBJ_RECTANGLE, 0, time[k], top, g_endTime, bottom))
      return;
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_STYLE, InpZoneStyle);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, InpZoneWidth);
   ObjectSetInteger(0, name, OBJPROP_FILL, InpFillZones);
   ObjectSetInteger(0, name, OBJPROP_BACK, true);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   ObjectSetString(0, name, OBJPROP_TOOLTIP,
                   (bull ? "Bullish" : "Bearish") + " order block, fresh");

   if(InpShowLabels && ObjectCreate(0, label, OBJ_TEXT, 0, time[k], top))
     {
      ObjectSetString(0, label, OBJPROP_TEXT, bull ? "Bull OB" : "Bear OB");
      ObjectSetInteger(0, label, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, label, OBJPROP_FONTSIZE, InpLabelSize);
      ObjectSetInteger(0, label, OBJPROP_ANCHOR, ANCHOR_LEFT_LOWER);
      ObjectSetInteger(0, label, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, label, OBJPROP_HIDDEN, true);
     }

   ArrayResize(g_zones, g_count + 1);
   g_zones[g_count].name      = name;
   g_zones[g_count].label     = label;
   g_zones[g_count].bull      = bull;
   g_zones[g_count].mitigated = false;
   g_zones[g_count].top       = top;
   g_zones[g_count].bottom    = bottom;
   g_count++;
   g_dirty = true;

   if(notify && InpAlertNew)
      Alert(StringFormat("%s %s: %s order block %s - %s", _Symbol,
                         StringSubstr(EnumToString(_Period), 7),
                         bull ? "Bullish" : "Bearish",
                         DoubleToString(bottom, _Digits), DoubleToString(top, _Digits)));
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpImpulseBars < 2 || InpImpulseBars > 10 || InpImpulseMult < 0.5 || InpImpulseMult > 10.0 ||
      InpAvgPeriod < 2 || InpAvgPeriod > 100 || InpLookbackBars < 30 || InpLookbackBars > 5000 ||
      InpMaxZones < 1 || InpMaxZones > 200 || InpZoneWidth < 1 || InpZoneWidth > 5 ||
      InpExtendBars < 0 || InpExtendBars > 200 || InpLabelSize < 6 || InpLabelSize > 20)
     {
      Print("OrderBlockMarker: please check the input ranges shown in the input comments");
      return INIT_PARAMETERS_INCORRECT;
     }
   g_count   = 0;
   g_nextBar = 0;
   IndicatorSetString(INDICATOR_SHORTNAME, "OrderBlockMarker");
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
   if(rates_total < InpAvgPeriod + InpImpulseBars + 3)
      return 0;

   int last = rates_total - 1;                              // index of the forming bar
   g_endTime = time[last] + (datetime)(InpExtendBars * PeriodSeconds());

//--- first call (or history reload): start from scratch, scan a limited history
   bool full = (prev_calculated == 0 || last < g_nextBar);
   if(full)
     {
      ResetState();
      g_nextBar = MathMax(InpAvgPeriod + InpImpulseBars, last - InpLookbackBars);
     }

//--- closed bars only, in time order: update states first, then look for new blocks
   int processed = 0;
   for(int j = g_nextBar; j <= last - 1; j++)
     {
      CheckStates(j, high, low, close, true);
      DetectBlock(j, time, open, high, low, close, !full);
      processed++;
     }
   g_nextBar = MathMax(g_nextBar, last);

//--- the forming bar can mitigate a block (wick), but cannot break or create one
   CheckStates(last, high, low, close, false);

//--- after new bars, move the right edge of the boxes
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
   ObjectsDeleteAll(0, PREFIX);         // remove all zones and labels
   ChartRedraw();
  }
//+------------------------------------------------------------------+

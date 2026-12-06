//+------------------------------------------------------------------+
//|                                          PremiumDiscountZones.mq5|
//|                                     Copyright 2026, Your Name    |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Your Name"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Premium and Discount zones of the current swing range."
#property description "The range between the last swing high and swing low is split at 50%:"
#property description "upper half = Premium, lower half = Discount."

#property indicator_chart_window
#property indicator_plots   0

//--- Inputs ---------------------------------------------------------
input group "Swing range"
input int             InpSwingBars       = 5;            // Bars on each side that define a swing (1-30)
input int             InpLookbackBars    = 500;          // Bars scanned at start (30-5000)

input group "Zones"
input bool            InpShowPremium     = true;         // Show the Premium zone (upper half)
input bool            InpShowDiscount    = true;         // Show the Discount zone (lower half)
input bool            InpShowEquilibrium = true;         // Show the Equilibrium line (50%)
input int             InpExtendBars      = 20;           // Bars the zones extend to the right of the last bar (0-200)

input group "Appearance"
input color           InpPremiumColor    = clrGray;      // Premium zone color
input color           InpDiscountColor   = clrWhite;     // Discount zone color
input color           InpEqColor         = clrSilver;    // Equilibrium line color
input ENUM_LINE_STYLE InpZoneStyle       = STYLE_DASH;   // Zone border style
input ENUM_LINE_STYLE InpEqStyle         = STYLE_DOT;    // Equilibrium line style
input int             InpLineWidth       = 1;            // Border/line width (1-5; dash/dot styles need 1)
input bool            InpFillZones       = false;        // Fill zones with color
input bool            InpShowLabels      = true;         // Show zone labels at the left edge
input int             InpLabelSize       = 8;            // Zone label font size (6-20)

input group "Info label"
input bool            InpShowInfo        = true;         // Show where the price is inside the range
input color           InpInfoColor       = clrWhite;     // Info label color

//--- Constants and globals -------------------------------------------
#define PREFIX "PdZones_"               // prefix of all chart objects created

//--- swing state
double   g_hPrice = 0.0;                // last confirmed swing high
int      g_hBar   = 0;                  // bar index of that swing high
bool     g_hValid = false;              // a swing high exists
double   g_lPrice = 0.0;                // last confirmed swing low
int      g_lBar   = 0;                  // bar index of that swing low
bool     g_lValid = false;              // a swing low exists

//--- current range (extremes of closed bars since the older swing)
bool     g_active = false;              // true when both swings exist
int      g_anchor = 0;                  // bar index where the range starts (older swing)
double   g_rHigh  = 0.0;                // highest High since the anchor, closed bars
double   g_rLow   = 0.0;                // lowest Low since the anchor, closed bars

//--- drawing and processing state
int      g_dAnchor   = -1;              // anchor used for the objects drawn last
double   g_dHigh     = 0.0;             // range High used for the objects drawn last
double   g_dLow      = 0.0;             // range Low used for the objects drawn last
datetime g_dEnd      = 0;               // right edge used for the objects drawn last
string   g_cacheInfo = "";              // last text of the info label
int      g_nextBar   = 0;               // index of the next closed bar to process
bool     g_dirty     = false;           // true when the chart needs a redraw

//+------------------------------------------------------------------+
//| Clears objects and state                                         |
//+------------------------------------------------------------------+
void ResetState()
  {
   ObjectsDeleteAll(0, PREFIX);
   g_hValid = false;
   g_lValid = false;
   g_active = false;
   g_dAnchor   = -1;
   g_dHigh     = 0.0;
   g_dLow      = 0.0;
   g_dEnd      = 0;
   g_cacheInfo = "";
   g_dirty     = true;
  }

//+------------------------------------------------------------------+
//| Creates a rectangle or moves an existing one                     |
//+------------------------------------------------------------------+
void PutRect(const string name, const datetime t1, const double p1,
             const datetime t2, const double p2, const color clr)
  {
   if(ObjectFind(0, name) < 0)
     {
      if(!ObjectCreate(0, name, OBJ_RECTANGLE, 0, t1, p1, t2, p2))
         return;
      ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, name, OBJPROP_STYLE, InpZoneStyle);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, InpLineWidth);
      ObjectSetInteger(0, name, OBJPROP_FILL, InpFillZones);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      return;
     }
   ObjectSetInteger(0, name, OBJPROP_TIME, 0, t1);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 0, p1);
   ObjectSetInteger(0, name, OBJPROP_TIME, 1, t2);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 1, p2);
  }

//+------------------------------------------------------------------+
//| Creates the horizontal equilibrium line or moves it              |
//+------------------------------------------------------------------+
void PutLine(const string name, const datetime t1, const datetime t2, const double price)
  {
   if(ObjectFind(0, name) < 0)
     {
      if(!ObjectCreate(0, name, OBJ_TREND, 0, t1, price, t2, price))
         return;
      ObjectSetInteger(0, name, OBJPROP_COLOR, InpEqColor);
      ObjectSetInteger(0, name, OBJPROP_STYLE, InpEqStyle);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, InpLineWidth);
      ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      return;
     }
   ObjectSetInteger(0, name, OBJPROP_TIME, 0, t1);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 0, price);
   ObjectSetInteger(0, name, OBJPROP_TIME, 1, t2);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 1, price);
  }

//+------------------------------------------------------------------+
//| Creates a text label or moves an existing one                    |
//+------------------------------------------------------------------+
void PutText(const string name, const datetime t, const double price,
             const string text, const color clr, const ENUM_ANCHOR_POINT anchor)
  {
   if(ObjectFind(0, name) < 0)
     {
      if(!ObjectCreate(0, name, OBJ_TEXT, 0, t, price))
         return;
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpLabelSize);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, name, OBJPROP_TIME, 0, t);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 0, price);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
  }

//+------------------------------------------------------------------+
//| Draws or updates all objects of the current range                |
//+------------------------------------------------------------------+
void DrawRange(const datetime t1, const datetime t2, const double hi, const double lo)
  {
   double mid = (hi + lo) / 2.0;                            // equilibrium

   if(InpShowPremium)
      PutRect(PREFIX + "Prem", t1, hi, t2, mid, InpPremiumColor);
   if(InpShowDiscount)
      PutRect(PREFIX + "Disc", t1, mid, t2, lo, InpDiscountColor);
   if(InpShowEquilibrium)
      PutLine(PREFIX + "Eq", t1, t2, mid);

   if(InpShowLabels)
     {
      if(InpShowPremium)
         PutText(PREFIX + "TPrem", t1, hi, "Premium", InpPremiumColor, ANCHOR_LEFT_UPPER);
      if(InpShowDiscount)
         PutText(PREFIX + "TDisc", t1, lo, "Discount", InpDiscountColor, ANCHOR_LEFT_LOWER);
      if(InpShowEquilibrium)
         PutText(PREFIX + "TEq", t1, mid, "EQ " + DoubleToString(mid, _Digits),
                 InpEqColor, ANCHOR_LEFT_LOWER);
     }
   g_dirty = true;
  }

//+------------------------------------------------------------------+
//| Creates/updates the info label: position of the price in range   |
//+------------------------------------------------------------------+
void UpdateInfo(const double hi, const double lo, const double lastClose)
  {
   string name = PREFIX + "Info";
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_XDISTANCE, 10);
      ObjectSetInteger(0, name, OBJPROP_YDISTANCE, 20);
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 9);
      ObjectSetInteger(0, name, OBJPROP_COLOR, InpInfoColor);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }

   double price = SymbolInfoDouble(_Symbol, SYMBOL_BID);    // current price
   if(price <= 0.0)
      price = lastClose;
   double pct = (price - lo) / (hi - lo) * 100.0;           // 0% = range Low, 100% = range High
   pct = MathMax(0.0, MathMin(100.0, pct));

   string zone = (pct > 50.0) ? "Premium" : ((pct < 50.0) ? "Discount" : "Equilibrium");
   string text = StringFormat("Price in %s: %.0f%% of range", zone, pct);
   if(text != g_cacheInfo)                                  // write only when changed
     {
      ObjectSetString(0, name, OBJPROP_TEXT, text);
      g_cacheInfo = text;
      g_dirty = true;
     }
  }

//+------------------------------------------------------------------+
//| Processes the closed bar j: confirms swings, maintains the range |
//+------------------------------------------------------------------+
void ProcessBar(const int j, const double &high[], const double &low[])
  {
   bool swingChanged = false;

//--- swing candidate s = j - N is confirmed now that N bars followed it
   int s = j - InpSwingBars;
   if(s >= InpSwingBars)
     {
      bool isHigh = true, isLow = true;
      for(int t = s - InpSwingBars; t <= s + InpSwingBars; t++)
        {
         if(t == s)
            continue;
         if(high[t] >= high[s])
            isHigh = false;                                 // not a strict maximum
         if(low[t] <= low[s])
            isLow = false;                                  // not a strict minimum
        }
      if(isHigh)
        {
         g_hPrice = high[s];
         g_hBar   = s;
         g_hValid = true;
         swingChanged = true;
        }
      if(isLow)
        {
         g_lPrice = low[s];
         g_lBar   = s;
         g_lValid = true;
         swingChanged = true;
        }
     }

   if(swingChanged && g_hValid && g_lValid)
     {
      //--- a new swing changes the range: it starts at the older of the two swings;
      //--- its extremes are re-measured once (only when a swing is confirmed)
      g_anchor = MathMin(g_hBar, g_lBar);
      g_rHigh  = high[g_anchor];
      g_rLow   = low[g_anchor];
      for(int t = g_anchor + 1; t <= j; t++)
        {
         g_rHigh = MathMax(g_rHigh, high[t]);
         g_rLow  = MathMin(g_rLow, low[t]);
        }
      g_active = true;
     }
   else
      if(g_active)
        {
         //--- no new swing: just extend the extremes with this bar
         g_rHigh = MathMax(g_rHigh, high[j]);
         g_rLow  = MathMin(g_rLow, low[j]);
        }
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpSwingBars < 1 || InpSwingBars > 30 || InpLookbackBars < 30 || InpLookbackBars > 5000 ||
      InpExtendBars < 0 || InpExtendBars > 200 || InpLineWidth < 1 || InpLineWidth > 5 ||
      InpLabelSize < 6 || InpLabelSize > 20)
     {
      Print("PremiumDiscountZones: please check the input ranges shown in the input comments");
      return INIT_PARAMETERS_INCORRECT;
     }
   g_nextBar = 0;
   IndicatorSetString(INDICATOR_SHORTNAME, "PremiumDiscountZones");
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
   if(rates_total < 4 * InpSwingBars + 2)
      return 0;

   int last = rates_total - 1;                              // index of the forming bar

//--- first call (or history reload): start from scratch, scan a limited history
   bool full = (prev_calculated == 0 || last < g_nextBar);
   if(full)
     {
      ResetState();
      g_nextBar = MathMax(0, last - InpLookbackBars);
     }

//--- swings and range extremes are updated on closed bars only
   for(int j = g_nextBar; j <= last - 1; j++)
      ProcessBar(j, high, low);
   g_nextBar = MathMax(g_nextBar, last);

//--- the forming bar can only widen the range, so use it for drawing only
   if(g_active)
     {
      double   hi  = MathMax(g_rHigh, high[last]);
      double   lo  = MathMin(g_rLow, low[last]);
      datetime end = time[last] + (datetime)(InpExtendBars * PeriodSeconds());

      if(hi > lo)
        {
         //--- redraw only when the range or the right edge changed
         if(g_anchor != g_dAnchor || hi != g_dHigh || lo != g_dLow || end != g_dEnd)
           {
            DrawRange(time[g_anchor], end, hi, lo);
            g_dAnchor = g_anchor;
            g_dHigh   = hi;
            g_dLow    = lo;
            g_dEnd    = end;
           }
         if(InpShowInfo)
            UpdateInfo(hi, lo, close[last]);
        }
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
   ObjectsDeleteAll(0, PREFIX);         // remove all zones, lines and labels
   ChartRedraw();
  }
//+------------------------------------------------------------------+

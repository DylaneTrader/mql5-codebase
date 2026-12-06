//+------------------------------------------------------------------+
//|                                     Extreme Price Filter v2.mq5  |
//|   Donchian extreme channel with an ATR-scaled inward shift and   |
//|   filled RECTANGLE markers on the bars that breach a shift line.  |
//|   A breach is ignored while its own line is still advancing      |
//|   (upper line rising, or lower line falling). Successive breach  |
//|   zones are kept at least InpMinBars bars apart.                 |
//|                                                                  |
//|   v2: markers are OBJ_RECTANGLE instead of OBJ_ELLIPSE, using the |
//|   same object property set that renders reliably on a live chart. |
//|                                                                  |
//|   Markers are collected per pass and reconciled against the chart |
//|   instead of being wiped and recreated on every recalculation.    |
//+------------------------------------------------------------------+
#property indicator_chart_window
#property indicator_buffers 3
#property indicator_plots   2

#property indicator_label1  "Upper"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrNONE

#property indicator_label2  "Lower"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrNONE


//--- breach evaluation mode ----------------------------------------
enum ENUM_BREACH_MODE
  {
   BREACH_LIVE   = 0,  // Live bar
   BREACH_CLOSED = 1   // Closed bar only
  };


//--- inputs --------------------------------------------------------
input int    DonchianPeriod  = 20;    // Extreme channel period
input int    AtrPeriod       = 14;    // ATR period
input double AtrMultiplier   = 0.5;   // ATR multiplier (inward band offset)
input int    InpMinBars      = 3;     // Minimum bars between breach zones
input ENUM_BREACH_MODE InpBreachMode = BREACH_CLOSED; // Breach evaluation mode

input bool   DrawObjects     = true;  // Draw rectangle markers on breaching bars
input int    MaxCircleBars   = 200;   // Max recent breaches to mark
input double CircleAtrFactor = 1.0;   // Marker height = ATR x factor
input double CircleWidthBars = 2.0;   // Marker width in bars
input color  CircleColorUp   = clrDodgerBlue; // Lower breach colour
input color  CircleColorDown = clrCrimson;    // upper breach colour


//--- buffers -------------------------------------------------------
double upper_band[];
double lower_band[];

double signal_buffer[];

//--- ATR handle ----------------------------------------------------
int atr_handle = INVALID_HANDLE;

//--- chart objects owned by this indicator -------------------------
#define BOX_PREFIX "EPF_box_"

//--- markers wanted for the current pass (synced to the chart after
//--- the bar loop, so nothing is deleted up front)
struct SMarker
  {
   datetime t;
   double   centre;
   double   span;
   int      side;
  };

SMarker g_mark[];
int     g_mark_count       = 0;
bool    g_mark_dirty       = true;  // list changed since the last chart sync
int     g_last_breach_index = -1;   // absolute index of the last confirmed breach


//+------------------------------------------------------------------+
//| Minimum bar spacing between successive breach zones              |
//+------------------------------------------------------------------+
bool BreachSpaced(const int i)
{
   //--- the last breach bar itself is never suppressed: it is re-evaluated on
   //--- every tick while it is still the forming bar, so it must stay allowed
   return(g_last_breach_index < 0 || i <= g_last_breach_index ||
          (i - g_last_breach_index) >= InpMinBars);
}


//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
   SetIndexBuffer(0, upper_band, INDICATOR_DATA);
   SetIndexBuffer(1, lower_band, INDICATOR_DATA);
   SetIndexBuffer(2, signal_buffer, INDICATOR_CALCULATIONS);

   atr_handle = iATR(_Symbol, PERIOD_CURRENT, AtrPeriod);
   if(atr_handle == INVALID_HANDLE)
     {
      Print("Extreme Price Filter v2: failed to create ATR handle");
      return(INIT_FAILED);
     }

   g_mark_count = 0;
   g_mark_dirty = true;
   ArrayResize(g_mark, 0);

   return(INIT_SUCCEEDED);
}


//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   if(atr_handle != INVALID_HANDLE)
     {
      IndicatorRelease(atr_handle);
      atr_handle = INVALID_HANDLE;
     }

   //--- remove only this indicator's own chart objects
   ObjectsDeleteAll(0, BOX_PREFIX);
   g_mark_count = 0;
   g_mark_dirty = true;
   ArrayResize(g_mark, 0);
}


//+------------------------------------------------------------------+
//| Create or update one filled rectangle around a breaching bar     |
//| OBJ_RECTANGLE is anchored by two (time, price) corners, so it    |
//| scales with the chart automatically and needs no pixel math.     |
//+------------------------------------------------------------------+
bool CreateBox(const string name, const datetime t, const double centre, const double span, const int side)
{
   double   ps      = (double)PeriodSeconds(PERIOD_CURRENT);
   datetime tcentre = t + (datetime)(ps * 0.5);
   int      half    = (int)(ps * CircleWidthBars * 0.5);

   datetime tleft  = tcentre - half;
   datetime tright = tcentre + half;
   if(tright <= tleft)
      tright = tleft + 1;

   double top    = centre + span * 0.5;
   double bottom = centre - span * 0.5;

   if(ObjectFind(0, name) < 0)
     {
      if(!ObjectCreate(0, name, OBJ_RECTANGLE, 0, tleft, top, tright, bottom))
        {
         Print("Extreme Price Filter v2: failed to create ", name, ". Error ", GetLastError());
         return(false);
        }
     }
   else
     {
      ObjectSetInteger(0, name, OBJPROP_TIME,  0, tleft);
      ObjectSetDouble (0, name, OBJPROP_PRICE, 0, top);
      ObjectSetInteger(0, name, OBJPROP_TIME,  1, tright);
      ObjectSetDouble (0, name, OBJPROP_PRICE, 1, bottom);
     }

   ObjectSetInteger(0, name, OBJPROP_COLOR,      (side > 0) ? CircleColorUp : CircleColorDown);
   ObjectSetInteger(0, name, OBJPROP_FILL,       true);
   ObjectSetInteger(0, name, OBJPROP_BACK,       true);
   ObjectSetInteger(0, name, OBJPROP_WIDTH,      1);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_SELECTED,   false);

   return(true);
}


//+------------------------------------------------------------------+
//| Register a marker for a breaching bar                            |
//| A bar is stored only once: the last bar is re-evaluated on every |
//| tick, so appending blindly would fill the list with duplicates   |
//| of one marker and push real ones past MaxCircleBars.             |
//+------------------------------------------------------------------+
void AddMarker(const datetime t, const double centre, const double span, const int side)
{
   //--- known bar re-evaluated: refresh the geometry in place
   for(int k = 0; k < g_mark_count; k++)
     {
      if(g_mark[k].t == t)
        {
         g_mark[k].centre = centre;
         g_mark[k].span   = span;
         g_mark[k].side   = side;
         g_mark_dirty     = true;
         return;
        }
     }

   int n = g_mark_count;
   if(ArrayResize(g_mark, n + 1) != n + 1)
      return;

   g_mark[n].t      = t;
   g_mark[n].centre = centre;
   g_mark[n].span   = span;
   g_mark[n].side   = side;
   g_mark_count     = n + 1;
   g_mark_dirty     = true;

   //--- keep only the newest markers, the oldest ones fall off the front
   int limit = (MaxCircleBars > 0) ? MaxCircleBars : 1;
   if(g_mark_count > limit)
     {
      int drop = g_mark_count - limit;
      for(int k = drop; k < g_mark_count; k++)
         g_mark[k - drop] = g_mark[k];
      g_mark_count -= drop;
      ArrayResize(g_mark, g_mark_count);
     }
}


//+------------------------------------------------------------------+
//| Sync the chart objects with the marker list                      |
//| - creates missing markers, moves/refreshes existing ones         |
//| - deletes only this indicator's markers that are no longer part  |
//|   of the list (only when the list is known to be complete)       |
//+------------------------------------------------------------------+
void ReconcileMarkers(const bool allow_delete)
{
   string names[];
   ArrayResize(names, g_mark_count);

   for(int i = 0; i < g_mark_count; i++)
     {
      names[i] = BOX_PREFIX + (string)(long)g_mark[i].t;
      CreateBox(names[i], g_mark[i].t, g_mark[i].centre, g_mark[i].span, g_mark[i].side);
     }

   if(!allow_delete)
      return;

   //--- delete only our own rectangles that are not wanted any more
   int total = ObjectsTotal(0, -1);
   for(int i = total - 1; i >= 0; i--)
     {
      string name = ObjectName(0, i, -1);
      if(StringFind(name, BOX_PREFIX) != 0)
         continue;
      if((ENUM_OBJECT)ObjectGetInteger(0, name, OBJPROP_TYPE) != OBJ_RECTANGLE)
         continue;

      bool keep = false;
      for(int k = 0; k < g_mark_count && !keep; k++)
         if(names[k] == name)
            keep = true;

      if(!keep)
         ObjectDelete(0, name);
     }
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
   if(rates_total < DonchianPeriod)
      return(rates_total);

   int to_copy = (prev_calculated < 0 || prev_calculated > rates_total) ? rates_total : rates_total - prev_calculated + 1;

   //--- never ask for more bars than the chart has
   if(to_copy > rates_total)
      to_copy = rates_total;
   if(to_copy < 1)
      to_copy = 1;

   double atr[];
   int copied = CopyBuffer(atr_handle, 0, 0, to_copy, atr);
   if(copied <= 0)
     {
      Print("Error: Failed to copy ATR data, error code: ", GetLastError());
      return(0);
     }

   //--- a full pass needs the ATR for every bar, otherwise the rebuilt marker
   //--- list would be incomplete and the reconcile would drop valid markers
   bool full_pass = (prev_calculated <= 0 || prev_calculated > rates_total);
   bool complete  = (copied >= rates_total);

   int start = (prev_calculated == 0) ? DonchianPeriod - 1 : prev_calculated - 1;

   //--- full recalculation when the history was reset, or when prev_calculated
   //--- is invalid (history reload, symbol or timeframe change)
   if(full_pass)
     {
      ArrayInitialize(signal_buffer, 0.0);

      //--- the marker list is rebuilt from history. The chart objects are
      //--- reconciled afterwards, so nothing is deleted up front and a
      //--- partial pass can never leave the chart empty.
      g_last_breach_index = -1;

      if(complete)
        {
         if(g_mark_count != 0)
            g_mark_dirty = true;
         g_mark_count = 0;
         ArrayResize(g_mark, 0);
        }
     }

   //--- ATR is series ordered: shift 0 is the newest bar
   int atr_shift = rates_total - copied;

   for(int i = start; i < rates_total; i++)
     {
      int max_idx = ArrayMaximum(high, i - DonchianPeriod + 1, DonchianPeriod);
      int min_idx = ArrayMinimum(low,  i - DonchianPeriod + 1, DonchianPeriod);

      if(max_idx < 0 || min_idx < 0)
         continue;

      int atr_idx = i - atr_shift;
      if(atr_idx < 0 || atr_idx >= copied)
         continue;

      double off = atr[atr_idx] * AtrMultiplier;

      upper_band[i] = high[max_idx] - off;
      lower_band[i] = low[min_idx]  + off;

      //--- a breach is ignored while its own line is still advancing:
      //--- upper line rising upwards, or lower line falling downwards.
      //--- The previous band is only meaningful from the second bar on.
      bool upper_rising  = false;
      bool lower_falling = false;

      if(i > 2)
        {
         upper_rising  = (upper_band[i] > upper_band[i-2]);
         lower_falling = (lower_band[i] < lower_band[i-2]);
        }

      //--- a wick is enough to breach: high through the upper line,
      //--- or low through the lower line
      //--- closed-only mode ignores the forming bar entirely, so its signal
      //--- and marker appear only once the bar has closed (no repaint)
      bool eval_bar = (InpBreachMode == BREACH_LIVE) || (i < rates_total - 1);

      int    side   = 0;
      double breach = 0.0;

      if(eval_bar && high[i] > upper_band[i] && !upper_rising && BreachSpaced(i))
        {
         side   = -1;
         breach = high[i];
        }
      else if(eval_bar && low[i] < lower_band[i] && !lower_falling && BreachSpaced(i))
        {
         side   = 1;
         breach = low[i];
        }
        
      signal_buffer[i] = (double)side;
   
      //--- remember the bar so the next breach zone keeps at least InpMinBars spacing
      if(side != 0)
         g_last_breach_index = i;

      if(side != 0 && DrawObjects && MaxCircleBars > 0)
         AddMarker(time[i], breach, atr[atr_idx] * CircleAtrFactor, side);
        
     //   if(signal_buffer[i] != 0)
        // Print("Current state: ", signal_buffer[i]);
     }

   //--- one cheap sync per change, never inside the bar loop.
   //--- Deleting is only allowed when the list is trustworthy: on a partial
   //--- full pass it would remove markers the loop never got to rebuild.
   if(DrawObjects && g_mark_dirty)
     {
      ReconcileMarkers(complete || !full_pass);
      g_mark_dirty = false;
     }

   return(rates_total);
}

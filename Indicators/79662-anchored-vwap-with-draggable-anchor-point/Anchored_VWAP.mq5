//+------------------------------------------------------------------+
//|                                                Anchored_VWAP.mq5 |
//|                                  Anchored VWAP, draggable anchor |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026"
#property link      "https://www.mql5.com"
#property version   "1.00"
#property description "Anchored Volume Weighted Average Price (AVWAP)."
#property description "Drag the vertical anchor line to any bar: the VWAP and its"
#property description "volume-weighted deviation bands are recalculated from that bar."

#property indicator_chart_window
#property indicator_buffers 8
#property indicator_plots   5

//--- plot 1: anchored VWAP
#property indicator_label1  "AVWAP"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrGold
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2
//--- plot 2: upper band 1
#property indicator_label2  "AVWAP Upper 1"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrSilver
#property indicator_style2  STYLE_DASH
#property indicator_width2  1
//--- plot 3: lower band 1
#property indicator_label3  "AVWAP Lower 1"
#property indicator_type3   DRAW_LINE
#property indicator_color3  clrSilver
#property indicator_style3  STYLE_DASH
#property indicator_width3  1
//--- plot 4: upper band 2
#property indicator_label4  "AVWAP Upper 2"
#property indicator_type4   DRAW_LINE
#property indicator_color4  clrDimGray
#property indicator_style4  STYLE_DOT
#property indicator_width4  1
//--- plot 5: lower band 2
#property indicator_label5  "AVWAP Lower 2"
#property indicator_type5   DRAW_LINE
#property indicator_color5  clrDimGray
#property indicator_style5  STYLE_DOT
#property indicator_width5  1

//+------------------------------------------------------------------+
//| Enumerations                                                     |
//+------------------------------------------------------------------+
//--- price used to weight each bar
enum ENUM_AVWAP_PRICE
  {
   AVWAP_PRICE_TYPICAL,    // Typical (H+L+C)/3
   AVWAP_PRICE_CLOSE,      // Close
   AVWAP_PRICE_OPEN,       // Open
   AVWAP_PRICE_HIGH,       // High
   AVWAP_PRICE_LOW,        // Low
   AVWAP_PRICE_MEDIAN,     // Median (H+L)/2
   AVWAP_PRICE_WEIGHTED    // Weighted (H+L+2C)/4
  };

//--- volume used as the weight
enum ENUM_AVWAP_VOLUME
  {
   AVWAP_VOL_TICK,         // Tick volume
   AVWAP_VOL_REAL          // Real volume (falls back to tick volume if 0)
  };

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Anchor"
input string          InpAnchorName     = "AVWAP_Anchor";      // Anchor line object name (unique per instance)
input int             InpInitialBarsBack = 100;                // Initial anchor position, bars back from the last bar
input bool            InpSnapToBar      = true;                // Snap the anchor to the open time of the nearest bar
input color           InpAnchorColor    = clrOrange;           // Anchor line color
input ENUM_LINE_STYLE InpAnchorStyle    = STYLE_DASH;          // Anchor line style
input int             InpAnchorWidth    = 1;                   // Anchor line width

input group "Calculation"
input ENUM_AVWAP_PRICE  InpPriceType    = AVWAP_PRICE_TYPICAL; // Price used for the average
input ENUM_AVWAP_VOLUME InpVolumeType   = AVWAP_VOL_TICK;      // Volume used as the weight

input group "Bands"
input bool            InpShowBands      = true;                // Show volume-weighted deviation bands
input double          InpBandMult1      = 1.0;                 // Band 1 multiplier (x weighted std. deviation)
input double          InpBandMult2      = 2.0;                 // Band 2 multiplier (x weighted std. deviation)

//+------------------------------------------------------------------+
//| Indicator buffers                                                |
//+------------------------------------------------------------------+
double BufVwap[];          // 0: anchored VWAP
double BufUpper1[];        // 1: VWAP + Mult1 * sigma
double BufLower1[];        // 2: VWAP - Mult1 * sigma
double BufUpper2[];        // 3: VWAP + Mult2 * sigma
double BufLower2[];        // 4: VWAP - Mult2 * sigma
double BufCumV[];          // 5: running sum of volume          (calculation buffer)
double BufCumPV[];         // 6: running sum of price*volume    (calculation buffer)
double BufCumPV2[];        // 7: running sum of price^2*volume  (calculation buffer)

//+------------------------------------------------------------------+
//| Global state                                                     |
//+------------------------------------------------------------------+
string   g_anchorName;     // anchor object name actually in use
datetime g_lastAnchorTime; // last known anchor time (used to restore a deleted line)
int      g_anchorBar;      // index of the anchor bar (chronological, 0 = oldest)
int      g_ratesTotal;     // bars count seen by the last OnCalculate() call

//+------------------------------------------------------------------+
//| Create the draggable anchor line                                 |
//+------------------------------------------------------------------+
void CreateAnchor(const datetime anchor_time)
  {
   if(ObjectFind(0, g_anchorName) < 0)
      ObjectCreate(0, g_anchorName, OBJ_VLINE, 0, anchor_time, 0);
   ObjectSetInteger(0, g_anchorName, OBJPROP_TIME, anchor_time);
   ApplyAnchorStyle();
  }

//+------------------------------------------------------------------+
//| Apply visual and behavior properties to the anchor line          |
//+------------------------------------------------------------------+
void ApplyAnchorStyle()
  {
   if(ObjectFind(0, g_anchorName) < 0)
      return;
   ObjectSetInteger(0, g_anchorName, OBJPROP_COLOR, InpAnchorColor);
   ObjectSetInteger(0, g_anchorName, OBJPROP_STYLE, InpAnchorStyle);
   ObjectSetInteger(0, g_anchorName, OBJPROP_WIDTH, InpAnchorWidth);
   ObjectSetInteger(0, g_anchorName, OBJPROP_BACK, false);
   ObjectSetInteger(0, g_anchorName, OBJPROP_SELECTABLE, true);   // required for dragging
   ObjectSetInteger(0, g_anchorName, OBJPROP_SELECTED, true);     // ready to drag right away
   ObjectSetInteger(0, g_anchorName, OBJPROP_HIDDEN, false);
   ObjectSetString(0, g_anchorName, OBJPROP_TEXT, "Anchored VWAP");
   ObjectSetString(0, g_anchorName, OBJPROP_TOOLTIP, "Drag to move the VWAP anchor");
  }

//+------------------------------------------------------------------+
//| Find the anchor bar index.                                       |
//| Returns the last bar whose open time <= anchor time, 0 if the    |
//| anchor is before the history, or total if it lies in the future. |
//+------------------------------------------------------------------+
int FindAnchorBar(const datetime &time[], const int total, const datetime anchor)
  {
   if(total <= 0)
      return(0);
   if(anchor >= time[total - 1] + PeriodSeconds())
      return(total);                       // anchor is beyond the current bar: nothing to draw yet
   if(anchor <= time[0])
      return(0);

//--- binary search, invariant: time[lo] <= anchor
   int lo = 0;
   int hi = total - 1;
   while(lo < hi)
     {
      int mid = (lo + hi + 1) >> 1;
      if(time[mid] <= anchor)
         lo = mid;
      else
         hi = mid - 1;
     }
   return(lo);
  }

//+------------------------------------------------------------------+
//| Price of bar i according to the selected price type              |
//+------------------------------------------------------------------+
double BarPrice(const int i, const double &open[], const double &high[],
                const double &low[], const double &close[])
  {
   switch(InpPriceType)
     {
      case AVWAP_PRICE_CLOSE:
         return(close[i]);
      case AVWAP_PRICE_OPEN:
         return(open[i]);
      case AVWAP_PRICE_HIGH:
         return(high[i]);
      case AVWAP_PRICE_LOW:
         return(low[i]);
      case AVWAP_PRICE_MEDIAN:
         return((high[i] + low[i]) / 2.0);
      case AVWAP_PRICE_WEIGHTED:
         return((high[i] + low[i] + 2.0 * close[i]) / 4.0);
      default:
         return((high[i] + low[i] + close[i]) / 3.0);
     }
  }

//+------------------------------------------------------------------+
//| Core calculation for bars [start, total).                        |
//| Running sums are stored per bar, so a new tick only needs to     |
//| recompute the last bar instead of the whole history.             |
//+------------------------------------------------------------------+
void CalculateBars(const int start, const int total,
                   const double &open[], const double &high[],
                   const double &low[], const double &close[],
                   const long &tick_volume[], const long &volume[])
  {
   double cum_v   = 0.0;
   double cum_pv  = 0.0;
   double cum_pv2 = 0.0;

//--- continue from the running sums of the previous bar if it belongs to the anchored range
   if(start > g_anchorBar && start > 0)
     {
      cum_v   = BufCumV[start - 1];
      cum_pv  = BufCumPV[start - 1];
      cum_pv2 = BufCumPV2[start - 1];
     }

   for(int i = start; i < total; i++)
     {
      //--- bars before the anchor: nothing is drawn
      if(i < g_anchorBar)
        {
         BufVwap[i]   = EMPTY_VALUE;
         BufUpper1[i] = EMPTY_VALUE;
         BufLower1[i] = EMPTY_VALUE;
         BufUpper2[i] = EMPTY_VALUE;
         BufLower2[i] = EMPTY_VALUE;
         BufCumV[i]   = 0.0;
         BufCumPV[i]  = 0.0;
         BufCumPV2[i] = 0.0;
         continue;
        }

      //--- weight of the bar
      double price = BarPrice(i, open, high, low, close);
      double vol   = (double)tick_volume[i];
      if(InpVolumeType == AVWAP_VOL_REAL && volume[i] > 0)
         vol = (double)volume[i];

      //--- update the running sums
      cum_v   += vol;
      cum_pv  += price * vol;
      cum_pv2 += price * price * vol;
      BufCumV[i]   = cum_v;
      BufCumPV[i]  = cum_pv;
      BufCumPV2[i] = cum_pv2;

      //--- no volume accumulated yet: nothing to plot
      if(cum_v <= 0.0)
        {
         BufVwap[i]   = EMPTY_VALUE;
         BufUpper1[i] = EMPTY_VALUE;
         BufLower1[i] = EMPTY_VALUE;
         BufUpper2[i] = EMPTY_VALUE;
         BufLower2[i] = EMPTY_VALUE;
         continue;
        }

      //--- VWAP and volume-weighted standard deviation
      double vwap = cum_pv / cum_v;
      BufVwap[i] = vwap;

      if(InpShowBands)
        {
         double variance = cum_pv2 / cum_v - vwap * vwap;
         if(variance < 0.0)
            variance = 0.0;                // protect against rounding errors
         double sigma = MathSqrt(variance);
         BufUpper1[i] = vwap + InpBandMult1 * sigma;
         BufLower1[i] = vwap - InpBandMult1 * sigma;
         BufUpper2[i] = vwap + InpBandMult2 * sigma;
         BufLower2[i] = vwap - InpBandMult2 * sigma;
        }
      else
        {
         BufUpper1[i] = EMPTY_VALUE;
         BufLower1[i] = EMPTY_VALUE;
         BufUpper2[i] = EMPTY_VALUE;
         BufLower2[i] = EMPTY_VALUE;
        }
     }
  }

//+------------------------------------------------------------------+
//| Immediate full recalculation (used right after the anchor is     |
//| dragged, so the user does not have to wait for the next tick)    |
//+------------------------------------------------------------------+
void RecalculateNow()
  {
   if(g_ratesTotal <= 0)
      return;
   int total = Bars(_Symbol, _Period);
   if(total != g_ratesTotal)
      return;                              // a new bar appeared: the next OnCalculate() will resync

   datetime time[];
   double   open[], high[], low[], close[];
   long     tick_vol[], real_vol[];

   if(CopyTime(_Symbol, _Period, 0, total, time) != total ||
      CopyOpen(_Symbol, _Period, 0, total, open) != total ||
      CopyHigh(_Symbol, _Period, 0, total, high) != total ||
      CopyLow(_Symbol, _Period, 0, total, low) != total ||
      CopyClose(_Symbol, _Period, 0, total, close) != total ||
      CopyTickVolume(_Symbol, _Period, 0, total, tick_vol) != total)
      return;

   if(CopyRealVolume(_Symbol, _Period, 0, total, real_vol) != total)
     {
      ArrayResize(real_vol, total);
      ArrayInitialize(real_vol, 0);
     }

   g_lastAnchorTime = (datetime)ObjectGetInteger(0, g_anchorName, OBJPROP_TIME);
   g_anchorBar      = FindAnchorBar(time, total, g_lastAnchorTime);
   CalculateBars(0, total, open, high, low, close, tick_vol, real_vol);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- validate inputs
   if(StringLen(InpAnchorName) == 0)
     {
      Print("Anchored VWAP: the anchor object name must not be empty.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpInitialBarsBack < 0 || InpAnchorWidth < 1 || InpAnchorWidth > 5)
     {
      Print("Anchored VWAP: invalid anchor distance or line width.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpBandMult1 <= 0.0 || InpBandMult2 <= 0.0)
     {
      Print("Anchored VWAP: band multipliers must be greater than zero.");
      return(INIT_PARAMETERS_INCORRECT);
     }

   g_anchorName     = InpAnchorName;
   g_lastAnchorTime = 0;
   g_anchorBar      = -1;
   g_ratesTotal     = 0;

//--- bind buffers
   SetIndexBuffer(0, BufVwap, INDICATOR_DATA);
   SetIndexBuffer(1, BufUpper1, INDICATOR_DATA);
   SetIndexBuffer(2, BufLower1, INDICATOR_DATA);
   SetIndexBuffer(3, BufUpper2, INDICATOR_DATA);
   SetIndexBuffer(4, BufLower2, INDICATOR_DATA);
   SetIndexBuffer(5, BufCumV, INDICATOR_CALCULATIONS);
   SetIndexBuffer(6, BufCumPV, INDICATOR_CALCULATIONS);
   SetIndexBuffer(7, BufCumPV2, INDICATOR_CALCULATIONS);

//--- chronological indexing (0 = oldest bar), same as the OnCalculate() arrays
   ArraySetAsSeries(BufVwap, false);
   ArraySetAsSeries(BufUpper1, false);
   ArraySetAsSeries(BufLower1, false);
   ArraySetAsSeries(BufUpper2, false);
   ArraySetAsSeries(BufLower2, false);
   ArraySetAsSeries(BufCumV, false);
   ArraySetAsSeries(BufCumPV, false);
   ArraySetAsSeries(BufCumPV2, false);

//--- empty values for the plots
   for(int p = 0; p < 5; p++)
      PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);

//--- hide the bands if they are switched off
   if(!InpShowBands)
      for(int p = 1; p < 5; p++)
         PlotIndexSetInteger(p, PLOT_DRAW_TYPE, DRAW_NONE);

   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);
   IndicatorSetString(INDICATOR_SHORTNAME, "AVWAP(" + g_anchorName + ")");

//--- an anchor line left by a previous run (e.g. after a timeframe change) is reused
   ApplyAnchorStyle();

   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//--- keep the anchor line when the indicator is only reloaded (timeframe/symbol change,
//--- new inputs, recompilation, template load, terminal shutdown), so the anchor position
//--- survives; remove it when the indicator is really taken off the chart
   if(reason == REASON_REMOVE || reason == REASON_INITFAILED || reason == REASON_PROGRAM)
     {
      ObjectDelete(0, g_anchorName);
      ChartRedraw();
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
   if(rates_total < 1)
      return(0);
   g_ratesTotal = rates_total;

//--- (re)create the anchor line if it does not exist yet or was deleted by the user
   if(ObjectFind(0, g_anchorName) < 0)
     {
      datetime t = g_lastAnchorTime;
      if(t <= 0)
        {
         int idx = MathMax(0, rates_total - 1 - InpInitialBarsBack);
         t = time[idx];
        }
      CreateAnchor(t);
     }

//--- read the current anchor position and convert it to a bar index
   g_lastAnchorTime = (datetime)ObjectGetInteger(0, g_anchorName, OBJPROP_TIME);
   int anchor_bar = FindAnchorBar(time, rates_total, g_lastAnchorTime);

//--- full pass only on the first call or when the anchor moved; otherwise just the last bar(s)
   int start;
   if(prev_calculated <= 0 || anchor_bar != g_anchorBar)
      start = 0;
   else
      start = prev_calculated - 1;
   g_anchorBar = anchor_bar;

   CalculateBars(start, rates_total, open, high, low, close, tick_volume, volume);

   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Chart event handler: reacts to dragging the anchor line          |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
  {
   if((id != CHARTEVENT_OBJECT_DRAG && id != CHARTEVENT_OBJECT_CHANGE) || sparam != g_anchorName)
      return;

//--- optionally snap the line to the open time of the nearest bar
   if(InpSnapToBar)
     {
      datetime t     = (datetime)ObjectGetInteger(0, g_anchorName, OBJPROP_TIME);
      int      shift = iBarShift(_Symbol, _Period, t, false);
      if(shift >= 0)
        {
         datetime bar_time = iTime(_Symbol, _Period, shift);
         if(bar_time > 0 && bar_time != t)
            ObjectSetInteger(0, g_anchorName, OBJPROP_TIME, bar_time);
        }
     }

//--- recalculate immediately
   RecalculateNow();
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//|                                 Scalping Support Resistance.mq5  |
//|  Port of "Scalping Support Resistance Strategy" / "Iron Support  |
//|  Resistance Automat" by HPotter (Pine v5).                        |
//|  Level = lowest(hlc3, LookBack) PointBack bars ago, red when the  |
//|  close is above it, green when below. The strategy is replayed:   |
//|  while flat a stop entry waits at the level (buy stop if close <  |
//|  level, sell stop if close > level) with TP/SL = level x %. Shows |
//|  the fills (arrows), TP/SL lines while in a trade, exits (x) and  |
//|  colours the bars by position (green long, red short, blue flat). |
//+------------------------------------------------------------------+
#property copyright "Original: HPotter (TradingView). MQL5 port."
#property version   "1.00"
#property description "Scalping Support Resistance (HPotter Iron SRA)"
#property indicator_chart_window
#property indicator_buffers 19
#property indicator_plots   7

#property indicator_label1  "Level"
#property indicator_type1   DRAW_COLOR_LINE
#property indicator_color1  clrLime,clrRed
#property indicator_width1  2
#property indicator_label2  "Take profit"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrDodgerBlue
#property indicator_style2  STYLE_DOT
#property indicator_label3  "Stop loss"
#property indicator_type3   DRAW_LINE
#property indicator_color3  clrOrangeRed
#property indicator_style3  STYLE_DOT
#property indicator_label4  "Open;High;Low;Close"
#property indicator_type4   DRAW_COLOR_CANDLES
#property indicator_color4  clrLime,clrRed,clrDodgerBlue
#property indicator_label5  "Long entry"
#property indicator_label6  "Short entry"
#property indicator_label7  "Exit"

#define IND_NAME  "Scalping Support Resistance"
#define IND_SHORT "IronSRA"

input double InpTakePct   = 1.0;   // Take profit % of level
input double InpStopPct   = 1.0;   // Stop loss % of level
input int    InpLookBack  = 10;    // LookBack (lowest hlc3)
input int    InpPointBack = 5;     // PointBack (bars ago)
input bool   InpBarColor  = true;  // Colour bars by position

//--- shared helpers (inlined)
//+------------------------------------------------------------------+
//|                                               TVIndCommon.mqh    |
//|  Shared helpers for the TradingView scalping indicators          |
//|  (PullBack, Support Resistance, WPR MACD SMA, Ultimate Scalping, |
//|  DiGet, Ichimoku, Alligator). Each indicator defines IND_NAME     |
//|  and IND_SHORT before including this file.                        |
//|  All arrays are used chronologically: index 0 = oldest bar,       |
//|  rates_total-1 = the bar still forming. Signals are only marked  |
//|  on CLOSED bars, and alerts fire once when a bar closes.          |
//+------------------------------------------------------------------+

input group "Alerts"
input bool InpAlerts     = true;    // Popup alert on new signals (bar close)
input bool InpPushNotify = false;   // Push notification on new signals

datetime gAlertBar = 0;

void TVNotify(string msg)
  {
   string full = IND_NAME + " [" + _Symbol + " " + StringSubstr(EnumToString(_Period), 7) + "]: " + msg;
   if(InpAlerts) Alert(full);
   if(InpPushNotify) SendNotification(full);
  }
//--- call every OnCalculate; fires msgs for the bar that just closed (rates_total-2), once.
//    The first call only arms the clock so loading the chart does not alert on old bars.
bool TVClosedBarIsNew(const datetime &time[], int rates_total)
  {
   if(rates_total < 2) return false;
   datetime t = time[rates_total - 2];
   if(t == gAlertBar) return false;
   bool first = gAlertBar == 0;
   gAlertBar = t;
   return !first;
  }
void TVSetArrow(int plot, int code, color clr, int width = 2, int shiftPx = 0)
  {
   PlotIndexSetInteger(plot, PLOT_DRAW_TYPE, DRAW_ARROW);
   PlotIndexSetInteger(plot, PLOT_ARROW, code);
   PlotIndexSetInteger(plot, PLOT_LINE_COLOR, clr);
   PlotIndexSetInteger(plot, PLOT_LINE_WIDTH, width);
   PlotIndexSetInteger(plot, PLOT_ARROW_SHIFT, shiftPx);
   PlotIndexSetDouble(plot, PLOT_EMPTY_VALUE, EMPTY_VALUE);
  }
//--- first bar to (re)calculate
int TVStart(int prev_calculated, int rates_total, int first)
  {
   if(prev_calculated <= 0) return first;
   return MathMax(first, prev_calculated - 1);
  }
//--- recursive averages, one step (Pine ema / rma; seeded with the first value)
double EmaStep(double src, double prev, int len, bool seed) { return seed || prev == EMPTY_VALUE ? src : prev + 2.0 / (len + 1) * (src - prev); }
double RmaStep(double src, double prev, int len, bool seed) { return seed || prev == EMPTY_VALUE ? src : prev + (src - prev) / len; }
//--- window statistics on a chronological array ending at index e
double WinMax(const double &a[], int e, int len) { double v = -DBL_MAX; for(int k = MathMax(0, e - len + 1); k <= e; k++) v = MathMax(v, a[k]); return v; }
double WinMin(const double &a[], int e, int len) { double v = DBL_MAX;  for(int k = MathMax(0, e - len + 1); k <= e; k++) v = MathMin(v, a[k]); return v; }
double WinAvg(const double &a[], int e, int len) { double s = 0; int m = 0; for(int k = MathMax(0, e - len + 1); k <= e; k++) { s += a[k]; m++; } return m > 0 ? s / m : 0; }
double WinStd(const double &a[], int e, int len)
  {
   double mean = WinAvg(a, e, len), v = 0; int m = 0;
   for(int k = MathMax(0, e - len + 1); k <= e; k++) { v += (a[k] - mean) * (a[k] - mean); m++; }
   return m > 0 ? MathSqrt(v / m) : 0;
  }
double TrueRangeAt(const double &high[], const double &low[], const double &close[], int i)
  {
   if(i == 0) return high[i] - low[i];
   return MathMax(high[i], close[i - 1]) - MathMin(low[i], close[i - 1]);
  }
//--- Heikin Ashi for bar i into the four buffers
void HAStep(int i, const double &open[], const double &high[], const double &low[], const double &close[],
            double &o[], double &h[], double &l[], double &c[])
  {
   c[i] = (open[i] + high[i] + low[i] + close[i]) / 4.0;
   o[i] = i == 0 ? (open[i] + close[i]) / 2.0 : (o[i - 1] + c[i - 1]) / 2.0;
   h[i] = MathMax(high[i], MathMax(o[i], c[i]));
   l[i] = MathMin(low[i], MathMin(o[i], c[i]));
  }
void TVDeleteObjects() { ObjectsDeleteAll(0, IND_SHORT + "_"); }
//+------------------------------------------------------------------+


double bLvl[], bLvlClr[], bTP[], bSL[], bCO[], bCH[], bCL[], bCC[], bCClr[], bBuy[], bSell[], bExit[];
double sPos[], sEntry[], sPend[], sPendLvl[], sTP[], sSL[], sHlc3[];

int OnInit()
  {
   SetIndexBuffer(0, bLvl); SetIndexBuffer(1, bLvlClr, INDICATOR_COLOR_INDEX);
   SetIndexBuffer(2, bTP);  SetIndexBuffer(3, bSL);
   SetIndexBuffer(4, bCO);  SetIndexBuffer(5, bCH); SetIndexBuffer(6, bCL); SetIndexBuffer(7, bCC);
   SetIndexBuffer(8, bCClr, INDICATOR_COLOR_INDEX);
   SetIndexBuffer(9, bBuy); SetIndexBuffer(10, bSell); SetIndexBuffer(11, bExit);
   SetIndexBuffer(12, sPos, INDICATOR_CALCULATIONS);  SetIndexBuffer(13, sEntry, INDICATOR_CALCULATIONS);
   SetIndexBuffer(14, sPend, INDICATOR_CALCULATIONS); SetIndexBuffer(15, sPendLvl, INDICATOR_CALCULATIONS);
   SetIndexBuffer(16, sTP, INDICATOR_CALCULATIONS);   SetIndexBuffer(17, sSL, INDICATOR_CALCULATIONS);
   SetIndexBuffer(18, sHlc3, INDICATOR_CALCULATIONS);
   for(int p = 0; p < 4; p++) PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   TVSetArrow(4, 233, clrLime, 3, 15);
   TVSetArrow(5, 234, clrRed, 3, -15);
   TVSetArrow(6, 251, clrYellow, 2, 0);
   if(!InpBarColor) PlotIndexSetInteger(3, PLOT_DRAW_TYPE, DRAW_NONE);
   IndicatorSetString(INDICATOR_SHORTNAME, "Iron SRA");
   return INIT_SUCCEEDED;
  }

int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[],
                const double &open[], const double &high[], const double &low[], const double &close[],
                const long &tick_volume[], const long &volume[], const int &spread[])
  {
   int first = InpLookBack + InpPointBack + 1;
   if(rates_total < first + 2) return 0;
   int start = TVStart(prev_calculated, rates_total, 0);
   for(int i = start; i < rates_total; i++)
     {
      sHlc3[i] = (high[i] + low[i] + close[i]) / 3.0;
      bCO[i] = open[i]; bCH[i] = high[i]; bCL[i] = low[i]; bCC[i] = close[i];
      bBuy[i] = EMPTY_VALUE; bSell[i] = EMPTY_VALUE; bExit[i] = EMPTY_VALUE;
      if(i < first)
        {
         bLvl[i] = EMPTY_VALUE; bLvlClr[i] = 0; bTP[i] = EMPTY_VALUE; bSL[i] = EMPTY_VALUE; bCClr[i] = 2;
         sPos[i] = 0; sEntry[i] = 0; sPend[i] = 0; sPendLvl[i] = 0; sTP[i] = 0; sSL[i] = 0;
         continue;
        }
      double level = WinMin(sHlc3, i - InpPointBack, InpLookBack);
      bLvl[i] = level;
      bLvlClr[i] = close[i] > level ? 1 : 0;

      //--- state carried from the previous bar
      double pos = sPos[i - 1], entry = sEntry[i - 1], tp = sTP[i - 1], sl = sSL[i - 1];
      double pend = sPend[i - 1], plv = sPendLvl[i - 1];
      bool closed = i < rates_total - 1;
      if(closed)
        {
         //--- pending stop fill
         if(pos == 0 && pend != 0)
           {
            double take = plv * InpTakePct / 100.0, stop = plv * InpStopPct / 100.0;
            if(pend > 0 && high[i] >= plv)
              { pos = 1; entry = MathMax(open[i], plv); tp = plv + take; sl = plv - stop; bBuy[i] = low[i]; }
            else if(pend < 0 && low[i] <= plv)
              { pos = -1; entry = MathMin(open[i], plv); tp = plv - take; sl = plv + stop; bSell[i] = high[i]; }
           }
         //--- TP / SL (stop checked first, conservative)
         if(pos > 0)
           {
            if(low[i] <= sl)       { bExit[i] = sl; pos = 0; }
            else if(high[i] >= tp) { bExit[i] = tp; pos = 0; }
           }
         else if(pos < 0)
           {
            if(high[i] >= sl)      { bExit[i] = sl; pos = 0; }
            else if(low[i] <= tp)  { bExit[i] = tp; pos = 0; }
           }
         //--- new pending order at the bar close while flat
         pend = 0; plv = 0;
         if(pos == 0)
           {
            if(close[i] < level)      { pend = 1;  plv = level; }
            else if(close[i] > level) { pend = -1; plv = level; }
           }
        }
      sPos[i] = pos; sEntry[i] = entry; sTP[i] = tp; sSL[i] = sl; sPend[i] = pend; sPendLvl[i] = plv;
      bTP[i] = pos != 0 ? tp : EMPTY_VALUE;
      bSL[i] = pos != 0 ? sl : EMPTY_VALUE;
      bCClr[i] = pos > 0 ? 0 : pos < 0 ? 1 : 2;
     }

   if(TVClosedBarIsNew(time, rates_total))
     {
      int k = rates_total - 2;
      if(bBuy[k] != EMPTY_VALUE)  TVNotify("LONG entry at " + DoubleToString(sEntry[k], _Digits));
      if(bSell[k] != EMPTY_VALUE) TVNotify("SHORT entry at " + DoubleToString(sEntry[k], _Digits));
      if(bExit[k] != EMPTY_VALUE) TVNotify("Exit at " + DoubleToString(bExit[k], _Digits));
     }
   return rates_total;
  }
//+------------------------------------------------------------------+


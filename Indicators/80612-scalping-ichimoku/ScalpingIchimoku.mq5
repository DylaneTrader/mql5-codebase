//+------------------------------------------------------------------+
//|                                          Scalping Ichimoku.mq5   |
//|  Port of "Scalping Ichimoku" by ThiagoSchmitz (Pine v5).         |
//|  Ichimoku built from the Donchian midpoint of CLOSE: conversion, |
//|  base, lagging span and the cloud (shifted displacement-1 bars). |
//|  Long  = close crossed above the cloud top + conversion crossed  |
//|  above base. Short = close crossed below the cloud bottom + the  |
//|  short latch. Long / short alternate like the Pine buy/sell      |
//|  flags. Note: in the Pine the short latch is set by a BULLISH    |
//|  conversion/base cross; kept by default, "Fix short latch" uses  |
//|  a bearish cross instead.                                         |
//+------------------------------------------------------------------+
#property copyright "Original: ThiagoSchmitz (TradingView). MQL5 port."
#property version   "1.00"
#property description "Scalping Ichimoku (ThiagoSchmitz)"
#property indicator_chart_window
#property indicator_buffers 15
#property indicator_plots   6

#property indicator_label1  "Conversion Line"
#property indicator_type1   DRAW_LINE
#property indicator_color1  C'66,165,245'
#property indicator_label2  "Base Line"
#property indicator_type2   DRAW_LINE
#property indicator_color2  C'239,83,80'
#property indicator_label3  "Lagging Span"
#property indicator_type3   DRAW_LINE
#property indicator_color3  C'102,187,106'
#property indicator_label4  "Leading Span A;Leading Span B"
#property indicator_type4   DRAW_FILLING
#property indicator_color4  C'60,90,40',C'95,35,55'
#property indicator_label5  "Long"
#property indicator_label6  "Short"

#define IND_NAME  "Scalping Ichimoku"
#define IND_SHORT "SI"

input int  InpConv     = 9;      // Conversion line length
input int  InpBase     = 26;     // Base line length
input int  InpSpanB    = 52;     // Leading span B length
input int  InpDisp     = 26;     // Displacement
input bool InpShowIchi = true;   // Draw the Ichimoku lines and cloud
input bool InpFixShort = false;  // Fix short latch (conversion BELOW base for shorts)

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


double bConv[], bBase[], bLag[], bA[], bB[], bLong[], bShort[];
double sLO[], sLU[], sSO[], sSU[], sBF[], sSF[], sC1[], sC2[];

int OnInit()
  {
   SetIndexBuffer(0, bConv); SetIndexBuffer(1, bBase); SetIndexBuffer(2, bLag);
   SetIndexBuffer(3, bA); SetIndexBuffer(4, bB); SetIndexBuffer(5, bLong); SetIndexBuffer(6, bShort);
   SetIndexBuffer(7, sLO, INDICATOR_CALCULATIONS);  SetIndexBuffer(8, sLU, INDICATOR_CALCULATIONS);
   SetIndexBuffer(9, sSO, INDICATOR_CALCULATIONS);  SetIndexBuffer(10, sSU, INDICATOR_CALCULATIONS);
   SetIndexBuffer(11, sBF, INDICATOR_CALCULATIONS); SetIndexBuffer(12, sSF, INDICATOR_CALCULATIONS);
   SetIndexBuffer(13, sC1, INDICATOR_CALCULATIONS); SetIndexBuffer(14, sC2, INDICATOR_CALCULATIONS);
   for(int p = 0; p < 4; p++) PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetInteger(2, PLOT_SHIFT, -(InpDisp - 1));
   PlotIndexSetInteger(3, PLOT_SHIFT, InpDisp - 1);
   if(!InpShowIchi) for(int p = 0; p < 4; p++) PlotIndexSetInteger(p, PLOT_DRAW_TYPE, DRAW_NONE);
   TVSetArrow(4, 233, clrLime, 3, 15);
   TVSetArrow(5, 234, clrRed, 3, -15);
   IndicatorSetString(INDICATOR_SHORTNAME, "SI");
   return INIT_SUCCEEDED;
  }

int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[],
                const double &open[], const double &high[], const double &low[], const double &close[],
                const long &tick_volume[], const long &volume[], const int &spread[])
  {
   int sh = InpDisp - 1;
   if(rates_total < InpSpanB + sh + 5) return 0;
   int start = TVStart(prev_calculated, rates_total, 0);
   for(int i = start; i < rates_total; i++)
     {
      bConv[i] = (WinMin(close, i, InpConv) + WinMax(close, i, InpConv)) / 2;
      bBase[i] = (WinMin(close, i, InpBase) + WinMax(close, i, InpBase)) / 2;
      bA[i]    = (bConv[i] + bBase[i]) / 2;
      bB[i]    = (WinMin(close, i, InpSpanB) + WinMax(close, i, InpSpanB)) / 2;
      bLag[i]  = close[i];
      bLong[i] = EMPTY_VALUE; bShort[i] = EMPTY_VALUE;
      if(i == 0) { sLO[i] = 0; sLU[i] = 0; sSO[i] = 0; sSU[i] = 0; sBF[i] = 1; sSF[i] = 1; sC1[i] = 0; sC2[i] = 0; continue; }

      bool lo = sLO[i - 1] != 0, lu = sLU[i - 1] != 0, so = sSO[i - 1] != 0, su = sSU[i - 1] != 0;
      bool bf = sBF[i - 1] != 0, sf = sSF[i - 1] != 0;
      bool c1p = sC1[i - 1] != 0, c2p = sC2[i - 1] != 0, c1 = c1p, c2 = c2p;
      if(i < rates_total - 1 && i > sh + 1)          // closed bars only
        {
         int k = i - sh, k1 = i - 1 - sh;
         double top = MathMax(bA[k], bB[k]), top1 = MathMax(bA[k1], bB[k1]);
         double bot = MathMin(bA[k], bB[k]), bot1 = MathMin(bA[k1], bB[k1]);
         bool cUp = bConv[i] > bBase[i] && bConv[i - 1] <= bBase[i - 1];
         bool cDn = bConv[i] < bBase[i] && bConv[i - 1] >= bBase[i - 1];
         if(cUp) lo = true;
         if(cDn) lo = false;
         if(InpFixShort) { if(cDn) lu = true; if(cUp) lu = false; }
         else            { if(cUp) lu = true; if(cDn) lu = false; }
         if(close[i] > top && close[i - 1] <= top1) so = true;
         if(close[i] < top && close[i - 1] >= top1) so = false;
         if(close[i] < bot && close[i - 1] >= bot1) su = true;
         if(close[i] > bot && close[i - 1] <= bot1) su = false;
         c1 = so && lo; c2 = su && lu;
         if(c1 && bf) bLong[i] = low[i];
         if(c2 && sf) bShort[i] = high[i];
         if(c1 && !c1p && bf) { bf = false; sf = true; }
         if(c2 && !c2p && sf) { bf = true; sf = false; }
        }
      sLO[i] = lo; sLU[i] = lu; sSO[i] = so; sSU[i] = su; sBF[i] = bf; sSF[i] = sf; sC1[i] = c1; sC2[i] = c2;
     }

   if(TVClosedBarIsNew(time, rates_total))
     {
      int k = rates_total - 2;
      if(bLong[k] != EMPTY_VALUE)  TVNotify("Scalping Ichimoku Long");
      if(bShort[k] != EMPTY_VALUE) TVNotify("Scalping Ichimoku Short");
     }
   return rates_total;
  }
//+------------------------------------------------------------------+


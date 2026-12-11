//+------------------------------------------------------------------+
//|                                       Scalping WPR MACD SMA.mq5  |
//|  Port of "Scalping with Williams %R, MACD, and SMA (1m)" by      |
//|  girishmanuja (Pine v5).                                          |
//|  Buy latch: %R crosses up -94 while close > SMA(7), released when |
//|  %R crosses up -40; entry when the MACD histogram turns positive. |
//|  Long closes as soon as the histogram falls. Short mirrored.      |
//|  Draws the SMA, entry arrows and exit marks (x) of the replayed   |
//|  strategy. The original runs on M1 only (optional here).          |
//+------------------------------------------------------------------+
#property copyright "Original: girishmanuja (TradingView). MQL5 port."
#property version   "1.00"
#property description "Scalping with Williams %R, MACD and SMA (girishmanuja)"
#property indicator_chart_window
#property indicator_buffers 13
#property indicator_plots   4

#property indicator_label1  "SMA"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrGold
#property indicator_width1  1
#property indicator_label2  "Buy"
#property indicator_label3  "Sell"
#property indicator_label4  "Exit"

#define IND_NAME  "Scalping WPR MACD SMA"
#define IND_SHORT "WPRMACD"

input int    InpWprLen    = 140;   // Williams %R length
input double InpBuyLevel  = -94;   // Buy activation (%R crosses up)
input double InpBuyOff    = -40;   // Buy deactivation (%R crosses up)
input double InpSellLevel = -6;    // Sell activation (%R crosses down)
input double InpSellOff   = -60;   // Sell deactivation (%R crosses down)
input int    InpFast      = 24;    // MACD fast
input int    InpSlow      = 52;    // MACD slow
input int    InpSignal    = 9;     // MACD signal
input int    InpSmaLen    = 7;     // Trend SMA length
input bool   InpOnlyM1    = true;  // Signals only on M1 (as the original)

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


double bSma[], bBuy[], bSell[], bExit[], sEF[], sES[], sMacd[], sSig[], sHist[], sWR[], sBA[], sSA[], sPos[];

int OnInit()
  {
   SetIndexBuffer(0, bSma); SetIndexBuffer(1, bBuy); SetIndexBuffer(2, bSell); SetIndexBuffer(3, bExit);
   SetIndexBuffer(4, sEF, INDICATOR_CALCULATIONS);   SetIndexBuffer(5, sES, INDICATOR_CALCULATIONS);
   SetIndexBuffer(6, sMacd, INDICATOR_CALCULATIONS); SetIndexBuffer(7, sSig, INDICATOR_CALCULATIONS);
   SetIndexBuffer(8, sHist, INDICATOR_CALCULATIONS); SetIndexBuffer(9, sWR, INDICATOR_CALCULATIONS);
   SetIndexBuffer(10, sBA, INDICATOR_CALCULATIONS);  SetIndexBuffer(11, sSA, INDICATOR_CALCULATIONS);
   SetIndexBuffer(12, sPos, INDICATOR_CALCULATIONS);
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   TVSetArrow(1, 233, clrLime, 3, 15);
   TVSetArrow(2, 234, clrRed, 3, -15);
   TVSetArrow(3, 251, clrYellow, 2, 0);
   IndicatorSetString(INDICATOR_SHORTNAME, "Scalping WPR MACD SMA");
   if(InpOnlyM1 && _Period != PERIOD_M1) Comment("WARNING: Switch to 1-Minute Timeframe (Scalping WPR MACD SMA)");
   return INIT_SUCCEEDED;
  }
void OnDeinit(const int reason) { Comment(""); }

int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[],
                const double &open[], const double &high[], const double &low[], const double &close[],
                const long &tick_volume[], const long &volume[], const int &spread[])
  {
   if(rates_total < 3) return 0;
   bool active = !InpOnlyM1 || _Period == PERIOD_M1;
   int start = TVStart(prev_calculated, rates_total, 0);
   for(int i = start; i < rates_total; i++)
     {
      bool seed = i == 0;
      bSma[i]  = WinAvg(close, i, InpSmaLen);
      sEF[i]   = EmaStep(close[i], seed ? 0 : sEF[i - 1], InpFast, seed);
      sES[i]   = EmaStep(close[i], seed ? 0 : sES[i - 1], InpSlow, seed);
      sMacd[i] = sEF[i] - sES[i];
      sSig[i]  = EmaStep(sMacd[i], seed ? 0 : sSig[i - 1], InpSignal, seed);
      sHist[i] = sMacd[i] - sSig[i];
      double hh = WinMax(high, i, InpWprLen), ll = WinMin(low, i, InpWprLen);
      sWR[i] = hh - ll > 0 ? (hh - close[i]) / (hh - ll) * -100.0 : -50.0;
      bBuy[i] = EMPTY_VALUE; bSell[i] = EMPTY_VALUE; bExit[i] = EMPTY_VALUE;
      if(seed) { sBA[i] = 0; sSA[i] = 0; sPos[i] = 0; continue; }

      bool ba = sBA[i - 1] != 0, sa = sSA[i - 1] != 0;
      double pos = sPos[i - 1];
      bool closed = i < rates_total - 1;
      if(active && closed && i > InpWprLen)
        {
         double w = sWR[i], w1 = sWR[i - 1], h = sHist[i], h1 = sHist[i - 1];
         if(w > InpBuyLevel && w1 <= InpBuyLevel && close[i] > bSma[i]) ba = true;
         if(w > InpBuyOff && w1 <= InpBuyOff) ba = false;
         if(w < InpSellLevel && w1 >= InpSellLevel && close[i] < bSma[i]) sa = true;
         if(w < InpSellOff && w1 >= InpSellOff) sa = false;
         //--- Pine order: entry Buy, close Buy, entry Sell, close Sell
         if(ba && h1 < 0 && h > 0 && pos <= 0) { if(pos < 0) bExit[i] = close[i]; pos = 1; bBuy[i] = low[i]; }
         if(h < h1 && pos > 0)  { pos = 0; bExit[i] = close[i]; }
         if(sa && h1 > 0 && h < 0 && pos >= 0) { if(pos > 0) bExit[i] = close[i]; pos = -1; bSell[i] = high[i]; }
         if(h > h1 && pos < 0)  { pos = 0; bExit[i] = close[i]; }
        }
      sBA[i] = ba ? 1 : 0; sSA[i] = sa ? 1 : 0; sPos[i] = pos;
     }

   if(TVClosedBarIsNew(time, rates_total))
     {
      int k = rates_total - 2;
      if(bBuy[k] != EMPTY_VALUE)  TVNotify("Long entry signal: Buy");
      if(bSell[k] != EMPTY_VALUE) TVNotify("Short entry signal: Sell");
      if(bExit[k] != EMPTY_VALUE && bBuy[k] == EMPTY_VALUE && bSell[k] == EMPTY_VALUE) TVNotify("Exit signal");
     }
   return rates_total;
  }
//+------------------------------------------------------------------+


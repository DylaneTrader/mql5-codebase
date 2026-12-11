//+------------------------------------------------------------------+
//|                                         Scalping Alligator.mq5   |
//|  Port of "Scalping with Bill Williams Alligator" / "Bill Williams|
//|  Alligator improved" by 03.freeman (Pine v4).                     |
//|  Jaw / teeth / lips on Heikin Ashi hl2, drawn with their offsets  |
//|  (8 / 5 / 3) and the original colours. The strategy is replayed: |
//|  long when the last two HA candles are bullish and jaw < teeth <  |
//|  lips, closed when that order breaks (short mirrored). Shows the  |
//|  entry arrows and exit marks (x).                                  |
//+------------------------------------------------------------------+
#property copyright "Original: 03.freeman (TradingView). MQL5 port."
#property version   "1.00"
#property description "Scalping with Bill Williams Alligator (03.freeman)"
#property indicator_chart_window
#property indicator_buffers 13
#property indicator_plots   6

#property indicator_label1  "jaw"
#property indicator_type1   DRAW_LINE
#property indicator_color1  C'59,179,228'
#property indicator_width1  2
#property indicator_label2  "teeth"
#property indicator_type2   DRAW_LINE
#property indicator_color2  C'255,0,110'
#property indicator_width2  2
#property indicator_label3  "lips"
#property indicator_type3   DRAW_LINE
#property indicator_color3  C'54,199,17'
#property indicator_width3  2
#property indicator_label4  "Buy"
#property indicator_label5  "Sell"
#property indicator_label6  "Exit"

#define IND_NAME  "Scalping Alligator"
#define IND_SHORT "ScalpAlli"

enum EMA_KIND { MA_SMA = 1,   // SMA
                MA_EMA = 2,   // EMA
                MA_WMA = 3,   // WMA
                MA_LIN = 4,   // Linear regression
                MA_VWMA = 5   // VWMA (tick volume)
              };

input bool     InpUseHA    = true;    // Use Heikin Ashi candles
input EMA_KIND InpMAType   = MA_SMA;  // Moving average type
input int      InpJaw      = 13;      // Jaw length
input int      InpTeeth    = 8;       // Teeth length
input int      InpLips     = 5;       // Lips length
input int      InpJawOff   = 8;       // Jaw offset
input int      InpTeethOff = 5;       // Teeth offset
input int      InpLipsOff  = 3;       // Lips offset
input bool     InpSignals  = true;    // Show entry / exit marks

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


double bJaw[], bTeeth[], bLips[], bBuy[], bSell[], bExit[];
double hO[], hH[], hL[], hC[], sHl2[], sVol[], sPos[];

int OnInit()
  {
   SetIndexBuffer(0, bJaw); SetIndexBuffer(1, bTeeth); SetIndexBuffer(2, bLips);
   SetIndexBuffer(3, bBuy); SetIndexBuffer(4, bSell); SetIndexBuffer(5, bExit);
   SetIndexBuffer(6, hO, INDICATOR_CALCULATIONS); SetIndexBuffer(7, hH, INDICATOR_CALCULATIONS);
   SetIndexBuffer(8, hL, INDICATOR_CALCULATIONS); SetIndexBuffer(9, hC, INDICATOR_CALCULATIONS);
   SetIndexBuffer(10, sHl2, INDICATOR_CALCULATIONS); SetIndexBuffer(11, sVol, INDICATOR_CALCULATIONS);
   SetIndexBuffer(12, sPos, INDICATOR_CALCULATIONS);
   for(int p = 0; p < 3; p++) PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetInteger(0, PLOT_SHIFT, InpJawOff);
   PlotIndexSetInteger(1, PLOT_SHIFT, InpTeethOff);
   PlotIndexSetInteger(2, PLOT_SHIFT, InpLipsOff);
   TVSetArrow(3, 233, clrLime, 3, 15);
   TVSetArrow(4, 234, clrRed, 3, -15);
   TVSetArrow(5, 251, clrYellow, 2, 0);
   if(!InpSignals) for(int p = 3; p < 6; p++) PlotIndexSetInteger(p, PLOT_DRAW_TYPE, DRAW_NONE);
   IndicatorSetString(INDICATOR_SHORTNAME, "Scalping alligator");
   return INIT_SUCCEEDED;
  }

//--- MA of hl2 ending at bar e (prev = this line's value on the previous bar, for EMA)
double MA(int e, int len, double prev)
  {
   int a = MathMax(0, e - len + 1), m = e - a + 1;
   double sum = 0, w = 0;
   switch(InpMAType)
     {
      case MA_SMA: return WinAvg(sHl2, e, len);
      case MA_EMA: return EmaStep(sHl2[e], prev, len, e == 0);
      case MA_WMA:
         for(int k = a; k <= e; k++) { double wt = k - a + 1; sum += sHl2[k] * wt; w += wt; }
         return sum / w;
      case MA_LIN:
        {
         double sx = 0, sy = 0, sxy = 0, sxx = 0;
         for(int k = a; k <= e; k++) { double x = k - a; sx += x; sy += sHl2[k]; sxy += x * sHl2[k]; sxx += x * x; }
         double den = m * sxx - sx * sx;
         double slope = den != 0 ? (m * sxy - sx * sy) / den : 0;
         return (sy - slope * sx) / m + slope * (m - 1);
        }
      default:
         for(int k = a; k <= e; k++) { sum += sHl2[k] * sVol[k]; w += sVol[k]; }
         return w > 0 ? sum / w : sHl2[e];
     }
  }

int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[],
                const double &open[], const double &high[], const double &low[], const double &close[],
                const long &tick_volume[], const long &volume[], const int &spread[])
  {
   if(rates_total < InpJaw + 3) return 0;
   int start = TVStart(prev_calculated, rates_total, 0);
   for(int i = start; i < rates_total; i++)
     {
      if(InpUseHA) HAStep(i, open, high, low, close, hO, hH, hL, hC);
      else { hO[i] = open[i]; hH[i] = high[i]; hL[i] = low[i]; hC[i] = close[i]; }
      sHl2[i] = (hH[i] + hL[i]) / 2;
      sVol[i] = (double)tick_volume[i];
      bool seed = i == 0;
      bJaw[i]   = MA(i, InpJaw,   seed ? 0 : bJaw[i - 1]);
      bTeeth[i] = MA(i, InpTeeth, seed ? 0 : bTeeth[i - 1]);
      bLips[i]  = MA(i, InpLips,  seed ? 0 : bLips[i - 1]);
      bBuy[i] = EMPTY_VALUE; bSell[i] = EMPTY_VALUE; bExit[i] = EMPTY_VALUE;
      if(seed) { sPos[i] = 0; continue; }

      double pos = sPos[i - 1];
      if(i < rates_total - 1 && i >= InpJaw)        // closed bars only
        {
         int dir = (hC[i] > hO[i] && hC[i - 1] > hO[i - 1]) ? 1 : (hC[i] < hO[i] && hC[i - 1] < hO[i - 1]) ? -1 : 0;
         double j = bJaw[i], t = bTeeth[i], l = bLips[i];
         bool enterLong  = dir == 1 && j < t && j < l && t < l;
         bool exitLong   = j > t || j > l || t > l;
         bool enterShort = dir == -1 && j > t && j > l && t > l;
         bool exitShort  = j < t || j < l || t < l;
         if(enterLong && pos <= 0)  { if(pos < 0) bExit[i] = close[i]; pos = 1;  bBuy[i] = low[i]; }
         if(exitLong && pos > 0)    { pos = 0; bExit[i] = close[i]; }
         if(enterShort && pos >= 0) { if(pos > 0) bExit[i] = close[i]; pos = -1; bSell[i] = high[i]; }
         if(exitShort && pos < 0)   { pos = 0; bExit[i] = close[i]; }
        }
      sPos[i] = pos;
     }

   if(TVClosedBarIsNew(time, rates_total))
     {
      int k = rates_total - 2;
      if(bBuy[k] != EMPTY_VALUE)  TVNotify("BUY - alligator open upward, HA bullish");
      if(bSell[k] != EMPTY_VALUE) TVNotify("SELL - alligator open downward, HA bearish");
      if(bExit[k] != EMPTY_VALUE && bBuy[k] == EMPTY_VALUE && bSell[k] == EMPTY_VALUE) TVNotify("Exit - alligator order broken");
     }
   return rates_total;
  }
//+------------------------------------------------------------------+


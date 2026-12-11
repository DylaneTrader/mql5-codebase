//+------------------------------------------------------------------+
//|                                   Scalping Entry Exit DiGet.mq5  |
//|  Port of "Scalping Entry/Exit Indicator by DiGet" (Pine v5).     |
//|  BUY  : bullish hammer, bullish engulfing, morning star.         |
//|  SELL : shooting star, bearish engulfing, evening star, head &   |
//|         shoulders over the pattern lookback.                     |
//|  Each signal gets an arrow, a label with the pattern names and   |
//|  the SL / TP levels (SL = 1 ATR, TP = RR x ATR from the close)   |
//|  drawn as dotted lines 5 bars long, like the original.           |
//+------------------------------------------------------------------+
#property copyright "Original: DiGet / mikailhs (TradingView). MQL5 port."
#property version   "1.00"
#property description "Scalping Entry/Exit Indicator by DiGet"
#property indicator_chart_window
#property indicator_buffers 5
#property indicator_plots   2
#property indicator_label1  "BUY"
#property indicator_label2  "SELL"

#define IND_NAME  "Scalping Entry Exit DiGet"
#define IND_SHORT "ScalpX"

input double InpRR       = 2.0;    // Risk-reward ratio
input int    InpAtrLen   = 14;     // ATR period
input int    InpLookback = 20;     // Pattern lookback (bars)
input bool   InpUseHS    = true;   // Use head & shoulders as a sell signal
input bool   InpLevels   = true;   // Draw SL / TP lines and labels
input int    InpMaxBars  = 1000;   // Bars with SL/TP objects
input color  InpBuyClr   = clrLime;  // Buy colour
input color  InpSellClr  = clrRed;   // Sell colour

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


double bBuy[], bSell[], sTR[], sAtr[], sSig[];

int OnInit()
  {
   SetIndexBuffer(0, bBuy); SetIndexBuffer(1, bSell);
   SetIndexBuffer(2, sTR, INDICATOR_CALCULATIONS); SetIndexBuffer(3, sAtr, INDICATOR_CALCULATIONS);
   SetIndexBuffer(4, sSig, INDICATOR_CALCULATIONS);
   TVSetArrow(0, 233, InpBuyClr, 3, 15);
   TVSetArrow(1, 234, InpSellClr, 3, -15);
   IndicatorSetString(INDICATOR_SHORTNAME, "ScalpX");
   return INIT_SUCCEEDED;
  }
void OnDeinit(const int reason) { TVDeleteObjects(); }

void Seg(string nm, datetime t1, datetime t2, double p, color c)
  {
   if(ObjectFind(0, nm) < 0) ObjectCreate(0, nm, OBJ_TREND, 0, t1, p, t2, p);
   ObjectMove(0, nm, 0, t1, p); ObjectMove(0, nm, 1, t2, p);
   ObjectSetInteger(0, nm, OBJPROP_COLOR, c);
   ObjectSetInteger(0, nm, OBJPROP_STYLE, STYLE_DOT);
   ObjectSetInteger(0, nm, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, nm, OBJPROP_RAY_RIGHT, false);
   ObjectSetInteger(0, nm, OBJPROP_SELECTABLE, false);
  }
void Txt(string nm, datetime t, double p, string s, color c, bool above)
  {
   if(ObjectFind(0, nm) < 0) ObjectCreate(0, nm, OBJ_TEXT, 0, t, p);
   ObjectMove(0, nm, 0, t, p);
   ObjectSetString(0, nm, OBJPROP_TEXT, s);
   ObjectSetInteger(0, nm, OBJPROP_COLOR, c);
   ObjectSetInteger(0, nm, OBJPROP_FONTSIZE, 7);
   ObjectSetInteger(0, nm, OBJPROP_ANCHOR, above ? ANCHOR_LOWER : ANCHOR_UPPER);
   ObjectSetInteger(0, nm, OBJPROP_SELECTABLE, false);
  }

int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[],
                const double &open[], const double &high[], const double &low[], const double &close[],
                const long &tick_volume[], const long &volume[], const int &spread[])
  {
   if(rates_total < InpLookback + 5) return 0;
   if(prev_calculated <= 0) TVDeleteObjects();
   int start = TVStart(prev_calculated, rates_total, 0);
   int half = InpLookback / 2;
   int objFrom = rates_total - InpMaxBars;
   for(int i = start; i < rates_total; i++)
     {
      sTR[i]  = TrueRangeAt(high, low, close, i);
      sAtr[i] = RmaStep(sTR[i], i == 0 ? 0 : sAtr[i - 1], InpAtrLen, i == 0);
      bBuy[i] = EMPTY_VALUE; bSell[i] = EMPTY_VALUE; sSig[i] = 0;
      if(i < InpLookback + 2 || i >= rates_total - 1) continue;   // closed bars only

      double O = open[i], H = high[i], L = low[i], C = close[i];
      double O1 = open[i - 1], H1 = high[i - 1], L1 = low[i - 1], C1 = close[i - 1], O2 = open[i - 2], C2 = close[i - 2];
      double body = MathAbs(C - O), lw = MathMin(O, C) - L, uw = H - MathMax(O, C);
      bool hammer   = body > 0 && lw >= 2 * body && uw <= 0.25 * body;
      bool bullEng  = C > O && C1 < O1 && O < C1 && C > O1;
      bool smallB   = MathAbs(C1 - O1) < (H1 - L1) * 0.5;
      bool morning  = C2 < O2 && smallB && C > O && C > (O2 + C2) / 2;
      bool shooting = body > 0 && uw >= 2 * body && lw <= 0.25 * body;
      bool bearEng  = C < O && C1 > O1 && O > C1 && C < O1;
      bool evening  = C2 > O2 && smallB && C < O && C < (O2 + C2) / 2;
      double leftPeak = WinMax(high, i, half), headPeak = WinMax(high, i, InpLookback), rightPeak = WinMax(high, i - half, half);
      bool equalSh = MathAbs(leftPeak - rightPeak) / MathMin(leftPeak, rightPeak) < 0.05;
      bool hs = InpUseHS && headPeak > leftPeak * 1.02 && headPeak > rightPeak * 1.02 && equalSh;
      bool buy = hammer || bullEng || morning;
      bool sell = shooting || bearEng || evening || hs;
      double a = sAtr[i];
      datetime t2 = time[i] + 5 * PeriodSeconds(_Period);
      string tag = IND_SHORT + "_" + IntegerToString((long)time[i]);

      if(buy)
        {
         bBuy[i] = L; sSig[i] += 1;
         if(InpLevels && i >= objFrom)
           {
            double sl = C - a, tp = C + InpRR * a;
            string pt = (hammer ? "Bullish Hammer " : "") + (bullEng ? "Bullish Engulfing " : "") + (morning ? "Bullish Morning Star" : "");
            Seg(tag + "_bsl", time[i], t2, sl, InpBuyClr);
            Seg(tag + "_btp", time[i], t2, tp, InpBuyClr);
            Txt(tag + "_bt", time[i], L - a * 0.6, "BUY " + pt + " SL " + DoubleToString(sl, _Digits) + " TP " + DoubleToString(tp, _Digits), InpBuyClr, false);
           }
        }
      if(sell)
        {
         bSell[i] = H; sSig[i] += 2;
         if(InpLevels && i >= objFrom)
           {
            double sl = C + a, tp = C - InpRR * a;
            string pt = (shooting ? "Bearish Shooting Star " : "") + (bearEng ? "Bearish Engulfing " : "") + (evening ? "Bearish Evening Star " : "") + (hs ? "Head & Shoulders" : "");
            Seg(tag + "_ssl", time[i], t2, sl, InpSellClr);
            Seg(tag + "_stp", time[i], t2, tp, InpSellClr);
            Txt(tag + "_st", time[i], H + a * 0.6, "SELL " + pt + " SL " + DoubleToString(sl, _Digits) + " TP " + DoubleToString(tp, _Digits), InpSellClr, true);
           }
        }
     }

   if(TVClosedBarIsNew(time, rates_total))
     {
      int k = rates_total - 2;
      double a = sAtr[k], c = close[k];
      if(bBuy[k] != EMPTY_VALUE)
         TVNotify("BUY signal  SL " + DoubleToString(c - a, _Digits) + "  TP " + DoubleToString(c + InpRR * a, _Digits));
      if(bSell[k] != EMPTY_VALUE)
         TVNotify("SELL signal  SL " + DoubleToString(c + a, _Digits) + "  TP " + DoubleToString(c - InpRR * a, _Digits));
     }
   return rates_total;
  }
//+------------------------------------------------------------------+


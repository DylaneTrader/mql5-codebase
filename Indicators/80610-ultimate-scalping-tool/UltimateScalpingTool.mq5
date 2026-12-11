//+------------------------------------------------------------------+
//|                                     Ultimate Scalping Tool.mq5   |
//|  Port of "Ultimate Scalping Tool [BullByte]" (Pine v6).          |
//|  Separate window: the composite oscillator (trend ADX/DI,        |
//|  momentum RSI, volatility ATR/close, volume CMF on tick volume)   |
//|  as a blue line, its Flux MA (orange), Quantum Flux candles       |
//|  (yellow = Strong Buy confirmed, purple = Strong Sell confirmed,  |
//|  green/red = oscillator above/below 0) and the +/-25 reference    |
//|  levels. Arrows mark new confirmed Strong Buy / Strong Sell       |
//|  (basic + advanced signal + leading HTF EMA 9/21 filter).         |
//|  The chart comment shows the dashboard values of the last bar.    |
//+------------------------------------------------------------------+
#property copyright "Original: BullByte (TradingView). MQL5 port."
#property version   "1.00"
#property description "Ultimate Scalping Tool [BullByte]"
#property indicator_separate_window
#property indicator_buffers 29
#property indicator_plots   5
#property indicator_level1  25
#property indicator_level2  -25
#property indicator_level3  0
#property indicator_levelcolor clrRoyalBlue
#property indicator_levelstyle STYLE_DOT

#property indicator_label1  "FM (Flux Oscillator)"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrDodgerBlue
#property indicator_label2  "Flux MA"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrOrange
#property indicator_label3  "QF Open;QF High;QF Low;QF Close"
#property indicator_type3   DRAW_COLOR_CANDLES
#property indicator_color3  clrYellow,clrDarkViolet,clrLimeGreen,C'235,76,66'
#property indicator_label4  "Strong Buy"
#property indicator_label5  "Strong Sell"

#define IND_NAME  "Ultimate Scalping Tool"
#define IND_SHORT "UST"

enum EMode { MODE_CRYPTO = 0,  // Crypto
             MODE_STOCKS = 1,  // Stocks
             MODE_OPTIONS = 2, // Options
             MODE_FOREX = 3,   // Forex
             MODE_CUSTOM = 4   // Custom (use the inputs below)
           };

input group "Market mode"
input EMode  InpMode       = MODE_CUSTOM; // Market mode
input group "Inputs (Custom mode)"
input int    InpAdxLen     = 14;     // ADX smoothing
input int    InpDiLen      = 14;     // DI length
input int    InpRsiLen     = 14;     // RSI period (momentum)
input int    InpAtrLen     = 14;     // ATR period (volatility)
input int    InpCmfLen     = 20;     // CMF period (volume pressure)
input int    InpNormLook   = 50;     // Normalization lookback
input double InpWTrend     = 0.25;   // Trend weight
input double InpWMom       = 0.25;   // Momentum weight
input double InpWVol       = 0.25;   // Volatility weight
input double InpWVolume    = 0.25;   // Volume pressure weight
input int    InpDeltaSmooth= 3;      // Oscillator delta smoothing
input int    InpFluxMA     = 10;     // Flux MA period
input group "HTF"
input ENUM_TIMEFRAMES InpHTF = PERIOD_M15; // Higher timeframe (Custom mode)
input bool   InpUseHTF     = true;   // Use leading HTF filter (EMA 9/21)
input group "Filters"
input bool   InpRevFilter  = false;  // Enable DI reversal filter
input bool   InpDynThr     = false;  // Use dynamic thresholds
input double InpDynMult    = 0.5;    // Dynamic threshold multiplier
input bool   InpAdaptive   = true;   // Enable adaptive weighting
input double InpVolRegime  = 0.025;  // Volatility threshold (ATR/close)
input bool   InpEarly      = false;  // Enable early signal condition
input double InpEarlyDelta = 0.5;    // Early oscillator delta threshold
input group "Display"
input bool   InpCandles    = true;   // Show Quantum Flux candles
input bool   InpDashboard  = true;   // Show dashboard (chart comment)
input int    InpMaxBars    = 5000;   // Bars with signals (HTF lookups)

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


double bOsc[], bMA[], bQO[], bQH[], bQL[], bQC[], bQClr[], bBuy[], bSell[];
double sTR[], sPR[], sMR[], sTrR[], sPDI[], sMDI[], sAdxR[], sG[], sL[], sAtr[], sAR[], sMfv[], sVol[];
double sNT[], sHU[], sHD[], sBull[], sBear[], sAdv[], sBasic[];

int adxLen, rsiLen, atrLen, cmfLen, normLook;
double wT, wM, wV, wVo;
ENUM_TIMEFRAMES htf;
double gE9[], gE21[];      // HTF EMA 9 / 21, as series (0 = current HTF bar)
int    gHtfN = 0;

enum EAdv { ADV_NONE, ADV_STRONG_BUY, ADV_STRONG_SELL, ADV_PEAK, ADV_EARLY_BUY, ADV_EARLY_SELL, ADV_PB_BUY, ADV_PB_SELL, ADV_WATCH };
enum EBasic { SIG_NONE, SIG_STRONG_BUY, SIG_STRONG_SELL, SIG_PB_BUY, SIG_PB_SELL };

int OnInit()
  {
   SetIndexBuffer(0, bOsc); SetIndexBuffer(1, bMA);
   SetIndexBuffer(2, bQO); SetIndexBuffer(3, bQH); SetIndexBuffer(4, bQL); SetIndexBuffer(5, bQC);
   SetIndexBuffer(6, bQClr, INDICATOR_COLOR_INDEX);
   SetIndexBuffer(7, bBuy); SetIndexBuffer(8, bSell);
   int b = 9;
   SetIndexBuffer(b++, sTR, INDICATOR_CALCULATIONS);  SetIndexBuffer(b++, sPR, INDICATOR_CALCULATIONS);
   SetIndexBuffer(b++, sMR, INDICATOR_CALCULATIONS);  SetIndexBuffer(b++, sTrR, INDICATOR_CALCULATIONS);
   SetIndexBuffer(b++, sPDI, INDICATOR_CALCULATIONS); SetIndexBuffer(b++, sMDI, INDICATOR_CALCULATIONS);
   SetIndexBuffer(b++, sAdxR, INDICATOR_CALCULATIONS); SetIndexBuffer(b++, sG, INDICATOR_CALCULATIONS);
   SetIndexBuffer(b++, sL, INDICATOR_CALCULATIONS);   SetIndexBuffer(b++, sAtr, INDICATOR_CALCULATIONS);
   SetIndexBuffer(b++, sAR, INDICATOR_CALCULATIONS);  SetIndexBuffer(b++, sMfv, INDICATOR_CALCULATIONS);
   SetIndexBuffer(b++, sVol, INDICATOR_CALCULATIONS); SetIndexBuffer(b++, sNT, INDICATOR_CALCULATIONS);
   SetIndexBuffer(b++, sHU, INDICATOR_CALCULATIONS);  SetIndexBuffer(b++, sHD, INDICATOR_CALCULATIONS);
   SetIndexBuffer(b++, sBull, INDICATOR_CALCULATIONS); SetIndexBuffer(b++, sBear, INDICATOR_CALCULATIONS);
   SetIndexBuffer(b++, sAdv, INDICATOR_CALCULATIONS); SetIndexBuffer(b++, sBasic, INDICATOR_CALCULATIONS);
   for(int p = 0; p < 3; p++) PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   TVSetArrow(3, 233, clrYellow, 2, 12);
   TVSetArrow(4, 234, clrDarkViolet, 2, -12);
   if(!InpCandles) PlotIndexSetInteger(2, PLOT_DRAW_TYPE, DRAW_NONE);

   int m = (int)InpMode;
   int    aL[] = {10, 14, 20, 12}, rL[] = {12, 14, 10, 10}, tL[] = {10, 14, 14, 10}, cL[] = {14, 20, 20, 10}, nL[] = {30, 50, 50, 30};
   double tw[] = {0.2, 0.4, 0.3, 0.3}, mw[] = {0.3, 0.2, 0.2, 0.3}, vw[] = {0.3, 0.2, 0.4, 0.2}, uw[] = {0.2, 0.2, 0.1, 0.2};
   ENUM_TIMEFRAMES hf[] = {PERIOD_M15, PERIOD_D1, PERIOD_D1, PERIOD_H1};
   if(m == MODE_CUSTOM)
     {
      adxLen = InpAdxLen; rsiLen = InpRsiLen; atrLen = InpAtrLen; cmfLen = InpCmfLen; normLook = InpNormLook;
      wT = InpWTrend; wM = InpWMom; wV = InpWVol; wVo = InpWVolume; htf = InpHTF;
     }
   else
     {
      adxLen = aL[m]; rsiLen = rL[m]; atrLen = tL[m]; cmfLen = cL[m]; normLook = nL[m];
      wT = tw[m]; wM = mw[m]; wV = vw[m]; wVo = uw[m]; htf = hf[m];
     }
   IndicatorSetString(INDICATOR_SHORTNAME, "UST[BullByte]");
   IndicatorSetInteger(INDICATOR_DIGITS, 2);
   return INIT_SUCCEEDED;
  }
bool gWaitHTF = false;
//--- HTF EMA 9 / 21 computed from the HTF closes (no iMA handles, so it also works
//    while the market is closed and no ticks arrive)
bool LoadHTF()
  {
   int bars = Bars(_Symbol, htf);
   if(bars < 30) return false;
   double c[];
   ArraySetAsSeries(c, false);
   int n = CopyClose(_Symbol, htf, 0, MathMin(bars, 6000), c);
   if(n < 30) return false;
   ArraySetAsSeries(gE9, false); ArraySetAsSeries(gE21, false);
   ArrayResize(gE9, n); ArrayResize(gE21, n);
   for(int k = 0; k < n; k++)
     {
      gE9[k]  = EmaStep(c[k], k == 0 ? 0 : gE9[k - 1], 9, k == 0);
      gE21[k] = EmaStep(c[k], k == 0 ? 0 : gE21[k - 1], 21, k == 0);
     }
   ArraySetAsSeries(gE9, true); ArraySetAsSeries(gE21, true);
   gHtfN = n;
   return true;
  }
void OnTimer()
  {
   if(LoadHTF())
     {
      EventKillTimer();
      gWaitHTF = false;
      ChartSetSymbolPeriod(ChartID(), _Symbol, _Period);   // forces a full recalculation
     }
  }
void OnDeinit(const int reason)
  {
   EventKillTimer();
   Comment("");
  }

//--- leading HTF filter like request.security(..., lookahead_off): a closed chart bar sees the
//    HTF value only once that HTF bar is complete; the live bar sees the forming HTF bar.
int HtfAt(const datetime &time[], int i, int rates_total)
  {
   int sh = iBarShift(_Symbol, htf, time[i], false);
   if(sh < 0) return 0;
   datetime hOpen = iTime(_Symbol, htf, sh);
   bool lastInHtf = time[i] + PeriodSeconds(_Period) >= hOpen + PeriodSeconds(htf);
   if(!lastInHtf && i < rates_total - 1) sh++;
   if(sh >= gHtfN) return 0;
   return gE9[sh] > gE21[sh] ? 1 : gE9[sh] < gE21[sh] ? -1 : 0;
  }

string AdvText(int a)
  {
   switch(a)
     {
      case ADV_STRONG_BUY:  return "Strong Buy";
      case ADV_STRONG_SELL: return "Strong Sell";
      case ADV_PEAK:        return "Momentum Peak - Consider Exit";
      case ADV_EARLY_BUY:   return "Early Buy - Momentum Building";
      case ADV_EARLY_SELL:  return "Early Sell - Momentum Building";
      case ADV_PB_BUY:      return "Pullback Buy - Re-entry";
      case ADV_PB_SELL:     return "Pullback Sell - Re-entry";
      case ADV_WATCH:       return "Watch / Caution - Momentum Weak";
     }
   return "No Trade";
  }
string BasicText(int b)
  {
   return b == SIG_STRONG_BUY ? "Strong Buy" : b == SIG_STRONG_SELL ? "Strong Sell" : b == SIG_PB_BUY ? "Pullback Buy" : b == SIG_PB_SELL ? "Pullback Sell" : "No Trade";
  }

int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[],
                const double &open[], const double &high[], const double &low[], const double &close[],
                const long &tick_volume[], const long &volume[], const int &spread[])
  {
   if(rates_total < 60) return 0;
   if(InpUseHTF && !LoadHTF())
     {
      // HTF data still loading: retry by timer, so it also draws when no ticks arrive (market closed)
      if(!gWaitHTF) { gWaitHTF = true; EventSetTimer(1); }
      return prev_calculated;
     }
   int sigFrom = MathMax(60, rates_total - InpMaxBars);
   int start = TVStart(prev_calculated, rates_total, 0);
   int hT = 0;
   for(int i = start; i < rates_total; i++)
     {
      bool seed = i == 0;
      //--- DI / ADX
      sTR[i] = TrueRangeAt(high, low, close, i);
      double up = seed ? 0 : high[i] - high[i - 1], dn = seed ? 0 : low[i - 1] - low[i];
      double pdm = (up > dn && up > 0) ? up : 0, mdm = (dn > up && dn > 0) ? dn : 0;
      sTrR[i] = RmaStep(sTR[i], seed ? 0 : sTrR[i - 1], InpDiLen, seed);
      sPR[i]  = RmaStep(pdm, seed ? 0 : sPR[i - 1], InpDiLen, seed);
      sMR[i]  = RmaStep(mdm, seed ? 0 : sMR[i - 1], InpDiLen, seed);
      sPDI[i] = sTrR[i] > 0 ? 100 * sPR[i] / sTrR[i] : (seed ? 0 : sPDI[i - 1]);
      sMDI[i] = sTrR[i] > 0 ? 100 * sMR[i] / sTrR[i] : (seed ? 0 : sMDI[i - 1]);
      double ssum = sPDI[i] + sMDI[i];
      double dx = MathAbs(sPDI[i] - sMDI[i]) / (ssum == 0 ? 1 : ssum);
      sAdxR[i] = RmaStep(dx, seed ? 0 : sAdxR[i - 1], adxLen, seed);
      double adx = 100 * sAdxR[i];
      //--- RSI
      double ch = seed ? 0 : close[i] - close[i - 1];
      sG[i] = RmaStep(MathMax(ch, 0), seed ? 0 : sG[i - 1], rsiLen, seed);
      sL[i] = RmaStep(MathMax(-ch, 0), seed ? 0 : sL[i - 1], rsiLen, seed);
      double rsi = sL[i] == 0 ? 100 : sG[i] == 0 ? 0 : 100 - 100 / (1 + sG[i] / sL[i]);
      //--- volatility, volume
      sAtr[i] = RmaStep(sTR[i], seed ? 0 : sAtr[i - 1], atrLen, seed);
      sAR[i]  = close[i] > 0 ? sAtr[i] / close[i] : 0;
      double mfm = ((close[i] - low[i]) - (high[i] - close[i])) / MathMax(high[i] - low[i], 0.0001);
      sVol[i] = (double)tick_volume[i];
      sMfv[i] = mfm * sVol[i];
      //--- oscillator
      double dir = sPDI[i] >= sMDI[i] ? 1.0 : -1.0;
      double nT = dir * MathMin(MathMax((adx - 20) / 20, 0.0), 1.0);
      double nM = (rsi - 50) / 50;
      double hi = WinMax(sAR, i, normLook), lo = WinMin(sAR, i, normLook);
      double nV = (sAR[i] - lo) / MathMax(hi - lo, 0.0001) * 2 - 1;
      double cmf = WinAvg(sMfv, i, cmfLen) / MathMax(WinAvg(sVol, i, cmfLen), 0.0001);
      double nC = MathMin(MathMax(cmf, -1), 1);
      double dT = adx > 25 ? wT * 1.5 : wT * 0.75;
      double dV = sAR[i] > InpVolRegime ? wV * 2.0 : wV * 0.5;
      double dM = MathAbs(rsi - 50) > 30 ? wM * 1.2 : wM * 0.8;
      double tot = InpAdaptive ? dT + dM + dV + wVo : wT + wM + wV + wVo;
      if(tot == 0) tot = 1;
      double raw = InpAdaptive ? (dT * nT + dM * nM + dV * nV + wVo * nC) : (wT * nT + wM * nM + wV * nV + wVo * nC);
      double o = raw / tot * 100;
      bOsc[i] = o;
      sNT[i] = nT;
      bMA[i] = EmaStep(o, seed ? 0 : bMA[i - 1], InpFluxMA, seed);

      //--- DI reversal counters
      double dd = sPDI[i] - sMDI[i];
      double dds = i >= 2 ? (dd + (sPDI[i - 1] - sMDI[i - 1]) + (sPDI[i - 2] - sMDI[i - 2])) / 3 : dd;
      sHD[i] = (adx > 30 && dd < 0 && dds < 0) ? (seed ? 0 : sHD[i - 1]) + 1 : 0;
      sHU[i] = (adx > 30 && dd > 0 && dds > 0) ? (seed ? 0 : sHU[i - 1]) + 1 : 0;

      //--- signals
      int basic = SIG_NONE, adv = ADV_NONE;
      bool bull = false, bear = false;
      if(i >= 55)
        {
         double dSm = (o - bOsc[i - InpDeltaSmooth]) / InpDeltaSmooth;
         double sd = MathMax(WinStd(bOsc, i, 50), 0.1);
         double buyThr  = InpDynThr ? 25 + sd * InpDynMult : 25;
         double sellThr = InpDynThr ? -25 - sd * InpDynMult : -25;
         double peakUp  = InpDynThr ? 35 + sd * InpDynMult : 35;
         double peakDn  = InpDynThr ? -35 - sd * InpDynMult : -35;
         bool neutral = MathAbs(o) <= buyThr;
         basic = (o > buyThr && nT > 0.2) ? SIG_STRONG_BUY : (o < sellThr && nT < -0.2) ? SIG_STRONG_SELL
                 : (neutral && nT > 0.2) ? SIG_PB_BUY : (neutral && nT < -0.2) ? SIG_PB_SELL : SIG_NONE;
         if(InpEarly)
           {
            if(o < buyThr && dSm > InpEarlyDelta && nT > 0.2) adv = ADV_EARLY_BUY;
            else if(o < sellThr && dSm < -InpEarlyDelta && nT < -0.2) adv = ADV_EARLY_SELL;
           }
         if(adv == ADV_NONE)
           {
            if(dir > 0)
              {
               if(o > peakUp)                      adv = dSm < 0 ? ADV_PEAK : ADV_STRONG_BUY;
               else if(o > buyThr && o <= peakUp)  adv = dSm > 0 ? ADV_EARLY_BUY : ADV_WATCH;
               else if(o > 0 && o <= buyThr)       adv = dSm > 0 ? ADV_PB_BUY : ADV_WATCH;
              }
            else
              {
               if(o < peakDn)                      adv = dSm > 0 ? ADV_PEAK : ADV_STRONG_SELL;
               else if(o < sellThr && o >= peakDn) adv = dSm < 0 ? ADV_EARLY_SELL : ADV_WATCH;
               else if(o < 0 && o >= sellThr)      adv = dSm < 0 ? ADV_PB_SELL : ADV_WATCH;
              }
           }
         int thr = adx > 30 ? 3 : 2;
         if(InpRevFilter && adx > 30 && ((dir < 0 && sHD[i] < thr) || (dir > 0 && sHU[i] < thr)))
           { basic = SIG_NONE; adv = ADV_NONE; }
         if(i >= sigFrom && basic == SIG_STRONG_BUY && adv == ADV_STRONG_BUY)
           { hT = InpUseHTF ? HtfAt(time, i, rates_total) : 0; bull = !InpUseHTF || hT == 1; }
         if(i >= sigFrom && basic == SIG_STRONG_SELL && adv == ADV_STRONG_SELL)
           { hT = InpUseHTF ? HtfAt(time, i, rates_total) : 0; bear = !InpUseHTF || hT == -1; }
        }
      sBasic[i] = basic; sAdv[i] = adv; sBull[i] = bull ? 1 : 0; sBear[i] = bear ? 1 : 0;

      //--- Quantum Flux candle
      double po = seed ? o : bOsc[i - 1];
      bQO[i] = po; bQH[i] = o; bQL[i] = MathMin(po, o); bQC[i] = o;
      bQClr[i] = bull ? 0 : bear ? 1 : o >= 0 ? 2 : 3;

      bool closed = i < rates_total - 1;
      bool bullPrev = !seed && sBull[i - 1] != 0, bearPrev = !seed && sBear[i - 1] != 0;
      bBuy[i]  = closed && bull && !bullPrev ? MathMin(po, o) : EMPTY_VALUE;
      bSell[i] = closed && bear && !bearPrev ? MathMax(po, o) : EMPTY_VALUE;
     }

   int k = rates_total - 2;
   if(TVClosedBarIsNew(time, rates_total))
     {
      if(bBuy[k] != EMPTY_VALUE)  TVNotify("UST: Strong Buy Signal");
      if(bSell[k] != EMPTY_VALUE) TVNotify("UST: Strong Sell Signal");
      if(sAdv[k] == ADV_PEAK && sAdv[k - 1] != ADV_PEAK) TVNotify("UST: Momentum Peak - Consider Exit");
     }
   if(InpDashboard)
     {
      int ht = InpUseHTF ? HtfAt(time, rates_total - 1, rates_total) : 0;
      double adxL = 100 * sAdxR[k], nTL = sNT[k];
      string trendS = nTL >= 0.75 ? "Strong Bullish" : nTL >= 0.4 ? "Moderate Bullish" : nTL <= -0.75 ? "Strong Bearish" : nTL <= -0.4 ? "Moderate Bearish" : "Sideways";
      Comment(StringFormat("ULTIMATE SCALPING TOOL\nTrend: %s\nOscillator: %.1f\nBasic Signal: %s\nAdvanced Signal: %s\nHTF Filter: %s\nADX: %.1f\nRegime: %s",
                           trendS, bOsc[k], BasicText((int)sBasic[k]), AdvText((int)sAdv[k]),
                           !InpUseHTF ? "Off" : ht == 1 ? "Bullish" : ht == -1 ? "Bearish" : "Neutral", adxL,
                           sAR[k] > 0.02 ? "High Volatility" : sAR[k] < 0.01 ? "Low Volatility" : "Moderate"));
     }
   return rates_total;
  }
//+------------------------------------------------------------------+


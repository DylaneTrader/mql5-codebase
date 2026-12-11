//+------------------------------------------------------------------+
//|                                      Scalping PullBack Tool.mq5  |
//|  Port of "Scalping PullBack Tool R1.1 by JustUncleL" (Pine v4).  |
//|  Draws the PAC channel (EMA 34 of HA high/low + red centre), the |
//|  fast/medium/slow EMAs, bar colours around the PAC, Bill Williams |
//|  fractals and the Buy/Sell arrows of the TradeDirection machine.  |
//|  Signals are marked and alerted on closed bars only.              |
//+------------------------------------------------------------------+
#property copyright "Original: JustUncleL (TradingView). MQL5 port."
#property version   "1.00"
#property description "Scalping PullBack Tool R1.1 (JustUncleL)"
#property indicator_chart_window
#property indicator_buffers 22
#property indicator_plots   10

#property indicator_label1  "High PAC EMA;Low PAC EMA"
#property indicator_type1   DRAW_FILLING
#property indicator_color1  C'60,60,60',C'60,60,60'
#property indicator_label2  "Close PAC EMA"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrRed
#property indicator_width2  2
#property indicator_label3  "fastEMA"
#property indicator_type3   DRAW_LINE
#property indicator_color3  clrLimeGreen
#property indicator_width3  2
#property indicator_label4  "mediumEMA"
#property indicator_type4   DRAW_LINE
#property indicator_color4  clrDodgerBlue
#property indicator_width4  3
#property indicator_label5  "slowEMA"
#property indicator_type5   DRAW_LINE
#property indicator_color5  clrSilver
#property indicator_width5  4
#property indicator_label6  "Open;High;Low;Close"
#property indicator_type6   DRAW_COLOR_CANDLES
#property indicator_color6  clrDodgerBlue,clrRed,clrGray
#property indicator_label7  "Buy"
#property indicator_label8  "Sell"
#property indicator_label9  "Filtered Top Fractals"
#property indicator_label10 "Filtered Bottom Fractals"

#define IND_NAME  "Scalping PullBack Tool"
#define IND_SHORT "SCALPTOOL"

input int  InpHiLoLen     = 34;     // High Low PAC channel length
input int  InpFastEMA     = 89;     // fastEMA length
input int  InpMediumEMA   = 200;    // mediumEMA length
input int  InpSlowEMA     = 600;    // slowEMA length
input bool InpShowFast    = true;   // Show fast EMA
input bool InpShowMedium  = true;   // Show medium EMA
input bool InpShowSlow    = false;  // Show slow EMA
input bool InpShowFractals= true;   // Show fractals
input bool InpIdealFract  = false;  // Show ideal (regular) fractals only
input bool InpBarColor    = true;   // Colour bars around the PAC
input bool InpShowArrows  = true;   // Show Buy/Sell arrows
input int  InpLookback    = 3;      // Pullback lookback for PAC cross check
input bool InpUseHA       = true;   // Use Heikin Ashi candles in the calculations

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


double bPacU[], bPacL[], bPacC[], bFast[], bMed[], bSlow[];
double bCO[], bCH[], bCL[], bCC[], bCClr[];
double bBuy[], bSell[], bTopF[], bBotF[];
double hO[], hH[], hL[], hC[], bTD[], bBelow[], bAbove[];

int OnInit()
  {
   SetIndexBuffer(0, bPacU); SetIndexBuffer(1, bPacL); SetIndexBuffer(2, bPacC);
   SetIndexBuffer(3, bFast); SetIndexBuffer(4, bMed);  SetIndexBuffer(5, bSlow);
   SetIndexBuffer(6, bCO);   SetIndexBuffer(7, bCH);   SetIndexBuffer(8, bCL); SetIndexBuffer(9, bCC);
   SetIndexBuffer(10, bCClr, INDICATOR_COLOR_INDEX);
   SetIndexBuffer(11, bBuy); SetIndexBuffer(12, bSell); SetIndexBuffer(13, bTopF); SetIndexBuffer(14, bBotF);
   SetIndexBuffer(15, hO, INDICATOR_CALCULATIONS); SetIndexBuffer(16, hH, INDICATOR_CALCULATIONS);
   SetIndexBuffer(17, hL, INDICATOR_CALCULATIONS); SetIndexBuffer(18, hC, INDICATOR_CALCULATIONS);
   SetIndexBuffer(19, bTD, INDICATOR_CALCULATIONS); SetIndexBuffer(20, bBelow, INDICATOR_CALCULATIONS);
   SetIndexBuffer(21, bAbove, INDICATOR_CALCULATIONS);
   TVSetArrow(6, 233, clrLime, 3, 15);
   TVSetArrow(7, 234, clrMaroon, 3, -15);
   TVSetArrow(8, 218, clrRed, 1, -10);
   TVSetArrow(9, 217, clrLime, 1, 10);
   for(int p = 0; p < 6; p++) PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   if(!InpShowFast)   PlotIndexSetInteger(2, PLOT_DRAW_TYPE, DRAW_NONE);
   if(!InpShowMedium) PlotIndexSetInteger(3, PLOT_DRAW_TYPE, DRAW_NONE);
   if(!InpShowSlow)   PlotIndexSetInteger(4, PLOT_DRAW_TYPE, DRAW_NONE);
   if(!InpBarColor)   PlotIndexSetInteger(5, PLOT_DRAW_TYPE, DRAW_NONE);
   if(!InpShowArrows) { PlotIndexSetInteger(6, PLOT_DRAW_TYPE, DRAW_NONE); PlotIndexSetInteger(7, PLOT_DRAW_TYPE, DRAW_NONE); }
   if(!InpShowFractals) { PlotIndexSetInteger(8, PLOT_DRAW_TYPE, DRAW_NONE); PlotIndexSetInteger(9, PLOT_DRAW_TYPE, DRAW_NONE); }
   IndicatorSetString(INDICATOR_SHORTNAME, "SCALPTOOL R1.1");
   return INIT_SUCCEEDED;
  }

bool Fractal(const double &high[], const double &low[], int i, bool top)
  {
   if(i < 4) return false;
   if(InpIdealFract)   // isRegularFractal
      return top ? high[i-4] < high[i-3] && high[i-3] < high[i-2] && high[i-2] > high[i-1] && high[i-1] > high[i]
                 : low[i-4] > low[i-3] && low[i-3] > low[i-2] && low[i-2] < low[i-1] && low[i-1] < low[i];
   return top ? high[i-4] < high[i-2] && high[i-3] <= high[i-2] && high[i-2] >= high[i-1] && high[i-2] > high[i]
              : low[i-4] > low[i-2] && low[i-3] >= low[i-2] && low[i-2] <= low[i-1] && low[i-2] < low[i];
  }

int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[],
                const double &open[], const double &high[], const double &low[], const double &close[],
                const long &tick_volume[], const long &volume[], const int &spread[])
  {
   if(rates_total < 10) return 0;
   int start = TVStart(prev_calculated, rates_total, 0);
   for(int i = start; i < rates_total; i++)
     {
      bool seed = i == 0;
      if(InpUseHA) HAStep(i, open, high, low, close, hO, hH, hL, hC);
      else { hO[i] = open[i]; hH[i] = high[i]; hL[i] = low[i]; hC[i] = close[i]; }
      bFast[i] = EmaStep(hC[i], seed ? 0 : bFast[i - 1], InpFastEMA, seed);
      bMed[i]  = EmaStep(hC[i], seed ? 0 : bMed[i - 1], InpMediumEMA, seed);
      bSlow[i] = EmaStep(hC[i], seed ? 0 : bSlow[i - 1], InpSlowEMA, seed);
      bPacC[i] = EmaStep(hC[i], seed ? 0 : bPacC[i - 1], InpHiLoLen, seed);
      bPacL[i] = EmaStep(hL[i], seed ? 0 : bPacL[i - 1], InpHiLoLen, seed);
      bPacU[i] = EmaStep(hH[i], seed ? 0 : bPacU[i - 1], InpHiLoLen, seed);

      //--- bar colours: blue above the PAC, red below, gray inside
      bCO[i] = open[i]; bCH[i] = high[i]; bCL[i] = low[i]; bCC[i] = close[i];
      bCClr[i] = hC[i] > bPacU[i] ? 0 : hC[i] < bPacL[i] ? 1 : 2;

      //--- TradeDirection state machine
      bBelow[i] = hC[i] < bPacC[i] ? i : (seed ? -100000 : bBelow[i - 1]);
      bAbove[i] = hC[i] > bPacC[i] ? i : (seed ? -100000 : bAbove[i - 1]);
      int trend = (bFast[i] > bMed[i] && bPacL[i] > bMed[i]) ? 1 : (bFast[i] < bMed[i] && bPacU[i] < bMed[i]) ? -1 : 0;
      bool exitU = hO[i] < bPacU[i] && hC[i] > bPacU[i] && i - bBelow[i] <= InpLookback;
      bool exitL = hO[i] > bPacL[i] && hC[i] < bPacL[i] && i - bAbove[i] <= InpLookback;
      bool buy = trend == 1 && exitU, sell = trend == -1 && exitL;
      double td = seed ? 0 : bTD[i - 1];
      td = (td == 1 && hC[i] < bPacC[i]) ? 0 : (td == -1 && hC[i] > bPacC[i]) ? 0
           : (td == 0 && buy) ? 1 : (td == 0 && sell) ? -1 : td;
      bTD[i] = td;

      bool closed = i < rates_total - 1;
      double prev = seed ? 0 : bTD[i - 1];
      bBuy[i]  = closed && prev == 0 && td == 1  ? low[i]  : EMPTY_VALUE;
      bSell[i] = closed && prev == 0 && td == -1 ? high[i] : EMPTY_VALUE;

      //--- fractals (marked two bars back, like offset=-2)
      bTopF[i] = EMPTY_VALUE; bBotF[i] = EMPTY_VALUE;
      if(closed && i >= 4)
        {
         bTopF[i - 2] = Fractal(high, low, i, true)  ? high[i - 2] : EMPTY_VALUE;
         bBotF[i - 2] = Fractal(high, low, i, false) ? low[i - 2]  : EMPTY_VALUE;
        }
     }

   if(TVClosedBarIsNew(time, rates_total))
     {
      int k = rates_total - 2;
      if(bBuy[k] != EMPTY_VALUE)  TVNotify("BUY");
      if(bSell[k] != EMPTY_VALUE) TVNotify("SELL");
     }
   return rates_total;
  }
//+------------------------------------------------------------------+


//+------------------------------------------------------------------+
//|                                          DivergenceNoRepaint.mq5 |
//|                                         Muhammad Muqeem Korejo   |
//|                                                                  |
//| Regular and hidden divergences between price and RSI, MACD,      |
//| Stochastic, CCI or Momentum.                                     |
//|                                                                  |
//| No repaint, by construction:                                     |
//| - a swing (pivot) counts only after "Bars to the right" bars     |
//|   have CLOSED after it, and it never changes after that;         |
//| - the signal is put on the bar where the second swing is         |
//|   confirmed (not back on the swing), the same bar an EA or an    |
//|   alert sees it;                                                 |
//| - a divergence, once shown, is never moved or deleted.           |
//|                                                                  |
//| Checks against false divergences:                                |
//| - price swings AND oscillator swings must both exist (within a   |
//|   few bars of each other): no values read from random bars;      |
//| - neither price nor the oscillator may cross the straight line   |
//|   between the two swings;                                        |
//| - the two swings must be between a minimum and maximum distance. |
//+------------------------------------------------------------------+
#property copyright "Muhammad Muqeem Korejo"
#property version   "1.00"
#property description "Regular and hidden divergences: RSI, MACD (histogram or line), Stochastic, CCI, Momentum."
#property description "Swings confirmed on closed bars, signal on the confirmation bar, lines on the oscillator and on the price. No repaint."
#property indicator_separate_window
#property indicator_buffers 5
#property indicator_plots   5
#property indicator_label1  "Oscillator"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrSteelBlue
#property indicator_width1  1
#property indicator_label2  "Regular bullish"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  clrLimeGreen
#property indicator_label3  "Regular bearish"
#property indicator_type3   DRAW_ARROW
#property indicator_color3  clrRed
#property indicator_label4  "Hidden bullish"
#property indicator_type4   DRAW_ARROW
#property indicator_color4  clrMediumSeaGreen
#property indicator_label5  "Hidden bearish"
#property indicator_type5   DRAW_ARROW
#property indicator_color5  clrOrangeRed

enum ENUM_DV_OSC
  {
   DV_RSI      = 0, // RSI
   DV_MACDHIST = 1, // MACD histogram (MACD - signal)
   DV_MACD     = 2, // MACD line
   DV_STOCH    = 3, // Stochastic %K
   DV_CCI      = 4, // CCI
   DV_MOM      = 5  // Momentum
  };
enum ENUM_DV_SRC
  {
   DV_SRC_HL    = 0, // High / low (wicks)
   DV_SRC_CLOSE = 1  // Close
  };

input group "Oscillator"
input ENUM_DV_OSC   InpOsc        = DV_RSI;     // Oscillator
input int           InpPeriod     = 14;         // Period (RSI, Stochastic %K, CCI, Momentum)
input int           InpFast       = 12;         // MACD fast EMA
input int           InpSlow       = 26;         // MACD slow EMA
input int           InpSignal     = 9;          // MACD signal / Stochastic slowing
input group "Swings"
input ENUM_DV_SRC   InpSource     = DV_SRC_HL;  // Price swings from
input int           InpLeft       = 5;          // Bars to the left of a swing
input int           InpRight      = 3;          // Bars to the right (confirmation delay)
input int           InpMinDist    = 5;          // Minimum bars between the two swings
input int           InpMaxDist    = 60;         // Maximum bars between the two swings
input int           InpAlign      = 2;          // Max bars between a price swing and its oscillator swing
input int           InpPrevSwings = 5;          // Earlier swings to compare with
input group "Divergences"
input bool          InpRegular    = true;       // Regular divergences (reversal)
input bool          InpHidden     = false;      // Hidden divergences (continuation)
input bool          InpZones      = false;      // RSI / Stochastic only: bearish above 50, bullish below 50
input int           InpBars       = 3000;       // Bars to calculate
input group "Drawing"
input bool          InpPriceLines = true;       // Lines on the price chart too
input bool          InpPriceMarks = true;       // Arrow on the price chart at the confirmation bar
input color         InpColBull    = clrLimeGreen;  // Bullish colour
input color         InpColBear    = clrRed;        // Bearish colour
input group "Alerts"
input bool          InpAlert      = false;      // Pop-up alert
input bool          InpPush       = false;      // Push notification

double bOsc[], bRB[], bRS[], bHB[], bHS[];
int    g_h = INVALID_HANDLE;
string g_pfx = "";
bool   g_draw = true;
int    g_lastDone = -1;        // last closed bar already examined

//--- confirmed swings: bar index (chart, oldest = 0), price, oscillator value and bar
struct Swing
  {
   int               bar;
   double            price;
   int               obar;
   double            oval;
  };
Swing g_hi[], g_lo[];

int OnInit()
  {
   if(InpLeft < 1 || InpRight < 1 || InpMinDist < 1 || InpMaxDist <= InpMinDist || InpAlign < 0 || InpPrevSwings < 1)
     {
      Print("Divergence: check the swing inputs (left/right >= 1, max distance > min distance)");
      return INIT_PARAMETERS_INCORRECT;
     }
   SetIndexBuffer(0, bOsc, INDICATOR_DATA);
   SetIndexBuffer(1, bRB, INDICATOR_DATA);
   SetIndexBuffer(2, bRS, INDICATOR_DATA);
   SetIndexBuffer(3, bHB, INDICATOR_DATA);
   SetIndexBuffer(4, bHS, INDICATOR_DATA);
   ArraySetAsSeries(bOsc, false);
   ArraySetAsSeries(bRB, false);
   ArraySetAsSeries(bRS, false);
   ArraySetAsSeries(bHB, false);
   ArraySetAsSeries(bHS, false);
   for(int p = 0; p < 5; p++)
      PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   //--- histogram and line both use one buffer, so changing between them is safe
   PlotIndexSetInteger(0, PLOT_DRAW_TYPE, InpOsc == DV_MACDHIST ? DRAW_HISTOGRAM : DRAW_LINE);
   PlotIndexSetInteger(1, PLOT_ARROW, 233);
   PlotIndexSetInteger(2, PLOT_ARROW, 234);
   PlotIndexSetInteger(3, PLOT_ARROW, 233);
   PlotIndexSetInteger(4, PLOT_ARROW, 234);
   PlotIndexSetInteger(1, PLOT_ARROW_SHIFT, 10);
   PlotIndexSetInteger(2, PLOT_ARROW_SHIFT, -10);
   PlotIndexSetInteger(3, PLOT_ARROW_SHIFT, 10);
   PlotIndexSetInteger(4, PLOT_ARROW_SHIFT, -10);
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, InpColBull);
   PlotIndexSetInteger(2, PLOT_LINE_COLOR, InpColBear);
   PlotIndexSetInteger(3, PLOT_LINE_COLOR, InpColBull);
   PlotIndexSetInteger(4, PLOT_LINE_COLOR, InpColBear);
   for(int p = 0; p < 5; p++)
      PlotIndexSetInteger(p, PLOT_DRAW_BEGIN, InpLeft + InpRight + 30);
   //--- the signal buffers are for EAs (iCustom); hidden from the window header and the Data Window
   for(int p = 1; p < 5; p++)
      PlotIndexSetInteger(p, PLOT_SHOW_DATA, false);

   string nm;
   switch(InpOsc)
     {
      case DV_RSI:
         g_h = iRSI(_Symbol, _Period, InpPeriod, PRICE_CLOSE);
         nm = "RSI(" + IntegerToString(InpPeriod) + ")";
         IndicatorSetInteger(INDICATOR_LEVELS, 3);
         IndicatorSetDouble(INDICATOR_LEVELVALUE, 0, 30);
         IndicatorSetDouble(INDICATOR_LEVELVALUE, 1, 50);
         IndicatorSetDouble(INDICATOR_LEVELVALUE, 2, 70);
         break;
      case DV_MACDHIST:
      case DV_MACD:
         g_h = iMACD(_Symbol, _Period, InpFast, InpSlow, InpSignal, PRICE_CLOSE);
         nm = (InpOsc == DV_MACD ? "MACD line(" : "MACD histogram(") + IntegerToString(InpFast) + "," + IntegerToString(InpSlow) + "," + IntegerToString(InpSignal) + ")";
         IndicatorSetInteger(INDICATOR_LEVELS, 1);
         IndicatorSetDouble(INDICATOR_LEVELVALUE, 0, 0);
         break;
      case DV_STOCH:
         g_h = iStochastic(_Symbol, _Period, InpPeriod, 3, InpSignal, MODE_SMA, STO_LOWHIGH);
         nm = "Stochastic(" + IntegerToString(InpPeriod) + ",3," + IntegerToString(InpSignal) + ")";
         IndicatorSetInteger(INDICATOR_LEVELS, 3);
         IndicatorSetDouble(INDICATOR_LEVELVALUE, 0, 20);
         IndicatorSetDouble(INDICATOR_LEVELVALUE, 1, 50);
         IndicatorSetDouble(INDICATOR_LEVELVALUE, 2, 80);
         break;
      case DV_CCI:
         g_h = iCCI(_Symbol, _Period, InpPeriod, PRICE_TYPICAL);
         nm = "CCI(" + IntegerToString(InpPeriod) + ")";
         IndicatorSetInteger(INDICATOR_LEVELS, 3);
         IndicatorSetDouble(INDICATOR_LEVELVALUE, 0, -100);
         IndicatorSetDouble(INDICATOR_LEVELVALUE, 1, 0);
         IndicatorSetDouble(INDICATOR_LEVELVALUE, 2, 100);
         break;
      default:
         g_h = iMomentum(_Symbol, _Period, InpPeriod, PRICE_CLOSE);
         nm = "Momentum(" + IntegerToString(InpPeriod) + ")";
         IndicatorSetInteger(INDICATOR_LEVELS, 1);
         IndicatorSetDouble(INDICATOR_LEVELVALUE, 0, 100);
     }
   if(g_h == INVALID_HANDLE)
     {
      Print("Divergence: the oscillator could not be created, error ", GetLastError());
      return INIT_FAILED;
     }
   IndicatorSetString(INDICATOR_SHORTNAME, "Divergence " + nm);
   PlotIndexSetString(0, PLOT_LABEL, nm);
   IndicatorSetInteger(INDICATOR_DIGITS, (InpOsc == DV_MACD || InpOsc == DV_MACDHIST) ? _Digits + 1 : 2);
   g_pfx = "DVNR_" + IntegerToString(InpOsc) + "_" + IntegerToString((long)ChartID() % 100000) + "_" + IntegerToString(GetTickCount() % 100000) + "_";
   g_draw = !(MQLInfoInteger(MQL_TESTER) && !MQLInfoInteger(MQL_VISUAL_MODE));
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, g_pfx);
   if(g_h != INVALID_HANDLE)
      IndicatorRelease(g_h);
  }

//+------------------------------------------------------------------+
//| Oscillator values for bars [from, to] into bOsc                   |
//+------------------------------------------------------------------+
bool LoadOsc(const int rates_total, const int from)
  {
   int count = rates_total - from;
   if(count <= 0)
      return true;
   double a[];
   ArraySetAsSeries(a, false);
   if(CopyBuffer(g_h, 0, 0, count, a) != count)
      return false;
   if(InpOsc == DV_MACDHIST)
     {
      double s[];
      ArraySetAsSeries(s, false);
      if(CopyBuffer(g_h, 1, 0, count, s) != count)
         return false;
      for(int i = 0; i < count; i++)
         a[i] = (a[i] == EMPTY_VALUE || s[i] == EMPTY_VALUE) ? EMPTY_VALUE : a[i] - s[i];
     }
   for(int i = 0; i < count; i++)
      bOsc[from + i] = a[i];
   return true;
  }

//--- price used for swings
double PHi(const int i, const double &high[], const double &close[]) { return InpSource == DV_SRC_HL ? high[i] : close[i]; }
double PLo(const int i, const double &low[], const double &close[])  { return InpSource == DV_SRC_HL ? low[i] : close[i]; }

//--- pivot test: strictly above the left bars, not below the right bars (ties go to the earlier bar)
bool IsPivot(const double &v[], const int p, const bool high, const int first)
  {
   if(p - InpLeft < first)
      return false;
   double x = v[p];
   if(x == EMPTY_VALUE)
      return false;
   for(int i = 1; i <= InpLeft; i++)
     {
      double y = v[p - i];
      if(y == EMPTY_VALUE || (high ? y >= x : y <= x))
         return false;
     }
   for(int i = 1; i <= InpRight; i++)
     {
      double y = v[p + i];
      if(y == EMPTY_VALUE || (high ? y > x : y < x))
         return false;
     }
   return true;
  }

//--- the oscillator swing that belongs to the price swing at bar p (nearest within InpAlign)
//--- only bars that are already confirmed (<= c - InpRight) can be used
bool OscSwing(const int p, const bool high, const int c, const int first, int &ob, double &ov)
  {
   for(int d = 0; d <= InpAlign; d++)
      for(int s = -1; s <= 1; s += 2)
        {
         int q = p + s * d;
         if(q < first || q > c - InpRight)
            continue;
         if(IsPivot(bOsc, q, high, first))
           {
            ob = q;
            ov = bOsc[q];
            return true;
           }
         if(d == 0)
            break;
        }
   return false;
  }

//--- price and oscillator stay on one side of the straight line between the two swings
bool LineClear(const double &price[], const int b1, const double p1, const int b2, const double p2, const bool high)
  {
   for(int i = b1 + 1; i < b2; i++)
     {
      double line = p1 + (p2 - p1) * (i - b1) / (double)(b2 - b1);
      if(high ? price[i] > line : price[i] < line)
         return false;
     }
   return true;
  }
bool OscClear(const int b1, const double v1, const int b2, const double v2, const bool high)
  {
   for(int i = b1 + 1; i < b2; i++)
     {
      if(bOsc[i] == EMPTY_VALUE)
         return false;
      double line = v1 + (v2 - v1) * (i - b1) / (double)(b2 - b1);
      if(high ? bOsc[i] > line : bOsc[i] < line)
         return false;
     }
   return true;
  }

void Notify(const string text)
  {
   if(InpAlert)
      Alert(text);
   if(InpPush)
      SendNotification(text);
  }

void DrawDiv(const int kind, const Swing &a, const Swing &b, const int c, const datetime &time[], const double &high[], const double &low[], const bool bull)
  {
   if(!g_draw)
      return;
   color col = bull ? InpColBull : InpColBear;
   bool hidden = kind >= 2;
   int win = ChildWindow();
   string id = g_pfx + IntegerToString((long)time[c]) + "_" + IntegerToString(kind);
   if(win > 0 && ObjectCreate(0, id + "o", OBJ_TREND, win, time[a.obar], a.oval, time[b.obar], b.oval))
      StyleLine(id + "o", col, hidden);
   if(InpPriceLines && ObjectCreate(0, id + "p", OBJ_TREND, 0, time[a.bar], a.price, time[b.bar], b.price))
      StyleLine(id + "p", col, hidden);
   if(InpPriceMarks && ObjectCreate(0, id + "m", OBJ_ARROW, 0, time[c], bull ? low[c] : high[c]))
     {
      ObjectSetInteger(0, id + "m", OBJPROP_ARROWCODE, bull ? 233 : 234);
      ObjectSetInteger(0, id + "m", OBJPROP_ANCHOR, bull ? ANCHOR_TOP : ANCHOR_BOTTOM);
      ObjectSetInteger(0, id + "m", OBJPROP_COLOR, col);
      ObjectSetInteger(0, id + "m", OBJPROP_WIDTH, 1);
      ObjectSetInteger(0, id + "m", OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, id + "m", OBJPROP_HIDDEN, true);
      ObjectSetString(0, id + "m", OBJPROP_TOOLTIP, KindName(kind) + " divergence, confirmed on this bar");
     }
  }
void StyleLine(const string nm, const color col, const bool hidden)
  {
   ObjectSetInteger(0, nm, OBJPROP_COLOR, col);
   ObjectSetInteger(0, nm, OBJPROP_STYLE, hidden ? STYLE_DOT : STYLE_SOLID);
   ObjectSetInteger(0, nm, OBJPROP_WIDTH, hidden ? 1 : 2);
   ObjectSetInteger(0, nm, OBJPROP_RAY_RIGHT, false);
   ObjectSetInteger(0, nm, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, nm, OBJPROP_HIDDEN, true);
  }
int ChildWindow()
  {
   static int w = -1;
   if(w <= 0)
      w = ChartWindowFind();
   return w;
  }
string KindName(const int k)
  {
   switch(k)
     {
      case 0: return "Regular bullish";
      case 1: return "Regular bearish";
      case 2: return "Hidden bullish";
     }
   return "Hidden bearish";
  }
bool ZoneOk(const bool bull, const double v)
  {
   if(!InpZones || !(InpOsc == DV_RSI || InpOsc == DV_STOCH))
      return true;
   return bull ? v < 50.0 : v > 50.0;
  }

//+------------------------------------------------------------------+
//| Examines the CLOSED bar c: a swing at c - InpRight is confirmed   |
//+------------------------------------------------------------------+
void Examine(const int c, const int first, const datetime &time[], const double &high[], const double &low[], const double &close[], const bool live)
  {
   int p = c - InpRight;
   if(p < first)
      return;
   for(int side = 0; side < 2; side++)
     {
      bool hi = side == 0;
      //--- price swing test on the chosen source
      bool piv;
      if(InpSource == DV_SRC_CLOSE)
         piv = IsPivot(close, p, hi, first);
      else
         if(hi)
            piv = IsPivot(high, p, true, first);
         else
            piv = IsPivot(low, p, false, first);
      if(!piv)
         continue;
      Swing s;
      s.bar = p;
      s.price = hi ? PHi(p, high, close) : PLo(p, low, close);
      if(!OscSwing(p, hi, c, first, s.obar, s.oval))
         continue;                                   // no matching oscillator swing: no divergence possible
      //--- compare with earlier swings of the same side, newest first; one divergence per kind
      bool foundReg = false, foundHid = false;
      int n = hi ? ArraySize(g_hi) : ArraySize(g_lo);
      int used = 0;
      for(int j = n - 1; j >= 0 && used < InpPrevSwings; j--)
        {
         Swing a = hi ? g_hi[j] : g_lo[j];
         int dist = p - a.bar;
         if(dist < InpMinDist)
            continue;
         if(dist > InpMaxDist)
            break;
         used++;
         if(a.obar >= s.obar)
            continue;
         bool regular = hi ? (s.price > a.price && s.oval < a.oval) : (s.price < a.price && s.oval > a.oval);
         bool hidden  = hi ? (s.price < a.price && s.oval > a.oval) : (s.price > a.price && s.oval < a.oval);
         if(!(regular && InpRegular && !foundReg) && !(hidden && InpHidden && !foundHid))
            continue;
         bool clear;
         if(InpSource == DV_SRC_CLOSE)
            clear = LineClear(close, a.bar, a.price, s.bar, s.price, hi);
         else
            if(hi)
               clear = LineClear(high, a.bar, a.price, s.bar, s.price, true);
            else
               clear = LineClear(low, a.bar, a.price, s.bar, s.price, false);
         clear = clear && OscClear(a.obar, a.oval, s.obar, s.oval, hi);
         if(!clear || !ZoneOk(!hi, a.oval))
            continue;
         int kind = regular ? (hi ? 1 : 0) : (hi ? 3 : 2);
         if(regular) foundReg = true;
         else foundHid = true;
         double mark = bOsc[c];
         switch(kind)
           {
            case 0: bRB[c] = mark; break;
            case 1: bRS[c] = mark; break;
            case 2: bHB[c] = mark; break;
            default: bHS[c] = mark;
           }
         DrawDiv(kind, a, s, c, time, high, low, !hi);
         if(live)
            Notify(StringFormat("Divergence %s %s: %s on %s", _Symbol, EnumToString((ENUM_TIMEFRAMES)_Period), KindName(kind),
                                TimeToString(time[c], TIME_DATE | TIME_MINUTES)));
         if((foundReg || !InpRegular) && (foundHid || !InpHidden))
            break;
        }
      //--- store the swing for later comparisons
      if(hi)
        {
         int m = ArraySize(g_hi);
         ArrayResize(g_hi, m + 1, 256);
         g_hi[m] = s;
        }
      else
        {
         int m = ArraySize(g_lo);
         ArrayResize(g_lo, m + 1, 256);
         g_lo[m] = s;
        }
     }
  }

//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[], const double &open[],
                const double &high[], const double &low[], const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   ArraySetAsSeries(time, false);
   ArraySetAsSeries(high, false);
   ArraySetAsSeries(low, false);
   ArraySetAsSeries(close, false);
   if(rates_total < InpLeft + InpRight + 50)
      return 0;
   if(BarsCalculated(g_h) < rates_total)
      return 0;                                      // the oscillator is not ready yet
   int first = MathMax(0, rates_total - InpBars);
   int from = prev_calculated == 0 ? 0 : prev_calculated - 1;
   if(prev_calculated == 0)
     {
      ArrayInitialize(bRB, EMPTY_VALUE);
      ArrayInitialize(bRS, EMPTY_VALUE);
      ArrayInitialize(bHB, EMPTY_VALUE);
      ArrayInitialize(bHS, EMPTY_VALUE);
      ArrayResize(g_hi, 0);
      ArrayResize(g_lo, 0);
      g_lastDone = first + InpLeft + 30 - 1;        // the oscillator needs a few bars to settle
      ObjectsDeleteAll(0, g_pfx);
     }
   if(!LoadOsc(rates_total, from))
      return prev_calculated;
   for(int i = MathMax(from, 0); i < rates_total; i++)
      if(i > g_lastDone)
        {
         bRB[i] = EMPTY_VALUE;
         bRS[i] = EMPTY_VALUE;
         bHB[i] = EMPTY_VALUE;
         bHS[i] = EMPTY_VALUE;
        }
   //--- every closed bar is examined exactly once; the open bar never is
   for(int c = g_lastDone + 1; c <= rates_total - 2; c++)
     {
      Examine(c, first + 30, time, high, low, close, prev_calculated > 0 && c == rates_total - 2);
      g_lastDone = c;
     }
   return rates_total;
  }
//+------------------------------------------------------------------+

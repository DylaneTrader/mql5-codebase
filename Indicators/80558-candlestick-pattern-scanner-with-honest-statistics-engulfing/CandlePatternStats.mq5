//+------------------------------------------------------------------+
//|                                           CandlePatternStats.mq5 |
//|                                         Muhammad Muqeem Korejo   |
//|                                                                  |
//| Candlestick patterns with exact rules, context filters and an    |
//| honest statistics table for the chart they are on.               |
//|                                                                  |
//| Patterns (each can be switched off): engulfing, pin bar, harami, |
//| morning / evening star, tweezer, piercing line / dark cloud      |
//| cover, three soldiers / three crows - bullish and bearish.       |
//|                                                                  |
//| Context filters against clutter: trend (reversal patterns only   |
//| after a move against them), swing extreme, minimum candle size.  |
//|                                                                  |
//| Statistics: for every pattern, how often price reached +X ATR    |
//| before -X ATR within N bars, next to the same test from EVERY    |
//| bar of the chart (the base rate). Only finished outcomes count.  |
//|                                                                  |
//| No repaint: a pattern is decided when its last candle has        |
//| closed, it is marked on that candle and never moved or removed.  |
//+------------------------------------------------------------------+
#property copyright "Muhammad Muqeem Korejo"
#property version   "1.00"
#property description "Candlestick patterns with exact rules (engulfing, pin bar, harami, stars, tweezers, piercing / dark cloud, soldiers / crows)."
#property description "Trend, swing and size filters, statistics against the base rate of the chart. Closed candles only, no repaint, buffers for EAs."
#property indicator_chart_window
#property indicator_buffers 4
#property indicator_plots   4
#property indicator_label1  "Bullish pattern"
#property indicator_type1   DRAW_ARROW
#property indicator_color1  clrLimeGreen
#property indicator_width1  1
#property indicator_label2  "Bearish pattern"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  clrRed
#property indicator_width2  1
#property indicator_label3  "Bullish pattern id"
#property indicator_type3   DRAW_NONE
#property indicator_label4  "Bearish pattern id"
#property indicator_type4   DRAW_NONE

#define CP_N 7
enum { P_ENGULF = 0, P_PIN, P_HARAMI, P_STAR, P_TWEEZER, P_PIERCE, P_THREE };

input group "Patterns"
input bool   InpEngulf   = true;   // Engulfing
input bool   InpPin      = true;   // Pin bar (hammer / shooting star)
input bool   InpHarami   = true;   // Harami
input bool   InpStar     = true;   // Morning / evening star
input bool   InpTweezer  = true;   // Tweezer bottom / top
input bool   InpPierce   = true;   // Piercing line / dark cloud cover
input bool   InpThree    = true;   // Three white soldiers / three black crows
input group "Rules"
input int    InpBodyAvg  = 14;     // Average body: EMA length
input double InpPinTail  = 66.0;   // Pin bar: tail at least % of the candle range
input double InpTweezTol = 5.0;    // Tweezer: highs / lows within % of the average body
input group "Context filters"
input bool   InpTrend    = true;   // Trend: bullish only below the SMA, bearish only above it
input int    InpTrendLen = 50;     // Trend SMA length
input bool   InpSwing    = true;   // Swing: the pattern makes the lowest low / highest high of the last N bars
input int    InpSwingLen = 10;     // Swing bars
input double InpMinSize  = 0.5;    // Minimum candle range in ATR (0 = off)
input int    InpAtrLen   = 14;     // ATR length
input group "Statistics"
input bool   InpStats    = true;   // Statistics table
input double InpStatAtr  = 1.0;    // Target and stop distance (ATR)
input int    InpStatBars = 5;      // Bars allowed for the outcome
input int    InpBars     = 5000;   // Bars to calculate
input group "Drawing"
input bool   InpLabels   = true;   // Short name next to each mark
input int    InpFont     = 8;      // Font size
input color  InpTableCol = clrDimGray; // Table text colour
input group "Alerts"
input bool   InpAlert    = false;  // Pop-up alert on a new pattern
input bool   InpPush     = false;  // Push notification too

double bBull[], bBear[], bBullId[], bBearId[];
double g_atr[], g_body[], g_sma[];  // own calculations (not buffers)
bool   g_on[CP_N];
string g_name[CP_N]  = {"Engulfing", "Pin bar", "Harami", "Star", "Tweezer", "Piercing / dark cloud", "Soldiers / crows"};
string g_short[CP_N] = {"Eng", "Pin", "Har", "Star", "Twz", "Pier", "3S"};
string g_tab[CP_N]   = {"Engulfing", "Pin bar", "Harami", "Star", "Tweezer", "Pierce/Cloud", "3 Sold/Crow"};
//--- statistics: [pattern][side 0 bull / 1 bear] and the base rate per side
int    g_n[CP_N][2], g_hit[CP_N][2];
int    g_baseN[2], g_baseHit[2];
int    g_lastDone = -1;     // last closed bar examined
int    g_first = 0;
string g_pfx = "CPS_";
bool   g_draw = true;
//--- patterns waiting for their outcome: bar index and side
int    g_pendBar[], g_pendPat[], g_pendSide[];

int OnInit()
  {
   if(InpBodyAvg < 1 || InpTrendLen < 2 || InpSwingLen < 2 || InpAtrLen < 1 || InpStatBars < 1 || InpStatAtr <= 0)
     {
      Print("Candle Pattern Stats: check the lengths (all >= 1) and the statistics distance (> 0)");
      return INIT_PARAMETERS_INCORRECT;
     }
   SetIndexBuffer(0, bBull, INDICATOR_DATA);
   SetIndexBuffer(1, bBear, INDICATOR_DATA);
   SetIndexBuffer(2, bBullId, INDICATOR_DATA);
   SetIndexBuffer(3, bBearId, INDICATOR_DATA);
   ArraySetAsSeries(bBull, false);
   ArraySetAsSeries(bBear, false);
   ArraySetAsSeries(bBullId, false);
   ArraySetAsSeries(bBearId, false);
   for(int p = 0; p < 4; p++)
      PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetInteger(0, PLOT_ARROW, 233);
   PlotIndexSetInteger(1, PLOT_ARROW, 234);
   PlotIndexSetInteger(0, PLOT_ARROW_SHIFT, 12);
   PlotIndexSetInteger(1, PLOT_ARROW_SHIFT, -12);
   bool on[CP_N] = {false};
   on[P_ENGULF] = InpEngulf;
   on[P_PIN] = InpPin;
   on[P_HARAMI] = InpHarami;
   on[P_STAR] = InpStar;
   on[P_TWEEZER] = InpTweezer;
   on[P_PIERCE] = InpPierce;
   on[P_THREE] = InpThree;
   for(int i = 0; i < CP_N; i++)
      g_on[i] = on[i];
   IndicatorSetString(INDICATOR_SHORTNAME, "Candle Pattern Stats");
   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);
   g_draw = !(MQLInfoInteger(MQL_TESTER) && !MQLInfoInteger(MQL_VISUAL_MODE));
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, g_pfx);
  }

//+------------------------------------------------------------------+
//| Own ATR (simple average of the true range), body EMA and SMA     |
//| for bar i, from bars up to i only                                 |
//+------------------------------------------------------------------+
void Base(const int i, const double &open[], const double &high[], const double &low[], const double &close[])
  {
   double body = MathAbs(close[i] - open[i]);
   if(i < InpAtrLen)
      g_atr[i] = EMPTY_VALUE;
   else
     {
      double s = 0;
      for(int k = i - InpAtrLen + 1; k <= i; k++)
         s += MathMax(high[k], close[k - 1]) - MathMin(low[k], close[k - 1]);
      g_atr[i] = s / InpAtrLen;
     }
   double a = 2.0 / (InpBodyAvg + 1.0);
   g_body[i] = i == 0 ? body : g_body[i - 1] + a * (body - g_body[i - 1]);
   if(i < InpTrendLen - 1)
      g_sma[i] = EMPTY_VALUE;
   else
     {
      double s = 0;
      for(int k = i - InpTrendLen + 1; k <= i; k++)
         s += close[k];
      g_sma[i] = s / InpTrendLen;
     }
  }

//--- candle helpers
bool   Bull(const int i, const double &o[], const double &c[]) { return c[i] > o[i]; }
bool   Bear(const int i, const double &o[], const double &c[]) { return c[i] < o[i]; }
double Body(const int i, const double &o[], const double &c[]) { return MathAbs(c[i] - o[i]); }
bool   LongBody(const int i, const double &o[], const double &c[])  { return Body(i, o, c) > g_body[i]; }
bool   ShortBody(const int i, const double &o[], const double &c[]) { return Body(i, o, c) < g_body[i]; }

//+------------------------------------------------------------------+
//| Pattern test on the closed bar i. side 0 = bullish, 1 = bearish  |
//+------------------------------------------------------------------+
bool Pattern(const int p, const int side, const int i, const double &o[], const double &h[], const double &l[], const double &c[])
  {
   bool bu = side == 0;
   switch(p)
     {
      case P_ENGULF:   // the body covers the previous, smaller body of the other colour
        {
         if(i < 1) return false;
         if(bu)
            return Bear(i - 1, o, c) && Bull(i, o, c) && c[i] >= o[i - 1] && o[i] <= c[i - 1] && Body(i, o, c) > Body(i - 1, o, c) && LongBody(i, o, c);
         return Bull(i - 1, o, c) && Bear(i, o, c) && c[i] <= o[i - 1] && o[i] >= c[i - 1] && Body(i, o, c) > Body(i - 1, o, c) && LongBody(i, o, c);
        }
      case P_PIN:      // long tail, body in the opposite third of the candle
        {
         double rng = h[i] - l[i];
         if(rng <= 0) return false;
         double top = MathMax(o[i], c[i]), bot = MathMin(o[i], c[i]);
         if(bu)
            return (bot - l[i]) >= rng * InpPinTail / 100.0 && bot >= l[i] + rng * 2.0 / 3.0;
         return (h[i] - top) >= rng * InpPinTail / 100.0 && top <= l[i] + rng / 3.0;
        }
      case P_HARAMI:   // a small body inside the previous long body of the other colour
        {
         if(i < 1) return false;
         double pt = MathMax(o[i - 1], c[i - 1]), pb = MathMin(o[i - 1], c[i - 1]);
         double t = MathMax(o[i], c[i]), b = MathMin(o[i], c[i]);
         bool inside = t <= pt && b >= pb && ShortBody(i, o, c) && LongBody(i - 1, o, c);
         return bu ? (inside && Bear(i - 1, o, c) && Bull(i, o, c)) : (inside && Bull(i - 1, o, c) && Bear(i, o, c));
        }
      case P_STAR:     // long candle, small body, long candle the other way closing past the middle of the first
        {
         if(i < 2) return false;
         double mid = (o[i - 2] + c[i - 2]) / 2.0;
         bool small = Body(i - 1, o, c) < g_body[i - 1] * 0.5;
         if(bu)
            return Bear(i - 2, o, c) && LongBody(i - 2, o, c) && small && Bull(i, o, c) && LongBody(i, o, c) && c[i] > mid;
         return Bull(i - 2, o, c) && LongBody(i - 2, o, c) && small && Bear(i, o, c) && LongBody(i, o, c) && c[i] < mid;
        }
      case P_TWEEZER:  // two candles of different colour with (almost) the same low / high
        {
         if(i < 1) return false;
         double tol = g_body[i] * InpTweezTol / 100.0;
         if(bu)
            return Bear(i - 1, o, c) && LongBody(i - 1, o, c) && Bull(i, o, c) && MathAbs(l[i] - l[i - 1]) <= tol;
         return Bull(i - 1, o, c) && LongBody(i - 1, o, c) && Bear(i, o, c) && MathAbs(h[i] - h[i - 1]) <= tol;
        }
      case P_PIERCE:   // opens beyond the previous close, closes past the middle of the previous body but not past its open
        {
         if(i < 1) return false;
         double mid = (o[i - 1] + c[i - 1]) / 2.0;
         if(bu)
            return Bear(i - 1, o, c) && LongBody(i - 1, o, c) && Bull(i, o, c) && o[i] <= c[i - 1] && c[i] > mid && c[i] < o[i - 1];
         return Bull(i - 1, o, c) && LongBody(i - 1, o, c) && Bear(i, o, c) && o[i] >= c[i - 1] && c[i] < mid && c[i] > o[i - 1];
        }
      case P_THREE:    // three long candles of one colour, each closing further, each opening inside the previous body
        {
         if(i < 2) return false;
         for(int k = i - 2; k <= i; k++)
           {
            if(!LongBody(k, o, c)) return false;
            if(bu ? !Bull(k, o, c) : !Bear(k, o, c)) return false;
           }
         if(bu)
            return c[i] > c[i - 1] && c[i - 1] > c[i - 2] && o[i] >= o[i - 1] && o[i] <= c[i - 1] && o[i - 1] >= o[i - 2] && o[i - 1] <= c[i - 2];
         return c[i] < c[i - 1] && c[i - 1] < c[i - 2] && o[i] <= o[i - 1] && o[i] >= c[i - 1] && o[i - 1] <= o[i - 2] && o[i - 1] >= c[i - 2];
        }
     }
   return false;
  }

//--- context filters on the closed bar i
bool Context(const int p, const int side, const int i, const double &h[], const double &l[], const double &c[])
  {
   bool bu = side == 0;
   if(InpMinSize > 0 && (g_atr[i] == EMPTY_VALUE || h[i] - l[i] < InpMinSize * g_atr[i]))
      return false;
   //--- soldiers / crows are continuation patterns: the trend filter goes the other way for them
   if(InpTrend)
     {
      if(g_sma[i] == EMPTY_VALUE)
         return false;
      bool cont = p == P_THREE;
      bool below = c[i] < g_sma[i];
      if(bu && (cont ? below : !below))
         return false;
      if(!bu && (cont ? !below : below))
         return false;
     }
   if(InpSwing && p != P_THREE)
     {
      if(i < InpSwingLen)
         return false;
      //--- the pattern (its last 1 - 3 candles) holds the lowest low / highest high of the last N bars
      int span = (p == P_STAR) ? 3 : ((p == P_ENGULF || p == P_HARAMI || p == P_TWEEZER || p == P_PIERCE) ? 2 : 1);
      double ext = bu ? DBL_MAX : -DBL_MAX;
      for(int k = i - span + 1; k <= i; k++)
         ext = bu ? MathMin(ext, l[k]) : MathMax(ext, h[k]);
      for(int k = i - InpSwingLen + 1; k <= i - span; k++)
         if(bu ? l[k] < ext : h[k] > ext)
            return false;
     }
   return true;
  }

//--- outcome of a trade started at the close of bar s in direction side: +1 hit, 0 miss, -1 not finished yet
int Outcome(const int s, const int side, const int lastClosed, const double &h[], const double &l[], const double &c[])
  {
   if(g_atr[s] == EMPTY_VALUE)
      return 0;
   double d = InpStatAtr * g_atr[s];
   double tgt = side == 0 ? c[s] + d : c[s] - d;
   double stp = side == 0 ? c[s] - d : c[s] + d;
   for(int k = s + 1; k <= s + InpStatBars; k++)
     {
      if(k > lastClosed)
         return -1;
      bool win = side == 0 ? h[k] >= tgt : l[k] <= tgt;
      bool loss = side == 0 ? l[k] <= stp : h[k] >= stp;
      if(loss)
         return 0;          // both in one candle: counted as a loss (the order inside the candle is unknown)
      if(win)
         return 1;
     }
   return 0;
  }

void Notify(const string text)
  {
   if(InpAlert)
      Alert(text);
   if(InpPush)
      SendNotification(text);
  }

void Mark(const int i, const int side, const int p, const datetime &time[], const double &h[], const double &l[])
  {
   if(!g_draw || !InpLabels)
      return;
   string nm = g_pfx + IntegerToString((long)time[i]) + "_" + IntegerToString(side);
   //--- the name sits a little beyond the arrow, so they do not cover each other
   double off = g_atr[i] != EMPTY_VALUE ? 0.6 * g_atr[i] : 0.0;
   if(ObjectCreate(0, nm, OBJ_TEXT, 0, time[i], side == 0 ? l[i] - off : h[i] + off))
     {
      ObjectSetString(0, nm, OBJPROP_TEXT, (p == P_THREE && side == 1) ? "3C" : g_short[p]);
      ObjectSetInteger(0, nm, OBJPROP_ANCHOR, side == 0 ? ANCHOR_UPPER : ANCHOR_LOWER);
      ObjectSetInteger(0, nm, OBJPROP_COLOR, side == 0 ? clrForestGreen : clrFireBrick);
      ObjectSetInteger(0, nm, OBJPROP_FONTSIZE, InpFont);
      ObjectSetInteger(0, nm, OBJPROP_YDISTANCE, 0);
      ObjectSetInteger(0, nm, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, nm, OBJPROP_HIDDEN, true);
      ObjectSetString(0, nm, OBJPROP_TOOLTIP, g_name[p] + (side == 0 ? " (bullish)" : " (bearish)"));
     }
  }

//+------------------------------------------------------------------+
//| The closed bar i: patterns, marks, outcomes that finish now       |
//+------------------------------------------------------------------+
void Examine(const int i, const datetime &time[], const double &o[], const double &h[], const double &l[], const double &c[], const bool live)
  {
   bBull[i] = EMPTY_VALUE;
   bBear[i] = EMPTY_VALUE;
   bBullId[i] = EMPTY_VALUE;
   bBearId[i] = EMPTY_VALUE;
   if(i >= g_first)
     {
      for(int side = 0; side < 2; side++)
        {
         for(int p = 0; p < CP_N; p++)
           {
            if(!g_on[p] || !Pattern(p, side, i, o, h, l, c) || !Context(p, side, i, h, l, c))
               continue;
            if(side == 0)
              {
               bBull[i] = l[i];
               bBullId[i] = p + 1;
              }
            else
              {
               bBear[i] = h[i];
               bBearId[i] = p + 1;
              }
            Mark(i, side, p, time, h, l);
            //--- every pattern found on this candle waits for its outcome
            int m = ArraySize(g_pendBar);
            ArrayResize(g_pendBar, m + 1, 256);
            ArrayResize(g_pendPat, m + 1, 256);
            ArrayResize(g_pendSide, m + 1, 256);
            g_pendBar[m] = i;
            g_pendPat[m] = p;
            g_pendSide[m] = side;
            if(live)
               Notify(StringFormat("Candle Pattern Stats %s %s: %s %s", _Symbol, EnumToString((ENUM_TIMEFRAMES)_Period), g_name[p], side == 0 ? "bullish" : "bearish"));
            break;          // one mark per side and candle: the first pattern in the list
           }
        }
      //--- base rate: the outcome of every bar, both directions, finishing now
      int s = i - InpStatBars;
      if(s >= g_first)
         for(int side = 0; side < 2; side++)
           {
            int r = Outcome(s, side, i, h, l, c);
            if(r >= 0)
              {
               g_baseN[side]++;
               g_baseHit[side] += r;
              }
           }
     }
   //--- patterns whose outcome is now known
   int keep = 0;
   for(int k = 0; k < ArraySize(g_pendBar); k++)
     {
      int r = Outcome(g_pendBar[k], g_pendSide[k], i, h, l, c);
      if(r < 0)
        {
         g_pendBar[keep] = g_pendBar[k];
         g_pendPat[keep] = g_pendPat[k];
         g_pendSide[keep] = g_pendSide[k];
         keep++;
         continue;
        }
      g_n[g_pendPat[k]][g_pendSide[k]]++;
      g_hit[g_pendPat[k]][g_pendSide[k]] += r;
     }
   ArrayResize(g_pendBar, keep);
   ArrayResize(g_pendPat, keep);
   ArrayResize(g_pendSide, keep);
  }

string Pct(const int hit, const int n)
  {
   if(n == 0)
      return "  -  ";
   return StringFormat("%3.0f%%", 100.0 * hit / n);
  }

void Table()
  {
   if(!g_draw || !InpStats)
      return;
   string rows[];
   ArrayResize(rows, 0);
   int r = 0;
   ArrayResize(rows, CP_N * 2 + 3);
   rows[r++] = StringFormat("Hit: +%.1f ATR before -%.1f ATR in %d bars", InpStatAtr, InpStatAtr, InpStatBars);
   rows[r++] = StringFormat("Every bar   long %s  short %s", Pct(g_baseHit[0], g_baseN[0]), Pct(g_baseHit[1], g_baseN[1]));
   for(int p = 0; p < CP_N; p++)
      for(int side = 0; side < 2; side++)
        {
         if(!g_on[p])
            continue;
         int n = g_n[p][side];
         string edge = "";
         if(n > 0 && g_baseN[side] > 0)
           {
            double ph = (double)g_hit[p][side] / n;
            double pb = (double)g_baseHit[side] / g_baseN[side];
            double ci = 1.96 * MathSqrt(MathMax(ph * (1 - ph), 0.0001) / n);
            edge = StringFormat(" %+4.0f +/-%.0f", 100 * (ph - pb), 100 * ci);
           }
         rows[r++] = StringFormat("%-12s %s %s n=%-4d%s", g_tab[p], side == 0 ? "up" : "dn", Pct(g_hit[p][side], n), n, edge);
        }
   //--- a white box behind the table, so candles never cover it
   int width = 0;
   for(int k = 0; k < r; k++)
      width = MathMax(width, MathMin(63, StringLen(rows[k])));
   string bg = g_pfx + "bg";
   if(ObjectFind(0, bg) < 0)
     {
      ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, bg, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, bg, OBJPROP_BGCOLOR, clrWhite);
      ObjectSetInteger(0, bg, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, bg, OBJPROP_COLOR, clrSilver);
      ObjectSetInteger(0, bg, OBJPROP_BACK, false);
      ObjectSetInteger(0, bg, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, bg, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, bg, OBJPROP_XDISTANCE, 4);
   ObjectSetInteger(0, bg, OBJPROP_YDISTANCE, 14);
   ObjectSetInteger(0, bg, OBJPROP_XSIZE, (int)(width * InpFont * 0.78) + 12);
   ObjectSetInteger(0, bg, OBJPROP_YSIZE, r * (InpFont + 7) + 8);
   for(int k = 0; k < CP_N * 2 + 3; k++)
     {
      string nm = g_pfx + "t" + IntegerToString(k);
      if(k >= r)
        {
         ObjectDelete(0, nm);
         continue;
        }
      if(ObjectFind(0, nm) < 0)
        {
         ObjectCreate(0, nm, OBJ_LABEL, 0, 0, 0);
         ObjectSetInteger(0, nm, OBJPROP_CORNER, CORNER_LEFT_UPPER);
         ObjectSetInteger(0, nm, OBJPROP_XDISTANCE, 8);
         ObjectSetInteger(0, nm, OBJPROP_YDISTANCE, 18 + k * (InpFont + 7));
         ObjectSetInteger(0, nm, OBJPROP_FONTSIZE, InpFont);
         ObjectSetString(0, nm, OBJPROP_FONT, "Consolas");
         ObjectSetInteger(0, nm, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, nm, OBJPROP_HIDDEN, true);
        }
      ObjectSetInteger(0, nm, OBJPROP_COLOR, InpTableCol);
      ObjectSetString(0, nm, OBJPROP_TEXT, StringSubstr(rows[k], 0, 63));
     }
  }

int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[], const double &open[],
                const double &high[], const double &low[], const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   ArraySetAsSeries(time, false);
   ArraySetAsSeries(open, false);
   ArraySetAsSeries(high, false);
   ArraySetAsSeries(low, false);
   ArraySetAsSeries(close, false);
   int need = MathMax(MathMax(InpTrendLen, InpAtrLen + 1), InpSwingLen) + 5;
   if(rates_total < need + 10)
      return 0;
   if(prev_calculated == 0)
     {
      ArrayInitialize(bBull, EMPTY_VALUE);
      ArrayInitialize(bBear, EMPTY_VALUE);
      ArrayInitialize(bBullId, EMPTY_VALUE);
      ArrayInitialize(bBearId, EMPTY_VALUE);
      ArrayResize(g_pendBar, 0);
      ArrayResize(g_pendPat, 0);
      ArrayResize(g_pendSide, 0);
      ArrayInitialize(g_n, 0);
      ArrayInitialize(g_hit, 0);
      ArrayInitialize(g_baseN, 0);
      ArrayInitialize(g_baseHit, 0);
      g_first = MathMax(need, rates_total - InpBars);
      g_lastDone = -1;
      ObjectsDeleteAll(0, g_pfx);
     }
   ArrayResize(g_atr, rates_total, 1000);
   ArrayResize(g_body, rates_total, 1000);
   ArrayResize(g_sma, rates_total, 1000);
   //--- base values on closed bars only (the open bar is never used)
   for(int i = MathMax(g_lastDone + 1, 0); i < rates_total - 1; i++)
     {
      Base(i, open, high, low, close);
      Examine(i, time, open, high, low, close, prev_calculated > 0 && i == rates_total - 2);
      g_lastDone = i;
     }
   bBull[rates_total - 1] = EMPTY_VALUE;
   bBear[rates_total - 1] = EMPTY_VALUE;
   bBullId[rates_total - 1] = EMPTY_VALUE;
   bBearId[rates_total - 1] = EMPTY_VALUE;
   if(prev_calculated == 0 || g_lastDone == rates_total - 2)
      Table();
   return rates_total;
  }
//+------------------------------------------------------------------+

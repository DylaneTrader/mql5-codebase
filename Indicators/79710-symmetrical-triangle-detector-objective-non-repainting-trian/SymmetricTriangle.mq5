//+------------------------------------------------------------------+
//|                                            SymmetricTriangle.mq5 |
//|  Detects horizontal symmetrical triangles with objective,        |
//|  non-repainting rules and draws them up to the apex:             |
//|   - alternating zigzag of pivots (N bars on each side),          |
//|   - last 4 to 8 pivots: upper line = first and last high, lower  |
//|     line = first and last low, the other pivots inside,          |
//|   - at least 3 touches on one line and 2 on the other,           |
//|   - symmetric (upper falls, lower rises, slopes similar),        |
//|   - horizontal axis, compact, no wick or body breaking the lines |
//|     between the touches, enough bars close to the lines,         |
//|   - apex ahead and not too far.                                  |
//|  The pattern ends at the first wick out of the lines (breakout)  |
//|  or at the apex. Optional Gann box from the first touch to the   |
//|  apex. All thresholds are in ATR(14), so it adapts to any market |
//|  and timeframe. Port of my open-source TradingView script.        |
//+------------------------------------------------------------------+
#property copyright "Augusto Martin D'anna"
#property version   "1.00"
#property description "Detects horizontal symmetrical triangles (pivot zigzag, 3+2 touches, symmetry, no wicks or bodies breaking the lines)"
#property description "and draws them to the apex, with breakout arrows and an optional Gann box. Non-repainting: uses closed bars only."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input group "Pivots"
input int    InpPivot     = 3;     // Bars on each side of a pivot
input double InpTouchAtr  = 0.5;   // Touch tolerance (x ATR)
input double InpWickAtr   = 0.5;   // Max wick outside the lines (x ATR)
input double InpBodyAtr   = 0.1;   // Max body crossing the lines (x ATR)
input group "Shape"
input double InpFillPct   = 50;    // Bars close to a line, minimum (%)
input double InpRatioMax  = 4.0;   // Symmetry: steeper slope / flatter slope (max)
input double InpAxisPct   = 25;    // Horizontal: axis move, max (% of initial height)
input double InpApexK     = 2.0;   // Apex no farther than K times the pattern width
input double InpSlopeMax  = 0.09;  // Max slope of each line (ATR per bar)
input double InpHeightMax = 6.0;   // Max height (ATR)
input int    InpWidthMin  = 15;    // Min width (bars between first and last touch)
input int    InpWidthMax  = 400;   // Max width
input group "Gann box"
input bool   InpGann      = true;  // Draw the Gann box (first touch to apex)
input double InpGann1     = 0.75;  // Time line 1
input double InpGann2     = 0.9;   // Time line 2
input group "Display"
input color  InpColTri    = clrOrange;    // Triangle color
input color  InpColGann   = clrSilver;    // Gann box color
input color  InpColUp     = clrTeal;      // Breakout up
input color  InpColDn     = clrCrimson;   // Breakout down
input int    InpHistory   = 5000;  // Bars of history to scan
input bool   InpAlerts    = true;  // Alerts on new triangle and breakout (live bars only)

#define PFX "STRI_"
#define ZMAX 20

double g_zp[ZMAX]; int g_zb[ZMAX]; int g_zt[ZMAX]; int g_zn = 0;   // zigzag: price, bar index, +1 high / -1 low
bool   g_act = false;                       // active triangle
int    g_b0, g_b1, g_apex, g_lastB0 = -1, g_endPrev = -1;
double g_u0, g_su, g_l0, g_sl;
double g_atr = 0;                           // Wilder ATR(14)
int    g_atrN = 0;
int    g_done = -1;                         // last processed (closed) bar index
int    g_obj = 0;

double Upper(int b) { return g_u0 + g_su * (b - g_b0); }
double Lower(int b) { return g_l0 + g_sl * (b - g_b0); }

//--- time of a bar index, extrapolated into the future when needed
datetime BarTime(const datetime &time[], int total, int b)
  {
   if(b < total) return time[b];
   return time[total - 1] + (datetime)((long)(b - total + 1) * PeriodSeconds());
  }

void Name(string &n) { n = PFX + IntegerToString(g_obj++); }

void Line(const datetime &time[], int total, int b0, double p0, int b1, double p1, color c, int w, ENUM_LINE_STYLE st = STYLE_SOLID)
  {
   string n; Name(n);
   ObjectCreate(0, n, OBJ_TREND, 0, BarTime(time, total, b0), p0, BarTime(time, total, b1), p1);
   ObjectSetInteger(0, n, OBJPROP_COLOR, c);
   ObjectSetInteger(0, n, OBJPROP_WIDTH, w);
   ObjectSetInteger(0, n, OBJPROP_STYLE, st);
   ObjectSetInteger(0, n, OBJPROP_RAY_RIGHT, false);
   ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, n, OBJPROP_BACK, true);
  }

void Text(const datetime &time[], int total, int b, double p, string s, color c, ENUM_ANCHOR_POINT a)
  {
   string n; Name(n);
   ObjectCreate(0, n, OBJ_TEXT, 0, BarTime(time, total, b), p);
   ObjectSetString(0, n, OBJPROP_TEXT, s);
   ObjectSetInteger(0, n, OBJPROP_COLOR, c);
   ObjectSetInteger(0, n, OBJPROP_FONTSIZE, 8);
   ObjectSetInteger(0, n, OBJPROP_ANCHOR, a);
   ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
  }

void Arrow(const datetime &time[], int total, int b, double p, bool up)
  {
   string n; Name(n);
   ObjectCreate(0, n, OBJ_ARROW, 0, time[b], p);
   ObjectSetInteger(0, n, OBJPROP_ARROWCODE, up ? 233 : 234);
   ObjectSetInteger(0, n, OBJPROP_COLOR, up ? InpColUp : InpColDn);
   ObjectSetInteger(0, n, OBJPROP_ANCHOR, up ? ANCHOR_TOP : ANCHOR_BOTTOM);
   ObjectSetInteger(0, n, OBJPROP_WIDTH, 2);
   ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
  }

//--- zigzag: two highs in a row keep the higher, two lows keep the lower
bool AddPivot(double p, int b, int t)
  {
   if(g_zn > 0 && g_zt[g_zn - 1] == t)
     {
      if((t == 1 && p > g_zp[g_zn - 1]) || (t == -1 && p < g_zp[g_zn - 1])) { g_zp[g_zn - 1] = p; g_zb[g_zn - 1] = b; }
      return false;
     }
   if(g_zn == ZMAX)
     {
      for(int k = 1; k < ZMAX; k++) { g_zp[k - 1] = g_zp[k]; g_zb[k - 1] = g_zb[k]; g_zt[k - 1] = g_zt[k]; }
      g_zn--;
     }
   g_zp[g_zn] = p; g_zb[g_zn] = b; g_zt[g_zn] = t; g_zn++;
   return true;
  }

//--- try the last n pivots; on success fills the g_* triangle fields (not yet active)
bool Try(int n, int cur, const double &open[], const double &high[], const double &low[], const double &close[])
  {
   if(g_zn < n) return false;
   int k0 = g_zn - n;
   int hAb = -1, hZb = -1, lAb = -1, lZb = -1;
   double hA = 0, hZ = 0, lA = 0, lZ = 0;
   for(int k = k0; k < g_zn; k++)
     {
      if(g_zt[k] == 1) { if(hAb < 0) { hA = g_zp[k]; hAb = g_zb[k]; } hZ = g_zp[k]; hZb = g_zb[k]; }
      else             { if(lAb < 0) { lA = g_zp[k]; lAb = g_zb[k]; } lZ = g_zp[k]; lZb = g_zb[k]; }
     }
   if(hAb < 0 || lAb < 0 || hZb <= hAb || lZb <= lAb) return false;
   double su = (hZ - hA) / (hZb - hAb), sl = (lZ - lA) / (lZb - lAb);
   int b0 = g_zb[k0], b1 = g_zb[g_zn - 1];
   double u0 = hA + su * (b0 - hAb), l0 = lA + sl * (b0 - lAb);
   int width = b1 - b0;
   double height = u0 - l0, atr = g_atr, tol = InpTouchAtr * atr;
   if(!(su < 0 && sl > 0 && MathMax(-su, sl) <= InpRatioMax * MathMin(-su, sl))) return false;   // symmetric
   if(!(height > 0 && MathAbs((su + sl) / 2 * width) <= height * InpAxisPct / 100)) return false;  // horizontal
   if(width < InpWidthMin || width > InpWidthMax) return false;
   if(MathMax(-su, sl) > InpSlopeMax * atr || height > InpHeightMax * atr) return false;          // compact
   int apex = b0 + (int)MathRound(height / (sl - su));
   if(!(apex > b1 && apex - b1 <= InpApexK * width)) return false;
   int tu = 0, tl = 0;
   for(int k = k0; k < g_zn; k++)                                                                // pivots inside, touches
     {
      bool hi = g_zt[k] == 1;
      double lin = hi ? u0 + su * (g_zb[k] - b0) : l0 + sl * (g_zb[k] - b0);
      if((hi ? g_zp[k] - lin : lin - g_zp[k]) > InpWickAtr * atr) return false;
      if(MathAbs(g_zp[k] - lin) <= tol) { if(hi) tu++; else tl++; }
     }
   if(MathMin(tu, tl) < 2 || MathMax(tu, tl) < 3) return false;
   int close2 = 0;
   for(int b = b0; b <= b1; b++)                                                                 // clean: no wick or body out
     {
      double up = u0 + su * (b - b0), lo = l0 + sl * (b - b0);
      if(high[b] > up + InpWickAtr * atr || low[b] < lo - InpWickAtr * atr) return false;
      if(MathMax(open[b], close[b]) > up + InpBodyAtr * atr || MathMin(open[b], close[b]) < lo - InpBodyAtr * atr) return false;
      if(MathMin(up - high[b], low[b] - lo) <= tol) close2++;
     }
   if(close2 * 100.0 / (width + 1) < InpFillPct) return false;                                   // not forced
   g_b0 = b0; g_b1 = b1; g_u0 = u0; g_su = su; g_l0 = l0; g_sl = sl; g_apex = apex;
   return true;
  }

void Draw(const datetime &time[], int total)
  {
   Line(time, total, g_b0, Upper(g_b0), g_apex, Upper(g_apex), InpColTri, 2);
   Line(time, total, g_b0, Lower(g_b0), g_apex, Lower(g_apex), InpColTri, 2);
   int num = 0;
   for(int k = 0; k < g_zn; k++)
      if(g_zb[k] >= g_b0 && g_zb[k] <= g_b1)
         Text(time, total, g_zb[k], g_zp[k], IntegerToString(++num), InpColTri, g_zt[k] == 1 ? ANCHOR_LOWER : ANCHOR_UPPER);
   if(!InpGann) return;
   double pv = Upper(g_apex), h = Upper(g_b0) - Lower(g_b0);
   double lv[3] = {0.0, 0.5, 1.0};
   for(int i = 0; i < 3; i++)
     {
      double y = pv + h / 2 - lv[i] * h;
      Line(time, total, g_b0, y, g_apex, y, InpColGann, 1, STYLE_DOT);
      Text(time, total, g_apex, y, DoubleToString(lv[i], 1), InpColGann, ANCHOR_LEFT);
     }
   Line(time, total, g_apex, pv + h / 2, g_apex, pv - h / 2, InpColGann, 1, STYLE_DOT);
   double gx[2]; gx[0] = InpGann1; gx[1] = InpGann2;
   for(int i = 0; i < 2; i++)
     {
      int xb = g_b0 + (int)MathRound(gx[i] * (g_apex - g_b0));
      Line(time, total, xb, pv + h / 2, xb, pv - h / 2, InpColGann, 1, STYLE_DOT);
      Text(time, total, xb, pv + h / 2, DoubleToString(gx[i], 2), InpColGann, ANCHOR_LOWER);
     }
  }

//--- process one closed bar i (bars in chronological order)
void Step(int i, int total, bool live, const datetime &time[], const double &open[], const double &high[], const double &low[], const double &close[])
  {
   double tr = i == 0 ? high[0] - low[0] : MathMax(high[i] - low[i], MathMax(MathAbs(high[i] - close[i - 1]), MathAbs(low[i] - close[i - 1])));
   g_atr = g_atrN == 0 ? tr : (g_atr * 13 + tr) / 14;
   g_atrN++;
   int L = InpPivot, p = i - L;
   if(p - L < 0 || g_atrN < 15) return;
   bool isH = true, isL = true;
   for(int k = 1; k <= L; k++)
     {
      if(!(high[p] > high[p - k] && high[p] >= high[p + k])) isH = false;
      if(!(low[p] < low[p - k] && low[p] <= low[p + k])) isL = false;
     }
   bool fresh = false;
   if(isH) fresh = AddPivot(high[p], p, 1) || fresh;
   if(isL) fresh = AddPivot(low[p], p, -1) || fresh;
   //--- breakout or apex of the active triangle
   if(g_act && i > g_b1)
     {
      double tol = InpWickAtr * g_atr, frac = (double)(i - g_b0) / (g_apex - g_b0);
      bool up = high[i] > Upper(i) + tol || (frac >= InpGann1 && close[i] > Upper(i));
      bool dn = !up && (low[i] < Lower(i) - tol || (frac >= InpGann1 && close[i] < Lower(i)));
      if(up || dn)
        {
         Arrow(time, total, i, up ? low[i] : high[i], up);
         if(live && InpAlerts) Alert(_Symbol, " ", EnumToString(_Period), ": symmetrical triangle broke ", up ? "up" : "down");
        }
      if(up || dn || i >= g_apex) { g_act = false; g_endPrev = i; }
     }
   if(!fresh || g_act) return;
   //--- new pivot: the longest triangle that ends at it (8 down to 4 pivots)
   for(int n = 8; n >= 4; n--)
      if(Try(n, i, open, high, low, close))
        {
         if(g_b0 == g_lastB0 || (g_endPrev >= 0 && g_b0 < g_endPrev)) return;
         g_lastB0 = g_b0;
         g_act = true;
         Draw(time, total);
         if(live && InpAlerts) Alert(_Symbol, " ", EnumToString(_Period), ": new symmetrical triangle");
         return;
        }
  }

void Reset() { ObjectsDeleteAll(0, PFX); g_zn = 0; g_act = false; g_lastB0 = -1; g_endPrev = -1; g_atr = 0; g_atrN = 0; g_done = -1; g_obj = 0; }

int OnInit()
  {
   if(InpPivot < 1 || InpWidthMin < 2 || InpWidthMax <= InpWidthMin) return INIT_PARAMETERS_INCORRECT;
   IndicatorSetString(INDICATOR_SHORTNAME, "Symmetrical Triangle");
   Reset();
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason) { ObjectsDeleteAll(0, PFX); }

int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[], const double &open[], const double &high[],
                const double &low[], const double &close[], const long &tick_volume[], const long &volume[], const int &spread[])
  {
   ArraySetAsSeries(time, false); ArraySetAsSeries(open, false); ArraySetAsSeries(high, false);
   ArraySetAsSeries(low, false); ArraySetAsSeries(close, false);
   if(rates_total < 50) return 0;
   if(prev_calculated == 0) Reset();
   int last = rates_total - 2;                               // last closed bar
   int from = g_done < 0 ? MathMax(0, rates_total - InpHistory) : g_done + 1;
   for(int i = from; i <= last; i++) Step(i, rates_total, prev_calculated > 0 && i == last, time, open, high, low, close);
   if(last > g_done) { g_done = last; ChartRedraw(); }
   return rates_total;
  }
//+------------------------------------------------------------------+

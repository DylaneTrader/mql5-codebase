//+------------------------------------------------------------------+
//|                                         VolumeProfileNakedPOC.mq5 |
//|                                         Muhammad Muqeem Korejo   |
//|                                                                  |
//| Day / week / month / year volume profiles with POC, value area   |
//| (classic two-rows-at-a-time method), naked POC lines that stay   |
//| until price trades through them, and a developing POC. The       |
//| profile is built from M1 bars when they are available, so it is  |
//| detailed on any chart. Values of closed bars never change: an EA |
//| can read 8 buffers.                                              |
//+------------------------------------------------------------------+
#property copyright "Muhammad Muqeem Korejo"
#property version   "1.00"
#property description "Volume profiles per day, week, month or year: POC, value area high and low, naked POCs."
#property description "Built from M1 bars when available. Day can start at 17:00 New York. 8 buffers, no repaint of closed bars."
#property indicator_chart_window
#property indicator_buffers 8
#property indicator_plots   8
#property indicator_label1  "Developing POC"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrGoldenrod
#property indicator_style1  STYLE_DOT
#property indicator_label2  "Developing VAH"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrSteelBlue
#property indicator_style2  STYLE_DOT
#property indicator_label3  "Developing VAL"
#property indicator_type3   DRAW_LINE
#property indicator_color3  clrSteelBlue
#property indicator_style3  STYLE_DOT
#property indicator_label4  "Previous POC"
#property indicator_type4   DRAW_NONE
#property indicator_label5  "Previous VAH"
#property indicator_type5   DRAW_NONE
#property indicator_label6  "Previous VAL"
#property indicator_type6   DRAW_NONE
#property indicator_label7  "Naked POC above"
#property indicator_type7   DRAW_NONE
#property indicator_label8  "Naked POC below"
#property indicator_type8   DRAW_NONE

#include "BrokerTime.mqh"

enum ENUM_VP_PERIOD { VP_AUTO = 0, /*Auto (by chart timeframe)*/ VP_DAY = 1, /*Day*/ VP_WEEK = 2, /*Week*/ VP_MONTH = 3, /*Month*/ VP_YEAR = 4 /*Year*/ };
enum ENUM_VP_DAYSTART { VP_SERVER = 0, /*Server midnight (Sunday joins Monday)*/ VP_NY17 = 1 /*17:00 New York (forex day)*/ };
enum ENUM_VP_CLOCK { VP_CLOCK_AUTO = 0, /*Auto (from the Friday closes)*/ VP_CLOCK_US = 1, /*GMT+2/+3, US summer dates*/ VP_CLOCK_EU = 2, /*GMT+2/+3, EU summer dates*/ VP_CLOCK_FIXED = 3 /*Fixed GMT offset*/ };
enum ENUM_VP_SOURCE { VP_SRC_M1 = 0, /*M1 bars when available*/ VP_SRC_CHART = 1 /*Chart bars*/ };
enum ENUM_VP_VOLUME { VP_TICK = 0, /*Tick volume*/ VP_REAL = 1 /*Real volume (exchange symbols)*/ };
enum ENUM_VP_VAMODE { VP_VA_TWO = 0, /*Two rows at a time (classic)*/ VP_VA_ONE = 1 /*One row at a time*/ };

input group "Profile"
input ENUM_VP_PERIOD   InpPeriod     = VP_AUTO;       // Profile period
input ENUM_VP_DAYSTART InpDayStart   = VP_SERVER;     // Day starts at
input ENUM_VP_CLOCK    InpClock      = VP_CLOCK_AUTO; // Broker clock (for 17:00 New York)
input double           InpGmt        = 2.0;           // Fixed GMT offset of the broker (hours)
input ENUM_VP_SOURCE   InpSource     = VP_SRC_M1;     // Volume taken from
input ENUM_VP_VOLUME   InpVolume     = VP_TICK;       // Volume type
input int              InpRows       = 30;            // Rows per profile
input double           InpVA         = 70.0;          // Value area (% of the volume)
input ENUM_VP_VAMODE   InpVAMode     = VP_VA_TWO;     // Value area method
input int              InpLookback   = 30;            // Profiles to calculate
input group "Drawing"
input int              InpDraw       = 5;             // Profiles to draw (histograms)
input int              InpWidth      = 70;            // Histogram width (% of the profile)
input bool             InpDevPOC     = true;          // Show the developing POC line
input bool             InpDevVA      = false;         // Show the developing value area lines
input bool             InpNaked      = true;          // Show naked POCs
input int              InpNakedMax   = 10;            // Naked POCs to draw (nearest first)
input color            InpColRow     = C'125,125,140';// Rows outside the value area
input color            InpColVA      = C'70,110,180'; // Rows inside the value area
input color            InpColPOC     = clrGoldenrod;  // POC
input color            InpColNaked   = clrOrangeRed;  // Naked POC
input group "Alerts"
input bool             InpAlert      = false;         // Alert when price reaches a naked POC
input bool             InpPush       = false;         // Push notification too

//--- buffers
double bDevPOC[], bDevVAH[], bDevVAL[], bPrevPOC[], bPrevVAH[], bPrevVAL[], bNakedUp[], bNakedDn[];

//--- finished profiles (oldest first)
struct Profile
  {
   datetime t0;        // time of the first chart bar
   int      i0, i1;    // first and last chart bar index (left to right)
   double   lo, rs;    // lowest price and row size
   double   poc, vah, val;
   int      touch;     // chart bar index where price traded through the POC, -1 = naked
   bool     alerted;
  };
Profile  g_p[];
double   g_hist[];       // InpRows values per finished profile, same order as g_p
//--- the profile being built
long     g_key = LONG_MIN;
int      g_i0 = -1;
datetime g_t0 = 0;
double   g_h[], g_l[], g_v[]; // source bars of the committed chart bars
double   g_curHist[];
double   g_curLo = 0, g_curRs = 0;
int      g_last = -1;     // last committed chart bar
//--- other
ENUM_VP_PERIOD g_period;
CBrokerTime    g_bt;
bool     g_useM1 = false;
bool     g_drawOn = true;
int      g_rows = 30;
string   g_pfx = "VPN_";
uint     g_lastDraw = 0;
int      g_lastDrawnBars = 0;
int      g_formIdx = -1;
datetime g_m1First = 0;   // oldest M1 bar in the terminal
bool     g_m1Error = false;
int      g_m1Retries = 0;
uint     g_formTick = 0;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpRows < 3 || InpVA <= 0 || InpVA > 100 || InpLookback < 1 || InpWidth < 1 || InpWidth > 100)
     {
      Print("Volume Profile: rows >= 3, value area 1 - 100, lookback >= 1, width 1 - 100");
      return INIT_PARAMETERS_INCORRECT;
     }
   g_rows = MathMin(InpRows, 500);
   g_period = InpPeriod;
   if(g_period == VP_AUTO)
     {
      int ps = PeriodSeconds();
      g_period = ps <= 3600 ? VP_DAY : (ps <= 4 * 3600 ? VP_WEEK : (ps <= 86400 ? VP_MONTH : VP_YEAR));
     }
   g_useM1 = InpSource == VP_SRC_M1 && PeriodSeconds() > 60;
   g_drawOn = !(MQLInfoInteger(MQL_TESTER) && !MQLInfoInteger(MQL_VISUAL_MODE));
   g_pfx = "VPN_" + IntegerToString(ChartWindowFind()) + "_";

   SetIndexBuffer(0, bDevPOC, INDICATOR_DATA);
   SetIndexBuffer(1, bDevVAH, INDICATOR_DATA);
   SetIndexBuffer(2, bDevVAL, INDICATOR_DATA);
   SetIndexBuffer(3, bPrevPOC, INDICATOR_DATA);
   SetIndexBuffer(4, bPrevVAH, INDICATOR_DATA);
   SetIndexBuffer(5, bPrevVAL, INDICATOR_DATA);
   SetIndexBuffer(6, bNakedUp, INDICATOR_DATA);
   SetIndexBuffer(7, bNakedDn, INDICATOR_DATA);
   for(int p = 0; p < 8; p++)
      PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetInteger(0, PLOT_DRAW_TYPE, InpDevPOC ? DRAW_LINE : DRAW_NONE);
   PlotIndexSetInteger(1, PLOT_DRAW_TYPE, InpDevVA ? DRAW_LINE : DRAW_NONE);
   PlotIndexSetInteger(2, PLOT_DRAW_TYPE, InpDevVA ? DRAW_LINE : DRAW_NONE);
   IndicatorSetString(INDICATOR_SHORTNAME, "Volume Profile (" + PeriodName() + ")");
   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);

   if(InpDayStart == VP_NY17)
     {
      if(InpClock == VP_CLOCK_US) g_bt.SetServer(BT_SERVER_US);
      else if(InpClock == VP_CLOCK_EU) g_bt.SetServer(BT_SERVER_EU);
      else if(InpClock == VP_CLOCK_FIXED) g_bt.SetServer(BT_SERVER_FIXED, InpGmt);
      else if(!g_bt.DetectFromHistory(_Symbol))
        {
         g_bt.SetServer(BT_SERVER_US);
         Print("Volume Profile: broker clock not found from the history, New York + 7 hours is used");
        }
     }
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, g_pfx);
  }

//--- M1 history synchronized? Remembers the oldest M1 bar the terminal has.
bool M1Ready()
  {
   int bars = MathMin(Bars(_Symbol, PERIOD_M1), TerminalInfoInteger(TERMINAL_MAXBARS));
   datetime first[];
   if(bars <= 0 || CopyTime(_Symbol, PERIOD_M1, bars - 1, 1, first) != 1)
     {
      if(g_m1Retries++ < 20)
         return false;
      g_m1First = D'3000.01.01';       // give up: chart bars only
      Print("Volume Profile: no M1 history, the chart bars are used");
      return true;
     }
   if(!SeriesInfoInteger(_Symbol, PERIOD_M1, SERIES_SYNCHRONIZED) && g_m1Retries++ < 20)
      return false;
   g_m1First = first[0];
   return true;
  }

string PeriodName()
  {
   switch(g_period)
     {
      case VP_DAY:   return "Day";
      case VP_WEEK:  return "Week";
      case VP_MONTH: return "Month";
      case VP_YEAR:  return "Year";
     }
   return "";
  }

//+------------------------------------------------------------------+
//| Profile key of a chart bar time                                  |
//+------------------------------------------------------------------+
long KeyOf(const datetime t)
  {
   long local = (long)t;
   if(InpDayStart == VP_NY17)
      local = (long)g_bt.UtcToZone(BT_NEW_YORK, g_bt.ServerToUtc((long)t)) + 7 * 3600;   // 17:00 NY = start of the next day
   long d = (long)MathFloor(local / 86400.0);
   int wd = (int)((d + 4) % 7);                              // 0 = Sunday
   if(InpDayStart == VP_SERVER && wd == 0)
      d++;                                                   // the short Sunday session belongs to Monday
   switch(g_period)
     {
      case VP_DAY:  return d;
      case VP_WEEK: return (long)MathFloor((d + 3) / 7.0);  // weeks from Monday
      default:
        {
         MqlDateTime s;
         TimeToStruct((datetime)(d * 86400), s);
         return g_period == VP_MONTH ? (long)s.year * 12 + s.mon : (long)s.year;
        }
     }
  }

//+------------------------------------------------------------------+
//| Source bars of one chart bar (M1 bars inside it, or itself)      |
//+------------------------------------------------------------------+
int SourceBars(const datetime t, const double h, const double l, const long tv, const long rv, MqlRates &out[])
  {
   if(g_useM1 && t >= g_m1First)
     {
      datetime t1 = t + PeriodSeconds() - 1;
      int n = CopyRates(_Symbol, PERIOD_M1, t, t1, out);
      if(n > 0)
         return n;
      if(n < 0 || (n == 0 && tv > 0 && g_m1Retries < 20))
         g_m1Error = true;           // M1 history not ready (a bar with volume must have M1 bars): calculate again later
     }
   ArrayResize(out, 1);
   out[0].time = t;
   out[0].high = h;
   out[0].low = l;
   out[0].tick_volume = tv;
   out[0].real_volume = rv;
   return 1;
  }

double Vol(const MqlRates &r)
  {
   return InpVolume == VP_REAL && r.real_volume > 0 ? (double)r.real_volume : (double)r.tick_volume;
  }

//+------------------------------------------------------------------+
//| Histogram, POC and value area of a set of bars                   |
//+------------------------------------------------------------------+
bool Build(const double &h[], const double &l[], const double &v[], const int n,
           double &hist[], double &lo, double &rs, double &poc, double &vah, double &val)
  {
   if(n <= 0)
      return false;
   lo = l[0];
   double hi = h[0];
   for(int i = 1; i < n; i++)
     {
      lo = MathMin(lo, l[i]);
      hi = MathMax(hi, h[i]);
     }
   rs = (hi - lo) / g_rows;
   ArrayResize(hist, g_rows);
   ArrayInitialize(hist, 0.0);
   double total = 0;
   for(int i = 0; i < n; i++)
     {
      if(v[i] <= 0)
         continue;
      total += v[i];
      if(rs <= 0 || h[i] - l[i] <= 0)
        {
         int r = rs <= 0 ? 0 : (int)MathMin(g_rows - 1, MathFloor((l[i] - lo) / rs));
         hist[r] += v[i];
         continue;
        }
      // spread the volume over the rows in proportion to the part of each row that the bar covers
      int r0 = (int)MathMax(0, MathMin(g_rows - 1, MathFloor((l[i] - lo) / rs)));
      int r1 = (int)MathMax(0, MathMin(g_rows - 1, MathFloor((h[i] - lo) / rs)));
      double span = h[i] - l[i];
      for(int r = r0; r <= r1; r++)
        {
         double a = MathMax(l[i], lo + r * rs);
         double b = MathMin(h[i], lo + (r + 1) * rs);
         if(b > a)
            hist[r] += v[i] * (b - a) / span;
        }
     }
   if(total <= 0)
      return false;
   double eps = total * 1e-9;            // two rows closer than this count as equal (rounding noise)
   //--- POC: the fullest row; a tie goes to the row nearest the middle, then to the lower one
   int p = 0;
   double mid = (g_rows - 1) / 2.0;
   for(int r = 1; r < g_rows; r++)
      if(hist[r] > hist[p] + eps || (MathAbs(hist[r] - hist[p]) <= eps && MathAbs(r - mid) < MathAbs(p - mid) - 1e-9))
         p = r;
   //--- value area: grow from the POC, adding the heavier side (two rows or one row at a time)
   int up = p, dn = p;
   double acc = hist[p], target = total * InpVA / 100.0;
   int stepRows = InpVAMode == VP_VA_TWO ? 2 : 1;
   while(acc < target - eps && (up < g_rows - 1 || dn > 0))
     {
      double su = 0, sd = 0;
      int nu = MathMin(stepRows, g_rows - 1 - up), nd = MathMin(stepRows, dn);
      for(int k = 1; k <= nu; k++) su += hist[up + k];
      for(int k = 1; k <= nd; k++) sd += hist[dn - k];
      if(nu > 0 && (nd == 0 || su > sd + eps))
        { up += nu; acc += su; }
      else
         if(nd > 0 && (nu == 0 || sd > su + eps))
           { dn -= nd; acc += sd; }
         else
           { up += nu; dn -= nd; acc += su + sd; }   // equal: both sides
     }
   poc = lo + (p + 0.5) * rs;
   vah = lo + (up + 1) * rs;
   val = lo + dn * rs;
   if(rs <= 0)
     { poc = lo; vah = lo; val = lo; }
   return true;
  }

//+------------------------------------------------------------------+
void AddSource(const MqlRates &src[], const int n)
  {
   int m = ArraySize(g_h);
   ArrayResize(g_h, m + n, 2048);
   ArrayResize(g_l, m + n, 2048);
   ArrayResize(g_v, m + n, 2048);
   for(int i = 0; i < n; i++)
     {
      g_h[m + i] = src[i].high;
      g_l[m + i] = src[i].low;
      g_v[m + i] = Vol(src[i]);
     }
  }

void FinishProfile()
  {
   if(g_i0 < 0 || ArraySize(g_h) == 0)
      return;
   Profile pr;
   pr.t0 = g_t0;
   pr.i0 = g_i0;
   pr.i1 = g_last;
   pr.touch = -1;
   pr.alerted = false;
   double hist[];
   if(!Build(g_h, g_l, g_v, ArraySize(g_h), hist, pr.lo, pr.rs, pr.poc, pr.vah, pr.val))
      return;
   int n = ArraySize(g_p);
   ArrayResize(g_p, n + 1);
   g_p[n] = pr;
   ArrayResize(g_hist, (n + 1) * g_rows);
   ArrayCopy(g_hist, hist, n * g_rows, 0, g_rows);
   //--- keep only what is needed
   int keep = MathMax(InpLookback, InpDraw) + 1;
   if(n + 1 > keep * 2)
     {
      int cut = n + 1 - keep;
      ArrayRemove(g_p, 0, cut);
      ArrayRemove(g_hist, 0, cut * g_rows);
     }
  }

void ResetAll()
  {
   ArrayResize(g_p, 0);
   ArrayResize(g_hist, 0);
   ArrayResize(g_h, 0);
   ArrayResize(g_l, 0);
   ArrayResize(g_v, 0);
   g_key = LONG_MIN;
   g_i0 = -1;
   g_last = -1;
   g_formIdx = -1;
   if(g_drawOn)
      ObjectsDeleteAll(0, g_pfx);
  }

//+------------------------------------------------------------------+
//| Naked POC values for bar i (closed bars: touches are recorded)   |
//+------------------------------------------------------------------+
void NakedFor(const int i, const double hi, const double lo, const double close, const bool record)
  {
   double up = EMPTY_VALUE, dn = EMPTY_VALUE;
   int n = ArraySize(g_p);
   for(int k = MathMax(0, n - InpLookback); k < n; k++)
     {
      if(g_p[k].touch >= 0 || g_p[k].i1 >= i)
         continue;
      if(lo <= g_p[k].poc && hi >= g_p[k].poc)
        {
         if(record)
            g_p[k].touch = i;
         else
            if(InpAlert && !g_p[k].alerted && g_drawOn)
              {
               g_p[k].alerted = true;
               string msg = StringFormat("%s: price reached the naked POC %s of %s", _Symbol,
                                         DoubleToString(g_p[k].poc, _Digits), TimeToString(g_p[k].t0, TIME_DATE));
               Alert(msg);
               if(InpPush) SendNotification(msg);
              }
         continue;
        }
      if(g_p[k].poc > close && (up == EMPTY_VALUE || g_p[k].poc < up)) up = g_p[k].poc;
      if(g_p[k].poc < close && (dn == EMPTY_VALUE || g_p[k].poc > dn)) dn = g_p[k].poc;
     }
   bNakedUp[i] = up;
   bNakedDn[i] = dn;
  }

//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[],
                const double &open[], const double &high[], const double &low[], const double &close[],
                const long &tick_volume[], const long &volume[], const int &spread[])
  {
   if(rates_total < 2)
      return 0;
   ArraySetAsSeries(time, false);
   ArraySetAsSeries(high, false);
   ArraySetAsSeries(low, false);
   ArraySetAsSeries(close, false);
   ArraySetAsSeries(tick_volume, false);
   ArraySetAsSeries(volume, false);
   int start;
   if(prev_calculated <= 0 || prev_calculated > rates_total || g_last >= rates_total)
     {
      ResetAll();
      ArrayInitialize(bDevPOC, EMPTY_VALUE); ArrayInitialize(bDevVAH, EMPTY_VALUE); ArrayInitialize(bDevVAL, EMPTY_VALUE);
      ArrayInitialize(bPrevPOC, EMPTY_VALUE); ArrayInitialize(bPrevVAH, EMPTY_VALUE); ArrayInitialize(bPrevVAL, EMPTY_VALUE);
      ArrayInitialize(bNakedUp, EMPTY_VALUE); ArrayInitialize(bNakedDn, EMPTY_VALUE);
      //--- M1 history must be ready, or the profiles would silently use the chart bars
      if(g_useM1 && !M1Ready())
         return 0;
      //--- go back InpLookback + 1 profiles from the end
      int found = 0;
      long k = KeyOf(time[rates_total - 1]);
      start = 0;
      for(int i = rates_total - 2; i >= 0; i--)
        {
         long kk = KeyOf(time[i]);
         if(kk != k)
           {
            found++;
            k = kk;
            if(found > InpLookback)
              {
               start = i + 1;
               break;
              }
           }
        }
     }
   else
      start = g_last + 1;

   MqlRates src[];
   //--- commit every closed bar
   for(int i = start; i < rates_total - 1; i++)
     {
      long key = KeyOf(time[i]);
      if(key != g_key)
        {
         FinishProfile();
         ArrayResize(g_h, 0);
         ArrayResize(g_l, 0);
         ArrayResize(g_v, 0);
         g_key = key;
         g_i0 = i;
         g_t0 = time[i];
        }
      int n = SourceBars(time[i], high[i], low[i], tick_volume[i], volume[i], src);
      AddSource(src, n);
      g_last = i;
      Values(i, high[i], low[i], close[i], true);
     }
   if(g_m1Error && g_m1Retries < 20)
     {
      g_m1Error = false;
      g_m1Retries++;
      return 0;                       // calculate everything again on the next call
     }
   if(g_m1Error && g_m1Retries == 20)
     {
      g_m1Retries++;
      Print("Volume Profile: M1 history did not load, chart bars are used where M1 bars are missing");
     }
   g_m1Error = false;
   //--- the open bar: computed again at most twice a second, nothing is recorded
   int f = rates_total - 1;
   if(f == g_formIdx && GetTickCount() - g_formTick < 500)
      return rates_total;
   g_formIdx = f;
   g_formTick = GetTickCount();
   long fkey = KeyOf(time[f]);
   if(fkey != g_key)
     {
      FinishProfile();
      ArrayResize(g_h, 0);
      ArrayResize(g_l, 0);
      ArrayResize(g_v, 0);
      g_key = fkey;
      g_i0 = f;
      g_t0 = time[f];
     }
   int m = ArraySize(g_h);
   int n = SourceBars(time[f], high[f], low[f], tick_volume[f], volume[f], src);
   AddSource(src, n);
   Values(f, high[f], low[f], close[f], false);
   ArrayResize(g_h, m);
   ArrayResize(g_l, m);
   ArrayResize(g_v, m);

   if(g_drawOn && (rates_total != g_lastDrawnBars || GetTickCount() - g_lastDraw > 2000))
     {
      Draw(rates_total, time, high, low);
      g_lastDraw = GetTickCount();
      g_lastDrawnBars = rates_total;
     }
   return rates_total;
  }

//+------------------------------------------------------------------+
void Values(const int i, const double hi, const double lo, const double close, const bool closed)
  {
   double plo, prs, poc, vah, val;
   if(Build(g_h, g_l, g_v, ArraySize(g_h), g_curHist, plo, prs, poc, vah, val))
     {
      bDevPOC[i] = poc;
      bDevVAH[i] = vah;
      bDevVAL[i] = val;
      g_curLo = plo;
      g_curRs = prs;
     }
   int n = ArraySize(g_p);
   if(n > 0)
     {
      bPrevPOC[i] = g_p[n - 1].poc;
      bPrevVAH[i] = g_p[n - 1].vah;
      bPrevVAL[i] = g_p[n - 1].val;
     }
   NakedFor(i, hi, lo, close, closed);
  }

//+------------------------------------------------------------------+
//| Drawing                                                          |
//+------------------------------------------------------------------+
datetime TimeAt(const int idx, const int rates_total, const datetime &time[])
  {
   if(idx < rates_total)
      return time[MathMax(0, idx)];
   return time[rates_total - 1] + (datetime)((idx - rates_total + 1) * PeriodSeconds());
  }

void Rect(const string name, const datetime t1, const double p1, const datetime t2, const double p2, const color c)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_RECTANGLE, 0, t1, p1, t2, p2);
      ObjectSetInteger(0, name, OBJPROP_FILL, true);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   else
     {
      ObjectSetInteger(0, name, OBJPROP_TIME, 0, t1);
      ObjectSetDouble(0, name, OBJPROP_PRICE, 0, p1);
      ObjectSetInteger(0, name, OBJPROP_TIME, 1, t2);
      ObjectSetDouble(0, name, OBJPROP_PRICE, 1, p2);
     }
   ObjectSetInteger(0, name, OBJPROP_COLOR, c);
  }

void Line(const string name, const datetime t1, const datetime t2, const double p, const color c, const int style, const int width, const bool ray)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_TREND, 0, t1, p, t2, p);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, name, OBJPROP_TIME, 0, t1);
   ObjectSetInteger(0, name, OBJPROP_TIME, 1, t2);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 0, p);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 1, p);
   ObjectSetInteger(0, name, OBJPROP_COLOR, c);
   ObjectSetInteger(0, name, OBJPROP_STYLE, style);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, width);
   ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, ray);
  }

void Text(const string name, const datetime t, const double p, const string txt, const color c)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_TEXT, 0, t, p);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_LOWER);
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 8);
     }
   ObjectSetInteger(0, name, OBJPROP_TIME, 0, t);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 0, p);
   ObjectSetString(0, name, OBJPROP_TEXT, txt);
   ObjectSetInteger(0, name, OBJPROP_COLOR, c);
  }

int ExpectedBars()
  {
   double days = g_period == VP_DAY ? 1 : (g_period == VP_WEEK ? 5 : (g_period == VP_MONTH ? 22 : 260));
   return (int)MathMax(1, MathRound(days * 86400.0 / PeriodSeconds()));
  }

void DrawHist(const string tag, const double &hist[], const int off, const double lo, const double rs,
              const double vah, const double val, const int i0, const int nbars, const int rates_total, const datetime &time[])
  {
   double mx = 0;
   int p = off;
   for(int r = 0; r < g_rows; r++)
      if(hist[off + r] > mx) { mx = hist[off + r]; p = off + r; }
   if(mx <= 0 || rs <= 0)
      return;
   datetime t0 = TimeAt(i0, rates_total, time);
   for(int r = 0; r < g_rows; r++)
     {
      string name = g_pfx + tag + "r" + IntegerToString(r);
      double v = hist[off + r];
      int len = (int)MathRound(nbars * InpWidth / 100.0 * v / mx);
      if(len < 1 || v <= 0)
        {
         ObjectDelete(0, name);
         continue;
        }
      double y0 = lo + r * rs, y1 = lo + (r + 1) * rs;
      double centre = (y0 + y1) / 2;
      color c = (off + r == p) ? InpColPOC : ((centre <= vah && centre >= val) ? InpColVA : InpColRow);
      Rect(name, t0, y0 + rs * 0.08, TimeAt(i0 + len, rates_total, time), y1 - rs * 0.08, c);
     }
  }

void Draw(const int rates_total, const datetime &time[], const double &high[], const double &low[])
  {
   ObjectsDeleteAll(0, g_pfx + "N");                      // naked lines are redrawn every time
   int n = ArraySize(g_p);
   //--- finished profiles
   for(int k = MathMax(0, n - InpDraw); k < n; k++)
     {
      string tag = "P" + IntegerToString((long)g_p[k].t0) + "_";
      if(ObjectFind(0, g_pfx + tag + "poc") < 0)
        {
         DrawHist(tag, g_hist, k * g_rows, g_p[k].lo, g_p[k].rs, g_p[k].vah, g_p[k].val, g_p[k].i0, g_p[k].i1 - g_p[k].i0 + 1, rates_total, time);
         datetime a = TimeAt(g_p[k].i0, rates_total, time), b = TimeAt(g_p[k].i1 + 1, rates_total, time);
         Line(g_pfx + tag + "poc", a, b, g_p[k].poc, InpColPOC, STYLE_SOLID, 2, false);
         Line(g_pfx + tag + "vah", a, b, g_p[k].vah, InpColVA, STYLE_DOT, 1, false);
         Line(g_pfx + tag + "val", a, b, g_p[k].val, InpColVA, STYLE_DOT, 1, false);
        }
     }
   //--- remove finished profiles that dropped out of the drawn range
   int total = ObjectsTotal(0, -1, -1);
   for(int j = total - 1; j >= 0; j--)
     {
      string name = ObjectName(0, j, -1, -1);
      if(StringFind(name, g_pfx + "P") != 0)
         continue;
      long t = StringToInteger(StringSubstr(name, StringLen(g_pfx) + 1));
      bool keep = false;
      for(int k = MathMax(0, n - InpDraw); k < n && !keep; k++)
         if((long)g_p[k].t0 == t) keep = true;
      if(!keep)
         ObjectDelete(0, name);
     }
   //--- current profile
   if(ArraySize(g_curHist) == g_rows && g_i0 >= 0)
     {
      int f = rates_total - 1;
      DrawHist("C_", g_curHist, 0, g_curLo, g_curRs, bDevVAH[f], bDevVAL[f], g_i0, ExpectedBars(), rates_total, time);
      datetime a = TimeAt(g_i0, rates_total, time), b = TimeAt(f + 1, rates_total, time);
      Line(g_pfx + "C_poc", a, b, bDevPOC[f], InpColPOC, STYLE_SOLID, 2, false);
      Line(g_pfx + "C_vah", a, b, bDevVAH[f], InpColVA, STYLE_DOT, 1, false);
      Line(g_pfx + "C_val", a, b, bDevVAL[f], InpColVA, STYLE_DOT, 1, false);
      Text(g_pfx + "C_tpoc", b, bDevPOC[f], " POC " + DoubleToString(bDevPOC[f], _Digits), InpColPOC);
      Text(g_pfx + "C_tvah", b, bDevVAH[f], " VAH " + DoubleToString(bDevVAH[f], _Digits), InpColVA);
      Text(g_pfx + "C_tval", b, bDevVAL[f], " VAL " + DoubleToString(bDevVAL[f], _Digits), InpColVA);
     }
   //--- naked POCs, nearest to the price first
   if(!InpNaked)
      return;
   double price = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   if(price <= 0)
      price = iClose(_Symbol, _Period, 0);
   int idx[];
   double dist[];
   for(int k = MathMax(0, n - InpLookback); k < n; k++)
     {
      if(g_p[k].touch >= 0)
         continue;
      // the open bar may already be trading through it
      if(low[rates_total - 1] <= g_p[k].poc && high[rates_total - 1] >= g_p[k].poc && g_p[k].i1 < rates_total - 1)
         continue;
      int m = ArraySize(idx);
      ArrayResize(idx, m + 1);
      ArrayResize(dist, m + 1);
      idx[m] = k;
      dist[m] = MathAbs(g_p[k].poc - price);
     }
   int shown = 0;
   while(shown < InpNakedMax && ArraySize(idx) > 0)
     {
      int best = 0;
      for(int j = 1; j < ArraySize(idx); j++)
         if(dist[j] < dist[best]) best = j;
      int k = idx[best];
      string tag = "N" + IntegerToString(shown);
      datetime a = TimeAt(g_p[k].i1 + 1, rates_total, time);
      Line(g_pfx + tag + "l", a, a + PeriodSeconds(), g_p[k].poc, InpColNaked, STYLE_DASH, 1, true);
      Text(g_pfx + tag + "t", a, g_p[k].poc, "nPOC " + DoubleToString(g_p[k].poc, _Digits) + " " + TimeToString(g_p[k].t0, TIME_DATE), InpColNaked);
      ArrayRemove(idx, best, 1);
      ArrayRemove(dist, best, 1);
      shown++;
     }
   ChartRedraw();
  }
//+------------------------------------------------------------------+

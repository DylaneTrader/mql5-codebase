//+------------------------------------------------------------------+
//|                                              KeyLevelsSweeps.mq5 |
//|                                         Muhammad Muqeem Korejo   |
//|                                                                  |
//| Key levels of the previous day, week and month, the New York     |
//| midnight open, the day / week / month opens and the Asian range, |
//| with sweep and close-through marks.                              |
//|                                                                  |
//| No repaint:                                                      |
//| - every level is known when its line starts (previous periods,  |
//|   opens of periods that already began, the Asian range only      |
//|   after the Asian session has ended);                            |
//| - sweeps, breaks and alerts are decided on closed bars only.     |
//|                                                                  |
//| The levels are built from M15 bars, so they are the same on      |
//| every chart timeframe. The day can start at broker midnight,     |
//| New York midnight or 17:00 New York (summer time included).      |
//+------------------------------------------------------------------+
#property copyright "Muhammad Muqeem Korejo"
#property version   "1.00"
#property description "Previous day / week / month high and low, New York midnight open, day / week / month opens and the Asian range."
#property description "Sweep and close-through marks on closed bars, one alert per level per period. No repaint. Buffers for EAs."
#property indicator_chart_window
#property indicator_buffers 26
#property indicator_plots   26

#include "BrokerTime.mqh"

//--- plots 1-12: the lines (with a gap where a new period starts), plots 13-24: the exact values for EAs
//--- (buffers 12-23, not drawn, also shown in the Data Window), plots 25-26: sweep marks (buffers 24-25)
#property indicator_label1  "PDH"
#property indicator_type1   DRAW_LINE
#property indicator_label2  "PDL"
#property indicator_type2   DRAW_LINE
#property indicator_label3  "PWH"
#property indicator_type3   DRAW_LINE
#property indicator_label4  "PWL"
#property indicator_type4   DRAW_LINE
#property indicator_label5  "PMH"
#property indicator_type5   DRAW_LINE
#property indicator_label6  "PML"
#property indicator_type6   DRAW_LINE
#property indicator_label7  "NY midnight open"
#property indicator_type7   DRAW_LINE
#property indicator_label8  "Day open"
#property indicator_type8   DRAW_LINE
#property indicator_label9  "Week open"
#property indicator_type9   DRAW_LINE
#property indicator_label10  "Month open"
#property indicator_type10   DRAW_LINE
#property indicator_label11  "Asian high"
#property indicator_type11   DRAW_LINE
#property indicator_label12  "Asian low"
#property indicator_type12   DRAW_LINE
#property indicator_label13  "PDH value"
#property indicator_type13   DRAW_NONE
#property indicator_label14  "PDL value"
#property indicator_type14   DRAW_NONE
#property indicator_label15  "PWH value"
#property indicator_type15   DRAW_NONE
#property indicator_label16  "PWL value"
#property indicator_type16   DRAW_NONE
#property indicator_label17  "PMH value"
#property indicator_type17   DRAW_NONE
#property indicator_label18  "PML value"
#property indicator_type18   DRAW_NONE
#property indicator_label19  "NY midnight open value"
#property indicator_type19   DRAW_NONE
#property indicator_label20  "Day open value"
#property indicator_type20   DRAW_NONE
#property indicator_label21  "Week open value"
#property indicator_type21   DRAW_NONE
#property indicator_label22  "Month open value"
#property indicator_type22   DRAW_NONE
#property indicator_label23  "Asian high value"
#property indicator_type23   DRAW_NONE
#property indicator_label24  "Asian low value"
#property indicator_type24   DRAW_NONE
#property indicator_label25 "Sweep of a high"
#property indicator_type25  DRAW_ARROW
#property indicator_color25 clrOrangeRed
#property indicator_label26 "Sweep of a low"
#property indicator_type26  DRAW_ARROW
#property indicator_color26 clrDodgerBlue

#define KL_LEVELS 12
enum { L_PDH = 0, L_PDL, L_PWH, L_PWL, L_PMH, L_PML, L_MID, L_DO, L_WO, L_MO, L_ASH, L_ASL };

enum ENUM_KL_DAYSTART
  {
   KL_SERVER = 0,  // Broker midnight (the short Sunday session joins Monday)
   KL_NY00   = 1,  // New York midnight 00:00
   KL_NY17   = 2   // 17:00 New York (forex day)
  };
enum ENUM_KL_CLOCK
  {
   KL_CLOCK_AUTO  = 0, // Find it from the history (recommended)
   KL_CLOCK_US    = 1, // GMT+2 / GMT+3, US summer time (New York + 7 hours)
   KL_CLOCK_EU    = 2, // GMT+2 / GMT+3, European summer time
   KL_CLOCK_FIXED = 3  // Fixed GMT offset (below)
  };

input group "Day"
input ENUM_KL_DAYSTART InpDayStart  = KL_NY17;        // The day starts at
input ENUM_KL_CLOCK    InpClock     = KL_CLOCK_AUTO;  // Broker clock
input double           InpGmt       = 2.0;            // Fixed GMT offset of the broker (hours)
input group "Levels"
input bool             InpPD        = true;           // Previous day high / low
input bool             InpPW        = true;           // Previous week high / low
input bool             InpPM        = false;          // Previous month high / low
input bool             InpMid       = true;           // New York midnight open
input bool             InpDO        = false;          // Day open
input bool             InpWO        = true;           // Week open
input bool             InpMO        = false;          // Month open
input bool             InpAsia      = true;           // Asian range (drawn after the session has ended)
input int              InpAsiaStart = 20;             // Asian session start (New York hour)
input int              InpAsiaEnd   = 0;              // Asian session end (New York hour)
input int              InpDays      = 40;             // Days of history to draw
input group "Sweeps"
input bool             InpSweeps    = true;           // Mark sweeps (wick through, close back inside)
input bool             InpSweepText = true;           // Name of the swept level next to the mark
input group "Labels"
input bool             InpLabels    = true;           // Labels with name and price at the right edge
input bool             InpLabelPrice= true;           // Show the price in the label
input int              InpLabelShift= 3;              // Label distance from the last bar (bars)
input int              InpFont      = 8;              // Label font size
input group "Colours"
input color            InpColDay    = clrDarkOrange;  // Previous day
input color            InpColWeek   = clrMediumOrchid;// Previous week
input color            InpColMonth  = clrSeaGreen;    // Previous month
input color            InpColOpen   = clrGray;        // Opens
input color            InpColMid    = clrGoldenrod;   // New York midnight open
input color            InpColAsia   = clrSteelBlue;   // Asian range
input group "Alerts"
input bool             InpAlert     = false;          // Pop-up alert on sweeps and closes through a level
input bool             InpPush      = false;          // Push notification too

//--- buffers: d = drawn lines, b = exact values
double d0[], d1[], d2[], d3[], d4[], d5[], d6[], d7[], d8[], d9[], d10[], d11[];
double b0[], b1[], b2[], b3[], b4[], b5[], b6[], b7[], b8[], b9[], b10[], b11[];
double bSwH[], bSwL[];

//--- one record per trading day, built from closed M15 bars
struct DayRec
  {
   long              key;        // day number (days since 1970) after the day-start rule
   double            hi, lo, open;
   double            mid;        // New York midnight open (EMPTY_VALUE when none)
   datetime          midTime;    // server time of that M15 bar
   double            ahi, alo;   // Asian range
   datetime          aEnd;       // server time the Asian session ended
  };
struct AggRec
  {
   long              key;
   double            hi, lo, open;
  };

CBrokerTime g_bt;
DayRec      g_day[];
AggRec      g_week[], g_mon[];
datetime    g_m15Done = 0;      // last closed M15 bar already added
datetime    g_from    = 0;      // first M15 bar wanted
string      g_pfx     = "KLS_";
bool        g_draw    = true;
int         g_lastEvt = -1;     // last chart bar checked for events
ulong       g_lastLbl = 0;
string      g_names[KL_LEVELS] = {"PDH", "PDL", "PWH", "PWL", "PMH", "PML", "NY midnight", "Day open", "Week open", "Month open", "Asia H", "Asia L"};
bool        g_on[KL_LEVELS];
color       g_col[KL_LEVELS];
//--- event state per level for the current period: 0 = none, 1 = swept, 2 = closed through
int         g_state[KL_LEVELS];
double      g_stLevel[KL_LEVELS];

//+------------------------------------------------------------------+
void SetBuf(const int k, double &line[], double &val[], const bool on, const color c)
  {
   SetIndexBuffer(k, line, INDICATOR_DATA);
   SetIndexBuffer(k + 12, val, INDICATOR_DATA);
   PlotIndexSetDouble(k, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(k + 12, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetInteger(k, PLOT_LINE_COLOR, c);
   PlotIndexSetInteger(k, PLOT_LINE_STYLE, (k == L_DO || k == L_WO || k == L_MO || k == L_MID) ? STYLE_DOT : STYLE_SOLID);
   PlotIndexSetInteger(k, PLOT_SHOW_DATA, false);          // the value plot shows it in the Data Window
   PlotIndexSetInteger(k + 12, PLOT_SHOW_DATA, on);
   ArraySetAsSeries(line, false);
   ArraySetAsSeries(val, false);
  }

int OnInit()
  {
   if(InpAsiaStart < 0 || InpAsiaStart > 23 || InpAsiaEnd < 0 || InpAsiaEnd > 23 || InpAsiaStart == InpAsiaEnd)
     {
      Print("Key Levels: the Asian session hours must be 0 - 23 and different");
      return INIT_PARAMETERS_INCORRECT;
     }
   bool on[KL_LEVELS] = {false};
   on[L_PDH] = on[L_PDL] = InpPD;
   on[L_PWH] = on[L_PWL] = InpPW;
   on[L_PMH] = on[L_PML] = InpPM;
   on[L_MID] = InpMid;
   on[L_DO] = InpDO;
   on[L_WO] = InpWO;
   on[L_MO] = InpMO;
   on[L_ASH] = on[L_ASL] = InpAsia;
   color cl[KL_LEVELS] = {clrNONE};
   cl[L_PDH] = cl[L_PDL] = InpColDay;
   cl[L_PWH] = cl[L_PWL] = InpColWeek;
   cl[L_PMH] = cl[L_PML] = InpColMonth;
   cl[L_MID] = InpColMid;
   cl[L_DO] = cl[L_WO] = cl[L_MO] = InpColOpen;
   cl[L_ASH] = cl[L_ASL] = InpColAsia;
   for(int k = 0; k < KL_LEVELS; k++)
     {
      g_on[k] = on[k];
      g_col[k] = cl[k];
     }
   SetBuf(0, d0, b0, on[0], cl[0]);
   SetBuf(1, d1, b1, on[1], cl[1]);
   SetBuf(2, d2, b2, on[2], cl[2]);
   SetBuf(3, d3, b3, on[3], cl[3]);
   SetBuf(4, d4, b4, on[4], cl[4]);
   SetBuf(5, d5, b5, on[5], cl[5]);
   SetBuf(6, d6, b6, on[6], cl[6]);
   SetBuf(7, d7, b7, on[7], cl[7]);
   SetBuf(8, d8, b8, on[8], cl[8]);
   SetBuf(9, d9, b9, on[9], cl[9]);
   SetBuf(10, d10, b10, on[10], cl[10]);
   SetBuf(11, d11, b11, on[11], cl[11]);
   SetIndexBuffer(24, bSwH, INDICATOR_DATA);
   SetIndexBuffer(25, bSwL, INDICATOR_DATA);
   ArraySetAsSeries(bSwH, false);
   ArraySetAsSeries(bSwL, false);
   PlotIndexSetInteger(24, PLOT_DRAW_TYPE, InpSweeps ? DRAW_ARROW : DRAW_NONE);
   PlotIndexSetInteger(25, PLOT_DRAW_TYPE, InpSweeps ? DRAW_ARROW : DRAW_NONE);
   PlotIndexSetInteger(24, PLOT_ARROW, 234);
   PlotIndexSetInteger(25, PLOT_ARROW, 233);
   PlotIndexSetInteger(24, PLOT_ARROW_SHIFT, -12);
   PlotIndexSetInteger(25, PLOT_ARROW_SHIFT, 12);
   PlotIndexSetDouble(24, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(25, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   IndicatorSetString(INDICATOR_SHORTNAME, "Key Levels");
   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);

   //--- a Strategy Tester run without visualization only needs the buffers
   g_draw = !(MQLInfoInteger(MQL_TESTER) && !MQLInfoInteger(MQL_VISUAL_MODE));

   if(InpClock == KL_CLOCK_US) g_bt.SetServer(BT_SERVER_US);
   else if(InpClock == KL_CLOCK_EU) g_bt.SetServer(BT_SERVER_EU);
   else if(InpClock == KL_CLOCK_FIXED) g_bt.SetServer(BT_SERVER_FIXED, InpGmt);
   else if(!g_bt.DetectFromHistory(_Symbol))
     {
      g_bt.SetServer(BT_SERVER_US);
      Print("Key Levels: broker clock not found from the history, New York + 7 hours is used");
     }
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, g_pfx);
  }

//+------------------------------------------------------------------+
//| Day number of a server time after the day-start rule             |
//+------------------------------------------------------------------+
long DayKey(const datetime t)
  {
   long local = (long)t;
   if(InpDayStart != KL_SERVER)
     {
      local = (long)g_bt.UtcToZone(BT_NEW_YORK, g_bt.ServerToUtc((long)t));
      if(InpDayStart == KL_NY17)
         local += 7 * BT_HOUR;                   // 17:00 New York = start of the next day
     }
   long d = (long)MathFloor(local / 86400.0);
   int wd = (int)(((d + 4) % 7 + 7) % 7);        // 0 = Sunday
   if(wd == 6) d += 2;                           // Saturday quotes (rare) and Sunday sessions belong to Monday
   else if(wd == 0) d += 1;
   return d;
  }
long WeekKey(const long d)  { return (long)MathFloor((d + 3) / 7.0); }  // weeks from Monday
long MonthKey(const long d)
  {
   MqlDateTime s;
   TimeToStruct((datetime)(d * 86400), s);
   return (long)s.year * 12 + s.mon - 1;
  }

//--- New York hour and date of a server time
void NyParts(const datetime t, int &hour, int &minute, long &nyDay)
  {
   long ny = (long)g_bt.UtcToZone(BT_NEW_YORK, g_bt.ServerToUtc((long)t));
   long sec = ((ny % 86400) + 86400) % 86400;
   hour = (int)(sec / 3600);
   minute = (int)((sec % 3600) / 60);
   nyDay = (long)MathFloor(ny / 86400.0);
  }
bool InAsia(const int h)
  {
   if(InpAsiaStart < InpAsiaEnd)
      return h >= InpAsiaStart && h < InpAsiaEnd;
   return h >= InpAsiaStart || h < InpAsiaEnd;
  }

//+------------------------------------------------------------------+
//| Records                                                          |
//+------------------------------------------------------------------+
int FindDay(const long key)
  {
   for(int i = ArraySize(g_day) - 1; i >= 0; i--)
     {
      if(g_day[i].key == key)
         return i;
      if(g_day[i].key < key)
         break;
     }
   return -1;
  }
int DayAdd(const long key)
  {
   int i = FindDay(key);
   if(i >= 0)
      return i;
   int n = ArraySize(g_day);
   ArrayResize(g_day, n + 1, 512);
   g_day[n].key = key;
   g_day[n].hi = -DBL_MAX;
   g_day[n].lo = DBL_MAX;
   g_day[n].open = EMPTY_VALUE;
   g_day[n].mid = EMPTY_VALUE;
   g_day[n].midTime = 0;
   g_day[n].ahi = -DBL_MAX;
   g_day[n].alo = DBL_MAX;
   g_day[n].aEnd = 0;
   return n;
  }
void AggAdd(AggRec &a[], const long key, const MqlRates &r)
  {
   int n = ArraySize(a);
   if(n == 0 || a[n - 1].key != key)
     {
      if(n > 0 && a[n - 1].key > key)
         return;                       // older than the last record: already counted
      ArrayResize(a, n + 1, 64);
      a[n].key = key;
      a[n].hi = r.high;
      a[n].lo = r.low;
      a[n].open = r.open;
      return;
     }
   a[n - 1].hi = MathMax(a[n - 1].hi, r.high);
   a[n - 1].lo = MathMin(a[n - 1].lo, r.low);
  }
int FindAgg(const AggRec &a[], const long key)
  {
   for(int i = ArraySize(a) - 1; i >= 0; i--)
     {
      if(a[i].key == key)
         return i;
      if(a[i].key < key)
         break;
     }
   return -1;
  }

//+------------------------------------------------------------------+
//| Adds the M15 bars that have closed since the last call           |
//| Returns false while the history is not ready.                    |
//+------------------------------------------------------------------+
bool UpdateM15()
  {
   datetime cur[];
   if(CopyTime(_Symbol, PERIOD_M15, 0, 1, cur) != 1)
      return false;
   //--- the open M15 bar is read too: highs and lows only grow and opens never change, so adding it
   //--- again later with its final values gives the same result (max / min), nothing is undone
   datetime from = g_m15Done > 0 ? g_m15Done + 1 : g_from;
   MqlRates r[];
   ResetLastError();
   int n = CopyRates(_Symbol, PERIOD_M15, from, cur[0], r);
   if(n < 0)
      return false;
   if(n == 0 && g_m15Done == 0)
      return false;                               // the history is still loading
   for(int i = 0; i < n; i++)
     {
      if(r[i].time <= g_m15Done)
         continue;
      bool closed = r[i].time < cur[0];
      long d = DayKey(r[i].time);
      int k = DayAdd(d);
      if(g_day[k].open == EMPTY_VALUE)
         g_day[k].open = r[i].open;
      g_day[k].hi = MathMax(g_day[k].hi, r[i].high);
      g_day[k].lo = MathMin(g_day[k].lo, r[i].low);
      AggAdd(g_week, WeekKey(d), r[i]);
      AggAdd(g_mon, MonthKey(d), r[i]);
      int h, m;
      long nyDay;
      NyParts(r[i].time, h, m, nyDay);
      if(h == 0 && m == 0)
        {
         g_day[k].mid = r[i].open;
         g_day[k].midTime = r[i].time;
        }
      if(InAsia(h))
        {
         //--- the session belongs to the day in which it ends
         long endDay = nyDay + ((InpAsiaStart > InpAsiaEnd && h >= InpAsiaStart) ? 1 : 0);
         MqlDateTime s;
         TimeToStruct((datetime)(endDay * 86400), s);
         datetime endSrv = g_bt.ZoneTimeToServer(BT_NEW_YORK, s.year, s.mon, s.day, InpAsiaEnd, 0);
         int ka = DayAdd(DayKey(endSrv));
         g_day[ka].ahi = MathMax(g_day[ka].ahi, r[i].high);
         g_day[ka].alo = MathMin(g_day[ka].alo, r[i].low);
         g_day[ka].aEnd = endSrv;
        }
      if(closed)
         g_m15Done = r[i].time;
     }
   return true;
  }

//+------------------------------------------------------------------+
//| Level values of a chart bar (EMPTY_VALUE when not known)         |
//+------------------------------------------------------------------+
void LevelsAt(const datetime t, double &v[])
  {
   for(int k = 0; k < KL_LEVELS; k++)
      v[k] = EMPTY_VALUE;
   long d = DayKey(t);
   int i = FindDay(d);
   //--- previous day: the last finished day before this one
   int p = -1;
   for(int j = (i >= 0 ? i : ArraySize(g_day)) - 1; j >= 0; j--)
      if(g_day[j].key < d && g_day[j].hi > -DBL_MAX)
        {
         p = j;
         break;
        }
   if(p > 0 && g_day[p].key >= d - 5)             // p > 0: the first day of the data may be cut
     {
      v[L_PDH] = g_day[p].hi;
      v[L_PDL] = g_day[p].lo;
     }
   long w = WeekKey(d);
   int wi = FindAgg(g_week, w);
   int wp = FindAgg(g_week, w - 1);
   if(wp > 0 && wp == (wi >= 0 ? wi - 1 : ArraySize(g_week) - 1))
     {
      v[L_PWH] = g_week[wp].hi;
      v[L_PWL] = g_week[wp].lo;
     }
   long mo = MonthKey(d);
   int mi = FindAgg(g_mon, mo);
   int mp = FindAgg(g_mon, mo - 1);
   if(mp > 0)
     {
      v[L_PMH] = g_mon[mp].hi;
      v[L_PML] = g_mon[mp].lo;
     }
   if(i > 0)
     {
      if(g_day[i].open != EMPTY_VALUE)
         v[L_DO] = g_day[i].open;
      if(g_day[i].mid != EMPTY_VALUE && t >= g_day[i].midTime)
         v[L_MID] = g_day[i].mid;
      if(g_day[i].aEnd > 0 && t >= g_day[i].aEnd && g_day[i].ahi > -DBL_MAX)
        {
         v[L_ASH] = g_day[i].ahi;
         v[L_ASL] = g_day[i].alo;
        }
     }
   if(wi > 0)
      v[L_WO] = g_week[wi].open;               // wi > 0: the week is complete in the data
   if(mi > 0)
      v[L_MO] = g_mon[mi].open;
  }

void SetBar(const int b, const double &v[])
  {
   double x[KL_LEVELS];
   for(int k = 0; k < KL_LEVELS; k++)
      x[k] = g_on[k] ? v[k] : EMPTY_VALUE;
   b0[b] = x[0];
   b1[b] = x[1];
   b2[b] = x[2];
   b3[b] = x[3];
   b4[b] = x[4];
   b5[b] = x[5];
   b6[b] = x[6];
   b7[b] = x[7];
   b8[b] = x[8];
   b9[b] = x[9];
   b10[b] = x[10];
   b11[b] = x[11];
  }
double Val(const int k, const int b)
  {
   switch(k)
     {
      case 0: return b0[b];
      case 1: return b1[b];
      case 2: return b2[b];
      case 3: return b3[b];
      case 4: return b4[b];
      case 5: return b5[b];
      case 6: return b6[b];
      case 7: return b7[b];
      case 8: return b8[b];
      case 9: return b9[b];
      case 10: return b10[b];
     }
   return b11[b];
  }
void SetLine(const int k, const int b, const double x)
  {
   switch(k)
     {
      case 0: d0[b] = x; break;
      case 1: d1[b] = x; break;
      case 2: d2[b] = x; break;
      case 3: d3[b] = x; break;
      case 4: d4[b] = x; break;
      case 5: d5[b] = x; break;
      case 6: d6[b] = x; break;
      case 7: d7[b] = x; break;
      case 8: d8[b] = x; break;
      case 9: d9[b] = x; break;
      case 10: d10[b] = x; break;
      default: d11[b] = x;
     }
  }
//--- the drawn line is left empty on the first bar of a new value, so there is no vertical step
//--- between two periods; the exact value stays in the value buffer
void Lines(const int b)
  {
   for(int k = 0; k < KL_LEVELS; k++)
     {
      double now = Val(k, b);
      double before = b > 0 ? Val(k, b - 1) : EMPTY_VALUE;
      SetLine(k, b, (now != EMPTY_VALUE && before != now) ? EMPTY_VALUE : now);
     }
  }

bool IsHighLevel(const int k) { return k == L_PDH || k == L_PWH || k == L_PMH || k == L_ASH; }
bool IsLowLevel(const int k)  { return k == L_PDL || k == L_PWL || k == L_PML || k == L_ASL; }

void Notify(const string text)
  {
   if(InpAlert)
      Alert(text);
   if(InpPush)
      SendNotification(text);
  }

//+------------------------------------------------------------------+
//| Sweeps and closes through a level, on the CLOSED bar b           |
//+------------------------------------------------------------------+
void Events(const int b, const datetime &time[], const double &high[], const double &low[], const double &close[], const bool live)
  {
   bSwH[b] = EMPTY_VALUE;
   bSwL[b] = EMPTY_VALUE;
   string swept = "";
   for(int k = 0; k < KL_LEVELS; k++)
     {
      if(!g_on[k] || !(IsHighLevel(k) || IsLowLevel(k)))
         continue;
      double lv = Val(k, b);
      if(lv == EMPTY_VALUE)
         continue;
      if(lv != g_stLevel[k])
        {
         g_stLevel[k] = lv;
         g_state[k] = 0;                     // a new period: the level is fresh again
        }
      if(g_state[k] != 0)
         continue;                           // one event per level per period
      bool hiSide = IsHighLevel(k);
      bool sweep = hiSide ? (high[b] > lv && close[b] <= lv) : (low[b] < lv && close[b] >= lv);
      bool brk   = hiSide ? (close[b] > lv) : (close[b] < lv);
      if(!sweep && !brk)
         continue;
      g_state[k] = sweep ? 1 : 2;
      if(sweep && InpSweeps)
        {
         if(hiSide)
            bSwH[b] = high[b];
         else
            bSwL[b] = low[b];
         swept += (swept == "" ? "" : " ") + g_names[k];
         if(g_draw && InpSweepText)
           {
            string nm = g_pfx + "sw" + IntegerToString((long)time[b]) + "_" + IntegerToString(k);
            if(ObjectCreate(0, nm, OBJ_TEXT, 0, time[b], hiSide ? high[b] : low[b]))
              {
               ObjectSetString(0, nm, OBJPROP_TEXT, g_names[k]);
               ObjectSetInteger(0, nm, OBJPROP_ANCHOR, hiSide ? ANCHOR_LOWER : ANCHOR_UPPER);
               ObjectSetInteger(0, nm, OBJPROP_COLOR, g_col[k]);
               ObjectSetInteger(0, nm, OBJPROP_FONTSIZE, InpFont - 1);
               ObjectSetInteger(0, nm, OBJPROP_SELECTABLE, false);
               ObjectSetInteger(0, nm, OBJPROP_HIDDEN, true);
               ObjectSetString(0, nm, OBJPROP_TOOLTIP, g_names[k] + " swept " + DoubleToString(lv, _Digits));
              }
           }
        }
      if(live)
         Notify(StringFormat("Key Levels %s %s: %s %s %s", _Symbol, EnumToString((ENUM_TIMEFRAMES)_Period), g_names[k],
                             sweep ? "swept" : (hiSide ? "closed above" : "closed below"), DoubleToString(lv, _Digits)));
     }
  }

//+------------------------------------------------------------------+
//| Labels at the right edge, close levels merged                     |
//+------------------------------------------------------------------+
void Labels(const int last, const datetime &time[])
  {
   if(!g_draw || !InpLabels || last < 0)
      return;
   ObjectsDeleteAll(0, g_pfx + "lb");
   double pr[KL_LEVELS];
   int idx[KL_LEVELS], n = 0;
   for(int k = 0; k < KL_LEVELS; k++)
     {
      double v = Val(k, last);
      if(!g_on[k] || v == EMPTY_VALUE)
         continue;
      pr[n] = v;
      idx[n] = k;
      n++;
     }
   //--- sort by price
   for(int a = 0; a < n - 1; a++)
      for(int c = a + 1; c < n; c++)
         if(pr[c] > pr[a])
           {
            double tp = pr[a]; pr[a] = pr[c]; pr[c] = tp;
            int ti = idx[a]; idx[a] = idx[c]; idx[c] = ti;
           }
   double top = ChartGetDouble(0, CHART_PRICE_MAX), bot = ChartGetDouble(0, CHART_PRICE_MIN);
   double near = (top > bot) ? (top - bot) / 45.0 : 0.0;   // about the height of one text line
   datetime at = time[last] + (datetime)(InpLabelShift * PeriodSeconds());
   int a = 0;
   while(a < n)
     {
      string txt = g_names[idx[a]];
      string state = "";
      if(g_state[idx[a]] == 1) state = " swept";
      if(g_state[idx[a]] == 2) state = " broken";
      txt += state;
      int c = a + 1;
      while(c < n && pr[a] - pr[c] <= near)
        {
         string st2 = g_state[idx[c]] == 1 ? " swept" : (g_state[idx[c]] == 2 ? " broken" : "");
         txt += " / " + g_names[idx[c]] + st2;
         c++;
        }
      if(InpLabelPrice)
         txt += "  " + DoubleToString(pr[a], _Digits);
      string nm = g_pfx + "lb" + IntegerToString(a);
      if(ObjectCreate(0, nm, OBJ_TEXT, 0, at, pr[a]))
        {
         ObjectSetString(0, nm, OBJPROP_TEXT, StringSubstr(txt, 0, 63));
         ObjectSetInteger(0, nm, OBJPROP_ANCHOR, ANCHOR_LEFT);
         ObjectSetInteger(0, nm, OBJPROP_COLOR, g_col[idx[a]]);
         ObjectSetInteger(0, nm, OBJPROP_FONTSIZE, InpFont);
         ObjectSetInteger(0, nm, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, nm, OBJPROP_HIDDEN, true);
        }
      a = c;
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
   if(rates_total < 2)
      return 0;
   //--- first bar to draw and first M15 bar to read (one month more for the previous month)
   datetime firstDraw = time[rates_total - 1] - (datetime)InpDays * 86400;
   if(prev_calculated == 0)
     {
      ArrayResize(g_day, 0);
      ArrayResize(g_week, 0);
      ArrayResize(g_mon, 0);
      g_m15Done = 0;
      g_from = firstDraw - 70 * 86400;
      g_lastEvt = -1;
      for(int k = 0; k < KL_LEVELS; k++)
        {
         g_state[k] = 0;
         g_stLevel[k] = EMPTY_VALUE;
        }
      ObjectsDeleteAll(0, g_pfx);
     }
   if(!UpdateM15())
      return 0;                                    // history not ready: try again on the next tick

   int start = prev_calculated == 0 ? 0 : prev_calculated - 1;
   double v[KL_LEVELS];
   for(int b = start; b < rates_total; b++)
     {
      if(time[b] < firstDraw)
        {
         for(int k = 0; k < KL_LEVELS; k++)
            v[k] = EMPTY_VALUE;
         SetBar(b, v);
        }
      else
        {
         LevelsAt(time[b], v);
         SetBar(b, v);
        }
      Lines(b);
      if(prev_calculated == 0 || b < rates_total - 1)
        {
         bSwH[b] = EMPTY_VALUE;
         bSwL[b] = EMPTY_VALUE;
        }
     }
   //--- events on every closed bar exactly once
   for(int b = MathMax(g_lastEvt + 1, 0); b < rates_total - 1; b++)
     {
      Events(b, time, high, low, close, prev_calculated > 0 && b == rates_total - 2);
      g_lastEvt = b;
     }
   bSwH[rates_total - 1] = EMPTY_VALUE;
   bSwL[rates_total - 1] = EMPTY_VALUE;
   //--- labels at most twice a second
   if(g_draw)
     {
      ulong now = GetTickCount64();
      if(prev_calculated == 0 || now - g_lastLbl > 500)
        {
         g_lastLbl = now;
         Labels(rates_total - 1, time);
        }
     }
   return rates_total;
  }

void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id == CHARTEVENT_CHART_CHANGE)
      g_lastLbl = 0;                                // labels follow the zoom on the next tick
  }
//+------------------------------------------------------------------+

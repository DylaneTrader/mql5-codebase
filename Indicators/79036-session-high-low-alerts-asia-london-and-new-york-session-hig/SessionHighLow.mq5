//+------------------------------------------------------------------+
//|                                              SessionHighLow.mq5  |
//|  Session High Low Alerts: high and low of the Asia, London and   |
//|  New York sessions (boxes or lines extended to the end of the    |
//|  day), optional previous day / previous week high and low, and   |
//|  non-repainting alerts when a CLOSED bar breaks the high or low  |
//|  of a finished session. Levels are exposed in indicator buffers  |
//|  for use from an EA with iCustom. Read-only: it never trades.    |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Connect Funded - Jefry Rodriguez"
#property version   "1.00"
#property description "High and low of the Asia, London and New York sessions with configurable hours and server time zone adjustment."
#property description "Optional previous day / week levels. Alerts (popup, push, sound) fire once per level per day when a closed bar breaks a finished session level; no repainting."
#property description "10 buffers with the levels, readable with iCustom(). Works on any timeframe up to H1. Objects are removed when the indicator is removed."
#property indicator_chart_window
#property indicator_buffers 10
#property indicator_plots   10

//--- Buffer / level indexes (also the iCustom buffer numbers)
//  0 Asia High      1 Asia Low
//  2 London High    3 London Low
//  4 New York High  5 New York Low
//  6 Prev Day High  7 Prev Day Low
//  8 Prev Week High 9 Prev Week Low
// A session level is EMPTY_VALUE until the session has finished; from the
// first bar opening at/after the session end until the end of that server day
// it holds the session high / low. Previous day / week levels hold the
// previous (server) day / week high / low during the current day / week.
#property indicator_label1  "Asia High"
#property indicator_label2  "Asia Low"
#property indicator_label3  "London High"
#property indicator_label4  "London Low"
#property indicator_label5  "New York High"
#property indicator_label6  "New York Low"
#property indicator_label7  "Prev Day High"
#property indicator_label8  "Prev Day Low"
#property indicator_label9  "Prev Week High"
#property indicator_label10 "Prev Week Low"
#property indicator_type1   DRAW_NONE
#property indicator_type2   DRAW_NONE
#property indicator_type3   DRAW_NONE
#property indicator_type4   DRAW_NONE
#property indicator_type5   DRAW_NONE
#property indicator_type6   DRAW_NONE
#property indicator_type7   DRAW_NONE
#property indicator_type8   DRAW_NONE
#property indicator_type9   DRAW_NONE
#property indicator_type10  DRAW_NONE

enum ENUM_SHL_STYLE
  {
   SHL_BOX   = 0,   // Box over the session + lines to end of day
   SHL_LINES = 1    // Lines only (session start to end of day)
  };

//--- Time
input int    InpServerGMTOffset = 2;            // Server time = GMT + this many hours (0 = enter hours in server time)
//--- Asia
input bool   InpUseAsia     = true;            // Asia: enable
input string InpAsiaStart   = "00:00";         // Asia: start (HH:MM, GMT)
input string InpAsiaEnd     = "08:00";         // Asia: end (HH:MM, GMT)
input color  InpAsiaColor   = clrDodgerBlue;   // Asia: colour
//--- London
input bool   InpUseLondon   = true;            // London: enable
input string InpLondonStart = "08:00";         // London: start (HH:MM, GMT)
input string InpLondonEnd   = "16:30";         // London: end (HH:MM, GMT)
input color  InpLondonColor = clrDarkOrange;   // London: colour
//--- New York
input bool   InpUseNewYork  = true;            // New York: enable
input string InpNYStart     = "13:30";         // New York: start (HH:MM, GMT)
input string InpNYEnd       = "20:00";         // New York: end (HH:MM, GMT)
input color  InpNYColor     = clrCrimson;      // New York: colour
//--- Previous day / week
input bool   InpShowPrevDay  = false;          // Show previous day high / low
input bool   InpShowPrevWeek = false;          // Show previous week high / low
input color  InpPrevDayColor  = clrDimGray;    // Previous day colour
input color  InpPrevWeekColor = clrSeaGreen;   // Previous week colour
//--- Look
input ENUM_SHL_STYLE InpStyle = SHL_BOX;       // Drawing style
input bool   InpFillBoxes   = true;            // Fill boxes
input bool   InpShowLabels  = true;            // Show text labels
input int    InpDaysBack    = 10;              // Days to draw (objects)
input int    InpLineWidth   = 1;               // Line width
//--- Alerts
input bool   InpAlertPopup  = true;            // Alert: popup window
input bool   InpAlertPush   = false;           // Alert: push notification
input bool   InpAlertSound  = false;           // Alert: sound
input string InpSoundFile   = "alert.wav";     // Alert: sound file
input bool   InpAlertPrev   = false;           // Also alert on previous day / week levels

const string PFX = "SHL_";
const int    LEVELS = 10;

//--- Buffers
double B0[], B1[], B2[], B3[], B4[], B5[], B6[], B7[], B8[], B9[];

//--- Session configuration and running state
struct SessCfg
  {
   bool   on;
   long   startSec;     // seconds from 00:00 (GMT input)
   long   durSec;
   color  clr;
   string name;
   string tag;
  };

struct SessState
  {
   long   S, E, exp;    // start, end, expiry (end of the server day containing E)
   double hi, lo;
   bool   dirty;
  };

SessCfg   g_cfg[3];
SessState g_st[3];
long      g_off = 0;                 // server offset in seconds

//--- Previous day / week state
long   g_dayId = -1, g_weekId = -1;
double g_dayHi, g_dayLo, g_weekHi, g_weekLo;
double g_pdHi = EMPTY_VALUE, g_pdLo = EMPTY_VALUE, g_pwHi = EMPTY_VALUE, g_pwLo = EMPTY_VALUE;
long   g_cleanDay = -1;

//--- Alerts
datetime g_lastAlertBar = 0;
long     g_alertDay[10];

//+------------------------------------------------------------------+
bool ParseHHMM(const string text, long &seconds)
  {
   string p[];
   if(StringSplit(text, ':', p) != 2)
      return(false);
   long h = StringToInteger(p[0]);
   long m = StringToInteger(p[1]);
   if(h < 0 || h > 24 || m < 0 || m > 59 || (h == 24 && m != 0))
      return(false);
   seconds = h * 3600 + m * 60;
   return(true);
  }

bool SetupSession(const int k, const bool on, const string s, const string e, const color clr,
                  const string name, const string tag)
  {
   g_cfg[k].on = on;
   g_cfg[k].clr = clr;
   g_cfg[k].name = name;
   g_cfg[k].tag = tag;
   long a = 0, b = 0;
   if(!ParseHHMM(s, a) || !ParseHHMM(e, b))
     {
      PrintFormat("SessionHighLow: invalid time for %s (use HH:MM)", name);
      return(false);
     }
   a %= 86400;
   long dur = b - a;
   if(dur <= 0)
      dur += 86400;                       // session crossing midnight
   g_cfg[k].startSec = a;
   g_cfg[k].durSec = dur;
   return(true);
  }

//+------------------------------------------------------------------+
bool g_tfUnsupported = false;   // timeframe above H1: stay idle instead of failing

int OnInit()
  {
   if(PeriodSeconds(_Period) > 3600)
     {
      Print("SessionHighLow: use a timeframe up to H1. The indicator stays idle on this chart.");
      g_tfUnsupported = true;
      return(INIT_SUCCEEDED);
     }
   g_off = (long)InpServerGMTOffset * 3600;
   if(!SetupSession(0, InpUseAsia,    InpAsiaStart,   InpAsiaEnd,   InpAsiaColor,   "Asia",     "AS") ||
      !SetupSession(1, InpUseLondon,  InpLondonStart, InpLondonEnd, InpLondonColor, "London",   "LO") ||
      !SetupSession(2, InpUseNewYork, InpNYStart,     InpNYEnd,     InpNYColor,     "New York", "NY"))
      return(INIT_PARAMETERS_INCORRECT);

   SetIndexBuffer(0, B0, INDICATOR_DATA);
   SetIndexBuffer(1, B1, INDICATOR_DATA);
   SetIndexBuffer(2, B2, INDICATOR_DATA);
   SetIndexBuffer(3, B3, INDICATOR_DATA);
   SetIndexBuffer(4, B4, INDICATOR_DATA);
   SetIndexBuffer(5, B5, INDICATOR_DATA);
   SetIndexBuffer(6, B6, INDICATOR_DATA);
   SetIndexBuffer(7, B7, INDICATOR_DATA);
   SetIndexBuffer(8, B8, INDICATOR_DATA);
   SetIndexBuffer(9, B9, INDICATOR_DATA);
   for(int i = 0; i < LEVELS; i++)
      PlotIndexSetDouble(i, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);
   IndicatorSetString(INDICATOR_SHORTNAME, "Session High Low Alerts");
   ResetState();
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, PFX);
   ChartRedraw(0);
  }

void ResetState()
  {
   for(int k = 0; k < 3; k++)
     {
      g_st[k].S = -1; g_st[k].E = 0; g_st[k].exp = 0;
      g_st[k].hi = -DBL_MAX; g_st[k].lo = DBL_MAX; g_st[k].dirty = false;
     }
   g_dayId = -1; g_weekId = -1;
   g_pdHi = g_pdLo = g_pwHi = g_pwLo = EMPTY_VALUE;
   g_lastAlertBar = 0;
   for(int i = 0; i < LEVELS; i++)
      g_alertDay[i] = -1;
  }

//+------------------------------------------------------------------+
//| Buffer access by level index                                     |
//+------------------------------------------------------------------+
void SetLevel(const int k, const int i, const double v)
  {
   switch(k)
     {
      case 0: B0[i] = v; break;
      case 1: B1[i] = v; break;
      case 2: B2[i] = v; break;
      case 3: B3[i] = v; break;
      case 4: B4[i] = v; break;
      case 5: B5[i] = v; break;
      case 6: B6[i] = v; break;
      case 7: B7[i] = v; break;
      case 8: B8[i] = v; break;
      default: B9[i] = v; break;
     }
  }

double GetLevel(const int k, const int i)
  {
   switch(k)
     {
      case 0: return(B0[i]);
      case 1: return(B1[i]);
      case 2: return(B2[i]);
      case 3: return(B3[i]);
      case 4: return(B4[i]);
      case 5: return(B5[i]);
      case 6: return(B6[i]);
      case 7: return(B7[i]);
      case 8: return(B8[i]);
     }
   return(B9[i]);
  }

//+------------------------------------------------------------------+
//| Drawing helpers                                                  |
//+------------------------------------------------------------------+
void PutTrend(const string name, const datetime t1, const datetime t2, const double price,
              const color clr, const string tip)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_TREND, 0, t1, price, t2, price);
      ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
      ObjectSetInteger(0, name, OBJPROP_RAY_LEFT, false);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
     }
   ObjectSetInteger(0, name, OBJPROP_TIME, 0, t1);
   ObjectSetInteger(0, name, OBJPROP_TIME, 1, t2);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 0, price);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 1, price);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, InpLineWidth);
   ObjectSetString(0, name, OBJPROP_TOOLTIP, tip);
  }

void PutLabel(const string name, const datetime t, const double price, const string text,
              const color clr, const bool above)
  {
   if(!InpShowLabels)
      return;
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_TEXT, 0, t, price);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 8);
     }
   ObjectSetInteger(0, name, OBJPROP_TIME, 0, t);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 0, price);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, above ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
  }

void DrawSession(const int k)
  {
   if(g_st[k].S < 0 || g_st[k].hi < g_st[k].lo)
      return;
   const string base = PFX + g_cfg[k].tag + "_" + (string)g_st[k].S;
   const datetime s = (datetime)g_st[k].S, e = (datetime)g_st[k].E, x = (datetime)g_st[k].exp;
   const color c = g_cfg[k].clr;
   const string nm = g_cfg[k].name;
   const double hi = g_st[k].hi, lo = g_st[k].lo;
   if(InpStyle == SHL_BOX)
     {
      const string r = base + "_box";
      if(ObjectFind(0, r) < 0)
        {
         ObjectCreate(0, r, OBJ_RECTANGLE, 0, s, hi, e, lo);
         ObjectSetInteger(0, r, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, r, OBJPROP_HIDDEN, true);
         ObjectSetInteger(0, r, OBJPROP_BACK, true);
        }
      ObjectSetInteger(0, r, OBJPROP_TIME, 0, s);
      ObjectSetInteger(0, r, OBJPROP_TIME, 1, e);
      ObjectSetDouble(0, r, OBJPROP_PRICE, 0, hi);
      ObjectSetDouble(0, r, OBJPROP_PRICE, 1, lo);
      ObjectSetInteger(0, r, OBJPROP_COLOR, c);
      ObjectSetInteger(0, r, OBJPROP_FILL, InpFillBoxes);
      ObjectSetInteger(0, r, OBJPROP_WIDTH, InpLineWidth);
      ObjectSetString(0, r, OBJPROP_TOOLTIP, nm + " session");
      PutTrend(base + "_h", e, x, hi, c, nm + " high " + DoubleToString(hi, _Digits));
      PutTrend(base + "_l", e, x, lo, c, nm + " low " + DoubleToString(lo, _Digits));
      PutLabel(base + "_ht", e, hi, nm + " High", c, true);
      PutLabel(base + "_lt", e, lo, nm + " Low", c, false);
     }
   else
     {
      PutTrend(base + "_h", s, x, hi, c, nm + " high " + DoubleToString(hi, _Digits));
      PutTrend(base + "_l", s, x, lo, c, nm + " low " + DoubleToString(lo, _Digits));
      PutLabel(base + "_ht", s, hi, nm + " High", c, true);
      PutLabel(base + "_lt", s, lo, nm + " Low", c, false);
     }
   g_st[k].dirty = false;
  }

void DrawPrev(const string tag, const string nm, const datetime t1, const datetime t2,
              const double hi, const double lo, const color c)
  {
   if(hi == EMPTY_VALUE || lo == EMPTY_VALUE)
      return;
   const string base = PFX + tag + "_" + (string)(long)t1;
   PutTrend(base + "_h", t1, t2, hi, c, nm + " high " + DoubleToString(hi, _Digits));
   PutTrend(base + "_l", t1, t2, lo, c, nm + " low " + DoubleToString(lo, _Digits));
   PutLabel(base + "_ht", t1, hi, nm + " High", c, true);
   PutLabel(base + "_lt", t1, lo, nm + " Low", c, false);
  }

//--- Delete drawn objects older than the cut-off (name ends with the start time)
void CleanOld(const long cutoff)
  {
   for(int i = ObjectsTotal(0, 0, -1) - 1; i >= 0; i--)
     {
      string n = ObjectName(0, i, 0, -1);
      if(StringFind(n, PFX) != 0)
         continue;
      string p[];
      if(StringSplit(n, '_', p) < 3)
         continue;
      if(StringToInteger(p[2]) < cutoff)
         ObjectDelete(0, n);
     }
  }

//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[],
                const double &open[], const double &high[], const double &low[],
                const double &close[], const long &tick_volume[], const long &volume[],
                const int &spread[])
  {
   if(g_tfUnsupported)
      return(rates_total);
   if(rates_total < 3)
      return(0);
   int start = prev_calculated > 1 ? prev_calculated - 1 : 0;
   if(prev_calculated == 0)
     {
      ResetState();
      ObjectsDeleteAll(0, PFX);
     }
   const long cutoff = (long)time[rates_total - 1] - (long)InpDaysBack * 86400;

   for(int i = start; i < rates_total; i++)
     {
      const long t = (long)time[i];

      //--- sessions
      for(int k = 0; k < 3; k++)
        {
         double vh = EMPTY_VALUE, vl = EMPTY_VALUE;
         if(g_cfg[k].on)
           {
            const long off = g_off + g_cfg[k].startSec;
            const long S = ((t - off) / 86400) * 86400 + off;     // latest start <= t
            if(S != g_st[k].S)
              {
               if(g_st[k].dirty && g_st[k].S >= cutoff)
                  DrawSession(k);
               g_st[k].S = S;
               g_st[k].E = S + g_cfg[k].durSec;
               g_st[k].exp = (g_st[k].E / 86400 + 1) * 86400;
               g_st[k].hi = -DBL_MAX;
               g_st[k].lo = DBL_MAX;
               g_st[k].dirty = false;
              }
            if(t < g_st[k].E)
              {
               if(high[i] > g_st[k].hi) { g_st[k].hi = high[i]; g_st[k].dirty = true; }
               if(low[i]  < g_st[k].lo) { g_st[k].lo = low[i];  g_st[k].dirty = true; }
              }
            else if(t < g_st[k].exp && g_st[k].hi >= g_st[k].lo)
              {
               vh = g_st[k].hi;
               vl = g_st[k].lo;
              }
           }
         SetLevel(2 * k, i, vh);
         SetLevel(2 * k + 1, i, vl);
        }

      //--- previous day
      const long dayId = t / 86400;
      if(dayId != g_dayId)
        {
         if(g_dayId >= 0)
           {
            g_pdHi = g_dayHi;
            g_pdLo = g_dayLo;
           }
         g_dayId = dayId;
         g_dayHi = high[i];
         g_dayLo = low[i];
         if(InpShowPrevDay && t >= cutoff)
            DrawPrev("PD", "Prev day", (datetime)(dayId * 86400), (datetime)((dayId + 1) * 86400),
                     g_pdHi, g_pdLo, InpPrevDayColor);
        }
      else
        {
         g_dayHi = MathMax(g_dayHi, high[i]);
         g_dayLo = MathMin(g_dayLo, low[i]);
        }

      //--- previous week (weeks start on Monday, server time)
      const long weekId = (dayId + 3) / 7;
      if(weekId != g_weekId)
        {
         if(g_weekId >= 0)
           {
            g_pwHi = g_weekHi;
            g_pwLo = g_weekLo;
           }
         g_weekId = weekId;
         g_weekHi = high[i];
         g_weekLo = low[i];
         if(InpShowPrevWeek && t >= cutoff)
            DrawPrev("PW", "Prev week", (datetime)((weekId * 7 - 3) * 86400), (datetime)((weekId * 7 + 4) * 86400),
                     g_pwHi, g_pwLo, InpPrevWeekColor);
        }
      else
        {
         g_weekHi = MathMax(g_weekHi, high[i]);
         g_weekLo = MathMin(g_weekLo, low[i]);
        }
      B6[i] = g_pdHi;  B7[i] = g_pdLo;
      B8[i] = g_pwHi;  B9[i] = g_pwLo;
     }

   //--- draw the sessions that changed in this call
   for(int k = 0; k < 3; k++)
      if(g_cfg[k].on && g_st[k].dirty && g_st[k].S >= cutoff)
         DrawSession(k);

   //--- remove objects that fell out of the window (once per day)
   if(g_dayId != g_cleanDay)
     {
      g_cleanDay = g_dayId;
      CleanOld(cutoff - 86400);
     }

   CheckAlerts(rates_total, time, close);
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Alerts: only CLOSED bars (index <= rates_total-2) are evaluated, |
//| each bar once, so nothing can repaint. One alert per level/day.  |
//+------------------------------------------------------------------+
void CheckAlerts(const int rates_total, const datetime &time[], const double &close[])
  {
   const int last = rates_total - 2;               // last closed bar
   if(g_lastAlertBar == 0)
     {
      g_lastAlertBar = time[last];                 // no alerts for history
      return;
     }
   int first = last;
   while(first > 0 && time[first - 1] > g_lastAlertBar)
      first--;
   if(time[first] <= g_lastAlertBar)
      first++;
   for(int i = first; i <= last; i++)
     {
      const long day = (long)time[i] / 86400;
      for(int k = 0; k < LEVELS; k++)
        {
         if(k >= 6 && !InpAlertPrev)
            break;
         if(k < 6 && !g_cfg[k / 2].on)
            continue;
         if(k == 6 && !InpShowPrevDay)
            { k++; continue; }
         if(k == 8 && !InpShowPrevWeek)
            { k++; continue; }
         const double v = GetLevel(k, i);
         if(v == EMPTY_VALUE || g_alertDay[k] == day)
            continue;
         const bool isHigh = (k % 2 == 0);
         if(isHigh ? close[i] > v : close[i] < v)
           {
            g_alertDay[k] = day;
            SendAlert(k, v, close[i], time[i]);
           }
        }
     }
   if(last >= 0)
      g_lastAlertBar = time[last];
  }

string LevelName(const int k)
  {
   string base;
   if(k < 6)
      base = g_cfg[k / 2].name;
   else
      base = (k < 8) ? "Previous day" : "Previous week";
   return(base + ((k % 2 == 0) ? " high" : " low"));
  }

void SendAlert(const int k, const double level, const double closePrice, const datetime barTime)
  {
   const string dir = (k % 2 == 0) ? "broken up" : "broken down";
   const string msg = StringFormat("%s %s: %s %s (%s) - bar %s closed at %s",
                                   _Symbol, StringSubstr(EnumToString(_Period), 7), LevelName(k), dir,
                                   DoubleToString(level, _Digits), TimeToString(barTime, TIME_DATE | TIME_MINUTES),
                                   DoubleToString(closePrice, _Digits));
   if(InpAlertPopup)
      Alert(msg);
   else
      Print(msg);
   if(InpAlertPush && !MQLInfoInteger(MQL_TESTER))
      SendNotification(msg);
   if(InpAlertSound && !MQLInfoInteger(MQL_TESTER))
      PlaySound(InpSoundFile);
  }
//+------------------------------------------------------------------+

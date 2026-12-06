//+------------------------------------------------------------------+
//|                                                    ADRLevels.mq5 |
//|                                         Muhammad Muqeem Korejo   |
//|                                                                  |
//| Average Daily Range (ADR): how far price usually travels in a    |
//| day, how much of that distance today has already used, and where |
//| the day's high or low would be if today makes an average range.  |
//|                                                                  |
//| - ADR from finished days only (5, 10, 14, 20 ... days, an input).|
//| - ADR high = today's low + ADR, ADR low = today's high - ADR, or |
//|   day open +/- half the ADR (an input).                          |
//| - Range used in percent, remaining distance up and down, a small |
//|   panel and one alert per day at 100 % (and optionally 80 %).      |
//| - The day starts at broker midnight (Sunday joins Monday), New   |
//|   York midnight or 17:00 New York, summer time included.         |
//|                                                                  |
//| No repaint: the value of a closed bar is calculated only from    |
//| the bars up to that bar and never changes later.                 |
//+------------------------------------------------------------------+
#property copyright "Muhammad Muqeem Korejo"
#property version   "1.00"
#property description "Average Daily Range: ADR high / low projected from today's low / high (or from the open), range used in percent, panel, alerts."
#property description "ADR from finished days only, day from broker or New York time, Sunday joins Monday. No repaint, buffers for EAs."
#property indicator_chart_window
#property indicator_buffers 9
#property indicator_plots   7
#property indicator_label1  "ADR high"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrTomato
#property indicator_style1  STYLE_DASH
#property indicator_label2  "ADR low"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrDodgerBlue
#property indicator_style2  STYLE_DASH
#property indicator_label3  "ADR high value"
#property indicator_type3   DRAW_NONE
#property indicator_label4  "ADR low value"
#property indicator_type4   DRAW_NONE
#property indicator_label5  "ADR"
#property indicator_type5   DRAW_NONE
#property indicator_label6  "Range used %"
#property indicator_type6   DRAW_NONE
#property indicator_label7  "Day range"
#property indicator_type7   DRAW_NONE

#include "BrokerTime.mqh"

enum ENUM_ADR_DAYSTART
  {
   ADR_SERVER = 0,  // Broker midnight (the short Sunday session joins Monday)
   ADR_NY00   = 1,  // New York midnight 00:00
   ADR_NY17   = 2   // 17:00 New York (forex day)
  };
enum ENUM_ADR_CLOCK
  {
   ADR_CLOCK_AUTO  = 0, // Find it from the history (recommended)
   ADR_CLOCK_US    = 1, // GMT+2 / GMT+3, US summer time (New York + 7 hours)
   ADR_CLOCK_EU    = 2, // GMT+2 / GMT+3, European summer time
   ADR_CLOCK_FIXED = 3  // Fixed GMT offset (below)
  };
enum ENUM_ADR_PROJ
  {
   ADR_FROM_EXTREMES = 0, // From today's low and high (range used)
   ADR_FROM_OPEN     = 1  // From the day open, +/- half the ADR
  };

input group "ADR"
input int               InpDays       = 14;              // Days in the average (finished days only)
input ENUM_ADR_PROJ     InpProjection = ADR_FROM_EXTREMES; // Where the ADR lines are projected from
input group "Day"
input ENUM_ADR_DAYSTART InpDayStart   = ADR_NY17;        // The day starts at
input ENUM_ADR_CLOCK    InpClock      = ADR_CLOCK_AUTO;  // Broker clock
input double            InpGmt        = 2.0;             // Fixed GMT offset of the broker (hours)
input group "Drawing"
input int               InpHistory    = 30;              // Days of history to draw
input bool              InpPanel      = true;            // Panel with ADR 5 / 10 / 20, today's range and range used
input ENUM_BASE_CORNER  InpCorner     = CORNER_RIGHT_UPPER; // Panel corner
input int               InpFont       = 9;               // Panel font size
input color             InpPanelColor = clrDimGray;      // Panel text colour
input group "Alerts"
input bool              InpAlert100   = false;           // Alert when today's range reaches 100 % of the ADR
input bool              InpAlert80    = false;           // Alert at 80 % too
input bool              InpPush       = false;           // Push notification too

double bHiLine[], bLoLine[], bHi[], bLo[], bAdr[], bUsed[], bRange[];
double cRunHi[], cRunLo[];   // running high / low of the day up to each bar (calculation buffers)

struct DayRec
  {
   long              key;
   double            hi, lo, open;
  };

CBrokerTime g_bt;
DayRec      g_day[];
datetime    g_m15Done = 0, g_from = 0;
bool        g_chartBars = true;   // running high / low from the chart's own bars (M1 - H1)
bool        g_draw = true;
string      g_pfx = "ADRL_";
int         g_lastEvt = -1;
long        g_alertDay80 = -1, g_alertDay100 = -1;
ulong       g_lastPanel = 0;

int OnInit()
  {
   if(InpDays < 1 || InpDays > 250)
     {
      Print("ADR Levels: days in the average must be 1 - 250");
      return INIT_PARAMETERS_INCORRECT;
     }
   SetIndexBuffer(0, bHiLine, INDICATOR_DATA);
   SetIndexBuffer(1, bLoLine, INDICATOR_DATA);
   SetIndexBuffer(2, bHi, INDICATOR_DATA);
   SetIndexBuffer(3, bLo, INDICATOR_DATA);
   SetIndexBuffer(4, bAdr, INDICATOR_DATA);
   SetIndexBuffer(5, bUsed, INDICATOR_DATA);
   SetIndexBuffer(6, bRange, INDICATOR_DATA);
   SetIndexBuffer(7, cRunHi, INDICATOR_CALCULATIONS);
   SetIndexBuffer(8, cRunLo, INDICATOR_CALCULATIONS);
   ArraySetAsSeries(cRunHi, false);
   ArraySetAsSeries(cRunLo, false);
   ArraySetAsSeries(bHiLine, false);
   ArraySetAsSeries(bLoLine, false);
   ArraySetAsSeries(bHi, false);
   ArraySetAsSeries(bLo, false);
   ArraySetAsSeries(bAdr, false);
   ArraySetAsSeries(bUsed, false);
   ArraySetAsSeries(bRange, false);
   for(int p = 0; p < 7; p++)
      PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetInteger(0, PLOT_SHOW_DATA, false);           // the value plots show them in the Data Window
   PlotIndexSetInteger(1, PLOT_SHOW_DATA, false);
   IndicatorSetString(INDICATOR_SHORTNAME, "ADR Levels (" + IntegerToString(InpDays) + ")");
   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);
   g_draw = !(MQLInfoInteger(MQL_TESTER) && !MQLInfoInteger(MQL_VISUAL_MODE));
   g_chartBars = PeriodSeconds() <= 3600;

   if(InpClock == ADR_CLOCK_US) g_bt.SetServer(BT_SERVER_US);
   else if(InpClock == ADR_CLOCK_EU) g_bt.SetServer(BT_SERVER_EU);
   else if(InpClock == ADR_CLOCK_FIXED) g_bt.SetServer(BT_SERVER_FIXED, InpGmt);
   else if(!g_bt.DetectFromHistory(_Symbol))
     {
      g_bt.SetServer(BT_SERVER_US);
      Print("ADR Levels: broker clock not found from the history, New York + 7 hours is used");
     }
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, g_pfx);
  }

//--- day number after the day-start rule (Saturday and Sunday quotes belong to Monday)
long DayKey(const datetime t)
  {
   long local = (long)t;
   if(InpDayStart != ADR_SERVER)
     {
      local = (long)g_bt.UtcToZone(BT_NEW_YORK, g_bt.ServerToUtc((long)t));
      if(InpDayStart == ADR_NY17)
         local += 7 * BT_HOUR;
     }
   long d = (long)MathFloor(local / 86400.0);
   int wd = (int)(((d + 4) % 7 + 7) % 7);
   if(wd == 6) d += 2;
   else if(wd == 0) d += 1;
   return d;
  }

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

//--- finished days are built from closed M15 bars; the open M15 bar is added too (max / min only grow,
//--- the open never changes, so adding it again later with its final values changes nothing wrongly)
bool UpdateM15()
  {
   datetime cur[];
   if(CopyTime(_Symbol, PERIOD_M15, 0, 1, cur) != 1)
      return false;
   datetime from = g_m15Done > 0 ? g_m15Done + 1 : g_from;
   MqlRates r[];
   int n = CopyRates(_Symbol, PERIOD_M15, from, cur[0], r);
   if(n < 0 || (n == 0 && g_m15Done == 0))
      return false;
   for(int i = 0; i < n; i++)
     {
      if(r[i].time <= g_m15Done)
         continue;
      long d = DayKey(r[i].time);
      int k = FindDay(d);
      if(k < 0)
        {
         int m = ArraySize(g_day);
         if(m > 0 && g_day[m - 1].key > d)
            continue;
         ArrayResize(g_day, m + 1, 256);
         k = m;
         g_day[k].key = d;
         g_day[k].hi = r[i].high;
         g_day[k].lo = r[i].low;
         g_day[k].open = r[i].open;
        }
      else
        {
         g_day[k].hi = MathMax(g_day[k].hi, r[i].high);
         g_day[k].lo = MathMin(g_day[k].lo, r[i].low);
        }
      if(r[i].time < cur[0])
         g_m15Done = r[i].time;
     }
   return true;
  }

//--- ADR of day index i: average range of the InpDays finished days before it (record 0 may be cut, so it is skipped)
double AdrOf(const int i)
  {
   if(i - InpDays < 1)
      return EMPTY_VALUE;
   double s = 0;
   for(int j = i - InpDays; j < i; j++)
      s += g_day[j].hi - g_day[j].lo;
   return s / InpDays;
  }
double AdrN(const int i, const int days)
  {
   if(i - days < 1)
      return EMPTY_VALUE;
   double s = 0;
   for(int j = i - days; j < i; j++)
      s += g_day[j].hi - g_day[j].lo;
   return s / days;
  }

//--- running high / low of the day up to the end of bar b (H2 and above: from M15 bars, which fit into the bar)
bool RunningHL(const int b, const datetime &time[], const double &high[], const double &low[], const long key, double &h, double &l, double &dayOpen, const double &open[])
  {
   if(g_chartBars)
     {
      //--- M1 - H1: the chart's own bars, each bar adds itself to the bar before it in the same day
      bool first = b == 0 || DayKey(time[b - 1]) != key;
      cRunHi[b] = first ? high[b] : MathMax(cRunHi[b - 1], high[b]);
      cRunLo[b] = first ? low[b] : MathMin(cRunLo[b - 1], low[b]);
      h = cRunHi[b];
      l = cRunLo[b];
      int kd = FindDay(key);
      dayOpen = kd >= 0 ? g_day[kd].open : open[b];
      return true;
     }
   int k = FindDay(key);
   if(k < 0)
      return false;
   //--- from M15 bars that end inside this chart bar or earlier in the day
   datetime end = time[b] + PeriodSeconds();
   MqlRates r[];
   datetime dayStart = time[b];
   while(DayKey(dayStart - 60) == key && dayStart > time[b] - 2 * 86400)
      dayStart -= 900;
   int n = CopyRates(_Symbol, PERIOD_M15, dayStart, end - 1, r);
   if(n <= 0)
      return false;
   h = -DBL_MAX;
   l = DBL_MAX;
   for(int i = 0; i < n; i++)
     {
      if(DayKey(r[i].time) != key)
         continue;
      h = MathMax(h, r[i].high);
      l = MathMin(l, r[i].low);
     }
   dayOpen = g_day[k].open;
   return h > -DBL_MAX;
  }

void Notify(const string text)
  {
   Alert(text);
   if(InpPush)
      SendNotification(text);
  }

void SetEmpty(const int b)
  {
   bHiLine[b] = EMPTY_VALUE;
   bLoLine[b] = EMPTY_VALUE;
   bHi[b] = EMPTY_VALUE;
   bLo[b] = EMPTY_VALUE;
   bAdr[b] = EMPTY_VALUE;
   bUsed[b] = EMPTY_VALUE;
   bRange[b] = EMPTY_VALUE;
  }

void CalcBar(const int b, const datetime &time[], const double &open[], const double &high[], const double &low[], const datetime firstDraw)
  {
   SetEmpty(b);
   long key = DayKey(time[b]);
   double h = 0, l = 0, o = 0;
   //--- the chart-bar path must run on every bar (it carries the day's running high / low forward)
   if(!g_chartBars && time[b] < firstDraw)
      return;
   bool ok = RunningHL(b, time, high, low, key, h, l, o, open);
   if(time[b] < firstDraw || !ok)
      return;
   int k = FindDay(key);
   if(k < 0)
      return;
   double adr = AdrOf(k);
   if(adr == EMPTY_VALUE || adr <= 0)
      return;
   double hiV, loV;
   if(InpProjection == ADR_FROM_EXTREMES)
     {
      hiV = l + adr;
      loV = h - adr;
     }
   else
     {
      hiV = o + adr / 2.0;
      loV = o - adr / 2.0;
     }
   bHi[b] = hiV;
   bLo[b] = loV;
   bAdr[b] = adr;
   bRange[b] = h - l;
   bUsed[b] = 100.0 * (h - l) / adr;
   //--- drawn lines: empty on the first bar of a day, so there is no vertical step between days
   bool first = b == 0 || DayKey(time[b - 1]) != key;
   bHiLine[b] = first ? EMPTY_VALUE : hiV;
   bLoLine[b] = first ? EMPTY_VALUE : loV;
  }

string Pts(const double v)
  {
   if(v == EMPTY_VALUE)
      return "-";
   return DoubleToString(v, _Digits);
  }

void Panel(const int last, const datetime &time[])
  {
   if(!g_draw || !InpPanel)
      return;
   long key = DayKey(time[last]);
   int k = FindDay(key);
   string lines[7];
   lines[0] = "ADR (" + IntegerToString(InpDays) + "): " + Pts(bAdr[last]);
   lines[1] = "ADR 5 / 10 / 20: " + (k >= 0 ? Pts(AdrN(k, 5)) + " / " + Pts(AdrN(k, 10)) + " / " + Pts(AdrN(k, 20)) : "-");
   lines[2] = "Today's range: " + Pts(bRange[last]);
   lines[3] = "Range used: " + (bUsed[last] == EMPTY_VALUE ? "-" : DoubleToString(bUsed[last], 0) + " %");
   double up = EMPTY_VALUE, dn = EMPTY_VALUE;
   if(bHi[last] != EMPTY_VALUE)
     {
      double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
      up = MathMax(0.0, bHi[last] - bid);
      dn = MathMax(0.0, bid - bLo[last]);
     }
   lines[4] = "To ADR high: " + Pts(up);
   lines[5] = "To ADR low: " + Pts(dn);
   lines[6] = "";
   bool right = InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER;
   //--- a white box behind the text, so candles never cover it
   int width = 0;
   for(int i = 0; i < 6; i++)
      width = MathMax(width, StringLen(lines[i]));
   width = (int)(width * InpFont * 0.75) + 16;
   string bg = g_pfx + "bg";
   if(ObjectFind(0, bg) < 0)
     {
      ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, bg, OBJPROP_CORNER, InpCorner);
      ObjectSetInteger(0, bg, OBJPROP_BGCOLOR, clrWhite);
      ObjectSetInteger(0, bg, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, bg, OBJPROP_COLOR, clrSilver);
      ObjectSetInteger(0, bg, OBJPROP_BACK, false);
      ObjectSetInteger(0, bg, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, bg, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, bg, OBJPROP_XDISTANCE, right ? 4 + width : 4);
   ObjectSetInteger(0, bg, OBJPROP_YDISTANCE, 14);
   ObjectSetInteger(0, bg, OBJPROP_XSIZE, width);
   ObjectSetInteger(0, bg, OBJPROP_YSIZE, 6 * (InpFont + 8) + 10);
   for(int i = 0; i < 6; i++)
     {
      string nm = g_pfx + "p" + IntegerToString(i);
      if(ObjectFind(0, nm) < 0)
        {
         ObjectCreate(0, nm, OBJ_LABEL, 0, 0, 0);
         ObjectSetInteger(0, nm, OBJPROP_CORNER, InpCorner);
         ObjectSetInteger(0, nm, OBJPROP_ANCHOR, right ? ANCHOR_RIGHT_UPPER : ANCHOR_LEFT_UPPER);
         ObjectSetInteger(0, nm, OBJPROP_XDISTANCE, 10);
         ObjectSetInteger(0, nm, OBJPROP_YDISTANCE, 20 + i * (InpFont + 8));
         ObjectSetInteger(0, nm, OBJPROP_FONTSIZE, InpFont);
         ObjectSetString(0, nm, OBJPROP_FONT, "Arial");
         ObjectSetInteger(0, nm, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, nm, OBJPROP_HIDDEN, true);
        }
      ObjectSetInteger(0, nm, OBJPROP_COLOR, (i == 3 && bUsed[last] != EMPTY_VALUE && bUsed[last] >= 100.0) ? clrOrangeRed : InpPanelColor);
      ObjectSetString(0, nm, OBJPROP_TEXT, lines[i]);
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
   if(rates_total < 2)
      return 0;
   datetime firstDraw = time[rates_total - 1] - (datetime)InpHistory * 86400;
   if(prev_calculated == 0)
     {
      ArrayResize(g_day, 0);
      g_m15Done = 0;
      g_from = firstDraw - (datetime)(InpDays * 2 + 30) * 86400;
      g_lastEvt = -1;
      ObjectsDeleteAll(0, g_pfx);
     }
   if(!UpdateM15())
      return 0;
   int start = prev_calculated == 0 ? 0 : prev_calculated - 1;
   for(int b = start; b < rates_total; b++)
     {
      CalcBar(b, time, open, high, low, firstDraw);
     }
   //--- alerts on closed bars only, once per day
   for(int b = MathMax(g_lastEvt + 1, 0); b < rates_total - 1; b++)
     {
      g_lastEvt = b;
      if(prev_calculated == 0 || b != rates_total - 2 || bUsed[b] == EMPTY_VALUE)
         continue;
      long key = DayKey(time[b]);
      if(InpAlert100 && bUsed[b] >= 100.0 && g_alertDay100 != key)
        {
         g_alertDay100 = key;
         Notify(StringFormat("ADR Levels %s: today's range reached %.0f %% of the %d-day ADR", _Symbol, bUsed[b], InpDays));
        }
      else
         if(InpAlert80 && bUsed[b] >= 80.0 && g_alertDay80 != key && g_alertDay100 != key)
           {
            g_alertDay80 = key;
            Notify(StringFormat("ADR Levels %s: today's range reached %.0f %% of the %d-day ADR", _Symbol, bUsed[b], InpDays));
           }
     }
   if(g_draw)
     {
      ulong now = GetTickCount64();
      if(prev_calculated == 0 || now - g_lastPanel > 500)
        {
         g_lastPanel = now;
         Panel(rates_total - 1, time);
        }
     }
   return rates_total;
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//|                                       RangeExpansionClock.mq5    |
//|                              Copyright 2026, Oluwasomidotun Akindipe |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Oluwasomidotun Akindipe"
#property link      "https://www.mql5.com"
#property version   "1.00"
#property description "Shows which hours of the day historically build most of the day's range, and tracks today's pace against that profile"
#property indicator_chart_window
#property indicator_plots 0

//--- NOTE ON ARCHITECTURE:
//--- This panel is driven by a chosen working timeframe (InpWorkTimeframe,
//--- H1 by default), not necessarily the chart's own timeframe. A one-time
//--- backfill walks InpLookbackDays of history ONCE, on OnInit, to seed the
//--- hour-of-day averages. After that, work happens only when a NEW bar of
//--- InpWorkTimeframe closes (detected via a simple time-stamp comparison) -
//--- there is no re-scanning of history on every tick.

input group "History";
input ENUM_TIMEFRAMES InpWorkTimeframe = PERIOD_H1;
input int             InpLookbackDays  = 40;

input group "Panel";
input ENUM_BASE_CORNER InpCorner  = CORNER_LEFT_UPPER;
input int              InpCornerX = 20;
input int              InpCornerY = 20;
input int              InpBarWidth  = 10;
input int              InpBarMaxH  = 80;

//--- globals
string g_prefix;

double g_bucketSum[24];     // running sum of hourly range-contribution fractions
int    g_bucketCount[24];   // how many finalized days contributed to each hour
double g_avgDayRangeSum  = 0.0;
int    g_avgDayRangeCount = 0;

double   g_hourEndRange[24]; // running range (high-low) as of end of each hour, current day
bool     g_hourSeen[24];
double   g_dayRunHigh = 0.0;
double   g_dayRunLow  = 0.0;
bool     g_dayHasData = false;
datetime g_dayDate     = 0;

datetime g_lastBarTime = 0;

//+------------------------------------------------------------------+
int HourOfDay(const datetime t)
  {
   MqlDateTime s;
   TimeToStruct(t, s);
   return s.hour;
  }

//+------------------------------------------------------------------+
void StartNewDay(const datetime dayStart)
  {
   g_dayDate     = dayStart;
   g_dayHasData  = false;
   g_dayRunHigh  = 0.0;
   g_dayRunLow   = 0.0;
   for(int h = 0; h < 24; h++)
     {
      g_hourEndRange[h] = 0.0;
      g_hourSeen[h]      = false;
     }
  }

//+------------------------------------------------------------------+
void FinalizeDay()
  {
   if(!g_dayHasData)
      return;

   double totalRange = g_dayRunHigh - g_dayRunLow;
   if(totalRange <= 0.0)
      return;

   double prevRange = 0.0;
   for(int h = 0; h < 24; h++)
     {
      if(!g_hourSeen[h])
         continue;
      double contribution = (g_hourEndRange[h] - prevRange) / totalRange;
      if(contribution < 0.0)
         contribution = 0.0;
      g_bucketSum[h]   += contribution;
      g_bucketCount[h] += 1;
      prevRange = g_hourEndRange[h];
     }

   g_avgDayRangeSum   += totalRange;
   g_avgDayRangeCount += 1;
  }

//+------------------------------------------------------------------+
void ProcessBarAtShift(const int shift)
  {
   datetime t = iTime(_Symbol, InpWorkTimeframe, shift);
   if(t == 0)
      return;

   datetime barDay = t - (t % 86400);

   if(g_dayDate == 0)
      StartNewDay(barDay);
   else if(barDay != g_dayDate)
     {
      FinalizeDay();
      StartNewDay(barDay);
     }

   double h = iHigh(_Symbol, InpWorkTimeframe, shift);
   double l = iLow(_Symbol, InpWorkTimeframe, shift);

   if(!g_dayHasData)
     {
      g_dayRunHigh = h;
      g_dayRunLow  = l;
      g_dayHasData = true;
     }
   else
     {
      if(h > g_dayRunHigh) g_dayRunHigh = h;
      if(l < g_dayRunLow)  g_dayRunLow  = l;
     }

   int hourIdx = HourOfDay(t);
   g_hourEndRange[hourIdx] = g_dayRunHigh - g_dayRunLow;
   g_hourSeen[hourIdx]      = true;
  }

//+------------------------------------------------------------------+
void BackfillHistory()
  {
   int barsPerDay = (int)(86400 / PeriodSeconds(InpWorkTimeframe));
   if(barsPerDay <= 0)
      barsPerDay = 24;

   int totalBars = InpLookbackDays * barsPerDay;
   int available = iBars(_Symbol, InpWorkTimeframe);
   if(totalBars > available - 1)
      totalBars = available - 1;
   if(totalBars < 1)
      return;

   for(int shift = totalBars; shift >= 1; shift--)
      ProcessBarAtShift(shift);

   // Current day stays "in progress" - do not finalize it here.
  }

//+------------------------------------------------------------------+
color BarShade(const bool isCurrentHour)
  {
   return isCurrentHour ? clrOrange : (color)C'220,220,220';
  }

//+------------------------------------------------------------------+
void EnsureRect(const string name)
  {
   if(ObjectFind(ChartID(), name) < 0)
     {
      ObjectCreate(ChartID(), name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(ChartID(), name, OBJPROP_CORNER, InpCorner);
      ObjectSetInteger(ChartID(), name, OBJPROP_BACK, false);
      ObjectSetInteger(ChartID(), name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
     }
  }

//+------------------------------------------------------------------+
void UpdatePanel()
  {
   string nameTitle = g_prefix + "Title";
   if(ObjectFind(ChartID(), nameTitle) < 0)
     {
      ObjectCreate(ChartID(), nameTitle, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(ChartID(), nameTitle, OBJPROP_CORNER, InpCorner);
      ObjectSetInteger(ChartID(), nameTitle, OBJPROP_XDISTANCE, InpCornerX);
      ObjectSetInteger(ChartID(), nameTitle, OBJPROP_YDISTANCE, InpCornerY);
      ObjectSetString(ChartID(), nameTitle, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(ChartID(), nameTitle, OBJPROP_FONTSIZE, 9);
      ObjectSetInteger(ChartID(), nameTitle, OBJPROP_COLOR, clrSilver);
     }

   int curHour = HourOfDay(TimeCurrent());

   double expectedCumulative = 0.0;
   for(int h = 0; h <= curHour; h++)
      if(g_bucketCount[h] > 0)
         expectedCumulative += g_bucketSum[h] / g_bucketCount[h];

   double avgDayRange = (g_avgDayRangeCount > 0) ? g_avgDayRangeSum / g_avgDayRangeCount : 0.0;
   double todayRange   = g_dayHasData ? (g_dayRunHigh - g_dayRunLow) : 0.0;
   double todayPct      = (avgDayRange > 0.0) ? (todayRange / avgDayRange) * 100.0 : 0.0;

   string txt = StringFormat("Range Expansion Clock (hour %02d)\nToday built: %.0f%%   Typical by now: %.0f%%",
                              curHour, todayPct, expectedCumulative * 100.0);
   ObjectSetString(ChartID(), nameTitle, OBJPROP_TEXT, txt);

   int baseY = InpCornerY + 34;
   for(int h = 0; h < 24; h++)
     {
      double frac = (g_bucketCount[h] > 0) ? (g_bucketSum[h] / g_bucketCount[h]) : 0.0;
      int barH = (int)MathRound(frac * InpBarMaxH * 6.0); // *6 ~ typical hour is well under 1/6 of range
      if(barH > InpBarMaxH) barH = InpBarMaxH;
      if(barH < 1) barH = 1;

      string nameBar = g_prefix + "Bar" + IntegerToString(h);
      EnsureRect(nameBar);
      ObjectSetInteger(ChartID(), nameBar, OBJPROP_XDISTANCE, InpCornerX + h * InpBarWidth);
      ObjectSetInteger(ChartID(), nameBar, OBJPROP_YDISTANCE, baseY + (InpBarMaxH - barH));
      ObjectSetInteger(ChartID(), nameBar, OBJPROP_XSIZE, InpBarWidth - 1);
      ObjectSetInteger(ChartID(), nameBar, OBJPROP_YSIZE, barH);
      ObjectSetInteger(ChartID(), nameBar, OBJPROP_BGCOLOR, BarShade(h == curHour));
      ObjectSetInteger(ChartID(), nameBar, OBJPROP_COLOR, BarShade(h == curHour));
     }

   ChartRedraw(ChartID());
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   g_prefix = "REC_" + IntegerToString((int)ChartID()) + "_";

   for(int h = 0; h < 24; h++)
     {
      g_bucketSum[h]   = 0.0;
      g_bucketCount[h] = 0;
     }

   IndicatorSetString(INDICATOR_SHORTNAME, "RangeExpansionClock");

   BackfillHistory();
   g_lastBarTime = iTime(_Symbol, InpWorkTimeframe, 0);
   UpdatePanel();

   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
  {
   datetime t0 = iTime(_Symbol, InpWorkTimeframe, 0);

   if(t0 != g_lastBarTime && g_lastBarTime != 0)
     {
      ProcessBarAtShift(1); // the bar that just closed
      g_lastBarTime = t0;
     }
   else if(g_lastBarTime == 0)
      g_lastBarTime = t0;

   UpdatePanel();

   return rates_total;
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(ChartID(), g_prefix);
   ChartRedraw(ChartID());
  }
//+------------------------------------------------------------------+

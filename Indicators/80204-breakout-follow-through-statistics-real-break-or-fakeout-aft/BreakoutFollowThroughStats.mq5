//+------------------------------------------------------------------+
//|                              BreakoutFollowThroughStats.mq5      |
//|                              Copyright 2026, Oluwasomidotun Akindipe |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Oluwasomidotun Akindipe"
#property link      "https://www.mql5.com"
#property version   "1.00"
#property description "Scores whether a new N-bar high or low turns into a real breakout or a fakeout, bar by bar"
#property indicator_chart_window
#property indicator_plots 0

//--- NOTE ON ARCHITECTURE:
//--- A one-time backfill (OnInit) replays InpLookbackBars of history ONCE
//--- to seed the statistics. From then on, only the bar that just closed
//--- on InpWorkTimeframe is examined per update - a new N-bar extreme is
//--- a rare event relative to total bars, so the "pending" list used to
//--- track outcomes never grows large, and nothing here re-scans history
//--- on every tick.

input group "Breakout Detection";
input ENUM_TIMEFRAMES InpWorkTimeframe = PERIOD_H1;
input int             InpRangeBars    = 20;   // the "N" in N-bar high/low

input group "Classification";
input int    InpEvalBars               = 5;    // bars allowed to resolve a breakout
input double InpFollowThroughBufferFrac = 0.25; // fraction of the N-bar range = confirmation buffer

input group "History";
input int InpLookbackBars = 3000;

input group "Markers";
input int InpMaxMarkers = 40;

input group "Panel";
input ENUM_BASE_CORNER InpCorner  = CORNER_LEFT_UPPER;
input int              InpCornerX = 20;
input int              InpCornerY = 20;

//--- aggregate stats
long g_highBreakouts = 0, g_highFollow = 0, g_highFake = 0;
long g_lowBreakouts  = 0, g_lowFollow  = 0, g_lowFake  = 0;

struct PendingBO
  {
   double level;
   double buffer;
   bool   isHighBreak;
   int    barsLeft;
   string markerName;
  };
PendingBO g_pending[];

string g_markerQueue[]; // FIFO of marker names, for the InpMaxMarkers cap

string   g_prefix;
datetime g_lastBarTime = 0;

//+------------------------------------------------------------------+
void PushMarker(const string name)
  {
   int n = ArraySize(g_markerQueue);
   ArrayResize(g_markerQueue, n + 1);
   g_markerQueue[n] = name;

   while(ArraySize(g_markerQueue) > InpMaxMarkers)
     {
      ObjectDelete(ChartID(), g_markerQueue[0]);
      int m = ArraySize(g_markerQueue);
      for(int i = 0; i < m - 1; i++)
         g_markerQueue[i] = g_markerQueue[i + 1];
      ArrayResize(g_markerQueue, m - 1);
     }
  }

//+------------------------------------------------------------------+
string DrawMarker(const int shift, const bool isHighBreak)
  {
   datetime t = iTime(_Symbol, InpWorkTimeframe, shift);
   double   h = iHigh(_Symbol, InpWorkTimeframe, shift);
   double   l = iLow(_Symbol, InpWorkTimeframe, shift);
   double   nudge = (h - l) * 0.6;
   if(nudge <= 0.0)
      nudge = 10.0 * _Point;

   string name = g_prefix + "Mk" + IntegerToString(shift) + "_" + IntegerToString((int)t);
   ObjectCreate(ChartID(), name, OBJ_ARROW, 0, t, isHighBreak ? h + nudge : l - nudge);
   ObjectSetInteger(ChartID(), name, OBJPROP_ARROWCODE, isHighBreak ? 233 : 234);
   ObjectSetInteger(ChartID(), name, OBJPROP_COLOR, clrSilver); // unresolved = mid gray
   ObjectSetInteger(ChartID(), name, OBJPROP_WIDTH, 1);

   PushMarker(name);
   return name;
  }

//+------------------------------------------------------------------+
void MarkResolved(const string name, const bool followThrough)
  {
   if(ObjectFind(ChartID(), name) < 0)
      return;
   ObjectSetInteger(ChartID(), name, OBJPROP_COLOR, followThrough ? clrWhite : (color)C'110,110,110');
   ObjectSetInteger(ChartID(), name, OBJPROP_WIDTH, followThrough ? 3 : 1);
  }

//+------------------------------------------------------------------+
void RemovePending(const int idx)
  {
   int n = ArraySize(g_pending);
   for(int i = idx; i < n - 1; i++)
      g_pending[i] = g_pending[i + 1];
   ArrayResize(g_pending, n - 1);
  }

//+------------------------------------------------------------------+
void AdvancePending(const double close)
  {
   for(int i = ArraySize(g_pending) - 1; i >= 0; i--)
     {
      PendingBO p = g_pending[i];

      if(p.isHighBreak)
        {
         if(close >= p.level + p.buffer)
           {
            g_highFollow++;
            MarkResolved(p.markerName, true);
            RemovePending(i);
            continue;
           }
         if(close <= p.level - p.buffer)
           {
            g_highFake++;
            MarkResolved(p.markerName, false);
            RemovePending(i);
            continue;
           }
        }
      else
        {
         if(close <= p.level - p.buffer)
           {
            g_lowFollow++;
            MarkResolved(p.markerName, true);
            RemovePending(i);
            continue;
           }
         if(close >= p.level + p.buffer)
           {
            g_lowFake++;
            MarkResolved(p.markerName, false);
            RemovePending(i);
            continue;
           }
        }

      g_pending[i].barsLeft--;
      if(g_pending[i].barsLeft <= 0)
        {
         // ran out of room without a clean confirmation -> counts as a fakeout
         if(p.isHighBreak) g_highFake++; else g_lowFake++;
         MarkResolved(p.markerName, false);
         RemovePending(i);
        }
     }
  }

//+------------------------------------------------------------------+
void AddPending(const double level, const bool isHighBreak, const double buffer, const int shift)
  {
   string mk = DrawMarker(shift, isHighBreak);

   int n = ArraySize(g_pending);
   ArrayResize(g_pending, n + 1);
   g_pending[n].level       = level;
   g_pending[n].buffer      = buffer;
   g_pending[n].isHighBreak = isHighBreak;
   g_pending[n].barsLeft    = InpEvalBars;
   g_pending[n].markerName  = mk;
  }

//+------------------------------------------------------------------+
void ProcessBarAtShift(const int shift)
  {
   int available = iBars(_Symbol, InpWorkTimeframe);
   if(shift + InpRangeBars + 1 > available - 1)
      return; // not enough history behind this bar yet

   double priorHigh = -DBL_MAX, priorLow = DBL_MAX;
   for(int k = shift + 1; k <= shift + InpRangeBars; k++)
     {
      double h = iHigh(_Symbol, InpWorkTimeframe, k);
      double l = iLow(_Symbol, InpWorkTimeframe, k);
      if(h > priorHigh) priorHigh = h;
      if(l < priorLow)  priorLow  = l;
     }

   double thisHigh  = iHigh (_Symbol, InpWorkTimeframe, shift);
   double thisLow   = iLow  (_Symbol, InpWorkTimeframe, shift);
   double thisClose = iClose(_Symbol, InpWorkTimeframe, shift);

   AdvancePending(thisClose);

   double buf = (priorHigh - priorLow) * InpFollowThroughBufferFrac;
   if(buf <= 0.0)
      buf = 10.0 * _Point;

   if(thisHigh > priorHigh)
     {
      g_highBreakouts++;
      AddPending(priorHigh, true, buf, shift);
     }
   if(thisLow < priorLow)
     {
      g_lowBreakouts++;
      AddPending(priorLow, false, buf, shift);
     }
  }

//+------------------------------------------------------------------+
void BackfillHistory()
  {
   int available = iBars(_Symbol, InpWorkTimeframe);
   int totalBars = InpLookbackBars;
   if(totalBars > available - InpRangeBars - 2)
      totalBars = available - InpRangeBars - 2;
   if(totalBars < 1)
      return;

   for(int shift = totalBars; shift >= 1; shift--)
      ProcessBarAtShift(shift);
  }

//+------------------------------------------------------------------+
string PctOrNA(const long part, const long total, const int minSample)
  {
   if(total < minSample)
      return "n/a";
   return StringFormat("%.0f%%", (double)part / (double)total * 100.0);
  }

//+------------------------------------------------------------------+
void UpdatePanel()
  {
   string name = g_prefix + "Summary";
   if(ObjectFind(ChartID(), name) < 0)
     {
      ObjectCreate(ChartID(), name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(ChartID(), name, OBJPROP_CORNER, InpCorner);
      ObjectSetInteger(ChartID(), name, OBJPROP_XDISTANCE, InpCornerX);
      ObjectSetInteger(ChartID(), name, OBJPROP_YDISTANCE, InpCornerY);
      ObjectSetString(ChartID(), name, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(ChartID(), name, OBJPROP_FONTSIZE, 9);
      ObjectSetInteger(ChartID(), name, OBJPROP_COLOR, clrSilver);
     }

   string txt = StringFormat(
      "Breakout Follow-Through Stats (N=%d)\nNew-High breaks: follow %s / fake %s (n=%d)\nNew-Low  breaks: follow %s / fake %s (n=%d)\nPending: %d",
      InpRangeBars,
      PctOrNA(g_highFollow, g_highFollow + g_highFake, 10), PctOrNA(g_highFake, g_highFollow + g_highFake, 10), (int)(g_highFollow + g_highFake),
      PctOrNA(g_lowFollow,  g_lowFollow  + g_lowFake,  10), PctOrNA(g_lowFake,  g_lowFollow  + g_lowFake,  10), (int)(g_lowFollow + g_lowFake),
      ArraySize(g_pending));

   ObjectSetString(ChartID(), name, OBJPROP_TEXT, txt);
   ChartRedraw(ChartID());
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   g_prefix = "BFTS_" + IntegerToString((int)ChartID()) + "_";

   IndicatorSetString(INDICATOR_SHORTNAME, "BreakoutFollowThroughStats");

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
      UpdatePanel();
     }
   else if(g_lastBarTime == 0)
      g_lastBarTime = t0;

   return rates_total;
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(ChartID(), g_prefix);
   ChartRedraw(ChartID());
  }
//+------------------------------------------------------------------+

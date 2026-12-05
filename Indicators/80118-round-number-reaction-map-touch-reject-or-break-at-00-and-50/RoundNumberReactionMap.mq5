//+------------------------------------------------------------------+
//|                                   RoundNumberReactionMap.mq5     |
//|                              Copyright 2026, Oluwasomidotun Akindipe |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Oluwasomidotun Akindipe"
#property link      "https://www.mql5.com"
#property version   "1.00"
#property description "Scores how often price touches, rejects or breaks round '00' and '50' levels, and maps the nearest ones"
#property indicator_chart_window
#property indicator_plots 0

//--- NOTE ON ARCHITECTURE:
//--- A one-time backfill (OnInit) walks InpLookbackBars of history ONCE to
//--- seed the touch/reject/break statistics. After that, only the bar that
//--- just closed on InpWorkTimeframe is processed per update - detected via
//--- a time-stamp comparison, not a re-scan. A small list of "pending"
//--- touches (price currently sitting at a level, outcome not yet decided)
//--- is advanced one bar at a time; it never grows past a handful of
//--- entries since touches are rare relative to total bars.

input group "Levels";
input ENUM_TIMEFRAMES InpWorkTimeframe   = PERIOD_H1;
input int             InpVisibleLevels   = 4;     // levels shown above/below price

input group "Classification";
input int    InpEvalBars         = 3;     // bars allowed to resolve touch/reject/break
input double InpBreakBufferFrac  = 0.15;  // fraction of a half-step beyond the level = confirmed break
input int    InpMinSample        = 10;    // minimum touches before showing a level's stats

input group "History";
input int InpLookbackBars = 3000;

input group "Panel";
input ENUM_BASE_CORNER InpCorner  = CORNER_LEFT_UPPER;
input int              InpCornerX = 20;
input int              InpCornerY = 20;

//--- level classification stats, aggregated by level TYPE (00 vs 50)
long   g_touch00 = 0, g_reject00 = 0, g_break00 = 0;
long   g_touch50 = 0, g_reject50 = 0, g_break50 = 0;

//--- per-individual-level stats, for the nearby level map
struct LevelStat
  {
   double level;
   bool   isFull;
   int    touches;
   int    rejects;
   int    breaks;
  };
LevelStat g_levelStats[];

//--- in-flight touches awaiting a verdict
struct PendingTouch
  {
   double level;
   bool   isFull;
   bool   fromAbove;
   int    barsLeft;
  };
PendingTouch g_pending[];

string   g_prefix;
datetime g_lastBarTime = 0;

//+------------------------------------------------------------------+
double Log10(const double x) { return MathLog(x) / MathLog(10.0); }

double AutoFullStep(const double price)
  {
   if(price <= 0.0) return 0.0001;
   double step = MathPow(10.0, MathFloor(Log10(price)) - 2.0);
   if(step <= 0.0) return 0.0001;
   return step;
  }

//+------------------------------------------------------------------+
int FindLevelStat(const double level)
  {
   double eps = AutoFullStep(level) * 0.001;
   int n = ArraySize(g_levelStats);
   for(int i = 0; i < n; i++)
      if(MathAbs(g_levelStats[i].level - level) < eps)
         return i;
   return -1;
  }

//+------------------------------------------------------------------+
int RegisterLevel(const double level, const bool isFull)
  {
   int idx = FindLevelStat(level);
   if(idx >= 0)
      return idx;

   int n = ArraySize(g_levelStats);
   ArrayResize(g_levelStats, n + 1);
   g_levelStats[n].level   = level;
   g_levelStats[n].isFull  = isFull;
   g_levelStats[n].touches = 0;
   g_levelStats[n].rejects = 0;
   g_levelStats[n].breaks  = 0;
   return n;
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
void ResolvePending(const int idx, const bool wasBreak)
  {
   PendingTouch p = g_pending[idx];

   int si = FindLevelStat(p.level);
   if(si >= 0)
     {
      if(wasBreak) g_levelStats[si].breaks++;
      else         g_levelStats[si].rejects++;
     }

   if(p.isFull)
     {
      if(wasBreak) g_break00++; else g_reject00++;
     }
   else
     {
      if(wasBreak) g_break50++; else g_reject50++;
     }

   RemovePending(idx);
  }

//+------------------------------------------------------------------+
void AdvancePending(const double close)
  {
   double halfStep = AutoFullStep(close) / 2.0;
   double buffer   = halfStep * InpBreakBufferFrac;

   for(int i = ArraySize(g_pending) - 1; i >= 0; i--)
     {
      PendingTouch p = g_pending[i];

      bool brokeThrough = p.fromAbove ? (close <= p.level - buffer)
                                       : (close >= p.level + buffer);
      bool rejectedAway = p.fromAbove ? (close >= p.level + buffer)
                                       : (close <= p.level - buffer);

      if(brokeThrough)
        {
         ResolvePending(i, true);
         continue;
        }
      if(rejectedAway)
        {
         ResolvePending(i, false);
         continue;
        }

      g_pending[i].barsLeft--;
      if(g_pending[i].barsLeft <= 0)
         ResolvePending(i, false); // ran out of room without a clean break -> counts as reject
     }
  }

//+------------------------------------------------------------------+
bool IsPending(const double level)
  {
   int n = ArraySize(g_pending);
   for(int i = 0; i < n; i++)
     {
      double eps = AutoFullStep(level) * 0.001;
      if(MathAbs(g_pending[i].level - level) < eps)
         return true;
     }
   return false;
  }

//+------------------------------------------------------------------+
void DetectNewTouches(const double open, const double high, const double low, const double close)
  {
   double fullStep = AutoFullStep(close);
   double halfStep = fullStep / 2.0;
   if(halfStep <= 0.0)
      return;

   long kMin = (long)MathCeil(low  / halfStep);
   long kMax = (long)MathFloor(high / halfStep);
   if(kMax - kMin > 20) // sanity guard against freak bars / bad data
      kMax = kMin + 20;

   for(long k = kMin; k <= kMax; k++)
     {
      double level  = (double)k * halfStep;
      bool   isFull = (k % 2 == 0);

      if(IsPending(level))
         continue;

      int si = RegisterLevel(level, isFull);
      g_levelStats[si].touches++;

      if(isFull) g_touch00++; else g_touch50++;

      bool fromAbove = (open > level);

      int n = ArraySize(g_pending);
      ArrayResize(g_pending, n + 1);
      g_pending[n].level     = level;
      g_pending[n].isFull    = isFull;
      g_pending[n].fromAbove = fromAbove;
      g_pending[n].barsLeft  = InpEvalBars;
     }
  }

//+------------------------------------------------------------------+
void ProcessBarAtShift(const int shift)
  {
   datetime t = iTime(_Symbol, InpWorkTimeframe, shift);
   if(t == 0)
      return;

   double o = iOpen (_Symbol, InpWorkTimeframe, shift);
   double h = iHigh (_Symbol, InpWorkTimeframe, shift);
   double l = iLow  (_Symbol, InpWorkTimeframe, shift);
   double c = iClose(_Symbol, InpWorkTimeframe, shift);

   AdvancePending(c);
   DetectNewTouches(o, h, l, c);
  }

//+------------------------------------------------------------------+
void BackfillHistory()
  {
   int available = iBars(_Symbol, InpWorkTimeframe);
   int totalBars = InpLookbackBars;
   if(totalBars > available - 1)
      totalBars = available - 1;
   if(totalBars < 1)
      return;

   for(int shift = totalBars; shift >= 1; shift--)
      ProcessBarAtShift(shift);
  }

//+------------------------------------------------------------------+
void EnsureLabel(const string name)
  {
   if(ObjectFind(ChartID(), name) < 0)
     {
      ObjectCreate(ChartID(), name, OBJ_LABEL, 0, 0, 0);
      ObjectSetString(ChartID(), name, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(ChartID(), name, OBJPROP_FONTSIZE, 8);
     }
  }

//+------------------------------------------------------------------+
string PctOrNA(const int part, const int total)
  {
   if(total < InpMinSample)
      return "n/a";
   return StringFormat("%.0f%%", (double)part / (double)total * 100.0);
  }

//+------------------------------------------------------------------+
void UpdateSummaryPanel()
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

   long tot00 = g_reject00 + g_break00;
   long tot50 = g_reject50 + g_break50;

   string txt = StringFormat("Round Number Reaction Map\n00-levels: reject %s / break %s (n=%d)\n50-levels: reject %s / break %s (n=%d)",
                              PctOrNA((int)g_reject00, (int)tot00), PctOrNA((int)g_break00, (int)tot00), (int)tot00,
                              PctOrNA((int)g_reject50, (int)tot50), PctOrNA((int)g_break50, (int)tot50), (int)tot50);
   ObjectSetString(ChartID(), name, OBJPROP_TEXT, txt);
  }

//+------------------------------------------------------------------+
void RebuildLevelMap()
  {
   double price   = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double fullStep = AutoFullStep(price);
   double halfStep = fullStep / 2.0;
   if(halfStep <= 0.0)
      return;

   long centerK = (long)MathRound(price / halfStep);
   int  shown   = 0;

   for(long k = centerK - InpVisibleLevels; k <= centerK + InpVisibleLevels; k++)
     {
      double level  = (double)k * halfStep;
      bool   isFull = (k % 2 == 0);

      string lineName = g_prefix + "Line" + IntegerToString(k);
      if(ObjectFind(ChartID(), lineName) < 0)
        {
         ObjectCreate(ChartID(), lineName, OBJ_HLINE, 0, 0, level);
         ObjectSetInteger(ChartID(), lineName, OBJPROP_COLOR, clrSilver);
        }
      ObjectSetDouble(ChartID(), lineName, OBJPROP_PRICE, level);
      ObjectSetInteger(ChartID(), lineName, OBJPROP_WIDTH, isFull ? 2 : 1);
      ObjectSetInteger(ChartID(), lineName, OBJPROP_STYLE, isFull ? STYLE_SOLID : STYLE_DOT);

      int si = FindLevelStat(level);
      string statTxt;
      if(si >= 0 && g_levelStats[si].touches >= InpMinSample)
        {
         int tt = g_levelStats[si].touches;
         statTxt = StringFormat("%.5f  R:%s B:%s (n=%d)", level,
                                 PctOrNA(g_levelStats[si].rejects, tt),
                                 PctOrNA(g_levelStats[si].breaks,  tt), tt);
        }
      else
         statTxt = StringFormat("%.5f  n/a", level);

      string txtName = g_prefix + "Txt" + IntegerToString(k);
      EnsureLabel(txtName);
      ObjectSetInteger(ChartID(), txtName, OBJPROP_CORNER, CORNER_RIGHT_UPPER);
      ObjectSetInteger(ChartID(), txtName, OBJPROP_XDISTANCE, 20);
      ObjectSetInteger(ChartID(), txtName, OBJPROP_YDISTANCE, InpCornerY + shown * 16);
      ObjectSetString(ChartID(), txtName, OBJPROP_TEXT, statTxt);
      ObjectSetInteger(ChartID(), txtName, OBJPROP_COLOR, isFull ? clrWhite : clrSilver);

      shown++;
     }

   ChartRedraw(ChartID());
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   g_prefix = "RNRM_" + IntegerToString((int)ChartID()) + "_";

   IndicatorSetString(INDICATOR_SHORTNAME, "RoundNumberReactionMap");

   BackfillHistory();
   g_lastBarTime = iTime(_Symbol, InpWorkTimeframe, 0);

   UpdateSummaryPanel();
   RebuildLevelMap();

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
      UpdateSummaryPanel();
      RebuildLevelMap();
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

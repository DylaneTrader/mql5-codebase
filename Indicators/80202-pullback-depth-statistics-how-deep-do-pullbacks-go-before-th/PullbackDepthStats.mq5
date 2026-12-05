//+------------------------------------------------------------------+
//|                                     PullbackDepthStats.mq5       |
//|                              Copyright 2026, Oluwasomidotun Akindipe |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Oluwasomidotun Akindipe"
#property link      "https://www.mql5.com"
#property version   "1.00"
#property description "Measures how deep pullbacks run, as a fraction of the prior leg, before the trend resumes or fails"
#property indicator_chart_window
#property indicator_plots 0

//--- NOTE ON ARCHITECTURE:
//--- A small fractal check (InpSwingBars bars either side) is used ONLY
//--- once, on startup, to seed the very first leg. After that, every
//--- further leg transition is derived automatically from price action
//--- itself (a new extreme beyond the current leg = resumption, a close
//--- back past the leg's own base = failure) - no further fractal
//--- scanning is needed. A one-time backfill (OnInit) replays
//--- InpLookbackBars of history ONCE; after that only the bar that just
//--- closed is examined per update.

input group "Trend Structure";
input ENUM_TIMEFRAMES InpWorkTimeframe = PERIOD_H1;
input int             InpSwingBars     = 3;    // bars each side, used only to seed the first leg

input group "History";
input int InpLookbackBars = 3000;

input group "Panel";
input ENUM_BASE_CORNER InpCorner  = CORNER_LEFT_UPPER;
input int              InpCornerX = 20;
input int              InpCornerY = 20;
input int              InpBarWidth = 24;
input int              InpBarMaxH  = 70;

//--- depth buckets, standard retracement zones (Fibonacci-flavored)
#define NBUCKETS 6
double g_bucketHi[NBUCKETS] = {23.6, 38.2, 50.0, 61.8, 78.6, 100.01};
long   g_bucketCount[NBUCKETS];
long   g_failCount = 0; // leg base broken outright - treated separately from depth buckets

//--- leg state
int      g_dir       = 0;   // 0 = not yet established, 1 = up-leg (watching pullback down), -1 = down-leg (watching pullback up)
double   g_legA       = 0.0; // base of the leg (SL for up-leg, SH for down-leg)
double   g_legB       = 0.0; // current extreme of the leg (SH for up-leg, SL for down-leg)
double   g_pullExtreme = 0.0; // running opposite-direction extreme since g_legB was set

string   g_prefix;
datetime g_lastBarTime = 0;

//+------------------------------------------------------------------+
bool IsFractalHigh(const int shift)
  {
   double center = iHigh(_Symbol, InpWorkTimeframe, shift);
   for(int k = 1; k <= InpSwingBars; k++)
     {
      if(iHigh(_Symbol, InpWorkTimeframe, shift - k) >= center) return false;
      if(iHigh(_Symbol, InpWorkTimeframe, shift + k) >= center) return false;
     }
   return true;
  }

bool IsFractalLow(const int shift)
  {
   double center = iLow(_Symbol, InpWorkTimeframe, shift);
   for(int k = 1; k <= InpSwingBars; k++)
     {
      if(iLow(_Symbol, InpWorkTimeframe, shift - k) <= center) return false;
      if(iLow(_Symbol, InpWorkTimeframe, shift + k) <= center) return false;
     }
   return true;
  }

//+------------------------------------------------------------------+
int BucketIndex(const double depthPct)
  {
   for(int b = 0; b < NBUCKETS; b++)
      if(depthPct <= g_bucketHi[b])
         return b;
   return NBUCKETS - 1;
  }

//+------------------------------------------------------------------+
void SeedFirstLeg(const int fromShift)
  {
   // Walk forward from fromShift looking for the first alternating
   // swing-low-then-swing-high (or swing-high-then-swing-low) pair,
   // using a plain fractal check. One-time cost, bounded by the search.
   double lastLow = 0.0; bool haveLow = false; int lowShift = -1;
   double lastHigh = 0.0; bool haveHigh = false; int highShift = -1;

   for(int s = fromShift; s >= InpSwingBars + 1; s--)
     {
      if(IsFractalLow(s))
        {
         if(haveHigh && highShift > s) // a high was seen more recently (closer to present) than this low
           {
            g_dir = 1; g_legA = iLow(_Symbol, InpWorkTimeframe, s); g_legB = lastHigh;
            g_pullExtreme = g_legB;
            return;
           }
         lastLow = iLow(_Symbol, InpWorkTimeframe, s); lowShift = s; haveLow = true;
        }
      if(IsFractalHigh(s))
        {
         if(haveLow && lowShift > s)
           {
            g_dir = -1; g_legA = iHigh(_Symbol, InpWorkTimeframe, s); g_legB = lastLow;
            g_pullExtreme = g_legB;
            return;
           }
         lastHigh = iHigh(_Symbol, InpWorkTimeframe, s); highShift = s; haveHigh = true;
        }
     }
  }

//+------------------------------------------------------------------+
void ProcessBarAtShift(const int shift)
  {
   if(g_dir == 0)
      return; // waiting on SeedFirstLeg, handled separately at backfill start

   double h = iHigh(_Symbol, InpWorkTimeframe, shift);
   double l = iLow (_Symbol, InpWorkTimeframe, shift);

   if(g_dir == 1)
     {
      if(l < g_pullExtreme)
         g_pullExtreme = l;

      if(h > g_legB)
        {
         // resumption: bucket the pullback that just ended
         double range = g_legB - g_legA;
         if(range > 0.0)
           {
            double depth = (g_legB - g_pullExtreme) / range * 100.0;
            g_bucketCount[BucketIndex(depth)]++;
           }
         g_legB = h;
         g_pullExtreme = h;
        }
      else if(l < g_legA)
        {
         // failure: trend broke its own base outright
         g_failCount++;
         g_dir = -1;
         g_legA = g_legB;
         g_legB = l;
         g_pullExtreme = l;
        }
     }
   else // g_dir == -1
     {
      if(h > g_pullExtreme)
         g_pullExtreme = h;

      if(l < g_legB)
        {
         double range = g_legA - g_legB;
         if(range > 0.0)
           {
            double depth = (g_pullExtreme - g_legB) / range * 100.0;
            g_bucketCount[BucketIndex(depth)]++;
           }
         g_legB = l;
         g_pullExtreme = l;
        }
      else if(h > g_legA)
        {
         g_failCount++;
         g_dir = 1;
         g_legA = g_legB;
         g_legB = h;
         g_pullExtreme = h;
        }
     }
  }

//+------------------------------------------------------------------+
void BackfillHistory()
  {
   int available = iBars(_Symbol, InpWorkTimeframe);
   int totalBars = InpLookbackBars;
   if(totalBars > available - InpSwingBars - 2)
      totalBars = available - InpSwingBars - 2;
   if(totalBars < 1)
      return;

   SeedFirstLeg(totalBars);
   if(g_dir == 0)
      return; // not enough structure in the window to seed a leg yet

   // Find the shift where the leg was seeded and only replay bars newer than that
   int seedShift = totalBars;
   for(int s = totalBars; s >= 1; s--)
     {
      double h = iHigh(_Symbol, InpWorkTimeframe, s);
      double l = iLow (_Symbol, InpWorkTimeframe, s);
      if(g_dir == 1 && (MathAbs(h - g_legB) < _Point || MathAbs(l - g_legA) < _Point))
        { seedShift = s; }
      if(g_dir == -1 && (MathAbs(l - g_legB) < _Point || MathAbs(h - g_legA) < _Point))
        { seedShift = s; }
     }

   for(int shift = seedShift - 1; shift >= 1; shift--)
      ProcessBarAtShift(shift);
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

   long total = g_failCount;
   for(int b = 0; b < NBUCKETS; b++)
      total += g_bucketCount[b];

   double livePct = 0.0;
   if(g_dir == 1 && (g_legB - g_legA) > 0.0)
      livePct = (g_legB - g_pullExtreme) / (g_legB - g_legA) * 100.0;
   else if(g_dir == -1 && (g_legA - g_legB) > 0.0)
      livePct = (g_pullExtreme - g_legB) / (g_legA - g_legB) * 100.0;

   string txt = StringFormat("Pullback Depth Stats (n=%d resolved)\n%s leg active, current pullback: %.0f%%",
                              (int)total, (g_dir == 1 ? "Up" : (g_dir == -1 ? "Down" : "No")), livePct);
   ObjectSetString(ChartID(), nameTitle, OBJPROP_TEXT, txt);

   int baseY = InpCornerY + 34;
   for(int b = 0; b < NBUCKETS; b++)
     {
      double frac = (total > 0) ? (double)g_bucketCount[b] / (double)total : 0.0;
      int barH = (int)MathRound(frac * InpBarMaxH * 3.0);
      if(barH > InpBarMaxH) barH = InpBarMaxH;
      if(barH < 1) barH = 1;

      string nameBar = g_prefix + "Bar" + IntegerToString(b);
      EnsureRect(nameBar);
      ObjectSetInteger(ChartID(), nameBar, OBJPROP_XDISTANCE, InpCornerX + b * InpBarWidth);
      ObjectSetInteger(ChartID(), nameBar, OBJPROP_YDISTANCE, baseY + (InpBarMaxH - barH));
      ObjectSetInteger(ChartID(), nameBar, OBJPROP_XSIZE, InpBarWidth - 2);
      ObjectSetInteger(ChartID(), nameBar, OBJPROP_YSIZE, barH);
      ObjectSetInteger(ChartID(), nameBar, OBJPROP_BGCOLOR, (color)C'225,225,225');
      ObjectSetInteger(ChartID(), nameBar, OBJPROP_COLOR, (color)C'225,225,225');
     }

   string nameFail = g_prefix + "BarFail";
   EnsureRect(nameFail);
   double failFrac = (total > 0) ? (double)g_failCount / (double)total : 0.0;
   int failH = (int)MathRound(failFrac * InpBarMaxH * 3.0);
   if(failH > InpBarMaxH) failH = InpBarMaxH;
   if(failH < 1) failH = 1;
   ObjectSetInteger(ChartID(), nameFail, OBJPROP_XDISTANCE, InpCornerX + NBUCKETS * InpBarWidth);
   ObjectSetInteger(ChartID(), nameFail, OBJPROP_YDISTANCE, baseY + (InpBarMaxH - failH));
   ObjectSetInteger(ChartID(), nameFail, OBJPROP_XSIZE, InpBarWidth - 2);
   ObjectSetInteger(ChartID(), nameFail, OBJPROP_YSIZE, failH);
   ObjectSetInteger(ChartID(), nameFail, OBJPROP_BGCOLOR, clrOrange);
   ObjectSetInteger(ChartID(), nameFail, OBJPROP_COLOR, clrOrange);

   ChartRedraw(ChartID());
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   g_prefix = "PDS_" + IntegerToString((int)ChartID()) + "_";

   for(int b = 0; b < NBUCKETS; b++)
      g_bucketCount[b] = 0;

   IndicatorSetString(INDICATOR_SHORTNAME, "PullbackDepthStats");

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

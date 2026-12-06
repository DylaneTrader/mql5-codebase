//+------------------------------------------------------------------+
//|                                            EquivalenceChecker.mq5 |
//|                                         Copyright 2026, Your Name |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Your Name"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Regression harness for indicator code. Compares an incremental"
#property description "(prev_calculated, tick-by-tick) calculation with an independent"
#property description "from-scratch reference on a fixed or on the chart dataset."

//--- calculate on every tick in the Strategy Tester as well
#property tester_everytick_calculate

//--- indicator window and plots
#property indicator_separate_window
#property indicator_buffers 6
#property indicator_plots   3
#property indicator_minimum 0.0
#property indicator_maximum 20.0

//--- plot 1: error index (gray = within tolerance, white = outside tolerance)
#property indicator_label1  "Error index"
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_color1  clrDimGray,clrWhite
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//--- plots 2 and 3: shown in the Data Window only
#property indicator_label2  "Incremental"
#property indicator_type2   DRAW_NONE
#property indicator_label3  "Reference"
#property indicator_type3   DRAW_NONE

//--- number of text lines in the status panel
#define PANEL_LINES 6

//+------------------------------------------------------------------+
//| Enumerations                                                     |
//+------------------------------------------------------------------+
enum ENUM_SUBJECT
  {
   SUBJECT_SMA_RUNNING_SUM = 0, // SMA (running sum)
   SUBJECT_EMA             = 1, // EMA
   SUBJECT_WILDER_RMA      = 2  // Wilder smoothing (RMA)
  };

enum ENUM_DATASET
  {
   DATASET_CHART = 0, // Chart close prices
   DATASET_FIXED = 1  // Fixed synthetic series (function of bar time)
  };

enum ENUM_FAULT
  {
   FAULT_NONE              = 0, // None (normal operation)
   FAULT_TICK_DOUBLE_COUNT = 1, // Accumulate on every tick of the live bar
   FAULT_FLOAT32_DRIFT     = 2  // Store state with float (32-bit) precision
  };

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Test subject"
input ENUM_SUBJECT InpSubject      = SUBJECT_SMA_RUNNING_SUM; // Algorithm under test
input int          InpPeriod       = 20;                      // Averaging period (2-5000)

input group "Dataset"
input ENUM_DATASET InpDataset      = DATASET_FIXED;           // Data source for the test

input group "Equivalence check"
input double       InpTolerance    = 1.0e-9;                  // Relative tolerance (1e-15 .. 1e-3)
input int          InpVerifyBars   = 1000;                    // Bars verified from scratch at start (50-100000)

input group "Fault injection (to prove the checker works)"
input ENUM_FAULT   InpFault        = FAULT_NONE;              // Deliberate defect in the incremental path

input group "Regression digest"
input datetime     InpAnchorTime   = D'2024.01.02 00:00';     // Digest window start (bar open time)
input int          InpDigestBars   = 200;                     // Digest window length in bars
input string       InpGoldenDigest = "";                      // Expected digest (empty = report only)

input group "Display"
input bool         InpShowPanel    = true;                    // Show status panel
input color        InpTextColor    = clrSilver;               // Panel text color

//+------------------------------------------------------------------+
//| Indicator buffers                                                |
//+------------------------------------------------------------------+
double ErrBuffer[];     // plotted: error index of each bar (0..20)
double ErrColor[];      // color index: 0 = within tolerance, 1 = outside
double ValueBuffer[];   // incremental result (the code under test)
double RefBuffer[];     // from-scratch reference result
double SrcBuffer[];     // working copy of the source series
double SumBuffer[];     // running sum state of the SMA (incremental path)

//+------------------------------------------------------------------+
//| Global state                                                     |
//+------------------------------------------------------------------+
int      g_period;          // validated period
int      g_verify;          // validated number of bars verified at start
double   g_tol;             // validated relative tolerance
double   g_alpha;           // smoothing factor of EMA / RMA
string   g_shortname;       // indicator short name
string   g_prefix;          // unique prefix of chart objects
bool     g_labelsReady;     // true once the status panel exists

long     g_barsChecked;     // closed bars compared
long     g_barsFailed;      // closed bars outside tolerance
long     g_liveChecked;     // live-bar comparisons (one per OnCalculate call)
long     g_liveFailed;      // live-bar comparisons outside tolerance
double   g_worstRel;        // worst relative deviation ever seen
double   g_barWorstRel;     // worst deviation seen on the current live bar

bool     g_digestDone;      // digest already evaluated for this history
string   g_digest;          // digest text shown in the panel
string   g_regStatus;       // regression status text

//+------------------------------------------------------------------+
//| Name of the algorithm under test                                 |
//+------------------------------------------------------------------+
string SubjectName()
  {
   switch(InpSubject)
     {
      case SUBJECT_SMA_RUNNING_SUM:
         return("SMA-run");
      case SUBJECT_EMA:
         return("EMA");
      case SUBJECT_WILDER_RMA:
         return("RMA");
     }
   return("?");
  }

//+------------------------------------------------------------------+
//| Name of the data source                                          |
//+------------------------------------------------------------------+
string DatasetName()
  {
   return((InpDataset == DATASET_FIXED) ? "Fixed" : "Chart");
  }

//+------------------------------------------------------------------+
//| Name of the injected fault                                       |
//+------------------------------------------------------------------+
string FaultName()
  {
   switch(InpFault)
     {
      case FAULT_NONE:
         return("none");
      case FAULT_TICK_DOUBLE_COUNT:
         return("tick double-count");
      case FAULT_FLOAT32_DRIFT:
         return("float32 drift");
     }
   return("?");
  }

//+------------------------------------------------------------------+
//| True for subjects that depend on their own previous value        |
//+------------------------------------------------------------------+
bool IsRecursive()
  {
   return(InpSubject != SUBJECT_SMA_RUNNING_SUM);
  }

//+------------------------------------------------------------------+
//| Reset all counters (called on every full recalculation)          |
//+------------------------------------------------------------------+
void ResetStats()
  {
   g_barsChecked = 0;
   g_barsFailed  = 0;
   g_liveChecked = 0;
   g_liveFailed  = 0;
   g_worstRel    = 0.0;
   g_barWorstRel = 0.0;
   g_digestDone  = false;
   g_digest      = "pending";
   g_regStatus   = "waiting";
  }

//+------------------------------------------------------------------+
//| Deterministic hash of an integer into [0, 1)                     |
//+------------------------------------------------------------------+
double Hash01(const long k)
  {
   uint x = (uint)k;
   x ^= x >> 16;
   x *= (uint)0x7FEB352D;
   x ^= x >> 15;
   x *= (uint)0x846CA68B;
   x ^= x >> 16;
   return((double)x / 4294967296.0);
  }

//+------------------------------------------------------------------+
//| Fixed dataset: a pure function of the bar open time. The result  |
//| is identical on every symbol, broker and terminal.               |
//+------------------------------------------------------------------+
double FixedPrice(const datetime t)
  {
   long seconds = (long)PeriodSeconds(_Period);
   if(seconds <= 0)
      seconds = 60;
   const long   k     = (long)t / seconds;
   const double noise = Hash01(k);
   return(100.0 + 8.0 * MathSin(0.05 * (double)k)
          + 3.0 * MathSin(0.31 * (double)k)
          + 4.0 * (noise - 0.5));
  }

//+------------------------------------------------------------------+
//| Relative deviation, protected against tiny reference values      |
//+------------------------------------------------------------------+
double RelativeDeviation(const double value, const double reference)
  {
   return(MathAbs(value - reference) / MathMax(1.0, MathAbs(reference)));
  }

//+------------------------------------------------------------------+
//| Error index: 17 + log10(relative deviation), limited to 0..20.   |
//| 0 means an exact match (1e-17 or better), 8 means about 1e-9.    |
//+------------------------------------------------------------------+
double ErrorIndex(const double rel)
  {
   const double r     = MathMax(rel, 1.0e-17);
   double       score = 17.0 + MathLog10(r);
   if(score < 0.0)
      score = 0.0;
   if(score > 20.0)
      score = 20.0;
   return(score);
  }

//+------------------------------------------------------------------+
//| Write the plotted error index and its color for one bar          |
//+------------------------------------------------------------------+
void PutError(const int i, const double rel)
  {
   ErrBuffer[i] = ErrorIndex(rel);
   ErrColor[i]  = (rel > g_tol) ? 1.0 : 0.0;
  }

//+------------------------------------------------------------------+
//| Incremental path: the code under test. State lives in buffers,   |
//| so recalculating the live bar on every tick starts from the      |
//| committed state of the previous bar and is idempotent.           |
//| This is the function to replace with your own indicator logic.   |
//+------------------------------------------------------------------+
void CalcIncremental(const int i, const int prev_calculated, const int rates_total)
  {
//--- true when the live bar is recalculated on a further tick
   const bool   repeatTick = (prev_calculated == rates_total && i == rates_total - 1);
   const double price      = SrcBuffer[i];

   switch(InpSubject)
     {
      case SUBJECT_SMA_RUNNING_SUM:
        {
         //--- bar leaving the window and the change of the running sum
         const double outgoing = (i >= g_period) ? SrcBuffer[i - g_period] : 0.0;
         const double delta    = price - outgoing;
         double       sum;
         if(i == 0)
            sum = price;
         else
            if(InpFault == FAULT_TICK_DOUBLE_COUNT && repeatTick)
               sum = SumBuffer[i] + delta;     // defect: adds the same delta again
            else
               sum = SumBuffer[i - 1] + delta; // correct: starts from committed state
         if(InpFault == FAULT_FLOAT32_DRIFT)
            sum = (double)(float)sum;          // defect: state stored in 32 bits
         SumBuffer[i]   = sum;
         ValueBuffer[i] = (i >= g_period - 1) ? sum / g_period : EMPTY_VALUE;
         break;
        }
      case SUBJECT_EMA:
      case SUBJECT_WILDER_RMA:
        {
         double value;
         if(i == 0)
            value = price;
         else
            if(InpFault == FAULT_TICK_DOUBLE_COUNT && repeatTick)
               value = g_alpha * price + (1.0 - g_alpha) * ValueBuffer[i];     // defect
            else
               value = g_alpha * price + (1.0 - g_alpha) * ValueBuffer[i - 1]; // correct
         if(InpFault == FAULT_FLOAT32_DRIFT)
            value = (double)(float)value;
         ValueBuffer[i] = value;
         break;
        }
      default:
         break;
     }
  }

//+------------------------------------------------------------------+
//| Reference path for the SMA: direct summation of the window       |
//+------------------------------------------------------------------+
double CalcReferenceSMA(const int i)
  {
   double s = 0.0;
   for(int k = i - g_period + 1; k <= i; k++)
      s += SrcBuffer[k];
   return(s / g_period);
  }

//+------------------------------------------------------------------+
//| Regression digest: 32-bit FNV-1a over the incremental values of  |
//| a window anchored at a fixed bar time, rounded to 6 decimals.    |
//+------------------------------------------------------------------+
void TryComputeDigest(const datetime &time[], const int rates_total)
  {
   if(InpAnchorTime <= 0 || InpDigestBars < 1)
     {
      g_digestDone = true;
      g_digest     = "off";
      g_regStatus  = "off";
      return;
     }

//--- anchor not reached by the loaded history yet
   if(time[rates_total - 1] < InpAnchorTime)
      return;

//--- binary search for the first bar with open time >= anchor
   int lo = 0;
   int hi = rates_total - 1;
   while(lo < hi)
     {
      const int mid = (lo + hi) / 2;
      if(time[mid] < InpAnchorTime)
         lo = mid + 1;
      else
         hi = mid;
     }
   const int first = lo;
   const int last  = first + InpDigestBars - 1;

//--- the digest window must be completely closed
   if(last >= rates_total - 1)
      return;

//--- recursive algorithms need history before the window to forget their seed
   if(first < 60 * g_period)
     {
      g_digestDone = true;
      g_digest     = "n/a";
      g_regStatus  = "no history before anchor";
      return;
     }

   uint h = (uint)2166136261;
   for(int k = first; k <= last; k++)
     {
      const double v = ValueBuffer[k];
      if(v == EMPTY_VALUE)
         continue;
      const long q = (long)MathRound(v * 1.0e6);
      for(int b = 0; b < 8; b++)
        {
         h ^= (uint)((q >> (8 * b)) & 0xFF);
         h *= (uint)16777619;
        }
     }

   g_digest     = StringFormat("%08X", h);
   g_digestDone = true;
   if(StringLen(InpGoldenDigest) == 0)
      g_regStatus = "report only";
   else
      g_regStatus = (StringCompare(g_digest, InpGoldenDigest, false) == 0) ? "PASS" : "FAIL";
   PrintFormat("%s: regression digest %s (window of %d bars from %s), status: %s",
               g_shortname, g_digest, InpDigestBars,
               TimeToString(time[first], TIME_DATE | TIME_MINUTES), g_regStatus);
  }

//+------------------------------------------------------------------+
//| Create the status panel (text labels in the indicator window)    |
//+------------------------------------------------------------------+
void CreatePanel()
  {
   const int win = ChartWindowFind(0, g_shortname);
   if(win < 0)
      return;
   for(int k = 0; k < PANEL_LINES; k++)
     {
      const string name = g_prefix + "L" + IntegerToString(k);
      if(ObjectFind(0, name) < 0)
         if(!ObjectCreate(0, name, OBJ_LABEL, win, 0, 0))
            return;
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_XDISTANCE, 8);
      ObjectSetInteger(0, name, OBJPROP_YDISTANCE, 18 + 13 * k);
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 8);
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, name, OBJPROP_COLOR, InpTextColor);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   g_labelsReady = true;
  }

//+------------------------------------------------------------------+
//| Set the text of one panel line                                   |
//+------------------------------------------------------------------+
void SetLine(const int k, const string text)
  {
   ObjectSetString(0, g_prefix + "L" + IntegerToString(k), OBJPROP_TEXT, text);
  }

//+------------------------------------------------------------------+
//| Refresh the status panel                                         |
//+------------------------------------------------------------------+
void UpdatePanel()
  {
   if(!g_labelsReady)
      CreatePanel();
   if(!g_labelsReady)
      return;

   const bool failed = (g_barsFailed > 0 || g_liveFailed > 0 || g_regStatus == "FAIL");

   SetLine(0, StringFormat("Subject: %s (%d) | Data: %s | Fault: %s",
                           SubjectName(), g_period, DatasetName(), FaultName()));
   SetLine(1, StringFormat("Closed bars checked: %I64d | failed: %I64d",
                           g_barsChecked, g_barsFailed));
   SetLine(2, StringFormat("Live checks: %I64d | failed: %I64d",
                           g_liveChecked, g_liveFailed));
   SetLine(3, StringFormat("Worst relative deviation: %.3e (tolerance %.1e)",
                           g_worstRel, g_tol));
   SetLine(4, StringFormat("Digest: %s | Regression: %s", g_digest, g_regStatus));
   SetLine(5, failed ? "Verdict: FAIL" : "Verdict: PASS");
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- validate inputs without touching the input variables
   g_period = InpPeriod;
   if(g_period < 2)
      g_period = 2;
   if(g_period > 5000)
      g_period = 5000;

   g_verify = InpVerifyBars;
   if(g_verify < 50)
      g_verify = 50;
   if(g_verify > 100000)
      g_verify = 100000;

   g_tol = InpTolerance;
   if(g_tol < 1.0e-15)
      g_tol = 1.0e-15;
   if(g_tol > 1.0e-3)
      g_tol = 1.0e-3;

   g_alpha = (InpSubject == SUBJECT_EMA) ? 2.0 / (g_period + 1.0) : 1.0 / g_period;

//--- indicator buffers
   if(!SetIndexBuffer(0, ErrBuffer, INDICATOR_DATA) ||
      !SetIndexBuffer(1, ErrColor, INDICATOR_COLOR_INDEX) ||
      !SetIndexBuffer(2, ValueBuffer, INDICATOR_DATA) ||
      !SetIndexBuffer(3, RefBuffer, INDICATOR_DATA) ||
      !SetIndexBuffer(4, SrcBuffer, INDICATOR_CALCULATIONS) ||
      !SetIndexBuffer(5, SumBuffer, INDICATOR_CALCULATIONS))
     {
      Print("EquivalenceChecker: SetIndexBuffer failed, error ", GetLastError());
      return(INIT_FAILED);
     }
   for(int p = 0; p < 3; p++)
      PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);

//--- names and display precision
   g_shortname = StringFormat("EquivCheck(%s,%d,%s)", SubjectName(), g_period, DatasetName());
   IndicatorSetString(INDICATOR_SHORTNAME, g_shortname);
   IndicatorSetInteger(INDICATOR_DIGITS, 8);

//--- horizontal level at the tolerance (error index = 17 + log10(tolerance))
   IndicatorSetInteger(INDICATOR_LEVELS, 1);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 0, 17.0 + MathLog10(g_tol));
   IndicatorSetString(INDICATOR_LEVELTEXT, 0, "tolerance");
   IndicatorSetInteger(INDICATOR_LEVELCOLOR, 0, clrGray);
   IndicatorSetInteger(INDICATOR_LEVELSTYLE, 0, STYLE_DOT);

//--- unique object prefix so several instances do not collide
   g_prefix      = "EqChk_" + IntegerToString((long)GetTickCount()) + "_";
   g_labelsReady = false;
   ResetStats();

   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//--- remove every chart object created by this instance
   ObjectsDeleteAll(0, g_prefix);

//--- one-line summary for the Experts / tester journal
   PrintFormat("%s: closed bars %I64d (failed %I64d), live checks %I64d (failed %I64d), "
               "worst deviation %.3e, digest %s, regression %s",
               g_shortname, g_barsChecked, g_barsFailed, g_liveChecked, g_liveFailed,
               g_worstRel, g_digest, g_regStatus);
  }

//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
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
//--- not enough bars for the selected period
   if(rates_total < g_period + 2)
      return(0);

//--- classify this call
   const bool full   = (prev_calculated <= 0 || prev_calculated > rates_total);
   const bool newBar = (full || rates_total > prev_calculated);
   const int  start  = full ? 0 : prev_calculated - 1; // first bar to (re)calculate
   const int  lastIx = rates_total - 1;                // live (forming) bar

   if(full)
      ResetStats();

//--- step 1: source series, only for bars that changed
   for(int i = start; i < rates_total; i++)
      SrcBuffer[i] = (InpDataset == DATASET_FIXED) ? FixedPrice(time[i]) : close[i];

//--- step 2: incremental path (the code under test)
   for(int i = start; i < rates_total; i++)
      CalcIncremental(i, full ? 0 : prev_calculated, rates_total);

//--- step 3: independent reference, computed from scratch
//    the first call verifies only the last g_verify bars; later calls
//    verify the bars that were recalculated incrementally
   const int refFrom = full ? MathMax(0, rates_total - g_verify) : start;
   if(full)
     {
      for(int i = 0; i < refFrom; i++)
        {
         RefBuffer[i] = EMPTY_VALUE;
         ErrBuffer[i] = EMPTY_VALUE;
         ErrColor[i]  = 0.0;
        }
     }

//--- recursive subjects need the reference value of the bar before refFrom
   double refPrev = 0.0;
   if(IsRecursive() && refFrom > 0)
     {
      if(full)
        {
         refPrev = SrcBuffer[0];
         for(int k = 1; k < refFrom; k++)
            refPrev = g_alpha * SrcBuffer[k] + (1.0 - g_alpha) * refPrev;
        }
      else
         refPrev = RefBuffer[refFrom - 1];
     }

   for(int i = refFrom; i < rates_total; i++)
     {
      double ref;
      if(InpSubject == SUBJECT_SMA_RUNNING_SUM)
         ref = (i >= g_period - 1) ? CalcReferenceSMA(i) : EMPTY_VALUE;
      else
        {
         ref     = (i == 0) ? SrcBuffer[0] : g_alpha * SrcBuffer[i] + (1.0 - g_alpha) * refPrev;
         refPrev = ref;
        }
      RefBuffer[i] = ref;
     }

//--- step 4a: closed bars. The bar that was live on the previous call
//    (index start) is merged with the worst deviation seen on its ticks,
//    because the incremental path repairs itself when the bar closes.
   const int closedFrom = full ? refFrom : start;
   for(int i = closedFrom; i <= rates_total - 2; i++)
     {
      if(RefBuffer[i] == EMPTY_VALUE || ValueBuffer[i] == EMPTY_VALUE)
        {
         ErrBuffer[i] = EMPTY_VALUE;
         continue;
        }
      double rel = RelativeDeviation(ValueBuffer[i], RefBuffer[i]);
      if(!full && i == start)
         rel = MathMax(rel, g_barWorstRel);
      PutError(i, rel);
      g_barsChecked++;
      if(rel > g_tol)
         g_barsFailed++;
      if(rel > g_worstRel)
         g_worstRel = rel;
     }
   if(newBar)
      g_barWorstRel = 0.0;

//--- step 4b: live bar, checked on every call (tick-by-tick equivalence)
   if(RefBuffer[lastIx] != EMPTY_VALUE && ValueBuffer[lastIx] != EMPTY_VALUE)
     {
      const double relLive = RelativeDeviation(ValueBuffer[lastIx], RefBuffer[lastIx]);
      g_liveChecked++;
      if(relLive > g_tol)
         g_liveFailed++;
      if(relLive > g_barWorstRel)
         g_barWorstRel = relLive;
      if(relLive > g_worstRel)
         g_worstRel = relLive;
      PutError(lastIx, g_barWorstRel);
     }
   else
      ErrBuffer[lastIx] = EMPTY_VALUE;

//--- step 5: regression digest and panel
   if(!g_digestDone)
      TryComputeDigest(time, rates_total);
   if(InpShowPanel)
      UpdatePanel();

   return(rates_total);
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//|                                              TruncationAudit.mq5 |
//|                                   Copyright 2026, OLUWASOMIDOTUN |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, OLUWASOMIDOTUN"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Part 3 of the indicator regression-testing series."
#property description "Compares the value an indicator had when each bar closed with the value"
#property description "recomputed on the later history. A difference is look-ahead or repainting."

//--- indicator window and plots
#property indicator_separate_window
#property indicator_buffers 6
#property indicator_plots   4
#property indicator_minimum 0.0
#property indicator_maximum 36.0   // data uses 0..20, the headroom is for the text panel

//--- plot 1: error index (gray = unchanged, white = changed after the bar closed)
#property indicator_label1  "Error index"
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_color1  clrDimGray,clrWhite
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//--- plots 2 to 4: shown in the Data Window only
#property indicator_label2  "Future bars needed"
#property indicator_type2   DRAW_NONE
#property indicator_label3  "Value at close"
#property indicator_type3   DRAW_NONE
#property indicator_label4  "Value now"
#property indicator_type4   DRAW_NONE

//--- number of text lines in the status panel
#define PANEL_LINES 6

//+------------------------------------------------------------------+
//| Enumerations                                                     |
//+------------------------------------------------------------------+
enum ENUM_SUBJECT
  {
   SUBJECT_SMA      = 0, // SMA (causal, control)
   SUBJECT_EMA      = 1, // EMA (causal, control)
   SUBJECT_CENTERED = 2, // Centered moving average (reads future bars)
   SUBJECT_SWING    = 3  // Swing high (provisional signal, repaints)
  };

enum ENUM_DATASET
  {
   DATASET_CHART = 0, // Chart close prices
   DATASET_FIXED = 1  // Fixed synthetic series (function of bar time)
  };

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Test subject"
input ENUM_SUBJECT InpSubject    = SUBJECT_SWING;   // Algorithm under test
input int          InpPeriod     = 14;              // Averaging period (2-200)
input int          InpSwingBars  = 5;               // Bars on each side of a swing high (1-50)
input int          InpWarmupBars = 200;             // History used to start the EMA before each bar (10-2000)

input group "Dataset"
input ENUM_DATASET InpDataset    = DATASET_FIXED;   // Data source for the test

input group "Audit"
input int          InpAuditBars  = 400;             // Newest closed bars audited (20-2000)
input int          InpMaxLag     = 50;              // Future bars checked when measuring how long a value changes (5-200)
input double       InpTolerance  = 1.0e-9;          // Relative tolerance (1e-15 .. 1e-3)

input group "Display"
input bool         InpShowPanel  = true;            // Show status panel
input color        InpTextColor  = clrSilver;       // Panel text color

//+------------------------------------------------------------------+
//| Indicator buffers                                                |
//+------------------------------------------------------------------+
double ErrBuffer[];     // plotted: error index of each audited bar (0..20)
double ErrColor[];      // color index: 0 = unchanged, 1 = changed after close
double LagBuffer[];     // future bars needed before the value stopped changing
double SnapBuffer[];    // value the bar had when it closed (stored once)
double NowBuffer[];     // value of the same bar recomputed on the later history
double SrcBuffer[];     // working copy of the source series

//+------------------------------------------------------------------+
//| Global state                                                     |
//+------------------------------------------------------------------+
int      g_period;          // validated period
int      g_swing;           // validated swing half-width
int      g_warm;            // validated EMA warm-up
int      g_audit;           // validated number of audited bars
int      g_maxLag;          // validated lag scan depth
int      g_need;            // history needed before the first audited bar
double   g_tol;             // validated relative tolerance
double   g_alpha;           // EMA smoothing factor
string   g_shortname;       // indicator short name
string   g_prefix;          // unique prefix of chart objects
bool     g_labelsReady;     // true once the status panel exists

bool     g_valid;           // true when an audit exists
string   g_message;         // reason shown when there is no audit
int      g_audited;         // bars audited in the current window
int      g_changed;         // bars whose value changed after they closed
double   g_worst;           // worst relative deviation in the window
int      g_maxLagSeen;      // largest number of future bars needed
double   g_meanLag;         // mean number of future bars needed (changed bars)
int      g_newestChanged;   // index of the newest changed bar, -1 = none
datetime g_newestTime;      // open time of the newest changed bar
int      g_lastClosed;      // index of the last closed bar
string   g_verdict;         // PASS, FAIL or n/a

//+------------------------------------------------------------------+
//| Label of the algorithm under test                                |
//+------------------------------------------------------------------+
string SubjectLabel()
  {
   switch(InpSubject)
     {
      case SUBJECT_SMA:
         return(StringFormat("SMA(%d)", g_period));
      case SUBJECT_EMA:
         return(StringFormat("EMA(%d)", g_period));
      case SUBJECT_CENTERED:
         return(StringFormat("Centered MA(%d)", g_period));
      case SUBJECT_SWING:
         return(StringFormat("Swing high(%d)", g_swing));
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
//| Deterministic hash of an integer into [0, 1)                     |
//| (identical to Parts 1 and 2, so all parts share the same data)   |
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
//| Fixed dataset: a pure function of the bar open time (Parts 1, 2) |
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
//| Relative deviation, protected against tiny reference values.     |
//| EMPTY_VALUE means "no value": if it is missing at both times     |
//| nothing changed; if it appears or disappears, the deviation is   |
//| set to 1000 (the top of the error index scale).                  |
//+------------------------------------------------------------------+
double RelativeDeviation(const double value, const double reference)
  {
   const bool noValue = (value == EMPTY_VALUE);
   const bool noRef   = (reference == EMPTY_VALUE);
   if(noValue && noRef)
      return(0.0);
   if(noValue || noRef)
      return(1.0e3);
   return(MathAbs(value - reference) / MathMax(1.0, MathAbs(reference)));
  }

//+------------------------------------------------------------------+
//| Error index: 17 + log10(relative deviation), limited to 0..20.   |
//| 0 means no difference (1e-17 or better), 8 means about 1e-9.     |
//| Same scale as Parts 1 and 2.                                     |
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
//| Price of bar k when only the bars up to index "known" exist.     |
//| A bar after "known" does not exist yet, so reading it returns    |
//| a non-number. A subject that reads a future bar therefore gets   |
//| no value at close, and the audit reports the change. Read every  |
//| price of the tested algorithm through this function.             |
//+------------------------------------------------------------------+
double Px(const int k, const int known)
  {
   if(k > known)
      return(MathSqrt(-1.0));
   return(SrcBuffer[k]);
  }

//+------------------------------------------------------------------+
//| The algorithm under test: the value of bar i when only the bars  |
//| up to index "known" exist. This is the function to replace with  |
//| your own indicator logic, reading prices through Px().           |
//|  known = i     : the bar was the newest one (value at close);    |
//|  known = last  : the value shown now, with all later bars.       |
//+------------------------------------------------------------------+
double Subject(const int i, const int known)
  {
   switch(InpSubject)
     {
      case SUBJECT_SMA:
        {
         //--- uses bars i-period+1 .. i only: cannot change
         double sum = 0.0;
         for(int k = i - g_period + 1; k <= i; k++)
            sum += Px(k, known);
         return(sum / g_period);
        }
      case SUBJECT_EMA:
        {
         //--- recursion over the warm-up window up to bar i: cannot change
         double value = Px(i - g_warm, known);
         for(int k = i - g_warm + 1; k <= i; k++)
            value = g_alpha * Px(k, known) + (1.0 - g_alpha) * value;
         return(value);
        }
      case SUBJECT_CENTERED:
        {
         //--- window i-half .. i+half. The bars after i do not exist when the
         //--- bar closes, so there is no value at close; it appears only when
         //--- "half" later bars have arrived (look-ahead).
         const int half = g_period / 2;
         double    sum  = 0.0;
         for(int k = i - half; k <= i + half; k++)
            sum += Px(k, known);
         return(sum / (2 * half + 1));
        }
      case SUBJECT_SWING:
        {
         //--- a swing high needs "swing" lower bars on both sides. The right side
         //--- is not available at close, so the live indicator checks the bars it
         //--- has, shows the signal provisionally, and withdraws it later if a
         //--- higher bar follows (repainting).
         const double price = Px(i, known);
         const int    hi    = MathMin(i + g_swing, known);
         for(int k = i - g_swing; k <= hi; k++)
            if(k != i && Px(k, known) >= price)
               return(0.0);
         return(price);
        }
     }
   return(0.0);
  }

//+------------------------------------------------------------------+
//| Evaluate the subject; a non-number becomes EMPTY_VALUE ("no      |
//| value"), which is what an indicator buffer would show.           |
//+------------------------------------------------------------------+
double Evaluate(const int i, const int known)
  {
   const double v = Subject(i, known);
   return(MathIsValidNumber(v) ? v : EMPTY_VALUE);
  }

//+------------------------------------------------------------------+
//| Number of future bars a changed value needed before it settled.  |
//| The value of bar i is evaluated with the bars up to e, for e     |
//| from i upwards; the result is (last e that differs from the      |
//| final value) - i + 1. At most g_maxLag + 1 is returned.          |
//+------------------------------------------------------------------+
int SettleLag(const int i, const int last, const double finalValue)
  {
   const int eTop = MathMin(i + g_maxLag, last);
   for(int e = eTop; e >= i; e--)
      if(RelativeDeviation(Evaluate(i, e), finalValue) > g_tol)
         return(e - i + 1);
   return(0);
  }

//+------------------------------------------------------------------+
//| Clear the plotted buffers of bars from..to                       |
//+------------------------------------------------------------------+
void ClearRange(const int from, const int to)
  {
   for(int i = from; i <= to; i++)
     {
      ErrBuffer[i]  = EMPTY_VALUE;
      ErrColor[i]   = 0.0;
      LagBuffer[i]  = EMPTY_VALUE;
      SnapBuffer[i] = EMPTY_VALUE;
      NowBuffer[i]  = EMPTY_VALUE;
     }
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

   SetLine(0, StringFormat("Subject: %s | Data: %s | Window: %d bars",
                           SubjectLabel(), DatasetName(), g_audit));

   if(!g_valid)
     {
      SetLine(1, g_message);
      for(int k = 2; k < PANEL_LINES; k++)
         SetLine(k, "");
      SetLine(5, "Verdict: n/a");
      return;
     }

   SetLine(1, StringFormat("Audited: %d | changed after close: %d (%.1f%%) | tolerance %.1e",
                           g_audited, g_changed, 100.0 * g_changed / g_audited, g_tol));
   SetLine(2, StringFormat("Worst deviation: %.2e", g_worst));

//--- how many later bars the changed values needed before they settled
   if(g_changed == 0)
      SetLine(3, "Future bars needed: 0 (no value ever changed)");
   else
     {
      const string maxTxt = (g_maxLagSeen > g_maxLag) ? ">" + IntegerToString(g_maxLag)
                            : IntegerToString(g_maxLagSeen);
      SetLine(3, StringFormat("Future bars needed: max %s, mean %.1f", maxTxt, g_meanLag));
     }

   if(g_newestChanged >= 0)
      SetLine(4, StringFormat("Newest changed bar: %s (%d bars before the last closed)",
                              TimeToString(g_newestTime, TIME_DATE | TIME_MINUTES),
                              g_lastClosed - g_newestChanged));
   else
      SetLine(4, "Newest changed bar: none");

   SetLine(5, (g_changed == 0) ? "Verdict: PASS (closed-bar values never changed)"
            : "Verdict: FAIL (values depend on later bars)");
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
   if(g_period > 200)
      g_period = 200;

   g_swing = InpSwingBars;
   if(g_swing < 1)
      g_swing = 1;
   if(g_swing > 50)
      g_swing = 50;

   g_warm = InpWarmupBars;
   if(g_warm < 10)
      g_warm = 10;
   if(g_warm > 2000)
      g_warm = 2000;

   g_audit = InpAuditBars;
   if(g_audit < 20)
      g_audit = 20;
   if(g_audit > 2000)
      g_audit = 2000;

   g_maxLag = InpMaxLag;
   if(g_maxLag < 5)
      g_maxLag = 5;
   if(g_maxLag > 200)
      g_maxLag = 200;

   g_tol = InpTolerance;
   if(g_tol < 1.0e-15)
      g_tol = 1.0e-15;
   if(g_tol > 1.0e-3)
      g_tol = 1.0e-3;

   g_alpha = 2.0 / (g_period + 1.0);

//--- bars needed before the first audited bar so that every subject can read
//--- its left-hand window
   g_need = MathMax(MathMax(g_warm, g_period), g_swing) + 2;

//--- indicator buffers
   if(!SetIndexBuffer(0, ErrBuffer, INDICATOR_DATA) ||
      !SetIndexBuffer(1, ErrColor, INDICATOR_COLOR_INDEX) ||
      !SetIndexBuffer(2, LagBuffer, INDICATOR_DATA) ||
      !SetIndexBuffer(3, SnapBuffer, INDICATOR_DATA) ||
      !SetIndexBuffer(4, NowBuffer, INDICATOR_DATA) ||
      !SetIndexBuffer(5, SrcBuffer, INDICATOR_CALCULATIONS))
     {
      Print("TruncationAudit: SetIndexBuffer failed, error ", GetLastError());
      return(INIT_FAILED);
     }
   for(int p = 0; p < 4; p++)
      PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);

//--- names and display precision
   g_shortname = StringFormat("TruncAudit(%s)", SubjectLabel());
   IndicatorSetString(INDICATOR_SHORTNAME, g_shortname);
   IndicatorSetInteger(INDICATOR_DIGITS, 8);

//--- horizontal level at the tolerance (error index = 17 + log10(tolerance))
   IndicatorSetInteger(INDICATOR_LEVELS, 1);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 0, 17.0 + MathLog10(g_tol));
   IndicatorSetString(INDICATOR_LEVELTEXT, 0, "tolerance");
   IndicatorSetInteger(INDICATOR_LEVELCOLOR, 0, clrGray);
   IndicatorSetInteger(INDICATOR_LEVELSTYLE, 0, STYLE_DOT);

//--- unique object prefix so several instances do not collide
   g_prefix        = "TruncAudit_" + IntegerToString((long)GetTickCount()) + "_";
   g_labelsReady   = false;
   g_valid         = false;
   g_message       = "waiting for history";
   g_verdict       = "n/a";
   g_newestChanged = -1;

   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//--- remove every chart object created by this instance
   ObjectsDeleteAll(0, g_prefix);

//--- one-line summary for the Experts journal
   if(g_valid)
      PrintFormat("%s: audited %d bars, changed after close %d, future bars needed (max) %d, verdict %s",
                  g_shortname, g_audited, g_changed, g_maxLagSeen, g_verdict);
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
//--- classify this call
   const bool full   = (prev_calculated <= 0 || prev_calculated > rates_total);
   const bool newBar = (full || rates_total > prev_calculated);

//--- not enough history: at least 10 audited bars after the left-hand window
   if(rates_total < g_need + 12)
     {
      ClearRange(0, rates_total - 1);
      g_valid   = false;
      g_message = StringFormat("Not enough history: need %d bars, have %d", g_need + 12, rates_total);
      if(InpShowPanel)
         UpdatePanel();
      return(0);
     }

//--- step 1: source series, only for bars that changed
   const int start = full ? 0 : prev_calculated - 1;
   for(int i = start; i < rates_total; i++)
      SrcBuffer[i] = (InpDataset == DATASET_FIXED) ? FixedPrice(time[i]) : close[i];

//--- ticks of the forming bar: closed bars did not change, nothing to audit
   if(!newBar)
      return(rates_total);

//--- audit window: the newest g_audit closed bars (the forming bar is excluded)
   const int last   = rates_total - 2;
   const int wFirst = MathMax(g_need, last - g_audit + 1);

//--- step 2: clear bars that left the window, and the forming bar
   const int from = full ? 0 : MathMax(0, prev_calculated - g_audit - 4);
   ClearRange(from, wFirst - 1);
   ClearRange(rates_total - 1, rates_total - 1);

//--- step 3: snapshots. A bar that has just closed is evaluated once, with only
//    the bars up to itself, and the result is stored. After a full
//    recalculation the same value is rebuilt for every bar of the window; the
//    result is identical because it depends on the bars up to the bar itself.
   const int snapFrom = full ? wFirst : MathMax(wFirst, prev_calculated - 1);
   for(int i = snapFrom; i <= last; i++)
      SnapBuffer[i] = Evaluate(i, i);

//--- step 4: audit. Every bar of the window is evaluated again with all bars up
//    to the last closed bar and compared with its stored snapshot.
   int    changed  = 0;
   int    maxLag   = 0;
   int    newest   = -1;
   double sumLag   = 0.0;
   double worst    = 0.0;
   for(int i = wFirst; i <= last; i++)
     {
      const double now = Evaluate(i, last);
      const double dev = RelativeDeviation(SnapBuffer[i], now);
      NowBuffer[i] = now;
      PutError(i, dev);

      int lag = 0;
      if(dev > g_tol)
        {
         //--- how many later bars did this value need before it settled?
         lag = SettleLag(i, last, now);
         changed++;
         newest = i;
         sumLag += lag;
         if(lag > maxLag)
            maxLag = lag;
        }
      LagBuffer[i] = lag;
      if(dev > worst)
         worst = dev;
     }

//--- results of this audit
   g_audited       = last - wFirst + 1;
   g_changed       = changed;
   g_worst         = worst;
   g_maxLagSeen    = maxLag;
   g_meanLag       = (changed > 0) ? sumLag / changed : 0.0;
   g_newestChanged = newest;
   g_newestTime    = (newest >= 0) ? time[newest] : 0;
   g_lastClosed    = last;
   g_valid         = true;
   g_message       = "";
   g_verdict       = (changed == 0) ? "PASS" : "FAIL";

//--- step 5: panel
   if(InpShowPanel)
      UpdatePanel();

   return(rates_total);
  }
//+------------------------------------------------------------------+

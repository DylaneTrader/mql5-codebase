//+------------------------------------------------------------------+
//|                                                 WarmUpMeter.mq5 |
//|                                   Copyright 2026, OLUWASOMIDOTUN |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, OLUWASOMIDOTUN"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Part 2 of the indicator regression-testing series."
#property description "Measures how many bars of history a recursive indicator needs"
#property description "before the error left by its starting value drops below a tolerance."

//--- indicator window and plots
#property indicator_separate_window
#property indicator_buffers 5
#property indicator_plots   3
#property indicator_minimum 0.0
#property indicator_maximum 30.0   // data uses 0..20, the headroom is for the text panel

//--- plot 1: error index (gray = within tolerance, white = outside tolerance)
#property indicator_label1  "Error index"
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_color1  clrDimGray,clrWhite
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//--- plots 2 and 3: shown in the Data Window only
#property indicator_label2  "Seeded chain"
#property indicator_type2   DRAW_NONE
#property indicator_label3  "Reference chain"
#property indicator_type3   DRAW_NONE

//--- number of text lines in the status panel
#define PANEL_LINES 6
//--- maximum number of cascaded smoothing stages
#define MAX_STAGES  3
//--- top of the marker lines in data units (keeps them below the text panel)
#define MARKER_TOP  17.5

//+------------------------------------------------------------------+
//| Enumerations                                                     |
//+------------------------------------------------------------------+
enum ENUM_SMOOTHING
  {
   SMOOTH_EMA    = 0, // EMA (alpha = 2 / (period + 1))
   SMOOTH_WILDER = 1  // Wilder smoothing (alpha = 1 / period)
  };

enum ENUM_SEED
  {
   SEED_FIRST_PRICE = 0, // First price of the series
   SEED_ZERO        = 1  // Zero (uninitialized buffer)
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
input ENUM_SMOOTHING InpSmoothing    = SMOOTH_EMA;        // Smoothing method of every stage
input int            InpPeriod       = 14;                // Smoothing period (2-1000)
input int            InpStages       = 3;                 // Cascaded smoothing stages (1-3)

input group "Dataset"
input ENUM_DATASET   InpDataset      = DATASET_FIXED;     // Data source for the test

input group "Seed and measurement"
input ENUM_SEED      InpSeedMode     = SEED_FIRST_PRICE;  // Starting value of the tested chain
input int            InpCurveBars    = 300;               // Bars measured after the seed (50-5000)
input int            InpReferenceBars = 3000;             // Reference history before the seed (50-50000)
input double         InpTolerance    = 1.0e-6;            // Relative tolerance (1e-12 .. 1e-2)

input group "Warm-up under test"
input int            InpWarmupBars   = 42;                // Warm-up you use now, in bars (0-100000)
input int            InpSafetyMargin = 10;                // Safety margin added to the result, % (0-200)

input group "Display"
input bool           InpShowMarkers  = true;              // Draw seed and warm-up markers
input bool           InpShowPanel    = true;              // Show status panel
input color          InpTextColor    = clrSilver;         // Panel text color

//+------------------------------------------------------------------+
//| Indicator buffers                                                |
//+------------------------------------------------------------------+
double ErrBuffer[];     // plotted: error index of each bar (0..20)
double ErrColor[];      // color index: 0 = within tolerance, 1 = outside
double TestBuffer[];    // value of the seeded chain
double RefBuffer[];     // value of the converged reference chain
double SrcBuffer[];     // working copy of the source series

//+------------------------------------------------------------------+
//| Global state                                                     |
//+------------------------------------------------------------------+
int      g_period;          // validated period
int      g_stages;          // validated number of stages
int      g_curve;           // validated curve length (bars after the seed)
int      g_refBars;         // validated reference history length
int      g_userWarmup;      // validated warm-up under test
int      g_margin;          // validated safety margin in percent
double   g_tol;             // validated relative tolerance
double   g_alpha;           // smoothing factor of one stage
string   g_shortname;       // indicator short name
string   g_prefix;          // unique prefix of chart objects
bool     g_labelsReady;     // true once the status panel exists

double   g_st[MAX_STAGES];  // state of the cascaded smoothing chain
double   g_ref[];           // reference values for bars seed..seed+g_curve
double   g_dev[];           // relative deviations for k = 0..g_curve

bool     g_valid;           // true when a measurement exists
string   g_message;         // reason shown when there is no measurement
int      g_seedBar;         // index of the seed bar
datetime g_seedTime;        // open time of the seed bar
double   g_e0;              // relative error at the seed bar (k = 0)
int      g_measured;        // measured warm-up in bars, -1 = not converged
int      g_baseline;        // one-stage estimate from the error at the seed
int      g_recommended;     // measured warm-up plus the safety margin
int      g_refUsed;         // reference bars actually available before the seed
double   g_refResidual;     // conservative bound of the reference's own error
bool     g_refStable;       // true when the reference has converged
double   g_errAtUser;       // error left after the warm-up under test
string   g_verdict;         // PASS, FAIL, INCONCLUSIVE or n/a

//+------------------------------------------------------------------+
//| Name of the smoothing method                                     |
//+------------------------------------------------------------------+
string SmoothingName()
  {
   return((InpSmoothing == SMOOTH_WILDER) ? "RMA" : "EMA");
  }

//+------------------------------------------------------------------+
//| Name of the seed mode                                            |
//+------------------------------------------------------------------+
string SeedName()
  {
   return((InpSeedMode == SEED_ZERO) ? "zero" : "first price");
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
//| (identical to Part 1, so both parts share the same data)         |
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
//| Fixed dataset: a pure function of the bar open time (Part 1)     |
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
//| 0 means an exact match (1e-17 or better), 11 means about 1e-6.   |
//| Same scale as Part 1.                                            |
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
//| Cascaded smoothing chain. Every stage is a recursive filter      |
//| y = alpha * x + (1 - alpha) * y(previous). The output of a stage |
//| is the input of the next one, like the stacked smoothing inside  |
//| ADX or TRIX. This is the part to replace with your own          |
//| recursive indicator.                                             |
//+------------------------------------------------------------------+
void ChainSeed(const double seed)
  {
   for(int j = 0; j < g_stages; j++)
      g_st[j] = seed;
  }

//+------------------------------------------------------------------+
//| One step of the chain; returns the output of the last stage      |
//+------------------------------------------------------------------+
double ChainStep(const double price)
  {
   double x = price;
   for(int j = 0; j < g_stages; j++)
     {
      g_st[j] = g_alpha * x + (1.0 - g_alpha) * g_st[j];
      x       = g_st[j];
     }
   return(x);
  }

//+------------------------------------------------------------------+
//| Measure the convergence of the seeded chain.                     |
//| Three chains run over the same closed bars:                      |
//|  A - reference: seeded far in the past, it has converged by the  |
//|      seed bar and is treated as the true value;                  |
//|  B - probe: seeded half way between A and the seed bar; its      |
//|      deviation from A at the seed bar bounds the error left in A;|
//|  T - tested chain: seeded at the seed bar with the chosen seed.  |
//| The seed bar is placed g_curve bars before the last closed bar,  |
//| so the curve is drawn on the real bars of the chart.             |
//+------------------------------------------------------------------+
void Measure(const datetime &time[], const int rates_total, const int from)
  {
//--- clear the region that may still hold an older curve
   for(int i = from; i < rates_total; i++)
     {
      ErrBuffer[i]  = EMPTY_VALUE;
      ErrColor[i]   = 0.0;
      TestBuffer[i] = EMPTY_VALUE;
      RefBuffer[i]  = EMPTY_VALUE;
     }

   const int last = rates_total - 2;     // last closed bar
   const int s    = last - g_curve;      // seed bar of the tested chain
   int       rA   = s - g_refBars;       // start bar of the reference chain
   if(rA < 0)
      rA = 0;
   const int rB = rA + (s - rA) / 2;     // start bar of the probe chain
   g_refUsed = s - rA;

//--- chain A: reference values for bars s .. last
   ChainSeed(SrcBuffer[rA]);
   double outA = SrcBuffer[rA];          // at its first bar the output equals the seed
   for(int b = rA + 1; b <= last; b++)
     {
      outA = ChainStep(SrcBuffer[b]);
      if(b >= s)
         g_ref[b - s] = outA;
     }

//--- chain B: how far is a younger chain from A at the seed bar
   ChainSeed(SrcBuffer[rB]);
   double outB = SrcBuffer[rB];
   for(int b = rB + 1; b <= s; b++)
      outB = ChainStep(SrcBuffer[b]);
   g_refResidual = RelativeDeviation(outB, g_ref[0]);
   g_refStable   = (g_refResidual <= 0.1 * g_tol);

//--- chain T: the tested chain, compared with A on every bar
   const double seed = (InpSeedMode == SEED_ZERO) ? 0.0 : SrcBuffer[s];
   ChainSeed(seed);
   double outT = seed;
   for(int k = 0; k <= g_curve; k++)
     {
      if(k > 0)
         outT = ChainStep(SrcBuffer[s + k]);
      g_dev[k]          = RelativeDeviation(outT, g_ref[k]);
      TestBuffer[s + k] = outT;
      RefBuffer[s + k]  = g_ref[k];
      PutError(s + k, g_dev[k]);
     }

//--- measured warm-up: first k after which the error never exceeds the tolerance
   int lastViolation = -1;
   for(int k = g_curve; k >= 0; k--)
      if(g_dev[k] > g_tol)
        {
         lastViolation = k;
         break;
        }
   g_measured = (lastViolation == g_curve) ? -1 : lastViolation + 1;

//--- one-stage estimate: ln(tol / e0) / ln(1 - alpha)
   g_e0 = g_dev[0];
   if(g_e0 <= g_tol)
      g_baseline = 0;
   else
      g_baseline = (int)MathCeil(MathLog(g_tol / g_e0) / MathLog(1.0 - g_alpha));

//--- recommendation and the warm-up under test
   g_recommended = (g_measured < 0) ? -1 : (int)MathCeil(g_measured * (1.0 + g_margin / 100.0));
   g_errAtUser   = g_dev[MathMin(g_userWarmup, g_curve)];

   g_seedBar  = s;
   g_seedTime = time[s];
   g_valid    = true;
   g_message  = "";

   if(!g_refStable || g_measured < 0)
      g_verdict = "INCONCLUSIVE";
   else
      g_verdict = (g_userWarmup >= g_measured) ? "PASS" : "FAIL";
  }

//+------------------------------------------------------------------+
//| Create the object if it does not exist, otherwise move it        |
//+------------------------------------------------------------------+
bool EnsureObject(const string name, const ENUM_OBJECT type, const int win,
                  const datetime t, const double p)
  {
   if(ObjectFind(0, name) < 0)
      return(ObjectCreate(0, name, type, win, t, p));
   return(ObjectMove(0, name, 0, t, p));
  }

//+------------------------------------------------------------------+
//| Create or move a vertical segment from 0 to MARKER_TOP           |
//| (a two-point trend line, so it stops below the text panel)       |
//+------------------------------------------------------------------+
bool EnsureLine(const string name, const int win, const datetime t)
  {
   if(ObjectFind(0, name) < 0)
      return(ObjectCreate(0, name, OBJ_TREND, win, t, 0.0, t, MARKER_TOP));
   return(ObjectMove(0, name, 0, t, 0.0) && ObjectMove(0, name, 1, t, MARKER_TOP));
  }

//+------------------------------------------------------------------+
//| Seed marker, warm-up marker and its label                        |
//+------------------------------------------------------------------+
void UpdateMarkers(const datetime &time[])
  {
   if(!InpShowMarkers)
      return;
   const int win = ChartWindowFind(0, g_shortname);
   if(win < 0)
      return;

   const string nSeed = g_prefix + "Seed";
   const string nConv = g_prefix + "Conv";
   const string nText = g_prefix + "Text";

   if(!g_valid)
     {
      ObjectDelete(0, nSeed);
      ObjectDelete(0, nConv);
      ObjectDelete(0, nText);
      return;
     }

//--- seed bar: dotted vertical segment
   if(EnsureLine(nSeed, win, time[g_seedBar]))
     {
      ObjectSetInteger(0, nSeed, OBJPROP_COLOR, clrGray);
      ObjectSetInteger(0, nSeed, OBJPROP_STYLE, STYLE_DOT);
      ObjectSetInteger(0, nSeed, OBJPROP_WIDTH, 1);
      ObjectSetInteger(0, nSeed, OBJPROP_RAY_RIGHT, false);
      ObjectSetInteger(0, nSeed, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, nSeed, OBJPROP_HIDDEN, true);
     }

//--- first bar after which the error stays within tolerance: dashed segment
   if(g_measured < 0)
     {
      ObjectDelete(0, nConv);
      ObjectDelete(0, nText);
      return;
     }
   const datetime tConv = time[g_seedBar + g_measured];
   if(EnsureLine(nConv, win, tConv))
     {
      ObjectSetInteger(0, nConv, OBJPROP_COLOR, clrWhite);
      ObjectSetInteger(0, nConv, OBJPROP_STYLE, STYLE_DASH);
      ObjectSetInteger(0, nConv, OBJPROP_WIDTH, 1);
      ObjectSetInteger(0, nConv, OBJPROP_RAY_RIGHT, false);
      ObjectSetInteger(0, nConv, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, nConv, OBJPROP_HIDDEN, true);
     }

//--- label to the right of the dashed line, just above the tolerance level
   if(EnsureObject(nText, OBJ_TEXT, win, tConv, 17.0 + MathLog10(g_tol) + 0.6))
     {
      ObjectSetString(0, nText, OBJPROP_TEXT, "  warm-up " + IntegerToString(g_measured) + " bars");
      ObjectSetString(0, nText, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, nText, OBJPROP_FONTSIZE, 8);
      ObjectSetInteger(0, nText, OBJPROP_COLOR, InpTextColor);
      ObjectSetInteger(0, nText, OBJPROP_ANCHOR, ANCHOR_LEFT_LOWER);
      ObjectSetInteger(0, nText, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, nText, OBJPROP_HIDDEN, true);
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

   SetLine(0, StringFormat("%s x%d (%d) | Seed: %s | Data: %s",
                           SmoothingName(), g_stages, g_period, SeedName(), DatasetName()));

   if(!g_valid)
     {
      SetLine(1, g_message);
      for(int k = 2; k < PANEL_LINES; k++)
         SetLine(k, "");
      SetLine(5, "Verdict: n/a");
      return;
     }

   SetLine(1, StringFormat("Seed bar %s | error at seed %.2e | tolerance %.1e",
                           TimeToString(g_seedTime, TIME_DATE | TIME_MINUTES), g_e0, g_tol));

//--- measured warm-up against the one-stage estimate
   const string factor = (g_baseline > 0 && g_measured > 0)
                         ? StringFormat("x%.2f", (double)g_measured / g_baseline) : "n/a";
   if(g_measured >= 0)
      SetLine(2, StringFormat("Warm-up: %d bars = %.1f x period | 1-stage estimate %d (%s)",
                              g_measured, (double)g_measured / g_period, g_baseline, factor));
   else
      SetLine(2, StringFormat("Warm-up: more than %d bars (not converged) | 1-stage estimate %d",
                              g_curve, g_baseline));

   if(g_recommended >= 0)
      SetLine(3, StringFormat("Recommended (+%d%%): %d bars = %.1f x period",
                              g_margin, g_recommended, (double)g_recommended / g_period));
   else
      SetLine(3, "Recommended: n/a (increase Bars measured after the seed)");

//--- the warm-up under test and the guard used by Part 1
   const int    need60 = 60 * g_period;
   const string guard  = (g_measured < 0) ? "unknown" : ((need60 >= g_recommended) ? "OK" : "TOO SHORT");
   SetLine(4, StringFormat("Your warm-up %d bars: error %.2e | Part 1 guard %d bars: %s",
                           g_userWarmup, g_errAtUser, need60, guard));

//--- 1e-17 is the floor of the error index scale, a smaller residual is shown as 1e-17
   SetLine(5, StringFormat("Reference: residual <= %.1e (%s) | Verdict: %s",
                           MathMax(g_refResidual, 1.0e-17),
                           g_refStable ? "converged" : "NOT converged", g_verdict));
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
   if(g_period > 1000)
      g_period = 1000;

   g_stages = InpStages;
   if(g_stages < 1)
      g_stages = 1;
   if(g_stages > MAX_STAGES)
      g_stages = MAX_STAGES;

   g_curve = InpCurveBars;
   if(g_curve < 50)
      g_curve = 50;
   if(g_curve > 5000)
      g_curve = 5000;

   g_refBars = InpReferenceBars;
   if(g_refBars < 50)
      g_refBars = 50;
   if(g_refBars > 50000)
      g_refBars = 50000;

   g_userWarmup = InpWarmupBars;
   if(g_userWarmup < 0)
      g_userWarmup = 0;
   if(g_userWarmup > 100000)
      g_userWarmup = 100000;

   g_margin = InpSafetyMargin;
   if(g_margin < 0)
      g_margin = 0;
   if(g_margin > 200)
      g_margin = 200;

   g_tol = InpTolerance;
   if(g_tol < 1.0e-12)
      g_tol = 1.0e-12;
   if(g_tol > 1.0e-2)
      g_tol = 1.0e-2;

   g_alpha = (InpSmoothing == SMOOTH_EMA) ? 2.0 / (g_period + 1.0) : 1.0 / g_period;

//--- work arrays of the measurement
   if(ArrayResize(g_ref, g_curve + 1) != g_curve + 1 ||
      ArrayResize(g_dev, g_curve + 1) != g_curve + 1)
     {
      Print("WarmUpMeter: ArrayResize failed, error ", GetLastError());
      return(INIT_FAILED);
     }

//--- indicator buffers
   if(!SetIndexBuffer(0, ErrBuffer, INDICATOR_DATA) ||
      !SetIndexBuffer(1, ErrColor, INDICATOR_COLOR_INDEX) ||
      !SetIndexBuffer(2, TestBuffer, INDICATOR_DATA) ||
      !SetIndexBuffer(3, RefBuffer, INDICATOR_DATA) ||
      !SetIndexBuffer(4, SrcBuffer, INDICATOR_CALCULATIONS))
     {
      Print("WarmUpMeter: SetIndexBuffer failed, error ", GetLastError());
      return(INIT_FAILED);
     }
   for(int p = 0; p < 3; p++)
      PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);

//--- names and display precision
   g_shortname = StringFormat("WarmUp(%s,%d,x%d)", SmoothingName(), g_period, g_stages);
   IndicatorSetString(INDICATOR_SHORTNAME, g_shortname);
   IndicatorSetInteger(INDICATOR_DIGITS, 8);

//--- horizontal level at the tolerance (error index = 17 + log10(tolerance))
   IndicatorSetInteger(INDICATOR_LEVELS, 1);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 0, 17.0 + MathLog10(g_tol));
   IndicatorSetString(INDICATOR_LEVELTEXT, 0, "tolerance");
   IndicatorSetInteger(INDICATOR_LEVELCOLOR, 0, clrGray);
   IndicatorSetInteger(INDICATOR_LEVELSTYLE, 0, STYLE_DOT);

//--- unique object prefix so several instances do not collide
   g_prefix      = "WarmUp_" + IntegerToString((long)GetTickCount()) + "_";
   g_labelsReady = false;
   g_valid       = false;
   g_message     = "waiting for history";
   g_verdict     = "n/a";
   g_measured    = -1;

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
      PrintFormat("%s: measured warm-up %d bars, recommended %d bars, one-stage estimate %d bars, verdict %s",
                  g_shortname, g_measured, g_recommended, g_baseline, g_verdict);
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

//--- not enough history: the seed bar needs 10 reference bars before it
   if(rates_total < g_curve + 12)
     {
      for(int i = 0; i < rates_total; i++)
        {
         ErrBuffer[i]  = EMPTY_VALUE;
         ErrColor[i]   = 0.0;
         TestBuffer[i] = EMPTY_VALUE;
         RefBuffer[i]  = EMPTY_VALUE;
        }
      g_valid   = false;
      g_message = StringFormat("Not enough history: need %d bars, have %d", g_curve + 12, rates_total);
      UpdateMarkers(time);
      if(InpShowPanel)
         UpdatePanel();
      return(0);
     }

//--- step 1: source series, only for bars that changed
   const int start = full ? 0 : prev_calculated - 1;
   for(int i = start; i < rates_total; i++)
      SrcBuffer[i] = (InpDataset == DATASET_FIXED) ? FixedPrice(time[i]) : close[i];

//--- ticks of the forming bar: closed bars did not change, nothing to measure
   if(!newBar)
      return(rates_total);

//--- step 2: measurement on the closed bars, once per new bar.
//    The cleared range reaches back far enough to erase the old curve.
   const int from = full ? 0 : MathMax(0, prev_calculated - g_curve - 4);
   Measure(time, rates_total, from);

//--- step 3: markers and panel
   UpdateMarkers(time);
   if(InpShowPanel)
      UpdatePanel();

   return(rates_total);
  }
//+------------------------------------------------------------------+

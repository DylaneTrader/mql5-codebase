//+------------------------------------------------------------------+
//|                                         SqueezeDurationStats.mq5 |
//|                                   Copyright 2026, OLUWASOMIDOTUN |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, OLUWASOMIDOTUN"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Measures low-volatility squeezes on your own symbol and timeframe."
#property description "A squeeze is a run of bars in which the recent range is small against the ATR."
#property description "The panel shows how long squeezes last, how far the range expands in the bars"
#property description "after the release, and which side breaks first. It is a statistics tool, not a signal."

//--- indicator window and plots
#property indicator_separate_window
#property indicator_buffers 5
#property indicator_plots   4

//--- plot 1: length of the running squeeze, in bars
#property indicator_label1  "Squeeze length (bars)"
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_color1  clrGray,clrWhite
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//--- plot 2: mark on the bar that ended a squeeze, placed at the length of that squeeze
#property indicator_label2  "Release (length of the squeeze that ended)"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  clrWhite
#property indicator_width2  2

//--- plots 3 and 4: Data Window only
#property indicator_label3  "Range / ATR"
#property indicator_type3   DRAW_NONE
#property indicator_label4  "Squeeze went on after this length before (%)"
#property indicator_type4   DRAW_NONE

//--- object name prefix, every chart object of this program starts with it
#define PREFIX          "SQ_"
//--- number of text lines in the panel
#define PANEL_LINES     12
//--- squeezes that can have a box on the chart
#define MAX_RECENT      10
//--- squeezes whose look-ahead window is still open (safe upper limit)
#define MAX_PEND        40
//--- longest squeeze that has its own place in the length table
#define MAX_D           100
//--- rows of the length table
#define BUCKETS         5

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Squeeze definition"
input int    InpRangeBars      = 12;           // Bars in the range window (2-100)
input int    InpAtrPeriod      = 50;           // Wilder ATR period, the slow volatility baseline (5-200)
input double InpSqueezeRatio   = 2.0;          // Squeeze while range window / ATR is at or below this (0.5-10)
input int    InpMinBars        = 3;            // Shortest squeeze that is counted, in bars (2-20)

input group "After the squeeze"
input int    InpLookAhead      = 10;           // Bars measured after the release (2-50)

input group "Statistics"
input int    InpHistoryBars    = 50000;        // Newest bars analysed when the indicator loads (0 = all)
input int    InpMinCases       = 20;           // Fewest cases before a row shows percentages (5-500)

input group "Display"
input int    InpLongBars       = 10;           // Squeezes of this length or more get the second histogram color (1-100)
input bool   InpShowBoxes      = true;         // Draw the box of the running and of the latest squeezes on the chart
input int    InpBoxesShown     = 5;            // Finished squeezes that keep a box (0-10)
input bool   InpShowPanel      = true;         // Show the statistics panel
input color  InpRunColor       = clrGray;      // Histogram color of a short squeeze
input color  InpLongColor      = clrWhite;     // Histogram color of a long squeeze
input color  InpReleaseColor   = clrWhite;     // Color of the release mark
input color  InpBoxColor       = clrWhite;     // Color of the squeeze boxes
input color  InpTextColor      = clrSilver;    // Panel text color
input int    InpFontSize       = 8;            // Panel font size
input int    InpPanelX         = 8;            // Panel X offset in pixels
input int    InpPanelY         = 14;           // Panel Y offset in pixels

//+------------------------------------------------------------------+
//| Buffers and globals                                              |
//+------------------------------------------------------------------+
double   RunBuf[];                  // plot 1: length of the running squeeze
double   ColorBuf[];                // plot 1: color index (0 short, 1 long)
double   ReleaseBuf[];              // plot 2: release mark
double   RatioBuf[];                // plot 3: range window / ATR
double   SurviveBuf[];              // plot 4: share of squeezes that went on after this length

//--- validated copies of the inputs
int      g_rangeBars = 12;
int      g_atrPeriod = 50;
double   g_ratioLimit = 2.0;
int      g_minBars = 3;
int      g_look = 10;
int      g_history = 50000;
int      g_minCases = 20;
int      g_longBars = 10;
int      g_boxesShown = 5;
int      g_ringSize = 11;           // look-ahead + 1

//--- volatility state of the closed bars
int      g_cnt = 0;                 // bars processed since the analysis started
double   g_atr = 0.0;               // Wilder ATR of the last closed bar
double   g_atrSum = 0.0;            // sum of the true ranges while the ATR is being seeded
double   g_atrRing[];               // ATR of the last look-ahead + 1 bars, 0 while not ready
double   g_lastRatio = EMPTY_VALUE; // range window / ATR of the last closed bar

//--- the squeeze that is running
int      g_run = 0;                 // closed bars in the running squeeze
double   g_boxHigh = 0.0;           // highest high of the running squeeze
double   g_boxLow = 0.0;            // lowest low of the running squeeze
datetime g_runStart = 0;
datetime g_runEnd = 0;

//--- squeezes that have ended and wait for their look-ahead window to close
int      g_pendCount = 0;
int      g_pEnd[MAX_PEND];          // last bar of the squeeze
int      g_pDur[MAX_PEND];
double   g_pBoxHigh[MAX_PEND];
double   g_pBoxLow[MAX_PEND];
double   g_pAtr[MAX_PEND];          // ATR at the last bar of the squeeze
double   g_pHigh[MAX_PEND];         // highest high since the release
double   g_pLow[MAX_PEND];          // lowest low since the release
int      g_pSide[MAX_PEND];         // 0 no close beyond the box yet, 1 above, 2 below

//--- statistics
int      g_episodes = 0;            // squeezes that ended and count
int      g_sumDur = 0;
int      g_maxDur = 0;
int      g_durHist[MAX_D + 1];      // squeezes by length, the last place takes MAX_D and longer
int      g_bN[BUCKETS];             // squeezes with a closed look-ahead window, by length row
double   g_bExp[BUCKETS];           // sum of the expansion in ATR
double   g_bBox[BUCKETS];           // sum of the expansion in boxes
int      g_bBoxN[BUCKETS];
int      g_bUp[BUCKETS];            // first close beyond the box was above
int      g_bDn[BUCKETS];            // first close beyond the box was below
int      g_bNone[BUCKETS];          // no close beyond the box
double   g_baseSum = 0.0;           // control: range of the next bars after every bar, in ATR
int      g_baseN = 0;
int      g_barsAnalysed = 0;        // bars the statistics are based on (closed)
int      g_barsInSqueeze = 0;       // closed bars that belong to a squeeze run of any length

//--- squeezes that keep a box, newest last
int      g_recentCount = 0;
datetime g_recStart[MAX_RECENT];
datetime g_recEnd[MAX_RECENT];
double   g_recHigh[MAX_RECENT];
double   g_recLow[MAX_RECENT];

//--- state of the bar sequence
int      g_added = 0;               // bars before this index are closed and processed
int      g_firstBar = 0;            // first bar that is analysed
int      g_boxVer = 0;              // grows when the boxes have to change
int      g_boxDrawn = -1;           // state of the boxes on the chart
string   g_panelText[PANEL_LINES];  // text of every panel line

//--- names of the rows of the length table
const string g_rowName[BUCKETS] = {"<5", "5-7", "8-12", "13-20", "21+"};

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- validated copies of the inputs
   g_rangeBars = MathMax(2, MathMin(100, InpRangeBars));
   g_atrPeriod = MathMax(5, MathMin(200, InpAtrPeriod));
   g_ratioLimit = MathMax(0.5, MathMin(10.0, InpSqueezeRatio));
   g_minBars = MathMax(2, MathMin(20, InpMinBars));
   g_look = MathMax(2, MathMin(50, InpLookAhead));
   g_history = MathMax(0, InpHistoryBars);
   g_minCases = MathMax(5, MathMin(500, InpMinCases));
   g_longBars = MathMax(1, MathMin(100, InpLongBars));
   g_boxesShown = MathMax(0, MathMin(MAX_RECENT, InpBoxesShown));
   g_ringSize = g_look + 1;
   ArrayResize(g_atrRing, g_ringSize);

//--- indicator buffers
   if(!SetIndexBuffer(0, RunBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(1, ColorBuf, INDICATOR_COLOR_INDEX) ||
      !SetIndexBuffer(2, ReleaseBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(3, RatioBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(4, SurviveBuf, INDICATOR_DATA))
     {
      Print("SqueezeDurationStats: SetIndexBuffer failed, error ", GetLastError());
      return(INIT_FAILED);
     }

//--- no value means EMPTY_VALUE in every plot
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(2, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(3, PLOT_EMPTY_VALUE, EMPTY_VALUE);

//--- colors follow the inputs
   PlotIndexSetInteger(0, PLOT_COLOR_INDEXES, 2);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 0, InpRunColor);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 1, InpLongColor);
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, InpReleaseColor);
   PlotIndexSetInteger(1, PLOT_ARROW, 159);

   IndicatorSetString(INDICATOR_SHORTNAME, StringFormat("Squeeze Duration(%d,%d,%.1f)", g_rangeBars, g_atrPeriod, g_ratioLimit));
   IndicatorSetInteger(INDICATOR_DIGITS, 2);
   ResetState();
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//--- remove the boxes and the panel lines
   ObjectsDeleteAll(0, PREFIX);
   ChartRedraw(0);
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
   if(rates_total < 2)
      return(0);

//--- full recalculation: forget everything and decide where the analysis starts
//--- (also when the call goes back further than the bars that are already processed)
   int start = prev_calculated - 1;
   const bool full = (prev_calculated <= 0 || prev_calculated > rates_total || start < g_added);
   if(full)
     {
      start = 0;
      ResetState();
      g_firstBar = (g_history > 0) ? MathMax(0, rates_total - g_history) : 0;
      g_added = g_firstBar;
     }

//--- only new bars and the bar that was still forming are processed
   for(int i = start; i < rates_total; i++)
     {
      ClearBar(i);
      if(i < g_firstBar)
         continue;
      //--- the newest bar is still forming: it is shown, but it never changes the statistics
      if(i <= rates_total - 2 && i >= g_added)
        {
         ProcessClosedBar(i, time, high, low, close);
         g_added = i + 1;
        }
      else
         ShowFormingBar(i, high, low, close);
     }

   SyncBoxes();
   if(InpShowPanel)
      UpdatePanel();
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Forget the analysis and remove the chart objects                 |
//+------------------------------------------------------------------+
void ResetState()
  {
   ObjectsDeleteAll(0, PREFIX);
   g_cnt = 0;
   g_atr = 0.0;
   g_atrSum = 0.0;
   g_lastRatio = EMPTY_VALUE;
   g_run = 0;
   g_boxHigh = 0.0;
   g_boxLow = 0.0;
   g_runStart = 0;
   g_runEnd = 0;
   g_pendCount = 0;
   g_episodes = 0;
   g_sumDur = 0;
   g_maxDur = 0;
   g_baseSum = 0.0;
   g_baseN = 0;
   g_barsAnalysed = 0;
   g_barsInSqueeze = 0;
   g_recentCount = 0;
   ArrayInitialize(g_atrRing, 0.0);
   ArrayInitialize(g_durHist, 0);
   for(int b = 0; b < BUCKETS; b++)
     {
      g_bN[b] = 0;
      g_bExp[b] = 0.0;
      g_bBox[b] = 0.0;
      g_bBoxN[b] = 0;
      g_bUp[b] = 0;
      g_bDn[b] = 0;
      g_bNone[b] = 0;
     }
   g_added = 0;
   g_firstBar = 0;
   g_boxVer++;
   g_boxDrawn = -1;
   for(int k = 0; k < PANEL_LINES; k++)
      g_panelText[k] = "";
  }

//+------------------------------------------------------------------+
//| Empty all plots of one bar                                       |
//+------------------------------------------------------------------+
void ClearBar(const int i)
  {
   RunBuf[i] = EMPTY_VALUE;
   ColorBuf[i] = 0;
   ReleaseBuf[i] = EMPTY_VALUE;
   RatioBuf[i] = EMPTY_VALUE;
   SurviveBuf[i] = EMPTY_VALUE;
  }

//+------------------------------------------------------------------+
//| Row of the length table for a squeeze of d bars                  |
//+------------------------------------------------------------------+
int RowOf(const int d)
  {
   if(d < 5)
      return(0);
   if(d < 8)
      return(1);
   if(d < 13)
      return(2);
   if(d < 21)
      return(3);
   return(4);
  }

//+------------------------------------------------------------------+
//| Share of the squeezes that reached k bars and went on to k + 1,  |
//| from the squeezes that ended before now; -1 for too few cases    |
//+------------------------------------------------------------------+
double SurvivePct(const int k)
  {
   if(k < g_minBars || k >= MAX_D)
      return(-1.0);
   int reach = 0;
   for(int d = k; d <= MAX_D; d++)
      reach += g_durHist[d];
   if(reach < g_minCases)
      return(-1.0);
   return(100.0 * (reach - g_durHist[k]) / reach);
  }

//+------------------------------------------------------------------+
//| Number of squeezes that reached at least k bars                  |
//+------------------------------------------------------------------+
int ReachCount(const int k)
  {
   int reach = 0;
   for(int d = MathMax(k, 0); d <= MAX_D; d++)
      reach += g_durHist[d];
   return(reach);
  }

//+------------------------------------------------------------------+
//| Range of the last g_rangeBars bars that end at bar i             |
//+------------------------------------------------------------------+
double WindowRange(const int i, const double &high[], const double &low[])
  {
   double hh = high[i];
   double ll = low[i];
   for(int k = i - g_rangeBars + 1; k < i; k++)
     {
      if(high[k] > hh)
         hh = high[k];
      if(low[k] < ll)
         ll = low[k];
     }
   return(hh - ll);
  }

//+------------------------------------------------------------------+
//| A closed bar: update the volatility, the squeeze and the stats   |
//+------------------------------------------------------------------+
void ProcessClosedBar(const int i, const datetime &time[], const double &high[], const double &low[], const double &close[])
  {
//--- true range of the bar, the first analysed bar has no previous close
   double tr = high[i] - low[i];
   if(g_cnt > 0)
      tr = MathMax(tr, MathMax(MathAbs(high[i] - close[i - 1]), MathAbs(low[i] - close[i - 1])));

//--- Wilder ATR, seeded with the average of the first g_atrPeriod true ranges
   const double atrBefore = g_atr;     // ATR at the previous bar: the ATR at the end of a squeeze that ends now
   g_cnt++;
   if(g_cnt <= g_atrPeriod)
     {
      g_atrSum += tr;
      if(g_cnt == g_atrPeriod)
         g_atr = g_atrSum / g_atrPeriod;
     }
   else
      g_atr = (g_atr * (g_atrPeriod - 1) + tr) / g_atrPeriod;
   g_atrRing[i % g_ringSize] = (g_cnt >= g_atrPeriod) ? g_atr : 0.0;
   g_barsAnalysed++;

//--- control: the range of the next g_look bars after bar j = i - g_look, in ATR of bar j
   const int j = i - g_look;
   if(j >= g_firstBar)
     {
      const double atrJ = g_atrRing[j % g_ringSize];
      if(atrJ > 0.0)
        {
         double hh = high[j + 1];
         double ll = low[j + 1];
         for(int k = j + 2; k <= i; k++)
           {
            if(high[k] > hh)
               hh = high[k];
            if(low[k] < ll)
               ll = low[k];
           }
         g_baseSum += (hh - ll) / atrJ;
         g_baseN++;
        }
     }

//--- squeeze test: the range window against the ATR
   double ratio = EMPTY_VALUE;
   bool squeeze = false;
   if(g_cnt >= g_atrPeriod && g_cnt >= g_rangeBars && g_atr > 0.0)
     {
      ratio = WindowRange(i, high, low) / g_atr;
      squeeze = (ratio <= g_ratioLimit);
     }
   g_lastRatio = ratio;

//--- squeeze state machine
   const int runBefore = g_run;
   double release = EMPTY_VALUE;
   if(squeeze)
     {
      if(g_run == 0)
        {
         g_boxHigh = high[i];
         g_boxLow = low[i];
         g_runStart = time[i];
        }
      else
        {
         g_boxHigh = MathMax(g_boxHigh, high[i]);
         g_boxLow = MathMin(g_boxLow, low[i]);
        }
      g_run++;
      g_runEnd = time[i];
      g_barsInSqueeze++;
      g_boxVer++;
     }
   else
      if(runBefore > 0)
        {
         //--- the squeeze ended with bar i - 1 and this bar is the release
         g_boxVer++;
         if(runBefore >= g_minBars)
           {
            RecordEpisode(i, runBefore, atrBefore);
            release = runBefore;
           }
         g_run = 0;
        }

//--- bar i belongs to the look-ahead window of every squeeze that is still open
   for(int p = 0; p < g_pendCount; p++)
     {
      g_pHigh[p] = MathMax(g_pHigh[p], high[i]);
      g_pLow[p] = MathMin(g_pLow[p], low[i]);
      if(g_pSide[p] == 0)
        {
         if(close[i] > g_pBoxHigh[p])
            g_pSide[p] = 1;
         else
            if(close[i] < g_pBoxLow[p])
               g_pSide[p] = 2;
        }
     }
//--- the oldest squeeze is always the first to close its window
   while(g_pendCount > 0 && i >= g_pEnd[0] + g_look)
      FinishEpisode();

//--- values of the plots; the statistics are the ones from before this bar
   if(squeeze)
     {
      RunBuf[i] = g_run;
      ColorBuf[i] = (g_run >= g_longBars) ? 1 : 0;
      const double s = SurvivePct(g_run);
      if(s >= 0.0)
         SurviveBuf[i] = s;
     }
   ReleaseBuf[i] = release;
   RatioBuf[i] = ratio;
  }

//+------------------------------------------------------------------+
//| A squeeze that counts has ended: the last squeeze bar is i - 1   |
//+------------------------------------------------------------------+
void RecordEpisode(const int i, const int dur, const double atrEnd)
  {
   g_durHist[MathMin(dur, MAX_D)]++;
   g_episodes++;
   g_sumDur += dur;
   g_maxDur = MathMax(g_maxDur, dur);

//--- look-ahead window: bars i ... i + g_look - 1
   if(g_pendCount < MAX_PEND)
     {
      const int p = g_pendCount;
      g_pEnd[p] = i - 1;
      g_pDur[p] = dur;
      g_pBoxHigh[p] = g_boxHigh;
      g_pBoxLow[p] = g_boxLow;
      g_pAtr[p] = atrEnd;
      g_pHigh[p] = -DBL_MAX;
      g_pLow[p] = DBL_MAX;
      g_pSide[p] = 0;
      g_pendCount++;
     }

//--- box on the chart
   if(g_recentCount == MAX_RECENT)
     {
      for(int r = 1; r < MAX_RECENT; r++)
        {
         g_recStart[r - 1] = g_recStart[r];
         g_recEnd[r - 1] = g_recEnd[r];
         g_recHigh[r - 1] = g_recHigh[r];
         g_recLow[r - 1] = g_recLow[r];
        }
      g_recentCount--;
     }
   g_recStart[g_recentCount] = g_runStart;
   g_recEnd[g_recentCount] = g_runEnd;
   g_recHigh[g_recentCount] = g_boxHigh;
   g_recLow[g_recentCount] = g_boxLow;
   g_recentCount++;
  }

//+------------------------------------------------------------------+
//| The look-ahead window of the oldest squeeze is complete          |
//+------------------------------------------------------------------+
void FinishEpisode()
  {
   const int row = RowOf(g_pDur[0]);
   const double span = g_pHigh[0] - g_pLow[0];
   const double box = g_pBoxHigh[0] - g_pBoxLow[0];
   g_bN[row]++;
   g_bExp[row] += span / g_pAtr[0];
   if(box > 0.0)
     {
      g_bBox[row] += span / box;
      g_bBoxN[row]++;
     }
   if(g_pSide[0] == 1)
      g_bUp[row]++;
   else
      if(g_pSide[0] == 2)
         g_bDn[row]++;
      else
         g_bNone[row]++;

//--- remove the first entry of the queue
   for(int p = 1; p < g_pendCount; p++)
     {
      g_pEnd[p - 1] = g_pEnd[p];
      g_pDur[p - 1] = g_pDur[p];
      g_pBoxHigh[p - 1] = g_pBoxHigh[p];
      g_pBoxLow[p - 1] = g_pBoxLow[p];
      g_pAtr[p - 1] = g_pAtr[p];
      g_pHigh[p - 1] = g_pHigh[p];
      g_pLow[p - 1] = g_pLow[p];
      g_pSide[p - 1] = g_pSide[p];
     }
   g_pendCount--;
  }

//+------------------------------------------------------------------+
//| The newest bar is still forming: show it, never count it         |
//+------------------------------------------------------------------+
void ShowFormingBar(const int i, const double &high[], const double &low[], const double &close[])
  {
   if(i < g_firstBar + g_rangeBars - 1 || i < 1)
      return;
//--- true range and ATR as they would be if the bar closed now
   double tr = high[i] - low[i];
   if(g_cnt > 0)
      tr = MathMax(tr, MathMax(MathAbs(high[i] - close[i - 1]), MathAbs(low[i] - close[i - 1])));
   const int cnt = g_cnt + 1;
   if(cnt < g_atrPeriod || cnt < g_rangeBars)
      return;
   double atr;
   if(cnt == g_atrPeriod)
      atr = (g_atrSum + tr) / g_atrPeriod;
   else
      atr = (g_atr * (g_atrPeriod - 1) + tr) / g_atrPeriod;
   if(atr <= 0.0)
      return;
   const double ratio = WindowRange(i, high, low) / atr;
   RatioBuf[i] = ratio;
   if(ratio <= g_ratioLimit)
     {
      RunBuf[i] = g_run + 1;
      ColorBuf[i] = (g_run + 1 >= g_longBars) ? 1 : 0;
     }
  }

//+------------------------------------------------------------------+
//| Boxes for the running squeeze and for the newest finished ones.  |
//| They are redrawn only when the list of squeezes changes          |
//+------------------------------------------------------------------+
void SyncBoxes()
  {
   const bool visible = (InpShowBoxes && (g_boxesShown > 0 || g_run >= g_minBars));
   const int state = g_boxVer * 2 + (visible ? 1 : 0);
   if(state == g_boxDrawn)
      return;
   g_boxDrawn = state;
   ObjectsDeleteAll(0, PREFIX + "B");
   if(visible)
     {
      const int shown = MathMin(g_boxesShown, g_recentCount);
      for(int r = g_recentCount - shown; r < g_recentCount; r++)
         DrawBox(PREFIX + "B" + IntegerToString((long)g_recStart[r]), g_recStart[r], g_recEnd[r],
                 g_recHigh[r], g_recLow[r], STYLE_DASH);
      //--- the squeeze that is running now, once it is long enough to count
      if(g_run >= g_minBars)
         DrawBox(PREFIX + "BNOW", g_runStart, g_runEnd, g_boxHigh, g_boxLow, STYLE_DOT);
     }
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Create one box                                                   |
//+------------------------------------------------------------------+
void DrawBox(const string name, const datetime t1, const datetime t2,
             const double p1, const double p2, const ENUM_LINE_STYLE style)
  {
   ObjectCreate(0, name, OBJ_RECTANGLE, 0, t1, p1, t2, p2);
   ObjectSetInteger(0, name, OBJPROP_COLOR, InpBoxColor);
   ObjectSetInteger(0, name, OBJPROP_STYLE, style);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, name, OBJPROP_BACK, false);
   ObjectSetInteger(0, name, OBJPROP_FILL, false);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
  }

//+------------------------------------------------------------------+
//| Name of the chart period                                         |
//+------------------------------------------------------------------+
string PeriodText()
  {
   const int sec = PeriodSeconds();
   if(sec >= 2592000)
      return("MN1");
   if(sec >= 604800)
      return("W1");
   if(sec >= 86400)
      return(StringFormat("D%d", sec / 86400));
   if(sec >= 3600)
      return(StringFormat("H%d", sec / 3600));
   return(StringFormat("M%d", MathMax(1, sec / 60)));
  }

//+------------------------------------------------------------------+
//| Percentage text, or "--" when there are too few cases            |
//+------------------------------------------------------------------+
string PctText(const int part, const int total)
  {
   if(total < g_minCases || total <= 0)
      return(" -- ");
   return(StringFormat("%3.0f%%", 100.0 * part / total));
  }

//+------------------------------------------------------------------+
//| Percentage text without padding                                  |
//+------------------------------------------------------------------+
string PctShort(const int part, const int total)
  {
   if(total < g_minCases || total <= 0)
      return("--");
   return(StringFormat("%.0f%%", 100.0 * part / total));
  }

//+------------------------------------------------------------------+
//| One row of the length table                                      |
//+------------------------------------------------------------------+
string TableRow(const string label, const int n, const double expSum, const double boxSum, const int boxN,
                const int up, const int dn, const int none)
  {
   const string expText = (n >= g_minCases) ? StringFormat("%.2f", expSum / n) : "--";
   const string boxText = (boxN >= g_minCases) ? StringFormat("%.1f", boxSum / boxN) : "--";
   return(StringFormat("%-7s|%5d |%7s |%5s |%s |%s |%s", label, n, expText, boxText,
                       PctText(up, n), PctText(dn, n), PctText(none, n)));
  }

//+------------------------------------------------------------------+
//| Statistics panel                                                 |
//+------------------------------------------------------------------+
void UpdatePanel()
  {
//--- totals over all rows of the table
   int n = 0;
   int up = 0;
   int dn = 0;
   int none = 0;
   int boxN = 0;
   double expSum = 0.0;
   double boxSum = 0.0;
   for(int b = 0; b < BUCKETS; b++)
     {
      n += g_bN[b];
      up += g_bUp[b];
      dn += g_bDn[b];
      none += g_bNone[b];
      boxN += g_bBoxN[b];
      expSum += g_bExp[b];
      boxSum += g_bBox[b];
     }

   PanelLine(0, StringFormat("Squeeze Duration Statistics | %s %s | %d bars | range of %d bars <= %.2f x ATR(%d) | min %d bars | after: %d bars",
                             _Symbol, PeriodText(), g_barsAnalysed, g_rangeBars, g_ratioLimit, g_atrPeriod, g_minBars, g_look));
   if(g_episodes > 0)
      PanelLine(1, StringFormat("squeezes: %d | bars in a squeeze: %.0f%% | average length %.1f bars | longest %d bars",
                                g_episodes, 100.0 * g_barsInSqueeze / g_barsAnalysed, (double)g_sumDur / g_episodes, g_maxDur));
   else
      PanelLine(1, "squeezes: none yet");
   PanelLine(2, StringFormat("%-7s|%5s |%7s |%5s |%4s |%4s |%4s", "length", "n", "exp ATR", "x box", "up", "down", "none"));
   for(int r = 0; r < BUCKETS; r++)
      PanelLine(3 + r, TableRow(g_rowName[r], g_bN[r], g_bExp[r], g_bBox[r], g_bBoxN[r], g_bUp[r], g_bDn[r], g_bNone[r]));
   PanelLine(8, TableRow("all", n, expSum, boxSum, boxN, up, dn, none));

//--- control: the same measure after every bar, squeeze or not
   if(n >= g_minCases && g_baseN >= g_minCases && g_baseSum > 0.0)
      PanelLine(9, StringFormat("control, after any bar: range of the next %d bars = %.2f ATR | after a squeeze: %.2f ATR = x%.2f",
                                g_look, g_baseSum / g_baseN, expSum / n, (expSum / n) / (g_baseSum / g_baseN)));
   else
      PanelLine(9, StringFormat("control, after any bar: range of the next %d bars = -- | after a squeeze: -- (too few cases)", g_look));

//--- the squeeze that is running now, from the closed bars
   if(g_lastRatio == EMPTY_VALUE)
      PanelLine(10, "now: warming up, not enough bars for the ATR and the range window");
   else
      if(g_run == 0)
         PanelLine(10, StringFormat("now: no squeeze | range / ATR = %.2f (squeeze at %.2f or below)", g_lastRatio, g_ratioLimit));
      else
         if(g_run < g_minBars)
            PanelLine(10, StringFormat("now: squeeze building, %d of %d bars | range / ATR = %.2f", g_run, g_minBars, g_lastRatio));
         else
           {
            const double s = SurvivePct(g_run);
            PanelLine(10, StringFormat("now: squeeze for %d bars | box %s - %s | reached this length %d times, went on %s",
                                       g_run, DoubleToString(g_boxLow, _Digits), DoubleToString(g_boxHigh, _Digits),
                                       ReachCount(g_run), (s >= 0.0) ? StringFormat("%.0f%%", s) : "--"));
           }

//--- one line that can be copied into a comment
   if(g_episodes > 0)
      PanelLine(11, StringFormat("Compare symbols, post this line: %s %s | %d bars | squeezes %d | average %.1f bars | expansion %s | up %s down %s none %s",
                                 _Symbol, PeriodText(), g_barsAnalysed, g_episodes, (double)g_sumDur / g_episodes,
                                 (n >= g_minCases && g_baseN >= g_minCases && g_baseSum > 0.0)
                                 ? StringFormat("x%.2f", (expSum / n) / (g_baseSum / g_baseN)) : "--",
                                 PctShort(up, n), PctShort(dn, n), PctShort(none, n)));
   else
      PanelLine(11, StringFormat("Compare symbols, post this line: %s %s | %d bars | squeezes 0", _Symbol, PeriodText(), g_barsAnalysed));
  }

//+------------------------------------------------------------------+
//| Write one panel line, only when its text has changed             |
//+------------------------------------------------------------------+
void PanelLine(const int index, const string text)
  {
   if(g_panelText[index] == text)
      return;
   g_panelText[index] = text;
   const string name = PREFIX + "P" + IntegerToString(index);
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
     }
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpFontSize);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, InpPanelX);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, InpPanelY + index * (InpFontSize + 5));
   ObjectSetInteger(0, name, OBJPROP_COLOR, InpTextColor);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
  }
//+------------------------------------------------------------------+

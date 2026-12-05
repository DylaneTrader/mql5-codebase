//+------------------------------------------------------------------+
//|                                             CandleStreakStats.mq5 |
//|                                   Copyright 2026, OLUWASOMIDOTUN |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, OLUWASOMIDOTUN"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Counts runs of bars of the same color and measures what the next bar did after"
#property description "a run of every length: how often it continued, how often it reversed, and how far"
#property description "it moved in ATR. The figures come from the history of your own symbol and timeframe."

//--- indicator window and plots
#property indicator_separate_window
#property indicator_buffers 6
#property indicator_plots   4
#property indicator_level1  0.0
#property indicator_levelcolor clrDimGray
#property indicator_levelstyle STYLE_DOT

//--- plot 1: length of the run that ends in each bar, positive after up bars, negative after down bars
#property indicator_label1  "Streak (+ up, - down)"
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_color1  clrWhite,clrGray
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//--- plots 2 to 4: Data Window only
#property indicator_label2  "Continued before, same streak (%)"
#property indicator_type2   DRAW_NONE
#property indicator_label3  "Cases before, same streak"
#property indicator_type3   DRAW_NONE
#property indicator_label4  "Next bar before, in streak direction (ATR)"
#property indicator_type4   DRAW_NONE

//--- object name prefix, every chart object of this program starts with it
#define PREFIX          "CS_"
//--- longest value of InpMaxLen, and the number of panel lines: 2 header lines, the rows, 3 footer lines
#define MAX_LEN         12
#define PANEL_LINES     (MAX_LEN + 5)
//--- what the next bar did: continued the run, reversed it, or was a doji
#define OUT_CONT        0
#define OUT_REV         1
#define OUT_DOJI        2

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Streaks"
input int    InpMaxLen         = 7;            // Longest run that has its own row, longer runs share the last row (2-12)
input int    InpDojiPoints     = 0;            // A bar whose body is at most this many points is a doji (0-100)
input int    InpAtrPeriod      = 14;           // ATR period used to measure the next bar (2-100)

input group "Statistics"
input int    InpHistoryBars    = 20000;        // Newest bars analysed when the indicator loads (0 = all)
input int    InpMinCases       = 30;           // Fewest cases before a row shows percentages (5-1000)
input double InpZFlag          = 2.0;          // Mark a row with * when its z-score is at least this large (1-5)
input int    InpReportLength   = 3;            // Run length used in the line that is meant to be posted (1-12)

input group "Display"
input bool   InpShowPanel      = true;         // Show the statistics panel
input color  InpTextColor      = clrSilver;    // Panel text color
input int    InpFontSize       = 8;            // Panel font size
input int    InpPanelX         = 8;            // Panel X offset in pixels
input int    InpPanelY         = 14;           // Panel Y offset in pixels

//+------------------------------------------------------------------+
//| Buffers and globals                                              |
//+------------------------------------------------------------------+
double   StreakBuf[];               // plot 1: signed length of the run that ends in the bar
double   ColorBuf[];                // plot 1: color index, 0 = up run, 1 = down run
double   ContBuf[];                 // plot 2: how often the same run continued before this bar (%)
double   CasesBuf[];                // plot 3: how many cases that figure rests on
double   MoveBuf[];                 // plot 4: average move of the next bar in the run direction (ATR), before this bar
double   AtrBuf[];                  // calculation: Wilder ATR

//--- validated copies of the inputs
int      g_maxLen = 7;
int      g_doji = 0;
int      g_atrPeriod = 14;
int      g_history = 20000;
int      g_minCases = 30;
double   g_zFlag = 2.0;
int      g_report = 3;

//--- statistics, index [direction][length row]: direction 0 = up runs, 1 = down runs
int      g_cnt[2][MAX_LEN][3];      // cases by outcome of the next bar
double   g_moveSum[2][MAX_LEN];     // sum of the next bar's move in the run direction, in ATR
int      g_moveN[2][MAX_LEN];       // cases that have an ATR
int      g_nUp = 0;                 // closed bars by color, for the baseline
int      g_nDown = 0;
int      g_nDoji = 0;

//--- state
int      g_added = 0;               // bars before this index are closed and counted
int      g_firstBar = 0;            // first bar that is analysed
string   g_panelText[PANEL_LINES];  // text of every panel line

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- validated copies of the inputs
   g_maxLen = MathMax(2, MathMin(MAX_LEN, InpMaxLen));
   g_doji = MathMax(0, MathMin(100, InpDojiPoints));
   g_atrPeriod = MathMax(2, MathMin(100, InpAtrPeriod));
   g_history = MathMax(0, InpHistoryBars);
   g_minCases = MathMax(5, MathMin(1000, InpMinCases));
   g_zFlag = MathMax(1.0, MathMin(5.0, InpZFlag));
   g_report = MathMax(1, MathMin(g_maxLen, InpReportLength));

//--- indicator buffers
   if(!SetIndexBuffer(0, StreakBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(1, ColorBuf, INDICATOR_COLOR_INDEX) ||
      !SetIndexBuffer(2, ContBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(3, CasesBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(4, MoveBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(5, AtrBuf, INDICATOR_CALCULATIONS))
     {
      Print("CandleStreakStats: SetIndexBuffer failed, error ", GetLastError());
      return(INIT_FAILED);
     }

//--- empty values: 0 = no run, -1 = no percentage, EMPTY_VALUE = no move
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, 0.0);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, -1.0);
   PlotIndexSetDouble(2, PLOT_EMPTY_VALUE, 0.0);
   PlotIndexSetDouble(3, PLOT_EMPTY_VALUE, EMPTY_VALUE);

   IndicatorSetString(INDICATOR_SHORTNAME, StringFormat("Candle Streaks(%d)", g_maxLen));
   IndicatorSetInteger(INDICATOR_DIGITS, 2);
   ResetState();
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//--- remove the panel lines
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
//--- (also when the call goes back further than the bars that are already counted)
   int start = prev_calculated - 1;
   if(prev_calculated <= 0 || prev_calculated > rates_total || start < g_added)
     {
      start = 0;
      ResetState();
      g_firstBar = (g_history > 0) ? MathMax(0, rates_total - g_history) : 0;
      g_added = g_firstBar;
     }

//--- only new bars and the bar that was still forming are processed
   for(int i = start; i < rates_total; i++)
     {
      if(i < g_firstBar)
        {
         ClearBar(i);
         continue;
        }
      ProcessBar(i, rates_total, open, high, low, close);
     }

   if(InpShowPanel)
      UpdatePanel(rates_total);
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Forget the analysis                                              |
//+------------------------------------------------------------------+
void ResetState()
  {
   for(int d = 0; d < 2; d++)
      for(int r = 0; r < MAX_LEN; r++)
        {
         g_moveSum[d][r] = 0.0;
         g_moveN[d][r] = 0;
         for(int o = 0; o < 3; o++)
            g_cnt[d][r][o] = 0;
        }
   g_nUp = 0;
   g_nDown = 0;
   g_nDoji = 0;
   g_added = 0;
   g_firstBar = 0;
   for(int p = 0; p < PANEL_LINES; p++)
      g_panelText[p] = "";
  }

//+------------------------------------------------------------------+
//| Empty buffers of a bar that is not analysed                      |
//+------------------------------------------------------------------+
void ClearBar(const int i)
  {
   StreakBuf[i] = 0.0;
   ColorBuf[i] = 0.0;
   ContBuf[i] = -1.0;
   CasesBuf[i] = 0.0;
   MoveBuf[i] = EMPTY_VALUE;
   AtrBuf[i] = 0.0;
  }

//+------------------------------------------------------------------+
//| Color of a bar: 1 up, -1 down, 0 doji                            |
//+------------------------------------------------------------------+
int BarColor(const double o, const double c)
  {
   const double body = c - o;
//--- a body of up to InpDojiPoints points (plus rounding of half a point) is a doji
   if(MathAbs(body) < (g_doji + 0.5) * _Point)
      return(0);
   return((body > 0.0) ? 1 : -1);
  }

//+------------------------------------------------------------------+
//| Row of the statistics for a run length (the last row takes all   |
//| longer runs)                                                     |
//+------------------------------------------------------------------+
int RowOfLength(const int length)
  {
   return(MathMin(length, g_maxLen) - 1);
  }

//+------------------------------------------------------------------+
//| Process one bar. A bar is shown with the statistics of the pairs |
//| that were completed before it, and only after that does its own  |
//| pair (the bar before it and this bar) enter the statistics. A    |
//| bar that is still forming is shown, but it is never counted.     |
//+------------------------------------------------------------------+
void ProcessBar(const int i,
                const int rates_total,
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[])
  {
   const int barColor = BarColor(open[i], close[i]);
   const int k = i - g_firstBar;                     // bars since the analysis started

//--- the run that ends in this bar
   double run = 0.0;
   if(barColor != 0)
     {
      run = (double)barColor;
      if(k > 0 && StreakBuf[i - 1] * barColor > 0.0)
         run = StreakBuf[i - 1] + barColor;
     }
   StreakBuf[i] = run;
   ColorBuf[i] = (run >= 0.0) ? 0.0 : 1.0;

//--- Wilder ATR: a plain average while the first bars arrive, then the usual recursion
   double tr = high[i] - low[i];
   if(i > 0)
      tr = MathMax(tr, MathMax(MathAbs(high[i] - close[i - 1]), MathAbs(low[i] - close[i - 1])));
   if(k == 0)
      AtrBuf[i] = tr;
   else
      if(k < g_atrPeriod)
         AtrBuf[i] = (AtrBuf[i - 1] * k + tr) / (k + 1);
      else
         AtrBuf[i] = (AtrBuf[i - 1] * (g_atrPeriod - 1) + tr) / g_atrPeriod;

//--- what history says about a run of this length, from pairs completed before this bar
   ContBuf[i] = -1.0;
   CasesBuf[i] = 0.0;
   MoveBuf[i] = EMPTY_VALUE;
   if(run != 0.0)
     {
      const int dir = (run > 0.0) ? 0 : 1;
      const int row = RowOfLength((int)MathAbs(run));
      const int cases = g_cnt[dir][row][OUT_CONT] + g_cnt[dir][row][OUT_REV] + g_cnt[dir][row][OUT_DOJI];
      CasesBuf[i] = (double)cases;
      if(cases > 0)
         ContBuf[i] = 100.0 * g_cnt[dir][row][OUT_CONT] / cases;
      if(g_moveN[dir][row] > 0)
         MoveBuf[i] = g_moveSum[dir][row] / g_moveN[dir][row];
     }

//--- a bar that is closed and not yet counted enters the statistics (the newest bar is still forming)
   if(i > rates_total - 2 || i < g_added)
      return;

   if(barColor > 0)
      g_nUp++;
   else
      if(barColor < 0)
         g_nDown++;
      else
         g_nDoji++;

//--- the pair: the run that ended in the bar before, and what this bar did
   if(k > 0 && StreakBuf[i - 1] != 0.0)
     {
      const double before = StreakBuf[i - 1];
      const int prevColor = (before > 0.0) ? 1 : -1;
      const int dir = (before > 0.0) ? 0 : 1;
      const int row = RowOfLength((int)MathAbs(before));
      int outcome = OUT_DOJI;
      if(barColor == prevColor)
         outcome = OUT_CONT;
      else
         if(barColor == -prevColor)
            outcome = OUT_REV;
      g_cnt[dir][row][outcome]++;

      //--- the move of this bar in the direction of the run, in ATR of the bar before (once the ATR has warmed up)
      const double atrBefore = AtrBuf[i - 1];
      if(k >= g_atrPeriod && atrBefore > 0.0)
        {
         g_moveSum[dir][row] += (close[i] - open[i]) * prevColor / atrBefore;
         g_moveN[dir][row]++;
        }
     }
   g_added = i + 1;
  }

//+------------------------------------------------------------------+
//| Period of the chart as text                                      |
//+------------------------------------------------------------------+
string PeriodText()
  {
   const int sec = PeriodSeconds();
   if(sec < 3600)
      return(StringFormat("M%d", sec / 60));
   if(sec < 86400)
      return(StringFormat("H%d", sec / 3600));
   if(sec < 604800)
      return(StringFormat("D%d", sec / 86400));
   if(sec < 2592000)
      return("W1");
   return("MN1");
  }

//+------------------------------------------------------------------+
//| Label of a row: 1, 2, ... and "7+" for the last one              |
//+------------------------------------------------------------------+
string RowLabel(const int row)
  {
   return((row == g_maxLen - 1) ? StringFormat("%d+", g_maxLen) : IntegerToString(row + 1));
  }

//+------------------------------------------------------------------+
//| z-score of the continuation rate against the share of bars of    |
//| that color: how many standard errors apart they are              |
//+------------------------------------------------------------------+
double ZScore(const int continued, const int cases, const double baseline)
  {
   if(cases <= 0 || baseline <= 0.0 || baseline >= 1.0)
      return(0.0);
   return(((double)continued / cases - baseline) / MathSqrt(baseline * (1.0 - baseline) / cases));
  }

//+------------------------------------------------------------------+
//| Text of one half of a row: cases, continuation, move, flag       |
//+------------------------------------------------------------------+
string RowHalf(const int dir, const int row, const double baseline)
  {
   const int cases = g_cnt[dir][row][OUT_CONT] + g_cnt[dir][row][OUT_REV] + g_cnt[dir][row][OUT_DOJI];
   if(cases < g_minCases)
      return(StringFormat("%6d %6s %6s  ", cases, "--", "--"));
   const double z = ZScore(g_cnt[dir][row][OUT_CONT], cases, baseline);
   const string move = (g_moveN[dir][row] > 0) ? StringFormat("%+.2f", g_moveSum[dir][row] / g_moveN[dir][row]) : "--";
   return(StringFormat("%6d %5.1f%% %6s %s", cases, 100.0 * g_cnt[dir][row][OUT_CONT] / cases, move,
                       (MathAbs(z) >= g_zFlag) ? "*" : " "));
  }

//+------------------------------------------------------------------+
//| Create or update one panel line (main chart window)              |
//+------------------------------------------------------------------+
void PanelLine(const int index, const string text)
  {
//--- unchanged lines cost nothing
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
//| Rebuild the text of the panel                                    |
//+------------------------------------------------------------------+
void UpdatePanel(const int rates_total)
  {
   const int closed = g_nUp + g_nDown + g_nDoji;
   const double upShare = (closed > 0) ? (double)g_nUp / closed : 0.0;
   const double downShare = (closed > 0) ? (double)g_nDown / closed : 0.0;

   PanelLine(0, StringFormat("Candle Streak Statistics | %s %s | %d closed bars | a doji ends a run", _Symbol, PeriodText(),
                             closed));
   PanelLine(1, StringFormat("%-3s| %6s %6s %6s %s | %6s %6s %6s %s", "N", "UP n", "cont%", "next", "z", "DN n", "cont%",
                             "next", "z"));

//--- one row per run length: what the next bar did after an up run and after a down run
   for(int r = 0; r < g_maxLen; r++)
      PanelLine(2 + r, StringFormat("%-3s| %s | %s", RowLabel(r), RowHalf(0, r, upShare), RowHalf(1, r, downShare)));

//--- baseline
   PanelLine(2 + g_maxLen, StringFormat("baseline: up bars %.1f%% | down bars %.1f%% | doji %.1f%% | z * = |z| >= %.1f, rows need %d cases",
                                        100.0 * upShare, 100.0 * downShare, (closed > 0) ? 100.0 * g_nDoji / closed : 0.0,
                                        g_zFlag, g_minCases));

//--- the newest bar and what history says about its run
   const int last = rates_total - 1;
   string now = "now: no run (doji)";
   if(StreakBuf[last] != 0.0)
     {
      now = StringFormat("now: %s run of %d (forming bar) | before: continued %s of %d cases", (StreakBuf[last] > 0.0) ? "up" : "down",
                         (int)MathAbs(StreakBuf[last]), (ContBuf[last] >= 0.0) ? StringFormat("%.1f%%", ContBuf[last]) : "--",
                         (int)CasesBuf[last]);
     }
   PanelLine(3 + g_maxLen, now);

//--- one line that can be pasted into a comment, to compare symbols
   const int row = g_report - 1;
   const int casesUp = g_cnt[0][row][OUT_CONT] + g_cnt[0][row][OUT_REV] + g_cnt[0][row][OUT_DOJI];
   const int casesDown = g_cnt[1][row][OUT_CONT] + g_cnt[1][row][OUT_REV] + g_cnt[1][row][OUT_DOJI];
   PanelLine(4 + g_maxLen, StringFormat("Compare symbols, post this line: %s %s | %d bars | up bars %.1f%% | after %s up: cont %s (n=%d) | after %s down: cont %s (n=%d)",
                                        _Symbol, PeriodText(), closed, 100.0 * upShare, RowLabel(row),
                                        (casesUp > 0) ? StringFormat("%.1f%%", 100.0 * g_cnt[0][row][OUT_CONT] / casesUp) : "--",
                                        casesUp, RowLabel(row),
                                        (casesDown > 0) ? StringFormat("%.1f%%", 100.0 * g_cnt[1][row][OUT_CONT] / casesDown) : "--",
                                        casesDown));
   ChartRedraw(0);
  }
//+------------------------------------------------------------------+

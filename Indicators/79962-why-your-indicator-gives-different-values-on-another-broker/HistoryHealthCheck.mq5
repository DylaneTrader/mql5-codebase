//+------------------------------------------------------------------+
//|                                           HistoryHealthCheck.mq5 |
//|                                   Copyright 2026, OLUWASOMIDOTUN |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, OLUWASOMIDOTUN"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Checks the bar history of the chart for six defects that make an indicator"
#property description "give different values on another broker: missing bars, bad values, filler bars,"
#property description "repeated bars, bars without ticks and price spikes. Shows a health score per symbol."

//--- indicator window and plots
#property indicator_separate_window
#property indicator_buffers 6
#property indicator_plots   4

//--- plot 1: defects found in each bar, color = the most important defect of the bar
#property indicator_label1  "Defects in bar"
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_color1  clrWhite,clrSilver,clrDarkGray,clrGray,clrDimGray,C'80,80,80'
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//--- plots 2 to 4: Data Window only
#property indicator_label2  "Clean bars, rolling (%)"
#property indicator_type2   DRAW_NONE
#property indicator_label3  "Missing bars before this bar"
#property indicator_type3   DRAW_NONE
#property indicator_label4  "Defect mask (1 hole, 2 bad, 4 filler, 8 repeat, 16 no ticks, 32 spike)"
#property indicator_type4   DRAW_NONE

//--- object name prefix, every chart object of this program starts with it
#define PREFIX          "HH_"
//--- number of text lines in the panel
#define PANEL_LINES     8
//--- defect types, also the bit numbers in the mask and the first columns of the cumulative table
#define NTYPES          6
//--- further columns of the cumulative table: defective bars, missing bars, session breaks
#define COL_BAD         6
#define COL_MISS        7
#define COL_BRK         8
#define NCOLS           9
//--- largest holes that are remembered
#define TOP_HOLES       3
//--- fewest bars for a verdict
#define MIN_VERDICT     100

//+------------------------------------------------------------------+
//| Enumerations                                                     |
//+------------------------------------------------------------------+
//--- defect types, in the order of importance (the color of a bar follows the first one that applies)
enum ENUM_DEFECT
  {
   DEFECT_HOLE    = 0,  // bars are missing before this bar
   DEFECT_BAD     = 1,  // impossible prices, or the time does not increase
   DEFECT_FILLER  = 2,  // flat bar that starts at the previous close and has (almost) no ticks
   DEFECT_REPEAT  = 3,  // the bar is identical to the previous bar
   DEFECT_ZEROVOL = 4,  // the bar has no ticks
   DEFECT_SPIKE   = 5   // a wick far longer than the usual range
  };

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Holes"
input int    InpMinMissing     = 1;            // Fewest missing bars in a row that count as a hole (1-100)
input int    InpBreakMinutes   = 120;          // A step in time longer than this is a session break, not a hole (1-10080)

input group "Other checks"
input bool   InpUseFiller      = true;         // Look for filler bars (flat, starting at the previous close)
input int    InpFillerTicks    = 1;            // Most ticks a flat bar may have to be called a filler bar (0-10)
input bool   InpUseRepeat      = true;         // Look for bars identical to the previous bar
input bool   InpUseZeroVolume  = true;         // Look for bars without ticks
input bool   InpUseSpike       = true;         // Look for price spikes
input double InpSpikeAtr       = 6.0;          // Wick length that counts as a spike, in ATR (2-50)
input int    InpAtrPeriod      = 14;           // ATR period for the spike test (2-100)

input group "Score"
input int    InpHistoryBars    = 50000;        // Newest bars analysed when the indicator loads (0 = all)
input int    InpWindowBars     = 1000;         // Bars in the recent window and in the rolling clean share (50-20000)
input double InpGoodScore      = 99.0;         // Score from which the history is called GOOD (percent)
input double InpPoorScore      = 95.0;         // Score below which the history is called POOR (percent)

input group "Display"
input bool   InpShowPanel      = true;         // Show the statistics panel
input color  InpTextColor      = clrSilver;    // Panel text color
input int    InpFontSize       = 8;            // Panel font size
input int    InpPanelX         = 8;            // Panel X offset in pixels
input int    InpPanelY         = 14;           // Panel Y offset in pixels

//+------------------------------------------------------------------+
//| Buffers and globals                                              |
//+------------------------------------------------------------------+
double   DefBuf[];                  // plot 1: number of defects in the bar
double   ClsBuf[];                  // plot 1: color index = the most important defect
double   CleanBuf[];                // plot 2: share of clean bars in the last InpWindowBars bars
double   MissBuf[];                 // plot 3: bars missing before this bar
double   MaskBuf[];                 // plot 4: defect mask
double   AtrBuf[];                  // calculation: robust ATR for the spike test

//--- cumulative counts from the first analysed bar to each bar: one row per bar, NCOLS columns
int      g_cum[][NCOLS];

//--- validated copies of the inputs
bool     g_ok = true;               // false when the timeframe is not intraday
int      g_barLen = 60;             // length of a bar in seconds
long     g_breakSec = 7200;         // a step in time longer than this is a session break
int      g_minMissing = 1;
int      g_fillerTicks = 1;
int      g_atrPeriod = 14;
double   g_spikeAtr = 6.0;
int      g_window = 1000;
int      g_history = 50000;
double   g_good = 99.0;
double   g_poor = 95.0;

//--- state
int      g_added = 0;               // bars before this index have been looked at as new bars
int      g_firstBar = 0;            // first bar that is analysed
int      g_topMiss[TOP_HOLES];      // the largest holes: missing bars ...
datetime g_topTime[TOP_HOLES];      // ... and the time of the bar after the hole
string   g_panelText[PANEL_LINES];  // text of every panel line

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- the check needs bars shorter than one day
   g_ok = (PeriodSeconds() < 86400);

//--- validated copies of the inputs
   g_barLen = MathMax(1, PeriodSeconds());
   g_minMissing = MathMax(1, MathMin(100, InpMinMissing));
//--- the break limit is never shorter than the smallest hole
   g_breakSec = MathMax((long)MathMax(1, MathMin(10080, InpBreakMinutes)) * 60, (long)(g_minMissing + 1) * g_barLen);
   g_fillerTicks = MathMax(0, MathMin(10, InpFillerTicks));
   g_atrPeriod = MathMax(2, MathMin(100, InpAtrPeriod));
   g_spikeAtr = MathMax(2.0, MathMin(50.0, InpSpikeAtr));
   g_window = MathMax(50, MathMin(20000, InpWindowBars));
   g_history = MathMax(0, InpHistoryBars);
   g_good = MathMax(0.0, MathMin(100.0, InpGoodScore));
   g_poor = MathMax(0.0, MathMin(g_good, InpPoorScore));

//--- indicator buffers
   if(!SetIndexBuffer(0, DefBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(1, ClsBuf, INDICATOR_COLOR_INDEX) ||
      !SetIndexBuffer(2, CleanBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(3, MissBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(4, MaskBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(5, AtrBuf, INDICATOR_CALCULATIONS))
     {
      Print("HistoryHealthCheck: SetIndexBuffer failed, error ", GetLastError());
      return(INIT_FAILED);
     }

//--- empty values: 0 means "no defect", -1 means "no value" for the rolling share
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, 0.0);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, -1.0);
   PlotIndexSetDouble(2, PLOT_EMPTY_VALUE, 0.0);
   PlotIndexSetDouble(3, PLOT_EMPTY_VALUE, 0.0);

   IndicatorSetString(INDICATOR_SHORTNAME, StringFormat("History Health(%d min)", g_barLen / 60));
   IndicatorSetInteger(INDICATOR_DIGITS, 1);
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
//--- daily and longer bars: a missing bar cannot be told from a closed market
   if(!g_ok)
     {
      for(int i = MathMax(0, prev_calculated - 1); i < rates_total; i++)
         ClearBar(i);
      if(InpShowPanel)
         PanelLine(0, "History Health Check needs an intraday timeframe (shorter than D1)");
      return(rates_total);
     }
   if(rates_total < 2)
      return(0);

//--- full recalculation: forget everything and decide where the analysis starts
   int start = prev_calculated - 1;
   if(prev_calculated <= 0 || prev_calculated > rates_total)
     {
      start = 0;
      ResetState();
      g_firstBar = (g_history > 0) ? MathMax(0, rates_total - g_history) : 0;
      g_added = g_firstBar;
     }

//--- one row of the cumulative table per bar
   if(ArrayRange(g_cum, 0) < rates_total)
      if(ArrayResize(g_cum, rates_total, 4096) < 0)
        {
         Print("HistoryHealthCheck: not enough memory for ", rates_total, " bars");
         return(0);
        }

//--- only new bars and the bar that was still forming are processed
   for(int i = start; i < rates_total; i++)
     {
      if(i < g_firstBar)
        {
         ClearBar(i);
         continue;
        }
      const int missing = Evaluate(i, rates_total, time, open, high, low, close, tick_volume);

      //--- a hole is fixed once its bar exists, so it is looked at exactly once
      if(i >= g_added)
        {
         if(missing > 0)
            RememberHole(missing, time[i]);
         g_added = i + 1;
        }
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
   g_added = 0;
   g_firstBar = 0;
   for(int h = 0; h < TOP_HOLES; h++)
     {
      g_topMiss[h] = 0;
      g_topTime[h] = 0;
     }
   for(int p = 0; p < PANEL_LINES; p++)
      g_panelText[p] = "";
  }

//+------------------------------------------------------------------+
//| Empty buffers of a bar that is not analysed                      |
//+------------------------------------------------------------------+
void ClearBar(const int i)
  {
   DefBuf[i] = 0.0;
   ClsBuf[i] = 0.0;
   CleanBuf[i] = -1.0;
   MissBuf[i] = 0.0;
   MaskBuf[i] = 0.0;
   AtrBuf[i] = 0.0;
  }

//+------------------------------------------------------------------+
//| Remember the largest holes (called once per bar)                 |
//+------------------------------------------------------------------+
void RememberHole(const int missing, const datetime barTime)
  {
//--- find the place in the list, largest first; an equal hole keeps the older one first
   int place = TOP_HOLES;
   for(int h = 0; h < TOP_HOLES; h++)
      if(missing > g_topMiss[h])
        {
         place = h;
         break;
        }
   if(place >= TOP_HOLES)
      return;
   for(int h = TOP_HOLES - 1; h > place; h--)
     {
      g_topMiss[h] = g_topMiss[h - 1];
      g_topTime[h] = g_topTime[h - 1];
     }
   g_topMiss[place] = missing;
   g_topTime[place] = barTime;
  }

//+------------------------------------------------------------------+
//| Judge one bar. Returns the number of bars missing before it.     |
//| It uses the bar before it, never a later bar, so the result for  |
//| a bar that is still forming changes only with its own values.    |
//+------------------------------------------------------------------+
int Evaluate(const int i,
             const int rates_total,
             const datetime &time[],
             const double &open[],
             const double &high[],
             const double &low[],
             const double &close[],
             const long &tick_volume[])
  {
   const double eps = 0.5 * _Point;                  // prices closer than half a point are equal
   const double o = open[i];
   const double h = high[i];
   const double l = low[i];
   const double c = close[i];
   int  mask = 0;
   int  missing = 0;
   bool sessionBreak = false;

//--- bad values: impossible prices
   bool bad = (!MathIsValidNumber(o) || !MathIsValidNumber(h) || !MathIsValidNumber(l) || !MathIsValidNumber(c) ||
               o <= 0.0 || h <= 0.0 || l <= 0.0 || c <= 0.0 ||
               h < l - eps || h < MathMax(o, c) - eps || l > MathMin(o, c) + eps);

//--- time: a step back or no step is bad, a long step is a session break, a medium step is a hole
   if(i > 0)
     {
      const long step = (long)(time[i] - time[i - 1]);
      if(step <= 0)
         bad = true;
      else
         if(step > g_breakSec)
            sessionBreak = true;
         else
           {
            missing = (int)(step / g_barLen) - 1;
            if(missing >= g_minMissing)
               mask |= (1 << DEFECT_HOLE);
            else
               missing = 0;
           }
     }
   if(bad)
      mask |= (1 << DEFECT_BAD);

//--- ATR for the spike test: the range of one bar is limited to InpSpikeAtr times the ATR,
//--- so a single spike does not raise the ATR for the bars after it
   const int k = i - g_firstBar;                     // bars since the analysis started
   const double atrPrev = (k > 0) ? AtrBuf[i - 1] : 0.0;
   if(InpUseSpike && !bad && k >= g_atrPeriod && atrPrev > 0.0)
     {
      const double wick = MathMax(h - MathMax(o, c), MathMin(o, c) - l);
      if(wick > g_spikeAtr * atrPrev)
         mask |= (1 << DEFECT_SPIKE);
     }
   if(bad)
      AtrBuf[i] = atrPrev;
   else
     {
      double tr = h - l;
      if(i > 0)
         tr = MathMax(tr, MathMax(MathAbs(h - close[i - 1]), MathAbs(l - close[i - 1])));
      if(k == 0)
         AtrBuf[i] = tr;
      else
         if(k < g_atrPeriod)
            AtrBuf[i] = (atrPrev * k + tr) / (k + 1);
         else
           {
            const double capped = (atrPrev > 0.0) ? MathMin(tr, g_spikeAtr * atrPrev) : tr;
            AtrBuf[i] = (atrPrev * (g_atrPeriod - 1) + capped) / g_atrPeriod;
           }
     }

//--- filler bar: flat, starts at the previous close, almost no ticks
   if(InpUseFiller && !bad && i > 0 && (h - l) < eps && MathAbs(o - close[i - 1]) < eps &&
      tick_volume[i] <= g_fillerTicks)
      mask |= (1 << DEFECT_FILLER);

//--- repeated bar: all four prices equal to the previous bar, and the bar is not flat
   if(InpUseRepeat && !bad && i > 0 && (h - l) >= eps &&
      MathAbs(o - open[i - 1]) < eps && MathAbs(h - high[i - 1]) < eps &&
      MathAbs(l - low[i - 1]) < eps && MathAbs(c - close[i - 1]) < eps)
      mask |= (1 << DEFECT_REPEAT);

//--- a real bar has at least one tick
   if(InpUseZeroVolume && tick_volume[i] == 0)
      mask |= (1 << DEFECT_ZEROVOL);

//--- buffers: height = number of defects, color = the most important defect
   int count = 0;
   int first = 0;
   for(int t = NTYPES - 1; t >= 0; t--)
      if((mask & (1 << t)) != 0)
        {
         count++;
         first = t;
        }
   DefBuf[i] = (double)count;
   ClsBuf[i] = (double)first;
   MissBuf[i] = (double)missing;
   MaskBuf[i] = (double)mask;

//--- cumulative counts from the first analysed bar
   for(int t = 0; t < NTYPES; t++)
      g_cum[i][t] = ((k > 0) ? g_cum[i - 1][t] : 0) + (((mask & (1 << t)) != 0) ? 1 : 0);
   g_cum[i][COL_BAD] = ((k > 0) ? g_cum[i - 1][COL_BAD] : 0) + ((mask != 0) ? 1 : 0);
   g_cum[i][COL_MISS] = ((k > 0) ? g_cum[i - 1][COL_MISS] : 0) + missing;
   g_cum[i][COL_BRK] = ((k > 0) ? g_cum[i - 1][COL_BRK] : 0) + (sessionBreak ? 1 : 0);

//--- share of clean bars in the last InpWindowBars bars, from the cumulative counts
   const int inWindow = MathMin(g_window, k + 1);
   if(inWindow < g_window)
      CleanBuf[i] = -1.0;
   else
     {
      const int baseBar = i - inWindow;
      const int baseBad = (baseBar >= g_firstBar) ? g_cum[baseBar][COL_BAD] : 0;
      CleanBuf[i] = 100.0 * (inWindow - (g_cum[i][COL_BAD] - baseBad)) / inWindow;
     }
   return(missing);
  }

//+------------------------------------------------------------------+
//| Period of the chart as text                                      |
//+------------------------------------------------------------------+
string PeriodText()
  {
   const int sec = PeriodSeconds();
   if(sec < 3600)
      return(StringFormat("M%d", sec / 60));
   return(StringFormat("H%d", sec / 3600));
  }

//+------------------------------------------------------------------+
//| Text of one defect count, or "off" when the check is switched off|
//+------------------------------------------------------------------+
string DefectText(const string name, const bool enabled, const int count)
  {
   return(enabled ? StringFormat("%s %d", name, count) : name + " off");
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
   const int last = rates_total - 1;
   const int n = last - g_firstBar + 1;              // bars analysed
   const int bad = g_cum[last][COL_BAD];             // bars with at least one defect
   const int miss = g_cum[last][COL_MISS];           // bars missing inside holes
   const int brk = g_cum[last][COL_BRK];             // session breaks

//--- score = completeness (bars present against bars expected) x clean bars
   const double completeness = 100.0 * n / (n + miss);
   const double clean = 100.0 * (n - bad) / n;
   const double score = completeness * clean / 100.0;
   string verdict = "GOOD";
   if(n < MIN_VERDICT)
      verdict = "TOO FEW BARS";
   else
      if(score < g_poor)
         verdict = "POOR";
      else
         if(score < g_good)
            verdict = "FAIR";

//--- the same figures for the newest bars only
   const int cnt = MathMin(g_window, n);
   const int base = last - cnt;
   const int rBad = bad - ((base >= g_firstBar) ? g_cum[base][COL_BAD] : 0);
   const int rMiss = miss - ((base >= g_firstBar) ? g_cum[base][COL_MISS] : 0);
   const double rScore = (100.0 * cnt / (cnt + rMiss)) * (100.0 * (cnt - rBad) / cnt) / 100.0;

   PanelLine(0, StringFormat("History Health Check | %s %s | %d bars analysed | session break above %d min", _Symbol,
                             PeriodText(), n, (int)(g_breakSec / 60)));
   PanelLine(1, StringFormat("verdict %s | score %.2f%% = completeness %.2f%% x clean bars %.2f%%", verdict, score,
                             completeness, clean));
   PanelLine(2, StringFormat("last %d bars: score %.2f%% | clean %.2f%% | missing bars %d", cnt, rScore,
                             100.0 * (cnt - rBad) / cnt, rMiss));
   PanelLine(3, StringFormat("holes: %d gaps, %d missing bars | session breaks: %d", g_cum[last][DEFECT_HOLE], miss, brk));
   PanelLine(4, "defects: " + StringFormat("BAD %d", g_cum[last][DEFECT_BAD]) + " | " +
             DefectText("FILLER", InpUseFiller, g_cum[last][DEFECT_FILLER]) + " | " +
             DefectText("REPEAT", InpUseRepeat, g_cum[last][DEFECT_REPEAT]) + " | " +
             DefectText("NOTICKS", InpUseZeroVolume, g_cum[last][DEFECT_ZEROVOL]) + " | " +
             DefectText("SPIKE", InpUseSpike, g_cum[last][DEFECT_SPIKE]));

//--- the largest holes
   string holes = "";
   for(int h = 0; h < TOP_HOLES; h++)
     {
      if(g_topMiss[h] <= 0)
         break;
      holes += ((h > 0) ? " | " : "") + StringFormat("%d bars at %s", g_topMiss[h],
               TimeToString(g_topTime[h], TIME_DATE | TIME_MINUTES));
     }
   PanelLine(5, "largest holes: " + ((StringLen(holes) > 0) ? holes : "none"));

//--- the newest bar
   const int mask = (int)MaskBuf[last];
   string flags = "";
   if((mask & (1 << DEFECT_HOLE)) != 0)
      flags += StringFormat(" HOLE(%d missing)", (int)MissBuf[last]);
   if((mask & (1 << DEFECT_BAD)) != 0)
      flags += " BAD";
   if((mask & (1 << DEFECT_FILLER)) != 0)
      flags += " FILLER";
   if((mask & (1 << DEFECT_REPEAT)) != 0)
      flags += " REPEAT";
   if((mask & (1 << DEFECT_ZEROVOL)) != 0)
      flags += " NOTICKS";
   if((mask & (1 << DEFECT_SPIKE)) != 0)
      flags += " SPIKE";
   PanelLine(6, "newest bar (still forming): " + ((StringLen(flags) > 0) ? flags : "clean"));

//--- one line that can be pasted into a comment, to compare brokers
   PanelLine(7, StringFormat("Compare brokers, post this line: %s %s | %d bars | score %.2f%% | holes %d | BAD %d FILLER %d REPEAT %d NOTICKS %d SPIKE %d",
                             _Symbol, PeriodText(), n, score, g_cum[last][DEFECT_HOLE], g_cum[last][DEFECT_BAD],
                             g_cum[last][DEFECT_FILLER], g_cum[last][DEFECT_REPEAT], g_cum[last][DEFECT_ZEROVOL],
                             g_cum[last][DEFECT_SPIKE]));
   ChartRedraw(0);
  }
//+------------------------------------------------------------------+

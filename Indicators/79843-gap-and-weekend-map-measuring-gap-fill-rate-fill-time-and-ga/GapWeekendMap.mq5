//+------------------------------------------------------------------+
//|                                                GapWeekendMap.mq5 |
//|                                   Copyright 2026, OLUWASOMIDOTUN |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, OLUWASOMIDOTUN"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Marks every opening gap, measures its size in ATR units and follows it"
#property description "until price trades back to the fill level. The panel reports the fill rate,"
#property description "the bars needed to fill and the same figures by gap size and for weekends."

//--- indicator window and plots
#property indicator_separate_window
#property indicator_buffers 6
#property indicator_plots   4

//--- plot 1: signed gap size in ATR (up gap above zero, down gap below), color = status
#property indicator_label1  "Gap size (ATR, clipped)"
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_color1  clrGray,clrWhite,clrDimGray
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//--- plot 2: small dot above a weekend gap
#property indicator_label2  "Weekend gap"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  clrWhite
#property indicator_width2  1

//--- plots 3 and 4: Data Window only
#property indicator_label3  "Gap size (ATR)"
#property indicator_type3   DRAW_NONE
#property indicator_label4  "Bars to fill"
#property indicator_type4   DRAW_NONE

//--- object name prefix, every chart object of this program starts with it
#define PREFIX          "GM_"
//--- number of text lines in the panel
#define PANEL_LINES     9
//--- largest value of InpMaxBars, sizes the fill-time counters
#define MAX_BARS_CAP    500
//--- statistic groups: all gaps, weekend gaps, three size buckets
#define SUBSETS         5
//--- distance of the weekend dot above the histogram bar, in ATR
#define MARKER_OFFSET   0.25

//+------------------------------------------------------------------+
//| Enumerations                                                     |
//+------------------------------------------------------------------+
//--- the level price has to reach for a gap to count as filled
enum ENUM_FILL_MODE
  {
   FILL_EDGE       = 0, // Gap edge (partial fill, price touches the old high/low)
   FILL_PREV_CLOSE = 1, // Previous close (the usual definition of a filled gap)
   FILL_PREV_RANGE = 2  // Whole previous bar (price crosses its far extreme)
  };

//--- status of a gap, also the color index of the histogram
enum ENUM_GAP_STATUS
  {
   GAP_FILLED  = 0,     // price reached the fill level within InpMaxBars bars
   GAP_OPEN    = 1,     // not filled yet and still inside the InpMaxBars window
   GAP_EXPIRED = 2      // not filled within InpMaxBars bars
  };

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Gap definition"
input int            InpAtrPeriod    = 14;              // ATR period used to measure gap size (2-200)
input double         InpMinGapAtr    = 0.25;            // Smallest gap that is recorded, in ATR (0.01-10)
input int            InpWeekendHours = 24;              // A break longer than this between two bars marks a weekend gap (1-200)

input group "Fill rule"
input ENUM_FILL_MODE InpFillMode     = FILL_PREV_CLOSE; // Level that has to be reached for a fill
input int            InpMaxBars      = 20;              // Bars allowed for a fill, counted from the gap bar (1-500)

input group "Analysis"
input int            InpHistoryBars  = 3000;            // Newest bars analysed when the indicator loads (0 = all)
input double         InpBucket1      = 0.5;             // Upper edge of the small gap bucket, in ATR
input double         InpBucket2      = 1.0;             // Upper edge of the medium gap bucket, in ATR

input group "Display"
input bool           InpShowBoxes    = true;            // Draw a box and a fill-level line for each gap
input int            InpMaxGapsShown = 40;              // Newest gaps that keep their chart objects (0-500)
input bool           InpShowPanel    = true;            // Show the statistics panel
input double         InpPlotCapAtr   = 4.0;             // Largest bar drawn in the histogram, in ATR (1-20)
input color          InpFilledColor  = clrGray;         // Filled gaps
input color          InpOpenColor    = clrWhite;        // Open gaps
input color          InpExpiredColor = clrDimGray;      // Gaps not filled within the limit
input color          InpTextColor    = clrSilver;       // Panel text color
input int            InpFontSize     = 8;               // Panel font size
input int            InpPanelX       = 8;               // Panel X offset in pixels
input int            InpPanelY       = 14;              // Panel Y offset in pixels

//+------------------------------------------------------------------+
//| One recorded gap                                                 |
//+------------------------------------------------------------------+
struct Gap
  {
   int      bar;       // bar index of the first bar after the gap
   datetime time;      // open time of that bar
   datetime endTime;   // right edge of the drawing
   int      dir;       // +1 up gap, -1 down gap
   double   edge;      // high (up gap) or low (down gap) of the previous bar
   double   open;      // open of the gap bar
   double   level;     // price that has to be reached for a fill
   double   sizeAtr;   // gap size divided by the ATR of the previous bar
   bool     weekend;   // gap follows a break longer than InpWeekendHours
   int      status;    // ENUM_GAP_STATUS
   int      fillBars;  // bars from the gap bar to the fill (0 = same bar), -1 while not filled
   bool     dirty;     // drawing has to be refreshed
  };

//+------------------------------------------------------------------+
//| Buffers and globals                                              |
//+------------------------------------------------------------------+
double   GapBuf[];                 // plot 1: clipped signed size
double   ColBuf[];                 // plot 1: color index
double   WkBuf[];                  // plot 2: weekend marker
double   RawBuf[];                 // plot 3: signed size, not clipped
double   FillBuf[];                // plot 4: bars to fill
double   AtrBuf[];                 // calculation buffer: ATR

Gap      g_gaps[];                 // every recorded gap in bar order
int      g_count = 0;              // number of recorded gaps
int      g_total[SUBSETS];         // gaps recorded per group
int      g_filled[SUBSETS];        // gaps filled per group
int      g_expired[SUBSETS];       // gaps expired per group
int      g_fillHist[SUBSETS][MAX_BARS_CAP + 1]; // number of fills per group and fill time
int      g_up = 0;                 // up gaps
int      g_down = 0;               // down gaps
int      g_firstBar = 0;           // first bar that is analysed
int      g_drawnFrom = 0;          // gaps below this index have no chart objects
datetime g_lastDrawTime = 0;       // last bar time the open gaps were drawn for
string   g_panelText[PANEL_LINES]; // text of every panel line, to skip unchanged lines

//--- validated copies of the inputs
int      g_atrPeriod = 14;
double   g_minGap = 0.25;
long     g_weekendSec = 86400;
int      g_maxBars = 20;
int      g_history = 3000;
double   g_b1 = 0.5;
double   g_b2 = 1.0;
double   g_cap = 4.0;
int      g_shown = 40;

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- validate the inputs without touching them
   g_atrPeriod = MathMax(2, MathMin(200, InpAtrPeriod));
   g_minGap = MathMax(0.01, MathMin(10.0, InpMinGapAtr));
   g_weekendSec = 3600 * (long)MathMax(1, MathMin(200, InpWeekendHours));
   g_maxBars = MathMax(1, MathMin(MAX_BARS_CAP, InpMaxBars));
   g_history = MathMax(0, InpHistoryBars);
   g_cap = MathMax(1.0, MathMin(20.0, InpPlotCapAtr));
   g_shown = MathMax(0, MathMin(500, InpMaxGapsShown));
   g_b1 = MathMax(0.01, InpBucket1);
   g_b2 = MathMax(g_b1 + 0.01, InpBucket2);

//--- indicator buffers
   if(!SetIndexBuffer(0, GapBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(1, ColBuf, INDICATOR_COLOR_INDEX) ||
      !SetIndexBuffer(2, WkBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(3, RawBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(4, FillBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(5, AtrBuf, INDICATOR_CALCULATIONS))
     {
      Print("GapWeekendMap: SetIndexBuffer failed, error ", GetLastError());
      return(INIT_FAILED);
     }

//--- empty values: 0 means "no gap", -1 means "not filled"
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, 0.0);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, 0.0);
   PlotIndexSetDouble(2, PLOT_EMPTY_VALUE, 0.0);
   PlotIndexSetDouble(3, PLOT_EMPTY_VALUE, -1.0);

//--- histogram colors follow the inputs, so boxes and bars always match
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, GAP_FILLED, InpFilledColor);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, GAP_OPEN, InpOpenColor);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, GAP_EXPIRED, InpExpiredColor);
   PlotIndexSetInteger(1, PLOT_ARROW, 159);

//--- dotted levels at the edges of the size buckets
   IndicatorSetInteger(INDICATOR_LEVELS, 4);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 0, -g_b2);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 1, -g_b1);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 2, g_b1);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 3, g_b2);
   for(int i = 0; i < 4; i++)
     {
      IndicatorSetInteger(INDICATOR_LEVELCOLOR, i, clrDimGray);
      IndicatorSetInteger(INDICATOR_LEVELSTYLE, i, STYLE_DOT);
     }

   IndicatorSetString(INDICATOR_SHORTNAME, StringFormat("Gap Map(%d, %.2f ATR)", g_atrPeriod, g_minGap));
   IndicatorSetInteger(INDICATOR_DIGITS, 2);
   ResetState();
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//--- remove boxes, fill lines and panel lines from every window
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
//--- the first ATR needs InpAtrPeriod bars and a gap needs one more
   if(rates_total <= g_atrPeriod + 1)
      return(0);

//--- full recalculation: forget everything and decide where the analysis starts
   int start = prev_calculated - 1;
   if(prev_calculated <= 0 || prev_calculated > rates_total)
     {
      start = 0;
      ResetState();
      g_firstBar = g_atrPeriod;
      if(g_history > 0)
         g_firstBar = MathMax(g_atrPeriod, rates_total - g_history);
     }

//--- only new bars and the bar that was still forming are processed
   for(int i = start; i < rates_total; i++)
     {
      //--- Wilder ATR, it only depends on the previous ATR value
      CalcAtr(i, high, low, close);
      if(i < g_firstBar)
        {
         GapBuf[i] = 0.0;
         ColBuf[i] = GAP_OPEN;
         WkBuf[i]  = 0.0;
         RawBuf[i] = 0.0;
         FillBuf[i] = -1.0;
         continue;
        }

      //--- buffers of this bar are rebuilt, a gap already recorded for it is written back
      GapBuf[i] = 0.0;
      ColBuf[i] = GAP_OPEN;
      WkBuf[i]  = 0.0;
      RawBuf[i] = 0.0;
      FillBuf[i] = -1.0;
      if(g_count > 0 && g_gaps[g_count - 1].bar == i)
         WriteBuffers(g_count - 1);
      else
         DetectGap(i, time, open, high, low, close);

      //--- the last bar is still forming: it may fill a gap, but it cannot expire one
      UpdateGaps(i, i < rates_total - 1, time, high, low);
     }

   SyncDrawings(time[rates_total - 1]);
   if(InpShowPanel)
      UpdatePanel(rates_total);
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Forget all state and remove all objects                          |
//+------------------------------------------------------------------+
void ResetState()
  {
   g_count = 0;
   g_up = 0;
   g_down = 0;
   g_drawnFrom = 0;
   g_lastDrawTime = 0;
   for(int s = 0; s < SUBSETS; s++)
     {
      g_total[s] = 0;
      g_filled[s] = 0;
      g_expired[s] = 0;
      for(int a = 0; a <= MAX_BARS_CAP; a++)
         g_fillHist[s][a] = 0;
     }
   for(int p = 0; p < PANEL_LINES; p++)
      g_panelText[p] = "";
   ObjectsDeleteAll(0, PREFIX);
  }

//+------------------------------------------------------------------+
//| True range and Wilder ATR of bar i                               |
//+------------------------------------------------------------------+
void CalcAtr(const int i, const double &h[], const double &l[], const double &c[])
  {
   if(i < g_atrPeriod - 1)
     {
      AtrBuf[i] = 0.0;
      return;
     }
   if(i == g_atrPeriod - 1)
     {
      //--- first value: simple average of the first InpAtrPeriod true ranges
      double sum = 0.0;
      for(int k = 0; k < g_atrPeriod; k++)
         sum += TrueRange(k, h, l, c);
      AtrBuf[i] = sum / g_atrPeriod;
      return;
     }
   AtrBuf[i] = (AtrBuf[i - 1] * (g_atrPeriod - 1) + TrueRange(i, h, l, c)) / g_atrPeriod;
  }

//+------------------------------------------------------------------+
//| True range of bar i                                              |
//+------------------------------------------------------------------+
double TrueRange(const int i, const double &h[], const double &l[], const double &c[])
  {
   if(i == 0)
      return(h[0] - l[0]);
   return(MathMax(h[i], c[i - 1]) - MathMin(l[i], c[i - 1]));
  }

//+------------------------------------------------------------------+
//| Record a gap at bar i if the bar opens outside the previous bar  |
//+------------------------------------------------------------------+
void DetectGap(const int i, const datetime &t[], const double &o[], const double &h[],
               const double &l[], const double &c[])
  {
   if(i < 1)
      return;
   const double atr = AtrBuf[i - 1];
   if(atr <= 0.0)
      return;

//--- up gap: opens above the previous high, down gap: opens below the previous low
   int    dir = 0;
   double size = 0.0;
   if(o[i] > h[i - 1])
     {
      dir = 1;
      size = o[i] - h[i - 1];
     }
   else
      if(o[i] < l[i - 1])
        {
         dir = -1;
         size = l[i - 1] - o[i];
        }
   if(dir == 0)
      return;
   const double sizeAtr = size / atr;
   if(sizeAtr < g_minGap)
      return;

//--- fill level depends on the rule and on the direction of the gap
   double level = c[i - 1];
   if(InpFillMode == FILL_EDGE)
      level = (dir > 0) ? h[i - 1] : l[i - 1];
   else
      if(InpFillMode == FILL_PREV_RANGE)
         level = (dir > 0) ? l[i - 1] : h[i - 1];

//--- a break longer than InpWeekendHours (not counting the length of one bar) is a weekend
   const long brk = (long)(t[i] - t[i - 1]) - (long)PeriodSeconds();

   Gap gp;
   gp.bar      = i;
   gp.time     = t[i];
   gp.endTime  = t[i] + PeriodSeconds();
   gp.dir      = dir;
   gp.edge     = (dir > 0) ? h[i - 1] : l[i - 1];
   gp.open     = o[i];
   gp.level    = level;
   gp.sizeAtr  = sizeAtr;
   gp.weekend  = (brk > g_weekendSec);
   gp.status   = GAP_OPEN;
   gp.fillBars = -1;
   gp.dirty    = true;
   if(ArrayResize(g_gaps, g_count + 1, 256) < 0)
      return;
   g_gaps[g_count] = gp;
   g_count++;

//--- statistics: the gap enters every group it belongs to
   if(dir > 0)
      g_up++;
   else
      g_down++;
   for(int s = 0; s < SUBSETS; s++)
      if(InSubset(gp, s))
         g_total[s]++;
   WriteBuffers(g_count - 1);
  }

//+------------------------------------------------------------------+
//| Check the open gaps against bar i                                |
//+------------------------------------------------------------------+
void UpdateGaps(const int i, const bool closed, const datetime &t[], const double &h[], const double &l[])
  {
//--- gaps are in bar order and older ones are always decided, so the scan stops early
   for(int k = g_count - 1; k >= 0; k--)
     {
      if(g_gaps[k].bar < i - g_maxBars - 1)
         break;
      if(g_gaps[k].status != GAP_OPEN)
         continue;
      const int  age = i - g_gaps[k].bar;
      const bool hit = (g_gaps[k].dir > 0) ? (l[i] <= g_gaps[k].level) : (h[i] >= g_gaps[k].level);
      if(age <= g_maxBars && hit)
        {
         //--- filled: the gap bar itself counts as age 0
         g_gaps[k].status   = GAP_FILLED;
         g_gaps[k].fillBars = age;
         g_gaps[k].endTime  = t[i] + PeriodSeconds();
         g_gaps[k].dirty    = true;
         for(int s = 0; s < SUBSETS; s++)
            if(InSubset(g_gaps[k], s))
              {
               g_filled[s]++;
               g_fillHist[s][age]++;
              }
         WriteBuffers(k);
        }
      else
         if(closed && age >= g_maxBars)
           {
            //--- the last allowed bar is closed and the level was not reached
            g_gaps[k].status  = GAP_EXPIRED;
            g_gaps[k].endTime = t[i] + PeriodSeconds();
            g_gaps[k].dirty   = true;
            for(int s = 0; s < SUBSETS; s++)
               if(InSubset(g_gaps[k], s))
                  g_expired[s]++;
            WriteBuffers(k);
           }
     }
  }

//+------------------------------------------------------------------+
//| Size bucket of a gap: 0 small, 1 medium, 2 large                 |
//+------------------------------------------------------------------+
int SizeBucket(const double sizeAtr)
  {
   if(sizeAtr < g_b1)
      return(0);
   if(sizeAtr < g_b2)
      return(1);
   return(2);
  }

//+------------------------------------------------------------------+
//| Does the gap belong to statistic group s?                        |
//+------------------------------------------------------------------+
bool InSubset(const Gap &gp, const int s)
  {
   if(s == 0)
      return(true);
   if(s == 1)
      return(gp.weekend);
   return(SizeBucket(gp.sizeAtr) == s - 2);
  }

//+------------------------------------------------------------------+
//| Write the buffers of the bar a gap belongs to                    |
//+------------------------------------------------------------------+
void WriteBuffers(const int k)
  {
   const int    b = g_gaps[k].bar;
   const double clipped = MathMin(g_gaps[k].sizeAtr, g_cap);
   GapBuf[b]  = g_gaps[k].dir * clipped;
   ColBuf[b]  = g_gaps[k].status;
   WkBuf[b]   = g_gaps[k].weekend ? g_gaps[k].dir * (clipped + MARKER_OFFSET) : 0.0;
   RawBuf[b]  = g_gaps[k].dir * g_gaps[k].sizeAtr;
   FillBuf[b] = (g_gaps[k].status == GAP_FILLED) ? g_gaps[k].fillBars : -1.0;
  }

//+------------------------------------------------------------------+
//| Smallest fill time reached by pct percent of the filled gaps     |
//+------------------------------------------------------------------+
int FillPercentile(const int s, const int pct)
  {
   const int n = g_filled[s];
   if(n <= 0)
      return(-1);
   const int need = (n * pct + 99) / 100;
   int cum = 0;
   for(int a = 0; a <= g_maxBars; a++)
     {
      cum += g_fillHist[s][a];
      if(cum >= need)
         return(a);
     }
   return(g_maxBars);
  }

//+------------------------------------------------------------------+
//| Text helpers                                                     |
//+------------------------------------------------------------------+
string RateText(const int s)
  {
   const int decided = g_filled[s] + g_expired[s];
   if(decided <= 0)
      return("n/a");
   return(StringFormat("%.1f%%", 100.0 * g_filled[s] / decided));
  }

string BarsText(const int v)
  {
   return((v < 0) ? "n/a" : IntegerToString(v));
  }

string FillModeText()
  {
   if(InpFillMode == FILL_EDGE)
      return("edge");
   if(InpFillMode == FILL_PREV_RANGE)
      return("prev range");
   return("prev close");
  }

string PeriodText()
  {
   const int sec = PeriodSeconds();
   if(sec < 3600)
      return("M" + IntegerToString(sec / 60));
   if(sec < 86400)
      return("H" + IntegerToString(sec / 3600));
   if(sec == 86400)
      return("D1");
   return((sec == 604800) ? "W1" : "MN1");
  }

string StatusText(const int status)
  {
   if(status == GAP_FILLED)
      return("filled");
   return((status == GAP_OPEN) ? "open" : "expired");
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
   const int decided = g_filled[0] + g_expired[0];
   PanelLine(0, StringFormat("Gap Map | %s %s | min %.2f ATR | fill: %s | max %d bars", _Symbol, PeriodText(),
                             g_minGap, FillModeText(), g_maxBars));
   PanelLine(1, StringFormat("gaps %d (weekend %d)  up %d  down %d", g_total[0], g_total[1], g_up, g_down));
   PanelLine(2, StringFormat("decided %d: filled %d  expired %d  |  open %d", decided, g_filled[0], g_expired[0],
                             g_total[0] - decided));
   PanelLine(3, StringFormat("fill rate  all %s  weekend %s", RateText(0), RateText(1)));
   PanelLine(4, StringFormat("bars to fill  median %s  p90 %s  (0 = same bar)", BarsText(FillPercentile(0, 50)),
                             BarsText(FillPercentile(0, 90))));
   PanelLine(5, StringFormat("size <  %4.2f ATR   gaps %3d  rate %-6s median %s", g_b1, g_total[2], RateText(2),
                             BarsText(FillPercentile(2, 50))));
   PanelLine(6, StringFormat("size %4.2f-%4.2f ATR gaps %3d  rate %-6s median %s", g_b1, g_b2, g_total[3],
                             RateText(3), BarsText(FillPercentile(3, 50))));
   PanelLine(7, StringFormat("size >= %4.2f ATR   gaps %3d  rate %-6s median %s", g_b2, g_total[4], RateText(4),
                             BarsText(FillPercentile(4, 50))));
   if(g_count == 0)
      PanelLine(8, "last gap  none");
   else
     {
      const int k = g_count - 1;
      PanelLine(8, StringFormat("last gap  %s %.2f ATR%s  %s  age %d bars", (g_gaps[k].dir > 0) ? "UP" : "DOWN",
                                g_gaps[k].sizeAtr, g_gaps[k].weekend ? "  weekend" : "",
                                StatusText(g_gaps[k].status), rates_total - 1 - g_gaps[k].bar));
     }
  }

//+------------------------------------------------------------------+
//| Create or update the box and the fill-level line of a gap        |
//+------------------------------------------------------------------+
void DrawGap(const int k)
  {
   const string rname = PREFIX + "R" + IntegerToString(k);
   const string lname = PREFIX + "F" + IntegerToString(k);
   color clr = InpOpenColor;
   if(g_gaps[k].status == GAP_FILLED)
      clr = InpFilledColor;
   else
      if(g_gaps[k].status == GAP_EXPIRED)
         clr = InpExpiredColor;
   const ENUM_LINE_STYLE boxStyle = (g_gaps[k].status == GAP_EXPIRED) ? STYLE_DOT : STYLE_SOLID;

//--- box between the old extreme and the open of the gap bar, in the main chart window
   if(ObjectFind(0, rname) < 0)
     {
      ObjectCreate(0, rname, OBJ_RECTANGLE, 0, g_gaps[k].time, g_gaps[k].edge, g_gaps[k].endTime, g_gaps[k].open);
      ObjectSetInteger(0, rname, OBJPROP_FILL, false);
      ObjectSetInteger(0, rname, OBJPROP_BACK, true);
      ObjectSetInteger(0, rname, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, rname, OBJPROP_HIDDEN, true);
     }
   else
     {
      ObjectMove(0, rname, 0, g_gaps[k].time, g_gaps[k].edge);
      ObjectMove(0, rname, 1, g_gaps[k].endTime, g_gaps[k].open);
     }
   ObjectSetInteger(0, rname, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, rname, OBJPROP_STYLE, boxStyle);
   ObjectSetInteger(0, rname, OBJPROP_WIDTH, g_gaps[k].weekend ? 2 : 1);

//--- dashed line at the fill level
   if(ObjectFind(0, lname) < 0)
     {
      ObjectCreate(0, lname, OBJ_TREND, 0, g_gaps[k].time, g_gaps[k].level, g_gaps[k].endTime, g_gaps[k].level);
      ObjectSetInteger(0, lname, OBJPROP_RAY_RIGHT, false);
      ObjectSetInteger(0, lname, OBJPROP_BACK, true);
      ObjectSetInteger(0, lname, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, lname, OBJPROP_HIDDEN, true);
     }
   else
     {
      ObjectMove(0, lname, 0, g_gaps[k].time, g_gaps[k].level);
      ObjectMove(0, lname, 1, g_gaps[k].endTime, g_gaps[k].level);
     }
   ObjectSetInteger(0, lname, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, lname, OBJPROP_STYLE, STYLE_DASH);
   ObjectSetInteger(0, lname, OBJPROP_WIDTH, 1);
  }

//+------------------------------------------------------------------+
//| Keep chart objects for the newest InpMaxGapsShown gaps only      |
//+------------------------------------------------------------------+
void SyncDrawings(const datetime lastBarTime)
  {
   if(!InpShowBoxes)
     {
      if(g_drawnFrom < g_count)
        {
         ObjectsDeleteAll(0, PREFIX + "R");
         ObjectsDeleteAll(0, PREFIX + "F");
         g_drawnFrom = g_count;
        }
      return;
     }
   const int lowest = MathMax(0, g_count - g_shown);

//--- gaps that dropped out of the window lose their objects
   for(int k = g_drawnFrom; k < lowest; k++)
     {
      ObjectDelete(0, PREFIX + "R" + IntegerToString(k));
      ObjectDelete(0, PREFIX + "F" + IntegerToString(k));
     }
   if(lowest > g_drawnFrom)
      g_drawnFrom = lowest;

//--- open gaps grow with every new bar, other gaps are redrawn only when they changed
   const bool newBar = (lastBarTime != g_lastDrawTime);
   for(int k = g_drawnFrom; k < g_count; k++)
     {
      if(g_gaps[k].status == GAP_OPEN && newBar)
        {
         g_gaps[k].endTime = lastBarTime + PeriodSeconds();
         g_gaps[k].dirty = true;
        }
      if(g_gaps[k].dirty)
        {
         DrawGap(k);
         g_gaps[k].dirty = false;
        }
     }
   g_lastDrawTime = lastBarTime;
  }
//+------------------------------------------------------------------+

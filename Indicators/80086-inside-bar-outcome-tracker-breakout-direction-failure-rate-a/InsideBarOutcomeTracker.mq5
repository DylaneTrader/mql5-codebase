//+------------------------------------------------------------------+
//|                                       InsideBarOutcomeTracker.mq5 |
//|                                   Copyright 2026, OLUWASOMIDOTUN |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, OLUWASOMIDOTUN"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Finds every inside-bar pattern in the history and follows it to the end: which"
#property description "side broke first, whether the breakout held or failed, and how many inside bars"
#property description "came before it. The panel gives the statistics for your own symbol and timeframe."

//--- indicator window and plots
#property indicator_separate_window
#property indicator_buffers 6
#property indicator_plots   4
#property indicator_level1  0.0
#property indicator_levelcolor clrDimGray
#property indicator_levelstyle STYLE_DOT

//--- plot 1: number of inside bars at the breakout bar, positive for a break up and negative for a break down
#property indicator_label1  "Inside bars before the break (+ up, - down)"
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_color1  clrGray,clrDimGray,clrWhite
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//--- plot 2: a dot on the zero line where the breakout bar broke both sides of the mother bar
#property indicator_label2  "Both sides broken"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  clrSilver
#property indicator_width2  2

//--- plots 3 and 4: Data Window only
#property indicator_label3  "Inside bars in the open pattern"
#property indicator_type3   DRAW_NONE
#property indicator_label4  "Mother range at the break (ATR)"
#property indicator_type4   DRAW_NONE

//--- object name prefix, every chart object of this program starts with it
#define PREFIX          "IB_"
//--- number of text lines in the panel
#define PANEL_LINES     13
//--- statistic groups: 0 all patterns, 1-3 by number of inside bars, 4-6 by size of the mother bar
#define GROUPS          7
//--- longest number of inside bars that is counted exactly (more is counted as this value)
#define MAX_K           20
//--- most breakouts that can wait for their hold window at the same time (InpHoldBars is at most 10)
#define MAX_PENDING     16

//+------------------------------------------------------------------+
//| Enumerations                                                     |
//+------------------------------------------------------------------+
//--- state of a pattern after the breakout
enum ENUM_PATTERN_STATUS
  {
   PAT_PENDING = 0,  // broke out, the hold window is not over yet
   PAT_HELD    = 1,  // the closes in the hold window stayed beyond the broken side
   PAT_FAILED  = 2,  // a close came back inside the mother range
   PAT_OUTSIDE = 3   // the breakout bar broke both sides of the mother bar
  };

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Pattern"
input double InpMinMotherAtr   = 0.5;          // Smallest mother bar range that counts, in ATR (0-10, 0 = all)
input int    InpHoldBars       = 3;            // Bars in the hold window, the breakout bar is the first (1-10)
input int    InpAtrPeriod      = 14;           // ATR period used to measure the mother bar (2-100)

input group "Statistics"
input int    InpHistoryBars    = 20000;        // Newest bars analysed when the indicator loads (0 = all)
input double InpBucket1        = 1.0;          // Upper border of the small mother bars, in ATR
input double InpBucket2        = 1.5;          // Upper border of the medium mother bars, in ATR
input int    InpMinCases       = 20;           // Fewest patterns before a row shows percentages (5-500)

input group "Display"
input bool   InpShowBoxes      = true;         // Draw a box for every pattern
input int    InpMaxShown       = 40;           // Newest patterns that keep their box (0-500)
input bool   InpShowPanel      = true;         // Show the statistics panel
input color  InpHeldColor      = clrGray;      // Breakout that held
input color  InpFailedColor    = clrDimGray;   // Breakout that failed
input color  InpPendingColor   = clrWhite;     // Open pattern, or breakout still in its hold window
input color  InpOutsideColor   = clrSilver;    // Both sides broken
input color  InpTextColor      = clrSilver;    // Panel text color
input int    InpFontSize       = 8;            // Panel font size
input int    InpPanelX         = 8;            // Panel X offset in pixels
input int    InpPanelY         = 14;           // Panel Y offset in pixels

//+------------------------------------------------------------------+
//| Types, buffers and globals                                       |
//+------------------------------------------------------------------+
//--- one inside-bar pattern that has ended with a breakout
struct Pattern
  {
   int      mother;        // bar index of the mother bar
   int      breakBar;      // bar index of the breakout bar
   int      inside;        // number of inside bars between them
   int      side;          // +1 broke up, -1 broke down, 0 broke both sides
   int      status;        // ENUM_PATTERN_STATUS
   int      checked;       // closes of the hold window that are already checked
   double   high;          // mother bar high
   double   low;           // mother bar low
   double   rangeAtr;      // mother bar range in ATR
   datetime t1;            // time of the mother bar
   datetime t2;            // time of the breakout bar
   bool     dirty;         // the box has to be redrawn
  };

double   HistBuf[];                 // plot 1: signed number of inside bars at the breakout bar
double   ColorBuf[];                // plot 1: color index (0 held, 1 failed, 2 pending)
double   OutsideBuf[];              // plot 2: 0 where both sides were broken
double   ActiveBuf[];               // plot 3: inside bars in the open pattern, as known after this bar
double   SizeBuf[];                 // plot 4: mother range in ATR at the breakout bar
double   AtrBuf[];                  // calculation: Wilder ATR

//--- validated copies of the inputs
double   g_minMother = 0.5;
int      g_hold = 3;
int      g_atrPeriod = 14;
int      g_history = 20000;
double   g_b1 = 1.0;
double   g_b2 = 1.5;
int      g_minCases = 20;
int      g_shown = 40;

//--- patterns, oldest first
Pattern  g_pat[];
int      g_count = 0;
int      g_pendIdx[MAX_PENDING];    // patterns that wait for their hold window
int      g_pendCount = 0;

//--- statistics per group
int      g_cN[GROUPS];              // patterns
int      g_cUp[GROUPS];             // broke up
int      g_cDn[GROUPS];             // broke down
int      g_cOut[GROUPS];            // broke both sides
int      g_cPend[GROUPS];           // directional patterns still in their hold window
int      g_cHeld[GROUPS];           // held
int      g_cFail[GROUPS];           // failed
int      g_kHist[MAX_K + 1];        // patterns by number of inside bars

//--- state of the bar sequence
int      g_added = 0;               // bars before this index are closed and processed
int      g_firstBar = 0;            // first bar that is analysed
int      g_mother = -1;             // the current mother bar
int      g_inside = 0;              // inside bars after it so far
int      g_drawnFrom = 0;           // patterns below this index have no chart objects
datetime g_lastDrawTime = 0;        // last bar time the open pattern was drawn for
int      g_drawnKey = -1;           // state of the open pattern box that is on the chart
double   g_mHigh = 0.0;             // high of the current mother bar
double   g_mLow = 0.0;              // low of the current mother bar
datetime g_mTime = 0;               // time of the current mother bar
string   g_panelText[PANEL_LINES];  // text of every panel line

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- validated copies of the inputs
   g_minMother = MathMax(0.0, MathMin(10.0, InpMinMotherAtr));
   g_hold = MathMax(1, MathMin(10, InpHoldBars));
   g_atrPeriod = MathMax(2, MathMin(100, InpAtrPeriod));
   g_history = MathMax(0, InpHistoryBars);
   g_b1 = MathMax(0.01, InpBucket1);
   g_b2 = MathMax(g_b1 + 0.01, InpBucket2);
   g_minCases = MathMax(5, MathMin(500, InpMinCases));
   g_shown = MathMax(0, MathMin(500, InpMaxShown));

//--- indicator buffers
   if(!SetIndexBuffer(0, HistBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(1, ColorBuf, INDICATOR_COLOR_INDEX) ||
      !SetIndexBuffer(2, OutsideBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(3, ActiveBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(4, SizeBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(5, AtrBuf, INDICATOR_CALCULATIONS))
     {
      Print("InsideBarOutcomeTracker: SetIndexBuffer failed, error ", GetLastError());
      return(INIT_FAILED);
     }

//--- empty values: 0 = nothing, EMPTY_VALUE = no value
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, 0.0);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(2, PLOT_EMPTY_VALUE, 0.0);
   PlotIndexSetDouble(3, PLOT_EMPTY_VALUE, EMPTY_VALUE);

//--- colors of the histogram follow the inputs, and the dot is a small circle
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 0, InpHeldColor);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 1, InpFailedColor);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 2, InpPendingColor);
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, InpOutsideColor);
   PlotIndexSetInteger(1, PLOT_ARROW, 159);

   IndicatorSetString(INDICATOR_SHORTNAME, StringFormat("Inside Bars(%d)", g_hold));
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
      if(i < g_firstBar)
        {
         ClearBar(i);
         continue;
        }
      UpdateAtr(i, high, low, close);
      InitBar(i);
      //--- the newest bar is still forming: it is shown, but it never decides anything
      if(i <= rates_total - 2 && i >= g_added)
        {
         ProcessClosedBar(i, time, high, low, close);
         g_added = i + 1;
        }
      ActiveBuf[i] = (double)g_inside;
     }

//--- after a full recalculation only the newest patterns get boxes
   if(full)
      g_drawnFrom = MathMax(0, g_count - g_shown);
   SyncDrawings(rates_total, time);
   if(InpShowPanel)
      UpdatePanel(rates_total, time);
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Forget the analysis and remove the chart objects                 |
//+------------------------------------------------------------------+
void ResetState()
  {
   ObjectsDeleteAll(0, PREFIX);
   ArrayResize(g_pat, 0);
   g_count = 0;
   g_pendCount = 0;
   for(int c = 0; c < GROUPS; c++)
     {
      g_cN[c] = 0;
      g_cUp[c] = 0;
      g_cDn[c] = 0;
      g_cOut[c] = 0;
      g_cPend[c] = 0;
      g_cHeld[c] = 0;
      g_cFail[c] = 0;
     }
   for(int k = 0; k <= MAX_K; k++)
      g_kHist[k] = 0;
   g_added = 0;
   g_firstBar = 0;
   g_mother = -1;
   g_inside = 0;
   g_drawnFrom = 0;
   g_lastDrawTime = 0;
   g_drawnKey = -1;
   g_mHigh = 0.0;
   g_mLow = 0.0;
   g_mTime = 0;
   for(int p = 0; p < PANEL_LINES; p++)
      g_panelText[p] = "";
  }

//+------------------------------------------------------------------+
//| Empty buffers of a bar that is not analysed                      |
//+------------------------------------------------------------------+
void ClearBar(const int i)
  {
   HistBuf[i] = 0.0;
   ColorBuf[i] = 0.0;
   OutsideBuf[i] = EMPTY_VALUE;
   ActiveBuf[i] = EMPTY_VALUE;
   SizeBuf[i] = EMPTY_VALUE;
   AtrBuf[i] = 0.0;
  }

//+------------------------------------------------------------------+
//| Empty plot buffers of an analysed bar                            |
//+------------------------------------------------------------------+
void InitBar(const int i)
  {
   HistBuf[i] = 0.0;
   ColorBuf[i] = 0.0;
   OutsideBuf[i] = EMPTY_VALUE;
   SizeBuf[i] = EMPTY_VALUE;
  }

//+------------------------------------------------------------------+
//| Wilder ATR: a plain average while the first bars arrive, then    |
//| the usual recursion                                              |
//+------------------------------------------------------------------+
void UpdateAtr(const int i, const double &high[], const double &low[], const double &close[])
  {
   const int k = i - g_firstBar;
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
  }

//+------------------------------------------------------------------+
//| Group of a pattern by number of inside bars: 1, 2, 3 or more     |
//+------------------------------------------------------------------+
int LengthGroup(const int inside)
  {
   return(MathMin(inside, 3));
  }

//+------------------------------------------------------------------+
//| Group of a pattern by size of the mother bar                     |
//+------------------------------------------------------------------+
int SizeGroup(const double rangeAtr)
  {
   if(rangeAtr < g_b1)
      return(4);
   if(rangeAtr < g_b2)
      return(5);
   return(6);
  }

//+------------------------------------------------------------------+
//| A closed bar: it is an inside bar of the current mother bar, or  |
//| it breaks out of the mother range and becomes the next mother    |
//+------------------------------------------------------------------+
void ProcessClosedBar(const int i,
                      const datetime &time[],
                      const double &high[],
                      const double &low[],
                      const double &close[])
  {
   const double eps = 0.5 * _Point;                  // prices closer than half a point are equal

//--- breakouts that wait for their hold window look at this close first
//--- (a breakout that happens on this very bar is judged when it is recorded)
   CheckPending(i, close[i]);

//--- the first analysed bar is the first mother bar
   if(g_mother < 0 || i == g_firstBar)
     {
      SetMother(i, time, high, low);
      return;
     }

//--- inside: the bar does not go above the high or below the low of the mother bar
   const bool above = (high[i] - high[g_mother]) >= eps;
   const bool below = (low[g_mother] - low[i]) >= eps;
   if(!above && !below)
     {
      g_inside++;
      return;
     }

//--- a breakout that ends at least one inside bar is a pattern
   if(g_inside > 0)
      RecordPattern(i, above, below, time, close);

//--- the breakout bar is the next mother bar
   SetMother(i, time, high, low);
  }

//+------------------------------------------------------------------+
//| Make bar i the mother bar                                        |
//+------------------------------------------------------------------+
void SetMother(const int i, const datetime &time[], const double &high[], const double &low[])
  {
   g_mother = i;
   g_inside = 0;
   g_mHigh = high[i];
   g_mLow = low[i];
   g_mTime = time[i];
  }

//+------------------------------------------------------------------+
//| Record a pattern that ended with the breakout bar i              |
//+------------------------------------------------------------------+
void RecordPattern(const int i, const bool above, const bool below, const datetime &time[], const double &close[])
  {
   const double eps = 0.5 * _Point;
   const int m = g_mother;

//--- the ATR of the bar before the mother bar must be ready, and the mother bar must be large enough
   if(m - g_firstBar < g_atrPeriod)
      return;
   const double atr = AtrBuf[m - 1];
   if(atr <= 0.0)
      return;
   const double range = g_mHigh - g_mLow;
   if(range < g_minMother * atr)
      return;

//--- store the pattern
   if(ArrayResize(g_pat, g_count + 1, 256) < 0)
     {
      Print("InsideBarOutcomeTracker: not enough memory for ", g_count + 1, " patterns");
      return;
     }
   const int idx = g_count;
   g_count++;
   g_pat[idx].mother = m;
   g_pat[idx].breakBar = i;
   g_pat[idx].inside = g_inside;
   g_pat[idx].side = (above && below) ? 0 : (above ? 1 : -1);
   g_pat[idx].status = (above && below) ? PAT_OUTSIDE : PAT_PENDING;
   g_pat[idx].checked = 0;
   g_pat[idx].high = g_mHigh;
   g_pat[idx].low = g_mLow;
   g_pat[idx].rangeAtr = range / atr;
   g_pat[idx].t1 = g_mTime;
   g_pat[idx].t2 = time[i];
   g_pat[idx].dirty = true;

//--- statistics: all patterns, by number of inside bars, by size of the mother bar
   const int lenGroup = LengthGroup(g_inside);
   const int sizeGroup = SizeGroup(g_pat[idx].rangeAtr);
   const int groups[3] = {0, lenGroup, sizeGroup};
   for(int g = 0; g < 3; g++)
     {
      const int c = groups[g];
      g_cN[c]++;
      if(g_pat[idx].side > 0)
         g_cUp[c]++;
      else
         if(g_pat[idx].side < 0)
            g_cDn[c]++;
         else
            g_cOut[c]++;
      if(g_pat[idx].side != 0)
         g_cPend[c]++;
     }
   g_kHist[MathMin(g_inside, MAX_K)]++;

//--- buffers of the breakout bar
   SizeBuf[i] = g_pat[idx].rangeAtr;
   if(g_pat[idx].side == 0)
     {
      OutsideBuf[i] = 0.0;
      return;
     }
   HistBuf[i] = (double)(g_pat[idx].side * g_inside);
   ColorBuf[i] = 2.0;

//--- the close of the breakout bar is the first close of the hold window
   const bool back = (g_pat[idx].side > 0) ? (close[i] - g_pat[idx].high < eps) : (g_pat[idx].low - close[i] < eps);
   if(back)
      Decide(idx, PAT_FAILED);
   else
     {
      g_pat[idx].checked = 1;
      if(g_pat[idx].checked >= g_hold)
         Decide(idx, PAT_HELD);
      else
         if(g_pendCount < MAX_PENDING)
           {
            g_pendIdx[g_pendCount] = idx;
            g_pendCount++;
           }
     }
  }

//+------------------------------------------------------------------+
//| A breakout is decided: it held or it failed                      |
//+------------------------------------------------------------------+
void Decide(const int idx, const ENUM_PATTERN_STATUS status)
  {
   g_pat[idx].status = status;
   g_pat[idx].dirty = true;
   ColorBuf[g_pat[idx].breakBar] = (status == PAT_HELD) ? 0.0 : 1.0;
   const int groups[3] = {0, LengthGroup(g_pat[idx].inside), SizeGroup(g_pat[idx].rangeAtr)};
   for(int g = 0; g < 3; g++)
     {
      const int c = groups[g];
      g_cPend[c]--;
      if(status == PAT_HELD)
         g_cHeld[c]++;
      else
         g_cFail[c]++;
     }
  }

//+------------------------------------------------------------------+
//| A new close for the breakouts that wait in their hold window     |
//+------------------------------------------------------------------+
void CheckPending(const int i, const double closePrice)
  {
   const double eps = 0.5 * _Point;
   int keep = 0;
   for(int n = 0; n < g_pendCount; n++)
     {
      const int idx = g_pendIdx[n];
      g_pat[idx].checked++;
      const bool back = (g_pat[idx].side > 0) ? (closePrice - g_pat[idx].high < eps) : (g_pat[idx].low - closePrice < eps);
      if(back)
         Decide(idx, PAT_FAILED);
      else
         if(g_pat[idx].checked >= g_hold)
            Decide(idx, PAT_HELD);
         else
           {
            g_pendIdx[keep] = idx;
            keep++;
           }
     }
   g_pendCount = keep;
  }

//+------------------------------------------------------------------+
//| Color and style of the box of a pattern                          |
//+------------------------------------------------------------------+
void BoxLook(const int status, color &clr, ENUM_LINE_STYLE &style)
  {
   switch(status)
     {
      case PAT_HELD:
         clr = InpHeldColor;
         style = STYLE_SOLID;
         break;
      case PAT_FAILED:
         clr = InpFailedColor;
         style = STYLE_DOT;
         break;
      case PAT_OUTSIDE:
         clr = InpOutsideColor;
         style = STYLE_DASH;
         break;
      default:
         clr = InpPendingColor;
         style = STYLE_SOLID;
         break;
     }
  }

//+------------------------------------------------------------------+
//| Create or update one box                                         |
//+------------------------------------------------------------------+
void DrawBox(const string name, const datetime t1, const datetime t2,
             const double hi, const double lo, const color clr, const ENUM_LINE_STYLE style)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_RECTANGLE, 0, t1, hi, t2, lo);
      ObjectSetInteger(0, name, OBJPROP_FILL, false);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
     }
   else
     {
      ObjectMove(0, name, 0, t1, hi);
      ObjectMove(0, name, 1, t2, lo);
     }
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_STYLE, style);
  }

//+------------------------------------------------------------------+
//| Keep the boxes in step with the patterns: new and decided        |
//| patterns are drawn, the oldest ones lose their box, and the      |
//| pattern that is open now has its own box                         |
//+------------------------------------------------------------------+
void SyncDrawings(const int rates_total, const datetime &time[])
  {
   if(!InpShowBoxes || g_shown == 0)
     {
      if(g_drawnFrom < g_count || g_drawnKey >= 0)
        {
         ObjectsDeleteAll(0, PREFIX + "B");
         ObjectDelete(0, PREFIX + "OPEN");
         g_drawnKey = -1;
        }
      g_drawnFrom = g_count;
      return;
     }

//--- patterns that fall out of the newest InpMaxShown lose their box
   const int newFrom = MathMax(0, g_count - g_shown);
   for(int idx = g_drawnFrom; idx < newFrom; idx++)
      ObjectDelete(0, PREFIX + "B" + IntegerToString(idx));
   if(newFrom > g_drawnFrom)
      g_drawnFrom = newFrom;

//--- draw the patterns that are new or have changed their status
   bool changed = false;
   for(int idx = g_drawnFrom; idx < g_count; idx++)
     {
      if(!g_pat[idx].dirty)
         continue;
      color clr;
      ENUM_LINE_STYLE style;
      BoxLook(g_pat[idx].status, clr, style);
      DrawBox(PREFIX + "B" + IntegerToString(idx), g_pat[idx].t1, g_pat[idx].t2, g_pat[idx].high, g_pat[idx].low, clr, style);
      g_pat[idx].dirty = false;
      changed = true;
     }

//--- the pattern that is open now: a mother bar with at least one inside bar
   int key = -1;
   if(g_mother >= 0 && g_inside > 0)
      key = g_mother * 100 + MathMin(g_inside, 99);
   const datetime lastTime = time[rates_total - 1];
   if(key != g_drawnKey || (key >= 0 && lastTime != g_lastDrawTime))
     {
      if(key < 0)
         ObjectDelete(0, PREFIX + "OPEN");
      else
         DrawBox(PREFIX + "OPEN", g_mTime, lastTime, g_mHigh, g_mLow, InpPendingColor, STYLE_DASHDOT);
      g_drawnKey = key;
      g_lastDrawTime = lastTime;
      changed = true;
     }
   if(changed)
      ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Name of the chart period                                         |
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
//| Percentage text, or "--" when there are too few cases            |
//+------------------------------------------------------------------+
string PctText(const int part, const int total)
  {
   if(total < g_minCases || total <= 0)
      return("  --");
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
//| Smallest number of inside bars that covers the share p of the    |
//| patterns                                                         |
//+------------------------------------------------------------------+
int KPercentile(const double p)
  {
   if(g_cN[0] <= 0)
      return(0);
   const int need = (int)MathCeil(p * g_cN[0]);
   int sum = 0;
   for(int k = 0; k <= MAX_K; k++)
     {
      sum += g_kHist[k];
      if(sum >= need)
         return(k);
     }
   return(MAX_K);
  }

//+------------------------------------------------------------------+
//| Largest number of inside bars seen                               |
//+------------------------------------------------------------------+
int KLongest()
  {
   for(int k = MAX_K; k >= 0; k--)
      if(g_kHist[k] > 0)
         return(k);
   return(0);
  }

//+------------------------------------------------------------------+
//| One row of the group table                                       |
//+------------------------------------------------------------------+
string GroupRow(const string label, const int c)
  {
   const int decided = g_cHeld[c] + g_cFail[c];
   return(StringFormat("%-17s|%5d |%s |%s |%s | %s (%d)", label, g_cN[c],
                       PctText(g_cUp[c], g_cN[c]), PctText(g_cDn[c], g_cN[c]), PctText(g_cOut[c], g_cN[c]),
                       PctText(g_cFail[c], decided), decided));
  }

//+------------------------------------------------------------------+
//| Statistics panel                                                 |
//+------------------------------------------------------------------+
void UpdatePanel(const int rates_total, const datetime &time[])
  {
   const int n = g_cN[0];
   const int decided = g_cHeld[0] + g_cFail[0];
   PanelLine(0, StringFormat("Inside-Bar Outcome Tracker | %s %s | %d closed bars | hold %d | mother >= %.2f ATR",
                             _Symbol, PeriodText(), MathMax(0, g_added - g_firstBar), g_hold, g_minMother));
   PanelLine(1, StringFormat("patterns %d | pending %d | up %s | down %s | both sides %s", n, g_cPend[0],
                             PctText(g_cUp[0], n), PctText(g_cDn[0], n), PctText(g_cOut[0], n)));
   PanelLine(2, StringFormat("held %d | failed %d | failure rate %s of %d decided", g_cHeld[0], g_cFail[0],
                             PctText(g_cFail[0], decided), decided));
   if(n > 0)
      PanelLine(3, StringFormat("inside bars before the break: median %d | 90%% within %d | longest %d",
                                KPercentile(0.5), KPercentile(0.9), KLongest()));
   else
      PanelLine(3, "inside bars before the break: no pattern yet");
   PanelLine(4, StringFormat("%-17s|%5s |%4s |%4s |%4s | %s", "group", "n", "up", "dn", "both", "fail (decided)"));
   PanelLine(5, GroupRow("1 inside bar", 1));
   PanelLine(6, GroupRow("2 inside bars", 2));
   PanelLine(7, GroupRow("3+ inside bars", 3));
   PanelLine(8, GroupRow(StringFormat("mother <%.1f ATR", g_b1), 4));
   PanelLine(9, GroupRow(StringFormat("mother <%.1f ATR", g_b2), 5));
   PanelLine(10, GroupRow(StringFormat("mother >=%.1f ATR", g_b2), 6));

//--- the pattern that is open now
   if(g_mother >= 0 && g_mother > g_firstBar && AtrBuf[g_mother - 1] > 0.0 && g_mother - g_firstBar >= g_atrPeriod)
     {
      const double r = (g_mHigh - g_mLow) / AtrBuf[g_mother - 1];
      PanelLine(11, StringFormat("now: mother bar %s | inside bars %d | mother range %.2f ATR%s",
                                 TimeToString(g_mTime, TIME_DATE | TIME_MINUTES), g_inside, r,
                                 (r < g_minMother) ? " (too small to count)" : ""));
     }
   else
      PanelLine(11, "now: waiting for enough bars to measure the mother bar");

//--- one line that can be copied into a comment
   PanelLine(12, StringFormat("Compare symbols, post this line: %s %s | %d bars | patterns %d | up %s dn %s both %s | failure %s | median %d",
                              _Symbol, PeriodText(), MathMax(0, g_added - g_firstBar), n,
                              PctShort(g_cUp[0], n), PctShort(g_cDn[0], n),
                              PctShort(g_cOut[0], n), PctShort(g_cFail[0], decided),
                              KPercentile(0.5)));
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

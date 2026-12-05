//+------------------------------------------------------------------+
//|                                              IndicatorDoctor.mq5 |
//|                                   Copyright 2026, OLUWASOMIDOTUN |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, OLUWASOMIDOTUN"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Finds out why an indicator shows nothing on the chart. It reads the buffers of every"
#property description "other indicator on the chart and reports one of six reasons per indicator: not"
#property description "calculated, all empty, only the newest bars, all zero, nothing in the visible bars,"
#property description "or values outside the visible scale. The verdicts are shown in a panel."

//--- the Doctor draws nothing, it only exposes the number of problems found in the Data Window
#property indicator_chart_window
#property indicator_buffers 1
#property indicator_plots   1
#property indicator_label1  "Problems found"
#property indicator_type1   DRAW_NONE

//--- object name prefix, every chart object of this program starts with it
#define PREFIX          "ID_"
//--- short name of this indicator, it is skipped when the chart is scanned
#define SHORT_NAME      "IndicatorDoctor"
//--- most indicators examined in one scan and most buffers read from one indicator
#define MAX_TRACK       64
#define MAX_BUFFERS     32
//--- most indicator rows in the panel, and the number of panel lines: header, summary, rows, advice, report
#define MAX_ROWS        8
#define PANEL_LINES     (MAX_ROWS + 4)

//+------------------------------------------------------------------+
//| Enumerations                                                     |
//+------------------------------------------------------------------+
//--- verdict of one indicator
enum ENUM_VERDICT
  {
   VERDICT_OK    = 0,  // the buffers hold values that can be seen
   VERDICT_R1    = 1,  // not calculated, or the buffers cannot be read
   VERDICT_R2    = 2,  // every value is empty
   VERDICT_R3    = 3,  // values only in the newest few bars
   VERDICT_R4    = 4,  // every value is zero
   VERDICT_R5    = 5,  // values exist, but none in the visible bars
   VERDICT_R6    = 6,  // values in the visible bars are outside the visible scale
   VERDICT_WAIT  = 7   // not confirmed yet
  };

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Scan"
input int    InpScanSeconds    = 3;            // Seconds between two scans (1-60)
input int    InpDepth          = 500;          // Newest bars read from every buffer (50-5000)
input int    InpRecentBars     = 3;            // Reason R3: values only in this many newest bars (1-50)
input int    InpConfirmScans   = 2;            // Scans in a row that must agree before a verdict is shown (1-10)
input bool   InpLogChanges     = true;         // Write a line to the Experts log when a verdict changes

input group "Display"
input bool   InpShowPanel      = true;         // Show the panel
input int    InpMaxRows        = 6;            // Indicator rows in the panel (1-8)
input color  InpProblemColor   = clrWhite;     // Color of rows with a problem
input color  InpOkColor        = clrGray;      // Color of rows without a problem
input color  InpTextColor      = clrSilver;    // Color of the other panel text
input int    InpFontSize       = 8;            // Panel font size
input int    InpPanelX         = 8;            // Panel X offset in pixels
input int    InpPanelY         = 14;           // Panel Y offset in pixels

//+------------------------------------------------------------------+
//| Buffers and globals                                              |
//+------------------------------------------------------------------+
double   ProbBuf[];                 // plot 1: number of problems, written to the newest bar only

//--- validated copies of the inputs
int      g_scanSec = 3;
int      g_depth = 500;
int      g_recent = 3;
int      g_confirm = 2;
int      g_rows = 6;

//--- state
int      g_rates = 0;               // bars of the chart, from OnCalculate
int      g_secs = 0;                // timer ticks
int      g_scans = 0;               // scans done
bool     g_rescan = false;          // the chart changed, scan at the next timer tick
double   g_vals[];                  // scratch array for CopyBuffer, newest bar first

//--- what is remembered about an indicator between two scans
struct TrackItem
  {
   string key;                      // window, name and occurrence
   int    raw;                      // verdict of the last scan
   int    streak;                   // scans in a row with the same verdict
   int    shown;                    // verdict that is shown, -1 = none yet
  };
TrackItem g_track[MAX_TRACK];       // result of the previous scan
int       g_trackCount = 0;

//--- results of the last scan, in chart order
string   g_resName[MAX_TRACK];
int      g_resWin[MAX_TRACK];
int      g_resCode[MAX_TRACK];
bool     g_resDup[MAX_TRACK];
string   g_resDetail[MAX_TRACK];
int      g_resCount = 0;
int      g_problems = 0;            // indicators with a confirmed problem
int      g_checking = 0;            // indicators whose verdict is not confirmed yet
bool     g_truncated = false;       // more indicators than MAX_TRACK
int      g_viewLo = 0;              // visible bars used by the last scan, 0 = newest
int      g_viewHi = 0;
int      g_copyBars = 0;            // bars read from every buffer in the last scan

//--- panel cache
string   g_panelText[PANEL_LINES];
color    g_panelColor[PANEL_LINES];

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- validated copies of the inputs
   g_scanSec = MathMax(1, MathMin(60, InpScanSeconds));
   g_depth   = MathMax(50, MathMin(5000, InpDepth));
   g_recent  = MathMax(1, MathMin(50, InpRecentBars));
   g_confirm = MathMax(1, MathMin(10, InpConfirmScans));
   g_rows    = MathMax(1, MathMin(MAX_ROWS, InpMaxRows));

//--- the short name lets the scan recognise and skip this indicator
   IndicatorSetString(INDICATOR_SHORTNAME, SHORT_NAME);

//--- the only buffer
   if(!SetIndexBuffer(0, ProbBuf, INDICATOR_DATA))
     {
      Print("IndicatorDoctor: SetIndexBuffer failed, error ", GetLastError());
      return(INIT_FAILED);
     }
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   IndicatorSetInteger(INDICATOR_DIGITS, 0);

//--- reset the state
   g_rates = 0;
   g_secs = 0;
   g_scans = 0;
   g_rescan = false;
   g_trackCount = 0;
   g_resCount = 0;
   g_problems = 0;
   g_checking = 0;
   g_truncated = false;
   for(int i = 0; i < PANEL_LINES; i++)
     {
      g_panelText[i] = "";
      g_panelColor[i] = clrNONE;
     }

//--- the scan runs from a timer, because an indicator gets no calls while the market is quiet
   if(!EventSetTimer(1))
     {
      Print("IndicatorDoctor: EventSetTimer failed, error ", GetLastError());
      return(INIT_FAILED);
     }
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//--- stop the timer and remove the panel lines
   EventKillTimer();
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
   if(rates_total < 1)
      return(0);
   g_rates = rates_total;

//--- only the newest bar carries a value, older bars are cleared
//--- (from prev_calculated - 1, so the bar that was newest before is cleared as well)
   const int start = (prev_calculated > 0) ? prev_calculated - 1 : 0;
   for(int i = start; i < rates_total - 1; i++)
      ProbBuf[i] = EMPTY_VALUE;
   ProbBuf[rates_total - 1] = (g_scans > 0) ? (double)g_problems : EMPTY_VALUE;

   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Timer function                                                   |
//+------------------------------------------------------------------+
void OnTimer()
  {
   if(g_rates < 1)
      return;
   g_secs++;
//--- scan on the first tick, then every InpScanSeconds, and after a change of the chart
   if(g_scans == 0 || g_rescan || (g_secs % g_scanSec) == 0)
     {
      g_rescan = false;
      Scan();
     }
  }

//+------------------------------------------------------------------+
//| Chart event function                                             |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
  {
//--- scrolling or zooming changes which bars are visible, and so the verdicts
   if(id == CHARTEVENT_CHART_CHANGE)
      g_rescan = true;
  }

//+------------------------------------------------------------------+
//| Short name of a verdict                                          |
//+------------------------------------------------------------------+
string VerdictCode(const int verdict)
  {
   switch(verdict)
     {
      case VERDICT_R1:
         return("R1");
      case VERDICT_R2:
         return("R2");
      case VERDICT_R3:
         return("R3");
      case VERDICT_R4:
         return("R4");
      case VERDICT_R5:
         return("R5");
      case VERDICT_R6:
         return("R6");
      case VERDICT_WAIT:
         return("..");
     }
   return("OK");
  }

//+------------------------------------------------------------------+
//| Label of a verdict                                               |
//+------------------------------------------------------------------+
string VerdictLabel(const int verdict)
  {
   switch(verdict)
     {
      case VERDICT_R1:
         return("NOT READY");
      case VERDICT_R2:
         return("EMPTY");
      case VERDICT_R3:
         return("NEWEST ONLY");
      case VERDICT_R4:
         return("ALL ZERO");
      case VERDICT_R5:
         return("NOT IN VIEW");
      case VERDICT_R6:
         return("OFF SCALE");
      case VERDICT_WAIT:
         return("CHECKING");
     }
   return("HEALTHY");
  }

//+------------------------------------------------------------------+
//| One line of advice for a verdict                                 |
//+------------------------------------------------------------------+
string VerdictAdvice(const int verdict)
  {
   switch(verdict)
     {
      case VERDICT_R1:
         return("R1: no calculated bars. Wait for the history to load, read the Experts log for errors, then reload the indicator.");
      case VERDICT_R2:
         return("R2: every value is empty. Check the period against the bars loaded, and that OnCalculate writes every plotted buffer.");
      case VERDICT_R3:
         return("R3: only the newest bars have values. The loop probably covers only the last bar: start at prev_calculated - 1.");
      case VERDICT_R4:
         return("R4: every value is 0. Check SetIndexBuffer, the inputs, and that the buffer is written and not only declared.");
      case VERDICT_R5:
         return("R5: values exist, but not in the visible bars. Scroll to the newest bar, or check the shift of the plot.");
      case VERDICT_R6:
         return("R6: values are outside the scale of the window. Use a separate window, or scale the values to the price.");
     }
   return("");
  }

//+------------------------------------------------------------------+
//| Reads the buffers of one indicator and returns its verdict       |
//+------------------------------------------------------------------+
int Classify(const int handle,
             const int copyBars,
             const int visLo,
             const int visHi,
             const double scaleMin,
             const double scaleMax,
             string &detail)
  {
   detail = "";

//--- R1: the indicator has not calculated a single bar
   const int calculated = BarsCalculated(handle);
   if(calculated <= 0)
     {
      detail = StringFormat("calculated bars: %d", calculated);
      return(VERDICT_R1);
     }

//--- read every buffer, the newest bar first, and collect the facts that the verdict needs
   int    readable = 0;               // buffers that could be read
   bool   anyValid = false;           // a value that is not empty exists
   bool   anyNonZero = false;         // a value that is not empty and not zero exists
   int    oldest = -1;                // oldest bar that holds a value, 0 = newest
   bool   visValid = false;           // a value in the visible bars exists
   bool   visInScale = false;         // a value in the visible bars is inside the scale
   double visMin = 0.0, visMax = 0.0; // range of the values in the visible bars

   ArraySetAsSeries(g_vals, true);
   for(int b = 0; b < MAX_BUFFERS; b++)
     {
      const int got = CopyBuffer(handle, b, 0, copyBars, g_vals);
      if(got <= 0)
         break;
      readable++;
      for(int i = 0; i < got; i++)
        {
         const double v = g_vals[i];
         if(!MathIsValidNumber(v) || v == EMPTY_VALUE)
            continue;
         anyValid = true;
         if(v != 0.0)
            anyNonZero = true;
         if(i > oldest)
            oldest = i;
         if(i < visLo || i > visHi)
            continue;
         if(!visValid)
           {
            visMin = v;
            visMax = v;
           }
         else
           {
            visMin = MathMin(visMin, v);
            visMax = MathMax(visMax, v);
           }
         visValid = true;
         if(v >= scaleMin && v <= scaleMax)
            visInScale = true;
        }
     }

//--- R1 again: nothing could be read
   if(readable == 0)
     {
      detail = StringFormat("calculated bars: %d, no buffer can be read", calculated);
      return(VERDICT_R1);
     }
//--- R2: every value is empty
   if(!anyValid)
     {
      detail = StringFormat("%d buffers, no value in the newest %d bars", readable, copyBars);
      return(VERDICT_R2);
     }
//--- R4: values exist, but all of them are zero
   if(!anyNonZero)
     {
      detail = StringFormat("%d buffers, every value is 0", readable);
      return(VERDICT_R4);
     }
//--- R3: the oldest value is inside the newest few bars, although older bars exist
   if(oldest < g_recent && copyBars > g_recent)
     {
      detail = StringFormat("values only in the newest %d bars (oldest: bar %d)", g_recent, oldest);
      return(VERDICT_R3);
     }
//--- R5: values exist, but none of them is in a visible bar
   if(!visValid)
     {
      detail = StringFormat("no value in the visible bars %d-%d (oldest value: bar %d)", visLo, visHi, oldest);
      return(VERDICT_R5);
     }
//--- R6: values in the visible bars exist, but none is inside the scale of the window
   if(scaleMax > scaleMin && !visInScale)
     {
      detail = StringFormat("values %g..%g, scale of the window %g..%g", visMin, visMax, scaleMin, scaleMax);
      return(VERDICT_R6);
     }
   detail = StringFormat("%d buffers, values %g..%g in view", readable, visMin, visMax);
   return(VERDICT_OK);
  }

//+------------------------------------------------------------------+
//| Scans all other indicators on the chart                          |
//+------------------------------------------------------------------+
void Scan()
  {
   if(g_rates < 1)
      return;
   g_scans++;

//--- the visible bars; bar 0 is the newest, and the first visible bar is the one on the left
   const int windows = (int)ChartGetInteger(0, CHART_WINDOWS_TOTAL);
   const int firstVisible = MathMax(0, (int)ChartGetInteger(0, CHART_FIRST_VISIBLE_BAR));
   const int visibleBars = MathMax(1, (int)ChartGetInteger(0, CHART_VISIBLE_BARS));
   const int copyBars = MathMin(g_rates, MathMax(g_depth, firstVisible + 1));
   const int visHi = MathMin(firstVisible, copyBars - 1);
   const int visLo = MathMax(0, firstVisible - visibleBars + 1);
   g_viewLo = visLo;
   g_viewHi = visHi;
   g_copyBars = copyBars;

//--- examine every indicator of every window
   g_resCount = 0;
   g_truncated = false;
   TrackItem fresh[MAX_TRACK];
   int       freshCount = 0;
   int       oldShown[MAX_TRACK];

   for(int w = 0; w < windows && !g_truncated; w++)
     {
      const double scaleMin = ChartGetDouble(0, CHART_PRICE_MIN, w);
      const double scaleMax = ChartGetDouble(0, CHART_PRICE_MAX, w);
      const int    total = ChartIndicatorsTotal(0, w);
      for(int k = 0; k < total; k++)
        {
         const string name = ChartIndicatorName(0, w, k);
         if(name == SHORT_NAME)
            continue;
         if(g_resCount >= MAX_TRACK)
           {
            g_truncated = true;
            break;
           }

         //--- the same name twice in one window: ChartIndicatorGet can only return the first one
         int occurrence = 0;
         for(int j = 0; j < g_resCount; j++)
            if(g_resWin[j] == w && g_resName[j] == name)
               occurrence++;

         string detail = "";
         int raw = VERDICT_R1;
         const int handle = ChartIndicatorGet(0, w, name);
         if(handle == INVALID_HANDLE)
            detail = "no handle, the indicator cannot be read";
         else
           {
            raw = Classify(handle, copyBars, visLo, visHi, scaleMin, scaleMax, detail);
            IndicatorRelease(handle);
           }

         //--- debounce: a verdict is shown after InpConfirmScans scans in a row with the same result
         const string key = StringFormat("%d|%s|%d", w, name, occurrence);
         int streak = 1;
         int before = -1;
         for(int j = 0; j < g_trackCount; j++)
            if(g_track[j].key == key)
              {
               before = g_track[j].shown;
               streak = (g_track[j].raw == raw) ? g_track[j].streak + 1 : 1;
               break;
              }
         int shown = before;
         if(streak >= g_confirm)
            shown = raw;
         else
            if(before < 0)
               shown = VERDICT_WAIT;

         fresh[freshCount].key = key;
         fresh[freshCount].raw = raw;
         fresh[freshCount].streak = MathMin(streak, 1000000);
         fresh[freshCount].shown = shown;
         oldShown[freshCount] = before;
         freshCount++;

         g_resName[g_resCount] = name;
         g_resWin[g_resCount] = w;
         g_resCode[g_resCount] = shown;
         g_resDup[g_resCount] = (occurrence > 0);
         g_resDetail[g_resCount] = detail;
         g_resCount++;
        }
     }

//--- keep the state for the next scan
   for(int j = 0; j < freshCount; j++)
      g_track[j] = fresh[j];
   g_trackCount = freshCount;

//--- count the problems, and log what changed
   g_problems = 0;
   g_checking = 0;
   for(int j = 0; j < g_resCount; j++)
     {
      const int code = g_resCode[j];
      if(code >= VERDICT_R1 && code <= VERDICT_R6)
         g_problems++;
      else
         if(code == VERDICT_WAIT)
            g_checking++;
      if(!InpLogChanges || code == VERDICT_WAIT)
         continue;
      const int prior = (oldShown[j] == VERDICT_WAIT) ? -1 : oldShown[j];
      if(code != prior && !(prior < 0 && code == VERDICT_OK))
         PrintFormat("IndicatorDoctor: %s (window %d): %s %s - %s", g_resName[j], g_resWin[j],
                     VerdictCode(code), VerdictLabel(code), g_resDetail[j]);
     }

//--- the number of problems in the Data Window, on the newest bar
   ProbBuf[g_rates - 1] = (double)g_problems;

   if(InpShowPanel)
      UpdatePanel();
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
//| Shortens a text to a width                                       |
//+------------------------------------------------------------------+
string Fit(const string text, const int width)
  {
   if(StringLen(text) <= width)
      return(text);
   return(StringSubstr(text, 0, width - 1) + "~");
  }

//+------------------------------------------------------------------+
//| Writes one panel line                                            |
//+------------------------------------------------------------------+
void PanelLine(const int index, const string text, const color clr)
  {
   const string name = PREFIX + "P" + IntegerToString(index);
   const bool exists = (ObjectFind(0, name) >= 0);
   if(!exists && text == "")
      return;

//--- create the label once, with all properties that never change
   if(!exists)
     {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpFontSize);
      ObjectSetInteger(0, name, OBJPROP_XDISTANCE, InpPanelX);
      ObjectSetInteger(0, name, OBJPROP_YDISTANCE, InpPanelY + index * (InpFontSize + 5));
      g_panelText[index] = "\n";
      g_panelColor[index] = clrNONE;
     }

//--- change text and color only when they differ from what is on the chart
   if(g_panelText[index] != text)
     {
      ObjectSetString(0, name, OBJPROP_TEXT, text);
      g_panelText[index] = text;
     }
   if(g_panelColor[index] != clr)
     {
      ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
      g_panelColor[index] = clr;
     }
  }

//+------------------------------------------------------------------+
//| Builds the panel                                                 |
//+------------------------------------------------------------------+
void UpdatePanel()
  {
//--- line 0: what was examined
   PanelLine(0, StringFormat("Indicator Doctor | %s %s | newest %d bars | visible bars %d-%d", _Symbol, PeriodText(),
                             g_copyBars, g_viewLo, g_viewHi), InpTextColor);

//--- line 1: summary
   if(g_resCount == 0)
      PanelLine(1, "no other indicator on this chart", InpTextColor);
   else
      PanelLine(1, StringFormat("indicators: %d | problems: %d | checking: %d%s", g_resCount, g_problems, g_checking,
                                g_truncated ? " | more than 64, the rest is not examined" : ""), InpTextColor);

//--- rows: problems first, then the indicators that are still being checked, then the healthy ones
   int shownRows = 0;
   int firstProblem = -1;
   for(int pass = 0; pass < 3; pass++)
      for(int j = 0; j < g_resCount && shownRows < g_rows; j++)
        {
         const int code = g_resCode[j];
         const int rank = (code >= VERDICT_R1 && code <= VERDICT_R6) ? 0 : (code == VERDICT_WAIT ? 1 : 2);
         if(rank != pass)
            continue;
         if(rank == 0 && firstProblem < 0)
            firstProblem = j;
         const string nameText = Fit(g_resName[j] + (g_resDup[j] ? "*" : ""), 24);
         PanelLine(2 + shownRows,
                   StringFormat("%-3s%-12s w%d %-24s %s", VerdictCode(code), VerdictLabel(code), g_resWin[j], nameText,
                                g_resDetail[j]),
                   rank == 0 ? InpProblemColor : (rank == 1 ? InpTextColor : InpOkColor));
         shownRows++;
        }
   for(int r = shownRows; r < g_rows; r++)
      PanelLine(2 + r, "", InpTextColor);

//--- advice for the first problem, and a line that can be copied into a comment (the two lines follow the rows)
   if(firstProblem >= 0)
     {
      PanelLine(2 + g_rows, VerdictAdvice(g_resCode[firstProblem]), InpProblemColor);
      PanelLine(3 + g_rows, StringFormat("Still stuck? Post in the comments: %s | %s | %s | %s",
                                           VerdictCode(g_resCode[firstProblem]), _Symbol, PeriodText(),
                                           Fit(g_resName[firstProblem], 24)), InpTextColor);
     }
   else
     {
      if(g_resCount == 0)
         PanelLine(2 + g_rows, "Attach an indicator to this chart and the Doctor will examine it.", InpTextColor);
      else
         if(g_checking > 0)
            PanelLine(2 + g_rows, "A verdict is shown when it has been the same in several scans in a row.", InpTextColor);
         else
            PanelLine(2 + g_rows, "The buffers look healthy. If a plot is still invisible, check its type, color, width and visibility.",
                      InpTextColor);
      PanelLine(3 + g_rows, "", InpTextColor);
     }
   ChartRedraw(0);
  }
//+------------------------------------------------------------------+

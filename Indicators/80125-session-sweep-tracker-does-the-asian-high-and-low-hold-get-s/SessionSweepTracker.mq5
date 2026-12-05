//+------------------------------------------------------------------+
//|                                           SessionSweepTracker.mq5 |
//|                                   Copyright 2026, OLUWASOMIDOTUN |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, OLUWASOMIDOTUN"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Measures what happens to the Asian high and low when the next session starts."
#property description "Every day the Asian range is frozen, and during the watch window that follows each"
#property description "side is classified: swept (wick only), failed break, or held break. The panel gives"
#property description "the shares for your own symbol and timeframe. It is a statistics tool, not a signal."

//--- indicator window and plots
#property indicator_separate_window
#property indicator_buffers 5
#property indicator_plots   5
#property indicator_level1  0.0
#property indicator_level2  100.0
#property indicator_levelcolor clrDimGray
#property indicator_levelstyle STYLE_DOT

//--- plot 1: position of the close inside the Asian range, 0 = Asian low, 100 = Asian high
#property indicator_label1  "Close inside the Asian range (0 low, 100 high, %)"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrSilver
#property indicator_style1  STYLE_SOLID
#property indicator_width1  1

//--- plots 2 to 4: marks on the bar that first went beyond the Asian high or low
#property indicator_label2  "Swept (wick only)"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  clrWhite
#property indicator_width2  2
#property indicator_label3  "Failed break"
#property indicator_type3   DRAW_ARROW
#property indicator_color3  clrGray
#property indicator_width3  2
#property indicator_label4  "Held break"
#property indicator_type4   DRAW_ARROW
#property indicator_color4  clrSilver
#property indicator_width4  2

//--- plot 5: Data Window only
#property indicator_label5  "Asian range (points)"
#property indicator_type5   DRAW_NONE

//--- object name prefix, every chart object of this program starts with it
#define PREFIX          "SS_"
//--- number of text lines in the panel
#define PANEL_LINES     10
//--- days that can have a box on the chart
#define MAX_RECENT      10
//--- buckets of 15 minutes for the time to the first move beyond the range
#define MAX_BUCKETS     48

//+------------------------------------------------------------------+
//| Enumerations                                                     |
//+------------------------------------------------------------------+
//--- state of one side of the Asian range in the watch window
enum ENUM_SIDE_STATE
  {
   SIDE_NONE    = 0,  // price has not gone beyond this side
   SIDE_SWEEP   = 1,  // a bar went beyond and closed back inside
   SIDE_FAILED  = 2,  // closed beyond, then a close came back inside
   SIDE_HELD    = 3,  // closed beyond and stayed beyond
   SIDE_PENDING = 4   // closed beyond, the hold check is still running
  };

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Sessions"
input int    InpAsiaStartHour  = 0;            // Asian session start, hour of the server time (0-22)
input int    InpAsiaEndHour    = 8;            // Asian session end, hour of the server time (1-23, above the start)
input int    InpWatchHours     = 4;            // Hours after the Asian session that are watched (1-12)
input int    InpMinCoverage    = 80;           // Smallest share of the expected bars a session needs, in percent (10-100)

input group "Classification"
input int    InpBufferPoints   = 10;           // A bar must go this far beyond the Asian high or low, in points (1-1000)
input int    InpConfirmBars    = 2;            // Closes beyond the level that make a break held, the first one included (1-6)

input group "Statistics"
input int    InpHistoryBars    = 50000;        // Newest bars analysed when the indicator loads (0 = all)
input int    InpMinCases       = 20;           // Fewest days before a row shows percentages (5-500)

input group "Display"
input bool   InpShowBoxes      = true;         // Draw the Asian range and its midpoint on the chart
input int    InpDaysShown      = 3;            // Newest days that get a box (0-10)
input bool   InpShowPanel      = true;         // Show the statistics panel
input color  InpLineColor      = clrSilver;    // Color of the position line
input color  InpSweepColor     = clrWhite;     // Color of the mark of a sweep
input color  InpFailedColor    = clrGray;      // Color of the mark of a failed break
input color  InpHeldColor      = clrSilver;    // Color of the mark of a held break
input color  InpBoxColor       = clrWhite;     // Color of the Asian range box
input color  InpMidColor       = clrGray;      // Color of the midpoint line
input color  InpTextColor      = clrSilver;    // Panel text color
input int    InpFontSize       = 8;            // Panel font size
input int    InpPanelX         = 8;            // Panel X offset in pixels
input int    InpPanelY         = 14;           // Panel Y offset in pixels

//+------------------------------------------------------------------+
//| Buffers and globals                                              |
//+------------------------------------------------------------------+
double   PosBuf[];                  // plot 1: close inside the Asian range, in percent
double   SweepBuf[];                // plot 2: mark of a sweep
double   FailedBuf[];               // plot 3: mark of a failed break
double   HeldBuf[];                 // plot 4: mark of a held break
double   RangeBuf[];                // plot 5: Asian range in points

//--- validated copies of the inputs
int      g_startSec = 0;            // Asian session start, seconds from midnight
int      g_endSec = 28800;          // Asian session end
int      g_watchEndSec = 43200;     // end of the watch window
int      g_coverage = 80;
double   g_buffer = 0.0001;         // distance beyond the range, in price
int      g_confirm = 2;
int      g_history = 50000;
int      g_minCases = 20;
int      g_daysShown = 3;
int      g_expAsia = 8;             // bars of a full Asian session
int      g_expWatch = 4;            // bars of a full watch window
bool     g_unsupported = false;     // the timeframe is too long for the sessions: nothing is analysed

//--- the day that is open
int      g_dayKey = -1;
int      g_asiaBars = 0;
double   g_asiaHigh = 0.0;
double   g_asiaLow = 0.0;
bool     g_asiaOver = false;        // a bar after the Asian session has been seen
bool     g_watchClosed = false;     // the watch window is over for this day
int      g_watchBars = 0;
int      g_ownedBar = -1;           // bar whose marks already belong to a side
int      g_sState[2];               // state of side 0 (high) and side 1 (low)
int      g_sBar[2];                 // bar of the first move beyond the side
int      g_sChecked[2];             // closes beyond the side that are checked
bool     g_sMid[2];                 // the midpoint is watched for this side
bool     g_sMidHit[2];              // the midpoint was reached
bool     g_sDraw[2];                // the side owns the marks of its bar
int      g_sMinutes[2];             // minutes from the start of the watch window to the first move

//--- statistics of the finished days
int      g_days = 0;                // days that count
int      g_skipped = 0;             // days left out as incomplete
int      g_pierced[2];              // days with a move beyond the side
int      g_sweep[2];
int      g_failed[2];
int      g_held[2];
int      g_midHit[2];               // sweeps and failed breaks that reached the midpoint
int      g_midN[2];                 // sweeps and failed breaks
int      g_bothPierced = 0;         // days with a move beyond both sides
int      g_neither = 0;             // days without any move
int      g_firstHigh = 0;           // days on which the high went first
int      g_firstLow = 0;
int      g_firstSame = 0;
int      g_minHist[MAX_BUCKETS + 1];// first move, buckets of 15 minutes

//--- days with an Asian session, newest last (for the boxes)
int      g_recKey[MAX_RECENT];
int      g_recBars[MAX_RECENT];
double   g_recHigh[MAX_RECENT];
double   g_recLow[MAX_RECENT];
int      g_recentCount = 0;

//--- state of the bar sequence
int      g_added = 0;               // bars before this index are closed and processed
int      g_firstBar = 0;            // first bar that is analysed
int      g_boxVer = 0;              // grows when the boxes have to change
int      g_boxDrawn = -1;           // state of the boxes on the chart
string   g_panelText[PANEL_LINES];  // text of every panel line

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- validated copies of the inputs
   const int startHour = MathMax(0, MathMin(22, InpAsiaStartHour));
   const int endHour = MathMax(startHour + 1, MathMin(23, InpAsiaEndHour));
   const int watchHours = MathMax(1, MathMin(12, InpWatchHours));
   g_startSec = startHour * 3600;
   g_endSec = endHour * 3600;
   g_watchEndSec = MathMin(86400, g_endSec + watchHours * 3600);
   g_coverage = MathMax(10, MathMin(100, InpMinCoverage));
   g_buffer = (double)MathMax(1, MathMin(1000, InpBufferPoints)) * _Point;
   g_confirm = MathMax(1, MathMin(6, InpConfirmBars));
   g_history = MathMax(0, InpHistoryBars);
   g_minCases = MathMax(5, MathMin(500, InpMinCases));
   g_daysShown = MathMax(0, MathMin(MAX_RECENT, InpDaysShown));

//--- the sessions must hold at least one bar
   const int period = PeriodSeconds();
   if(period > g_endSec - g_startSec || period > g_watchEndSec - g_endSec)
     {
      //--- not an error of the indicator: it stays loaded, draws nothing and says why
      g_unsupported = true;
      Print("SessionSweepTracker: the timeframe is longer than the Asian session or the watch window, use a lower timeframe.");
     }
   else
     {
      g_unsupported = false;
      g_expAsia = MathMax(1, (g_endSec - g_startSec) / period);
      g_expWatch = MathMax(1, (g_watchEndSec - g_endSec) / period);
     }

//--- indicator buffers
   if(!SetIndexBuffer(0, PosBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(1, SweepBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(2, FailedBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(3, HeldBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(4, RangeBuf, INDICATOR_DATA))
     {
      Print("SessionSweepTracker: SetIndexBuffer failed, error ", GetLastError());
      return(INIT_FAILED);
     }

//--- no value means EMPTY_VALUE in every plot
   for(int p = 0; p < 5; p++)
      PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);

//--- colors follow the inputs, and every mark has its own symbol
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, InpLineColor);
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, InpSweepColor);
   PlotIndexSetInteger(2, PLOT_LINE_COLOR, InpFailedColor);
   PlotIndexSetInteger(3, PLOT_LINE_COLOR, InpHeldColor);
   PlotIndexSetInteger(1, PLOT_ARROW, 108);
   PlotIndexSetInteger(2, PLOT_ARROW, 110);
   PlotIndexSetInteger(3, PLOT_ARROW, 159);

   IndicatorSetString(INDICATOR_SHORTNAME, StringFormat("Session Sweep(%02d-%02d)", startHour, endHour));
   IndicatorSetInteger(INDICATOR_DIGITS, 1);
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

//--- timeframe too long for the sessions: empty plots and one message
   if(g_unsupported)
     {
      for(int i = MathMax(0, prev_calculated - 1); i < rates_total; i++)
         ClearBar(i);
      ShowUnsupported();
      return(rates_total);
     }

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
      ClearBar(i);
      //--- the newest bar is still forming: it is shown, but it never decides anything
      if(i <= rates_total - 2 && i >= g_added)
        {
         ProcessClosedBar(i, time, high, low, close);
         g_added = i + 1;
        }
      else
         ShowFormingBar(i, time, close);
     }

   SyncBoxes();
   if(InpShowPanel)
      UpdatePanel(rates_total, time);
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Message for a timeframe that is too long for the sessions        |
//+------------------------------------------------------------------+
void ShowUnsupported()
  {
   if(!InpShowPanel)
      return;
   const string name = PREFIX + "MSG";
   if(ObjectFind(0, name) < 0)
     {
      if(!ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0))
         return;
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
     }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, InpPanelX);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, InpPanelY);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpFontSize);
   ObjectSetInteger(0, name, OBJPROP_COLOR, InpTextColor);
   ObjectSetString(0, name, OBJPROP_TEXT, "Session Sweep Tracker: timeframe " + EnumToString(Period()) +
                   " is longer than the Asian session or watch window. Use a lower timeframe.");
  }

//+------------------------------------------------------------------+
//| Forget the analysis and remove the chart objects                 |
//+------------------------------------------------------------------+
void ResetState()
  {
   ObjectsDeleteAll(0, PREFIX);
   g_days = 0;
   g_skipped = 0;
   g_bothPierced = 0;
   g_neither = 0;
   g_firstHigh = 0;
   g_firstLow = 0;
   g_firstSame = 0;
   for(int s = 0; s < 2; s++)
     {
      g_pierced[s] = 0;
      g_sweep[s] = 0;
      g_failed[s] = 0;
      g_held[s] = 0;
      g_midHit[s] = 0;
      g_midN[s] = 0;
     }
   for(int b = 0; b <= MAX_BUCKETS; b++)
      g_minHist[b] = 0;
   g_dayKey = -1;
   g_recentCount = 0;
   ClearDay();
   g_added = 0;
   g_firstBar = 0;
   g_boxVer = 0;
   g_boxDrawn = -1;
   for(int p = 0; p < PANEL_LINES; p++)
      g_panelText[p] = "";
  }

//+------------------------------------------------------------------+
//| Forget the open day                                              |
//+------------------------------------------------------------------+
void ClearDay()
  {
   g_asiaBars = 0;
   g_asiaHigh = 0.0;
   g_asiaLow = 0.0;
   g_asiaOver = false;
   g_watchClosed = false;
   g_watchBars = 0;
   g_ownedBar = -1;
   for(int s = 0; s < 2; s++)
     {
      g_sState[s] = SIDE_NONE;
      g_sBar[s] = -1;
      g_sChecked[s] = 0;
      g_sMid[s] = false;
      g_sMidHit[s] = false;
      g_sDraw[s] = false;
      g_sMinutes[s] = 0;
     }
  }

//+------------------------------------------------------------------+
//| Empty buffers of a bar                                           |
//+------------------------------------------------------------------+
void ClearBar(const int i)
  {
   PosBuf[i] = EMPTY_VALUE;
   SweepBuf[i] = EMPTY_VALUE;
   FailedBuf[i] = EMPTY_VALUE;
   HeldBuf[i] = EMPTY_VALUE;
   RangeBuf[i] = EMPTY_VALUE;
  }

//+------------------------------------------------------------------+
//| The Asian range of the open day is usable: enough bars and a     |
//| range that is not zero                                           |
//+------------------------------------------------------------------+
bool AsiaValid()
  {
   return(g_asiaBars > 0 && g_asiaHigh - g_asiaLow > 0.0 && g_asiaBars * 100 >= g_coverage * g_expAsia);
  }

//+------------------------------------------------------------------+
//| Position of a close inside the Asian range, in percent           |
//+------------------------------------------------------------------+
double PositionOf(const double closePrice)
  {
   return(100.0 * (closePrice - g_asiaLow) / (g_asiaHigh - g_asiaLow));
  }

//+------------------------------------------------------------------+
//| The bar that is still forming: it is shown with the Asian range  |
//| of its day when that range is complete, and it is never counted  |
//+------------------------------------------------------------------+
void ShowFormingBar(const int i, const datetime &time[], const double &close[])
  {
   const int tod = (int)(time[i] % 86400);
   if(DayKey(time[i]) != g_dayKey || tod < g_endSec || tod >= g_watchEndSec || !AsiaValid())
      return;
   PosBuf[i] = PositionOf(close[i]);
   RangeBuf[i] = (g_asiaHigh - g_asiaLow) / _Point;
  }

//+------------------------------------------------------------------+
//| Day number of a time                                             |
//+------------------------------------------------------------------+
int DayKey(const datetime t)
  {
   return((int)(t / 86400));
  }

//+------------------------------------------------------------------+
//| A closed bar: it belongs to the Asian session, to the watch      |
//| window, or to neither                                            |
//+------------------------------------------------------------------+
void ProcessClosedBar(const int i,
                      const datetime &time[],
                      const double &high[],
                      const double &low[],
                      const double &close[])
  {
   const int key = DayKey(time[i]);
   const int tod = (int)(time[i] % 86400);

//--- a bar of a new day finishes the open day first
   if(key != g_dayKey)
     {
      if(g_dayKey >= 0)
         FinishDay();
      g_dayKey = key;
      ClearDay();
     }

//--- before the Asian session nothing is done
   if(tod < g_startSec)
      return;

//--- the Asian session: build the range
   if(tod < g_endSec)
     {
      AddAsiaBar(key, high[i], low[i]);
      return;
     }
   g_asiaOver = true;

//--- the watch window: both sides of the frozen range are followed
   if(!AsiaValid())
      return;
   if(tod < g_watchEndSec)
     {
      PosBuf[i] = PositionOf(close[i]);
      RangeBuf[i] = (g_asiaHigh - g_asiaLow) / _Point;
      WatchBar(i, key, time[i], high[i], low[i], close[i]);
     }
   else
      if(!g_watchClosed)
         CloseWatch();
  }

//+------------------------------------------------------------------+
//| Add a bar to the Asian range of the open day                     |
//+------------------------------------------------------------------+
void AddAsiaBar(const int key, const double barHigh, const double barLow)
  {
   if(g_asiaBars == 0)
     {
      g_asiaHigh = barHigh;
      g_asiaLow = barLow;
      //--- remember the day for the boxes
      if(g_recentCount == MAX_RECENT)
        {
         for(int r = 1; r < MAX_RECENT; r++)
           {
            g_recKey[r - 1] = g_recKey[r];
            g_recBars[r - 1] = g_recBars[r];
            g_recHigh[r - 1] = g_recHigh[r];
            g_recLow[r - 1] = g_recLow[r];
           }
         g_recentCount--;
        }
      g_recKey[g_recentCount] = key;
      g_recentCount++;
     }
   else
     {
      g_asiaHigh = MathMax(g_asiaHigh, barHigh);
      g_asiaLow = MathMin(g_asiaLow, barLow);
     }
   g_asiaBars++;
   g_recBars[g_recentCount - 1] = g_asiaBars;
   g_recHigh[g_recentCount - 1] = g_asiaHigh;
   g_recLow[g_recentCount - 1] = g_asiaLow;
   g_boxVer++;
  }

//+------------------------------------------------------------------+
//| One bar of the watch window. For each side, in this order: the   |
//| midpoint check of an earlier sweep or failed break, then the     |
//| hold check of a break, then the first move beyond the side       |
//+------------------------------------------------------------------+
void WatchBar(const int i, const int key, const datetime barTime,
              const double barHigh, const double barLow, const double barClose)
  {
   g_watchBars++;
   const double mid = 0.5 * (g_asiaHigh + g_asiaLow);
   for(int s = 0; s < 2; s++)
     {
      //--- the midpoint: reached by a later bar after a sweep or a failed break
      if(g_sMid[s] && !g_sMidHit[s])
         if((s == 0 && barLow <= mid) || (s == 1 && barHigh >= mid))
            g_sMidHit[s] = true;

      //--- a break that is being checked: a close back inside makes it a failed break
      if(g_sState[s] == SIDE_PENDING)
        {
         const bool inside = (s == 0) ? (barClose <= g_asiaHigh) : (barClose >= g_asiaLow);
         if(inside)
            Decide(s, SIDE_FAILED);
         else
           {
            g_sChecked[s]++;
            if(g_sChecked[s] >= g_confirm)
               Decide(s, SIDE_HELD);
           }
         continue;
        }

      //--- the first move beyond the side
      if(g_sState[s] != SIDE_NONE)
         continue;
      const bool beyondBuffer = (s == 0) ? (barHigh - g_asiaHigh >= g_buffer) : (g_asiaLow - barLow >= g_buffer);
      if(!beyondBuffer)
         continue;
      g_sBar[s] = i;
      g_sMinutes[s] = (int)((barTime - ((long)key * 86400 + g_endSec)) / 60);
      g_sDraw[s] = (g_ownedBar != i);
      g_ownedBar = i;
      const bool closedBeyond = (s == 0) ? (barClose > g_asiaHigh) : (barClose < g_asiaLow);
      if(!closedBeyond)
         Decide(s, SIDE_SWEEP);
      else
        {
         g_sChecked[s] = 1;
         g_sState[s] = SIDE_PENDING;
         if(g_sChecked[s] >= g_confirm)
            Decide(s, SIDE_HELD);
        }
     }
  }

//+------------------------------------------------------------------+
//| A side is decided: remember it and mark the bar of the first     |
//| move. A sweep and a failed break then watch the midpoint         |
//+------------------------------------------------------------------+
void Decide(const int side, const int state)
  {
   g_sState[side] = state;
   if(state == SIDE_SWEEP || state == SIDE_FAILED)
      g_sMid[side] = true;
   if(!g_sDraw[side])
      return;
   const int bar = g_sBar[side];
   const double position = PosBuf[bar];
   if(state == SIDE_SWEEP)
      SweepBuf[bar] = position;
   else
      if(state == SIDE_FAILED)
         FailedBuf[bar] = position;
      else
         HeldBuf[bar] = position;
  }

//+------------------------------------------------------------------+
//| The watch window is over: a break that was never closed back     |
//| inside is held                                                   |
//+------------------------------------------------------------------+
void CloseWatch()
  {
   g_watchClosed = true;
   for(int s = 0; s < 2; s++)
      if(g_sState[s] == SIDE_PENDING)
         Decide(s, SIDE_HELD);
  }

//+------------------------------------------------------------------+
//| The open day is over: it is counted, or left out when it is      |
//| incomplete                                                       |
//+------------------------------------------------------------------+
void FinishDay()
  {
   const bool hadSession = (g_asiaBars > 0 || g_watchBars > 0);
   if(!g_watchClosed && AsiaValid())
      CloseWatch();
   if(!AsiaValid() || g_watchBars * 100 < g_coverage * g_expWatch)
     {
      if(hadSession)
         g_skipped++;
      return;
     }

   g_days++;
   int moved = 0;
   for(int s = 0; s < 2; s++)
     {
      const int state = g_sState[s];
      if(state == SIDE_NONE)
         continue;
      moved++;
      g_pierced[s]++;
      if(state == SIDE_SWEEP)
         g_sweep[s]++;
      else
         if(state == SIDE_FAILED)
            g_failed[s]++;
         else
            g_held[s]++;
      if(state == SIDE_SWEEP || state == SIDE_FAILED)
        {
         g_midN[s]++;
         if(g_sMidHit[s])
            g_midHit[s]++;
        }
     }
   if(moved == 0)
     {
      g_neither++;
      return;
     }
   if(moved == 2)
      g_bothPierced++;

//--- which side went first, and when
   int firstMinutes;
   if(g_sState[0] != SIDE_NONE && g_sState[1] != SIDE_NONE)
     {
      if(g_sBar[0] < g_sBar[1])
         g_firstHigh++;
      else
         if(g_sBar[1] < g_sBar[0])
            g_firstLow++;
         else
            g_firstSame++;
      firstMinutes = MathMin(g_sMinutes[0], g_sMinutes[1]);
     }
   else
     {
      const int s = (g_sState[0] != SIDE_NONE) ? 0 : 1;
      if(s == 0)
         g_firstHigh++;
      else
         g_firstLow++;
      firstMinutes = g_sMinutes[s];
     }
   g_minHist[MathMin(MathMax(firstMinutes, 0) / 15, MAX_BUCKETS)]++;
  }

//+------------------------------------------------------------------+
//| Boxes for the newest days: the Asian range from the start of the |
//| session to the end of the watch window, with its midpoint. They  |
//| are redrawn only when the range or the list of days changes      |
//+------------------------------------------------------------------+
void SyncBoxes()
  {
   const bool visible = (InpShowBoxes && g_daysShown > 0);
   const int state = g_boxVer * 2 + (visible ? 1 : 0);
   if(state == g_boxDrawn)
      return;
   g_boxDrawn = state;
   ObjectsDeleteAll(0, PREFIX + "B");
   ObjectsDeleteAll(0, PREFIX + "M");
   if(visible)
     {
      const int shown = MathMin(g_daysShown, g_recentCount);
      for(int r = g_recentCount - shown; r < g_recentCount; r++)
        {
         //--- a day with too few Asian bars is not drawn, except while its session is still running
         const bool running = (r == g_recentCount - 1 && g_recKey[r] == g_dayKey && !g_asiaOver);
         const bool usable = (g_recHigh[r] - g_recLow[r] > 0.0 && g_recBars[r] * 100 >= g_coverage * g_expAsia);
         if(!running && !usable)
            continue;
         const datetime t1 = (datetime)((long)g_recKey[r] * 86400 + g_startSec);
         const datetime t2 = (datetime)((long)g_recKey[r] * 86400 + g_watchEndSec);
         const string id = IntegerToString(g_recKey[r]);
         DrawBox(PREFIX + "B" + id, OBJ_RECTANGLE, t1, t2, g_recHigh[r], g_recLow[r], InpBoxColor, STYLE_DASH);
         const double mid = 0.5 * (g_recHigh[r] + g_recLow[r]);
         DrawBox(PREFIX + "M" + id, OBJ_TREND, t1, t2, mid, mid, InpMidColor, STYLE_DOT);
        }
     }
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Create one box or line                                           |
//+------------------------------------------------------------------+
void DrawBox(const string name, const ENUM_OBJECT type, const datetime t1, const datetime t2,
             const double p1, const double p2, const color clr, const ENUM_LINE_STYLE style)
  {
   ObjectCreate(0, name, type, 0, t1, p1, t2, p2);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_STYLE, style);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, name, OBJPROP_BACK, false);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   if(type == OBJ_RECTANGLE)
      ObjectSetInteger(0, name, OBJPROP_FILL, false);
   else
      ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
  }

//+------------------------------------------------------------------+
//| Name of the chart period                                         |
//+------------------------------------------------------------------+
string PeriodText()
  {
   const int sec = PeriodSeconds();
   if(sec < 3600)
      return(StringFormat("M%d", sec / 60));
   return(StringFormat("H%d", sec / 3600));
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
//| One row of the table for a side                                  |
//+------------------------------------------------------------------+
string SideRow(const string label, const int s)
  {
   return(StringFormat("%-11s|%5d |%s |%s |%s |%s |%s", label, g_days,
                       PctText(g_pierced[s], g_days), PctText(g_sweep[s], g_pierced[s]),
                       PctText(g_failed[s], g_pierced[s]), PctText(g_held[s], g_pierced[s]),
                       PctText(g_midHit[s], g_midN[s])));
  }

//+------------------------------------------------------------------+
//| Minutes (lower end of a 15-minute bucket) that cover the share p |
//| of the days with a move                                          |
//+------------------------------------------------------------------+
int MinutesPercentile(const double p, const int total)
  {
   const int need = (int)MathCeil(p * total);
   int sum = 0;
   for(int b = 0; b <= MAX_BUCKETS; b++)
     {
      sum += g_minHist[b];
      if(sum >= need)
         return(b * 15);
     }
   return(MAX_BUCKETS * 15);
  }

//+------------------------------------------------------------------+
//| Text for the state of a side of today's range                    |
//+------------------------------------------------------------------+
string StateText(const int state)
  {
   switch(state)
     {
      case SIDE_SWEEP:
         return("swept");
      case SIDE_FAILED:
         return("failed break");
      case SIDE_HELD:
         return("held break");
      case SIDE_PENDING:
         return("beyond, checking");
      default:
         return("not touched");
     }
  }

//+------------------------------------------------------------------+
//| Statistics panel                                                 |
//+------------------------------------------------------------------+
void UpdatePanel(const int rates_total, const datetime &time[])
  {
   const int startHour = g_startSec / 3600;
   const int endHour = g_endSec / 3600;
   const int watchEndHour = g_watchEndSec / 3600;
   PanelLine(0, StringFormat("Session Sweep Tracker | %s %s | %d days | Asia %02d:00-%02d:00 | watch to %02d:00 | server time",
                             _Symbol, PeriodText(), g_days, startHour, endHour, watchEndHour));
   PanelLine(1, StringFormat("swept: wick beyond, close back inside | failed: closed beyond, back inside within %d closes | held: stays beyond",
                             g_confirm));
   PanelLine(2, StringFormat("days left out as incomplete: %d | both sides moved: %s | neither side moved: %s",
                             g_skipped, PctShort(g_bothPierced, g_days), PctShort(g_neither, g_days)));
   PanelLine(3, StringFormat("%-11s|%5s |%4s |%4s |%4s |%4s |%4s", "side", "days", "move", "swp", "fail", "held", "mid"));
   PanelLine(4, SideRow("Asian high", 0));
   PanelLine(5, SideRow("Asian low", 1));

//--- which side goes first, and how long it takes
   const int withMove = g_firstHigh + g_firstLow + g_firstSame;
   PanelLine(6, StringFormat("first move: high %s | low %s | same bar %s (of days with a move)",
                             PctShort(g_firstHigh, withMove), PctShort(g_firstLow, withMove), PctShort(g_firstSame, withMove)));
   if(withMove > 0)
      PanelLine(7, StringFormat("minutes from the start of the watch window to the first move: median %d | 90%% within %d",
                                MinutesPercentile(0.5, withMove), MinutesPercentile(0.9, withMove) + 15));
   else
      PanelLine(7, "minutes from the start of the watch window to the first move: no day yet");

//--- the day that is running now
   const int newestKey = DayKey(time[rates_total - 1]);
   if(newestKey != g_dayKey || g_asiaBars == 0)
      PanelLine(8, "today: waiting for the Asian session");
   else
      if(!g_asiaOver)
         PanelLine(8, StringFormat("today: Asian session running | range so far %s - %s", DoubleToString(g_asiaLow, _Digits),
                                   DoubleToString(g_asiaHigh, _Digits)));
      else
         if(!AsiaValid())
            PanelLine(8, "today: the Asian session is incomplete, the day is not counted");
         else
            PanelLine(8, StringFormat("today: Asia %s - %s (%.0f points) | high: %s | low: %s",
                                      DoubleToString(g_asiaLow, _Digits), DoubleToString(g_asiaHigh, _Digits),
                                      (g_asiaHigh - g_asiaLow) / _Point, StateText(g_sState[0]), StateText(g_sState[1])));

//--- one line that can be copied into a comment
   PanelLine(9, StringFormat("Compare symbols, post this line: %s %s | %d days | high: swept %s failed %s held %s | low: swept %s failed %s held %s",
                             _Symbol, PeriodText(), g_days,
                             PctShort(g_sweep[0], g_pierced[0]), PctShort(g_failed[0], g_pierced[0]), PctShort(g_held[0], g_pierced[0]),
                             PctShort(g_sweep[1], g_pierced[1]), PctShort(g_failed[1], g_pierced[1]), PctShort(g_held[1], g_pierced[1])));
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

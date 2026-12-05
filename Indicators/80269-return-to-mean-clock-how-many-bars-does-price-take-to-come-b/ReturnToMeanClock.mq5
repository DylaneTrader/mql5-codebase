//+------------------------------------------------------------------+
//|                                            ReturnToMeanClock.mq5 |
//|                                   Copyright 2026, OLUWASOMIDOTUN |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, OLUWASOMIDOTUN"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "How many bars does price take to come back to its moving average?"
#property description "The histogram shows the distance of the close from an EMA in ATR. Every time the"
#property description "distance first reaches a stretch level, the indicator follows the stretch until the"
#property description "close is back at the average, runs further, or the time is up, and keeps statistics."

//--- indicator window and plots
#property indicator_separate_window
#property indicator_buffers 3
#property indicator_plots   2

//--- plot 1: distance of the close from the EMA in ATR, gray when normal and white when stretched
#property indicator_label1  "Distance from EMA (ATR)"
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_color1  clrGray, clrWhite
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//--- plot 2: bars the current stretch has lasted (Data Window only)
#property indicator_label2  "Bars in stretch"
#property indicator_type2   DRAW_NONE

//--- level lines at the stretch levels and at zero (set in OnInit)
#property indicator_levelcolor clrGray
#property indicator_levelstyle STYLE_DOT

//--- object name prefix, every chart object of this program starts with it
#define PREFIX          "RM_"
//--- number of stretch levels
#define LEVELS          3
//--- longest outcome window the tables can hold
#define MAX_BARS        100
//--- most events that can wait for an outcome at the same time
#define PEND_MAX        256
//--- number of text lines in the panel
#define PANEL_LINES     7

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Mean and stretch"
input int    InpMaPeriod       = 50;           // EMA period of the mean (5-500)
input int    InpAtrPeriod      = 14;           // ATR period, the unit of distance (5-200)
input double InpLevel1         = 1.0;          // Stretch level 1 in ATR (0.25-10)
input double InpLevel2         = 2.0;          // Stretch level 2 in ATR (raised to be at least 0.25 above level 1)
input double InpLevel3         = 3.0;          // Stretch level 3 in ATR (raised to be at least 0.25 above level 2)

input group "Outcome of a stretch"
input int    InpMaxBars        = 30;           // Longest wait for an outcome in bars (5-100)
input double InpExtendAtr      = 1.0;          // The stretch has run further when it is this many ATR beyond its level (0.25-5)

input group "Statistics"
input int    InpHistoryBars    = 50000;        // Newest bars analysed when the indicator loads (0 = all)
input int    InpMinCases       = 30;           // Fewest events before a row shows percentages (5-1000)

input group "Display"
input bool   InpShowPanel      = true;         // Show the statistics panel
input color  InpColorNormal    = clrGray;      // Histogram color inside the first level
input color  InpColorStretch   = clrWhite;     // Histogram color beyond the first level
input color  InpTextColor      = clrSilver;    // Panel text color
input int    InpFontSize       = 8;            // Panel font size
input int    InpPanelX         = 8;            // Panel X offset in pixels
input int    InpPanelY         = 14;           // Panel Y offset in pixels

//+------------------------------------------------------------------+
//| Buffers and globals                                              |
//+------------------------------------------------------------------+
double   DistBuf[];                 // plot 1: distance from the EMA in ATR
double   ColorBuf[];                // plot 1: color index, 0 normal, 1 stretched
double   AgeBuf[];                  // plot 2: bars in the current stretch

//--- validated copies of the inputs
int      g_maPeriod = 50;
int      g_atrPeriod = 14;
double   g_lv[LEVELS];              // stretch levels in ATR, rising
int      g_maxBars = 30;
double   g_extend = 1.0;
int      g_history = 50000;
int      g_minCases = 30;
int      g_warm = 100;              // closed bars before the first distance (2 x the longer period)
double   g_alpha = 0.0;             // EMA smoothing factor

//--- running EMA and Wilder ATR over the closed bars
int      g_cnt = 0;                 // closed bars analysed so far
double   g_ema = 0.0;
double   g_atr = 0.0;
double   g_atrSum = 0.0;            // sum of the true ranges while the ATR is built
double   g_prevClose = 0.0;         // close of the last closed bar

//--- the stretch as seen at the last closed bar
bool     g_lastValid = false;       // is there a usable distance at the last closed bar
double   g_lastD = 0.0;             // distance at the last closed bar
double   g_prevAbs = 0.0;           // |distance| of the bar before it
bool     g_prevValid = false;
int      g_age = 0;                 // bars the stretch beyond level 1 has lasted
int      g_ageSide = 0;             // side of that stretch, +1 above the EMA, -1 below

//--- stretches that wait for an outcome
int      g_pLevel[PEND_MAX];        // level index of the event
int      g_pSide[PEND_MAX];         // +1 stretched above the EMA, -1 below
int      g_pStart[PEND_MAX];        // bar of the event
int      g_pCount = 0;

//--- tables of the resolved events, one row per level
int      g_n[LEVELS];               // resolved events
int      g_ret[LEVELS];             // came back to the EMA
int      g_ext[LEVELS];             // ran further first
int      g_none[LEVELS];            // neither within the wait
int      g_hist[LEVELS * (MAX_BARS + 1)]; // bars to return, [level * (MAX_BARS + 1) + bars]

//--- state of the bar sequence
int      g_added = 0;               // bars before this index are closed and processed
int      g_firstBar = 0;            // first bar that is analysed
string   g_panelText[PANEL_LINES];  // text of every panel line

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- validated copies of the inputs, the levels must rise from one to the next
   g_maPeriod = MathMax(5, MathMin(500, InpMaPeriod));
   g_atrPeriod = MathMax(5, MathMin(200, InpAtrPeriod));
   g_lv[0] = MathMax(0.25, MathMin(10.0, InpLevel1));
   g_lv[1] = MathMax(MathMax(0.25, MathMin(10.0, InpLevel2)), g_lv[0] + 0.25);
   g_lv[2] = MathMax(MathMax(0.25, MathMin(10.0, InpLevel3)), g_lv[1] + 0.25);
   g_maxBars = MathMax(5, MathMin(MAX_BARS, InpMaxBars));
   g_extend = MathMax(0.25, MathMin(5.0, InpExtendAtr));
   g_history = MathMax(0, InpHistoryBars);
   g_minCases = MathMax(5, MathMin(1000, InpMinCases));
   g_warm = 2 * MathMax(g_maPeriod, g_atrPeriod);
   g_alpha = 2.0 / (g_maPeriod + 1.0);

//--- indicator buffers
   if(!SetIndexBuffer(0, DistBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(1, ColorBuf, INDICATOR_COLOR_INDEX) ||
      !SetIndexBuffer(2, AgeBuf, INDICATOR_DATA))
     {
      Print("ReturnToMeanClock: SetIndexBuffer failed, error ", GetLastError());
      return(INIT_FAILED);
     }

//--- no value means EMPTY_VALUE, and the colors follow the inputs
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetInteger(0, PLOT_COLOR_INDEXES, 2);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 0, InpColorNormal);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 1, InpColorStretch);

//--- level lines: zero and the three stretch levels on both sides
   IndicatorSetInteger(INDICATOR_LEVELS, 2 * LEVELS + 1);
   for(int k = 0; k < LEVELS; k++)
     {
      IndicatorSetDouble(INDICATOR_LEVELVALUE, k, -g_lv[LEVELS - 1 - k]);
      IndicatorSetDouble(INDICATOR_LEVELVALUE, LEVELS + 1 + k, g_lv[k]);
     }
   IndicatorSetDouble(INDICATOR_LEVELVALUE, LEVELS, 0.0);

   IndicatorSetString(INDICATOR_SHORTNAME, StringFormat("Return to Mean(%d,%d)", g_maPeriod, g_atrPeriod));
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
         ProcessClosedBar(i, high, low, close);
         g_added = i + 1;
        }
      else
         ShowFormingBar(i, high, low, close);
     }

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
   g_ema = 0.0;
   g_atr = 0.0;
   g_atrSum = 0.0;
   g_prevClose = 0.0;
   g_lastValid = false;
   g_lastD = 0.0;
   g_prevAbs = 0.0;
   g_prevValid = false;
   g_age = 0;
   g_ageSide = 0;
   g_pCount = 0;
   for(int k = 0; k < LEVELS; k++)
     {
      g_n[k] = 0;
      g_ret[k] = 0;
      g_ext[k] = 0;
      g_none[k] = 0;
     }
   ArrayInitialize(g_hist, 0);
   g_added = 0;
   g_firstBar = 0;
   for(int k = 0; k < PANEL_LINES; k++)
      g_panelText[k] = "";
  }

//+------------------------------------------------------------------+
//| Empty all plots of one bar                                       |
//+------------------------------------------------------------------+
void ClearBar(const int i)
  {
   DistBuf[i] = EMPTY_VALUE;
   ColorBuf[i] = 0;
   AgeBuf[i] = EMPTY_VALUE;
  }

//+------------------------------------------------------------------+
//| A closed bar: update the EMA and the ATR, settle the stretches   |
//| that are waiting, start new ones and write the plots             |
//+------------------------------------------------------------------+
void ProcessClosedBar(const int i, const double &high[], const double &low[], const double &close[])
  {
//--- true range, the first analysed bar has no previous close
   double tr = high[i] - low[i];
   if(g_cnt > 0)
      tr = MathMax(high[i], g_prevClose) - MathMin(low[i], g_prevClose);

//--- EMA of the close, seeded with the first close
   if(g_cnt == 0)
      g_ema = close[i];
   else
      g_ema += g_alpha * (close[i] - g_ema);

//--- Wilder ATR, seeded with the average of the first true ranges
   g_cnt++;
   if(g_cnt <= g_atrPeriod)
     {
      g_atrSum += tr;
      if(g_cnt == g_atrPeriod)
         g_atr = g_atrSum / g_atrPeriod;
     }
   else
      g_atr = (g_atr * (g_atrPeriod - 1) + tr) / g_atrPeriod;
   g_prevClose = close[i];

//--- distance of the close from the EMA in ATR, once the EMA and the ATR have settled
   const bool valid = (g_cnt > g_warm && g_atr > 1.0e-12);
   const double d = valid ? (close[i] - g_ema) / g_atr : 0.0;

//--- stretches that started before this bar get their outcome first
   SettlePending(i, valid, d);

//--- new stretches: the distance reaches a level for the first time since it was below it
   if(valid && g_prevValid)
     {
      const double ad = MathAbs(d);
      for(int k = 0; k < LEVELS; k++)
         if(ad >= g_lv[k] && g_prevAbs < g_lv[k] && g_pCount < PEND_MAX)
           {
            g_pLevel[g_pCount] = k;
            g_pSide[g_pCount] = (d > 0.0) ? 1 : -1;
            g_pStart[g_pCount] = i;
            g_pCount++;
           }
     }

//--- how long the stretch beyond level 1 has lasted on the same side
   if(valid && MathAbs(d) >= g_lv[0])
     {
      const int side = (d > 0.0) ? 1 : -1;
      g_age = (g_age > 0 && g_ageSide == side) ? g_age + 1 : 1;
      g_ageSide = side;
     }
   else
     {
      g_age = 0;
      g_ageSide = 0;
     }

   g_prevValid = valid;
   g_prevAbs = MathAbs(d);
   g_lastValid = valid;
   g_lastD = d;

//--- plots
   if(valid)
     {
      DistBuf[i] = d;
      ColorBuf[i] = (MathAbs(d) >= g_lv[0]) ? 1 : 0;
      AgeBuf[i] = g_age;
     }
  }

//+------------------------------------------------------------------+
//| Give every waiting stretch its outcome if bar i decides it       |
//| back at the EMA (close on the other side or on it): RETURN       |
//| level + extend ATR beyond the EMA (close): EXTEND                |
//| the wait is over without either: NONE                            |
//+------------------------------------------------------------------+
void SettlePending(const int i, const bool valid, const double d)
  {
   int kept = 0;
   for(int p = 0; p < g_pCount; p++)
     {
      const int k = g_pLevel[p];
      const int waited = i - g_pStart[p];
      const double x = g_pSide[p] * d;
      bool done = true;
      if(valid && x <= 0.0)
        {
         g_ret[k]++;
         g_hist[k * (MAX_BARS + 1) + waited]++;
        }
      else
         if(valid && x >= g_lv[k] + g_extend)
            g_ext[k]++;
         else
            if(waited >= g_maxBars)
               g_none[k]++;
            else
               done = false;
      if(done)
        {
         g_n[k]++;
         continue;
        }
      //--- still waiting: keep it, the order of the list does not matter
      g_pLevel[kept] = g_pLevel[p];
      g_pSide[kept] = g_pSide[p];
      g_pStart[kept] = g_pStart[p];
      kept++;
     }
   g_pCount = kept;
  }

//+------------------------------------------------------------------+
//| The newest bar is still forming: show its distance from the      |
//| closed-bar state, without changing any of that state             |
//+------------------------------------------------------------------+
void ShowFormingBar(const int i, const double &high[], const double &low[], const double &close[])
  {
   if(g_cnt < g_warm || g_added != i)
      return;
   const double ema = g_ema + g_alpha * (close[i] - g_ema);
   const double tr = MathMax(high[i], g_prevClose) - MathMin(low[i], g_prevClose);
   const double atr = (g_atr * (g_atrPeriod - 1) + tr) / g_atrPeriod;
   if(atr <= 1.0e-12)
      return;
   const double d = (close[i] - ema) / atr;
   DistBuf[i] = d;
   ColorBuf[i] = (MathAbs(d) >= g_lv[0]) ? 1 : 0;
  }

//+------------------------------------------------------------------+
//| Bars after which a share of the returned events had returned     |
//| (share = num / den), 0 if there is no such number                |
//+------------------------------------------------------------------+
int ReturnQuantile(const int k, const int num, const int den)
  {
   if(g_ret[k] <= 0)
      return(0);
   int cum = 0;
   for(int b = 1; b <= g_maxBars; b++)
     {
      cum += g_hist[k * (MAX_BARS + 1) + b];
      if(cum * den >= num * g_ret[k])
         return(b);
     }
   return(0);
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
//| Percentage text, or "--" when there are too few events           |
//+------------------------------------------------------------------+
string PctShort(const int part, const int total)
  {
   if(total < g_minCases || total <= 0)
      return("--");
   return(StringFormat("%.0f%%", 100.0 * part / total));
  }

//+------------------------------------------------------------------+
//| Bars text of a row (median or 80th percentile), or "--"          |
//+------------------------------------------------------------------+
string BarsText(const int k, const int num, const int den)
  {
   if(g_ret[k] < MathMax(5, g_minCases / 2))
      return("--");
   return(IntegerToString(ReturnQuantile(k, num, den)));
  }

//+------------------------------------------------------------------+
//| Statistics panel                                                 |
//+------------------------------------------------------------------+
void UpdatePanel()
  {
   const int analysed = MathMax(0, g_cnt);
   PanelLine(0, StringFormat("Return-to-Mean Clock | %s %s | %d bars | EMA %d, ATR %d | return: close back at the EMA | further: %.1f ATR more | wait: %d bars",
                             _Symbol, PeriodText(), analysed, g_maPeriod, g_atrPeriod, g_extend, g_maxBars));
   PanelLine(1, StringFormat("%-8s|%5s |%7s |%7s |%7s |%7s |%5s", "stretch", "n", "return", "further", "none", "median", "p80"));
   for(int k = 0; k < LEVELS; k++)
      PanelLine(2 + k, StringFormat("%-8s|%5d |%7s |%7s |%7s |%7s |%5s", StringFormat("%.1f ATR", g_lv[k]), g_n[k],
                                    PctShort(g_ret[k], g_n[k]), PctShort(g_ext[k], g_n[k]), PctShort(g_none[k], g_n[k]),
                                    BarsText(k, 1, 2), BarsText(k, 4, 5)));

//--- the stretch that is on now, from the closed bars
   if(g_cnt <= g_warm)
      PanelLine(5, StringFormat("now: warming up, %d of %d bars", g_cnt, g_warm + 1));
   else
      if(!g_lastValid)
         PanelLine(5, "now: no usable ATR");
      else
        {
         int row = -1;
         for(int k = 0; k < LEVELS; k++)
            if(MathAbs(g_lastD) >= g_lv[k])
               row = k;
         if(row < 0)
            PanelLine(5, StringFormat("now: no stretch | distance %+.2f ATR (first level %.1f ATR)", g_lastD, g_lv[0]));
         else
            PanelLine(5, StringFormat("now: %.2f ATR %s the EMA for %d bars | %.1f ATR row: back at the EMA %s, median %s bars, further %s",
                                      MathAbs(g_lastD), (g_lastD > 0.0) ? "above" : "below", g_age, g_lv[row],
                                      PctShort(g_ret[row], g_n[row]), BarsText(row, 1, 2), PctShort(g_ext[row], g_n[row])));
        }

//--- one line that can be copied into a comment
   string line = StringFormat("Compare symbols, post this line: %s %s | %d bars | EMA %d | back at the EMA within %d bars:",
                              _Symbol, PeriodText(), analysed, g_maPeriod, g_maxBars);
   for(int k = 0; k < LEVELS; k++)
      line += StringFormat(" %.1f ATR %s (median %s)%s", g_lv[k], PctShort(g_ret[k], g_n[k]), BarsText(k, 1, 2),
                           (k < LEVELS - 1) ? " |" : "");
   PanelLine(6, line);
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

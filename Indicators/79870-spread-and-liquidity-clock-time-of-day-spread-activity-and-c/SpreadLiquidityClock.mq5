//+------------------------------------------------------------------+
//|                                        SpreadLiquidityClock.mq5 |
//|                                   Copyright 2026, OLUWASOMIDOTUN |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, OLUWASOMIDOTUN"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Builds a time-of-day profile of the spread, the tick activity and the"
#property description "spread-to-range cost from your broker's own history. Cheap and expensive"
#property description "time slots are marked and the panel ranks the current spread against its slot."

//--- indicator window and plots
#property indicator_separate_window
#property indicator_buffers 7
#property indicator_plots   6

//--- plot 1: typical spread of the time slot of each bar, color = cheap / normal / expensive
#property indicator_label1  "Typical spread (points)"
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_color1  clrDimGray,clrDarkGray,clrWhite
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//--- plot 2: the spread recorded in the bar
#property indicator_label2  "Bar spread (points)"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrSilver
#property indicator_style2  STYLE_DOT
#property indicator_width2  1

//--- plot 3: bars inside the rollover window
#property indicator_label3  "Rollover window"
#property indicator_type3   DRAW_ARROW
#property indicator_color3  clrWhite
#property indicator_width3  1

//--- plots 4 to 6: Data Window only
#property indicator_label4  "Typical spread / range (%)"
#property indicator_type4   DRAW_NONE
#property indicator_label5  "Typical tick volume"
#property indicator_type5   DRAW_NONE
#property indicator_label6  "Spread rank in slot (%)"
#property indicator_type6   DRAW_NONE

//--- object name prefix, every chart object of this program starts with it
#define PREFIX          "SC_"
//--- number of text lines in the panel
#define PANEL_LINES     9
//--- number of histogram bins: values 0-127 have one bin each, larger values 16 bins per octave
#define NBINS           448
//--- most time slots per day (5-minute slots) and most profile sets (one per weekday)
#define MAX_SLOTS       288
#define MAX_SETS        7
//--- fewest valid slots needed to rank a slot against the others
#define MIN_RANK_SLOTS  8

//+------------------------------------------------------------------+
//| Enumerations                                                     |
//+------------------------------------------------------------------+
//--- class of a time slot, also the color index of the histogram
enum ENUM_SLOT_CLASS
  {
   CLASS_CHEAP     = 0,  // typical spread in the cheapest part of the day
   CLASS_NORMAL    = 1,  // in between, or not enough samples yet
   CLASS_EXPENSIVE = 2   // typical spread in the most expensive part of the day
  };

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Profile"
input int    InpSlotMinutes     = 30;          // Length of a time slot in minutes (5-240, raised to the bar length)
input bool   InpWeekdaySplit    = false;       // Keep a separate profile for each weekday
input int    InpMinSamples      = 20;          // Bars a slot needs before its values are used (5-500)
input int    InpHistoryBars     = 20000;       // Newest bars used when the indicator loads (0 = all)
input int    InpCutoffPercent   = 25;          // Share of slots called cheap and of slots called expensive (5-45)

input group "Rollover"
input int    InpRolloverHour    = 0;           // Server hour at which the daily rollover starts (-1 = off)
input int    InpRolloverMinutes = 60;          // Length of the rollover window in minutes (1-720)

input group "Display"
input bool   InpShowPanel       = true;        // Show the statistics panel
input color  InpCheapColor      = clrDimGray;  // Histogram color of cheap slots
input color  InpNormalColor     = clrDarkGray; // Histogram color of normal slots
input color  InpExpensiveColor  = clrWhite;    // Histogram color of expensive slots
input color  InpActualColor     = clrSilver;   // Color of the bar spread line
input color  InpTextColor       = clrSilver;   // Panel text color
input int    InpFontSize        = 8;           // Panel font size
input int    InpPanelX          = 8;           // Panel X offset in pixels
input int    InpPanelY          = 14;          // Panel Y offset in pixels

//+------------------------------------------------------------------+
//| Buffers and globals                                              |
//+------------------------------------------------------------------+
double   TypBuf[];                  // plot 1: typical spread of the slot
double   ClsBuf[];                  // plot 1: color index
double   ActBuf[];                  // plot 2: spread of the bar
double   RollBuf[];                 // plot 3: rollover marker
double   CostBuf[];                 // plot 4: typical spread / typical range in percent
double   TvBuf[];                   // plot 5: typical tick volume
double   RankBuf[];                 // plot 6: rank of the bar spread inside its slot, percent

//--- histograms, flat arrays indexed (set * slots + slot) * NBINS + bin
int      g_hSp[];                   // spread, bars with a usable spread only
int      g_hRg[];                   // range of the bar in points
int      g_hTv[];                   // tick volume
int      g_nSp[];                   // number of spread samples per slot
int      g_nRg[];                   // number of range and tick volume samples per slot
double   g_medSp[];                 // cached median spread per slot
double   g_medRg[];                 // cached median range per slot
double   g_medTv[];                 // cached median tick volume per slot
//--- histograms of the whole day, one per set, indexed set * NBINS + bin
int      g_allSp[];
int      g_allRg[];
int      g_nAllSp[];                // spread samples per set
int      g_nAllRg[];                // range samples per set
double   g_binLow[NBINS];           // lower edge of every bin

bool     g_ok = true;               // false when the timeframe is not intraday
int      g_slotMin = 30;            // validated slot length
int      g_slots = 48;              // slots per day
int      g_sets = 1;                // profile sets
int      g_minSamples = 20;
int      g_history = 20000;
int      g_cutoff = 25;
int      g_rollStart = -1;          // rollover start in minutes of the day, -1 = off
int      g_rollLen = 60;
int      g_added = 0;               // bars before this index are in the histograms
int      g_firstBar = 0;            // first bar that is evaluated
long     g_lastDay = -1;            // day number of the last bar added
int      g_days = 0;                // days seen in the histograms
int      g_bars = 0;                // bars added
int      g_usable = 0;              // bars added with a usable spread
string   g_panelText[PANEL_LINES];  // text of every panel line

//--- facts about the newest bar, used by the panel
int      g_lastSet = 0;
int      g_lastSlot = 0;
int      g_lastSpread = 0;
int      g_lastClass = CLASS_NORMAL;
double   g_lastTyp = 0.0;
double   g_lastRank = -1.0;
int      g_closedTv = 0;            // tick volume of the newest closed bar
double   g_closedTypTv = 0.0;       // typical tick volume of its slot when it was evaluated
int      g_closedSlot = 0;

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- the profile needs bars shorter than one day
   g_ok = (PeriodSeconds() < 86400);

//--- validated copies of the inputs
   const int barMin = MathMax(1, PeriodSeconds() / 60);
   g_slotMin = MathMax(5, MathMax(MathMin(240, InpSlotMinutes), barMin));
   while(g_slotMin < 1440 && (1440 % g_slotMin) != 0)
      g_slotMin++;
   g_slots = 1440 / g_slotMin;
   g_sets = InpWeekdaySplit ? MAX_SETS : 1;
   g_minSamples = MathMax(5, MathMin(500, InpMinSamples));
   g_history = MathMax(0, InpHistoryBars);
   g_cutoff = MathMax(5, MathMin(45, InpCutoffPercent));
   g_rollStart = (InpRolloverHour >= 0 && InpRolloverHour <= 23) ? InpRolloverHour * 60 : -1;
   g_rollLen = MathMax(1, MathMin(720, InpRolloverMinutes));

//--- lower edge of every bin
   for(int b = 0; b < NBINS; b++)
      g_binLow[b] = (b < 128) ? (double)b : 128.0 * MathPow(2.0, (b - 128) / 16.0);

//--- histogram memory: set * slots * bins integers per histogram
   const int cells = g_sets * g_slots;
   if(ArrayResize(g_hSp, cells * NBINS) < 0 || ArrayResize(g_hRg, cells * NBINS) < 0 ||
      ArrayResize(g_hTv, cells * NBINS) < 0 || ArrayResize(g_nSp, cells) < 0 ||
      ArrayResize(g_nRg, cells) < 0 || ArrayResize(g_medSp, cells) < 0 ||
      ArrayResize(g_medRg, cells) < 0 || ArrayResize(g_medTv, cells) < 0 ||
      ArrayResize(g_allSp, g_sets * NBINS) < 0 || ArrayResize(g_allRg, g_sets * NBINS) < 0 ||
      ArrayResize(g_nAllSp, g_sets) < 0 || ArrayResize(g_nAllRg, g_sets) < 0)
     {
      Print("SpreadLiquidityClock: not enough memory for the histograms");
      return(INIT_FAILED);
     }

//--- indicator buffers
   if(!SetIndexBuffer(0, TypBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(1, ClsBuf, INDICATOR_COLOR_INDEX) ||
      !SetIndexBuffer(2, ActBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(3, RollBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(4, CostBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(5, TvBuf, INDICATOR_DATA) ||
      !SetIndexBuffer(6, RankBuf, INDICATOR_DATA))
     {
      Print("SpreadLiquidityClock: SetIndexBuffer failed, error ", GetLastError());
      return(INIT_FAILED);
     }

//--- empty values: 0 means "nothing to draw" for spreads and volumes, -1 means "no value" for markers and percentages
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, 0.0);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, 0.0);
   PlotIndexSetDouble(2, PLOT_EMPTY_VALUE, -1.0);
   PlotIndexSetDouble(3, PLOT_EMPTY_VALUE, -1.0);
   PlotIndexSetDouble(4, PLOT_EMPTY_VALUE, 0.0);
   PlotIndexSetDouble(5, PLOT_EMPTY_VALUE, -1.0);

//--- colors follow the inputs
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, CLASS_CHEAP, InpCheapColor);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, CLASS_NORMAL, InpNormalColor);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, CLASS_EXPENSIVE, InpExpensiveColor);
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, InpActualColor);
   PlotIndexSetInteger(2, PLOT_ARROW, 159);

//--- one dotted level: the median spread over the whole day, updated while the indicator runs
   IndicatorSetInteger(INDICATOR_LEVELS, 1);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 0, 0.0);
   IndicatorSetInteger(INDICATOR_LEVELCOLOR, 0, clrDimGray);
   IndicatorSetInteger(INDICATOR_LEVELSTYLE, 0, STYLE_DOT);

   IndicatorSetString(INDICATOR_SHORTNAME, StringFormat("Spread Clock(%d min%s)", g_slotMin,
                      InpWeekdaySplit ? ", weekdays" : ""));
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
//--- daily and longer bars have no time of day
   if(!g_ok)
     {
      if(InpShowPanel)
         PanelLine(0, "Spread Clock needs an intraday timeframe (shorter than D1)");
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

//--- only new bars and the bar that was still forming are processed
   for(int i = start; i < rates_total; i++)
     {
      if(i < g_firstBar)
        {
         ClearBars(i);
         continue;
        }
      const int sp = (int)spread[i];
      const int tv = (int)tick_volume[i];
      const int rg = (int)MathRound((high[i] - low[i]) / _Point);
      const bool closed = (i < rates_total - 1);

      //--- the bar is judged against the profile of the bars before it
      Evaluate(i, time[i], sp, tv, closed);

      //--- a bar enters the profile only once it is closed, so it is counted exactly once
      if(closed && i >= g_added)
        {
         AddBar(time[i], sp, tv, rg);
         g_added = i + 1;
        }
     }

   UpdateLevel();
   if(InpShowPanel)
      UpdatePanel(rates_total);
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Forget the profile and remove the panel                          |
//+------------------------------------------------------------------+
void ResetState()
  {
   ArrayInitialize(g_hSp, 0);
   ArrayInitialize(g_hRg, 0);
   ArrayInitialize(g_hTv, 0);
   ArrayInitialize(g_nSp, 0);
   ArrayInitialize(g_nRg, 0);
   ArrayInitialize(g_medSp, 0.0);
   ArrayInitialize(g_medRg, 0.0);
   ArrayInitialize(g_medTv, 0.0);
   ArrayInitialize(g_allSp, 0);
   ArrayInitialize(g_allRg, 0);
   ArrayInitialize(g_nAllSp, 0);
   ArrayInitialize(g_nAllRg, 0);
   g_added = 0;
   g_firstBar = 0;
   g_lastDay = -1;
   g_days = 0;
   g_bars = 0;
   g_usable = 0;
   g_lastSet = 0;
   g_lastSlot = 0;
   g_lastSpread = 0;
   g_lastClass = CLASS_NORMAL;
   g_lastTyp = 0.0;
   g_lastRank = -1.0;
   g_closedTv = 0;
   g_closedTypTv = 0.0;
   g_closedSlot = 0;
   for(int p = 0; p < PANEL_LINES; p++)
      g_panelText[p] = "";
   ObjectsDeleteAll(0, PREFIX);
  }

//+------------------------------------------------------------------+
//| Empty the buffers of a bar that is not analysed                  |
//+------------------------------------------------------------------+
void ClearBars(const int i)
  {
   TypBuf[i]  = 0.0;
   ClsBuf[i]  = CLASS_NORMAL;
   ActBuf[i]  = 0.0;
   RollBuf[i] = -1.0;
   CostBuf[i] = -1.0;
   TvBuf[i]   = 0.0;
   RankBuf[i] = -1.0;
  }

//+------------------------------------------------------------------+
//| Bin of a value: exact up to 127, then 16 bins per octave         |
//+------------------------------------------------------------------+
int BinOf(const int v)
  {
   if(v < 128)
      return(MathMax(v, 0));
//--- start from the logarithm and correct against the edge table, so the result never depends on rounding
   int b = 128 + (int)MathFloor(16.0 * MathLog(v / 128.0) / MathLog(2.0));
   b = MathMax(128, MathMin(NBINS - 1, b));
   while(b + 1 < NBINS && v >= g_binLow[b + 1])
      b++;
   while(b > 128 && v < g_binLow[b])
      b--;
   return(b);
  }

//+------------------------------------------------------------------+
//| Lower median of a histogram: value at position (n + 1) / 2      |
//+------------------------------------------------------------------+
double MedianOf(const int &h[], const int base, const int n)
  {
   if(n <= 0)
      return(0.0);
   const int need = (n + 1) / 2;
   int cum = 0;
   for(int b = 0; b < NBINS; b++)
     {
      cum += h[base + b];
      if(cum >= need)
         return(g_binLow[b]);
     }
   return(g_binLow[NBINS - 1]);
  }

//+------------------------------------------------------------------+
//| Rank of a value inside a histogram, percent (ties count half)    |
//+------------------------------------------------------------------+
double RankOf(const int &h[], const int base, const int n, const int v)
  {
   const int b = BinOf(v);
   int less = 0;
   for(int k = 0; k < b; k++)
      less += h[base + k];
   return(100.0 * (less + 0.5 * h[base + b]) / n);
  }

//+------------------------------------------------------------------+
//| Slot and profile set of a time                                   |
//+------------------------------------------------------------------+
int SlotOf(const datetime t)
  {
   return((int)((t % 86400) / 60) / g_slotMin);
  }

int SetOf(const datetime t)
  {
   if(g_sets == 1)
      return(0);
//--- 1970-01-01 was a Thursday, day 0 of the week is Sunday
   return((int)(((long)t / 86400 + 4) % 7));
  }

//+------------------------------------------------------------------+
//| Is the time inside the rollover window?                          |
//+------------------------------------------------------------------+
bool InRollover(const datetime t)
  {
   if(g_rollStart < 0)
      return(false);
   const int minute = (int)((t % 86400) / 60);
   return(((minute - g_rollStart + 1440) % 1440) < g_rollLen);
  }

//+------------------------------------------------------------------+
//| Add a closed bar to the histograms of its slot                   |
//+------------------------------------------------------------------+
void AddBar(const datetime t, const int sp, const int tv, const int rg)
  {
   const int set  = SetOf(t);
   const int cell = set * g_slots + SlotOf(t);
   const int base = cell * NBINS;

//--- range and tick volume are always available
   g_hRg[base + BinOf(rg)]++;
   g_hTv[base + BinOf(tv)]++;
   g_nRg[cell]++;
   g_allRg[set * NBINS + BinOf(rg)]++;
   g_nAllRg[set]++;
   g_medRg[cell] = MedianOf(g_hRg, base, g_nRg[cell]);
   g_medTv[cell] = MedianOf(g_hTv, base, g_nRg[cell]);

//--- a spread of 0 means the history has no spread for the bar
   if(sp > 0)
     {
      g_hSp[base + BinOf(sp)]++;
      g_nSp[cell]++;
      g_allSp[set * NBINS + BinOf(sp)]++;
      g_nAllSp[set]++;
      g_medSp[cell] = MedianOf(g_hSp, base, g_nSp[cell]);
      g_usable++;
     }
   g_bars++;
   const long day = (long)t / 86400;
   if(day != g_lastDay)
     {
      g_lastDay = day;
      g_days++;
     }
  }

//+------------------------------------------------------------------+
//| Judge a bar against the profile and write its buffers            |
//+------------------------------------------------------------------+
void Evaluate(const int i, const datetime t, const int sp, const int tv, const bool closed)
  {
   const int set  = SetOf(t);
   const int slot = SlotOf(t);
   const int cell = set * g_slots + slot;
   const int base = cell * NBINS;
   const bool spOk = (g_nSp[cell] >= g_minSamples);
   const bool rgOk = (g_nRg[cell] >= g_minSamples);

   const double typ = spOk ? g_medSp[cell] : 0.0;
   TypBuf[i]  = typ;
   ActBuf[i]  = (sp > 0) ? sp : 0.0;
   TvBuf[i]   = rgOk ? g_medTv[cell] : 0.0;
   CostBuf[i] = (spOk && rgOk && g_medRg[cell] > 0.0) ? 100.0 * g_medSp[cell] / g_medRg[cell] : -1.0;
   RankBuf[i] = (spOk && sp > 0) ? RankOf(g_hSp, base, g_nSp[cell], sp) : -1.0;

//--- marker sits on the bar spread, or on the typical spread when the bar has none
   RollBuf[i] = -1.0;
   if(InRollover(t))
     {
      const double at = (sp > 0) ? (double)sp : typ;
      RollBuf[i] = (at > 0.0) ? at : -1.0;
     }

//--- class: where the slot stands among all valid slots of the set, ties count half
   int cls = CLASS_NORMAL;
   if(spOk)
     {
      int n = 0;
      int less = 0;
      int equal = 0;
      const int first = set * g_slots;
      for(int s = 0; s < g_slots; s++)
        {
         if(g_nSp[first + s] < g_minSamples)
            continue;
         n++;
         if(g_medSp[first + s] < typ)
            less++;
         else
            if(g_medSp[first + s] == typ)
               equal++;
        }
      if(n >= MIN_RANK_SLOTS)
        {
         const double r = (less + 0.5 * equal) / n;
         if(r <= g_cutoff / 100.0)
            cls = CLASS_CHEAP;
         else
            if(r >= 1.0 - g_cutoff / 100.0)
               cls = CLASS_EXPENSIVE;
        }
     }
   ClsBuf[i] = cls;

//--- facts for the panel: the newest bar, and the newest closed bar for the activity
   g_lastSet = set;
   g_lastSlot = slot;
   g_lastSpread = sp;
   g_lastClass = cls;
   g_lastTyp = typ;
   g_lastRank = RankBuf[i];
   if(closed)
     {
      g_closedTv = tv;
      g_closedTypTv = TvBuf[i];
      g_closedSlot = slot;
     }
  }

//+------------------------------------------------------------------+
//| Keep the dotted level on the median spread of the whole day      |
//+------------------------------------------------------------------+
void UpdateLevel()
  {
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 0, MedianOf(g_allSp, g_lastSet * NBINS, g_nAllSp[g_lastSet]));
  }

//+------------------------------------------------------------------+
//| Text helpers                                                     |
//+------------------------------------------------------------------+
string SlotText(const int slot)
  {
   const int minute = slot * g_slotMin;
   return(StringFormat("%02d:%02d", minute / 60, minute % 60));
  }

string ClassText(const int cls)
  {
   if(cls == CLASS_CHEAP)
      return("cheap");
   return((cls == CLASS_EXPENSIVE) ? "expensive" : "normal");
  }

string WeekdayText(const int set)
  {
   const string names[7] = {"Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"};
   return(names[set % 7]);
  }

//--- value used to order the slots: typical spread, or typical spread / typical range; -1 if not valid
double SlotMetric(const int cell, const bool cost)
  {
   if(g_nSp[cell] < g_minSamples)
      return(-1.0);
   if(!cost)
      return(g_medSp[cell]);
   if(g_nRg[cell] < g_minSamples || g_medRg[cell] <= 0.0)
      return(-1.0);
   return(100.0 * g_medSp[cell] / g_medRg[cell]);
  }

//--- the three lowest (or highest) slots of the set as text
string ListSlots(const int set, const bool cost, const bool lowest)
  {
   bool used[MAX_SLOTS];
   ArrayInitialize(used, false);
   string text = "";
   for(int pick = 0; pick < 3; pick++)
     {
      int    best = -1;
      double bestValue = 0.0;
      for(int s = 0; s < g_slots; s++)
        {
         if(used[s])
            continue;
         const double m = SlotMetric(set * g_slots + s, cost);
         if(m < 0.0)
            continue;
         if(best < 0 || (lowest ? m < bestValue : m > bestValue))
           {
            best = s;
            bestValue = m;
           }
        }
      if(best < 0)
         break;
      used[best] = true;
      text += ((pick > 0) ? " | " : "") + SlotText(best) + " " +
              (cost ? StringFormat("%.0f%%", bestValue) : StringFormat("%.0f", bestValue));
     }
   return((StringLen(text) > 0) ? text : "n/a");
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
   const int set = g_lastSet;
   const int n   = g_nAllSp[set];
   const double usable = (g_bars > 0) ? 100.0 * g_usable / g_bars : 0.0;

   PanelLine(0, StringFormat("Spread Clock | %s %s | slot %d min | %s | server time", _Symbol, PeriodText(),
                             g_slotMin, InpWeekdaySplit ? WeekdayText(set) + " profile" : "all weekdays"));
   PanelLine(1, StringFormat("profile: %d days, %d bars | spread in %.0f%% of bars%s", g_days, g_bars, usable,
                             (g_bars > 0 && usable < 50.0) ? " | LOW" : ""));

//--- the whole-day medians the slots are compared with
   const double medSp = MedianOf(g_allSp, set * NBINS, n);
   const double medRg = MedianOf(g_allRg, set * NBINS, g_nAllRg[set]);
   if(n > 0 && medRg > 0.0)
      PanelLine(2, StringFormat("all day: spread %.0f | range %.0f | cost/range %.0f%%", medSp, medRg,
                                100.0 * medSp / medRg));
   else
      PanelLine(2, "all day: collecting data ...");

   PanelLine(3, "cheapest   " + ListSlots(set, false, true));
   PanelLine(4, "expensive  " + ListSlots(set, false, false));
   PanelLine(5, "low cost/range   " + ListSlots(set, true, true));
   PanelLine(6, "high cost/range  " + ListSlots(set, true, false));

//--- the newest bar against its own slot
   if(g_lastSpread > 0 && g_lastRank >= 0.0)
      PanelLine(7, StringFormat("now %s: spread %d | rank %.0f%% | typical %.0f | %s", SlotText(g_lastSlot),
                                g_lastSpread, g_lastRank, g_lastTyp, ClassText(g_lastClass)));
   else
      PanelLine(7, StringFormat("now %s: spread n/a (no value or slot still has too few samples)",
                                SlotText(g_lastSlot)));
   if(g_closedTypTv > 0.0)
      PanelLine(8, StringFormat("activity %s: %d ticks = %.0f%% of typical %.0f", SlotText(g_closedSlot),
                                g_closedTv, 100.0 * g_closedTv / g_closedTypTv, g_closedTypTv));
   else
      PanelLine(8, "activity: n/a (slot still has too few samples)");
  }

//--- timeframe name for the panel
string PeriodText()
  {
   const int sec = PeriodSeconds();
   if(sec < 3600)
      return("M" + IntegerToString(sec / 60));
   return("H" + IntegerToString(sec / 3600));
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//|                                                   GapTracker.mq5 |
//|                        Copyright 2026, Lee De Tai (LeeLabs)      |
//|                     https://www.mql5.com/en/users/leelabs        |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Lee De Tai (LeeLabs)"
#property link      "https://www.mql5.com/en/users/leelabs"
#property version   "1.00"
#property description "Finds opening gaps: the first bar of a new day or week opens away from"
#property description "the previous close. Marks every gap on the chart, tracks when it is"
#property description "filled (price trades back to the previous close), alerts on new gaps"
#property description "and writes one CSV line per gap. Two Data Window buffers expose the"
#property description "gap size and type to iCustom, so an Expert Advisor can use them."
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots   2
#property indicator_type1   DRAW_NONE
#property indicator_label1  "Gap (points)"
#property indicator_type2   DRAW_NONE
#property indicator_label2  "Gap type (1 day, 2 weekend, 3 bar)"

//--- which bars are examined
enum ENUM_GAP_SCOPE
  {
   GAP_DAY_AND_WEEKEND,   // first bar of every day (weekend/holiday gaps marked separately)
   GAP_WEEKEND_ONLY,      // only after a pause longer than the weekend threshold
   GAP_EVERY_BAR          // every bar whose open differs from the previous close
  };

//--- no "input group" lines on purpose: a group header takes a parameter slot
//--- in iCustom() calls, which silently shifts every value an EA passes in.
//--- Detection
input ENUM_GAP_SCOPE InpScope        = GAP_DAY_AND_WEEKEND; // Bars to check
input int            InpMinPoints    = 50;                  // Minimum gap size (points)
input int            InpWeekendHours = 36;                  // Pause longer than this = weekend/holiday gap (hours)
input int            InpMaxBars      = 5000;                // Bars to scan back (0 = whole history)
//--- Fill tracking
input bool           InpTrackFill    = true;                // Track when the gap is filled
input int            InpGiveUpBars   = 0;                   // Stop waiting after this many bars (0 = never)
//--- Chart
input bool           InpDraw         = true;                // Draw gaps on the chart
input int            InpMaxDraw      = 200;                 // Most recent gaps to keep drawn
input bool           InpLabels       = true;                // Label each gap with its size
input color          InpColorUp      = clrDodgerBlue;       // Gap up
input color          InpColorDown    = clrTomato;           // Gap down
input color          InpColorFilled  = clrDarkGray;         // Filled gap
//--- Alerts (new gaps only)
input bool           InpAlertPopup   = false;               // Pop-up alert
input bool           InpAlertPush    = false;               // Push notification to the mobile terminal
input bool           InpAlertSound   = false;               // Sound
input string         InpSoundFile    = "alert.wav";         // Sound file
//--- CSV log
input bool           InpWriteCsv     = true;                // Write one line per gap
input string         InpCsvName      = "";                  // File name (empty = GapTracker_<symbol>_<period>.csv)
input bool           InpCsvCommon    = false;               // Write to the common Files folder

#define GT_PREFIX       "GapTracker_"
#define GT_TYPE_DAY     1
#define GT_TYPE_WEEKEND 2
#define GT_TYPE_BAR     3

//--- everything known about one gap
struct GapInfo
  {
   int      bar;         // index of the gap bar (0 = oldest bar of the chart)
   datetime time;        // open time of the gap bar
   datetime prev_time;   // open time of the bar before the gap
   int      type;        // GT_TYPE_DAY, GT_TYPE_WEEKEND or GT_TYPE_BAR
   int      dir;         // +1 gap up, -1 gap down
   double   prev_close;  // close of the bar before the gap
   double   open;        // open of the gap bar
   double   points;      // signed size in points
   datetime fill_time;   // open time of the bar that filled the gap (0 = not filled)
   int      fill_bars;   // bars from the gap bar to the fill bar
   bool     done;        // tracking finished: filled, or given up
  };

double   BufGap[];             // plot 0: signed gap size in points at the gap bar
double   BufType[];            // plot 1: gap type at the gap bar
GapInfo  g_gaps[];             // all gaps found, oldest first
int      g_count       = 0;    // number of gaps in g_gaps
int      g_first_drawn = 0;    // oldest gap that still has chart objects
datetime g_last_bar    = 0;    // open time of the last bar examined for a new gap
datetime g_now         = 0;    // open time of the current (last) bar
bool     g_rebuild     = false;// true while the whole history is being rescanned
bool     g_csv_dirty   = false;// the CSV file must be rewritten
bool     g_chart_dirty = false;// chart objects changed, redraw needed
#ifdef LL_SHOT
int      g_shot_state  = 0;    // private screenshot build only: 0 waiting, 1 styled, 2 shot taken
#endif

//+------------------------------------------------------------------+
//| Initialisation                                                   |
//+------------------------------------------------------------------+
int OnInit(void)
  {
   if(InpMinPoints < 1 || InpWeekendHours < 1 || InpMaxBars < 0 || InpGiveUpBars < 0 || InpMaxDraw < 0)
     {
      Print("GapTracker: inputs must not be negative; minimum gap and weekend hours must be at least 1");
      return(INIT_PARAMETERS_INCORRECT);
     }
   SetIndexBuffer(0, BufGap, INDICATOR_DATA);
   SetIndexBuffer(1, BufType, INDICATOR_DATA);
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, 0.0);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, 0.0);
   IndicatorSetInteger(INDICATOR_DIGITS, 0);
   IndicatorSetString(INDICATOR_SHORTNAME, StringFormat("GapTracker (%d pts)", InpMinPoints));
#ifdef LL_SHOT
   EventSetTimer(5);
#endif
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Remove everything the indicator drew                             |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
#ifdef LL_SHOT
   EventKillTimer();
#endif
   ObjectsDeleteAll(0, GT_PREFIX);
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Main loop: one pass over the new bars (all bars after a reload)  |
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
   int start;
   if(prev_calculated == 0)
     {
      //--- first run, or the terminal reloaded the history: start from scratch
      ArrayInitialize(BufGap, 0.0);
      ArrayInitialize(BufType, 0.0);
      ObjectsDeleteAll(0, GT_PREFIX);
      ArrayFree(g_gaps);
      g_count       = 0;
      g_first_drawn = 0;
      g_last_bar    = 0;
      g_rebuild     = true;
      g_csv_dirty   = true;
      start = 1;
      if(InpMaxBars > 0 && rates_total - InpMaxBars > 1)
         start = rates_total - InpMaxBars;
     }
   else
      start = prev_calculated - 1;        // the current bar is re-examined on every tick
   if(start < 1)
      start = 1;
   g_now = time[rates_total - 1];

   for(int i = start; i < rates_total; i++)
     {
      bool new_bar = (time[i] > g_last_bar);
      if(new_bar)
        {
         BufGap[i]  = 0.0;
         BufType[i] = 0.0;
         DetectGap(i, time, open, close, !g_rebuild && i == rates_total - 1);
         g_last_bar = time[i];
        }
      if(InpTrackFill)
         UpdateFills(i, time, high, low, new_bar);
     }

   if(g_rebuild)
     {
      g_rebuild = false;
      DrawRecent();
     }
   if(g_csv_dirty && InpWriteCsv)
     {
      WriteCsv();
      g_csv_dirty = false;
     }
   if(g_chart_dirty)
     {
      ChartRedraw(0);
      g_chart_dirty = false;
     }
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Is bar i the first bar after a gap? If so, record it             |
//+------------------------------------------------------------------+
bool DetectGap(const int i, const datetime &time[], const double &open[], const double &close[], const bool realtime)
  {
   long pause   = (long)time[i] - (long)time[i - 1];
   bool weekend = (pause >= (long)InpWeekendHours * 3600);
   bool new_day = ((long)time[i] / 86400 != (long)time[i - 1] / 86400);
   int  type    = GT_TYPE_BAR;
   if(weekend)
      type = GT_TYPE_WEEKEND;
   else if(new_day)
      type = GT_TYPE_DAY;
   if(InpScope == GAP_WEEKEND_ONLY && type != GT_TYPE_WEEKEND)
      return(false);
   if(InpScope == GAP_DAY_AND_WEEKEND && type == GT_TYPE_BAR)
      return(false);
   double points = (open[i] - close[i - 1]) / _Point;
   if(MathAbs(points) < InpMinPoints)
      return(false);

   GapInfo g;
   g.bar        = i;
   g.time       = time[i];
   g.prev_time  = time[i - 1];
   g.type       = type;
   g.dir        = (points > 0.0) ? 1 : -1;
   g.prev_close = close[i - 1];
   g.open       = open[i];
   g.points     = points;
   g.fill_time  = 0;
   g.fill_bars  = 0;
   g.done       = false;
   ArrayResize(g_gaps, g_count + 1, 256);
   g_gaps[g_count] = g;
   g_count++;
   BufGap[i]  = points;
   BufType[i] = type;
   g_csv_dirty = true;

   if(!g_rebuild && InpDraw)
     {
      DrawGap(g_count - 1);
      while(InpMaxDraw > 0 && g_count - g_first_drawn > InpMaxDraw)
        {
         DeleteGapObjects(g_first_drawn);
         g_first_drawn++;
        }
     }
   if(realtime)
      Announce(g);
   return(true);
  }

//+------------------------------------------------------------------+
//| Check every open gap against bar i                               |
//+------------------------------------------------------------------+
void UpdateFills(const int i, const datetime &time[], const double &high[], const double &low[], const bool new_bar)
  {
   for(int k = 0; k < g_count; k++)
     {
      if(g_gaps[k].done || g_gaps[k].bar > i)
         continue;
      bool filled = (g_gaps[k].dir > 0) ? (low[i] <= g_gaps[k].prev_close) : (high[i] >= g_gaps[k].prev_close);
      if(filled)
        {
         g_gaps[k].fill_time = time[i];
         g_gaps[k].fill_bars = i - g_gaps[k].bar;
         g_gaps[k].done      = true;
         g_csv_dirty         = true;
         if(!g_rebuild)
            DrawGap(k);
        }
      else if(InpGiveUpBars > 0 && i - g_gaps[k].bar >= InpGiveUpBars)
        {
         g_gaps[k].done = true;
         g_csv_dirty    = true;
         if(!g_rebuild)
            DrawGap(k);
        }
      else if(new_bar && !g_rebuild && InpDraw && k >= g_first_drawn)
         ExtendGap(k);              // still open: stretch the box to the new bar
     }
  }

//+------------------------------------------------------------------+
//| After a full rescan, draw only the most recent gaps              |
//+------------------------------------------------------------------+
void DrawRecent(void)
  {
   if(!InpDraw)
      return;
   g_first_drawn = (InpMaxDraw > 0 && g_count > InpMaxDraw) ? g_count - InpMaxDraw : 0;
   for(int k = g_first_drawn; k < g_count; k++)
      DrawGap(k);
  }

//+------------------------------------------------------------------+
//| Time where the box of gap k currently ends                       |
//+------------------------------------------------------------------+
datetime GapEnd(const int k)
  {
   if(g_gaps[k].fill_time > 0)
      return(g_gaps[k].fill_time);
   return(g_now);                    // open, or given up: the box reaches the current bar
  }

//+------------------------------------------------------------------+
//| Create or refresh the box and label of gap k                     |
//+------------------------------------------------------------------+
void DrawGap(const int k)
  {
   if(!InpDraw || k < g_first_drawn)
      return;
   string id   = IntegerToString((long)g_gaps[k].time);
   string box  = GT_PREFIX + "box_" + id;
   string txt  = GT_PREFIX + "txt_" + id;
   color  dirc = (g_gaps[k].dir > 0) ? InpColorUp : InpColorDown;          // label keeps the direction colour
   color  clr  = (g_gaps[k].fill_time > 0) ? InpColorFilled : dirc;         // the box turns grey once filled
   datetime t2 = GapEnd(k);

   if(ObjectFind(0, box) < 0)
      ObjectCreate(0, box, OBJ_RECTANGLE, 0, g_gaps[k].prev_time, g_gaps[k].prev_close, t2, g_gaps[k].open);
   else
     {
      ObjectSetInteger(0, box, OBJPROP_TIME, 1, t2);
      ObjectSetDouble(0, box, OBJPROP_PRICE, 1, g_gaps[k].open);
     }
   ObjectSetInteger(0, box, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, box, OBJPROP_FILL, true);
   ObjectSetInteger(0, box, OBJPROP_BACK, true);
   ObjectSetInteger(0, box, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, box, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, box, OBJPROP_HIDDEN, true);
   ObjectSetString(0, box, OBJPROP_TOOLTIP, GapText(k));

   if(InpLabels)
     {
      if(ObjectFind(0, txt) < 0)
         ObjectCreate(0, txt, OBJ_TEXT, 0, g_gaps[k].time, g_gaps[k].open);
      ObjectSetString(0, txt, OBJPROP_TEXT, StringFormat("%+d", (int)MathRound(g_gaps[k].points)));
      ObjectSetInteger(0, txt, OBJPROP_COLOR, dirc);
      ObjectSetInteger(0, txt, OBJPROP_FONTSIZE, 8);
      ObjectSetInteger(0, txt, OBJPROP_ANCHOR, (g_gaps[k].dir > 0) ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, txt, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, txt, OBJPROP_HIDDEN, true);
      ObjectSetString(0, txt, OBJPROP_TOOLTIP, GapText(k));
     }
   g_chart_dirty = true;
  }

//+------------------------------------------------------------------+
//| Stretch the box of a still-open gap to the current bar           |
//+------------------------------------------------------------------+
void ExtendGap(const int k)
  {
   string box = GT_PREFIX + "box_" + IntegerToString((long)g_gaps[k].time);
   if(ObjectFind(0, box) >= 0)
     {
      ObjectSetInteger(0, box, OBJPROP_TIME, 1, g_now);
      g_chart_dirty = true;
     }
  }

//+------------------------------------------------------------------+
//| Delete the objects of gap k                                      |
//+------------------------------------------------------------------+
void DeleteGapObjects(const int k)
  {
   string id = IntegerToString((long)g_gaps[k].time);
   ObjectDelete(0, GT_PREFIX + "box_" + id);
   ObjectDelete(0, GT_PREFIX + "txt_" + id);
   g_chart_dirty = true;
  }

//+------------------------------------------------------------------+
//| Human readable name of a gap type                                |
//+------------------------------------------------------------------+
string TypeName(const int type)
  {
   if(type == GT_TYPE_WEEKEND)
      return("weekend");
   if(type == GT_TYPE_DAY)
      return("daily");
   return("bar");
  }

//+------------------------------------------------------------------+
//| Timeframe as a short string, e.g. "H1"                           |
//+------------------------------------------------------------------+
string PeriodName(void)
  {
   return(StringSubstr(EnumToString(_Period), 7));
  }

//+------------------------------------------------------------------+
//| One-line description of gap k (tooltips)                         |
//+------------------------------------------------------------------+
string GapText(const int k)
  {
   string s = StringFormat("%s gap %s %+d points at %s: close %s, open %s",
                           TypeName(g_gaps[k].type), (g_gaps[k].dir > 0) ? "up" : "down",
                           (int)MathRound(g_gaps[k].points), TimeToString(g_gaps[k].time, TIME_DATE | TIME_MINUTES),
                           DoubleToString(g_gaps[k].prev_close, _Digits), DoubleToString(g_gaps[k].open, _Digits));
   if(g_gaps[k].fill_time > 0)
      s += StringFormat(", filled after %d bars (%s)", g_gaps[k].fill_bars, TimeToString(g_gaps[k].fill_time, TIME_DATE | TIME_MINUTES));
   else if(g_gaps[k].done)
      s += ", not filled (tracking stopped)";
   else
      s += ", not filled yet";
   return(s);
  }

//+------------------------------------------------------------------+
//| Alerts for a gap that has just opened                            |
//+------------------------------------------------------------------+
void Announce(const GapInfo &g)
  {
   string msg = StringFormat("GapTracker %s %s: %s gap %s %+d points (close %s, open %s)",
                             _Symbol, PeriodName(), TypeName(g.type), (g.dir > 0) ? "up" : "down",
                             (int)MathRound(g.points), DoubleToString(g.prev_close, _Digits), DoubleToString(g.open, _Digits));
   Print(msg);
   if(InpAlertPopup)
      Alert(msg);
   if(InpAlertPush)
      SendNotification(msg);
   if(InpAlertSound)
      PlaySound(InpSoundFile);
  }

//+------------------------------------------------------------------+
//| Rewrite the CSV file: header plus one line per gap               |
//+------------------------------------------------------------------+
void WriteCsv(void)
  {
   string name = InpCsvName;
   if(name == "")
      name = StringFormat("GapTracker_%s_%s.csv", _Symbol, PeriodName());
   int flags = FILE_WRITE | FILE_TXT | FILE_ANSI;
   if(InpCsvCommon)
      flags |= FILE_COMMON;
   int h = FileOpen(name, flags);
   if(h == INVALID_HANDLE)
     {
      Print("GapTracker: cannot write ", name, ", error ", GetLastError());
      return;
     }
   FileWriteString(h, "time,symbol,period,type,direction,prev_close,open,gap_points,filled,fill_time,bars_to_fill\r\n");
   for(int k = 0; k < g_count; k++)
     {
      bool filled = (g_gaps[k].fill_time > 0);
      FileWriteString(h, StringFormat("%s,%s,%s,%s,%s,%s,%s,%d,%s,%s,%s\r\n",
                                      TimeToString(g_gaps[k].time, TIME_DATE | TIME_MINUTES), _Symbol, PeriodName(),
                                      TypeName(g_gaps[k].type), (g_gaps[k].dir > 0) ? "up" : "down",
                                      DoubleToString(g_gaps[k].prev_close, _Digits), DoubleToString(g_gaps[k].open, _Digits),
                                      (int)MathRound(g_gaps[k].points), filled ? "yes" : "no",
                                      filled ? TimeToString(g_gaps[k].fill_time, TIME_DATE | TIME_MINUTES) : "",
                                      filled ? IntegerToString(g_gaps[k].fill_bars) : ""));
     }
   FileClose(h);
  }

#ifdef LL_SHOT
//+------------------------------------------------------------------+
//| Private screenshot build only: style the chart, save a PNG, quit |
//+------------------------------------------------------------------+
void OnTimer(void)
  {
   if(g_shot_state == 0)
     {
      if(g_count == 0)
         return;                       // history not loaded yet
      ChartSetInteger(0, CHART_MODE, CHART_CANDLES);
      ChartSetInteger(0, CHART_COLOR_BACKGROUND, clrWhite);
      ChartSetInteger(0, CHART_COLOR_FOREGROUND, clrBlack);
      ChartSetInteger(0, CHART_COLOR_CHART_UP, clrBlack);
      ChartSetInteger(0, CHART_COLOR_CHART_DOWN, clrBlack);
      ChartSetInteger(0, CHART_COLOR_CANDLE_BULL, clrWhite);
      ChartSetInteger(0, CHART_COLOR_CANDLE_BEAR, clrBlack);
      ChartSetInteger(0, CHART_COLOR_CHART_LINE, clrBlack);
      ChartSetInteger(0, CHART_SHOW_GRID, false);
      ChartSetInteger(0, CHART_SHOW_VOLUMES, CHART_VOLUME_HIDE);
      ChartSetInteger(0, CHART_SHOW_OHLC, false);
      ChartSetInteger(0, CHART_SHOW_ASK_LINE, false);
      ChartSetInteger(0, CHART_SHOW_BID_LINE, false);
      ChartSetInteger(0, CHART_SHOW_TRADE_LEVELS, false);
      ChartSetInteger(0, CHART_SHOW_ONE_CLICK, false);
      ChartSetInteger(0, CHART_SHOW_PERIOD_SEP, true);
      ChartSetInteger(0, CHART_SCALE, 3);
      ChartSetInteger(0, CHART_AUTOSCROLL, false);
      ChartSetInteger(0, CHART_SHIFT, true);
      ChartSetDouble(0, CHART_SHIFT_SIZE, 8);
      ChartRedraw(0);
      g_shot_state = 1;
      return;
     }
   if(g_shot_state == 1)
     {
      string name = StringFormat("GapTracker_%s_%s.png", _Symbol, PeriodName());
      ResetLastError();
      bool ok = ChartScreenShot(0, name, 1280, 720, ALIGN_RIGHT);
      Print("GapTracker shot: ", ok ? "saved " : "failed ", name, " error ", GetLastError());
      g_shot_state = 2;
      return;
     }
   EventKillTimer();
   TerminalClose(0);
  }
#endif
//+------------------------------------------------------------------+

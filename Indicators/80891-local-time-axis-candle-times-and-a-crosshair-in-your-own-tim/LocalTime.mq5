//+------------------------------------------------------------------+
//|                                                    LocalTime.mq5 |
//|                                                            DeeFX |
//|                           https://www.mql5.com/en/users/mt4egm   |
//+------------------------------------------------------------------+
//| Candle times in this PC's local time, on every timeframe, and a  |
//| crosshair that follows the mouse with the candle's local date    |
//| and time and the price under the cursor, as on TradingView.      |
//|                                                                  |
//| How to use: attach it to any chart. It draws its own time axis   |
//| in a thin subwindow at the bottom of the chart, so it covers no  |
//| candle, and hides the terminal's server-time scale while it runs |
//| (put back when it is removed). No buffers, no trading, no        |
//| account data; objects named DLT_*, removed with it.              |
//|                                                                  |
//| Time zones. Local offset = TimeLocal() - TimeGMT(), both from    |
//| this PC's clock. Server offset now = TimeTradeServer() -         |
//| TimeGMT(), rounded to a quarter hour. Past candles: on a server  |
//| that keeps New York close (GMT+2 in US winter, GMT+3 in US       |
//| summer, the usual case) each candle gets the offset of its own   |
//| date; on any other server today's offset is used for all of      |
//| history. The local zone's own daylight saving is not modelled.   |
//| Daily, weekly and monthly candles are server trading days and    |
//| are labelled by their date, not shifted.                         |
//|                                                                  |
//| Its chart. Every chart and object call names the chart this copy |
//| runs on (g_chart), never chart 0: a copy that a script adds to   |
//| another chart (iCustom, then ChartIndicatorAdd) gets the         |
//| script's chart as ChartID(), so it looks for its own.            |
//+------------------------------------------------------------------+
#property copyright   "DeeFX"
#property link        "https://www.mql5.com/en/users/mt4egm"
#property version     "1.00"
#property description "Local-time axis and a crosshair with the candle's local date and time."
#property indicator_separate_window
#property indicator_height  20
#property indicator_buffers 0
#property indicator_plots   0
#property indicator_minimum 0
#property indicator_maximum 1

enum ENUM_DLT_SERVER_CLOCK
  {
   DLT_CLOCK_AUTO  = 0, // Auto: New York close servers follow US daylight saving
   DLT_CLOCK_FIXED = 1  // Fixed: today's server offset for all history
  };

//+------------------------------------------------------------------+
//| Input parameters                                                 |
//+------------------------------------------------------------------+
//--- first, so a script that adds it to several charts can pass a different number each time:
//--- for the same symbol, timeframe and inputs MT5 returns the copy it already has
input int   InpInstance        = 0;                   // Instance number (set by a script, leave 0)
input group "Time"
input ENUM_DLT_SERVER_CLOCK InpServerClock = DLT_CLOCK_AUTO; // Server clock for past candles
input bool  InpHideServerScale = true;                // Hide the server-time scale
input group "Crosshair"
input bool  InpCrosshair       = true;                // Crosshair that follows the mouse
input bool  InpPriceTag        = true;                // Horizontal line and price at the cursor
input group "Display"
input color InpAxisText        = clrNONE;             // Axis text colour (None = the chart's text colour)
input color InpTagBack         = C'55,60,70';         // Crosshair tag background
input color InpTagText         = C'255,255,255';      // Crosshair tag text
input color InpLineColor       = C'120,120,120';      // Crosshair line colour
input int   InpFontSize        = 8;                   // Font size (6 to 14)

#define DLT_PREFIX   "DLT_"
#define DLT_FONT     "Segoe UI"
#define DLT_FONT_DAY "Segoe UI Semibold"
#define DLT_MIN_GAP  72     // pixels between two axis labels, at least
#define DLT_TAG_H    17     // crosshair tag height in pixels
#define DLT_NAME     "Local Time"

//+------------------------------------------------------------------+
//| The chart a copy of this indicator draws on. A copy put on a     |
//| chart by hand or from a template has it as ChartID(). A copy a   |
//| script added to another chart does not: it takes the first chart |
//| with its symbol and timeframe that carries this indicator and    |
//| that no other copy claimed. Claims are temporary terminal global |
//| variables, set with GlobalVariableSetOnCondition (atomic).       |
//+------------------------------------------------------------------+
class CChartHome
  {
private:
   long              m_chart;     // the chart, -1 = none yet
   int               m_window;    // its subwindow there
   double            m_token;     // this copy's claim, unique in the terminal session

   string            ClaimName(const long chart) const { return "LocalTime_chart_" + IntegerToString(chart); }

   double            ClaimOf(const long chart) const
     {
      string name = ClaimName(chart);
      if(!GlobalVariableCheck(name))
         GlobalVariableTemp(name);
      return GlobalVariableCheck(name) ? GlobalVariableGet(name) : -1;
     }

   bool              Take(const long chart, const bool force)
     {
      double holder = ClaimOf(chart);
      if(holder == m_token)
         return true;
      if(holder < 0 || (holder != 0 && !force))
         return false;
      return GlobalVariableSetOnCondition(ClaimName(chart), m_token, holder);
     }

   //--- a number no other copy has (a random one is not enough: every copy starts alike)
   static long       NextTag(void)
     {
      string n = "LocalTime_seq";
      if(!GlobalVariableCheck(n))
         GlobalVariableTemp(n);
      for(int i = 0; i < 1000; i++)
        {
         double v = GlobalVariableGet(n);
         if(GlobalVariableSetOnCondition(n, v + 1, v))
            return (long)v + 1;
        }
      return 1000000 + (long)(GetTickCount64() % 1000000);
     }

   bool              Mine(const long chart) const { return ChartSymbol(chart) == _Symbol && ChartPeriod(chart) == _Period; }

   //--- the subwindow of chart that holds this indicator, or -1
   int               WindowOf(const long chart) const
     {
      int windows = (int)ChartGetInteger(chart, CHART_WINDOWS_TOTAL);
      for(int w = 1; w < windows; w++)
         for(int i = ChartIndicatorsTotal(chart, w) - 1; i >= 0; i--)
           {
            int handle = ChartIndicatorGet(chart, w, ChartIndicatorName(chart, w, i));
            if(handle == INVALID_HANDLE)
               continue;
            MqlParam params[];
            ENUM_INDICATOR type;
            int n = IndicatorParameters(handle, type, params);
            IndicatorRelease(handle);
            if(type == IND_CUSTOM && n > 0 && StringFind(params[0].string_value, "LocalTime") >= 0)
               return w;
           }
      return -1;
     }

public:
                     CChartHome(void) : m_chart(-1), m_window(-1), m_token(0) {}

   void              Init(void)
     {
      m_chart  = -1;
      m_window = -1;
      m_token  = (double)NextTag();
     }

   long              Chart(void)  const { return m_chart; }
   int               Window(void) const { return m_window; }

   //--- finds, or checks again, this copy's chart and subwindow; false while it has none.
   //--- moved is true when the chart is another one than before.
   bool              Find(bool &moved, long &previous)
     {
      moved    = false;
      previous = m_chart;
      long found  = -1;
      int  window = ChartWindowFind();
      if(window >= 1 && Mine(ChartID()) && Take(ChartID(), false))
         found = ChartID();
      else
         if(m_chart >= 0 && Mine(m_chart) && ClaimOf(m_chart) == m_token && (window = WindowOf(m_chart)) >= 1)
            found = m_chart;
         else
            for(long chart = ChartFirst(); chart >= 0 && found < 0; chart = ChartNext(chart))
               if(Mine(chart) && (window = WindowOf(chart)) >= 1 && Take(chart, false))
                  found = chart;
      if(found < 0)
        {
         Release();
         m_chart  = -1;
         m_window = -1;
         moved    = (previous >= 0);
         return false;
        }
      if(found != m_chart)
        {
         Release();
         m_chart = found;
         moved   = true;
        }
      m_window = window;
      return true;
     }

   //--- gives up the claim on the chart
   void              Release(void)
     {
      if(m_chart >= 0 && GlobalVariableCheck(ClaimName(m_chart)))
         GlobalVariableSetOnCondition(ClaimName(m_chart), 0, m_token);
     }
  };


int    g_local_off   = 0;     // local minus UTC, seconds
int    g_server_off  = 0;     // server minus UTC now, seconds
bool   g_ny_model    = false; // past candles follow US daylight saving
int    g_axis_count  = 0;     // axis labels drawn
int    g_ax_left[];           // each axis label's left and right edge, pixels
int    g_ax_right[];
bool   g_tag_on      = false; // the crosshair's time tag is showing
int    g_tag_left    = 0;     // and where
int    g_tag_right   = 0;
int    g_last_total  = 0;
long   g_chart       = -1;    // the chart this copy runs on, once found
int    g_window      = -1;    // its subwindow there
CChartHome g_home;            // finds that chart
bool   g_redraw      = false; // draw the axis at the next chance (a chart just found)
string g_months[12]  = {"Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"};
string g_days[7]     = {"Sun","Mon","Tue","Wed","Thu","Fri","Sat"};

//+------------------------------------------------------------------+
//| Time                                                             |
//+------------------------------------------------------------------+
//+------------------------------------------------------------------+
//| Seconds rounded to the nearest quarter hour                      |
//+------------------------------------------------------------------+
int RoundQuarter(const long seconds)
  {
   return (int)(MathRound(seconds / 900.0) * 900.0);
  }
//+------------------------------------------------------------------+
//| Day of the month of the first Sunday                             |
//+------------------------------------------------------------------+
int FirstSunday(const int year, const int mon)
  {
   MqlDateTime s;
   ZeroMemory(s);
   s.year = year;
   s.mon  = mon;
   s.day  = 1;
   MqlDateTime c;
   TimeToStruct(StructToTime(s), c);
   return 1 + (7 - c.day_of_week) % 7;
  }
//+------------------------------------------------------------------+
//| US daylight saving by date: second Sunday of March to first      |
//| Sunday of November. The switch falls on a weekend, when the      |
//| market is shut, so the date is enough.                           |
//+------------------------------------------------------------------+
bool UsSummer(const datetime t)
  {
   MqlDateTime d;
   TimeToStruct(t, d);
   if(d.mon < 3 || d.mon > 11)
      return false;
   if(d.mon > 3 && d.mon < 11)
      return true;
   int first = FirstSunday(d.year, d.mon);
   if(d.mon == 3)
      return d.day >= first + 7;
   return d.day < first;
  }
//+------------------------------------------------------------------+
//| Read on every tick and every 5 s, because a reading taken before |
//| the terminal has synchronised with the server is wrong (an       |
//| indicator loaded one second before the sync read a server offset |
//| of 0 and every label was an hour off). Returns true on a change. |
//+------------------------------------------------------------------+
bool ReadOffsets()
  {
   datetime gmt = TimeGMT();
   int  local   = RoundQuarter((long)(TimeLocal() - gmt));
   int  server  = RoundQuarter((long)(TimeTradeServer() - gmt));
   int  ny_now  = UsSummer(gmt) ? 3 * 3600 : 2 * 3600;
   bool ny      = (InpServerClock == DLT_CLOCK_AUTO && server == ny_now);
   bool changed = local != g_local_off || server != g_server_off || ny != g_ny_model;
   g_local_off  = local;
   g_server_off = server;
   g_ny_model   = ny;
   return changed;
  }
//+------------------------------------------------------------------+
//| The server's UTC offset at a server time                         |
//+------------------------------------------------------------------+
int ServerOffsetAt(const datetime server_time)
  {
   if(!g_ny_model)
      return g_server_off;
   return UsSummer(server_time) ? 3 * 3600 : 2 * 3600;
  }
//+------------------------------------------------------------------+
//| True on timeframes below a day                                   |
//+------------------------------------------------------------------+
bool Intraday()
  {
   return PeriodSeconds(_Period) < 86400;
  }
//+------------------------------------------------------------------+
//| A candle's open time as the time shown: local time intraday, the |
//| server date otherwise.                                           |
//+------------------------------------------------------------------+
datetime Shown(const datetime server_time)
  {
   if(!Intraday())
      return server_time;
   return server_time - ServerOffsetAt(server_time) + g_local_off;
  }
//+------------------------------------------------------------------+
//| A time as hours and minutes                                      |
//+------------------------------------------------------------------+
string HhMm(const datetime t)
  {
   return TimeToString(t, TIME_MINUTES);
  }
//+------------------------------------------------------------------+
//| A date as day and month name                                     |
//+------------------------------------------------------------------+
string DayMonth(const MqlDateTime &d)
  {
   return IntegerToString(d.day) + " " + g_months[d.mon - 1];
  }
//+------------------------------------------------------------------+
//| A year as two digits                                             |
//+------------------------------------------------------------------+
string Year2(const int year)
  {
   return "'" + StringFormat("%02d", year % 100);
  }
//+------------------------------------------------------------------+
//| The crosshair's tag: the full local date and time of the candle  |
//| under the cursor.                                                |
//+------------------------------------------------------------------+
string TagText(const datetime shown)
  {
   MqlDateTime d;
   TimeToStruct(shown, d);
   string date = g_days[d.day_of_week] + " " + DayMonth(d) + " " + Year2(d.year);
   if(_Period == PERIOD_MN1)
      return g_months[d.mon - 1] + " " + IntegerToString(d.year);
   if(!Intraday())
      return date;
   return date + "   " + HhMm(shown);
  }

//+------------------------------------------------------------------+
//| Which chart                                                      |
//+------------------------------------------------------------------+
//+------------------------------------------------------------------+
//| A copy put on a chart by hand, from a template or with the       |
//| profile knows its chart; a copy a script adds to another chart   |
//| does not, and finds it through CChartHome. Finds, or checks      |
//| again, this copy's chart and subwindow. False while it has none. |
//+------------------------------------------------------------------+
bool FindChart()
  {
   bool moved = false;
   long previous = -1;
   if(!g_home.Find(moved, previous))
     {
      g_chart  = -1;
      g_window = -1;
      return false;
     }
   if(moved)
     {
      g_chart      = g_home.Chart();
      g_axis_count = 0;
      g_tag_on     = false;
      if(InpHideServerScale)
         ChartSetInteger(g_chart, CHART_SHOW_DATE_SCALE, false);
      if(InpCrosshair)
         ChartSetInteger(g_chart, CHART_EVENT_MOUSE_MOVE, true);
      g_redraw     = true;
     }
   g_window = g_home.Window();
   return true;
  }

//+------------------------------------------------------------------+
//| Objects                                                          |
//+------------------------------------------------------------------+
//+------------------------------------------------------------------+
//| Creates an object if needed, with the common settings            |
//+------------------------------------------------------------------+
void Prepare(const string name, const ENUM_OBJECT type, const int window)
  {
   if(ObjectFind(g_chart, name) < 0)
     {
      if(type == OBJ_VLINE || type == OBJ_HLINE)
         ObjectCreate(g_chart, name, type, window, 0, 0.0);
      else
         ObjectCreate(g_chart, name, type, window, 0, 0);
     }
   ObjectSetInteger(g_chart, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(g_chart, name, OBJPROP_SELECTED, false);
   ObjectSetInteger(g_chart, name, OBJPROP_HIDDEN, true);
   ObjectSetInteger(g_chart, name, OBJPROP_BACK, false);
  }
//+------------------------------------------------------------------+
//| Shows or hides an object                                         |
//+------------------------------------------------------------------+
void Show(const string name, const bool visible)
  {
   if(ObjectFind(g_chart, name) >= 0)
      ObjectSetInteger(g_chart, name, OBJPROP_TIMEFRAMES, visible ? OBJ_ALL_PERIODS : OBJ_NO_PERIODS);
  }
//+------------------------------------------------------------------+
//| A text tag in chart pixels                                       |
//+------------------------------------------------------------------+
void Tag(const string name, const int window, const string text, const int x, const int y, const int width)
  {
   Prepare(name, OBJ_EDIT, window);
   ObjectSetInteger(g_chart, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(g_chart, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(g_chart, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(g_chart, name, OBJPROP_XSIZE, width);
   ObjectSetInteger(g_chart, name, OBJPROP_YSIZE, DLT_TAG_H);
   ObjectSetInteger(g_chart, name, OBJPROP_READONLY, true);
   ObjectSetInteger(g_chart, name, OBJPROP_ALIGN, ALIGN_CENTER);
   ObjectSetInteger(g_chart, name, OBJPROP_BGCOLOR, InpTagBack);
   ObjectSetInteger(g_chart, name, OBJPROP_BORDER_COLOR, InpTagBack);
   ObjectSetInteger(g_chart, name, OBJPROP_COLOR, InpTagText);
   ObjectSetInteger(g_chart, name, OBJPROP_FONTSIZE, InpFontSize);
   ObjectSetString(g_chart, name, OBJPROP_FONT, DLT_FONT);
   ObjectSetString(g_chart, name, OBJPROP_TEXT, text);
   Show(name, true);
  }
//+------------------------------------------------------------------+
//| Width of a text in pixels                                        |
//+------------------------------------------------------------------+
int TextWidth(const string text, const string font)
  {
   uint w = 0, h = 0;
   TextSetFont(font, -InpFontSize * 10);
   if(!TextGetSize(text, w, h) || w == 0)
      return StringLen(text) * (InpFontSize - 1);
   return (int)w;
  }
//+------------------------------------------------------------------+
//| Pixel x of a bar's open time                                     |
//+------------------------------------------------------------------+
int BarX(const datetime t)
  {
   int x = -1, y = 0;
   if(!ChartTimePriceToXY(g_chart, 0, t, ChartGetDouble(g_chart, CHART_PRICE_MIN, 0), x, y))
      return -1;
   return x;
  }
//+------------------------------------------------------------------+
//| Axis labels under the crosshair's time tag are hidden: a label   |
//| drawn after the tag would otherwise sit on top of it and smear   |
//| its text.                                                        |
//+------------------------------------------------------------------+
void MaskAxis()
  {
   for(int k = 0; k < g_axis_count; k++)
     {
      bool under = g_tag_on && g_ax_right[k] > g_tag_left - 4 && g_ax_left[k] < g_tag_right + 4;
      Show(DLT_PREFIX + "ax" + IntegerToString(k), !under);
     }
  }

//+------------------------------------------------------------------+
//| The local-time axis                                              |
//+------------------------------------------------------------------+
enum ENUM_DLT_UNIT { DLT_SECONDS, DLT_DAY, DLT_WEEK, DLT_MONTH, DLT_QUARTER, DLT_YEAR };
//+------------------------------------------------------------------+
//| The step a time belongs to, so a change of key starts a label    |
//+------------------------------------------------------------------+
long KeyOf(const datetime t, const ENUM_DLT_UNIT unit, const long step)
  {
   MqlDateTime d;
   TimeToStruct(t, d);
   switch(unit)
     {
      case DLT_SECONDS:
         return (long)t / step;
      case DLT_DAY:
         return (long)t / 86400;
      case DLT_WEEK:
         return ((long)t / 86400 + 3) / 7;   // 1 Jan 1970 was a Thursday: weeks start on Monday
      case DLT_MONTH:
         return d.year * 12 + d.mon - 1;
      case DLT_QUARTER:
         return (d.year * 12 + d.mon - 1) / 3;
      default:
         return d.year;
     }
  }
//+------------------------------------------------------------------+
//| The label for a candle that starts a new step; *major* is true   |
//| when the date changes.                                           |
//+------------------------------------------------------------------+
string AxisText(const datetime t, const datetime prev, const ENUM_DLT_UNIT unit, bool &major)
  {
   MqlDateTime d, p;
   TimeToStruct(t, d);
   TimeToStruct(prev, p);
   bool new_year  = d.year != p.year;
   bool new_month = new_year || d.mon != p.mon;
   bool new_day   = new_month || d.day != p.day;
   major = true;
   if(unit == DLT_SECONDS)
     {
      if(new_day)
         return new_month && d.day == 1 ? g_months[d.mon - 1] : DayMonth(d);
      major = false;
      return HhMm(t);
     }
   if(unit == DLT_DAY || unit == DLT_WEEK)
     {
      if(new_year)
         return IntegerToString(d.year);
      if(new_month && unit == DLT_WEEK)
         return g_months[d.mon - 1];
      major = new_month;
      return DayMonth(d);
     }
   if(new_year)
      return IntegerToString(d.year);
   major = false;
   return g_months[d.mon - 1];
  }
//+------------------------------------------------------------------+
//| Axis text colour: the input, or the chart's text colour          |
//+------------------------------------------------------------------+
color AxisColour()
  {
   return InpAxisText == clrNONE ? (color)ChartGetInteger(g_chart, CHART_COLOR_FOREGROUND) : InpAxisText;
  }
//+------------------------------------------------------------------+
//| Draws the local-time axis for the bars on screen                 |
//+------------------------------------------------------------------+
void DrawAxis()
  {
   int window = g_window;
   if(g_chart < 0 || window < 1)
      return;
   g_redraw = false;
   int first = (int)ChartGetInteger(g_chart, CHART_FIRST_VISIBLE_BAR);
   int width = (int)ChartGetInteger(g_chart, CHART_WIDTH_IN_BARS);
   int bars  = Bars(_Symbol, _Period);
   int drawn = 0;
   if(first >= 0 && width > 0 && bars > 1)
     {
      int lo = MathMax(0, first - width + 1);
      int hi = MathMin(bars - 1, first + 1);   // one candle before the first visible, to compare with
      datetime times[];
      int n = CopyTime(_Symbol, _Period, lo, hi - lo + 1, times);
      if(n > 1)
        {
         int    bar_px = 1 << (int)ChartGetInteger(g_chart, CHART_SCALE);
         long   period = PeriodSeconds(_Period);
         double need   = (double)DLT_MIN_GAP / bar_px * period;
         ENUM_DLT_UNIT unit = DLT_SECONDS;
         long   step   = 0;
         long   steps[] = {60, 300, 900, 1800, 3600, 7200, 10800, 14400, 21600, 43200};
         if(Intraday())
            for(int s = 0; s < ArraySize(steps); s++)
               if(steps[s] >= need && steps[s] >= period)
                 {
                  step = steps[s];
                  break;
                 }
         if(step == 0)
            unit = need <= 86400 ? DLT_DAY : need <= 7 * 86400 ? DLT_WEEK : need <= 31 * 86400 ? DLT_MONTH
                   : need <= 92 * 86400 ? DLT_QUARTER : DLT_YEAR;
         if(unit == DLT_DAY && _Period == PERIOD_W1)
            unit = DLT_WEEK;
         int px_width = (int)ChartGetInteger(g_chart, CHART_WIDTH_IN_PIXELS);
         int last_right = -1000;
         datetime prev = Shown(times[0]);
         for(int i = 1; i < n; i++)
           {
            datetime shown = Shown(times[i]);
            bool starts = KeyOf(shown, unit, step) != KeyOf(prev, unit, step);
            datetime before = prev;
            prev = shown;
            if(!starts)
               continue;
            int x = BarX(times[i]);
            if(x < 0 || x > px_width)
               continue;
            bool major = false;
            string text = AxisText(shown, before, unit, major);
            string font = major ? DLT_FONT_DAY : DLT_FONT;
            int half = TextWidth(text, font) / 2;
            if(x - half < last_right + 8 || x - half < 0 || x + half > px_width)
               continue;   // overlaps the label before it, or would be cut at an edge
            last_right = x + half;
            ArrayResize(g_ax_left, drawn + 1, 64);
            ArrayResize(g_ax_right, drawn + 1, 64);
            g_ax_left[drawn]  = x - half;
            g_ax_right[drawn] = x + half;
            string name = DLT_PREFIX + "ax" + IntegerToString(drawn);
            Prepare(name, OBJ_LABEL, window);
            ObjectSetInteger(g_chart, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
            ObjectSetInteger(g_chart, name, OBJPROP_ANCHOR, ANCHOR_UPPER);
            ObjectSetInteger(g_chart, name, OBJPROP_XDISTANCE, x);
            ObjectSetInteger(g_chart, name, OBJPROP_YDISTANCE, 3);
            ObjectSetInteger(g_chart, name, OBJPROP_COLOR, AxisColour());
            ObjectSetInteger(g_chart, name, OBJPROP_FONTSIZE, InpFontSize);
            ObjectSetString(g_chart, name, OBJPROP_FONT, font);
            ObjectSetString(g_chart, name, OBJPROP_TEXT, text);
            Show(name, true);
            drawn++;
           }
        }
     }
   for(int k = drawn; k < g_axis_count; k++)
      ObjectDelete(g_chart, DLT_PREFIX + "ax" + IntegerToString(k));
   g_axis_count = drawn;
   MaskAxis();
   ChartRedraw(g_chart);
  }

//+------------------------------------------------------------------+
//| The crosshair                                                    |
//+------------------------------------------------------------------+
//+------------------------------------------------------------------+
//| Hides the crosshair                                              |
//+------------------------------------------------------------------+
void HideCross()
  {
   Show(DLT_PREFIX + "vline", false);
   Show(DLT_PREFIX + "hline", false);
   Show(DLT_PREFIX + "ttag", false);
   Show(DLT_PREFIX + "ptag", false);
   g_tag_on = false;
   MaskAxis();
  }
//+------------------------------------------------------------------+
//| Open time of the bar under a time, or of a step right of the     |
//| last bar                                                         |
//+------------------------------------------------------------------+
datetime SnapToBar(const datetime t)
  {
   datetime newest = iTime(_Symbol, _Period, 0);
   long period = PeriodSeconds(_Period);
   if(newest == 0 || period <= 0)
      return 0;
   if(t >= newest)
      return newest + (datetime)(((long)(t - newest) / period) * period);   // the empty space right of the last candle
   int shift = iBarShift(_Symbol, _Period, t, false);
   if(shift < 0)
      return 0;
   return iTime(_Symbol, _Period, shift);
  }
//+------------------------------------------------------------------+
//| Moves the crosshair to the mouse                                 |
//+------------------------------------------------------------------+
void MoveCross(const int x, const int y)
  {
   if(g_chart < 0)
      return;
   int window = g_window;
   int px_width = (int)ChartGetInteger(g_chart, CHART_WIDTH_IN_PIXELS);
   int sub = -1;
   datetime t = 0;
   double price = 0.0;
   if(window < 1 || x < 0 || x >= px_width || y < 0 || !ChartXYToTimePrice(g_chart, x, y, sub, t, price) || sub < 0)
     {
      HideCross();
      ChartRedraw(g_chart);
      return;
     }
   datetime bar = SnapToBar(t);
   if(bar == 0)
     {
      HideCross();
      ChartRedraw(g_chart);
      return;
     }
   string vline = DLT_PREFIX + "vline";
   Prepare(vline, OBJ_VLINE, 0);
   ObjectSetInteger(g_chart, vline, OBJPROP_TIME, 0, bar);
   ObjectSetInteger(g_chart, vline, OBJPROP_COLOR, InpLineColor);
   ObjectSetInteger(g_chart, vline, OBJPROP_STYLE, STYLE_DOT);
   ObjectSetInteger(g_chart, vline, OBJPROP_WIDTH, 1);
   ObjectSetInteger(g_chart, vline, OBJPROP_RAY, true);   // through every subwindow, down to the axis
   ObjectSetString(g_chart, vline, OBJPROP_TOOLTIP, "\n");
   Show(vline, true);

   int bx = BarX(bar);
   if(bx < 0)
      bx = x;
   string text = TagText(Shown(bar));
   int w = TextWidth(text, DLT_FONT) + 14;
   int left = MathMax(0, MathMin(px_width - w, bx - w / 2));
   Tag(DLT_PREFIX + "ttag", window, text, left, 1, w);
   g_tag_on    = true;
   g_tag_left  = left;
   g_tag_right = left + w;
   MaskAxis();

   string hline = DLT_PREFIX + "hline";
   string ptag  = DLT_PREFIX + "ptag";
   if(InpPriceTag && sub == 0)
     {
      Prepare(hline, OBJ_HLINE, 0);
      ObjectSetDouble(g_chart, hline, OBJPROP_PRICE, 0, price);
      ObjectSetInteger(g_chart, hline, OBJPROP_COLOR, InpLineColor);
      ObjectSetInteger(g_chart, hline, OBJPROP_STYLE, STYLE_DOT);
      ObjectSetInteger(g_chart, hline, OBJPROP_WIDTH, 1);
      ObjectSetString(g_chart, hline, OBJPROP_TOOLTIP, "\n");
      Show(hline, true);
      string ptext = DoubleToString(price, _Digits);
      int pw = TextWidth(ptext, DLT_FONT) + 12;
      Tag(ptag, 0, ptext, px_width - pw, MathMax(0, y - DLT_TAG_H / 2), pw);
     }
   else
     {
      Show(hline, false);
      Show(ptag, false);
     }
   ChartRedraw(g_chart);
  }

//+------------------------------------------------------------------+
//| Indicator events                                                 |
//+------------------------------------------------------------------+
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpFontSize < 6 || InpFontSize > 14)
     {
      Print(DLT_NAME, ": the font size must be from 6 to 14.");
      return INIT_PARAMETERS_INCORRECT;
     }
   IndicatorSetString(INDICATOR_SHORTNAME, " ");   // no name over the axis labels
   IndicatorSetInteger(INDICATOR_HEIGHT, 20);      // a program that adds it with ChartIndicatorAdd gets the same height
   IndicatorSetInteger(INDICATOR_DIGITS, 0);
   IndicatorSetInteger(INDICATOR_LEVELS, 0);
   if(InpInstance < 0)
     {
      Print(DLT_NAME, ": the instance number must be 0 or more.");
      return INIT_PARAMETERS_INCORRECT;
     }
   if(InpServerClock < DLT_CLOCK_AUTO || InpServerClock > DLT_CLOCK_FIXED)
     {
      Print(DLT_NAME, ": unknown server clock setting.");
      return INIT_PARAMETERS_INCORRECT;
     }
   ReadOffsets();
   g_home.Init();
   g_chart      = -1;
   g_window     = -1;
   g_axis_count = 0;
   g_last_total = 0;
   g_tag_on     = false;
   FindChart();   // a copy added from another chart finds it later, from its first tick or chart event
   EventSetTimer(5);
   return INIT_SUCCEEDED;
  }
//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   if(g_chart >= 0)
     {
      ObjectsDeleteAll(g_chart, DLT_PREFIX);
      // A timeframe or input change starts this indicator again at once: leave the chart as it is.
      // Removed for good, the server-time scale comes back (mouse events stay on: other programs may use them).
      if(reason != REASON_CHARTCHANGE && reason != REASON_PARAMETERS && InpHideServerScale)
         ChartSetInteger(g_chart, CHART_SHOW_DATE_SCALE, true);
      ChartRedraw(g_chart);
     }
   g_home.Release();
  }
//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const int begin, const double &price[])
  {
   bool moved = ReadOffsets();
   if(!FindChart())
      return rates_total;
   if(moved || g_redraw || rates_total != g_last_total || prev_calculated == 0)
     {
      g_last_total = rates_total;
      DrawAxis();
     }
   return rates_total;
  }
//+------------------------------------------------------------------+
//| Timer function: offsets read again every 5 seconds               |
//+------------------------------------------------------------------+
void OnTimer()
  {
   bool moved = ReadOffsets();
   if(FindChart() && (moved || g_redraw))
      DrawAxis();
  }
//+------------------------------------------------------------------+
//| ChartEvent function: chart changes and mouse moves               |
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id == CHARTEVENT_CHART_CHANGE)
     {
      if(FindChart())
         DrawAxis();
     }
   else
      if(id == CHARTEVENT_MOUSE_MOVE && InpCrosshair)
        {
         // The chart is looked up on chart changes and ticks, not on every mouse move.
         if(g_chart < 0 && !FindChart())
            return;
         if(g_redraw)
            DrawAxis();
         MoveCross((int)lparam, (int)dparam);
        }
  }
//+------------------------------------------------------------------+

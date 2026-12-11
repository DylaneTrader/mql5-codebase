//+------------------------------------------------------------------+
//|                                                     BarClock.mq5 |
//|                                                            DeeFX |
//|                           https://www.mql5.com/en/users/mt4egm   |
//+------------------------------------------------------------------+
//| A TradingView-style countdown on an MT5 chart: a tag at the right|
//| edge, just under the current price, coloured like the forming    |
//| candle, that counts down to the close of the bar. A clock in the |
//| lower right corner shows server, local or UTC time with its UTC  |
//| offset.                                                          |
//|                                                                  |
//| How to use: attach it to any chart. It works on every timeframe, |
//| a month included. Times come from TimeTradeServer(), which keeps |
//| running when no quote arrives; when the bar should have closed   |
//| and no new bar has opened (a closed market), the tag says        |
//| "closed". It draws only: no buffers, no trading, objects named   |
//| TVC_*, all removed with the indicator.                           |
//|                                                                  |
//| Added by a script to another chart (iCustom, ChartIndicatorAdd), |
//| a copy's ChartID() is the script's chart. So each copy names     |
//| itself with a number no other copy has and draws on the chart    |
//| whose indicator list shows that name. A script that adds it to   |
//| several charts passes a different "Instance number" each time:   |
//| for the same symbol, timeframe and inputs MT5 returns the copy   |
//| it already has.                                                  |
//+------------------------------------------------------------------+
#property copyright   "DeeFX"
#property link        "https://www.mql5.com/en/users/mt4egm"
#property version     "1.00"
#property description "Countdown to the bar close beside the price, as on TradingView."
#property description "Optional clock in a corner: server, local or UTC time."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

enum ENUM_BC_CLOCK
  {
   BC_CLOCK_OFF    = 0,   // Off
   BC_CLOCK_SERVER = 1,   // Server time
   BC_CLOCK_LOCAL  = 2,   // This computer's time
   BC_CLOCK_UTC    = 3    // UTC
  };
//+------------------------------------------------------------------+
//| Input parameters                                                 |
//+------------------------------------------------------------------+
input int           InpInstance   = 0;                 // Instance number (set by a script, leave 0)
input group "Countdown"
input bool          InpCountdown  = true;              // Show the countdown beside the price
input group "Clock"
input ENUM_BC_CLOCK InpClock      = BC_CLOCK_SERVER;   // Clock in the lower right corner
input group "Display"
input color         InpUpColor    = C'8,153,129';      // Tag colour while the bar is up
input color         InpDownColor  = C'242,54,69';      // Tag colour while the bar is down
input color         InpTagText    = clrWhite;          // Tag text colour
input color         InpClockColor = clrNONE;           // Clock text colour (None = the chart's text colour)
input int           InpFontSize   = 8;                 // Font size (6 to 16)

#define BC_PREFIX "TVC_"
#define BC_TAG    "TVC_tag"
#define BC_TEXT   "TVC_txt"
#define BC_CLOCK  "TVC_clock"
#define BC_FONT   "Arial"
#define BC_NAME   "Bar Clock"

//--- the chart this copy draws on, -1 = not found yet
long   g_chart      = -1;
//--- this copy's own short name: the name plus a number no other copy has
string g_name       = "";
//--- texts last written, so an object is only touched when it changes
string g_last_text  = "";
string g_last_clock = "";
//--- tag size in pixels
int    g_tag_w      = 60;
int    g_tag_h      = 16;
//+------------------------------------------------------------------+
//| A number no other copy in this terminal session has              |
//| (a random number is not enough: every copy starts alike)         |
//+------------------------------------------------------------------+
long NextTag(void)
  {
   string n = "BarClock_seq";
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
//+------------------------------------------------------------------+
//| True when chart c shows this copy's name in its indicator list   |
//+------------------------------------------------------------------+
bool Lists(const long c)
  {
   if(ChartSymbol(c) != _Symbol || ChartPeriod(c) != _Period)
      return false;
   for(int i = ChartIndicatorsTotal(c, 0) - 1; i >= 0; i--)
      if(ChartIndicatorName(c, 0, i) == g_name)
         return true;
   return false;
  }
//+------------------------------------------------------------------+
//| The chart whose indicator list shows this copy's name, or -1.    |
//| The chart it had is asked first: other charts are searched only  |
//| when it is gone, so a terminal with many charts is not queried   |
//| on every timer event.                                            |
//+------------------------------------------------------------------+
long FindChart(void)
  {
   if(g_chart >= 0 && Lists(g_chart))
      return g_chart;
   for(long c = ChartFirst(); c >= 0; c = ChartNext(c))
      if(c != g_chart && Lists(c))
         return c;
   return -1;
  }
//+------------------------------------------------------------------+
//| Finds this copy's chart again; false while there is none         |
//+------------------------------------------------------------------+
bool Home(void)
  {
   long found = FindChart();
   if(found != g_chart)
     {
      if(g_chart >= 0)
        {
         ObjectsDeleteAll(g_chart, BC_PREFIX);
         ChartRedraw(g_chart);
        }
      g_chart = found;
      g_last_text = "";
      g_last_clock = "";
     }
   return g_chart >= 0;
  }
//+------------------------------------------------------------------+
//| Open time of the bar after the one that opened at open           |
//| (a month is not a fixed span)                                    |
//+------------------------------------------------------------------+
datetime NextBarOpen(const datetime open, const ENUM_TIMEFRAMES tf)
  {
   if(tf == PERIOD_MN1)
     {
      MqlDateTime d;
      TimeToStruct(open, d);
      d.mon++;
      if(d.mon > 12)
        {
         d.mon = 1;
         d.year++;
        }
      d.day = 1;
      d.hour = 0;
      d.min = 0;
      d.sec = 0;
      return StructToTime(d);
     }
   return open + PeriodSeconds(tf);
  }
//+------------------------------------------------------------------+
//| "4:59" under an hour, "2:04:59" under a day, "3d 02:04" above    |
//+------------------------------------------------------------------+
string Span(long sec)
  {
   if(sec < 0)
      sec = 0;
   long d = sec / 86400, h = (sec % 86400) / 3600, m = (sec % 3600) / 60, s = sec % 60;
   if(d > 0)
      return StringFormat("%I64dd %02I64d:%02I64d", d, h, m);
   if(h > 0)
      return StringFormat("%I64d:%02I64d:%02I64d", h, m, s);
   return StringFormat("%I64d:%02I64d", m, s);
  }
//+------------------------------------------------------------------+
//| A UTC offset as "UTC+2", "UTC-4:30" or "UTC"                     |
//+------------------------------------------------------------------+
string OffsetText(const long sec)
  {
   if(sec == 0)
      return "UTC";
   string sign = (sec > 0 ? "+" : "-");
   long a = MathAbs(sec), h = a / 3600, m = (a % 3600) / 60;
   return (m == 0 ? StringFormat("UTC%s%I64d", sign, h) : StringFormat("UTC%s%I64d:%02I64d", sign, h, m));
  }
//+------------------------------------------------------------------+
//| An offset rounded to the nearest quarter hour                    |
//+------------------------------------------------------------------+
long RoundOffset(const long sec)
  {
   return (long)MathRound(sec / 900.0) * 900;
  }
//+------------------------------------------------------------------+
//| Common settings of every object this indicator creates           |
//+------------------------------------------------------------------+
void Prep(const string name)
  {
   ObjectSetInteger(g_chart, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(g_chart, name, OBJPROP_HIDDEN, true);
   ObjectSetInteger(g_chart, name, OBJPROP_BACK, false);
   ObjectSetInteger(g_chart, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
  }
//+------------------------------------------------------------------+
//| Tag size from the widest text it can show                        |
//+------------------------------------------------------------------+
void MeasureTag(void)
  {
   uint w = 0, h = 0;
   if(TextSetFont(BC_FONT, -InpFontSize * 10, 0) && TextGetSize("0d 00:00:00", w, h) && w > 0)
     {
      g_tag_w = (int)w + 8;
      g_tag_h = (int)h + 4;
     }
   else
     {
      g_tag_w = InpFontSize * 9;
      g_tag_h = InpFontSize * 2 + 2;
     }
  }
//+------------------------------------------------------------------+
//| The countdown tag at the right edge, under the current price     |
//+------------------------------------------------------------------+
void DrawCountdown(void)
  {
   if(!InpCountdown || Bars(_Symbol, _Period) < 1)
      return;
   datetime open = iTime(_Symbol, _Period, 0);
   double   o = iOpen(_Symbol, _Period, 0), c = iClose(_Symbol, _Period, 0);
   if(open == 0 || c <= 0)
      return;
   long left = (long)NextBarOpen(open, _Period) - (long)TimeTradeServer();
   string text = (left < 0 ? "closed" : Span(left));
   int x = 0, y = 0;
   if(!ChartTimePriceToXY(g_chart, 0, open, c, x, y))
      return;
//--- CHART_WIDTH_IN_PIXELS is the plot area, without the price scale
   int width  = (int)ChartGetInteger(g_chart, CHART_WIDTH_IN_PIXELS);
   int height = (int)ChartGetInteger(g_chart, CHART_HEIGHT_IN_PIXELS, 0);
   int tx = width - g_tag_w - 1;
   int ty = MathMax(0, MathMin(height - g_tag_h, y + 2));
   color bg = (c >= o ? InpUpColor : InpDownColor);
   if(ObjectFind(g_chart, BC_TAG) < 0)
     {
      if(!ObjectCreate(g_chart, BC_TAG, OBJ_RECTANGLE_LABEL, 0, 0, 0))
        {
         Print(BC_NAME, ": the tag was not created, error ", GetLastError());
         return;
        }
      Prep(BC_TAG);
      ObjectSetInteger(g_chart, BC_TAG, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(g_chart, BC_TAG, OBJPROP_WIDTH, 1);
     }
   if(ObjectFind(g_chart, BC_TEXT) < 0)
     {
      if(!ObjectCreate(g_chart, BC_TEXT, OBJ_LABEL, 0, 0, 0))
        {
         Print(BC_NAME, ": the tag text was not created, error ", GetLastError());
         return;
        }
      Prep(BC_TEXT);
      ObjectSetInteger(g_chart, BC_TEXT, OBJPROP_ANCHOR, ANCHOR_CENTER);
      ObjectSetString(g_chart, BC_TEXT, OBJPROP_FONT, BC_FONT);
      ObjectSetInteger(g_chart, BC_TEXT, OBJPROP_FONTSIZE, InpFontSize);
     }
   ObjectSetInteger(g_chart, BC_TAG, OBJPROP_XDISTANCE, tx);
   ObjectSetInteger(g_chart, BC_TAG, OBJPROP_YDISTANCE, ty);
   ObjectSetInteger(g_chart, BC_TAG, OBJPROP_XSIZE, g_tag_w);
   ObjectSetInteger(g_chart, BC_TAG, OBJPROP_YSIZE, g_tag_h);
   ObjectSetInteger(g_chart, BC_TAG, OBJPROP_BGCOLOR, bg);
   ObjectSetInteger(g_chart, BC_TAG, OBJPROP_COLOR, bg);
   ObjectSetInteger(g_chart, BC_TEXT, OBJPROP_XDISTANCE, tx + g_tag_w / 2);
   ObjectSetInteger(g_chart, BC_TEXT, OBJPROP_YDISTANCE, ty + g_tag_h / 2);
   ObjectSetInteger(g_chart, BC_TEXT, OBJPROP_COLOR, InpTagText);
   if(text != g_last_text)
     {
      ObjectSetString(g_chart, BC_TEXT, OBJPROP_TEXT, text);
      g_last_text = text;
     }
  }
//+------------------------------------------------------------------+
//| The clock in the lower right corner                              |
//+------------------------------------------------------------------+
void DrawClock(void)
  {
   if(InpClock == BC_CLOCK_OFF)
      return;
   datetime gmt = TimeGMT(), t = gmt;
   long off = 0;
   if(InpClock == BC_CLOCK_SERVER)
     {
      t = TimeTradeServer();
      off = RoundOffset((long)t - (long)gmt);
     }
   if(InpClock == BC_CLOCK_LOCAL)
     {
      t = TimeLocal();
      off = RoundOffset((long)t - (long)gmt);
     }
   string text = TimeToString(t, TIME_SECONDS) + " (" + OffsetText(off) + ")";
   if(InpClock == BC_CLOCK_SERVER)
      text = "Server " + text;
   if(ObjectFind(g_chart, BC_CLOCK) < 0)
     {
      if(!ObjectCreate(g_chart, BC_CLOCK, OBJ_LABEL, 0, 0, 0))
        {
         Print(BC_NAME, ": the clock was not created, error ", GetLastError());
         return;
        }
      Prep(BC_CLOCK);
      ObjectSetInteger(g_chart, BC_CLOCK, OBJPROP_CORNER, CORNER_RIGHT_LOWER);
      ObjectSetInteger(g_chart, BC_CLOCK, OBJPROP_ANCHOR, ANCHOR_RIGHT_LOWER);
      ObjectSetInteger(g_chart, BC_CLOCK, OBJPROP_XDISTANCE, 6);
      ObjectSetInteger(g_chart, BC_CLOCK, OBJPROP_YDISTANCE, 4);
      ObjectSetString(g_chart, BC_CLOCK, OBJPROP_FONT, BC_FONT);
      ObjectSetInteger(g_chart, BC_CLOCK, OBJPROP_FONTSIZE, InpFontSize);
     }
   color col = (InpClockColor == clrNONE ? (color)ChartGetInteger(g_chart, CHART_COLOR_FOREGROUND) : InpClockColor);
   ObjectSetInteger(g_chart, BC_CLOCK, OBJPROP_COLOR, col);
   if(text != g_last_clock)
     {
      ObjectSetString(g_chart, BC_CLOCK, OBJPROP_TEXT, text);
      g_last_clock = text;
     }
  }
//+------------------------------------------------------------------+
//| Redraws everything on this copy's chart                          |
//+------------------------------------------------------------------+
void Refresh(void)
  {
   if(!Home())
      return;
   DrawCountdown();
   DrawClock();
   ChartRedraw(g_chart);
  }
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit(void)
  {
   if(InpFontSize < 6 || InpFontSize > 16)
     {
      Print(BC_NAME, ": the font size must be from 6 to 16.");
      return INIT_PARAMETERS_INCORRECT;
     }
   if(InpInstance < 0)
     {
      Print(BC_NAME, ": the instance number must be 0 or more.");
      return INIT_PARAMETERS_INCORRECT;
     }
   if(InpClock < BC_CLOCK_OFF || InpClock > BC_CLOCK_UTC)
     {
      Print(BC_NAME, ": unknown clock setting.");
      return INIT_PARAMETERS_INCORRECT;
     }
   g_name = BC_NAME + " " + IntegerToString(NextTag());
   IndicatorSetString(INDICATOR_SHORTNAME, g_name);
   g_chart = -1;
   g_last_text = "";
   g_last_clock = "";
   MeasureTag();
   if(!EventSetMillisecondTimer(250))
      Print(BC_NAME, ": no timer, the countdown moves with quotes only.");
   Refresh();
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
      ObjectsDeleteAll(g_chart, BC_PREFIX);
      ChartRedraw(g_chart);
     }
  }
//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const int begin, const double &price[])
  {
   Refresh();
   return rates_total;
  }
//+------------------------------------------------------------------+
//| Timer function: the countdown moves every quarter second         |
//+------------------------------------------------------------------+
void OnTimer(void)
  {
   Refresh();
  }
//+------------------------------------------------------------------+
//| ChartEvent function: scroll, zoom and resize move the tag        |
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id == CHARTEVENT_CHART_CHANGE)
      Refresh();
  }
//+------------------------------------------------------------------+

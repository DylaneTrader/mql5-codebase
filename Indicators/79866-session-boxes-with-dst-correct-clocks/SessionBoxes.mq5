//+------------------------------------------------------------------+
//|                                                 SessionBoxes.mq5 |
//|                                                     Erhan Partal |
//+------------------------------------------------------------------+
#property copyright "Erhan Partal"
#property version   "1.00"
#property description "Tokyo, London and New York session boxes with high/low range,"
#property description "drawn on the broker chart with each city's own DST rules,"
#property description "plus a live clock panel: server, UTC, London, New York, Tokyo."
#property indicator_chart_window
#property indicator_plots 0
//+------------------------------------------------------------------+
//| Broker server clock models                                       |
//+------------------------------------------------------------------+
enum ENUM_SERVER_CLOCK
  {
   CLOCK_NY7   = 0, // New York + 7h (GMT+2/+3, US DST) - most MT5 brokers
   CLOCK_FIXED = 1  // Fixed: today's server offset for all history
  };
//--- input parameters
input ENUM_SERVER_CLOCK InpClock      = CLOCK_NY7;       // Broker server clock
input int               InpDays       = 3;               // Days to draw
input bool              InpTokyo      = true;            // Tokyo 09:00-18:00 JST
input bool              InpLondon     = true;            // London 08:00-17:00 local
input bool              InpNewYork    = true;            // New York 08:00-17:00 local
input color             InpTokyoClr   = C'100,150,230';  // Tokyo box color
input color             InpLondonClr  = C'90,200,130';   // London box color
input color             InpNewYorkClr = C'240,150,80';   // New York box color
input bool              InpPanel      = true;            // Clock panel
//--- constants
#define PREFIX "SBX_"
#define HOUR   3600
#define DAY    86400
//--- time of the last processed bar
datetime ExtLastBar = 0;
//+------------------------------------------------------------------+
//| Build a date from year, month and day                            |
//+------------------------------------------------------------------+
datetime MakeDate(const int year, const int month, const int day)
  {
   MqlDateTime s;
   ZeroMemory(s);
   s.year = year;
   s.mon  = month;
   s.day  = day;
   return(StructToTime(s));
  }
//+------------------------------------------------------------------+
//| N-th Sunday of a month (00:00)                                   |
//+------------------------------------------------------------------+
datetime NthSunday(const int year, const int month, const int n)
  {
   datetime first = MakeDate(year, month, 1);
   MqlDateTime s;
   TimeToStruct(first, s);
   return(first + ((7 - s.day_of_week) % 7 + 7 * (n - 1)) * DAY);
  }
//+------------------------------------------------------------------+
//| Last Sunday of a month (00:00)                                   |
//+------------------------------------------------------------------+
datetime LastSunday(const int year, const int month)
  {
   datetime last_day = (month == 12 ? MakeDate(year + 1, 1, 1) : MakeDate(year, month + 1, 1)) - DAY;
   MqlDateTime s;
   TimeToStruct(last_day, s);
   return(last_day - s.day_of_week * DAY);
  }
//+------------------------------------------------------------------+
//| US DST: 2nd Sunday of March to 1st Sunday of November            |
//+------------------------------------------------------------------+
bool UsDst(const datetime utc)
  {
   MqlDateTime s;
   TimeToStruct(utc, s);
   return(utc >= NthSunday(s.year, 3, 2) + 7 * HOUR && utc < NthSunday(s.year, 11, 1) + 6 * HOUR);
  }
//+------------------------------------------------------------------+
//| EU DST: last Sunday of March to last Sunday of October           |
//+------------------------------------------------------------------+
bool EuDst(const datetime utc)
  {
   MqlDateTime s;
   TimeToStruct(utc, s);
   return(utc >= LastSunday(s.year, 3) + HOUR && utc < LastSunday(s.year, 10) + HOUR);
  }
//+------------------------------------------------------------------+
//| New York offset from UTC in hours                                |
//+------------------------------------------------------------------+
int NewYorkOffset(const datetime utc)
  {
   return(UsDst(utc) ? -4 : -5);
  }
//+------------------------------------------------------------------+
//| London offset from UTC in hours                                  |
//+------------------------------------------------------------------+
int LondonOffset(const datetime utc)
  {
   return(EuDst(utc) ? 1 : 0);
  }
//+------------------------------------------------------------------+
//| Today's server offset from UTC in hours                          |
//+------------------------------------------------------------------+
int FixedOffset()
  {
   return((int)MathRound((double)(TimeTradeServer() - TimeGMT()) / HOUR));
  }
//+------------------------------------------------------------------+
//| Server offset from UTC in hours at a given UTC time              |
//+------------------------------------------------------------------+
int ServerOffset(const datetime utc)
  {
   return(InpClock == CLOCK_NY7 ? NewYorkOffset(utc) + 7 : FixedOffset());
  }
//+------------------------------------------------------------------+
//| UTC to server time                                               |
//+------------------------------------------------------------------+
datetime UtcToServer(const datetime utc)
  {
   return(utc + ServerOffset(utc) * HOUR);
  }
//+------------------------------------------------------------------+
//| Server time to UTC                                               |
//+------------------------------------------------------------------+
datetime ServerToUtc(const datetime server)
  {
   return(server - ServerOffset(server - 2 * HOUR) * HOUR);
  }
//+------------------------------------------------------------------+
//| Draw one session box with its high-low range and label           |
//+------------------------------------------------------------------+
void DrawSession(const string name, const datetime utc_day, const int open_hour, const int close_hour,
                 const int local_offset, const color clr)
  {
//--- session bounds: city local hours -> UTC -> server time
   datetime start = UtcToServer(utc_day + (open_hour - local_offset) * HOUR);
   datetime end   = UtcToServer(utc_day + (close_hour - local_offset) * HOUR);
   datetime now   = TimeCurrent();
   if(start > now)
      return;
//--- high and low of the bars inside the session (weekends have none)
   double high[], low[];
   datetime last = MathMin(end, now) - 1;
   if(CopyHigh(_Symbol, _Period, start, last, high) <= 0 || CopyLow(_Symbol, _Period, start, last, low) <= 0)
      return;
   double session_high = high[ArrayMaximum(high)];
   double session_low  = low[ArrayMinimum(low)];
   string id = PREFIX + "S_" + name + TimeToString(utc_day, TIME_DATE);
//--- box
   ObjectCreate(0, id, OBJ_RECTANGLE, 0, start, session_high, end, session_low);
   ObjectSetInteger(0, id, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, id, OBJPROP_WIDTH, 2);
   ObjectSetInteger(0, id, OBJPROP_FILL, false);
   ObjectSetInteger(0, id, OBJPROP_BACK, true);
   ObjectSetInteger(0, id, OBJPROP_SELECTABLE, false);
//--- label: London below its box, the others above
   bool below = (name == "London");
   double price = below ? session_low : session_high;
   string label = id + "_t";
   ObjectCreate(0, label, OBJ_TEXT, 0, start, price);
   ObjectSetString(0, label, OBJPROP_TEXT, StringFormat(" %s %02d:00-%02d:00  range %s", name, open_hour, close_hour,
                   DoubleToString(session_high - session_low, _Digits)));
   ObjectSetInteger(0, label, OBJPROP_ANCHOR, below ? ANCHOR_LEFT_UPPER : ANCHOR_LEFT_LOWER);
   ObjectSetInteger(0, label, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, label, OBJPROP_FONTSIZE, 8);
   ObjectSetInteger(0, label, OBJPROP_SELECTABLE, false);
  }
//+------------------------------------------------------------------+
//| Redraw the session boxes of the last InpDays days                |
//+------------------------------------------------------------------+
void DrawSessions()
  {
   datetime today = ServerToUtc(TimeCurrent());
   today -= today % DAY;
   ObjectsDeleteAll(0, PREFIX + "S_");
   for(int d = InpDays - 1; d >= 0; d--)
     {
      datetime day  = today - d * DAY;
      datetime noon = day + 12 * HOUR;
      //--- each city's DST state is taken at noon UTC of that day
      if(InpTokyo)
         DrawSession("Tokyo", day, 9, 18, 9, InpTokyoClr);
      if(InpLondon)
         DrawSession("London", day, 8, 17, LondonOffset(noon), InpLondonClr);
      if(InpNewYork)
         DrawSession("New York", day, 8, 17, NewYorkOffset(noon), InpNewYorkClr);
     }
  }
//+------------------------------------------------------------------+
//| Clock panel background in the chart's own colors                 |
//+------------------------------------------------------------------+
void PanelBackground()
  {
   string id = PREFIX + "panel_bg";
   if(ObjectFind(0, id) < 0)
     {
      ObjectCreate(0, id, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, id, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, id, OBJPROP_XDISTANCE, 4);
      ObjectSetInteger(0, id, OBJPROP_YDISTANCE, 18);
      ObjectSetInteger(0, id, OBJPROP_XSIZE, 210);
      ObjectSetInteger(0, id, OBJPROP_YSIZE, 100);
      ObjectSetInteger(0, id, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, id, OBJPROP_SELECTABLE, false);
     }
//--- follow the chart's color scheme, also after the user changes it
   ObjectSetInteger(0, id, OBJPROP_BGCOLOR, ChartGetInteger(0, CHART_COLOR_BACKGROUND));
   ObjectSetInteger(0, id, OBJPROP_COLOR, ChartGetInteger(0, CHART_COLOR_FOREGROUND));
  }
//+------------------------------------------------------------------+
//| One text row of the clock panel                                  |
//+------------------------------------------------------------------+
void PanelLine(const int row, const string text)
  {
   string id = PREFIX + "panel" + IntegerToString(row);
   if(ObjectFind(0, id) < 0)
     {
      ObjectCreate(0, id, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, id, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, id, OBJPROP_XDISTANCE, 12);
      ObjectSetInteger(0, id, OBJPROP_YDISTANCE, 24 + row * 18);
      ObjectSetInteger(0, id, OBJPROP_FONTSIZE, 10);
      ObjectSetString(0, id, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, id, OBJPROP_SELECTABLE, false);
     }
   ObjectSetInteger(0, id, OBJPROP_COLOR, ChartGetInteger(0, CHART_COLOR_FOREGROUND));
   ObjectSetString(0, id, OBJPROP_TEXT, text);
  }
//+------------------------------------------------------------------+
//| Time as HH:MM                                                    |
//+------------------------------------------------------------------+
string Clock(const datetime time)
  {
   return(TimeToString(time, TIME_MINUTES));
  }
//+------------------------------------------------------------------+
//| Update the clock panel                                           |
//+------------------------------------------------------------------+
void DrawPanel()
  {
   if(!InpPanel)
      return;
   PanelBackground();
   datetime server = TimeCurrent();
   datetime utc    = ServerToUtc(server);
   int server_offset = ServerOffset(utc);
   int london_offset = LondonOffset(utc);
   int ny_offset     = NewYorkOffset(utc);
   PanelLine(0, StringFormat("Server   %s  (UTC%+d)", Clock(server), server_offset));
   PanelLine(1, StringFormat("UTC      %s", Clock(utc)));
   PanelLine(2, StringFormat("London   %s  (%s)", Clock(utc + london_offset * HOUR), london_offset == 1 ? "BST" : "GMT"));
   PanelLine(3, StringFormat("New York %s  (%s)", Clock(utc + ny_offset * HOUR), ny_offset == -4 ? "EDT" : "EST"));
   PanelLine(4, StringFormat("Tokyo    %s  (JST)", Clock(utc + 9 * HOUR)));
  }
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- the panel clock ticks every second, also without new quotes
   EventSetTimer(1);
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0, PREFIX);
  }
//+------------------------------------------------------------------+
//| Timer function                                                   |
//+------------------------------------------------------------------+
void OnTimer()
  {
   static int seconds = 0;
//--- boxes every 30 seconds, the clock every second
   if(++seconds % 30 == 0)
      DrawSessions();
   DrawPanel();
   ChartRedraw();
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
//--- redraw on a new bar or a full recalculation
   datetime bar = time[rates_total - 1];
   if(bar != ExtLastBar || prev_calculated == 0)
     {
      ExtLastBar = bar;
      DrawSessions();
      DrawPanel();
      ChartRedraw();
     }
   return(rates_total);
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//|                                              BrokerTimeLines.mq5 |
//|                                         Muhammad Muqeem Korejo   |
//|                                                                  |
//| Draws vertical lines at a local time of New York, London,        |
//| Frankfurt, Sydney, Tokyo, UTC or the broker's own clock, on      |
//| every day, with the right summer time for every date, and shows  |
//| a clock panel with the time in each zone and the next clock      |
//| change. Uses BrokerTime.mqh (the converter class, in the same    |
//| folder).                                                         |
//+------------------------------------------------------------------+
#property copyright "Muhammad Muqeem Korejo"
#property version   "1.00"
#property description "Session lines at a local time of New York, London, Frankfurt, Sydney or Tokyo, with the right summer time on every date."
#property description "Clock panel: broker time, UTC and the five zones, the next clock change, and the weeks in which the USA and Europe differ."
#property description "The broker's clock is found from the Friday closes of the chart's history (it also works in the Strategy Tester)."
#property indicator_chart_window
#property indicator_buffers 1
#property indicator_plots   0

#include "BrokerTime.mqh"

enum ENUM_CLOCK
  {
   CLOCK_AUTO  = 0, // Find it from the Friday closes of the history
   CLOCK_US    = 1, // GMT+2 / GMT+3, summer time on the US dates (New York + 7 hours)
   CLOCK_EU    = 2, // GMT+2 / GMT+3, summer time on the European dates
   CLOCK_FIXED = 3  // A fixed GMT offset (no summer time)
  };
enum ENUM_LINE_ZONE
  {
   LZ_NEW_YORK  = 0, // New York
   LZ_LONDON    = 1, // London
   LZ_FRANKFURT = 2, // Frankfurt (Central Europe)
   LZ_SYDNEY    = 3, // Sydney
   LZ_TOKYO     = 4, // Tokyo
   LZ_UTC       = 5, // UTC
   LZ_SERVER    = 6  // Broker server time
  };

input group "The broker's clock"
input ENUM_CLOCK InpClock       = CLOCK_AUTO;  // How to know the broker's clock
input double     InpFixedOffset = 0.0;         // Fixed clock: GMT offset in hours
input string     InpClockSymbol = "";          // Symbol for the automatic search (empty = this chart; a currency pair)

input group "Line 1"
input bool           InpL1Show   = true;           // Show line 1
input ENUM_LINE_ZONE InpL1Zone   = LZ_LONDON;      // Zone
input int            InpL1Hour   = 8;              // Hour (local time of the zone)
input int            InpL1Minute = 0;              // Minute
input string         InpL1Text   = "London 08:00"; // Text
input color          InpL1Color  = clrDodgerBlue;  // Colour

input group "Line 2"
input bool           InpL2Show   = true;
input ENUM_LINE_ZONE InpL2Zone   = LZ_NEW_YORK;
input int            InpL2Hour   = 8;
input int            InpL2Minute = 0;
input string         InpL2Text   = "New York 08:00";
input color          InpL2Color  = clrOrangeRed;

input group "Line 3"
input bool           InpL3Show   = true;
input ENUM_LINE_ZONE InpL3Zone   = LZ_NEW_YORK;
input int            InpL3Hour   = 17;
input int            InpL3Minute = 0;
input string         InpL3Text   = "New York 17:00 (day end)";
input color          InpL3Color  = clrSilver;

input group "Lines and panel"
input int        InpDays        = 20;          // Days back (the lines of the last days)
input bool       InpSkipWeekend = true;        // No lines on Saturday and Sunday (of the zone)
input ENUM_LINE_STYLE InpStyle  = STYLE_DOT;   // Line style
input bool       InpPanel       = true;        // Show the clock panel
input ENUM_BASE_CORNER InpCorner = CORNER_LEFT_UPPER; // Panel corner
input int        InpX           = 12;          // Panel: horizontal offset
input int        InpY           = 24;          // Panel: vertical offset
input int        InpFont        = 9;           // Panel: font size

#define BTL_PREFIX "BTL_"

double      g_dummy[];
CBrokerTime g_bt;
bool        g_draw = true;
bool        g_found = false;          // the clock came from the history (automatic search)
int         g_tries = 0;
datetime    g_lastDraw = 0;           // the server day of the last drawing of the lines
string      g_clockText = "";

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpDays < 1 || InpDays > 400 || InpL1Hour < 0 || InpL1Hour > 23 || InpL2Hour < 0 || InpL2Hour > 23 || InpL3Hour < 0 || InpL3Hour > 23 ||
      InpL1Minute < 0 || InpL1Minute > 59 || InpL2Minute < 0 || InpL2Minute > 59 || InpL3Minute < 0 || InpL3Minute > 59 || InpFont < 6)
     {
      Print("Broker Time Lines: please check the inputs (hours 0-23, minutes 0-59, days 1-400).");
      return INIT_PARAMETERS_INCORRECT;
     }
   SetIndexBuffer(0, g_dummy, INDICATOR_CALCULATIONS);
   ObjectsDeleteAll(0, BTL_PREFIX + "P");   // the panel is drawn from the start (a chart template can bring old, wrongly ordered objects)
   g_draw =!MQLInfoInteger(MQL_TESTER) || MQLInfoInteger(MQL_VISUAL_MODE);
   SetupClock();
   IndicatorSetString(INDICATOR_SHORTNAME, "Broker Time Lines");
   EventSetTimer(1);
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0, BTL_PREFIX);
   ChartRedraw();
  }

//--- the broker's clock: by hand, or found from the history (tried again until the history is there)
void SetupClock()
  {
   switch(InpClock)
     {
      case CLOCK_US:    g_bt.SetServer(BT_SERVER_US);                  g_clockText = "GMT+2 / GMT+3, US dates"; break;
      case CLOCK_EU:    g_bt.SetServer(BT_SERVER_EU);                  g_clockText = "GMT+2 / GMT+3, EU dates"; break;
      case CLOCK_FIXED: g_bt.SetServer(BT_SERVER_FIXED, InpFixedOffset); g_clockText = g_bt.OffsetText((long)MathRound(InpFixedOffset * 3600.0)) + " fixed"; break;
      default:
        {
         string sym = InpClockSymbol == "" ? _Symbol : InpClockSymbol;
         if(g_bt.DetectFromHistory(sym))
           {
            g_found = true;
            string kind = g_bt.ServerMode() == BT_SERVER_US ? "GMT+2 / GMT+3, US dates" : (g_bt.ServerMode() == BT_SERVER_EU ? "GMT+2 / GMT+3, EU dates" :
                          g_bt.OffsetText((long)MathRound(g_bt.ServerFixedOffsetHours() * 3600.0)) + " fixed");
            g_clockText = StringFormat("%s (%.0f %% of the Friday closes)", kind, 100.0 * g_bt.Confidence());
           }
         else
           {
            g_found = false;
            g_clockText = "searching in the history ...";
           }
        }
     }
  }

ENUM_BT_ZONE ToZone(const ENUM_LINE_ZONE z)
  {
   switch(z)
     {
      case LZ_NEW_YORK:  return BT_NEW_YORK;
      case LZ_LONDON:    return BT_LONDON;
      case LZ_FRANKFURT: return BT_FRANKFURT;
      case LZ_SYDNEY:    return BT_SYDNEY;
      case LZ_TOKYO:     return BT_TOKYO;
      case LZ_UTC:       return BT_UTC;
     }
   return BT_SERVER;
  }

//+------------------------------------------------------------------+
//| The lines of one definition, for the last days                   |
//+------------------------------------------------------------------+
void DrawLine(const int idx, const bool show, const ENUM_LINE_ZONE lz, const int hour, const int minute, const string text, const color clr, const long nowUtc)
  {
   if(!show)
      return;
   ENUM_BT_ZONE zone = ToZone(lz);
   //--- today's date in that zone, then one date after the other, back in time
   MqlDateTime today;
   TimeToStruct(g_bt.UtcToZone(zone, nowUtc), today);
   long dayStart = (long)StructToTime(today) - (long)(today.hour * 3600 + today.min * 60 + today.sec);
   for(int d = 0; d < InpDays; d++)
     {
      long day = dayStart - (long)d * 86400;
      MqlDateTime dt;
      TimeToStruct((datetime)day, dt);
      if(InpSkipWeekend && (dt.day_of_week == 0 || dt.day_of_week == 6))
         continue;
      datetime at = g_bt.ZoneTimeToServer(zone, dt.year, dt.mon, dt.day, hour, minute);
      string name = BTL_PREFIX + "L" + IntegerToString(idx) + "_" + IntegerToString(d);
      if(ObjectFind(0, name) < 0)
         ObjectCreate(0, name, OBJ_VLINE, 0, at, 0);
      ObjectSetInteger(0, name, OBJPROP_TIME, at);
      ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, name, OBJPROP_STYLE, InpStyle);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetString(0, name, OBJPROP_TEXT, text);
      ObjectSetString(0, name, OBJPROP_TOOLTIP, text + "  " + TimeToString(at, TIME_DATE | TIME_MINUTES) + " server time");
     }
  }

void Label(const string name, const int x, const int y, const string text, const color clr, const bool bold)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
     }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetString(0, name, OBJPROP_TEXT, StringLen(text) > 63 ? StringSubstr(text, 0, 63) : text);   // an object label shows 63 characters
   ObjectSetString(0, name, OBJPROP_FONT, bold ? "Arial Bold" : "Arial");
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpFont);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
  }

string ClockRow(const ENUM_BT_ZONE zone, const long utc)
  {
   datetime local = g_bt.UtcToZone(zone, utc);
   string s = StringFormat("%-9s %s  %s", g_bt.ZoneName(zone), TimeToString(local, TIME_SECONDS), g_bt.Abbreviation(zone, utc));
   long ch = g_bt.NextChange(zone, utc);
   if(ch > 0)
      s += "   change " + TimeToString((datetime)ch, TIME_DATE);
   return s;
  }

void Panel(const long utc)
  {
   if(!InpPanel)
     {
      ObjectsDeleteAll(0, BTL_PREFIX + "P");
      return;
     }
   string rows[12];
   color cols[12];
   int r = 0;
   rows[r] = "Broker Time Lines"; cols[r++] = clrWhite;
   rows[r] = "Clock: " + g_clockText; cols[r++] = g_found || InpClock != CLOCK_AUTO ? clrSilver : clrOrange;
   ENUM_BT_ZONE zs[6] = {BT_SERVER, BT_UTC, BT_NEW_YORK, BT_LONDON, BT_FRANKFURT, BT_SYDNEY};
   for(int i = 0; i < 6; i++)
     {
      rows[r] = ClockRow(zs[i], utc);
      cols[r++] = clrSilver;
     }
   rows[r] = ClockRow(BT_TOKYO, utc); cols[r++] = clrSilver;
   double diff = g_bt.DifferenceHours(BT_NEW_YORK, BT_LONDON, utc);
   rows[r] = StringFormat("New York - London: %.0f hours%s", -diff, diff == -5.0 ? "" : "  (the USA and Europe differ now)");
   cols[r++] = diff == -5.0 ? clrGray : clrOrange;
   //--- live: the terminal's own clocks as a check of the broker clock
   long live;
   if(g_bt.LiveOffsetSeconds(live))
     {
      long model = g_bt.OffsetAt(BT_SERVER, utc);
      rows[r] = live == model ? "Check: the terminal clocks agree with this clock" : "Check: the terminal clocks differ by " + IntegerToString((int)((live - model) / 60)) + " min";
      cols[r++] = live == model ? clrLimeGreen : clrTomato;
     }
   int lineH = InpFont * 2;
   int width = InpFont * 43;
   int height = r * lineH + 10;
   int cw = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS), ch = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);
   int x = InpX, y = InpY;
   if(InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER)
      x = MathMax(6, cw - width - InpX + 6);
   if(InpCorner == CORNER_LEFT_LOWER || InpCorner == CORNER_RIGHT_LOWER)
      y = MathMax(6, ch - height - InpY + 6);
   string bg = BTL_PREFIX + "Pbg";
   if(ObjectFind(0, bg) < 0)
      ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   ObjectSetInteger(0, bg, OBJPROP_BGCOLOR, C'24,28,38');
   ObjectSetInteger(0, bg, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, bg, OBJPROP_COLOR, C'60,66,80');
   ObjectSetInteger(0, bg, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, bg, OBJPROP_HIDDEN, true);
   ObjectSetInteger(0, bg, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(0, bg, OBJPROP_XDISTANCE, x - 6);
   ObjectSetInteger(0, bg, OBJPROP_YDISTANCE, y - 6);
   ObjectSetInteger(0, bg, OBJPROP_XSIZE, width);
   ObjectSetInteger(0, bg, OBJPROP_YSIZE, height);
   for(int i = 0; i < r; i++)
      Label(BTL_PREFIX + "Pr" + IntegerToString(i), x, y + i * lineH, rows[i], cols[i], i == 0);
  }

//+------------------------------------------------------------------+
void OnTimer()
  {
   if(InpClock == CLOCK_AUTO && !g_found && g_tries < 60)
     {
      g_tries++;
      SetupClock();
      g_lastDraw = 0;
     }
   if(!g_draw)
      return;
   datetime server = TimeTradeServer();
   if(server <= 0)
      server = TimeCurrent();
   long utc = g_bt.ServerToUtc((long)server);
   //--- the lines are drawn again when the day changes (or after the clock was found)
   datetime day = (datetime)((long)server - (long)server % 86400);
   if(day != g_lastDraw && (InpClock != CLOCK_AUTO || g_found))
     {
      DrawLine(1, InpL1Show, InpL1Zone, InpL1Hour, InpL1Minute, InpL1Text, InpL1Color, utc);
      DrawLine(2, InpL2Show, InpL2Zone, InpL2Hour, InpL2Minute, InpL2Text, InpL2Color, utc);
      DrawLine(3, InpL3Show, InpL3Zone, InpL3Hour, InpL3Minute, InpL3Text, InpL3Color, utc);
      g_lastDraw = day;
     }
   Panel(utc);
   ChartRedraw();
  }

int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[], const double &open[],
                const double &high[], const double &low[], const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   if(prev_calculated == 0)
      ArrayInitialize(g_dummy, EMPTY_VALUE);
   return rates_total;
  }

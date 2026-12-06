//+------------------------------------------------------------------+
//|                                       SessionTimeHighlighter.mq5 |
//|                                  Copyright 2026, Wyhue Solutions |
//+------------------------------------------------------------------+
//|  WHAT THIS INDICATOR DOES                                        |
//|  Highlights the Asia, London and New York trading sessions and   |
//|  the London/New York overlap on the chart.                       |
//|                                                                  |
//|  WHY IT IS BROKER-INDEPENDENT                                    |
//|  Most session indicators ask you to enter session hours in your  |
//|  broker's server time. That breaks when daylight saving (DST)    |
//|  changes, and again when you switch to a broker with a different |
//|  server time. This indicator defines every session in the local  |
//|  time of its own city (Tokyo, London, New York), applies that    |
//|  city's real DST rules, converts the result to UTC, and finally  |
//|  converts UTC to your broker's server time.                      |
//|                                                                  |
//|  TIME FLOW USED THROUGHOUT THE CODE                              |
//|     City local time  ->  UTC  ->  Broker server time             |
//|                                                                  |
//|  HOW TO USE                                                      |
//|  1. Attach to any chart (M1 to H1 recommended).                  |
//|  2. Leave "Server time mode" on Auto detect. If the boxes look   |
//|     shifted, choose Manual and enter your broker's UTC offset.   |
//|  3. Adjust session hours (in each city's local time) and colors  |
//|     in the inputs if you trade different session definitions.   |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Wyhue Solutions"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Highlights the Asia, London and New York sessions and the London/New York overlap."
#property description "Sessions follow real Tokyo, London and New York local time including daylight saving,"
#property description "so the boxes land in the right place on any broker, whatever its server time."

//--- Draw on the main chart window. The indicator only uses chart
//--- objects (rectangles, text, labels), so no buffers or plots.
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//+------------------------------------------------------------------+
//| Enumerations                                                     |
//+------------------------------------------------------------------+

//--- How the broker's server time offset from UTC is determined
enum ENUM_SERVER_MODE
  {
   SRV_AUTO    = 0, // Auto detect
   SRV_NYCLOSE = 1, // NY-close broker (UTC+2 winter, UTC+3 summer)
   SRV_MANUAL  = 2  // Manual fixed offset
  };

//--- How each session box is drawn
enum ENUM_BOX_MODE
  {
   BOX_HIGHLOW = 0, // Session high/low box
   BOX_FULL    = 1  // Full chart height
  };

//--- Internal list of the city time zones the sessions are based on
enum ENUM_WSH_ZONE
  {
   WSH_TOKYO   = 0, // Tokyo: UTC+9, no daylight saving
   WSH_LONDON  = 1, // London: UTC+0, UTC+1 during UK/EU summer time
   WSH_NEWYORK = 2  // New York: UTC-5, UTC-4 during US summer time
  };

//+------------------------------------------------------------------+
//| Input parameters                                                 |
//+------------------------------------------------------------------+
input group "Server time"
input ENUM_SERVER_MODE InpServerMode   = SRV_AUTO;     // Server time mode
input double           InpManualOffset = 2.0;          // Manual server offset from UTC (hours)

input group "Display"
input int              InpDays         = 10;           // Days of history to draw
input ENUM_BOX_MODE    InpBoxMode      = BOX_HIGHLOW;  // Box style
input bool             InpFill         = true;         // Fill session boxes
input bool             InpShowLabels   = true;         // Show session names on chart
input bool             InpShowPanel    = true;         // Show live status panel
input color            InpTextColor    = clrSilver;    // Label and panel text color
input color            InpActiveColor  = clrLime;      // Panel color for sessions that are open now
input color            InpPanelBg      = C'18,18,24';  // Panel background color
input ENUM_TIMEFRAMES  InpMaxTF        = PERIOD_H1;    // Hide boxes above this timeframe

//--- Session hours are entered in each city's OWN local time,
//--- never in broker time. The indicator does the conversion.
input group "Asia session (Tokyo local time)"
input bool             InpAsiaOn       = true;         // Show Asia
input int              InpAsiaStartH   = 9;            // Start hour
input int              InpAsiaStartM   = 0;            // Start minute
input int              InpAsiaEndH     = 18;           // End hour
input int              InpAsiaEndM     = 0;            // End minute
input color            InpAsiaColor    = C'32,48,78';  // Color

input group "London session (London local time)"
input bool             InpLondonOn     = true;         // Show London
input int              InpLondonStartH = 8;            // Start hour
input int              InpLondonStartM = 0;            // Start minute
input int              InpLondonEndH   = 17;           // End hour
input int              InpLondonEndM   = 0;            // End minute
input color            InpLondonColor  = C'28,62,48';  // Color

input group "New York session (New York local time)"
input bool             InpNYOn         = true;         // Show New York
input int              InpNYStartH     = 8;            // Start hour
input int              InpNYStartM     = 0;            // Start minute
input int              InpNYEndH       = 17;           // End hour
input int              InpNYEndM       = 0;            // End minute
input color            InpNYColor      = C'78,38,38';  // Color

//--- The overlap is calculated automatically from the London and
//--- New York windows above, so it only needs on/off and a color.
input group "London / New York overlap"
input bool             InpOverlapOn    = true;         // Show overlap (dashed outline)
input color            InpOverlapColor = clrGoldenrod; // Color

//+------------------------------------------------------------------+
//| Global constants and variables                                   |
//+------------------------------------------------------------------+

//--- Object name prefixes. Every object this indicator creates starts
//--- with PFX, so all of them can be removed in one call on exit.
#define PFX       "WSH_"     // common prefix for all objects
#define PFX_BOX   "WSH_B_"   // session boxes and their text labels
#define PFX_PANEL "WSH_P_"   // status panel lines

int      g_mode     = SRV_NYCLOSE;  // server mode actually in use after auto detection
int      g_fixedOff = 0;            // fixed server offset in seconds (manual or detected)
datetime g_lastBar  = 0;            // open time of the last processed bar (new bar check)
datetime g_lastDay  = 0;            // current UTC day; old boxes are cleared when it changes

//--- Session index used everywhere: 0 Asia, 1 London, 2 New York, 3 Overlap
string   g_names[4] = {"Asia", "London", "New York", "Overlap"};

//+------------------------------------------------------------------+
//| DATE HELPERS                                                     |
//| Small utilities for building dates and working with calendar     |
//| days. All values are plain datetime (seconds since 1970).        |
//+------------------------------------------------------------------+

//--- Build a datetime from year, month, day, hour and minute
datetime MakeTime(const int y, const int mo, const int d, const int h, const int mi)
  {
   MqlDateTime t;
   ZeroMemory(t);
   t.year = y;
   t.mon  = mo;
   t.day  = d;
   t.hour = h;
   t.min  = mi;
   t.sec  = 0;
   return StructToTime(t);
  }

//--- Day of week for a datetime (0 = Sunday ... 6 = Saturday)
int DayOfWeekOf(const datetime t)
  {
   MqlDateTime s;
   TimeToStruct(t, s);
   return s.day_of_week;
  }

//--- Calendar year of a datetime
int YearOf(const datetime t)
  {
   MqlDateTime s;
   TimeToStruct(t, s);
   return s.year;
  }

//--- Midnight (00:00) of the day that contains t
datetime DayStart(const datetime t)
  {
   return (datetime)(((long)t / 86400) * 86400);
  }

//--- Add (or subtract, if negative) whole days to a datetime.
//--- Uses long arithmetic so negative day counts are safe.
datetime AddDays(const datetime t, const int days)
  {
   return (datetime)((long)t + (long)days * 86400);
  }

//--- Date (00:00) of the n-th Sunday of a month.
//--- Example: NthSunday(2026, 3, 2) = second Sunday of March 2026.
datetime NthSunday(const int y, const int mo, const int n)
  {
   datetime first = MakeTime(y, mo, 1, 0, 0);
   int dow = DayOfWeekOf(first);
   int day = 1 + ((7 - dow) % 7) + 7 * (n - 1);   // first Sunday, then step n-1 weeks
   return MakeTime(y, mo, day, 0, 0);
  }

//--- Date (00:00) of the last Sunday of a month.
//--- Finds the last day of the month, then steps back to Sunday.
datetime LastSunday(const int y, const int mo)
  {
   int ny = y, nm = mo + 1;
   if(nm > 12)
     {
      nm = 1;
      ny++;
     }
   datetime last = MakeTime(ny, nm, 1, 0, 0) - 86400;   // last day of the month
   int dow = DayOfWeekOf(last);
   return last - dow * 86400;
  }

//+------------------------------------------------------------------+
//| DAYLIGHT SAVING RULES                                            |
//| Both functions take a UTC time and return true when that city    |
//| is on summer time at that moment.                                |
//+------------------------------------------------------------------+

//--- United States: summer time runs from the second Sunday of March
//--- at 02:00 local (07:00 UTC) to the first Sunday of November at
//--- 02:00 local (06:00 UTC).
bool IsUSDST(const datetime utc)
  {
   int y = YearOf(utc);
   datetime st = NthSunday(y, 3, 2) + 7 * 3600;
   datetime en = NthSunday(y, 11, 1) + 6 * 3600;
   return (utc >= st && utc < en);
  }

//--- United Kingdom / European Union: summer time runs from the last
//--- Sunday of March at 01:00 UTC to the last Sunday of October at
//--- 01:00 UTC.
bool IsEUDST(const datetime utc)
  {
   int y = YearOf(utc);
   datetime st = LastSunday(y, 3) + 3600;
   datetime en = LastSunday(y, 10) + 3600;
   return (utc >= st && utc < en);
  }

//--- STEP 1 of the time flow: convert a city's local time to UTC.
//--- Session starts are far from the 01:00/02:00 DST switch times, so
//--- checking DST against an approximate UTC value is accurate here.
datetime LocalToUTC(const ENUM_WSH_ZONE z, const datetime local)
  {
//--- Tokyo has no daylight saving: always UTC+9
   if(z == WSH_TOKYO)
      return local - 9 * 3600;

//--- London: UTC+0 in winter, UTC+1 in summer
   if(z == WSH_LONDON)
      return local - (IsEUDST(local) ? 3600 : 0);

//--- New York: UTC-5 in winter, UTC-4 in summer
   int off = IsUSDST(local + 5 * 3600) ? 4 : 5;
   return local + off * 3600;
  }

//+------------------------------------------------------------------+
//| SERVER TIME HELPERS                                              |
//| STEP 2 of the time flow: UTC <-> broker server time.             |
//+------------------------------------------------------------------+

//--- Broker server offset from UTC, in seconds, at a given UTC time.
//--- NY-close brokers (the most common MT5 setup) run UTC+2 in winter
//--- and UTC+3 in summer, switching on the US DST dates, so that the
//--- daily candle always closes at 17:00 New York time.
int ServerOffsetSec(const datetime utc)
  {
   if(g_mode == SRV_NYCLOSE)
      return (IsUSDST(utc) ? 3 : 2) * 3600;
   return g_fixedOff;   // manual or auto-detected fixed offset
  }

//--- Convert a broker server time back to UTC.
//--- First guess UTC using a typical +2h offset, then use that guess
//--- to look up the correct offset for that moment.
datetime ServerToUTC(const datetime srv)
  {
   datetime guess = srv - ServerOffsetSec(srv - 2 * 3600);
   return srv - ServerOffsetSec(guess);
  }

//--- Decide which server time model to use (called on every redraw so
//--- a running chart follows DST changes and reconnections).
void ResolveServerMode()
  {
//--- Manual: use exactly what the user entered
   if(InpServerMode == SRV_MANUAL)
     {
      g_mode     = SRV_MANUAL;
      g_fixedOff = (int)MathRound(InpManualOffset * 3600.0);
      return;
     }

//--- NY-close chosen by the user, or running in the Strategy Tester.
//--- In the tester TimeGMT() is simulated and is not real UTC, so the
//--- common NY-close model is the safest default there.
   if(InpServerMode == SRV_NYCLOSE || MQLInfoInteger(MQL_TESTER))
     {
      g_mode = SRV_NYCLOSE;
      return;
     }

//--- Auto: measure the live difference between server time and UTC,
//--- rounded to the nearest 15 minutes to remove clock jitter.
   int raw = (int)(TimeTradeServer() - TimeGMT());
   int det = (int)MathRound(raw / 900.0) * 900;

//--- If today's measured offset matches what a NY-close broker would
//--- have right now, use the NY-close model. It also handles history
//--- correctly, because it knows when the broker switches DST.
   int nyc = (IsUSDST(TimeGMT()) ? 3 : 2) * 3600;
   if(det == nyc)
      g_mode = SRV_NYCLOSE;
   else
     {
      //--- Any other broker: apply the measured offset as a fixed value
      g_mode     = SRV_MANUAL;
      g_fixedOff = det;
     }
  }

//+------------------------------------------------------------------+
//| SESSION HELPERS                                                  |
//| Session index: 0 Asia, 1 London, 2 New York, 3 Overlap           |
//+------------------------------------------------------------------+

//--- Is the given session switched on in the inputs?
bool SessOn(const int s)
  {
   switch(s)
     {
      case 0:
         return InpAsiaOn;
      case 1:
         return InpLondonOn;
      case 2:
         return InpNYOn;
     }
   return InpOverlapOn;
  }

//--- Color chosen in the inputs for the given session
color SessColor(const int s)
  {
   switch(s)
     {
      case 0:
         return InpAsiaColor;
      case 1:
         return InpLondonColor;
      case 2:
         return InpNYColor;
     }
   return InpOverlapColor;
  }

//--- Calculate a session's start (s) and end (e) in UTC for one local
//--- calendar date (day). Returns false on weekends, or for the overlap
//--- when London and New York do not intersect.
bool SessionWindow(const int sess, const datetime day, datetime &s, datetime &e)
  {
   MqlDateTime d;
   TimeToStruct(day, d);

//--- No sessions on Saturday (6) or Sunday (0)
   if(d.day_of_week == 0 || d.day_of_week == 6)
      return false;

//--- Overlap = later of the two starts to the earlier of the two ends
   if(sess == 3)
     {
      datetime ls, le, ns, ne;
      if(!SessionWindow(1, day, ls, le) || !SessionWindow(2, day, ns, ne))
         return false;
      s = (ls > ns) ? ls : ns;
      e = (le < ne) ? le : ne;
      return (e > s);
     }

//--- Pick the city and the local start/end time from the inputs
   ENUM_WSH_ZONE z = WSH_TOKYO;
   int sh = 0, sm = 0, eh = 0, em = 0;
   switch(sess)
     {
      case 0:
         z = WSH_TOKYO;
         sh = InpAsiaStartH;
         sm = InpAsiaStartM;
         eh = InpAsiaEndH;
         em = InpAsiaEndM;
         break;
      case 1:
         z = WSH_LONDON;
         sh = InpLondonStartH;
         sm = InpLondonStartM;
         eh = InpLondonEndH;
         em = InpLondonEndM;
         break;
      default:
         z = WSH_NEWYORK;
         sh = InpNYStartH;
         sm = InpNYStartM;
         eh = InpNYEndH;
         em = InpNYEndM;
         break;
     }

//--- Build the start and end in the city's local time
   datetime ls2 = MakeTime(d.year, d.mon, d.day, sh, sm);
   datetime le2 = MakeTime(d.year, d.mon, d.day, eh, em);

//--- Allow sessions that cross midnight (end earlier than start)
   if(le2 <= ls2)
      le2 += 86400;

//--- Convert both ends to UTC
   s = LocalToUTC(z, ls2);
   e = LocalToUTC(z, le2);
   return true;
  }

//--- Format a number of seconds as "2h 05m" or "1d 03h 10m"
string FormatDur(const int sec)
  {
   int d = sec / 86400;
   int h = (sec % 86400) / 3600;
   int m = (sec % 3600) / 60;
   if(d > 0)
      return StringFormat("%dd %02dh %02dm", d, h, m);
   return StringFormat("%dh %02dm", h, m);
  }

//--- Text for the status panel: "OPEN, closes in ..." or
//--- "closed, opens in ...". Scans from yesterday up to a week ahead so
//--- weekends and sessions that started the previous day are covered.
string SessionStatus(const int sess, const datetime now)
  {
   if(!SessOn(sess))
      return "off";

   datetime day       = DayStart(now);
   datetime nextStart = 0;

   for(int i = -1; i <= 7; i++)
     {
      datetime s, e;
      if(!SessionWindow(sess, AddDays(day, i), s, e))
         continue;

      //--- Session is running right now
      if(now >= s && now < e)
         return "OPEN, closes in " + FormatDur((int)(e - now));

      //--- Remember the earliest future start
      if(s > now && (nextStart == 0 || s < nextStart))
         nextStart = s;
     }

   if(nextStart > 0)
      return "closed, opens in " + FormatDur((int)(nextStart - now));
   return "closed";
  }

//--- True if the session is running at UTC time "now"
bool IsSessionOpen(const int sess, const datetime now)
  {
   datetime day = DayStart(now);
   for(int i = -1; i <= 0; i++)   // today, plus yesterday for sessions crossing midnight
     {
      datetime s, e;
      if(SessionWindow(sess, AddDays(day, i), s, e) && now >= s && now < e)
         return true;
     }
   return false;
  }

//--- True during the weekly market close. Spot FX and gold close on
//--- Friday at 17:00 New York time and reopen on Sunday at 17:00 New
//--- York time, so the check is done in New York local time.
bool IsWeekendClose(const datetime utc)
  {
   datetime ny = utc - (IsUSDST(utc) ? 4 : 5) * 3600;   // UTC -> New York local
   MqlDateTime t;
   TimeToStruct(ny, t);
   if(t.day_of_week == 6)                        // Saturday
      return true;
   if(t.day_of_week == 5 && t.hour >= 17)        // Friday after the close
      return true;
   if(t.day_of_week == 0 && t.hour < 17)         // Sunday before the reopen
      return true;
   return false;
  }

//--- Headline for the panel, e.g. "NOW: London + New York (overlap)"
string NowHeadline(const datetime now)
  {
   if(IsWeekendClose(now))
      return "NOW: Weekend, market closed";

   bool asia = IsSessionOpen(0, now);
   bool lon  = IsSessionOpen(1, now);
   bool ny   = IsSessionOpen(2, now);

   if(lon && ny)
      return "NOW: London + New York (overlap)";
   if(asia && lon)
      return "NOW: Asia + London";
   if(lon)
      return "NOW: London session";
   if(ny)
      return "NOW: New York session";
   if(asia)
      return "NOW: Asia session";
   return "NOW: Between sessions (quiet)";
  }

//+------------------------------------------------------------------+
//| DRAWING                                                          |
//+------------------------------------------------------------------+

//--- Draw (or update) one session box, plus its name label, for one day
void DrawSession(const int sess, const datetime day)
  {
//--- Session window in UTC; skip weekends and empty overlaps
   datetime s, e;
   if(!SessionWindow(sess, day, s, e))
      return;

//--- STEP 3 of the time flow: UTC -> broker server time.
//--- Chart bars are stamped in server time, so objects must be too.
   datetime ss = s + ServerOffsetSec(s);
   datetime se = e + ServerOffsetSec(e);

//--- Work out the vertical extent of the box
   double hi = 0.0, lo = 0.0;
   if(InpBoxMode == BOX_HIGHLOW)
     {
      //--- High/low mode: use the highest high and lowest low of the
      //--- bars inside the session. If no bars exist yet (future
      //--- session or missing history), there is nothing to draw.
      double h[], l[];
      int nh = CopyHigh(_Symbol, _Period, ss, se - 1, h);
      int nl = CopyLow(_Symbol, _Period, ss, se - 1, l);
      if(nh <= 0 || nl <= 0)
         return;
      hi = h[ArrayMaximum(h)];
      lo = l[ArrayMinimum(l)];
     }
   else
     {
      //--- Full height mode: a price range far wider than the chart, so
      //--- the box always fills the window from top to bottom
      lo = 0.0;
      hi = MathMax(1000000.0, SymbolInfoDouble(_Symbol, SYMBOL_BID) * 100.0);
     }

//--- Object name is unique per session and date, e.g. WSH_B_1_2026.10.23
   bool   isOverlap = (sess == 3);
   string name      = PFX_BOX + IntegerToString(sess) + "_" + TimeToString(day, TIME_DATE);

//--- Create the rectangle once; afterwards only its properties change.
//--- Updating instead of deleting and recreating avoids flicker.
   if(ObjectFind(0, name) < 0)
     {
      if(!ObjectCreate(0, name, OBJ_RECTANGLE, 0, ss, hi, se, lo))
         return;
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);   // cannot be dragged by accident
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);        // kept out of the object list
      ObjectSetInteger(0, name, OBJPROP_BACK, true);          // drawn behind the candles
     }

//--- Position and style (refreshed on every redraw so the current
//--- session's high/low box grows as new bars arrive)
   ObjectSetInteger(0, name, OBJPROP_TIME, 0, ss);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 0, hi);
   ObjectSetInteger(0, name, OBJPROP_TIME, 1, se);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 1, lo);
   ObjectSetInteger(0, name, OBJPROP_COLOR, SessColor(sess));

//--- The overlap is drawn as a dashed outline so it does not hide the
//--- London and New York fills underneath it
   ObjectSetInteger(0, name, OBJPROP_FILL, InpFill && !isOverlap);
   ObjectSetInteger(0, name, OBJPROP_STYLE, isOverlap ? STYLE_DASH : STYLE_SOLID);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);

//--- Hover tooltip with the exact server-time window
   ObjectSetString(0, name, OBJPROP_TOOLTIP,
                   g_names[sess] + " " + TimeToString(ss, TIME_DATE | TIME_MINUTES) +
                   " to " + TimeToString(se, TIME_MINUTES) + " (server time)");

//--- Session name label (not drawn for the overlap to avoid clutter)
   if(!InpShowLabels || isOverlap)
      return;

//--- High/low mode: label sits just above the box.
//--- Full mode: label sits at the top of the visible chart.
   string tn     = name + "_T";
   double tprice = (InpBoxMode == BOX_HIGHLOW) ? hi : ChartGetDouble(0, CHART_PRICE_MAX, 0);
   if(ObjectFind(0, tn) < 0)
     {
      if(!ObjectCreate(0, tn, OBJ_TEXT, 0, ss, tprice))
         return;
      ObjectSetInteger(0, tn, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, tn, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, tn, OBJPROP_FONTSIZE, 8);
      ObjectSetString(0, tn, OBJPROP_FONT, "Arial");
     }
   ObjectSetInteger(0, tn, OBJPROP_ANCHOR, (InpBoxMode == BOX_HIGHLOW) ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0, tn, OBJPROP_TIME, 0, ss);
   ObjectSetDouble(0, tn, OBJPROP_PRICE, 0, tprice);
   ObjectSetInteger(0, tn, OBJPROP_COLOR, InpTextColor);
   ObjectSetString(0, tn, OBJPROP_TEXT, g_names[sess]);
  }

//--- Draw the live status panel in the top right corner of the chart
void DrawPanel()
  {
//--- Current UTC time. Live: the computer clock (TimeGMT). Tester:
//--- derived from the simulated server time.
   datetime now  = MQLInfoInteger(MQL_TESTER) ? ServerToUTC(TimeCurrent()) : TimeGMT();

//--- Server offset in hours; show decimals only for offsets like +5.5
   double   offH = ServerOffsetSec(now) / 3600.0;
   int      dig  = (MathMod(MathAbs(offH), 1.0) == 0.0) ? 0 : 2;

//--- Panel geometry. Object distances are in screen pixels, but font
//--- sizes are in points and grow with Windows display scaling (DPI).
//--- Spacing is therefore scaled by DPI so lines never overlap and the
//--- background always fits the text, at 100%, 125%, 150% scaling, etc.
   int dpi = TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   if(dpi <= 0)
      dpi = 96;                                   // standard 100% scaling
   double k = dpi / 96.0;

   const int lineCount = 7;
   const int margin    = 10;                      // gap from the chart's right and top edges
   int lineH = (int)MathRound(16 * k);            // line spacing
   int pad   = (int)MathRound(8 * k);             // inner padding around the text

//--- Build the panel lines:
//--- 0 title, 1 server offset, 2 "NOW" headline, 3..6 one line per session
   string lines[7];
   color  colors[7];
   bool   weekend = IsWeekendClose(now);

   lines[0]  = "Session Time Highlighter";
   colors[0] = InpTextColor;
   lines[1]  = "Server: UTC" + (offH >= 0 ? "+" : "") + DoubleToString(offH, dig) +
               (g_mode == SRV_NYCLOSE ? "  (NY-close, DST aware)" : "  (fixed offset)");
   colors[1] = InpTextColor;

//--- Headline is green when any session is trading, otherwise normal
   lines[2]  = NowHeadline(now);
   colors[2] = (!weekend && (IsSessionOpen(0, now) || IsSessionOpen(1, now) || IsSessionOpen(2, now)))
               ? InpActiveColor : InpTextColor;

//--- Session lines: open sessions are marked with ">" and drawn in the
//--- active color so the user sees at a glance what is trading
   for(int s = 0; s < 4; s++)
     {
      bool open    = SessOn(s) && !weekend && IsSessionOpen(s, now);
      lines[s + 3]  = (open ? "> " : "  ") + g_names[s] + ": " + SessionStatus(s, now);
      colors[s + 3] = open ? InpActiveColor : InpTextColor;
     }

//--- Background width follows the longest line. Consolas is a fixed
//--- width font, so every character is about 0.6 of the font height.
//--- Font height in pixels = points x DPI / 72.
   int maxLen = 0;
   for(int i = 0; i < lineCount; i++)
      if(StringLen(lines[i]) > maxLen)
         maxLen = StringLen(lines[i]);
   double charW  = 9.0 * dpi / 72.0 * 0.6;
   int    panelW = (int)MathRound(maxLen * charW) + 2 * pad;

//--- Background box, created before the text so the text sits on top.
//--- With a right corner, XDISTANCE is measured to the box's left edge,
//--- so it must include the box width.
   string bg = PFX_PANEL + "BG";
   if(ObjectFind(0, bg) < 0)
     {
      if(ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0))
        {
         ObjectSetInteger(0, bg, OBJPROP_CORNER, CORNER_RIGHT_UPPER);
         ObjectSetInteger(0, bg, OBJPROP_BORDER_TYPE, BORDER_FLAT);
         ObjectSetInteger(0, bg, OBJPROP_BACK, false);
         ObjectSetInteger(0, bg, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, bg, OBJPROP_HIDDEN, true);
        }
     }
//--- Size and position are refreshed every time, because the text
//--- length changes (e.g. "1d 13h 08m" vs "45m") as sessions open/close
   ObjectSetInteger(0, bg, OBJPROP_XDISTANCE, margin + panelW);
   ObjectSetInteger(0, bg, OBJPROP_YDISTANCE, margin);
   ObjectSetInteger(0, bg, OBJPROP_XSIZE, panelW);
   ObjectSetInteger(0, bg, OBJPROP_YSIZE, lineCount * lineH + 2 * pad);
   ObjectSetInteger(0, bg, OBJPROP_BGCOLOR, InpPanelBg);
   ObjectSetInteger(0, bg, OBJPROP_COLOR, InpTextColor);   // thin border

//--- One OBJ_LABEL per line, right aligned inside the background
   for(int i = 0; i < lineCount; i++)
     {
      string n = PFX_PANEL + IntegerToString(i);
      if(ObjectFind(0, n) < 0)
        {
         if(!ObjectCreate(0, n, OBJ_LABEL, 0, 0, 0))
            continue;
         ObjectSetInteger(0, n, OBJPROP_CORNER, CORNER_RIGHT_UPPER);
         ObjectSetInteger(0, n, OBJPROP_ANCHOR, ANCHOR_RIGHT_UPPER);
         ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
         ObjectSetString(0, n, OBJPROP_FONT, "Consolas");   // fixed width keeps text aligned
         ObjectSetInteger(0, n, OBJPROP_FONTSIZE, 9);
        }
      ObjectSetInteger(0, n, OBJPROP_XDISTANCE, margin + pad);
      ObjectSetInteger(0, n, OBJPROP_YDISTANCE, margin + pad + i * lineH);
      ObjectSetInteger(0, n, OBJPROP_COLOR, colors[i]);
      ObjectSetString(0, n, OBJPROP_TEXT, lines[i]);
     }
  }

//--- Main refresh routine: called on start, on every new bar, every 15
//--- seconds from the timer, and on chart changes in full height mode
void Redraw()
  {
//--- Re-check the server offset (handles DST switches while running)
   ResolveServerMode();

//--- Today's date in UTC, based on the latest quote time
   datetime utcNow = ServerToUTC(TimeCurrent());
   datetime today  = DayStart(utcNow);

//--- On a new day, clear all boxes so the oldest day drops off
   if(today != g_lastDay)
     {
      ObjectsDeleteAll(0, PFX_BOX);
      g_lastDay = today;
     }

//--- Draw boxes only on timeframes up to the chosen maximum. On higher
//--- timeframes a single bar is longer than a session, so boxes add
//--- nothing useful and are removed.
   if(PeriodSeconds(_Period) <= PeriodSeconds(InpMaxTF))
     {
      for(int i = 0; i < InpDays; i++)          // today, yesterday, ...
        {
         for(int s = 0; s < 4; s++)             // Asia, London, New York, Overlap
           {
            if(SessOn(s))
               DrawSession(s, AddDays(today, -i));
           }
        }
     }
   else
     {
      ObjectsDeleteAll(0, PFX_BOX);
     }

//--- The panel works on every timeframe
   if(InpShowPanel)
      DrawPanel();
   else
      ObjectsDeleteAll(0, PFX_PANEL);

   ChartRedraw();
  }

//--- True if an hour/minute pair is a valid clock time
bool ValidHM(const int h, const int m)
  {
   return (h >= 0 && h <= 23 && m >= 0 && m <= 59);
  }

//+------------------------------------------------------------------+
//| STANDARD EVENT HANDLERS                                          |
//+------------------------------------------------------------------+

//--- Initialization: validate inputs and start the refresh timer
int OnInit()
  {
//--- Limit history to keep the number of chart objects reasonable
   if(InpDays < 1 || InpDays > 500)
     {
      Print("Days of history must be between 1 and 500");
      return INIT_PARAMETERS_INCORRECT;
     }

//--- Every session time must be a real clock time
   if(!ValidHM(InpAsiaStartH, InpAsiaStartM)     || !ValidHM(InpAsiaEndH, InpAsiaEndM)     ||
      !ValidHM(InpLondonStartH, InpLondonStartM) || !ValidHM(InpLondonEndH, InpLondonEndM) ||
      !ValidHM(InpNYStartH, InpNYStartM)         || !ValidHM(InpNYEndH, InpNYEndM))
     {
      Print("Session hours must be 0 to 23 and minutes 0 to 59");
      return INIT_PARAMETERS_INCORRECT;
     }

//--- Real-world UTC offsets range from -12 to +14 hours
   if(InpManualOffset < -12.0 || InpManualOffset > 14.0)
     {
      Print("Manual server offset must be between -12 and +14 hours");
      return INIT_PARAMETERS_INCORRECT;
     }

   IndicatorSetString(INDICATOR_SHORTNAME, "Session Time Highlighter");
   ResolveServerMode();

//--- Timer keeps the panel countdown and the live session box current
//--- even when the market is quiet and no new bars arrive
   EventSetTimer(15);
   return INIT_SUCCEEDED;
  }

//--- Deinitialization: stop the timer and remove every object we made
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0, PFX);
   ChartRedraw();
  }

//--- Called on every tick. Work is only done on the first call and when
//--- a new bar opens, which keeps CPU usage very low.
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
   if(rates_total <= 0)
      return 0;

//--- time[] is not a series here, so the newest bar is the last element
   datetime last = time[rates_total - 1];
   if(prev_calculated == 0 || last != g_lastBar)
     {
      g_lastBar = last;
      Redraw();
     }
   return rates_total;
  }

//--- Periodic refresh (every 15 seconds)
void OnTimer()
  {
   Redraw();
  }

//--- In full height mode the labels sit at the top of the visible price
//--- range, so they are repositioned when the chart is scrolled or zoomed
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id == CHARTEVENT_CHART_CHANGE && InpBoxMode == BOX_FULL)
      Redraw();
  }
//+------------------------------------------------------------------+

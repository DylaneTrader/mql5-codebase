//+------------------------------------------------------------------+
//|                                     SessionRanges_ADR_Panel.mq5  |
//|                                       Copyright 2026, Teddy Meyn |
//|                                  https://www.mql5.com/en/users   |
//+------------------------------------------------------------------+
//| Draws Asian / London / New York session boxes (high-low range)   |
//| and shows a compact info panel: Average Daily Range, today's     |
//| range as % of ADR, remaining ADR, spread, active session and a   |
//| countdown to the current candle close.                           |
//|                                                                  |
//| Design notes                                                     |
//|  - No repainting: a finished session box is final. Only the      |
//|    session that is currently open grows with price, as it must.  |
//|  - Efficient: history boxes are rebuilt only on first load, on a |
//|    new day or after a data reload; on normal ticks only the open |
//|    session and the panel are touched.                            |
//|  - Session highs/lows come from a lower "precision" timeframe    |
//|    (M5 by default) so boxes are accurate on M1 ... H1 charts.    |
//|  - Session times are in broker SERVER time (the time shown on    |
//|    the chart axis). Sessions may cross midnight (e.g. 22:00-07:00)|
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Teddy Meyn"
#property link        "https://www.mql5.com/en/users"
#property version     "1.00"
#property description "Session Ranges + ADR Panel"
#property description "Asian / London / New York session boxes with high-low range,"
#property description "plus a panel with ADR, today's % of ADR, remaining range,"
#property description "spread, active session and time to candle close."
#property description "No repaint. Works on any symbol (FX, gold, oil, indices)."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//--- display units for ranges
enum ENUM_RANGE_UNITS
  {
   UNITS_PIPS   = 0, // Pips
   UNITS_POINTS = 1, // Points
   UNITS_PRICE  = 2  // Price
  };

//=== Inputs =========================================================
input group "Sessions (broker server time, HH:MM)"
input bool             InpShowAsia      = true;          // Show Asian session
input string           InpAsiaName      = "Asia";        // Asian session label
input string           InpAsiaStart     = "01:00";       // Asian start
input string           InpAsiaEnd       = "10:00";       // Asian end
input color            InpAsiaColor     = C'40,70,120';  // Asian box color
input bool             InpShowLondon    = true;          // Show London session
input string           InpLondonName    = "London";      // London session label
input string           InpLondonStart   = "10:00";       // London start
input string           InpLondonEnd     = "19:00";       // London end
input color            InpLondonColor   = C'40,105,70';  // London box color
input bool             InpShowNY        = true;          // Show New York session
input string           InpNYName        = "New York";    // New York session label
input string           InpNYStart       = "15:00";       // New York start
input string           InpNYEnd         = "24:00";       // New York end
input color            InpNYColor       = C'120,60,40';  // New York box color

input group "Session boxes"
input int              InpDaysToShow    = 10;            // Days of history to draw (1-60)
input bool             InpFillBoxes     = true;          // Filled boxes (false = outline only)
input bool             InpShowLabels    = true;          // Show session name + range label
input ENUM_TIMEFRAMES  InpPrecisionTF   = PERIOD_M5;     // Timeframe used for session high/low
input ENUM_TIMEFRAMES  InpMaxChartTF    = PERIOD_H1;     // Hide boxes above this chart timeframe

input group "ADR panel"
input bool             InpShowPanel     = true;          // Show info panel
input int              InpADRPeriod     = 14;            // ADR period (completed days)
input ENUM_RANGE_UNITS InpUnits         = UNITS_PIPS;    // Units for ranges
input double           InpCustomPip     = 0.0;           // Custom pip size in price (0 = auto)
input ENUM_BASE_CORNER InpCorner        = CORNER_RIGHT_UPPER; // Panel corner
input int              InpXOffset       = 10;            // Panel X offset (px)
input int              InpYOffset       = 20;            // Panel Y offset (px)
input int              InpFontSize      = 9;             // Panel font size
input color            InpPanelBg       = C'22,26,34';   // Panel background
input color            InpPanelBorder   = C'70,80,100';  // Panel border
input color            InpTextColor     = C'215,220,230';// Panel text color
input color            InpWarnColor     = C'255,170,60'; // Color when today >= 70% ADR
input color            InpHotColor      = C'255,90,90';  // Color when today >= 100% ADR

//=== Internal types / state =========================================
struct SessionDef
  {
   bool     enabled;
   string   name;
   int      startMin;   // minutes from midnight (server time)
   int      endMin;     // minutes from midnight, 1..1440
   color    clr;
  };

struct LiveBox          // the box of a session that is currently open
  {
   bool     active;
   string   objName;
   string   lblName;
   datetime t1;
   datetime t2;
   double   hi;
   double   lo;
  };

#define PREFIX     "SRADR_"
#define N_SESSIONS 3
#define N_LINES    8

SessionDef g_sess[N_SESSIONS];
LiveBox    g_live[N_SESSIONS];
datetime   g_lastDay        = 0;     // server-day of the last full rebuild
datetime   g_lastPrecBar    = 0;     // last precision-TF bar seen
bool       g_needRebuild    = true;
double     g_pip            = 0.0;
int        g_days           = 10;
int        g_adrPeriod      = 14;
string     g_unitName       = "pips";

//+------------------------------------------------------------------+
//| Parse "HH:MM" -> minutes. Returns -1 on bad input.               |
//+------------------------------------------------------------------+
int ParseHHMM(const string txt)
  {
   string s = txt;
   StringTrimLeft(s);
   StringTrimRight(s);
   string parts[];
   if(StringSplit(s, ':', parts) != 2)
      return(-1);
   int h = (int)StringToInteger(parts[0]);
   int m = (int)StringToInteger(parts[1]);
   if(h < 0 || h > 24 || m < 0 || m > 59 || (h == 24 && m != 0))
      return(-1);
   return(h * 60 + m);
  }

//+------------------------------------------------------------------+
//| Fill one session definition, validating the time strings.        |
//+------------------------------------------------------------------+
void SetupSession(const int i, const bool on, const string name,
                  const string start, const string end, const color clr)
  {
   g_sess[i].enabled  = on;
   g_sess[i].name     = name;
   g_sess[i].clr      = clr;
   g_sess[i].startMin = ParseHHMM(start);
   g_sess[i].endMin   = ParseHHMM(end);
   if(on && (g_sess[i].startMin < 0 || g_sess[i].endMin < 0 ||
             g_sess[i].startMin == g_sess[i].endMin || g_sess[i].startMin >= 1440))
     {
      PrintFormat("%s: invalid time for session '%s' (%s-%s). Session disabled.",
                  MQLInfoString(MQL_PROGRAM_NAME), name, start, end);
      g_sess[i].enabled = false;
     }
   g_live[i].active = false;
  }

//+------------------------------------------------------------------+
//| Pip size: custom, or auto (10 points on 3/5-digit quotes and on  |
//| 2-digit gold/silver quotes, otherwise 1 point).                  |
//+------------------------------------------------------------------+
double DetectPip()
  {
   if(InpCustomPip > 0.0)
      return(InpCustomPip);
   int    digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   double point  = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   string sym    = _Symbol;
   StringToUpper(sym);
   bool metal = (StringFind(sym, "XAU") >= 0 || StringFind(sym, "XAG") >= 0 ||
                 StringFind(sym, "GOLD") >= 0 || StringFind(sym, "SILVER") >= 0);
   if(digits == 3 || digits == 5 || (metal && digits == 2))
      return(point * 10.0);
   return(point);
  }

//+------------------------------------------------------------------+
//| Convert a price distance to the chosen units, as text.           |
//+------------------------------------------------------------------+
string FmtRange(const double dist)
  {
   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   switch(InpUnits)
     {
      case UNITS_POINTS:
         return(DoubleToString(dist / point, 0));
      case UNITS_PRICE:
         return(DoubleToString(dist, _Digits));
      default:
         return(DoubleToString(dist / g_pip, 1));
     }
  }

//+------------------------------------------------------------------+
//| Current server time (works live and in the Strategy Tester).     |
//+------------------------------------------------------------------+
datetime ServerNow()
  {
   if(MQLInfoInteger(MQL_TESTER))
      return(TimeCurrent());
   datetime t = TimeTradeServer();
   return(t > 0 ? t : TimeCurrent());
  }

datetime DayStart(const datetime t) { return(t - (t % 86400)); }

//+------------------------------------------------------------------+
//| Session window for a given server day. A session that crosses    |
//| midnight is assigned to the day on which it ENDS.                |
//+------------------------------------------------------------------+
void SessionWindow(const int i, const datetime day, datetime &t1, datetime &t2)
  {
   if(g_sess[i].startMin < g_sess[i].endMin)
     {
      t1 = day + g_sess[i].startMin * 60;
      t2 = day + g_sess[i].endMin   * 60;
     }
   else
     {
      t1 = day - 86400 + g_sess[i].startMin * 60;
      t2 = day + g_sess[i].endMin * 60;
     }
  }

//+------------------------------------------------------------------+
//| High/low of the precision TF between [t1, t2). Returns           |
//| 1 = ok, 0 = no bars (holiday/weekend), -1 = data not ready.      |
//+------------------------------------------------------------------+
int SessionHighLow(const datetime t1, const datetime t2, double &hi, double &lo)
  {
   MqlRates r[];
   ResetLastError();
   int n = CopyRates(_Symbol, InpPrecisionTF, t1, t2 - 1, r);
   if(n < 0)
     {
      int err = GetLastError();
      // ERR_HISTORY_NOT_FOUND (4401) on an empty window is just "no bars"
      return(err == 4401 ? 0 : -1);
     }
   if(n == 0)
      return(0);
   hi = r[0].high;
   lo = r[0].low;
   for(int k = 1; k < n; k++)
     {
      if(r[k].high > hi) hi = r[k].high;
      if(r[k].low  < lo) lo = r[k].low;
     }
   return(1);
  }

//+------------------------------------------------------------------+
//| Create or move one session box + label.                          |
//+------------------------------------------------------------------+
void DrawBox(const string name, const string lbl, const int i,
             const datetime t1, const datetime t2, const double hi, const double lo)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_RECTANGLE, 0, t1, hi, t2, lo);
      ObjectSetInteger(0, name, OBJPROP_COLOR,      g_sess[i].clr);
      ObjectSetInteger(0, name, OBJPROP_FILL,       InpFillBoxes);
      ObjectSetInteger(0, name, OBJPROP_BACK,       true);
      ObjectSetInteger(0, name, OBJPROP_WIDTH,      1);
      ObjectSetInteger(0, name, OBJPROP_STYLE,      STYLE_SOLID);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN,     true);
     }
   else
     {
      ObjectMove(0, name, 0, t1, hi);
      ObjectMove(0, name, 1, t2, lo);
     }
   ObjectSetString(0, name, OBJPROP_TOOLTIP,
                   StringFormat("%s  H %s  L %s  Range %s %s", g_sess[i].name,
                                DoubleToString(hi, _Digits), DoubleToString(lo, _Digits),
                                FmtRange(hi - lo), g_unitName));
   if(!InpShowLabels)
      return;
   if(ObjectFind(0, lbl) < 0)
     {
      ObjectCreate(0, lbl, OBJ_TEXT, 0, t1, hi);
      ObjectSetInteger(0, lbl, OBJPROP_ANCHOR,     ANCHOR_LEFT_LOWER);
      ObjectSetInteger(0, lbl, OBJPROP_COLOR,      InpTextColor);
      ObjectSetInteger(0, lbl, OBJPROP_FONTSIZE,   8);
      ObjectSetString(0,  lbl, OBJPROP_FONT,       "Arial");
      ObjectSetInteger(0, lbl, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, lbl, OBJPROP_HIDDEN,     true);
     }
   else
      ObjectMove(0, lbl, 0, t1, hi);
   ObjectSetString(0, lbl, OBJPROP_TEXT,
                   StringFormat("%s %s", g_sess[i].name, FmtRange(hi - lo)));
  }

//+------------------------------------------------------------------+
//| Remove all objects created by this indicator (optionally only    |
//| the session boxes).                                              |
//+------------------------------------------------------------------+
void DeleteObjects(const bool boxesOnly)
  {
   ObjectsDeleteAll(0, PREFIX + "B");
   if(!boxesOnly)
      ObjectsDeleteAll(0, PREFIX + "P");
  }

bool BoxesAllowed()
  {
   return(PeriodSeconds(_Period) <= PeriodSeconds(InpMaxChartTF));
  }

//+------------------------------------------------------------------+
//| Full rebuild of all session boxes for the last N days.           |
//| Returns false if some history was not ready yet (retry later).   |
//+------------------------------------------------------------------+
bool RebuildBoxes()
  {
   DeleteObjects(true);
   for(int i = 0; i < N_SESSIONS; i++)
      g_live[i].active = false;
   if(!BoxesAllowed())
      return(true);

   datetime now   = ServerNow();
   datetime today = DayStart(now);
   bool     ok    = true;
   int      drawn = 0;

   // walk back calendar days until N trading days have been drawn
   for(int d = 0; d < g_days + 30 && drawn < g_days; d++)
     {
      datetime day = today - (datetime)d * 86400;
      bool any = false;
      for(int i = 0; i < N_SESSIONS; i++)
        {
         if(!g_sess[i].enabled)
            continue;
         datetime t1, t2;
         SessionWindow(i, day, t1, t2);
         if(t1 > now)
            continue;                       // not started yet
         double hi = 0, lo = 0;
         int res = SessionHighLow(t1, t2, hi, lo);
         if(res < 0) { ok = false; continue; }
         if(res == 0) continue;
         any = true;
         string key = TimeToString(day, TIME_DATE) + "_" + IntegerToString(i);
         string box = PREFIX + "B_" + key;
         string lbl = PREFIX + "BL_" + key;
         DrawBox(box, lbl, i, t1, t2, hi, lo);
         if(now < t2)                       // session still open -> track it live
           {
            g_live[i].active  = true;
            g_live[i].objName = box;
            g_live[i].lblName = lbl;
            g_live[i].t1      = t1;
            g_live[i].t2      = t2;
            g_live[i].hi      = hi;
            g_live[i].lo      = lo;
           }
        }
      if(any)
         drawn++;
     }
   return(ok);
  }

//+------------------------------------------------------------------+
//| Tick update: extend only the session(s) that are currently open. |
//+------------------------------------------------------------------+
void UpdateLiveBoxes(const double bid)
  {
   datetime now = ServerNow();
   for(int i = 0; i < N_SESSIONS; i++)
     {
      if(!g_live[i].active)
         continue;
      if(now >= g_live[i].t2)
        {
         g_live[i].active = false;          // session closed: box is now final
         continue;
        }
      if(bid > g_live[i].hi || bid < g_live[i].lo)
        {
         g_live[i].hi = MathMax(g_live[i].hi, bid);
         g_live[i].lo = MathMin(g_live[i].lo, bid);
         DrawBox(g_live[i].objName, g_live[i].lblName, i,
                 g_live[i].t1, g_live[i].t2, g_live[i].hi, g_live[i].lo);
        }
     }
  }

//+------------------------------------------------------------------+
//| Is any session open at server time t? Builds a name list.        |
//+------------------------------------------------------------------+
string ActiveSessions(const datetime t)
  {
   string out = "";
   datetime day = DayStart(t);
   for(int i = 0; i < N_SESSIONS; i++)
     {
      if(!g_sess[i].enabled)
         continue;
      // check today's window and tomorrow's (for sessions crossing midnight)
      for(int k = 0; k <= 1; k++)
        {
         datetime t1, t2;
         SessionWindow(i, day + (datetime)k * 86400, t1, t2);
         if(t >= t1 && t < t2)
           {
            out += (out == "" ? "" : " + ") + g_sess[i].name;
            break;
           }
        }
     }
   return(out == "" ? "none" : out);
  }

//+------------------------------------------------------------------+
//| Panel                                                            |
//+------------------------------------------------------------------+
int LineHeight() { return(InpFontSize * 2 + 2); }

void CreatePanel()
  {
   if(!InpShowPanel)
      return;
   int w = InpFontSize * 30;
   int h = LineHeight() * N_LINES + 12;
   string bg = PREFIX + "P_BG";
   if(ObjectFind(0, bg) < 0)
      ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   ObjectSetInteger(0, bg, OBJPROP_CORNER,      InpCorner);
   ObjectSetInteger(0, bg, OBJPROP_XDISTANCE,   InpXOffset + ((InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER) ? w : 0));
   ObjectSetInteger(0, bg, OBJPROP_YDISTANCE,   InpYOffset + ((InpCorner == CORNER_LEFT_LOWER  || InpCorner == CORNER_RIGHT_LOWER) ? h : 0));
   ObjectSetInteger(0, bg, OBJPROP_XSIZE,       w);
   ObjectSetInteger(0, bg, OBJPROP_YSIZE,       h);
   ObjectSetInteger(0, bg, OBJPROP_BGCOLOR,     InpPanelBg);
   ObjectSetInteger(0, bg, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, bg, OBJPROP_COLOR,       InpPanelBorder);
   ObjectSetInteger(0, bg, OBJPROP_BACK,        false);
   ObjectSetInteger(0, bg, OBJPROP_SELECTABLE,  false);
   ObjectSetInteger(0, bg, OBJPROP_HIDDEN,      true);

   for(int k = 0; k < N_LINES; k++)
     {
      string nm = PREFIX + "P_L" + IntegerToString(k);
      if(ObjectFind(0, nm) < 0)
         ObjectCreate(0, nm, OBJ_LABEL, 0, 0, 0);
      bool right  = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER);
      bool bottom = (InpCorner == CORNER_LEFT_LOWER  || InpCorner == CORNER_RIGHT_LOWER);
      int  y      = 6 + k * LineHeight();
      ObjectSetInteger(0, nm, OBJPROP_CORNER,     InpCorner);
      ObjectSetInteger(0, nm, OBJPROP_XDISTANCE,  InpXOffset + (right ? w - 8 : 8));
      ObjectSetInteger(0, nm, OBJPROP_YDISTANCE,  InpYOffset + (bottom ? h - y : y));
      ObjectSetInteger(0, nm, OBJPROP_ANCHOR,     bottom ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, nm, OBJPROP_FONTSIZE,   InpFontSize);
      ObjectSetString(0,  nm, OBJPROP_FONT,       k == 0 ? "Arial Bold" : "Consolas");
      ObjectSetInteger(0, nm, OBJPROP_COLOR,      InpTextColor);
      ObjectSetInteger(0, nm, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, nm, OBJPROP_HIDDEN,     true);
      ObjectSetString(0,  nm, OBJPROP_TEXT,       " ");
     }
  }

void SetLine(const int k, const string text, const color clr)
  {
   string nm = PREFIX + "P_L" + IntegerToString(k);
   ObjectSetString(0,  nm, OBJPROP_TEXT,  text);
   ObjectSetInteger(0, nm, OBJPROP_COLOR, clr);
  }

string Countdown(const int secs)
  {
   int s = MathMax(secs, 0);
   int h = s / 3600;
   int m = (s % 3600) / 60;
   int x = s % 60;
   if(h > 0)
      return(StringFormat("%d:%02d:%02d", h, m, x));
   return(StringFormat("%02d:%02d", m, x));
  }

//+------------------------------------------------------------------+
//| Recalculate and write the panel text (cheap: a few iHigh/iLow).  |
//+------------------------------------------------------------------+
void UpdatePanel()
  {
   if(!InpShowPanel)
      return;
   // --- ADR from completed daily candles (shift 1..N)
   int    avail = iBars(_Symbol, PERIOD_D1) - 1;
   int    n     = MathMin(g_adrPeriod, avail);
   double sum   = 0.0;
   int    used  = 0;
   for(int k = 1; k <= n; k++)
     {
      double h = iHigh(_Symbol, PERIOD_D1, k);
      double l = iLow(_Symbol, PERIOD_D1, k);
      if(h > 0 && l > 0) { sum += h - l; used++; }
     }
   double adr    = (used > 0 ? sum / used : 0.0);
   double tHigh  = iHigh(_Symbol, PERIOD_D1, 0);
   double tLow   = iLow(_Symbol, PERIOD_D1, 0);
   double tRange = (tHigh > 0 && tLow > 0 ? tHigh - tLow : 0.0);
   double pct    = (adr > 0 ? 100.0 * tRange / adr : 0.0);
   double left   = MathMax(adr - tRange, 0.0);

   color pctClr = InpTextColor;
   if(pct >= 100.0)     pctClr = InpHotColor;
   else if(pct >= 70.0) pctClr = InpWarnColor;

   // --- spread (live bid/ask, falls back to symbol property)
   MqlTick tick;
   double point  = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   double spread = 0.0;
   if(SymbolInfoTick(_Symbol, tick) && tick.ask > 0 && tick.bid > 0)
      spread = tick.ask - tick.bid;
   else
      spread = (double)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD) * point;

   // --- candle countdown
   datetime now  = ServerNow();
   datetime open = iTime(_Symbol, _Period, 0);
   int      left_s = (int)(open + PeriodSeconds(_Period) - now);

   string tf = StringSubstr(EnumToString(_Period), 7);
   SetLine(0, StringFormat("%s  %s   Session + ADR", _Symbol, tf), InpTextColor);
   SetLine(1, StringFormat("ADR(%d)      %s %s", used, FmtRange(adr), g_unitName), InpTextColor);
   SetLine(2, StringFormat("Today        %s %s", FmtRange(tRange), g_unitName), InpTextColor);
   SetLine(3, StringFormat("%% of ADR     %.0f%%", pct), pctClr);
   SetLine(4, StringFormat("ADR left     %s %s", FmtRange(left), g_unitName), InpTextColor);
   SetLine(5, StringFormat("Spread       %s %s", FmtRange(spread), g_unitName), InpTextColor);
   SetLine(6, StringFormat("Session      %s", ActiveSessions(now)), InpTextColor);
   SetLine(7, StringFormat("Bar closes   %s", Countdown(left_s)), InpTextColor);
  }

//+------------------------------------------------------------------+
//| Initialization                                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
   SetupSession(0, InpShowAsia,   InpAsiaName,   InpAsiaStart,   InpAsiaEnd,   InpAsiaColor);
   SetupSession(1, InpShowLondon, InpLondonName, InpLondonStart, InpLondonEnd, InpLondonColor);
   SetupSession(2, InpShowNY,     InpNYName,     InpNYStart,     InpNYEnd,     InpNYColor);

   g_days      = MathMax(1, MathMin(InpDaysToShow, 60));
   g_adrPeriod = MathMax(1, MathMin(InpADRPeriod, 200));
   g_pip       = DetectPip();
   g_unitName  = (InpUnits == UNITS_PIPS ? "pips" : (InpUnits == UNITS_POINTS ? "pts" : ""));

   IndicatorSetString(INDICATOR_SHORTNAME, "Session Ranges + ADR");
   CreatePanel();
   g_needRebuild = true;
   g_lastDay     = 0;
   EventSetTimer(1);                       // 1 s timer keeps the countdown alive between ticks
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Deinitialization: leave the chart clean.                         |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   DeleteObjects(false);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Main calculation                                                 |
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

   datetime now     = ServerNow();
   datetime today   = DayStart(now);
   datetime precBar = iTime(_Symbol, InpPrecisionTF, 0);

   // full rebuild only when needed: first run, history reload, new day, or data not ready earlier
   if(prev_calculated == 0 || today != g_lastDay || g_needRebuild)
     {
      g_needRebuild = !RebuildBoxes();
      g_lastDay     = today;
      g_lastPrecBar = precBar;
     }
   // on each new precision bar, resync open sessions from history (catches gaps between ticks)
   else if(precBar != g_lastPrecBar)
     {
      g_lastPrecBar = precBar;
      for(int i = 0; i < N_SESSIONS; i++)
        {
         if(!g_live[i].active)
            continue;
         double hi = 0, lo = 0;
         if(SessionHighLow(g_live[i].t1, g_live[i].t2, hi, lo) == 1)
           {
            g_live[i].hi = MathMax(g_live[i].hi, hi);
            g_live[i].lo = MathMin(g_live[i].lo, lo);
           }
        }
      UpdateLiveBoxes(close[rates_total - 1]);
      for(int i = 0; i < N_SESSIONS; i++)  // force redraw with resynced values
         if(g_live[i].active)
            DrawBox(g_live[i].objName, g_live[i].lblName, i,
                    g_live[i].t1, g_live[i].t2, g_live[i].hi, g_live[i].lo);
     }
   else
      UpdateLiveBoxes(close[rates_total - 1]);

   UpdatePanel();
   ChartRedraw();
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Timer: refresh countdown/spread even when no ticks arrive.       |
//+------------------------------------------------------------------+
void OnTimer()
  {
   UpdatePanel();
   ChartRedraw();
  }
//+------------------------------------------------------------------+

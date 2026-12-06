//+------------------------------------------------------------------+
//|                                               ORBVWAPStats.mq5   |
//|  ORB Box + VWAP Stats: opening range box with 1R / 2R targets,   |
//|  session VWAP and a small panel with historical statistics of    |
//|  the last N sessions. Uses closed bars only (no repainting).     |
//|  Levels are exposed in buffers for iCustom. Read-only: it never  |
//|  trades.                                                         |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Connect Funded - Jefry Rodriguez"
#property version   "1.00"
#property description "Opening range box (configurable start and length), 1R / 2R targets above and below, and session VWAP."
#property description "Panel with historical statistics of the last N sessions: break up / down / both / none, and how often 1R and 2R were reached. Descriptive only, not a forecast."
#property description "Closed bars only, optional break alerts, 8 buffers for iCustom(). Works on timeframes up to M30."
#property indicator_chart_window
#property indicator_buffers 15
#property indicator_plots   8

//--- Buffer indexes (also the iCustom buffer numbers)
//  0 OR High          1 OR Low
//  2 Long 1R target   3 Long 2R target     (OR High + 1 x range, + 2 x range)
//  4 Short 1R target  5 Short 2R target    (OR Low  - 1 x range, - 2 x range)
//  6 Session VWAP
//  7 Break state: +1 first close outside the box was above, -1 below, 0 none yet
// Buffers 0-5 and 7 are EMPTY_VALUE until the opening range has finished and
// again after the session end. Buffer 6 (VWAP) starts with the first closed bar
// of the session. The still-forming bar repeats the value of the last closed
// bar, so read shift 1 (or any closed bar) from an EA.
#property indicator_label1  "OR High"
#property indicator_label2  "OR Low"
#property indicator_label3  "Long 1R"
#property indicator_label4  "Long 2R"
#property indicator_label5  "Short 1R"
#property indicator_label6  "Short 2R"
#property indicator_label7  "VWAP"
#property indicator_label8  "Break state"
#property indicator_type1   DRAW_LINE
#property indicator_type2   DRAW_LINE
#property indicator_type3   DRAW_LINE
#property indicator_type4   DRAW_LINE
#property indicator_type5   DRAW_LINE
#property indicator_type6   DRAW_LINE
#property indicator_type7   DRAW_LINE
#property indicator_type8   DRAW_NONE
#property indicator_style3  STYLE_DOT
#property indicator_style4  STYLE_DOT
#property indicator_style5  STYLE_DOT
#property indicator_style6  STYLE_DOT

enum ENUM_ORB_VOL
  {
   ORB_VOL_TICK = 0,   // Tick volume
   ORB_VOL_REAL = 1    // Real volume if the broker provides it (else tick)
  };

enum ENUM_ORB_CORNER
  {
   ORB_TOP_LEFT     = 0,   // Top left
   ORB_TOP_RIGHT    = 1,   // Top right
   ORB_BOTTOM_LEFT  = 2,   // Bottom left
   ORB_BOTTOM_RIGHT = 3    // Bottom right
  };

//--- Session and opening range
input int    InpServerGMTOffset = 2;            // Server time = GMT + this many hours (0 = enter times in server time)
input string InpStart       = "13:30";         // Opening range start (HH:MM, GMT)
input int    InpRangeMinutes = 30;             // Opening range length (minutes, multiple of the timeframe)
input string InpEnd         = "20:00";         // Session end (HH:MM, GMT): last time for targets, VWAP and statistics
//--- VWAP
input bool   InpShowVWAP    = true;            // Show session VWAP
input ENUM_ORB_VOL InpVolume = ORB_VOL_TICK;   // Volume used by the VWAP
//--- Statistics
input int    InpStatsDays   = 20;              // Statistics: last N finished sessions
input bool   InpShowPanel   = true;            // Show statistics panel
input ENUM_ORB_CORNER InpCorner = ORB_TOP_LEFT; // Panel corner
input int    InpPanelX      = 10;              // Panel X offset
input int    InpPanelY      = 20;              // Panel Y offset
input bool   InpPrintStats  = false;           // Print the statistics to the Experts log on each update
//--- Look
input int    InpDaysBack    = 10;              // Sessions to draw (box)
input bool   InpFillBox     = true;            // Fill the box
input color  InpBoxColor    = clrDodgerBlue;   // Box colour
input color  InpLevelColor  = clrDarkBlue;     // OR high / low line colour
input color  InpLongColor   = clrSeaGreen;     // Long targets colour
input color  InpShortColor  = clrCrimson;      // Short targets colour
input color  InpVWAPColor   = clrDarkOrange;   // VWAP colour
input int    InpLineWidth   = 1;               // Line width
//--- Alerts
input bool   InpAlertPopup  = true;            // Alert: popup window
input bool   InpAlertPush   = false;           // Alert: push notification
input bool   InpAlertSound  = false;           // Alert: sound
input string InpSoundFile   = "alert.wav";     // Alert: sound file

const string PFX = "ORB_";

//--- Buffers
double BHi[], BLo[], BL1[], BL2[], BS1[], BS2[], BVwap[], BState[];
//--- Calculation buffers (per bar working state)
double CKey[];     // session key of the bar, -1 outside the session
double CPV[];      // cumulative typical price x volume since the session start
double CV[];       // cumulative volume since the session start
double CHi[];      // opening range high (running during the range, fixed after), 0 = invalid
double CLo[];      // opening range low
double CFlags[];   // bit mask, see FL_* below
double CEvt[];     // +1 / -1 on the bar that is the first close above / below the box in its session

//--- Flag bits
const int FL_UP    = 1;    // a close above the OR high happened in this session
const int FL_DOWN  = 2;    // a close below the OR low happened in this session
const int FL_FBUP  = 4;    // the first break was upward
const int FL_FBDN  = 8;    // the first break was downward
const int FL_R1    = 16;   // after the first break bar, price reached 1R in the break direction
const int FL_R2    = 32;   // ... reached 2R
const int FL_OR    = 64;   // the opening range of this session is complete and usable

//--- Configuration
long   g_off = 0;          // server offset in seconds
long   g_startSec = 0;     // session start, seconds from 00:00 GMT
long   g_sessLen = 0;      // session length in seconds
long   g_orSec = 0;        // opening range length in seconds
bool   g_useReal = false;
string g_rangeTxt = "";

//--- Session records used for statistics and drawing
struct SessRec
  {
   long   key;
   int    flags;
   double hi, lo;
   bool   active;          // the session is still running at the last bar
  };

datetime g_lastStatBar = 0;
datetime g_lastAlertBar = 0;
bool     g_alertInit = false;

//+------------------------------------------------------------------+
bool ParseHHMM(const string text, long &seconds)
  {
   string p[];
   if(StringSplit(text, ':', p) != 2)
      return(false);
   long h = StringToInteger(p[0]);
   long m = StringToInteger(p[1]);
   if(h < 0 || h > 23 || m < 0 || m > 59)
      return(false);
   seconds = h * 3600 + m * 60;
   return(true);
  }

//+------------------------------------------------------------------+
bool   g_tfUnsupported = false;   // timeframe above M30: stay idle instead of failing

int OnInit()
  {
   long tfSec = PeriodSeconds(_Period);
   if(tfSec > 1800)
     {
      Print("ORBVWAPStats: use a timeframe up to M30. The indicator stays idle on this chart.");
      g_tfUnsupported = true;
      return(INIT_SUCCEEDED);
     }
   long a = 0, b = 0;
   if(!ParseHHMM(InpStart, a) || !ParseHHMM(InpEnd, b))
     {
      Print("ORBVWAPStats: invalid start or end time (use HH:MM).");
      return(INIT_PARAMETERS_INCORRECT);
     }
   g_off = (long)InpServerGMTOffset * 3600;
   g_startSec = a;
   g_sessLen = b - a;
   if(g_sessLen <= 0)
      g_sessLen += 86400;                 // session crossing midnight
   g_orSec = (long)InpRangeMinutes * 60;
   if(g_orSec < tfSec || (g_orSec % tfSec) != 0)
     {
      PrintFormat("ORBVWAPStats: the range length (%d min) must be a multiple of the timeframe (%d min).",
                  InpRangeMinutes, (int)(tfSec / 60));
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(g_orSec >= g_sessLen)
     {
      Print("ORBVWAPStats: the opening range must be shorter than the session.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpStatsDays < 1 || InpDaysBack < 0)
     {
      Print("ORBVWAPStats: invalid number of days.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   long e = a + g_orSec;
   g_rangeTxt = StringFormat("%02d:%02d-%02d:%02d GMT", (int)(a / 3600), (int)((a % 3600) / 60),
                             (int)((e / 3600) % 24), (int)((e % 3600) / 60));

   SetIndexBuffer(0, BHi, INDICATOR_DATA);
   SetIndexBuffer(1, BLo, INDICATOR_DATA);
   SetIndexBuffer(2, BL1, INDICATOR_DATA);
   SetIndexBuffer(3, BL2, INDICATOR_DATA);
   SetIndexBuffer(4, BS1, INDICATOR_DATA);
   SetIndexBuffer(5, BS2, INDICATOR_DATA);
   SetIndexBuffer(6, BVwap, INDICATOR_DATA);
   SetIndexBuffer(7, BState, INDICATOR_DATA);
   SetIndexBuffer(8, CKey, INDICATOR_CALCULATIONS);
   SetIndexBuffer(9, CPV, INDICATOR_CALCULATIONS);
   SetIndexBuffer(10, CV, INDICATOR_CALCULATIONS);
   SetIndexBuffer(11, CHi, INDICATOR_CALCULATIONS);
   SetIndexBuffer(12, CLo, INDICATOR_CALCULATIONS);
   SetIndexBuffer(13, CFlags, INDICATOR_CALCULATIONS);
   SetIndexBuffer(14, CEvt, INDICATOR_CALCULATIONS);
   for(int i = 0; i < 8; i++)
      PlotIndexSetDouble(i, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, InpLevelColor);
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, InpLevelColor);
   PlotIndexSetInteger(2, PLOT_LINE_COLOR, InpLongColor);
   PlotIndexSetInteger(3, PLOT_LINE_COLOR, InpLongColor);
   PlotIndexSetInteger(4, PLOT_LINE_COLOR, InpShortColor);
   PlotIndexSetInteger(5, PLOT_LINE_COLOR, InpShortColor);
   PlotIndexSetInteger(6, PLOT_LINE_COLOR, InpVWAPColor);
   PlotIndexSetInteger(0, PLOT_LINE_WIDTH, MathMax(1, InpLineWidth + 1));
   PlotIndexSetInteger(1, PLOT_LINE_WIDTH, MathMax(1, InpLineWidth + 1));
   for(int i = 2; i < 6; i++)
      PlotIndexSetInteger(i, PLOT_LINE_WIDTH, 1);
   PlotIndexSetInteger(6, PLOT_LINE_WIDTH, MathMax(1, InpLineWidth));
   if(!InpShowVWAP)
      PlotIndexSetInteger(6, PLOT_DRAW_TYPE, DRAW_NONE);
   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);
   IndicatorSetString(INDICATOR_SHORTNAME, "ORB Box + VWAP Stats");
   g_lastStatBar = 0;
   g_lastAlertBar = 0;
   g_alertInit = false;
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, PFX);
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[], const double &high[],
                const double &low[], const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   if(g_tfUnsupported)
      return(rates_total);
   if(rates_total < 3)
      return(0);

   if(prev_calculated == 0)
     {
      g_useReal = false;
      if(InpVolume == ORB_VOL_REAL)
        {
         double sum = 0;
         for(int k = MathMax(0, rates_total - 500); k < rates_total; k++)
            sum += (double)volume[k];
         g_useReal = (sum > 0);
         Print("ORBVWAPStats: VWAP volume = ", g_useReal ? "real volume" : "tick volume (no real volume available)");
        }
      g_lastStatBar = 0;
     }

   int start = (prev_calculated > 1) ? prev_calculated - 1 : 0;
   int last = rates_total - 1;

   for(int i = start; i < rates_total; i++)
     {
      BHi[i] = EMPTY_VALUE;
      BLo[i] = EMPTY_VALUE;
      BL1[i] = EMPTY_VALUE;
      BL2[i] = EMPTY_VALUE;
      BS1[i] = EMPTY_VALUE;
      BS2[i] = EMPTY_VALUE;
      BVwap[i] = EMPTY_VALUE;
      BState[i] = EMPTY_VALUE;
      CEvt[i] = 0;
      CFlags[i] = 0;
      CHi[i] = 0;
      CLo[i] = 0;
      CPV[i] = 0;
      CV[i] = 0;

      long rel = (long)time[i] - g_off - g_startSec;     // seconds since the session start of day 0
      long key = rel / 86400;
      if(rel % 86400 < 0)
         key--;
      long pos = rel - key * 86400;
      if(pos >= g_sessLen)
        {
         CKey[i] = -1;
         continue;
        }
      CKey[i] = (double)key;
      bool same = (i > 0 && (long)CKey[i - 1] == key);

      //--- VWAP accumulation (typical price x volume)
      double vol = g_useReal ? (double)volume[i] : (double)tick_volume[i];
      double tp = (high[i] + low[i] + close[i]) / 3.0;
      CPV[i] = (same ? CPV[i - 1] : 0.0) + tp * vol;
      CV[i] = (same ? CV[i - 1] : 0.0) + vol;
      if(i == last)
        {
         // forming bar: repeat the last closed value
         if(same && BVwap[i - 1] != EMPTY_VALUE)
            BVwap[i] = BVwap[i - 1];
        }
      else if(CV[i] > 0)
         BVwap[i] = CPV[i] / CV[i];

      //--- Opening range
      if(pos < g_orSec)
        {
         CHi[i] = same ? MathMax(CHi[i - 1], high[i]) : high[i];
         CLo[i] = same ? MathMin(CLo[i - 1], low[i]) : low[i];
         continue;
        }
      if(!same || CHi[i - 1] <= 0)
         continue;                                       // no opening range data in this session
      double hi = CHi[i - 1];
      double lo = CLo[i - 1];
      double R = hi - lo;
      if(R <= 0)
         continue;
      CHi[i] = hi;
      CLo[i] = lo;
      int f = (int)CFlags[i - 1] | FL_OR;

      //--- Targets after the first break (the break bar itself is not counted)
      if((f & FL_FBUP) != 0)
        {
         if(high[i] >= hi + R)
            f |= FL_R1;
         if(high[i] >= hi + 2.0 * R)
            f |= FL_R1 | FL_R2;
        }
      else if((f & FL_FBDN) != 0)
        {
         if(low[i] <= lo - R)
            f |= FL_R1;
         if(low[i] <= lo - 2.0 * R)
            f |= FL_R1 | FL_R2;
        }
      //--- Breaks on the close of the bar
      if(close[i] > hi && (f & FL_UP) == 0)
        {
         f |= FL_UP;
         CEvt[i] = 1;
         if((f & (FL_FBUP | FL_FBDN)) == 0)
            f |= FL_FBUP;
        }
      if(close[i] < lo && (f & FL_DOWN) == 0)
        {
         f |= FL_DOWN;
         CEvt[i] = -1;
         if((f & (FL_FBUP | FL_FBDN)) == 0)
            f |= FL_FBDN;
        }
      CFlags[i] = f;

      BHi[i] = hi;
      BLo[i] = lo;
      BL1[i] = hi + R;
      BL2[i] = hi + 2.0 * R;
      BS1[i] = lo - R;
      BS2[i] = lo - 2.0 * R;
      if(i == last)
        {
         // forming bar: repeat the last closed break state
         BState[i] = (BState[i - 1] == EMPTY_VALUE) ? 0 : BState[i - 1];
        }
      else
         BState[i] = ((f & FL_FBUP) != 0) ? 1 : (((f & FL_FBDN) != 0) ? -1 : 0);
     }

   //--- Alerts and statistics only when a new bar has appeared
   if(!g_alertInit)
     {
      g_lastAlertBar = time[last - 1];                    // do not alert on history
      g_alertInit = true;
     }
   else if(time[last - 1] > g_lastAlertBar)
     {
      int j0 = last - 1;
      while(j0 > 0 && time[j0 - 1] > g_lastAlertBar && last - j0 < 50)
         j0--;
      for(int j = j0; j <= last - 1; j++)
         if(CEvt[j] != 0)
            RaiseAlert(j, (int)CEvt[j], time[j], close[j]);
      g_lastAlertBar = time[last - 1];
     }

   if(time[last] != g_lastStatBar)
     {
      g_lastStatBar = time[last];
      UpdateStatsAndDraw(rates_total);
     }
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Collect the last sessions (newest first) from the working buffers |
//+------------------------------------------------------------------+
int CollectSessions(const int rates_total, SessRec &rec[], const int maxS)
  {
   ArrayResize(rec, maxS);
   int found = 0;
   long lastKey = -2;
   for(int i = rates_total - 1; i >= 0 && found < maxS; i--)
     {
      long k = (long)CKey[i];
      if(k < 0 || k == lastKey)
         continue;
      lastKey = k;
      rec[found].key = k;
      rec[found].flags = (int)CFlags[i];
      rec[found].hi = CHi[i];
      rec[found].lo = CLo[i];
      rec[found].active = (i == rates_total - 1);
      found++;
     }
   return(found);
  }

//+------------------------------------------------------------------+
void UpdateStatsAndDraw(const int rates_total)
  {
   SessRec rec[];
   int maxS = MathMax(InpStatsDays, InpDaysBack) + 1;
   int cnt = CollectSessions(rates_total, rec, maxS);

   //--- Statistics over the last N finished sessions with a complete opening range
   int taken = 0, valid = 0, nUp = 0, nDn = 0, nBoth = 0, nNone = 0, nBrk = 0, nR1 = 0, nR2 = 0;
   for(int s = 0; s < cnt && taken < InpStatsDays; s++)
     {
      if(rec[s].active)
         continue;
      taken++;
      int f = rec[s].flags;
      if((f & FL_OR) == 0)
         continue;
      valid++;
      bool up = (f & FL_UP) != 0, dn = (f & FL_DOWN) != 0;
      if(up && dn)
         nBoth++;
      else if(up)
         nUp++;
      else if(dn)
         nDn++;
      else
         nNone++;
      if((f & (FL_FBUP | FL_FBDN)) != 0)
        {
         nBrk++;
         if((f & FL_R1) != 0)
            nR1++;
         if((f & FL_R2) != 0)
            nR2++;
        }
     }
   if(InpPrintStats)
      PrintFormat("ORBVWAPStats stats: sessions=%d valid=%d up=%d down=%d both=%d none=%d breakout=%d r1=%d r2=%d",
                  taken, valid, nUp, nDn, nBoth, nNone, nBrk, nR1, nR2);

   if(InpShowPanel)
      DrawPanel(taken, valid, nUp, nDn, nBoth, nNone, nBrk, nR1, nR2);
   else
      ObjectsDeleteAll(0, PFX + "PNL_");

   //--- Boxes
   ObjectsDeleteAll(0, PFX + "BOX_");
   for(int s = 0; s < cnt && s < InpDaysBack; s++)
     {
      if((rec[s].flags & FL_OR) == 0)
         continue;
      datetime t0 = (datetime)(rec[s].key * 86400 + g_startSec + g_off);
      datetime t1 = t0 + (datetime)g_orSec;
      string nm = PFX + "BOX_" + IntegerToString(rec[s].key);
      if(!ObjectCreate(0, nm, OBJ_RECTANGLE, 0, t0, rec[s].hi, t1, rec[s].lo))
         continue;
      ObjectSetInteger(0, nm, OBJPROP_COLOR, InpBoxColor);
      ObjectSetInteger(0, nm, OBJPROP_FILL, InpFillBox);
      ObjectSetInteger(0, nm, OBJPROP_BACK, true);
      ObjectSetInteger(0, nm, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, nm, OBJPROP_HIDDEN, true);
      ObjectSetString(0, nm, OBJPROP_TOOLTIP,
                      StringFormat("Opening range %s: %s - %s", g_rangeTxt,
                                   DoubleToString(rec[s].lo, _Digits), DoubleToString(rec[s].hi, _Digits)));
     }
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
string Pct(const int n, const int d)
  {
   if(d <= 0)
      return("  - ");
   return(StringFormat("%3.0f%%", 100.0 * n / d));
  }

void PanelLine(const int idx, const string text, const color clr)
  {
   string nm = PFX + "PNL_L" + IntegerToString(idx);
   if(ObjectFind(0, nm) < 0)
     {
      ObjectCreate(0, nm, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, nm, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, nm, OBJPROP_HIDDEN, true);
      ObjectSetString(0, nm, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, nm, OBJPROP_FONTSIZE, 9);
     }
   int corner = (InpCorner == ORB_TOP_LEFT) ? CORNER_LEFT_UPPER :
                (InpCorner == ORB_TOP_RIGHT) ? CORNER_RIGHT_UPPER :
                (InpCorner == ORB_BOTTOM_LEFT) ? CORNER_LEFT_LOWER : CORNER_RIGHT_LOWER;
   bool right = (InpCorner == ORB_TOP_RIGHT || InpCorner == ORB_BOTTOM_RIGHT);
   bool bottom = (InpCorner == ORB_BOTTOM_LEFT || InpCorner == ORB_BOTTOM_RIGHT);
   ObjectSetInteger(0, nm, OBJPROP_CORNER, corner);
   ObjectSetInteger(0, nm, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
   const int PW = 262, PH = 9 * 15 + 12;
   int x = right ? InpPanelX + PW - 8 : InpPanelX + 8;
   int y = bottom ? InpPanelY + PH - 6 - idx * 15 : InpPanelY + 6 + idx * 15;
   ObjectSetInteger(0, nm, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, nm, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, nm, OBJPROP_COLOR, clr);
   ObjectSetString(0, nm, OBJPROP_TEXT, text);
  }

void DrawPanel(const int taken, const int valid, const int nUp, const int nDn, const int nBoth,
               const int nNone, const int nBrk, const int nR1, const int nR2)
  {
   const int W = 262, H = 9 * 15 + 12;
   string nm = PFX + "PNL_BG";
   if(ObjectFind(0, nm) < 0)
     {
      ObjectCreate(0, nm, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, nm, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, nm, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, nm, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, nm, OBJPROP_BGCOLOR, C'28,32,40');
      ObjectSetInteger(0, nm, OBJPROP_COLOR, C'90,98,110');
     }
   int corner = (InpCorner == ORB_TOP_LEFT) ? CORNER_LEFT_UPPER :
                (InpCorner == ORB_TOP_RIGHT) ? CORNER_RIGHT_UPPER :
                (InpCorner == ORB_BOTTOM_LEFT) ? CORNER_LEFT_LOWER : CORNER_RIGHT_LOWER;
   bool right = (InpCorner == ORB_TOP_RIGHT || InpCorner == ORB_BOTTOM_RIGHT);
   bool bottom = (InpCorner == ORB_BOTTOM_LEFT || InpCorner == ORB_BOTTOM_RIGHT);
   ObjectSetInteger(0, nm, OBJPROP_CORNER, corner);
   ObjectSetInteger(0, nm, OBJPROP_ANCHOR, right ? ANCHOR_RIGHT_UPPER : ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0, nm, OBJPROP_XDISTANCE, InpPanelX);
   ObjectSetInteger(0, nm, OBJPROP_YDISTANCE, bottom ? InpPanelY + H : InpPanelY);
   ObjectSetInteger(0, nm, OBJPROP_XSIZE, W);
   ObjectSetInteger(0, nm, OBJPROP_YSIZE, H);

   const color tx = C'225,228,235', dim = C'150,158,170';
   int di = valid;
   PanelLine(0, StringFormat("ORB %s", g_rangeTxt), clrWhite);
   PanelLine(1, StringFormat("Last %d sessions (%d valid)", taken, valid), dim);
   PanelLine(2, StringFormat("Break up only    %s  (%d)", Pct(nUp, di), nUp), tx);
   PanelLine(3, StringFormat("Break down only  %s  (%d)", Pct(nDn, di), nDn), tx);
   PanelLine(4, StringFormat("Both sides       %s  (%d)", Pct(nBoth, di), nBoth), tx);
   PanelLine(5, StringFormat("No break         %s  (%d)", Pct(nNone, di), nNone), tx);
   PanelLine(6, StringFormat("After break, of %d days:", nBrk), dim);
   PanelLine(7, StringFormat("Reached 1R %s   2R %s", Pct(nR1, nBrk), Pct(nR2, nBrk)), tx);
   PanelLine(8, "Historical counts, not a forecast", dim);
  }

//+------------------------------------------------------------------+
void RaiseAlert(const int idx, const int dir, const datetime t, const double c)
  {
   string msg = StringFormat("ORB %s %s: bar %s closed %s the opening range (%s) at %s",
                             _Symbol, StringSubstr(EnumToString(_Period), 7), TimeToString(t, TIME_DATE | TIME_MINUTES),
                             dir > 0 ? "ABOVE" : "BELOW", g_rangeTxt, DoubleToString(c, _Digits));
   if(InpAlertPopup)
      Alert(msg);
   else
      Print(msg);
   if(InpAlertPush && !MQLInfoInteger(MQL_TESTER))
      SendNotification(msg);
   if(InpAlertSound && !MQLInfoInteger(MQL_TESTER))
      PlaySound(InpSoundFile);
  }
//+------------------------------------------------------------------+

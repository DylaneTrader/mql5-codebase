//+------------------------------------------------------------------+
//|                                                SpreadHeatmap.mq5 |
//|                                         Muhammad Muqeem Korejo   |
//|                                                                  |
//| A table on the chart: the typical spread of the symbol for every |
//| hour of the day and every weekday, from the spread stored in the |
//| bars of the history. Green = cheap, red = expensive. The hours   |
//| can be shown in the server time, UTC, New York, London and more. |
//| Read-only: it never trades.                                      |
//+------------------------------------------------------------------+
#property copyright "Muhammad Muqeem Korejo"
#property version   "1.00"
#property description "Spread by hour and weekday: when is the spread of this symbol low, when does it widen?"
#property description "Median, average, 90th percentile or maximum. Hours in server time, UTC or a city with the right summer time."
#property indicator_chart_window
#property indicator_buffers 1
#property indicator_plots   0

#include "BrokerTime.mqh"

enum ENUM_SHM_STAT
  {
   SHM_MEDIAN  = 0,   // Median (the middle value)
   SHM_AVERAGE = 1,   // Average
   SHM_P90     = 2,   // 90th percentile (9 of 10 bars are cheaper)
   SHM_MAX     = 3    // Maximum
  };
enum ENUM_SHM_ZONE
  {
   SHM_SERVER    = 0, // Broker server time
   SHM_UTC       = 1, // UTC
   SHM_NEW_YORK  = 2, // New York
   SHM_LONDON    = 3, // London
   SHM_FRANKFURT = 4, // Frankfurt
   SHM_SYDNEY    = 5, // Sydney
   SHM_TOKYO     = 6  // Tokyo
  };

input ENUM_TIMEFRAMES InpTimeframe = PERIOD_M5;      // Bars used (their spread is read)
input int             InpDays      = 60;             // Days of history
input ENUM_SHM_STAT   InpStat      = SHM_MEDIAN;     // Statistic of every cell
input ENUM_SHM_ZONE   InpZone      = SHM_SERVER;     // Hours are shown in
input bool            InpSkipZero  = true;           // Ignore bars with spread 0 (not recorded)
input double          InpGood      = 1.3;            // Green up to this multiple of the symbol's median spread
input double          InpWarn      = 2.0;            // Yellow at this multiple
input double          InpBad       = 4.0;            // Red from this multiple (orange between yellow and red)
input int             InpX         = 10;             // Table: distance from the left, pixels
input int             InpY         = 22;             // Table: distance from the top, pixels
input int             InpFont      = 7;              // Table: font size
input bool            InpExport    = false;          // Write the table to MQL5\Files\SpreadHeatmap_<symbol>.csv

#define SHM_PFX   "SHM_"
#define SHM_CELLW 42
#define SHM_CELLH 14

//--- state --------------------------------------------------------
double      g_calc[];
CBrokerTime g_bt;
bool        g_btFound = false;
int         g_btTries = 0;
datetime    g_lastBar = 0;
double      g_cell[24][8];      // statistic per hour and column (0 = Monday ... 6 = Sunday, 7 = all days)
int         g_count[24][8];     // bars in every cell
int         g_bars = 0;
double      g_baseline = 0.0;   // median spread of all bars
string      g_note = "";

//+------------------------------------------------------------------+
//| helpers                                                          |
//+------------------------------------------------------------------+
double StatOf(double &values[], const int n, const ENUM_SHM_STAT stat)
  {
   if(n <= 0)
      return 0.0;
   if(stat == SHM_AVERAGE)
     {
      double s = 0.0;
      for(int i = 0; i < n; i++)
         s += values[i];
      return s / n;
     }
   double v[];
   ArrayResize(v, n);
   ArrayCopy(v, values, 0, 0, n);
   ArraySort(v);
   if(stat == SHM_MAX)
      return v[n - 1];
   if(stat == SHM_P90)
     {
      int k = (int)MathCeil(0.9 * n) - 1;      // nearest rank
      return v[MathMax(0, MathMin(n - 1, k))];
     }
   return (n % 2 == 1) ? v[n / 2] : 0.5 * (v[n / 2 - 1] + v[n / 2]);
  }

ENUM_BT_ZONE BtZone()
  {
   switch(InpZone)
     {
      case SHM_UTC:       return BT_UTC;
      case SHM_NEW_YORK:  return BT_NEW_YORK;
      case SHM_LONDON:    return BT_LONDON;
      case SHM_FRANKFURT: return BT_FRANKFURT;
      case SHM_SYDNEY:    return BT_SYDNEY;
      case SHM_TOKYO:     return BT_TOKYO;
     }
   return BT_SERVER;
  }

string ZoneText()
  {
   if(InpZone == SHM_SERVER || (InpZone != SHM_SERVER && !g_btFound))
      return "server time";
   return g_bt.ZoneName(BtZone());
  }

//--- the wall clock of a bar in the chosen zone
datetime LocalTime(const datetime serverTime)
  {
   if(InpZone == SHM_SERVER || !g_btFound)
      return serverTime;
   return g_bt.UtcToZone(BtZone(), g_bt.ServerToUtc((long)serverTime));
  }

//+------------------------------------------------------------------+
//| Calculation                                                      |
//+------------------------------------------------------------------+
void Calculate()
  {
   ArrayInitialize(g_cell, 0.0);
   ArrayInitialize(g_count, 0);
   g_bars = 0;
   g_baseline = 0.0;
   g_note = "";
   if(InpZone != SHM_SERVER && !g_btFound && g_btTries < 50)
     {
      g_btTries++;
      g_btFound = g_bt.DetectFromHistory(_Symbol);
     }
   if(InpZone != SHM_SERVER && !g_btFound)
      g_note = "broker clock not found yet: hours are in server time";
   MqlRates rt[];
   datetime to = TimeCurrent();
   datetime from = to - (datetime)InpDays * 86400;
   int n = CopyRates(_Symbol, InpTimeframe, from, to, rt);
   if(n <= 0)
     {
      g_note = "no history yet";
      return;
     }
   //--- one pass: hour, column and spread of every usable bar (in the chosen zone)
   int bh[], bc[];
   double bs[];
   ArrayResize(bh, n);
   ArrayResize(bc, n);
   ArrayResize(bs, n);
   int m = 0;
   for(int i = 0; i < n; i++)
     {
      if(InpSkipZero && rt[i].spread <= 0)
         continue;
      MqlDateTime d;
      TimeToStruct(LocalTime(rt[i].time), d);
      bh[m] = d.hour;
      bc[m] = (d.day_of_week + 6) % 7;       // Monday = 0
      bs[m] = (double)rt[i].spread;
      m++;
     }
   g_bars = m;
   if(m == 0)
     {
      g_note = "the bars of this timeframe have no spread recorded";
      return;
     }
   double all[];
   ArrayResize(all, m);
   ArrayCopy(all, bs, 0, 0, m);
   g_baseline = StatOf(all, m, SHM_MEDIAN);
   double vals[];
   ArrayResize(vals, m);
   for(int h = 0; h < 24; h++)
      for(int c = 0; c < 8; c++)
        {
         int k = 0;
         for(int i = 0; i < m; i++)
            if(bh[i] == h && (c == 7 || bc[i] == c))
               vals[k++] = bs[i];
         g_count[h][c] = k;
         g_cell[h][c] = StatOf(vals, k, InpStat);
        }
  }

//+------------------------------------------------------------------+
//| Drawing                                                          |
//+------------------------------------------------------------------+
color Heat(const double ratio)
  {
   //--- green up to InpGood, yellow at InpWarn, orange in between, red from InpBad
   color stops[4] = {C'70,170,100', C'235,215,80', C'240,150,60', C'215,60,55'};
   double marks[4];
   marks[0] = MathMax(InpGood, 0.01);
   marks[1] = MathMax(InpWarn, marks[0] + 0.01);
   marks[3] = MathMax(InpBad, marks[1] + 0.02);
   marks[2] = 0.5 * (marks[1] + marks[3]);
   if(ratio <= marks[0])
      return stops[0];
   if(ratio >= marks[3])
      return stops[3];
   for(int i = 0; i < 3; i++)
      if(ratio <= marks[i + 1])
        {
         double t = (ratio - marks[i]) / (marks[i + 1] - marks[i]);
         int r1 = (int)(stops[i] & 0xFF), g1 = (int)((stops[i] >> 8) & 0xFF), b1 = (int)((stops[i] >> 16) & 0xFF);
         int r2 = (int)(stops[i + 1] & 0xFF), g2 = (int)((stops[i + 1] >> 8) & 0xFF), b2 = (int)((stops[i + 1] >> 16) & 0xFF);
         return (color)((int)(r1 + (r2 - r1) * t) | ((int)(g1 + (g2 - g1) * t) << 8) | ((int)(b1 + (b2 - b1) * t) << 16));
        }
   return stops[3];
  }

void PutLabel(const string name, const int x, const int y, const string text, const color clr, const int size, const ENUM_ANCHOR_POINT anchor)
  {
   string n = SHM_PFX + name;
   if(ObjectFind(0, n) < 0)
     {
      ObjectCreate(0, n, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, n, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetString(0, n, OBJPROP_FONT, "Arial");
     }
   ObjectSetInteger(0, n, OBJPROP_ANCHOR, anchor);
   ObjectSetInteger(0, n, OBJPROP_FONTSIZE, size);
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, n, OBJPROP_COLOR, clr);
   ObjectSetString(0, n, OBJPROP_TEXT, text);
  }

void PutBox(const string name, const int x, const int y, const int w, const int h, const color bg)
  {
   string n = SHM_PFX + name;
   if(ObjectFind(0, n) < 0)
     {
      ObjectCreate(0, n, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, n, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, n, OBJPROP_BORDER_TYPE, BORDER_FLAT);
     }
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, n, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, n, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, n, OBJPROP_BGCOLOR, bg);
   ObjectSetInteger(0, n, OBJPROP_COLOR, bg);
  }

string TfName()
  {
   return StringSubstr(EnumToString(InpTimeframe), 7);      // PERIOD_M5 -> M5
  }

string StatName()
  {
   switch(InpStat)
     {
      case SHM_AVERAGE: return "average";
      case SHM_P90:     return "90th percentile";
      case SHM_MAX:     return "maximum";
     }
   return "median";
  }

void Draw()
  {
   if(MQLInfoInteger(MQL_TESTER) && !MQLInfoInteger(MQL_VISUAL_MODE))
      return;
   const string wd[8] = {"Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun", "All"};
   //--- columns that have data (Saturday and Sunday only when the chosen zone puts bars there)
   int cols[8];
   int nc = 0;
   for(int c = 0; c < 8; c++)
     {
      bool any = false;
      for(int h = 0; h < 24 && !any; h++)
         any = g_count[h][c] > 0;
      if(any || c < 5 || c == 7)
         cols[nc++] = c;
     }
   int hasDec = (g_baseline < 10.0) ? 1 : 0;
   int x0 = InpX, y0 = InpY;
   int w = 34 + nc * SHM_CELLW + 6;
   int top = 3 * (InpFont + 8) + 4;
   PutBox("bg", x0 - 4, y0 - 4, w, top + 25 * SHM_CELLH + 14, C'255,255,255');
   ObjectSetInteger(0, SHM_PFX + "bg", OBJPROP_COLOR, C'180,180,180');
   //--- info lines
   double lo = 1e100, hi = -1.0;
   int loH = -1, hiH = -1;
   for(int h = 0; h < 24; h++)
     {
      if(g_count[h][7] < 5)
         continue;
      if(g_cell[h][7] < lo)
        {
         lo = g_cell[h][7];
         loH = h;
        }
      if(g_cell[h][7] > hi)
        {
         hi = g_cell[h][7];
         hiH = h;
        }
     }
   PutLabel("i0", x0, y0, StringFormat("%s spread, %s, %s bars %d", _Symbol, StatName(), TfName(), g_bars), clrBlack, InpFont + 1, ANCHOR_LEFT_UPPER);
   PutLabel("i1", x0, y0 + InpFont + 8, StringFormat("Hours: %s. Typical spread of the symbol: %s points", ZoneText(), DoubleToString(g_baseline, hasDec)), clrDimGray, InpFont, ANCHOR_LEFT_UPPER);
   string best = (loH >= 0) ? StringFormat("Cheapest hour %02d:00 (%s)   Most expensive %02d:00 (%s)", loH, DoubleToString(lo, hasDec), hiH, DoubleToString(hi, hasDec)) : "Not enough bars yet";
   PutLabel("i2", x0, y0 + 2 * (InpFont + 8), (g_note != "") ? g_note : best, (g_note != "") ? clrCrimson : clrDimGray, InpFont, ANCHOR_LEFT_UPPER);
   //--- header
   int ty = y0 + top;
   for(int k = 0; k < nc; k++)
      PutLabel("h" + IntegerToString(k), x0 + 34 + k * SHM_CELLW + SHM_CELLW / 2, ty, wd[cols[k]], clrBlack, InpFont, ANCHOR_UPPER);
   //--- the rows
   MqlDateTime nowL;
   TimeToStruct(LocalTime(TimeCurrent()), nowL);
   for(int h = 0; h < 24; h++)
     {
      int ry = ty + SHM_CELLH + h * SHM_CELLH;
      bool isNow = (h == nowL.hour);
      PutLabel("r" + IntegerToString(h), x0 + 30, ry, (isNow ? ">" : "") + StringFormat("%02d", h), isNow ? clrBlack : clrDimGray, InpFont, ANCHOR_RIGHT_UPPER);
      for(int k = 0; k < nc; k++)
        {
         int c = cols[k];
         string id = IntegerToString(h) + "_" + IntegerToString(k);
         int cx = x0 + 34 + k * SHM_CELLW;
         if(g_count[h][c] < 3 || g_baseline <= 0.0)
           {
            PutBox("b" + id, cx, ry, SHM_CELLW - 2, SHM_CELLH - 1, C'236,236,236');
            PutLabel("t" + id, cx + (SHM_CELLW - 2) / 2, ry, "-", clrGray, InpFont, ANCHOR_UPPER);
            continue;
           }
         color bg = Heat(g_cell[h][c] / g_baseline);
         int lum = (int)(0.3 * (bg & 0xFF) + 0.59 * ((bg >> 8) & 0xFF) + 0.11 * ((bg >> 16) & 0xFF));
         PutBox("b" + id, cx, ry, SHM_CELLW - 2, SHM_CELLH - 1, bg);
         PutLabel("t" + id, cx + (SHM_CELLW - 2) / 2, ry, DoubleToString(g_cell[h][c], hasDec), lum > 140 ? clrBlack : clrWhite, InpFont, ANCHOR_UPPER);
        }
     }
   ChartRedraw();
  }

void RemoveAll()
  {
   ObjectsDeleteAll(0, SHM_PFX);
  }

//--- CSV: one row per hour, the 7 weekday columns and "all"; then the same for the bar counts
void ExportCsv()
  {
   string file = "SpreadHeatmap_" + _Symbol + ".csv";
   int f = FileOpen(file, FILE_WRITE | FILE_TXT | FILE_ANSI);
   if(f == INVALID_HANDLE)
     {
      Print("SpreadHeatmap: cannot write ", file, ", error ", GetLastError());
      return;
     }
   FileWriteString(f, StringFormat("symbol=%s;timeframe=%s;days=%d;stat=%s;zone=%s;baseline=%.4f;bars=%d\r\n", _Symbol, EnumToString(InpTimeframe), InpDays, StatName(), ZoneText(), g_baseline, g_bars));
   FileWriteString(f, "hour;Mon;Tue;Wed;Thu;Fri;Sat;Sun;All;n_Mon;n_Tue;n_Wed;n_Thu;n_Fri;n_Sat;n_Sun;n_All\r\n");
   for(int h = 0; h < 24; h++)
     {
      string line = StringFormat("%d", h);
      for(int c = 0; c < 8; c++)
         line += StringFormat(";%.4f", g_cell[h][c]);
      for(int c = 0; c < 8; c++)
         line += StringFormat(";%d", g_count[h][c]);
      FileWriteString(f, line + "\r\n");
     }
   FileClose(f);
  }

void Refresh()
  {
   Calculate();
   Draw();
   if(InpExport)
      ExportCsv();
  }

//+------------------------------------------------------------------+
//| Events                                                           |
//+------------------------------------------------------------------+
int OnInit()
  {
   SetIndexBuffer(0, g_calc, INDICATOR_CALCULATIONS);
   IndicatorSetString(INDICATOR_SHORTNAME, "Spread Heatmap");
   if(InpDays < 5)
     {
      Print("SpreadHeatmap: Days must be at least 5");
      return INIT_PARAMETERS_INCORRECT;
     }
   if(InpZone != SHM_SERVER)
      g_btFound = g_bt.DetectFromHistory(_Symbol);
   EventSetTimer(5);
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   if(reason != REASON_CHARTCHANGE && reason != REASON_PARAMETERS && reason != REASON_RECOMPILE)
      RemoveAll();
  }

void OnTimer()
  {
   //--- the marker of the current hour moves, and the history grows: look again every minute
   static ulong last = 0;
   ulong now = GetTickCount64();
   ulong wait = (g_bars == 0) ? 5000 : 60000;
   if(now - last >= wait)     // a symbol whose history is still loading is asked again after 5 seconds
     {
      last = now;
      Refresh();
     }
  }

int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[], const double &open[], const double &high[],
                const double &low[], const double &close[], const long &tick_volume[], const long &volume[], const int &spread[])
  {
   datetime bar = iTime(_Symbol, InpTimeframe, 0);
   if(bar != g_lastBar)
     {
      g_lastBar = bar;
      Refresh();
     }
   return rates_total;
  }
//+------------------------------------------------------------------+

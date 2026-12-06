//+------------------------------------------------------------------+
//|                                               Spread_By_Hour.mq5 |
//| Average and maximum spread for each hour of the day (server      |
//| time), read from the symbol's bar history, drawn as a panel.     |
//| Shows the current spread against the usual spread of this hour   |
//| and the cost of the spread for 1 lot in the account currency.    |
//+------------------------------------------------------------------+
#property copyright "Saad Ferdi"
#property version   "1.00"
#property description "Spread by hour of the day (broker server time): average and maximum, from the bar history."
#property description "Shows the live spread against the usual spread of the current hour, and the spread cost of 1 lot."
#property description "Optional CSV export to MQL5\\Files."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input int             InpDays      = 20;             // Days of history to analyse
input ENUM_TIMEFRAMES InpTF        = PERIOD_M5;      // Bars used for the statistics
input bool            InpSkipZero  = true;           // Ignore bars with spread 0 (no data)
input bool            InpExportCSV = false;          // Write the table to MQL5\Files
input int             InpX         = 10;             // Panel X offset (pixels)
input int             InpY         = 25;             // Panel Y offset (pixels)
input int             InpBarWidth  = 120;            // Width of the longest bar (pixels)
input color           InpLowColor  = clrSeaGreen;    // Colour of the cheapest hours
input color           InpHighColor = clrTomato;      // Colour of the most expensive hours
input color           InpTextColor = clrWhiteSmoke;  // Text colour
input color           InpBgColor   = C'24,26,32';    // Panel background

#define PFX   "SPRH_"
#define ROW_H 14
#define HDR   48

double   g_avg[24], g_max[24];
long     g_cnt[24];
int      g_bars    = 0;
datetime g_from    = 0;
bool     g_pending = true;
datetime g_lastCalc = 0;
bool     g_exported = false;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpDays < 1 || InpBarWidth < 20)
      return(INIT_PARAMETERS_INCORRECT);
   if(PeriodSeconds(InpTF) > 3600)
     {
      Print("Spread By Hour: use a timeframe of H1 or lower for the statistics");
      return(INIT_PARAMETERS_INCORRECT);
     }
   IndicatorSetString(INDICATOR_SHORTNAME, "Spread By Hour");
   EventSetTimer(1);   // history may not be loaded yet: retry every second
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0, PFX);
  }

//+------------------------------------------------------------------+
void OnTimer()
  {
   //--- full recalculation while waiting for data, then every 10 minutes
   if(g_pending || TimeCurrent() - g_lastCalc >= 600)
      Refresh();
  }

//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[], const double &high[],
                const double &low[], const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   if(g_pending)
      Refresh();
   else
      DrawLive();
   return(rates_total);
  }

//+------------------------------------------------------------------+
void Refresh()
  {
   if(!Compute())
     {
      g_pending = true;
      return;
     }
   g_pending  = false;
   g_lastCalc = TimeCurrent();
   DrawPanel();
   DrawLive();
   if(InpExportCSV && !g_exported)
      g_exported = ExportCSV();
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Average / maximum spread per server hour over the last N days    |
//+------------------------------------------------------------------+
bool Compute()
  {
   datetime to   = TimeCurrent();
   datetime from = to - (datetime)InpDays * 86400;
   if(to == 0)
      return(false);
   MqlRates r[];
   int n = CopyRates(_Symbol, InpTF, from, to, r);
   if(n < 24)
      return(false);

   double sum[24];
   ArrayInitialize(sum, 0.0);
   ArrayInitialize(g_max, 0.0);
   ArrayInitialize(g_cnt, 0);
   int used = 0;
   for(int i = 0; i < n; i++)
     {
      if(InpSkipZero && r[i].spread <= 0)
         continue;
      MqlDateTime dt;
      TimeToStruct(r[i].time, dt);
      int h = dt.hour;
      sum[h] += r[i].spread;
      g_cnt[h]++;
      if(r[i].spread > g_max[h])
         g_max[h] = r[i].spread;
      used++;
     }
   if(used == 0)
      return(false);
   for(int h = 0; h < 24; h++)
      g_avg[h] = (g_cnt[h] > 0) ? sum[h] / (double)g_cnt[h] : 0.0;
   g_bars = used;
   g_from = r[0].time;
   return(true);
  }

//+------------------------------------------------------------------+
//| Spread cost of 1 lot, in account currency, for a spread in points|
//+------------------------------------------------------------------+
double LotCost(double points)
  {
   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double tickSize  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   if(tickSize <= 0.0)
      return(0.0);
   return(points * _Point / tickSize * tickValue);
  }

//+------------------------------------------------------------------+
color Mix(color a, color b, double t)
  {
   t = MathMax(0.0, MathMin(1.0, t));
   int ra = (int)(a & 0xFF), ga = (int)((a >> 8) & 0xFF), ba = (int)((a >> 16) & 0xFF);
   int rb = (int)(b & 0xFF), gb = (int)((b >> 8) & 0xFF), bb = (int)((b >> 16) & 0xFF);
   int rr = (int)MathRound(ra + (rb - ra) * t);
   int gg = (int)MathRound(ga + (gb - ga) * t);
   int bl = (int)MathRound(ba + (bb - ba) * t);
   return((color)(rr | (gg << 8) | (bl << 16)));
  }

//+------------------------------------------------------------------+
void Rect(string name, int x, int y, int w, int h, color bg, color border)
  {
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, MathMax(w, 1));
   ObjectSetInteger(0, name, OBJPROP_YSIZE, MathMax(h, 1));
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, bg);
   ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, name, OBJPROP_COLOR, border);
   ObjectSetInteger(0, name, OBJPROP_BACK, false);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
  }

//+------------------------------------------------------------------+
void Text(string name, int x, int y, string txt, color clr, int size = 8)
  {
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
   ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetString(0, name, OBJPROP_TEXT, txt);
   ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, size);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
  }

//+------------------------------------------------------------------+
int PanelWidth() { return(10 + 26 + InpBarWidth + 110); }

//+------------------------------------------------------------------+
void DrawPanel()
  {
   double lo = DBL_MAX, hi = 0.0;
   for(int h = 0; h < 24; h++)
      if(g_cnt[h] > 0)
        {
         lo = MathMin(lo, g_avg[h]);
         hi = MathMax(hi, g_avg[h]);
        }
   if(hi <= 0.0)
      return;

   int w = PanelWidth();
   int top = InpY + HDR;
   Rect(PFX + "bg", InpX, InpY, w, HDR + 24 * ROW_H + 40, InpBgColor, clrDimGray);
   Text(PFX + "t1", InpX + 8, InpY + 5, "Spread by hour (server time)  " + _Symbol, InpTextColor, 9);
   string tf = StringSubstr(EnumToString(InpTF), 7);   // "PERIOD_M5" -> "M5"
   Text(PFX + "t2", InpX + 8, InpY + 20,
        StringFormat("%d days of %s bars since %s", InpDays, tf, TimeToString(g_from, TIME_DATE)),
        clrSilver, 7);
   Text(PFX + "t3", InpX + 40 + InpBarWidth, InpY + 34, "avg / max pts", clrSilver, 7);

   for(int h = 0; h < 24; h++)
     {
      int y = top + h * ROW_H;
      string id = IntegerToString(h);
      Text(PFX + "h" + id, InpX + 8, y, StringFormat("%02d", h), InpTextColor);
      if(g_cnt[h] == 0)
        {
         ObjectDelete(0, PFX + "b" + id);
         Text(PFX + "v" + id, InpX + 36, y, "no data", clrGray);
         continue;
        }
      double t  = (hi > lo) ? (g_avg[h] - lo) / (hi - lo) : 0.0;
      int    bw = (int)MathRound(InpBarWidth * g_avg[h] / hi);
      color  c  = Mix(InpLowColor, InpHighColor, t);
      Rect(PFX + "b" + id, InpX + 34, y + 2, bw, ROW_H - 4, c, c);
      Text(PFX + "v" + id, InpX + 40 + InpBarWidth, y,
           StringFormat("%6.1f / %4.0f", g_avg[h], g_max[h]), InpTextColor);
     }
  }

//+------------------------------------------------------------------+
//| Live line: current spread vs the usual spread of this hour       |
//+------------------------------------------------------------------+
void DrawLive()
  {
   if(g_pending)
      return;
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   int    h    = dt.hour;
   long   now  = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   double usual = g_avg[h];
   int    y    = InpY + HDR + 24 * ROW_H + 6;
   string cur  = AccountInfoString(ACCOUNT_CURRENCY);

   string l1 = StringFormat("Now %02d:00  spread %d pts", h, (int)now);
   if(usual > 0.0)
      l1 += StringFormat("  (%.1fx usual %.1f)", now / usual, usual);
   color c1 = (usual > 0.0 && now > 1.5 * usual) ? InpHighColor : InpTextColor;
   Text(PFX + "n1", InpX + 8, y, l1, c1);
   Text(PFX + "n2", InpX + 8, y + ROW_H,
        StringFormat("1 lot: %.2f %s now, %.2f %s at this hour's avg",
                     LotCost((double)now), cur, LotCost(usual), cur),
        clrSilver, 7);

   //--- mark the current hour
   string m = PFX + "mark";
   Text(m, InpX + 1, InpY + HDR + h * ROW_H, ">", clrGold);
  }

//+------------------------------------------------------------------+
bool ExportCSV()
  {
   string fn = "SpreadByHour_" + _Symbol + ".csv";
   int f = FileOpen(fn, FILE_WRITE | FILE_CSV | FILE_ANSI, ',');
   if(f == INVALID_HANDLE)
     {
      Print("Spread By Hour: cannot write ", fn, " error ", GetLastError());
      return(false);
     }
   FileWrite(f, "hour", "avg_spread_pts", "max_spread_pts", "bars", "avg_cost_1lot");
   for(int h = 0; h < 24; h++)
      FileWrite(f, h, DoubleToString(g_avg[h], 2), DoubleToString(g_max[h], 0),
                g_cnt[h], DoubleToString(LotCost(g_avg[h]), 2));
   FileClose(f);
   Print("Spread By Hour: table written to MQL5\\Files\\", fn);
   return(true);
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//|                                                VolumeProfile.mq5 |
//|                                                            DeeFX |
//|                           https://www.mql5.com/en/users/mt4egm   |
//+------------------------------------------------------------------+
//| A TradingView-style volume profile on an MT5 chart: horizontal   |
//| bars at the right edge, one per price row, long where the most   |
//| volume traded. Each row is split into up volume (bars that       |
//| closed at or above their open) and down volume. The point of     |
//| control (the busiest row) and the value area (the rows around it |
//| that hold the chosen share of the volume) are marked.            |
//|                                                                  |
//| Range: the bars visible on the chart (it follows scrolling and   |
//| zoom), the last N bars, or today since the server day began.     |
//|                                                                  |
//| Detail: each bar's volume is spread evenly over the rows its     |
//| high-low range covers. For a finer split it reads the lowest     |
//| timeframe (M1 up) whose bar count for the range stays within     |
//| "Lower-timeframe bars"; while that history is not loaded yet it  |
//| uses the chart's own bars and tries again a second later.        |
//|                                                                  |
//| Tick volume by default: on forex and CFD symbols that is the     |
//| number of price changes, not traded contracts. It draws only: no |
//| buffers, no trading, objects named TVP_*, removed with it.       |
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
#property description "Volume profile at the right edge, as on TradingView: point of control and value area."
#property description "Covers the visible bars, the last N bars, or today."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

enum ENUM_VP_RANGE
  {
   VP_VISIBLE = 0,   // The bars visible on the chart
   VP_LAST    = 1,   // The last N bars
   VP_TODAY   = 2    // Today, since the server day began
  };

enum ENUM_VP_VOLUME
  {
   VP_TICK = 0,      // Tick volume
   VP_REAL = 1       // Real volume, where the symbol has it
  };
//+------------------------------------------------------------------+
//| Input parameters                                                 |
//+------------------------------------------------------------------+
input int            InpInstance   = 0;                 // Instance number (set by a script, leave 0)
input group "Profile"
input ENUM_VP_RANGE  InpRange      = VP_VISIBLE;        // Bars the profile covers
input int            InpBars       = 300;               // N, when it covers the last N bars (10 to 5000)
input int            InpRows       = 24;                // Rows, price levels (10 to 200)
input int            InpValueArea  = 70;                // Value area, percent of the volume (50 to 95)
input ENUM_VP_VOLUME InpVolume     = VP_TICK;           // Volume
input int            InpDetailBars = 20000;             // Lower-timeframe bars read for detail (0 = chart bars only)
input group "Display"
input int            InpWidthPct   = 25;                // Profile width, percent of the chart (5 to 60)
input bool           InpSplit      = true;              // Split each row into up and down volume
input color          InpUpColor    = C'8,153,129';      // Up volume colour
input color          InpDownColor  = C'242,54,69';      // Down volume colour
input int            InpVAOpacity  = 55;                // Strength inside the value area, percent
input int            InpOutOpacity = 25;                // Strength outside the value area, percent
input bool           InpPOC        = true;              // Draw the point of control line
input color          InpPOCColor   = C'255,152,0';      // Point of control colour
input bool           InpVALines    = false;             // Draw value area high and low lines
input color          InpVAColor    = C'41,98,255';      // Value area line colour

#define VP_PREFIX   "TVP_"
#define VP_MAX_ROWS 200
#define VP_NAME     "Volume Profile"

//--- the chart this copy draws on, -1 = not found yet
long     g_chart    = -1;
//--- this copy's own short name: the name plus a number no other copy has
string   g_name     = "";
//--- when the profile was last built, milliseconds
ulong    g_built_ms = 0;
//--- the last profile: volume per row, rows, point of control, value area rows
double   g_up[VP_MAX_ROWS], g_dn[VP_MAX_ROWS];
int      g_rows = 0, g_poc = -1, g_va_lo = -1, g_va_hi = -1;
double   g_lo = 0, g_step = 0;
//--- the time range the profile was built for
datetime g_from = 0, g_to = 0;
//--- rebuild at the next chance; the lower timeframe was not ready; rows that have objects
bool     g_dirty = true;
bool     g_retry = false;
int      g_drawn = 0;
//+------------------------------------------------------------------+
//| A number no other copy in this terminal session has              |
//| (a random number is not enough: every copy starts alike)         |
//+------------------------------------------------------------------+
long NextTag(void)
  {
   string n = "VolumeProfile_seq";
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
         ObjectsDeleteAll(g_chart, VP_PREFIX);
         ChartRedraw(g_chart);
        }
      g_chart = found;
      g_drawn = 0;
      g_from = 0;
      g_to = 0;
      g_dirty = true;
     }
   return g_chart >= 0;
  }
//+------------------------------------------------------------------+
//| A colour mixed with the background, percent of the colour        |
//+------------------------------------------------------------------+
color Blend(const color background, const color fg, const int percent)
  {
   int p = MathMax(0, MathMin(100, percent));
   int br = (int)(background & 0xFF), bg = (int)((background >> 8) & 0xFF), bb = (int)((background >> 16) & 0xFF);
   int fr = (int)(fg & 0xFF), fgg = (int)((fg >> 8) & 0xFF), fb = (int)((fg >> 16) & 0xFF);
   int r = br + (fr - br) * p / 100, g = bg + (fgg - bg) * p / 100, b = bb + (fb - bb) * p / 100;
   return (color)(r | (g << 8) | (b << 16));
  }
//+------------------------------------------------------------------+
//| The row a price falls in                                         |
//+------------------------------------------------------------------+
int RowOf(const double price, const double lo, const double step, const int rows)
  {
   int k = (int)MathFloor((price - lo) / step);
   return MathMax(0, MathMin(rows - 1, k));
  }
//+------------------------------------------------------------------+
//| Spreads one bar's volume over the rows its range covers,         |
//| in proportion to the overlap                                     |
//+------------------------------------------------------------------+
void AddBar(const double high, const double low, const double close, const double vol, const bool up,
            const double lo, const double step, const int rows, double &upv[], double &dnv[])
  {
   if(vol <= 0)
      return;
   double range = high - low;
   if(range <= step * 1e-9)
     {
      int k = RowOf(close, lo, step, rows);
      if(up)
         upv[k] += vol;
      else
         dnv[k] += vol;
      return;
     }
   int first = RowOf(low, lo, step, rows), last = RowOf(high, lo, step, rows);
   for(int k = first; k <= last; k++)
     {
      double top = lo + (k + 1) * step, bot = lo + k * step;
      //--- the top row holds the highest price itself
      if(k == rows - 1)
         top = MathMax(top, high);
      double part = MathMin(high, top) - MathMax(low, bot);
      if(part <= 0)
         continue;
      double v = vol * part / range;
      if(up)
         upv[k] += v;
      else
         dnv[k] += v;
     }
  }
//+------------------------------------------------------------------+
//| The busiest row, then the value area grown from it one row at a  |
//| time toward the busier side                                      |
//+------------------------------------------------------------------+
void ValueArea(const double &upv[], const double &dnv[], const int rows, const int pct, int &poc, int &va_lo, int &va_hi)
  {
   poc = -1;
   va_lo = -1;
   va_hi = -1;
   double total = 0, best = -1;
   for(int k = 0; k < rows; k++)
     {
      double t = upv[k] + dnv[k];
      total += t;
      if(t > best)
        {
         best = t;
         poc = k;
        }
     }
   if(poc < 0 || total <= 0)
     {
      poc = -1;
      return;
     }
   va_lo = poc;
   va_hi = poc;
   double have = best, want = total * pct / 100.0;
   while(have < want && (va_lo > 0 || va_hi < rows - 1))
     {
      double below = (va_lo > 0 ? upv[va_lo - 1] + dnv[va_lo - 1] : -1);
      double above = (va_hi < rows - 1 ? upv[va_hi + 1] + dnv[va_hi + 1] : -1);
      if(above >= below)
        {
         va_hi++;
         have += above;
        }
      else
        {
         va_lo--;
         have += below;
        }
     }
  }
//+------------------------------------------------------------------+
//| The time range the profile covers                                |
//+------------------------------------------------------------------+
bool Range(datetime &from, datetime &to)
  {
   int bars = Bars(_Symbol, _Period);
   if(bars < 2)
      return false;
   int first = 0, last = 0;
   if(InpRange == VP_VISIBLE)
     {
      first = (int)ChartGetInteger(g_chart, CHART_FIRST_VISIBLE_BAR);
      int vis = (int)ChartGetInteger(g_chart, CHART_VISIBLE_BARS);
      last = MathMax(0, first - vis + 1);
     }
   else
      if(InpRange == VP_LAST)
         first = InpBars - 1;
   first = MathMax(0, MathMin(bars - 1, first));
   if(InpRange == VP_TODAY)
      from = iTime(_Symbol, PERIOD_D1, 0);
   else
      from = iTime(_Symbol, _Period, first);
//--- up to the open of the bar after the last one; for the forming bar, well past now
   to = (last > 0 ? iTime(_Symbol, _Period, last - 1) - 1 : iTime(_Symbol, _Period, 0) + 40 * 86400);
   return (from > 0 && to > from);
  }
//+------------------------------------------------------------------+
//| The lowest timeframe whose bar count for the range fits the      |
//| detail limit                                                     |
//+------------------------------------------------------------------+
ENUM_TIMEFRAMES DetailTf(const datetime from, const datetime to)
  {
   if(InpDetailBars <= 0)
      return _Period;
   ENUM_TIMEFRAMES tfs[] = {PERIOD_M1, PERIOD_M5, PERIOD_M15, PERIOD_M30, PERIOD_H1, PERIOD_H4, PERIOD_D1};
   datetime end = MathMin(to, TimeTradeServer());
   long span = MathMax(1, (long)end - (long)from);
   for(int i = 0; i < ArraySize(tfs); i++)
     {
      if(PeriodSeconds(tfs[i]) >= PeriodSeconds(_Period))
         break;
      if(span / PeriodSeconds(tfs[i]) <= InpDetailBars)
         return tfs[i];
     }
   return _Period;
  }
//+------------------------------------------------------------------+
//| Builds the profile from the bars of the range                    |
//+------------------------------------------------------------------+
bool Build(void)
  {
   datetime from = 0, to = 0;
   if(!Range(from, to))
      return false;
   g_from = from;
   g_to = to;
   g_retry = false;
   MqlRates r[];
   ENUM_TIMEFRAMES tf = DetailTf(from, to);
   int n = CopyRates(_Symbol, tf, from, to, r);
   if(n < 1 && tf != _Period)
     {
      //--- not loaded yet: the chart's own bars now, the detail later
      g_retry = true;
      n = CopyRates(_Symbol, _Period, from, to, r);
     }
   if(n < 1)
     {
      g_rows = 0;
      return false;
     }
   double hi = r[0].high, lo = r[0].low;
   for(int i = 1; i < n; i++)
     {
      hi = MathMax(hi, r[i].high);
      lo = MathMin(lo, r[i].low);
     }
   if(hi - lo <= _Point * 0.5)
     {
      g_rows = 0;
      return false;
     }
   g_rows = InpRows;
   g_lo = lo;
   g_step = (hi - lo) / g_rows;
   ArrayInitialize(g_up, 0);
   ArrayInitialize(g_dn, 0);
   bool real = (InpVolume == VP_REAL);
   for(int i = 0; i < n; i++)
     {
      double vol = (real && r[i].real_volume > 0 ? (double)r[i].real_volume : (double)r[i].tick_volume);
      AddBar(r[i].high, r[i].low, r[i].close, vol, r[i].close >= r[i].open, g_lo, g_step, g_rows, g_up, g_dn);
     }
   ValueArea(g_up, g_dn, g_rows, InpValueArea, g_poc, g_va_lo, g_va_hi);
   return true;
  }
//+------------------------------------------------------------------+
//| One filled box in chart pixels, behind the candles               |
//+------------------------------------------------------------------+
void Box(const string name, const int x, const int y, const int w, const int h, const color c)
  {
   if(ObjectFind(g_chart, name) < 0)
     {
      if(!ObjectCreate(g_chart, name, OBJ_RECTANGLE_LABEL, 0, 0, 0))
         return;
      ObjectSetInteger(g_chart, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(g_chart, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(g_chart, name, OBJPROP_BACK, true);
      ObjectSetInteger(g_chart, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(g_chart, name, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(g_chart, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(g_chart, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(g_chart, name, OBJPROP_XSIZE, MathMax(1, w));
   ObjectSetInteger(g_chart, name, OBJPROP_YSIZE, MathMax(1, h));
   ObjectSetInteger(g_chart, name, OBJPROP_BGCOLOR, c);
   ObjectSetInteger(g_chart, name, OBJPROP_COLOR, c);
  }
//+------------------------------------------------------------------+
//| A horizontal line from the start of the range to the right       |
//+------------------------------------------------------------------+
void Line(const string name, const bool show, const double price, const color c, const ENUM_LINE_STYLE style)
  {
   if(!show)
     {
      ObjectDelete(g_chart, name);
      return;
     }
   if(ObjectFind(g_chart, name) < 0)
     {
      if(!ObjectCreate(g_chart, name, OBJ_TREND, 0, g_from, price, g_from + 1, price))
         return;
      ObjectSetInteger(g_chart, name, OBJPROP_RAY_RIGHT, true);
      ObjectSetInteger(g_chart, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(g_chart, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(g_chart, name, OBJPROP_BACK, true);
     }
   datetime t2 = MathMax(g_from + 1, MathMin(g_to, iTime(_Symbol, _Period, 0)));
   ObjectMove(g_chart, name, 0, g_from, price);
   ObjectMove(g_chart, name, 1, t2, price);
   ObjectSetInteger(g_chart, name, OBJPROP_COLOR, c);
   ObjectSetInteger(g_chart, name, OBJPROP_STYLE, style);
   ObjectSetInteger(g_chart, name, OBJPROP_WIDTH, style == STYLE_SOLID ? 2 : 1);
  }
//+------------------------------------------------------------------+
//| Removes the boxes of rows from from_row up                       |
//+------------------------------------------------------------------+
void DeleteRows(const int from_row)
  {
   for(int k = from_row; k < g_drawn; k++)
     {
      ObjectDelete(g_chart, VP_PREFIX + "u" + IntegerToString(k));
      ObjectDelete(g_chart, VP_PREFIX + "d" + IntegerToString(k));
     }
  }
//+------------------------------------------------------------------+
//| Draws the profile; pixels change with every scroll, zoom and     |
//| price-scale move, so this runs on each of them                   |
//+------------------------------------------------------------------+
void Draw(void)
  {
   if(g_rows <= 0 || g_poc < 0)
     {
      ObjectsDeleteAll(g_chart, VP_PREFIX);
      g_drawn = 0;
      ChartRedraw(g_chart);
      return;
     }
   color bg = (color)ChartGetInteger(g_chart, CHART_COLOR_BACKGROUND);
   color up_in  = Blend(bg, InpUpColor, InpVAOpacity), up_out = Blend(bg, InpUpColor, InpOutOpacity);
   color dn_in  = Blend(bg, InpDownColor, InpVAOpacity), dn_out = Blend(bg, InpDownColor, InpOutOpacity);
//--- CHART_WIDTH_IN_PIXELS is the plot area, without the price scale
   int width = (int)ChartGetInteger(g_chart, CHART_WIDTH_IN_PIXELS);
   int x_right = width - 1;
   int full = MathMax(10, width * InpWidthPct / 100);
   datetime t_ref = iTime(_Symbol, _Period, 0);
   double best = 0;
   for(int k = 0; k < g_rows; k++)
      best = MathMax(best, g_up[k] + g_dn[k]);
   if(best <= 0)
      return;
   for(int k = 0; k < g_rows; k++)
     {
      string nu = VP_PREFIX + "u" + IntegerToString(k), nd = VP_PREFIX + "d" + IntegerToString(k);
      double tot = g_up[k] + g_dn[k];
      int x0 = 0, y_top = 0, y_bot = 0;
      bool ok = ChartTimePriceToXY(g_chart, 0, t_ref, g_lo + (k + 1) * g_step, x0, y_top) &&
                ChartTimePriceToXY(g_chart, 0, t_ref, g_lo + k * g_step, x0, y_bot);
      int len = (int)MathRound(full * tot / best);
      if(!ok || len < 1)
        {
         ObjectDelete(g_chart, nu);
         ObjectDelete(g_chart, nd);
         continue;
        }
      int h = y_bot - y_top;
      int gap = (h >= 4 ? 1 : 0);
      h = MathMax(1, h - gap);
      bool in_va = (k >= g_va_lo && k <= g_va_hi);
      color cu = (in_va ? up_in : up_out), cd = (in_va ? dn_in : dn_out);
      int left = x_right - len;
      if(InpSplit)
        {
         int len_up = (int)MathRound(len * g_up[k] / tot);
         int len_dn = len - len_up;
         if(len_up > 0)
            Box(nu, left, y_top, len_up, h, cu);
         else
            ObjectDelete(g_chart, nu);
         if(len_dn > 0)
            Box(nd, left + len_up, y_top, len_dn, h, cd);
         else
            ObjectDelete(g_chart, nd);
        }
      else
        {
         Box(nu, left, y_top, len, h, (g_up[k] >= g_dn[k] ? cu : cd));
         ObjectDelete(g_chart, nd);
        }
     }
   DeleteRows(g_rows);
   g_drawn = g_rows;
   Line(VP_PREFIX + "poc", InpPOC, g_lo + (g_poc + 0.5) * g_step, InpPOCColor, STYLE_SOLID);
   Line(VP_PREFIX + "vah", InpVALines, g_lo + (g_va_hi + 1) * g_step, InpVAColor, STYLE_DASH);
   Line(VP_PREFIX + "val", InpVALines, g_lo + g_va_lo * g_step, InpVAColor, STYLE_DASH);
   ChartRedraw(g_chart);
  }
//+------------------------------------------------------------------+
//| Builds and draws the profile again                               |
//+------------------------------------------------------------------+
void Rebuild(void)
  {
   if(!Home())
      return;
   Build();
   Draw();
   g_dirty = false;
   g_built_ms = GetTickCount64();
  }
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit(void)
  {
   string bad = "";
   if(InpInstance < 0)
      bad = "the instance number must be 0 or more";
   else
      if(InpRange < VP_VISIBLE || InpRange > VP_TODAY)
         bad = "unknown range setting";
      else
         if(InpVolume < VP_TICK || InpVolume > VP_REAL)
            bad = "unknown volume setting";
         else
            if(InpBars < 10 || InpBars > 5000)
               bad = "N bars must be from 10 to 5000";
            else
               if(InpRows < 10 || InpRows > VP_MAX_ROWS)
                  bad = "rows must be from 10 to 200";
               else
                  if(InpValueArea < 50 || InpValueArea > 95)
                     bad = "the value area must be from 50 to 95 percent";
                  else
                     if(InpDetailBars < 0 || InpDetailBars > 200000)
                        bad = "detail bars must be from 0 to 200000";
                     else
                        if(InpWidthPct < 5 || InpWidthPct > 60)
                           bad = "the width must be from 5 to 60 percent";
                        else
                           if(InpVAOpacity < 0 || InpVAOpacity > 100 || InpOutOpacity < 0 || InpOutOpacity > 100)
                              bad = "strengths must be from 0 to 100 percent";
   if(bad != "")
     {
      Print(VP_NAME, ": ", bad, ".");
      return INIT_PARAMETERS_INCORRECT;
     }
   g_name = VP_NAME + " " + IntegerToString(NextTag());
   IndicatorSetString(INDICATOR_SHORTNAME, g_name);
   g_chart = -1;
   g_rows = 0;
   g_poc = -1;
   g_drawn = 0;
   g_from = 0;
   g_to = 0;
   g_dirty = true;
   g_retry = false;
   g_built_ms = 0;
   if(!EventSetTimer(1))
      Print(VP_NAME, ": no timer, the profile updates with quotes and chart moves only.");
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
      ObjectsDeleteAll(g_chart, VP_PREFIX);
      ChartRedraw(g_chart);
     }
  }
//+------------------------------------------------------------------+
//| Custom indicator iteration function: a quote changes the forming |
//| bar's volume, so the profile is rebuilt at most once a second    |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const int begin, const double &price[])
  {
   g_dirty = true;
   if(prev_calculated == 0 || GetTickCount64() - g_built_ms >= 1000)
      Rebuild();
   return rates_total;
  }
//+------------------------------------------------------------------+
//| Timer function: catches up on quotes and late history            |
//+------------------------------------------------------------------+
void OnTimer(void)
  {
   if(!Home())
      return;
   if(g_dirty || g_retry)
      Rebuild();
  }
//+------------------------------------------------------------------+
//| ChartEvent function: other bars are rebuilt, the same bars only  |
//| moved                                                            |
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id != CHARTEVENT_CHART_CHANGE || !Home())
      return;
   if(g_dirty)
     {
      Rebuild();
      return;
     }
   datetime from = 0, to = 0;
   if(Range(from, to) && (from != g_from || to != g_to))
      Rebuild();
   else
      Draw();
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//|                                          Prior_Levels_Pivots.mq5 |
//|   Previous day/week/month high, low, close plus pivot levels     |
//|   (Classic, Fibonacci, Camarilla, Woodie) drawn period by period, |
//|   with a panel that shows the nearest level above and below.     |
//+------------------------------------------------------------------+
#property copyright "Teddy Meyn"
#property version   "1.00"
#property description "Prior-period high/low/close and pivot levels (Classic, Fibonacci, Camarilla, Woodie)."
#property description "Levels are drawn for each period so you can see how price reacted to them in the past."
#property description "A panel shows the nearest level above and below price and the distance to each."
#property description "Reads prices only. Never trades."
#property indicator_chart_window
#property indicator_plots 0

//--- pivot formula
enum ENUM_PIVOT_TYPE
  {
   PIVOT_CLASSIC   = 0, // Classic
   PIVOT_FIBONACCI = 1, // Fibonacci
   PIVOT_CAMARILLA = 2, // Camarilla
   PIVOT_WOODIE    = 3  // Woodie
  };

//--- period the levels are built from
enum ENUM_LEVEL_PERIOD
  {
   LP_DAY   = 0, // Daily (previous day)
   LP_WEEK  = 1, // Weekly (previous week)
   LP_MONTH = 2  // Monthly (previous month)
  };

input group "Levels"
input ENUM_LEVEL_PERIOD InpPeriod      = LP_DAY;        // Level period
input ENUM_PIVOT_TYPE   InpPivotType   = PIVOT_CLASSIC; // Pivot formula
input int               InpPeriods     = 5;             // Number of periods to draw (1 = current only)
input bool              InpShowPivots  = true;          // Show pivot, R and S levels
input bool              InpShowPrior   = true;          // Show prior high, low and close
input bool              InpShowOpen    = true;          // Show current period open
input bool              InpShowMid     = false;         // Show midpoints between pivot levels
input bool              InpShowLabels  = true;          // Show level labels (current period)
input bool              InpShowPrices  = true;          // Add the price to labels

input group "Colours and style"
input color             InpClrPivot    = clrGold;          // Pivot colour
input color             InpClrRes      = C'239,83,80';     // Resistance colour
input color             InpClrSup      = C'38,166,154';    // Support colour
input color             InpClrPrior    = C'100,149,237';   // Prior high/low/close colour
input color             InpClrOpen     = clrSilver;        // Period open colour
input color             InpClrMid      = clrDimGray;       // Midpoint colour
input int               InpWidthMain   = 2;                // Line width, current period
input int               InpWidthOld    = 1;                // Line width, older periods
input int               InpLabelSize   = 8;                // Label font size

input group "Panel"
input bool              InpShowPanel   = true;             // Show nearest-level panel
input int               InpPanelX      = 10;               // Panel X offset
input int               InpPanelY      = 20;               // Panel Y offset
input int               InpPanelFont   = 9;                // Panel font size
input color             InpPanelClr    = C'170,178,190';   // Panel text colour

input group "Alerts"
input bool              InpAlertTouch  = false;            // Alert when price touches a current level
input int               InpAlertPoints = 0;                // Touch tolerance in points (0 = exact cross)

//--- one level of one period
struct Level
  {
   string            name;
   double            price;
   color             clr;
   int               style;
  };

string   g_prefix = "PLP_";
ENUM_TIMEFRAMES g_tf;
datetime g_lastPeriodTime = 0;
int      g_lastPeriodBars = 0;
Level    g_cur[];               // levels of the current period (for panel and alerts)
double   g_lastBid = 0.0;
double   g_lblHi = 0.0, g_lblLo = 0.0;   // chart price range the labels were laid out for
datetime g_lastAlert = 0;

//+------------------------------------------------------------------+
ENUM_TIMEFRAMES PeriodToTf(const ENUM_LEVEL_PERIOD p)
  {
   if(p == LP_WEEK)  return PERIOD_W1;
   if(p == LP_MONTH) return PERIOD_MN1;
   return PERIOD_D1;
  }

string PeriodTag()
  {
   if(InpPeriod == LP_WEEK)  return "W";
   if(InpPeriod == LP_MONTH) return "M";
   return "D";
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   g_tf = PeriodToTf(InpPeriod);
   g_prefix = "PLP_" + PeriodTag() + "_";
   IndicatorSetString(INDICATOR_SHORTNAME, "Prior Levels & Pivots (" + PeriodTag() + ")");
   EventSetTimer(1);
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0, g_prefix);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| add one level to an array                                         |
//+------------------------------------------------------------------+
void AddLevel(Level &arr[], const string name, const double price, const color clr, const int style)
  {
   int n = ArraySize(arr);
   ArrayResize(arr, n + 1);
   arr[n].name  = name;
   arr[n].price = price;
   arr[n].clr   = clr;
   arr[n].style = style;
  }

//+------------------------------------------------------------------+
//| build all levels for one period from the previous period's HLC   |
//+------------------------------------------------------------------+
void BuildLevels(const double h, const double l, const double c, const double openNow, Level &arr[])
  {
   ArrayResize(arr, 0);
   double r = h - l;
   if(InpShowPivots)
     {
      double p = (h + l + c) / 3.0;
      double r1 = 0, r2 = 0, r3 = 0, r4 = 0, s1 = 0, s2 = 0, s3 = 0, s4 = 0;
      bool has4 = false;
      switch(InpPivotType)
        {
         case PIVOT_FIBONACCI:
            r1 = p + 0.382 * r; r2 = p + 0.618 * r; r3 = p + 1.000 * r;
            s1 = p - 0.382 * r; s2 = p - 0.618 * r; s3 = p - 1.000 * r;
            break;
         case PIVOT_CAMARILLA:
            r1 = c + r * 1.1 / 12.0; r2 = c + r * 1.1 / 6.0; r3 = c + r * 1.1 / 4.0; r4 = c + r * 1.1 / 2.0;
            s1 = c - r * 1.1 / 12.0; s2 = c - r * 1.1 / 6.0; s3 = c - r * 1.1 / 4.0; s4 = c - r * 1.1 / 2.0;
            has4 = true;
            break;
         case PIVOT_WOODIE:
            p  = (h + l + 2.0 * openNow) / 4.0;
            r1 = 2.0 * p - l; r2 = p + r; r3 = h + 2.0 * (p - l);
            s1 = 2.0 * p - h; s2 = p - r; s3 = l - 2.0 * (h - p);
            break;
         default: // classic
            r1 = 2.0 * p - l; r2 = p + r; r3 = h + 2.0 * (p - l);
            s1 = 2.0 * p - h; s2 = p - r; s3 = l - 2.0 * (h - p);
            break;
        }
      if(has4) AddLevel(arr, "R4", r4, InpClrRes, STYLE_SOLID);
      AddLevel(arr, "R3", r3, InpClrRes, STYLE_SOLID);
      AddLevel(arr, "R2", r2, InpClrRes, STYLE_SOLID);
      AddLevel(arr, "R1", r1, InpClrRes, STYLE_SOLID);
      AddLevel(arr, "P",  p,  InpClrPivot, STYLE_SOLID);
      AddLevel(arr, "S1", s1, InpClrSup, STYLE_SOLID);
      AddLevel(arr, "S2", s2, InpClrSup, STYLE_SOLID);
      AddLevel(arr, "S3", s3, InpClrSup, STYLE_SOLID);
      if(has4) AddLevel(arr, "S4", s4, InpClrSup, STYLE_SOLID);
      if(InpShowMid && !has4)
        {
         AddLevel(arr, "M4", (r2 + r3) / 2.0, InpClrMid, STYLE_DOT);
         AddLevel(arr, "M3", (r1 + r2) / 2.0, InpClrMid, STYLE_DOT);
         AddLevel(arr, "M2", (p + r1) / 2.0,  InpClrMid, STYLE_DOT);
         AddLevel(arr, "M1", (p + s1) / 2.0,  InpClrMid, STYLE_DOT);
         AddLevel(arr, "M0", (s1 + s2) / 2.0, InpClrMid, STYLE_DOT);
         AddLevel(arr, "M-1", (s2 + s3) / 2.0, InpClrMid, STYLE_DOT);
        }
     }
   string t = PeriodTag();
   if(InpShowPrior)
     {
      AddLevel(arr, "P" + t + "H", h, InpClrPrior, STYLE_DASH);
      AddLevel(arr, "P" + t + "L", l, InpClrPrior, STYLE_DASH);
      AddLevel(arr, "P" + t + "C", c, InpClrPrior, STYLE_DOT);
     }
   if(InpShowOpen && openNow > 0.0)
      AddLevel(arr, t + "O", openNow, InpClrOpen, STYLE_DASHDOT);
  }

//+------------------------------------------------------------------+
//| draw one horizontal segment                                       |
//+------------------------------------------------------------------+
void DrawSegment(const string id, const datetime t0, const datetime t1, const Level &lv, const bool current)
  {
   string name = g_prefix + id;
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_TREND, 0, t0, lv.price, t1, lv.price);
   ObjectSetInteger(0, name, OBJPROP_TIME, 0, t0);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 0, lv.price);
   ObjectSetInteger(0, name, OBJPROP_TIME, 1, t1);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 1, lv.price);
   ObjectSetInteger(0, name, OBJPROP_COLOR, lv.clr);
   // MT5 draws non-solid styles only at width 1
   int width = current ? InpWidthMain : InpWidthOld;
   if(lv.style != STYLE_SOLID) width = 1;
   ObjectSetInteger(0, name, OBJPROP_STYLE, lv.style);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, width);
   ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
   ObjectSetInteger(0, name, OBJPROP_RAY_LEFT, false);
   ObjectSetInteger(0, name, OBJPROP_BACK, true);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   ObjectSetString(0, name, OBJPROP_TOOLTIP, lv.name + " " + DoubleToString(lv.price, _Digits));
  }

string LabelName(const Level &lv)
  {
   // PDH, DO etc. already carry the period tag; pivots get it added
   if(StringFind(lv.name, PeriodTag()) >= 0) return lv.name;
   return PeriodTag() + " " + lv.name;
  }

void DrawLabel(const string id, const datetime t, const Level &lv, const string textOverride)
  {
   string name = g_prefix + "lbl_" + id;
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_TEXT, 0, t, lv.price);
   ObjectSetInteger(0, name, OBJPROP_TIME, 0, t);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 0, lv.price);
   string txt = textOverride;
   if(txt == "")
     {
      txt = LabelName(lv);
      if(InpShowPrices) txt += "  " + DoubleToString(lv.price, _Digits);
     }
   ObjectSetString(0, name, OBJPROP_TEXT, txt);
   ObjectSetInteger(0, name, OBJPROP_COLOR, lv.clr);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpLabelSize);
   ObjectSetString(0, name, OBJPROP_FONT, "Arial");
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_LOWER);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
  }

//+------------------------------------------------------------------+
//| labels for the current period; levels that would overlap on      |
//| screen are merged into one label, e.g. "PDC / DO"                 |
//+------------------------------------------------------------------+
void DrawLabels(const datetime t0, const datetime t1)
  {
   ObjectsDeleteAll(0, g_prefix + "lbl_");
   int n = ArraySize(g_cur);
   if(n == 0) return;
   // sort a copy by price, high to low
   Level s[];
   ArrayResize(s, n);
   for(int k = 0; k < n; k++) s[k] = g_cur[k];
   for(int a = 0; a < n - 1; a++)
      for(int b = a + 1; b < n; b++)
         if(s[b].price > s[a].price) { Level tmp = s[a]; s[a] = s[b]; s[b] = tmp; }

   // price distance that equals about one label height on screen
   double hi = ChartGetDouble(0, CHART_PRICE_MAX), lo = ChartGetDouble(0, CHART_PRICE_MIN);
   g_lblHi = hi; g_lblLo = lo;
   long   hpx = ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);
   double minGap = 0.0;
   if(hi > lo && hpx > 0) minGap = (hi - lo) / (double)hpx * (InpLabelSize * 1.2);

   // a few bars right of the current bar so labels don't sit on candles
   datetime tl = TimeCurrent() + 3 * PeriodSeconds(_Period);
   if(tl > t1) tl = t0 + (t1 - t0) / 2;

   int k = 0;
   while(k < n)
     {
      Level lv = s[k];
      int j = k + 1;
      while(j < n && s[j - 1].price - s[j].price < minGap) j++;
      if(j - k > 1)
        {
         // merged label lists the names only (hover a line for its price)
         string nm = "";
         for(int m = k; m < j; m++)
            nm += (m > k ? " / " : "") + LabelName(s[m]);
         DrawLabel(IntegerToString(k), tl, lv, nm);
        }
      else
         DrawLabel(IntegerToString(k), tl, lv, "");
      k = j;
     }
  }

//+------------------------------------------------------------------+
//| redraw all periods; returns false if history is not ready        |
//+------------------------------------------------------------------+
bool RedrawAll()
  {
   int periods = MathMax(1, MathMin(InpPeriods, 100));
   int avail = Bars(_Symbol, g_tf);
   if(avail < 2) return false;
   periods = MathMin(periods, avail - 1);

   ObjectsDeleteAll(0, g_prefix);
   for(int i = 0; i < periods; i++)
     {
      datetime t0 = iTime(_Symbol, g_tf, i);
      double   h  = iHigh(_Symbol, g_tf, i + 1);
      double   l  = iLow(_Symbol, g_tf, i + 1);
      double   c  = iClose(_Symbol, g_tf, i + 1);
      double   o  = iOpen(_Symbol, g_tf, i);
      if(t0 == 0 || h == 0.0 || l == 0.0 || c == 0.0) return false;

      datetime t1;
      if(i == 0)
        {
         // current period: extend to its scheduled end (monthly uses ~31 days)
         int secs = (g_tf == PERIOD_MN1) ? 31 * 86400 : PeriodSeconds(g_tf);
         t1 = t0 + secs;
        }
      else
         t1 = iTime(_Symbol, g_tf, i - 1);

      Level arr[];
      BuildLevels(h, l, c, o, arr);
      for(int k = 0; k < ArraySize(arr); k++)
         DrawSegment(IntegerToString(i) + "_" + arr[k].name, t0, t1, arr[k], i == 0);

      if(i == 0)
        {
         ArrayResize(g_cur, ArraySize(arr));
         for(int k = 0; k < ArraySize(arr); k++)
            g_cur[k] = arr[k];
         if(InpShowLabels)
            DrawLabels(t0, t1);
        }
     }
   g_lastPeriodTime = iTime(_Symbol, g_tf, 0);
   g_lastPeriodBars = avail;
   return true;
  }

//+------------------------------------------------------------------+
//| panel helpers                                                     |
//+------------------------------------------------------------------+
void PanelLine(const int row, const string text, const color clr)
  {
   string name = g_prefix + "panel_" + IntegerToString(row);
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, InpPanelX);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, InpPanelY + row * (InpPanelFont + 7));
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpPanelFont);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
  }

string PivotName()
  {
   switch(InpPivotType)
     {
      case PIVOT_FIBONACCI: return "Fibonacci";
      case PIVOT_CAMARILLA: return "Camarilla";
      case PIVOT_WOODIE:    return "Woodie";
     }
   return "Classic";
  }

void PanelBackground(const int rows)
  {
   string name = g_prefix + "panel_bg";
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
     }
   // widest line decides the width
   if(rows <= 0) return;
   uint w = 0, h = 0, wmax = 0;
   TextSetFont("Consolas", -InpPanelFont * 10);
   for(int r = 0; r < rows; r++)
     {
      string ln = ObjectGetString(0, g_prefix + "panel_" + IntegerToString(r), OBJPROP_TEXT);
      TextGetSize(ln, w, h);
      if(w > wmax) wmax = w;
     }
   long bg = ChartGetInteger(0, CHART_COLOR_BACKGROUND);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, InpPanelX - 6);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, InpPanelY - 4);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, (int)wmax + 12);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, rows * (InpPanelFont + 7) + 8);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, (color)bg);
   ObjectSetInteger(0, name, OBJPROP_COLOR, InpPanelClr);
  }

void UpdatePanel(const double bid)
  {
   if(!InpShowPanel || ArraySize(g_cur) == 0) return;
   PanelBackground(0); // create the background first so the text is drawn above it
   int rows = 4;
   int above = -1, below = -1;
   for(int k = 0; k < ArraySize(g_cur); k++)
     {
      double p = g_cur[k].price;
      if(p > bid && (above < 0 || p < g_cur[above].price)) above = k;
      if(p <= bid && (below < 0 || p > g_cur[below].price)) below = k;
     }
   double pt = _Point;
   string per = (InpPeriod == LP_DAY) ? "Daily" : (InpPeriod == LP_WEEK ? "Weekly" : "Monthly");
   PanelLine(0, "Prior Levels & Pivots  " + per + " / " + PivotName(), InpPanelClr);
   PanelLine(1, "Price        " + DoubleToString(bid, _Digits), InpPanelClr);
   if(above >= 0)
      PanelLine(2, StringFormat("Next above   %-4s %s  (+%.0f pts)", g_cur[above].name,
                DoubleToString(g_cur[above].price, _Digits), (g_cur[above].price - bid) / pt), g_cur[above].clr);
   else
      PanelLine(2, "Next above   none (price above all levels)", InpPanelClr);
   if(below >= 0)
      PanelLine(3, StringFormat("Next below   %-4s %s  (-%.0f pts)", g_cur[below].name,
                DoubleToString(g_cur[below].price, _Digits), (bid - g_cur[below].price) / pt), g_cur[below].clr);
   else
      PanelLine(3, "Next below   none (price below all levels)", InpPanelClr);

   // range of the prior period and how much of it today has covered
   double ph = iHigh(_Symbol, g_tf, 1), pl = iLow(_Symbol, g_tf, 1);
   double ch = iHigh(_Symbol, g_tf, 0), cl = iLow(_Symbol, g_tf, 0);
   if(ph > pl && ch > 0.0)
     {
      PanelLine(4, StringFormat("Range now    %.0f pts = %.0f%% of prior %.0f pts",
                (ch - cl) / pt, 100.0 * (ch - cl) / (ph - pl), (ph - pl) / pt), InpPanelClr);
      rows = 5;
     }
   PanelBackground(rows);
  }

//+------------------------------------------------------------------+
//| touch alerts on the current period's levels                      |
//+------------------------------------------------------------------+
void CheckAlerts(const double bid)
  {
   if(!InpAlertTouch || g_lastBid <= 0.0) return;
   double tol = InpAlertPoints * _Point;
   for(int k = 0; k < ArraySize(g_cur); k++)
     {
      double p = g_cur[k].price;
      bool crossed = (g_lastBid < p - tol && bid >= p - tol) || (g_lastBid > p + tol && bid <= p + tol);
      if(crossed && TimeCurrent() - g_lastAlert >= 10)
        {
         Alert(_Symbol, " touched ", PeriodTag(), " ", g_cur[k].name, " at ", DoubleToString(p, _Digits));
         g_lastAlert = TimeCurrent();
        }
     }
  }

//+------------------------------------------------------------------+
void Refresh()
  {
   datetime pt0 = iTime(_Symbol, g_tf, 0);
   int bars = Bars(_Symbol, g_tf);
   if(pt0 != g_lastPeriodTime || bars != g_lastPeriodBars || ArraySize(g_cur) == 0)
      RedrawAll();
   // re-layout labels when the vertical scale changed (zoom, scroll, autoscale)
   if(InpShowLabels && ArraySize(g_cur) > 0 &&
      (ChartGetDouble(0, CHART_PRICE_MAX) != g_lblHi || ChartGetDouble(0, CHART_PRICE_MIN) != g_lblLo))
     {
      datetime t0 = iTime(_Symbol, g_tf, 0);
      int secs = (g_tf == PERIOD_MN1) ? 31 * 86400 : PeriodSeconds(g_tf);
      DrawLabels(t0, t0 + secs);
     }
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   if(bid <= 0.0) return;
   CheckAlerts(bid);
   UpdatePanel(bid);
   g_lastBid = bid;
   ChartRedraw();
  }

int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[],
                const double &open[], const double &high[], const double &low[], const double &close[],
                const long &tick_volume[], const long &volume[], const int &spread[])
  {
   Refresh();
   return rates_total;
  }

void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   // vertical scale changes decide which labels overlap
   if(id == CHARTEVENT_CHART_CHANGE && InpShowLabels && ArraySize(g_cur) > 0)
     {
      datetime t0 = iTime(_Symbol, g_tf, 0);
      int secs = (g_tf == PERIOD_MN1) ? 31 * 86400 : PeriodSeconds(g_tf);
      DrawLabels(t0, t0 + secs);
      ChartRedraw();
     }
  }

void OnTimer()
  {
   // keeps the panel and levels right when the market is quiet or history arrives late
   Refresh();
  }
//+------------------------------------------------------------------+

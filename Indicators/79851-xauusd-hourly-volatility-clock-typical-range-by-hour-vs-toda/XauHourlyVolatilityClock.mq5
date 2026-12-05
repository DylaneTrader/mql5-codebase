//+------------------------------------------------------------------+
//|                                     XauHourlyVolatilityClock.mq5 |
//|                                      Copyright 2026, Pavel Polikarpov |
//|                          https://www.mql5.com/en/users/krechet233 |
//+------------------------------------------------------------------+
#property copyright "Pavel Polikarpov"
#property link      "https://www.mql5.com/en/users/krechet233"
#property version   "1.00"
#property description "XAUUSD Hourly Volatility Clock: typical H1 range of each server hour"
#property description "versus the range of the current hour. Closed hours only in the profile."
#property description "Display only. It does not place, modify or close orders and it is not a trade signal."
#property indicator_chart_window
#property indicator_plots   0
#property indicator_buffers 0

//+------------------------------------------------------------------+
input group "1. Profile"
input int    InpLookbackDays    = 60;     // Lookback, completed days
input int    InpMinSamples      = 8;      // Minimum completed hours for a valid median
input bool   InpShowMean        = false;  // Also show the mean range in the panel
input bool   InpShowP90         = true;   // Also show the 90th percentile

input group "2. Chart marks"
input bool   InpShowHourBox     = true;   // Box for the current hour's high/low
input bool   InpShowTypicalBand = true;   // Dotted band at hour open +/- typical range
input int    InpHighlightA      = 10;     // Highlight hour A, server time (-1 = off)
input int    InpHighlightB      = 16;     // Highlight hour B, server time (-1 = off)

input group "3. Alerts (closed hour only)"
input bool   InpAlertExpansion  = false;  // Alert when a closed hour exceeds k x typical
input double InpAlertMult       = 1.50;   // Expansion multiple of the median
input bool   InpAlertPopup      = true;   // Terminal pop-up
input bool   InpAlertPush       = false;  // Push notification
input bool   InpAlertSound      = false;  // Sound
input string InpAlertSoundName  = "alert.wav"; // Sound file

input group "4. Display"
input bool   InpShowPanel       = true;   // Show the information panel
input bool   InpAutoScale       = true;   // Scale panel font and width to the chart size
input ENUM_BASE_CORNER InpPanelCorner = CORNER_LEFT_UPPER; // Panel corner
input int    InpPanelX          = 12;     // Panel X offset, pixels
input int    InpPanelY          = 24;     // Panel Y offset, pixels
input int    InpPanelWidth      = 0;      // Panel width, pixels (0 = auto)
input int    InpFontSize        = 8;      // Base font size
input string InpFontName        = "Consolas"; // Font

input group "5. Colors"
input color  InpColQuiet        = C'70,110,170';   // Quiet hours
input color  InpColBusy         = C'232,196,86';   // Busy hours
input color  InpColCurrent      = C'46,186,150';   // Current hour
input color  InpColHighlight    = C'224,98,92';    // Highlighted hours
input color  InpColBox          = C'46,186,150';   // Current-hour box
input color  InpColBand         = C'148,136,200';  // Typical band
input color  InpColPanelBg      = C'18,22,30';     // Panel background
input color  InpColPanelBd      = C'52,60,74';     // Panel border
input color  InpColHeaderBg     = C'28,34,46';     // Panel header
input color  InpColPanelTx      = C'220,224,230';  // Panel text
input color  InpColPanelDim     = C'130,138,150';  // Panel secondary text
input color  InpColPanelAcc     = C'232,196,86';   // Panel accent

//+------------------------------------------------------------------+
const string PREFIX   = "HVC_";
const string PANEL_BD = "HVC_PANEL_BD";
const string PANEL_BG = "HVC_PANEL_BG";
const string PANEL_HD = "HVC_PANEL_HD";
const string PANEL_AC = "HVC_PANEL_AC";
const string BOX_NAME = "HVC_HOUR_BOX";
const string BAND_HI  = "HVC_BAND_HI";
const string BAND_LO  = "HVC_BAND_LO";
const int    MAX_ROWS = 16;
const int    BAR_MAX  = 24;

struct SHourStat
  {
   int    n;
   double median;
   double mean;
   double p90;
  };

SHourStat g_st[24];
int       g_hAtrH1 = INVALID_HANDLE;
int       g_digits = 2;
double    g_point  = 0.01;
datetime  g_last_h1 = 0;
datetime  g_last_tf = 0;
datetime  g_alert_hour = 0;
double    g_last_bid = -1.0;
int       g_last_w = -1;
int       g_last_h = -1;
int       g_font = 8;
int       g_line_h = 14;
int       g_panel_w = 320;
int       g_bar_h = 46;
bool      g_inited = false;
bool      g_ready = false;

//+------------------------------------------------------------------+
int OnInit()
  {
   g_digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   g_point  = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   if(g_point <= 0.0) g_point = _Point;
   if(InpLookbackDays < 5 || InpMinSamples < 3)
     {
      Print("Hourly Volatility Clock: lookback days must be >= 5, min samples >= 3.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpFontSize < 6 || InpFontSize > 20)
     {
      Print("Hourly Volatility Clock: font size must be between 6 and 20.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   g_hAtrH1 = iATR(_Symbol, PERIOD_H1, 14);
   if(g_hAtrH1 == INVALID_HANDLE)
     {
      Print("Hourly Volatility Clock: failed to create the H1 ATR handle.");
      return(INIT_FAILED);
     }
   ZeroProfile();
   g_inited = false;
   IndicatorSetString(INDICATOR_SHORTNAME, "XAUUSD Hourly Volatility Clock");
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, PREFIX);
   if(g_hAtrH1 != INVALID_HANDLE)
     {
      IndicatorRelease(g_hAtrH1);
      g_hAtrH1 = INVALID_HANDLE;
     }
   g_inited = false;
   ChartRedraw(0);
  }

void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id != CHARTEVENT_CHART_CHANGE || !g_inited || !g_ready)
      return;
   const int w = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
   const int h = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);
   if(w == g_last_w && h == g_last_h)
      return;
   g_last_w = w;
   g_last_h = h;
   UpdateScale();
   UpdateMarks();
   if(InpShowPanel)
      DrawPanel();
   else
      ChartRedraw(0);
  }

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
   if(rates_total < 3)
      return(0);

   const datetime t_h1 = iTime(_Symbol, PERIOD_H1, 0);
   const datetime t_tf = time[rates_total - 1];
   const double bid = NormalizeDouble(BidSafe(), g_digits);
   const int chart_w = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
   const int chart_h = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);

   const bool first = (prev_calculated == 0 || !g_inited);
   const bool new_h1 = (t_h1 != 0 && t_h1 != g_last_h1);
   const bool new_tf = (t_tf != 0 && t_tf != g_last_tf);
   const bool bid_changed = (bid > 0.0 && bid != g_last_bid);
   const bool layout_changed = (chart_w != g_last_w || chart_h != g_last_h);

   if(!first && !new_h1 && !new_tf && !bid_changed && !layout_changed)
      return(rates_total);

   if(first || layout_changed)
      UpdateScale();

   if(first || new_h1)
      BuildProfile();

   if(g_ready)
     {
      if(InpShowHourBox || InpShowTypicalBand)
         UpdateMarks();
      if(InpShowPanel)
         DrawPanel();
      else if(first || new_h1 || bid_changed || layout_changed)
         ChartRedraw(0);
      if(first || new_h1)
         CheckAlerts();
     }

   if(t_h1 != 0) g_last_h1 = t_h1;
   if(t_tf != 0) g_last_tf = t_tf;
   if(bid > 0.0) g_last_bid = bid;
   g_last_w = chart_w;
   g_last_h = chart_h;
   g_inited = true;
   return(rates_total);
  }

//+------------------------------------------------------------------+
void UpdateScale()
  {
   int base = InpFontSize;
   if(base < 6)  base = 6;
   if(base > 20) base = 20;
   if(InpAutoScale)
     {
      const int cw = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
      if(cw > 0)
        {
         const double sc = MathMax(0.85, MathMin(1.35, cw / 1280.0));
         base = (int)MathRound(base * sc);
         if(base < 7)  base = 7;
         if(base > 14) base = 14;
        }
     }
   g_font = base;
   g_line_h = g_font + 6;
   g_bar_h  = 36 + g_font * 2;
   if(InpPanelWidth > 80)
      g_panel_w = InpPanelWidth;
   else
      g_panel_w = 16 + 46 * MathMax(6, (int)MathRound(g_font * 0.62));
  }

void ZeroProfile()
  {
   for(int h = 0; h < 24; h++)
     {
      g_st[h].n = 0;
      g_st[h].median = 0.0;
      g_st[h].mean = 0.0;
      g_st[h].p90 = 0.0;
     }
   g_ready = false;
  }

double BidSafe()
  {
   double b = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   if(b <= 0.0)
      b = iClose(_Symbol, _Period, 0);
   return(b);
  }

int HourOf(const datetime t)
  {
   MqlDateTime st;
   TimeToStruct(t, st);
   return(st.hour);
  }

double MedianOf(double &a[], const int n)
  {
   if(n <= 0) return(0.0);
   ArraySort(a);
   if((n % 2) == 1)
      return(a[n / 2]);
   return(0.5 * (a[n / 2 - 1] + a[n / 2]));
  }

double PercentileOf(double &sorted[], const int n, const double p)
  {
   if(n <= 0) return(0.0);
   if(n == 1) return(sorted[0]);
   const double idx = p * (n - 1);
   const int lo = (int)MathFloor(idx);
   const int hi = (int)MathCeil(idx);
   if(lo == hi) return(sorted[lo]);
   const double w = idx - lo;
   return(sorted[lo] * (1.0 - w) + sorted[hi] * w);
  }

void BuildProfile()
  {
   ZeroProfile();
   const int bars = iBars(_Symbol, PERIOD_H1);
   if(bars < 30)
      return;

   const datetime now_h1 = iTime(_Symbol, PERIOD_H1, 0);
   if(now_h1 == 0)
      return;
   const datetime from = now_h1 - (datetime)MathMax(5, InpLookbackDays) * 86400;

   const int cap = 800;
   double vals[24][800];
   int    count[24];
   for(int h = 0; h < 24; h++)
      count[h] = 0;

   // Closed H1 bars only: start at shift 1.
   const int last = MathMin(bars - 1, InpLookbackDays * 28 + 10);
   for(int s = 1; s <= last; s++)
     {
      const datetime t = iTime(_Symbol, PERIOD_H1, s);
      if(t == 0 || t < from)
         continue;
      const double hi = iHigh(_Symbol, PERIOD_H1, s);
      const double lo = iLow (_Symbol, PERIOD_H1, s);
      if(hi <= 0.0 || lo <= 0.0 || hi < lo)
         continue;
      const int h = HourOf(t);
      if(h < 0 || h > 23)
         continue;
      const int n = count[h];
      if(n >= cap)
         continue;
      vals[h][n] = hi - lo;
      count[h] = n + 1;
     }

   int valid = 0;
   for(int h = 0; h < 24; h++)
     {
      const int n = count[h];
      g_st[h].n = n;
      if(n < InpMinSamples)
         continue;
      double tmp[];
      ArrayResize(tmp, n);
      for(int i = 0; i < n; i++)
         tmp[i] = vals[h][i];
      ArraySort(tmp);
      double sum = 0.0;
      for(int i = 0; i < n; i++)
         sum += tmp[i];
      g_st[h].median = MedianOf(tmp, n);
      g_st[h].mean   = sum / n;
      g_st[h].p90    = PercentileOf(tmp, n, 0.90);
      valid++;
     }
   g_ready = (valid >= 4);
  }

//+------------------------------------------------------------------+
double TypicalOf(const int hour)
  {
   if(hour < 0 || hour > 23)
      return(0.0);
   if(g_st[hour].n < InpMinSamples)
      return(0.0);
   return(g_st[hour].median);
  }

int CurrentHourIndex()
  {
   const datetime t = iTime(_Symbol, PERIOD_H1, 0);
   if(t == 0)
      return(-1);
   return(HourOf(t));
  }

void CurrentHourOHLC(double &o, double &h, double &l, double &c, datetime &t0, datetime &t1)
  {
   o = h = l = c = 0.0;
   t0 = iTime(_Symbol, PERIOD_H1, 0);
   t1 = t0;
   if(t0 == 0)
      return;
   o = iOpen (_Symbol, PERIOD_H1, 0);
   h = iHigh (_Symbol, PERIOD_H1, 0);
   l = iLow  (_Symbol, PERIOD_H1, 0);
   c = iClose(_Symbol, PERIOD_H1, 0);
   t1 = t0 + 3600;
  }

bool IsHighlight(const int hour)
  {
   return((InpHighlightA >= 0 && hour == InpHighlightA) ||
          (InpHighlightB >= 0 && hour == InpHighlightB));
  }

color MixColor(const color a, const color b, const double w)
  {
   const double t = MathMax(0.0, MathMin(1.0, w));
   const int ar = (a & 0x0000FF);
   const int ag = (a & 0x00FF00) >> 8;
   const int ab = (a & 0xFF0000) >> 16;
   const int br = (b & 0x0000FF);
   const int bg = (b & 0x00FF00) >> 8;
   const int bb = (b & 0xFF0000) >> 16;
   const int r = (int)MathRound(ar + (br - ar) * t);
   const int g = (int)MathRound(ag + (bg - ag) * t);
   const int bl= (int)MathRound(ab + (bb - ab) * t);
   return((color)(r | (g << 8) | (bl << 16)));
  }

double MaxMedian()
  {
   double m = 0.0;
   for(int h = 0; h < 24; h++)
      if(g_st[h].median > m)
         m = g_st[h].median;
   return(m);
  }

void RankHours(int &busy[], int &quiet[], const int take)
  {
   int order[24];
   int n = 0;
   for(int h = 0; h < 24; h++)
      if(g_st[h].n >= InpMinSamples)
         order[n++] = h;
   for(int a = 0; a < n; a++)
      for(int b = a + 1; b < n; b++)
         if(g_st[order[b]].median > g_st[order[a]].median)
           {
            const int tmp = order[a];
            order[a] = order[b];
            order[b] = tmp;
           }
   const int k = MathMin(take, n);
   ArrayResize(busy, k);
   ArrayResize(quiet, k);
   for(int i = 0; i < k; i++)
     {
      busy[i]  = order[i];
      quiet[i] = order[n - 1 - i];
     }
  }

//+------------------------------------------------------------------+
void UpdateMarks()
  {
   double o, h, l, c;
   datetime t0, t1;
   CurrentHourOHLC(o, h, l, c, t0, t1);
   if(t0 == 0 || o <= 0.0)
     {
      ObjectDelete(0, BOX_NAME);
      ObjectDelete(0, BAND_HI);
      ObjectDelete(0, BAND_LO);
      return;
     }

   if(InpShowHourBox)
     {
      if(ObjectFind(0, BOX_NAME) < 0)
        {
         ObjectCreate(0, BOX_NAME, OBJ_RECTANGLE, 0, t0, h, t1, l);
         ObjectSetInteger(0, BOX_NAME, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, BOX_NAME, OBJPROP_HIDDEN, true);
         ObjectSetInteger(0, BOX_NAME, OBJPROP_BACK, true);
         ObjectSetInteger(0, BOX_NAME, OBJPROP_FILL, true);
         ObjectSetInteger(0, BOX_NAME, OBJPROP_WIDTH, 1);
        }
      ObjectSetInteger(0, BOX_NAME, OBJPROP_TIME, t0);
      ObjectSetDouble (0, BOX_NAME, OBJPROP_PRICE, h);
      ObjectSetInteger(0, BOX_NAME, OBJPROP_TIME, 1, t1);
      ObjectSetDouble (0, BOX_NAME, OBJPROP_PRICE, 1, l);
      ObjectSetInteger(0, BOX_NAME, OBJPROP_COLOR, InpColBox);
      ObjectSetInteger(0, BOX_NAME, OBJPROP_BGCOLOR, InpColBox);
      ObjectSetInteger(0, BOX_NAME, OBJPROP_STYLE, STYLE_SOLID);
     }
   else
      ObjectDelete(0, BOX_NAME);

   const int hour = HourOf(t0);
   const double typ = TypicalOf(hour);
   if(InpShowTypicalBand && typ > 0.0)
     {
      EnsureHLine(BAND_HI, o + typ, InpColBand);
      EnsureHLine(BAND_LO, o - typ, InpColBand);
     }
   else
     {
      ObjectDelete(0, BAND_HI);
      ObjectDelete(0, BAND_LO);
     }
  }

void EnsureHLine(const string name, const double price, const color clr)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_HLINE, 0, 0, price);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
      ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_DOT);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
     }
   ObjectSetDouble (0, name, OBJPROP_PRICE, price);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
  }

//+------------------------------------------------------------------+
string PadR(string s, const int width)
  {
   while(StringLen(s) < width) s += " ";
   return(s);
  }
string PadL(string s, const int width)
  {
   while(StringLen(s) < width) s = " " + s;
   return(s);
  }
string HH(const int h)
  {
   if(h < 10) return("0" + IntegerToString(h));
   return(IntegerToString(h));
  }
string Tfs()
  {
   switch(_Period)
     {
      case PERIOD_M1:  return("M1");
      case PERIOD_M5:  return("M5");
      case PERIOD_M15: return("M15");
      case PERIOD_M30: return("M30");
      case PERIOD_H1:  return("H1");
      case PERIOD_H4:  return("H4");
      case PERIOD_D1:  return("D1");
      default:         return(EnumToString(_Period));
     }
  }

//+------------------------------------------------------------------+
void DrawPanel()
  {
   const int hour = CurrentHourIndex();
   double o, hi, lo, cl;
   datetime t0, t1;
   CurrentHourOHLC(o, hi, lo, cl, t0, t1);
   const double cur_rng = (hi > 0.0 && lo > 0.0 ? hi - lo : 0.0);
   const double typ = (hour >= 0 ? TypicalOf(hour) : 0.0);
   const double used = (typ > 0.0 ? 100.0 * cur_rng / typ : 0.0);

   const int header_h = g_line_h + 8;
   const int clock_top_pad = 8;
   const int clock_bot_pad = 16 + g_font;
   const int clock_block = clock_top_pad + g_bar_h + clock_bot_pad;
   const int body_rows = 7;
   const int body_h = 8 + body_rows * g_line_h + 10;
   const int panel_h = header_h + clock_block + body_h;
   const int x = InpPanelX;
   const int y = InpPanelY;

   EnsureRect(PANEL_BD, x - 1, y - 1, g_panel_w + 2, panel_h + 2, InpColPanelBd, 50);
   EnsureRect(PANEL_BG, x, y, g_panel_w, panel_h, InpColPanelBg, 51);
   EnsureRect(PANEL_HD, x, y, g_panel_w, header_h, InpColHeaderBg, 52);
   EnsureRect(PANEL_AC, x, y + header_h - 1, g_panel_w, 1, InpColPanelAcc, 53);

   PutLabel(PREFIX + "P_TITLE", x + 10, y + 4, "HOURLY VOLATILITY CLOCK", InpColPanelAcc, g_font);
   const string sub = _Symbol + "  " + Tfs() + "   server " +
                      (t0 > 0 ? TimeToString(t0, TIME_MINUTES) : "--:--");
   PutLabel(PREFIX + "P_SUB", x + 10, y + 4 + g_font + 1, sub, InpColPanelTx, g_font);

   DrawClockBars(x + 10, y + header_h + clock_top_pad, g_panel_w - 20, g_bar_h, hour);

   // Hour tick labels every 3 hours under the strip.
   const int inner_w = g_panel_w - 20;
   const double slot = (double)inner_w / 24.0;
   for(int h = 0; h < 24; h += 3)
     {
      const int lx = x + 10 + (int)MathRound(h * slot);
      PutLabel(PREFIX + "P_H" + IntegerToString(h),
               lx, y + header_h + clock_top_pad + g_bar_h + 2,
               HH(h), InpColPanelDim, MathMax(6, g_font - 1));
     }

   int by = y + header_h + clock_block;
   string line1 = "Hour " + (hour >= 0 ? HH(hour) : "--") +
                  "   now " + DoubleToString(cur_rng, g_digits) +
                  "   typ " + (typ > 0.0 ? DoubleToString(typ, g_digits) : "n/a") +
                  "   " + (typ > 0.0 ? DoubleToString(used, 0) + "%" : "");
   PutLabel(PREFIX + "P_R0", x + 10, by, line1, InpColCurrent, g_font);
   by += g_line_h;

   if(hour >= 0 && g_st[hour].n >= InpMinSamples)
     {
      string extra = "n=" + IntegerToString(g_st[hour].n);
      if(InpShowMean)
         extra += "   mean " + DoubleToString(g_st[hour].mean, g_digits);
      if(InpShowP90)
         extra += "   P90 " + DoubleToString(g_st[hour].p90, g_digits);
      PutLabel(PREFIX + "P_R1", x + 10, by, extra, InpColPanelDim, g_font);
     }
   else
      PutLabel(PREFIX + "P_R1", x + 10, by, "Not enough closed hours in the lookback.", InpColPanelDim, g_font);
   by += g_line_h;

   int busy[], quiet[];
   RankHours(busy, quiet, 3);
   PutLabel(PREFIX + "P_R2", x + 10, by,
            "Busiest   " + HourList(busy), InpColBusy, g_font);
   by += g_line_h;
   PutLabel(PREFIX + "P_R3", x + 10, by,
            "Quietest  " + HourList(quiet), InpColQuiet, g_font);
   by += g_line_h;

   string marks = "Marks     ";
   bool any = false;
   if(InpHighlightA >= 0 && InpHighlightA <= 23)
     { marks += HH(InpHighlightA); any = true; }
   if(InpHighlightB >= 0 && InpHighlightB <= 23)
     {
      if(any) marks += "  and  ";
      marks += HH(InpHighlightB);
      any = true;
     }
   if(!any) marks += "off";
   marks += "   lookback " + IntegerToString(InpLookbackDays) + "d";
   PutLabel(PREFIX + "P_R4", x + 10, by, marks, InpColHighlight, g_font);
   by += g_line_h;

   PutLabel(PREFIX + "P_R5", x + 10, by,
            "Profile uses closed H1 bars, server time.", InpColPanelDim, g_font);
   by += g_line_h;
   PutLabel(PREFIX + "P_R6", x + 10, by,
            "Display only. Not a trade signal.", InpColPanelDim, g_font);

   ChartRedraw(0);
  }

string HourList(const int &arr[])
  {
   string s = "";
   const int n = ArraySize(arr);
   for(int i = 0; i < n; i++)
     {
      if(i > 0) s += "   ";
      const int h = arr[i];
      s += HH(h) + " " + DoubleToString(g_st[h].median, g_digits);
     }
   if(s == "") s = "n/a";
   return(s);
  }

void DrawClockBars(const int x, const int y, const int w, const int h, const int current)
  {
   const double slot = (double)w / 24.0;
   const int gap = 1;
   const double mx = MaxMedian();
   for(int hr = 0; hr < 24; hr++)
     {
      const int bx = x + (int)MathRound(hr * slot);
      const int bw = MathMax(2, (int)MathFloor(slot) - gap);
      const double med = g_st[hr].median;
      int bh = 3;
      if(mx > 0.0 && med > 0.0)
         bh = MathMax(3, (int)MathRound(h * med / mx));
      const int by = y + (h - bh);
      color clr = InpColQuiet;
      if(mx > 0.0 && med > 0.0)
         clr = MixColor(InpColQuiet, InpColBusy, med / mx);
      if(IsHighlight(hr))
         clr = InpColHighlight;
      if(hr == current)
         clr = InpColCurrent;
      EnsureRect(PREFIX + "BAR_" + IntegerToString(hr), bx, by, bw, bh, clr, 55);
     }
  }

void EnsureRect(const string name, const int x, const int y, const int w, const int h,
                const color clr, const int zorder)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, name, OBJPROP_CORNER, InpPanelCorner);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, MathMax(1, w));
   ObjectSetInteger(0, name, OBJPROP_YSIZE, MathMax(1, h));
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_BORDER_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_ZORDER, zorder);
  }

void PutLabel(const string name, const int x, const int y, const string text,
              const color clr, const int font_size)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_ZORDER, 60);
     }
   ObjectSetInteger(0, name, OBJPROP_CORNER, InpPanelCorner);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, font_size);
   ObjectSetString (0, name, OBJPROP_FONT, InpFontName);
   ObjectSetString (0, name, OBJPROP_TEXT, text);
  }

//+------------------------------------------------------------------+
void CheckAlerts()
  {
   if(!InpAlertExpansion)
      return;
   const datetime t_closed = iTime(_Symbol, PERIOD_H1, 1);
   if(t_closed == 0 || t_closed == g_alert_hour)
      return;
   const int hour = HourOf(t_closed);
   const double typ = TypicalOf(hour);
   if(typ <= 0.0)
      return;
   const double hi = iHigh(_Symbol, PERIOD_H1, 1);
   const double lo = iLow (_Symbol, PERIOD_H1, 1);
   if(hi <= 0.0 || lo <= 0.0)
      return;
   const double rng = hi - lo;
   if(rng < typ * InpAlertMult)
      return;
   g_alert_hour = t_closed;
   const string msg = "Hourly Volatility Clock " + _Symbol +
                      " hour " + HH(hour) +
                      " range " + DoubleToString(rng, g_digits) +
                      " vs typical " + DoubleToString(typ, g_digits) +
                      " (" + DoubleToString(rng / typ, 2) + "x) on a closed H1 bar.";
   if(InpAlertPopup) Alert(msg);
   else              Print(msg);
   if(InpAlertPush)  SendNotification(msg);
   if(InpAlertSound) PlaySound(InpAlertSoundName);
  }

//+------------------------------------------------------------------+

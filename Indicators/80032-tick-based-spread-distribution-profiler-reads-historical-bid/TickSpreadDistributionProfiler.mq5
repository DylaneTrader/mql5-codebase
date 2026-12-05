//+------------------------------------------------------------------+
//|                               TickSpreadDistributionProfiler.mq5 |
//|                                                            AIPID |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "AIPID"
#property link      "https://www.mql5.com"
#property version   "1.00"
#property description "Tick-Based Spread Distribution Profiler (P50 / P90 / P99):"
#property description "Samples historical broker ticks via CopyTicksRange(), computes"
#property description "hour-by-hour spread percentiles & closed-bar Spread/ATR friction ratio."
#property indicator_separate_window
#property indicator_buffers 3
#property indicator_plots   3

#property indicator_label1  "Hourly P50 Spread (pts)"
#property indicator_type1   DRAW_HISTOGRAM
#property indicator_color1  clrSteelBlue
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

#property indicator_label2  "Hourly P90 Spread (pts)"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrDarkOrange
#property indicator_style2  STYLE_SOLID
#property indicator_width2  2

#property indicator_label3  "Hourly P99 Spread (pts)"
#property indicator_type3   DRAW_LINE
#property indicator_color3  clrCrimson
#property indicator_style3  STYLE_DOT
#property indicator_width3  1

input int             InpLookbackDays       = 14;         // Historical ticks lookback (days)
input int             InpMaxSamplesPerHour  = 50000;      // Reservoir sample cap per hour bucket
input ENUM_TIMEFRAMES InpAtrTimeframe       = PERIOD_M15; // Reference ATR timeframe for Spread/ATR ratio
input int             InpAtrPeriod          = 14;         // Reference ATR period (closed bar shift=1)
input int             InpRefreshMinutes     = 60;         // Profile recompute interval (minutes)
input bool            InpShowSummaryHUD     = true;       // Show compact stats HUD in indicator subwindow
input bool            InpExportCSV          = false;      // Export 24h spread distribution CSV to MQL5\Files\

double BufP50[];
double BufP90[];
double BufP99[];

double   g_hr_p50[24];
double   g_hr_p90[24];
double   g_hr_p99[24];
double   g_hr_min[24];
double   g_hr_max[24];
long     g_hr_total_ticks[24];
int      g_hr_sampled[24];

double   g_glob_p50   = EMPTY_VALUE;
double   g_glob_p90   = EMPTY_VALUE;
double   g_glob_p99   = EMPTY_VALUE;
long     g_glob_ticks = 0;
int      g_worst_hr   = -1;
int      g_best_hr    = -1;

int      g_atr_handle = INVALID_HANDLE;
datetime g_last_refresh = 0;
bool     g_no_ticks_warned = false;
string   g_prefix = "";
string   g_short_name = "";

double CalcPercentileSorted(const double &sorted[], const int n, const double q)
{
   if(n <= 0)
      return EMPTY_VALUE;
   if(n == 1)
      return sorted[0];
   double pos = q * (double)(n - 1);
   int    lo  = (int)MathFloor(pos);
   int    hi  = (int)MathCeil(pos);
   if(lo < 0) lo = 0;
   if(hi >= n) hi = n - 1;
   double frac = pos - (double)lo;
   return sorted[lo] + frac * (sorted[hi] - sorted[lo]);
}

void ExportSpreadCSV()
{
   string fname = "SpreadProfile_" + _Symbol + ".csv";
   int h = FileOpen(fname, FILE_WRITE | FILE_CSV | FILE_ANSI, ',');
   if(h == INVALID_HANDLE)
   {
      PrintFormat("[SpreadProfiler] ERROR: Could not write '%s' (err=%d)", fname, GetLastError());
      return;
   }
   FileWrite(h, "Symbol", "ServerHour", "TotalTicks", "SampledTicks", "MinPts", "P50Pts", "P90Pts", "P99Pts", "MaxPts");
   for(int hr = 0; hr < 24; hr++)
   {
      FileWrite(h,
                _Symbol,
                StringFormat("%02d", hr),
                IntegerToString(g_hr_total_ticks[hr]),
                IntegerToString(g_hr_sampled[hr]),
                (g_hr_min[hr] == EMPTY_VALUE ? "0.0" : DoubleToString(g_hr_min[hr], 1)),
                (g_hr_p50[hr] == EMPTY_VALUE ? "0.0" : DoubleToString(g_hr_p50[hr], 1)),
                (g_hr_p90[hr] == EMPTY_VALUE ? "0.0" : DoubleToString(g_hr_p90[hr], 1)),
                (g_hr_p99[hr] == EMPTY_VALUE ? "0.0" : DoubleToString(g_hr_p99[hr], 1)),
                (g_hr_max[hr] == EMPTY_VALUE ? "0.0" : DoubleToString(g_hr_max[hr], 1)));
   }
   FileClose(h);
}

bool RefreshSpreadProfile()
{
   for(int hr = 0; hr < 24; hr++)
   {
      g_hr_p50[hr]         = EMPTY_VALUE;
      g_hr_p90[hr]         = EMPTY_VALUE;
      g_hr_p99[hr]         = EMPTY_VALUE;
      g_hr_min[hr]         = EMPTY_VALUE;
      g_hr_max[hr]         = EMPTY_VALUE;
      g_hr_total_ticks[hr] = 0;
      g_hr_sampled[hr]     = 0;
   }
   g_glob_p50   = EMPTY_VALUE;
   g_glob_p90   = EMPTY_VALUE;
   g_glob_p99   = EMPTY_VALUE;
   g_glob_ticks = 0;
   g_worst_hr   = -1;
   g_best_hr    = -1;

   double pt = _Point;
   if(pt <= 0.0)
      return false;

   // Preallocate hourly storage (flattend 2D array: bucket_idx = hr * cap + pos)
   int cap = InpMaxSamplesPerHour;
   double buckets[];
   if(ArrayResize(buckets, 24 * cap) != 24 * cap)
   {
      Print("[SpreadProfiler] ERROR: Memory allocation failed; lower InpMaxSamplesPerHour.");
      return false;
   }

   datetime now_t     = TimeCurrent();
   datetime day_end   = now_t;
   datetime first_day = now_t - (datetime)InpLookbackDays * 86400;

   uint rng_state = 2463534242U;
   MqlTick ticks[];

   for(datetime d_start = first_day; d_start < day_end; d_start += 86400)
   {
      datetime d_stop = MathMin(d_start + 86400 - 1, day_end);
      ulong from_ms   = (ulong)d_start * 1000ULL;
      ulong to_ms     = (ulong)d_stop * 1000ULL + 999ULL;

      ResetLastError();
      int copied = CopyTicksRange(_Symbol, ticks, COPY_TICKS_INFO, from_ms, to_ms);
      if(copied <= 0)
         continue;

      for(int k = 0; k < copied; k++)
      {
         double b = ticks[k].bid;
         double a = ticks[k].ask;
         if(b <= 0.0 || a <= 0.0 || a < b)
            continue;

         double spr_pts = (a - b) / pt;
         MqlDateTime dt;
         TimeToStruct((datetime)ticks[k].time, dt);
         int hr = dt.hour;
         if(hr < 0 || hr >= 24)
            continue;

         long seen = g_hr_total_ticks[hr];
         g_hr_total_ticks[hr] = seen + 1;
         g_glob_ticks++;

         int cnt = g_hr_sampled[hr];
         if(cnt < cap)
         {
            buckets[hr * cap + cnt] = spr_pts;
            g_hr_sampled[hr] = cnt + 1;
         }
         else
         {
            // Reservoir sampling ensures unbiased uniform distribution across all days
            rng_state = rng_state * 1664525U + 1013904223U;
            ulong r_idx = (ulong)rng_state % (ulong)(seen + 1);
            if(r_idx < (ulong)cap)
               buckets[hr * cap + (int)r_idx] = spr_pts;
         }
      }
      ArrayFree(ticks);
   }

   if(g_glob_ticks <= 0)
   {
      if(!g_no_ticks_warned)
      {
         PrintFormat("[SpreadProfiler] Notice: No historical ticks returned for %s (lookback=%dd). Waiting for broker history.",
                     _Symbol, InpLookbackDays);
         g_no_ticks_warned = true;
      }
      return false;
   }
   g_no_ticks_warned = false;

   double hour_buf[];
   double glob_buf[];
   int    glob_n = 0;
   ArrayResize(glob_buf, 0, 16384);

   double best_p50  = 1e9;
   double worst_p90 = -1.0;

   for(int hr = 0; hr < 24; hr++)
   {
      int cnt = g_hr_sampled[hr];
      if(cnt <= 0)
         continue;
      ArrayResize(hour_buf, cnt);
      int base = hr * cap;
      for(int j = 0; j < cnt; j++)
         hour_buf[j] = buckets[base + j];
      ArraySort(hour_buf);

      g_hr_min[hr] = hour_buf[0];
      g_hr_max[hr] = hour_buf[cnt - 1];
      g_hr_p50[hr] = CalcPercentileSorted(hour_buf, cnt, 0.50);
      g_hr_p90[hr] = CalcPercentileSorted(hour_buf, cnt, 0.90);
      g_hr_p99[hr] = CalcPercentileSorted(hour_buf, cnt, 0.99);

      if(g_hr_p50[hr] < best_p50)
      {
         best_p50  = g_hr_p50[hr];
         g_best_hr = hr;
      }
      if(g_hr_p90[hr] > worst_p90)
      {
         worst_p90  = g_hr_p90[hr];
         g_worst_hr = hr;
      }

      // Strided contribution to global sample (max ~4000 per hour for fast global sort)
      int step = MathMax(1, cnt / 4000);
      int prev_g = glob_n;
      int add_n  = (cnt + step - 1) / step;
      ArrayResize(glob_buf, prev_g + add_n, 16384);
      for(int j = 0; j < cnt; j += step)
      {
         glob_buf[glob_n] = hour_buf[j];
         glob_n++;
      }
   }

   if(glob_n > 0)
   {
      ArrayResize(glob_buf, glob_n);
      ArraySort(glob_buf);
      g_glob_p50 = CalcPercentileSorted(glob_buf, glob_n, 0.50);
      g_glob_p90 = CalcPercentileSorted(glob_buf, glob_n, 0.90);
      g_glob_p99 = CalcPercentileSorted(glob_buf, glob_n, 0.99);
   }

   if(InpExportCSV)
      ExportSpreadCSV();

   return true;
}

string ShortTFName(const ENUM_TIMEFRAMES tf)
{
   switch(tf)
   {
      case PERIOD_M1:  return "M1";
      case PERIOD_M2:  return "M2";
      case PERIOD_M3:  return "M3";
      case PERIOD_M4:  return "M4";
      case PERIOD_M5:  return "M5";
      case PERIOD_M6:  return "M6";
      case PERIOD_M10: return "M10";
      case PERIOD_M12: return "M12";
      case PERIOD_M15: return "M15";
      case PERIOD_M20: return "M20";
      case PERIOD_M30: return "M30";
      case PERIOD_H1:  return "H1";
      case PERIOD_H2:  return "H2";
      case PERIOD_H3:  return "H3";
      case PERIOD_H4:  return "H4";
      case PERIOD_H6:  return "H6";
      case PERIOD_H8:  return "H8";
      case PERIOD_H12: return "H12";
      case PERIOD_D1:  return "D1";
      case PERIOD_W1:  return "W1";
      case PERIOD_MN1: return "MN1";
      default: break;
   }
   string s = EnumToString(tf);
   StringReplace(s, "PERIOD_", "");
   return s;
}

void UpsertPanelBG(const string name, const int subwin, const int x_dist, const int y_dist, const int width, const int height)
{
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, subwin, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, name, OBJPROP_BGCOLOR, C'16,20,28');
      ObjectSetInteger(0, name, OBJPROP_COLOR, clrDimGray);
      ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_SOLID);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_ZORDER, 0);
   }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x_dist);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y_dist);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, width);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, height);
}

void UpsertLabel(const string name, const int subwin, const int x_dist, const int y_dist, const string txt, const color clr)
{
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_LABEL, subwin, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 9);
      ObjectSetInteger(0, name, OBJPROP_ZORDER, 1);
   }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x_dist);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y_dist);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetString(0, name, OBJPROP_TEXT, txt);
}

void UpdateSummaryHUD()
{
   if(!InpShowSummaryHUD)
      return;
   int subwin = ChartWindowFind(0, g_short_name);
   if(subwin < 0)
      subwin = ChartWindowFind();
   if(subwin < 0)
      return;

   double atr_val = 0.0;
   if(g_atr_handle != INVALID_HANDLE)
   {
      double atr_buf[1];
      if(CopyBuffer(g_atr_handle, 0, 1, 1, atr_buf) == 1)
         atr_val = atr_buf[0];
   }
   double atr_pts   = (_Point > 0.0 && atr_val > 0.0) ? (atr_val / _Point) : 0.0;
   double live_spr  = (double)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   double p50_atr   = (atr_pts > 0.0 && g_glob_p50 != EMPTY_VALUE) ? (100.0 * g_glob_p50 / atr_pts) : 0.0;

   MqlDateTime dt_now;
   TimeToStruct(TimeCurrent(), dt_now);
   int cur_hr = MathMax(0, MathMin(23, dt_now.hour));
   double cur_p50 = (g_hr_p50[cur_hr] != EMPTY_VALUE) ? g_hr_p50[cur_hr] : 0.0;
   double cur_p90 = (g_hr_p90[cur_hr] != EMPTY_VALUE) ? g_hr_p90[cur_hr] : 0.0;

   string best_s  = (g_best_hr  >= 0) ? StringFormat("%02d:00 (%.1fp)", g_best_hr,  g_hr_p50[g_best_hr])  : "n/a";
   string worst_s = (g_worst_hr >= 0) ? StringFormat("%02d:00 (%.1fp)", g_worst_hr, g_hr_p90[g_worst_hr]) : "n/a";
   string tf_str  = ShortTFName(InpAtrTimeframe);

   string line1, line2, line3, line4;
   if(g_glob_ticks > 0 && g_glob_p50 != EMPTY_VALUE)
   {
      line1 = StringFormat("%s (%dd | %I64d ticks) | Live: %.0f pts", _Symbol, InpLookbackDays, g_glob_ticks, live_spr);
      line2 = StringFormat("Global  P50: %.1f | P90: %.1f | P99: %.1f pts", g_glob_p50, g_glob_p90, g_glob_p99);
      line3 = StringFormat("Now %02dh P50: %.1f | P90: %.1f | P50/ATR(%s)=%.1f%%", cur_hr, cur_p50, cur_p90, tf_str, p50_atr);
      line4 = StringFormat("Best P50: %s | Worst P90: %s", best_s, worst_s);
   }
   else
   {
      line1 = StringFormat("%s (%dd) | Loading historical tick spread...", _Symbol, InpLookbackDays);
      line2 = StringFormat("Live Spread: %.0f pts | Waiting for broker ticks", live_spr);
      line3 = StringFormat("Reference Friction ATR: %s(%d)", tf_str, InpAtrPeriod);
      line4 = "Refresh runs automatically on new data";
   }

   UpsertPanelBG(g_prefix + "BG", subwin, 8, 16, 445, 72);
   UpsertLabel(g_prefix + "L1", subwin, 14, 20, line1, clrWhite);
   UpsertLabel(g_prefix + "L2", subwin, 14, 36, line2, clrLightSteelBlue);
   UpsertLabel(g_prefix + "L3", subwin, 14, 52, line3, clrSilver);
   UpsertLabel(g_prefix + "L4", subwin, 14, 68, line4, clrGold);
}

int OnInit()
{
   if(InpLookbackDays < 1 || InpMaxSamplesPerHour < 100 || InpAtrPeriod < 1 || InpRefreshMinutes < 1)
   {
      Print("[SpreadProfiler] ERROR: Invalid input parameters (Lookback>=1, Samples>=100, ATR>=1, Refresh>=1).");
      return INIT_PARAMETERS_INCORRECT;
   }

   g_atr_handle = iATR(_Symbol, InpAtrTimeframe, InpAtrPeriod);
   if(g_atr_handle == INVALID_HANDLE)
   {
      PrintFormat("[SpreadProfiler] ERROR: iATR creation failed (err=%d)", GetLastError());
      return INIT_FAILED;
   }

   g_short_name = StringFormat("TickSpreadProfiler(%dd)", InpLookbackDays);
   IndicatorSetString(INDICATOR_SHORTNAME, g_short_name);
   IndicatorSetInteger(INDICATOR_DIGITS, 1);

   SetIndexBuffer(0, BufP50, INDICATOR_DATA);
   SetIndexBuffer(1, BufP90, INDICATOR_DATA);
   SetIndexBuffer(2, BufP99, INDICATOR_DATA);

   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(2, PLOT_EMPTY_VALUE, EMPTY_VALUE);

   g_prefix       = "TSDP_" + IntegerToString(ChartID()) + "_";
   g_last_refresh = 0;

   for(int hr = 0; hr < 24; hr++)
   {
      g_hr_p50[hr] = EMPTY_VALUE;
      g_hr_p90[hr] = EMPTY_VALUE;
      g_hr_p99[hr] = EMPTY_VALUE;
   }
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   if(g_atr_handle != INVALID_HANDLE)
   {
      IndicatorRelease(g_atr_handle);
      g_atr_handle = INVALID_HANDLE;
   }
   if(StringLen(g_prefix) > 0)
      ObjectsDeleteAll(0, g_prefix);
}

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

   datetime now_t       = TimeCurrent();
   bool     need_refill = (prev_calculated == 0);

   if(g_last_refresh == 0 || (now_t - g_last_refresh) >= (datetime)InpRefreshMinutes * 60)
   {
      RefreshSpreadProfile();
      g_last_refresh = now_t;
      need_refill    = true;
   }

   int start = need_refill ? 0 : MathMax(0, prev_calculated - 1);
   for(int i = start; i < rates_total; i++)
   {
      MqlDateTime dt;
      TimeToStruct(time[i], dt);
      int hr = MathMax(0, MathMin(23, dt.hour));
      BufP50[i] = g_hr_p50[hr];
      BufP90[i] = g_hr_p90[hr];
      BufP99[i] = g_hr_p99[hr];
   }

   UpdateSummaryHUD();
   return rates_total;
}
//+------------------------------------------------------------------+

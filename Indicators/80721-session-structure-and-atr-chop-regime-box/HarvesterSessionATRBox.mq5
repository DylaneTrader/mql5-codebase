//+------------------------------------------------------------------+
//|                                       HarvesterSessionATRBox.mq5 |
//|                 Session Structure & ATR Chop Regime Box — MQL5 CodeBase v1.00   |
//|         Session Structure & ATR Chop Regime Box MT5 (Indicator)  |
//|        Clean Open-Source Visual Tool — Zero EA Signal Logic      |
//+------------------------------------------------------------------+
#property copyright   "Ngoc Bich Dao"
#property link        "https://www.mql5.com/en/users/jinsimple"
#property version     "1.00"
#property description "Draws Asia / London / New York Session Structure Boxes + Live H1 ATR Volatility & ADX Chop Regime HUD."
#property description "Ideal for XAUUSD, USDJPY, EURUSD & Prop-Firm traders. Free MQL5 CodeBase Indicator."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "=== SESSION BOXES (BROKER SERVER HOURS) ==="
input int   InpDaysToDraw      = 10;           // Number of Recent Trading Days to Draw
input bool  InpShowAsia        = true;         // Show Asia Session Box
input int   InpAsiaStartHour   = 1;            // Asia Start Hour (NY-Close Server Time)
input int   InpAsiaEndHour     = 9;            // Asia End Hour
input color InpAsiaColor       = C'38,76,122'; // Asia Box Color

input bool  InpShowLondon      = true;         // Show London Session Box
input int   InpLondonStartHour = 10;           // London Start Hour
input int   InpLondonEndHour   = 16;           // London End Hour
input color InpLondonColor     = C'44,110,73'; // London Box Color

input bool  InpShowNewYork     = true;         // Show New York Session Box
input int   InpNYStartHour     = 15;           // New York Start Hour
input int   InpNYEndHour       = 22;           // New York End Hour
input color InpNYColor         = C'140,92,36'; // New York Box Color

input group "=== ATR & ADX REGIME BADGE ==="
input int    InpATRFastPeriod  = 6;            // Fast H1 ATR Period
input int    InpATRSlowPeriod  = 48;           // Slow H1 ATR Period
input int    InpADXPeriod      = 14;           // H1 ADX Period
input double InpMinATRRatio    = 0.65;         // Chop ATR Ratio Threshold
input double InpMinADX         = 16.0;         // Chop ADX Threshold
input bool   InpShowBadge      = true;         // Show Live Volatility Regime Badge

const string PFX = "HSAB_";

int      g_h_atr_fast = INVALID_HANDLE;
int      g_h_atr_slow = INVALID_HANDLE;
int      g_h_adx      = INVALID_HANDLE;
datetime g_last_bar   = 0;

//+------------------------------------------------------------------+
//| Drawing Helpers                                                  |
//+------------------------------------------------------------------+
void DrawSessionRect(const string tag, datetime t1, datetime t2, double hi, double lo, color clr, const string label_txt)
{
   string rname = PFX + tag;
   if(ObjectFind(0, rname) < 0)
      ObjectCreate(0, rname, OBJ_RECTANGLE, 0, t1, hi, t2, lo);
   else
   {
      ObjectMove(0, rname, 0, t1, hi);
      ObjectMove(0, rname, 1, t2, lo);
   }
   ObjectSetInteger(0, rname, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, rname, OBJPROP_FILL, true);
   ObjectSetInteger(0, rname, OBJPROP_BACK, true);
   ObjectSetInteger(0, rname, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, rname, OBJPROP_HIDDEN, true);

   string lname = PFX + tag + "_TXT";
   if(ObjectFind(0, lname) < 0)
      ObjectCreate(0, lname, OBJ_TEXT, 0, t1, hi);
   else
      ObjectMove(0, lname, 0, t1, hi);
   ObjectSetString(0, lname, OBJPROP_TEXT, label_txt);
   ObjectSetInteger(0, lname, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, lname, OBJPROP_FONTSIZE, 8);
   ObjectSetString(0, lname, OBJPROP_FONT, "Consolas");
   ObjectSetInteger(0, lname, OBJPROP_ANCHOR, ANCHOR_LEFT_LOWER);
   ObjectSetInteger(0, lname, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, lname, OBJPROP_HIDDEN, true);
}

void DrawOneSessionForDay(datetime day_start, const string code, int sh, int eh, color clr)
{
   datetime t1 = (datetime)((long)day_start + (long)sh * 3600);
   datetime t2 = (datetime)((long)day_start + (long)eh * 3600);
   if(t2 <= t1)
      return;

   MqlRates rates[];
   int cnt = CopyRates(_Symbol, PERIOD_M15, t1, t2, rates);
   if(cnt <= 0)
      return;

   double hi = rates[0].high;
   double lo = rates[0].low;
   for(int i = 1; i < cnt; i++)
   {
      if(rates[i].high > hi) hi = rates[i].high;
      if(rates[i].low  < lo) lo = rates[i].low;
   }
   double pt = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   double rng_pts = (pt > 0.0) ? ((hi - lo) / pt) : 0.0;

   MqlDateTime dts;
   TimeToStruct(day_start, dts);
   string id  = StringFormat("%s_%04d%02d%02d", code, dts.year, dts.mon, dts.day);
   string lbl = StringFormat("%s (%.0f pts)", code, rng_pts);
   DrawSessionRect(id, t1, t2, hi, lo, clr, lbl);
}

void RefreshSessionBoxes()
{
   datetime d1_times[];
   int days = MathMax(1, MathMin(30, InpDaysToDraw));
   int got  = CopyTime(_Symbol, PERIOD_D1, 0, days, d1_times);
   if(got <= 0)
      return;

   for(int i = 0; i < got; i++)
   {
      datetime ds = d1_times[i];
      if(InpShowAsia)    DrawOneSessionForDay(ds, "ASIA", InpAsiaStartHour,   InpAsiaEndHour,   InpAsiaColor);
      if(InpShowLondon)  DrawOneSessionForDay(ds, "LDN",  InpLondonStartHour, InpLondonEndHour, InpLondonColor);
      if(InpShowNewYork) DrawOneSessionForDay(ds, "NY",   InpNYStartHour,     InpNYEndHour,     InpNYColor);
   }
}

void UpdateRegimeBadge()
{
   if(!InpShowBadge)
      return;

   double af[2], asl[2], adx[2];
   if(CopyBuffer(g_h_atr_fast, 0, 1, 1, af) != 1 ||
      CopyBuffer(g_h_atr_slow, 0, 1, 1, asl) != 1 ||
      CopyBuffer(g_h_adx,      0, 1, 1, adx) != 1)
      return;

   double ratio = (asl[0] > 0.0) ? (af[0] / asl[0]) : 1.0;
   bool   is_chop = (ratio < InpMinATRRatio || adx[0] < InpMinADX);
   string regime_lbl = is_chop ? "CHOP / COMPRESSED"
                       : ((ratio >= 1.25) ? "EXPANSION / HIGH-VOL" : "NORMAL TREND-READY");
   color  regime_clr = is_chop ? C'243,156,18'
                       : ((ratio >= 1.25) ? C'72,201,240' : C'46,204,113');

   double pt = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   double atr_pts = (pt > 0.0) ? (af[0] / pt) : 0.0;

   string bg = PFX + "BADGE_BG";
   if(ObjectFind(0, bg) < 0)
      ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   ObjectSetInteger(0, bg, OBJPROP_CORNER, CORNER_RIGHT_UPPER);
   ObjectSetInteger(0, bg, OBJPROP_XDISTANCE, 310);
   ObjectSetInteger(0, bg, OBJPROP_YDISTANCE, 18);
   ObjectSetInteger(0, bg, OBJPROP_XSIZE, 295);
   ObjectSetInteger(0, bg, OBJPROP_YSIZE, 54);
   ObjectSetInteger(0, bg, OBJPROP_BGCOLOR, C'14,18,26');
   ObjectSetInteger(0, bg, OBJPROP_COLOR, regime_clr);
   ObjectSetInteger(0, bg, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, bg, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, bg, OBJPROP_HIDDEN, true);

   string t1 = PFX + "BADGE_T1";
   if(ObjectFind(0, t1) < 0) ObjectCreate(0, t1, OBJ_LABEL, 0, 0, 0);
   ObjectSetInteger(0, t1, OBJPROP_CORNER, CORNER_RIGHT_UPPER);
   ObjectSetInteger(0, t1, OBJPROP_XDISTANCE, 300);
   ObjectSetInteger(0, t1, OBJPROP_YDISTANCE, 24);
   ObjectSetString(0, t1, OBJPROP_TEXT, "REGIME: " + regime_lbl);
   ObjectSetInteger(0, t1, OBJPROP_COLOR, regime_clr);
   ObjectSetInteger(0, t1, OBJPROP_FONTSIZE, 9);
   ObjectSetString(0, t1, OBJPROP_FONT, "Consolas Bold");
   ObjectSetInteger(0, t1, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, t1, OBJPROP_HIDDEN, true);

   string t2 = PFX + "BADGE_T2";
   if(ObjectFind(0, t2) < 0) ObjectCreate(0, t2, OBJ_LABEL, 0, 0, 0);
   ObjectSetInteger(0, t2, OBJPROP_CORNER, CORNER_RIGHT_UPPER);
   ObjectSetInteger(0, t2, OBJPROP_XDISTANCE, 300);
   ObjectSetInteger(0, t2, OBJPROP_YDISTANCE, 44);
   ObjectSetString(0, t2, OBJPROP_TEXT, StringFormat("H1 ATR6: %.0fpt | Ratio: %.2f | ADX14: %.1f", atr_pts, ratio, adx[0]));
   ObjectSetInteger(0, t2, OBJPROP_COLOR, C'210,220,232');
   ObjectSetInteger(0, t2, OBJPROP_FONTSIZE, 8);
   ObjectSetString(0, t2, OBJPROP_FONT, "Consolas");
   ObjectSetInteger(0, t2, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, t2, OBJPROP_HIDDEN, true);
}

//+------------------------------------------------------------------+
//| Indicator Lifecycle                                              |
//+------------------------------------------------------------------+
int OnInit()
{
   g_h_atr_fast = iATR(_Symbol, PERIOD_H1, MathMax(2, InpATRFastPeriod));
   g_h_atr_slow = iATR(_Symbol, PERIOD_H1, MathMax(6, InpATRSlowPeriod));
   g_h_adx      = iADX(_Symbol, PERIOD_H1, MathMax(2, InpADXPeriod));
   g_last_bar   = 0;
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   if(g_h_atr_fast != INVALID_HANDLE) IndicatorRelease(g_h_atr_fast);
   if(g_h_atr_slow != INVALID_HANDLE) IndicatorRelease(g_h_atr_slow);
   if(g_h_adx      != INVALID_HANDLE) IndicatorRelease(g_h_adx);
   ObjectsDeleteAll(0, PFX);
   ChartRedraw(0);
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
   if(rates_total < 2)
      return 0;

   datetime cur_m15 = iTime(_Symbol, PERIOD_M15, 0);
   if(prev_calculated == 0 || cur_m15 != g_last_bar)
   {
      g_last_bar = cur_m15;
      RefreshSessionBoxes();
      UpdateRegimeBadge();
      ChartRedraw(0);
   }
   return rates_total;
}
//+------------------------------------------------------------------+

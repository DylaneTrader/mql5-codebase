//+------------------------------------------------------------------+
//|                                          Spread_Swap_Monitor.mq5 |
//|                                                       Teddy Meyn |
//|  Plots the spread recorded with every bar as a colour histogram, |
//|  its moving average, and a panel with the live spread, today's   |
//|  widest spread, swap long/short, the triple-swap day and the     |
//|  time left on the current bar. Read-only: it never trades.       |
//+------------------------------------------------------------------+
#property copyright   "Teddy Meyn"
#property link        "https://www.mql5.com/en/users/teddymeyn"
#property version     "1.00"
#property description "Spread history histogram with average, live spread, swap and bar timer panel."
#property description "Uses the broker's per-bar spread, or rebuilds it from tick history when none is stored."
#property description "Highlights bars where the spread was unusually wide (news, rollover, thin liquidity)."
#property indicator_separate_window
#property indicator_buffers 3
#property indicator_plots   2
#property indicator_minimum 0

//--- plot 1: spread histogram (normal / wide)
#property indicator_label1  "Spread (points)"
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_color1  C'70,130,180',C'239,83,80'
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2
//--- plot 2: moving average of the spread
#property indicator_label2  "Average spread"
#property indicator_type2   DRAW_LINE
#property indicator_color2  C'255,193,7'
#property indicator_style2  STYLE_SOLID
#property indicator_width2  1

//--- where the per-bar spread comes from
enum ENUM_SPREAD_SOURCE
  {
   SRC_AUTO  = 0, // Auto: bar history, ticks where history has no spread
   SRC_BARS  = 1, // Bar history only
   SRC_TICKS = 2  // Tick history only (widest spread in each bar)
  };

//--- inputs
input ENUM_SPREAD_SOURCE InpSource = SRC_AUTO; // Spread source
input int    InpTickBars       = 500;    // Bars rebuilt from tick history
input int    InpAvgPeriod      = 50;     // Average spread period (bars)
input double InpWideFactor     = 2.0;    // Bar is "wide" when spread > factor x average
input int    InpWideFixedPts   = 0;      // ...or above this many points (0 = off)
input bool   InpShowPanel      = true;   // Show info panel
input int    InpPanelX         = 10;     // Panel X offset (pixels)
input int    InpPanelY         = 20;     // Panel Y offset (pixels)
input int    InpFontSize       = 9;      // Panel font size
input color  InpTextColor      = C'200,205,215'; // Panel text colour
input color  InpWarnColor      = C'239,83,80';   // Warning text colour
input bool   InpAlertWide      = false;  // Alert when live spread becomes wide
input int    InpAlertPauseSec  = 300;    // Minimum seconds between alerts

//--- buffers
double SpreadBuf[];
double SpreadClr[];
double AvgBuf[];

//--- globals
string   g_prefix;
int      g_digits;
double   g_point;
datetime g_lastAlert = 0;
int      g_dayMaxSpread = 0;   // widest live spread seen today (points)
int      g_dayMinSpread = 0;   // tightest live spread seen today (points)
int      g_dayOfYear    = -1;
int      g_liveMax      = 0;   // widest live spread on the forming bar
datetime g_liveBarTime  = 0;
bool     g_ticksReady   = false;
int      g_tickTries    = 0;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpAvgPeriod < 1)
     {
      Print("Average period must be at least 1");
      return(INIT_PARAMETERS_INCORRECT);
     }
   SetIndexBuffer(0, SpreadBuf, INDICATOR_DATA);
   SetIndexBuffer(1, SpreadClr, INDICATOR_COLOR_INDEX);
   SetIndexBuffer(2, AvgBuf,    INDICATOR_DATA);
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetInteger(1, PLOT_DRAW_BEGIN, InpAvgPeriod);

   g_digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   g_point  = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   g_prefix = "SSM_" + IntegerToString(ChartID()) + "_";

   IndicatorSetString(INDICATOR_SHORTNAME, "Spread & Swap Monitor (" + IntegerToString(InpAvgPeriod) + ")");
   IndicatorSetInteger(INDICATOR_DIGITS, 1);

   EventSetTimer(1);
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0, g_prefix);
  }

//+------------------------------------------------------------------+
//| Main calculation: copy the per-bar spread and its average        |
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

   //--- live spread in points for the forming bar
   int live = LiveSpread();
   if(time[rates_total - 1] != g_liveBarTime)
     {
      g_liveBarTime = time[rates_total - 1];
      g_liveMax     = 0;
     }
   if(live > g_liveMax)
      g_liveMax = live;

   //--- full pass on first run, and again while tick history is still loading
   bool full = (prev_calculated <= 1);
   if(InpSource != SRC_BARS && !g_ticksReady && g_tickTries < 30)
      full = true;
   int start = full ? 0 : prev_calculated - 1;

   //--- widest spread per bar rebuilt from ticks for the last bars
   int tickFirst = rates_total;
   int tickSp[];
   if(full && InpSource != SRC_BARS)
     {
      tickFirst = MathMax(0, rates_total - MathMax(InpTickBars, 1));
      g_ticksReady = SpreadFromTicks(time, rates_total, tickFirst, tickSp);
      g_tickTries++;
      if(!g_ticksReady)
         tickFirst = rates_total;
     }

   for(int i = start; i < rates_total; i++)
     {
      double s;
      bool   useTicks = (InpSource == SRC_TICKS) || (InpSource == SRC_AUTO && spread[i] <= 0);
      if(!useTicks)
         s = (double)spread[i];
      else if(i >= tickFirst)
         s = (double)tickSp[i - tickFirst];
      else if(!full && i < rates_total - 1)
         s = SpreadBuf[i];               // keep the value already built for this bar
      else
         s = (InpSource == SRC_TICKS) ? 0.0 : (double)spread[i];

      if(i == rates_total - 1 && g_liveMax > s)
         s = (double)g_liveMax;          // forming bar: widest value seen so far
      SpreadBuf[i] = s;

      //--- simple moving average of the spread
      if(i >= InpAvgPeriod - 1)
        {
         double sum = 0.0;
         for(int k = 0; k < InpAvgPeriod; k++)
            sum += SpreadBuf[i - k];
         AvgBuf[i] = sum / InpAvgPeriod;
        }
      else
         AvgBuf[i] = EMPTY_VALUE;

      SpreadClr[i] = IsWide(s, (i > 0) ? AvgBuf[i - 1] : EMPTY_VALUE) ? 1.0 : 0.0;
     }

   UpdateDayStats(live);
   CheckAlert(live, (rates_total > 1) ? AvgBuf[rates_total - 2] : EMPTY_VALUE);
   if(InpShowPanel)
      DrawPanel(live, (rates_total > 1) ? AvgBuf[rates_total - 2] : EMPTY_VALUE, time[rates_total - 1]);

   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Timer keeps the bar countdown moving when ticks are quiet         |
//+------------------------------------------------------------------+
void OnTimer()
  {
   if(!InpShowPanel)
      return;
   int bars = Bars(_Symbol, _Period);
   if(bars < 2)
      return;
   double a = EMPTY_VALUE;
   //--- average of the last closed bar from our own buffer
   if(ArraySize(AvgBuf) >= 2)
      a = AvgBuf[ArraySize(AvgBuf) - 2];
   int live = LiveSpread();
   UpdateDayStats(live);
   DrawPanel(live, a, iTime(_Symbol, _Period, 0));
  }

//+------------------------------------------------------------------+
//| Widest bid/ask spread (points) inside each bar from tick history |
//+------------------------------------------------------------------+
bool SpreadFromTicks(const datetime &time[], const int rates_total, const int first, int &out[])
  {
   int n = rates_total - first;
   if(n <= 0 || g_point <= 0.0)
      return(false);
   ArrayResize(out, n);
   ArrayInitialize(out, 0);

   MqlTick ticks[];
   ulong from = (ulong)time[first] * 1000;
   ulong to   = ((ulong)TimeCurrent() + 1) * 1000;
   int got = CopyTicksRange(_Symbol, ticks, COPY_TICKS_INFO, from, to);
   if(got <= 0)
      return(false);                     // history not ready yet, try again later

   int j = 0;
   for(int t = 0; t < got; t++)
     {
      if(ticks[t].bid <= 0.0 || ticks[t].ask <= 0.0)
         continue;
      datetime tt = (datetime)(ticks[t].time_msc / 1000);
      while(j + 1 < n && tt >= time[first + j + 1])
         j++;
      int sp = (int)MathRound((ticks[t].ask - ticks[t].bid) / g_point);
      if(sp > out[j])
         out[j] = sp;
     }
   return(true);
  }

//+------------------------------------------------------------------+
//| Current spread in points from bid/ask                            |
//+------------------------------------------------------------------+
int LiveSpread()
  {
   MqlTick t;
   if(!SymbolInfoTick(_Symbol, t) || g_point <= 0.0 || t.ask <= 0.0 || t.bid <= 0.0)
      return((int)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD));
   return((int)MathRound((t.ask - t.bid) / g_point));
  }

//+------------------------------------------------------------------+
//| A spread is "wide" against the average or a fixed threshold      |
//+------------------------------------------------------------------+
bool IsWide(const double s, const double avg)
  {
   if(InpWideFixedPts > 0 && s > InpWideFixedPts)
      return(true);
   if(avg != EMPTY_VALUE && avg > 0.0 && InpWideFactor > 0.0 && s > avg * InpWideFactor)
      return(true);
   return(false);
  }

//+------------------------------------------------------------------+
//| Track today's widest and tightest live spread (server day)       |
//+------------------------------------------------------------------+
void UpdateDayStats(const int live)
  {
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   if(dt.day_of_year != g_dayOfYear)
     {
      g_dayOfYear    = dt.day_of_year;
      g_dayMaxSpread = live;
      g_dayMinSpread = live;
      return;
     }
   if(live > g_dayMaxSpread)
      g_dayMaxSpread = live;
   if(live < g_dayMinSpread)
      g_dayMinSpread = live;
  }

//+------------------------------------------------------------------+
//| Optional alert when the live spread turns wide                   |
//+------------------------------------------------------------------+
void CheckAlert(const int live, const double avg)
  {
   if(!InpAlertWide || !IsWide((double)live, avg))
      return;
   if(TimeCurrent() - g_lastAlert < InpAlertPauseSec)
      return;
   g_lastAlert = TimeCurrent();
   Alert(_Symbol, ": wide spread ", live, " points (average ",
         (avg == EMPTY_VALUE ? "n/a" : DoubleToString(avg, 1)), ")");
  }

//+------------------------------------------------------------------+
//| Swap value text with its unit, plus money per 1 lot when known   |
//+------------------------------------------------------------------+
string SwapText(const double v)
  {
   ENUM_SYMBOL_SWAP_MODE mode = (ENUM_SYMBOL_SWAP_MODE)SymbolInfoInteger(_Symbol, SYMBOL_SWAP_MODE);
   string acc = AccountInfoString(ACCOUNT_CURRENCY);
   switch(mode)
     {
      case SYMBOL_SWAP_MODE_DISABLED:
         return("disabled");
      case SYMBOL_SWAP_MODE_POINTS:
        {
         double tv = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
         double ts = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
         string txt = DoubleToString(v, 2) + " pts";
         if(ts > 0.0)
            txt += "  (" + DoubleToString(v * g_point / ts * tv, 2) + " " + acc + "/lot)";
         return(txt);
        }
      case SYMBOL_SWAP_MODE_CURRENCY_SYMBOL:
         return(DoubleToString(v, 2) + " " + SymbolInfoString(_Symbol, SYMBOL_CURRENCY_BASE) + "/lot");
      case SYMBOL_SWAP_MODE_CURRENCY_MARGIN:
         return(DoubleToString(v, 2) + " " + SymbolInfoString(_Symbol, SYMBOL_CURRENCY_MARGIN) + "/lot");
      case SYMBOL_SWAP_MODE_CURRENCY_DEPOSIT:
         return(DoubleToString(v, 2) + " " + acc + "/lot");
      case SYMBOL_SWAP_MODE_CURRENCY_PROFIT:
         return(DoubleToString(v, 2) + " " + SymbolInfoString(_Symbol, SYMBOL_CURRENCY_PROFIT) + "/lot");
      case SYMBOL_SWAP_MODE_INTEREST_CURRENT:
      case SYMBOL_SWAP_MODE_INTEREST_OPEN:
         return(DoubleToString(v, 2) + " % a year");
      default:
         return(DoubleToString(v, 2) + " (mode " + IntegerToString((int)mode) + ")");
     }
  }

//+------------------------------------------------------------------+
string DayName(const int d)
  {
   static const string names[7] = {"Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"};
   if(d < 0 || d > 6)
      return("n/a");
   return(names[d]);
  }

//+------------------------------------------------------------------+
string Countdown(const datetime barOpen)
  {
   long left = (long)barOpen + PeriodSeconds(_Period) - (long)TimeCurrent();
   if(left < 0)
      left = 0;
   long h = left / 3600;
   long m = (left % 3600) / 60;
   long s = left % 60;
   if(h > 0)
      return(StringFormat("%I64d:%02I64d:%02I64d", h, m, s));
   return(StringFormat("%02I64d:%02I64d", m, s));
  }

//+------------------------------------------------------------------+
//| One text row of the panel                                        |
//+------------------------------------------------------------------+
void Row(const int win, const int idx, const string text, const color clr)
  {
   string name = g_prefix + "row" + IntegerToString(idx);
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_LABEL, win, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpFontSize);
     }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, InpPanelX + 8);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, InpPanelY + 8 + idx * (InpFontSize + 8));
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
  }

//+------------------------------------------------------------------+
//| Panel in the top-left corner of the price chart                  |
//+------------------------------------------------------------------+
void DrawPanel(const int live, const double avg, const datetime barOpen)
  {
   int win = 0;
   string bg = g_prefix + "bg";
   if(ObjectFind(0, bg) < 0)
     {
      ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, bg, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, bg, OBJPROP_XDISTANCE, InpPanelX);
      ObjectSetInteger(0, bg, OBJPROP_YDISTANCE, InpPanelY);
      ObjectSetInteger(0, bg, OBJPROP_XSIZE, InpFontSize * 36);
      ObjectSetInteger(0, bg, OBJPROP_YSIZE, 9 * (InpFontSize + 8) + 12);
      ObjectSetInteger(0, bg, OBJPROP_BGCOLOR, C'22,27,34');
      ObjectSetInteger(0, bg, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, bg, OBJPROP_COLOR, C'60,66,76');
      ObjectSetInteger(0, bg, OBJPROP_BACK, false);
      ObjectSetInteger(0, bg, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, bg, OBJPROP_HIDDEN, true);
     }

   bool   wide   = IsWide((double)live, avg);
   string avgTxt = (avg == EMPTY_VALUE) ? "n/a" : DoubleToString(avg, 1);
   string ratio  = (avg == EMPTY_VALUE || avg <= 0.0) ? "" : StringFormat("  (x%.1f avg)", live / avg);

   //--- column 1: spread
   Row(win, 0, StringFormat("Spread now: %d pts = %s", live, DoubleToString(live * g_point, g_digits)) + ratio,
       wide ? InpWarnColor : InpTextColor);
   Row(win, 1, "Average (" + IntegerToString(InpAvgPeriod) + " bars): " + avgTxt + " pts", InpTextColor);
   Row(win, 2, StringFormat("Today live min/max: %d / %d pts", g_dayMinSpread, g_dayMaxSpread), InpTextColor);

   //--- column 2: swap
   double sl = SymbolInfoDouble(_Symbol, SYMBOL_SWAP_LONG);
   double ss = SymbolInfoDouble(_Symbol, SYMBOL_SWAP_SHORT);
   Row(win, 3, "Swap long:  " + SwapText(sl), sl < 0.0 ? InpWarnColor : InpTextColor);
   Row(win, 4, "Swap short: " + SwapText(ss), ss < 0.0 ? InpWarnColor : InpTextColor);
   Row(win, 5, "Triple swap: " + DayName((int)SymbolInfoInteger(_Symbol, SYMBOL_SWAP_ROLLOVER3DAYS)), InpTextColor);

   //--- column 3: time
   Row(win, 6, "Bar closes in: " + Countdown(barOpen), InpTextColor);
   Row(win, 7, "Server time: " + TimeToString(TimeCurrent(), TIME_DATE | TIME_SECONDS), InpTextColor);
   Row(win, 8, "Local time:  " + TimeToString(TimeLocal(), TIME_DATE | TIME_SECONDS), InpTextColor);

   ChartRedraw(0);
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//|                           VQ_Spread_Tick_Velocity_Monitor.mq5    |
//|                                 VeltroQuant Algorithmic Trading  |
//|                                          https://veltroquant.com |
//+------------------------------------------------------------------+
#property copyright "VeltroQuant"
#property link      "https://veltroquant.com"
#property version   "1.00"
#property description "Real-Time Spread & Tick Velocity Monitor HUD."
#property description "Tracks live spread (points/pips), min/avg/max spread, and ticks/sec velocity."

#property indicator_chart_window
#property indicator_plots 0

input group "=== Spread & Velocity Thresholds ==="
input int             InpSpreadWarnPts  = 25;                    // Spread Warning Threshold (Points)
input int             InpSpreadCritPts  = 45;                    // Spread Critical Threshold (Points)
input double          InpHighVelTps     = 4.0;                   // High Velocity Threshold (Ticks/Sec)
input double          InpSpikeVelTps    = 10.0;                  // News/Spike Velocity Threshold (Ticks/Sec)
input int             InpBurstWindowSec = 10;                    // Short-Term Velocity Window (Seconds)

input group "=== HUD Appearance ==="
input ENUM_BASE_CORNER InpCorner        = CORNER_RIGHT_UPPER;    // Panel Corner
input int              InpXOffset       = 18;                    // Horizontal Offset (px)
input int              InpYOffset       = 24;                    // Vertical Offset (px)
input color            InpBgColor       = C'15,20,30';           // Panel Background Color
input color            InpBorderColor   = C'45,62,88';           // Panel Border Color
input color            InpTextColor     = C'226,232,240';        // Primary Text Color

#define TICK_RING_SIZE 4096

string g_Prefix      = "VQ_STV_";
ulong  g_TickTimes[];
int    g_TickHead    = 0;
int    g_TickCount   = 0;

int    g_MinSpread   = INT_MAX;
int    g_MaxSpread   = 0;
long   g_SumSpread   = 0;
long   g_SpreadSamples = 0;

//+------------------------------------------------------------------+
//| Record a tick timestamp into ring buffer                         |
//+------------------------------------------------------------------+
void RecordTick(const ulong nowMs)
{
   g_TickTimes[g_TickHead] = nowMs;
   g_TickHead = (g_TickHead + 1) % TICK_RING_SIZE;
   if(g_TickCount < TICK_RING_SIZE)
      g_TickCount++;
}

//+------------------------------------------------------------------+
//| Count ticks received within the last windowMs milliseconds       |
//+------------------------------------------------------------------+
int CountTicksInWindow(const ulong nowMs, const ulong windowMs)
{
   int count = 0;
   for(int i = 0; i < g_TickCount; i++)
   {
      int idx = (g_TickHead - 1 - i + TICK_RING_SIZE) % TICK_RING_SIZE;
      if(nowMs - g_TickTimes[idx] <= windowMs)
         count++;
      else
         break; // Older ticks are monotonic
   }
   return count;
}

//+------------------------------------------------------------------+
//| Create or update rectangle background                            |
//+------------------------------------------------------------------+
void EnsureRect(const string name, const int x, const int y, const int w, const int h,
                const color bg, const color border)
{
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);

   ObjectSetInteger(0, name, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, bg);
   ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, name, OBJPROP_COLOR, border);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, name, OBJPROP_BACK, false);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
}

//+------------------------------------------------------------------+
//| Create or update text label                                      |
//+------------------------------------------------------------------+
void EnsureLabel(const string name, const int x, const int y, const string text,
                 const color clr, const int fontSize = 9, const string font = "Consolas")
{
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);

   ObjectSetInteger(0, name, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetString(0,  name, OBJPROP_TEXT, text);
   ObjectSetString(0,  name, OBJPROP_FONT, font);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, fontSize);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
}

//+------------------------------------------------------------------+
//| Render HUD with current spread & velocity metrics                |
//+------------------------------------------------------------------+
void RenderHUD()
{
   ulong nowMs = GetTickCount64();

   int spreadPts = (int)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   double pipFactor = (_Digits == 3 || _Digits == 5) ? 10.0 : 1.0;
   double spreadPips = spreadPts / pipFactor;
   double avgSpread  = (g_SpreadSamples > 0) ? ((double)g_SumSpread / (double)g_SpreadSamples) : (double)spreadPts;
   int minSp = (g_MinSpread == INT_MAX) ? spreadPts : g_MinSpread;

   int burstWinSec = MathMax(1, InpBurstWindowSec);
   int ticksBurst  = CountTicksInWindow(nowMs, (ulong)burstWinSec * 1000ULL);
   int ticksMin    = CountTicksInWindow(nowMs, 60000ULL);
   double tps      = (double)ticksBurst / (double)burstWinSec;

   color spreadClr = C'52,211,153'; // Emerald
   if(spreadPts >= InpSpreadCritPts)
      spreadClr = C'248,113,113';   // Red
   else if(spreadPts >= InpSpreadWarnPts)
      spreadClr = C'251,191,36';    // Amber

   string velState = "NORMAL";
   color  velClr   = C'96,165,250';  // Blue
   if(tps >= InpSpikeVelTps)
   {
      velState = "NEWS SPIKE";
      velClr   = C'248,113,113';
   }
   else if(tps >= InpHighVelTps)
   {
      velState = "HIGH VELOCITY";
      velClr   = C'251,191,36';
   }
   else if(tps < 0.5)
   {
      velState = "QUIET";
      velClr   = C'148,163,184';
   }

   int w = 290;
   int h = 114;
   bool isRight  = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER);
   bool isBottom = (InpCorner == CORNER_LEFT_LOWER  || InpCorner == CORNER_RIGHT_LOWER);

   int x = isRight  ? (InpXOffset + w) : InpXOffset;
   int y = isBottom ? (InpYOffset + h) : InpYOffset;
   int textX = isRight  ? (x - 12) : (x + 12);
   int yDir  = isBottom ? -1 : 1;

   EnsureRect(g_Prefix + "BG", x, y, w, h, InpBgColor, InpBorderColor);
   EnsureLabel(g_Prefix + "Title", textX, y + yDir * 10,
               StringFormat("VELTROQUANT  |  %s", _Symbol), C'148,163,184', 8, "Segoe UI Bold");
   EnsureLabel(g_Prefix + "Spread", textX, y + yDir * 32,
               StringFormat("Spread : %d pts (%.1f pips)", spreadPts, spreadPips), spreadClr, 10, "Consolas");
   EnsureLabel(g_Prefix + "SpreadStats", textX, y + yDir * 52,
               StringFormat("Min/Avg/Max : %d / %.1f / %d", minSp, avgSpread, g_MaxSpread), InpTextColor, 8, "Consolas");
   EnsureLabel(g_Prefix + "Velocity", textX, y + yDir * 72,
               StringFormat("Tick Vel: %.2f /s  (%d /min)", tps, ticksMin), velClr, 9, "Consolas");
   EnsureLabel(g_Prefix + "State", textX, y + yDir * 92,
               StringFormat("Regime  : %s", velState), velClr, 8, "Segoe UI Bold");

   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
   ArrayResize(g_TickTimes, TICK_RING_SIZE);
   ArrayInitialize(g_TickTimes, 0);
   g_TickHead      = 0;
   g_TickCount     = 0;
   g_MinSpread     = INT_MAX;
   g_MaxSpread     = 0;
   g_SumSpread     = 0;
   g_SpreadSamples = 0;

   EventSetMillisecondTimer(250);
   RenderHUD();
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   EventKillTimer();
   ObjectsDeleteAll(0, g_Prefix);
   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| Timer event keeps velocity decaying smoothly when market pauses  |
//+------------------------------------------------------------------+
void OnTimer()
{
   RenderHUD();
}

//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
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
   ulong nowMs = GetTickCount64();
   RecordTick(nowMs);

   int curSpread = (int)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   if(curSpread < g_MinSpread) g_MinSpread = curSpread;
   if(curSpread > g_MaxSpread) g_MaxSpread = curSpread;
   g_SumSpread += curSpread;
   g_SpreadSamples++;

   RenderHUD();
   return(rates_total);
}
//+------------------------------------------------------------------+


//+------------------------------------------------------------------+
//|                              Session_Rollover_Spread_Monitor.mq5 |
//|                                     Copyright 2026, Sathit M.    |
//|         Live Trading Sessions, Rollover Guard & Spread Analytics |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Sathit Manichot"
#property version     "1.00"
#property description "Displays active Asia, London, and New York sessions in UTC/Broker time alongside a configurable Daily Rollover danger guard."
#property description "Tracks live, rolling average, and peak session spread in points to warn traders of liquidity drops and rollover spikes."

#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input group "=== Time & Rollover Settings ==="
input int              InpBrokerUTCOffset   = 0;                  // Broker Server GMT Offset (hours, e.g. 0, +2, +3)
input int              InpRolloverStartHour = 20;                 // Rollover Window Start Hour (UTC)
input int              InpRolloverStartMin  = 45;                 // Rollover Window Start Minute (UTC)
input int              InpRolloverEndHour   = 22;                 // Rollover Window End Hour (UTC)
input int              InpRolloverEndMin    = 15;                 // Rollover Window End Minute (UTC)
input int              InpSpreadWarnPts     = 350;                // High Spread Alert Threshold (points)

input group "=== Display Settings ==="
input ENUM_BASE_CORNER InpCorner            = CORNER_RIGHT_UPPER; // Panel Corner
input int              InpOffsetX           = 16;                 // Horizontal Offset (px)
input int              InpOffsetY           = 28;                 // Vertical Offset (px)
input int              InpFontSize          = 9;                  // Font Size
input color            InpBgColor           = C'18,22,28';        // Background Color
input color            InpBorderColor       = C'58,72,92';        // Border Color
input color            InpTitleColor        = C'96,165,250';      // Header Color
input color            InpTextColor         = C'226,232,240';     // Normal Text Color
input color            InpActiveColor       = C'74,222,128';      // Active Session Color
input color            InpWarnColor         = C'248,113,113';     // Rollover / High Spread Alert Color

string gPrefix    = "SRSM_";
double gSumSpread = 0.0;
long   gCntSpread = 0;
double gMaxSpread = 0.0;
double gMinSpread = 1e9;
int    gLastDay   = -1;

//+------------------------------------------------------------------+
bool IsInMinuteRange(const int curMin, const int startMin, const int endMin)
{
   if(startMin <= endMin)
      return (curMin >= startMin && curMin < endMin);
   return (curMin >= startMin || curMin < endMin);
}

//+------------------------------------------------------------------+
void CreateOrUpdateRect(const string name, const int x, const int y, const int w, const int h, const color bdrClr)
{
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   int rx = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER) ? (x + w) : x;
   int ry = (InpCorner == CORNER_LEFT_LOWER  || InpCorner == CORNER_RIGHT_LOWER) ? (y + h) : y;
   ObjectSetInteger(0, name, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, rx);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, ry);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, InpBgColor);
   ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, name, OBJPROP_COLOR, bdrClr);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, name, OBJPROP_BACK, false);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
}

//+------------------------------------------------------------------+
void SetLine(const int row, const int panelW, const int panelH, const string text, const color clr)
{
   string name = gPrefix + "L" + IntegerToString(row);
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
   int lineH = InpFontSize + 7;
   int xDist = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER) ? (InpOffsetX + panelW - 10) : (InpOffsetX + 10);
   int yDist = (InpCorner == CORNER_LEFT_LOWER  || InpCorner == CORNER_RIGHT_LOWER) ? (InpOffsetY + panelH - 8 - row * lineH) : (InpOffsetY + 8 + row * lineH);

   ObjectSetInteger(0, name, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, xDist);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, yDist);
   ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpFontSize);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
}

//+------------------------------------------------------------------+
void UpdateMonitor(const bool recordTick)
{
   datetime srvNow = TimeCurrent();
   if(srvNow <= 0) srvNow = TimeGMT() + InpBrokerUTCOffset * 3600;
   datetime utcNow = srvNow - InpBrokerUTCOffset * 3600;

   MqlDateTime dt;
   TimeToStruct(utcNow, dt);
   int curMin = dt.hour * 60 + dt.min;

   // Reset daily spread stats at UTC midnight
   if(dt.day_of_year != gLastDay)
   {
      gLastDay   = dt.day_of_year;
      gSumSpread = 0.0;
      gCntSpread = 0;
      gMaxSpread = 0.0;
      gMinSpread = 1e9;
   }

   double bid   = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double ask   = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   double curSp = (point > 0.0 && ask > 0.0 && bid > 0.0) ? (ask - bid) / point : 0.0;

   if(recordTick && curSp >= 0.0 && ask > 0.0)
   {
      gSumSpread += curSp;
      gCntSpread++;
      if(curSp > gMaxSpread) gMaxSpread = curSp;
      if(curSp < gMinSpread) gMinSpread = curSp;
   }
   double avgSp = (gCntSpread > 0 ? gSumSpread / (double)gCntSpread : curSp);
   double minSp = (gMinSpread < 1e8 ? gMinSpread : curSp);

   // Standard UTC Session Windows
   bool inAsia   = IsInMinuteRange(curMin, 0 * 60, 9 * 60);    // 00:00 - 09:00 UTC
   bool inLondon = IsInMinuteRange(curMin, 7 * 60, 16 * 60);   // 07:00 - 16:00 UTC
   bool inNY     = IsInMinuteRange(curMin, 12 * 60, 21 * 60);  // 12:00 - 21:00 UTC
   bool inOverlap = (inLondon && inNY);

   int roStart = InpRolloverStartHour * 60 + InpRolloverStartMin;
   int roEnd   = InpRolloverEndHour * 60 + InpRolloverEndMin;
   bool inRollover = IsInMinuteRange(curMin, roStart, roEnd);
   bool highSpread = (curSp >= InpSpreadWarnPts);

   int rows = 9;
   int lineH = InpFontSize + 7;
   int panelW = 340 + (InpFontSize - 9) * 24;
   int panelH = rows * lineH + 16;
   color bdr  = (inRollover || highSpread) ? InpWarnColor : InpBorderColor;

   CreateOrUpdateRect(gPrefix + "BG", InpOffsetX, InpOffsetY, panelW, panelH, bdr);

   SetLine(0, panelW, panelH, StringFormat("SESSION & ROLLOVER MONITOR | %s", _Symbol), InpTitleColor);
   SetLine(1, panelW, panelH, StringFormat("UTC Time: %02d:%02d:%02d | Broker: %s", dt.hour, dt.min, dt.sec, TimeToString(srvNow, TIME_MINUTES)), InpTextColor);
   SetLine(2, panelW, panelH, StringFormat("Asia   (00-09 UTC): %s", inAsia   ? "OPEN" : "closed"), inAsia   ? InpActiveColor : InpTextColor);
   SetLine(3, panelW, panelH, StringFormat("London (07-16 UTC): %s", inLondon ? "OPEN" : "closed"), inLondon ? InpActiveColor : InpTextColor);
   SetLine(4, panelW, panelH, StringFormat("NewYork(12-21 UTC): %s%s", inNY ? "OPEN" : "closed", inOverlap ? " [LDN+NY OVERLAP]" : ""), inNY ? InpActiveColor : InpTextColor);
   SetLine(5, panelW, panelH, StringFormat("Rollover (%02d:%02d-%02d:%02d): %s",
           InpRolloverStartHour, InpRolloverStartMin, InpRolloverEndHour, InpRolloverEndMin,
           inRollover ? "CAUTION - ACTIVE!" : "CLEAR"), inRollover ? InpWarnColor : InpActiveColor);
   SetLine(6, panelW, panelH, "--------------------------------------------", InpBorderColor);
   SetLine(7, panelW, panelH, StringFormat("Live Spread: %4.0f pts %s", curSp, highSpread ? "[HIGH!]" : "[OK]"), highSpread ? InpWarnColor : InpActiveColor);
   SetLine(8, panelW, panelH, StringFormat("Day Min/Avg/Max: %.0f / %.0f / %.0f pts", minSp, avgSp, gMaxSpread), InpTextColor);
   ChartRedraw(0);
}

//+------------------------------------------------------------------+
int OnInit()
{
   EventSetTimer(1);
   UpdateMonitor(true);
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   EventKillTimer();
   ObjectsDeleteAll(0, gPrefix);
   ChartRedraw(0);
}

//+------------------------------------------------------------------+
void OnTimer()
{
   UpdateMonitor(false);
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
   UpdateMonitor(true);
   return(rates_total);
}
//+------------------------------------------------------------------+

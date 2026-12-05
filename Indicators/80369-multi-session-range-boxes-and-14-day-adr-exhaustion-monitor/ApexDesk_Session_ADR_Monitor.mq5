//+------------------------------------------------------------------+
//|                                   ApexDesk_Session_ADR_Monitor.mq5|
//|                               Copyright 2026, ApexDesk Quant     |
//|                             https://www.mql5.com/en/users/cmc233 |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, ApexDesk Quant"
#property link        "https://www.mql5.com/en/users/cmc233"
#property version     "1.00"
#property description "Zero-DLL Multi-Session High/Low Range Boxes (Asia/London/NY) & 14-Day ADR Exhaustion Monitor."
#property description "Plots intraday session range boxes directly from chart bars plus ADR Upper/Lower target levels."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

enum ENUM_HUD_CORNER
{
   HUD_TOP_LEFT     = CORNER_LEFT_UPPER,
   HUD_TOP_RIGHT    = CORNER_RIGHT_UPPER,
   HUD_BOTTOM_LEFT  = CORNER_LEFT_LOWER,
   HUD_BOTTOM_RIGHT = CORNER_RIGHT_LOWER
};

//--- Session & ADR Inputs
input int             InpAdrDays        = 14;             // ADR Lookback Period (Trading Days)
input int             InpLookbackDays   = 5;              // Session Boxes History (Days)
input int             InpAsiaStartHour  = 0;              // Asia Start Hour (Broker Server Time)
input int             InpAsiaEndHour    = 8;              // Asia End Hour (Broker Server Time)
input int             InpLondonStart    = 8;              // London Start Hour (Broker Server Time)
input int             InpLondonEnd      = 16;             // London End Hour (Broker Server Time)
input int             InpNyStart        = 14;             // New York Start Hour (Broker Server Time)
input int             InpNyEnd          = 22;             // New York End Hour (Broker Server Time)
input color           InpAsiaColor      = C'34,92,158';   // Asia Box Color
input color           InpLondonColor    = C'34,136,102';  // London Box Color
input color           InpNyColor        = C'176,128,44';  // New York Box Color
input bool            InpFillBoxes      = false;          // Fill Session Boxes (False = Clean Border)
input bool            InpShowAdrLines   = true;           // Draw Today ADR Upper/Lower Target Lines
input ENUM_HUD_CORNER InpCorner         = HUD_TOP_LEFT;   // HUD Corner
input int             InpOffsetX        = 16;             // Horizontal Offset (px)
input int             InpOffsetY        = 28;             // Vertical Offset (px)

//--- Globals
string g_prefix   = "ADQ_SESADR_";
double g_dpiScale = 1.0;

//+------------------------------------------------------------------+
//| Calculate Average Daily Range over completed daily bars          |
//+------------------------------------------------------------------+
double CalcADR(const int days, double &todayRangeOut, double &todayHighOut, double &todayLowOut)
{
   MqlRates d[];
   ArraySetAsSeries(d, true);
   int copied = CopyRates(_Symbol, PERIOD_D1, 0, days + 2, d);
   if(copied < 2)
   {
      todayRangeOut = 0.0;
      todayHighOut  = 0.0;
      todayLowOut   = 0.0;
      return 0.0;
   }

   todayHighOut  = d[0].high;
   todayLowOut   = d[0].low;
   todayRangeOut = MathMax(0.0, d[0].high - d[0].low);

   double sum = 0.0;
   int    cnt = 0;
   for(int i = 1; i < copied && cnt < days; i++)
   {
      double r = d[i].high - d[i].low;
      if(r > 0.0)
      {
         sum += r;
         cnt++;
      }
   }
   return (cnt > 0) ? (sum / cnt) : 0.0;
}

//+------------------------------------------------------------------+
//| Helper: Draw one session range rectangle                         |
//+------------------------------------------------------------------+
void DrawSessionBox(const string name, const datetime t1, const datetime t2,
                    const double hi, const double lo, const color col)
{
   if(t1 >= t2 || hi <= lo)
      return;
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_RECTANGLE, 0, t1, hi, t2, lo);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   }
   else
   {
      ObjectMove(0, name, 0, t1, hi);
      ObjectMove(0, name, 1, t2, lo);
   }
   ObjectSetInteger(0, name, OBJPROP_COLOR, col);
   ObjectSetInteger(0, name, OBJPROP_FILL, InpFillBoxes);
   ObjectSetInteger(0, name, OBJPROP_BACK, true);
   ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_SOLID);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, InpFillBoxes ? 1 : 2);
}

//+------------------------------------------------------------------+
//| Helper: Draw ADR Horizontal Target Line                          |
//+------------------------------------------------------------------+
void DrawAdrLine(const string name, const double price, const color col)
{
   if(price <= 0.0) return;
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_HLINE, 0, 0, price);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   }
   else
   {
      ObjectSetDouble(0, name, OBJPROP_PRICE, price);
   }
   ObjectSetInteger(0, name, OBJPROP_COLOR, col);
   ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_DOT);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
}

//+------------------------------------------------------------------+
//| Build session boxes directly from OnCalculate chart bars         |
//+------------------------------------------------------------------+
void DrawSessionBoxesFromBars(const int rates_total,
                              const datetime &time[],
                              const double &high[],
                              const double &low[])
{
   if(_Period >= PERIOD_D1 || rates_total <= 0)
      return;

   string sNames[3] = {"ASIA", "LDN", "NY"};
   int    sStart[3] = {InpAsiaStartHour, InpLondonStart, InpNyStart};
   int    sEnd[3]   = {InpAsiaEndHour,   InpLondonEnd,   InpNyEnd};
   color  sCol[3]   = {InpAsiaColor,     InpLondonColor, InpNyColor};

   // Collect up to InpLookbackDays distinct day keys scanning backward from newest bar
   datetime dayStarts[];
   ArrayResize(dayStarts, 0);
   for(int i = rates_total - 1; i >= 0 && ArraySize(dayStarts) < InpLookbackDays; i--)
   {
      datetime d0 = (datetime)(time[i] - (time[i] % 86400));
      int nDays = ArraySize(dayStarts);
      if(nDays == 0 || dayStarts[nDays - 1] != d0)
      {
         ArrayResize(dayStarts, nDays + 1);
         dayStarts[nDays] = d0;
      }
   }

   int totalDays = ArraySize(dayStarts);
   if(totalDays == 0) return;
   datetime oldestDay = dayStarts[totalDays - 1];

   // Compute high/low/start/end per (dayIdx, session)
   double   boxHi[30][3];
   double   boxLo[30][3];
   datetime boxT1[30][3];
   datetime boxT2[30][3];
   int      maxD = MathMin(totalDays, 30);

   for(int d = 0; d < maxD; d++)
      for(int s = 0; s < 3; s++)
      {
         boxHi[d][s] = -DBL_MAX;
         boxLo[d][s] =  DBL_MAX;
         boxT1[d][s] = 0;
         boxT2[d][s] = 0;
      }

   for(int i = rates_total - 1; i >= 0; i--)
   {
      if(time[i] < oldestDay)
         break;
      datetime d0 = (datetime)(time[i] - (time[i] % 86400));
      int dIdx = -1;
      for(int d = 0; d < maxD; d++)
      {
         if(dayStarts[d] == d0) { dIdx = d; break; }
      }
      if(dIdx < 0) continue;

      int hour = (int)((time[i] % 86400) / 3600);
      for(int s = 0; s < 3; s++)
      {
         if(hour >= sStart[s] && hour < sEnd[s])
         {
            if(high[i] > boxHi[dIdx][s]) boxHi[dIdx][s] = high[i];
            if(low[i]  < boxLo[dIdx][s]) boxLo[dIdx][s] = low[i];
            if(boxT1[dIdx][s] == 0 || time[i] < boxT1[dIdx][s]) boxT1[dIdx][s] = time[i];
            if(time[i] > boxT2[dIdx][s]) boxT2[dIdx][s] = time[i];
         }
      }
   }

   int barSec = PeriodSeconds(_Period);
   for(int d = 0; d < maxD; d++)
   {
      for(int s = 0; s < 3; s++)
      {
         if(boxT1[d][s] > 0 && boxHi[d][s] > boxLo[d][s])
         {
            datetime tEnd = boxT2[d][s] + barSec;
            string objName = StringFormat("%sBOX_%s_%d", g_prefix, sNames[s], d);
            DrawSessionBox(objName, boxT1[d][s], tEnd, boxHi[d][s], boxLo[d][s], sCol[s]);
         }
      }
   }
}

//+------------------------------------------------------------------+
//| Helper: Rectangle & Text Labels                                  |
//+------------------------------------------------------------------+
void SetRect(const string name, const int x, const int y, const int w, const int h,
             const color bg, const color border)
{
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   }
   ObjectSetInteger(0, name, OBJPROP_CORNER, (ENUM_BASE_CORNER)InpCorner);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, bg);
   ObjectSetInteger(0, name, OBJPROP_COLOR, border);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
}

void SetLabel(const string name, const int x, const int y, const string text,
              const int fontSize, const color col)
{
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   }
   ENUM_ANCHOR_POINT anchor = ANCHOR_LEFT_UPPER;
   if(InpCorner == HUD_TOP_RIGHT)    anchor = ANCHOR_RIGHT_UPPER;
   if(InpCorner == HUD_BOTTOM_LEFT)  anchor = ANCHOR_LEFT_LOWER;
   if(InpCorner == HUD_BOTTOM_RIGHT) anchor = ANCHOR_RIGHT_LOWER;

   ObjectSetInteger(0, name, OBJPROP_CORNER, (ENUM_BASE_CORNER)InpCorner);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, fontSize);
   ObjectSetInteger(0, name, OBJPROP_COLOR, col);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
}

string GetActiveSessionLabel()
{
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   int h = dt.hour;
   bool inAsia = (h >= InpAsiaStartHour && h < InpAsiaEndHour);
   bool inLdn  = (h >= InpLondonStart   && h < InpLondonEnd);
   bool inNy   = (h >= InpNyStart       && h < InpNyEnd);

   if(inLdn && inNy) return "LONDON + NY OVERLAP";
   if(inLdn)         return "LONDON SESSION";
   if(inNy)          return "NEW YORK SESSION";
   if(inAsia)        return "ASIA SESSION";
   return "OFF-PEAK / ROLLOVER";
}

//+------------------------------------------------------------------+
//| Update HUD Panel & ADR Target Lines                              |
//+------------------------------------------------------------------+
void UpdateHUD()
{
   double todayRange = 0.0, todayHi = 0.0, todayLo = 0.0;
   double adr = CalcADR(InpAdrDays, todayRange, todayHi, todayLo);
   double pt  = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   int    dig = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   if(pt <= 0.0) return;

   double adrPts   = adr / pt;
   double todayPts = todayRange / pt;
   double usedPct  = (adr > 0.0) ? (todayRange / adr) * 100.0 : 0.0;
   double remPts   = MathMax(0.0, adrPts - todayPts);

   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double adrHighTarget = todayLo + adr;
   double adrLowTarget  = todayHi - adr;

   if(InpShowAdrLines && adr > 0.0)
   {
      DrawAdrLine(g_prefix + "ADR_HI", adrHighTarget, C'52,211,153');
      DrawAdrLine(g_prefix + "ADR_LO", adrLowTarget,  C'248,113,113');
   }

   int panelW = (int)MathRound(344 * g_dpiScale);
   int panelH = (int)MathRound(190 * g_dpiScale);
   int padX   = (int)MathRound(12 * g_dpiScale);
   int rowH   = (int)MathRound(22 * g_dpiScale);
   int x0     = InpOffsetX;
   int y0     = InpOffsetY;

   bool rightAligned  = (InpCorner == HUD_TOP_RIGHT || InpCorner == HUD_BOTTOM_RIGHT);
   bool bottomAligned = (InpCorner == HUD_BOTTOM_LEFT || InpCorner == HUD_BOTTOM_RIGHT);

   int rectX = rightAligned  ? (x0 + panelW) : x0;
   int rectY = bottomAligned ? (y0 + panelH) : y0;
   SetRect(g_prefix + "BG", rectX, rectY, panelW, panelH, C'14,18,28', C'212,175,55');

   color pctCol = (usedPct >= 95.0) ? C'248,113,113' : ((usedPct >= 75.0) ? C'242,217,150' : C'52,211,153');

   string lines[7];
   color  cols[7];
   lines[0] = StringFormat("SESSION & ADR(%d) MONITOR | %s", InpAdrDays, _Symbol);
   cols[0]  = C'212,175,55';

   lines[1] = StringFormat("Active Window : %s", GetActiveSessionLabel());
   cols[1]  = C'56,189,248';

   lines[2] = StringFormat("ADR(%d) Avg   : %.0f pts (%s)", InpAdrDays, adrPts, DoubleToString(adr, dig));
   cols[2]  = C'238,242,248';

   lines[3] = StringFormat("Today Range   : %.0f pts  [%.1f%% Used]", todayPts, usedPct);
   cols[3]  = pctCol;

   lines[4] = StringFormat("ADR Remaining : %.0f pts  | Bid: %s", remPts, DoubleToString(bid, dig));
   cols[4]  = C'180,192,212';

   lines[5] = StringFormat("ADR Upper/Low : %s / %s", DoubleToString(adrHighTarget, dig), DoubleToString(adrLowTarget, dig));
   cols[5]  = C'156,168,188';

   lines[6] = "Boxes: Blue=Asia | Green=London | Gold=NY";
   cols[6]  = C'130,145,170';

   int tx = x0 + padX;
   for(int i = 0; i < 7; i++)
   {
      int ly = bottomAligned
               ? (y0 + panelH - (int)MathRound(14 * g_dpiScale) - i * rowH)
               : (y0 + (int)MathRound(12 * g_dpiScale) + i * rowH);
      SetLabel(g_prefix + "L" + IntegerToString(i), tx, ly, lines[i], (i == 0 ? 9 : 8), cols[i]);
   }
   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| Indicator initialization                                         |
//+------------------------------------------------------------------+
int OnInit()
{
   if(InpAdrDays < 1 || InpLookbackDays < 1)
      return INIT_PARAMETERS_INCORRECT;

   int dpi = (int)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   if(dpi > 0) g_dpiScale = MathMax(1.0, MathMin(2.0, (double)dpi / 96.0));

   EventSetTimer(2);
   UpdateHUD();
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   EventKillTimer();
   ObjectsDeleteAll(0, g_prefix);
   ChartRedraw(0);
}

void OnTimer()
{
   UpdateHUD();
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
   ArraySetAsSeries(time, false);
   ArraySetAsSeries(high, false);
   ArraySetAsSeries(low,  false);
   DrawSessionBoxesFromBars(rates_total, time, high, low);
   UpdateHUD();
   return rates_total;
}
//+------------------------------------------------------------------+

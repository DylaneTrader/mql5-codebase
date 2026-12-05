//+------------------------------------------------------------------+
//|                                     ApexDesk_Spread_Swap_Audit.mq5|
//|                               Copyright 2026, ApexDesk Quant     |
//|                             https://www.mql5.com/en/users/cmc233 |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, ApexDesk Quant"
#property link        "https://www.mql5.com/en/users/cmc233"
#property version     "1.00"
#property description "Zero-DLL Tick-Only Spread Telemetry (Min/Avg/Max), Swap Mode Decoder & 1.0-Lot Execution Cost Audit."
#property description "Samples spread strictly on genuine ticks, decodes broker swap units, and computes true spread cost + margin."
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

//--- Inputs
input double          InpCommissionPerLot = 0.0;           // Round-Turn ECN Commission per 1.0 Lot (Acct Ccy)
input int             InpAtrPeriod        = 14;            // ATR Period for Spread/ATR% Ratio
input ENUM_HUD_CORNER InpCorner           = HUD_TOP_LEFT;  // HUD Corner
input int             InpOffsetX          = 16;            // Horizontal Offset (px)
input int             InpOffsetY          = 28;            // Vertical Offset (px)

//--- Globals
string   g_prefix       = "ADQ_SPREAD_";
double   g_dpiScale     = 1.0;
int      g_atrHandle    = INVALID_HANDLE;
long     g_minSpread    = LONG_MAX;
long     g_maxSpread    = 0;
double   g_sumSpread    = 0.0;
long     g_tickCount    = 0;
int      g_lastDayOfYr  = -1;

//+------------------------------------------------------------------+
//| Decode ENUM_SYMBOL_SWAP_MODE into readable string                |
//+------------------------------------------------------------------+
string DecodeSwapMode(const ENUM_SYMBOL_SWAP_MODE mode)
{
   switch(mode)
   {
      case SYMBOL_SWAP_MODE_DISABLED:         return "Disabled";
      case SYMBOL_SWAP_MODE_POINTS:           return "Points";
      case SYMBOL_SWAP_MODE_CURRENCY_SYMBOL:  return "Base Ccy";
      case SYMBOL_SWAP_MODE_CURRENCY_MARGIN:  return "Margin Ccy";
      case SYMBOL_SWAP_MODE_CURRENCY_DEPOSIT: return "Deposit Ccy";
      case SYMBOL_SWAP_MODE_INTEREST_CURRENT: return "% Current";
      case SYMBOL_SWAP_MODE_INTEREST_OPEN:    return "% Open";
      case SYMBOL_SWAP_MODE_REOPEN_CURRENT:   return "Reopen Cur";
      case SYMBOL_SWAP_MODE_REOPEN_BID:       return "Reopen Bid";
      default:                                return "Custom";
   }
}

//+------------------------------------------------------------------+
//| Decode Day-of-Week for Triple Swap Rollover                      |
//+------------------------------------------------------------------+
string DayName(const int dow)
{
   switch(dow)
   {
      case 0: return "Sun";
      case 1: return "Mon";
      case 2: return "Tue";
      case 3: return "Wed";
      case 4: return "Thu";
      case 5: return "Fri";
      case 6: return "Sat";
      default: return "N/A";
   }
}

//+------------------------------------------------------------------+
//| Record spread sample strictly on live tick                       |
//+------------------------------------------------------------------+
void RecordTickSpread()
{
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   if(g_lastDayOfYr != dt.day_of_year)
   {
      g_lastDayOfYr = dt.day_of_year;
      g_minSpread   = LONG_MAX;
      g_maxSpread   = 0;
      g_sumSpread   = 0.0;
      g_tickCount   = 0;
   }

   long sp = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   if(sp < 0) return;
   if(sp < g_minSpread) g_minSpread = sp;
   if(sp > g_maxSpread) g_maxSpread = sp;
   g_sumSpread += (double)sp;
   g_tickCount++;
}

//+------------------------------------------------------------------+
//| Helper: Rectangle & Label                                        |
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

//+------------------------------------------------------------------+
//| Render HUD                                                       |
//+------------------------------------------------------------------+
void UpdateHUD()
{
   long   sp         = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   double pt         = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   double tickSize   = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double tickVal    = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double swapLong   = SymbolInfoDouble(_Symbol, SYMBOL_SWAP_LONG);
   double swapShort  = SymbolInfoDouble(_Symbol, SYMBOL_SWAP_SHORT);
   long   stopsLvl   = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL);
   long   freezeLvl  = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_FREEZE_LEVEL);
   int    swap3Day   = (int)SymbolInfoInteger(_Symbol, SYMBOL_SWAP_ROLLOVER3DAYS);
   ENUM_SYMBOL_SWAP_MODE swapMode = (ENUM_SYMBOL_SWAP_MODE)SymbolInfoInteger(_Symbol, SYMBOL_SWAP_MODE);
   string acctCcy    = AccountInfoString(ACCOUNT_CURRENCY);

   double spreadCost1Lot = 0.0;
   if(tickSize > 0.0 && tickVal > 0.0 && pt > 0.0)
      spreadCost1Lot = ((sp * pt) / tickSize) * tickVal;
   double allInCost = spreadCost1Lot + MathMax(0.0, InpCommissionPerLot);

   double margin1Lot = 0.0;
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   if(ask > 0.0)
   {
      if(!OrderCalcMargin(ORDER_TYPE_BUY, _Symbol, 1.0, ask, margin1Lot))
         margin1Lot = 0.0;
   }
   if(margin1Lot <= 0.0)
   {
      double initM = SymbolInfoDouble(_Symbol, SYMBOL_MARGIN_INITIAL);
      if(initM > 0.0)
         margin1Lot = initM;
      else
      {
         double cSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_CONTRACT_SIZE);
         long   lev   = AccountInfoInteger(ACCOUNT_LEVERAGE);
         if(cSize > 0.0 && ask > 0.0 && lev > 0)
            margin1Lot = (cSize * ask) / (double)lev;
      }
   }

   double atrBuf[1];
   double spAtrPct = 0.0;
   if(g_atrHandle != INVALID_HANDLE && CopyBuffer(g_atrHandle, 0, 0, 1, atrBuf) > 0 && atrBuf[0] > 0.0 && pt > 0.0)
      spAtrPct = ((sp * pt) / atrBuf[0]) * 100.0;

   long   minSp = (g_tickCount > 0) ? g_minSpread : sp;
   long   maxSp = (g_tickCount > 0) ? g_maxSpread : sp;
   double avgSp = (g_tickCount > 0) ? (g_sumSpread / (double)g_tickCount) : (double)sp;

   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   bool is3xToday = (dt.day_of_week == swap3Day);

   int panelW = (int)MathRound(356 * g_dpiScale);
   int panelH = (int)MathRound(212 * g_dpiScale);
   int padX   = (int)MathRound(12 * g_dpiScale);
   int rowH   = (int)MathRound(22 * g_dpiScale);
   int x0     = InpOffsetX;
   int y0     = InpOffsetY;

   bool rightAligned  = (InpCorner == HUD_TOP_RIGHT || InpCorner == HUD_BOTTOM_RIGHT);
   bool bottomAligned = (InpCorner == HUD_BOTTOM_LEFT || InpCorner == HUD_BOTTOM_RIGHT);

   int rectX = rightAligned  ? (x0 + panelW) : x0;
   int rectY = bottomAligned ? (y0 + panelH) : y0;
   SetRect(g_prefix + "BG", rectX, rectY, panelW, panelH, C'14,18,28', C'212,175,55');

   string lines[8];
   color  cols[8];

   lines[0] = StringFormat("EXECUTION COST AUDIT | %s", _Symbol);
   cols[0]  = C'212,175,55';

   lines[1] = StringFormat("Live Spread  : %d pts  (%.1f%% of ATR%d)", (int)sp, spAtrPct, InpAtrPeriod);
   cols[1]  = (spAtrPct > 15.0) ? C'248,113,113' : C'52,211,153';

   lines[2] = StringFormat("Tick Min/A/M : %d / %.1f / %d pts (%d tks)", (int)minSp, avgSp, (int)maxSp, (int)g_tickCount);
   cols[2]  = C'238,242,248';

   lines[3] = StringFormat("All-In 1 Lot : %.2f %s (Spd %.2f + Com %.2f)", allInCost, acctCcy, spreadCost1Lot, InpCommissionPerLot);
   cols[3]  = C'242,217,150';

   lines[4] = StringFormat("Margin 1 Lot : %.2f %s", margin1Lot, acctCcy);
   cols[4]  = C'56,189,248';

   lines[5] = StringFormat("Swap L / S   : %.2f / %.2f [%s]", swapLong, swapShort, DecodeSwapMode(swapMode));
   cols[5]  = C'180,192,212';

   lines[6] = StringFormat("3x Swap Day  : %s%s", DayName(swap3Day), (is3xToday ? "  [TODAY 3x!]" : ""));
   cols[6]  = is3xToday ? C'248,113,113' : C'156,168,188';

   lines[7] = StringFormat("Stops / Frz  : %d / %d pts | Zero-DLL", (int)stopsLvl, (int)freezeLvl);
   cols[7]  = C'130,145,170';

   int tx = x0 + padX;
   for(int i = 0; i < 8; i++)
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
   if(InpAtrPeriod < 1)
      return INIT_PARAMETERS_INCORRECT;

   int dpi = (int)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   if(dpi > 0) g_dpiScale = MathMax(1.0, MathMin(2.0, (double)dpi / 96.0));

   g_atrHandle = iATR(_Symbol, _Period, InpAtrPeriod);
   if(g_atrHandle == INVALID_HANDLE)
      return INIT_FAILED;

   EventSetTimer(2);
   UpdateHUD();
   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Indicator deinitialization                                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   EventKillTimer();
   if(g_atrHandle != INVALID_HANDLE)
      IndicatorRelease(g_atrHandle);
   ObjectsDeleteAll(0, g_prefix);
   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| Timer refresh                                                    |
//+------------------------------------------------------------------+
void OnTimer()
{
   UpdateHUD();
}

//+------------------------------------------------------------------+
//| Tick-only spread recording + HUD update                          |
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
   if(prev_calculated > 0)
      RecordTickSpread();
   UpdateHUD();
   return rates_total;
}
//+------------------------------------------------------------------+

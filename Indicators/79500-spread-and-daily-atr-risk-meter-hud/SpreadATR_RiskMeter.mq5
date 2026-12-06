//+------------------------------------------------------------------+
//|                                          SpreadATR_RiskMeter.mq5 |
//|                               Copyright 2026, Van Thanh Nguyen   |
//|                          https://www.mql5.com/en/users/thanhnvkc |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Van Thanh Nguyen"
#property link        "https://www.mql5.com/en/users/thanhnvkc"
#property version     "1.00"
#property description "Compact on-chart HUD displaying live Spread, Daily ATR(14) range usage,"
#property description "broker Stops/Freeze levels, and 1R reference position sizing."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//--- Input parameters
input double           InpRiskPercent      = 1.0;               // Account Risk Percent (%)
input int              InpATRPeriod        = 14;                // Daily ATR Period
input double           InpStopATRMult      = 0.50;              // Reference Stop Distance (x Daily ATR)
input int              InpWarnSpreadPoints = 30;                // Elevated Spread Warning Threshold (Points)
input ENUM_BASE_CORNER InpPositionCorner   = CORNER_LEFT_UPPER; // HUD Anchor Corner
input int              InpOffsetX          = 16;                // Horizontal Margin (px)
input int              InpOffsetY          = 36;                // Vertical Margin (px)

//--- Visual layout constants
#define SARM_PREFIX       "SARM_"
#define SARM_PANEL_WIDTH  290
#define SARM_PANEL_HEIGHT 148
#define SARM_ROW_COUNT    5

//--- Global state
int      g_atrHandle = INVALID_HANDLE;
MqlRates g_d1Rates[];

//+------------------------------------------------------------------+
//| Compute top-left pixel anchor from chosen chart corner           |
//+------------------------------------------------------------------+
void ComputeCardOrigin(int &baseX, int &baseY)
{
   int chartW = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
   int chartH = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);
   int padX   = MathMax(4, InpOffsetX);
   int padY   = MathMax(4, InpOffsetY);

   switch(InpPositionCorner)
   {
      case CORNER_RIGHT_UPPER:
         baseX = MathMax(4, chartW - SARM_PANEL_WIDTH - padX);
         baseY = padY;
         break;
      case CORNER_LEFT_LOWER:
         baseX = padX;
         baseY = MathMax(4, chartH - SARM_PANEL_HEIGHT - padY);
         break;
      case CORNER_RIGHT_LOWER:
         baseX = MathMax(4, chartW - SARM_PANEL_WIDTH - padX);
         baseY = MathMax(4, chartH - SARM_PANEL_HEIGHT - padY);
         break;
      case CORNER_LEFT_UPPER:
      default:
         baseX = padX;
         baseY = padY;
         break;
   }
}

//+------------------------------------------------------------------+
//| Create or update the HUD card background                         |
//+------------------------------------------------------------------+
void UpsertCardBackground(const int baseX, const int baseY)
{
   string bgName = SARM_PREFIX + "BG";
   if(ObjectFind(0, bgName) < 0)
   {
      ObjectCreate(0, bgName, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, bgName, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, bgName, OBJPROP_BACK, false);
      ObjectSetInteger(0, bgName, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, bgName, OBJPROP_HIDDEN, true);
   }
   ObjectSetInteger(0, bgName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(0, bgName, OBJPROP_XDISTANCE, baseX);
   ObjectSetInteger(0, bgName, OBJPROP_YDISTANCE, baseY);
   ObjectSetInteger(0, bgName, OBJPROP_XSIZE, SARM_PANEL_WIDTH);
   ObjectSetInteger(0, bgName, OBJPROP_YSIZE, SARM_PANEL_HEIGHT);
   ObjectSetInteger(0, bgName, OBJPROP_BGCOLOR, C'20,24,33');
   ObjectSetInteger(0, bgName, OBJPROP_COLOR, C'70,84,108');
}

//+------------------------------------------------------------------+
//| Create or update a single monospace text row inside the HUD      |
//+------------------------------------------------------------------+
void UpsertRowLabel(const int rowIdx,
                    const int x,
                    const int y,
                    const string text,
                    const color textColor,
                    const int fontSize)
{
   string objName = SARM_PREFIX + "ROW_" + IntegerToString(rowIdx);
   if(ObjectFind(0, objName) < 0)
   {
      ObjectCreate(0, objName, OBJ_LABEL, 0, 0, 0);
      ObjectSetString(0, objName, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, objName, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, objName, OBJPROP_BACK, false);
      ObjectSetInteger(0, objName, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, objName, OBJPROP_HIDDEN, true);
   }
   ObjectSetInteger(0, objName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(0, objName, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, objName, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, objName, OBJPROP_FONTSIZE, fontSize);
   ObjectSetInteger(0, objName, OBJPROP_COLOR, textColor);
   ObjectSetString(0, objName, OBJPROP_TEXT, text);
}

//+------------------------------------------------------------------+
//| Normalize lot volume strictly to broker min, max, and step       |
//+------------------------------------------------------------------+
double NormalizeVolumeToStep(const double rawLot)
{
   double volMin  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double volMax  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   double volStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);

   if(volMin <= 0.0)  volMin  = 0.01;
   if(volMax < volMin) volMax = volMin;
   if(volStep <= 0.0) volStep = 0.01;

   double clamped = MathMax(volMin, MathMin(volMax, rawLot));
   double steps   = MathFloor((clamped + 1e-9) / volStep);
   double normed  = steps * volStep;
   if(normed < volMin)
      normed = volMin;

   int lotDigits = 2;
   if(volStep >= 1.0 - 1e-9)       lotDigits = 0;
   else if(volStep >= 0.1 - 1e-9)  lotDigits = 1;
   else if(volStep >= 0.01 - 1e-9) lotDigits = 2;
   else                            lotDigits = 3;

   return NormalizeDouble(normed, lotDigits);
}

//+------------------------------------------------------------------+
//| Determine appropriate decimal places for volume formatting       |
//+------------------------------------------------------------------+
int GetVolumeDisplayDigits()
{
   double volStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   if(volStep >= 1.0 - 1e-9)       return 0;
   if(volStep >= 0.1 - 1e-9)       return 1;
   if(volStep >= 0.01 - 1e-9)      return 2;
   return 3;
}

//+------------------------------------------------------------------+
//| Calculate 1R lot size using OrderCalcProfit with tick fallback   |
//+------------------------------------------------------------------+
double CalculateReferenceLot(const double riskMoney, const double stopDistPrice)
{
   double volMin = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   if(volMin <= 0.0) volMin = 0.01;
   if(riskMoney <= 0.0 || stopDistPrice <= 0.0)
      return volMin;

   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double lossPerLot = 0.0;

   // Primary calculation using broker profit engine (handles cross-currency conversion)
   if(ask > stopDistPrice)
   {
      double profitVal = 0.0;
      if(OrderCalcProfit(ORDER_TYPE_BUY, _Symbol, 1.0, ask, ask - stopDistPrice, profitVal))
         lossPerLot = MathAbs(profitVal);
   }

   // Fallback calculation via tick size and tick value
   if(lossPerLot <= 0.0)
   {
      double tickSize  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
      double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE_LOSS);
      if(tickValue <= 0.0)
         tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);

      if(tickSize > 0.0 && tickValue > 0.0)
         lossPerLot = (stopDistPrice / tickSize) * tickValue;
   }

   if(lossPerLot <= 0.0)
      return volMin;

   return NormalizeVolumeToStep(riskMoney / lossPerLot);
}

//+------------------------------------------------------------------+
//| Refresh all HUD metrics and redraw chart                         |
//+------------------------------------------------------------------+
void UpdateHudDisplay()
{
   int baseX = 0, baseY = 0;
   ComputeCardOrigin(baseX, baseY);
   UpsertCardBackground(baseX, baseY);

   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   if(point <= 0.0) point = 0.00001;
   int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);

   // Row 1: Spread & Pip conversion
   int spreadPts = (int)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   double pipFactor = (digits == 3 || digits == 5) ? 10.0 : 1.0;
   double spreadPips = (double)spreadPts / pipFactor;
   bool isHighSpread = (spreadPts >= MathMax(1, InpWarnSpreadPoints));
   string spreadTag = isHighSpread ? "HIGH" : "OK";
   color spreadColor = isHighSpread ? C'255,166,77' : C'94,234,154';

   string row1 = "SPREAD & ATR RISK METER";
   string row2 = StringFormat("Spread: %d pts (%.1f pips) [%s]", spreadPts, spreadPips, spreadTag);

   // Row 3: Daily ATR(14) & Today Range Usage %
   double d1Atr = 0.0;
   double atrBuf[1];
   if(g_atrHandle != INVALID_HANDLE && CopyBuffer(g_atrHandle, 0, 1, 1, atrBuf) == 1)
      d1Atr = atrBuf[0];

   // Fallback to current forming D1 ATR bar if previous closed bar is unavailable
   if(d1Atr <= 0.0 && g_atrHandle != INVALID_HANDLE && CopyBuffer(g_atrHandle, 0, 0, 1, atrBuf) == 1)
      d1Atr = atrBuf[0];

   double todayRange = 0.0;
   if(CopyRates(_Symbol, PERIOD_D1, 0, 1, g_d1Rates) == 1)
      todayRange = MathMax(0.0, g_d1Rates[0].high - g_d1Rates[0].low);

   int atrPts = (d1Atr > 0.0) ? (int)MathRound(d1Atr / point) : 0;
   double todayPct = (d1Atr > 0.0) ? (todayRange / d1Atr) * 100.0 : 0.0;
   string row3 = StringFormat("D1 ATR(%d): %d pts | Today: %.0f%%", MathMax(1, InpATRPeriod), atrPts, todayPct);
   color atrColor = (todayPct >= 100.0) ? C'255,196,87' : C'215,224,238';

   // Row 4: Broker StopsLevel & FreezeLevel
   int stopsLvl  = (int)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL);
   int freezeLvl = (int)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_FREEZE_LEVEL);
   string row4 = StringFormat("StopsLvl: %d pts | Freeze: %d pts", stopsLvl, freezeLvl);

   // Row 5: 1R Reference Position Size
   double balance   = AccountInfoDouble(ACCOUNT_BALANCE);
   double riskPct   = MathMax(0.01, MathMin(25.0, InpRiskPercent));
   double riskMoney = balance * (riskPct / 100.0);
   double mult      = MathMax(0.05, InpStopATRMult);
   double stopDist  = (d1Atr > 0.0) ? (d1Atr * mult) : (MathMax(100, stopsLvl * 2) * point);
   int    stopPts   = (int)MathMax(1, MathRound(stopDist / point));
   double refLot    = CalculateReferenceLot(riskMoney, stopDist);
   string currency  = AccountInfoString(ACCOUNT_CURRENCY);
   int    lotDigits = GetVolumeDisplayDigits();

   string row5 = StringFormat("1R (%.1f%% = %.0f %s) @ %dpt: %s lot",
                              riskPct, riskMoney, currency, stopPts, DoubleToString(refLot, lotDigits));

   int textX = baseX + 12;
   int textY = baseY + 12;
   int rowH  = 25;

   UpsertRowLabel(0, textX, textY + rowH * 0, row1, C'125,211,252', 9);
   UpsertRowLabel(1, textX, textY + rowH * 1, row2, spreadColor, 9);
   UpsertRowLabel(2, textX, textY + rowH * 2, row3, atrColor, 9);
   UpsertRowLabel(3, textX, textY + rowH * 3, row4, C'200,210,224', 9);
   UpsertRowLabel(4, textX, textY + rowH * 4, row5, C'250,204,21', 9);

   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
   ArraySetAsSeries(g_d1Rates, true);
   g_atrHandle = iATR(_Symbol, PERIOD_D1, MathMax(1, InpATRPeriod));
   if(g_atrHandle == INVALID_HANDLE)
   {
      PrintFormat("[SpreadATR_RiskMeter] Failed to create D1 ATR handle (err=%d).", GetLastError());
      return(INIT_FAILED);
   }

   EventSetTimer(1);
   UpdateHudDisplay();
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   EventKillTimer();
   if(g_atrHandle != INVALID_HANDLE)
   {
      IndicatorRelease(g_atrHandle);
      g_atrHandle = INVALID_HANDLE;
   }
   ObjectsDeleteAll(0, SARM_PREFIX);
   ChartRedraw(0);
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
   if(rates_total <= 0)
      return(0);

   UpdateHudDisplay();
   return(rates_total);
}

//+------------------------------------------------------------------+
//| Timer handler keeps HUD metrics responsive during quiet sessions |
//+------------------------------------------------------------------+
void OnTimer()
{
   UpdateHudDisplay();
}

//+------------------------------------------------------------------+
//| Chart event handler re-anchors HUD on window resize              |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
{
   if(id == CHARTEVENT_CHART_CHANGE)
      UpdateHudDisplay();
}
//+------------------------------------------------------------------+

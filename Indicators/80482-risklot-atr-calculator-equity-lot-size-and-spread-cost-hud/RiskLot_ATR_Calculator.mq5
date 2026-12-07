//+------------------------------------------------------------------+
//|                                       RiskLot_ATR_Calculator.mq5 |
//|                                     Copyright 2026, Sathit M.    |
//|                    Universal Position Sizing & Spread Cost HUD   |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Sathit Manichot"
#property version     "1.00"
#property description "Universal equity-percentage position size calculator using live ATR or fixed points SL."
#property description "Displays exact lots across 3 risk tiers, live spread cost in points and account currency, and required margin."
#property description "Works across Forex, Gold (XAUUSD), Indices, Crypto, and Standard Cent accounts."

#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input group "=== Risk & Stop Loss Settings ==="
input double           InpRiskPct1    = 0.50;               // Risk Tier 1 (% of Equity)
input double           InpRiskPct2    = 1.00;               // Risk Tier 2 (% of Equity)
input double           InpRiskPct3    = 2.00;               // Risk Tier 3 (% of Equity)
input bool             InpUseATR_SL   = true;               // Use ATR for Stop Loss distance
input int              InpATRPeriod   = 14;                 // ATR Period
input double           InpATRMult     = 2.0;                // ATR Multiplier for SL
input int              InpFixedSLPts  = 300;                // Fixed SL (points, if UseATR_SL=false)
input bool             InpUseBalance  = false;              // Base sizing on Balance instead of Equity

input group "=== Display Settings ==="
input ENUM_BASE_CORNER InpCorner      = CORNER_LEFT_UPPER;  // Panel Corner
input int              InpOffsetX     = 14;                 // Horizontal Offset (px)
input int              InpOffsetY     = 28;                 // Vertical Offset (px)
input int              InpFontSize    = 9;                  // Font Size
input color            InpBgColor     = C'18,22,28';        // Panel Background
input color            InpBorderColor = C'58,72,92';        // Panel Border
input color            InpTitleColor  = C'240,196,80';      // Header Text Color
input color            InpTextColor   = C'226,232,240';     // Normal Text Color
input color            InpAccentColor = C'74,222,128';      // Highlight / Lot Color
input color            InpWarnColor   = C'248,113,113';     // High Spread Warning Color
input double           InpWarnSpreadATRPct = 15.0;          // Warn if Spread > % of SL distance

string gPrefix   = "RLATC_";
int    gAtrHandle = INVALID_HANDLE;

//+------------------------------------------------------------------+
double NormalizeLot(const double rawLot)
{
   double minLot  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double maxLot  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   double lotStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   if(lotStep <= 0.0) lotStep = 0.01;
   if(rawLot < minLot) return 0.0;
   double steps = MathFloor((rawLot + 1e-12) / lotStep);
   double lot   = steps * lotStep;
   if(lot > maxLot) lot = maxLot;
   int lotDigits = (int)MathMax(0, MathRound(-MathLog10(lotStep)));
   return NormalizeDouble(lot, lotDigits);
}

//+------------------------------------------------------------------+
double CalcLotForRisk(const double baseFunds, const double riskPct, const double slPriceDist, double &actualRiskMoney)
{
   actualRiskMoney = 0.0;
   if(baseFunds <= 0.0 || riskPct <= 0.0 || slPriceDist <= 0.0) return 0.0;

   double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double tickVal  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE_LOSS);
   if(tickVal <= 0.0) tickVal = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   if(tickSize <= 0.0 || tickVal <= 0.0) return 0.0;

   double lossPer1Lot = (slPriceDist / tickSize) * tickVal;
   if(lossPer1Lot <= 0.0) return 0.0;

   double targetMoney = baseFunds * (riskPct / 100.0);
   double lot = NormalizeLot(targetMoney / lossPer1Lot);
   actualRiskMoney = lot * lossPer1Lot;
   return lot;
}

//+------------------------------------------------------------------+
void CreateOrUpdateRect(const string name, const int x, const int y, const int w, const int h)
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
   ObjectSetInteger(0, name, OBJPROP_COLOR, InpBorderColor);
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
   int lx = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER) ? (InpOffsetX + panelW - 10) : (InpOffsetX + 10);
   int ly = (InpCorner == CORNER_LEFT_LOWER  || InpCorner == CORNER_RIGHT_LOWER) ? (InpOffsetY + panelH - 8 - row * lineH) : (InpOffsetY + 8 + row * lineH);
   ObjectSetInteger(0, name, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, lx);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, ly);
   ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpFontSize);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
}

//+------------------------------------------------------------------+
void UpdatePanel()
{
   double bid   = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double ask   = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   if(point <= 0.0 || bid <= 0.0 || ask <= 0.0) return;

   double spreadPts = (ask - bid) / point;
   double tickSize  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double tickVal   = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double spreadCost1Lot = (tickSize > 0.0 ? ((ask - bid) / tickSize) * tickVal : 0.0);

   double atrVal = 0.0;
   double atrBuf[];
   if(gAtrHandle != INVALID_HANDLE && CopyBuffer(gAtrHandle, 0, 1, 1, atrBuf) == 1)
      atrVal = atrBuf[0];

   double slDist = (InpUseATR_SL && atrVal > 0.0) ? (atrVal * InpATRMult) : (InpFixedSLPts * point);
   double slPts  = slDist / point;
   double spRatioPct = (slPts > 0.0 ? (spreadPts / slPts) * 100.0 : 0.0);

   double baseFunds = InpUseBalance ? AccountInfoDouble(ACCOUNT_BALANCE) : AccountInfoDouble(ACCOUNT_EQUITY);
   string accCur    = AccountInfoString(ACCOUNT_CURRENCY);
   long   leverage  = AccountInfoInteger(ACCOUNT_LEVERAGE);

   double rMoney1 = 0.0, rMoney2 = 0.0, rMoney3 = 0.0;
   double lot1 = CalcLotForRisk(baseFunds, InpRiskPct1, slDist, rMoney1);
   double lot2 = CalcLotForRisk(baseFunds, InpRiskPct2, slDist, rMoney2);
   double lot3 = CalcLotForRisk(baseFunds, InpRiskPct3, slDist, rMoney3);

   double mrg1 = 0.0;
   if(lot2 > 0.0)
   {
      if(!OrderCalcMargin(ORDER_TYPE_BUY, _Symbol, lot2, ask, mrg1))
         mrg1 = 0.0;
   }

   int rows = 10;
   int lineH = InpFontSize + 7;
   int panelW = 360 + (InpFontSize - 9) * 26;
   int panelH = rows * lineH + 16;
   CreateOrUpdateRect(gPrefix + "BG", InpOffsetX, InpOffsetY, panelW, panelH);

   SetLine(0, panelW, panelH, StringFormat("RISK & LOT CALCULATOR | %s (%s)", _Symbol, EnumToString((ENUM_TIMEFRAMES)_Period)), InpTitleColor);
   SetLine(1, panelW, panelH, StringFormat("%s: %.2f %s | Lev 1:%I64d", (InpUseBalance ? "Balance" : "Equity"), baseFunds, accCur, leverage), InpTextColor);

   string slMode = InpUseATR_SL ? StringFormat("ATR(%d)x%.1f = %.0f pts (%.*f)", InpATRPeriod, InpATRMult, slPts, _Digits, slDist)
                                : StringFormat("Fixed SL = %.0f pts (%.*f)", slPts, _Digits, slDist);
   SetLine(2, panelW, panelH, "SL Dist : " + slMode, InpTextColor);

   color spClr = (spRatioPct >= InpWarnSpreadATRPct) ? InpWarnColor : InpTextColor;
   SetLine(3, panelW, panelH, StringFormat("Spread  : %.0f pts (%.2f %s/1.0 lot | %.1f%% SL)", spreadPts, spreadCost1Lot, accCur, spRatioPct), spClr);
   SetLine(4, panelW, panelH, "----------------------------------------------", InpBorderColor);
   SetLine(5, panelW, panelH, StringFormat("Tier 1 (%4.2f%%): %6.2f lot  (Risk: %7.2f %s)", InpRiskPct1, lot1, rMoney1, accCur), (lot1 > 0 ? InpAccentColor : InpWarnColor));
   SetLine(6, panelW, panelH, StringFormat("Tier 2 (%4.2f%%): %6.2f lot  (Risk: %7.2f %s)", InpRiskPct2, lot2, rMoney2, accCur), (lot2 > 0 ? InpAccentColor : InpWarnColor));
   SetLine(7, panelW, panelH, StringFormat("Tier 3 (%4.2f%%): %6.2f lot  (Risk: %7.2f %s)", InpRiskPct3, lot3, rMoney3, accCur), (lot3 > 0 ? InpAccentColor : InpWarnColor));
   SetLine(8, panelW, panelH, StringFormat("Est. Margin (T2): %.2f %s | MinLot: %.2f", mrg1, accCur, SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN)), InpTextColor);
   SetLine(9, panelW, panelH, StringFormat("TickVal: %.4f | Contract: %.2f", tickVal, SymbolInfoDouble(_Symbol, SYMBOL_TRADE_CONTRACT_SIZE)), InpTextColor);
   ChartRedraw(0);
}

//+------------------------------------------------------------------+
int OnInit()
{
   gAtrHandle = iATR(_Symbol, _Period, MathMax(1, InpATRPeriod));
   EventSetTimer(1);
   UpdatePanel();
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   EventKillTimer();
   if(gAtrHandle != INVALID_HANDLE) IndicatorRelease(gAtrHandle);
   ObjectsDeleteAll(0, gPrefix);
   ChartRedraw(0);
}

//+------------------------------------------------------------------+
void OnTimer()
{
   UpdatePanel();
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
   UpdatePanel();
   return(rates_total);
}
//+------------------------------------------------------------------+

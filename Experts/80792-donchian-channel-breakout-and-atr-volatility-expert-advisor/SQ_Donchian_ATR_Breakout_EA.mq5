//+------------------------------------------------------------------+
//|                                  SQ_Donchian_ATR_Breakout_EA.mq5 |
//|                                        Copyright 2026, Shahzaib  |
//|                                             https://www.mql5.com |
//|   Classic closed-bar Donchian Channel Breakout Expert Advisor    |
//|   with EMA trend filter, ATR stop-loss/take-profit, OrderCalc-   |
//|   Profit() dynamic % risk sizing, auto Break-Even, ATR Trailing  |
//|   Stop, daily loss guard, and full MQL5 broker safety checks.    |
//+------------------------------------------------------------------+
#property copyright   "Shahzaib Quant"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Closed-bar Donchian Channel Breakout EA with EMA Trend Filter, ATR SL/TP, OrderCalcProfit() Risk Sizing, Break-Even, ATR Trailing Stop & Broker Safeguards"

#include <Trade\Trade.mqh>

//--- Position Sizing Modes
enum ENUM_SQ_LOT_MODE
{
   SQ_LOT_RISK_PCT = 0, // Dynamic Risk % of Equity (OrderCalcProfit)
   SQ_LOT_FIXED    = 1  // Fixed Lot Size
};

//--- General Settings
input ulong            InpMagicNumber      = 260301;            // Magic Number
input string           InpTradeComment     = "SQ_Donchian_ATR"; // Order Comment

//--- Strategy Rules (Closed-Bar Donchian + Trend Filter)
input int              InpDonchianPeriod   = 20;                // Entry Donchian Channel Period (Bars)
input bool             InpExitOnChannel    = true;              // Exit on Opposite Exit-Channel Break
input int              InpExitPeriod       = 10;                // Exit Donchian Channel Period (Bars)
input bool             InpUseTrendFilter   = true;              // Enable EMA Trend Direction Filter
input int              InpTrendEmaPeriod   = 200;               // Trend Filter EMA Period

//--- Volatility Stop-Loss, Take-Profit & Trade Management
input int              InpAtrPeriod        = 14;                // ATR Volatility Period
input double           InpAtrSlMult        = 2.0;               // Stop-Loss Distance (ATR Multiple)
input double           InpAtrTpMult        = 4.0;               // Take-Profit Distance (ATR Multiple, 0 = Off)
input bool             InpUseBreakEven     = true;              // Enable Auto Break-Even
input double           InpBeTriggerAtr     = 1.5;               // Break-Even Trigger Distance (ATR Multiple)
input int              InpBeOffsetPoints   = 10;                // Break-Even Profit Lock Offset (Points)
input bool             InpUseAtrTrail      = true;              // Enable ATR Trailing Stop
input double           InpTrailAtrMult     = 2.0;               // Trailing Stop Distance (ATR Multiple)

//--- Risk & Capital Protection
input ENUM_SQ_LOT_MODE InpLotMode          = SQ_LOT_RISK_PCT;   // Position Sizing Mode
input double           InpRiskPercent      = 1.0;               // Risk Per Trade (% of Equity)
input double           InpFixedLot         = 0.01;              // Fixed Lot Size (Fixed Mode)
input double           InpMaxLotCap        = 5.0;               // Maximum Lot Cap
input double           InpMaxDailyLossPct  = 3.0;               // Max Daily Equity Loss Pause (%, 0 = Off)

//--- Execution Filters & Display
input int              InpMaxSpreadPoints  = 40;                // Max Allowed Spread (Points, 0 = Off)
input bool             InpUseSessionFilter = false;             // Enable Broker-Hour Session Filter
input int              InpSessionStartHour = 7;                 // Session Start Hour (0-23)
input int              InpSessionEndHour   = 20;                // Session End Hour Inclusive (0-23)
input int              InpSlippagePoints   = 20;                // Max Execution Deviation (Points)
input bool             InpShowVisualHUD    = true;              // Show Donchian Levels & Status HUD

//--- Global State
CTrade   g_trade;
int      g_atrHandle       = INVALID_HANDLE;
int      g_emaHandle       = INVALID_HANDLE;
datetime g_lastBarTime     = 0;
datetime g_dayAnchor       = 0;
double   g_dayStartEquity  = 0.0;
bool     g_dailyHalted     = false;
double   g_lastAtrValue    = 0.0;
string   g_objPrefix       = "SQ_DC_";

//+------------------------------------------------------------------+
//| Helper: Check if Visual Rendering is Allowed                     |
//+------------------------------------------------------------------+
bool CanRenderVisuals()
{
   if(!InpShowVisualHUD)
      return false;
   if(MQLInfoInteger(MQL_TESTER) && !MQLInfoInteger(MQL_VISUAL_MODE))
      return false;
   return true;
}

//+------------------------------------------------------------------+
//| Helper: Compute Day Start Timestamp (00:00:00)                   |
//+------------------------------------------------------------------+
datetime GetDayStart(const datetime t)
{
   return (datetime)(t - (t % 86400));
}

//+------------------------------------------------------------------+
//| Helper: Verify Full Trading Permissions                          |
//+------------------------------------------------------------------+
bool IsTradingAllowedNow()
{
   if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED))
      return false;
   if(!MQLInfoInteger(MQL_TRADE_ALLOWED))
      return false;
   if(!AccountInfoInteger(ACCOUNT_TRADE_ALLOWED))
      return false;
   if(!AccountInfoInteger(ACCOUNT_TRADE_EXPERT))
      return false;

   long tradeMode = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_MODE);
   if(tradeMode != SYMBOL_TRADE_MODE_FULL)
      return false;

   return true;
}

//+------------------------------------------------------------------+
//| Helper: Count Open Positions Managed by This EA on Current Symbol|
//+------------------------------------------------------------------+
int CountOwnPositions()
{
   int count = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0)
         continue;
      if(PositionGetString(POSITION_SYMBOL) == _Symbol &&
         (ulong)PositionGetInteger(POSITION_MAGIC) == InpMagicNumber)
      {
         count++;
      }
   }
   return count;
}

//+------------------------------------------------------------------+
//| Helper: Verify Broker Max Open Positions / Orders Limit          |
//+------------------------------------------------------------------+
bool CheckMaxOrdersLimit()
{
   int limit = (int)AccountInfoInteger(ACCOUNT_LIMIT_ORDERS);
   if(limit == 0)
      return true;
   return ((PositionsTotal() + OrdersTotal()) < limit);
}

//+------------------------------------------------------------------+
//| Helper: Verify Symbol Max Volume Limit                           |
//+------------------------------------------------------------------+
bool CheckSymbolVolumeLimit(const double addVolume)
{
   double maxSymVol = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_LIMIT);
   if(maxSymVol <= 0.0)
      return true;

   double currentVol = 0.0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket > 0 && PositionGetString(POSITION_SYMBOL) == _Symbol)
         currentVol += PositionGetDouble(POSITION_VOLUME);
   }
   for(int i = OrdersTotal() - 1; i >= 0; i--)
   {
      ulong ticket = OrderGetTicket(i);
      if(ticket > 0 && OrderGetString(ORDER_SYMBOL) == _Symbol)
         currentVol += OrderGetDouble(ORDER_VOLUME_CURRENT);
   }

   return ((currentVol + addVolume) <= maxSymVol + 1e-8);
}

//+------------------------------------------------------------------+
//| Helper: Normalize Lot Size to Broker Min / Max / Step Rules      |
//+------------------------------------------------------------------+
double NormalizeValidVolume(double rawLots)
{
   double minLot  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double maxLot  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   double lotStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);

   if(minLot <= 0.0 || maxLot <= 0.0 || lotStep <= 0.0)
      return 0.0;

   double capLot = MathMin(maxLot, InpMaxLotCap);
   if(capLot < minLot)
      return 0.0;

   double lots = MathFloor((rawLots + 1e-12) / lotStep) * lotStep;
   if(lots < minLot)
      lots = minLot;
   if(lots > capLot)
      lots = capLot;

   int volDigits = 0;
   double tmp = lotStep;
   while(tmp < 1.0 && volDigits < 8)
   {
      tmp *= 10.0;
      volDigits++;
   }

   return NormalizeDouble(lots, volDigits);
}

//+------------------------------------------------------------------+
//| Helper: Calculate Safe Lot Size via Native OrderCalcProfit()     |
//+------------------------------------------------------------------+
double CalculateOrderLots(const ENUM_ORDER_TYPE orderType,
                          const double entryPrice,
                          const double slPrice)
{
   double equity     = AccountInfoDouble(ACCOUNT_EQUITY);
   double freeMargin = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
   if(equity <= 0.0 || freeMargin <= 0.0)
      return 0.0;

   double rawLots = InpFixedLot;

   if(InpLotMode == SQ_LOT_RISK_PCT)
   {
      double lossPerOneLot = 0.0;
      if(!OrderCalcProfit(orderType, _Symbol, 1.0, entryPrice, slPrice, lossPerOneLot))
         return 0.0;

      lossPerOneLot = MathAbs(lossPerOneLot);
      if(lossPerOneLot <= 0.0)
         return 0.0;

      double riskMoney = equity * (InpRiskPercent / 100.0);
      rawLots = riskMoney / lossPerOneLot;
   }

   double lots = NormalizeValidVolume(rawLots);
   if(lots <= 0.0)
      return 0.0;

   // Margin & stop-out shield: cap margin at 20% of free margin and keep risk+margin under 65% of equity
   double minLot  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double lotStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   if(minLot <= 0.0 || lotStep <= 0.0)
      return 0.0;

   while(lots >= minLot - 1e-12)
   {
      double reqMargin = 0.0;
      double estLoss   = 0.0;
      if(!OrderCalcMargin(orderType, _Symbol, lots, entryPrice, reqMargin))
         return 0.0;
      if(!OrderCalcProfit(orderType, _Symbol, lots, entryPrice, slPrice, estLoss))
         return 0.0;

      estLoss = MathAbs(estLoss);
      if(reqMargin > 0.0 &&
         reqMargin <= freeMargin * 0.20 &&
         (reqMargin + estLoss) <= equity * 0.65 &&
         CheckSymbolVolumeLimit(lots))
      {
         return lots;
      }

      if(lots <= minLot + 1e-12)
         break;

      lots = NormalizeValidVolume(lots - lotStep);
      if(lots <= 0.0)
         break;
   }

   return 0.0;
}

//+------------------------------------------------------------------+
//| Helper: Compute Broker Minimum Stop Distance                     |
//+------------------------------------------------------------------+
double GetMinStopDistance()
{
   long stopsPts  = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL);
   long freezePts = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_FREEZE_LEVEL);
   long spreadPts = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);

   long safePts = MathMax(stopsPts, freezePts) + spreadPts + 4;
   return (double)safePts * _Point;
}

//+------------------------------------------------------------------+
//| Helper: Update Daily Equity Loss Guard                           |
//+------------------------------------------------------------------+
void UpdateDailyLossGuard()
{
   datetime nowDay = GetDayStart(TimeCurrent());
   double   equity = AccountInfoDouble(ACCOUNT_EQUITY);

   if(nowDay != g_dayAnchor || g_dayStartEquity <= 0.0)
   {
      g_dayAnchor      = nowDay;
      g_dayStartEquity = equity;
      g_dailyHalted    = false;
   }

   if(InpMaxDailyLossPct > 0.0 && g_dayStartEquity > 0.0)
   {
      double ddPct = ((g_dayStartEquity - equity) / g_dayStartEquity) * 100.0;
      if(ddPct >= InpMaxDailyLossPct)
         g_dailyHalted = true;
   }
}

//+------------------------------------------------------------------+
//| Helper: Check Session Hour Filter                                |
//+------------------------------------------------------------------+
bool IsWithinSession()
{
   if(!InpUseSessionFilter)
      return true;

   MqlDateTime dt;
   if(!TimeToStruct(TimeCurrent(), dt))
      return false;

   if(InpSessionStartHour <= InpSessionEndHour)
      return (dt.hour >= InpSessionStartHour && dt.hour <= InpSessionEndHour);

   return (dt.hour >= InpSessionStartHour || dt.hour <= InpSessionEndHour);
}

//+------------------------------------------------------------------+
//| Helper: Close Own Positions Matching a Given Direction           |
//+------------------------------------------------------------------+
void ClosePositionsByType(const ENUM_POSITION_TYPE targetType)
{
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0)
         continue;
      if(PositionGetString(POSITION_SYMBOL) != _Symbol)
         continue;
      if((ulong)PositionGetInteger(POSITION_MAGIC) != InpMagicNumber)
         continue;
      if((ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE) != targetType)
         continue;

      g_trade.SetTypeFillingBySymbol(_Symbol);
      if(!g_trade.PositionClose(ticket))
         Print("SQ_Donchian_ATR: Failed to close ticket ", ticket, " retcode=", g_trade.ResultRetcode());
   }
}

//+------------------------------------------------------------------+
//| Helper: Manage Break-Even and ATR Trailing Stop                  |
//+------------------------------------------------------------------+
void ManageOpenPositions(const double atrValue)
{
   if(atrValue <= 0.0)
      return;
   if(!InpUseBreakEven && !InpUseAtrTrail)
      return;

   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   if(bid <= 0.0 || ask <= 0.0)
      return;

   double minStopDist = GetMinStopDistance();
   double freezeDist  = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_FREEZE_LEVEL) * _Point;

   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0)
         continue;
      if(PositionGetString(POSITION_SYMBOL) != _Symbol)
         continue;
      if((ulong)PositionGetInteger(POSITION_MAGIC) != InpMagicNumber)
         continue;

      ENUM_POSITION_TYPE posType = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
      double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
      double curSL     = PositionGetDouble(POSITION_SL);
      double curTP     = PositionGetDouble(POSITION_TP);
      double newSL     = curSL;

      if(posType == POSITION_TYPE_BUY)
      {
         if(freezeDist > 0.0)
         {
            if(curSL > 0.0 && MathAbs(bid - curSL) <= freezeDist)
               continue;
            if(curTP > 0.0 && MathAbs(curTP - bid) <= freezeDist)
               continue;
         }

         double profitDist = bid - openPrice;

         if(InpUseBreakEven && profitDist >= (InpBeTriggerAtr * atrValue))
         {
            double beSL = NormalizeDouble(openPrice + InpBeOffsetPoints * _Point, _Digits);
            if(beSL <= (bid - minStopDist) && (newSL == 0.0 || beSL > newSL + _Point))
               newSL = beSL;
         }

         if(InpUseAtrTrail && profitDist > 0.0)
         {
            double trailSL = NormalizeDouble(bid - (InpTrailAtrMult * atrValue), _Digits);
            if(trailSL > openPrice && trailSL <= (bid - minStopDist) && (newSL == 0.0 || trailSL > newSL + _Point))
               newSL = trailSL;
         }

         if(newSL > 0.0 && (curSL == 0.0 || newSL > curSL + _Point))
         {
            if(!g_trade.PositionModify(ticket, newSL, curTP))
               Print("SQ_Donchian_ATR: Buy SL modify failed, retcode=", g_trade.ResultRetcode());
         }
      }
      else if(posType == POSITION_TYPE_SELL)
      {
         if(freezeDist > 0.0)
         {
            if(curSL > 0.0 && MathAbs(curSL - ask) <= freezeDist)
               continue;
            if(curTP > 0.0 && MathAbs(ask - curTP) <= freezeDist)
               continue;
         }

         double profitDist = openPrice - ask;

         if(InpUseBreakEven && profitDist >= (InpBeTriggerAtr * atrValue))
         {
            double beSL = NormalizeDouble(openPrice - InpBeOffsetPoints * _Point, _Digits);
            if(beSL >= (ask + minStopDist) && (newSL == 0.0 || beSL < newSL - _Point))
               newSL = beSL;
         }

         if(InpUseAtrTrail && profitDist > 0.0)
         {
            double trailSL = NormalizeDouble(ask + (InpTrailAtrMult * atrValue), _Digits);
            if(trailSL < openPrice && trailSL >= (ask + minStopDist) && (newSL == 0.0 || trailSL < newSL - _Point))
               newSL = trailSL;
         }

         if(newSL > 0.0 && (curSL == 0.0 || newSL < curSL - _Point))
         {
            if(!g_trade.PositionModify(ticket, newSL, curTP))
               Print("SQ_Donchian_ATR: Sell SL modify failed, retcode=", g_trade.ResultRetcode());
         }
      }
   }
}

//+------------------------------------------------------------------+
//| Helper: Draw Clean Donchian Reference Lines & DPI-Aware HUD      |
//+------------------------------------------------------------------+
void UpdateVisuals(const double upperCh, const double lowerCh, const double emaVal)
{
   if(!CanRenderVisuals())
      return;

   if(upperCh > 0.0 && lowerCh > 0.0)
   {
      string upName = g_objPrefix + "UP";
      if(ObjectFind(0, upName) < 0)
      {
         ObjectCreate(0, upName, OBJ_HLINE, 0, 0, upperCh);
         ObjectSetInteger(0, upName, OBJPROP_COLOR, clrMediumSpringGreen);
         ObjectSetInteger(0, upName, OBJPROP_STYLE, STYLE_DASH);
         ObjectSetInteger(0, upName, OBJPROP_WIDTH, 1);
         ObjectSetInteger(0, upName, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, upName, OBJPROP_HIDDEN, true);
      }
      ObjectSetDouble(0, upName, OBJPROP_PRICE, 0, upperCh);

      string dnName = g_objPrefix + "DN";
      if(ObjectFind(0, dnName) < 0)
      {
         ObjectCreate(0, dnName, OBJ_HLINE, 0, 0, lowerCh);
         ObjectSetInteger(0, dnName, OBJPROP_COLOR, clrTomato);
         ObjectSetInteger(0, dnName, OBJPROP_STYLE, STYLE_DASH);
         ObjectSetInteger(0, dnName, OBJPROP_WIDTH, 1);
         ObjectSetInteger(0, dnName, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, dnName, OBJPROP_HIDDEN, true);
      }
      ObjectSetDouble(0, dnName, OBJPROP_PRICE, 0, lowerCh);
   }

   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   long spreadPts = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   double ddPct = (g_dayStartEquity > 0.0)
                  ? MathMax(0.0, ((g_dayStartEquity - AccountInfoDouble(ACCOUNT_EQUITY)) / g_dayStartEquity) * 100.0)
                  : 0.0;

   string trendStr = "Filter Off";
   if(InpUseTrendFilter && emaVal > 0.0 && bid > 0.0)
      trendStr = (bid > emaVal) ? "Bullish (> EMA)" : "Bearish (< EMA)";

   const int totalRows = 6;
   string rows[6];
   color  cols[6];

   rows[0] = StringFormat("Shahzaib Quant | Donchian ATR EA (%s)", _Symbol);
   rows[1] = StringFormat("Donchian(%d): Hi %s  |  Lo %s",
                          InpDonchianPeriod,
                          (upperCh > 0.0 ? DoubleToString(upperCh, _Digits) : "--"),
                          (lowerCh > 0.0 ? DoubleToString(lowerCh, _Digits) : "--"));
   rows[2] = StringFormat("Trend: %s  |  ATR(%d): %s",
                          trendStr,
                          InpAtrPeriod,
                          (g_lastAtrValue > 0.0 ? DoubleToString(g_lastAtrValue, _Digits) : "--"));
   rows[3] = StringFormat("Risk: %s  |  Open Pos: %d  |  Spread: %I64d pts",
                          (InpLotMode == SQ_LOT_RISK_PCT ? StringFormat("%.1f%%", InpRiskPercent) : DoubleToString(InpFixedLot, 2) + " lot"),
                          CountOwnPositions(),
                          spreadPts);
   rows[4] = StringFormat("Daily DD: %.2f%% / %.1f%%  |  Status: %s",
                          ddPct,
                          InpMaxDailyLossPct,
                          (g_dailyHalted ? "DAILY HALT" : "ACTIVE"));
   rows[5] = StringFormat("SL: %.1fx ATR  |  TP: %s  |  Trail: %s",
                          InpAtrSlMult,
                          (InpAtrTpMult > 0.0 ? StringFormat("%.1fx ATR", InpAtrTpMult) : "Off"),
                          (InpUseAtrTrail ? StringFormat("%.1fx ATR", InpTrailAtrMult) : "Off"));

   cols[0] = clrGold;
   cols[1] = clrGainsboro;
   cols[2] = (InpUseTrendFilter && emaVal > 0.0 && bid > emaVal) ? clrMediumSpringGreen : clrTomato;
   cols[3] = clrSilver;
   cols[4] = g_dailyHalted ? clrTomato : clrMediumSpringGreen;
   cols[5] = clrLightSteelBlue;

   int maxChars = 0;
   for(int r = 0; r < totalRows; r++)
   {
      int len = StringLen(rows[r]);
      if(len > maxChars)
         maxChars = len;
   }

   double dpiScale = MathMax(1.0, (double)TerminalInfoInteger(TERMINAL_SCREEN_DPI) / 96.0);
   int x0    = (int)MathRound(12.0 * dpiScale);
   int y0    = (int)MathRound(36.0 * dpiScale);
   int padX  = (int)MathRound(12.0 * dpiScale);
   int padY  = (int)MathRound(10.0 * dpiScale);
   int rowH  = (int)MathRound(19.0 * dpiScale);
   int charW = (int)MathRound(7.5 * dpiScale);
   int boxW  = MathMax((int)MathRound(340.0 * dpiScale), padX * 2 + maxChars * charW + (int)MathRound(16.0 * dpiScale));
   int boxH  = padY * 2 + totalRows * rowH;

   string bgName = g_objPrefix + "HUD_BG";
   if(ObjectFind(0, bgName) < 0)
   {
      if(ObjectCreate(0, bgName, OBJ_RECTANGLE_LABEL, 0, 0, 0))
      {
         ObjectSetInteger(0, bgName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
         ObjectSetInteger(0, bgName, OBJPROP_BGCOLOR, C'12,18,32');
         ObjectSetInteger(0, bgName, OBJPROP_BORDER_TYPE, BORDER_FLAT);
         ObjectSetInteger(0, bgName, OBJPROP_COLOR, C'180,150,90');
         ObjectSetInteger(0, bgName, OBJPROP_WIDTH, 1);
         ObjectSetInteger(0, bgName, OBJPROP_BACK, false);
         ObjectSetInteger(0, bgName, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, bgName, OBJPROP_HIDDEN, true);
      }
   }
   ObjectSetInteger(0, bgName, OBJPROP_XDISTANCE, x0);
   ObjectSetInteger(0, bgName, OBJPROP_YDISTANCE, y0);
   ObjectSetInteger(0, bgName, OBJPROP_XSIZE, boxW);
   ObjectSetInteger(0, bgName, OBJPROP_YSIZE, boxH);

   for(int r = 0; r < totalRows; r++)
   {
      string objName = g_objPrefix + "HUD_" + IntegerToString(r);
      if(ObjectFind(0, objName) < 0)
      {
         if(!ObjectCreate(0, objName, OBJ_LABEL, 0, 0, 0))
            continue;
         ObjectSetInteger(0, objName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
         ObjectSetString(0, objName, OBJPROP_FONT, "Consolas");
         ObjectSetInteger(0, objName, OBJPROP_FONTSIZE, (r == 0 ? 10 : 9));
         ObjectSetInteger(0, objName, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, objName, OBJPROP_HIDDEN, true);
      }
      ObjectSetInteger(0, objName, OBJPROP_XDISTANCE, x0 + padX);
      ObjectSetInteger(0, objName, OBJPROP_YDISTANCE, y0 + padY + r * rowH);
      ObjectSetInteger(0, objName, OBJPROP_COLOR, cols[r]);
      ObjectSetString(0, objName, OBJPROP_TEXT, rows[r]);
   }
}

//+------------------------------------------------------------------+
//| Expert Initialization Function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
   if(InpDonchianPeriod < 3 ||
      InpExitPeriod < 2 ||
      InpTrendEmaPeriod < 5 ||
      InpAtrPeriod < 2 ||
      InpAtrSlMult <= 0.0 ||
      InpAtrTpMult < 0.0 ||
      InpBeTriggerAtr <= 0.0 ||
      InpBeOffsetPoints < 0 ||
      InpTrailAtrMult <= 0.0 ||
      InpRiskPercent <= 0.0 || InpRiskPercent > 10.0 ||
      InpFixedLot <= 0.0 ||
      InpMaxLotCap <= 0.0 ||
      InpMaxDailyLossPct < 0.0 || InpMaxDailyLossPct > 50.0 ||
      InpMaxSpreadPoints < 0 ||
      InpSessionStartHour < 0 || InpSessionStartHour > 23 ||
      InpSessionEndHour < 0 || InpSessionEndHour > 23 ||
      InpSlippagePoints < 0)
   {
      Print("SQ_Donchian_ATR: Invalid input parameters.");
      return(INIT_PARAMETERS_INCORRECT);
   }

   g_atrHandle = iATR(_Symbol, _Period, InpAtrPeriod);
   if(g_atrHandle == INVALID_HANDLE)
   {
      Print("SQ_Donchian_ATR: Failed to create ATR handle, error=", GetLastError());
      return(INIT_FAILED);
   }

   if(InpUseTrendFilter)
   {
      g_emaHandle = iMA(_Symbol, _Period, InpTrendEmaPeriod, 0, MODE_EMA, PRICE_CLOSE);
      if(g_emaHandle == INVALID_HANDLE)
      {
         IndicatorRelease(g_atrHandle);
         g_atrHandle = INVALID_HANDLE;
         Print("SQ_Donchian_ATR: Failed to create EMA handle, error=", GetLastError());
         return(INIT_FAILED);
      }
   }

   g_trade.SetExpertMagicNumber(InpMagicNumber);
   g_trade.SetDeviationInPoints((ulong)InpSlippagePoints);
   g_trade.SetTypeFillingBySymbol(_Symbol);
   g_trade.SetAsyncMode(false);

   g_dayAnchor      = GetDayStart(TimeCurrent());
   g_dayStartEquity = AccountInfoDouble(ACCOUNT_EQUITY);
   g_dailyHalted    = false;

   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Expert Deinitialization Function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   if(g_atrHandle != INVALID_HANDLE)
   {
      IndicatorRelease(g_atrHandle);
      g_atrHandle = INVALID_HANDLE;
   }
   if(g_emaHandle != INVALID_HANDLE)
   {
      IndicatorRelease(g_emaHandle);
      g_emaHandle = INVALID_HANDLE;
   }
   ObjectsDeleteAll(0, g_objPrefix);
   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| Expert Tick Function                                             |
//+------------------------------------------------------------------+
void OnTick()
{
   UpdateDailyLossGuard();

   // Always manage existing positions on live ticks using latest closed ATR
   if(g_lastAtrValue > 0.0 && CountOwnPositions() > 0)
      ManageOpenPositions(g_lastAtrValue);

   // Evaluate new breakout signals strictly once per completed candle
   datetime curBarTime = iTime(_Symbol, _Period, 0);
   if(curBarTime == 0 || curBarTime == g_lastBarTime)
      return;

   int neededBars = MathMax(InpDonchianPeriod, InpExitPeriod) + 3;
   if(Bars(_Symbol, _Period) < neededBars + InpTrendEmaPeriod)
      return;

   double highs[], lows[], closes[], atrBuf[];
   ArraySetAsSeries(highs,  true);
   ArraySetAsSeries(lows,   true);
   ArraySetAsSeries(closes, true);
   ArraySetAsSeries(atrBuf, true);

   if(CopyHigh(_Symbol,  _Period, 0, neededBars, highs)  < neededBars) return;
   if(CopyLow(_Symbol,   _Period, 0, neededBars, lows)   < neededBars) return;
   if(CopyClose(_Symbol, _Period, 0, 3,          closes) < 3)          return;
   if(CopyBuffer(g_atrHandle, 0, 0, 3, atrBuf) < 3)                    return;

   double emaVal = 0.0;
   if(InpUseTrendFilter)
   {
      double emaBuf[];
      ArraySetAsSeries(emaBuf, true);
      if(CopyBuffer(g_emaHandle, 0, 0, 3, emaBuf) < 3)
         return;
      emaVal = emaBuf[1];
   }

   double atrVal = atrBuf[1];
   if(atrVal <= 0.0 || !MathIsValidNumber(atrVal))
      return;

   // Mark bar processed only after all indicator & price data loaded cleanly
   g_lastBarTime  = curBarTime;
   g_lastAtrValue = atrVal;

   // Compute Donchian Entry Channel over prior InpDonchianPeriod closed bars [2 .. N+1]
   int idxHigh = ArrayMaximum(highs, 2, InpDonchianPeriod);
   int idxLow  = ArrayMinimum(lows,  2, InpDonchianPeriod);
   if(idxHigh < 0 || idxLow < 0)
      return;

   double entryUpper = highs[idxHigh];
   double entryLower = lows[idxLow];

   // Compute Shorter Donchian Exit Channel over prior InpExitPeriod closed bars
   int idxExitHigh = ArrayMaximum(highs, 2, InpExitPeriod);
   int idxExitLow  = ArrayMinimum(lows,  2, InpExitPeriod);
   double exitUpper = (idxExitHigh >= 0) ? highs[idxExitHigh] : entryUpper;
   double exitLower = (idxExitLow  >= 0) ? lows[idxExitLow]   : entryLower;

   double prevClose = closes[1];

   // Update chart channel lines and status HUD
   UpdateVisuals(entryUpper, entryLower, emaVal);

   // Optional opposite exit-channel close for active trades
   if(InpExitOnChannel && CountOwnPositions() > 0)
   {
      if(prevClose < exitLower)
         ClosePositionsByType(POSITION_TYPE_BUY);
      if(prevClose > exitUpper)
         ClosePositionsByType(POSITION_TYPE_SELL);
   }

   // Manage Break-Even & Trailing Stop on fresh ATR
   if(CountOwnPositions() > 0)
      ManageOpenPositions(atrVal);

   // Enforce single active position per symbol+magic & safety gates before opening new trades
   if(CountOwnPositions() > 0)
      return;
   if(g_dailyHalted || !IsTradingAllowedNow() || !IsWithinSession())
      return;
   if(!CheckMaxOrdersLimit())
      return;

   long spreadPts = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   if(InpMaxSpreadPoints > 0 && spreadPts > InpMaxSpreadPoints)
      return;

   bool buySignal  = (prevClose > entryUpper) && (!InpUseTrendFilter || prevClose > emaVal);
   bool sellSignal = (prevClose < entryLower) && (!InpUseTrendFilter || prevClose < emaVal);

   if(!buySignal && !sellSignal)
      return;

   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   if(ask <= 0.0 || bid <= 0.0)
      return;

   double minStopDist = GetMinStopDistance();
   double slDist      = MathMax(InpAtrSlMult * atrVal, minStopDist);
   double tpDist      = (InpAtrTpMult > 0.0) ? MathMax(InpAtrTpMult * atrVal, minStopDist) : 0.0;

   g_trade.SetTypeFillingBySymbol(_Symbol);

   if(buySignal)
   {
      double slPrice = NormalizeDouble(ask - slDist, _Digits);
      double tpPrice = (tpDist > 0.0) ? NormalizeDouble(ask + tpDist, _Digits) : 0.0;
      double lots    = CalculateOrderLots(ORDER_TYPE_BUY, ask, slPrice);

      if(lots > 0.0)
      {
         if(!g_trade.Buy(lots, _Symbol, ask, slPrice, tpPrice, InpTradeComment))
            Print("SQ_Donchian_ATR: Buy failed, retcode=", g_trade.ResultRetcode());
      }
   }
   else if(sellSignal)
   {
      double slPrice = NormalizeDouble(bid + slDist, _Digits);
      double tpPrice = (tpDist > 0.0) ? NormalizeDouble(bid - tpDist, _Digits) : 0.0;
      double lots    = CalculateOrderLots(ORDER_TYPE_SELL, bid, slPrice);

      if(lots > 0.0)
      {
         if(!g_trade.Sell(lots, _Symbol, bid, slPrice, tpPrice, InpTradeComment))
            Print("SQ_Donchian_ATR: Sell failed, retcode=", g_trade.ResultRetcode());
      }
   }
}
//+------------------------------------------------------------------+

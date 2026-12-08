//+------------------------------------------------------------------+
//|                                              Pips_Scalper_EA.mq5 |
//|                                   Copyright 2026, DeepakFxTrader |
//|               https://www.mql5.com/en/users/deepak89kumar/seller |
//+------------------------------------------------------------------+
#property copyright "DeepakFxTrader"
#property link      "https://www.mql5.com/en/users/deepak89kumar/seller"
#property link      "https://youtube.com/@deepakfxtrader"
#property version   "21.03"

#include <Trade\Trade.mqh>
CTrade trade;

//--- Input Parameters
input string   sep1                     = "--- Trading Settings ---";
input double   InpLotSize               = 0.01;   // Lot Size
input int      InpInitialDistancePoints = 100;    // Initial Distance from Current Price (in Points)
input double   InpProfitTriggerUSD      = 1.0;    // Profit Trigger to Start Trailing (in USD $)
input double   InpTrailDistanceUSD      = 0.50;   // Trailing Distance After Trigger (in USD $)
input ulong    InpMagicNumber           = 112233; // Magic Number

//--- Global State
datetime g_cooldownUntil        = 0;
bool     g_hasTradeSessions     = false;
const int ERROR_COOLDOWN_SEC    = 60;
const int CLOSED_COOLDOWN_SEC   = 900;

//+------------------------------------------------------------------+
//| Helper: Check if Symbol Defines Any Trade Sessions               |
//+------------------------------------------------------------------+
bool DetectTradeSessions()
{
   datetime from = 0, to = 0;
   for(int day = 0; day < 7; day++)
   {
      if(SymbolInfoSessionTrade(_Symbol, (ENUM_DAY_OF_WEEK)day, 0, from, to) && to > from)
         return true;
   }
   return false;
}

//+------------------------------------------------------------------+
//| Helper: Check if Symbol Trade Session is Currently Open          |
//+------------------------------------------------------------------+
bool IsTradeSessionOpen()
{
   if(!g_hasTradeSessions)
      return true;

   datetime now = TimeCurrent();
   MqlDateTime dt;
   TimeToStruct(now, dt);

   long secOfDay = dt.hour * 3600 + dt.min * 60 + dt.sec;

   datetime from = 0, to = 0;
   uint sessionIdx = 0;

   while(SymbolInfoSessionTrade(_Symbol, (ENUM_DAY_OF_WEEK)dt.day_of_week, sessionIdx, from, to))
   {
      if(to > from)
      {
         long endSec = ((long)to - (long)from > 120) ? ((long)to - 60) : (long)to;
         if(secOfDay >= (long)from && secOfDay < endSec)
            return true;
      }
      sessionIdx++;
   }

   return false;
}

//+------------------------------------------------------------------+
//| Helper: Set Appropriate Cooldown After a Failed Trade Request    |
//+------------------------------------------------------------------+
void HandleTradeError()
{
   uint retcode = trade.ResultRetcode();
   if(retcode == TRADE_RETCODE_MARKET_CLOSED || retcode == TRADE_RETCODE_TRADE_DISABLED)
      g_cooldownUntil = TimeCurrent() + CLOSED_COOLDOWN_SEC;
   else
      g_cooldownUntil = TimeCurrent() + ERROR_COOLDOWN_SEC;
}

//+------------------------------------------------------------------+
//| Helper: Normalize & Clamp Lot Size to Broker Symbol Limits       |
//+------------------------------------------------------------------+
double NormalizeVolume(double lot)
{
   double minVol  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double maxVol  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   double volStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);

   if(minVol <= 0.0 || maxVol <= 0.0 || volStep <= 0.0)
      return 0.0;

   if(lot < minVol) lot = minVol;
   if(lot > maxVol) lot = maxVol;

   lot = MathFloor(lot / volStep + 1e-8) * volStep;
   if(lot < minVol) lot = minVol;
   if(lot > maxVol) lot = maxVol;

   int volDigits = 0;
   double temp = volStep;
   while(temp < 1.0 && volDigits < 8)
   {
      temp *= 10.0;
      volDigits++;
   }

   return NormalizeDouble(lot, volDigits);
}

//+------------------------------------------------------------------+
//| Helper: Align Price to Tick Size and Symbol Digits               |
//+------------------------------------------------------------------+
double NormalizePrice(double price)
{
   double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   if(tickSize > 0.0)
      price = MathRound(price / tickSize) * tickSize;

   return NormalizeDouble(price, _Digits);
}

//+------------------------------------------------------------------+
//| Helper: Minimum Valid Distance Respecting Broker Stops Level     |
//+------------------------------------------------------------------+
double GetMinStopDistance()
{
   long   stopsLevel = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL);
   double point      = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   double tickSize   = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double minDist    = (stopsLevel + 2) * point;

   return MathMax(minDist, tickSize);
}

//+------------------------------------------------------------------+
//| Helper: Check Broker Freeze Level Before Modify/Delete           |
//+------------------------------------------------------------------+
bool IsOrderFrozen(double orderPrice, ENUM_ORDER_TYPE orderType)
{
   long freezeLevel = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_FREEZE_LEVEL);
   if(freezeLevel <= 0)
      return false;

   double freezeDist = freezeLevel * SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   double refPrice   = (orderType == ORDER_TYPE_BUY_STOP)
                       ? SymbolInfoDouble(_Symbol, SYMBOL_ASK)
                       : SymbolInfoDouble(_Symbol, SYMBOL_BID);

   return (MathAbs(orderPrice - refPrice) <= freezeDist);
}

//+------------------------------------------------------------------+
//| Helper: Check Pending Orders Count Limit                         |
//+------------------------------------------------------------------+
bool CheckOrdersLimit()
{
   int maxOrders = (int)AccountInfoInteger(ACCOUNT_LIMIT_ORDERS);
   if(maxOrders <= 0)
      return true;

   return (OrdersTotal() < maxOrders);
}

//+------------------------------------------------------------------+
//| Helper: Check Symbol Volume Limit                                |
//+------------------------------------------------------------------+
bool CheckVolumeLimit(double extraLot)
{
   double maxLimit = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_LIMIT);
   if(maxLimit <= 0.0)
      return true;

   double totalVol = 0.0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      if(PositionGetTicket(i) > 0 && PositionGetString(POSITION_SYMBOL) == _Symbol)
         totalVol += PositionGetDouble(POSITION_VOLUME);
   }
   for(int i = OrdersTotal() - 1; i >= 0; i--)
   {
      if(OrderGetTicket(i) > 0 && OrderGetString(ORDER_SYMBOL) == _Symbol)
         totalVol += OrderGetDouble(ORDER_VOLUME_CURRENT);
   }

   return (totalVol + extraLot <= maxLimit + 1e-8);
}

//+------------------------------------------------------------------+
//| Helper: Check Free Margin Before Sending Order                   |
//+------------------------------------------------------------------+
bool CheckMoneyForTrade(double lot, ENUM_ORDER_TYPE marketType, double price)
{
   double margin = 0.0;
   if(!OrderCalcMargin(marketType, _Symbol, lot, price, margin))
      return false;

   double freeMargin = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
   return (freeMargin > margin);
}

//+------------------------------------------------------------------+
//| Helper: Check Account Margin Mode (Hedging vs Netting)           |
//+------------------------------------------------------------------+
bool IsHedgingAccount()
{
   return (AccountInfoInteger(ACCOUNT_MARGIN_MODE) == ACCOUNT_MARGIN_MODE_RETAIL_HEDGING);
}

//+------------------------------------------------------------------+
//| Helper: Convert USD Amount to Price Gap based on Validated Lot   |
//+------------------------------------------------------------------+
double GetPriceGapFromUSD(double usdAmount, double lotSize)
{
   double tickSize  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);

   if(tickSize <= 0.0 || tickValue <= 0.0 || lotSize <= 0.0)
      return 0.0;

   double profitPerTick = tickValue * lotSize;
   double ticksNeeded   = usdAmount / profitPerTick;

   return NormalizePrice(ticksNeeded * tickSize);
}

//+------------------------------------------------------------------+
//| Helper: Determine Reversal Pending Order Lot Size                |
//+------------------------------------------------------------------+
double GetReverseLot(double baseLot, ENUM_ORDER_TYPE marketType, double price)
{
   if(IsHedgingAccount())
      return baseLot;

   // On Netting accounts, 2x lot flips the position in one execution
   double doubleLot = NormalizeVolume(baseLot * 2.0);
   if(doubleLot > baseLot && CheckVolumeLimit(doubleLot) && CheckMoneyForTrade(doubleLot, marketType, price))
      return doubleLot;

   return baseLot;
}

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
   if(InpLotSize <= 0.0 || InpInitialDistancePoints <= 0 || InpProfitTriggerUSD <= 0.0 || InpTrailDistanceUSD <= 0.0)
   {
      Print("Invalid input parameters: all numeric settings must be greater than 0.");
      return(INIT_PARAMETERS_INCORRECT);
   }

   trade.SetExpertMagicNumber(InpMagicNumber);
   trade.SetDeviationInPoints(10);
   g_hasTradeSessions = DetectTradeSessions();

   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
{
   //--- Basic trading permission, symbol mode & active session checks
   if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED) || !MQLInfoInteger(MQL_TRADE_ALLOWED))
      return;

   if(SymbolInfoInteger(_Symbol, SYMBOL_TRADE_MODE) != SYMBOL_TRADE_MODE_FULL)
      return;

   if(!IsTradeSessionOpen())
      return;

   //--- Anti-spam cooldown after a failed trade request
   if(TimeCurrent() < g_cooldownUntil)
      return;

   double ask = NormalizePrice(SymbolInfoDouble(_Symbol, SYMBOL_ASK));
   double bid = NormalizePrice(SymbolInfoDouble(_Symbol, SYMBOL_BID));
   if(ask <= 0.0 || bid <= 0.0)
      return;

   double baseLot = NormalizeVolume(InpLotSize);
   if(baseLot <= 0.0)
      return;

   // 1. Handle Reversals on Hedging accounts: Close older trade if both trigger
   if(IsHedgingAccount())
      ManageReversals();

   if(TimeCurrent() < g_cooldownUntil)
      return;

   int    buys = 0, sells = 0, buyStops = 0, sellStops = 0;
   ulong  buyStopTicket = 0, sellStopTicket = 0;
   double buyStopPrice = 0.0, sellStopPrice = 0.0;
   double buyStopVol = 0.0, sellStopVol = 0.0;
   double buyOpenPrice = 0.0, sellOpenPrice = 0.0;
   double currentBuyProfit = 0.0, currentSellProfit = 0.0;

   //--- Count Active Positions & Get Profit/Open Price
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0) continue;

      if(PositionGetString(POSITION_SYMBOL) == _Symbol && PositionGetInteger(POSITION_MAGIC) == InpMagicNumber)
      {
         long posType = PositionGetInteger(POSITION_TYPE);
         if(posType == POSITION_TYPE_BUY)
         {
            buys++;
            buyOpenPrice     = PositionGetDouble(POSITION_PRICE_OPEN);
            currentBuyProfit = PositionGetDouble(POSITION_PROFIT);
         }
         else if(posType == POSITION_TYPE_SELL)
         {
            sells++;
            sellOpenPrice     = PositionGetDouble(POSITION_PRICE_OPEN);
            currentSellProfit = PositionGetDouble(POSITION_PROFIT);
         }
      }
   }

   //--- Count Pending Orders
   for(int i = OrdersTotal() - 1; i >= 0; i--)
   {
      ulong ticket = OrderGetTicket(i);
      if(ticket == 0) continue;

      if(OrderGetString(ORDER_SYMBOL) == _Symbol && OrderGetInteger(ORDER_MAGIC) == InpMagicNumber)
      {
         long ordType = OrderGetInteger(ORDER_TYPE);
         if(ordType == ORDER_TYPE_BUY_STOP)
         {
            buyStops++;
            buyStopTicket = ticket;
            buyStopPrice  = OrderGetDouble(ORDER_PRICE_OPEN);
            buyStopVol    = OrderGetDouble(ORDER_VOLUME_CURRENT);
         }
         else if(ordType == ORDER_TYPE_SELL_STOP)
         {
            sellStops++;
            sellStopTicket = ticket;
            sellStopPrice  = OrderGetDouble(ORDER_PRICE_OPEN);
            sellStopVol    = OrderGetDouble(ORDER_VOLUME_CURRENT);
         }
      }
   }

   double tickSize    = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double minStep     = (tickSize > 0.0) ? tickSize : _Point;
   double minStopDist = GetMinStopDistance();
   double initDist    = MathMax(InpInitialDistancePoints * _Point, minStopDist);

   // 2. Initial State: No Active Positions
   if(buys == 0 && sells == 0)
   {
      // Clean up any leftover 2x netting pending order if flat
      if(buyStops > 0 && MathAbs(buyStopVol - baseLot) > 1e-8 && !IsOrderFrozen(buyStopPrice, ORDER_TYPE_BUY_STOP))
      {
         if(!trade.OrderDelete(buyStopTicket))
            HandleTradeError();
         return;
      }
      if(sellStops > 0 && MathAbs(sellStopVol - baseLot) > 1e-8 && !IsOrderFrozen(sellStopPrice, ORDER_TYPE_SELL_STOP))
      {
         if(!trade.OrderDelete(sellStopTicket))
            HandleTradeError();
         return;
      }

      if(buyStops == 0)
      {
         double buyStopAt = NormalizePrice(ask + initDist);
         if(buyStopAt >= NormalizePrice(ask + minStopDist) &&
            CheckOrdersLimit() &&
            CheckVolumeLimit(baseLot) &&
            CheckMoneyForTrade(baseLot, ORDER_TYPE_BUY, buyStopAt))
         {
            if(!trade.BuyStop(baseLot, buyStopAt, _Symbol, 0, 0, ORDER_TIME_GTC, 0, "Initial BuyStop"))
               HandleTradeError();
         }
      }

      if(sellStops == 0 && TimeCurrent() >= g_cooldownUntil)
      {
         double sellStopAt = NormalizePrice(bid - initDist);
         if(sellStopAt > 0.0 &&
            sellStopAt <= NormalizePrice(bid - minStopDist) &&
            CheckOrdersLimit() &&
            CheckVolumeLimit(baseLot) &&
            CheckMoneyForTrade(baseLot, ORDER_TYPE_SELL, sellStopAt))
         {
            if(!trade.SellStop(baseLot, sellStopAt, _Symbol, 0, 0, ORDER_TIME_GTC, 0, "Initial SellStop"))
               HandleTradeError();
         }
      }
      return;
   }

   // 3. Trailing Logic when BUY is active
   if(buys > 0)
   {
      if(buyStops > 0 && buyStopTicket > 0 && !IsOrderFrozen(buyStopPrice, ORDER_TYPE_BUY_STOP))
      {
         if(!trade.OrderDelete(buyStopTicket))
            HandleTradeError();
         return;
      }

      double trailGapPrice = GetPriceGapFromUSD(InpTrailDistanceUSD, baseLot);
      double effectiveGap  = MathMax(trailGapPrice, minStopDist);

      if(sellStops > 0 && sellStopTicket > 0)
      {
         if(currentBuyProfit >= InpProfitTriggerUSD && effectiveGap > 0.0)
         {
            double newSellStop = NormalizePrice(bid - effectiveGap);
            if(newSellStop > 0.0 &&
               newSellStop <= NormalizePrice(bid - minStopDist) &&
               newSellStop >= sellStopPrice + minStep &&
               !IsOrderFrozen(sellStopPrice, ORDER_TYPE_SELL_STOP))
            {
               if(!trade.OrderModify(sellStopTicket, newSellStop, 0, 0, ORDER_TIME_GTC, 0))
                  HandleTradeError();
            }
         }
      }
      else if(sellStops == 0)
      {
         double recreateAt = 0.0;
         string comment    = "";

         if(currentBuyProfit >= InpProfitTriggerUSD && effectiveGap > 0.0)
         {
            recreateAt = NormalizePrice(bid - effectiveGap);
            comment    = "Trail SellStop USD";
         }
         else
         {
            recreateAt = NormalizePrice(buyOpenPrice - initDist);
            comment    = "Restored Initial SellStop";
         }

         if(recreateAt > 0.0 && recreateAt <= NormalizePrice(bid - minStopDist))
         {
            double revLot = GetReverseLot(baseLot, ORDER_TYPE_SELL, recreateAt);
            if(CheckOrdersLimit() &&
               CheckVolumeLimit(revLot) &&
               CheckMoneyForTrade(revLot, ORDER_TYPE_SELL, recreateAt))
            {
               if(!trade.SellStop(revLot, recreateAt, _Symbol, 0, 0, ORDER_TIME_GTC, 0, comment))
                  HandleTradeError();
            }
         }
      }
   }

   // 4. Trailing Logic when SELL is active
   if(sells > 0)
   {
      if(sellStops > 0 && sellStopTicket > 0 && !IsOrderFrozen(sellStopPrice, ORDER_TYPE_SELL_STOP))
      {
         if(!trade.OrderDelete(sellStopTicket))
            HandleTradeError();
         return;
      }

      double trailGapPrice = GetPriceGapFromUSD(InpTrailDistanceUSD, baseLot);
      double effectiveGap  = MathMax(trailGapPrice, minStopDist);

      if(buyStops > 0 && buyStopTicket > 0)
      {
         if(currentSellProfit >= InpProfitTriggerUSD && effectiveGap > 0.0)
         {
            double newBuyStop = NormalizePrice(ask + effectiveGap);
            if(newBuyStop >= NormalizePrice(ask + minStopDist) &&
               (buyStopPrice == 0.0 || newBuyStop <= buyStopPrice - minStep) &&
               !IsOrderFrozen(buyStopPrice, ORDER_TYPE_BUY_STOP))
            {
               if(!trade.OrderModify(buyStopTicket, newBuyStop, 0, 0, ORDER_TIME_GTC, 0))
                  HandleTradeError();
            }
         }
      }
      else if(buyStops == 0)
      {
         double recreateAt = 0.0;
         string comment    = "";

         if(currentSellProfit >= InpProfitTriggerUSD && effectiveGap > 0.0)
         {
            recreateAt = NormalizePrice(ask + effectiveGap);
            comment    = "Trail BuyStop USD";
         }
         else
         {
            recreateAt = NormalizePrice(sellOpenPrice + initDist);
            comment    = "Restored Initial BuyStop";
         }

         if(recreateAt >= NormalizePrice(ask + minStopDist))
         {
            double revLot = GetReverseLot(baseLot, ORDER_TYPE_BUY, recreateAt);
            if(CheckOrdersLimit() &&
               CheckVolumeLimit(revLot) &&
               CheckMoneyForTrade(revLot, ORDER_TYPE_BUY, recreateAt))
            {
               if(!trade.BuyStop(revLot, recreateAt, _Symbol, 0, 0, ORDER_TIME_GTC, 0, comment))
                  HandleTradeError();
            }
         }
      }
   }
}

//+------------------------------------------------------------------+
//| Manage Reversals: Close Oldest position if both Buy/Sell trigger |
//+------------------------------------------------------------------+
void ManageReversals()
{
   int      totalPositions   = PositionsTotal();
   int      eaPositionsCount = 0;
   ulong    oldestTicket     = 0;
   datetime oldestTime       = (datetime)LONG_MAX;

   for(int i = 0; i < totalPositions; i++)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0) continue;

      if(PositionGetString(POSITION_SYMBOL) == _Symbol && PositionGetInteger(POSITION_MAGIC) == InpMagicNumber)
      {
         eaPositionsCount++;
         datetime openTime = (datetime)PositionGetInteger(POSITION_TIME);
         if(openTime < oldestTime)
         {
            oldestTime   = openTime;
            oldestTicket = ticket;
         }
      }
   }

   if(eaPositionsCount > 1 && oldestTicket > 0)
   {
      if(!trade.PositionClose(oldestTicket))
         HandleTradeError();
   }
}
//+------------------------------------------------------------------+
//|                                                 MSP Open Alpha 2 |
//|                                   Copyright 2026, MetaSignalsPro |
//|                                    http://www.MetaSignalsPro.com |
//+------------------------------------------------------------------+



#property copyright "Click here to contact us and get support."
#property link "https://www.mql5.com/en/users/metasignalspro/seller"
#property version "1.01"
#property description "Asset: USDJPY | Time Frame: H1"
#property description "MetaSignalsPro Open Expert Advisor"
#property description ""
#property description "MQL5.com is an authorized site to sell our products."
#property description "Sales on other sites not authorized by us are fraudulent, illegal and will be prosecuted by law."
#property description ""
#property description "Test on a demo account first."
#property description ""
#property description "MetaSignalsPro | Making your trading easier, faster and safer."

#include <Trade/Trade.mqh>

bool MetaMindSingleReject(MqlTradeResult &result, uint code, string reason)
  {
   ZeroMemory(result);
   result.retcode = code;
   result.comment = reason;
    
   static uint last_code = 0;
   static string last_reason = "";
   static datetime last_time = 0;
   datetime now = TimeCurrent();
   if(code != last_code || reason != last_reason || now - last_time >= 60)
     {
      PrintFormat("MetaMind trade skipped [%u]: %s", code, reason);
      last_code = code;
      last_reason = reason;
      last_time = now;
     }
   return false;
  }

bool MetaMindSingleReducesPosition(const MqlTradeRequest &request)
  {
   if(request.action != TRADE_ACTION_DEAL) return false;
    
    
   ulong previous = (ulong)PositionGetInteger(POSITION_TICKET);
   bool selected = false;
   if(request.position > 0) selected = PositionSelectByTicket(request.position);
   else if(AccountInfoInteger(ACCOUNT_MARGIN_MODE) != ACCOUNT_MARGIN_MODE_RETAIL_HEDGING)
      selected = PositionSelect(request.symbol);
   bool reducing = selected && PositionGetString(POSITION_SYMBOL) == request.symbol
      && request.volume > 0.0 && request.volume <= PositionGetDouble(POSITION_VOLUME)
      && ((request.type == ORDER_TYPE_BUY && PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_SELL)
       || (request.type == ORDER_TYPE_SELL && PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY));
   if(previous > 0 && !PositionSelectByTicket(previous)) return reducing;
   return reducing;
  }

bool MetaMindSingleUnchanged(const MqlTradeRequest &request)
  {
   if(request.action == TRADE_ACTION_SLTP)
     {
      ulong previous = (ulong)PositionGetInteger(POSITION_TICKET);
      bool selected = request.position > 0 ? PositionSelectByTicket(request.position) : PositionSelect(request.symbol);
      bool unchanged = selected && request.sl == PositionGetDouble(POSITION_SL) && request.tp == PositionGetDouble(POSITION_TP);
      if(previous > 0 && !PositionSelectByTicket(previous)) return unchanged;
      return unchanged;
     }
   if(request.action == TRADE_ACTION_MODIFY)
     {
      ulong previous = (ulong)OrderGetInteger(ORDER_TICKET);
      bool selected = OrderSelect(request.order);
      bool unchanged = selected && request.price == OrderGetDouble(ORDER_PRICE_OPEN)
         && request.sl == OrderGetDouble(ORDER_SL) && request.tp == OrderGetDouble(ORDER_TP)
         && request.stoplimit == OrderGetDouble(ORDER_PRICE_STOPLIMIT)
         && request.type_time == (ENUM_ORDER_TYPE_TIME)OrderGetInteger(ORDER_TYPE_TIME)
         && request.expiration == (datetime)OrderGetInteger(ORDER_TIME_EXPIRATION);
      if(previous > 0 && !OrderSelect(previous)) return unchanged;
      return unchanged;
     }
   return false;
  }

bool MetaMindSinglePreflight(const MqlTradeRequest &request, MqlTradeResult &result)
  {
    
    
   bool reducing = request.action == TRADE_ACTION_REMOVE || request.action == TRADE_ACTION_CLOSE_BY
      || MetaMindSingleReducesPosition(request);
   if(MetaMindSingleUnchanged(request)) return MetaMindSingleReject(result, TRADE_RETCODE_NO_CHANGES, "No change to order or position");

    
    
    
   MqlTradeCheckResult check = {};
   bool checked = OrderCheck(request, check);
   if(reducing && check.retcode == TRADE_RETCODE_NO_MONEY) return true;
   if(!checked || (check.retcode != 0 && check.retcode != TRADE_RETCODE_DONE))
      return MetaMindSingleReject(result, check.retcode == 0 ? TRADE_RETCODE_ERROR : check.retcode,
         check.comment == "" ? "Trade request preflight failed" : check.comment);
   if(!reducing && (request.action == TRADE_ACTION_DEAL || request.action == TRADE_ACTION_PENDING) && check.margin_free < 0.0)
      return MetaMindSingleReject(result, TRADE_RETCODE_NO_MONEY, "Insufficient free margin");
   return true;
  }

bool MetaMindSingleOrderSend(const MqlTradeRequest &request, MqlTradeResult &result)
  {
   if(!MetaMindSinglePreflight(request, result)) return false;
   return ::OrderSend(request, result);
  }

bool MetaMindSingleOrderSendAsync(const MqlTradeRequest &request, MqlTradeResult &result)
  {
   if(!MetaMindSinglePreflight(request, result)) return false;
   return ::OrderSendAsync(request, result);
  }

class MetaMindSingleTrade : public CTrade
  {
protected:
   virtual bool OrderSend(const MqlTradeRequest &request, MqlTradeResult &result)
     {
      if(!MetaMindSinglePreflight(request, result)) return false;
      return CTrade::OrderSend(request, result);
     }
  };

#include <Trade/Trade.mqh>
MetaMindSingleTrade trade;
const int Magic = 500601;
const string StrategyComment = "DualLookbackMedianROCContinuat";
input double RiskPercent = 1;
input double StopLossPercent = 1;
input int MedianLookback = 25;
input int ROCLookback = 6;
input double ROCThresholdPercent = 0.1;
input bool UseFilters = true;
const int SessionStartHour = 7;
const int SessionEndHour = 17;
datetime lastBarTime = 0;
enum SignalDirection { SIGNAL_NONE = 0, SIGNAL_BUY = 1, SIGNAL_SELL = 2 };
int OnInit()
  {
   if(RiskPercent <= 0.0 || StopLossPercent <= 0.0)
      return INIT_PARAMETERS_INCORRECT;
   if(MedianLookback < 2 || ROCLookback < 1 || ROCThresholdPercent <= 0.0)
      return INIT_PARAMETERS_INCORRECT;
   if(SessionStartHour < 0 || SessionStartHour > 23 || SessionEndHour < 0 || SessionEndHour > 23)
      return INIT_PARAMETERS_INCORRECT;
   trade.SetExpertMagicNumber(Magic);
   return INIT_SUCCEEDED;
  }
void OnDeinit(const int reason) { }
void OnTick()
  {
   if(!IsNewBar())
      return;
   if(ShouldExitOnCompletedBar())
     {
      CloseStrategyPositionsAndOrders();
      return;
     }
   if(HasStrategyExposure())
      return;
   SignalDirection signal = GetBackboneSignal();
   if(signal == SIGNAL_NONE)
      return;
   if(!PassesFilters(signal))
      return;
   if(signal == SIGNAL_BUY)
      ExecuteBuyMarket(RiskPercent, StopLossPercent, StrategyComment);
   else if(signal == SIGNAL_SELL)
      ExecuteSellMarket(RiskPercent, StopLossPercent, StrategyComment);
  }
SignalDirection GetBackboneSignal()
  {
   double lastClose = iClose(_Symbol, PERIOD_CURRENT, 1);
   double medianClose = GetMedianClose(MedianLookback);
   double roc = GetRateOfChange(ROCLookback);
   double threshold = ROCThresholdPercent / 100.0;
   if(lastClose > medianClose && roc > threshold)
      return SIGNAL_BUY;
   if(lastClose < medianClose && roc < -threshold)
      return SIGNAL_SELL;
   return SIGNAL_NONE;
  }
double GetMedianClose(int lookback)
  {
   double closes[];
   ArraySetAsSeries(closes, true);
   int start = MathMax(1, 1 + lookback);
   int count = lookback;
   CopyClose(_Symbol, PERIOD_CURRENT, start, count, closes);
   double sorted[];
   ArrayCopy(sorted, closes);
   ArraySort(sorted);
   int size = ArraySize(sorted);
   if(size == 0)
      return 0.0;
   if(size % 2 == 1)
      return sorted[size / 2];
   return (sorted[size / 2 - 1] + sorted[size / 2]) / 2.0;
  }
double GetRateOfChange(int lookback)
  {
   double currentClose = iClose(_Symbol, PERIOD_CURRENT, 1);
   double pastClose = iClose(_Symbol, PERIOD_CURRENT, MathMax(1, 1 + lookback));
   if(pastClose == 0.0)
      return 0.0;
   return (currentClose - pastClose) / pastClose;
  }
bool PassesFilters(SignalDirection signal)
  {
   if(!UseFilters)
      return true;
   int currentMinutes = CurrentServerMinutes();
   int startMinutes = SessionStartHour * 60;
   int endMinutes = SessionEndHour * 60;
   if(currentMinutes >= startMinutes && currentMinutes < endMinutes)
      return true;
   return false;
  }
bool ShouldExitOnCompletedBar()
  {
   double medianClose = GetMedianClose(MedianLookback);
   double lastClose = iClose(_Symbol, PERIOD_CURRENT, 1);
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong ticket = PositionGetTicket(i);
      if(ticket <= 0 || PositionGetString(POSITION_SYMBOL) != _Symbol || PositionGetInteger(POSITION_MAGIC) != Magic || PositionGetString(POSITION_COMMENT) != StrategyComment)
         continue;
      long positionType = PositionGetInteger(POSITION_TYPE);
      if(positionType == POSITION_TYPE_BUY && lastClose < medianClose)
         return true;
      if(positionType == POSITION_TYPE_SELL && lastClose > medianClose)
         return true;
     }
   return false;
  }
bool IsNewBar()
  {
   datetime currentBarTime = iTime(_Symbol, PERIOD_CURRENT, 0);
   if(lastBarTime == currentBarTime)
      return false;
   lastBarTime = currentBarTime;
   return true;
  }
bool HasStrategyExposure()
  {
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong ticket = PositionGetTicket(i);
      if(ticket > 0 && PositionGetString(POSITION_SYMBOL) == _Symbol && PositionGetInteger(POSITION_MAGIC) == Magic && PositionGetString(POSITION_COMMENT) == StrategyComment)
         return true;
     }
   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      ulong ticket = OrderGetTicket(i);
      if(ticket > 0 && OrderGetString(ORDER_SYMBOL) == _Symbol && OrderGetInteger(ORDER_MAGIC) == Magic && OrderGetString(ORDER_COMMENT) == StrategyComment)
         return true;
     }
   return false;
  }
void CloseStrategyPositionsAndOrders()
  {
   CloseStrategyPositions();
   DeleteStrategyOrders();
  }
void CloseStrategyPositions()
  {
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong ticket = PositionGetTicket(i);
      if(ticket > 0 && PositionGetString(POSITION_SYMBOL) == _Symbol && PositionGetInteger(POSITION_MAGIC) == Magic && PositionGetString(POSITION_COMMENT) == StrategyComment)
         trade.PositionClose(ticket);
     }
  }
void DeleteStrategyOrders()
  {
   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      ulong ticket = OrderGetTicket(i);
      if(ticket > 0 && OrderGetString(ORDER_SYMBOL) == _Symbol && OrderGetInteger(ORDER_MAGIC) == Magic && OrderGetString(ORDER_COMMENT) == StrategyComment)
         trade.OrderDelete(ticket);
     }
  }
double MinimumOrderDistance()
  {
   long stopsLevel = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL);
   double pointSize = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   if(stopsLevel <= 0 || pointSize <= 0.0)
      return 0.0;
   return (double)stopsLevel * pointSize;
  }
double NormalizePriceDown(double price)
  {
   double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   if(tickSize <= 0.0)
      return NormalizeDouble(price, _Digits);
   return NormalizeDouble(MathFloor(price / tickSize + 1e-9) * tickSize, _Digits);
  }
double NormalizePriceUp(double price)
  {
   double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   if(tickSize <= 0.0)
      return NormalizeDouble(price, _Digits);
   return NormalizeDouble(MathCeil(price / tickSize - 1e-9) * tickSize, _Digits);
  }
void ExecuteBuyMarket(double riskPercent, double stopLossPercent, string comment)
  {
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double minimumDistance = MinimumOrderDistance();
   double stopLossFraction = stopLossPercent / 100.0;
   double riskFraction = riskPercent / 100.0;
   double sl = NormalizePriceDown(ask * (1.0 - stopLossFraction));
   if(bid - sl < minimumDistance)
      return;
   double lots = CalculateLotsByRisk(ask - sl, riskFraction);
   if(lots <= 0.0)
      return;
   trade.Buy(lots, _Symbol, ask, sl, 0.0, comment);
  }
void ExecuteSellMarket(double riskPercent, double stopLossPercent, string comment)
  {
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double minimumDistance = MinimumOrderDistance();
   double stopLossFraction = stopLossPercent / 100.0;
   double riskFraction = riskPercent / 100.0;
   double sl = NormalizePriceUp(bid * (1.0 + stopLossFraction));
   if(sl - ask < minimumDistance)
      return;
   double lots = CalculateLotsByRisk(sl - bid, riskFraction);
   if(lots <= 0.0)
      return;
   trade.Sell(lots, _Symbol, bid, sl, 0.0, comment);
  }
void ExecuteBuyStop(double price, double riskPercent, double stopLossPercent, string comment)
  {
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double minimumDistance = MinimumOrderDistance();
   price = NormalizePriceUp(price);
   if(price <= ask || price - ask < minimumDistance)
      return;
   double stopLossFraction = stopLossPercent / 100.0;
   double riskFraction = riskPercent / 100.0;
   double sl = NormalizePriceDown(price * (1.0 - stopLossFraction));
   if(price - sl < minimumDistance)
      return;
   double lots = CalculateLotsByRisk(price - sl, riskFraction);
   if(lots <= 0.0)
      return;
   trade.BuyStop(lots, price, _Symbol, sl, 0.0, ORDER_TIME_DAY, 0, comment);
  }
void ExecuteSellStop(double price, double riskPercent, double stopLossPercent, string comment)
  {
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double minimumDistance = MinimumOrderDistance();
   price = NormalizePriceDown(price);
   if(price >= bid || bid - price < minimumDistance)
      return;
   double stopLossFraction = stopLossPercent / 100.0;
   double riskFraction = riskPercent / 100.0;
   double sl = NormalizePriceUp(price * (1.0 + stopLossFraction));
   if(sl - price < minimumDistance)
      return;
   double lots = CalculateLotsByRisk(sl - price, riskFraction);
   if(lots <= 0.0)
      return;
   trade.SellStop(lots, price, _Symbol, sl, 0.0, ORDER_TIME_DAY, 0, comment);
  }
void ExecuteBuyLimit(double price, double riskPercent, double stopLossPercent, string comment)
  {
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double minimumDistance = MinimumOrderDistance();
   price = NormalizePriceDown(price);
   if(price >= ask || ask - price < minimumDistance)
      return;
   double stopLossFraction = stopLossPercent / 100.0;
   double riskFraction = riskPercent / 100.0;
   double sl = NormalizePriceDown(price * (1.0 - stopLossFraction));
   if(price - sl < minimumDistance)
      return;
   double lots = CalculateLotsByRisk(price - sl, riskFraction);
   if(lots <= 0.0)
      return;
   trade.BuyLimit(lots, price, _Symbol, sl, 0.0, ORDER_TIME_DAY, 0, comment);
  }
void ExecuteSellLimit(double price, double riskPercent, double stopLossPercent, string comment)
  {
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double minimumDistance = MinimumOrderDistance();
   price = NormalizePriceUp(price);
   if(price <= bid || price - bid < minimumDistance)
      return;
   double stopLossFraction = stopLossPercent / 100.0;
   double riskFraction = riskPercent / 100.0;
   double sl = NormalizePriceUp(price * (1.0 + stopLossFraction));
   if(sl - price < minimumDistance)
      return;
   double lots = CalculateLotsByRisk(sl - price, riskFraction);
   if(lots <= 0.0)
      return;
   trade.SellLimit(lots, price, _Symbol, sl, 0.0, ORDER_TIME_DAY, 0, comment);
  }
double CalculateLotsByRisk(double stopLossDistance, double riskFraction)
  {
   if(stopLossDistance <= 0.0 || riskFraction <= 0.0)
      return 0.0;
   double riskAmount = AccountInfoDouble(ACCOUNT_BALANCE) * riskFraction;
   double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double lotStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   double minLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double maxLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   if(tickSize <= 0.0 || tickValue <= 0.0 || lotStep <= 0.0)
      return 0.0;
   double moneyPerLotStep = stopLossDistance / tickSize * tickValue * lotStep;
   if(moneyPerLotStep <= 0.0)
      return 0.0;
   double lots = MathFloor(riskAmount / moneyPerLotStep) * lotStep;
   lots = MathMin(lots, maxLot);
   lots = MathMax(lots, minLot);
   return lots;
  }
int CurrentServerMinutes()
  {
   datetime currentTime = TimeTradeServer();
   MqlDateTime timeStruct;
   TimeToStruct(currentTime, timeStruct);
   return timeStruct.hour * 60 + timeStruct.min;
  }

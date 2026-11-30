
#property strict
#property version   "1.10"
#property description "SBPF research: 7-bar pressure reversal, SELL only"


#include <Trade/Trade.mqh>

input ENUM_TIMEFRAMES InpSignalTimeframe = PERIOD_M15; // Signal timeframe; works on any chart symbol
input double InpLots                   = 0.01;        // Preferred fixed lots
input bool   InpUseBrokerMinVolume     = true;        // If requested lots < minimum, use broker minimum (risk check remains)
input int    InpATRPeriod              = 14;          // Wilder ATR length
input int    InpPressureBars           = 7;           // Prior closed bars
input double InpPressureThreshold      = 0.30;        // Mean bullish body pressure
input double InpBodyATR                = 0.70;        // Signal bearish body >= N ATR
input double InpRangeATR               = 0.90;        // Signal range >= N ATR
input double InpCloseAtBottom          = 0.25;        // Signal close location within range
input double InpStopATR                = 2.00;        // Technical SL = N ATR
input double InpRewardRisk             = 1.60;        // TP = R times SL distance
input int    InpHoldBars               = 32;          // Max elapsed signal-timeframe bars
input bool   InpUseStopPriceBounds     = false;       // Optional price-units stop filter (OFF for multi-symbol)
input double InpMinStopPriceUnits      = 5.00;        // Optional min stop in symbol PRICE units
input double InpMaxStopPriceUnits      = 50.00;       // Optional max stop in symbol PRICE units
input double InpMaxCashRisk            = 50.00;       // Estimated maximum loss, ACCOUNT CURRENCY
input ulong  InpMagic                  = 2026112201;  // Unique identifier
input int    InpDeviationPoints        = 100;         // Max entry deviation in broker points

CTrade trade;
int atrHandle = INVALID_HANDLE;
datetime lastObservedBar = 0;

//--- Use the actual symbol tick grid, not a generic pip size.
double SnapPrice(const double price, const bool upward)
{
   const double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   if(tickSize <= 0.0 || !MathIsValidNumber(price)) return 0.0;
   const double scaled = price / tickSize;
   const double grid = (upward ? MathCeil(scaled-1e-10) : MathFloor(scaled+1e-10));
   return NormalizeDouble(grid*tickSize, (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS));
}

//--- Normalize to min + k*step rather than assuming all symbols support 0.01 lots.
double SafeVolume(const double requested)
{
   const double minV = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   const double maxV = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   const double step = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   const double limit = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_LIMIT);
   if(minV <= 0.0 || maxV < minV || step <= 0.0 || requested <= 0.0)
      return 0.0;

   double target = requested;
   if(target < minV)
   {
      if(!InpUseBrokerMinVolume) return 0.0;
      target = minV;
   }
   target = MathMin(target, maxV);
   if(limit > 0.0) target = MathMin(target, limit);
   if(target < minV - 1e-9) return 0.0;
   const double steps = MathFloor((target-minV)/step + 1e-9);
   const double result = NormalizeDouble(minV + steps*step, 8);
   if(result < minV-1e-9 || result > maxV+1e-9 ||
      (limit > 0.0 && result > limit+1e-9)) return 0.0;
   return result;
}

//--- Do not open a SELL on long-only, close-only or unprotected symbols.
bool SymbolAllowsProtectedSell()
{
   const ENUM_SYMBOL_TRADE_MODE mode = (ENUM_SYMBOL_TRADE_MODE)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_MODE);
   if(mode != SYMBOL_TRADE_MODE_FULL && mode != SYMBOL_TRADE_MODE_SHORTONLY)
      return false;
   const int permissions = (int)SymbolInfoInteger(_Symbol, SYMBOL_ORDER_MODE);
   return ((permissions & SYMBOL_ORDER_MARKET) == SYMBOL_ORDER_MARKET &&
           (permissions & SYMBOL_ORDER_SL) == SYMBOL_ORDER_SL &&
           (permissions & SYMBOL_ORDER_TP) == SYMBOL_ORDER_TP);
}

//--- Never modify another EA's or a manual position.
ulong OwnPositionTicket()
{
   for(int p=PositionsTotal()-1; p>=0; --p)
   {
      ulong ticket = PositionGetTicket(p);
      if(ticket == 0 || !PositionSelectByTicket(ticket)) continue;
      if(PositionGetString(POSITION_SYMBOL) == _Symbol &&
         (ulong)PositionGetInteger(POSITION_MAGIC) == InpMagic)
         return ticket;
   }
   return 0;
}

bool AnyPositionOrPendingOrderOnSymbol()
{
   for(int p=PositionsTotal()-1; p>=0; --p)
   {
      ulong ticket = PositionGetTicket(p);
      if(ticket != 0 && PositionSelectByTicket(ticket) &&
         PositionGetString(POSITION_SYMBOL) == _Symbol) return true;
   }
   for(int p=OrdersTotal()-1; p>=0; --p)
   {
      ulong ticket = OrderGetTicket(p);
      if(ticket != 0 && OrderSelect(ticket) &&
         OrderGetString(ORDER_SYMBOL) == _Symbol) return true;
   }
   return false;
}

//--- Prevent signal-bar overlap even after terminal or EA restart.
bool HadOwnExitInSignalBar(const datetime startBar, const datetime endBar)
{
   if(!HistorySelect(startBar, endBar))
   {
      Print("SBPF: HistorySelect failed; entry blocked, error=", GetLastError());
      return true;
   }
   for(int k=HistoryDealsTotal()-1; k>=0; --k)
   {
      ulong deal = HistoryDealGetTicket(k);
      if(deal == 0) continue;
      if(HistoryDealGetString(deal, DEAL_SYMBOL) != _Symbol) continue;
      if((ulong)HistoryDealGetInteger(deal, DEAL_MAGIC) != InpMagic) continue;
      const ENUM_DEAL_ENTRY dir = (ENUM_DEAL_ENTRY)HistoryDealGetInteger(deal, DEAL_ENTRY);
      if(dir == DEAL_ENTRY_OUT || dir == DEAL_ENTRY_OUT_BY || dir == DEAL_ENTRY_INOUT)
         return true;
   }
   return false;
}

bool StopsAllowedForSell(const MqlTick &tick, const double sl, const double tp)
{
   const double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   const double minGap = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL)*point;
   // For a SELL, position is closed by an ASK quote (including the spread).
   return (point > 0.0 && sl > tick.ask && tp < tick.ask &&
           sl >= tick.ask+minGap-1e-10 && tp <= tick.ask-minGap+1e-10);
}

int OnInit()
{
   if(InpSignalTimeframe == PERIOD_CURRENT || PeriodSeconds(InpSignalTimeframe) <= 0 ||
      InpPressureBars < 1 || InpPressureBars > 100 ||
      InpATRPeriod < 2 || InpATRPeriod > 100 || InpLots <= 0.0 ||
      InpPressureThreshold < -1.0 || InpPressureThreshold > 1.0 ||
      InpBodyATR <= 0.0 || InpRangeATR <= 0.0 || InpStopATR <= 0.0 ||
      InpRewardRisk <= 0.0 || InpHoldBars < 1 || InpMaxCashRisk <= 0.0 ||
      InpDeviationPoints < 0 || InpCloseAtBottom < 0.0 || InpCloseAtBottom > 1.0 ||
      (InpUseStopPriceBounds && (InpMinStopPriceUnits <= 0.0 ||
       InpMaxStopPriceUnits < InpMinStopPriceUnits)))
   {
      Print("SBPF: Invalid inputs; check timeframe, volume and risk settings.");
      return INIT_PARAMETERS_INCORRECT;
   }

   const double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   const double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   if(point <= 0.0 || tickSize <= 0.0 || SafeVolume(InpLots) <= 0.0)
   {
      Print("SBPF: Symbol specification/volume is unavailable: ", _Symbol);
      return INIT_FAILED;
   }
   atrHandle = iATR(_Symbol, InpSignalTimeframe, InpATRPeriod);
   if(atrHandle == INVALID_HANDLE) return INIT_FAILED;

   trade.SetExpertMagicNumber(InpMagic);
   trade.SetDeviationInPoints(InpDeviationPoints);
   trade.SetAsyncMode(false);
   if(!trade.SetTypeFillingBySymbol(_Symbol))
   {
      // RETURN is valid for Instant/Request/Exchange execution, but NOT Market execution.
      const ENUM_SYMBOL_TRADE_EXECUTION execMode =
         (ENUM_SYMBOL_TRADE_EXECUTION)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_EXEMODE);
      if(execMode == SYMBOL_TRADE_EXECUTION_MARKET)
      {
         Print("SBPF: Cannot select a supported filling mode for ", _Symbol);
         return INIT_FAILED;
      }
      trade.SetTypeFilling(ORDER_FILLING_RETURN);
   }
   lastObservedBar = iTime(_Symbol, InpSignalTimeframe, 0);
   Print("SBPF ready: symbol=", _Symbol, ", TF=", EnumToString(InpSignalTimeframe),
         ", volume=", DoubleToString(SafeVolume(InpLots), 8),
         ", risk currency=", AccountInfoString(ACCOUNT_CURRENCY),
         ". Strategy is SELL-only; no hour/session filter.");
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   if(atrHandle != INVALID_HANDLE) IndicatorRelease(atrHandle);
}

void OnTick()
{
   datetime bar = iTime(_Symbol, InpSignalTimeframe, 0);
   if(bar == 0) return;
   if(lastObservedBar == 0) { lastObservedBar = bar; return; }
   if(bar == lastObservedBar) return;
   lastObservedBar = bar;

   // Exit after the configured number of elapsed bars; do not re-enter on the exit bar.
   ulong own = OwnPositionTicket();
   if(own != 0)
   {
      if(PositionSelectByTicket(own))
      {
         datetime opened = (datetime)PositionGetInteger(POSITION_TIME);
         const int age = iBarShift(_Symbol, InpSignalTimeframe, opened, false);
         if(age >= InpHoldBars)
         {
            if(!trade.PositionClose(own) || trade.ResultRetcode() != TRADE_RETCODE_DONE)
               Print("SBPF: Time exit failed, retcode=", trade.ResultRetcode());
         }
      }
      return;
   }
   if(AnyPositionOrPendingOrderOnSymbol() || !SymbolAllowsProtectedSell()) return;

   MqlRates rates[];
   ArraySetAsSeries(rates, true);
   const int required = InpPressureBars + 2;
   if(CopyRates(_Symbol, InpSignalTimeframe, 0, required, rates) != required) return;
   // Avoid treating a market closure or gap as a contiguous next-bar entry.
   if(rates[0].time - rates[1].time != PeriodSeconds(InpSignalTimeframe)) return;
   if(HadOwnExitInSignalBar(rates[1].time, rates[0].time - 1)) return;

   double atr[];
   if(CopyBuffer(atrHandle, 0, 1, 1, atr) != 1 || atr[0] <= 0.0 ||
      !MathIsValidNumber(atr[0])) return;
   const double a = atr[0]; // ATR at closed signal bar, not current bar.

   double pressure = 0.0;
   for(int j=2; j<InpPressureBars+2; ++j)
   {
      const double range = MathMax(rates[j].high-rates[j].low, 1e-9);
      pressure += (rates[j].close-rates[j].open)/range;
   }
   pressure /= InpPressureBars;
   const double signalRange = rates[1].high-rates[1].low;
   if(signalRange <= 0.0 || pressure < InpPressureThreshold) return;
   if(rates[1].close >= rates[1].open) return;
   if(rates[1].open-rates[1].close < InpBodyATR*a) return;
   if(signalRange < InpRangeATR*a) return;
   if((rates[1].close-rates[1].low)/signalRange > InpCloseAtBottom) return;
   if(rates[1].close >= rates[2].open) return;

   const double distance = InpStopATR*a;
   // Optional, to reproduce the original gold research bounds: ENABLE 5..50.
   if(InpUseStopPriceBounds &&
      (distance < InpMinStopPriceUnits || distance > InpMaxStopPriceUnits)) return;
   const double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   if(distance < tickSize || !MathIsValidNumber(distance)) return;

   const double lots = SafeVolume(InpLots);
   if(lots <= 0.0) return;
   MqlTick tick;
   if(!SymbolInfoTick(_Symbol, tick) || tick.bid <= 0.0 ||
      tick.ask < tick.bid || tick.ask <= 0.0) return;
   const double expectedEntry = tick.bid;
   const double sl = SnapPrice(expectedEntry+distance, true);
   const double tp = SnapPrice(expectedEntry-InpRewardRisk*distance, false);
   if(sl <= expectedEntry || tp <= 0.0 || tp >= expectedEntry ||
      !StopsAllowedForSell(tick, sl, tp)) return;

   // Risk is calculated in ACCOUNT CURRENCY for any supported MT5 calculation mode.
   double riskPnl = 0.0;
   if(!OrderCalcProfit(ORDER_TYPE_SELL, _Symbol, lots, expectedEntry, sl, riskPnl) ||
      riskPnl >= 0.0 || -riskPnl > InpMaxCashRisk) return;
   double margin = 0.0;
   if(!OrderCalcMargin(ORDER_TYPE_SELL, _Symbol, lots, expectedEntry, margin) ||
      margin > AccountInfoDouble(ACCOUNT_MARGIN_FREE)) return;

   const bool sent = trade.Sell(lots, _Symbol, 0.0, sl, tp, "SBPF multi-symbol");
   const uint rc = trade.ResultRetcode();
   if(!sent || (rc != TRADE_RETCODE_DONE && rc != TRADE_RETCODE_DONE_PARTIAL))
   {
      Print("SBPF: SELL not filled on ", _Symbol, " retcode=", rc,
            " ", trade.ResultRetcodeDescription());
      return;
   }

   // Re-anchor SL/TP to actual fill; fail closed if price or risk no longer fits.
   ulong ticket = OwnPositionTicket();
   if(ticket == 0 || !PositionSelectByTicket(ticket))
   {
      Print("SBPF: Fill acknowledged but own position not found; inspect MT5 Journal.");
      return;
   }
   const double fill = PositionGetDouble(POSITION_PRICE_OPEN);
   const double filledLots = PositionGetDouble(POSITION_VOLUME);
   const double adjustedSL = SnapPrice(fill+distance, true);
   const double adjustedTP = SnapPrice(fill-InpRewardRisk*distance, false);
   double actualPnl = 0.0;
   if(fill <= 0.0 || adjustedTP <= 0.0 ||
      !OrderCalcProfit(ORDER_TYPE_SELL, _Symbol, filledLots, fill, adjustedSL, actualPnl) ||
      actualPnl >= 0.0 || -actualPnl > InpMaxCashRisk)
   {
      Print("SBPF: Actual-fill risk/stop invalid; requesting emergency close.");
      if(!trade.PositionClose(ticket) || trade.ResultRetcode() != TRADE_RETCODE_DONE)
         Print("SBPF: EMERGENCY CLOSE FAILED; inspect MT5 Journal.");
      return;
   }

   // Stop/freeze restrictions can change after execution; do not remove protection.
   if(MathAbs(PositionGetDouble(POSITION_SL)-adjustedSL) >= 0.5*tickSize ||
      MathAbs(PositionGetDouble(POSITION_TP)-adjustedTP) >= 0.5*tickSize)
   {
      MqlTick latest;
      if(!SymbolInfoTick(_Symbol, latest) ||
         !StopsAllowedForSell(latest, adjustedSL, adjustedTP) ||
         !trade.PositionModify(ticket, adjustedSL, adjustedTP) ||
         trade.ResultRetcode() != TRADE_RETCODE_DONE)
      {
         Print("SBPF: Stop adjustment unavailable; requesting emergency close.");
         if(!trade.PositionClose(ticket) || trade.ResultRetcode() != TRADE_RETCODE_DONE)
            Print("SBPF: EMERGENCY CLOSE FAILED; inspect MT5 Journal.");
      }
   }
}
//+------------------------------------------------------------------+

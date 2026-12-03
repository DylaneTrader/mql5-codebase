//+------------------------------------------------------------------+
//|                                          Gaussian_Auto_EA.mq5    |
//|                              Gaussian Channel Breakout EA        |
//|                              https://www.mql5.com/en/users/YOU    |
//+------------------------------------------------------------------+
#property copyright "Your Name"
#property link      "https://www.mql5.com/en/users/YOU"
#property version   "1.00"
#property description "Gaussian-filtered channel EA with ATR bands, RR target and R-multiple trailing."

#include <Trade\Trade.mqh>
#include <Trade\HistoryOrderInfo.mqh>
#include <Trade\PositionInfo.mqh>
#include <Trade\DealInfo.mqh>

enum ENUM_SL_TYPE
  {
   SL_OUTER_BAND,   // Outer Band (Lower for Buy / Upper for Sell)
   SL_MIDDLE_LINE   // Middle Gaussian Filter Line
  };

input group "=== Risk & RR ==="
input double       InpRisk        = 1.0;         // Risk % of balance
input double       InpRR          = 2.0;         // Reward:Risk ratio
input ENUM_SL_TYPE InpSLType      = SL_OUTER_BAND;
input int          InpMagic       = 999;

input group "=== Confirmation ==="
input bool         InpRequireSecondCandle = false;

input group "=== Trailing Stop ==="
input bool         InpUseTrailing           = true;
input double       InpTrailingActivationRR  = 1.0;

input group "=== Gaussian Channel ==="
input int          InpPeriod      = 20;          // Gaussian / ATR period
input double       InpMultiplier  = 2.0;         // Band width multiplier

input group "=== Misc ==="
input bool         InpVerbose     = false;       // Print debug info

CTrade   trade;
int      g_atrHandle = INVALID_HANDLE;
datetime g_lastBarTime = 0;

// Per-position trailing state (keyed by ticket)
struct TrailState
  {
   ulong  ticket;
   double entryPrice;
   double initialSL;
   bool   activated;
  };
TrailState g_trailStates[];

//+------------------------------------------------------------------+
int OnInit()
  {
   trade.SetExpertMagicNumber(InpMagic);
   trade.SetDeviationInPoints(20);
   trade.SetTypeFillingBySymbol(_Symbol);

   g_atrHandle = iATR(_Symbol, _Period, InpPeriod);
   if(g_atrHandle == INVALID_HANDLE)
     {
      Print("Failed to create ATR handle");
      return INIT_FAILED;
     }

   ArrayResize(g_trailStates, 0);
   Print("Gaussian Auto EA v1.00 initialized");
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   if(g_atrHandle != INVALID_HANDLE)
      IndicatorRelease(g_atrHandle);
  }

//+------------------------------------------------------------------+
//| Gaussian filter (first-order EMA approximation of Ehlers filter) |
//+------------------------------------------------------------------+
double CalculateGaussian(double price, double prevGauss, int period)
  {
   double alpha = 2.0 / (period + 1.0);
   return alpha * price + (1.0 - alpha) * prevGauss;
  }

//+------------------------------------------------------------------+
//| Get Gaussian bands for a given shift (0 = current bar)           |
//+------------------------------------------------------------------+
bool GetGaussianBands(int shift, double &middle, double &upper, double &lower)
  {
   int bars = Bars(_Symbol, _Period);
   if(bars < InpPeriod + 20)
      return false;

   // ATR value for this bar
   double atrBuf[];
   if(CopyBuffer(g_atrHandle, 0, shift, 1, atrBuf) != 1)
      return false;
   double atr = atrBuf[0];
   if(atr <= 0.0)
      return false;

   // Need enough history to warm up the Gaussian filter
   int warmup = InpPeriod + 10;
   if(shift + warmup > bars - 1)
      return false;

   double close[];
   if(CopyClose(_Symbol, _Period, shift, warmup + 1, close) != warmup + 1)
      return false;

   // close[] is oldest->newest by default; compute forward
   double gauss = close[0];
   for(int i = 1; i < ArraySize(close); i++)
      gauss = CalculateGaussian(close[i], gauss, InpPeriod);

   middle = gauss;
   upper  = middle + atr * InpMultiplier;
   lower  = middle - atr * InpMultiplier;
   return true;
  }

//+------------------------------------------------------------------+
void OnTick()
  {
   int bars = Bars(_Symbol, _Period);
   if(bars < InpPeriod + 30)
      return;

   datetime curBarTime = iTime(_Symbol, _Period, 0);
   bool newBar = (curBarTime != g_lastBarTime);

   // --- Trailing management runs every tick on existing position ---
   if(InpUseTrailing && PositionExists())
      ManageTrailing();

   if(!newBar)
      return;

   g_lastBarTime = curBarTime;

   // --- Signal evaluation only on new bar ---
   double close1 = iClose(_Symbol, _Period, 1);
   double open1  = iOpen (_Symbol, _Period, 1);
   double close0 = iClose(_Symbol, _Period, 0);

   double gMid1, gUp1, gDn1, gMid0, gUp0, gDn0;
   if(!GetGaussianBands(1, gMid1, gUp1, gDn1)) return;
   if(!GetGaussianBands(0, gMid0, gUp0, gDn0)) return;

   if(InpVerbose)
      PrintFormat("Upper=%.5f Mid=%.5f Lower=%.5f Close1=%.5f",
                  gUp1, gMid1, gDn1, close1);

   // --- Skip if position already exists ---
   if(PositionExists())
      return;

   // --- BUY: candle opened inside/below upper band and closed above it ---
   bool buySignal  = (close1 > gUp1 && open1 < gUp1);
   // --- SELL: candle opened inside/above lower band and closed below it ---
   bool sellSignal = (close1 < gDn1 && open1 > gDn1);

   // --- Optional confirmation on current candle ---
   if(InpRequireSecondCandle)
     {
      if(buySignal  && !(close0 > gUp0)) buySignal  = false;
      if(sellSignal && !(close0 < gDn0)) sellSignal = false;
     }

   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);

   if(buySignal)
     {
      double sl = (InpSLType == SL_OUTER_BAND) ? gDn0 : gMid0;
      sl = NormalizeDouble(sl, _Digits);
      if(sl >= ask)
         sl = NormalizeDouble(ask - 50 * _Point, _Digits);
      double slDist = ask - sl;
      if(slDist <= 0) return;
      double tp = NormalizeDouble(ask + slDist * InpRR, _Digits);
      ExecuteTrade(ORDER_TYPE_BUY, ask, sl, tp);
     }
   else if(sellSignal)
     {
      double sl = (InpSLType == SL_OUTER_BAND) ? gUp0 : gMid0;
      sl = NormalizeDouble(sl, _Digits);
      if(sl <= bid)
         sl = NormalizeDouble(bid + 50 * _Point, _Digits);
      double slDist = sl - bid;
      if(slDist <= 0) return;
      double tp = NormalizeDouble(bid - slDist * InpRR, _Digits);
      ExecuteTrade(ORDER_TYPE_SELL, bid, sl, tp);
     }
  }

//+------------------------------------------------------------------+
bool PositionExists()
  {
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0) continue;
      if(PositionGetInteger(POSITION_MAGIC) == InpMagic &&
         PositionGetString(POSITION_SYMBOL) == _Symbol)
         return true;
     }
   return false;
  }

//+------------------------------------------------------------------+
//| Find & return our position's ticket (0 if none)                  |
//+------------------------------------------------------------------+
ulong FindOurPosition()
  {
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0) continue;
      if(PositionGetInteger(POSITION_MAGIC) == InpMagic &&
         PositionGetString(POSITION_SYMBOL) == _Symbol)
         return ticket;
     }
   return 0;
  }

//+------------------------------------------------------------------+
//| Per-ticket trail state helpers                                   |
//+------------------------------------------------------------------+
int FindTrailState(ulong ticket)
  {
   for(int i = 0; i < ArraySize(g_trailStates); i++)
      if(g_trailStates[i].ticket == ticket)
         return i;
   return -1;
  }

int EnsureTrailState(ulong ticket, double entry, double sl)
  {
   int idx = FindTrailState(ticket);
   if(idx >= 0) return idx;
   int n = ArraySize(g_trailStates);
   ArrayResize(g_trailStates, n + 1);
   g_trailStates[n].ticket     = ticket;
   g_trailStates[n].entryPrice = entry;
   g_trailStates[n].initialSL  = sl;
   g_trailStates[n].activated  = false;
   return n;
  }

void PruneClosedTrailStates()
  {
   for(int i = ArraySize(g_trailStates) - 1; i >= 0; i--)
     {
      if(!PositionSelectByTicket(g_trailStates[i].ticket))
        {
         for(int j = i; j < ArraySize(g_trailStates) - 1; j++)
            g_trailStates[j] = g_trailStates[j + 1];
         ArrayResize(g_trailStates, ArraySize(g_trailStates) - 1);
        }
     }
  }

//+------------------------------------------------------------------+
void ManageTrailing()
  {
   ulong ticket = FindOurPosition();
   if(ticket == 0)
     {
      PruneClosedTrailStates();
      return;
     }
   if(!PositionSelectByTicket(ticket)) return;

   ENUM_POSITION_TYPE posType =
      (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
   double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
   double currentSL = PositionGetDouble(POSITION_SL);
   double currentTP = PositionGetDouble(POSITION_TP);

   int idx = EnsureTrailState(ticket, openPrice,
                              (currentSL > 0 ? currentSL : openPrice));
   if(idx < 0) return;

   double entry = g_trailStates[idx].entryPrice;
   double initSL = g_trailStates[idx].initialSL;
   double slDist = MathAbs(entry - initSL);
   if(slDist <= 0) return;

   double mid, up, dn;
   if(!GetGaussianBands(0, mid, up, dn)) return;

   double price = (posType == POSITION_TYPE_BUY)
                  ? SymbolInfoDouble(_Symbol, SYMBOL_BID)
                  : SymbolInfoDouble(_Symbol, SYMBOL_ASK);

   double profit = (posType == POSITION_TYPE_BUY)
                   ? (price - entry) : (entry - price);
   double rr = profit / slDist;

   if(!g_trailStates[idx].activated && rr >= InpTrailingActivationRR)
      g_trailStates[idx].activated = true;

   if(!g_trailStates[idx].activated) return;

   double newSL = (posType == POSITION_TYPE_BUY)
                  ? ((InpSLType == SL_OUTER_BAND) ? dn : mid)
                  : ((InpSLType == SL_OUTER_BAND) ? up : mid);
   newSL = NormalizeDouble(newSL, _Digits);

   if(posType == POSITION_TYPE_BUY)
     {
      if(newSL > currentSL && newSL < price)
         if(trade.PositionModify(ticket, newSL, currentTP) && InpVerbose)
            PrintFormat("Trail BUY SL -> %.5f", newSL);
     }
   else
     {
      if((newSL < currentSL || currentSL == 0) && newSL > price)
         if(trade.PositionModify(ticket, newSL, currentTP) && InpVerbose)
            PrintFormat("Trail SELL SL -> %.5f", newSL);
     }
  }

//+------------------------------------------------------------------+
void ExecuteTrade(ENUM_ORDER_TYPE type, double price, double sl, double tp)
  {
   double slDist = MathAbs(price - sl);
   if(slDist <= 0) return;

   double tickVal  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   if(tickVal <= 0 || tickSize <= 0) return;

   double riskAmount = AccountInfoDouble(ACCOUNT_BALANCE) * (InpRisk / 100.0);
   double lot = riskAmount / ((slDist / tickSize) * tickVal);

   double step = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   double vmin = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double vmax = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   
   lot = MathFloor(lot / step) * step;
   lot = MathMax(lot, vmin);
   lot = MathMin(lot, vmax);
   lot = NormalizeDouble(lot, 2);

   // --- Core: Actively check margin ---
   double marginRequired = 0;
   if(OrderCalcMargin(type, _Symbol, lot, price, marginRequired)) 
     {
      // If required margin > free margin, skip directly
      if(marginRequired > AccountInfoDouble(ACCOUNT_MARGIN_FREE)) 
        {
         Print("Validation skip: Not enough free margin. Required: ", marginRequired, " Free: ", AccountInfoDouble(ACCOUNT_MARGIN_FREE));
         return; // Key: return directly, do not send the order
        }
     }
   else
     {
      Print("OrderCalcMargin failed, error: ", GetLastError());
      return;
     }

   bool ok = (type == ORDER_TYPE_BUY)
             ? trade.Buy(lot, _Symbol, price, sl, tp)
             : trade.Sell(lot, _Symbol, price, sl, tp);

   if(ok)
     {
      if(InpVerbose)
         PrintFormat("%s %.2f @ %.5f SL=%.5f TP=%.5f",
                     (type == ORDER_TYPE_BUY ? "BUY" : "SELL"),
                     lot, price, sl, tp);
     }
   else
      PrintFormat("%s failed: retcode=%d (%s)",
                  (type == ORDER_TYPE_BUY ? "BUY" : "SELL"),
                  trade.ResultRetcode(), trade.ResultRetcodeDescription());
  }
//+------------------------------------------------------------------+
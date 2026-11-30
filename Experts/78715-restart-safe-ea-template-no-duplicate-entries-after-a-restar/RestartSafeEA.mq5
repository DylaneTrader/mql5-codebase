//+------------------------------------------------------------------+
//|                                                RestartSafeEA.mq5 |
//|  Template EA showing safe-execution practices:                   |
//|   - signals only on closed bars, once per bar                    |
//|   - last processed bar stored in a terminal global variable, so  |
//|     a restart of MT5/VPS never repeats a signal                  |
//|   - one position per symbol + magic, recognised after restart    |
//|   - spread filter, stop-level check, volume normalisation        |
//|   - every decision written to the Experts log                    |
//|  The demo signal is a simple moving-average cross: replace       |
//|  GetSignal() with your own rules.                                |
//|  Educational template: not a profitable strategy.                |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Connect Funded - Jefry Rodriguez"
#property version   "1.00"
#property description "Restart-safe EA template: closed-bar signals, no duplicate entries after a terminal or VPS restart, spread and stop-level checks, normalised volume and a log line for every decision."
#property description "Demo signal: moving-average cross. Replace GetSignal() with your own rules. Not a profitable strategy."

#include <Trade\Trade.mqh>

input group "Signal (demo)"
input int             InpFastMA     = 20;          // Fast MA period
input int             InpSlowMA     = 50;          // Slow MA period
input ENUM_MA_METHOD  InpMAMethod   = MODE_EMA;    // MA method
input group "Orders"
input double          InpLots       = 0.10;        // Lot size
input int             InpSLPoints   = 200;         // Stop loss (points, 0 = none)
input int             InpTPPoints   = 400;         // Take profit (points, 0 = none)
input int             InpMaxSpread  = 25;          // Max spread (points)
input ulong           InpMagic      = 260221;      // Magic number
input ulong           InpSlippage   = 10;          // Max deviation (points)

CTrade  trade;
int     hFast = INVALID_HANDLE, hSlow = INVALID_HANDLE;
string  gvName;

//+------------------------------------------------------------------+
//| Unique global-variable name for this symbol / timeframe / magic  |
//+------------------------------------------------------------------+
string StateName()
  {
   return(StringFormat("RSEA_%s_%d_%I64u_lastbar", _Symbol, (int)_Period, InpMagic));
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpFastMA >= InpSlowMA)
     {
      Print("RestartSafeEA: fast MA must be shorter than slow MA.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   hFast = iMA(_Symbol, _Period, InpFastMA, 0, InpMAMethod, PRICE_CLOSE);
   hSlow = iMA(_Symbol, _Period, InpSlowMA, 0, InpMAMethod, PRICE_CLOSE);
   if(hFast == INVALID_HANDLE || hSlow == INVALID_HANDLE)
      return(INIT_FAILED);

   trade.SetExpertMagicNumber(InpMagic);
   trade.SetDeviationInPoints(InpSlippage);
   trade.SetTypeFillingBySymbol(_Symbol);

   gvName = StateName();
   if(GlobalVariableCheck(gvName))
      PrintFormat("RestartSafeEA: resumed, last processed bar %s", TimeToString((datetime)GlobalVariableGet(gvName)));
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   if(hFast != INVALID_HANDLE)
      IndicatorRelease(hFast);
   if(hSlow != INVALID_HANDLE)
      IndicatorRelease(hSlow);
  }

//+------------------------------------------------------------------+
//| Demo signal on closed bars: +1 buy, -1 sell, 0 none              |
//+------------------------------------------------------------------+
int GetSignal()
  {
   double f[2], s[2];
   if(CopyBuffer(hFast, 0, 1, 2, f) != 2 || CopyBuffer(hSlow, 0, 1, 2, s) != 2)
      return(0);
   // index 1 = last closed bar, index 0 = the bar before it
   if(f[0] <= s[0] && f[1] > s[1])
      return(+1);
   if(f[0] >= s[0] && f[1] < s[1])
      return(-1);
   return(0);
  }

//+------------------------------------------------------------------+
//| Is there already a position of this EA on this symbol?           |
//+------------------------------------------------------------------+
bool HasOwnPosition()
  {
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0)
         continue;
      if(PositionGetString(POSITION_SYMBOL) == _Symbol &&
         (ulong)PositionGetInteger(POSITION_MAGIC) == InpMagic)
         return(true);
     }
   return(false);
  }

//+------------------------------------------------------------------+
double NormalizedLots(const double lots)
  {
   double vmin  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double vmax  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   double vstep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   if(vstep <= 0.0)
      vstep = vmin;
   double v = MathFloor(lots / vstep) * vstep;
   return(MathMax(vmin, MathMin(vmax, v)));
  }

//+------------------------------------------------------------------+
//| Stop distance respecting the broker minimum (stops level)        |
//+------------------------------------------------------------------+
int SafeDistance(const int points)
  {
   if(points <= 0)
      return(0);
   int minPts = (int)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL);
   return(MathMax(points, minPts + 1));
  }

//+------------------------------------------------------------------+
void OnTick()
  {
   datetime barTime = iTime(_Symbol, _Period, 1);   // last closed bar
   if(barTime == 0)
      return;
   if(GlobalVariableCheck(gvName) && (datetime)GlobalVariableGet(gvName) >= barTime)
      return;                                        // already processed (also after restart)

   int signal = GetSignal();
   GlobalVariableSet(gvName, (double)barTime);       // mark before acting: never twice
   if(signal == 0)
      return;

   string dir = (signal > 0) ? "BUY" : "SELL";
   if(HasOwnPosition())
     {
      PrintFormat("RestartSafeEA: %s signal on %s skipped, position already open", dir, TimeToString(barTime));
      return;
     }
   long spread = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   if(spread > InpMaxSpread)
     {
      PrintFormat("RestartSafeEA: %s signal skipped, spread %d > %d", dir, (int)spread, InpMaxSpread);
      return;
     }

   double lots = NormalizedLots(InpLots);
   ENUM_ORDER_TYPE type = (signal > 0) ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
   double price = SymbolInfoDouble(_Symbol, (signal > 0) ? SYMBOL_ASK : SYMBOL_BID);
   double margin = 0.0;
   if(!OrderCalcMargin(type, _Symbol, lots, price, margin) || margin > AccountInfoDouble(ACCOUNT_MARGIN_FREE))
     {
      PrintFormat("RestartSafeEA: %s signal skipped, not enough free margin for %.2f lots", dir, lots);
      return;
     }
   int slPts = SafeDistance(InpSLPoints), tpPts = SafeDistance(InpTPPoints);
   bool ok;
   if(signal > 0)
     {
      double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
      double sl = slPts > 0 ? NormalizeDouble(ask - slPts * _Point, _Digits) : 0.0;
      double tp = tpPts > 0 ? NormalizeDouble(ask + tpPts * _Point, _Digits) : 0.0;
      ok = trade.Buy(lots, _Symbol, ask, sl, tp, "RSEA buy");
     }
   else
     {
      double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
      double sl = slPts > 0 ? NormalizeDouble(bid + slPts * _Point, _Digits) : 0.0;
      double tp = tpPts > 0 ? NormalizeDouble(bid - tpPts * _Point, _Digits) : 0.0;
      ok = trade.Sell(lots, _Symbol, bid, sl, tp, "RSEA sell");
     }
   PrintFormat("RestartSafeEA: %s %.2f lots -> %s (retcode %u, %s)", dir, lots, ok ? "sent" : "FAILED",
               trade.ResultRetcode(), trade.ResultRetcodeDescription());
  }
//+------------------------------------------------------------------+

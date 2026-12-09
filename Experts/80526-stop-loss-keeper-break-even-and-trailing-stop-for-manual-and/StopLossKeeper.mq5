//+------------------------------------------------------------------+
//|                                              StopLossKeeper.mq5  |
//|                                                          Fiddich |
//+------------------------------------------------------------------+
//| Trade-management utility. It does not decide entries.            |
//|                                                                  |
//| For every open position that matches the filters it:             |
//|  1. moves the stop loss to the open price (+ an offset) once the |
//|     position is a given number of points in profit (break-even)  |
//|  2. trails the stop loss behind the price, by a fixed distance   |
//|     in points or by a multiple of ATR                            |
//|                                                                  |
//| The stop loss is only ever tightened, never loosened.            |
//| Broker limits (stops level, freeze level, tick size) are checked |
//| before each modification, and a failed modification is retried   |
//| after a short pause instead of on every tick.                    |
//|                                                                  |
//| Works with manual trades (magic 0) and with trades opened by     |
//| other EAs (filter by magic number). Hedging and netting accounts.|
//|                                                                  |
//| On live and demo accounts this EA never opens or closes trades.  |
//| In the Strategy Tester only, it can open simple demo trades so   |
//| that the stop-loss management can be watched in visual mode.     |
//+------------------------------------------------------------------+
#define SLK_VER "1.01"
#define SLK_TAG "SLK"
#property copyright "Fiddich"
#property version   SLK_VER
#property description "Stop Loss Keeper: moves the stop loss to break-even and trails it (fixed points or ATR)."
#property description "Manages manual trades and trades of other EAs, filtered by symbol and magic number."
#property description "Never opens trades on a real or demo account (demo trades only in the Strategy Tester)."

#include <Trade\Trade.mqh>

enum ENUM_SLK_SCOPE
  {
   SLK_SCOPE_CHART = 0,   // Chart symbol only
   SLK_SCOPE_ALL   = 1    // All symbols
  };

enum ENUM_SLK_TRAIL
  {
   SLK_TRAIL_OFF    = 0,  // Off
   SLK_TRAIL_POINTS = 1,  // Fixed distance in points
   SLK_TRAIL_ATR    = 2   // ATR x multiplier
  };

input group "Which positions to manage"
input ENUM_SLK_SCOPE  InpScope         = SLK_SCOPE_CHART;   // Symbols
input long            InpMagic         = -1;                // Magic number (-1 = all, 0 = manual trades only)

input group "Break-even"
input bool            InpUseBreakEven  = true;              // Use break-even
input int             InpBETriggerPts  = 200;               // Profit in points that triggers break-even
input int             InpBEOffsetPts   = 20;                // Points beyond the open price to lock in (covers costs)

input group "Trailing stop"
input ENUM_SLK_TRAIL  InpTrailMode     = SLK_TRAIL_POINTS;  // Trailing mode
input int             InpTrailStartPts = 300;               // Profit in points before trailing starts
input int             InpTrailDistPts  = 200;               // Distance from price in points (fixed mode)
input ENUM_TIMEFRAMES InpATRTimeframe  = PERIOD_H1;         // ATR timeframe (ATR mode)
input int             InpATRPeriod     = 14;                // ATR period (ATR mode)
input double          InpATRMult       = 2.0;               // ATR multiplier (ATR mode)
input int             InpTrailStepPts  = 20;                // Minimum improvement in points per modification

input group "Other"
input int             InpTimerSec      = 1;                 // Also check every N seconds (0 = on ticks only)
input int             InpRetrySec      = 10;                // Wait after a failed modification (seconds)
input bool            InpShowPanel     = true;              // Show status on the chart

input group "Strategy Tester only (ignored on real and demo accounts)"
input bool            InpTesterDemo    = true;              // Open demo trades in the tester
input double          InpDemoLots      = 0.01;              // Demo trade volume (fitted to the symbol's volume limits)
input int             InpDemoSLPts     = 500;               // Demo trade initial stop loss in points (0 = none)

CTrade g_trade;

// ATR handles, one per symbol (created on demand, released in OnDeinit)
string g_atrSym[];
int    g_atrHandle[];

// Tickets whose last modification failed, and when (retry pause)
ulong    g_failTicket[];
datetime g_failTime[];

// Panel information
int    g_managed   = 0;
string g_lastAction = "none yet";

//+------------------------------------------------------------------+
//| True when running in the Strategy Tester                         |
//+------------------------------------------------------------------+
bool IsTester()
  {
   return(MQLInfoInteger(MQL_TESTER) != 0);
  }

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpBETriggerPts < 0 || InpBEOffsetPts < 0 || InpTrailStartPts < 0 ||
      InpTrailDistPts < 0 || InpTrailStepPts < 0 || InpATRPeriod <= 0 || InpATRMult <= 0.0)
     {
      Print("[", SLK_TAG, "] Invalid input: points must be >= 0, ATR period and multiplier must be > 0");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpUseBreakEven && InpBEOffsetPts >= InpBETriggerPts)
     {
      Print("[", SLK_TAG, "] Invalid input: break-even offset must be smaller than the break-even trigger");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpTrailMode == SLK_TRAIL_POINTS && InpTrailDistPts <= 0)
     {
      Print("[", SLK_TAG, "] Invalid input: trailing distance must be > 0 in fixed mode");
      return(INIT_PARAMETERS_INCORRECT);
     }

   g_trade.SetExpertMagicNumber(InpMagic > 0 ? (ulong)InpMagic : 0);
   g_trade.SetDeviationInPoints(10);
   g_trade.SetAsyncMode(false);

   if(InpTimerSec > 0)
      EventSetTimer(InpTimerSec);

   PrintFormat("[%s] version=%s started. scope=%s magic=%I64d breakEven=%s trigger=%d offset=%d trail=%s start=%d dist=%d atr=%s/%d x%.2f step=%d tester=%s",
               SLK_TAG, SLK_VER, (InpScope == SLK_SCOPE_ALL ? "all" : _Symbol), InpMagic,
               (InpUseBreakEven ? "on" : "off"), InpBETriggerPts, InpBEOffsetPts,
               EnumToString(InpTrailMode), InpTrailStartPts, InpTrailDistPts,
               EnumToString(InpATRTimeframe), InpATRPeriod, InpATRMult, InpTrailStepPts,
               (IsTester() ? "yes" : "no"));

   ManageAll();
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   for(int i = 0; i < ArraySize(g_atrHandle); i++)
      if(g_atrHandle[i] != INVALID_HANDLE)
         IndicatorRelease(g_atrHandle[i]);
   ArrayResize(g_atrSym, 0);
   ArrayResize(g_atrHandle, 0);
   Comment("");
  }

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
   if(IsTester() && InpTesterDemo)
      TesterDemoTrade();
   ManageAll();
  }

//+------------------------------------------------------------------+
//| Timer function: also check between ticks                         |
//+------------------------------------------------------------------+
void OnTimer()
  {
   ManageAll();
  }

//+------------------------------------------------------------------+
//| Walk through all open positions and manage the matching ones     |
//+------------------------------------------------------------------+
void ManageAll()
  {
   int managed = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0)
         continue;
      if(!IsTarget())
         continue;
      managed++;
      ManagePosition(ticket);
     }
   g_managed = managed;
   if(InpShowPanel)
      DrawPanel();
  }

//+------------------------------------------------------------------+
//| Is the currently selected position one we should manage?         |
//+------------------------------------------------------------------+
bool IsTarget()
  {
   if(InpScope == SLK_SCOPE_CHART && PositionGetString(POSITION_SYMBOL) != _Symbol)
      return(false);
   if(InpMagic >= 0 && PositionGetInteger(POSITION_MAGIC) != InpMagic)
      return(false);
   return(true);
  }

//+------------------------------------------------------------------+
//| Manage one position (already selected by PositionGetTicket)      |
//+------------------------------------------------------------------+
void ManagePosition(const ulong ticket)
  {
   if(InRetryPause(ticket))
      return;

   string sym    = PositionGetString(POSITION_SYMBOL);
   long   type   = PositionGetInteger(POSITION_TYPE);
   double open   = PositionGetDouble(POSITION_PRICE_OPEN);
   double curSL  = PositionGetDouble(POSITION_SL);
   double curTP  = PositionGetDouble(POSITION_TP);
   bool   isBuy  = (type == POSITION_TYPE_BUY);

   double point  = SymbolInfoDouble(sym, SYMBOL_POINT);
   double bid    = SymbolInfoDouble(sym, SYMBOL_BID);
   double ask    = SymbolInfoDouble(sym, SYMBOL_ASK);
   if(point <= 0.0 || bid <= 0.0 || ask <= 0.0)
      return;

   // A buy closes at the bid, a sell closes at the ask
   double price     = isBuy ? bid : ask;
   double profitPts = isBuy ? (price - open) / point : (open - price) / point;

   double newSL  = 0.0;
   string reason = "";

   // 1. Break-even
   if(InpUseBreakEven && profitPts >= InpBETriggerPts)
     {
      double beSL = isBuy ? open + InpBEOffsetPts * point : open - InpBEOffsetPts * point;
      if(IsBetter(isBuy, beSL, curSL))
        {
         newSL  = beSL;
         reason = "BreakEven";
        }
     }

   // 2. Trailing stop
   if(InpTrailMode != SLK_TRAIL_OFF && profitPts >= InpTrailStartPts)
     {
      double dist = 0.0;
      if(InpTrailMode == SLK_TRAIL_POINTS)
         dist = InpTrailDistPts * point;
      else
         dist = GetATR(sym) * InpATRMult;

      if(dist > 0.0)
        {
         double trSL = isBuy ? price - dist : price + dist;
         // Trailing must improve the current stop by at least the step
         double ref  = curSL;
         bool   stepOk = (ref == 0.0) ||
                         (isBuy ? trSL >= ref + InpTrailStepPts * point
                                : trSL <= ref - InpTrailStepPts * point);
         if(stepOk && IsBetter(isBuy, trSL, curSL) && (newSL == 0.0 || IsBetter(isBuy, trSL, newSL)))
           {
            newSL  = trSL;
            reason = "Trail";
           }
        }
     }

   if(newSL == 0.0)
      return;

   newSL = NormalizePrice(sym, newSL);

   // Broker limit: the stop must be at least STOPS_LEVEL points away from the price
   long   stopsLevel = SymbolInfoInteger(sym, SYMBOL_TRADE_STOPS_LEVEL);
   double minDist    = (stopsLevel + 1) * point;
   if(isBuy && newSL > price - minDist)
      newSL = NormalizePrice(sym, price - minDist);
   if(!isBuy && newSL < price + minDist)
      newSL = NormalizePrice(sym, price + minDist);
   if(!IsBetter(isBuy, newSL, curSL))
      return;   // after respecting the stops level there is nothing to improve

   // Broker limit: no modification while SL or TP is inside the freeze level
   long   freezeLevel = SymbolInfoInteger(sym, SYMBOL_TRADE_FREEZE_LEVEL);
   double freezeDist  = freezeLevel * point;
   if(freezeLevel > 0)
     {
      if(curSL > 0.0 && MathAbs(price - curSL) <= freezeDist)
         return;
      if(curTP > 0.0 && MathAbs(curTP - price) <= freezeDist)
         return;
     }

   if(g_trade.PositionModify(ticket, newSL, curTP))
     {
      ClearRetry(ticket);
      g_lastAction = StringFormat("%s %s #%I64u SL %s (%s)",
                                  TimeToString(TimeCurrent(), TIME_DATE | TIME_SECONDS), sym, ticket,
                                  DoubleToString(newSL, (int)SymbolInfoInteger(sym, SYMBOL_DIGITS)), reason);
      PrintFormat("[%s][%s][MODIFY] reason=%s ticket=%I64u side=%s open=%.5f oldSL=%.5f newSL=%.5f price=%.5f profitPts=%.0f",
                  SLK_TAG, sym, reason, ticket, (isBuy ? "buy" : "sell"), open, curSL, newSL, price, profitPts);
     }
   else
     {
      SetRetry(ticket);
      PrintFormat("[%s][%s][MODIFY] reason=%sFailed ticket=%I64u newSL=%.5f price=%.5f retcode=%u (%s) retryIn=%ds",
                  SLK_TAG, sym, reason, ticket, newSL, price, g_trade.ResultRetcode(),
                  g_trade.ResultRetcodeDescription(), InpRetrySec);
     }
  }

//+------------------------------------------------------------------+
//| Is candidate a tighter (better) stop than current? 0 = no stop   |
//+------------------------------------------------------------------+
bool IsBetter(const bool isBuy, const double candidate, const double current)
  {
   if(candidate <= 0.0)
      return(false);
   if(current == 0.0)
      return(true);
   return(isBuy ? candidate > current : candidate < current);
  }

//+------------------------------------------------------------------+
//| Round a price to the symbol tick size                            |
//+------------------------------------------------------------------+
double NormalizePrice(const string sym, const double price)
  {
   double tick   = SymbolInfoDouble(sym, SYMBOL_TRADE_TICK_SIZE);
   int    digits = (int)SymbolInfoInteger(sym, SYMBOL_DIGITS);
   if(tick > 0.0)
      return(NormalizeDouble(MathRound(price / tick) * tick, digits));
   return(NormalizeDouble(price, digits));
  }

//+------------------------------------------------------------------+
//| Fit a volume to the symbol's minimum, maximum and volume step    |
//+------------------------------------------------------------------+
double NormalizeVolume(const string sym, const double lots)
  {
   double vmin  = SymbolInfoDouble(sym, SYMBOL_VOLUME_MIN);
   double vmax  = SymbolInfoDouble(sym, SYMBOL_VOLUME_MAX);
   double vstep = SymbolInfoDouble(sym, SYMBOL_VOLUME_STEP);
   double v = lots;
   if(vstep > 0.0)
      v = MathFloor(v / vstep + 1e-9) * vstep;
   if(v < vmin)
      v = vmin;
   if(vmax > 0.0 && v > vmax)
      v = vmax;
   int stepDigits = 0;
   if(vstep > 0.0)
      stepDigits = (int)MathMax(0.0, MathCeil(-MathLog10(vstep) - 1e-9));
   return(NormalizeDouble(v, stepDigits));
  }

//+------------------------------------------------------------------+
//| ATR of the last closed bar (0 if not ready yet)                  |
//+------------------------------------------------------------------+
double GetATR(const string sym)
  {
   int idx = -1;
   for(int i = 0; i < ArraySize(g_atrSym); i++)
      if(g_atrSym[i] == sym)
        {
         idx = i;
         break;
        }
   if(idx < 0)
     {
      int h = iATR(sym, InpATRTimeframe, InpATRPeriod);
      if(h == INVALID_HANDLE)
        {
         PrintFormat("[%s][%s][ATR] reason=HandleFailed error=%d", SLK_TAG, sym, GetLastError());
         return(0.0);
        }
      idx = ArraySize(g_atrSym);
      ArrayResize(g_atrSym, idx + 1);
      ArrayResize(g_atrHandle, idx + 1);
      g_atrSym[idx]    = sym;
      g_atrHandle[idx] = h;
     }
   double buf[1];
   if(CopyBuffer(g_atrHandle[idx], 0, 1, 1, buf) != 1)
      return(0.0);
   return(buf[0]);
  }

//+------------------------------------------------------------------+
//| Retry pause after a failed modification                          |
//+------------------------------------------------------------------+
bool InRetryPause(const ulong ticket)
  {
   for(int i = 0; i < ArraySize(g_failTicket); i++)
      if(g_failTicket[i] == ticket)
         return(TimeCurrent() - g_failTime[i] < InpRetrySec);
   return(false);
  }

//+------------------------------------------------------------------+
//| Remember that a modification of this ticket has just failed      |
//+------------------------------------------------------------------+
void SetRetry(const ulong ticket)
  {
   for(int i = 0; i < ArraySize(g_failTicket); i++)
      if(g_failTicket[i] == ticket)
        {
         g_failTime[i] = TimeCurrent();
         return;
        }
   // keep the list short: drop it when it grows (only a pause, safe to forget)
   if(ArraySize(g_failTicket) >= 200)
     {
      ArrayResize(g_failTicket, 0);
      ArrayResize(g_failTime, 0);
     }
   int n = ArraySize(g_failTicket);
   ArrayResize(g_failTicket, n + 1);
   ArrayResize(g_failTime, n + 1);
   g_failTicket[n] = ticket;
   g_failTime[n]   = TimeCurrent();
  }

//+------------------------------------------------------------------+
//| Forget the retry pause after a successful modification           |
//+------------------------------------------------------------------+
void ClearRetry(const ulong ticket)
  {
   for(int i = 0; i < ArraySize(g_failTicket); i++)
      if(g_failTicket[i] == ticket)
        {
         g_failTime[i] = 0;
         return;
        }
  }

//+------------------------------------------------------------------+
//| Status panel                                                     |
//+------------------------------------------------------------------+
void DrawPanel()
  {
   string magic = (InpMagic < 0 ? "all" : (InpMagic == 0 ? "manual trades only" : IntegerToString(InpMagic)));
   string be    = InpUseBreakEven ? StringFormat("at +%d pts, lock +%d pts", InpBETriggerPts, InpBEOffsetPts) : "off";
   string tr    = "off";
   if(InpTrailMode == SLK_TRAIL_POINTS)
      tr = StringFormat("%d pts behind price, after +%d pts, step %d pts", InpTrailDistPts, InpTrailStartPts, InpTrailStepPts);
   else
      if(InpTrailMode == SLK_TRAIL_ATR)
         tr = StringFormat("ATR(%d, %s) x %.2f behind price, after +%d pts, step %d pts",
                           InpATRPeriod, StringSubstr(EnumToString(InpATRTimeframe), 7), InpATRMult,
                           InpTrailStartPts, InpTrailStepPts);
   Comment(StringFormat("Stop Loss Keeper %s\n"
                        "Symbols: %s   Magic: %s\n"
                        "Break-even: %s\n"
                        "Trailing: %s\n"
                        "Positions managed: %d\n"
                        "Last change: %s",
                        SLK_VER, (InpScope == SLK_SCOPE_ALL ? "all" : _Symbol), magic,
                        be, tr, g_managed, g_lastAction));
  }

//+------------------------------------------------------------------+
//| Strategy Tester only: open one simple demo trade per new bar     |
//| when there is none, alternating buy and sell. This is NOT a      |
//| trading strategy; it only gives the manager positions to manage. |
//+------------------------------------------------------------------+
void TesterDemoTrade()
  {
   if(!IsTester())
      return;   // never trade outside the tester

   static datetime lastBar = 0;
   static bool     nextBuy = true;
   datetime bar = iTime(_Symbol, PERIOD_CURRENT, 0);
   if(bar == 0 || bar == lastBar)
      return;
   lastBar = bar;

   long demoMagic = (InpMagic > 0 ? InpMagic : 0);
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      if(PositionGetTicket(i) == 0)
         continue;
      if(PositionGetString(POSITION_SYMBOL) == _Symbol && PositionGetInteger(POSITION_MAGIC) == demoMagic)
         return;   // one demo trade at a time
     }

   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   double ask   = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid   = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double price = nextBuy ? ask : bid;
   double sl    = 0.0;
   if(InpDemoSLPts > 0)
      sl = NormalizePrice(_Symbol, nextBuy ? price - InpDemoSLPts * point : price + InpDemoSLPts * point);

   double lots = NormalizeVolume(_Symbol, InpDemoLots);   // the symbol may not allow the input volume
   double need = 0.0;
   ENUM_ORDER_TYPE ot = nextBuy ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
   if(!OrderCalcMargin(ot, _Symbol, lots, price, need) || need > AccountInfoDouble(ACCOUNT_MARGIN_FREE))
     {
      PrintFormat("[%s][%s][SKIP] reason=InsufficientMargin need=%.2f free=%.2f",
                  SLK_TAG, _Symbol, need, AccountInfoDouble(ACCOUNT_MARGIN_FREE));
      return;
     }

   CTrade demo;
   demo.SetExpertMagicNumber((ulong)demoMagic);
   string comment = StringFormat("%s:%I64d:%s:Demo", SLK_TAG, demoMagic, SLK_VER);
   bool ok = nextBuy ? demo.Buy(lots, _Symbol, price, sl, 0.0, comment)
                     : demo.Sell(lots, _Symbol, price, sl, 0.0, comment);
   PrintFormat("[%s][%s][ENTRY] reason=TesterDemo%s side=%s lots=%.2f price=%.5f sl=%.5f retcode=%u",
               SLK_TAG, _Symbol, (ok ? "" : "Failed"), (nextBuy ? "buy" : "sell"), lots, price, sl,
               demo.ResultRetcode());
   if(ok)
      nextBuy = !nextBuy;
  }
//+------------------------------------------------------------------+

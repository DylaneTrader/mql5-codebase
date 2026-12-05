//+------------------------------------------------------------------+
//|                                     BreakevenTrailingManager.mq5 |
//|  Break-even + trailing stop (fixed points or ATR) for existing   |
//|  positions: manual trades or trades of any other EA.             |
//|                                                                  |
//|  - Never opens or closes trades, only moves the stop loss.       |
//|  - Stop loss only moves forward, never back.                     |
//|  - Respects broker stop/freeze level and trading session         |
//|    (no request spam when the market is closed).                  |
//|  - Rejected modification -> per-ticket retry pause.              |
//|  - Chart symbol only or all symbols, magic number filter.        |
//+------------------------------------------------------------------+
#property copyright "gunay389"
#property link      "https://www.mql5.com/en/users/gunay389"
#property version   "1.00"
#property description "Break-even and trailing stop (points or ATR) for manual trades and other EAs."
#property description "Only moves the stop loss forward. Never opens or closes trades."

enum TRAIL_MODE
{
   TRAIL_OFF    = 0, // Off
   TRAIL_POINTS = 1, // Fixed distance (points)
   TRAIL_ATR    = 2  // ATR multiple
};

enum SCOPE
{
   SCOPE_CHART = 0, // Chart symbol only
   SCOPE_ALL   = 1  // All symbols
};

input group "Break-even"
input int             InpBeTrigger  = 200;          // Move to break-even at profit (points, 0 = off)
input int             InpBeLock     = 20;           // Locked profit beyond entry (points)
input group "Trailing stop"
input TRAIL_MODE      InpTrailMode  = TRAIL_POINTS; // Trailing mode
input int             InpTrailStart = 300;          // Start trailing at profit (points)
input int             InpTrailDist  = 200;          // Trailing distance (points)
input double          InpAtrMult    = 1.5;          // ATR multiplier
input int             InpAtrPeriod  = 14;           // ATR period
input ENUM_TIMEFRAMES InpAtrTf      = PERIOD_H1;    // ATR timeframe
input group "General"
input int             InpMinStep    = 10;           // Minimum SL step (points)
input SCOPE           InpScope      = SCOPE_CHART;  // Positions to manage
input long            InpMagic      = -1;           // Magic filter (-1 = all, 0 = manual only)
input int             InpRetrySec   = 60;           // Pause after a rejected modification (seconds)
input bool            InpPanel      = true;         // Show status panel

//+------------------------------------------------------------------+
//| Helpers                                                          |
//+------------------------------------------------------------------+
double NormalizePrice(const string symbol, double price)
{
   double tick = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_SIZE);
   if(tick > 0) price = MathRound(price / tick) * tick;
   return NormalizeDouble(price, (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS));
}

//--- SL must be at least max(stops level, freeze level) + 1 point away from price.
bool IsSLValid(const string symbol, bool isBuy, double sl)
{
   double pt   = SymbolInfoDouble(symbol, SYMBOL_POINT);
   long   lvl  = MathMax(SymbolInfoInteger(symbol, SYMBOL_TRADE_STOPS_LEVEL),
                         SymbolInfoInteger(symbol, SYMBOL_TRADE_FREEZE_LEVEL));
   double dist = (double)(lvl + 1) * pt;
   if(isBuy) return sl <= SymbolInfoDouble(symbol, SYMBOL_BID) - dist;
   return        sl >= SymbolInfoDouble(symbol, SYMBOL_ASK) + dist;
}

//--- Is the trading session open now? Avoids "market closed" rejects (daily break, weekend).
bool IsSessionOpen(const string symbol)
{
   datetime now = TimeCurrent();
   MqlDateTime d; TimeToStruct(now, d);
   int sec = d.hour * 3600 + d.min * 60 + d.sec;
   datetime from, to;
   for(uint i = 0; i < 10; i++)
   {
      if(!SymbolInfoSessionTrade(symbol, (ENUM_DAY_OF_WEEK)d.day_of_week, i, from, to)) break;
      if(to - from >= 86400) return true;
      int f = (int)(from % 86400), e = (int)(to % 86400);
      if(f < e ? (sec >= f && sec < e) : (sec >= f || sec < e)) return true;
   }
   return false;
}

//--- Per-ticket retry pause after a rejected modification.
#define MAX_PAUSE 256
ulong    g_pauseTicket[MAX_PAUSE];
datetime g_pauseUntil[MAX_PAUSE];

bool IsPaused(ulong ticket)
{
   for(int i = 0; i < MAX_PAUSE; i++)
      if(g_pauseTicket[i] == ticket) return TimeCurrent() < g_pauseUntil[i];
   return false;
}

void Pause(ulong ticket)
{
   int slot = -1, oldest = 0;
   for(int i = 0; i < MAX_PAUSE; i++)
   {
      if(g_pauseTicket[i] == ticket) { slot = i; break; }
      if(slot < 0 && g_pauseTicket[i] == 0) slot = i;
      if(g_pauseUntil[i] < g_pauseUntil[oldest]) oldest = i;
   }
   if(slot < 0) slot = oldest;
   g_pauseTicket[slot] = ticket;
   g_pauseUntil[slot]  = TimeCurrent() + InpRetrySec;
}

//--- ATR (price units) of the last closed bar. One handle per symbol; MT5 shares equal handles.
double AtrValue(const string symbol)
{
   int h = iATR(symbol, InpAtrTf, InpAtrPeriod);
   if(h == INVALID_HANDLE) return 0;
   double buf[];
   if(CopyBuffer(h, 0, 1, 1, buf) != 1) return 0;
   return buf[0];
}

//--- Move SL forward only, keep TP. Returns true if modified.
bool MoveSL(ulong ticket, double newSL)
{
   string symbol = PositionGetString(POSITION_SYMBOL);
   bool   isBuy  = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY);
   double curSL  = PositionGetDouble(POSITION_SL);
   double step   = InpMinStep * SymbolInfoDouble(symbol, SYMBOL_POINT);

   newSL = NormalizePrice(symbol, newSL);
   if(curSL > 0 && (isBuy ? newSL < curSL + step : newSL > curSL - step)) return false; // not an improvement
   if(!IsSLValid(symbol, isBuy, newSL)) return false;
   if(IsPaused(ticket) || !IsSessionOpen(symbol)) return false;

   MqlTradeRequest req = {};
   MqlTradeResult  res = {};
   req.action   = TRADE_ACTION_SLTP;
   req.position = ticket;
   req.symbol   = symbol;
   req.magic    = PositionGetInteger(POSITION_MAGIC);
   req.sl       = newSL;
   req.tp       = PositionGetDouble(POSITION_TP);
   ResetLastError();
   if(OrderSend(req, res) && res.retcode == TRADE_RETCODE_DONE) return true;

   PrintFormat("BE/Trailing: #%I64u SL %s rejected, retcode %u err %d, retry in %ds", ticket,
               DoubleToString(newSL, (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS)),
               res.retcode, GetLastError(), InpRetrySec);
   Pause(ticket);
   return false;
}

//--- Break-even + trailing for the selected position.
bool ManagePosition(ulong ticket)
{
   string symbol = PositionGetString(POSITION_SYMBOL);
   double pt     = SymbolInfoDouble(symbol, SYMBOL_POINT);
   bool   isBuy  = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY);
   double open   = PositionGetDouble(POSITION_PRICE_OPEN);
   double price  = isBuy ? SymbolInfoDouble(symbol, SYMBOL_BID) : SymbolInfoDouble(symbol, SYMBOL_ASK);
   double profitPts = (isBuy ? price - open : open - price) / pt;

   double target = 0;
   if(InpBeTrigger > 0 && profitPts >= InpBeTrigger)
      target = isBuy ? open + InpBeLock * pt : open - InpBeLock * pt;

   if(InpTrailMode != TRAIL_OFF && profitPts >= InpTrailStart)
   {
      double dist = (InpTrailMode == TRAIL_POINTS) ? InpTrailDist * pt : InpAtrMult * AtrValue(symbol);
      if(dist > 0)
      {
         double tr = isBuy ? price - dist : price + dist;
         if(target == 0 || (isBuy ? tr > target : tr < target)) target = tr;
      }
   }
   return target > 0 && MoveSL(ticket, target);
}

void Run()
{
   int managed = 0, moved = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong t = PositionGetTicket(i);
      if(t == 0) continue;
      if(InpScope == SCOPE_CHART && PositionGetString(POSITION_SYMBOL) != _Symbol) continue;
      if(InpMagic >= 0 && PositionGetInteger(POSITION_MAGIC) != InpMagic) continue;
      managed++;
      if(ManagePosition(t)) moved++;
   }
   if(InpPanel)
      Comment(StringFormat("BE/Trailing Manager\nPositions managed: %d | SL moved now: %d\n"
                           "Break-even: %d / lock %d pts | Trailing: %s",
                           managed, moved, InpBeTrigger, InpBeLock,
                           InpTrailMode == TRAIL_OFF ? "off" :
                           InpTrailMode == TRAIL_POINTS ? StringFormat("%d pts from %d pts profit", InpTrailDist, InpTrailStart) :
                           StringFormat("%.1f x ATR(%d,%s) from %d pts profit", InpAtrMult, InpAtrPeriod,
                                        StringSubstr(EnumToString(InpAtrTf), 7), InpTrailStart)));
}

//+------------------------------------------------------------------+
int OnInit()
{
   if(InpBeTrigger < 0 || InpBeLock < 0 || InpTrailStart < 0 || InpTrailDist < 0 || InpMinStep < 0 ||
      (InpBeTrigger > 0 && InpBeLock >= InpBeTrigger) ||
      (InpTrailMode == TRAIL_ATR && (InpAtrMult <= 0 || InpAtrPeriod < 1)))
      return INIT_PARAMETERS_INCORRECT;
   if(InpTrailMode == TRAIL_ATR && iATR(_Symbol, InpAtrTf, InpAtrPeriod) == INVALID_HANDLE)
      return INIT_FAILED;
   if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED))
      Print("BE/Trailing: Algo Trading is disabled - stop losses cannot be modified!");
   EventSetTimer(1);
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   EventKillTimer();
   Comment("");
}

void OnTick()  { Run(); }
void OnTimer() { Run(); }
//+------------------------------------------------------------------+

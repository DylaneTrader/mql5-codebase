//+------------------------------------------------------------------+
//|                                                  EquityGuard.mq5 |
//|  Account protection: daily loss limit, max drawdown from equity  |
//|  peak, optional daily profit lock. When a limit is hit it closes |
//|  all positions, deletes pending orders and keeps the account     |
//|  flat until the next trading day (or until manual reset).        |
//|                                                                  |
//|  - Works with manual trades and with any other EA.               |
//|  - Never opens trades.                                           |
//|  - State is kept in terminal Global Variables, so it survives    |
//|    EA restart, chart change and terminal reboot.                 |
//|  - Day boundary = broker server midnight.                        |
//+------------------------------------------------------------------+
#property copyright "gunay389"
#property link      "https://www.mql5.com/en/users/gunay389"
#property version   "1.00"
#property description "Daily loss / max drawdown / profit lock guard for the whole account."
#property description "Closes positions, deletes pending orders and blocks new trades until the next day."

enum GUARD_BASE
{
   BASE_EQUITY  = 0, // Equity at day start
   BASE_BALANCE = 1, // Balance at day start
   BASE_HIGHER  = 2  // Higher of the two (prop firm style)
};

input group "Daily limits"
input double     InpDailyLossPct    = 4.0;          // Max daily loss, % of day-start base (0 = off)
input double     InpDailyLossMoney  = 0.0;          // Max daily loss, account currency (0 = off)
input double     InpDailyProfitPct  = 0.0;          // Daily profit lock, % (0 = off)
input GUARD_BASE InpBase            = BASE_HIGHER;  // Day-start base
input group "Overall drawdown"
input double     InpMaxDDPct        = 0.0;          // Max drawdown from equity peak, % (0 = off)
input bool       InpDDLockForever   = true;         // DD breach: stay locked until manual reset
input group "Action"
input bool       InpClosePositions  = true;         // Close open positions on breach
input bool       InpDeletePending   = true;         // Delete pending orders on breach
input bool       InpBlockNewTrades  = true;         // While locked, close any new position
input long       InpMagic           = -1;           // Magic filter (-1 = all, 0 = manual only)
input bool       InpResetNow        = false;        // Reset lock and peak now (set true once)
input group "Notifications"
input bool       InpAlert           = true;         // Popup alert
input bool       InpPush            = false;        // Push notification to MetaTrader mobile
input bool       InpPanel           = true;         // Show status panel
input int        InpDeviation       = 30;           // Max slippage for closing (points)

string g_pfx;           // Global Variable prefix (per account)
bool   g_alertedClose;  // throttle "could not close" messages

//+------------------------------------------------------------------+
//| Global Variable helpers                                          |
//+------------------------------------------------------------------+
string K(const string key) { return g_pfx + key; }
double GV(const string key, double def = 0) { return GlobalVariableCheck(K(key)) ? GlobalVariableGet(K(key)) : def; }
void   GVSet(const string key, double v)    { GlobalVariableSet(K(key), v); }

datetime DayStart(datetime t)
{
   MqlDateTime d; TimeToStruct(t, d);
   d.hour = 0; d.min = 0; d.sec = 0;
   return StructToTime(d);
}

double DayBase()
{
   double eq = AccountInfoDouble(ACCOUNT_EQUITY), bal = AccountInfoDouble(ACCOUNT_BALANCE);
   if(InpBase == BASE_EQUITY)  return eq;
   if(InpBase == BASE_BALANCE) return bal;
   return MathMax(eq, bal);
}

//--- New server day: store base, clear daily lock (DD lock is separate).
void RollDay()
{
   double today = (double)DayStart(TimeCurrent());
   if(GV("day", -1) != today)
   {
      GVSet("day", today);
      GVSet("base", DayBase());
      GVSet("dayLock", 0);
   }
}

//+------------------------------------------------------------------+
//| Trading helpers                                                  |
//+------------------------------------------------------------------+
ENUM_ORDER_TYPE_FILLING FillingMode(const string symbol)
{
   long modes = SymbolInfoInteger(symbol, SYMBOL_FILLING_MODE);
   long exec  = SymbolInfoInteger(symbol, SYMBOL_TRADE_EXEMODE);
   if(exec == SYMBOL_TRADE_EXECUTION_MARKET || exec == SYMBOL_TRADE_EXECUTION_EXCHANGE)
   {
      if((modes & SYMBOL_FILLING_IOC) == SYMBOL_FILLING_IOC) return ORDER_FILLING_IOC;
      if((modes & SYMBOL_FILLING_FOK) == SYMBOL_FILLING_FOK) return ORDER_FILLING_FOK;
      return ORDER_FILLING_RETURN;
   }
   if((modes & SYMBOL_FILLING_FOK) == SYMBOL_FILLING_FOK) return ORDER_FILLING_FOK;
   if((modes & SYMBOL_FILLING_IOC) == SYMBOL_FILLING_IOC) return ORDER_FILLING_IOC;
   return ORDER_FILLING_RETURN;
}

bool MagicMatch(long magic) { return InpMagic < 0 || magic == InpMagic; }

bool ClosePosition(ulong ticket)
{
   if(!PositionSelectByTicket(ticket)) return true; // already gone
   string symbol = PositionGetString(POSITION_SYMBOL);
   bool   isBuy  = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY);
   for(int attempt = 0; attempt < 3; attempt++)
   {
      MqlTradeRequest req = {};
      MqlTradeResult  res = {};
      req.action       = TRADE_ACTION_DEAL;
      req.position     = ticket;
      req.symbol       = symbol;
      req.volume       = PositionGetDouble(POSITION_VOLUME);
      req.type         = isBuy ? ORDER_TYPE_SELL : ORDER_TYPE_BUY;
      req.price        = isBuy ? SymbolInfoDouble(symbol, SYMBOL_BID) : SymbolInfoDouble(symbol, SYMBOL_ASK);
      req.deviation    = InpDeviation;
      req.magic        = PositionGetInteger(POSITION_MAGIC);
      req.type_filling = FillingMode(symbol);
      ResetLastError();
      if(OrderSend(req, res) && (res.retcode == TRADE_RETCODE_DONE || res.retcode == TRADE_RETCODE_PLACED))
         return true;
      if(res.retcode != TRADE_RETCODE_REQUOTE && res.retcode != TRADE_RETCODE_PRICE_CHANGED &&
         res.retcode != TRADE_RETCODE_PRICE_OFF)
      {
         if(!g_alertedClose)
            PrintFormat("EquityGuard: cannot close #%I64u %s, retcode %u err %d (will retry)",
                        ticket, symbol, res.retcode, GetLastError());
         g_alertedClose = true;
         return false;
      }
      if(!PositionSelectByTicket(ticket)) return true;
   }
   return false;
}

bool DeleteOrder(ulong ticket)
{
   MqlTradeRequest req = {};
   MqlTradeResult  res = {};
   req.action = TRADE_ACTION_REMOVE;
   req.order  = ticket;
   return OrderSend(req, res) && res.retcode == TRADE_RETCODE_DONE;
}

//--- Flatten account (respecting magic filter). Returns number of items left.
int Flatten()
{
   int left = 0;
   if(InpClosePositions)
      for(int i = PositionsTotal() - 1; i >= 0; i--)
      {
         ulong t = PositionGetTicket(i);
         if(t == 0 || !MagicMatch(PositionGetInteger(POSITION_MAGIC))) continue;
         if(!ClosePosition(t)) left++;
      }
   if(InpDeletePending)
      for(int i = OrdersTotal() - 1; i >= 0; i--)
      {
         ulong t = OrderGetTicket(i);
         if(t == 0 || !MagicMatch(OrderGetInteger(ORDER_MAGIC))) continue;
         if(!DeleteOrder(t)) left++;
      }
   if(left == 0) g_alertedClose = false;
   return left;
}

void Notify(const string msg)
{
   Print(msg);
   if(InpAlert) Alert(msg);
   if(InpPush)  SendNotification(msg);
}

//+------------------------------------------------------------------+
//| Main check                                                       |
//+------------------------------------------------------------------+
void Check()
{
   RollDay();
   double eq   = AccountInfoDouble(ACCOUNT_EQUITY);
   double base = GV("base");

   // equity peak (for overall drawdown)
   double peak = GV("peak", eq);
   if(eq > peak) peak = eq;
   GVSet("peak", peak);

   double dayPnl    = eq - base;
   double dayPnlPct = base > 0 ? dayPnl / base * 100.0 : 0;
   double ddPct     = peak > 0 ? (peak - eq) / peak * 100.0 : 0;

   bool dayLock = GV("dayLock") > 0;
   bool ddLock  = GV("ddLock")  > 0;

   if(!dayLock && !ddLock)
   {
      string reason = "";
      if(InpDailyLossPct   > 0 && -dayPnlPct >= InpDailyLossPct)
         reason = StringFormat("daily loss %.2f%% >= %.2f%%", -dayPnlPct, InpDailyLossPct);
      else if(InpDailyLossMoney > 0 && -dayPnl >= InpDailyLossMoney)
         reason = StringFormat("daily loss %.2f >= %.2f %s", -dayPnl, InpDailyLossMoney, AccountInfoString(ACCOUNT_CURRENCY));
      else if(InpDailyProfitPct > 0 && dayPnlPct >= InpDailyProfitPct)
         reason = StringFormat("daily profit target %.2f%% reached", dayPnlPct);

      if(reason != "") { GVSet("dayLock", 1); dayLock = true; }

      if(InpMaxDDPct > 0 && ddPct >= InpMaxDDPct)
      {
         reason = StringFormat("drawdown from peak %.2f%% >= %.2f%%", ddPct, InpMaxDDPct);
         if(InpDDLockForever) { GVSet("ddLock", 1); ddLock = true; }
         else                 { GVSet("dayLock", 1); dayLock = true; }
      }

      if(reason != "")
      {
         int left = Flatten();
         Notify(StringFormat("EquityGuard %I64d: LOCKED - %s. Equity %.2f. %s",
                             AccountInfoInteger(ACCOUNT_LOGIN), reason, eq,
                             left == 0 ? "Account flat." : IntegerToString(left) + " item(s) could not be closed yet, retrying."));
      }
   }
   else if(InpBlockNewTrades)
      Flatten();   // keep account flat while locked

   if(InpPanel)
   {
      string state = ddLock ? "LOCKED (drawdown - manual reset)" : dayLock ? "LOCKED until next day" : "active";
      Comment(StringFormat("EquityGuard: %s\n"
                           "Day base %.2f | Day P/L %.2f (%.2f%%)\n"
                           "Peak %.2f | DD from peak %.2f%%\n"
                           "Limits: day loss %.2f%% / %.2f | profit lock %.2f%% | max DD %.2f%%",
                           state, base, dayPnl, dayPnlPct, peak, ddPct,
                           InpDailyLossPct, InpDailyLossMoney, InpDailyProfitPct, InpMaxDDPct));
   }
}

//+------------------------------------------------------------------+
int OnInit()
{
   if(InpDailyLossPct < 0 || InpDailyLossMoney < 0 || InpDailyProfitPct < 0 || InpMaxDDPct < 0 || InpMaxDDPct >= 100)
      return INIT_PARAMETERS_INCORRECT;
   g_pfx = "EqGuard_" + IntegerToString(AccountInfoInteger(ACCOUNT_LOGIN)) + "_";
   if(MQLInfoInteger(MQL_TESTER)) g_pfx = "T" + g_pfx;   // never mix tester state with live
   if(InpResetNow)
   {
      GVSet("dayLock", 0);
      GVSet("ddLock", 0);
      GVSet("peak", AccountInfoDouble(ACCOUNT_EQUITY));
      Print("EquityGuard: lock and peak reset. Set 'Reset lock and peak now' back to false.");
   }
   if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED))
      Print("EquityGuard: Algo Trading is disabled - the guard cannot close positions!");
   EventSetTimer(1);
   Check();
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   EventKillTimer();
   Comment("");
}

void OnTick()  { Check(); }
void OnTimer() { Check(); }
//+------------------------------------------------------------------+

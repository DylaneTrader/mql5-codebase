//+------------------------------------------------------------------+
//|                                       Daily_Loss_Limit_Guard.mq5 |
//| Closes all positions and keeps the account flat for the rest of  |
//| the day once the daily loss (equity vs day-start balance)        |
//| reaches a limit. It never opens trades.                          |
//+------------------------------------------------------------------+
#property copyright "Saad Ferdi"
#property version   "1.00"
#property description "Daily loss limit on equity: closes all positions, deletes pending orders and keeps the account flat until the next day."
#property description "Works on manual trades and on any EA. Never opens trades."


input double InpLimitPct   = 3.0;   // Daily loss limit, % of the balance at the start of the day
input double InpLimitMoney = 0;     // ...or a fixed daily limit in money (overrides %, 0 = off)
input int    InpResetHour  = 0;     // Daily reset hour (broker server time)
input double InpBufferPct  = 10.0;  // Act this % of the limit before the limit
input bool   InpAlert      = true;  // Pop-up alert when the limit is reached

#define PFX "DLLG_"

string g_gv;
long   g_day = 0;
double g_start = 0;
bool   g_locked = false;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpLimitPct < 0 || InpLimitMoney < 0 || (InpLimitPct == 0 && InpLimitMoney == 0) ||
      InpResetHour < 0 || InpResetHour > 23 || InpBufferPct < 0 || InpBufferPct >= 100)
     { Print("Daily Loss Limit Guard: invalid inputs"); return INIT_PARAMETERS_INCORRECT; }
   g_gv = StringFormat("DLLG_%I64d_", AccountInfoInteger(ACCOUNT_LOGIN));
   g_day    = GlobalVariableCheck(g_gv + "day")   ? (long)GlobalVariableGet(g_gv + "day") : 0;
   g_start  = GlobalVariableCheck(g_gv + "start") ? GlobalVariableGet(g_gv + "start")     : 0;
   g_locked = GlobalVariableCheck(g_gv + "lock")  && GlobalVariableGet(g_gv + "lock") > 0;
   EventSetTimer(1);
   Run();
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason) { EventKillTimer(); ObjectsDeleteAll(0, PFX); ChartRedraw(); }
void OnTick()  { Run(); }
void OnTimer() { Run(); }

//+------------------------------------------------------------------+
void Run()
  {
   double bal = AccountInfoDouble(ACCOUNT_BALANCE), eq = AccountInfoDouble(ACCOUNT_EQUITY);
   if(bal <= 0) return;
   long dk = (long)((TimeCurrent() - InpResetHour * 3600) / 86400);
   if(dk != g_day)
     {
      g_day = dk; g_start = bal; g_locked = false;
      GlobalVariableSet(g_gv + "day", (double)g_day);
      GlobalVariableSet(g_gv + "start", g_start);
      GlobalVariableSet(g_gv + "lock", 0);
     }
   double limit = (InpLimitMoney > 0) ? InpLimitMoney : g_start * InpLimitPct / 100.0;
   double loss  = g_start - eq;
   if(!g_locked && loss >= limit * (1.0 - InpBufferPct / 100.0))
     {
      g_locked = true;
      GlobalVariableSet(g_gv + "lock", 1);
      string msg = StringFormat("daily loss limit reached (-%.2f of %.2f): closing everything until the next day", loss, limit);
      Print("Daily Loss Limit Guard: ", msg);
      if(InpAlert && !MQLInfoInteger(MQL_TESTER)) Alert("Daily Loss Limit Guard: ", msg);
     }
   if(g_locked) Flatten();

   Line("l1", 25, StringFormat("Daily Loss Limit Guard | %s", g_locked ? "LOCKED until the next day" : "OK"),
        g_locked ? clrTomato : clrSeaGreen);
   Line("l2", 42, StringFormat("today %+.2f | limit -%.2f | day start %.2f", -loss, limit, g_start), clrSilver);
   ChartRedraw();
  }

//--- filling mode allowed by the symbol
ENUM_ORDER_TYPE_FILLING Filling(const string sym)
  {
   long m = SymbolInfoInteger(sym, SYMBOL_FILLING_MODE);
   if((m & SYMBOL_FILLING_FOK) != 0) return ORDER_FILLING_FOK;
   if((m & SYMBOL_FILLING_IOC) != 0) return ORDER_FILLING_IOC;
   return ORDER_FILLING_RETURN;
  }

bool ClosePosition(const ulong ticket)
  {
   if(!PositionSelectByTicket(ticket)) return false;
   string sym = PositionGetString(POSITION_SYMBOL);
   bool   buy = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY);
   MqlTradeRequest rq; MqlTradeResult rs;
   ZeroMemory(rq); ZeroMemory(rs);
   rq.action    = TRADE_ACTION_DEAL;
   rq.position  = ticket;
   rq.symbol    = sym;
   rq.volume    = PositionGetDouble(POSITION_VOLUME);
   rq.type      = buy ? ORDER_TYPE_SELL : ORDER_TYPE_BUY;
   rq.price     = buy ? SymbolInfoDouble(sym, SYMBOL_BID) : SymbolInfoDouble(sym, SYMBOL_ASK);
   rq.deviation = 50;
   rq.magic     = PositionGetInteger(POSITION_MAGIC);
   rq.type_filling = Filling(sym);
   if(!OrderSend(rq, rs) || (rs.retcode != TRADE_RETCODE_DONE && rs.retcode != TRADE_RETCODE_PLACED))
     { Print("Daily Loss Limit Guard: close #", ticket, " failed: ", rs.retcode); return false; }
   return true;
  }

bool DeleteOrder(const ulong ticket)
  {
   MqlTradeRequest rq; MqlTradeResult rs;
   ZeroMemory(rq); ZeroMemory(rs);
   rq.action = TRADE_ACTION_REMOVE;
   rq.order  = ticket;
   if(!OrderSend(rq, rs) || rs.retcode != TRADE_RETCODE_DONE)
     { Print("Daily Loss Limit Guard: delete #", ticket, " failed: ", rs.retcode); return false; }
   return true;
  }

void Flatten()
  {
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong t = PositionGetTicket(i);
      if(t > 0) ClosePosition(t);
     }
   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      ulong t = OrderGetTicket(i);
      if(t > 0) DeleteOrder(t);
     }
  }

void Line(const string name, const int y, const string text, const color clr)
  {
   string n = PFX + name;
   if(ObjectFind(0, n) < 0)
     {
      ObjectCreate(0, n, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, n, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, n, OBJPROP_XDISTANCE, 10);
      ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, n, OBJPROP_FONTSIZE, 9);
      ObjectSetString(0, n, OBJPROP_FONT, "Consolas");
     }
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, n, OBJPROP_COLOR, clr);
   ObjectSetString(0, n, OBJPROP_TEXT, text);
  }
//+------------------------------------------------------------------+

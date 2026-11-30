//+------------------------------------------------------------------+
//|                                           Break_Even_Manager.mq5 |
//| Moves the stop loss of open positions to break-even (plus a      |
//| locked profit) once they reach a profit trigger.                 |
//| Works on manual trades and on trades from any other EA.          |
//| It never opens or closes trades.                                 |
//+------------------------------------------------------------------+
#property copyright "Saad Ferdi"
#property version   "1.00"
#property description "Moves the stop loss of open positions to break-even plus a locked profit after a profit trigger."
#property description "Manual trades or any EA (magic filter). Never opens or closes trades, never moves a stop backwards."

#include <Trade\Trade.mqh>

input int    InpTrigger  = 200;   // Move to break-even after this profit (points)
input int    InpLock     = 20;    // Locked profit beyond entry (points)
input long   InpMagic    = -1;    // Magic filter (-1 = any, 0 = manual trades only)
input int    InpRetrySec = 60;    // Wait after a broker rejection (seconds)
input bool   InpPanel    = true;  // Show the status line on the chart

#define PFX "BEM_"

CTrade   g_trade;
int      g_moves = 0;
string   g_last  = "waiting for positions";
ulong    g_rejTicket[];
datetime g_rejUntil[];

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpTrigger <= 0 || InpLock < 0 || InpLock >= InpTrigger)
     {
      Print("Break Even Manager: trigger must be > 0 and the locked profit smaller than the trigger");
      return INIT_PARAMETERS_INCORRECT;
     }
   g_trade.LogLevel(LOG_LEVEL_ERRORS);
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
   int managed = 0, protectedCnt = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0 || !PositionSelectByTicket(ticket)) continue;
      if(PositionGetString(POSITION_SYMBOL) != _Symbol) continue;
      if(InpMagic >= 0 && PositionGetInteger(POSITION_MAGIC) != InpMagic) continue;
      managed++;
      if(Manage(ticket)) protectedCnt++;
     }
   if(InpPanel) Status(managed, protectedCnt);
  }

//+------------------------------------------------------------------+
//| returns true when the position's stop is at break-even or better |
//+------------------------------------------------------------------+
bool Manage(const ulong ticket)
  {
   bool   isBuy = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY);
   double open  = PositionGetDouble(POSITION_PRICE_OPEN);
   double sl    = PositionGetDouble(POSITION_SL);
   double tp    = PositionGetDouble(POSITION_TP);
   double point = _Point;
   double price = isBuy ? SymbolInfoDouble(_Symbol, SYMBOL_BID) : SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   if(price <= 0.0) return false;

   double be = isBuy ? open + InpLock * point : open - InpLock * point;
   be = NormalizeDouble(MathRound(be / _Point) * _Point, _Digits);
   bool done = (sl != 0.0) && (isBuy ? sl >= be - point * 0.5 : sl <= be + point * 0.5);
   if(done) return true;

   double profitPts = (isBuy ? price - open : open - price) / point;
   if(profitPts < InpTrigger) return false;
   if(Paused(ticket)) return false;

   //--- broker limits
   double stops  = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL)  * point;
   double freeze = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_FREEZE_LEVEL) * point;
   if(isBuy ? be > price - MathMax(stops, point) : be < price + MathMax(stops, point)) return false;
   if(freeze > 0.0 && sl != 0.0 && MathAbs(price - sl) <= freeze) return false;

   if(g_trade.PositionModify(ticket, be, tp))
     {
      g_moves++;
      g_last = StringFormat("#%I64u moved to break-even %s", ticket, DoubleToString(be, _Digits));
      Print("Break Even Manager: ", g_last);
      return true;
     }
   g_last = StringFormat("#%I64u rejected (%u %s), retry in %d s", ticket, g_trade.ResultRetcode(),
                         g_trade.ResultRetcodeDescription(), InpRetrySec);
   Print("Break Even Manager: ", g_last);
   Pause(ticket);
   return false;
  }

//+------------------------------------------------------------------+
void Pause(const ulong ticket)
  {
   for(int i = 0; i < ArraySize(g_rejTicket); i++)
      if(g_rejTicket[i] == ticket) { g_rejUntil[i] = TimeCurrent() + InpRetrySec; return; }
   int n = ArraySize(g_rejTicket);
   ArrayResize(g_rejTicket, n + 1);
   ArrayResize(g_rejUntil, n + 1);
   g_rejTicket[n] = ticket;
   g_rejUntil[n]  = TimeCurrent() + InpRetrySec;
  }

bool Paused(const ulong ticket)
  {
   for(int i = 0; i < ArraySize(g_rejTicket); i++)
      if(g_rejTicket[i] == ticket) return TimeCurrent() < g_rejUntil[i];
   return false;
  }

//+------------------------------------------------------------------+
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

void Status(const int managed, const int protectedCnt)
  {
   string magic = (InpMagic < 0 ? "any" : (InpMagic == 0 ? "manual" : IntegerToString(InpMagic)));
   Line("l1", 25, StringFormat("Break Even Manager | %s | magic %s | BE +%d lock %d", _Symbol, magic, InpTrigger, InpLock), clrSilver);
   Line("l2", 42, StringFormat("positions %d | at break-even %d | moves %d", managed, protectedCnt, g_moves), clrSilver);
   Line("l3", 59, "Last: " + g_last, clrSilver);
   ChartRedraw();
  }
//+------------------------------------------------------------------+

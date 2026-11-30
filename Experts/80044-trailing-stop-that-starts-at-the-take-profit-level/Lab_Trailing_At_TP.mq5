//+------------------------------------------------------------------+
//|                                           Lab_Trailing_At_TP.mq5 |
//|  When an open position gets close to its take profit, this tool  |
//|  removes (or extends) the take profit and starts a trailing stop |
//|  instead, so the trade can keep running. It never opens trades.  |
//|  Free utility. Not financial advice.                             |
//+------------------------------------------------------------------+
#property copyright "Strategy Lab"
#property version   "1.00"
#property description "Starts a trailing stop when the price reaches the take-profit zone of an open position."
#property description "The take profit is removed, extended or kept. Works with manual trades and with other EAs."
#property description "It only moves stops in your favour and never opens trades."

#include <Trade\Trade.mqh>

enum ENUM_TP_ACTION
  {
   TP_REMOVE = 0,   // Remove the take profit
   TP_EXTEND = 1,   // Move the take profit further away
   TP_KEEP   = 2    // Keep the take profit
  };

enum ENUM_SCOPE
  {
   SCOPE_ALL_SYMBOLS = 0,   // All symbols
   SCOPE_THIS_SYMBOL = 1    // Only this chart's symbol
  };

input group "When to start"
input double         InpTriggerPct = 90;         // Start at this % of the way from entry to take profit (1-99)

input group "Trailing stop"
input double         InpTrailDist  = 150;        // Trailing distance in points (0 = use the % below)
input double         InpTrailPct   = 30;         // Trailing distance as % of the original TP distance
input double         InpStepPts    = 10;         // Move the stop only if it improves by at least (points)

input group "Take profit"
input ENUM_TP_ACTION InpTpAction   = TP_REMOVE;  // What to do with the take profit when trailing starts
input double         InpExtendPct  = 100;        // Extend mode: add this % of the original TP distance

input group "Filters"
input ENUM_SCOPE     InpScope      = SCOPE_THIS_SYMBOL; // Positions to manage
input long           InpMagic      = -1;         // Magic number (-1 = any, 0 = manual trades only)
input bool           InpShowPanel  = true;       // Show status on the chart

#define GV_PREFIX "LabTrailTP_"

CTrade   trade;
int      g_started = 0;      // positions where trailing was started in this session
int      g_moves   = 0;      // further stop moves in this session
datetime g_pause   = 0;      // no requests until this time after a rejected change
int      g_timer   = 0;

//--- A terminal global variable remembers that trailing already started for a ticket
//--- (and the original TP distance), so a restart of the terminal does not lose it.
string GvName(const ulong ticket) { return GV_PREFIX + (string)ticket; }
bool   IsTrailing(const ulong ticket) { return GlobalVariableCheck(GvName(ticket)); }

//--- Round a price to the symbol's tick size
double NormPrice(const string sym, const double price)
  {
   double ts = SymbolInfoDouble(sym, SYMBOL_TRADE_TICK_SIZE);
   int digits = (int)SymbolInfoInteger(sym, SYMBOL_DIGITS);
   double p = price;
   if(ts > 0) p = MathRound(p / ts) * ts;
   return NormalizeDouble(p, digits);
  }

bool TradingAllowed(void)
  {
   return (bool)TerminalInfoInteger(TERMINAL_TRADE_ALLOWED) && (bool)MQLInfoInteger(MQL_TRADE_ALLOWED);
  }

//+------------------------------------------------------------------+
//| Check every open position                                        |
//+------------------------------------------------------------------+
void Manage(void)
  {
   if(TimeCurrent() < g_pause || !TradingAllowed()) return;

   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0) continue;
      string sym = PositionGetString(POSITION_SYMBOL);
      if(InpScope == SCOPE_THIS_SYMBOL && sym != _Symbol) continue;
      if(InpMagic >= 0 && PositionGetInteger(POSITION_MAGIC) != InpMagic) continue;

      double point  = SymbolInfoDouble(sym, SYMBOL_POINT);
      bool   isBuy  = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY);
      double open   = PositionGetDouble(POSITION_PRICE_OPEN);
      double sl     = PositionGetDouble(POSITION_SL);
      double tp     = PositionGetDouble(POSITION_TP);
      double price  = isBuy ? SymbolInfoDouble(sym, SYMBOL_BID) : SymbolInfoDouble(sym, SYMBOL_ASK);
      if(point <= 0 || price <= 0) continue;

      //--- broker's minimum distance for stops (stops level and freeze level)
      long   lvl     = MathMax(SymbolInfoInteger(sym, SYMBOL_TRADE_STOPS_LEVEL), SymbolInfoInteger(sym, SYMBOL_TRADE_FREEZE_LEVEL));
      double minDist = (double)lvl * point;

      string gv       = GvName(ticket);
      bool   active   = GlobalVariableCheck(gv);
      double tpDist   = active ? GlobalVariableGet(gv) : MathAbs(tp - open);
      double newSl    = sl, newTp = tp;
      bool   starting = false;

      if(!active)
        {
         if(tp == 0) continue;                                    // needs a take profit to work from
         if(isBuy ? (tp <= open) : (tp >= open)) continue;        // take profit on the wrong side of the entry
         double trig = open + (tp - open) * InpTriggerPct / 100.0;
         if(isBuy ? (price < trig) : (price > trig)) continue;    // not there yet
         starting = true;
         if(InpTpAction == TP_REMOVE)      newTp = 0;
         else if(InpTpAction == TP_EXTEND) newTp = NormPrice(sym, tp + (tp - open) * InpExtendPct / 100.0);
        }

      //--- trailing level
      double dist = (InpTrailDist > 0) ? InpTrailDist * point : tpDist * InpTrailPct / 100.0;
      if(dist < minDist + point) dist = minDist + point;
      double tr = NormPrice(sym, isBuy ? price - dist : price + dist);
      bool better = (sl == 0) || (isBuy ? (tr > sl) : (tr < sl));     // never backwards
      if(better && (starting || sl == 0 || MathAbs(tr - sl) >= InpStepPts * point))
         newSl = tr;

      if(newSl == sl && newTp == tp)
        {
         if(starting) { GlobalVariableSet(gv, tpDist); g_started++; }  // nothing to change, just remember it
         continue;
        }

      bool sent = trade.PositionModify(ticket, newSl, newTp);
      uint rc   = trade.ResultRetcode();
      if(sent && (rc == TRADE_RETCODE_DONE || rc == TRADE_RETCODE_NO_CHANGES))
        {
         int digits = (int)SymbolInfoInteger(sym, SYMBOL_DIGITS);
         if(starting)
           {
            GlobalVariableSet(gv, tpDist);
            g_started++;
            PrintFormat("#%I64u %s reached the TP zone at %s: TP %s -> %s, trailing started, stop %s -> %s", ticket, sym,
                        DoubleToString(price, digits), DoubleToString(tp, digits),
                        newTp == 0 ? "removed" : DoubleToString(newTp, digits),
                        DoubleToString(sl, digits), DoubleToString(newSl, digits));
           }
         else
           {
            g_moves++;
            PrintFormat("#%I64u %s stop moved: %s -> %s", ticket, sym, DoubleToString(sl, digits), DoubleToString(newSl, digits));
           }
        }
      else
        {
         PrintFormat("Could not modify #%I64u %s: %u %s (waiting 60 s)", ticket, sym, rc, trade.ResultRetcodeDescription());
         g_pause = TimeCurrent() + 60;
         return;
        }
     }
  }

//+------------------------------------------------------------------+
//| Forget tickets that are no longer open                           |
//+------------------------------------------------------------------+
void CleanUp(void)
  {
   for(int i = GlobalVariablesTotal() - 1; i >= 0; i--)
     {
      string name = GlobalVariableName(i);
      if(StringFind(name, GV_PREFIX) != 0) continue;
      ulong ticket = (ulong)StringToInteger(StringSubstr(name, StringLen(GV_PREFIX)));
      if(!PositionSelectByTicket(ticket)) GlobalVariableDel(name);
     }
  }

void ShowPanel(void)
  {
   if(!InpShowPanel) return;
   string tpTxt = (InpTpAction == TP_REMOVE) ? "removed" : (InpTpAction == TP_EXTEND ? "extended" : "kept");
   string dTxt  = (InpTrailDist > 0) ? StringFormat("%.0f points", InpTrailDist) : StringFormat("%.0f%% of TP distance", InpTrailPct);
   string warn  = TradingAllowed() ? "" : "\nALGO TRADING IS DISABLED: nothing will be moved";
   Comment(StringFormat("Trailing at TP level\nStarts at %.0f%% of the way to TP | TP is %s | distance %s\nStarted on %d position(s), %d further stop move(s)%s",
                        InpTriggerPct, tpTxt, dTxt, g_started, g_moves, warn));
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpTriggerPct < 1 || InpTriggerPct > 99)
     { Print("Start % must be between 1 and 99 (at 100% the broker closes the trade at the take profit first)."); return INIT_PARAMETERS_INCORRECT; }
   if(InpTrailDist < 0 || (InpTrailDist == 0 && InpTrailPct <= 0))
     { Print("Set a trailing distance in points, or a % of the TP distance."); return INIT_PARAMETERS_INCORRECT; }
   if(InpTpAction == TP_EXTEND && InpExtendPct <= 0)
     { Print("Extend % must be greater than 0."); return INIT_PARAMETERS_INCORRECT; }
   EventSetTimer(1);
   ShowPanel();
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   if(InpShowPanel) Comment("");
  }

void OnTimer()
  {
   Manage();
   if(++g_timer >= 60) { g_timer = 0; CleanUp(); }
   ShowPanel();
  }

void OnTick()
  {
   Manage();
  }
//+------------------------------------------------------------------+

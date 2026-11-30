//+------------------------------------------------------------------+
//|                                          EzoO Trade Manager.mq5  |
//|                                Copyright 2026, Sewak Enterprises |
//|  Break-even + trailing stop manager for trades that are already  |
//|  open (manual or from any other EA). It never opens or closes a  |
//|  trade - it only moves the stop loss, and only in your favour.   |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Sewak Enterprises"
#property version   "1.00"
#property description "Break-even + trailing stop for open positions (manual or any EA)."
#property description "Never opens or closes trades. Moves the stop loss only in your favour,"
#property description "respects the broker stop level / freeze level, with an on-chart status panel."

#include <Trade\Trade.mqh>

enum ENUM_TRAIL_MODE
  {
   TRAIL_POINTS = 0,   // Fixed distance in points
   TRAIL_ATR    = 1    // ATR multiple
  };

enum ENUM_SCOPE
  {
   SCOPE_CHART = 0,    // Only this chart's symbol
   SCOPE_ALL   = 1     // All symbols
  };

input group "=== Which trades ==="
input ENUM_SCOPE      InpScope        = SCOPE_CHART; // Symbols to manage
input long            InpMagic        = -1;          // Magic number (-1 = all, 0 = manual trades only)

input group "=== Break-even ==="
input int             InpBETrigger    = 300;         // Move SL to break-even after this profit (points, 0 = off)
input int             InpBELock       = 30;          // ... locking this many points beyond entry

input group "=== Trailing stop ==="
input ENUM_TRAIL_MODE InpTrailMode    = TRAIL_POINTS;// Trailing mode
input int             InpTrailStart   = 500;         // Start trailing after this profit (points, 0 = off)
input int             InpTrailDist    = 300;         // Trailing distance (points, fixed mode)
input ENUM_TIMEFRAMES InpATRTf        = PERIOD_M15;  // ATR timeframe (ATR mode)
input int             InpATRPeriod    = 14;          // ATR period (ATR mode)
input double          InpATRMult      = 2.0;         // ATR multiple (ATR mode)
input int             InpTrailStep    = 20;          // Minimum SL improvement per modification (points)

input group "=== Panel ==="
input bool            InpShowPanel    = true;        // Show status panel
input color           InpPanelColor   = clrWhiteSmoke; // Panel text colour

CTrade trade;
int    g_atr = INVALID_HANDLE;
string g_atrSym = "";
string PFX = "EzTM_";

//+------------------------------------------------------------------+
int OnInit()
  {
   trade.SetDeviationInPoints(30);
   EventSetTimer(1);
   Panel();
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   if(g_atr != INVALID_HANDLE) IndicatorRelease(g_atr);
   ObjectsDeleteAll(0, PFX);
  }

void OnTick()  { Manage(); }
void OnTimer() { Manage(); }

//+------------------------------------------------------------------+
bool Wanted(const string sym, const long magic)
  {
   if(InpScope == SCOPE_CHART && sym != _Symbol) return(false);
   if(InpMagic >= 0 && magic != InpMagic) return(false);
   return(true);
  }

//+------------------------------------------------------------------+
double AtrValue(const string sym)
  {
   if(g_atr == INVALID_HANDLE || g_atrSym != sym)
     {
      if(g_atr != INVALID_HANDLE) IndicatorRelease(g_atr);
      g_atr    = iATR(sym, InpATRTf, InpATRPeriod);
      g_atrSym = sym;
     }
   if(g_atr == INVALID_HANDLE) return(0.0);
   double b[];
   if(CopyBuffer(g_atr, 0, 1, 1, b) != 1) return(0.0);
   return(b[0]);
  }

//+------------------------------------------------------------------+
int    g_managed = 0;
int    g_moved   = 0;
string g_last    = "-";

void Manage()
  {
   g_managed = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0 || !PositionSelectByTicket(ticket)) continue;
      string sym   = PositionGetString(POSITION_SYMBOL);
      long   magic = PositionGetInteger(POSITION_MAGIC);
      if(!Wanted(sym, magic)) continue;
      g_managed++;

      long   type  = PositionGetInteger(POSITION_TYPE);
      double open  = PositionGetDouble(POSITION_PRICE_OPEN);
      double sl    = PositionGetDouble(POSITION_SL);
      double tp    = PositionGetDouble(POSITION_TP);
      double pt    = SymbolInfoDouble(sym, SYMBOL_POINT);
      int    dg    = (int)SymbolInfoInteger(sym, SYMBOL_DIGITS);
      if(pt <= 0) continue;
      bool   buy   = (type == POSITION_TYPE_BUY);
      double price = buy ? SymbolInfoDouble(sym, SYMBOL_BID) : SymbolInfoDouble(sym, SYMBOL_ASK);
      if(price <= 0) continue;
      double profitPts = (buy ? price - open : open - price) / pt;

      double newSL = sl;
      // --- break-even
      if(InpBETrigger > 0 && profitPts >= InpBETrigger)
        {
         double be = buy ? open + InpBELock * pt : open - InpBELock * pt;
         if(Better(buy, be, newSL)) newSL = be;
        }
      // --- trailing
      if(InpTrailStart > 0 && profitPts >= InpTrailStart)
        {
         double dist = InpTrailDist * pt;
         if(InpTrailMode == TRAIL_ATR)
           {
            double a = AtrValue(sym);
            if(a > 0) dist = a * InpATRMult;
           }
         double tr = buy ? price - dist : price + dist;
         if(Better(buy, tr, newSL)) newSL = tr;
        }
      newSL = NormalizeDouble(newSL, dg);
      if(newSL == sl || !Better(buy, newSL, sl)) continue;
      if(sl != 0 && MathAbs(newSL - sl) < InpTrailStep * pt) continue;

      // --- broker limits
      double stopLvl   = (double)SymbolInfoInteger(sym, SYMBOL_TRADE_STOPS_LEVEL) * pt;
      double freezeLvl = (double)SymbolInfoInteger(sym, SYMBOL_TRADE_FREEZE_LEVEL) * pt;
      double minGap    = MathMax(stopLvl, freezeLvl);
      if(buy  && price - newSL <= minGap) continue;
      if(!buy && newSL - price <= minGap) continue;
      if(sl != 0)
        {
         if(buy  && price - sl <= freezeLvl) continue;
         if(!buy && sl - price <= freezeLvl) continue;
        }

      if(trade.PositionModify(ticket, newSL, tp))
        {
         g_moved++;
         g_last = StringFormat("#%I64u %s SL -> %s", ticket, sym, DoubleToString(newSL, dg));
        }
      else
         g_last = StringFormat("#%I64u modify failed (%u)", ticket, trade.ResultRetcode());
     }
   Panel();
  }

//+------------------------------------------------------------------+
bool Better(const bool buy, const double cand, const double cur)
  {
   if(cand <= 0) return(false);
   if(cur == 0) return(true);
   return(buy ? cand > cur : cand < cur);
  }

//+------------------------------------------------------------------+
void Label(const string name, const int y, const string text)
  {
   string n = PFX + name;
   if(ObjectFind(0, n) < 0)
     {
      ObjectCreate(0, n, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, n, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, n, OBJPROP_XDISTANCE, 12);
      ObjectSetInteger(0, n, OBJPROP_FONTSIZE, 9);
      ObjectSetString(0, n, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, n, OBJPROP_COLOR, InpPanelColor);
   ObjectSetString(0, n, OBJPROP_TEXT, text);
  }

void Panel()
  {
   if(!InpShowPanel) return;
   Label("t", 20, "EzoO Trade Manager");
   Label("a", 38, StringFormat("Scope: %s   Magic: %s", InpScope == SCOPE_CHART ? _Symbol : "all symbols",
                               InpMagic < 0 ? "all" : IntegerToString(InpMagic)));
   Label("b", 54, StringFormat("BE: %s   Trail: %s", InpBETrigger > 0 ? IntegerToString(InpBETrigger) + " pts" : "off",
                               InpTrailStart > 0 ? (InpTrailMode == TRAIL_ATR ? "ATR x" + DoubleToString(InpATRMult, 1)
                                                                              : IntegerToString(InpTrailDist) + " pts") : "off"));
   Label("c", 70, StringFormat("Managed positions: %d   SL moves: %d", g_managed, g_moved));
   Label("d", 86, "Last: " + g_last);
   ChartRedraw();
  }
//+------------------------------------------------------------------+

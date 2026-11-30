//+------------------------------------------------------------------+
//|                                                   TrailGuard.mq5 |
//| Looks after the stop loss on trades that are already open:       |
//| break-even first, then a trailing stop. On a live or demo chart  |
//| it places no trades and closes none. The stop is only ever       |
//| moved towards profit.                                            |
//+------------------------------------------------------------------+
#property copyright "ACTrades83"
#property version   "1.00"
#property strict

#include <Trade\Trade.mqh>

enum ENUM_TRAIL_MODE  { TRAIL_OFF = 0, TRAIL_POINTS = 1, TRAIL_ATR = 2 };
enum ENUM_SCOPE       { SCOPE_THIS_SYMBOL = 0, SCOPE_ALL_SYMBOLS = 1 };

input group "Break-even"
input int              InpBETrigger      = 150;          // Break-even trigger, points (0 = off)
input int              InpBELock         = 10;           // Locked profit, points
input group "Trailing stop"
input ENUM_TRAIL_MODE  InpTrailMode      = TRAIL_POINTS; // Trailing mode
input int              InpTrailStart     = 300;          // Trailing starts at profit, points
input int              InpTrailDistance  = 200;          // Trailing distance, points (fixed mode)
input double           InpATRMult        = 1.5;          // ATR multiple (ATR mode)
input int              InpATRPeriod      = 14;           // ATR period
input ENUM_TIMEFRAMES  InpATRTimeframe   = PERIOD_H1;    // ATR timeframe
input int              InpMinStep        = 20;           // Minimum step to move the stop, points
input group "Which positions"
input ENUM_SCOPE       InpScope          = SCOPE_THIS_SYMBOL; // Positions to manage
input long             InpMagic          = -1;           // Magic filter (-1 = any, 0 = manual only)
input group "Display / testing"
input bool             InpShowPanel      = true;         // Status panel on the chart
input bool             InpTesterDemo     = true;         // Strategy Tester only: open demo positions to manage

CTrade   trade;
string   g_atrSym[];
int      g_atrHandle[];
ulong    g_waitTicket[];
datetime g_waitUntil[];
int      g_managed   = 0;
int      g_moves     = 0;
string   g_lastEvent = "waiting for positions";
const string PFX     = "TG_";

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpBETrigger < 0 || InpBELock < 0 || InpTrailStart < 0 || InpTrailDistance < 0 ||
      InpMinStep < 0 || InpATRPeriod < 1 || InpATRMult <= 0)
     {
      Print("TrailGuard: an input is negative or zero where it cannot be. Check the inputs.");
      return INIT_PARAMETERS_INCORRECT;
     }
   if(InpBETrigger > 0 && InpBELock >= InpBETrigger)
      Print("TrailGuard: locked profit is not below the break-even trigger; the stop moves only once price allows it.");
   trade.SetAsyncMode(false);
   EventSetTimer(1);
   Manage();
   return INIT_SUCCEEDED;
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
   ObjectsDeleteAll(0, PFX);
  }

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
   TesterDemo();
   Manage();
  }

//+------------------------------------------------------------------+
//| Timer function: the same check once a second                     |
//+------------------------------------------------------------------+
void OnTimer()
  {
   Manage();
  }

//+------------------------------------------------------------------+
//| Main loop: check every position, move its stop if it improves    |
//+------------------------------------------------------------------+
void Manage()
  {
   g_managed = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0 || !PositionSelectByTicket(ticket))
         continue;
      string sym = PositionGetString(POSITION_SYMBOL);
      long magic = PositionGetInteger(POSITION_MAGIC);
      if(InpScope == SCOPE_THIS_SYMBOL && sym != _Symbol)
         continue;
      if(InpMagic == 0 && magic != 0)
         continue;
      if(InpMagic > 0 && magic != InpMagic)
         continue;
      g_managed++;
      if(TimeCurrent() < WaitUntil(ticket))
         continue;
      ManageOne(ticket, sym);
     }
   DrawPanel();
  }

//+------------------------------------------------------------------+
//| Work out the best stop for one position and send it              |
//+------------------------------------------------------------------+
void ManageOne(const ulong ticket, const string sym)
  {
   bool   isBuy = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY);
   double open  = PositionGetDouble(POSITION_PRICE_OPEN);
   double sl    = PositionGetDouble(POSITION_SL);
   double tp    = PositionGetDouble(POSITION_TP);
   double pt    = SymbolInfoDouble(sym, SYMBOL_POINT);
   double bid   = SymbolInfoDouble(sym, SYMBOL_BID);
   double ask   = SymbolInfoDouble(sym, SYMBOL_ASK);
   if(pt <= 0 || bid <= 0 || ask <= 0)
      return;

//--- Profit is measured at the price the position would close at.
   double price     = isBuy ? bid : ask;
   double profitPts = isBuy ? (bid - open) / pt : (open - ask) / pt;
   double target    = sl;   // best stop found so far; 0 = none yet

//--- 1) Break-even plus locked profit
   if(InpBETrigger > 0 && profitPts >= InpBETrigger)
     {
      double be = isBuy ? open + InpBELock * pt : open - InpBELock * pt;
      target = Better(isBuy, target, be);
     }

//--- 2) Trailing stop
   if(InpTrailMode != TRAIL_OFF && profitPts >= InpTrailStart)
     {
      double dist = 0;
      if(InpTrailMode == TRAIL_POINTS)
         dist = InpTrailDistance * pt;
      else
        {
         double atr = ATRValue(sym);
         if(atr > 0)
            dist = atr * InpATRMult;
        }
      if(dist > 0)
         target = Better(isBuy, target, isBuy ? bid - dist : ask + dist);
     }

   if(target == sl || target <= 0)
      return;
   target = RoundToTick(sym, target);

//--- Move the stop only towards profit, and only when the move is big enough to be worth sending.
   if(sl > 0)
     {
      double gain = isBuy ? target - sl : sl - target;
      if(gain < InpMinStep * pt || gain <= 0)
         return;
     }

//--- Broker rules: new stop must sit outside the stops level, and an existing
//--- SL/TP inside the freeze level cannot be changed at all.
   int    stopsLvl  = (int)SymbolInfoInteger(sym, SYMBOL_TRADE_STOPS_LEVEL);
   int    freezeLvl = (int)SymbolInfoInteger(sym, SYMBOL_TRADE_FREEZE_LEVEL);
   double minDist   = MathMax(stopsLvl, freezeLvl) * pt;
   double newGap    = isBuy ? price - target : target - price;
   if(newGap <= 0 || newGap < minDist)
      return;   // not allowed yet; it is checked again next second
   if(freezeLvl > 0)
     {
      if(sl > 0 && MathAbs(price - sl) <= freezeLvl * pt)
         return;
      if(tp > 0 && MathAbs(price - tp) <= freezeLvl * pt)
         return;
     }

   if(trade.PositionModify(ticket, target, tp))
     {
      g_moves++;
      g_lastEvent = StringFormat("#%I64u %s stop %s -> %s", ticket, sym,
                                 sl > 0 ? DoubleToString(sl, (int)SymbolInfoInteger(sym, SYMBOL_DIGITS)) : "none",
                                 DoubleToString(target, (int)SymbolInfoInteger(sym, SYMBOL_DIGITS)));
      Print("TrailGuard: ", g_lastEvent);
     }
   else
     {
      SetWait(ticket, TimeCurrent() + 60);
      g_lastEvent = StringFormat("#%I64u rejected (%u %s), retry in 60 s", ticket,
                                 trade.ResultRetcode(), trade.ResultRetcodeDescription());
      Print("TrailGuard: ", g_lastEvent);
     }
  }

//+------------------------------------------------------------------+
//| The better of two stops for the trade's direction                |
//+------------------------------------------------------------------+
double Better(const bool isBuy, const double cur, const double cand)
  {
   if(cur <= 0)
      return cand;
   return isBuy ? MathMax(cur, cand) : MathMin(cur, cand);
  }

//+------------------------------------------------------------------+
//| Round a price to the symbol's tick size                          |
//+------------------------------------------------------------------+
double RoundToTick(const string sym, const double p)
  {
   double tick = SymbolInfoDouble(sym, SYMBOL_TRADE_TICK_SIZE);
   int digits  = (int)SymbolInfoInteger(sym, SYMBOL_DIGITS);
   if(tick > 0)
      return NormalizeDouble(MathRound(p / tick) * tick, digits);
   return NormalizeDouble(p, digits);
  }

//+------------------------------------------------------------------+
//| ATR of the last closed bar, one handle per symbol                |
//+------------------------------------------------------------------+
double ATRValue(const string sym)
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
      idx = ArraySize(g_atrSym);
      ArrayResize(g_atrSym, idx + 1);
      ArrayResize(g_atrHandle, idx + 1);
      g_atrSym[idx]    = sym;
      g_atrHandle[idx] = iATR(sym, InpATRTimeframe, InpATRPeriod);
     }
   if(g_atrHandle[idx] == INVALID_HANDLE)
      return 0;
   double buf[];
   if(CopyBuffer(g_atrHandle[idx], 0, 1, 1, buf) != 1)
      return 0;
   return buf[0];
  }

//+------------------------------------------------------------------+
//| 60-second wait after a rejected change, per position             |
//+------------------------------------------------------------------+
datetime WaitUntil(const ulong ticket)
  {
   for(int i = 0; i < ArraySize(g_waitTicket); i++)
      if(g_waitTicket[i] == ticket)
         return g_waitUntil[i];
   return 0;
  }

//+------------------------------------------------------------------+
//| Remember when a refused position may be tried again              |
//+------------------------------------------------------------------+
void SetWait(const ulong ticket, const datetime until)
  {
   for(int i = 0; i < ArraySize(g_waitTicket); i++)
      if(g_waitTicket[i] == ticket)
        {
         g_waitUntil[i] = until;
         return;
        }
   int n = ArraySize(g_waitTicket);
   ArrayResize(g_waitTicket, n + 1);
   ArrayResize(g_waitUntil, n + 1);
   g_waitTicket[n] = ticket;
   g_waitUntil[n]  = until;
  }

//+------------------------------------------------------------------+
//| Create or update one text label of the status panel              |
//+------------------------------------------------------------------+
void Label(const string name, const int y, const string text, const color clr, const int size = 9)
  {
   string n = PFX + name;
   if(ObjectFind(0, n) < 0)
     {
      ObjectCreate(0, n, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, n, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, n, OBJPROP_XDISTANCE, 14);
      ObjectSetString(0, n, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, n, OBJPROP_FONTSIZE, size);
   ObjectSetInteger(0, n, OBJPROP_COLOR, clr);
   ObjectSetString(0, n, OBJPROP_TEXT, text);
  }

//+------------------------------------------------------------------+
//| Status panel: settings, counts and the last event                |
//+------------------------------------------------------------------+
void DrawPanel()
  {
   if(!InpShowPanel)
      return;
   string bg = PFX + "bg";
   if(ObjectFind(0, bg) < 0)
     {
      ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, bg, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, bg, OBJPROP_XDISTANCE, 6);
      ObjectSetInteger(0, bg, OBJPROP_YDISTANCE, 22);
      ObjectSetInteger(0, bg, OBJPROP_XSIZE, 380);
      ObjectSetInteger(0, bg, OBJPROP_YSIZE, 112);
      ObjectSetInteger(0, bg, OBJPROP_BGCOLOR, C'20,28,44');
      ObjectSetInteger(0, bg, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, bg, OBJPROP_COLOR, C'70,110,160');
      ObjectSetInteger(0, bg, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, bg, OBJPROP_HIDDEN, true);
     }
   string mode = InpTrailMode == TRAIL_OFF ? "off" :
                 InpTrailMode == TRAIL_POINTS ? StringFormat("%d pts", InpTrailDistance) :
                 StringFormat("%.1f x ATR(%d)", InpATRMult, InpATRPeriod);
   string mag  = InpMagic < 0 ? "any" : (InpMagic == 0 ? "manual only" : IntegerToString(InpMagic));
   Label("t", 28,  "TrailGuard  -  stop manager (never opens or closes)", C'135,200,255', 10);
   Label("a", 50,  StringFormat("Break-even: %s   Trailing: %s",
                                InpBETrigger > 0 ? StringFormat("+%d -> lock %d pts", InpBETrigger, InpBELock) : "off", mode), clrWhite);
   Label("b", 68,  StringFormat("Scope: %s   Magic: %s   Step: %d pts",
                                InpScope == SCOPE_THIS_SYMBOL ? _Symbol : "all symbols", mag, InpMinStep), clrWhite);
   Label("c", 86,  StringFormat("Positions managed: %d   Stops moved: %d", g_managed, g_moves), clrWhite);
   Label("d", 104, "Last: " + g_lastEvent, C'200,200,200', 8);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Is the symbol inside a trading session right now?                |
//| No session data at all counts as open. A session that runs       |
//| through midnight is read from yesterday's table as well.         |
//+------------------------------------------------------------------+
bool SessionOpen(const string sym)
  {
   MqlDateTime now;
   TimeToStruct(TimeCurrent(), now);
   int      secs      = now.hour * 3600 + now.min * 60 + now.sec;
   int      today     = now.day_of_week;
   int      yesterday = (today + 6) % 7;
   datetime from      = 0;
   datetime to        = 0;
   bool     any       = false;
//--- today's sessions
   for(uint i = 0; SymbolInfoSessionTrade(sym, (ENUM_DAY_OF_WEEK)today, i, from, to); i++)
     {
      any = true;
      int f = (int)from;
      int t = (int)to;
      if(t <= f)
         t += 86400;
      if(secs >= f && secs < t)
         return true;
     }
//--- a session that began yesterday and runs past midnight
   for(uint i = 0; SymbolInfoSessionTrade(sym, (ENUM_DAY_OF_WEEK)yesterday, i, from, to); i++)
     {
      any = true;
      int f = (int)from;
      int t = (int)to;
      if(t <= f)
         t += 86400;
      if(secs + 86400 >= f && secs + 86400 < t)
         return true;
     }
   return !any;
  }

//+------------------------------------------------------------------+
//| Strategy Tester ONLY: opens one demo position at a time so the   |
//| stop handling can be watched. Does nothing on a real chart.      |
//+------------------------------------------------------------------+
void TesterDemo()
  {
   if(!InpTesterDemo || !MQLInfoInteger(MQL_TESTER))
      return;
   if(PositionsTotal() > 0)
      return;
   static datetime lastBar = 0;
   datetime bar = iTime(_Symbol, PERIOD_H1, 0);
   if(bar == lastBar)
      return;
   lastBar = bar;
   double pt  = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   double vol = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   bool   buy = (iClose(_Symbol, PERIOD_H1, 1) > iOpen(_Symbol, PERIOD_H1, 1));
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   if(pt <= 0 || vol <= 0 || ask <= 0 || bid <= 0)
      return;
   if(SymbolInfoInteger(_Symbol, SYMBOL_TRADE_MODE) != SYMBOL_TRADE_MODE_FULL)
      return;   // the symbol does not allow new trades in both directions
   if(!SessionOpen(_Symbol))
      return;   // the market is closed for trading at this moment
//--- The practice stop must sit outside the broker's minimum distance, spread included.
   int    stopsLvl = (int)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL);
   int    spread   = (int)MathRound((ask - bid) / pt);
   int    risk     = MathMax(MathMax(InpTrailStart, 400), stopsLvl + spread + 10);
//--- No practice trade without the free margin for it.
   double margin = 0;
   if(!OrderCalcMargin(buy ? ORDER_TYPE_BUY : ORDER_TYPE_SELL, _Symbol, vol, buy ? ask : bid, margin) ||
      margin > AccountInfoDouble(ACCOUNT_MARGIN_FREE))
      return;
   trade.SetExpertMagicNumber(InpMagic > 0 ? InpMagic : 0);
   if(buy)
      trade.Buy(vol, _Symbol, ask, RoundToTick(_Symbol, ask - risk * pt), 0, "tester demo");
   else
      trade.Sell(vol, _Symbol, bid, RoundToTick(_Symbol, bid + risk * pt), 0, "tester demo");
  }
//+------------------------------------------------------------------+

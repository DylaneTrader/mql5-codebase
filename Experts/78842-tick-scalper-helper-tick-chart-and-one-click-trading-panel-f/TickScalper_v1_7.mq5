//+------------------------------------------------------------------+
//|  TickScalper v1.7                                                |
//|  Tick chart (canvas) + one-click scalping panel                  |
//|                                                                  |
//|  CHANGELOG                                                       |
//|  v1.7  - FIX (Market validation): closing a position whose SL/TP   |
//|          is inside SYMBOL_TRADE_FREEZE_LEVEL was rejected by the  |
//|          server ("close to market"). Such positions are now      |
//|          skipped until price moves away; failed demo closes are  |
//|          retried at most once per second (no log spam)           |
//|  v1.6  - Backtesting: runs in the Strategy Tester. Visual mode =  |
//|          full manual panel on historical ticks. Any mode =       |
//|          optional built-in demo rule (tester only, never live).  |
//|          Session statistics on chart, OnTester() criterion.      |
//|        - Market-validation hardening: stops-level aware SL/TP,   |
//|          pending price distance check, margin/volume checks in   |
//|          auto mode, no UI calls in non-visual tester, divide-by- |
//|          zero guards                                             |
//|  v1.5  - GUI text explanations removed; they now appear in a     |
//|          tooltip when hovering over the word "Info"               |
//|  v1.4  - All settings are EA inputs (grouped, incl. colours,     |
//|          default TP/SL, ticks/bar, zoom padding, render rate)    |
//|        - EA is visible: native chart stays on, EA name+version   |
//|          shown in the header                                     |
//|        - Vertical zoom is draggable: drag the price axis = zoom, |
//|          drag the chart = pan, double-click axis or "Y Auto"     |
//|          button = back to auto-fit                               |
//|        - Pending orders at the clicked price:                    |
//|            Ctrl+click  = BUY  limit/stop at cursor price         |
//|            Shift+click = SELL limit/stop at cursor price         |
//|          (crosshair + order type preview while key is held).     |
//|          Native right-click > Trading menu is also kept in sync  |
//|          with the tick-chart scale.                              |
//|  v1.3  - Vertical zoom fits only visible ticks                   |
//|  v1.2  - Live BID and ASK lines with price tags                  |
//|  v1.1  - OrderSendAsync checked, compact 2px ticks, time mode,   |
//|          trade levels on chart                                   |
//|  v1.0  - Initial release                                         |
//+------------------------------------------------------------------+
#property copyright "Tick Scalper Helper"
#property version   "1.70"
#property description "TickScalper v1.7 - tick chart + quick trade panel. Attach to the symbol you trade."

#include <Canvas\Canvas.mqh>

//--- inputs --------------------------------------------------------
input group "=== Trading ==="
input double InpLots          = 0.01;   // Default lot size
input int    InpDeviation     = 30;     // Max slippage (points)
input ulong  InpMagic         = 0;      // Magic number
input bool   InpTPOn          = false;  // Take profit enabled at start
input int    InpTPPoints      = 50;     // Take profit distance (points)
input bool   InpSLOn          = false;  // Stop loss enabled at start
input int    InpSLPoints      = 50;     // Stop loss distance (points)
input bool   InpPendingClick  = true;   // Ctrl/Shift+click places pending orders

input group "=== Tick chart ==="
input int    InpTicksPerBar   = 1;      // Ticks per bar at start
input int    InpMaxTicksPerBar= 4096;   // Maximum ticks per bar (+ button)
input int    InpBarWidth      = 2;      // Width of each tick/bar (px)
input int    InpLineWidth     = 2;      // Line thickness (px)
input bool   InpTimeMode      = false;  // Time-scaled x axis at start
input double InpPxPerSecond   = 10.0;   // Time mode: pixels per second
input double InpPadPercent    = 5.0;    // Vertical padding of auto zoom (%)
input bool   InpSkipUnchanged = true;   // Ignore ticks where BID did not change
input int    InpPreloadTicks  = 10000;  // Ticks loaded from history at start

input group "=== Display ==="
input bool   InpDarkMode      = true;   // Dark mode at start
input bool   InpShowBidAsk    = true;   // Show BID / ASK lines
input bool   InpShowLevels    = true;   // Show positions, pending orders, SL, TP
input color  InpColUp         = C'38,166,91';    // Up colour
input color  InpColDown       = C'229,57,53';    // Down colour
input color  InpColAsk        = C'0,150,170';    // ASK line colour
input color  InpColBuyLevel   = C'41,121,255';   // Buy position / pending colour
input color  InpColSellLevel  = C'255,145,0';    // Sell position / pending colour
input int    InpRenderMs      = 15;     // Chart refresh interval (ms)

input group "=== Backtest (Strategy Tester only) ==="
input bool   InpBtAuto        = true;   // Run built-in demo rule in tester (never active on live charts)
input int    InpBtTicks       = 4;      // Entry: consecutive ticks in one direction
input int    InpBtTP          = 40;     // Take profit (points)
input int    InpBtSL          = 60;     // Stop loss (points)
input int    InpBtMaxSpread   = 0;      // Max spread to enter (points, 0 = off)
input int    InpBtMaxHoldSec  = 60;     // Close position after N seconds (0 = off)
input int    InpBtCooldownSec = 10;     // Pause after each entry (seconds)

//--- layout
#define CAP      262144          // tick ring buffer (power of 2)
#define MASK     262143
#define MAXPTS   32768           // max points drawn
#define MAXLV    128             // max trade levels tracked
#define PANEL_W  196
#define AXIS_W   70
#define STRIP_H  36
#define INFO_X1  8              // "Info" hover area (panel coordinates)
#define INFO_Y1  352
#define INFO_X2  52
#define INFO_Y2  370

//--- object names
#define N_BUY   "TS_buy"
#define N_SELL  "TS_sell"
#define N_LOTS  "TS_lots"
#define N_TPT   "TS_tp_toggle"
#define N_TPE   "TS_tp_edit"
#define N_SLT   "TS_sl_toggle"
#define N_SLE   "TS_sl_edit"
#define N_CB    "TS_close_buy"
#define N_CS    "TS_close_sell"
#define N_CP    "TS_close_profit"
#define N_CA    "TS_close_all"
#define N_MINUS "TS_minus"
#define N_PLUS  "TS_plus"
#define N_TIMET "TS_time_toggle"
#define N_TIMEE "TS_time_edit"
#define N_AUTOY "TS_auto_y"
#define N_THEME "TS_theme"
#define N_CV    "TS_canvas"

//--- state
CCanvas  g_cv;
double   g_ring[CAP];
long     g_tms[CAP];              // tick time (msc) ring
long     g_n = 0;                 // total ticks stored
double   g_lastP = 0;
double   g_bid = 0, g_ask = 0;
double   g_spreadPts = 0;
double   g_cl[MAXPTS];            // scratch: visible closes (0 = newest)
int      g_off[MAXPTS];           // scratch: x offset from newest point
long     g_tpb = 1;               // ticks per bar
bool     g_dark = true;
bool     g_dirty = true;
int      g_w = 0, g_h = 0;
string   g_status = "";

double   g_lots = 0.01;
int      g_lotDigits = 2;
bool     g_tpOn = false, g_slOn = false;
int      g_tpPts = 50, g_slPts = 50;
bool     g_timeMode = false;
double   g_pxPerSec = 10.0;

//--- trade levels (0 buy pos, 1 sell pos, 2 SL, 3 TP, 4 buy pending, 5 sell pending)
double   g_lvP[MAXLV];
int      g_lvK[MAXLV];
double   g_lvV[MAXLV];
string   g_lvT[MAXLV];
int      g_nlv = 0;

MqlTradeRequest g_req;
MqlTradeResult  g_res;
ENUM_ORDER_TYPE_FILLING g_fill = ORDER_FILLING_IOC;

//--- price<->pixel mapping (set in DrawChart)
double   g_pmax = 0, g_pscale = 0;
int      g_yT = 0;
double   g_vMax = 0, g_vMin = 0;          // currently displayed range

//--- chart area (set in Render, used for mouse hit-testing)
int      g_xL = 0, g_xR = 0, g_yTc = 0, g_yBc = 0;

//--- vertical zoom
bool     g_autoY = true;
double   g_manMax = 0, g_manMin = 0;
int      g_drag = 0;                       // 0 none, 1 zoom (axis), 2 pan (chart)
int      g_dragY = 0;
double   g_dragMax = 0, g_dragMin = 0;
uint     g_lastAxisPress = 0;

//--- mouse
bool     g_prevL = false, g_prevR = false;
int      g_mx = 0, g_my = 0;
uint     g_mfl = 0;
bool     g_cross = false;

//--- run environment
bool     g_isTester = false, g_visual = false, g_gui = true;

//--- session statistics
datetime g_t0 = 0;
int      g_stN = 0, g_stW = 0;
double   g_stNet = 0;

//--- backtest engine state
double   g_btPrev = 0;
int      g_btRun = 0;
datetime g_btLast = 0;
datetime g_btRetry = 0;           // earliest time for the next close attempt after a failure
bool     g_info = false;                   // mouse is over the "Info" word
uint     g_lastMouseMs = 0;

//--- native chart scale sync (so the right-click trading menu uses our scale)
double   g_synMax = 0, g_synMin = 0;
uint     g_lastSync = 0;
bool     g_needSync = false;

//--- original chart settings (restored on exit)
long     g_oMode, g_oGrid, g_oDate, g_oPrice, g_oScroll, g_oFix, g_oLine, g_oBack, g_oMouseEv, g_oOhlc;

//+------------------------------------------------------------------+
//| Theme helpers                                                    |
//+------------------------------------------------------------------+
color cBg()      { return g_dark ? C'16,18,22'    : C'255,255,255'; }
color cPanel()   { return g_dark ? C'24,27,32'    : C'240,242,245'; }
color cGrid()    { return g_dark ? C'42,46,54'    : C'225,228,232'; }
color cTxt()     { return g_dark ? C'165,171,182' : C'70,75,85';    }
color cBtnBg()   { return g_dark ? C'48,52,61'    : C'222,226,232'; }
color cBtnFg()   { return g_dark ? C'225,228,234' : C'30,34,40';    }
color cEdBg()    { return g_dark ? C'32,35,42'    : C'255,255,255'; }
color cUp()      { return InpColUp;        }
color cDn()      { return InpColDown;      }
color cFlat()    { return g_dark ? C'120,125,135' : C'150,155,165'; }
color cBuyLv()   { return InpColBuyLevel;  }
color cSellLv()  { return InpColSellLevel; }
color cAskLn()   { return InpColAsk;       }

//+------------------------------------------------------------------+
//| UI creation                                                      |
//+------------------------------------------------------------------+
void MakeBtn(string n, string txt, int x, int y, int w, int h)
{
   ObjectCreate(0, n, OBJ_BUTTON, 0, 0, 0);
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, n, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, n, OBJPROP_YSIZE, h);
   ObjectSetString (0, n, OBJPROP_TEXT, txt);
   ObjectSetString (0, n, OBJPROP_FONT, "Segoe UI");
   ObjectSetInteger(0, n, OBJPROP_FONTSIZE, 9);
   ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
   ObjectSetInteger(0, n, OBJPROP_ZORDER, 10);
}

void MakeEdit(string n, string txt, int x, int y, int w, int h)
{
   ObjectCreate(0, n, OBJ_EDIT, 0, 0, 0);
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, n, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, n, OBJPROP_YSIZE, h);
   ObjectSetString (0, n, OBJPROP_TEXT, txt);
   ObjectSetString (0, n, OBJPROP_FONT, "Segoe UI");
   ObjectSetInteger(0, n, OBJPROP_FONTSIZE, 9);
   ObjectSetInteger(0, n, OBJPROP_ALIGN, ALIGN_CENTER);
   ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
   ObjectSetInteger(0, n, OBJPROP_ZORDER, 10);
}

void Skin(string n, color bg, color fg)
{
   ObjectSetInteger(0, n, OBJPROP_BGCOLOR, bg);
   ObjectSetInteger(0, n, OBJPROP_COLOR, fg);
   ObjectSetInteger(0, n, OBJPROP_BORDER_COLOR, g_dark ? C'70,75,85' : C'180,185,195');
}

void SetToggle(string n, string label, bool on)
{
   ObjectSetString(0, n, OBJPROP_TEXT, label + (on ? " ON" : " OFF"));
   Skin(n, on ? C'33,111,214' : cBtnBg(), on ? clrWhite : cBtnFg());
}

void ApplyTheme()
{
   string neutral[] = {N_CB, N_CS, N_CP, N_CA, N_MINUS, N_PLUS, N_THEME};
   for(int i = 0; i < ArraySize(neutral); i++) Skin(neutral[i], cBtnBg(), cBtnFg());
   Skin(N_BUY,  cUp(), clrWhite);
   Skin(N_SELL, cDn(), clrWhite);
   Skin(N_LOTS,  cEdBg(), cBtnFg());
   Skin(N_TPE,   cEdBg(), cBtnFg());
   Skin(N_SLE,   cEdBg(), cBtnFg());
   Skin(N_TIMEE, cEdBg(), cBtnFg());
   SetToggle(N_TPT,   "TP",     g_tpOn);
   SetToggle(N_SLT,   "SL",     g_slOn);
   SetToggle(N_TIMET, "Time",   g_timeMode);
   SetToggle(N_AUTOY, "Y Auto", g_autoY);
   ObjectSetString(0, N_THEME, OBJPROP_TEXT, g_dark ? "Light mode" : "Dark mode");
   g_dirty = true;
}

void CreateUI()
{
   MakeBtn (N_BUY,   "BUY",  8,  10, 86, 46);
   MakeBtn (N_SELL,  "SELL", 98, 10, 86, 46);
   MakeEdit(N_LOTS,  DoubleToString(g_lots, g_lotDigits), 60, 64, 124, 24);
   MakeBtn (N_TPT,   "TP OFF", 8,  96,  60, 24);
   MakeEdit(N_TPE,   IntegerToString(g_tpPts), 72, 96, 112, 24);
   MakeBtn (N_SLT,   "SL OFF", 8,  126, 60, 24);
   MakeEdit(N_SLE,   IntegerToString(g_slPts), 72, 126, 112, 24);
   MakeBtn (N_CB,    "Close Buy",    8,  162, 86, 30);
   MakeBtn (N_CS,    "Close Sell",   98, 162, 86, 30);
   MakeBtn (N_CP,    "Close Profit", 8,  198, 86, 30);
   MakeBtn (N_CA,    "Close All",    98, 198, 86, 30);
   MakeBtn (N_MINUS, "-", 8,   244, 40, 30);
   MakeBtn (N_PLUS,  "+", 144, 244, 40, 30);
   MakeBtn (N_TIMET, "Time OFF", 8, 282, 60, 24);
   MakeEdit(N_TIMEE, DoubleToString(g_pxPerSec, 1), 72, 282, 112, 24);
   MakeBtn (N_AUTOY, "Y Auto ON", 8,  318, 86, 26);
   MakeBtn (N_THEME, "", 98, 318, 86, 26);
   ApplyTheme();
}

//+------------------------------------------------------------------+
//| Lot helpers                                                      |
//+------------------------------------------------------------------+
double NormLots(double v)
{
   double mn = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double mx = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   double st = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   if(st <= 0) st = mn;
   if(st <= 0) return v;
   v = MathFloor(v / st + 0.5) * st;
   if(v < mn) v = mn;
   if(v > mx) v = mx;
   return NormalizeDouble(v, g_lotDigits);
}

double SnapPrice(double p)
{
   double ts = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   if(ts <= 0) ts = _Point;
   return NormalizeDouble(MathRound(p / ts) * ts, _Digits);
}

// SL/TP distance in price units, never below the broker's minimum (stops level + spread)
double StopDist(int pts, double spread)
{
   double md   = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL) * _Point;
   double need = md + spread + _Point;
   double d    = pts * _Point;
   return (d < need) ? need : d;
}

// true when the SELECTED position cannot be closed/modified right now because its SL or TP
// is within the broker's freeze level of the current price
bool PosFrozen(double bid, double ask)
{
   long fl = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_FREEZE_LEVEL);
   if(fl <= 0) return false;
   double fz  = (double)fl * _Point;
   bool   buy = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY);
   double cur = buy ? bid : ask;
   double sl = PositionGetDouble(POSITION_SL), tp = PositionGetDouble(POSITION_TP);
   if(tp > 0 && MathAbs(tp - cur) <= fz) return true;
   if(sl > 0 && MathAbs(sl - cur) <= fz) return true;
   return false;
}

double PriceAt(int y)
{
   if(g_pscale <= 0) return 0;
   return g_pmax - (double)(y - g_yT) / g_pscale;
}

//+------------------------------------------------------------------+
//| Trading - hot path. Pre-built request, async send.               |
//+------------------------------------------------------------------+
void SendMarket(ENUM_ORDER_TYPE type)
{
   MqlTick t;
   if(!SymbolInfoTick(_Symbol, t)) return;
   bool   buy = (type == ORDER_TYPE_BUY);
   double p   = buy ? t.ask : t.bid;

   g_req.action       = TRADE_ACTION_DEAL;
   g_req.position     = 0;
   g_req.type         = type;
   g_req.type_filling = g_fill;
   g_req.volume       = g_lots;
   g_req.price        = p;
   g_req.sl           = 0;
   g_req.tp           = 0;
   double spr = t.ask - t.bid;
   if(g_slOn) { double d = StopDist(g_slPts, spr); g_req.sl = NormalizeDouble(buy ? p - d : p + d, _Digits); }
   if(g_tpOn) { double d = StopDist(g_tpPts, spr); g_req.tp = NormalizeDouble(buy ? p + d : p - d, _Digits); }

   if(!OrderSendAsync(g_req, g_res))
   {
      int err = GetLastError();
      g_status = StringFormat("Send failed: err %d, ret %u", err, g_res.retcode);
      Print("TickScalper: OrderSendAsync failed. error=", err, " retcode=", g_res.retcode);
      g_dirty = true;
   }
}

// pending order at an exact price (limit/stop chosen automatically)
ENUM_ORDER_TYPE PendingTypeFor(bool buy, double price)
{
   if(buy) return (price < g_ask) ? ORDER_TYPE_BUY_LIMIT  : ORDER_TYPE_BUY_STOP;
   else    return (price > g_bid) ? ORDER_TYPE_SELL_LIMIT : ORDER_TYPE_SELL_STOP;
}

string PendingText(bool buy, double price)
{
   string nm;
   if(buy) nm = (price < g_ask) ? "BUY LIMIT"  : "BUY STOP";
   else    nm = (price > g_bid) ? "SELL LIMIT" : "SELL STOP";
   return nm + " @" + DoubleToString(price, _Digits);
}

void PlacePending(bool buy, double price)
{
   if(price <= 0 || g_ask <= 0 || g_bid <= 0) return;
   price = SnapPrice(price);

   // price must respect the broker's minimum distance from the market
   double md = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL) * _Point;
   ENUM_ORDER_TYPE ot = PendingTypeFor(buy, price);
   bool tooClose = (ot == ORDER_TYPE_BUY_LIMIT  && price > g_ask - md) ||
                   (ot == ORDER_TYPE_BUY_STOP   && price < g_ask + md) ||
                   (ot == ORDER_TYPE_SELL_LIMIT && price < g_bid + md) ||
                   (ot == ORDER_TYPE_SELL_STOP  && price > g_bid - md);
   if(tooClose)
   {
      g_status = "Pending price too close to market (stops level)";
      g_dirty = true;
      return;
   }

   g_req.action       = TRADE_ACTION_PENDING;
   g_req.position     = 0;
   g_req.type         = ot;
   g_req.type_filling = ORDER_FILLING_RETURN;
   g_req.type_time    = ORDER_TIME_GTC;
   g_req.volume       = g_lots;
   g_req.price        = price;
   g_req.sl           = 0;
   g_req.tp           = 0;
   double spr = g_ask - g_bid;
   if(g_slOn) { double d = StopDist(g_slPts, spr); g_req.sl = NormalizeDouble(buy ? price - d : price + d, _Digits); }
   if(g_tpOn) { double d = StopDist(g_tpPts, spr); g_req.tp = NormalizeDouble(buy ? price + d : price - d, _Digits); }

   if(!OrderSendAsync(g_req, g_res))
   {
      int err = GetLastError();
      g_status = StringFormat("Pending failed: err %d, ret %u", err, g_res.retcode);
      Print("TickScalper: pending OrderSendAsync failed. error=", err, " retcode=", g_res.retcode);
      g_dirty = true;
   }
   g_req.type_filling = g_fill;   // restore for market orders
}

// mode: 0 = all, 1 = buys, 2 = sells, 3 = profitable only
void ClosePositions(int mode)
{
   MqlTick t;
   if(!SymbolInfoTick(_Symbol, t)) return;

   g_req.action       = TRADE_ACTION_DEAL;
   g_req.type_filling = g_fill;
   g_req.sl = 0;
   g_req.tp = 0;
   int failed = 0, lastErr = 0, frozen = 0;

   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong tk = PositionGetTicket(i);
      if(tk == 0) continue;
      if(PositionGetString(POSITION_SYMBOL) != _Symbol) continue;
      long pt = PositionGetInteger(POSITION_TYPE);
      if(mode == 1 && pt != POSITION_TYPE_BUY)  continue;
      if(mode == 2 && pt != POSITION_TYPE_SELL) continue;
      if(mode == 3 && PositionGetDouble(POSITION_PROFIT) <= 0) continue;
      if(PosFrozen(t.bid, t.ask)) { frozen++; continue; }   // server would reject: freeze level

      g_req.position = tk;
      g_req.volume   = PositionGetDouble(POSITION_VOLUME);
      if(pt == POSITION_TYPE_BUY) { g_req.type = ORDER_TYPE_SELL; g_req.price = t.bid; }
      else                        { g_req.type = ORDER_TYPE_BUY;  g_req.price = t.ask; }

      if(!OrderSendAsync(g_req, g_res))
      {
         failed++;
         lastErr = GetLastError();
         Print("TickScalper: close failed. ticket=", tk, " error=", lastErr, " retcode=", g_res.retcode);
      }
   }
   g_req.position = 0;

   if(failed > 0)
   {
      g_status = StringFormat("Close failed x%d: err %d", failed, lastErr);
      g_dirty = true;
   }
   else if(frozen > 0)
   {
      g_status = StringFormat("%d position(s) inside freeze level - press again", frozen);
      g_dirty = true;
   }
}

//+------------------------------------------------------------------+
//| Backtest engine: simple tick-momentum demo rule.                 |
//| Runs ONLY inside the Strategy Tester (g_isTester), so the order  |
//| handling can be backtested unattended. Never active on live      |
//| charts. Synchronous OrderSend with full pre-checks.              |
//+------------------------------------------------------------------+
bool BtFindPos(ulong &ticket, datetime &opened)
{
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong tk = PositionGetTicket(i);
      if(tk == 0) continue;
      if(PositionGetString(POSITION_SYMBOL) != _Symbol) continue;
      if((ulong)PositionGetInteger(POSITION_MAGIC) != InpMagic + 1) continue;
      ticket = tk;
      opened = (datetime)PositionGetInteger(POSITION_TIME);
      return true;
   }
   return false;
}

void BtClose(ulong ticket)
{
   if(TimeCurrent() < g_btRetry) return;                 // back off after a failed attempt
   if(!PositionSelectByTicket(ticket)) return;
   MqlTick t;
   if(!SymbolInfoTick(_Symbol, t)) return;
   if(PosFrozen(t.bid, t.ask)) return;                   // inside freeze level: try again on a later tick
   long pt = PositionGetInteger(POSITION_TYPE);

   MqlTradeRequest rq; MqlTradeResult rs;
   ZeroMemory(rq); ZeroMemory(rs);
   rq.action       = TRADE_ACTION_DEAL;
   rq.symbol       = _Symbol;
   rq.position     = ticket;
   rq.volume       = PositionGetDouble(POSITION_VOLUME);
   rq.type         = (pt == POSITION_TYPE_BUY) ? ORDER_TYPE_SELL : ORDER_TYPE_BUY;
   rq.price        = (pt == POSITION_TYPE_BUY) ? t.bid : t.ask;
   rq.deviation    = InpDeviation;
   rq.magic        = InpMagic + 1;
   rq.type_filling = g_fill;
   if(!OrderSend(rq, rs) || (rs.retcode != TRADE_RETCODE_DONE && rs.retcode != TRADE_RETCODE_PLACED))
   {
      g_btRetry = TimeCurrent() + 1;
      Print("TickScalper[backtest]: close failed, retcode=", rs.retcode);
   }
}

void BtOpen(bool buy, const MqlTick &t)
{
   if((ENUM_SYMBOL_TRADE_MODE)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_MODE) != SYMBOL_TRADE_MODE_FULL) return;

   ENUM_ORDER_TYPE ot = buy ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
   double p   = buy ? t.ask : t.bid;
   double vol = NormLots(g_lots);
   double lim = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_LIMIT);
   if(vol <= 0 || (lim > 0 && vol > lim)) return;

   // margin check: never send an order the account cannot afford
   double margin = 0;
   if(!OrderCalcMargin(ot, _Symbol, vol, p, margin)) return;
   if(margin <= 0 || margin > AccountInfoDouble(ACCOUNT_MARGIN_FREE) * 0.9) return;

   double spr = t.ask - t.bid;
   double sld = StopDist(InpBtSL, spr);
   double tpd = StopDist(InpBtTP, spr);

   MqlTradeRequest rq; MqlTradeResult rs;
   ZeroMemory(rq); ZeroMemory(rs);
   rq.action       = TRADE_ACTION_DEAL;
   rq.symbol       = _Symbol;
   rq.volume       = vol;
   rq.type         = ot;
   rq.price        = p;
   rq.sl           = NormalizeDouble(buy ? p - sld : p + sld, _Digits);
   rq.tp           = NormalizeDouble(buy ? p + tpd : p - tpd, _Digits);
   rq.deviation    = InpDeviation;
   rq.magic        = InpMagic + 1;
   rq.type_filling = g_fill;
   rq.comment      = "TS backtest";

   g_btLast = TimeCurrent();
   if(!OrderSend(rq, rs) || (rs.retcode != TRADE_RETCODE_DONE && rs.retcode != TRADE_RETCODE_PLACED))
      Print("TickScalper[backtest]: open failed, retcode=", rs.retcode);
}

void BtOnTick(const MqlTick &t)
{
   if(t.bid <= 0 || t.ask <= 0) return;

   // run of consecutive ticks in one direction (+up / -down)
   if(g_btPrev > 0)
   {
      if(t.bid > g_btPrev)      g_btRun = (g_btRun > 0) ? g_btRun + 1 : 1;
      else if(t.bid < g_btPrev) g_btRun = (g_btRun < 0) ? g_btRun - 1 : -1;
   }
   g_btPrev = t.bid;

   ulong tk; datetime opened;
   if(BtFindPos(tk, opened))
   {
      if(InpBtMaxHoldSec > 0 && TimeCurrent() - opened >= InpBtMaxHoldSec) BtClose(tk);
      return;
   }
   if(MathAbs(g_btRun) < MathMax(1, InpBtTicks)) return;
   if(TimeCurrent() - g_btLast < InpBtCooldownSec) return;
   if(InpBtMaxSpread > 0 && (t.ask - t.bid) / _Point > InpBtMaxSpread) return;

   BtOpen(g_btRun > 0, t);
   g_btRun = 0;
}

//+------------------------------------------------------------------+
//| Session statistics (shown on the chart header)                   |
//+------------------------------------------------------------------+
void UpdateStats()
{
   g_stN = 0; g_stW = 0; g_stNet = 0;
   if(!HistorySelect(g_t0, TimeCurrent() + 86400)) return;
   int n = HistoryDealsTotal();
   for(int i = 0; i < n; i++)
   {
      ulong tk = HistoryDealGetTicket(i);
      if(tk == 0) continue;
      if(HistoryDealGetString(tk, DEAL_SYMBOL) != _Symbol) continue;
      long ty = HistoryDealGetInteger(tk, DEAL_TYPE);
      if(ty != DEAL_TYPE_BUY && ty != DEAL_TYPE_SELL) continue;
      double p = HistoryDealGetDouble(tk, DEAL_PROFIT) + HistoryDealGetDouble(tk, DEAL_COMMISSION)
               + HistoryDealGetDouble(tk, DEAL_SWAP)   + HistoryDealGetDouble(tk, DEAL_FEE);
      g_stNet += p;
      long en = HistoryDealGetInteger(tk, DEAL_ENTRY);
      if(en == DEAL_ENTRY_OUT || en == DEAL_ENTRY_INOUT || en == DEAL_ENTRY_OUT_BY)
      {
         g_stN++;
         if(p > 0) g_stW++;
      }
   }
   g_dirty = true;
}

//+------------------------------------------------------------------+
//| Trade levels (positions + pending orders)                        |
//+------------------------------------------------------------------+
void AddLv(double p, int k, double v, string t)
{
   if(g_nlv >= MAXLV || p <= 0) return;
   g_lvP[g_nlv] = p;
   g_lvK[g_nlv] = k;
   g_lvV[g_nlv] = v;
   g_lvT[g_nlv] = t;
   g_nlv++;
}

string PendingName(ENUM_ORDER_TYPE ot, bool &buy)
{
   buy = false;
   switch(ot)
   {
      case ORDER_TYPE_BUY_LIMIT:       buy = true;  return "BUY LIMIT";
      case ORDER_TYPE_SELL_LIMIT:                   return "SELL LIMIT";
      case ORDER_TYPE_BUY_STOP:        buy = true;  return "BUY STOP";
      case ORDER_TYPE_SELL_STOP:                    return "SELL STOP";
      case ORDER_TYPE_BUY_STOP_LIMIT:  buy = true;  return "BUY STOP LMT";
      case ORDER_TYPE_SELL_STOP_LIMIT:              return "SELL STOP LMT";
   }
   return "";
}

void RefreshLevels()
{
   g_nlv = 0;

   for(int i = 0; i < PositionsTotal(); i++)
   {
      ulong tk = PositionGetTicket(i);
      if(tk == 0) continue;
      if(PositionGetString(POSITION_SYMBOL) != _Symbol) continue;
      bool buy = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY);
      AddLv(PositionGetDouble(POSITION_PRICE_OPEN), buy ? 0 : 1, PositionGetDouble(POSITION_VOLUME), "");
      double sl = PositionGetDouble(POSITION_SL), tp = PositionGetDouble(POSITION_TP);
      if(sl > 0) AddLv(sl, 2, 0, "SL " + DoubleToString(sl, _Digits));
      if(tp > 0) AddLv(tp, 3, 0, "TP " + DoubleToString(tp, _Digits));
   }

   for(int i = 0; i < OrdersTotal(); i++)
   {
      ulong tk = OrderGetTicket(i);
      if(tk == 0) continue;
      if(OrderGetString(ORDER_SYMBOL) != _Symbol) continue;
      bool buy;
      string nm = PendingName((ENUM_ORDER_TYPE)OrderGetInteger(ORDER_TYPE), buy);
      if(nm == "") continue;
      double pr  = OrderGetDouble(ORDER_PRICE_OPEN);
      double vol = OrderGetDouble(ORDER_VOLUME_CURRENT);
      AddLv(pr, buy ? 4 : 5, vol,
            StringFormat("%s %s @%s", nm, DoubleToString(vol, g_lotDigits), DoubleToString(pr, _Digits)));
      double sl = OrderGetDouble(ORDER_SL), tp = OrderGetDouble(ORDER_TP);
      if(sl > 0) AddLv(sl, 2, 0, "SL " + DoubleToString(sl, _Digits));
      if(tp > 0) AddLv(tp, 3, 0, "TP " + DoubleToString(tp, _Digits));
   }
   g_dirty = true;
}

//+------------------------------------------------------------------+
//| Tick storage                                                     |
//+------------------------------------------------------------------+
void AddTick(double p, long msc)
{
   if(p <= 0) return;
   if(InpSkipUnchanged && p == g_lastP) return;
   long i = g_n & MASK;
   g_ring[i] = p;
   g_tms[i]  = msc;
   g_n++;
   g_lastP = p;
   g_dirty = true;
}

//+------------------------------------------------------------------+
//| Rendering                                                        |
//+------------------------------------------------------------------+
int Y(double p)
{
   double v = g_yT + (g_pmax - p) * g_pscale;
   if(v < -10000) v = -10000;
   if(v > 10000)  v = 10000;
   return (int)v;
}

int ClampI(int v, int lo, int hi) { return v < lo ? lo : (v > hi ? hi : v); }

void ThickLine(int x1, int y1, int x2, int y2, uint c)
{
   bool steep = MathAbs(y2 - y1) > MathAbs(x2 - x1);
   for(int k = 0; k < InpLineWidth; k++)
   {
      if(steep) g_cv.Line(x1 + k, y1, x2 + k, y2, c);
      else      g_cv.Line(x1, y1 + k, x2, y2 + k, c);
   }
}

void DashLine(int x1, int x2, int y, uint c)
{
   for(int x = x1; x < x2; x += 8)
      g_cv.Line(x, y, MathMin(x + 4, x2), y, c);
}

void DrawLevels(int xL, int xR, int yT, int yB)
{
   for(int k = 0; k < g_nlv; k++)
   {
      int  kind = g_lvK[k];
      int  y = Y(g_lvP[k]);
      string pre = "";
      if(y < yT) { y = yT; pre = "^ "; }
      if(y > yB) { y = yB; pre = "v "; }

      uint c;
      string txt = g_lvT[k];
      switch(kind)
      {
         case 0:
            c = ColorToARGB(cBuyLv());
            txt = StringFormat("BUY %s @%s  %+.0f pts", DoubleToString(g_lvV[k], g_lotDigits),
                               DoubleToString(g_lvP[k], _Digits), (g_bid - g_lvP[k]) / _Point);
            break;
         case 1:
            c = ColorToARGB(cSellLv());
            txt = StringFormat("SELL %s @%s  %+.0f pts", DoubleToString(g_lvV[k], g_lotDigits),
                               DoubleToString(g_lvP[k], _Digits), (g_lvP[k] - g_ask) / _Point);
            break;
         case 2:  c = ColorToARGB(cDn());     break;
         case 3:  c = ColorToARGB(cUp());     break;
         case 4:  c = ColorToARGB(cBuyLv());  break;
         default: c = ColorToARGB(cSellLv()); break;
      }

      if(kind <= 1)
      {
         g_cv.Line(xL, y, xR, y, c);
         g_cv.Line(xL, y + 1, xR, y + 1, c);
      }
      else DashLine(xL, xR, y, c);

      g_cv.TextOut(xR - 4, MathMax(0, y - 15), pre + txt, c, TA_RIGHT);
   }
}

void DrawCrosshair(int xL, int xR, int yT, int yB)
{
   if(!g_cross || g_my < yT || g_my > yB) return;
   double pr = SnapPrice(PriceAt(g_my));
   uint c = ColorToARGB(cTxt());
   DashLine(xL, xR, g_my, c);
   g_cv.FillRectangle(xR + 1, g_my - 9, g_w - 2, g_my + 9, c);
   g_cv.TextOut(xR + 6, g_my - 7, DoubleToString(pr, _Digits), ColorToARGB(cBg()));
   if((g_mfl & 8) != 0)       g_cv.TextOut(g_mx + 12, MathMax(0, g_my - 18), PendingText(true,  pr), ColorToARGB(cBuyLv()));
   else if((g_mfl & 4) != 0)  g_cv.TextOut(g_mx + 12, MathMax(0, g_my - 18), PendingText(false, pr), ColorToARGB(cSellLv()));
}

void DrawChart(int xL, int xR, int yT, int yB, int yBase)
{
   if(g_n < 2) return;

   int bw   = MathMax(1, InpBarWidth);
   int xNew = xR - 6;
   int span = xNew - xL;
   if(span < 4) return;

   // ---- collect points (index 0 = newest) ----
   int  cap = g_timeMode ? MAXPTS : MathMin(MAXPTS, span / bw + 2);
   long N = g_tpb, lastBar = (g_n - 1) / N;
   long oldest = (g_n > CAP) ? g_n - CAP : 0;
   long tNew = 0;
   int  m = 0;
   for(int j = 0; j < cap; j++)
   {
      long bar = lastBar - j;
      if(bar < 0) break;
      long e = (bar + 1) * N - 1;
      if(e > g_n - 1) e = g_n - 1;
      if(e < oldest) break;
      g_cl[j] = g_ring[e & MASK];
      long tm = g_tms[e & MASK];
      if(j == 0) tNew = tm;
      if(g_timeMode)
      {
         double o = (double)(tNew - tm) * g_pxPerSec / 1000.0;
         g_off[j] = (o > 1000000.0) ? 1000000 : (int)o;
      }
      else g_off[j] = j * bw;
      m++;
      if(g_off[j] > span) break;     // first point past the left edge: keep it, then stop
   }
   if(m < 2) return;

   // ---- price range: auto-fit to visible ticks, or manual (dragged) ----
   double pmin = g_cl[0], pmax = g_cl[0];
   for(int j = 1; j < m; j++)
   {
      if(g_off[j] > span) break;
      if(g_cl[j] < pmin) pmin = g_cl[j];
      if(g_cl[j] > pmax) pmax = g_cl[j];
   }
   if(pmax - pmin < _Point * 2) { pmax += _Point; pmin -= _Point; }
   double pad = (pmax - pmin) * MathMax(0.0, InpPadPercent) / 100.0;
   pmax += pad; pmin -= pad;
   if(!g_autoY)
   {
      pmax = g_manMax;
      pmin = g_manMin;
      if(pmax - pmin < _Point * 2) { pmax += _Point; pmin -= _Point; }
   }
   g_vMax = pmax; g_vMin = pmin;
   g_yT = yT;
   g_pmax = pmax;
   g_pscale = (double)(yB - yT) / (pmax - pmin);
   g_needSync = true;

   uint uGrid = ColorToARGB(cGrid()), uTxt = ColorToARGB(cTxt());
   uint uUp = ColorToARGB(cUp()), uDn = ColorToARGB(cDn()), uFl = ColorToARGB(cFlat());

   // ---- grid + axis labels ----
   for(int i = 0; i <= 4; i++)
   {
      double pr = pmax - i * (pmax - pmin) / 4.0;
      int y = Y(pr);
      g_cv.Line(xL, y, xR, y, uGrid);
      g_cv.TextOut(xR + 6, y - 7, DoubleToString(pr, _Digits), uTxt);
   }

   // ---- max |delta| for bottom strip ----
   double maxD = 0;
   for(int j = 0; j < m - 1; j++)
   {
      if(g_off[j] > span) break;
      double d = MathAbs(g_cl[j] - g_cl[j + 1]);
      if(d > maxD) maxD = d;
   }

   // ---- line segments + coloured ticks ----
   for(int j = m - 1; j >= 1; j--)
   {
      int x1 = xNew - g_off[j], x2 = xNew - g_off[j - 1];
      if(x2 < xL) continue;
      int y1 = Y(g_cl[j]), y2 = Y(g_cl[j - 1]);
      if(x1 < xL)
      {
         if(x2 > x1) y1 += (int)((double)(y2 - y1) * (xL - x1) / (x2 - x1));
         x1 = xL;
      }
      y1 = ClampI(y1, yT, yB);
      y2 = ClampI(y2, yT, yB);

      double d = g_cl[j - 1] - g_cl[j];
      uint c = (d > 0) ? uUp : (d < 0 ? uDn : uFl);
      ThickLine(x1, y1, x2, y2, c);

      int h = 2;
      if(maxD > 0 && d != 0) h = 3 + (int)(MathAbs(d) / maxD * (STRIP_H - 6));
      g_cv.FillRectangle(x2 - bw + 1, yBase - h, x2, yBase, c);
   }

   // ---- trade levels ----
   if(InpShowLevels) DrawLevels(xL, xR, yT, yB);

   // ---- live BID / ASK lines + axis tags ----
   if(InpShowBidAsk)
   {
      double d0 = g_cl[0] - g_cl[1];
      uint uBid = (d0 > 0) ? uUp : (d0 < 0 ? uDn : uFl);
      uint uAsk = ColorToARGB(cAskLn());
      uint uWhite = ColorToARGB(clrWhite);
      double bidP = (g_bid > 0) ? g_bid : g_cl[0];
      int yBid = ClampI(Y(bidP), yT, yB);
      g_cv.Line(xL, yBid, xR, yBid, uBid);
      g_cv.TextOut(xL + 4, yBid + 2, "BID", uBid);
      int yBidTag = yBid;
      if(g_ask > 0)
      {
         int yAskRaw = Y(g_ask);
         int yAsk = ClampI(yAskRaw, yT, yB);
         g_cv.Line(xL, yAsk, xR, yAsk, uAsk);
         g_cv.TextOut(xL + 4, MathMax(0, yAsk - 15), (yAskRaw < yT) ? "ASK ^" : "ASK", uAsk);
         int yAskTag = MathMin(yAsk, yBid - 19);      // keep the two tags from overlapping
         if(yAskTag < yT) yAskTag = yT;
         g_cv.FillRectangle(xR + 1, yAskTag - 9, g_w - 2, yAskTag + 9, uAsk);
         g_cv.TextOut(xR + 6, yAskTag - 7, DoubleToString(g_ask, _Digits), uWhite);
         if(yAskTag + 9 >= yBid - 9) yBidTag = yAskTag + 19;
      }
      g_cv.FillRectangle(xR + 1, yBidTag - 9, g_w - 2, yBidTag + 9, uBid);
      g_cv.TextOut(xR + 6, yBidTag - 7, DoubleToString(bidP, _Digits), uWhite);
   }

   // ---- crosshair / pending-order preview ----
   DrawCrosshair(xL, xR, yT, yB);
}

void DrawInfoTip(uint uTxt)
{
   string lines[];
   int n = 0;
   ArrayResize(lines, 12);
   if(InpPendingClick)
   {
      lines[n++] = "Ctrl+click on chart   : pending BUY at that price";
      lines[n++] = "Shift+click on chart  : pending SELL at that price";
   }
   lines[n++] = "Drag price axis       : vertical zoom";
   lines[n++] = "Drag chart            : vertical pan";
   lines[n++] = "Double-click axis     : Y auto-fit (or Y Auto button)";
   lines[n++] = "TP / SL boxes         : distance in points";
   lines[n++] = "Time box              : pixels per second";
   lines[n++] = "+ / -                 : ticks per bar";
   lines[n++] = "Blue/orange line      : buy/sell position or pending";
   lines[n++] = "Red/green dashed      : stop loss / take profit";
   lines[n++] = "Teal line             : ASK     Coloured line: BID";
   lines[n++] = "Strategy Tester       : visual mode = manual panel";

   int lh = 16, pad = 8, w = 0;
   for(int i = 0; i < n; i++) w = MathMax(w, StringLen(lines[i]) * 7);
   w += pad * 2;
   int h = n * lh + pad * 2;
   int x1 = PANEL_W + 12, y1 = 50;
   g_cv.FillRectangle(x1, y1, x1 + w, y1 + h, ColorToARGB(cPanel()));
   g_cv.Rectangle(x1, y1, x1 + w, y1 + h, ColorToARGB(cTxt()));
   for(int i = 0; i < n; i++)
      g_cv.TextOut(x1 + pad, y1 + pad + i * lh, lines[i], uTxt);
}

void Render()
{
   if(!g_dirty || g_w <= PANEL_W + AXIS_W + 20 || g_h < 120) return;
   g_dirty = false;

   uint uGrid = ColorToARGB(cGrid()), uTxt = ColorToARGB(cTxt());

   g_cv.Erase(ColorToARGB(cBg()));

   int xL = PANEL_W + 1, xR = g_w - AXIS_W;
   int yT = 38, yB = g_h - STRIP_H - 14, yBase = g_h - 8;
   g_xL = xL; g_xR = xR; g_yTc = yT; g_yBc = yB;

   DrawChart(xL, xR, yT, yB, yBase);

   // panel is drawn after the chart so it covers any overflow
   g_cv.FillRectangle(0, 0, PANEL_W, g_h, ColorToARGB(cPanel()));
   g_cv.Line(PANEL_W, 0, PANEL_W, g_h, uGrid);
   g_cv.TextOut(10, 68, "Lots", uTxt);
   g_cv.TextOut(PANEL_W / 2, 252, StringFormat("%d tick/bar", (int)g_tpb), ColorToARGB(cBtnFg()), TA_CENTER);
   // "Info" word: all explanations live in its hover tooltip
   uint uInfo = ColorToARGB(g_info ? cBtnFg() : cTxt());
   g_cv.TextOut(INFO_X1 + 2, INFO_Y1 + 1, "Info", uInfo);
   g_cv.Line(INFO_X1 + 2, INFO_Y2 - 2, INFO_X2 - 2, INFO_Y2 - 2, uInfo);

   // header (EA name + version always visible)
   string mode = g_timeMode ? StringFormat("time %.1f px/s", g_pxPerSec) : "compact";
   g_cv.TextOut(xL + 10, 8, StringFormat("TickScalper v1.7   %s   %d tick/bar   %s   spread %.0f pts",
                _Symbol, (int)g_tpb, mode, g_spreadPts), uTxt);
   g_cv.TextOut(xL + 10, 22, StringFormat("%s session: %d trades   win %.0f%%   net %+.2f %s",
                g_isTester ? "Tester" : "Live", g_stN,
                g_stN > 0 ? 100.0 * g_stW / g_stN : 0.0, g_stNet,
                AccountInfoString(ACCOUNT_CURRENCY)), uTxt);
   if(g_status != "")
      g_cv.TextOut(xR, 8, g_status, ColorToARGB(cDn()), TA_RIGHT);

   if(g_info) DrawInfoTip(uTxt);

   g_cv.Update();
}

void ResizeCanvas()
{
   int w = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
   int h = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);
   if(w <= 0 || h <= 0) return;
   if(w != g_w || h != g_h)
   {
      g_w = w; g_h = h;
      g_cv.Resize(w, h);
      g_synMax = g_synMin = 0;
   }
   g_dirty = true;
}

//+------------------------------------------------------------------+
//| Keep the native chart's price scale identical to ours, so the    |
//| right-click > Trading > Buy Limit / Sell Stop... menu uses the   |
//| price under the cursor.                                          |
//+------------------------------------------------------------------+
void SyncNative(bool force)
{
   if(g_pscale <= 0 || g_h <= 0) return;
   uint now = GetTickCount();
   if(!force && (now - g_lastSync) < 150) return;

   double top = g_pmax + (double)g_yT / g_pscale;              // price at y = 0
   double bot = g_pmax - (double)(g_h - g_yT) / g_pscale;      // price at y = chart height
   if(top <= bot) return;
   if(MathAbs(top - g_synMax) < _Point * 0.01 && MathAbs(bot - g_synMin) < _Point * 0.01)
   {
      g_needSync = false;
      return;
   }

   bool ok;
   if(top > g_synMax) ok = ChartSetDouble(0, CHART_FIXED_MAX, top) && ChartSetDouble(0, CHART_FIXED_MIN, bot);
   else               ok = ChartSetDouble(0, CHART_FIXED_MIN, bot) && ChartSetDouble(0, CHART_FIXED_MAX, top);
   if(!ok)   // order matters when the new window does not overlap the old one: retry once
   {
      ChartSetDouble(0, CHART_FIXED_MAX, top);
      ChartSetDouble(0, CHART_FIXED_MIN, bot);
   }
   g_synMax = top; g_synMin = bot;
   g_lastSync = now;
   g_needSync = false;
}

//+------------------------------------------------------------------+
//| Mouse handling: pending-order clicks, Y zoom/pan drag            |
//+------------------------------------------------------------------+
void SetManualY(double mx, double mn)
{
   if(g_autoY)
   {
      g_autoY = false;
      SetToggle(N_AUTOY, "Y Auto", false);
   }
   g_manMax = mx; g_manMin = mn;
   g_dirty = true;
}

void OnMouse(int x, int y, uint fl)
{
   g_lastMouseMs = GetTickCount();
   bool onInfo = (x >= INFO_X1 && x <= INFO_X2 && y >= INFO_Y1 && y <= INFO_Y2);
   if(onInfo != g_info) { g_info = onInfo; g_dirty = true; }
   bool left  = (fl & 1) != 0;
   bool right = (fl & 2) != 0;
   bool mod   = (fl & 12) != 0;                       // Shift (4) or Ctrl (8)
   bool inChart = (x > g_xL && x < g_xR && y >= g_yTc && y <= g_yBc);
   bool inAxis  = (x >= g_xR && x < g_w && y >= g_yTc && y <= g_yBc);

   // right button pressed: make sure the native trading menu sees our scale
   if(right && !g_prevR) SyncNative(true);

   // crosshair preview while Ctrl/Shift is held
   bool wantCross = InpPendingClick && mod && inChart;
   if(wantCross || g_cross)
   {
      g_mx = x; g_my = y; g_mfl = fl;
      g_cross = wantCross;
      g_dirty = true;
   }

   if(left && !g_prevL)                               // left button pressed
   {
      if(InpPendingClick && inChart && (fl & 8) != 0)       PlacePending(true,  PriceAt(y));
      else if(InpPendingClick && inChart && (fl & 4) != 0)  PlacePending(false, PriceAt(y));
      else if(inAxis && g_pscale > 0)
      {
         uint now = GetTickCount();
         if(now - g_lastAxisPress < 400)                // double-click on axis -> auto
         {
            g_autoY = true;
            SetToggle(N_AUTOY, "Y Auto", true);
            g_dirty = true;
            g_drag = 0;
         }
         else
         {
            g_drag = 1; g_dragY = y; g_dragMax = g_vMax; g_dragMin = g_vMin;
         }
         g_lastAxisPress = now;
      }
      else if(inChart && g_pscale > 0)
      {
         g_drag = 2; g_dragY = y; g_dragMax = g_vMax; g_dragMin = g_vMin;
      }
   }
   else if(left && g_drag != 0)                       // dragging
   {
      double range0 = g_dragMax - g_dragMin;
      if(range0 > 0)
      {
         if(g_drag == 1)                                // zoom around the centre; drag up = zoom in
         {
            double f = MathExp((double)(y - g_dragY) * 0.006);
            double nr = MathMax(range0 * f, _Point * 2);
            double c = (g_dragMax + g_dragMin) / 2.0;
            SetManualY(c + nr / 2.0, c - nr / 2.0);
         }
         else                                           // pan with the cursor
         {
            double scale0 = (double)(g_yBc - g_yTc) / range0;
            double dp = (double)(y - g_dragY) / scale0;
            SetManualY(g_dragMax + dp, g_dragMin + dp);
         }
      }
   }
   if(!left) g_drag = 0;

   g_prevL = left;
   g_prevR = right;
}

//+------------------------------------------------------------------+
//| Init / deinit                                                    |
//+------------------------------------------------------------------+
int OnInit()
{
   g_isTester = (bool)MQLInfoInteger(MQL_TESTER);
   g_visual   = (bool)MQLInfoInteger(MQL_VISUAL_MODE);
   g_gui      = (!g_isTester || g_visual);      // no UI work in non-visual tester runs
   g_t0       = TimeCurrent();
   if(g_t0 == 0) g_t0 = TimeLocal();

   g_dark      = InpDarkMode;
   g_timeMode  = InpTimeMode;
   g_pxPerSec  = MathMax(0.5, MathMin(2000.0, InpPxPerSecond));
   g_tpOn      = InpTPOn;
   g_slOn      = InpSLOn;
   g_tpPts     = MathMax(1, InpTPPoints);
   g_slPts     = MathMax(1, InpSLPoints);
   g_tpb       = MathMax(1, MathMin(InpMaxTicksPerBar, InpTicksPerBar));
   SymbolSelect(_Symbol, true);

   // filling mode
   int fm = (int)SymbolInfoInteger(_Symbol, SYMBOL_FILLING_MODE);
   if((fm & SYMBOL_FILLING_IOC) != 0)      g_fill = ORDER_FILLING_IOC;
   else if((fm & SYMBOL_FILLING_FOK) != 0) g_fill = ORDER_FILLING_FOK;
   else                                    g_fill = ORDER_FILLING_RETURN;

   // lot digits
   double st = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   g_lotDigits = 0;
   while(st > 0 && g_lotDigits < 8 &&
         MathAbs(st * MathPow(10, g_lotDigits) - MathRound(st * MathPow(10, g_lotDigits))) > 1e-9)
      g_lotDigits++;
   g_lots = NormLots(InpLots);

   // static part of the trade request
   ZeroMemory(g_req);
   g_req.symbol       = _Symbol;
   g_req.deviation    = InpDeviation;
   g_req.magic        = InpMagic;
   g_req.type_filling = g_fill;

   if(g_gui)
   {
      // remember the user's chart settings
      g_oMode    = ChartGetInteger(0, CHART_MODE);
      g_oGrid    = ChartGetInteger(0, CHART_SHOW_GRID);
      g_oDate    = ChartGetInteger(0, CHART_SHOW_DATE_SCALE);
      g_oPrice   = ChartGetInteger(0, CHART_SHOW_PRICE_SCALE);
      g_oScroll  = ChartGetInteger(0, CHART_MOUSE_SCROLL);
      g_oFix     = ChartGetInteger(0, CHART_SCALEFIX);
      g_oLine    = ChartGetInteger(0, CHART_COLOR_CHART_LINE);
      g_oBack    = ChartGetInteger(0, CHART_COLOR_BACKGROUND);
      g_oMouseEv = ChartGetInteger(0, CHART_EVENT_MOUSE_MOVE);
      g_oOhlc    = ChartGetInteger(0, CHART_SHOW_OHLC);

      g_w = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
      g_h = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);
      if(g_w < 10) g_w = 800;
      if(g_h < 10) g_h = 600;
      if(!g_cv.CreateBitmapLabel(N_CV, 0, 0, g_w, g_h, COLOR_FORMAT_XRGB_NOALPHA))
      {
         Print("TickScalper: canvas creation failed");
         if(!g_isTester) return INIT_FAILED;
         g_gui = false;                          // tester: carry on without GUI
      }
   }

   if(g_gui)
   {
      // native chart stays ON (EA visible) as a silent fixed-scale background whose
      // price scale is kept equal to the tick chart's scale
      ChartSetInteger(0, CHART_SHOW, true);
      ChartSetInteger(0, CHART_MODE, CHART_LINE);
      ChartSetInteger(0, CHART_SHOW_GRID, false);
      ChartSetInteger(0, CHART_SHOW_DATE_SCALE, false);
      ChartSetInteger(0, CHART_SHOW_PRICE_SCALE, false);
      ChartSetInteger(0, CHART_SHOW_OHLC, false);
      ChartSetInteger(0, CHART_MOUSE_SCROLL, false);
      ChartSetInteger(0, CHART_COLOR_BACKGROUND, cBg());
      ChartSetInteger(0, CHART_COLOR_CHART_LINE, cBg());
      ChartSetInteger(0, CHART_SCALEFIX, true);
      ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, true);

      ObjectSetInteger(0, N_CV, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, N_CV, OBJPROP_HIDDEN, true);
      g_cv.FontSet("Consolas", -90);
      CreateUI();   // created after canvas so it sits on top
   }

   // preload history (live only; the tester feeds its own ticks)
   if(!g_isTester)
   {
      MqlTick tk[];
      int c = CopyTicks(_Symbol, tk, COPY_TICKS_ALL, 0, MathMax(0, InpPreloadTicks));
      for(int i = 0; i < c; i++) AddTick(tk[i].bid > 0 ? tk[i].bid : tk[i].last, tk[i].time_msc);
   }
   MqlTick now;
   if(SymbolInfoTick(_Symbol, now))
   {
      g_bid = now.bid; g_ask = now.ask;
      g_spreadPts = (now.ask - now.bid) / _Point;
   }

   RefreshLevels();
   if(g_gui)
   {
      UpdateStats();
      EventSetMillisecondTimer(MathMax(5, InpRenderMs));
      ChartRedraw();
   }
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   EventKillTimer();
   if(!g_gui) return;
   g_cv.Destroy();
   ObjectsDeleteAll(0, "TS_");
   // restore the user's chart settings
   ChartSetInteger(0, CHART_SCALEFIX, g_oFix);
   ChartSetInteger(0, CHART_MODE, g_oMode);
   ChartSetInteger(0, CHART_SHOW_GRID, g_oGrid);
   ChartSetInteger(0, CHART_SHOW_DATE_SCALE, g_oDate);
   ChartSetInteger(0, CHART_SHOW_PRICE_SCALE, g_oPrice);
   ChartSetInteger(0, CHART_SHOW_OHLC, g_oOhlc);
   ChartSetInteger(0, CHART_MOUSE_SCROLL, g_oScroll);
   ChartSetInteger(0, CHART_COLOR_CHART_LINE, g_oLine);
   ChartSetInteger(0, CHART_COLOR_BACKGROUND, g_oBack);
   ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, g_oMouseEv);
   ChartSetInteger(0, CHART_SHOW, true);
   ChartRedraw();
}

//+------------------------------------------------------------------+
//| Events                                                           |
//+------------------------------------------------------------------+
void OnTick()
{
   MqlTick t;
   if(!SymbolInfoTick(_Symbol, t)) return;
   g_bid = t.bid; g_ask = t.ask;
   g_spreadPts = (t.ask - t.bid) / _Point;
   AddTick(t.bid > 0 ? t.bid : t.last, t.time_msc);
   g_dirty = true;   // ask-only ticks must still move the ASK line
   if(g_isTester && InpBtAuto) BtOnTick(t);
}

void OnTimer()
{
   Render();
   // while the mouse is active over the chart, keep the native scale in sync (throttled)
   if(g_needSync && (GetTickCount() - g_lastMouseMs) < 5000) SyncNative(false);
}

// positions / pending orders changed
void OnTrade()
{
   RefreshLevels();
   if(g_gui) UpdateStats();   // skipped in non-visual tester runs (keeps tests fast)
}

// result of every async request arrives here
void OnTradeTransaction(const MqlTradeTransaction &trans,
                        const MqlTradeRequest &request,
                        const MqlTradeResult &result)
{
   if(trans.type != TRADE_TRANSACTION_REQUEST) return;
   uint rc = result.retcode;
   if(rc == TRADE_RETCODE_DONE || rc == TRADE_RETCODE_PLACED || rc == TRADE_RETCODE_DONE_PARTIAL)
      g_status = "";
   else
   {
      g_status = StringFormat("Rejected %u: %s", rc, result.comment);
      Print("TickScalper: request rejected. retcode=", rc, " comment=", result.comment);
   }
   g_dirty = true;
}

void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
{
   if(id == CHARTEVENT_MOUSE_MOVE)
   {
      OnMouse((int)lparam, (int)dparam, (uint)StringToInteger(sparam));
      return;
   }

   if(id == CHARTEVENT_OBJECT_CLICK)
   {
      // --- trading first: nothing may delay these ---
      if(sparam == N_BUY)       SendMarket(ORDER_TYPE_BUY);
      else if(sparam == N_SELL) SendMarket(ORDER_TYPE_SELL);
      else if(sparam == N_CB)   ClosePositions(1);
      else if(sparam == N_CS)   ClosePositions(2);
      else if(sparam == N_CP)   ClosePositions(3);
      else if(sparam == N_CA)   ClosePositions(0);
      // --- UI actions ---
      else if(sparam == N_PLUS)   { if(g_tpb * 2 <= InpMaxTicksPerBar) g_tpb *= 2; g_dirty = true; }
      else if(sparam == N_MINUS)  { if(g_tpb > 1) g_tpb /= 2; g_dirty = true; }
      else if(sparam == N_TPT)    { g_tpOn = !g_tpOn; SetToggle(N_TPT, "TP", g_tpOn); }
      else if(sparam == N_SLT)    { g_slOn = !g_slOn; SetToggle(N_SLT, "SL", g_slOn); }
      else if(sparam == N_TIMET)  { g_timeMode = !g_timeMode; SetToggle(N_TIMET, "Time", g_timeMode); g_dirty = true; }
      else if(sparam == N_AUTOY)
      {
         if(g_autoY) { g_manMax = g_vMax; g_manMin = g_vMin; g_autoY = false; }   // freeze current view
         else        g_autoY = true;
         SetToggle(N_AUTOY, "Y Auto", g_autoY);
         g_dirty = true;
      }
      else if(sparam == N_THEME)  { g_dark = !g_dark; ApplyTheme(); }
      else return;

      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      return;
   }

   if(id == CHARTEVENT_OBJECT_ENDEDIT)
   {
      if(sparam == N_LOTS)
      {
         g_lots = NormLots(StringToDouble(ObjectGetString(0, sparam, OBJPROP_TEXT)));
         ObjectSetString(0, sparam, OBJPROP_TEXT, DoubleToString(g_lots, g_lotDigits));
      }
      else if(sparam == N_TPE)
      {
         g_tpPts = (int)MathMax(1, StringToInteger(ObjectGetString(0, sparam, OBJPROP_TEXT)));
         ObjectSetString(0, sparam, OBJPROP_TEXT, IntegerToString(g_tpPts));
      }
      else if(sparam == N_SLE)
      {
         g_slPts = (int)MathMax(1, StringToInteger(ObjectGetString(0, sparam, OBJPROP_TEXT)));
         ObjectSetString(0, sparam, OBJPROP_TEXT, IntegerToString(g_slPts));
      }
      else if(sparam == N_TIMEE)
      {
         g_pxPerSec = MathMax(0.5, MathMin(2000.0, StringToDouble(ObjectGetString(0, sparam, OBJPROP_TEXT))));
         ObjectSetString(0, sparam, OBJPROP_TEXT, DoubleToString(g_pxPerSec, 1));
         g_dirty = true;
      }
      return;
   }

   if(id == CHARTEVENT_CHART_CHANGE) ResizeCanvas();
}
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Custom optimisation criterion: net profit relative to drawdown   |
//+------------------------------------------------------------------+
double OnTester()
{
   double profit = TesterStatistics(STAT_PROFIT);
   double dd     = TesterStatistics(STAT_EQUITY_DD);
   return (dd > 0) ? profit / dd : profit;
}
//+------------------------------------------------------------------+

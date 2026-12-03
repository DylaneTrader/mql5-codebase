//+------------------------------------------------------------------+
//|                                              RH_TradePanel.mq5   |
//|   Risk-based one-click execution & trade management panel        |
//|   Portfolio / demo build - no strategy, no performance claims    |
//+------------------------------------------------------------------+
#property copyright   "Rokugen Hidaka"
#property version     "1.01"
#property description "Risk-based one-click trade panel: auto lot sizing from risk %,"
#property description "SL/TP by pips and R:R, breakeven, trailing stop, close all,"
#property description "live P/L and Asia / London / New York session tracker."

#include <Trade\Trade.mqh>

//--- inputs
input group "Risk defaults"
input double InpRiskPercent    = 1.0;      // Risk per trade (% of balance, max 5)
input double InpSLPips         = 20.0;     // Default stop loss (pips)
input double InpRR             = 2.0;      // Default reward:risk (0 = no TP)
input int    InpPointsPerPip   = 0;        // Points per pip (0 = auto: XAU 0.1, XAG 0.01, FX 10 pts)

input group "Trade management"
input double InpBEOffsetPips   = 1.0;      // Breakeven offset (pips)
input double InpTrailStartPips = 15.0;     // Trailing starts after profit (pips)
input double InpTrailDistPips  = 10.0;     // Trailing distance (pips)
input ulong  InpMagic          = 26112901; // Magic number
input int    InpSlippagePoints = 20;       // Max slippage (points)

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
input group "Sessions (GMT hours, DST not applied)"
input int    InpAsiaStart      = 0;        // Asia start
input int    InpAsiaEnd        = 9;        // Asia end
input int    InpLondonStart    = 7;        // London start
input int    InpLondonEnd      = 16;       // London end
input int    InpNYStart        = 12;       // New York start
input int    InpNYEnd          = 21;       // New York end

input group "Panel"
input int    InpPanelX         = 15;       // Panel X
input int    InpPanelY         = 30;       // Panel Y

//--- constants / colors
#define PFX "RHP_"
const color CLR_BG      = C'15,39,66';
const color CLR_HEAD    = C'20,58,92';
const color CLR_BORDER  = C'54,209,196';
const color CLR_TEXT    = C'225,232,240';
const color CLR_MUTED   = C'140,160,180';
const color CLR_BUY     = C'26,140,90';
const color CLR_SELL    = C'190,50,60';
const color CLR_BTN     = C'40,80,120';
const color CLR_EDIT_BG = C'10,28,48';
const color CLR_ON      = C'54,209,196';
const color CLR_OFF     = C'70,85,100';

const int    PANEL_W  = 270;
const double MAX_RISK = 5.0;   // hard cap on risk per trade (%)

//--- state
CTrade trade;
double g_risk  = 1.0;
double g_sl    = 20.0;
double g_rr    = 2.0;
bool   g_trail = false;

//+------------------------------------------------------------------+
//| Helpers                                                          |
//+------------------------------------------------------------------+
double PipSize()
  {
   double pt = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   if(InpPointsPerPip > 0)
      return pt * InpPointsPerPip;
//--- metals: use the common market convention regardless of broker digits
   string s = _Symbol;
   StringToUpper(s);
   if(StringFind(s, "XAU") >= 0 || StringFind(s, "GOLD") >= 0)
      return MathMax(0.1, pt);
   if(StringFind(s, "XAG") >= 0 || StringFind(s, "SILVER") >= 0)
      return MathMax(0.01, pt);
//--- FX: 3/5-digit quotes -> 1 pip = 10 points
   int d = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   return (d == 3 || d == 5) ? pt * 10.0 : pt;
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
double NormPrice(const double price)
  {
   double ts = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   int    d  = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   if(ts > 0)
      return NormalizeDouble(MathRound(price / ts) * ts, d);
   return NormalizeDouble(price, d);
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
int VolumeDigits(const double step)
  {
   if(step <= 0 || step >= 1.0)
      return 0;
   return (int)MathCeil(-MathLog10(step) - 1e-9);
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
double RiskMoney()
  {
   return AccountInfoDouble(ACCOUNT_BALANCE) * g_risk / 100.0;
  }

//--- lots for a given stop distance in price units (0 if below min lot)
double CalcLots(const double slDistPrice)
  {
   double tickVal  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE_LOSS);
   if(tickVal <= 0)
      tickVal = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   if(tickVal <= 0 || tickSize <= 0 || slDistPrice <= 0)
      return 0;

   double lossPerLot = (slDistPrice / tickSize) * tickVal;
   if(lossPerLot <= 0)
      return 0;

   double step = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   double vmin = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double vmax = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   if(step <= 0)
      step = 0.01;

   double lots = RiskMoney() / lossPerLot;
   lots = MathFloor(lots / step + 1e-9) * step;   // round DOWN: never exceed risk
   if(lots < vmin)
      return 0;
   if(lots > vmax)
      lots = vmax;
   return NormalizeDouble(lots, VolumeDigits(step));
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
bool IsOurPosition()
  {
   return PositionGetString(POSITION_SYMBOL) == _Symbol &&
          (ulong)PositionGetInteger(POSITION_MAGIC) == InpMagic;
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
bool InSession(const int hour, const int start, const int end)
  {
   if(start == end)
      return false;
   if(start < end)
      return hour >= start && hour < end;
   return hour >= start || hour < end;            // wraps midnight
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
bool TradingAllowed()
  {
   return TerminalInfoInteger(TERMINAL_TRADE_ALLOWED) &&
          MQLInfoInteger(MQL_TRADE_ALLOWED);
  }

//+------------------------------------------------------------------+
//| Object builders                                                  |
//+------------------------------------------------------------------+
void SetCommon(const string name, const int x, const int y)
  {
   ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   ObjectSetInteger(0, name, OBJPROP_BACK, false);
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void MkRect(const string id, const int x, const int y, const int w, const int h,
            const color bg, const color border)
  {
   string n = PFX + id;
   if(ObjectFind(0, n) < 0)
      ObjectCreate(0, n, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   SetCommon(n, x, y);
   ObjectSetInteger(0, n, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, n, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, n, OBJPROP_BGCOLOR, bg);
   ObjectSetInteger(0, n, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, n, OBJPROP_COLOR, border);
   ObjectSetInteger(0, n, OBJPROP_WIDTH, 1);
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void MkLabel(const string id, const int x, const int y, const string text,
             const color clr, const int size = 9, const string font = "Segoe UI")
  {
   string n = PFX + id;
   if(ObjectFind(0, n) < 0)
      ObjectCreate(0, n, OBJ_LABEL, 0, 0, 0);
   SetCommon(n, x, y);
   ObjectSetInteger(0, n, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
   ObjectSetString(0, n, OBJPROP_TEXT, text);
   ObjectSetString(0, n, OBJPROP_FONT, font);
   ObjectSetInteger(0, n, OBJPROP_FONTSIZE, size);
   ObjectSetInteger(0, n, OBJPROP_COLOR, clr);
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void MkButton(const string id, const int x, const int y, const int w, const int h,
              const string text, const color bg, const int size = 9)
  {
   string n = PFX + id;
   if(ObjectFind(0, n) < 0)
      ObjectCreate(0, n, OBJ_BUTTON, 0, 0, 0);
   SetCommon(n, x, y);
   ObjectSetInteger(0, n, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, n, OBJPROP_YSIZE, h);
   ObjectSetString(0, n, OBJPROP_TEXT, text);
   ObjectSetString(0, n, OBJPROP_FONT, "Segoe UI Semibold");
   ObjectSetInteger(0, n, OBJPROP_FONTSIZE, size);
   ObjectSetInteger(0, n, OBJPROP_COLOR, clrWhite);
   ObjectSetInteger(0, n, OBJPROP_BGCOLOR, bg);
   ObjectSetInteger(0, n, OBJPROP_BORDER_COLOR, bg);
   ObjectSetInteger(0, n, OBJPROP_STATE, false);
   ObjectSetInteger(0, n, OBJPROP_ZORDER, 10);
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void MkEdit(const string id, const int x, const int y, const int w, const int h,
            const string text)
  {
   string n = PFX + id;
   if(ObjectFind(0, n) < 0)
      ObjectCreate(0, n, OBJ_EDIT, 0, 0, 0);
   SetCommon(n, x, y);
   ObjectSetInteger(0, n, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, n, OBJPROP_YSIZE, h);
   ObjectSetString(0, n, OBJPROP_TEXT, text);
   ObjectSetString(0, n, OBJPROP_FONT, "Consolas");
   ObjectSetInteger(0, n, OBJPROP_FONTSIZE, 10);
   ObjectSetInteger(0, n, OBJPROP_ALIGN, ALIGN_CENTER);
   ObjectSetInteger(0, n, OBJPROP_READONLY, false);
   ObjectSetInteger(0, n, OBJPROP_COLOR, clrWhite);
   ObjectSetInteger(0, n, OBJPROP_BGCOLOR, CLR_EDIT_BG);
   ObjectSetInteger(0, n, OBJPROP_BORDER_COLOR, CLR_BORDER);
   ObjectSetInteger(0, n, OBJPROP_ZORDER, 10);
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void SetText(const string id, const string text, const color clr = clrNONE)
  {
   string n = PFX + id;
   ObjectSetString(0, n, OBJPROP_TEXT, text);
   if(clr != clrNONE)
      ObjectSetInteger(0, n, OBJPROP_COLOR, clr);
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void SetStatus(const string text, const color clr)
  {
   SetText("status", text, clr);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Panel layout                                                     |
//+------------------------------------------------------------------+
void BuildPanel()
  {
   int x = InpPanelX, y = InpPanelY, w = PANEL_W;
   int pad = 10, cx = x + pad;

   MkRect("bg",   x, y, w, 370, CLR_BG, CLR_BORDER);
   MkRect("head", x, y, w, 28,  CLR_HEAD, CLR_BORDER);
   MkLabel("title", cx, y + 6, "RH TRADE PANEL", clrWhite, 10, "Segoe UI Semibold");
   MkLabel("sym", x + w - 95, y + 7, _Symbol, CLR_BORDER, 9, "Segoe UI Semibold");

   int r = y + 36;
   MkLabel("bal", cx, r, "Balance: -", CLR_TEXT, 8);
   MkLabel("eq",  cx + 130, r, "Equity: -", CLR_TEXT, 8);
   r += 16;
   MkLabel("spr", cx, r, "Spread: -", CLR_MUTED, 8);
   MkLabel("trd", cx + 130, r, "Trading: -", CLR_MUTED, 8);

//--- inputs row
   r += 24;
   MkLabel("l_risk", cx,       r, "Risk %",  CLR_MUTED, 8);
   MkLabel("l_sl",   cx + 85,  r, "SL pips", CLR_MUTED, 8);
   MkLabel("l_rr",   cx + 170, r, "R:R",     CLR_MUTED, 8);
   r += 15;
   MkEdit("e_risk", cx,       r, 75, 22, DoubleToString(g_risk, 2));
   MkEdit("e_sl",   cx + 85,  r, 75, 22, DoubleToString(g_sl, 1));
   MkEdit("e_rr",   cx + 170, r, 80, 22, DoubleToString(g_rr, 1));

//--- calc row
   r += 30;
   MkLabel("lots", cx, r, "Lot: -", clrWhite, 10, "Segoe UI Semibold");
   MkLabel("rmon", cx + 130, r, "Risk: -", CLR_TEXT, 9);
   r += 19;
   MkLabel("dist", cx, r, "SL dist: -   TP dist: -", CLR_MUTED, 8);

//--- buy / sell
   r += 20;
   MkButton("sell", cx,       r, 120, 42, "SELL", CLR_SELL, 11);
   MkButton("buy",  cx + 130, r, 120, 42, "BUY",  CLR_BUY,  11);

//--- management
   r += 50;
   MkButton("be",    cx,       r, 120, 26, "Breakeven", CLR_BTN);
   MkButton("close", cx + 130, r, 120, 26, "Close All", CLR_BTN);
   r += 32;
   MkButton("trail", cx, r, 250, 24, "Trailing: OFF", CLR_OFF);

//--- positions
   r += 32;
   MkLabel("pos", cx, r, "Positions: 0", CLR_TEXT, 9);
   MkLabel("pl",  cx + 130, r, "P/L: 0.00", CLR_TEXT, 9);

//--- sessions
   r += 22;
   MkLabel("l_sess", cx, r, "Sessions (GMT)", CLR_MUTED, 8);
   MkLabel("gmt", cx + 130, r, "", CLR_MUTED, 8);
   r += 16;
   MkLabel("s_asia", cx,       r, "ASIA",     CLR_OFF, 9, "Segoe UI Semibold");
   MkLabel("s_lon",  cx + 80,  r, "LONDON",   CLR_OFF, 9, "Segoe UI Semibold");
   MkLabel("s_ny",   cx + 170, r, "NEW YORK", CLR_OFF, 9, "Segoe UI Semibold");

//--- status
   r += 24;
   MkLabel("status", cx, r, "Ready", CLR_MUTED, 8);

   ChartRedraw();
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void UpdatePanel()
  {
   string ccy = AccountInfoString(ACCOUNT_CURRENCY);
   SetText("bal", "Balance: " + DoubleToString(AccountInfoDouble(ACCOUNT_BALANCE), 2) + " " + ccy);
   SetText("eq",  "Equity: "  + DoubleToString(AccountInfoDouble(ACCOUNT_EQUITY), 2));

   MqlTick t;
   double pip = PipSize();
   if(SymbolInfoTick(_Symbol, t) && pip > 0)
     {
      int d = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
      SetText("spr",  "Spread: " + DoubleToString((t.ask - t.bid) / pip, 1) + " pips");
      SetText("sell", "SELL  " + DoubleToString(t.bid, d));
      SetText("buy",  "BUY  "  + DoubleToString(t.ask, d));
     }

   bool ok = TradingAllowed();
   SetText("trd", ok ? "Trading: ON" : "Trading: OFF", ok ? CLR_ON : CLR_SELL);

//--- lot preview (same stop distance logic as order placement)
   double slDist = g_sl * pip;
   double minDist = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL) * _Point;
   if(slDist < minDist)
      slDist = minDist;
   double lots = CalcLots(slDist);
   double step = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   if(lots > 0)
      SetText("lots", "Lot: " + DoubleToString(lots, VolumeDigits(step)), clrWhite);
   else
      SetText("lots", "Lot: below min", CLR_SELL);
   SetText("rmon", "Risk: " + DoubleToString(RiskMoney(), 2) + " " + ccy);

//--- actual price distances, so "pips" is never ambiguous
   int    pd     = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   double tpDist = (g_rr > 0) ? MathMax(g_sl * g_rr * pip, minDist) : 0;
   SetText("dist", "SL dist: " + DoubleToString(slDist, pd) +
           "   TP dist: " + (tpDist > 0 ? DoubleToString(tpDist, pd) : "none") +
           "   (1 pip = " + DoubleToString(pip, pd) + ")");

//--- our positions
   int    n  = 0;
   double pl = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong tk = PositionGetTicket(i);
      if(tk == 0 || !IsOurPosition())
         continue;
      n++;
      pl += PositionGetDouble(POSITION_PROFIT) + PositionGetDouble(POSITION_SWAP);
     }
   SetText("pos", "Positions: " + IntegerToString(n));
   SetText("pl",  "P/L: " + DoubleToString(pl, 2), pl > 0 ? CLR_ON : (pl < 0 ? CLR_SELL : CLR_TEXT));

//--- sessions
   MqlDateTime g;
   TimeToStruct(TimeGMT(), g);
   SetText("gmt", StringFormat("GMT %02d:%02d", g.hour, g.min));
   SetText("s_asia", "ASIA",     InSession(g.hour, InpAsiaStart,   InpAsiaEnd)   ? CLR_ON : CLR_OFF);
   SetText("s_lon",  "LONDON",   InSession(g.hour, InpLondonStart, InpLondonEnd) ? CLR_ON : CLR_OFF);
   SetText("s_ny",   "NEW YORK", InSession(g.hour, InpNYStart,     InpNYEnd)     ? CLR_ON : CLR_OFF);

   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Trading actions                                                  |
//+------------------------------------------------------------------+
void OpenTrade(const bool isBuy)
  {
   if(!TradingAllowed())
     {
      SetStatus("Algo trading is disabled", CLR_SELL);
      return;
     }
   MqlTick t;
   if(!SymbolInfoTick(_Symbol, t))
     {
      SetStatus("No price data", CLR_SELL);
      return;
     }

   double pip     = PipSize();
   double minDist = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL) * _Point;
   double slDist  = MathMax(g_sl * pip, minDist);
   double tpDist  = (g_rr > 0) ? MathMax(g_sl * g_rr * pip, minDist) : 0;

   double lots = CalcLots(slDist);
   if(lots <= 0)
     {
      SetStatus("Lot below broker minimum - raise risk or tighten SL", CLR_SELL);
      return;
     }

   double price = isBuy ? t.ask : t.bid;
   double sl    = NormPrice(isBuy ? price - slDist : price + slDist);
   double tp    = (tpDist > 0) ? NormPrice(isBuy ? price + tpDist : price - tpDist) : 0;

   bool sent = isBuy ? trade.Buy(lots, _Symbol, 0, sl, tp, "RH Panel")
               : trade.Sell(lots, _Symbol, 0, sl, tp, "RH Panel");
   uint rc = trade.ResultRetcode();
   if(sent && (rc == TRADE_RETCODE_DONE || rc == TRADE_RETCODE_PLACED))
      SetStatus(StringFormat("%s %s lots filled", isBuy ? "BUY" : "SELL",
                             DoubleToString(lots, VolumeDigits(SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP)))), CLR_ON);
   else
      SetStatus("Order failed: " + IntegerToString(rc) + " " + trade.ResultRetcodeDescription(), CLR_SELL);
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void MoveToBreakeven()
  {
   double off = InpBEOffsetPips * PipSize();
   int moved = 0, skipped = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong tk = PositionGetTicket(i);
      if(tk == 0 || !IsOurPosition())
         continue;
      long   type = PositionGetInteger(POSITION_TYPE);
      double open = PositionGetDouble(POSITION_PRICE_OPEN);
      double sl   = PositionGetDouble(POSITION_SL);
      double tp   = PositionGetDouble(POSITION_TP);
      bool   buy  = (type == POSITION_TYPE_BUY);
      double cur  = buy ? SymbolInfoDouble(_Symbol, SYMBOL_BID) : SymbolInfoDouble(_Symbol, SYMBOL_ASK);
      double nsl  = NormPrice(buy ? open + off : open - off);

      bool improves = buy ? (cur > nsl && (sl == 0 || nsl > sl))
                      : (cur < nsl && (sl == 0 || nsl < sl));
      if(improves && trade.PositionModify(tk, nsl, tp))
         moved++;
      else
         skipped++;
     }
   SetStatus(StringFormat("Breakeven: %d moved, %d skipped", moved, skipped), moved > 0 ? CLR_ON : CLR_MUTED);
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void CloseAll()
  {
   int closed = 0, failed = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong tk = PositionGetTicket(i);
      if(tk == 0 || !IsOurPosition())
         continue;
      if(trade.PositionClose(tk))
         closed++;
      else
         failed++;
     }
   SetStatus(StringFormat("Closed %d, failed %d", closed, failed), failed == 0 ? CLR_ON : CLR_SELL);
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void ApplyTrailing()
  {
   double pip   = PipSize();
   double start = InpTrailStartPips * pip;
   double dist  = InpTrailDistPips * pip;
   double ts    = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong tk = PositionGetTicket(i);
      if(tk == 0 || !IsOurPosition())
         continue;
      bool   buy  = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY);
      double open = PositionGetDouble(POSITION_PRICE_OPEN);
      double sl   = PositionGetDouble(POSITION_SL);
      double tp   = PositionGetDouble(POSITION_TP);
      double cur  = buy ? SymbolInfoDouble(_Symbol, SYMBOL_BID) : SymbolInfoDouble(_Symbol, SYMBOL_ASK);
      double profitDist = buy ? cur - open : open - cur;
      if(profitDist < start)
         continue;
      double nsl = NormPrice(buy ? cur - dist : cur + dist);
      bool better = buy ? (sl == 0 || nsl > sl + ts) : (sl == 0 || nsl < sl - ts);
      if(better)
         trade.PositionModify(tk, nsl, tp);
     }
  }

//+------------------------------------------------------------------+
//| Input validation                                                 |
//+------------------------------------------------------------------+
void ReadEdits(const string obj)
  {
   string txt = ObjectGetString(0, obj, OBJPROP_TEXT);
   StringReplace(txt, ",", ".");
   double v = StringToDouble(txt);

   if(obj == PFX + "e_risk")
     {
      if(v > 0 && v <= MAX_RISK)
         g_risk = v;
      else
         SetStatus("Risk must be 0.01 - " + DoubleToString(MAX_RISK, 0) + " %", CLR_SELL);
      ObjectSetString(0, obj, OBJPROP_TEXT, DoubleToString(g_risk, 2));
     }
   else
      if(obj == PFX + "e_sl")
        {
         if(v > 0 && v <= 5000.0)
            g_sl = v;
         else
            SetStatus("SL must be > 0 pips", CLR_SELL);
         ObjectSetString(0, obj, OBJPROP_TEXT, DoubleToString(g_sl, 1));
        }
      else
         if(obj == PFX + "e_rr")
           {
            if(v >= 0 && v <= 20.0)
               g_rr = v;
            else
               SetStatus("R:R must be 0 - 20", CLR_SELL);
            ObjectSetString(0, obj, OBJPROP_TEXT, DoubleToString(g_rr, 1));
           }
   UpdatePanel();
  }

//+------------------------------------------------------------------+
//| Event handlers                                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
   g_risk = (InpRiskPercent > 0 && InpRiskPercent <= MAX_RISK) ? InpRiskPercent : 1.0;
   g_sl   = (InpSLPips > 0) ? InpSLPips : 20.0;
   g_rr   = (InpRR >= 0) ? InpRR : 2.0;

   trade.SetExpertMagicNumber(InpMagic);
   trade.SetDeviationInPoints(InpSlippagePoints);
   trade.SetTypeFillingBySymbol(_Symbol);

   BuildPanel();
   UpdatePanel();
   EventSetTimer(1);
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0, PFX);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void OnTick()
  {
   if(g_trail)
      ApplyTrailing();
   UpdatePanel();
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void OnTimer()
  {
   UpdatePanel();
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id == CHARTEVENT_OBJECT_ENDEDIT)
     {
      ReadEdits(sparam);
      return;
     }
   if(id != CHARTEVENT_OBJECT_CLICK || StringFind(sparam, PFX) != 0)
      return;

   ObjectSetInteger(0, sparam, OBJPROP_STATE, false);

   if(sparam == PFX + "buy")
      OpenTrade(true);
   else
      if(sparam == PFX + "sell")
         OpenTrade(false);
      else
         if(sparam == PFX + "be")
            MoveToBreakeven();
         else
            if(sparam == PFX + "close")
               CloseAll();
            else
               if(sparam == PFX + "trail")
                 {
                  g_trail = !g_trail;
                  SetText("trail", g_trail ? "Trailing: ON" : "Trailing: OFF");
                  ObjectSetInteger(0, PFX + "trail", OBJPROP_BGCOLOR, g_trail ? CLR_BUY : CLR_OFF);
                  ObjectSetInteger(0, PFX + "trail", OBJPROP_BORDER_COLOR, g_trail ? CLR_BUY : CLR_OFF);
                  SetStatus(g_trail ? "Trailing enabled" : "Trailing disabled", CLR_MUTED);
                 }
   UpdatePanel();
  }
//+------------------------------------------------------------------+
//+------------------------------------------------------------------+

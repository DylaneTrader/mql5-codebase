//+------------------------------------------------------------------+
//|                                          EzoO_Lot_Calculator.mq5 |
//|                                Copyright 2026, EzoO Bots |
//|  Risk-based lot size panel with one-click BUY / SELL.            |
//|  Enter risk and stop loss in points, the panel shows the lot,    |
//|  the money at risk and the margin, and can open the trade.       |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, EzoO Bots"
#property version   "1.00"
#property description "Risk-based lot size panel: risk (% of balance, % of equity or money) + SL in points = lot."
#property description "Shows money at risk, reward and margin, and opens BUY / SELL with SL and TP in one click."
#property description "It only trades when you press a button."

#include <Trade\Trade.mqh>

enum ENUM_RISK_MODE
  {
   RISK_BALANCE = 0,  // % of balance
   RISK_EQUITY  = 1,  // % of equity
   RISK_MONEY   = 2   // Fixed money
  };

input ENUM_RISK_MODE InpMode    = RISK_BALANCE; // Risk mode
input double         InpRisk    = 1.0;          // Risk (% or money)
input int            InpSL      = 300;          // Stop loss (points)
input int            InpTP      = 600;          // Take profit (points, 0 = none)
input bool           InpConfirm = true;         // Ask before opening a trade
input long           InpMagic   = 20261124;     // Magic number
input int            InpX       = 12;           // Panel X
input int            InpY       = 30;           // Panel Y

CTrade         trade;
string         PFX = "EzLC_";
ENUM_RISK_MODE g_mode;
double         g_risk;
int            g_sl, g_tp;

//--- helpers: light / dark chart background and screen DPI scale
bool IsLightBg()
  {
   color bg = (color)ChartGetInteger(0, CHART_COLOR_BACKGROUND);
   uint u = (uint)bg;
   int r = (int)(u & 0xFF), g = (int)((u >> 8) & 0xFF), b = (int)((u >> 16) & 0xFF);
   return((r * 299 + g * 587 + b * 114) / 1000 > 128);
  }
color Pick(const color user, const color onLight, const color onDark)
  {
   if(user != clrNONE) return(user);
   return(IsLightBg() ? onLight : onDark);
  }
int S(const int v)
  {
   double k = TerminalInfoInteger(TERMINAL_SCREEN_DPI) / 96.0;
   if(k < 1.0) k = 1.0;
   return((int)MathRound(v * k));
  }


//+------------------------------------------------------------------+
int OnInit()
  {
   g_mode = InpMode; g_risk = InpRisk; g_sl = InpSL; g_tp = InpTP;
   trade.SetExpertMagicNumber(InpMagic);
   trade.SetDeviationInPoints(30);
   Build();
   Update();
   EventSetTimer(1);
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0, PFX);
   ChartRedraw();
  }

void OnTick()  { Update(); }
void OnTimer() { Update(); }

//+------------------------------------------------------------------+
int VolDigits()
  {
   double s = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   int d = 0;
   while(s < 1.0 - 1e-9 && d < 8) { s *= 10.0; d++; }
   return(d);
  }

double RiskMoney()
  {
   if(g_mode == RISK_MONEY)  return(g_risk);
   if(g_mode == RISK_EQUITY) return(AccountInfoDouble(ACCOUNT_EQUITY) * g_risk / 100.0);
   return(AccountInfoDouble(ACCOUNT_BALANCE) * g_risk / 100.0);
  }

// money lost by 1.0 lot over slPts points
double LossPerLot(const int slPts)
  {
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double pl  = 0;
   if(ask > 0 && OrderCalcProfit(ORDER_TYPE_BUY, _Symbol, 1.0, ask, ask - slPts * _Point, pl) && pl < 0)
      return(-pl);
   double tv = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE_LOSS);
   double ts = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   if(tv <= 0 || ts <= 0) return(0);
   return(slPts * _Point / ts * tv);
  }

// returns the lot, or 0 with a reason
double CalcLot(string &why)
  {
   why = "";
   if(g_sl <= 0)   { why = "SL must be > 0"; return(0); }
   if(g_risk <= 0) { why = "risk must be > 0"; return(0); }
   double lpl = LossPerLot(g_sl);
   if(lpl <= 0)    { why = "no tick value yet"; return(0); }
   double step = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   double mn   = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double mx   = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   double lot  = RiskMoney() / lpl;
   lot = MathFloor(lot / step + 1e-9) * step;
   if(lot < mn) { why = "risk too small for min lot " + DoubleToString(mn, VolDigits()); return(0); }
   if(lot > mx) lot = mx;
   return(NormalizeDouble(lot, VolDigits()));
  }

//+------------------------------------------------------------------+
void Rect()
  {
   string n = PFX + "bg";
   if(ObjectFind(0, n) < 0) ObjectCreate(0, n, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, S(InpX));
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, S(InpY));
   ObjectSetInteger(0, n, OBJPROP_XSIZE, S(250));
   ObjectSetInteger(0, n, OBJPROP_YSIZE, S(214));
   ObjectSetInteger(0, n, OBJPROP_BGCOLOR, C'24,24,28');
   ObjectSetInteger(0, n, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, n, OBJPROP_COLOR, C'70,70,80');
   ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
  }

void Text(const string id, const int x, const int y, const string t, const color c = clrSilver, const int fs = 9)
  {
   string n = PFX + id;
   if(ObjectFind(0, n) < 0) ObjectCreate(0, n, OBJ_LABEL, 0, 0, 0);
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, S(InpX + x));
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, S(InpY + y));
   ObjectSetString(0, n, OBJPROP_TEXT, t);
   ObjectSetString(0, n, OBJPROP_FONT, "Consolas");
   ObjectSetInteger(0, n, OBJPROP_FONTSIZE, fs);
   ObjectSetInteger(0, n, OBJPROP_COLOR, c);
   ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
  }

void Edit(const string id, const int x, const int y, const string t)
  {
   string n = PFX + id;
   if(ObjectFind(0, n) < 0) ObjectCreate(0, n, OBJ_EDIT, 0, 0, 0);
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, S(InpX + x));
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, S(InpY + y));
   ObjectSetInteger(0, n, OBJPROP_XSIZE, S(90));
   ObjectSetInteger(0, n, OBJPROP_YSIZE, S(20));
   ObjectSetString(0, n, OBJPROP_TEXT, t);
   ObjectSetInteger(0, n, OBJPROP_ALIGN, ALIGN_RIGHT);
   ObjectSetInteger(0, n, OBJPROP_BGCOLOR, C'40,40,46');
   ObjectSetInteger(0, n, OBJPROP_COLOR, clrWhite);
   ObjectSetInteger(0, n, OBJPROP_BORDER_COLOR, C'80,80,90');
   ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
  }

void Button(const string id, const int x, const int y, const int w, const string t, const color bg)
  {
   string n = PFX + id;
   if(ObjectFind(0, n) < 0) ObjectCreate(0, n, OBJ_BUTTON, 0, 0, 0);
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, S(InpX + x));
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, S(InpY + y));
   ObjectSetInteger(0, n, OBJPROP_XSIZE, S(w));
   ObjectSetInteger(0, n, OBJPROP_YSIZE, S(24));
   ObjectSetString(0, n, OBJPROP_TEXT, t);
   ObjectSetInteger(0, n, OBJPROP_BGCOLOR, bg);
   ObjectSetInteger(0, n, OBJPROP_COLOR, clrWhite);
   ObjectSetInteger(0, n, OBJPROP_STATE, false);
   ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
  }

string ModeName()
  {
   if(g_mode == RISK_MONEY)  return("Risk money");
   if(g_mode == RISK_EQUITY) return("Risk % eq.");
   return("Risk % bal.");
  }

void Build()
  {
   Rect();
   Text("title", 10, 8, "EzoO Lot Calculator", clrGold, 10);
   Button("mode", 10, 32, 100, ModeName(), C'50,50,60');
   Edit("risk", 150, 34, DoubleToString(g_risk, 2));
   Text("lsl", 10, 64, "SL (points)");
   Edit("sl", 150, 62, IntegerToString(g_sl));
   Text("ltp", 10, 90, "TP (points)");
   Edit("tp", 150, 88, IntegerToString(g_tp));
   Button("buy", 10, 178, 112, "BUY", C'0,120,60');
   Button("sell", 128, 178, 112, "SELL", C'170,40,40');
  }

void Update()
  {
   string why;
   double lot  = CalcLot(why);
   double risk = RiskMoney();
   string cur  = AccountInfoString(ACCOUNT_CURRENCY);
   if(lot > 0)
     {
      double lpl = LossPerLot(g_sl);
      double rr  = (g_tp > 0) ? (double)g_tp / g_sl : 0;
      double mg  = 0;
      if(!OrderCalcMargin(ORDER_TYPE_BUY, _Symbol, lot, SymbolInfoDouble(_Symbol, SYMBOL_ASK), mg)) mg = 0;
      Text("l1", 10, 116, "Lot:    " + DoubleToString(lot, VolDigits()), clrWhite, 10);
      Text("l2", 10, 136, "Risk:   " + DoubleToString(lot * lpl, 2) + " " + cur +
           (g_tp > 0 ? "  1:" + DoubleToString(rr, 1) : ""));
      Text("l3", 10, 154, "Margin: " + DoubleToString(mg, 2) + " " + cur);
     }
   else
     {
      Text("l1", 10, 116, "Lot:    -", clrOrange, 10);
      Text("l2", 10, 136, why, clrOrange);
      Text("l3", 10, 154, "Risk target: " + DoubleToString(risk, 2) + " " + cur);
     }
   ChartRedraw();
  }

//+------------------------------------------------------------------+
void Open(const bool buy)
  {
   string why;
   double lot = CalcLot(why);
   if(lot <= 0) { Print("EzoO Lot Calculator: ", why); return; }
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK), bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double px  = buy ? ask : bid;
   long   lvl = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL);
   if(g_sl <= lvl || (g_tp > 0 && g_tp <= lvl))
     {
      Print("EzoO Lot Calculator: SL/TP closer than the broker stop level (", lvl, " points)");
      return;
     }
   double sl = NormalizeDouble(buy ? px - g_sl * _Point : px + g_sl * _Point, _Digits);
   double tp = 0;
   if(g_tp > 0) tp = NormalizeDouble(buy ? px + g_tp * _Point : px - g_tp * _Point, _Digits);
   double mg = 0;
   if(OrderCalcMargin(buy ? ORDER_TYPE_BUY : ORDER_TYPE_SELL, _Symbol, lot, px, mg) &&
      mg > AccountInfoDouble(ACCOUNT_MARGIN_FREE))
     {
      Print("EzoO Lot Calculator: not enough free margin for ", DoubleToString(lot, VolDigits()), " lot");
      return;
     }
   if(InpConfirm)
     {
      string q = (buy ? "BUY " : "SELL ") + DoubleToString(lot, VolDigits()) + " " + _Symbol +
                 "\nSL " + DoubleToString(sl, _Digits) + (tp > 0 ? "   TP " + DoubleToString(tp, _Digits) : "");
      if(MessageBox(q, "EzoO Lot Calculator", MB_YESNO | MB_ICONQUESTION) != IDYES) return;
     }
   bool ok = buy ? trade.Buy(lot, _Symbol, 0, sl, tp, "EzoO Lot Calc")
                 : trade.Sell(lot, _Symbol, 0, sl, tp, "EzoO Lot Calc");
   if(!ok) Print("EzoO Lot Calculator: order failed, retcode ", trade.ResultRetcode(), " ", trade.ResultRetcodeDescription());
  }

void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id == CHARTEVENT_OBJECT_ENDEDIT)
     {
      if(sparam == PFX + "risk") g_risk = MathMax(0.0, StringToDouble(ObjectGetString(0, sparam, OBJPROP_TEXT)));
      if(sparam == PFX + "sl")   g_sl   = MathMax(0, (int)StringToInteger(ObjectGetString(0, sparam, OBJPROP_TEXT)));
      if(sparam == PFX + "tp")   g_tp   = MathMax(0, (int)StringToInteger(ObjectGetString(0, sparam, OBJPROP_TEXT)));
      Update();
      return;
     }
   if(id != CHARTEVENT_OBJECT_CLICK) return;
   if(sparam == PFX + "mode")
     {
      g_mode = (ENUM_RISK_MODE)(((int)g_mode + 1) % 3);
      ObjectSetString(0, sparam, OBJPROP_TEXT, ModeName());
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      Update();
     }
   if(sparam == PFX + "buy" || sparam == PFX + "sell")
     {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      ChartRedraw();
      Open(sparam == PFX + "buy");
     }
  }
//+------------------------------------------------------------------+

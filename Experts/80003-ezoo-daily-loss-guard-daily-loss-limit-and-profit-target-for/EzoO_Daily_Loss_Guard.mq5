//+------------------------------------------------------------------+
//|                                        EzoO_Daily_Loss_Guard.mq5 |
//|                                Copyright 2026, EzoO Bots |
//|  Daily loss limit / daily profit target guard for the account.   |
//|  When a limit is hit it closes the positions, deletes pending    |
//|  orders and keeps the account flat until the next day reset.     |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, EzoO Bots"
#property version   "1.00"
#property description "Daily loss limit and daily profit target for the whole account (prop firm style)."
#property description "When a limit is hit: closes positions, deletes pending orders and keeps the account flat"
#property description "until the next daily reset. Survives terminal restarts. Never opens trades."

#include <Trade\Trade.mqh>

enum ENUM_LIMIT_TYPE
  {
   LIMIT_PERCENT = 0,  // % of the day start value
   LIMIT_MONEY   = 1   // Money
  };

enum ENUM_DAY_BASE
  {
   BASE_BALANCE = 0,   // Balance at day start
   BASE_EQUITY  = 1,   // Equity at day start
   BASE_HIGHER  = 2    // Higher of balance / equity at day start (prop firm style)
  };

input group "=== Limits ==="
input ENUM_LIMIT_TYPE InpType    = LIMIT_PERCENT; // Limit type
input double          InpMaxLoss = 4.0;           // Daily loss limit (0 = off)
input double          InpTarget  = 0.0;           // Daily profit target (0 = off)
input ENUM_DAY_BASE   InpBase    = BASE_HIGHER;   // Day start value
input int             InpResetHr = 0;             // Daily reset hour (server time, 0-23)

input group "=== Action ==="
input bool InpAllSymbols = true;  // Close all symbols (false = only this chart's symbol)
input long InpMagic      = -1;    // Magic filter (-1 = all, 0 = manual trades only)
input bool InpPending    = true;  // Also delete pending orders
input bool InpBlock      = true;  // Keep closing new trades until the next reset
input bool InpAlert      = true;  // Alert when a limit is hit
input bool InpPush       = false; // Push notification when a limit is hit

CTrade trade;
string PFX = "EzDG_";
string GV;              // global variable prefix for this account
long   g_day  = -1;
double g_base = 0;
int    g_hit  = 0;      // 0 = none, 1 = loss limit, 2 = profit target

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
long DayId()
  {
   int hr = (int)MathMax(0, MathMin(23, InpResetHr));
   return((long)(TimeTradeServer() - hr * 3600) / 86400);
  }

double StartValue()
  {
   double b = AccountInfoDouble(ACCOUNT_BALANCE), e = AccountInfoDouble(ACCOUNT_EQUITY);
   if(InpBase == BASE_BALANCE) return(b);
   if(InpBase == BASE_EQUITY)  return(e);
   return(MathMax(b, e));
  }

void Save()
  {
   GlobalVariableSet(GV + "day",  (double)g_day);
   GlobalVariableSet(GV + "base", g_base);
   GlobalVariableSet(GV + "hit",  g_hit);
  }

void NewDay(const long d)
  {
   g_day  = d;
   g_base = StartValue();
   g_hit  = 0;
   Save();
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   GV = "EzDG_" + IntegerToString(AccountInfoInteger(ACCOUNT_LOGIN)) + "_";
   trade.SetDeviationInPoints(50);
   long d = DayId();
   if(GlobalVariableCheck(GV + "day") && (long)GlobalVariableGet(GV + "day") == d)
     {
      g_day  = d;
      g_base = GlobalVariableGet(GV + "base");
      g_hit  = (int)GlobalVariableGet(GV + "hit");
     }
   else NewDay(d);
   EventSetTimer(1);
   Check();
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0, PFX);
   ChartRedraw();
  }

void OnTick()  { Check(); }
void OnTimer() { Check(); }

//+------------------------------------------------------------------+
double LimitMoney(const double v)
  {
   if(v <= 0) return(0);
   return(InpType == LIMIT_MONEY ? v : g_base * v / 100.0);
  }

bool Wanted(const string sym, const long magic)
  {
   if(!InpAllSymbols && sym != _Symbol) return(false);
   if(InpMagic >= 0 && magic != InpMagic) return(false);
   return(true);
  }

int CloseAll()
  {
   int left = 0;
   for(int pass = 0; pass < 3; pass++)
     {
      left = 0;
      for(int i = PositionsTotal() - 1; i >= 0; i--)
        {
         ulong t = PositionGetTicket(i);
         if(t == 0 || !PositionSelectByTicket(t)) continue;
         if(!Wanted(PositionGetString(POSITION_SYMBOL), PositionGetInteger(POSITION_MAGIC))) continue;
         if(!trade.PositionClose(t)) left++;
        }
      if(InpPending)
         for(int i = OrdersTotal() - 1; i >= 0; i--)
           {
            ulong t = OrderGetTicket(i);
            if(t == 0 || !OrderSelect(t)) continue;
            if(!Wanted(OrderGetString(ORDER_SYMBOL), OrderGetInteger(ORDER_MAGIC))) continue;
            if(!trade.OrderDelete(t)) left++;
           }
      if(left == 0) break;
     }
   return(left);
  }

bool AnyOpen()
  {
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong t = PositionGetTicket(i);
      if(t > 0 && PositionSelectByTicket(t) && Wanted(PositionGetString(POSITION_SYMBOL), PositionGetInteger(POSITION_MAGIC)))
         return(true);
     }
   if(InpPending)
      for(int i = OrdersTotal() - 1; i >= 0; i--)
        {
         ulong t = OrderGetTicket(i);
         if(t > 0 && OrderSelect(t) && Wanted(OrderGetString(ORDER_SYMBOL), OrderGetInteger(ORDER_MAGIC)))
            return(true);
        }
   return(false);
  }

//+------------------------------------------------------------------+
void Check()
  {
   long d = DayId();
   if(d != g_day) NewDay(d);

   double pl     = AccountInfoDouble(ACCOUNT_EQUITY) - g_base;
   double lossM  = LimitMoney(InpMaxLoss);
   double targM  = LimitMoney(InpTarget);

   if(g_hit == 0)
     {
      if(lossM > 0 && pl <= -lossM) g_hit = 1;
      else if(targM > 0 && pl >= targM) g_hit = 2;
      if(g_hit != 0)
        {
         Save();
         string msg = StringFormat("EzoO Daily Loss Guard: %s hit (P/L %.2f %s). Closing trades.",
                                   g_hit == 1 ? "daily loss limit" : "daily profit target",
                                   pl, AccountInfoString(ACCOUNT_CURRENCY));
         Print(msg);
         if(InpAlert) Alert(msg);
         if(InpPush)  SendNotification(msg);
         int left = CloseAll();
         if(left > 0) Print("EzoO Daily Loss Guard: ", left, " position(s)/order(s) could not be closed yet, retrying");
        }
     }
   else if(InpBlock && AnyOpen())
     {
      Print("EzoO Daily Loss Guard: limit already hit today, closing new trades");
      CloseAll();
     }
   Panel(pl, lossM, targM);
  }

//+------------------------------------------------------------------+
void Label(const string id, const int y, const string t, const color c)
  {
   string n = PFX + id;
   if(ObjectFind(0, n) < 0) ObjectCreate(0, n, OBJ_LABEL, 0, 0, 0);
   ObjectSetInteger(0, n, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, S(12));
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, S(y));
   ObjectSetString(0, n, OBJPROP_TEXT, t);
   ObjectSetString(0, n, OBJPROP_FONT, "Consolas");
   ObjectSetInteger(0, n, OBJPROP_FONTSIZE, 9);
   ObjectSetInteger(0, n, OBJPROP_COLOR, c);
   ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
  }

void Panel(const double pl, const double lossM, const double targM)
  {
   string cur = AccountInfoString(ACCOUNT_CURRENCY);
   Label("t", 20, "EzoO Daily Loss Guard", Pick(clrNONE, clrDarkOrange, clrGold));
   Label("a", 38, "Day start: " + DoubleToString(g_base, 2) + " " + cur, Pick(clrNONE, clrBlack, clrSilver));
   Label("b", 54, "Today P/L: " + DoubleToString(pl, 2) + " " + cur, pl >= 0 ? Pick(clrNONE, clrGreen, clrLimeGreen) : Pick(clrNONE, clrRed, clrTomato));
   Label("c", 70, "Loss limit: " + (lossM > 0 ? "-" + DoubleToString(lossM, 2) : "off") +
         "   Target: " + (targM > 0 ? "+" + DoubleToString(targM, 2) : "off"), Pick(clrNONE, clrBlack, clrSilver));
   string st = "Status: active";
   color  sc = Pick(clrNONE, clrGreen, clrLimeGreen);
   if(g_hit == 1) { st = "Status: LOSS LIMIT HIT - flat until reset"; sc = clrTomato; }
   if(g_hit == 2) { st = "Status: TARGET HIT - flat until reset";     sc = clrDodgerBlue; }
   Label("d", 86, st, sc);
   ChartRedraw();
  }
//+------------------------------------------------------------------+

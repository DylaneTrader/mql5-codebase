//+------------------------------------------------------------------+
//| PropFirm_Risk_Manager.mq5                                         |
//| Account guard for prop-firm challenges. Does NOT open trades.     |
//| Watches the whole account (manual trades + any EA) and:           |
//|  - Daily loss limit: closes everything and blocks trading for the |
//|    rest of the day when today's loss reaches the limit.           |
//|  - Max drawdown: static (from start balance) or trailing (from    |
//|    the highest equity), optionally locking at start balance.      |
//|  - Profit target: optional "lock in" - closes all at the target.  |
//|  - Max open lots and max open positions.                          |
//|  - Trading hours: closes everything at a set time (e.g. Friday).  |
//|  - On-chart panel + phone push alerts.                            |
//| Attach to ANY one chart. Keep "Algo Trading" ON so it can close.  |
//+------------------------------------------------------------------+
#property copyright "Rashpinder Singh Kalyan"
#property version   "1.00"
#include <Trade/Trade.mqh>

enum ENUM_DD_MODE { DD_STATIC = 0, DD_TRAILING = 1 };

input group "Account"
input double  StartBalance      = 50000;   // Challenge starting balance
input group "Daily loss"
input double  DailyLossUSD      = 2000;    // Max loss per day ($) - from the day's starting equity/balance
input bool    DailyFromEquity   = false;   // true = day start uses equity, false = balance (check your firm's rule)
input int     DayResetHour      = 0;       // Server hour when a new trading day starts
input double  DailyBufferUSD    = 100;     // Act this many $ BEFORE the real limit
input group "Max drawdown"
input ENUM_DD_MODE DDMode       = DD_TRAILING; // Static or trailing max loss
input double  MaxDDUSD          = 3000;    // Max overall loss ($)
input bool    LockAtStart       = true;    // Trailing floor stops rising once it reaches the start balance
input double  MaxDDBufferUSD    = 100;     // Act this many $ BEFORE the real limit
input group "Profit target"
input double  TargetUSD         = 0;       // Close all and stop when equity reaches start + this (0 = off)
input group "Exposure"
input double  MaxOpenLots       = 0;       // Close newest positions above this total volume (0 = off)
input int     MaxOpenPositions  = 0;       // Close newest positions above this count (0 = off)
input group "Time"
input bool    FridayCloseOn     = false;   // Close everything on Friday at this server time
input int     FridayCloseHHMM   = 2200;    // Friday close (server HHMM)
input group "Alerts"
input bool    Push              = true;    // Phone push notifications
input bool    ShowPanel         = true;    // On-chart panel
input bool    ResetLock         = false;   // Set true once (new challenge) to clear a saved lock and equity peak

CTrade trade;
double dayStart = 0, peakEquity = 0;
int    dayKey = -1;
bool   blockedToday = false, blockedForever = false;
string pfx = "PRM_";

//+------------------------------------------------------------------+
int OnInit()
{
   trade.SetDeviationInPoints(50);
   pfx = "PRM_" + (string)AccountInfoInteger(ACCOUNT_LOGIN) + "_";      // saved values are per account
   if(ResetLock) { GlobalVariableDel(pfx + "peak"); GlobalVariableDel(pfx + "forever"); }
   peakEquity = MathMax(StartBalance, AccountInfoDouble(ACCOUNT_EQUITY));
   if(GlobalVariableCheck(pfx + "peak")) peakEquity = MathMax(peakEquity, GlobalVariableGet(pfx + "peak"));
   if(GlobalVariableCheck(pfx + "forever")) blockedForever = GlobalVariableGet(pfx + "forever") > 0;
   NewDayCheck(true);
   EventSetTimer(1);
   Note(StringFormat("Risk manager ON | daily limit $%.0f | max DD $%.0f (%s)", DailyLossUSD, MaxDDUSD, DDMode == DD_TRAILING ? "trailing" : "static"));
   return INIT_SUCCEEDED;
}
void OnDeinit(const int r) { EventKillTimer(); ObjectsDeleteAll(0, pfx); }

void Note(string m)
{
   Print(m);
   if(Push && !MQLInfoInteger(MQL_TESTER)) SendNotification("RiskMgr " + (string)AccountInfoInteger(ACCOUNT_LOGIN) + ": " + m);
}

int Key(datetime t) { MqlDateTime s; TimeToStruct(t - DayResetHour * 3600, s); return s.year * 1000 + s.day_of_year; }

void NewDayCheck(bool force)
{
   int k = Key(TimeCurrent());
   if(k != dayKey || force)
   {
      if(k != dayKey && !force) Note("New day - daily loss counter reset");
      dayKey = k;
      dayStart = DailyFromEquity ? AccountInfoDouble(ACCOUNT_EQUITY) : AccountInfoDouble(ACCOUNT_BALANCE);
      blockedToday = false;
   }
}

void CloseEverything(string why)
{
   for(int i = OrdersTotal() - 1; i >= 0; i--) { ulong tk = OrderGetTicket(i); if(tk) trade.OrderDelete(tk); }
   for(int pass = 0; pass < 3; pass++)
      for(int i = PositionsTotal() - 1; i >= 0; i--) { ulong tk = PositionGetTicket(i); if(tk) trade.PositionClose(tk); }
   if(PositionsTotal() > 0) Note("WARNING: could not close all positions - check manually!");
   Note("CLOSED ALL: " + why);
}

double Floor()
{
   if(DDMode == DD_STATIC) return StartBalance - MaxDDUSD;
   double f = peakEquity - MaxDDUSD;
   if(LockAtStart) f = MathMin(f, StartBalance);
   return f;
}

void Exposure()
{
   if(MaxOpenLots <= 0 && MaxOpenPositions <= 0) return;
   while(true)
   {
      int n = PositionsTotal(); double lots = 0; ulong newest = 0; datetime nt = 0;
      for(int i = 0; i < n; i++)
      {
         ulong tk = PositionGetTicket(i);
         if(!PositionSelectByTicket(tk)) continue;
         lots += PositionGetDouble(POSITION_VOLUME);
         datetime t = (datetime)PositionGetInteger(POSITION_TIME);
         if(t >= nt) { nt = t; newest = tk; }
      }
      bool over = (MaxOpenLots > 0 && lots > MaxOpenLots + 1e-9) || (MaxOpenPositions > 0 && n > MaxOpenPositions);
      if(!over || newest == 0) break;
      if(!trade.PositionClose(newest)) break;
      Note("Exposure limit: closed newest position");
   }
}

void Check()
{
   NewDayCheck(false);
   double eq = AccountInfoDouble(ACCOUNT_EQUITY);
   if(eq > peakEquity) { peakEquity = eq; GlobalVariableSet(pfx + "peak", peakEquity); }

   bool anyOpen = PositionsTotal() > 0 || OrdersTotal() > 0;

   if(blockedForever || blockedToday)
   {
      if(anyOpen) CloseEverything(blockedForever ? "account locked (max DD / target hit earlier)" : "daily limit already hit today");
      return;
   }
   if(TargetUSD > 0 && eq >= StartBalance + TargetUSD)
   {
      CloseEverything("profit target reached"); blockedForever = true; GlobalVariableSet(pfx + "forever", 1); return;
   }
   if(eq <= Floor() + MaxDDBufferUSD)
   {
      CloseEverything(StringFormat("max drawdown guard (equity %.2f, floor %.2f)", eq, Floor()));
      blockedForever = true; GlobalVariableSet(pfx + "forever", 1); return;
   }
   if(dayStart - eq >= DailyLossUSD - DailyBufferUSD)
   {
      CloseEverything(StringFormat("daily loss guard (lost %.2f today)", dayStart - eq)); blockedToday = true; return;
   }
   if(FridayCloseOn)
   {
      MqlDateTime s; TimeToStruct(TimeCurrent(), s);
      if(s.day_of_week == 5 && s.hour * 100 + s.min >= FridayCloseHHMM && anyOpen) CloseEverything("Friday close");
   }
   Exposure();
}

void Label(string name, int y, string txt, color c)
{
   string n = pfx + name;
   if(ObjectFind(0, n) < 0)
   {
      ObjectCreate(0, n, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, n, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, n, OBJPROP_XDISTANCE, 12);
      ObjectSetInteger(0, n, OBJPROP_FONTSIZE, 9);
      ObjectSetString(0, n, OBJPROP_FONT, "Consolas");
   }
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, y);
   ObjectSetString(0, n, OBJPROP_TEXT, txt);
   ObjectSetInteger(0, n, OBJPROP_COLOR, c);
}

void Panel()
{
   if(!ShowPanel) return;
   double eq = AccountInfoDouble(ACCOUNT_EQUITY);
   double dayLeft = DailyLossUSD - (dayStart - eq);
   double ddLeft = eq - Floor();
   string st = blockedForever ? "LOCKED" : blockedToday ? "STOPPED FOR TODAY" : "ACTIVE";
   Label("t", 20, "PROP RISK MANAGER  [" + st + "]", blockedForever || blockedToday ? clrTomato : clrLime);
   Label("e", 38, StringFormat("Equity        %10.2f", eq), clrWhite);
   Label("d", 54, StringFormat("Today P/L     %+10.2f", eq - dayStart), eq >= dayStart ? clrLime : clrTomato);
   Label("dl", 70, StringFormat("Daily room    %10.2f", dayLeft), dayLeft > DailyLossUSD * 0.3 ? clrWhite : clrOrange);
   Label("f", 86, StringFormat("DD floor      %10.2f", Floor()), clrSilver);
   Label("dd", 102, StringFormat("DD room       %10.2f", ddLeft), ddLeft > MaxDDUSD * 0.3 ? clrWhite : clrOrange);
   if(TargetUSD > 0) Label("tg", 118, StringFormat("To target     %10.2f", StartBalance + TargetUSD - eq), clrSkyBlue);
}

void OnTick()  { Check(); Panel(); }
void OnTimer() { Check(); Panel(); }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| DailyLossGuard.mq5                                               |
//| Account guard for prop-firm style daily loss limits. Watches     |
//| equity against the start-of-day balance; when the loss limit is  |
//| hit it closes all positions, deletes pending orders and keeps    |
//| the account flat until the next server day.                      |
//+------------------------------------------------------------------+
#property copyright "crescent"
#property link      "https://www.mql5.com/en/users/cresceent"
#property version   "1.00"

#include <Trade/Trade.mqh>

input double InpMaxLossPct   = 4.0;    // Daily loss limit, % of start-of-day balance (0 = off)
input double InpMaxLossMoney = 0;      // Daily loss limit, account currency (0 = off)
input double InpDayTargetPct = 0;      // Daily profit target, % (0 = off): flat for the day when reached
input bool   InpCloseAtLimit = true;   // Close positions when the limit is hit
input bool   InpBlockRestOfDay = true; // Close anything opened later the same day
input long   InpMagic        = -1;     // Only this magic number (-1 = all)
input bool   InpAlert        = true;   // Alert and push notification

CTrade   g_trade;
datetime g_day = 0;
double   g_dayBalance = 0;
bool     g_locked = false;

//--- start of the current server day
datetime DayStart(datetime t) { return t - t % 86400; }

void NewDay()
  {
   g_day = DayStart(TimeCurrent());
   g_dayBalance = AccountInfoDouble(ACCOUNT_BALANCE);
   g_locked = false;
   GlobalVariableSet("DLG_lock_" + IntegerToString(AccountInfoInteger(ACCOUNT_LOGIN)), 0);
  }

bool Mine(long magic) { return InpMagic < 0 || magic == InpMagic; }

void FlattenAll()
  {
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong tk = PositionGetTicket(i);
      if(tk > 0 && Mine(PositionGetInteger(POSITION_MAGIC)))
         g_trade.PositionClose(tk);
     }
   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      ulong tk = OrderGetTicket(i);
      if(tk > 0 && Mine(OrderGetInteger(ORDER_MAGIC)))
         g_trade.OrderDelete(tk);
     }
  }

void Lock(string why)
  {
   g_locked = true;
   GlobalVariableSet("DLG_lock_" + IntegerToString(AccountInfoInteger(ACCOUNT_LOGIN)), 1);
   string msg = StringFormat("DailyLossGuard: %s. Equity %.2f, start-of-day balance %.2f. Flat until next day.",
                             why, AccountInfoDouble(ACCOUNT_EQUITY), g_dayBalance);
   Print(msg);
   if(InpAlert) { Alert(msg); SendNotification(msg); }
   if(InpCloseAtLimit) FlattenAll();
  }

void Check()
  {
   if(DayStart(TimeCurrent()) != g_day) NewDay();
   if(g_locked)
     {
      if(InpBlockRestOfDay && (PositionsTotal() > 0 || OrdersTotal() > 0)) FlattenAll();
      return;
     }
   double eq = AccountInfoDouble(ACCOUNT_EQUITY);
   double loss = g_dayBalance - eq;
   if(InpMaxLossPct > 0 && loss >= g_dayBalance * InpMaxLossPct / 100.0)
      Lock(StringFormat("daily loss %.2f%% reached", InpMaxLossPct));
   else if(InpMaxLossMoney > 0 && loss >= InpMaxLossMoney)
      Lock(StringFormat("daily loss %.2f reached", InpMaxLossMoney));
   else if(InpDayTargetPct > 0 && -loss >= g_dayBalance * InpDayTargetPct / 100.0)
      Lock(StringFormat("daily target %.2f%% reached", InpDayTargetPct));
  }

void ShowState()
  {
   double eq = AccountInfoDouble(ACCOUNT_EQUITY);
   Comment(StringFormat("DailyLossGuard\nStart-of-day balance: %.2f\nEquity: %.2f\nDay P/L: %.2f (%.2f%%)\nState: %s",
                        g_dayBalance, eq, eq - g_dayBalance,
                        g_dayBalance > 0 ? (eq - g_dayBalance) / g_dayBalance * 100 : 0,
                        g_locked ? "LOCKED until next day" : "active"));
  }

int OnInit()
  {
   if(InpMaxLossPct < 0 || InpMaxLossMoney < 0 || InpDayTargetPct < 0)
      return(INIT_PARAMETERS_INCORRECT);
   g_trade.SetAsyncMode(false);
   NewDay();
   EventSetTimer(1);              // equity can move with no tick on the chart symbol
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason) { EventKillTimer(); Comment(""); }
void OnTick()  { Check(); ShowState(); }
void OnTimer() { Check(); ShowState(); }
//+------------------------------------------------------------------+

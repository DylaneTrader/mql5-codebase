//+------------------------------------------------------------------+
//|                                                PropFirmGuard.mq5 |
//|                                     Copyright 2026, Hayk Babayan |
//|                             https://www.mql5.com/en/users/hayk13 |
//+------------------------------------------------------------------+
//| Account protection for prop-firm and funded accounts.             |
//| Watches equity every second. Before the daily or the maximum      |
//| loss limit is reached it closes positions, deletes pending orders |
//| and keeps the account flat until the next trading day (daily      |
//| limit) or until the lock is cleared (maximum limit).              |
//| Optional profit-target lock. It never opens trades.               |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Hayk Babayan"
#property link        "https://www.mql5.com/en/users/hayk13"
#property version     "1.00"
#property description "Prop Firm Guard: closes everything before the daily or maximum loss limit is reached and keeps the account flat afterwards."
#property description "Daily limit: flat until the next trading day. Maximum limit: flat until you clear the lock. Optional profit-target lock."
#property description "It never opens trades. Attach it to ONE chart of the account and keep Algo Trading on."

#include <Trade/Trade.mqh>

//--- how the daily limit is measured
enum ENUM_DAILY_BASE
  {
   BASE_INITIAL=0,   // % of the initial balance (most firms)
   BASE_DAY=1        // % of the balance at the start of the day
  };
//--- how the maximum limit is measured
enum ENUM_MAX_MODE
  {
   MAX_STATIC=0,     // Static: initial balance - limit
   MAX_TRAILING=1    // Trailing: highest balance - limit (stops at the initial balance)
  };

//--- input parameters
input group "=== Limits (set them to your firm's rules) ==="
input double          InpInitialBalance=0;            // Initial account size (0 = read the first deposit)
input double          InpDailyLossPct=5.0;            // Daily loss limit, % (0 = off)
input ENUM_DAILY_BASE InpDailyBase=BASE_INITIAL;      // Daily limit measured from
input double          InpMaxLossPct=10.0;             // Maximum loss limit, % (0 = off)
input ENUM_MAX_MODE   InpMaxMode=MAX_STATIC;          // Maximum limit type
input double          InpBufferPct=0.5;               // Act this many % BEFORE a limit (slippage room)
input double          InpProfitLockPct=0;             // Close all and stop at this profit, % (0 = off)
input group "=== Firm's day ==="
input int             InpResetHourUTC=0;              // Firm's daily reset, UTC hour (0-23)
input group "=== What to watch ==="
input long            InpMagic=-1;                    // Only this magic number (-1 = all trades, manual too)
input bool            InpAllSymbols=true;             // All symbols (false = this chart's symbol only)
input group "=== Alerts and panel ==="
input bool            InpAlert=true;                  // Terminal alert
input bool            InpPush=false;                  // Push notification to the MetaTrader mobile app
input bool            InpShowPanel=true;              // Status on the chart
input bool            InpResetLocks=false;            // Clear saved locks (set true ONCE after an account reset)

//--- global variables
CTrade   m_trade;
double   g_initial=0;           // initial account size
double   g_peak=0;              // highest balance (trailing mode)
double   g_day_base=0;          // balance at the start of the firm's day
datetime g_day_start=0;         // start of the firm's current day (server time)
bool     g_day_locked=false;    // daily guard triggered today
bool     g_max_locked=false;    // maximum guard triggered
bool     g_target_locked=false; // profit target reached
string   g_gv_prefix;           // prefix of terminal global variables (state survives restarts)

//+------------------------------------------------------------------+
//| First deposit in the account history (the initial account size)  |
//+------------------------------------------------------------------+
double FirstDeposit()
  {
   if(!HistorySelect(0,TimeCurrent()+86400))
      return(0);
   for(int i=0; i<HistoryDealsTotal(); i++)
     {
      ulong ticket=HistoryDealGetTicket(i);
      if(ticket>0 && HistoryDealGetInteger(ticket,DEAL_TYPE)==DEAL_TYPE_BALANCE && HistoryDealGetDouble(ticket,DEAL_PROFIT)>0)
         return(HistoryDealGetDouble(ticket,DEAL_PROFIT));
     }
   return(0);
  }
//+------------------------------------------------------------------+
//| Start of the firm's day containing `now` (server time)           |
//+------------------------------------------------------------------+
datetime FirmDayStart(datetime now)
  {
//--- server minus UTC, rounded to whole half hours
   int offset=(int)(TimeTradeServer()-TimeGMT());
   offset=(int)MathRound(offset/1800.0)*1800;
   datetime utc=now-offset;
   datetime start=utc-(utc%86400)+InpResetHourUTC*3600;
   if(start>utc)
      start-=86400;
   return(start+offset);
  }
//+------------------------------------------------------------------+
//| Is this position / order covered by the guard?                   |
//+------------------------------------------------------------------+
bool Watched(string symbol,long magic)
  {
   if(!InpAllSymbols && symbol!=_Symbol)
      return(false);
   if(InpMagic>=0 && magic!=InpMagic)
      return(false);
   return(true);
  }
//+------------------------------------------------------------------+
//| Close watched positions and delete watched pending orders        |
//+------------------------------------------------------------------+
int CloseAll()
  {
   int failed=0;
   for(int i=PositionsTotal()-1; i>=0; i--)
     {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0 || !Watched(PositionGetString(POSITION_SYMBOL),PositionGetInteger(POSITION_MAGIC)))
         continue;
      if(!m_trade.PositionClose(ticket))
        {
         failed++;
         Print("Close failed #",ticket,": ",m_trade.ResultRetcodeDescription());
        }
     }
   for(int i=OrdersTotal()-1; i>=0; i--)
     {
      ulong ticket=OrderGetTicket(i);
      if(ticket==0 || !Watched(OrderGetString(ORDER_SYMBOL),OrderGetInteger(ORDER_MAGIC)))
         continue;
      if(!m_trade.OrderDelete(ticket))
        {
         failed++;
         Print("Delete failed #",ticket,": ",m_trade.ResultRetcodeDescription());
        }
     }
   return(failed);
  }
//+------------------------------------------------------------------+
//| Any watched position or pending order open?                      |
//+------------------------------------------------------------------+
bool HasExposure()
  {
   for(int i=PositionsTotal()-1; i>=0; i--)
     {
      ulong ticket=PositionGetTicket(i);
      if(ticket>0 && Watched(PositionGetString(POSITION_SYMBOL),PositionGetInteger(POSITION_MAGIC)))
         return(true);
     }
   for(int i=OrdersTotal()-1; i>=0; i--)
     {
      ulong ticket=OrderGetTicket(i);
      if(ticket>0 && Watched(OrderGetString(ORDER_SYMBOL),OrderGetInteger(ORDER_MAGIC)))
         return(true);
     }
   return(false);
  }
//+------------------------------------------------------------------+
//| Journal message, alert and push notification                     |
//+------------------------------------------------------------------+
void Notify(string text)
  {
   Print(text);
   if(InpAlert)
      Alert(text);
   if(InpPush && TerminalInfoInteger(TERMINAL_NOTIFICATIONS_ENABLED))
      SendNotification(text);
  }
//+------------------------------------------------------------------+
//| Save the locks and the peak in terminal global variables         |
//+------------------------------------------------------------------+
void SaveState()
  {
   if(MQLInfoInteger(MQL_TESTER))
      return;
   GlobalVariableSet(g_gv_prefix+"peak",g_peak);
   GlobalVariableSet(g_gv_prefix+"maxLock",g_max_locked ? 1 : 0);
   GlobalVariableSet(g_gv_prefix+"tgtLock",g_target_locked ? 1 : 0);
   GlobalVariableSet(g_gv_prefix+"dayLock",g_day_locked ? (double)g_day_start : 0);
  }
//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- check the inputs
   if(InpDailyLossPct<0 || InpMaxLossPct<0 || InpBufferPct<0 || InpProfitLockPct<0 || InpResetHourUTC<0 || InpResetHourUTC>23)
     {
      Print("Bad input: percentages cannot be negative and the reset hour must be 0-23.");
      return(INIT_PARAMETERS_INCORRECT);
     }
//--- initial account size
   g_gv_prefix="PFG_"+IntegerToString(AccountInfoInteger(ACCOUNT_LOGIN))+"_";
   g_initial=(InpInitialBalance>0 ? InpInitialBalance : FirstDeposit());
   if(g_initial<=0)
      g_initial=AccountInfoDouble(ACCOUNT_BALANCE);
   g_peak=MathMax(g_initial,AccountInfoDouble(ACCOUNT_BALANCE));
//--- saved state (survives terminal restarts)
   if(InpResetLocks && !MQLInfoInteger(MQL_TESTER))
     {
      GlobalVariablesDeleteAll(g_gv_prefix);
      Print("Prop Firm Guard: saved locks and the trailing peak were cleared. Set 'Clear saved locks' back to false.");
     }
   g_day_start=FirmDayStart(TimeTradeServer());
   g_day_base=AccountInfoDouble(ACCOUNT_BALANCE);
   if(!MQLInfoInteger(MQL_TESTER))
     {
      if(GlobalVariableCheck(g_gv_prefix+"peak"))
         g_peak=MathMax(g_peak,GlobalVariableGet(g_gv_prefix+"peak"));
      if(GlobalVariableCheck(g_gv_prefix+"maxLock"))
         g_max_locked=(GlobalVariableGet(g_gv_prefix+"maxLock")>0);
      if(GlobalVariableCheck(g_gv_prefix+"tgtLock"))
         g_target_locked=(GlobalVariableGet(g_gv_prefix+"tgtLock")>0);
      if(GlobalVariableCheck(g_gv_prefix+"dayLock") && (datetime)GlobalVariableGet(g_gv_prefix+"dayLock")==g_day_start)
         g_day_locked=true;
     }
   m_trade.SetDeviationInPoints(50);
   PrintFormat("Prop Firm Guard: initial %.2f, daily %.2f%% (%s), max %.2f%% (%s), buffer %.2f%%, firm day resets %02d:00 UTC",
               g_initial,InpDailyLossPct,InpDailyBase==BASE_INITIAL ? "of initial" : "of day start",InpMaxLossPct,
               InpMaxMode==MAX_STATIC ? "static" : "trailing",InpBufferPct,InpResetHourUTC);
   EventSetTimer(1);
   Check();
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   Comment("");
  }
//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
   Check();
  }
//+------------------------------------------------------------------+
//| Timer function: checks every second, also without ticks          |
//+------------------------------------------------------------------+
void OnTimer()
  {
   Check();
  }
//+------------------------------------------------------------------+
//| Main check: day change, limits, locks, panel                     |
//+------------------------------------------------------------------+
void Check()
  {
   double balance=AccountInfoDouble(ACCOUNT_BALANCE);
   double equity=AccountInfoDouble(ACCOUNT_EQUITY);
//--- new firm day: new day base, daily lock released
   datetime start=FirmDayStart(TimeTradeServer());
   if(start!=g_day_start)
     {
      g_day_start=start;
      g_day_base=balance;
      if(g_day_locked)
        {
         g_day_locked=false;
         Print("New trading day: daily lock released.");
        }
      SaveState();
     }
   if(balance>g_peak)
     {
      g_peak=balance;
      SaveState();
     }
//--- limits in account money
   double daily_ref=(InpDailyBase==BASE_INITIAL ? g_initial : g_day_base);
   double daily_floor=(InpDailyLossPct>0 ? g_day_base-daily_ref*(InpDailyLossPct-InpBufferPct)/100.0 : -DBL_MAX);
   double max_ref=(InpMaxMode==MAX_TRAILING ? MathMin(g_peak,g_initial*(1.0+InpMaxLossPct/100.0)) : g_initial);
   double max_floor=(InpMaxLossPct>0 ? max_ref-g_initial*(InpMaxLossPct-InpBufferPct)/100.0 : -DBL_MAX);
   double target=(InpProfitLockPct>0 ? g_initial*(1.0+InpProfitLockPct/100.0) : DBL_MAX);
//--- triggers
   if(!g_max_locked && equity<=max_floor)
     {
      g_max_locked=true;
      SaveState();
      Notify(StringFormat("Prop Firm Guard: equity %.2f reached the maximum-loss guard %.2f. Closing everything; the account stays flat until the lock is cleared.",equity,max_floor));
     }
   else
      if(!g_day_locked && !g_max_locked && equity<=daily_floor)
        {
         g_day_locked=true;
         SaveState();
         Notify(StringFormat("Prop Firm Guard: equity %.2f reached the daily-loss guard %.2f. Closing everything; trading resumes on the next firm day.",equity,daily_floor));
        }
   if(!g_target_locked && equity>=target)
     {
      g_target_locked=true;
      SaveState();
      Notify(StringFormat("Prop Firm Guard: profit target reached (equity %.2f). Closing everything and staying flat.",equity));
     }
//--- while locked, keep the account flat (also trades opened later by other EAs or by hand)
   if((g_day_locked || g_max_locked || g_target_locked) && HasExposure())
      CloseAll();
//--- status panel
   if(InpShowPanel && !MQLInfoInteger(MQL_OPTIMIZATION))
     {
      string status=g_max_locked ? "LOCKED - maximum loss guard (to unlock: set 'Clear saved locks' = true once)" :
                    g_target_locked ? "LOCKED - profit target reached" :
                    g_day_locked ? "LOCKED for today - daily loss guard" : "watching";
      Comment("Prop Firm Guard  |  ",status,
              "\nEquity ",DoubleToString(equity,2),"   balance ",DoubleToString(balance,2),"   initial ",DoubleToString(g_initial,2),
              (InpDailyLossPct>0 ? StringFormat("\nDaily guard at %.2f   (room %.2f)",daily_floor,equity-daily_floor) : "\nDaily guard off"),
              (InpMaxLossPct>0 ? StringFormat("\nMaximum guard at %.2f   (room %.2f)",max_floor,equity-max_floor) : "\nMaximum guard off"),
              (InpProfitLockPct>0 ? StringFormat("\nProfit lock at %.2f",target) : ""),
              "\nFirm day started ",TimeToString(g_day_start,TIME_DATE|TIME_MINUTES)," server");
     }
  }
//+------------------------------------------------------------------+

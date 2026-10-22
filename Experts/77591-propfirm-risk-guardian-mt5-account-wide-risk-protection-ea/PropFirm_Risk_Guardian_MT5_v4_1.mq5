//+------------------------------------------------------------------+
//| PropFirm_Risk_Guardian_MT5_Corrected.mq5                         |
//| Account-wide prop-firm risk protection for MetaTrader 5          |
//+------------------------------------------------------------------+
#property copyright "OpenAI"
#property version   "4.10"
#property strict
#property description "Account-wide daily/overall drawdown guardian with optional one-position loss protection."

#include <Trade/Trade.mqh>

//--- Account protection inputs: no safety-buffer input by design
input double InpDailyLossPct           = 3.0;    // Daily loss limit, % of day-start reference
input double InpMaxLossPct             = 10.0;   // Maximum overall loss, % of initial reference
input double InpSingleTradeLossPct      = 0.0;    // One-position floating-loss limit, %; 0=disabled
input bool   InpClosePositionsOnBreach  = true;   // Close all positions and delete pending orders on daily/overall breach
input bool   InpCloseSingleTrade        = true;   // Close only the position that hits one-position limit
input bool   InpHaltOnSingleTradeLoss   = true;   // Halt account and delete pending orders on one-position breach
input int    InpDayStartHour            = 0;      // Trading-day rollover hour (broker server time)
input bool   InpUseEquityForDay         = true;   // Day-start reference = max(balance,equity) if true
input bool   InpAllowManualAfterHalt   = false;  // After a limit is hit: allow NEW manual trades (PC/mobile, magic 0)?
input string InpHaltFlagName            = "DDGUARD_HALT"; // Other EAs must check this flag before opening trades

CTrade trade;
double   g_referenceBalance = 0.0;
double   g_dayStartLevel     = 0.0;
datetime g_currentDay        = 0;
bool     g_dailyBreached     = false;
bool     g_maxBreached       = false;
bool     g_singleTradeHalted = false;
bool     g_closingInProgress = false;
ulong    g_lastSingleTicket  = 0;
datetime g_haltTime          = 0;      // when the current halt started

string StatePrefix();
string GV(const string suffix);
datetime TradingDayAnchor();
void SaveState();
bool LoadState();
void SnapshotDayStart();
void SetHalt(const bool halted);
void MonitorRisk();
void CheckSingleTradeLoss();
void TriggerAccountBreach(const string reason);
void TriggerSingleTradeBreach(const ulong ticket,const string symbol,const double loss);
void CloseAllPositions(const bool onlyNew=false);
void DeleteAllPendingOrders(const bool onlyNew=false);
void MarkHaltTime();
bool CloseAllPositionsOnce();
bool HasOpenPositions();
bool HasPendingOrders();
void RetryBreachActions();

//+------------------------------------------------------------------+
string StatePrefix()
  {
   return "PFRG4_" + (string)AccountInfoInteger(ACCOUNT_LOGIN) + "_";
  }

string GV(const string suffix) { return StatePrefix()+suffix; }

//+------------------------------------------------------------------+
datetime TradingDayAnchor()
  {
   datetime now=TimeCurrent();
   MqlDateTime dt;
   TimeToStruct(now,dt);
   dt.hour=InpDayStartHour;
   dt.min=0;
   dt.sec=0;
   datetime anchor=StructToTime(dt);
   if(anchor>now) anchor-=86400;
   return anchor;
  }

//+------------------------------------------------------------------+
void SaveState()
  {
   GlobalVariableSet(GV("DAY_ANCHOR"),(double)g_currentDay);
   GlobalVariableSet(GV("REFERENCE_BALANCE"),g_referenceBalance);
   GlobalVariableSet(GV("DAY_START"),g_dayStartLevel);
   GlobalVariableSet(GV("DAILY_BREACHED"),g_dailyBreached?1.0:0.0);
   GlobalVariableSet(GV("MAX_BREACHED"),g_maxBreached?1.0:0.0);
   GlobalVariableSet(GV("SINGLE_HALTED"),g_singleTradeHalted?1.0:0.0);
   GlobalVariableSet(GV("HALT_TIME"),(double)g_haltTime);
  }

//+------------------------------------------------------------------+
bool LoadState()
  {
   if(!GlobalVariableCheck(GV("DAY_ANCHOR")) ||
      !GlobalVariableCheck(GV("REFERENCE_BALANCE")) ||
      !GlobalVariableCheck(GV("DAY_START")) ||
      !GlobalVariableCheck(GV("DAILY_BREACHED")) ||
      !GlobalVariableCheck(GV("MAX_BREACHED")))
      return false;

   g_currentDay=(datetime)GlobalVariableGet(GV("DAY_ANCHOR"));
   g_referenceBalance=GlobalVariableGet(GV("REFERENCE_BALANCE"));
   g_dayStartLevel=GlobalVariableGet(GV("DAY_START"));
   g_dailyBreached=(GlobalVariableGet(GV("DAILY_BREACHED"))>0.5);
   g_maxBreached=(GlobalVariableGet(GV("MAX_BREACHED"))>0.5);
   if(GlobalVariableCheck(GV("SINGLE_HALTED")))
      g_singleTradeHalted=(GlobalVariableGet(GV("SINGLE_HALTED"))>0.5);
   if(GlobalVariableCheck(GV("HALT_TIME")))
      g_haltTime=(datetime)GlobalVariableGet(GV("HALT_TIME"));

   return (g_referenceBalance>0.0 && g_dayStartLevel>0.0);
  }

//+------------------------------------------------------------------+
void SnapshotDayStart()
  {
   double balance=AccountInfoDouble(ACCOUNT_BALANCE);
   double equity=AccountInfoDouble(ACCOUNT_EQUITY);
   g_dayStartLevel=InpUseEquityForDay?MathMax(balance,equity):balance;
   g_dailyBreached=false;
   g_singleTradeHalted=false;
   g_lastSingleTicket=0;
   if(!g_maxBreached) g_haltTime=0;
   SaveState();
   PrintFormat("[PFRG v4] New trading day. Day-start reference %.2f",g_dayStartLevel);
  }

//+------------------------------------------------------------------+
void SetHalt(const bool halted)
  {
   if(InpHaltFlagName!="")
      GlobalVariableSet(InpHaltFlagName,halted?1.0:0.0);
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpDailyLossPct<=0.0 || InpMaxLossPct<=0.0 ||
      InpDailyLossPct>100.0 || InpMaxLossPct>100.0 ||
      InpSingleTradeLossPct<0.0 || InpSingleTradeLossPct>100.0 ||
      InpDayStartHour<0 || InpDayStartHour>23)
      return INIT_PARAMETERS_INCORRECT;

   trade.SetAsyncMode(false);
   trade.SetDeviationInPoints(30);
   g_currentDay=TradingDayAnchor();

   bool loaded=LoadState();
   if(!loaded)
     {
      g_referenceBalance=AccountInfoDouble(ACCOUNT_BALANCE);
      if(g_referenceBalance<=0.0) return INIT_FAILED;
      g_currentDay=TradingDayAnchor();
      SnapshotDayStart();
     }

   if(g_currentDay!=TradingDayAnchor())
     {
      g_currentDay=TradingDayAnchor();
      if(!g_maxBreached) SnapshotDayStart();
      else SaveState();
     }

   if(g_maxBreached || g_dailyBreached || g_singleTradeHalted)
      SetHalt(true);
   else
      SetHalt(false);

   EventSetTimer(1);
   PrintFormat("[PFRG v4] Active | Reference %.2f | Daily %.2f%% | Overall %.2f%% | Single-position %.2f%% | Close-all %s",
               g_referenceBalance,InpDailyLossPct,InpMaxLossPct,
               InpSingleTradeLossPct,InpClosePositionsOnBreach?"true":"false");
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   SaveState();
  }
void OnTick()  { MonitorRisk(); }
void OnTimer() { MonitorRisk(); }

//+------------------------------------------------------------------+
void MonitorRisk()
  {
   datetime anchor=TradingDayAnchor();
   if(anchor!=g_currentDay)
     {
      g_currentDay=anchor;
      if(!g_maxBreached)
        {
         SnapshotDayStart();
         SetHalt(false);
        }
      else SaveState();
     }

   // Never return early after a breach: keep retrying closure/deletion.
   if(g_maxBreached || g_dailyBreached)
     {
      SetHalt(true);
      RetryBreachActions();
      return;
     }

   double equity=AccountInfoDouble(ACCOUNT_EQUITY);
   double overallFloor=g_referenceBalance*(1.0-InpMaxLossPct/100.0);
   if(equity<=overallFloor)
     {
      g_maxBreached=true;
      SaveState();
      TriggerAccountBreach(StringFormat("OVERALL loss limit reached: equity %.2f <= floor %.2f",equity,overallFloor));
      return;
     }

   double dailyFloor=g_dayStartLevel*(1.0-InpDailyLossPct/100.0);
   if(equity<=dailyFloor)
     {
      g_dailyBreached=true;
      SaveState();
      TriggerAccountBreach(StringFormat("DAILY loss limit reached: equity %.2f <= floor %.2f",equity,dailyFloor));
      return;
     }

   if(g_singleTradeHalted)
     {
      SetHalt(true);
      RetryBreachActions();
      return;
     }
   CheckSingleTradeLoss();
  }

//+------------------------------------------------------------------+
void CheckSingleTradeLoss()
  {
   if(InpSingleTradeLossPct<=0.0) return;
   double limit=g_referenceBalance*InpSingleTradeLossPct/100.0;

   for(int i=PositionsTotal()-1;i>=0;i--)
     {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0) continue;
      double loss=-(PositionGetDouble(POSITION_PROFIT)+PositionGetDouble(POSITION_SWAP));
      if(loss<limit) continue;
      string symbol=PositionGetString(POSITION_SYMBOL);
      TriggerSingleTradeBreach(ticket,symbol,loss);
      return;
     }
  }

//+------------------------------------------------------------------+
void TriggerSingleTradeBreach(const ulong ticket,const string symbol,const double loss)
  {
   PrintFormat("[PFRG v4] SINGLE-POSITION loss limit reached. Ticket %I64u %s loss %.2f",
               ticket,symbol,loss);
   if(InpCloseSingleTrade)
     {
      if(!trade.PositionClose(ticket))
         PrintFormat("[PFRG v4] Close request failed for ticket %I64u. Retcode %u (%s)",
                     ticket,trade.ResultRetcode(),trade.ResultRetcodeDescription());
     }
   if(InpHaltOnSingleTradeLoss)
     {
      g_singleTradeHalted=true;
      MarkHaltTime();
      SaveState();
      SetHalt(true);
      DeleteAllPendingOrders();
      if(InpClosePositionsOnBreach)
         CloseAllPositions();
     }
  }

//+------------------------------------------------------------------+
void TriggerAccountBreach(const string reason)
  {
   MarkHaltTime();
   Print("[PFRG v4] *** ACCOUNT TRADING HALTED *** ",reason);
   SetHalt(true);
   if(InpClosePositionsOnBreach)
     {
      CloseAllPositions();
      DeleteAllPendingOrders();
     }
  }

//+------------------------------------------------------------------+
void MarkHaltTime()
  {
   if(g_haltTime==0) g_haltTime=TimeCurrent();
   SaveState();
  }

//+------------------------------------------------------------------+
// Manual trade = magic number 0 (opened by hand on PC or mobile).
// It is "new" when it was opened after the halt started.
bool IsAllowedManual(const long magic,const datetime opened)
  {
   return (InpAllowManualAfterHalt && magic==0 && g_haltTime>0 && opened>=g_haltTime);
  }

//+------------------------------------------------------------------+
void RetryBreachActions()
  {
   if(InpClosePositionsOnBreach || g_singleTradeHalted)
     {
      CloseAllPositions();      // manual trades opened after halt are skipped if allowed
      DeleteAllPendingOrders();
      return;
     }
   // Close-all is off: old positions stay, but block NEW trades unless manual is allowed
   CloseAllPositions(true);
   DeleteAllPendingOrders(true);
  }

//+------------------------------------------------------------------+
void CloseAllPositions(const bool onlyNew)
  {
   // Retry each tick/timer. Continue after individual failures and log full retcodes.
   for(int i=PositionsTotal()-1;i>=0;i--)
     {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0) continue;
      long     magic =PositionGetInteger(POSITION_MAGIC);
      datetime opened=(datetime)PositionGetInteger(POSITION_TIME);
      if(IsAllowedManual(magic,opened)) continue;
      if(onlyNew && (g_haltTime==0 || opened<g_haltTime)) continue;
      ResetLastError();
      bool sent=trade.PositionClose(ticket);
      uint rc=trade.ResultRetcode();
      if(!sent || (rc!=TRADE_RETCODE_DONE && rc!=TRADE_RETCODE_DONE_PARTIAL && rc!=TRADE_RETCODE_PLACED))
         PrintFormat("[PFRG v4] Position close not confirmed: ticket %I64u, retcode %u (%s), lastError %d",
                     ticket,rc,trade.ResultRetcodeDescription(),GetLastError());
      else
         PrintFormat("[PFRG v4] Close request accepted for ticket %I64u, retcode %u",ticket,rc);
     }
  }

//+------------------------------------------------------------------+
void DeleteAllPendingOrders(const bool onlyNew)
  {
   for(int i=OrdersTotal()-1;i>=0;i--)
     {
      ulong ticket=OrderGetTicket(i);
      if(ticket==0) continue;
      long     magic =OrderGetInteger(ORDER_MAGIC);
      datetime placed=(datetime)OrderGetInteger(ORDER_TIME_SETUP);
      if(IsAllowedManual(magic,placed)) continue;
      if(onlyNew && (g_haltTime==0 || placed<g_haltTime)) continue;
      ResetLastError();
      bool sent=trade.OrderDelete(ticket);
      uint rc=trade.ResultRetcode();
      if(!sent || rc!=TRADE_RETCODE_DONE)
         PrintFormat("[PFRG v4] Pending-order delete not confirmed: ticket %I64u, retcode %u (%s), lastError %d",
                     ticket,rc,trade.ResultRetcodeDescription(),GetLastError());
     }
  }
//+------------------------------------------------------------------+

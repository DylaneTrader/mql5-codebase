//+------------------------------------------------------------------+
//|                                        PropFirmEquityGuard.mq5   |
//|  Account-wide risk guard for prop-firm challenges & funded accts |
//|                                                                  |
//|  - Monitors daily loss and max drawdown on live EQUITY           |
//|  - Acts BEFORE the firm's limit using a configurable buffer      |
//|  - Closes all positions, deletes pending orders                  |
//|  - Blocks new trading by instantly closing anything opened       |
//|    while locked (manual, other EAs, mobile - all of it)          |
//|  - Optional profit-target lock to protect a passed challenge     |
//|  - State survives terminal restarts (global variables)           |
//+------------------------------------------------------------------+
#property copyright   "Prop Firm Equity Guard"
#property version     "1.00"
#property description "Monitors daily loss & max drawdown and closes all trades / blocks new ones before prop-firm rules are broken."
#property description "Attach to ONE chart per account. Requires Algo Trading to be enabled."

#include <Trade\Trade.mqh>

//--- enums ----------------------------------------------------------
enum ENUM_LIMIT_MODE
  {
   LIMIT_PERCENT = 0,   // Percent
   LIMIT_MONEY   = 1    // Account currency
  };

enum ENUM_PCT_BASE
  {
   PCT_OF_STARTING  = 0, // % of starting balance
   PCT_OF_DAY_START = 1  // % of day-start reference
  };

enum ENUM_DAILY_BASIS
  {
   DAILY_BASIS_BALANCE = 0, // Balance at daily reset
   DAILY_BASIS_EQUITY  = 1, // Equity at daily reset
   DAILY_BASIS_HIGHER  = 2  // Higher of balance / equity at reset
  };

enum ENUM_DD_TYPE
  {
   DD_STATIC           = 0, // Static (from starting balance)
   DD_TRAILING_EQUITY  = 1, // Trailing (equity high-water mark)
   DD_TRAILING_BALANCE = 2  // Trailing (balance high-water mark)
  };

enum ENUM_LOCK_REASON
  {
   LOCK_NONE         = 0,
   LOCK_DAILY_LOSS   = 1,
   LOCK_MAX_DD       = 2,
   LOCK_TARGET       = 3,
   LOCK_DAILY_PROFIT = 4
  };

//--- inputs ---------------------------------------------------------
input group "=== Account ==="
input double           InpStartingBalance   = 0;                  // Challenge starting balance (0 = auto-detect)

input group "=== Daily loss limit ==="
input bool             InpUseDailyLimit     = true;               // Enable daily loss guard
input ENUM_LIMIT_MODE  InpDailyMode         = LIMIT_PERCENT;      // Limit type
input double           InpDailyLimit        = 5.0;                // Daily loss limit (% or money)
input ENUM_PCT_BASE    InpDailyPctBase      = PCT_OF_STARTING;    // If %, percent of...
input ENUM_DAILY_BASIS InpDailyBasis        = DAILY_BASIS_BALANCE;// Day-start reference
input int              InpResetHour         = 0;                  // Daily reset hour (SERVER time, 0-23)
input int              InpResetMinute       = 0;                  // Daily reset minute (0-59)

input group "=== Max drawdown ==="
input bool             InpUseMaxDD          = true;               // Enable max drawdown guard
input ENUM_LIMIT_MODE  InpMaxDDMode         = LIMIT_PERCENT;      // Limit type
input double           InpMaxDD             = 10.0;               // Max drawdown (% of starting balance or money)
input ENUM_DD_TYPE     InpDDType            = DD_STATIC;          // Drawdown type
input bool             InpTrailStopAtStart  = true;               // Trailing floor stops rising at starting balance
input bool             InpMaxDDLockForever  = true;               // Max-DD lock is permanent (false = until next reset)

input group "=== Safety ==="
input double           InpSafetyBuffer      = 10.0;               // Safety buffer (% of limit) - act this early
input double           InpWarningLevel      = 70.0;               // Warn when this % of a limit is used

input group "=== Profit locks (optional) ==="
input bool             InpUseProfitTarget   = false;              // Lock when challenge profit target reached
input ENUM_LIMIT_MODE  InpTargetMode        = LIMIT_PERCENT;      // Target type
input double           InpProfitTarget      = 10.0;               // Profit target (% of starting balance or money)
input bool             InpUseDailyProfitCap = false;              // Lock for the day after a daily profit
input ENUM_LIMIT_MODE  InpDailyProfitMode   = LIMIT_PERCENT;      // Daily profit cap type
input double           InpDailyProfitCap    = 2.0;                // Daily profit cap (% of starting balance or money)

input group "=== Actions ==="
input bool             InpClosePositions    = true;               // Close all positions on breach
input bool             InpDeletePendings    = true;               // Delete all pending orders on breach
input bool             InpBlockNewTrades    = true;               // Auto-close any trade opened while locked
input int              InpSlippagePoints    = 50;                 // Max slippage for closing (points)

input group "=== Alerts ==="
input bool             InpAlertPopup        = true;               // Pop-up alert
input bool             InpAlertSound        = true;               // Sound
input bool             InpAlertPush         = false;              // Push notification (MetaQuotes ID required)

input group "=== Panel ==="
input bool             InpShowPanel         = true;               // Show on-chart dashboard
input ENUM_BASE_CORNER InpPanelCorner       = CORNER_LEFT_UPPER;  // Panel corner
input int              InpPanelX            = 10;                 // Panel X offset
input int              InpPanelY            = 25;                 // Panel Y offset
input int              InpFontSize          = 9;                  // Font size

input group "=== Advanced ==="
input int              InpTimerMs           = 250;                // Check interval (ms)
input bool             InpResetState        = false;              // Wipe saved state on attach (new challenge)

//--- globals --------------------------------------------------------
CTrade   g_trade;
string   g_prefix;              // global-variable prefix (per account)
string   g_obj = "PFG_";        // chart object prefix
string   g_ccy;

double   g_start      = 0;      // starting balance
double   g_dayBal     = 0;      // balance at daily reset
double   g_dayEq      = 0;      // equity at daily reset
long     g_dayId      = -1;     // current trading-day id
double   g_hwmEq      = 0;      // equity high-water mark
double   g_hwmBal     = 0;      // balance high-water mark

int      g_permReason = LOCK_NONE; // permanent lock
int      g_dayReason  = LOCK_NONE; // lock valid for g_dayLockId only
long     g_dayLockId  = -1;

bool     g_warnDaily  = false;
bool     g_warnMax    = false;
bool     g_stateDirty = false;
bool     g_flattenPending = false; // breach happened, account not yet confirmed flat

ulong    g_lastEnforceMs = 0;
ulong    g_lastPanelMs   = 0;
ulong    g_lastFailMsgMs = 0;

//+------------------------------------------------------------------+
//| Helpers                                                          |
//+------------------------------------------------------------------+
int ResetOffsetSec()
  {
   int h = MathMax(0, MathMin(23, InpResetHour));
   int m = MathMax(0, MathMin(59, InpResetMinute));
   return h * 3600 + m * 60;
  }

long DayIdOf(datetime t)            { return (long)((long)t - ResetOffsetSec()) / 86400; }
datetime DayStartOf(long dayId)     { return (datetime)(dayId * 86400 + ResetOffsetSec()); }
datetime ServerNow()                { return TimeTradeServer(); }

double Bal()  { return AccountInfoDouble(ACCOUNT_BALANCE); }
double Eq()   { return AccountInfoDouble(ACCOUNT_EQUITY);  }

string Money(double v) { return DoubleToString(v, 2) + " " + g_ccy; }

string GVName(string key) { return g_prefix + key; }

double GVGet(string key, double def)
  {
   string n = GVName(key);
   if(GlobalVariableCheck(n))
      return GlobalVariableGet(n);
   return def;
  }

void GVSet(string key, double v) { GlobalVariableSet(GVName(key), v); }

//+------------------------------------------------------------------+
//| Limit calculations                                               |
//+------------------------------------------------------------------+
double DayRef()
  {
   switch(InpDailyBasis)
     {
      case DAILY_BASIS_EQUITY: return g_dayEq;
      case DAILY_BASIS_HIGHER: return MathMax(g_dayBal, g_dayEq);
      default:                 return g_dayBal;
     }
  }

double DailyLimitMoney()
  {
   if(InpDailyMode == LIMIT_MONEY)
      return InpDailyLimit;
   double base = (InpDailyPctBase == PCT_OF_DAY_START) ? DayRef() : g_start;
   return base * InpDailyLimit / 100.0;
  }

double MaxDDMoney()
  {
   if(InpMaxDDMode == LIMIT_MONEY)
      return InpMaxDD;
   return g_start * InpMaxDD / 100.0;
  }

double BufferFrac() { return MathMax(0.0, MathMin(99.0, InpSafetyBuffer)) / 100.0; }

// Equity level at which the firm considers the daily rule broken
double DailyFloor()  { return DayRef() - DailyLimitMoney(); }
// Equity level at which WE act (floor + buffer)
double DailyGuard()  { return DailyFloor() + DailyLimitMoney() * BufferFrac(); }

double MaxDDFloor()
  {
   double dd = MaxDDMoney();
   if(InpDDType == DD_STATIC)
      return g_start - dd;

   double peak  = (InpDDType == DD_TRAILING_EQUITY) ? g_hwmEq : g_hwmBal;
   double fl = peak - dd;
   if(InpTrailStopAtStart)
      fl = MathMin(fl, g_start);
   return fl;
  }

double MaxDDGuard()  { return MaxDDFloor() + MaxDDMoney() * BufferFrac(); }

double TargetMoney()
  {
   if(InpTargetMode == LIMIT_MONEY) return InpProfitTarget;
   return g_start * InpProfitTarget / 100.0;
  }

double DailyProfitCapMoney()
  {
   if(InpDailyProfitMode == LIMIT_MONEY) return InpDailyProfitCap;
   return g_start * InpDailyProfitCap / 100.0;
  }

// % of a limit currently consumed (0..100+)
double UsedPct(double lossNow, double limit)
  {
   if(limit <= 0) return 0;
   return MathMax(0.0, lossNow) / limit * 100.0;
  }

//+------------------------------------------------------------------+
//| Lock state                                                       |
//+------------------------------------------------------------------+
int ActiveLock()
  {
   if(g_permReason != LOCK_NONE) return g_permReason;
   if(g_dayReason != LOCK_NONE && g_dayLockId == g_dayId) return g_dayReason;
   return LOCK_NONE;
  }

bool IsLocked() { return ActiveLock() != LOCK_NONE; }

string LockText(int reason)
  {
   switch(reason)
     {
      case LOCK_DAILY_LOSS:   return "DAILY LOSS GUARD";
      case LOCK_MAX_DD:       return "MAX DRAWDOWN GUARD";
      case LOCK_TARGET:       return "PROFIT TARGET REACHED";
      case LOCK_DAILY_PROFIT: return "DAILY PROFIT CAP";
     }
   return "NONE";
  }

bool LockIsPermanent(int reason)
  {
   if(reason == LOCK_TARGET) return true;
   if(reason == LOCK_MAX_DD) return InpMaxDDLockForever;
   return false;
  }

//+------------------------------------------------------------------+
//| Persistence                                                      |
//+------------------------------------------------------------------+
void SaveState()
  {
   GVSet("start",      g_start);
   GVSet("dayId",      (double)g_dayId);
   GVSet("dayBal",     g_dayBal);
   GVSet("dayEq",      g_dayEq);
   GVSet("hwmEq",      g_hwmEq);
   GVSet("hwmBal",     g_hwmBal);
   GVSet("permReason", g_permReason);
   GVSet("dayReason",  g_dayReason);
   GVSet("dayLockId",  (double)g_dayLockId);
   g_stateDirty = false;
  }

void WipeState()
  {
   GlobalVariablesDeleteAll(g_prefix);
  }

//+------------------------------------------------------------------+
//| Rebuild balance at the daily reset from closed-deal history.     |
//| Used when the EA starts mid-day without a saved snapshot.        |
//+------------------------------------------------------------------+
double ReconstructDayStartBalance(datetime dayStart)
  {
   double bal = Bal();
   if(!HistorySelect(dayStart, ServerNow() + 3600))
      return bal;

   double sum = 0;
   int total  = HistoryDealsTotal();
   for(int i = 0; i < total; i++)
     {
      ulong t = HistoryDealGetTicket(i);
      if(t == 0) continue;
      if((datetime)HistoryDealGetInteger(t, DEAL_TIME) < dayStart) continue;
      sum += HistoryDealGetDouble(t, DEAL_PROFIT)
           + HistoryDealGetDouble(t, DEAL_SWAP)
           + HistoryDealGetDouble(t, DEAL_COMMISSION)
           + HistoryDealGetDouble(t, DEAL_FEE);
     }
   return bal - sum;
  }

//+------------------------------------------------------------------+
//| Day rollover                                                     |
//+------------------------------------------------------------------+
void StartNewDay(long dayId, bool live)
  {
   g_dayId = dayId;
   if(live)
     {
      // We observed the reset in real time: take an exact snapshot.
      g_dayBal = Bal();
      g_dayEq  = Eq();
     }
   else
     {
      // Started mid-day with no snapshot: rebuild balance from history.
      g_dayBal = ReconstructDayStartBalance(DayStartOf(dayId));
      g_dayEq  = g_dayBal; // equity at reset can't be recovered; balance is the best estimate
     }
   g_warnDaily  = false;
   g_stateDirty = true;

   PrintFormat("[EquityGuard] New trading day. Day-start balance %.2f, equity %.2f, reference %.2f",
               g_dayBal, g_dayEq, DayRef());
  }

//+------------------------------------------------------------------+
//| Notifications                                                    |
//+------------------------------------------------------------------+
void Notify(string msg)
  {
   string full = "EquityGuard #" + IntegerToString(AccountInfoInteger(ACCOUNT_LOGIN)) + ": " + msg;
   Print(full);
   if(InpAlertPopup) Alert(full);
   if(InpAlertSound) PlaySound("alert2.wav");
   if(InpAlertPush)  SendNotification(full);
  }

void LogFailure(string what)
  {
   // Rate-limit failure logs so a closed market doesn't flood the journal
   ulong now = GetTickCount64();
   if(now - g_lastFailMsgMs < 5000) return;
   g_lastFailMsgMs = now;
   PrintFormat("[EquityGuard] FAILED to %s - retcode %u (%s). Retrying...",
               what, g_trade.ResultRetcode(), g_trade.ResultRetcodeDescription());
  }

//+------------------------------------------------------------------+
//| Close / delete everything. Returns true if account is flat.      |
//+------------------------------------------------------------------+
bool FlattenAccount()
  {
   bool clean = true;

   if(InpClosePositions || InpBlockNewTrades)
     {
      for(int i = PositionsTotal() - 1; i >= 0; i--)
        {
         ulong ticket = PositionGetTicket(i);
         if(ticket == 0) { clean = false; continue; }
         string sym = PositionGetString(POSITION_SYMBOL);
         g_trade.SetTypeFillingBySymbol(sym);
         if(!g_trade.PositionClose(ticket, (ulong)InpSlippagePoints))
           {
            clean = false;
            LogFailure(StringFormat("close position #%I64u %s", ticket, sym));
           }
         else
           {
            uint rc = g_trade.ResultRetcode();
            if(rc != TRADE_RETCODE_DONE && rc != TRADE_RETCODE_DONE_PARTIAL && rc != TRADE_RETCODE_PLACED)
              {
               clean = false;
               LogFailure(StringFormat("close position #%I64u %s", ticket, sym));
              }
           }
        }
     }

   if(InpDeletePendings || InpBlockNewTrades)
     {
      for(int i = OrdersTotal() - 1; i >= 0; i--)
        {
         ulong ticket = OrderGetTicket(i);
         if(ticket == 0) { clean = false; continue; }
         if(!g_trade.OrderDelete(ticket))
           {
            clean = false;
            LogFailure(StringFormat("delete order #%I64u", ticket));
           }
        }
     }

   return clean && PositionsTotal() == 0 && OrdersTotal() == 0;
  }

//+------------------------------------------------------------------+
//| Enforce the active lock (throttled)                              |
//+------------------------------------------------------------------+
void EnforceLock(bool force)
  {
   if(!IsLocked()) { g_flattenPending = false; return; }
   if(PositionsTotal() == 0 && OrdersTotal() == 0) { g_flattenPending = false; return; }

   // Keep retrying until the breach flatten succeeds; afterwards only police if blocking is on
   if(!InpBlockNewTrades && !g_flattenPending) return;

   ulong now = GetTickCount64();
   if(!force && now - g_lastEnforceMs < 300) return;
   g_lastEnforceMs = now;

   FlattenAccount();
  }

void TriggerLock(int reason, string detail)
  {
   if(LockIsPermanent(reason))
      g_permReason = reason;
   else
     {
      g_dayReason = reason;
      g_dayLockId = g_dayId;
     }
   g_stateDirty = true;
   SaveState();

   string scope = LockIsPermanent(reason) ? "until you reset the EA" : "until the next daily reset";
   Notify(LockText(reason) + " triggered - " + detail + ". Flattening account. Trading locked " + scope + ".");

   if(InpClosePositions || InpDeletePendings)
     {
      // First pass immediately; retries continue from the timer until flat
      g_flattenPending = true;
      g_lastEnforceMs  = GetTickCount64();
      if(FlattenAccount())
        {
         g_flattenPending = false;
         Notify("Account is flat. " + LockText(reason) + " lock active.");
        }
     }
  }

//+------------------------------------------------------------------+
//| Main guard logic                                                 |
//+------------------------------------------------------------------+
void GuardCheck()
  {
   long today = DayIdOf(ServerNow());
   if(today != g_dayId)
      StartNewDay(today, g_dayId >= 0);

   double bal = Bal();
   double eq  = Eq();
   if(bal <= 0) return; // not connected yet

   // EA loaded before the account was connected: initialise now
   if(g_start <= 0)
     {
      g_start  = (InpStartingBalance > 0) ? InpStartingBalance : bal;
      g_hwmEq  = MathMax(g_start, eq);
      g_hwmBal = MathMax(g_start, bal);
      StartNewDay(today, false);
     }

   if(eq > g_hwmEq)   { g_hwmEq  = eq;  g_stateDirty = true; }
   if(bal > g_hwmBal) { g_hwmBal = bal; g_stateDirty = true; }

   if(!IsLocked())
     {
      double dailyLoss  = DayRef() - eq;
      double ddLoss     = (MaxDDFloor() + MaxDDMoney()) - eq; // loss vs the current peak/start reference

      if(InpUseMaxDD && eq <= MaxDDGuard())
         TriggerLock(LOCK_MAX_DD, StringFormat("equity %.2f <= guard %.2f (firm floor %.2f)",
                     eq, MaxDDGuard(), MaxDDFloor()));
      else if(InpUseDailyLimit && eq <= DailyGuard())
         TriggerLock(LOCK_DAILY_LOSS, StringFormat("equity %.2f <= guard %.2f (firm floor %.2f), loss today %.2f",
                     eq, DailyGuard(), DailyFloor(), dailyLoss));
      else if(InpUseProfitTarget && TargetMoney() > 0 && eq >= g_start + TargetMoney())
         TriggerLock(LOCK_TARGET, StringFormat("equity %.2f >= target %.2f", eq, g_start + TargetMoney()));
      else if(InpUseDailyProfitCap && DailyProfitCapMoney() > 0 && eq - DayRef() >= DailyProfitCapMoney())
         TriggerLock(LOCK_DAILY_PROFIT, StringFormat("profit today %.2f >= cap %.2f", eq - DayRef(), DailyProfitCapMoney()));
      else
        {
         // early warnings
         if(InpUseDailyLimit && !g_warnDaily && UsedPct(dailyLoss, DailyLimitMoney()) >= InpWarningLevel)
           {
            g_warnDaily = true;
            Notify(StringFormat("WARNING: %.0f%% of daily loss limit used (loss %.2f of %.2f).",
                   UsedPct(dailyLoss, DailyLimitMoney()), dailyLoss, DailyLimitMoney()));
           }
         if(InpUseMaxDD && !g_warnMax && UsedPct(ddLoss, MaxDDMoney()) >= InpWarningLevel)
           {
            g_warnMax = true;
            Notify(StringFormat("WARNING: %.0f%% of max drawdown used (equity %.2f, floor %.2f).",
                   UsedPct(ddLoss, MaxDDMoney()), eq, MaxDDFloor()));
           }
         // re-arm max DD warning once we recover comfortably
         if(g_warnMax && UsedPct(ddLoss, MaxDDMoney()) < InpWarningLevel * 0.8)
            g_warnMax = false;
        }
     }

   EnforceLock(false);

   if(g_stateDirty)
      SaveState();
  }

//+------------------------------------------------------------------+
//| Panel                                                            |
//+------------------------------------------------------------------+
#define PANEL_ROWS 13

void PanelCreate()
  {
   if(!InpShowPanel) return;
   string bg = g_obj + "bg";
   if(ObjectFind(0, bg) < 0)
      ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   int lineH = (int)MathRound(InpFontSize * 1.9);
   ObjectSetInteger(0, bg, OBJPROP_CORNER,       InpPanelCorner);
   ObjectSetInteger(0, bg, OBJPROP_XDISTANCE,    InpPanelX);
   ObjectSetInteger(0, bg, OBJPROP_YDISTANCE,    InpPanelY);
   ObjectSetInteger(0, bg, OBJPROP_XSIZE,        InpFontSize * 36);
   ObjectSetInteger(0, bg, OBJPROP_YSIZE,        PANEL_ROWS * lineH + 12);
   ObjectSetInteger(0, bg, OBJPROP_BGCOLOR,      C'20,24,32');
   ObjectSetInteger(0, bg, OBJPROP_BORDER_TYPE,  BORDER_FLAT);
   ObjectSetInteger(0, bg, OBJPROP_COLOR,        C'60,70,90');
   ObjectSetInteger(0, bg, OBJPROP_BACK,         false);
   ObjectSetInteger(0, bg, OBJPROP_SELECTABLE,   false);
   ObjectSetInteger(0, bg, OBJPROP_HIDDEN,       true);

   bool right  = (InpPanelCorner == CORNER_RIGHT_UPPER || InpPanelCorner == CORNER_RIGHT_LOWER);
   bool bottom = (InpPanelCorner == CORNER_LEFT_LOWER  || InpPanelCorner == CORNER_RIGHT_LOWER);
   if(right)  ObjectSetInteger(0, bg, OBJPROP_XDISTANCE, InpPanelX + InpFontSize * 36);
   if(bottom) ObjectSetInteger(0, bg, OBJPROP_YDISTANCE, InpPanelY + PANEL_ROWS * lineH + 12);

   for(int i = 0; i < PANEL_ROWS; i++)
     {
      string n = g_obj + "r" + IntegerToString(i);
      if(ObjectFind(0, n) < 0)
         ObjectCreate(0, n, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, n, OBJPROP_CORNER,     InpPanelCorner);
      ObjectSetInteger(0, n, OBJPROP_ANCHOR,     right ? (bottom ? ANCHOR_RIGHT_LOWER : ANCHOR_RIGHT_UPPER)
                                                       : (bottom ? ANCHOR_LEFT_LOWER  : ANCHOR_LEFT_UPPER));
      ObjectSetInteger(0, n, OBJPROP_XDISTANCE,  InpPanelX + 8);
      int y = bottom ? InpPanelY + 6 + (PANEL_ROWS - 1 - i) * lineH : InpPanelY + 6 + i * lineH;
      ObjectSetInteger(0, n, OBJPROP_YDISTANCE,  y);
      ObjectSetInteger(0, n, OBJPROP_FONTSIZE,   InpFontSize);
      ObjectSetString (0, n, OBJPROP_FONT,       "Consolas");
      ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, n, OBJPROP_HIDDEN,     true);
      ObjectSetString (0, n, OBJPROP_TEXT,       " ");
     }
  }

void PanelRow(int i, string text, color clr)
  {
   string n = g_obj + "r" + IntegerToString(i);
   ObjectSetString (0, n, OBJPROP_TEXT,  text);
   ObjectSetInteger(0, n, OBJPROP_COLOR, clr);
  }

color UsageColor(double pct)
  {
   if(pct >= InpWarningLevel)        return clrTomato;
   if(pct >= InpWarningLevel * 0.6)  return clrOrange;
   return clrMediumSeaGreen;
  }

string Bar(double pct)
  {
   int filled = (int)MathRound(MathMin(100.0, MathMax(0.0, pct)) / 5.0);
   string s = "";
   for(int i = 0; i < 20; i++) s += (i < filled ? "#" : ".");
   return "[" + s + "]";
  }

void PanelUpdate()
  {
   if(!InpShowPanel) return;
   ulong now = GetTickCount64();
   if(now - g_lastPanelMs < 400) return;
   g_lastPanelMs = now;

   double eq  = Eq();
   double bal = Bal();
   int    r   = 0;
   color  txt = clrGainsboro;
   color  dim = clrSlateGray;

   PanelRow(r++, "PROP FIRM EQUITY GUARD", clrWhite);

   int lock = ActiveLock();
   bool algoOk = TerminalInfoInteger(TERMINAL_TRADE_ALLOWED) && MQLInfoInteger(MQL_TRADE_ALLOWED);
   if(!algoOk)
      PanelRow(r++, "!! ALGO TRADING OFF - CANNOT CLOSE !!", clrRed);
   else if(lock != LOCK_NONE)
      PanelRow(r++, "LOCKED: " + LockText(lock), lock == LOCK_TARGET ? clrDeepSkyBlue : clrRed);
   else
      PanelRow(r++, "STATUS: ACTIVE - trading allowed", clrMediumSeaGreen);

   PanelRow(r++, StringFormat("Balance %s  Equity %s", DoubleToString(bal, 2), DoubleToString(eq, 2)), txt);
   PanelRow(r++, StringFormat("Start   %s  Day ref %s", DoubleToString(g_start, 2), DoubleToString(DayRef(), 2)), dim);

   // Daily
   if(InpUseDailyLimit)
     {
      double loss = DayRef() - eq;
      double pct  = UsedPct(loss, DailyLimitMoney());
      PanelRow(r++, StringFormat("Daily  %s %5.1f%%", Bar(pct), pct), UsageColor(pct));
      PanelRow(r++, StringFormat("  loss %.2f / %.2f  room %.2f", MathMax(0.0, loss), DailyLimitMoney(),
                                 eq - DailyGuard()), txt);
      PanelRow(r++, StringFormat("  guard@ %.2f  firm floor %.2f", DailyGuard(), DailyFloor()), dim);
     }
   else
     {
      PanelRow(r++, "Daily  guard disabled", dim);
      PanelRow(r++, " ", dim);
      PanelRow(r++, " ", dim);
     }

   // Max DD
   if(InpUseMaxDD)
     {
      double ref  = MaxDDFloor() + MaxDDMoney();
      double loss = ref - eq;
      double pct  = UsedPct(loss, MaxDDMoney());
      PanelRow(r++, StringFormat("MaxDD  %s %5.1f%%", Bar(pct), pct), UsageColor(pct));
      PanelRow(r++, StringFormat("  room %.2f  (%s)", eq - MaxDDGuard(),
                                 InpDDType == DD_STATIC ? "static" : "trailing"), txt);
      PanelRow(r++, StringFormat("  guard@ %.2f  firm floor %.2f", MaxDDGuard(), MaxDDFloor()), dim);
     }
   else
     {
      PanelRow(r++, "MaxDD  guard disabled", dim);
      PanelRow(r++, " ", dim);
      PanelRow(r++, " ", dim);
     }

   // Target
   if(InpUseProfitTarget && TargetMoney() > 0)
     {
      double prog = (eq - g_start) / TargetMoney() * 100.0;
      PanelRow(r++, StringFormat("Target %s %5.1f%%", Bar(prog), prog), clrDeepSkyBlue);
     }
   else
      PanelRow(r++, StringFormat("P/L today %.2f  total %.2f", eq - DayRef(), eq - g_start), txt);

   // Reset countdown
   long secs = (long)DayStartOf(g_dayId + 1) - (long)ServerNow();
   if(secs < 0) secs = 0;
   PanelRow(r++, StringFormat("Daily reset in %02d:%02d:%02d (server %02d:%02d)",
                              (int)(secs / 3600), (int)((secs % 3600) / 60), (int)(secs % 60),
                              MathMax(0, MathMin(23, InpResetHour)), MathMax(0, MathMin(59, InpResetMinute))), dim);

   while(r < PANEL_ROWS) PanelRow(r++, " ", dim);
   ChartRedraw(0);
  }

void PanelDelete()
  {
   ObjectsDeleteAll(0, g_obj);
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Input validation                                                 |
//+------------------------------------------------------------------+
bool ValidateInputs()
  {
   if(InpUseDailyLimit && InpDailyLimit <= 0) { Print("[EquityGuard] Daily loss limit must be > 0"); return false; }
   if(InpUseMaxDD && InpMaxDD <= 0)           { Print("[EquityGuard] Max drawdown must be > 0");    return false; }
   if(InpSafetyBuffer < 0 || InpSafetyBuffer >= 100) { Print("[EquityGuard] Safety buffer must be 0-99"); return false; }
   if(InpTimerMs < 50)                        { Print("[EquityGuard] Timer must be >= 50 ms");       return false; }
   return true;
  }

//+------------------------------------------------------------------+
//| Expert initialization                                            |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(!ValidateInputs())
      return INIT_PARAMETERS_INCORRECT;

   g_ccy    = AccountInfoString(ACCOUNT_CURRENCY);
   g_prefix = "PFG." + IntegerToString(AccountInfoInteger(ACCOUNT_LOGIN)) + ".";

   if(InpResetState)
     {
      WipeState();
      Print("[EquityGuard] Saved state wiped (new challenge). Set 'Wipe saved state' back to false.");
     }

   g_trade.SetExpertMagicNumber(0);
   g_trade.SetDeviationInPoints((ulong)InpSlippagePoints);
   g_trade.SetAsyncMode(false);
   g_trade.LogLevel(LOG_LEVEL_ERRORS);

   // Starting balance: explicit input > saved > current balance
   if(InpStartingBalance > 0)
      g_start = InpStartingBalance;
   else
      g_start = GVGet("start", Bal());

   g_hwmEq      = MathMax(GVGet("hwmEq",  g_start), MathMax(g_start, Eq()));
   g_hwmBal     = MathMax(GVGet("hwmBal", g_start), MathMax(g_start, Bal()));
   g_permReason = (int)GVGet("permReason", LOCK_NONE);
   g_dayReason  = (int)GVGet("dayReason",  LOCK_NONE);
   g_dayLockId  = (long)GVGet("dayLockId", -1);

   // A saved permanent max-DD lock no longer applies if user switched it to daily
   if(g_permReason == LOCK_MAX_DD && !InpMaxDDLockForever)
      g_permReason = LOCK_NONE;

   long today   = DayIdOf(ServerNow());
   long savedId = (long)GVGet("dayId", -1);
   if(savedId == today)
     {
      g_dayId  = today;
      g_dayBal = GVGet("dayBal", Bal());
      g_dayEq  = GVGet("dayEq",  g_dayBal);
     }
   else
      StartNewDay(today, false);

   SaveState();

   PrintFormat("[EquityGuard] Started. Account %I64d, start %.2f, daily limit %.2f, max DD %.2f (%s), buffer %.1f%%",
               AccountInfoInteger(ACCOUNT_LOGIN), g_start, DailyLimitMoney(), MaxDDMoney(),
               InpDDType == DD_STATIC ? "static" : "trailing", InpSafetyBuffer);

   if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED) || !MQLInfoInteger(MQL_TRADE_ALLOWED))
      Notify("Algo Trading is DISABLED - the guard can monitor but CANNOT close trades. Enable it now.");

   if(IsLocked())
     {
      g_flattenPending = (InpClosePositions || InpDeletePendings);
      Notify("Resuming with active lock: " + LockText(ActiveLock()));
     }

   PanelCreate();
   EventSetMillisecondTimer(InpTimerMs);
   GuardCheck();
   PanelUpdate();
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   SaveState();
   GlobalVariablesFlush();
   PanelDelete();
  }

//+------------------------------------------------------------------+
void OnTimer()
  {
   GuardCheck();
   PanelUpdate();
  }

//+------------------------------------------------------------------+
void OnTick()
  {
   GuardCheck();
   PanelUpdate();
  }

//+------------------------------------------------------------------+
//| React instantly to any trade activity on the account             |
//+------------------------------------------------------------------+
void OnTradeTransaction(const MqlTradeTransaction &trans,
                        const MqlTradeRequest &request,
                        const MqlTradeResult &result)
  {
   if(trans.type == TRADE_TRANSACTION_DEAL_ADD ||
      trans.type == TRADE_TRANSACTION_ORDER_ADD ||
      trans.type == TRADE_TRANSACTION_POSITION)
     {
      GuardCheck();
      if(IsLocked() && InpBlockNewTrades)
        {
         // Something was opened/placed while locked: kill it immediately
         if(PositionsTotal() > 0 || OrdersTotal() > 0)
           {
            static ulong lastBlockMsg = 0;
            if(GetTickCount64() - lastBlockMsg > 10000)
              {
               lastBlockMsg = GetTickCount64();
               Print("[EquityGuard] Trade activity while locked (" + LockText(ActiveLock()) + ") - closing.");
              }
            EnforceLock(true);
           }
        }
     }
  }
//+------------------------------------------------------------------+

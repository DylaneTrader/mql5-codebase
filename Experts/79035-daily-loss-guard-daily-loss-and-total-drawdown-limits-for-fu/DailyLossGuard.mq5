//+------------------------------------------------------------------+
//|                                              DailyLossGuard.mq5  |
//|  Account protection utility for prop-firm / funded accounts.     |
//|  Watches the account equity against a maximum daily loss and a   |
//|  maximum total drawdown. When a limit is touched it closes every |
//|  position, deletes every pending order and keeps the account     |
//|  locked until the next trading day (anything opened meanwhile    |
//|  is closed again). Optional early warning, on-chart panel,       |
//|  magic / symbol filter and a configurable day reset time.        |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Connect Funded - Jefry Rodriguez"
#property version   "1.00"
#property description "Daily Loss Guard: closes all positions and deletes pending orders when the daily loss or the total drawdown limit is reached, then keeps the account locked until the next day."
#property description "Limits in % or in money, daily base = balance or equity at the start of the day, early warning (Alert / push), small on-chart panel, magic / symbol filter, state kept across terminal restarts."
#property description "No DLL, no WebRequest. It only closes trades and deletes orders; it never opens anything (except in the optional Strategy Tester demo mode)."

#include <Trade\Trade.mqh>

enum ENUM_DLG_LIMIT_MODE
  {
   DLG_LIMIT_PERCENT = 0,   // Percent
   DLG_LIMIT_AMOUNT  = 1    // Amount (account currency)
  };

enum ENUM_DLG_DAY_BASE
  {
   DLG_BASE_BALANCE = 0,    // Balance at the start of the day
   DLG_BASE_EQUITY  = 1     // Equity at the start of the day
  };

enum ENUM_DLG_DD_TYPE
  {
   DLG_DD_STATIC   = 0,     // Static: from a fixed reference balance
   DLG_DD_TRAILING = 1      // Trailing: from the highest equity reached
  };

//--- Daily loss
input group "Daily loss limit"
input bool                InpDailyOn    = true;                 // Enable daily loss limit
input ENUM_DLG_LIMIT_MODE InpDailyMode  = DLG_LIMIT_PERCENT;    // Limit expressed as
input double              InpDailyValue = 5.0;                  // Limit value (% or money)
input ENUM_DLG_DAY_BASE   InpDayBase    = DLG_BASE_BALANCE;     // Daily loss measured from

//--- Total drawdown
input group "Total drawdown limit"
input bool                InpTotalOn    = true;                 // Enable total drawdown limit
input ENUM_DLG_LIMIT_MODE InpTotalMode  = DLG_LIMIT_PERCENT;    // Limit expressed as
input double              InpTotalValue = 10.0;                 // Limit value (% or money)
input ENUM_DLG_DD_TYPE    InpTotalType  = DLG_DD_STATIC;        // Drawdown type
input double              InpTotalRef   = 0.0;                  // Static reference balance (0 = balance at first run)

//--- Day reset
input group "Trading day (broker server time)"
input int                 InpResetHour   = 0;                   // Day reset hour (0-23)
input int                 InpResetMinute = 0;                   // Day reset minute (0-59)

//--- Warning
input group "Early warning"
input double              InpWarnPct    = 80.0;                 // Warn at this % of a limit (0 = off)
input bool                InpWarnAlert  = true;                 // Show Alert window
input bool                InpWarnPush   = false;                // Send push notification

//--- Filter
input group "Filter (what gets closed)"
input string              InpMagics     = "";                   // Magic numbers, comma separated (empty = all)
input string              InpSymbols    = "";                   // Symbols, comma separated (empty = all)

//--- Closing
input group "Closing"
input int                 InpRetries    = 5;                    // Close attempts per pass
input int                 InpRetryMs    = 300;                  // Pause between attempts (ms)
input int                 InpDeviation  = 50;                   // Max slippage (points)

//--- Panel
input group "Panel"
input bool                InpPanel      = true;                 // Show panel
input ENUM_BASE_CORNER    InpCorner     = CORNER_LEFT_UPPER;    // Panel corner
input int                 InpX          = 10;                   // X offset (pixels)
input int                 InpY          = 30;                   // Y offset (pixels)
input int                 InpFontSize   = 9;                    // Font size
input bool                InpDark       = false;                // Dark theme (off = light panel)

//--- State
input group "State"
input bool                InpResetState = false;                // Forget the saved state at start

//--- Tester demo
input group "Strategy Tester demo (ignored outside the tester)"
input bool                InpDemo       = false;                // Open random trades to try the guard
input double              InpDemoLots   = 1.0;                  // Demo lot size
input int                 InpDemoBars   = 3;                    // Open a demo trade every N bars
input int                 InpDemoStop   = 300;                  // Demo stop loss / take profit (points)
input ulong               InpDemoMagic  = 777;                  // Demo magic number

const string PFX = "DLG_";

//--- state (persisted in terminal global variables)
datetime g_dayStart   = 0;      // start of the current trading day
double   g_dayBase    = 0.0;    // balance or equity at the start of the day
bool     g_baseEst    = false;  // base was estimated from history (started mid-day)
bool     g_blocked    = false;
datetime g_blockUntil = 0;
int      g_reason     = 0;      // 1 = daily loss, 2 = total drawdown
double   g_peak       = 0.0;    // highest equity (trailing drawdown)
double   g_ref        = 0.0;    // static reference balance
bool     g_warnDay    = false;
bool     g_warnTot    = false;

//--- runtime
string   g_gv;                  // global variable prefix
bool     g_dirty      = false;
datetime g_lastSave   = 0;
datetime g_lastClose  = 0;
datetime g_lastLog    = 0;
int      g_nClosed    = 0;      // done by the current pass
int      g_nDeleted   = 0;
int      g_left       = 0;      // items still to close after the last pass
bool     g_noTrade    = false;
bool     g_noTradeSeen = false;
ulong    g_magics[];
string   g_syms[];
CTrade   g_trade;
CTrade   g_demo;
datetime g_demoBar    = 0;
int      g_demoCount  = 0;
ulong    g_seed       = 20261029;

// figures for the panel
double   g_eq = 0.0, g_dayLoss = 0.0, g_dayLimit = 0.0, g_totLoss = 0.0, g_totLimit = 0.0;

//+------------------------------------------------------------------+
//| Helpers                                                          |
//+------------------------------------------------------------------+
datetime ServerNow()
  {
   datetime t = TimeTradeServer();
   if(t == 0)
      t = TimeCurrent();
   return(t);
  }

datetime DayStartOf(const datetime t)
  {
   long off = (long)InpResetHour * 3600 + (long)InpResetMinute * 60;
   long s = (long)t - off;
   if(s < 0)
      return((datetime)0);
   return((datetime)(s / 86400 * 86400 + off));
  }

string Trim(string s)
  {
   StringTrimLeft(s);
   StringTrimRight(s);
   return(s);
  }

void ParseFilters()
  {
   ArrayResize(g_magics, 0);
   ArrayResize(g_syms, 0);
   string parts[];
   int n = StringSplit(InpMagics, ',', parts);
   for(int i = 0; i < n; i++)
     {
      string p = Trim(parts[i]);
      if(p == "")
         continue;
      int k = ArraySize(g_magics);
      ArrayResize(g_magics, k + 1);
      g_magics[k] = (ulong)StringToInteger(p);
     }
   n = StringSplit(InpSymbols, ',', parts);
   for(int i = 0; i < n; i++)
     {
      string p = Trim(parts[i]);
      if(p == "")
         continue;
      int k = ArraySize(g_syms);
      ArrayResize(g_syms, k + 1);
      g_syms[k] = p;
     }
  }

bool Matches(const string sym, const ulong magic)
  {
   if(ArraySize(g_magics) > 0)
     {
      bool ok = false;
      for(int i = 0; i < ArraySize(g_magics); i++)
         if(g_magics[i] == magic)
           {
            ok = true;
            break;
           }
      if(!ok)
         return(false);
     }
   if(ArraySize(g_syms) > 0)
     {
      bool ok = false;
      for(int i = 0; i < ArraySize(g_syms); i++)
         if(StringCompare(g_syms[i], sym, false) == 0)
           {
            ok = true;
            break;
           }
      if(!ok)
         return(false);
     }
   return(true);
  }

string Money(const double v)
  {
   return(StringFormat("%.2f", v));
  }

string SignedMoney(const double v)
  {
   if(MathAbs(v) < 0.005)
      return("0.00");
   return(StringFormat("%s%.2f", v > 0 ? "+" : "-", MathAbs(v)));
  }

string TimeText(const datetime t)
  {
   return(TimeToString(t, TIME_DATE | TIME_MINUTES));
  }

void Notify(const string msg, const bool push)
  {
   Print(msg);
   if(InpWarnAlert)
      Alert(msg);
   if(push && InpWarnPush && TerminalInfoInteger(TERMINAL_NOTIFICATIONS_ENABLED))
      SendNotification(msg);
  }

//+------------------------------------------------------------------+
//| Persistent state                                                 |
//+------------------------------------------------------------------+
string GV(const string name)
  {
   return(g_gv + name);
  }

void SaveState()
  {
   GlobalVariableSet(GV("day"), (double)(long)g_dayStart);
   GlobalVariableSet(GV("base"), g_dayBase);
   GlobalVariableSet(GV("est"), g_baseEst ? 1.0 : 0.0);
   GlobalVariableSet(GV("blk"), g_blocked ? 1.0 : 0.0);
   GlobalVariableSet(GV("until"), (double)(long)g_blockUntil);
   GlobalVariableSet(GV("why"), (double)g_reason);
   GlobalVariableSet(GV("peak"), g_peak);
   GlobalVariableSet(GV("ref"), g_ref);
   GlobalVariableSet(GV("wd"), g_warnDay ? 1.0 : 0.0);
   GlobalVariableSet(GV("wt"), g_warnTot ? 1.0 : 0.0);
   g_dirty = false;
   g_lastSave = TimeCurrent();
  }

bool LoadState()
  {
   if(!GlobalVariableCheck(GV("day")))
      return(false);
   g_dayStart   = (datetime)(long)GlobalVariableGet(GV("day"));
   g_dayBase    = GlobalVariableGet(GV("base"));
   g_baseEst    = GlobalVariableGet(GV("est")) > 0.5;
   g_blocked    = GlobalVariableGet(GV("blk")) > 0.5;
   g_blockUntil = (datetime)(long)GlobalVariableGet(GV("until"));
   g_reason     = (int)GlobalVariableGet(GV("why"));
   g_peak       = GlobalVariableGet(GV("peak"));
   g_ref        = GlobalVariableGet(GV("ref"));
   g_warnDay    = GlobalVariableGet(GV("wd")) > 0.5;
   g_warnTot    = GlobalVariableGet(GV("wt")) > 0.5;
   return(true);
  }

void ClearState()
  {
   string names[] = {"day", "base", "est", "blk", "until", "why", "peak", "ref", "wd", "wt"};
   for(int i = 0; i < ArraySize(names); i++)
      GlobalVariableDel(GV(names[i]));
  }

//+------------------------------------------------------------------+
//| Day handling                                                     |
//+------------------------------------------------------------------+
// Balance at the start of the day, rebuilt from the deals since then
double BalanceAtDayStart(const datetime ds, const datetime now)
  {
   double bal = AccountInfoDouble(ACCOUNT_BALANCE);
   if(!HistorySelect(ds, now + 86400))
      return(bal);
   double sum = 0.0;
   int n = HistoryDealsTotal();
   for(int i = 0; i < n; i++)
     {
      ulong tk = HistoryDealGetTicket(i);
      if(tk == 0)
         continue;
      long type = HistoryDealGetInteger(tk, DEAL_TYPE);
      if(type != DEAL_TYPE_BUY && type != DEAL_TYPE_SELL)
         continue;                     // deposits / withdrawals / credit are not trading results
      sum += HistoryDealGetDouble(tk, DEAL_PROFIT) + HistoryDealGetDouble(tk, DEAL_SWAP)
             + HistoryDealGetDouble(tk, DEAL_COMMISSION) + HistoryDealGetDouble(tk, DEAL_FEE);
     }
   double b = bal - sum;
   return(b > 0.0 ? b : bal);
  }

void UpdateDay(const datetime now)
  {
   datetime ds = DayStartOf(now);
   if(ds == g_dayStart)
      return;
   bool first = (g_dayStart == 0);
   g_dayStart = ds;
   g_warnDay = false;
   if(g_blocked && g_blockUntil <= now)
     {
      g_blocked = false;
      g_reason = 0;
      Print("Daily Loss Guard: new trading day, lock released.");
     }
   if(first)
     {
      g_dayBase = BalanceAtDayStart(ds, now);
      g_baseEst = (InpDayBase == DLG_BASE_EQUITY);
     }
   else
     {
      g_dayBase = (InpDayBase == DLG_BASE_EQUITY) ? AccountInfoDouble(ACCOUNT_EQUITY)
                  : AccountInfoDouble(ACCOUNT_BALANCE);
      g_baseEst = false;
     }
   PrintFormat("Daily Loss Guard: trading day %s, base %s = %.2f",
               TimeText(ds), InpDayBase == DLG_BASE_EQUITY ? "equity" : "balance", g_dayBase);
   g_dirty = true;
  }

//+------------------------------------------------------------------+
//| Closing                                                          |
//+------------------------------------------------------------------+
int CountMatching()
  {
   int c = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong tk = PositionGetTicket(i);
      if(tk == 0)
         continue;
      if(Matches(PositionGetString(POSITION_SYMBOL), (ulong)PositionGetInteger(POSITION_MAGIC)))
         c++;
     }
   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      ulong tk = OrderGetTicket(i);
      if(tk == 0)
         continue;
      if(Matches(OrderGetString(ORDER_SYMBOL), (ulong)OrderGetInteger(ORDER_MAGIC)))
         c++;
     }
   return(c);
  }

void LogThrottled(const string msg)
  {
   if(g_lastLog == 0 || TimeCurrent() - g_lastLog >= 10)
     {
      Print(msg);
      g_lastLog = TimeCurrent();
     }
  }

// One pass: close every matching position, delete every matching order
void ClosePass()
  {
   ulong pos[], ord[];
   ArrayResize(pos, 0);
   ArrayResize(ord, 0);
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong tk = PositionGetTicket(i);
      if(tk == 0)
         continue;
      if(!Matches(PositionGetString(POSITION_SYMBOL), (ulong)PositionGetInteger(POSITION_MAGIC)))
         continue;
      int k = ArraySize(pos);
      ArrayResize(pos, k + 1);
      pos[k] = tk;
     }
   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      ulong tk = OrderGetTicket(i);
      if(tk == 0)
         continue;
      if(!Matches(OrderGetString(ORDER_SYMBOL), (ulong)OrderGetInteger(ORDER_MAGIC)))
         continue;
      int k = ArraySize(ord);
      ArrayResize(ord, k + 1);
      ord[k] = tk;
     }
   g_trade.SetDeviationInPoints(InpDeviation);
   for(int i = 0; i < ArraySize(ord); i++)
     {
      if(g_trade.OrderDelete(ord[i]))
         g_nDeleted++;
      else
         LogThrottled(StringFormat("Daily Loss Guard: cannot delete order #%I64u (retcode %u)", ord[i], g_trade.ResultRetcode()));
     }
   for(int i = 0; i < ArraySize(pos); i++)
     {
      if(!PositionSelectByTicket(pos[i]))
         continue;
      string sym = PositionGetString(POSITION_SYMBOL);
      g_trade.SetTypeFillingBySymbol(sym);
      if(g_trade.PositionClose(pos[i], (ulong)InpDeviation))
         g_nClosed++;
      else
         LogThrottled(StringFormat("Daily Loss Guard: cannot close #%I64u %s (retcode %u)", pos[i], sym, g_trade.ResultRetcode()));
     }
  }

// mode 0 = at most once per second, 1 = one pass now, 2 = pass with retries
void Enforce(const int mode)
  {
   if(CountMatching() == 0)
     {
      g_left = 0;
      return;
     }
   if(mode == 0 && g_lastClose != 0 && TimeCurrent() - g_lastClose < 1)
      return;
   int attempts = (mode == 2) ? MathMax(1, InpRetries) : 1;
   g_nClosed = 0;
   g_nDeleted = 0;
   for(int a = 0; a < attempts; a++)
     {
      ClosePass();
      g_left = CountMatching();
      if(g_left == 0)
         break;
      if(a < attempts - 1)
         Sleep(MathMax(0, InpRetryMs));
     }
   g_lastClose = TimeCurrent();
   if(g_nClosed + g_nDeleted > 0)
      PrintFormat("Daily Loss Guard: closed %d position(s), deleted %d order(s)%s.", g_nClosed, g_nDeleted,
                  g_left > 0 ? StringFormat(", %d item(s) left", g_left) : "");
   else
      if(g_left > 0)
         LogThrottled(StringFormat("Daily Loss Guard: %d item(s) still open, will retry.", g_left));
  }

//+------------------------------------------------------------------+
//| Limits                                                           |
//+------------------------------------------------------------------+
void Trigger(const int reason, const double loss, const double limit)
  {
   g_blocked = true;
   g_reason = reason;
   g_blockUntil = DayStartOf(ServerNow()) + 86400;
   string what = (reason == 1) ? "daily loss limit" : "total drawdown limit";
   string msg = StringFormat("Daily Loss Guard: %s reached (loss %s, limit %s %s). Closing everything; locked until %s.",
                             what, Money(loss), Money(limit), AccountInfoString(ACCOUNT_CURRENCY), TimeText(g_blockUntil));
   Notify(msg, true);
   SaveState();
   Enforce(2);
  }

void CheckWarning(const bool daily, const double loss, const double limit)
  {
   if(InpWarnPct <= 0.0 || limit <= 0.0)
      return;
   double pct = loss / limit * 100.0;
   bool flag = daily ? g_warnDay : g_warnTot;
   if(pct >= InpWarnPct)
     {
      if(!flag)
        {
         if(daily)
            g_warnDay = true;
         else
            g_warnTot = true;
         g_dirty = true;
         Notify(StringFormat("Daily Loss Guard: %s at %.0f%% of the limit (loss %s of %s %s).",
                             daily ? "daily loss" : "total drawdown", pct, Money(loss), Money(limit),
                             AccountInfoString(ACCOUNT_CURRENCY)), true);
        }
     }
   else
      if(!daily && flag && pct < InpWarnPct * 0.9)
        {
         g_warnTot = false;   // re-arm with 10% hysteresis; the daily flag resets at day change
         g_dirty = true;
        }
  }

void Evaluate()
  {
   datetime now = ServerNow();
   UpdateDay(now);

   g_eq = AccountInfoDouble(ACCOUNT_EQUITY);
   if(g_eq > g_peak)
     {
      g_peak = g_eq;
      g_dirty = true;
     }
   if(InpTotalRef > 0.0)
      g_ref = InpTotalRef;
   else
      if(g_ref <= 0.0)
        {
         g_ref = AccountInfoDouble(ACCOUNT_BALANCE);
         g_dirty = true;
        }

   g_dayLoss = g_dayBase - g_eq;
   g_dayLimit = InpDailyOn ? (InpDailyMode == DLG_LIMIT_PERCENT ? g_dayBase * InpDailyValue / 100.0 : InpDailyValue) : 0.0;
   double ref = (InpTotalType == DLG_DD_TRAILING) ? g_peak : g_ref;
   g_totLoss = ref - g_eq;
   g_totLimit = InpTotalOn ? (InpTotalMode == DLG_LIMIT_PERCENT ? ref * InpTotalValue / 100.0 : InpTotalValue) : 0.0;

   //--- trading allowed? (closing needs AutoTrading on)
   g_noTrade = !(TerminalInfoInteger(TERMINAL_TRADE_ALLOWED) && MQLInfoInteger(MQL_TRADE_ALLOWED));
   if(g_noTrade && !g_noTradeSeen)
     {
      g_noTradeSeen = true;
      Notify("Daily Loss Guard: AutoTrading is OFF, the guard cannot close trades until it is enabled.", true);
     }
   if(!g_noTrade)
      g_noTradeSeen = false;

   if(!g_blocked)
     {
      if(InpDailyOn && g_dayLimit > 0.0 && g_dayLoss >= g_dayLimit)
         Trigger(1, g_dayLoss, g_dayLimit);
      else
         if(InpTotalOn && g_totLimit > 0.0 && g_totLoss >= g_totLimit)
            Trigger(2, g_totLoss, g_totLimit);
     }
   if(!g_blocked)
     {
      if(InpDailyOn)
         CheckWarning(true, g_dayLoss, g_dayLimit);
      if(InpTotalOn)
         CheckWarning(false, g_totLoss, g_totLimit);
     }
   else
      Enforce(0);

   if(g_dirty || TimeCurrent() - g_lastSave > 30)
      SaveState();
  }

//+------------------------------------------------------------------+
//| Panel                                                            |
//+------------------------------------------------------------------+
void Cell(const string id, const string text, const color clr, const int cx, const int ry,
          const int panelW, const int panelH)
  {
   string name = PFX + id;
   bool right = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER);
   bool lower = (InpCorner == CORNER_LEFT_LOWER || InpCorner == CORNER_RIGHT_LOWER);
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, name, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpFontSize);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, right ? InpX + panelW - cx : InpX + cx);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, lower ? InpY + panelH - ry : InpY + ry);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
  }

string PadR(string s, const int w)
  {
   while(StringLen(s) < w)
      s += " ";
   return(s);
  }

void DrawPanel()
  {
   color cBack   = InpDark ? C'28,30,36'    : C'246,247,249';
   color cBorder = InpDark ? C'90,94,104'   : C'160,165,175';
   color cText   = InpDark ? C'225,228,235' : C'30,32,38';
   color cMute   = InpDark ? C'150,155,165' : C'105,110,120';
   color cOk     = InpDark ? C'80,220,120'  : C'0,130,50';
   color cWarn   = InpDark ? C'255,190,60'  : C'190,110,0';
   color cBad    = InpDark ? C'255,95,95'   : C'200,30,30';

   string cur = AccountInfoString(ACCOUNT_CURRENCY);
   //--- status line
   string status;
   color  sc;
   double dPct = (InpDailyOn && g_dayLimit > 0.0) ? g_dayLoss / g_dayLimit * 100.0 : 0.0;
   double tPct = (InpTotalOn && g_totLimit > 0.0) ? g_totLoss / g_totLimit * 100.0 : 0.0;
   double worst = MathMax(dPct, tPct);
   if(g_blocked)
     {
      status = StringFormat("BLOCKED (%s) until %s", g_reason == 1 ? "daily" : "total DD", TimeText(g_blockUntil));
      sc = cBad;
     }
   else
      if(InpWarnPct > 0.0 && worst >= InpWarnPct)
        {
         status = StringFormat("WARNING %.0f%% of a limit used", worst);
         sc = cWarn;
        }
      else
        {
         status = "ACTIVE - watching equity";
         sc = cOk;
        }

   string l1 = "Daily Loss Guard  (" + cur + ")";
   string l2 = "Status      : " + status;
   string l3, l4, l5, l6 = "";
   double dayPL = -g_dayLoss;
   l3 = StringFormat("Day P/L     : %s (%s%.2f%%)", SignedMoney(dayPL), dayPL >= 0 ? "+" : "-",
                     g_dayBase > 0.0 ? MathAbs(dayPL) / g_dayBase * 100.0 : 0.0);
   if(InpDailyOn)
      l4 = StringFormat("Daily limit : %s   left %s%s", Money(g_dayLimit), Money(MathMax(0.0, g_dayLimit - g_dayLoss)),
                        g_baseEst ? " (est.)" : "");
   else
      l4 = "Daily limit : off";
   if(InpTotalOn)
      l5 = StringFormat("Total DD    : %s of %s   left %s", Money(MathMax(0.0, g_totLoss)), Money(g_totLimit),
                        Money(MathMax(0.0, g_totLimit - g_totLoss)));
   else
      l5 = "Total DD    : off";
   if(g_noTrade)
      l6 = "AutoTrading is OFF - cannot close";
   else
      if(g_blocked && g_left > 0)
         l6 = StringFormat("Closing, %d item(s) left", g_left);

   color c3 = dayPL > 0.004 ? cOk : (dayPL < -0.004 ? cBad : cMute);
   color c4 = (InpDailyOn && InpWarnPct > 0.0 && dPct >= InpWarnPct) ? (dPct >= 100.0 ? cBad : cWarn) : cText;
   color c5 = (InpTotalOn && InpWarnPct > 0.0 && tPct >= InpWarnPct) ? (tPct >= 100.0 ? cBad : cWarn) : cText;

   int cw = (int)MathCeil(InpFontSize * 0.80);
   int lh = InpFontSize + 7;
   int chars = 50;
   int panelW = 8 + chars * cw + 8;
   int lines = 5 + (l6 != "" ? 1 : 0);
   int panelH = lines * lh + 12;

   string bg = PFX + "BG";
   bool right = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER);
   bool lower = (InpCorner == CORNER_LEFT_LOWER || InpCorner == CORNER_RIGHT_LOWER);
   if(ObjectFind(0, bg) < 0)
     {
      ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, bg, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, bg, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, bg, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, bg, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, bg, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, bg, OBJPROP_XDISTANCE, right ? InpX + panelW : InpX);
   ObjectSetInteger(0, bg, OBJPROP_YDISTANCE, lower ? InpY + panelH : InpY);
   ObjectSetInteger(0, bg, OBJPROP_XSIZE, panelW);
   ObjectSetInteger(0, bg, OBJPROP_YSIZE, panelH);
   ObjectSetInteger(0, bg, OBJPROP_BGCOLOR, cBack);
   ObjectSetInteger(0, bg, OBJPROP_COLOR, cBorder);

   int y = 5;
   Cell("L1", l1, cText, 8, y, panelW, panelH);
   y += lh;
   Cell("L2", l2, sc, 8, y, panelW, panelH);
   y += lh;
   Cell("L3", l3, c3, 8, y, panelW, panelH);
   y += lh;
   Cell("L4", l4, c4, 8, y, panelW, panelH);
   y += lh;
   Cell("L5", l5, c5, 8, y, panelW, panelH);
   y += lh;
   if(l6 != "")
      Cell("L6", l6, cBad, 8, y, panelW, panelH);
   else
      ObjectDelete(0, PFX + "L6");
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Strategy Tester demo (random trades so the guard can be tried)   |
//+------------------------------------------------------------------+
int Rnd(const int m)
  {
   g_seed = (g_seed * 1103515245 + 12345) & 0x7FFFFFFF;
   return((int)(g_seed % (ulong)m));
  }

// Saves the state, wipes the variables, loads it back and compares (tester demo only)
void StateRoundTrip()
  {
   datetime d = g_dayStart, u = g_blockUntil;
   double b = g_dayBase, pk = g_peak, rf = g_ref;
   bool blk = g_blocked, est = g_baseEst, wd = g_warnDay, wt = g_warnTot;
   int why = g_reason;
   g_blocked = true;                       // exercise a non-default value
   g_blockUntil = d + 86400;
   g_reason = 2;
   SaveState();
   g_dayStart = 0; g_dayBase = 0.0; g_peak = 0.0; g_ref = 0.0; g_baseEst = false;
   g_warnDay = false; g_warnTot = false;
   bool ok = LoadState() && g_dayStart == d && MathAbs(g_dayBase - b) < 1e-9 && MathAbs(g_peak - pk) < 1e-9
             && MathAbs(g_ref - rf) < 1e-9 && g_blocked && g_blockUntil == d + 86400 && g_reason == 2
             && g_baseEst == est && g_warnDay == wd && g_warnTot == wt;
   g_dayStart = d; g_blockUntil = u; g_dayBase = b; g_peak = pk; g_ref = rf;
   g_blocked = blk; g_baseEst = est; g_warnDay = wd; g_warnTot = wt; g_reason = why;
   SaveState();
   Print("Daily Loss Guard: state save/load round trip ", ok ? "OK" : "FAILED");
  }

void DemoStep()
  {
   static bool tested = false;
   if(!tested)
     {
      tested = true;
      StateRoundTrip();
     }
   datetime bar = iTime(_Symbol, _Period, 0);
   if(bar == g_demoBar)
      return;
   g_demoBar = bar;
   g_demoCount++;
   if(g_demoCount % MathMax(1, InpDemoBars) != 0)
      return;
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double d = InpDemoStop * _Point;
   if(Rnd(2) == 0)
      g_demo.Buy(InpDemoLots, _Symbol, ask, ask - d, ask + d, "DLG demo");
   else
      g_demo.Sell(InpDemoLots, _Symbol, bid, bid + d, bid - d, "DLG demo");
   if(g_demoCount % (MathMax(1, InpDemoBars) * 4) == 0)     // now and then, a pending order too
      g_demo.BuyLimit(InpDemoLots, ask - 5 * d, _Symbol, 0.0, 0.0, ORDER_TIME_GTC, 0, "DLG demo");
  }

//+------------------------------------------------------------------+
//| Events                                                           |
//+------------------------------------------------------------------+
int OnInit()
  {
   if((!InpDailyOn && !InpTotalOn) || InpResetHour < 0 || InpResetHour > 23 || InpResetMinute < 0 || InpResetMinute > 59
      || (InpDailyOn && InpDailyValue <= 0.0) || (InpTotalOn && InpTotalValue <= 0.0)
      || (InpDailyOn && InpDailyMode == DLG_LIMIT_PERCENT && InpDailyValue >= 100.0)
      || (InpTotalOn && InpTotalMode == DLG_LIMIT_PERCENT && InpTotalValue >= 100.0)
      || InpWarnPct < 0.0 || InpWarnPct >= 100.0 || InpRetries < 1 || InpRetries > 20 || InpFontSize < 6)
     {
      Print("Daily Loss Guard: invalid inputs (enable at least one limit; values > 0; percent < 100; warning 0-99).");
      return(INIT_PARAMETERS_INCORRECT);
     }
   g_gv = StringFormat("DLG_%I64d_", AccountInfoInteger(ACCOUNT_LOGIN));
   ParseFilters();
   if(InpResetState)
      ClearState();
   if(LoadState())
      PrintFormat("Daily Loss Guard: state restored (day %s, %s).", TimeText(g_dayStart),
                  g_blocked ? "LOCKED until " + TimeText(g_blockUntil) : "not locked");
   else
      Print("Daily Loss Guard: no saved state, starting fresh.");
   if(g_peak <= 0.0)
      g_peak = AccountInfoDouble(ACCOUNT_EQUITY);
   g_trade.SetAsyncMode(false);
   g_demo.SetExpertMagicNumber(InpDemoMagic);
   EventSetTimer(1);
   Evaluate();
   if(InpPanel)
      DrawPanel();
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   SaveState();
   ObjectsDeleteAll(0, PFX);
  }

void Run()
  {
   Evaluate();
   if(InpPanel)
      DrawPanel();
  }

void OnTick()
  {
   Run();
   if(InpDemo && MQLInfoInteger(MQL_TESTER))
      DemoStep();
  }

void OnTimer()
  {
   Run();
  }

void OnTradeTransaction(const MqlTradeTransaction &trans, const MqlTradeRequest &request, const MqlTradeResult &result)
  {
   // while locked, react at once to anything new (order or deal added)
   if(g_blocked && (trans.type == TRADE_TRANSACTION_ORDER_ADD || trans.type == TRADE_TRANSACTION_DEAL_ADD))
      Enforce(1);
  }
//+------------------------------------------------------------------+

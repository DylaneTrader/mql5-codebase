//+------------------------------------------------------------------+
//|                                                DailyProfitLock.mq5 |
//|  Free utility EA: locks in the day's profit.                      |
//|  When today's profit reaches your cap it closes the positions,    |
//|  deletes the pending orders and keeps new trades closed until the |
//|  next trading day. It never opens a trade.                        |
//+------------------------------------------------------------------+
//| HOW IT WORKS                                                     |
//|  Today's profit = realized profit of today's closed deals         |
//|                   (profit + swap + commission + fee)              |
//|                 + floating P/L of open positions (optional).      |
//|  Cap, three ways:                                                |
//|   1. Fixed money            e.g. 500 per day                     |
//|   2. % of day-start balance e.g. 1% per day                      |
//|   3. Fraction of total profit  cap = max(min cap, F x profit)    |
//|      (profit = equity - reference balance). The cap grows as the |
//|      account grows, which is useful for rules such as "best day  |
//|      must stay below X% of total profit".                        |
//|  When the cap is reached (and Dry run is OFF):                   |
//|   - all matching positions are closed at market,                 |
//|   - all matching pending orders are deleted,                     |
//|   - any matching position that appears later the same day is     |
//|     closed again ("block new trades"),                           |
//|   - the lock is stored in terminal global variables, so it       |
//|     survives a restart. It ends at the next trading day start.   |
//|                                                                  |
//| SCOPE: all positions, or only the magic numbers / symbols you    |
//|  list. Manual trades have magic 0.                               |
//|                                                                  |
//| IMPORTANT                                                        |
//|  - Start with Dry run = true: it only alerts and logs.           |
//|  - Positions are closed at market: slippage or a closed market   |
//|    can make the final day profit different from the cap.         |
//|  - The EA cannot stop other programs from sending orders; it     |
//|    closes them after they open. Needs "Algo Trading" enabled.    |
//|  - Test on a demo account first. Use at your own risk.           |
//+------------------------------------------------------------------+
#property copyright   "Keanu Alexander"
#property version     "1.02"
#property description "Daily profit lock: closes positions and blocks new trades for the rest of the day once the daily profit cap is reached. Dry-run mode, magic/symbol filter, dashboard. Never opens trades."

#include <Trade/Trade.mqh>

enum ENUM_CAP_MODE
  {
   CAP_FIXED_MONEY        = 0, // Fixed money per day
   CAP_PERCENT_OF_BALANCE = 1, // % of the balance at the start of the day
   CAP_FRACTION_OF_PROFIT = 2  // Fraction of total profit (grows with the account)
  };

input group "=== Safety ==="
input bool           InpDryRun        = true;                   // Dry run: alert and log only, do NOT close anything

input group "=== Daily profit cap ==="
input ENUM_CAP_MODE  InpCapMode       = CAP_PERCENT_OF_BALANCE; // How the daily cap is calculated
input double         InpCapMoney      = 500.0;                  // Fixed mode: cap in account currency
input double         InpCapPercent    = 1.0;                    // Percent mode: cap as % of day-start balance
input double         InpCapFraction   = 0.25;                   // Fraction mode: share of total profit allowed per day (0.25 = 25%)
input double         InpMinCapMoney   = 100.0;                  // Fraction mode: minimum cap (used when profit is still small)
input double         InpReferenceBal  = 0.0;                    // Fraction mode: reference balance (0 = balance when first attached)

input group "=== Scope ==="
input string         InpMagics        = "";                     // Magic numbers to guard, comma separated (empty = all, manual = 0)
input string         InpSymbols       = "";                     // Symbols to guard, comma separated (empty = all)
input bool           InpCountOpenPnL  = true;                   // Count floating P/L of open positions
input int            InpDayStartHour  = 0;                      // Server hour at which a new trading day starts (0-23)

input group "=== When the cap is reached ==="
input bool           InpClosePositions = true;                  // Close matching positions
input bool           InpDeletePending  = true;                  // Delete matching pending orders
input bool           InpBlockNewTrades = true;                  // Close new matching positions until the next day
input int            InpDeviation      = 30;                    // Max deviation in points when closing

input group "=== Alerts and display ==="
input bool           InpPopupAlert     = true;                  // Popup alert when the cap is reached
input bool           InpPushAlert      = false;                 // Push notification to the mobile terminal
input bool           InpShowPanel      = true;                  // Show the dashboard on the chart
input string         InpInstance       = "A";                   // Instance name (use different names when running several copies)

CTrade   g_trade;
long     g_magics[];
int      g_nMagics = 0;
string   g_symbols[];
int      g_nSymbols = 0;

string   g_prefix = "DPL_";
string   g_gvLock = "";
string   g_gvRef  = "";
string   g_gvHit  = "";

datetime g_lockDay     = 0;     // day start of the day that is locked (0 = none)
datetime g_dryAlertDay = 0;     // day start of the last dry-run alert
double   g_hitProfit   = 0.0;   // day profit at the moment the cap was reached

//--- history cache (the history is not rescanned on every tick)
bool     g_dirty        = true;
datetime g_lastScan     = 0;
datetime g_scanDay      = 0;
double   g_realized     = 0.0;   // realized today, guarded scope
double   g_realizedAll  = 0.0;   // realized today, whole account (for the day-start balance)
datetime g_lastErrorLog = 0;

//+------------------------------------------------------------------+
datetime ServerNow()
  {
   datetime t = (MQLInfoInteger(MQL_TESTER) ? TimeCurrent() : TimeTradeServer());
   if(t <= 0)
      t = TimeCurrent();
   return(t);
  }

//--- start of the trading day that contains t
datetime DayStart(const datetime t)
  {
   int off = InpDayStartHour * 3600;
   datetime x = t - off;
   return((datetime)(x - (x % 86400) + off));
  }

//+------------------------------------------------------------------+
void ParseLists()
  {
   ArrayResize(g_magics, 0);
   g_nMagics = 0;
   string parts[];
   int k = StringSplit(InpMagics, ',', parts);
   for(int i = 0; i < k; i++)
     {
      string s = parts[i];
      StringTrimLeft(s);
      StringTrimRight(s);
      if(StringLen(s) == 0)
         continue;
      ArrayResize(g_magics, g_nMagics + 1);
      g_magics[g_nMagics++] = StringToInteger(s);
     }
   ArrayResize(g_symbols, 0);
   g_nSymbols = 0;
   k = StringSplit(InpSymbols, ',', parts);
   for(int i = 0; i < k; i++)
     {
      string s = parts[i];
      StringTrimLeft(s);
      StringTrimRight(s);
      if(StringLen(s) == 0)
         continue;
      ArrayResize(g_symbols, g_nSymbols + 1);
      g_symbols[g_nSymbols++] = s;
     }
  }

//--- does a position, order or deal with this magic/symbol belong to the guarded scope?
bool InScope(const long magic, const string symbol)
  {
   if(g_nMagics > 0)
     {
      bool ok = false;
      for(int i = 0; i < g_nMagics; i++)
         if(g_magics[i] == magic)
           {
            ok = true;
            break;
           }
      if(!ok)
         return(false);
     }
   if(g_nSymbols > 0)
     {
      bool ok = false;
      for(int i = 0; i < g_nSymbols; i++)
         if(g_symbols[i] == symbol)
           {
            ok = true;
            break;
           }
      if(!ok)
         return(false);
     }
   return(true);
  }

//+------------------------------------------------------------------+
//| Realized profit of the guarded scope since the day start          |
//+------------------------------------------------------------------+
double RealizedToday(const datetime now, const datetime dayStart)
  {
   if(!g_dirty && g_scanDay == dayStart && (now - g_lastScan) < 10)
      return(g_realized);
   if(!HistorySelect(dayStart, now + 86400))
      return(g_realized);
   g_dirty    = false;
   g_scanDay  = dayStart;
   g_lastScan = now;
   double sum = 0.0, sumAll = 0.0;
   int total = HistoryDealsTotal();
   for(int i = 0; i < total; i++)
     {
      ulong deal = HistoryDealGetTicket(i);
      if(deal == 0)
         continue;
      long type = HistoryDealGetInteger(deal, DEAL_TYPE);
      if(type != DEAL_TYPE_BUY && type != DEAL_TYPE_SELL)
         continue;                               // balance operations are not trading profit
      sumAll += HistoryDealGetDouble(deal, DEAL_PROFIT) + HistoryDealGetDouble(deal, DEAL_SWAP)
              + HistoryDealGetDouble(deal, DEAL_COMMISSION) + HistoryDealGetDouble(deal, DEAL_FEE);
      if(!InScope(HistoryDealGetInteger(deal, DEAL_MAGIC), HistoryDealGetString(deal, DEAL_SYMBOL)))
         continue;
      sum += HistoryDealGetDouble(deal, DEAL_PROFIT) + HistoryDealGetDouble(deal, DEAL_SWAP)
           + HistoryDealGetDouble(deal, DEAL_COMMISSION) + HistoryDealGetDouble(deal, DEAL_FEE);
     }
   g_realized    = sum;
   g_realizedAll = sumAll;
   return(sum);
  }

//--- floating P/L and counts of the guarded scope
void OpenStats(double &pnl, int &positions, int &pendings)
  {
   pnl = 0.0;
   positions = 0;
   pendings = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      if(PositionGetTicket(i) == 0)
         continue;
      if(!InScope(PositionGetInteger(POSITION_MAGIC), PositionGetString(POSITION_SYMBOL)))
         continue;
      positions++;
      pnl += PositionGetDouble(POSITION_PROFIT) + PositionGetDouble(POSITION_SWAP);
     }
   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      if(OrderGetTicket(i) == 0)
         continue;
      if(!InScope(OrderGetInteger(ORDER_MAGIC), OrderGetString(ORDER_SYMBOL)))
         continue;
      pendings++;
     }
  }

//+------------------------------------------------------------------+
//| Reference balance for the fraction mode (saved in a global var)   |
//+------------------------------------------------------------------+
double ReferenceBalance()
  {
   if(InpReferenceBal > 0.0)
      return(InpReferenceBal);
   if(!GlobalVariableCheck(g_gvRef))
     {
      GlobalVariableSet(g_gvRef, AccountInfoDouble(ACCOUNT_BALANCE));
      GlobalVariablesFlush();
     }
   return(GlobalVariableGet(g_gvRef));
  }

double DailyCap()
  {
   switch(InpCapMode)
     {
      case CAP_FIXED_MONEY:
         return(InpCapMoney);
      case CAP_PERCENT_OF_BALANCE:
        {
         double dayStartBal = AccountInfoDouble(ACCOUNT_BALANCE) - g_realizedAll;   // balance before today's closed deals (whole account)
         return(dayStartBal * InpCapPercent / 100.0);
        }
      case CAP_FRACTION_OF_PROFIT:
        {
         double profit = AccountInfoDouble(ACCOUNT_EQUITY) - ReferenceBalance();
         return(MathMax(InpMinCapMoney, InpCapFraction * MathMax(0.0, profit)));
        }
     }
   return(InpCapMoney);
  }

//+------------------------------------------------------------------+
//| Actions                                                          |
//+------------------------------------------------------------------+
void LogError(const string what)
  {
   datetime t = TimeCurrent();
   if(t - g_lastErrorLog < 5)
      return;
   g_lastErrorLog = t;
   PrintFormat("DailyProfitLock: %s failed, error %d", what, GetLastError());
  }

void Enforce()
  {
   if(InpClosePositions)
     {
      for(int i = PositionsTotal() - 1; i >= 0; i--)
        {
         ulong ticket = PositionGetTicket(i);
         if(ticket == 0)
            continue;
         if(!InScope(PositionGetInteger(POSITION_MAGIC), PositionGetString(POSITION_SYMBOL)))
            continue;
         if(!g_trade.PositionClose(ticket))
            LogError("close position #" + (string)ticket);
        }
     }
   if(InpDeletePending)
     {
      for(int i = OrdersTotal() - 1; i >= 0; i--)
        {
         ulong ticket = OrderGetTicket(i);
         if(ticket == 0)
            continue;
         if(!InScope(OrderGetInteger(ORDER_MAGIC), OrderGetString(ORDER_SYMBOL)))
            continue;
         ENUM_ORDER_TYPE ot = (ENUM_ORDER_TYPE)OrderGetInteger(ORDER_TYPE);
         if(ot == ORDER_TYPE_BUY || ot == ORDER_TYPE_SELL)
            continue;
         if(!g_trade.OrderDelete(ticket))
            LogError("delete order #" + (string)ticket);
        }
     }
  }

void Notify(const string msg)
  {
   Print(msg);
   if(InpPopupAlert && !MQLInfoInteger(MQL_TESTER))
      Alert(msg);
   if(InpPushAlert && !MQLInfoInteger(MQL_TESTER))
      SendNotification(msg);
  }

//+------------------------------------------------------------------+
//| Dashboard                                                        |
//+------------------------------------------------------------------+
void PanelLine(const int row, const string text, const color c)
  {
   string name = g_prefix + IntegerToString(row);
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_XDISTANCE, 12);
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 9);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, 20 + row * 16);
   ObjectSetInteger(0, name, OBJPROP_COLOR, c);
   ObjectSetString(0, name, OBJPROP_TEXT, text == "" ? " " : text);   // an empty label would show "Label"
  }

string Money(const double v)
  {
   return(StringFormat("%s%.2f %s", v < 0.0 ? "-" : "", MathAbs(v), AccountInfoString(ACCOUNT_CURRENCY)));
  }

string Bar(double f, const int width)
  {
   f = MathMax(0.0, MathMin(1.0, f));
   int fill = (int)MathRound(f * width);
   string s = "[";
   for(int i = 0; i < width; i++)
      s += (i < fill) ? "#" : "-";
   return(s + "]");
  }

void DrawPanel(const bool locked, const double realized, const double openPnl, const double dayPnl,
               const double cap, const int positions, const int pendings, const datetime dayStart)
  {
   if(!InpShowPanel)
      return;
   string mode = locked ? "LOCKED" : (InpDryRun ? "DRY RUN" : "ACTIVE");
   color  mc   = locked ? clrTomato : (InpDryRun ? clrGold : clrLimeGreen);
   int rows = 13;                      // background behind the text, so it stays readable on any chart
   string bg = g_prefix + "bg";
   if(ObjectFind(0, bg) < 0)
     {
      ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, bg, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, bg, OBJPROP_XDISTANCE, 4);
      ObjectSetInteger(0, bg, OBJPROP_YDISTANCE, 14);
      ObjectSetInteger(0, bg, OBJPROP_BGCOLOR, C'24,24,32');
      ObjectSetInteger(0, bg, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, bg, OBJPROP_COLOR, clrDimGray);
      ObjectSetInteger(0, bg, OBJPROP_BACK, false);
      ObjectSetInteger(0, bg, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, bg, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, bg, OBJPROP_XSIZE, 590);
   ObjectSetInteger(0, bg, OBJPROP_YSIZE, rows * 16 + 12);
   int r = 0;
   PanelLine(r++, "== DAILY PROFIT LOCK   [" + mode + "]", mc);
   string scope = (g_nMagics > 0 ? "magics " + InpMagics : "all positions");
   if(g_nSymbols > 0)
      scope += " | " + InpSymbols;
   PanelLine(r++, "Scope         : " + scope, clrSilver);
   PanelLine(r++, "", clrSilver);
   PanelLine(r++, "Closed today  : " + Money(realized), realized >= 0.0 ? clrLimeGreen : clrTomato);
   PanelLine(r++, "Open P/L      : " + Money(openPnl) + (InpCountOpenPnL ? "" : "  (not counted)"), clrSilver);
   PanelLine(r++, "Day profit    : " + Money(dayPnl), dayPnl >= 0.0 ? clrLimeGreen : clrTomato);
   PanelLine(r++, "Daily cap     : " + Money(cap), clrWhite);
   double frac = (cap > 0.0) ? dayPnl / cap : 0.0;
   PanelLine(r++, StringFormat("Progress      : %3.0f%% %s", frac * 100.0, Bar(frac, 20)),
             frac >= 1.0 ? clrTomato : (frac >= 0.75 ? clrGold : clrSilver));
   PanelLine(r++, "Room left     : " + Money(MathMax(0.0, cap - dayPnl)), clrSilver);
   PanelLine(r++, "", clrSilver);
   PanelLine(r++, StringFormat("Open positions: %d   pending orders: %d", positions, pendings), clrSilver);
   PanelLine(r++, "Day resets at : " + TimeToString(dayStart + 86400, TIME_DATE | TIME_MINUTES) + " server time", clrSilver);
   if(!InpDryRun && !MQLInfoInteger(MQL_TESTER) && !TerminalInfoInteger(TERMINAL_TRADE_ALLOWED))
      PanelLine(r++, "WARNING: Algo Trading is disabled in the terminal, nothing can be closed!", clrTomato);
   else if(locked)
      PanelLine(r++, StringFormat("Locked at %s. New trades are closed until the next day.", Money(g_hitProfit)), clrTomato);
   else if(InpDryRun)
      PanelLine(r++, "DRY RUN - alerts only, set InpDryRun=false to enforce", clrGold);
   else
      PanelLine(r++, "", clrSilver);
   for(int k = r; k < r + 3; k++)
      ObjectDelete(0, g_prefix + IntegerToString(k));
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Main logic                                                       |
//+------------------------------------------------------------------+
void Evaluate()
  {
   datetime now      = ServerNow();
   datetime dayStart = DayStart(now);

   double realized = RealizedToday(now, dayStart);
   double openPnl  = 0.0;
   int    positions = 0, pendings = 0;
   OpenStats(openPnl, positions, pendings);
   double dayPnl = realized + (InpCountOpenPnL ? openPnl : 0.0);
   double cap    = DailyCap();

   bool locked = (!InpDryRun && g_lockDay == dayStart);   // dry run never enforces an old lock

   if(!locked && cap > 0.0 && dayPnl >= cap)
     {
      if(InpDryRun)
        {
         if(g_dryAlertDay != dayStart)
           {
            g_dryAlertDay = dayStart;
            Notify(StringFormat("DailyProfitLock DRY RUN: day profit %.2f reached the cap %.2f. Nothing was closed.", dayPnl, cap));
           }
        }
      else
        {
         g_lockDay   = dayStart;
         g_hitProfit = dayPnl;
         GlobalVariableSet(g_gvLock, (double)g_lockDay);
         GlobalVariableSet(g_gvHit, g_hitProfit);
         GlobalVariablesFlush();
         locked = true;
         Notify(StringFormat("DailyProfitLock: day profit %.2f reached the cap %.2f. Closing positions and blocking new trades until the next day.", dayPnl, cap));
         Enforce();
        }
     }
   else if(locked && InpBlockNewTrades)
      Enforce();                       // close anything that appeared after the lock

   DrawPanel(locked, realized, openPnl, dayPnl, cap, positions, pendings, dayStart);
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpDayStartHour < 0 || InpDayStartHour > 23 || InpCapMoney <= 0.0 || InpCapPercent <= 0.0 ||
      InpCapFraction <= 0.0 || InpMinCapMoney < 0.0 || InpDeviation < 0)
     {
      Print("DailyProfitLock: check inputs (cap values must be > 0, day start hour 0-23).");
      return(INIT_PARAMETERS_INCORRECT);
     }
   ParseLists();
   string id = IntegerToString(AccountInfoInteger(ACCOUNT_LOGIN)) + "_" + InpInstance;
   g_gvLock = "DPL_LOCKDAY_" + id;
   g_gvRef  = "DPL_REF_" + id;
   g_gvHit  = "DPL_HIT_" + id;
   g_lockDay = GlobalVariableCheck(g_gvLock) ? (datetime)(long)MathRound(GlobalVariableGet(g_gvLock)) : 0;
   g_hitProfit = GlobalVariableCheck(g_gvHit) ? GlobalVariableGet(g_gvHit) : 0.0;
   g_trade.SetDeviationInPoints((ulong)InpDeviation);
   g_trade.SetAsyncMode(false);
   if(InpCapMode == CAP_FRACTION_OF_PROFIT)
      ReferenceBalance();               // store the reference balance now
   EventSetTimer(1);
   PrintFormat("DailyProfitLock started: %s, scope=%s", InpDryRun ? "DRY RUN" : "ACTIVE",
               g_nMagics > 0 ? "magics " + InpMagics : "all positions");
   Evaluate();
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0, g_prefix);
  }

void OnTick()
  {
   Evaluate();
  }

void OnTimer()
  {
   Evaluate();
  }

void OnTradeTransaction(const MqlTradeTransaction &trans, const MqlTradeRequest &request, const MqlTradeResult &result)
  {
   g_dirty = true;
   Evaluate();
  }
//+------------------------------------------------------------------+

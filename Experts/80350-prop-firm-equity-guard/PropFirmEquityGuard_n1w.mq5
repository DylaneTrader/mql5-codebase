//+------------------------------------------------------------------+
//|                                          PropFirmEquityGuard.mq5 |
//|                              Copyright 2026, Olasunkanmi LegendFX |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Olasunkanmi LegendFX"
#property link      "https://www.mql5.com"
#property version   "1.10"
#property description "Prop Firm Equity Guard - protects funded and challenge accounts."
#property description "Watches equity in real time and closes all trades before the daily"
#property description "loss or maximum loss limit is broken. Optional profit target lock."
#property description "Locks are saved, so they survive a terminal restart."

#include <Trade\Trade.mqh>

//--- how the daily loss base is taken at the daily reset
enum ENUM_DAILY_BASE
  {
   DAILY_BALANCE = 0,     // Balance at the daily reset
   DAILY_HIGHER  = 1      // Higher of balance and equity at the daily reset
  };

//--- how the maximum loss floor is calculated
enum ENUM_MAX_MODE
  {
   MAX_STATIC   = 0,      // Static: from the initial account size
   MAX_TRAILING = 1       // Trailing: from the highest equity (stops at the initial size)
  };

//--- which trades the guard controls
enum ENUM_GUARD_SCOPE
  {
   SCOPE_ALL   = 0,       // All trades on the account
   SCOPE_MAGIC = 1        // Only trades with the magic number below
  };

//--- inputs
input group "=== Account rules ==="
input double           InpAccountSize   = 0;             // Initial account size (0 = balance when first attached)
input double           InpDailyLossPct  = 5.0;           // Daily loss limit, % (0 = off)
input ENUM_DAILY_BASE  InpDailyBase     = DAILY_HIGHER;  // Daily loss base
input double           InpMaxLossPct    = 10.0;          // Maximum loss limit, % (0 = off)
input ENUM_MAX_MODE    InpMaxMode       = MAX_STATIC;    // Maximum loss mode
input double           InpTargetPct     = 10.0;          // Profit target, % (0 = off)
input double           InpBufferPct     = 0.5;           // Safety buffer: act this % before the limit

input group "=== Daily reset (server time) ==="
input int              InpResetHour     = 0;             // Reset hour (0-23)
input int              InpResetMinute   = 0;             // Reset minute (0-59)

input group "=== Actions ==="
input ENUM_GUARD_SCOPE InpScope         = SCOPE_ALL;     // Trades to control
input long             InpMagicFilter   = 0;             // Magic number (only for "magic" scope)
input bool             InpBlockAfterLock = true;         // While locked, close any new trade at once
input bool             InpLockOnTarget  = true;          // Close all and lock when the target is reached
input bool             InpResetLocks    = false;         // Clear saved locks and statistics on start

input group "=== Alerts ==="
input bool             InpPopup         = true;          // Popup alerts
input bool             InpPush          = false;         // Push notifications to the phone
input double           InpWarn1         = 50.0;          // First warning at % of the daily limit used
input double           InpWarn2         = 80.0;          // Second warning at % of the daily limit used

input group "=== Panel ==="
input bool             InpShowPanel     = true;          // Show panel
input bool             InpPanelRight    = true;          // Panel on the right side (in the empty chart space)
input int              InpPanelX        = 15;            // Panel distance from the chart edge (X)
input int              InpPanelY        = 25;            // Panel distance from the top (Y)
input bool             InpCleanChart    = true;          // Clean chart style (restored on removal)

//--- panel colors
#define PEG_PFX "PEG_"
const color PEG_BG     = C'17,19,24';
const color PEG_CARD   = C'24,27,34';
const color PEG_BORDER = C'48,54,66';
const color PEG_GOLD   = C'212,175,105';
const color PEG_TEAL   = C'38,166,154';
const color PEG_CORAL  = C'239,83,80';
const color PEG_AMBER  = C'230,162,60';
const color PEG_TEXT   = C'225,228,235';
const color PEG_MUTED  = C'140,148,160';

//--- lock types
#define LOCK_NONE   0
#define LOCK_DAILY  1
#define LOCK_MAX    2
#define LOCK_TARGET 3

//--- globals
CTrade   g_guardTrade;
string   g_gvPrefix     = "";
double   g_initialSize  = 0;
double   g_dayBase      = 0;
double   g_peakEquity   = 0;
double   g_dayKey       = 0;
int      g_lockType     = LOCK_NONE;
bool     g_warned1      = false;
bool     g_warned2      = false;
string   g_statusText   = "Starting";
string   g_closeError   = "";
string   g_currency     = "";

//+------------------------------------------------------------------+
//| Read a saved value (or the default when it does not exist)       |
//+------------------------------------------------------------------+
double SavedGet(string key, double def)
  {
   string name = g_gvPrefix + key;
   if(GlobalVariableCheck(name))
      return GlobalVariableGet(name);
   return def;
  }

//+------------------------------------------------------------------+
//| Save a value as a terminal global variable                       |
//+------------------------------------------------------------------+
void SavedSet(string key, double value)
  {
   GlobalVariableSet(g_gvPrefix + key, value);
  }

//+------------------------------------------------------------------+
//| Trading-day key, shifted by the reset time                       |
//+------------------------------------------------------------------+
double TradingDayKey(void)
  {
   datetime shifted = TimeTradeServer() - (InpResetHour * 3600 + InpResetMinute * 60);
   MqlDateTime s;
   TimeToStruct(shifted, s);
   return s.year * 1000.0 + s.day_of_year;
  }

//+------------------------------------------------------------------+
//| Seconds until the next daily reset                               |
//+------------------------------------------------------------------+
long SecondsToReset(void)
  {
   datetime now = TimeTradeServer();
   MqlDateTime s;
   TimeToStruct(now, s);
   s.hour = InpResetHour;
   s.min  = InpResetMinute;
   s.sec  = 0;
   datetime reset = StructToTime(s);
   if(reset <= now)
      reset += 86400;
   return (long)(reset - now);
  }

//+------------------------------------------------------------------+
//| Money with the account currency, e.g. "1,250.00 USD"            |
//+------------------------------------------------------------------+
string Money(double v)
  {
   return DoubleToString(v, 2) + " " + g_currency;
  }

//+------------------------------------------------------------------+
//| Equity level of the daily loss limit                             |
//+------------------------------------------------------------------+
double DailyFloor(void)
  {
   return g_dayBase * (1.0 - InpDailyLossPct / 100.0);
  }

//+------------------------------------------------------------------+
//| Equity level of the maximum loss limit                           |
//+------------------------------------------------------------------+
double MaxFloor(void)
  {
   double allowed = g_initialSize * InpMaxLossPct / 100.0;
   if(InpMaxMode == MAX_STATIC)
      return g_initialSize - allowed;
   return MathMin(g_initialSize, g_peakEquity - allowed);
  }

//+------------------------------------------------------------------+
//| Equity level of the profit target                                |
//+------------------------------------------------------------------+
double TargetLevel(void)
  {
   return g_initialSize * (1.0 + InpTargetPct / 100.0);
  }

//+------------------------------------------------------------------+
//| Does this position or order belong to the guarded scope          |
//+------------------------------------------------------------------+
bool InScope(long magic)
  {
   if(InpScope == SCOPE_ALL)
      return true;
   return (magic == InpMagicFilter);
  }

//+------------------------------------------------------------------+
//| Count guarded positions and pending orders                       |
//+------------------------------------------------------------------+
int CountGuarded(void)
  {
   int n = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
      if(PositionGetTicket(i) > 0 && InScope(PositionGetInteger(POSITION_MAGIC)))
         n++;
   for(int i = OrdersTotal() - 1; i >= 0; i--)
      if(OrderGetTicket(i) > 0 && InScope(OrderGetInteger(ORDER_MAGIC)))
         n++;
   return n;
  }

//+------------------------------------------------------------------+
//| Close all guarded positions and delete pending orders            |
//+------------------------------------------------------------------+
int CloseEverything(void)
  {
   g_closeError = "";
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0 || !InScope(PositionGetInteger(POSITION_MAGIC)))
         continue;
      if(!g_guardTrade.PositionClose(ticket))
         g_closeError = g_guardTrade.ResultRetcodeDescription();
     }
   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      ulong ticket = OrderGetTicket(i);
      if(ticket == 0 || !InScope(OrderGetInteger(ORDER_MAGIC)))
         continue;
      if(!g_guardTrade.OrderDelete(ticket))
         g_closeError = g_guardTrade.ResultRetcodeDescription();
     }
   return CountGuarded();
  }

//+------------------------------------------------------------------+
//| Print, popup and push notification                               |
//+------------------------------------------------------------------+
void Notify(string msg)
  {
   string text = "Equity Guard (" + IntegerToString(AccountInfoInteger(ACCOUNT_LOGIN)) + "): " + msg;
   Print(text);
   if(InpPopup && !MQLInfoInteger(MQL_TESTER))
      Alert(text);
   if(InpPush && !MQLInfoInteger(MQL_TESTER))
      SendNotification(text);
  }

//+------------------------------------------------------------------+
//| Lock the account: save the lock and close everything             |
//+------------------------------------------------------------------+
void SetLock(int type, string reason)
  {
   g_lockType = type;
   SavedSet("lock", type);
   Notify(reason + " - closing all trades. Equity " + Money(AccountInfoDouble(ACCOUNT_EQUITY)));
   CloseEverything();
  }

//+------------------------------------------------------------------+
//| New trading day: take the new daily base                         |
//+------------------------------------------------------------------+
void CheckNewDay(void)
  {
   double key = TradingDayKey();
   if(key == g_dayKey)
      return;
   double bal = AccountInfoDouble(ACCOUNT_BALANCE);
   double eq  = AccountInfoDouble(ACCOUNT_EQUITY);
   g_dayKey  = key;
   g_dayBase = (InpDailyBase == DAILY_HIGHER) ? MathMax(bal, eq) : bal;
   g_warned1 = false;
   g_warned2 = false;
   if(g_lockType == LOCK_DAILY)
     {
      g_lockType = LOCK_NONE;
      SavedSet("lock", LOCK_NONE);
      Notify("New trading day - daily lock released");
     }
   SavedSet("dkey", g_dayKey);
   SavedSet("dbase", g_dayBase);
  }

//+------------------------------------------------------------------+
//| Main check: limits, warnings, locks                              |
//+------------------------------------------------------------------+
void GuardCheck(void)
  {
   CheckNewDay();
   double eq = AccountInfoDouble(ACCOUNT_EQUITY);
   if(eq > g_peakEquity)
     {
      g_peakEquity = eq;
      SavedSet("peak", g_peakEquity);
     }

//--- check the limits (with the safety buffer)
   if(g_lockType == LOCK_NONE)
     {
      double dailyTrigger = DailyFloor() + g_dayBase * InpBufferPct / 100.0;
      double maxTrigger   = MaxFloor() + g_initialSize * InpBufferPct / 100.0;
      if(InpMaxLossPct > 0 && eq <= maxTrigger)
         SetLock(LOCK_MAX, "MAXIMUM LOSS guard reached");
      else
         if(InpDailyLossPct > 0 && eq <= dailyTrigger)
            SetLock(LOCK_DAILY, "DAILY LOSS guard reached");
         else
            if(InpTargetPct > 0 && InpLockOnTarget && eq >= TargetLevel())
               SetLock(LOCK_TARGET, "PROFIT TARGET reached");
     }

//--- daily warnings
   if(g_lockType == LOCK_NONE && InpDailyLossPct > 0 && g_dayBase > 0)
     {
      double used = (g_dayBase - eq) / (g_dayBase * InpDailyLossPct / 100.0) * 100.0;
      if(InpWarn2 > 0 && used >= InpWarn2 && !g_warned2)
        {
         g_warned2 = true;
         g_warned1 = true;
         Notify(StringFormat("Warning: %.0f%% of the daily loss limit used", used));
        }
      else
         if(InpWarn1 > 0 && used >= InpWarn1 && !g_warned1)
           {
            g_warned1 = true;
            Notify(StringFormat("Warning: %.0f%% of the daily loss limit used", used));
           }
     }

//--- while locked: keep the account flat
   if(g_lockType != LOCK_NONE && CountGuarded() > 0)
     {
      if(InpBlockAfterLock || g_closeError != "")
         CloseEverything();
     }

//--- status text
   if(g_lockType == LOCK_DAILY)
      g_statusText = "LOCKED - daily loss (until reset)";
   else
      if(g_lockType == LOCK_MAX)
         g_statusText = "LOCKED - maximum loss";
      else
         if(g_lockType == LOCK_TARGET)
            g_statusText = "LOCKED - profit target reached";
         else
            g_statusText = "ACTIVE - account protected";
   if(g_closeError != "" && CountGuarded() > 0)
      g_statusText = "Closing failed: " + g_closeError + " (retrying)";
  }

//--- chart properties changed by the clean style (saved and restored)
ENUM_CHART_PROPERTY_INTEGER g_chartProps[] =
  {
   CHART_COLOR_BACKGROUND, CHART_COLOR_FOREGROUND, CHART_COLOR_GRID, CHART_COLOR_CHART_UP,
   CHART_COLOR_CHART_DOWN, CHART_COLOR_CANDLE_BULL, CHART_COLOR_CANDLE_BEAR, CHART_COLOR_CHART_LINE,
   CHART_COLOR_BID, CHART_COLOR_ASK, CHART_COLOR_STOP_LEVEL, CHART_COLOR_VOLUME,
   CHART_SHOW_GRID, CHART_MODE, CHART_SHIFT, CHART_SHOW_VOLUMES
  };
long g_chartSaved[];
double g_shiftSaved = 0;
bool   g_chartStyled = false;

//+------------------------------------------------------------------+
//| Save the chart look and apply the clean style                    |
//+------------------------------------------------------------------+
void StyleChart(void)
  {
   int n = ArraySize(g_chartProps);
   ArrayResize(g_chartSaved, n);
   for(int i = 0; i < n; i++)
      g_chartSaved[i] = ChartGetInteger(0, g_chartProps[i]);
   g_shiftSaved = ChartGetDouble(0, CHART_SHIFT_SIZE);

   ChartSetInteger(0, CHART_COLOR_BACKGROUND, PEG_BG);
   ChartSetInteger(0, CHART_COLOR_FOREGROUND, PEG_MUTED);
   ChartSetInteger(0, CHART_COLOR_GRID, PEG_CARD);
   ChartSetInteger(0, CHART_COLOR_CHART_UP, PEG_TEAL);
   ChartSetInteger(0, CHART_COLOR_CHART_DOWN, PEG_CORAL);
   ChartSetInteger(0, CHART_COLOR_CANDLE_BULL, PEG_TEAL);
   ChartSetInteger(0, CHART_COLOR_CANDLE_BEAR, PEG_CORAL);
   ChartSetInteger(0, CHART_COLOR_CHART_LINE, PEG_MUTED);
   ChartSetInteger(0, CHART_COLOR_BID, PEG_MUTED);
   ChartSetInteger(0, CHART_COLOR_ASK, PEG_BORDER);
   ChartSetInteger(0, CHART_COLOR_STOP_LEVEL, PEG_CORAL);
   ChartSetInteger(0, CHART_COLOR_VOLUME, PEG_BORDER);
   ChartSetInteger(0, CHART_SHOW_GRID, false);
   ChartSetInteger(0, CHART_SHOW_VOLUMES, CHART_VOLUME_HIDE);
   ChartSetInteger(0, CHART_MODE, CHART_CANDLES);
   if(InpShowPanel && InpPanelRight)
     {
      ChartSetInteger(0, CHART_SHIFT, true);
      ChartSetDouble(0, CHART_SHIFT_SIZE, 40.0);
     }
   g_chartStyled = true;
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Restore the chart look saved by StyleChart                       |
//+------------------------------------------------------------------+
void RestoreChart(void)
  {
   if(!g_chartStyled)
      return;
   for(int i = 0; i < ArraySize(g_chartProps); i++)
      ChartSetInteger(0, g_chartProps[i], g_chartSaved[i]);
   ChartSetDouble(0, CHART_SHIFT_SIZE, g_shiftSaved);
   g_chartStyled = false;
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Panel left edge in pixels (right side uses the chart width)      |
//+------------------------------------------------------------------+
int PanelLeft(void)
  {
   if(!InpPanelRight)
      return InpPanelX;
   int cw = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
   return MathMax(0, cw - 300 - InpPanelX);
  }

//+------------------------------------------------------------------+
//| Panel: create or update a rectangle                              |
//+------------------------------------------------------------------+
void PegRect(string n, int x, int y, int w, int h, color bg, color bd)
  {
   string name = PEG_PFX + n;
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, MathMax(w, 1));
   ObjectSetInteger(0, name, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, bg);
   ObjectSetInteger(0, name, OBJPROP_COLOR, bd);
  }

//+------------------------------------------------------------------+
//| Panel: create or update a text label                             |
//+------------------------------------------------------------------+
void PegText(string n, int x, int y, string txt, color c, int sz, bool bold, bool right)
  {
   string name = PEG_PFX + n;
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, right ? ANCHOR_RIGHT_UPPER : ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetString(0, name, OBJPROP_FONT, bold ? "Segoe UI Semibold" : "Segoe UI");
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, sz);
   if(ObjectGetString(0, name, OBJPROP_TEXT) != txt)
      ObjectSetString(0, name, OBJPROP_TEXT, txt);
   ObjectSetInteger(0, name, OBJPROP_COLOR, c);
  }

//+------------------------------------------------------------------+
//| Panel: one limit block with a label, value and progress bar      |
//+------------------------------------------------------------------+
void PegBar(string id, int y, string title, string value, double pct, color fill)
  {
   int x = PanelLeft(), w = 300;
   pct = MathMax(0.0, MathMin(100.0, pct));
   PegText(id + "_t", x + 14, y, title, PEG_MUTED, 9, false, false);
   PegText(id + "_v", x + w - 14, y, value, PEG_TEXT, 9, true, true);
   PegRect(id + "_bg", x + 14, y + 20, w - 28, 6, PEG_CARD, PEG_CARD);
   PegRect(id + "_fg", x + 14, y + 20, (int)((w - 28) * pct / 100.0), 6, fill, fill);
  }

//+------------------------------------------------------------------+
//| Bar color by the share of a limit that is used                   |
//+------------------------------------------------------------------+
color UsedColor(double pct)
  {
   if(pct >= 80.0)
      return PEG_CORAL;
   if(pct >= 50.0)
      return PEG_AMBER;
   return PEG_TEAL;
  }

//+------------------------------------------------------------------+
//| Panel: draw and refresh everything                               |
//+------------------------------------------------------------------+
void DrawPanel(void)
  {
   if(!InpShowPanel)
      return;
   int x = PanelLeft(), y = InpPanelY, w = 300;
   double eq  = AccountInfoDouble(ACCOUNT_EQUITY);
   double bal = AccountInfoDouble(ACCOUNT_BALANCE);

   PegRect("bg", x, y, w, 300, PEG_BG, PEG_BORDER);
   PegText("title", x + 14, y + 10, "Prop Firm Equity Guard", PEG_GOLD, 11, true, false);
   PegText("sub", x + 14, y + 31, "Initial size " + Money(g_initialSize), PEG_MUTED, 8, false, false);

//--- status pill
   color pill = (g_lockType == LOCK_NONE) ? PEG_TEAL : (g_lockType == LOCK_TARGET ? PEG_GOLD : PEG_CORAL);
   PegRect("pill", x + 14, y + 52, w - 28, 24, pill, pill);
   PegText("pillt", x + w / 2, y + 56, g_statusText, PEG_BG, 9, true, false);
   ObjectSetInteger(0, PEG_PFX + "pillt", OBJPROP_ANCHOR, ANCHOR_UPPER);

//--- equity line
   PegText("eq_t", x + 14, y + 88, "Equity / Balance", PEG_MUTED, 9, false, false);
   PegText("eq_v", x + w - 14, y + 88, DoubleToString(eq, 2) + " / " + DoubleToString(bal, 2), PEG_TEXT, 9, true, true);

//--- daily loss
   double dLimit = g_dayBase * InpDailyLossPct / 100.0;
   double dUsed  = MathMax(0.0, g_dayBase - eq);
   double dPct   = (dLimit > 0) ? dUsed / dLimit * 100.0 : 0.0;
   string dVal   = (InpDailyLossPct > 0) ? StringFormat("%.2f / %.2f  (%.0f%%)", dUsed, dLimit, dPct) : "off";
   PegBar("d", y + 114, "Daily loss used", dVal, dPct, UsedColor(dPct));

//--- maximum loss
   double mFloor = MaxFloor();
   double mRoom  = g_initialSize * InpMaxLossPct / 100.0;
   double mUsed  = MathMax(0.0, (mFloor + mRoom) - eq);
   double mPct   = (mRoom > 0) ? mUsed / mRoom * 100.0 : 0.0;
   string mVal   = (InpMaxLossPct > 0) ? StringFormat("%.2f / %.2f  (%.0f%%)", mUsed, mRoom, mPct) : "off";
   PegBar("m", y + 152, InpMaxMode == MAX_STATIC ? "Max loss used (static)" : "Max loss used (trailing)", mVal, mPct, UsedColor(mPct));

//--- profit target
   double tNeed = g_initialSize * InpTargetPct / 100.0;
   double tDone = eq - g_initialSize;
   double tPct  = (tNeed > 0) ? MathMax(0.0, tDone) / tNeed * 100.0 : 0.0;
   string tVal  = (InpTargetPct > 0) ? StringFormat("%+.2f / %.2f  (%.0f%%)", tDone, tNeed, tPct) : "off";
   PegBar("t", y + 190, "Profit target", tVal, tPct, PEG_GOLD);

//--- floors and reset
   PegText("fl_t", x + 14, y + 230, "Daily floor / Max floor", PEG_MUTED, 9, false, false);
   PegText("fl_v", x + w - 14, y + 230, DoubleToString(DailyFloor(), 2) + " / " + DoubleToString(mFloor, 2), PEG_TEXT, 9, true, true);
   long sec = SecondsToReset();
   PegText("rs_t", x + 14, y + 252, "Next daily reset", PEG_MUTED, 9, false, false);
   PegText("rs_v", x + w - 14, y + 252, StringFormat("%02d:%02d  (in %dh %02dm)", InpResetHour, InpResetMinute,
           (int)(sec / 3600), (int)((sec % 3600) / 60)), PEG_TEXT, 9, true, true);
   PegText("sc_t", x + 14, y + 274, "Guarding", PEG_MUTED, 9, false, false);
   PegText("sc_v", x + w - 14, y + 274, InpScope == SCOPE_ALL ? "all trades" : "magic " + IntegerToString(InpMagicFilter),
           PEG_TEXT, 9, true, true);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Expert initialization                                            |
//+------------------------------------------------------------------+
int OnInit(void)
  {
   if(InpResetHour < 0 || InpResetHour > 23 || InpResetMinute < 0 || InpResetMinute > 59)
     {
      Print("Reset time must be hour 0-23 and minute 0-59");
      return INIT_PARAMETERS_INCORRECT;
     }
   if(InpDailyLossPct < 0 || InpMaxLossPct < 0 || InpTargetPct < 0 || InpBufferPct < 0)
     {
      Print("Percent inputs cannot be negative");
      return INIT_PARAMETERS_INCORRECT;
     }

   g_currency = AccountInfoString(ACCOUNT_CURRENCY);
   g_gvPrefix = "PEG_" + IntegerToString(AccountInfoInteger(ACCOUNT_LOGIN)) + "_";
   if(InpResetLocks)
      GlobalVariablesDeleteAll(g_gvPrefix);

   g_guardTrade.SetDeviationInPoints(50);
   g_guardTrade.LogLevel(LOG_LEVEL_ERRORS);

//--- restore saved state
   double bal = AccountInfoDouble(ACCOUNT_BALANCE);
   double eq  = AccountInfoDouble(ACCOUNT_EQUITY);
   g_initialSize = (InpAccountSize > 0) ? InpAccountSize : SavedGet("init", bal);
   SavedSet("init", g_initialSize);
   g_peakEquity = MathMax(SavedGet("peak", g_initialSize), eq);
   SavedSet("peak", g_peakEquity);
   g_dayKey   = SavedGet("dkey", 0);
   g_dayBase  = SavedGet("dbase", bal);
   g_lockType = (int)SavedGet("lock", LOCK_NONE);

   if(InpCleanChart)
      StyleChart();
   GuardCheck();
   DrawPanel();
   EventSetMillisecondTimer(250);
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
//| Expert deinitialization                                          |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0, PEG_PFX);
   RestoreChart();
  }

//+------------------------------------------------------------------+
//| Chart events: move the panel when the chart is resized           |
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id == CHARTEVENT_CHART_CHANGE)
      DrawPanel();
  }

//+------------------------------------------------------------------+
//| Tick: check on every price change                                |
//+------------------------------------------------------------------+
void OnTick(void)
  {
   GuardCheck();
  }

//+------------------------------------------------------------------+
//| Timer: check 4 times per second and refresh the panel            |
//+------------------------------------------------------------------+
void OnTimer(void)
  {
   GuardCheck();
   static uint lastDraw = 0;
   if(GetTickCount() - lastDraw >= 500)
     {
      lastDraw = GetTickCount();
      DrawPanel();
     }
  }

//+------------------------------------------------------------------+
//| Trade events: react at once to a new trade while locked          |
//+------------------------------------------------------------------+
void OnTradeTransaction(const MqlTradeTransaction &trans,
                        const MqlTradeRequest &request,
                        const MqlTradeResult &result)
  {
   if(g_lockType != LOCK_NONE && InpBlockAfterLock &&
      (trans.type == TRADE_TRANSACTION_DEAL_ADD || trans.type == TRADE_TRANSACTION_ORDER_ADD))
      CloseEverything();
  }
//+------------------------------------------------------------------+

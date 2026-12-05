//+------------------------------------------------------------------+
//|                                             Lab_Prop_Monitor.mq5 |
//|                                       Laboratorio de Estrategias |
//+------------------------------------------------------------------+
#property copyright   "Laboratorio de Estrategias"
#property version     "1.00"
#property description "Free monitor for funded / prop-firm accounts: shows the room left before the daily loss limit"
#property description "and the maximum drawdown (static), and warns you with an alert when you get close."
#property description "Monitor only: it never opens, closes or blocks trades. It is an indicator, so it can share"
#property description "the chart with any Expert Advisor. Not financial advice. Past results do not guarantee future results."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input double InpInitialBalance = 0;     // Initial account size (0 = current balance on first run)
input double InpDailyLossPct   = 5.0;   // Daily loss limit (% of initial balance, 0 = off)
input double InpMaxDDPct       = 10.0;  // Max drawdown, static (% of initial balance, 0 = off)
input int    InpResetHour      = 0;     // Daily reset hour (server time)
input double InpWarnPct        = 70.0;  // Warn when this % of a limit is used
input bool   InpAlerts         = true;  // Show alerts
input int    InpX              = 15;    // Panel X position
input int    InpY              = 25;    // Panel Y position

#define PFX "LabPM_"
string   gv;            // global-variable prefix (per account)
double   g_initial;     // 0 until account data is available
double   g_dayStart;
datetime g_dayKey;
bool     g_ready;

//+------------------------------------------------------------------+
string GVName(string s) { return gv + s; }
double GVGet(string s, double def) { return GlobalVariableCheck(GVName(s)) ? GlobalVariableGet(GVName(s)) : def; }
void   GVSet(string s, double v) { GlobalVariableSet(GVName(s), v); }
bool   Flag(string s) { return GVGet(s, 0) > 0; }

datetime DayKey()
  {
   datetime t = TimeCurrent() - InpResetHour * 3600;
   return t - (t % 86400);
  }

//+------------------------------------------------------------------+
//| Result of the trades closed since 'from' (profit+swap+commission) |
//+------------------------------------------------------------------+
double ClosedSince(datetime from)
  {
   double s = 0;
   if(!HistorySelect(from, TimeCurrent() + 86400)) return 0;
   for(int i = HistoryDealsTotal() - 1; i >= 0; i--)
     {
      ulong t = HistoryDealGetTicket(i);
      if(t == 0) continue;
      long type = HistoryDealGetInteger(t, DEAL_TYPE);
      if(type != DEAL_TYPE_BUY && type != DEAL_TYPE_SELL) continue;   // skip deposits, withdrawals, credits
      s += HistoryDealGetDouble(t, DEAL_PROFIT) + HistoryDealGetDouble(t, DEAL_SWAP) +
           HistoryDealGetDouble(t, DEAL_COMMISSION) + HistoryDealGetDouble(t, DEAL_FEE);
     }
   return s;
  }

//+------------------------------------------------------------------+
//| Loads the saved state. Returns false while the account has no    |
//| data yet (terminal still connecting).                            |
//+------------------------------------------------------------------+
bool Prepare()
  {
   double bal = AccountInfoDouble(ACCOUNT_BALANCE);
   if(AccountInfoInteger(ACCOUNT_LOGIN) == 0 || bal <= 0 || TimeCurrent() == 0) return false;

   gv = PFX + IntegerToString(AccountInfoInteger(ACCOUNT_LOGIN)) + "_";
   if((bool)MQLInfoInteger(MQL_TESTER)) gv = PFX + "T_";

   g_initial = InpInitialBalance > 0 ? InpInitialBalance : GVGet("initial", bal);
   GVSet("initial", g_initial);

   g_dayKey   = (datetime)GVGet("daykey", 0);
   g_dayStart = GVGet("daystart", bal);
   datetime k = DayKey();
   if(k != g_dayKey)
     {
      // first run of this trading day: rebuild the balance at the day start from today's closed trades
      g_dayKey   = k;
      g_dayStart = bal - ClosedSince(k + InpResetHour * 3600);
      SaveDay();
     }
   return true;
  }

void SaveDay()
  {
   GVSet("daykey", (double)g_dayKey);
   GVSet("daystart", g_dayStart);
   GVSet("warnD", 0);
   GVSet("hitD", 0);
  }

void CheckNewDay()
  {
   datetime k = DayKey();
   if(k == g_dayKey) return;
   g_dayKey   = k;
   g_dayStart = MathMax(AccountInfoDouble(ACCOUNT_BALANCE), AccountInfoDouble(ACCOUNT_EQUITY));
   SaveDay();
  }

void Notify(string flag, string msg)
  {
   if(Flag(flag)) return;
   GVSet(flag, 1);
   Print("Lab Prop Monitor: ", msg);
   if(InpAlerts && !(bool)MQLInfoInteger(MQL_TESTER)) Alert("Lab Prop Monitor: ", msg);
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   g_ready = Prepare();
   EventSetTimer(1);
   Evaluate();
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason) { EventKillTimer(); ObjectsDeleteAll(0, PFX); }
void OnTimer() { Evaluate(); }

int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[], const double &open[],
                const double &high[], const double &low[], const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   Evaluate();
   return(rates_total);
  }

//+------------------------------------------------------------------+
void Evaluate()
  {
   if(!g_ready) g_ready = Prepare();
   if(!g_ready) { DrawWaiting(); return; }

   CheckNewDay();
   double eq = AccountInfoDouble(ACCOUNT_EQUITY);

   // ---- daily loss limit
   double dLim = g_initial * InpDailyLossPct / 100.0, dFloor = g_dayStart - dLim, dUsed = 0;
   if(dLim > 0)
     {
      dUsed = (g_dayStart - eq) / dLim * 100.0;
      if(dUsed >= 100.0)           Notify("hitD", "DAILY LOSS LIMIT REACHED. This tool only monitors: it does not close trades.");
      else if(dUsed >= InpWarnPct) Notify("warnD", "Daily loss " + DoubleToString(dUsed, 0) + "% used.");
     }
   // ---- maximum drawdown (static, from the initial balance)
   double ddLim = g_initial * InpMaxDDPct / 100.0, ddFloor = g_initial - ddLim, ddUsed = 0;
   if(ddLim > 0)
     {
      ddUsed = (g_initial - eq) / ddLim * 100.0;
      if(ddUsed >= 100.0)           Notify("hitM", "MAXIMUM DRAWDOWN REACHED. This tool only monitors: it does not close trades.");
      else if(ddUsed >= InpWarnPct) Notify("warnM", "Max drawdown " + DoubleToString(ddUsed, 0) + "% used.");
      else if(ddUsed < InpWarnPct - 10.0) { GVSet("warnM", 0); GVSet("hitM", 0); }   // recovered: warn again next time
     }

   int state = 0;                                                    // 0 ok, 1 warning, 2 limit reached
   if((dLim > 0 && dUsed >= InpWarnPct) || (ddLim > 0 && ddUsed >= InpWarnPct)) state = 1;
   if((dLim > 0 && dUsed >= 100.0) || (ddLim > 0 && ddUsed >= 100.0)) state = 2;

   DrawPanel(eq, dLim, dFloor, dUsed, ddLim, ddFloor, ddUsed, state);
  }

//+------------------------------------------------------------------+
void Label(string name, int x, int y, string text, color c, int size = 9, string font = "Arial")
  {
   string n = PFX + name;
   if(ObjectFind(0, n) < 0)
     {
      ObjectCreate(0, n, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, n, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, n, OBJPROP_COLOR, c);
   ObjectSetInteger(0, n, OBJPROP_FONTSIZE, size);
   ObjectSetString(0, n, OBJPROP_FONT, font);
   ObjectSetString(0, n, OBJPROP_TEXT, text);
  }

void Background(int height, color border)
  {
   string bg = PFX + "BG";
   if(ObjectFind(0, bg) < 0) ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   ObjectSetInteger(0, bg, OBJPROP_XDISTANCE, InpX);
   ObjectSetInteger(0, bg, OBJPROP_YDISTANCE, InpY);
   ObjectSetInteger(0, bg, OBJPROP_XSIZE, 270);
   ObjectSetInteger(0, bg, OBJPROP_YSIZE, height);
   ObjectSetInteger(0, bg, OBJPROP_BGCOLOR, C'15,23,32');
   ObjectSetInteger(0, bg, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, bg, OBJPROP_COLOR, border);
   ObjectSetInteger(0, bg, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, bg, OBJPROP_HIDDEN, true);
  }

string Money(double v) { return DoubleToString(v, 2) + " " + AccountInfoString(ACCOUNT_CURRENCY); }

void DrawWaiting()
  {
   Background(60, C'138,152,165');
   Label("T", InpX + 10, InpY + 8,  "LAB PROP MONITOR", C'46,196,182', 10, "Arial Bold");
   Label("S", InpX + 10, InpY + 32, "Waiting for account data...", C'232,238,242');
   ChartRedraw(0);
  }

void DrawPanel(double eq, double dLim, double dFloor, double dUsed, double ddLim, double ddFloor, double ddUsed, int state)
  {
   color txt = C'232,238,242', acc = C'46,196,182', warn = C'255,179,71', bad = C'255,93,93';
   color sc = state == 2 ? bad : (state == 1 ? warn : acc);
   string st = state == 2 ? "LIMIT REACHED" : (state == 1 ? "WARNING - close to a limit" : "OK - inside the limits");
   Background(182, sc);

   int x = InpX + 10, y = InpY + 8;
   Label("T", x, y,       "LAB PROP MONITOR", acc, 10, "Arial Bold");
   Label("S", x, y + 24,  st, sc, 10, "Arial Bold");
   Label("E", x, y + 50,  "Equity:  " + Money(eq), txt);
   Label("P", x, y + 68,  "Today P/L:  " + Money(eq - g_dayStart), (eq - g_dayStart) >= 0 ? acc : bad);
   if(dLim > 0)
      Label("D", x, y + 92, "Daily room:  " + Money(MathMax(0, eq - dFloor)) + "  (" + DoubleToString(MathMax(0, dUsed), 0) + "% used)",
            dUsed >= 100.0 ? bad : (dUsed >= InpWarnPct ? warn : txt));
   else Label("D", x, y + 92, "Daily limit:  off", txt);
   if(ddLim > 0)
     {
      Label("M", x, y + 110, "DD room:  " + Money(MathMax(0, eq - ddFloor)) + "  (" + DoubleToString(MathMax(0, ddUsed), 0) + "% used)",
            ddUsed >= 100.0 ? bad : (ddUsed >= InpWarnPct ? warn : txt));
      Label("F", x, y + 128, "DD floor:  " + Money(ddFloor), txt);
     }
   else
     {
      Label("M", x, y + 110, "Max drawdown:  off", txt);
      Label("F", x, y + 128, " ", txt);
     }
   Label("B", x, y + 152, "Monitor only: it does not close trades", C'138,152,165', 8);
   ChartRedraw(0);
  }
//+------------------------------------------------------------------+

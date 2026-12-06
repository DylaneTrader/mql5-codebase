//+------------------------------------------------------------------+
//|                                           PropFirmGuardPanel.mq5 |
//|                                             Red Trading Algo Lab |
//|                  https://www.mql5.com/en/users/redouanemoundji   |
//+------------------------------------------------------------------+
//| Free panel that shows the main prop firm rules live on the chart: |
//|  - daily loss used and room left before the daily limit           |
//|  - total loss used and room left before the account floor         |
//|  - progress towards the profit target                              |
//| Optional alerts when a share of a limit is used.                  |
//|                                                                    |
//| DISPLAY ONLY: this indicator never opens, modifies or closes      |
//| any trade. Always check the exact rules of your own prop firm.    |
//+------------------------------------------------------------------+
#property copyright   "Red Trading Algo Lab"
#property link        "https://www.mql5.com/en/users/redouanemoundji"
#property version     "1.00"
#property description "Shows prop firm rules live on the chart: daily loss, max loss and profit target."
#property description "Display only: this indicator never opens, modifies or closes trades."
#property indicator_chart_window
#property indicator_plots 0

input group "Account rules"
input double InpInitialBalance = 100000.0; // Initial account size (0 = balance when the panel starts)
input double InpDailyLossPct   = 5.0;      // Max daily loss, % of initial size
input double InpMaxLossPct     = 10.0;     // Max total loss, % of initial size
input double InpTargetPct      = 10.0;     // Profit target, % of initial size (0 = hidden)
input int    InpResetHour      = 0;        // Daily reset hour (server time, 0-23)

input group "Alerts"
input double InpWarnPct        = 80.0;     // Warn when this % of a limit is used
input bool   InpPopup          = true;     // Popup alert
input bool   InpPush           = false;    // Push notification to the phone

input group "Display"
input ENUM_BASE_CORNER InpCorner = CORNER_LEFT_UPPER; // Panel corner
input int    InpX              = 12;       // Horizontal offset (pixels)
input int    InpY              = 28;       // Vertical offset (pixels)
input int    InpFontSize       = 10;       // Font size
enum ENUM_PFGP_THEME
  {
   THEME_AUTO  = 0, // Auto (follows the chart background)
   THEME_DARK  = 1, // Dark panel
   THEME_LIGHT = 2  // Light panel
  };
input ENUM_PFGP_THEME InpTheme = THEME_AUTO; // Panel theme

#define PFX   "PFGP_"
#define LINES 8

double   g_initial    = 0.0;
datetime g_dayKey     = 0;
bool     g_dailyWarn  = false;
bool     g_dailyBreak = false;
bool     g_maxWarn    = false;
bool     g_maxBreak   = false;
color    InpBackground, InpBorder, InpTextColor, InpOkColor, InpWarnColor, InpDangerColor;

//+------------------------------------------------------------------+
//| Colors readable on both dark and light charts                    |
//+------------------------------------------------------------------+
void SetTheme()
  {
   bool dark;
   if(InpTheme == THEME_DARK)       dark = true;
   else if(InpTheme == THEME_LIGHT) dark = false;
   else
     {
      color bg = (color)ChartGetInteger(0, CHART_COLOR_BACKGROUND);
      int r = (int)(bg & 0xFF), g = (int)((bg >> 8) & 0xFF), b = (int)((bg >> 16) & 0xFF);
      dark = (0.299 * r + 0.587 * g + 0.114 * b) < 128.0;
     }
   if(dark)
     {
      InpBackground  = C'38,44,56';
      InpBorder      = C'140,150,165';
      InpTextColor   = C'240,242,245';
      InpOkColor     = C'80,220,120';
      InpWarnColor   = C'255,190,60';
      InpDangerColor = C'255,95,95';
     }
   else
     {
      InpBackground  = C'250,250,252';
      InpBorder      = C'90,98,110';
      InpTextColor   = C'25,28,34';
      InpOkColor     = C'0,128,60';
      InpWarnColor   = C'190,110,0';
      InpDangerColor = C'200,30,30';
     }
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpDailyLossPct <= 0 || InpMaxLossPct <= 0 || InpResetHour < 0 || InpResetHour > 23 ||
      InpWarnPct <= 0 || InpWarnPct > 100 || InpTargetPct < 0)
     {
      Print("PropFirmGuardPanel: invalid inputs, please check the settings.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   g_initial = (InpInitialBalance > 0) ? InpInitialBalance : AccountInfoDouble(ACCOUNT_BALANCE);
   SetTheme();
   CreatePanel();
   EventSetTimer(1);
   UpdatePanel();
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0, PFX);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[],
                const double &open[], const double &high[], const double &low[], const double &close[],
                const long &tick_volume[], const long &volume[], const int &spread[])
  {
   UpdatePanel();
   return(rates_total);
  }

void OnTimer() { UpdatePanel(); }

//+------------------------------------------------------------------+
//| Start of the current trading day (server time)                   |
//+------------------------------------------------------------------+
datetime DayStart()
  {
   datetime now = TimeTradeServer();
   MqlDateTime s;
   TimeToStruct(now, s);
   s.hour = InpResetHour; s.min = 0; s.sec = 0;
   datetime start = StructToTime(s);
   if(start > now) start -= 86400;
   return(start);
  }

//+------------------------------------------------------------------+
//| Closed trading result since the start of the day                 |
//| (profit + swap + commission + fee, deposits excluded)            |
//+------------------------------------------------------------------+
double ClosedToday(datetime from)
  {
   double sum = 0.0;
   if(!HistorySelect(from, TimeTradeServer() + 60)) return(0.0);
   int n = HistoryDealsTotal();
   for(int i = 0; i < n; i++)
     {
      ulong tk = HistoryDealGetTicket(i);
      if(tk == 0) continue;
      long type = HistoryDealGetInteger(tk, DEAL_TYPE);
      if(type != DEAL_TYPE_BUY && type != DEAL_TYPE_SELL) continue;
      sum += HistoryDealGetDouble(tk, DEAL_PROFIT) + HistoryDealGetDouble(tk, DEAL_SWAP)
           + HistoryDealGetDouble(tk, DEAL_COMMISSION) + HistoryDealGetDouble(tk, DEAL_FEE);
     }
   return(sum);
  }

//+------------------------------------------------------------------+
void CreatePanel()
  {
   int lineH  = InpFontSize * 2 + 2;
   int width  = InpFontSize * 58;
   int height = lineH * LINES + 14;
   string bg = PFX + "bg";
   ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   ObjectSetInteger(0, bg, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, bg, OBJPROP_XDISTANCE, InpX);
   ObjectSetInteger(0, bg, OBJPROP_YDISTANCE, InpY);
   ObjectSetInteger(0, bg, OBJPROP_XSIZE, width);
   ObjectSetInteger(0, bg, OBJPROP_YSIZE, height);
   ObjectSetInteger(0, bg, OBJPROP_BGCOLOR, InpBackground);
   ObjectSetInteger(0, bg, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, bg, OBJPROP_COLOR, InpBorder);
   ObjectSetInteger(0, bg, OBJPROP_WIDTH, 2);
   ObjectSetInteger(0, bg, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, bg, OBJPROP_HIDDEN, true);
   for(int i = 0; i < LINES; i++)
     {
      string nm = PFX + "l" + IntegerToString(i);
      ObjectCreate(0, nm, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, nm, OBJPROP_CORNER, InpCorner);
      ObjectSetInteger(0, nm, OBJPROP_XDISTANCE, InpX + 10);
      ObjectSetInteger(0, nm, OBJPROP_YDISTANCE, InpY + 8 + i * lineH);
      ObjectSetInteger(0, nm, OBJPROP_FONTSIZE, InpFontSize);
      ObjectSetString(0, nm, OBJPROP_FONT, (i == 0) ? "Arial Bold" : "Consolas");
      ObjectSetInteger(0, nm, OBJPROP_COLOR, InpTextColor);
      ObjectSetInteger(0, nm, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, nm, OBJPROP_HIDDEN, true);
      if(InpCorner == CORNER_LEFT_LOWER || InpCorner == CORNER_RIGHT_LOWER)
         ObjectSetInteger(0, nm, OBJPROP_YDISTANCE, InpY + height - 8 - i * lineH);
      if(InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER)
         ObjectSetInteger(0, nm, OBJPROP_XDISTANCE, InpX + width - 10);
     }
   if(InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER)
      ObjectSetInteger(0, bg, OBJPROP_XDISTANCE, InpX + width);
   if(InpCorner == CORNER_LEFT_LOWER || InpCorner == CORNER_RIGHT_LOWER)
      ObjectSetInteger(0, bg, OBJPROP_YDISTANCE, InpY + height);
  }

//+------------------------------------------------------------------+
void SetLine(int i, string text, color clr)
  {
   string nm = PFX + "l" + IntegerToString(i);
   ObjectSetString(0, nm, OBJPROP_TEXT, text);
   ObjectSetInteger(0, nm, OBJPROP_COLOR, clr);
  }

color LevelColor(double usedPct)
  {
   if(usedPct >= 100.0)      return(InpDangerColor);
   if(usedPct >= InpWarnPct) return(InpWarnColor);
   return(InpOkColor);
  }

string Money(double v) { return(DoubleToString(v, 2)); }

string Bar(double pct)
  {
   int filled = (int)MathRound(MathMax(0.0, MathMin(100.0, pct)) / 10.0);
   string s = "[";
   for(int i = 0; i < 10; i++) s += (i < filled) ? "#" : ".";
   return(s + "]");
  }

void Notify(string msg)
  {
   string full = "PropFirmGuardPanel " + AccountInfoString(ACCOUNT_SERVER) + " #" +
                 IntegerToString(AccountInfoInteger(ACCOUNT_LOGIN)) + ": " + msg;
   if(InpPopup) Alert(full);
   if(InpPush)  SendNotification(full);
   Print(full);
  }

//+------------------------------------------------------------------+
void UpdatePanel()
  {
   datetime start = DayStart();
   if(start != g_dayKey)
     {
      g_dayKey = start;
      g_dailyWarn = false;
      g_dailyBreak = false;
     }

   double balance  = AccountInfoDouble(ACCOUNT_BALANCE);
   double equity   = AccountInfoDouble(ACCOUNT_EQUITY);
   double startBal = balance - ClosedToday(start);

   // daily loss: equity must stay above start-of-day balance minus X % of the initial size
   double dAllowed = g_initial * InpDailyLossPct / 100.0;
   double dUsed    = MathMax(0.0, startBal - equity);
   double dPct     = dUsed / dAllowed * 100.0;
   double dRoom    = equity - (startBal - dAllowed);

   // total loss: equity must stay above the initial size minus Y %
   double mAllowed = g_initial * InpMaxLossPct / 100.0;
   double mFloor   = g_initial - mAllowed;
   double mUsed    = MathMax(0.0, g_initial - equity);
   double mPct     = mUsed / mAllowed * 100.0;
   double mRoom    = equity - mFloor;

   SetLine(0, "PROP FIRM GUARD", InpTextColor);
   SetLine(1, StringFormat("Equity     %s   Balance %s", Money(equity), Money(balance)), InpTextColor);
   SetLine(2, StringFormat("Daily loss %s %5.1f%%  room %s", Bar(dPct), dPct, Money(dRoom)), LevelColor(dPct));
   SetLine(3, StringFormat("           used %s / %s", Money(dUsed), Money(dAllowed)), LevelColor(dPct));
   SetLine(4, StringFormat("Max loss   %s %5.1f%%  room %s", Bar(mPct), mPct, Money(mRoom)), LevelColor(mPct));
   SetLine(5, StringFormat("           floor %s", Money(mFloor)), LevelColor(mPct));
   if(InpTargetPct > 0)
     {
      double tAmount = g_initial * InpTargetPct / 100.0;
      double tPct    = (equity - g_initial) / tAmount * 100.0;
      SetLine(6, StringFormat("Target     %s %5.1f%%  (%s)", Bar(tPct), tPct, Money(g_initial + tAmount)),
              tPct >= 100.0 ? InpOkColor : InpTextColor);
     }
   else
      SetLine(6, " ", InpTextColor);
   SetLine(7, StringFormat("Day start  %s   start bal %s",
                           TimeToString(start, TIME_DATE | TIME_MINUTES), Money(startBal)), InpTextColor);

   // alerts, once per day for the daily limit, once per session for the total limit
   if(!g_dailyWarn && dPct >= InpWarnPct && dPct < 100.0)
     { g_dailyWarn = true; Notify(StringFormat("%.0f%% of the daily loss limit used (room %s).", dPct, Money(dRoom))); }
   if(!g_dailyBreak && dPct >= 100.0)
     { g_dailyBreak = true; Notify("DAILY LOSS LIMIT REACHED."); }
   if(!g_maxWarn && mPct >= InpWarnPct && mPct < 100.0)
     { g_maxWarn = true; Notify(StringFormat("%.0f%% of the max loss limit used (room %s).", mPct, Money(mRoom))); }
   if(!g_maxBreak && mPct >= 100.0)
     { g_maxBreak = true; Notify("MAX LOSS LIMIT REACHED."); }

   ChartRedraw();
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//|                                               DailyLossMeter.mq5 |
//|                          Copyright 2026, Abderrazak Abderrahmani |
//|                           https://www.mql5.com/en/users/zizou007 |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Abderrazak Abderrahmani"
#property link        "https://www.mql5.com/en/users/zizou007"
#property version     "1.00"
#property description "Shows how much of today's loss allowance is used, measured the way prop-firm daily loss rules work."
#property description "Counts closed P/L, commission, swap and floating P/L since the daily reset (server time)."
#property description "Display only: it never opens, modifies or closes trades."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

#define DLM_PREFIX    "DLM_"
#define DLM_FONT      "Arial"
#define DLM_FONT_BOLD "Arial Bold"
#define DLM_ROWS      12
#define DLM_ROW_BAR   7

//--- what the daily limit is measured from
enum ENUM_DLM_BASE
  {
   DLM_BASE_BALANCE = 0, // Balance at the daily reset
   DLM_BASE_EQUITY  = 1, // Equity at the daily reset
   DLM_BASE_HIGHER  = 2  // Higher of balance and equity at the reset
  };

//--- inputs
input group "Daily loss rule"
input double           InpLimitPercent   = 5.0;               // Daily loss limit, % of base
input double           InpLimitMoney     = 0.0;               // Fixed daily loss limit in account currency (0 = use %)
input ENUM_DLM_BASE    InpBase           = DLM_BASE_BALANCE;  // Base for the limit
input int              InpResetHour      = 0;                 // Daily reset hour, server time (0-23)

input group "Warnings"
input double           InpCautionPercent = 50.0;              // Orange from this % of the limit
input double           InpWarnPercent    = 80.0;              // Red and alert from this % of the limit
input bool             InpAlerts         = true;              // Pop-up alerts
input bool             InpPush           = false;             // Push notifications to MetaTrader mobile

input group "Panel"
input ENUM_BASE_CORNER InpCorner         = CORNER_LEFT_UPPER; // Panel corner
input int              InpOffsetX        = 12;                // Horizontal offset, px
input int              InpOffsetY        = 30;                // Vertical offset, px
input int              InpFontSize       = 9;                 // Font size
input color            InpBgColor        = C'24,26,32';       // Background
input color            InpTextColor      = clrWhiteSmoke;     // Values
input color            InpLabelColor     = clrDarkGray;       // Labels and frame
input color            InpOkColor        = clrMediumSeaGreen; // Below the caution level
input color            InpCautionColor   = clrOrange;         // From the caution level
input color            InpDangerColor    = clrRed;            // From the warning level

//--- state
datetime g_dayStart      = 0;     // start of the current trading day (server time)
double   g_equityAtReset = 0.0;   // equity without credit, recorded at the reset
bool     g_haveEquity    = false; // true when g_equityAtReset is known for today
bool     g_warnAlerted   = false; // warning alert already sent today
bool     g_limitAlerted  = false; // limit alert already sent today
//--- layout
double   g_scale  = 1.0;
int      g_lineH  = 18;
int      g_pad    = 8;
int      g_panelW = 300;
int      g_barW   = 0;
int      g_chartW = 0;
int      g_chartH = 0;

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- check inputs
   if(InpLimitMoney < 0.0 || (InpLimitMoney == 0.0 && (InpLimitPercent <= 0.0 || InpLimitPercent >= 100.0)))
     {
      Print("Daily Loss Meter: set a daily limit between 0 and 100 %, or a fixed amount above 0.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpResetHour < 0 || InpResetHour > 23)
     {
      Print("Daily Loss Meter: the reset hour must be between 0 and 23.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpCautionPercent <= 0.0 || InpWarnPercent <= InpCautionPercent || InpWarnPercent > 100.0)
     {
      Print("Daily Loss Meter: use 0 < caution level < warning level <= 100.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpFontSize < 6 || InpFontSize > 20)
     {
      Print("Daily Loss Meter: the font size must be between 6 and 20.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   IndicatorSetString(INDICATOR_SHORTNAME, "Daily Loss Meter");
//--- reset the state; the equity recorded at the reset is restored from a global variable
   g_dayStart     = 0;
   g_haveEquity   = false;
   g_warnAlerted  = false;
   g_limitAlerted = false;
//--- panel size follows the screen DPI and the font size
   int dpi = TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   if(dpi <= 0)
      dpi = 96;
   g_scale  = dpi / 96.0 * InpFontSize / 9.0;
   g_lineH  = (int)MathRound(18.0 * g_scale);
   g_pad    = (int)MathRound(8.0 * g_scale);
   g_panelW = (int)MathRound(300.0 * g_scale);
   BuildPanel();
   UpdateMeter();
   if(!EventSetTimer(1))
      Print("Daily Loss Meter: timer not available, the panel updates on new ticks only.");
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0, DLM_PREFIX);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
  {
   UpdateMeter();
   return(rates_total);
  }
//+------------------------------------------------------------------+
//| Timer: keeps the panel current when no ticks arrive              |
//+------------------------------------------------------------------+
void OnTimer()
  {
   UpdateMeter();
  }
//+------------------------------------------------------------------+
//| Chart events: rebuild the panel when the chart is resized        |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
  {
   if(id != CHARTEVENT_CHART_CHANGE)
      return;
   int w = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
   int h = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS, 0);
   if(w != g_chartW || h != g_chartH)
     {
      BuildPanel();
      UpdateMeter();
     }
  }
//+------------------------------------------------------------------+
//| Main calculation and panel update                                |
//+------------------------------------------------------------------+
void UpdateMeter()
  {
   long   login   = AccountInfoInteger(ACCOUNT_LOGIN);
   double balance = AccountInfoDouble(ACCOUNT_BALANCE);
   if(login == 0 || balance <= 0.0)
     {
      ShowWaiting();
      return;
     }
   double   netEquity = AccountInfoDouble(ACCOUNT_EQUITY) - AccountInfoDouble(ACCOUNT_CREDIT);
   string   currency  = AccountInfoString(ACCOUNT_CURRENCY);
   datetime now       = TimeTradeServer();
   datetime dayStart  = DayStart(now);
//--- new trading day: reset the alerts and look for the equity recorded at the reset
   if(dayStart != g_dayStart)
     {
      bool crossedReset = (g_dayStart != 0);
      g_dayStart     = dayStart;
      g_warnAlerted  = false;
      g_limitAlerted = false;
      g_haveEquity   = false;
      string gvName = SnapshotName(login, dayStart);
      if(GlobalVariableCheck(gvName))
        {
         g_equityAtReset = GlobalVariableGet(gvName);
         g_haveEquity    = true;
        }
      else
         if(crossedReset)
           {
            //--- the indicator was running when the reset passed, so this is the equity at the reset
            g_equityAtReset = netEquity;
            g_haveEquity    = true;
            GlobalVariableSet(gvName, netEquity);
           }
     }
//--- today's deals
   double closedPL = 0.0;
   double cashFlow = 0.0;
   if(!ReadTodayDeals(dayStart, closedPL, cashFlow))
      return;
   double balanceAtReset = balance - closedPL - cashFlow;
   double floatingPL     = FloatingPL();
//--- base and limit
   double base     = balanceAtReset;
   bool   fallback = false;
   if(InpBase != DLM_BASE_BALANCE)
     {
      if(g_haveEquity)
         base = (InpBase == DLM_BASE_EQUITY) ? g_equityAtReset : MathMax(balanceAtReset, g_equityAtReset);
      else
         fallback = true;
     }
//--- deposits and withdrawals made today belong to the base, not to the P/L
//--- (this also covers an account that was funded after today's reset)
   base += cashFlow;
   double limit       = (InpLimitMoney > 0.0) ? InpLimitMoney : base * InpLimitPercent / 100.0;
   double equityFloor = base - limit;  // equity must stay above this level
   double rawLoss     = base - netEquity;
   double loss        = MathMax(rawLoss, 0.0);
   double usedPct     = (limit > 0.0) ? loss / limit * 100.0 : 0.0;
   double room        = netEquity - equityFloor;
   color  stateColor  = StateColor(usedPct);
//--- panel
   SetRow(0, "Daily Loss Meter", StateText(usedPct), stateColor, InpTextColor);
   SetRow(1, "Day start (server)", TimeToString(dayStart, TIME_DATE | TIME_MINUTES), InpTextColor, InpLabelColor);
   SetRow(2, BaseLabel(fallback), FormatMoney(base) + " " + currency, InpTextColor, InpLabelColor);
   SetRow(3, LimitLabel(), FormatMoney(limit), InpTextColor, InpLabelColor);
   SetRow(4, "Closed P/L today", FormatSigned(closedPL), PnlColor(closedPL), InpLabelColor);
   SetRow(5, "Floating P/L", FormatSigned(floatingPL), PnlColor(floatingPL), InpLabelColor);
   SetRow(6, "Loss today", FormatMoney(loss), stateColor, InpLabelColor);
   SetBar(usedPct, stateColor);
   SetRow(8, "Limit used", DoubleToString(usedPct, 1) + " %", stateColor, InpLabelColor);
   SetRow(9, "Left before limit", FormatMoney(room), stateColor, InpLabelColor);
   SetRow(10, "Equity floor", FormatMoney(equityFloor), InpTextColor, InpLabelColor);
   if(fallback)
      SetRow(11, "Equity at reset not recorded", "using balance", InpCautionColor, InpCautionColor);
   else
      SetRow(11, "Server time", TimeToString(now, TIME_SECONDS), InpLabelColor, InpLabelColor);
   CheckAlerts(login, usedPct, loss, limit, currency);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//| Start of the current trading day for the reset hour              |
//+------------------------------------------------------------------+
datetime DayStart(const datetime serverTime)
  {
   MqlDateTime dt;
   TimeToStruct(serverTime, dt);
   dt.hour = InpResetHour;
   dt.min  = 0;
   dt.sec  = 0;
   datetime start = StructToTime(dt);
   if(start > serverTime)
      start -= 86400;
   return(start);
  }
//+------------------------------------------------------------------+
//| Name of the global variable that stores equity at the reset      |
//+------------------------------------------------------------------+
string SnapshotName(const long login, const datetime resetTime)
  {
   return("DLM_" + IntegerToString(login) + "_" + IntegerToString((long)resetTime));
  }
//+------------------------------------------------------------------+
//| Sums today's deals: trading result and deposits/withdrawals      |
//+------------------------------------------------------------------+
bool ReadTodayDeals(const datetime from, double &closedPL, double &cashFlow)
  {
   closedPL = 0.0;
   cashFlow = 0.0;
   if(!HistorySelect(from, TimeTradeServer() + 86400))
      return(false);
   int total = HistoryDealsTotal();
   for(int i = 0; i < total; i++)
     {
      ulong ticket = HistoryDealGetTicket(i);
      if(ticket == 0)
         continue;
      if((datetime)HistoryDealGetInteger(ticket, DEAL_TIME) < from)
         continue;
      ENUM_DEAL_TYPE dealType = (ENUM_DEAL_TYPE)HistoryDealGetInteger(ticket, DEAL_TYPE);
      //--- credit does not change the balance
      if(dealType == DEAL_TYPE_CREDIT)
         continue;
      double amount = HistoryDealGetDouble(ticket, DEAL_PROFIT)
                      + HistoryDealGetDouble(ticket, DEAL_SWAP)
                      + HistoryDealGetDouble(ticket, DEAL_COMMISSION)
                      + HistoryDealGetDouble(ticket, DEAL_FEE);
      //--- deposits, withdrawals, corrections and bonuses are cash flows, not trading P/L
      if(dealType == DEAL_TYPE_BALANCE || dealType == DEAL_TYPE_CORRECTION || dealType == DEAL_TYPE_BONUS)
         cashFlow += amount;
      else
         closedPL += amount;
     }
   return(true);
  }
//+------------------------------------------------------------------+
//| Floating P/L of all open positions (profit and swap)             |
//+------------------------------------------------------------------+
double FloatingPL()
  {
   double sum = 0.0;
   int total = PositionsTotal();
   for(int i = 0; i < total; i++)
     {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0)
         continue;
      sum += PositionGetDouble(POSITION_PROFIT) + PositionGetDouble(POSITION_SWAP);
     }
   return(sum);
  }
//+------------------------------------------------------------------+
//| Alerts: once at the warning level and once at the limit per day  |
//+------------------------------------------------------------------+
void CheckAlerts(const long login, const double usedPct, const double loss, const double limit, const string currency)
  {
   if(!InpAlerts && !InpPush)
      return;
   string msg = "";
   if(usedPct >= 100.0 && !g_limitAlerted)
     {
      g_limitAlerted = true;
      g_warnAlerted  = true;
      msg = "daily loss limit reached";
     }
   else
      if(usedPct >= InpWarnPercent && !g_warnAlerted)
        {
         g_warnAlerted = true;
         msg = DoubleToString(usedPct, 1) + "% of the daily loss limit used";
        }
   if(msg == "")
      return;
   msg = "Daily Loss Meter, account " + IntegerToString(login) + ": " + msg +
         " (loss " + FormatMoney(loss) + " of " + FormatMoney(limit) + " " + currency + ").";
   if(InpAlerts)
      Alert(msg);
   if(InpPush && !SendNotification(msg))
      Print("Daily Loss Meter: push notification failed, error ", GetLastError());
  }
//+------------------------------------------------------------------+
//| State text from the share of the limit used                      |
//+------------------------------------------------------------------+
string StateText(const double usedPct)
  {
   if(usedPct >= 100.0)
      return("LIMIT REACHED");
   if(usedPct >= InpWarnPercent)
      return("WARNING");
   if(usedPct >= InpCautionPercent)
      return("CAUTION");
   return("OK");
  }
//+------------------------------------------------------------------+
//| State colour from the share of the limit used                    |
//+------------------------------------------------------------------+
color StateColor(const double usedPct)
  {
   if(usedPct >= InpWarnPercent)
      return(InpDangerColor);
   if(usedPct >= InpCautionPercent)
      return(InpCautionColor);
   return(InpOkColor);
  }
//+------------------------------------------------------------------+
//| Colour for a profit or loss value                                |
//+------------------------------------------------------------------+
color PnlColor(const double value)
  {
   double v = NormalizeDouble(value, 2);
   if(v > 0.0)
      return(InpOkColor);
   if(v < 0.0)
      return(InpDangerColor);
   return(InpTextColor);
  }
//+------------------------------------------------------------------+
//| Label for the base row                                           |
//+------------------------------------------------------------------+
string BaseLabel(const bool fallback)
  {
   if(fallback || InpBase == DLM_BASE_BALANCE)
      return("Base: balance at reset");
   if(InpBase == DLM_BASE_EQUITY)
      return("Base: equity at reset");
   return("Base: higher at reset");
  }
//+------------------------------------------------------------------+
//| Label for the daily limit row                                    |
//+------------------------------------------------------------------+
string LimitLabel()
  {
   if(InpLimitMoney > 0.0)
      return("Daily limit (fixed)");
   return("Daily limit (" + DoubleToString(InpLimitPercent, 1) + "% of base)");
  }
//+------------------------------------------------------------------+
//| Money formatting with thousands separators                       |
//+------------------------------------------------------------------+
string FormatMoney(const double value)
  {
   double v        = NormalizeDouble(value, 2);
   string sign     = (v < 0.0) ? "-" : "";
   string digits   = DoubleToString(MathAbs(v), 2);
   int    dot      = StringFind(digits, ".");
   string intPart  = (dot >= 0) ? StringSubstr(digits, 0, dot) : digits;
   string fracPart = (dot >= 0) ? StringSubstr(digits, dot) : "";
   string grouped  = "";
   int    len      = StringLen(intPart);
   for(int i = 0; i < len; i++)
     {
      grouped += StringSubstr(intPart, i, 1);
      int rest = len - i - 1;
      if(rest > 0 && rest % 3 == 0)
         grouped += ",";
     }
   return(sign + grouped + fracPart);
  }
//+------------------------------------------------------------------+
//| Money formatting with a plus sign for profits                    |
//+------------------------------------------------------------------+
string FormatSigned(const double value)
  {
   if(NormalizeDouble(value, 2) > 0.0)
      return("+" + FormatMoney(value));
   return(FormatMoney(value));
  }
//+------------------------------------------------------------------+
//| Creates the panel objects                                        |
//+------------------------------------------------------------------+
void BuildPanel()
  {
   ObjectsDeleteAll(0, DLM_PREFIX);
   g_chartW = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
   g_chartH = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS, 0);
   int panelH = 2 * g_pad + DLM_ROWS * g_lineH;
   int x = InpOffsetX;
   int y = InpOffsetY;
   if(InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER)
      x = g_chartW - g_panelW - InpOffsetX;
   if(InpCorner == CORNER_LEFT_LOWER || InpCorner == CORNER_RIGHT_LOWER)
      y = g_chartH - panelH - InpOffsetY;
   if(x < 0)
      x = 0;
   if(y < 0)
      y = 0;
//--- background and frame
   CreateRect(DLM_PREFIX + "bg", x, y, g_panelW, panelH, InpBgColor, InpLabelColor);
//--- rows: label on the left, value on the right; one row holds the progress bar
   for(int row = 0; row < DLM_ROWS; row++)
     {
      int rowY = y + g_pad + row * g_lineH;
      if(row == DLM_ROW_BAR)
        {
         int barX  = x + g_pad;
         int barH  = (int)MathRound(g_lineH * 0.5);
         int barY  = rowY + (g_lineH - barH) / 2;
         g_barW    = g_panelW - 2 * g_pad;
         int markX = barX + (int)MathRound(g_barW * InpWarnPercent / 100.0);
         CreateRect(DLM_PREFIX + "barbg", barX, barY, g_barW, barH, InpBgColor, InpLabelColor);
         CreateRect(DLM_PREFIX + "barfill", barX, barY, 1, barH, InpOkColor, InpOkColor);
         CreateRect(DLM_PREFIX + "barmark", markX, barY - 2, 2, barH + 4, InpTextColor, InpTextColor);
         continue;
        }
      string font     = (row == 0) ? DLM_FONT_BOLD : DLM_FONT;
      color  keyColor = (row == 0) ? InpTextColor : InpLabelColor;
      CreateLabel(DLM_PREFIX + "k" + IntegerToString(row), x + g_pad, rowY, ANCHOR_LEFT_UPPER, font, keyColor);
      CreateLabel(DLM_PREFIX + "v" + IntegerToString(row), x + g_panelW - g_pad, rowY, ANCHOR_RIGHT_UPPER, font, InpTextColor);
     }
  }
//+------------------------------------------------------------------+
//| Creates a rectangle label (background, bar, marker)              |
//+------------------------------------------------------------------+
bool CreateRect(const string name, const int x, const int y, const int w, const int h, const color bg, const color border)
  {
   if(!ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0))
      return(false);
   ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, bg);
   ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, name, OBJPROP_COLOR, border);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, name, OBJPROP_BACK, false);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   return(true);
  }
//+------------------------------------------------------------------+
//| Creates a text label                                             |
//+------------------------------------------------------------------+
bool CreateLabel(const string name, const int x, const int y, const ENUM_ANCHOR_POINT anchor, const string font, const color clr)
  {
   if(!ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0))
      return(false);
   ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
   ObjectSetString(0, name, OBJPROP_FONT, font);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpFontSize);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetString(0, name, OBJPROP_TEXT, " ");
   ObjectSetInteger(0, name, OBJPROP_BACK, false);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   return(true);
  }
//+------------------------------------------------------------------+
//| Sets the label and value of one panel row                        |
//+------------------------------------------------------------------+
void SetRow(const int row, const string key, const string value, const color valueColor, const color keyColor)
  {
   string keyName   = DLM_PREFIX + "k" + IntegerToString(row);
   string valueName = DLM_PREFIX + "v" + IntegerToString(row);
   ObjectSetString(0, keyName, OBJPROP_TEXT, (key == "") ? " " : key);
   ObjectSetInteger(0, keyName, OBJPROP_COLOR, keyColor);
   ObjectSetString(0, valueName, OBJPROP_TEXT, (value == "") ? " " : value);
   ObjectSetInteger(0, valueName, OBJPROP_COLOR, valueColor);
  }
//+------------------------------------------------------------------+
//| Updates the width and colour of the progress bar                 |
//+------------------------------------------------------------------+
void SetBar(const double usedPct, const color fillColor)
  {
   double ratio = MathMax(0.0, MathMin(usedPct, 100.0)) / 100.0;
   int fillW = (int)MathRound(g_barW * ratio);
   if(fillW < 1)
      fillW = 1;
   string name = DLM_PREFIX + "barfill";
   ObjectSetInteger(0, name, OBJPROP_XSIZE, fillW);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, fillColor);
   ObjectSetInteger(0, name, OBJPROP_COLOR, fillColor);
  }
//+------------------------------------------------------------------+
//| Shows the panel while account data is not available              |
//+------------------------------------------------------------------+
void ShowWaiting()
  {
   SetRow(0, "Daily Loss Meter", "WAITING", InpLabelColor, InpTextColor);
   SetRow(1, "Waiting for account data", "", InpLabelColor, InpLabelColor);
   for(int row = 2; row < DLM_ROWS; row++)
     {
      if(row != DLM_ROW_BAR)
         SetRow(row, "", "", InpTextColor, InpLabelColor);
     }
   SetBar(0.0, InpLabelColor);
   ChartRedraw();
  }
//+------------------------------------------------------------------+

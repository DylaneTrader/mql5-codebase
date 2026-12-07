//+------------------------------------------------------------------+
//|                                        Equity_DD_Tracker_HUD.mq5 |
//|                                     Copyright 2026, Sathit M.    |
//|         Read-Only Account Equity, Drawdown & Daily PnL Monitor   |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Sathit Manichot"
#property version     "1.00"
#property description "Read-only risk dashboard tracking Peak Equity, Real-Time Drawdown %, Daily Realized + Floating PnL %, and Margin Health."
#property description "Designed for Prop Firm evaluations and disciplined portfolio risk managers. Never places or modifies orders."

#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input group "=== Risk Guard Thresholds (Visual Alerts Only) ==="
input double           InpDailyLossWarnPct = 3.0;                // Daily Loss Warning Threshold (%)
input double           InpDDWarnPct        = 5.0;                // Equity DD Warning Threshold (%)
input double           InpDDHardPct        = 10.0;               // Equity DD Critical Threshold (%)
input bool             InpResetPeakNow     = false;              // Reset Stored Peak Equity on Init

input group "=== Display Settings ==="
input ENUM_BASE_CORNER InpCorner           = CORNER_LEFT_LOWER;  // Panel Corner
input int              InpOffsetX          = 14;                 // Horizontal Offset (px)
input int              InpOffsetY          = 28;                 // Vertical Offset (px)
input int              InpFontSize         = 9;                  // Font Size
input color            InpBgColor          = C'18,22,28';        // Background Color
input color            InpBorderColor      = C'58,72,92';        // Border Color
input color            InpTitleColor       = C'192,132,252';     // Header Color
input color            InpTextColor        = C'226,232,240';     // Normal Text Color
input color            InpPosColor         = C'74,222,128';      // Profit / Safe Color
input color            InpWarnColor        = C'250,204,21';      // Caution Color
input color            InpCritColor        = C'248,113,113';     // Critical Alert Color

string gPrefix  = "EDDH_";
string gPeakGV  = "";
double gPeakEq  = 0.0;
double gMaxDD   = 0.0;

//+------------------------------------------------------------------+
double CalcTodayRealizedPnL()
{
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   dt.hour = 0; dt.min = 0; dt.sec = 0;
   datetime dayStart = StructToTime(dt);

   if(!HistorySelect(dayStart, TimeCurrent() + 60))
      return 0.0;

   double total = 0.0;
   int deals = HistoryDealsTotal();
   for(int i = 0; i < deals; i++)
   {
      ulong ticket = HistoryDealGetTicket(i);
      if(ticket == 0) continue;
      long dType = HistoryDealGetInteger(ticket, DEAL_TYPE);
      if(dType == DEAL_TYPE_BALANCE || dType == DEAL_TYPE_CREDIT || dType == DEAL_TYPE_BONUS)
         continue;
      total += HistoryDealGetDouble(ticket, DEAL_PROFIT)
             + HistoryDealGetDouble(ticket, DEAL_SWAP)
             + HistoryDealGetDouble(ticket, DEAL_COMMISSION)
             + HistoryDealGetDouble(ticket, DEAL_FEE);
   }
   return total;
}

//+------------------------------------------------------------------+
void CreateOrUpdateRect(const string name, const int x, const int y, const int w, const int h, const color bdrClr)
{
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   int rx = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER) ? (x + w) : x;
   int ry = (InpCorner == CORNER_LEFT_LOWER  || InpCorner == CORNER_RIGHT_LOWER) ? (y + h) : y;
   ObjectSetInteger(0, name, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, rx);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, ry);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, InpBgColor);
   ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, name, OBJPROP_COLOR, bdrClr);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, name, OBJPROP_BACK, false);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
}

//+------------------------------------------------------------------+
void SetLine(const int row, const int panelW, const int panelH, const string text, const color clr)
{
   string name = gPrefix + "L" + IntegerToString(row);
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
   int lineH = InpFontSize + 7;
   int xDist = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER) ? (InpOffsetX + panelW - 10) : (InpOffsetX + 10);
   int yDist = (InpCorner == CORNER_LEFT_LOWER  || InpCorner == CORNER_RIGHT_LOWER) ? (InpOffsetY + panelH - 8 - row * lineH) : (InpOffsetY + 8 + row * lineH);

   ObjectSetInteger(0, name, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, xDist);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, yDist);
   ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpFontSize);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
}

//+------------------------------------------------------------------+
void UpdateHUD()
{
   double bal   = AccountInfoDouble(ACCOUNT_BALANCE);
   double eq    = AccountInfoDouble(ACCOUNT_EQUITY);
   double flt   = eq - bal;
   double mrg   = AccountInfoDouble(ACCOUNT_MARGIN);
   double mLvl  = AccountInfoDouble(ACCOUNT_MARGIN_LEVEL);
   string cur   = AccountInfoString(ACCOUNT_CURRENCY);

   if(eq > gPeakEq)
   {
      gPeakEq = eq;
      if(gPeakGV != "") GlobalVariableSet(gPeakGV, gPeakEq);
   }

   double ddPct = (gPeakEq > 0.0 ? (gPeakEq - eq) / gPeakEq * 100.0 : 0.0);
   if(ddPct < 0.0) ddPct = 0.0;
   if(ddPct > gMaxDD) gMaxDD = ddPct;

   double todayReal = CalcTodayRealizedPnL();
   double todayTot  = todayReal + flt;
   double startBal  = bal - todayReal;
   double todayPct  = (startBal > 0.0 ? (todayTot / startBal) * 100.0 : 0.0);

   color ddClr = InpPosColor;
   string ddStatus = "SAFE";
   if(ddPct >= InpDDHardPct)      { ddClr = InpCritColor; ddStatus = "CRITICAL!"; }
   else if(ddPct >= InpDDWarnPct) { ddClr = InpWarnColor; ddStatus = "CAUTION"; }

   color dayClr = (todayPct >= 0.0) ? InpPosColor : ((MathAbs(todayPct) >= InpDailyLossWarnPct) ? InpCritColor : InpWarnColor);

   int rows = 9;
   int lineH = InpFontSize + 7;
   int panelW = 360 + (InpFontSize - 9) * 26;
   int panelH = rows * lineH + 16;
   color bdr  = (ddPct >= InpDDHardPct || todayPct <= -InpDailyLossWarnPct) ? InpCritColor : InpBorderColor;

   CreateOrUpdateRect(gPrefix + "BG", InpOffsetX, InpOffsetY, panelW, panelH, bdr);

   SetLine(0, panelW, panelH, StringFormat("EQUITY & DRAWDOWN HUD | #%I64d", AccountInfoInteger(ACCOUNT_LOGIN)), InpTitleColor);
   SetLine(1, panelW, panelH, StringFormat("Balance : %10.2f %s", bal, cur), InpTextColor);
   SetLine(2, panelW, panelH, StringFormat("Equity  : %10.2f %s (Float: %+.2f)", eq, cur, flt), (flt >= 0 ? InpPosColor : InpWarnColor));
   SetLine(3, panelW, panelH, StringFormat("Peak Eq : %10.2f %s", gPeakEq, cur), InpTextColor);
   SetLine(4, panelW, panelH, StringFormat("Live DD : %6.2f%% (Max: %.2f%%) [%s]", ddPct, gMaxDD, ddStatus), ddClr);
   SetLine(5, panelW, panelH, StringFormat("Day PnL : %+9.2f %s (%+.2f%%)", todayTot, cur, todayPct), dayClr);
   SetLine(6, panelW, panelH, "----------------------------------------------", InpBorderColor);
   SetLine(7, panelW, panelH, StringFormat("Open Pos: %d | Pending: %d", PositionsTotal(), OrdersTotal()), InpTextColor);
   SetLine(8, panelW, panelH, StringFormat("Margin  : %.2f %s | Level: %.1f%%", mrg, cur, mLvl), InpTextColor);
   ChartRedraw(0);
}

//+------------------------------------------------------------------+
int OnInit()
{
   gPeakGV = "EDDH_PEAK_" + IntegerToString((long)AccountInfoInteger(ACCOUNT_LOGIN));
   double eq = AccountInfoDouble(ACCOUNT_EQUITY);

   if(!InpResetPeakNow && GlobalVariableCheck(gPeakGV))
      gPeakEq = MathMax(eq, GlobalVariableGet(gPeakGV));
   else
   {
      gPeakEq = eq;
      GlobalVariableSet(gPeakGV, gPeakEq);
   }

   EventSetTimer(1);
   UpdateHUD();
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   EventKillTimer();
   ObjectsDeleteAll(0, gPrefix);
   ChartRedraw(0);
}

//+------------------------------------------------------------------+
void OnTimer()
{
   UpdateHUD();
}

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
   UpdateHUD();
   return(rates_total);
}
//+------------------------------------------------------------------+

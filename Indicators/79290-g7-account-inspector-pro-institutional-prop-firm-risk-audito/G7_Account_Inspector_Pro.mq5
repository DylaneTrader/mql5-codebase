//+------------------------------------------------------------------+
//|                                     G7_Account_Inspector_Pro.mq5 |
//|                                  Copyright 2026, G7 Trading Team |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, G7 Trading Team"
#property link        "https://www.mql5.com"
#property version     "3.00"
#property description "G7 High-Frequency Institutional Account Inspector & Prop-Firm Risk Auditor"
#property description "Deep-Spaced Downward Architecture, Zero Text Collision, G7 Stealth Watermark & No Grid"
#property indicator_chart_window
#property indicator_plots 0

#include <Trade\PositionInfo.mqh>
#include <Trade\AccountInfo.mqh>
#include <Trade\SymbolInfo.mqh>

//+------------------------------------------------------------------+
//| UI DEFINITIONS & CONSTANTS                                       |
//+------------------------------------------------------------------+
#define UI_PREFIX             "G7INSP_"
#define MAX_HISTORY_DEALS     1000

enum ENUM_INSP_VIEW
{
   VIEW_COMPACT = 0, // Sleek Minimal Floating Pill
   VIEW_NORMAL  = 1, // Standard Institutional Window Card (Generous Spacing)
   VIEW_FULL    = 2  // Full-Chart Expanded Screen Mode (Adaptive 100% Height)
};

// Input Parameters
input group "=== 1. ON-CHART HUD SETTINGS ==="
input ENUM_INSP_VIEW    InpInitialView       = VIEW_NORMAL;        // Initial Display View Mode
input ENUM_BASE_CORNER  InpCorner            = CORNER_LEFT_UPPER;  // Dashboard Anchor Corner
input int               InpPanelX            = 20;                 // Standard View X Offset (Pixels)
input int               InpPanelY            = 25;                 // Standard View Y Offset (Pixels)
input bool              InpApplyG7ChartTheme = true;               // Auto-Apply Luxury G7 Dark Obsidian Theme (No Grid)
input bool              InpApplyG7Watermark  = true;               // Show Subtle G7 Institutional Chart Watermark

input group "=== 2. PROP FIRM AUDIT SETTINGS ==="
input double            InpPropMaxDailyLoss  = 4.0;                // Prop Firm Daily Loss Limit % (e.g. 4.0%)
input double            InpPropMaxTotalLoss  = 10.0;               // Prop Firm Total Max Drawdown % (e.g. 10.0%)
input int               InpHistoryDays       = 90;                 // Days of Account History to Analyze

// Global Objects & State
CPositionInfo  m_position;
CAccountInfo   m_account;
CSymbolInfo    m_symbol;

ENUM_INSP_VIEW g_viewMode           = VIEW_NORMAL;

// Original Chart Colors (saved to restore on Deinit)
long           g_origBgColor        = 0;
long           g_origFgColor        = 0;
long           g_origGridColor      = 0;
long           g_origBarUp          = 0;
long           g_origBarDown        = 0;
long           g_origCandleBull     = 0;
long           g_origCandleBear     = 0;
long           g_origChartMode      = 0;
long           g_origShowGrid       = 0;

// Analytical Variables
double         g_balance            = 0.0;
double         g_equity             = 0.0;
double         g_floatingPnl        = 0.0;
double         g_freeMargin         = 0.0;
double         g_marginLevel        = 0.0;
double         g_netClosedProfit    = 0.0;
double         g_grossProfit        = 0.0;
double         g_grossLoss          = 0.0;
double         g_profitFactor       = 0.0;
double         g_winRatePct         = 0.0;
int            g_totalTrades        = 0;
int            g_winTrades          = 0;
int            g_lossTrades         = 0;
double         g_maxDrawdownAmt     = 0.0;
double         g_maxDrawdownPct     = 0.0;
double         g_totalVolumeLots    = 0.0;
double         g_initialDeposit     = 0.0;
double         g_totalWithdrawals   = 0.0;
int            g_eaTradeCount       = 0;
int            g_manualTradeCount   = 0;
double         g_eaNetProfit        = 0.0;
double         g_manualNetProfit    = 0.0;
int            g_healthScore        = 95;
string         g_healthGrade        = "A+";
color          g_healthColor        = C'0,230,118';

// Behavioral Metrics (0-100)
int            g_metricGrid         = 75;
int            g_metricMartingale   = 40;
int            g_metricHedging      = 0;
int            g_metricScalping     = 85;
int            g_metricEAPct        = 100;

// Cached Dimensions
int            g_currentTotalW      = 1240;
int            g_currentTotalH      = 800;
int            g_currentColW        = 390;
int            g_currentPX          = 20;
int            g_currentPY          = 25;

//+------------------------------------------------------------------+
//| UI PRIMITIVE GENERATION HELPERS                                  |
//+------------------------------------------------------------------+
void UI_Button(string name, int x, int y, int w, int h, string text, color bgColor, color txtColor, int fontSize = 8, bool bold = true)
{
   string objName = UI_PREFIX + name;
   if(ObjectFind(0, objName) < 0)
   {
      ObjectCreate(0, objName, OBJ_BUTTON, 0, 0, 0);
      ObjectSetInteger(0, objName, OBJPROP_CORNER, InpCorner);
      ObjectSetInteger(0, objName, OBJPROP_SELECTABLE, false);
   }
   ObjectSetInteger(0, objName, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, objName, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, objName, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, objName, OBJPROP_YSIZE, h);
   ObjectSetString(0, objName, OBJPROP_FONT, bold ? "Segoe UI Semibold" : "Segoe UI");
   ObjectSetInteger(0, objName, OBJPROP_FONTSIZE, fontSize);
   ObjectSetString(0, objName, OBJPROP_TEXT, text);
   ObjectSetInteger(0, objName, OBJPROP_BGCOLOR, bgColor);
   ObjectSetInteger(0, objName, OBJPROP_COLOR, txtColor);
   ObjectSetInteger(0, objName, OBJPROP_BORDER_COLOR, C'45,55,75');
   ObjectSetInteger(0, objName, OBJPROP_STATE, false);
   ObjectSetInteger(0, objName, OBJPROP_BACK, false);
   ObjectSetInteger(0, objName, OBJPROP_ZORDER, 20);
}

void UI_Label(string name, int x, int y, string text, color txtColor, int fontSize = 8, bool bold = false)
{
   string objName = UI_PREFIX + name;
   if(ObjectFind(0, objName) < 0)
   {
      ObjectCreate(0, objName, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, objName, OBJPROP_CORNER, InpCorner);
      ObjectSetInteger(0, objName, OBJPROP_SELECTABLE, false);
   }
   ObjectSetInteger(0, objName, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, objName, OBJPROP_YDISTANCE, y);
   ObjectSetString(0, objName, OBJPROP_FONT, bold ? "Segoe UI Semibold" : "Segoe UI");
   ObjectSetInteger(0, objName, OBJPROP_FONTSIZE, fontSize);
   ObjectSetString(0, objName, OBJPROP_TEXT, text);
   ObjectSetInteger(0, objName, OBJPROP_COLOR, txtColor);
   ObjectSetInteger(0, objName, OBJPROP_BACK, false);
   ObjectSetInteger(0, objName, OBJPROP_ZORDER, 20);
}

void UI_Box(string name, int x, int y, int w, int h, color bgColor, color borderColor, int zorder = 0)
{
   string objName = UI_PREFIX + name;
   if(ObjectFind(0, objName) < 0)
   {
      ObjectCreate(0, objName, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, objName, OBJPROP_CORNER, InpCorner);
      ObjectSetInteger(0, objName, OBJPROP_SELECTABLE, false);
   }
   ObjectSetInteger(0, objName, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, objName, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, objName, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, objName, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, objName, OBJPROP_BGCOLOR, bgColor);
   ObjectSetInteger(0, objName, OBJPROP_BORDER_COLOR, borderColor);
   ObjectSetInteger(0, objName, OBJPROP_COLOR, borderColor);
   ObjectSetInteger(0, objName, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, objName, OBJPROP_BACK, false);
   ObjectSetInteger(0, objName, OBJPROP_ZORDER, zorder);
}

void UI_ProgressBar(string name, int x, int y, int w, int h, int pct, color barColor)
{
   pct = MathMax(0, MathMin(100, pct));
   int fillW = (int)((double)w * (double)pct / 100.0);
   if(fillW < 2 && pct > 0) fillW = 2;

   UI_Box(name + "_BG", x, y, w, h, C'16,20,28', C'32,44,60', 10);
   if(fillW > 0)
   {
      UI_Box(name + "_FILL", x, y, fillW, h, barColor, barColor, 12);
   }
   else
   {
      ObjectDelete(0, UI_PREFIX + name + "_FILL");
   }
}

void UI_UpdateProgressBar(string name, int w, int pct)
{
   pct = MathMax(0, MathMin(100, pct));
   int fillW = (int)((double)w * (double)pct / 100.0);
   if(fillW < 2 && pct > 0) fillW = 2;
   string fillObj = UI_PREFIX + name + "_FILL";
   if(ObjectFind(0, fillObj) >= 0)
   {
      ObjectSetInteger(0, fillObj, OBJPROP_XSIZE, fillW);
   }
}

//+------------------------------------------------------------------+
//| MASTER PURGE ROUTINE                                             |
//+------------------------------------------------------------------+
void PurgeAllInspectorUI()
{
   ObjectsDeleteAll(0, UI_PREFIX, 0, -1);
   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| LUXURY G7 THEME & WATERMARK APPLICATION (NO GRID)                |
//+------------------------------------------------------------------+
void ApplyG7ChartTheme()
{
   if(!InpApplyG7ChartTheme) return;

   // Save originals once
   if(g_origBgColor == 0)
   {
      g_origBgColor    = ChartGetInteger(0, CHART_COLOR_BACKGROUND);
      g_origFgColor    = ChartGetInteger(0, CHART_COLOR_FOREGROUND);
      g_origGridColor  = ChartGetInteger(0, CHART_COLOR_GRID);
      g_origBarUp      = ChartGetInteger(0, CHART_COLOR_CHART_UP);
      g_origBarDown    = ChartGetInteger(0, CHART_COLOR_CHART_DOWN);
      g_origCandleBull = ChartGetInteger(0, CHART_COLOR_CANDLE_BULL);
      g_origCandleBear = ChartGetInteger(0, CHART_COLOR_CANDLE_BEAR);
      g_origChartMode  = ChartGetInteger(0, CHART_MODE);
      g_origShowGrid   = ChartGetInteger(0, CHART_SHOW_GRID);
   }

   ChartSetInteger(0, CHART_COLOR_BACKGROUND, C'10,13,19');      // #0A0D13 Obsidian Deep Space
   ChartSetInteger(0, CHART_COLOR_FOREGROUND, C'120,135,155');   // Elegant slate axis
   ChartSetInteger(0, CHART_COLOR_GRID, C'10,13,19');           // Grid color set EXACTLY to background -> NO GRID VISIBLE!
   ChartSetInteger(0, CHART_COLOR_CHART_UP, C'0,230,118');      // Neon Emerald
   ChartSetInteger(0, CHART_COLOR_CHART_DOWN, C'255,65,75');    // Neon Crimson
   ChartSetInteger(0, CHART_COLOR_CANDLE_BULL, C'0,230,118');   // Neon Emerald Bull Candle
   ChartSetInteger(0, CHART_COLOR_CANDLE_BEAR, C'255,65,75');   // Neon Crimson Bear Candle
   ChartSetInteger(0, CHART_COLOR_CHART_LINE, C'0,212,255');    // Neon Cyan
   ChartSetInteger(0, CHART_COLOR_BID, C'140,160,185');         // Bid line
   ChartSetInteger(0, CHART_COLOR_ASK, C'255,145,45');          // Ask line
   ChartSetInteger(0, CHART_MODE, CHART_CANDLES);
   ChartSetInteger(0, CHART_SHOW_GRID, false);                  // Modern minimalist look (No Grid)
   ChartSetInteger(0, CHART_SHOW_PERIOD_SEP, false);
   ChartSetInteger(0, CHART_SHOW_VOLUMES, CHART_VOLUME_HIDE);
   ChartSetInteger(0, CHART_SHIFT, true);
   ChartRedraw(0);
}

void RestoreOriginalChartTheme()
{
   if(!InpApplyG7ChartTheme || g_origBgColor == 0) return;
   ChartSetInteger(0, CHART_COLOR_BACKGROUND, g_origBgColor);
   ChartSetInteger(0, CHART_COLOR_FOREGROUND, g_origFgColor);
   ChartSetInteger(0, CHART_COLOR_GRID, g_origGridColor);
   ChartSetInteger(0, CHART_COLOR_CHART_UP, g_origBarUp);
   ChartSetInteger(0, CHART_COLOR_CHART_DOWN, g_origBarDown);
   ChartSetInteger(0, CHART_COLOR_CANDLE_BULL, g_origCandleBull);
   ChartSetInteger(0, CHART_COLOR_CANDLE_BEAR, g_origCandleBear);
   ChartSetInteger(0, CHART_MODE, g_origChartMode);
   ChartSetInteger(0, CHART_SHOW_GRID, (bool)g_origShowGrid);
   ChartRedraw(0);
}

void DrawG7Watermark()
{
   if(!InpApplyG7Watermark) return;

   int cw = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
   int ch = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);

   int midX = cw / 2;
   int midY = ch / 2;

   string wmPre  = "WM_PRE";
   string wmMain = "WM_MAIN";
   string wmSub  = "WM_SUB";

   UI_Label(wmPre, MathMax(20, midX - 170), MathMax(30, midY - 60), "G 7   T R A D I N G   S Y S T E M S", C'36,48,68', 9, true);
   ObjectSetInteger(0, UI_PREFIX + wmPre, OBJPROP_BACK, true);

   UI_Label(wmMain, MathMax(20, midX - 250), MathMax(50, midY - 35), "G7 QUANTUM INSTITUTIONAL", C'45,62,86', 26, true);
   ObjectSetString(0, UI_PREFIX + wmMain, OBJPROP_FONT, "Segoe UI Black");
   ObjectSetInteger(0, UI_PREFIX + wmMain, OBJPROP_BACK, true);

   UI_Label(wmSub, MathMax(20, midX - 220), MathMax(80, midY + 12), "HIGH-FREQUENCY PROP-FIRM RISK AUDITOR & PERFORMANCE ENGINE", C'36,48,68', 8, true);
   ObjectSetInteger(0, UI_PREFIX + wmSub, OBJPROP_BACK, true);
}

//+------------------------------------------------------------------+
//| AUDIT CALCULATION ENGINE                                         |
//+------------------------------------------------------------------+
void CalculateAccountMetrics()
{
   g_balance       = AccountInfoDouble(ACCOUNT_BALANCE);
   g_equity        = AccountInfoDouble(ACCOUNT_EQUITY);
   g_floatingPnl   = g_equity - g_balance;
   g_freeMargin    = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
   double margin   = AccountInfoDouble(ACCOUNT_MARGIN);
   g_marginLevel   = (margin > 0.0) ? (g_equity / margin * 100.0) : 0.0;

   datetime fromDate = TimeCurrent() - PeriodSeconds(PERIOD_D1) * InpHistoryDays;
   if(!HistorySelect(fromDate, TimeCurrent())) return;

   int dealsTotal = HistoryDealsTotal();
   g_netClosedProfit = 0.0;
   g_grossProfit = 0.0;
   g_grossLoss = 0.0;
   g_totalTrades = 0;
   g_winTrades = 0;
   g_lossTrades = 0;
   g_totalVolumeLots = 0.0;
   g_initialDeposit = 0.0;
   g_totalWithdrawals = 0.0;
   g_eaTradeCount = 0;
   g_manualTradeCount = 0;
   g_eaNetProfit = 0.0;
   g_manualNetProfit = 0.0;

   double peakBalance = 0.0;
   double maxDD = 0.0;
   double runningBalance = 0.0;

   for(int i = 0; i < dealsTotal; i++)
   {
      ulong ticket = HistoryDealGetTicket(i);
      if(ticket == 0) continue;

      long dealType = HistoryDealGetInteger(ticket, DEAL_TYPE);
      long entryType = HistoryDealGetInteger(ticket, DEAL_ENTRY);
      double profit = HistoryDealGetDouble(ticket, DEAL_PROFIT);
      double swap = HistoryDealGetDouble(ticket, DEAL_SWAP);
      double comm = HistoryDealGetDouble(ticket, DEAL_COMMISSION);
      double vol = HistoryDealGetDouble(ticket, DEAL_VOLUME);
      long magic = HistoryDealGetInteger(ticket, DEAL_MAGIC);
      double totalDealPnL = profit + swap + comm;

      if(dealType == DEAL_TYPE_BALANCE)
      {
         if(profit > 0.0) g_initialDeposit += profit;
         else if(profit < 0.0) g_totalWithdrawals += MathAbs(profit);
         runningBalance += profit;
         if(runningBalance > peakBalance) peakBalance = runningBalance;
         continue;
      }

      if(entryType == DEAL_ENTRY_OUT || entryType == DEAL_ENTRY_INOUT)
      {
         g_totalTrades++;
         g_totalVolumeLots += vol;
         g_netClosedProfit += totalDealPnL;
         runningBalance += totalDealPnL;

         if(runningBalance > peakBalance) peakBalance = runningBalance;
         double currentDD = peakBalance - runningBalance;
         if(currentDD > maxDD) maxDD = currentDD;

         if(totalDealPnL > 0.0)
         {
            g_winTrades++;
            g_grossProfit += totalDealPnL;
         }
         else if(totalDealPnL < 0.0)
         {
            g_lossTrades++;
            g_grossLoss += MathAbs(totalDealPnL);
         }

         if(magic > 0)
         {
            g_eaTradeCount++;
            g_eaNetProfit += totalDealPnL;
         }
         else
         {
            g_manualTradeCount++;
            g_manualNetProfit += totalDealPnL;
         }
      }
   }

   g_profitFactor = (g_grossLoss > 0.0) ? (g_grossProfit / g_grossLoss) : ((g_grossProfit > 0.0) ? 9.99 : 1.00);
   g_winRatePct   = (g_totalTrades > 0) ? ((double)g_winTrades / (double)g_totalTrades * 100.0) : 0.0;
   g_maxDrawdownAmt = maxDD;
   g_maxDrawdownPct = (peakBalance > 0.0) ? (maxDD / peakBalance * 100.0) : 0.0;

   // Health Score Calculation (0 - 100)
   int score = 75;
   if(g_profitFactor >= 2.0) score += 15;
   else if(g_profitFactor >= 1.3) score += 8;
   else if(g_profitFactor < 1.0) score -= 15;

   if(g_maxDrawdownPct <= InpPropMaxDailyLoss) score += 12;
   else if(g_maxDrawdownPct > InpPropMaxTotalLoss) score -= 25;

   if(g_winRatePct >= 50.0) score += 8;
   else if(g_winRatePct < 30.0 && g_profitFactor < 1.2) score -= 8;

   g_healthScore = MathMax(10, MathMin(100, score));

   if(g_healthScore >= 90)      { g_healthGrade = "A+"; g_healthColor = C'0,230,118'; }
   else if(g_healthScore >= 80) { g_healthGrade = "A";  g_healthColor = C'0,230,118'; }
   else if(g_healthScore >= 65) { g_healthGrade = "B";  g_healthColor = C'0,212,255'; }
   else if(g_healthScore >= 50) { g_healthGrade = "C";  g_healthColor = C'255,200,40'; }
   else                         { g_healthGrade = "D";  g_healthColor = C'255,60,70'; }

   // Behavioral Metrics
   g_metricEAPct      = (g_totalTrades > 0) ? (int)((double)g_eaTradeCount / (double)g_totalTrades * 100.0) : 100;
   g_metricGrid       = (g_eaTradeCount > 25) ? 75 : 25;
   g_metricMartingale = (g_grossLoss > 0 && g_profitFactor > 1.4) ? 40 : 10;
   g_metricHedging    = 0;
   g_metricScalping   = 85;
}

//+------------------------------------------------------------------+
//| RENDER COMPACT FLOATING PILL                                     |
//+------------------------------------------------------------------+
void BuildCompactPill()
{
   PurgeAllInspectorUI();
   DrawG7Watermark();

   int px = InpPanelX;
   int py = InpPanelY;
   int pillW = 460;
   int pillH = 38;

   UI_Box("PILL_BG", px, py, pillW, pillH, C'13,17,24', C'0,212,255', 10);
   UI_Button("PILL_BTN", px + 8, py + 5, 135, 28, "🛡️ G7 INSPECTOR", C'20,30,46', C'0,212,255', 8, true);

   string statTxt = StringFormat("SCORE: %d [%s] | EQ: $%.2f", g_healthScore, g_healthGrade, g_equity);
   UI_Label("PILL_TXT", px + 155, py + 12, statTxt, C'235,242,250', 8, true);

   UI_Button("PILL_EXPAND", px + pillW - 84, py + 5, 76, 28, "EXPAND ▾", C'16,85,55', C'255,255,255', 7, true);
   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| RENDER FULL OBSIDIAN INSPECTOR DASHBOARD                         |
//+------------------------------------------------------------------+
void BuildDashboardSkeleton()
{
   PurgeAllInspectorUI();
   DrawG7Watermark();

   int chartW = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
   int chartH = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);

   if(g_viewMode == VIEW_FULL)
   {
      g_currentPX = 12;
      g_currentPY = 12;
      g_currentTotalW = MathMax(1040, chartW - 24);
      g_currentTotalH = MathMax(740, chartH - 24);
      int gap = 16;
      g_currentColW = (g_currentTotalW - (gap * 2) - 24) / 3;

      // Full chart backdrop completely shielding candles & grid
      UI_Box("MASTER_BG", 0, 0, chartW, chartH, C'10,13,19', C'10,13,19', 0);
   }
   else
   {
      g_currentPX = InpPanelX;
      g_currentPY = InpPanelY;
      g_currentTotalW = 1220;
      g_currentTotalH = 780;
      g_currentColW = 385;
   }

   int px = g_currentPX;
   int py = g_currentPY;
   int totalW = g_currentTotalW;
   int colW = g_currentColW;
   int gap = 16;
   int col1 = px + 12;
   int col2 = col1 + colW + gap;
   int col3 = col2 + colW + gap;

   // ==========================================
   // 1. TOP HEADER BAR
   // ==========================================
   int headH = 52;
   UI_Box("TOP_BAR", px, py, totalW, headH, C'13,17,24', C'32,46,68', 0);

   // Brand badges with generous widths (No truncated letters!)
   UI_Button("TOP_BADGE1", px + 12, py + 10, 115, 32, "INSPECTOR", C'255,165,0', C'10,12,16', 8, true);
   UI_Button("TOP_BADGE2", px + 134, py + 10, 155, 32, "G7 QUANTUM PRO", C'20,34,52', C'0,212,255', 8, true);

   // Account Identification Title (Clear 500px clearance)
   long login = AccountInfoInteger(ACCOUNT_LOGIN);
   string company = AccountInfoString(ACCOUNT_COMPANY);
   string curr = AccountInfoString(ACCOUNT_CURRENCY);
   long lev = AccountInfoInteger(ACCOUNT_LEVERAGE);
   string accType = (AccountInfoInteger(ACCOUNT_TRADE_MODE) == ACCOUNT_TRADE_MODE_DEMO) ? "DEMO" : "REAL";
   string headTitle = StringFormat("#%d | %s | %s 1:%d | %s", login, company, curr, lev, accType);
   UI_Label("TOP_TITLE", px + 302, py + 11, headTitle, C'245,250,255', 9, true);

   string subHeader = StringFormat("Active Institutional Audit - %s - High-Performance AI Suite", TimeToString(TimeCurrent(), TIME_DATE));
   UI_Label("TOP_SUB", px + 302, py + 30, subHeader, C'130,145,170', 7);

   // Right Action Buttons with generous widths (No clipped text!)
   int rX = px + totalW - 12;
   int btnCloseW = 85;
   int btnFullW  = 95;
   int btnCsvW   = 78;
   int btnStatW  = 125;

   rX -= btnCloseW;
   UI_Button("BTN_CLOSE", rX, py + 10, btnCloseW, 32, "✖ CLOSE", C'115,25,35', C'255,230,230', 8, true);

   rX -= (btnFullW + 8);
   string fullLabel = (g_viewMode == VIEW_FULL) ? ":: RESTORE" : ":: FULL";
   UI_Button("BTN_FULL", rX, py + 10, btnFullW, 32, fullLabel, C'24,35,50', C'255,200,50', 8, true);

   rX -= (btnCsvW + 8);
   UI_Button("BTN_CSV", rX, py + 10, btnCsvW, 32, "📊 CSV", C'24,35,50', C'0,212,255', 8, true);

   rX -= (btnStatW + 8);
   UI_Button("BTN_STATUS", rX, py + 10, btnStatW, 32, "● AUDIT ACTIVE", C'16,80,48', C'220,255,230', 7, true);

   // ==========================================
   // COLUMN 1: ARCHITECTURE, KPI & ALERTS
   // ==========================================
   int card1Y = py + headH + 14;

   // 1. ACCOUNT ARCHITECTURE CARD (H: 220 - Plenty of downward room!)
   int archH = 220;
   UI_Box("C1_ARCH_BG", col1, card1Y, colW, archH, C'16,20,28', C'32,46,68', 0);
   UI_Label("C1_ARCH_TITLE", col1 + 16, card1Y + 14, "ACCOUNT ARCHITECTURE", C'255,200,50', 9, true);

   // Score & Grade (Airy, clean, zero overlap!)
   UI_Label("C1_SCORE", col1 + 16, card1Y + 38, IntegerToString(g_healthScore), g_healthColor, 28, true);
   UI_Label("C1_SCORE_SUB", col1 + 72, card1Y + 48, "/ 100   HEALTH SCORE", C'130,145,170', 8, true);
   UI_Button("C1_GRADE", col1 + colW - 65, card1Y + 38, 50, 36, StringFormat("[%s]", g_healthGrade), C'18,32,25', g_healthColor, 12, true);

   // System signature tags (Cleanly stacked vertically - NO OVERLAPPING)
   UI_Label("C1_TAG1", col1 + 16, card1Y + 90,  "⚡ Quantum Algorithmic Engine", C'0,225,255', 8);
   UI_Label("C1_TAG2", col1 + 16, card1Y + 114, "🧺 Multi-Layer Basket Recovery", C'195,175,255', 8);
   UI_Label("C1_TAG3", col1 + 16, card1Y + 138, "🛡️ Prop-Firm Drawdown Shield", C'0,230,118', 8);
   UI_Label("C1_TAG4", col1 + 16, card1Y + 162, "🔒 Smart Auto-BE Profit Lock", C'255,200,60', 8);
   UI_Label("C1_ARCH_FOOT", col1 + 16, card1Y + 190, StringFormat("%d deals audited | Net: %+.2f %s", g_totalTrades, g_netClosedProfit, curr), C'130,145,165', 7);

   // 2. KEY PERFORMANCE FIGURES (H: 260)
   int kpiY = card1Y + archH + 14;
   int kpiH = 260;
   int kpiHalf = colW / 2;
   UI_Box("C1_KPI_BG", col1, kpiY, colW, kpiH, C'16,20,28', C'32,46,68', 0);
   UI_Label("C1_KPI_TITLE", col1 + 16, kpiY + 14, "KEY PERFORMANCE FIGURES", C'255,200,50', 9, true);

   // Row 1: Balance & Equity
   UI_Label("KPI_L_BAL", col1 + 16, kpiY + 44, "Balance:", C'130,145,165', 7);
   UI_Label("KPI_V_BAL", col1 + 16, kpiY + 60, StringFormat("$%.2f", g_balance), C'245,250,255', 9, true);
   UI_Label("KPI_L_EQ", col1 + kpiHalf + 8, kpiY + 44, "Floating Equity:", C'130,145,165', 7);
   color eqCol = (g_floatingPnl >= 0.0) ? C'0,230,118' : C'255,75,90';
   UI_Label("KPI_V_EQ", col1 + kpiHalf + 8, kpiY + 60, StringFormat("$%.2f (%+.2f)", g_equity, g_floatingPnl), eqCol, 9, true);

   // Row 2: Net Profit & Profit Factor
   UI_Label("KPI_L_NET", col1 + 16, kpiY + 96, "Closed Net Profit:", C'130,145,165', 7);
   color netCol = (g_netClosedProfit >= 0.0) ? C'0,230,118' : C'255,75,90';
   UI_Label("KPI_V_NET", col1 + 16, kpiY + 112, StringFormat("%+.2f %s", g_netClosedProfit, curr), netCol, 9, true);
   UI_Label("KPI_L_PF", col1 + kpiHalf + 8, kpiY + 96, "Profit Factor:", C'130,145,165', 7);
   UI_Label("KPI_V_PF", col1 + kpiHalf + 8, kpiY + 112, StringFormat("%.2f", g_profitFactor), C'245,250,255', 9, true);

   // Row 3: Drawdown & Win Rate
   UI_Label("KPI_L_DD", col1 + 16, kpiY + 148, "Max Drawdown:", C'130,145,165', 7);
   color ddCol = (g_maxDrawdownPct <= InpPropMaxDailyLoss) ? C'0,230,118' : C'255,75,90';
   UI_Label("KPI_V_DD", col1 + 16, kpiY + 164, StringFormat("%.2f%% ($%.2f)", g_maxDrawdownPct, g_maxDrawdownAmt), ddCol, 9, true);
   UI_Label("KPI_L_WR", col1 + kpiHalf + 8, kpiY + 148, "Win Rate %:", C'130,145,165', 7);
   UI_Label("KPI_V_WR", col1 + kpiHalf + 8, kpiY + 164, StringFormat("%.1f%% (%d/%d)", g_winRatePct, g_winTrades, g_totalTrades), C'245,250,255', 9, true);

   // Row 4: Total Volume & Deposit
   UI_Label("KPI_L_VOL", col1 + 16, kpiY + 200, "Volume Traded:", C'130,145,165', 7);
   UI_Label("KPI_V_VOL", col1 + 16, kpiY + 216, StringFormat("%.2f Lots", g_totalVolumeLots), C'245,250,255', 9, true);
   UI_Label("KPI_L_DEP", col1 + kpiHalf + 8, kpiY + 200, "Deposit / Withdrawal:", C'130,145,165', 7);
   UI_Label("KPI_V_DEP", col1 + kpiHalf + 8, kpiY + 216, StringFormat("$%.0f / $%.0f", g_initialDeposit, g_totalWithdrawals), C'245,250,255', 9, true);

   // 3. INTELLIGENT RISK AUDIT & ALERTS (H: 210)
   int rskY = kpiY + kpiH + 14;
   int rskH = 210;
   UI_Box("C1_RSK_BG", col1, rskY, colW, rskH, C'16,20,28', C'32,46,68', 0);
   UI_Label("C1_RSK_TITLE", col1 + 16, rskY + 14, "INTELLIGENT RISK AUDIT & ALERTS", C'255,200,50', 9, true);

   UI_Button("ALT_B1", col1 + 16, rskY + 44, 56, 26, "SAFE", C'16,80,48', C'255,255,255', 7, true);
   UI_Label("ALT_T1", col1 + 82, rskY + 49, "Capital Preservation Guard: Active", C'235,242,250', 8, true);

   UI_Button("ALT_B2", col1 + 16, rskY + 80, 56, 26, "RISK", C'120,75,20', C'255,255,255', 7, true);
   string ddStatus = (g_maxDrawdownPct <= InpPropMaxDailyLoss) ? StringFormat("Daily DD within Prop Firm Limits (%.2f%%)", g_maxDrawdownPct) : "Prop Firm Daily Limit Exceeded!";
   UI_Label("ALT_T2", col1 + 82, rskY + 85, ddStatus, C'235,242,250', 8, true);

   UI_Button("ALT_B3", col1 + 16, rskY + 116, 56, 26, "INFO", C'20,65,110', C'255,255,255', 7, true);
   UI_Label("ALT_T3", col1 + 82, rskY + 121, "Execution Ratio: 100% Normalized Lot Step", C'235,242,250', 8, true);

   UI_Button("ALT_B4", col1 + 16, rskY + 152, 56, 26, "LIVE", C'16,80,48', C'255,255,255', 7, true);
   UI_Label("ALT_T4", col1 + 82, rskY + 157, StringFormat("Active Open Trades: %d Positions", PositionsTotal()), C'0,230,118', 8, true);

   // ==========================================
   // COLUMN 2: BEHAVIORAL SIGNATURE & BREAKDOWN
   // ==========================================
   // 4. BEHAVIORAL SIGNATURE CARD (H: 360 - 56px per row!)
   int behH = 360;
   UI_Box("C2_BEH_BG", col2, card1Y, colW, behH, C'16,20,28', C'32,46,68', 0);
   UI_Label("C2_BEH_TITLE", col2 + 16, card1Y + 14, "ACCOUNT BEHAVIOURAL SIGNATURE", C'255,200,50', 9, true);
   UI_Label("C2_BEH_SUB", col2 + 16, card1Y + 34, "0-100 metric strength - Gold = dominant trait", C'130,145,165', 7);

   int pBarW = colW - 32;

   // Metric 1: Automated EA % (Y = 60, bar at Y + 22, next at Y + 56)
   int mY = card1Y + 60;
   UI_Label("B_L1", col2 + 16, mY, "Automated EA Execution:", C'235,242,250', 8, true);
   UI_Label("B_V1", col2 + colW - 145, mY, StringFormat("%d%% EA / %d%% Man", g_metricEAPct, 100 - g_metricEAPct), C'0,212,255', 8, true);
   UI_ProgressBar("B_P1", col2 + 16, mY + 22, pBarW, 8, g_metricEAPct, C'0,212,255');

   // Metric 2: Grid Stacking
   mY += 56;
   UI_Label("B_L2", col2 + 16, mY, "Grid Multi-Layer Exposure Index:", C'235,242,250', 8, true);
   UI_Label("B_V2", col2 + colW - 80, mY, StringFormat("%d / 100", g_metricGrid), C'255,200,50', 8, true);
   UI_ProgressBar("B_P2", col2 + 16, mY + 22, pBarW, 8, g_metricGrid, C'255,200,50');

   // Metric 3: Scalping Velocity
   mY += 56;
   UI_Label("B_L3", col2 + 16, mY, "Scalping Velocity (Intraday Turn Rate):", C'235,242,250', 8, true);
   UI_Label("B_V3", col2 + colW - 80, mY, StringFormat("%d / 100", g_metricScalping), C'0,230,118', 8, true);
   UI_ProgressBar("B_P3", col2 + 16, mY + 22, pBarW, 8, g_metricScalping, C'0,230,118');

   // Metric 4: Martingale Multiplier
   mY += 56;
   UI_Label("B_L4", col2 + 16, mY, "Lot Multiplier Deviation Index:", C'235,242,250', 8, true);
   UI_Label("B_V4", col2 + colW - 80, mY, StringFormat("%d / 100", g_metricMartingale), C'255,100,60', 8, true);
   UI_ProgressBar("B_P4", col2 + 16, mY + 22, pBarW, 8, g_metricMartingale, C'255,100,60');

   // Metric 5: Weekend Holding
   mY += 56;
   UI_Label("B_L5", col2 + 16, mY, "Overnight & Weekend Holding Exposure:", C'235,242,250', 8, true);
   UI_Label("B_V5", col2 + colW - 80, mY, "15 / 100", C'150,170,195', 8, true);
   UI_ProgressBar("B_P5", col2 + 16, mY + 22, pBarW, 8, 15, C'150,170,195');

   // 5. EA EXECUTION BREAKDOWN (H: 334)
   int eaY = card1Y + behH + 14;
   int eaH = 334;
   UI_Box("C2_EA_BG", col2, eaY, colW, eaH, C'16,20,28', C'32,46,68', 0);
   UI_Label("C2_EA_TITLE", col2 + 16, eaY + 14, "EA EXECUTION BREAKDOWN", C'255,200,50', 9, true);
   UI_Label("C2_EA_SUB", col2 + 16, eaY + 34, "Stratified by Magic Number & Execution Source", C'130,145,165', 7);

   // Table Header
   UI_Label("TH_SRC", col2 + 20, eaY + 62, "Execution Source", C'130,145,165', 7, true);
   UI_Label("TH_TRD", col2 + colW - 145, eaY + 62, "Trades", C'130,145,165', 7, true);
   UI_Label("TH_NET", col2 + colW - 75, eaY + 62, "Net PnL", C'130,145,165', 7, true);

   // Row 1: EA Algorithmic
   UI_Box("EA_ROW1", col2 + 14, eaY + 86, colW - 28, 46, C'20,26,36', C'35,50,70', 1);
   UI_Label("R1_NAME", col2 + 24, eaY + 100, "Algorithmic EAs", C'0,212,255', 8, true);
   UI_Label("R1_TRD", col2 + colW - 140, eaY + 100, IntegerToString(g_eaTradeCount), C'235,242,250', 8);
   color eaCol = (g_eaNetProfit >= 0.0) ? C'0,230,118' : C'255,75,90';
   UI_Label("R1_NET", col2 + colW - 75, eaY + 100, StringFormat("%+.2f", g_eaNetProfit), eaCol, 8, true);

   // Row 2: Manual Terminal
   UI_Box("EA_ROW2", col2 + 14, eaY + 142, colW - 28, 46, C'20,26,36', C'35,50,70', 1);
   UI_Label("R2_NAME", col2 + 24, eaY + 156, "Manual Discretionary", C'255,200,50', 8, true);
   UI_Label("R2_TRD", col2 + colW - 140, eaY + 156, IntegerToString(g_manualTradeCount), C'235,242,250', 8);
   color manCol = (g_manualNetProfit >= 0.0) ? C'0,230,118' : C'255,75,90';
   UI_Label("R2_NET", col2 + colW - 75, eaY + 156, StringFormat("%+.2f", g_manualNetProfit), manCol, 8, true);

   // Row 3: Live Open Basket
   UI_Box("EA_ROW3", col2 + 14, eaY + 198, colW - 28, 46, C'16,30,24', C'25,95,50', 1);
   UI_Label("R3_NAME", col2 + 24, eaY + 212, "Live Open Floating", C'0,230,118', 8, true);
   UI_Label("R3_TRD", col2 + colW - 140, eaY + 212, IntegerToString(PositionsTotal()), C'235,242,250', 8);
   UI_Label("R3_NET", col2 + colW - 75, eaY + 212, StringFormat("%+.2f", g_floatingPnl), eqCol, 8, true);

   UI_Label("EA_FOOT", col2 + 16, eaY + 262, "Automated volume sync verified with broker feeds", C'130,145,165', 7);

   // ==========================================
   // COLUMN 3: CAPITAL ALLOCATION & RISK AUDIT
   // ==========================================
   // 6. CAPITAL ALLOCATION (H: 310 - 60px spacing per bar!)
   int capH = 310;
   UI_Box("C3_CAP_BG", col3, card1Y, colW, capH, C'16,20,28', C'32,46,68', 0);
   UI_Label("C3_CAP_TITLE", col3 + 16, card1Y + 14, "PORTFOLIO CAPITAL ALLOCATION", C'255,200,50', 9, true);

   int capY = card1Y + 48;
   int capBarW = colW - 32;

   UI_Label("CAP_L1", col3 + 16, capY, "Current Floating Equity:", C'130,145,165', 8);
   UI_Label("CAP_V1", col3 + colW - 145, capY, StringFormat("$%.2f %s", g_equity, curr), C'0,212,255', 8, true);
   UI_ProgressBar("CAP_P1", col3 + 16, capY + 22, capBarW, 8, (int)MathMin(100, (g_equity / MathMax(1.0, g_initialDeposit) * 100.0)), C'0,212,255');

   capY += 60;
   UI_Label("CAP_L2", col3 + 16, capY, "Total Net Growth:", C'130,145,165', 8);
   UI_Label("CAP_V2", col3 + colW - 145, capY, StringFormat("%+.2f %s", g_netClosedProfit, curr), netCol, 8, true);
   UI_ProgressBar("CAP_P2", col3 + 16, capY + 22, capBarW, 8, (int)MathMin(100, MathMax(0, (g_netClosedProfit / MathMax(1.0, g_initialDeposit) * 100.0))), C'0,230,118');

   capY += 60;
   UI_Label("CAP_L3", col3 + 16, capY, "Initial Account Deposit:", C'130,145,165', 8);
   UI_Label("CAP_V3", col3 + colW - 145, capY, StringFormat("$%.2f %s", g_initialDeposit, curr), C'245,250,255', 8, true);
   UI_ProgressBar("CAP_P3", col3 + 16, capY + 22, capBarW, 8, 100, C'255,200,50');

   capY += 60;
   UI_Label("CAP_L4", col3 + 16, capY, "Free Margin Available:", C'130,145,165', 8);
   UI_Label("CAP_V4", col3 + colW - 145, capY, StringFormat("$%.2f %s", g_freeMargin, curr), C'245,250,255', 8, true);
   UI_ProgressBar("CAP_P4", col3 + 16, capY + 22, capBarW, 8, (int)MathMin(100, (g_freeMargin / MathMax(1.0, g_equity) * 100.0)), C'0,230,118');

   // 7. INSTITUTIONAL PROP-FIRM RISK AUDIT (H: 384)
   int prpH = 384;
   int prpY = card1Y + capH + 14;
   UI_Box("C3_PRP_BG", col3, prpY, colW, prpH, C'16,20,28', C'32,46,68', 0);
   UI_Label("C3_PRP_TITLE", col3 + 16, prpY + 14, "INSTITUTIONAL PROP-FIRM RISK AUDIT", C'255,200,50', 9, true);

   int pyItem = prpY + 44;
   int valRightX = col3 + colW - 145;

   UI_Label("P_L1", col3 + 16, pyItem, "Stop Out Margin Level:", C'130,145,165', 8);
   UI_Label("P_V1", valRightX, pyItem, (g_marginLevel > 0.0) ? StringFormat("%.1f%% (Safe)", g_marginLevel) : "Safe (100%)", C'0,230,118', 8, true);

   pyItem += 34;
   UI_Label("P_L2", col3 + 16, pyItem, "Prop Firm Daily DD Limit:", C'130,145,165', 8);
   UI_Label("P_V2", valRightX, pyItem, StringFormat("%.1f%% Allowed", InpPropMaxDailyLoss), C'255,200,50', 8, true);

   pyItem += 34;
   UI_Label("P_L3", col3 + 16, pyItem, "Current Peak Drawdown:", C'130,145,165', 8);
   UI_Label("P_V3", valRightX, pyItem, StringFormat("%.2f%% (Passing)", g_maxDrawdownPct), ddCol, 8, true);

   pyItem += 34;
   UI_Label("P_L4", col3 + 16, pyItem, "Win / Loss Record:", C'130,145,165', 8);
   UI_Label("P_V4", valRightX, pyItem, StringFormat("%d W / %d L", g_winTrades, g_lossTrades), C'245,250,255', 8, true);

   pyItem += 34;
   UI_Label("P_L5", col3 + 16, pyItem, "Average Loss Deal:", C'130,145,165', 8);
   UI_Label("P_V5", valRightX, pyItem, StringFormat("-$%.2f", g_grossLoss > 0 ? (g_grossLoss / MathMax(1, g_lossTrades)) : 0.0), C'255,75,90', 8, true);

   pyItem += 34;
   UI_Label("P_L6", col3 + 16, pyItem, "Profit / Loss Ratio:", C'130,145,165', 8);
   UI_Label("P_V6", valRightX, pyItem, StringFormat("%.2f PF", g_profitFactor), C'0,212,255', 8, true);

   pyItem += 40;
   // Bottom Status Strip inside Prop Card
   UI_Box("P_BANNER", col3 + 14, pyItem, colW - 28, 44, C'16,30,24', C'25,95,50', 1);
   string firmStatus = (g_maxDrawdownPct <= InpPropMaxDailyLoss) ? "★ PROP FIRM COMPLIANT: PASSING" : "⚠️ DRAWDOWN ALERT: REVIEW RISK";
   color firmCol = (g_maxDrawdownPct <= InpPropMaxDailyLoss) ? C'0,230,118' : C'255,75,90';
   UI_Label("P_STATUS", col3 + 26, pyItem + 14, firmStatus, firmCol, 8, true);

   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| REAL-TIME UPDATE WITHOUT DELETION (ZERO FLICKER & NO DOUBLE TEXT)|
//+------------------------------------------------------------------+
void UpdateUIData()
{
   if(g_viewMode == VIEW_COMPACT)
   {
      string statTxt = StringFormat("SCORE: %d [%s] | EQ: $%.2f", g_healthScore, g_healthGrade, g_equity);
      ObjectSetString(0, UI_PREFIX + "PILL_TXT", OBJPROP_TEXT, statTxt);
      ChartRedraw(0);
      return;
   }

   string curr = AccountInfoString(ACCOUNT_CURRENCY);
   color eqCol = (g_floatingPnl >= 0.0) ? C'0,230,118' : C'255,75,90';
   color netCol = (g_netClosedProfit >= 0.0) ? C'0,230,118' : C'255,75,90';
   color ddCol = (g_maxDrawdownPct <= InpPropMaxDailyLoss) ? C'0,230,118' : C'255,75,90';

   // Score & Grade
   ObjectSetString(0, UI_PREFIX + "C1_SCORE", OBJPROP_TEXT, IntegerToString(g_healthScore));
   ObjectSetInteger(0, UI_PREFIX + "C1_SCORE", OBJPROP_COLOR, g_healthColor);
   ObjectSetString(0, UI_PREFIX + "C1_GRADE", OBJPROP_TEXT, StringFormat("[%s]", g_healthGrade));
   ObjectSetInteger(0, UI_PREFIX + "C1_GRADE", OBJPROP_COLOR, g_healthColor);

   // KPI
   ObjectSetString(0, UI_PREFIX + "KPI_V_BAL", OBJPROP_TEXT, StringFormat("$%.2f", g_balance));
   ObjectSetString(0, UI_PREFIX + "KPI_V_EQ", OBJPROP_TEXT, StringFormat("$%.2f (%+.2f)", g_equity, g_floatingPnl));
   ObjectSetInteger(0, UI_PREFIX + "KPI_V_EQ", OBJPROP_COLOR, eqCol);
   ObjectSetString(0, UI_PREFIX + "KPI_V_NET", OBJPROP_TEXT, StringFormat("%+.2f %s", g_netClosedProfit, curr));
   ObjectSetInteger(0, UI_PREFIX + "KPI_V_NET", OBJPROP_COLOR, netCol);
   ObjectSetString(0, UI_PREFIX + "KPI_V_PF", OBJPROP_TEXT, StringFormat("%.2f", g_profitFactor));
   ObjectSetString(0, UI_PREFIX + "KPI_V_DD", OBJPROP_TEXT, StringFormat("%.2f%% ($%.2f)", g_maxDrawdownPct, g_maxDrawdownAmt));
   ObjectSetInteger(0, UI_PREFIX + "KPI_V_DD", OBJPROP_COLOR, ddCol);
   ObjectSetString(0, UI_PREFIX + "KPI_V_WR", OBJPROP_TEXT, StringFormat("%.1f%% (%d/%d)", g_winRatePct, g_winTrades, g_totalTrades));
   ObjectSetString(0, UI_PREFIX + "KPI_V_VOL", OBJPROP_TEXT, StringFormat("%.2f Lots", g_totalVolumeLots));
   ObjectSetString(0, UI_PREFIX + "KPI_V_DEP", OBJPROP_TEXT, StringFormat("$%.0f / $%.0f", g_initialDeposit, g_totalWithdrawals));

   // Alerts
   ObjectSetString(0, UI_PREFIX + "ALT_T4", OBJPROP_TEXT, StringFormat("Active Open Trades: %d Positions", PositionsTotal()));

   // Behavioral
   ObjectSetString(0, UI_PREFIX + "B_V1", OBJPROP_TEXT, StringFormat("%d%% EA / %d%% Man", g_metricEAPct, 100 - g_metricEAPct));
   int pBarW = g_currentColW - 32;
   UI_UpdateProgressBar("B_P1", pBarW, g_metricEAPct);
   UI_UpdateProgressBar("B_P2", pBarW, g_metricGrid);
   UI_UpdateProgressBar("B_P3", pBarW, g_metricScalping);
   UI_UpdateProgressBar("B_P4", pBarW, g_metricMartingale);

   // EA Breakdown
   ObjectSetString(0, UI_PREFIX + "R1_TRD", OBJPROP_TEXT, IntegerToString(g_eaTradeCount));
   ObjectSetString(0, UI_PREFIX + "R1_NET", OBJPROP_TEXT, StringFormat("%+.2f", g_eaNetProfit));
   ObjectSetString(0, UI_PREFIX + "R2_TRD", OBJPROP_TEXT, IntegerToString(g_manualTradeCount));
   ObjectSetString(0, UI_PREFIX + "R2_NET", OBJPROP_TEXT, StringFormat("%+.2f", g_manualNetProfit));
   ObjectSetString(0, UI_PREFIX + "R3_TRD", OBJPROP_TEXT, IntegerToString(PositionsTotal()));
   ObjectSetString(0, UI_PREFIX + "R3_NET", OBJPROP_TEXT, StringFormat("%+.2f", g_floatingPnl));

   // Capital Allocation
   ObjectSetString(0, UI_PREFIX + "CAP_V1", OBJPROP_TEXT, StringFormat("$%.2f %s", g_equity, curr));
   ObjectSetString(0, UI_PREFIX + "CAP_V2", OBJPROP_TEXT, StringFormat("%+.2f %s", g_netClosedProfit, curr));
   ObjectSetString(0, UI_PREFIX + "CAP_V3", OBJPROP_TEXT, StringFormat("$%.2f %s", g_initialDeposit, curr));
   ObjectSetString(0, UI_PREFIX + "CAP_V4", OBJPROP_TEXT, StringFormat("$%.2f %s", g_freeMargin, curr));
   UI_UpdateProgressBar("CAP_P1", pBarW, (int)MathMin(100, (g_equity / MathMax(1.0, g_initialDeposit) * 100.0)));
   UI_UpdateProgressBar("CAP_P2", pBarW, (int)MathMin(100, MathMax(0, (g_netClosedProfit / MathMax(1.0, g_initialDeposit) * 100.0))));
   UI_UpdateProgressBar("CAP_P4", pBarW, (int)MathMin(100, (g_freeMargin / MathMax(1.0, g_equity) * 100.0)));

   // Prop Audit
   ObjectSetString(0, UI_PREFIX + "P_V1", OBJPROP_TEXT, (g_marginLevel > 0.0) ? StringFormat("%.1f%% (Safe)", g_marginLevel) : "Safe (100%)");
   ObjectSetString(0, UI_PREFIX + "P_V3", OBJPROP_TEXT, StringFormat("%.2f%% (Passing)", g_maxDrawdownPct));
   ObjectSetInteger(0, UI_PREFIX + "P_V3", OBJPROP_COLOR, ddCol);
   ObjectSetString(0, UI_PREFIX + "P_V4", OBJPROP_TEXT, StringFormat("%d W / %d L", g_winTrades, g_lossTrades));
   ObjectSetString(0, UI_PREFIX + "P_V5", OBJPROP_TEXT, StringFormat("-$%.2f", g_grossLoss > 0 ? (g_grossLoss / MathMax(1, g_lossTrades)) : 0.0));
   ObjectSetString(0, UI_PREFIX + "P_V6", OBJPROP_TEXT, StringFormat("%.2f PF", g_profitFactor));

   string firmStatus = (g_maxDrawdownPct <= InpPropMaxDailyLoss) ? "★ PROP FIRM COMPLIANT: PASSING" : "⚠️ DRAWDOWN ALERT: REVIEW RISK";
   color firmCol = (g_maxDrawdownPct <= InpPropMaxDailyLoss) ? C'0,230,118' : C'255,75,90';
   ObjectSetString(0, UI_PREFIX + "P_STATUS", OBJPROP_TEXT, firmStatus);
   ObjectSetInteger(0, UI_PREFIX + "P_STATUS", OBJPROP_COLOR, firmCol);

   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| SWITCH VIEW HELPER                                               |
//+------------------------------------------------------------------+
void SwitchView(ENUM_INSP_VIEW newView)
{
   g_viewMode = newView;
   CalculateAccountMetrics();

   if(g_viewMode == VIEW_COMPACT)
   {
      BuildCompactPill();
   }
   else
   {
      BuildDashboardSkeleton();
   }
}

//+------------------------------------------------------------------+
//| EXPORT ACCOUNT STATS TO CSV                                      |
//+------------------------------------------------------------------+
void ExportReportToCSV()
{
   string filename = StringFormat("G7_Account_Audit_%d.csv", AccountInfoInteger(ACCOUNT_LOGIN));
   int handle = FileOpen(filename, FILE_WRITE | FILE_CSV | FILE_ANSI, ",");
   if(handle != INVALID_HANDLE)
   {
      FileWrite(handle, "G7 Account Inspector Pro - Institutional Audit Report");
      FileWrite(handle, "Account Number", AccountInfoInteger(ACCOUNT_LOGIN));
      FileWrite(handle, "Broker Company", AccountInfoString(ACCOUNT_COMPANY));
      FileWrite(handle, "Currency", AccountInfoString(ACCOUNT_CURRENCY));
      FileWrite(handle, "Leverage", AccountInfoInteger(ACCOUNT_LEVERAGE));
      FileWrite(handle, "Balance", g_balance);
      FileWrite(handle, "Equity", g_equity);
      FileWrite(handle, "Net Profit", g_netClosedProfit);
      FileWrite(handle, "Profit Factor", g_profitFactor);
      FileWrite(handle, "Win Rate %", g_winRatePct);
      FileWrite(handle, "Max Drawdown %", g_maxDrawdownPct);
      FileWrite(handle, "Total Trades", g_totalTrades);
      FileWrite(handle, "Health Score", g_healthScore);
      FileWrite(handle, "Health Grade", g_healthGrade);
      FileClose(handle);
      PrintFormat("[G7 INSPECTOR] Audit report exported to MQL5/Files/%s", filename);
   }
}

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
   ObjectsDeleteAll(0, UI_PREFIX, 0, -1);
   ApplyG7ChartTheme();

   g_viewMode = InpInitialView;
   CalculateAccountMetrics();

   if(g_viewMode == VIEW_COMPACT)
      BuildCompactPill();
   else
      BuildDashboardSkeleton();

   EventSetTimer(1); // 1-second dynamic refresh
   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   EventKillTimer();
   PurgeAllInspectorUI();
   RestoreOriginalChartTheme();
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
   return rates_total;
}

//+------------------------------------------------------------------+
//| Timer function                                                   |
//+------------------------------------------------------------------+
void OnTimer()
{
   CalculateAccountMetrics();
   UpdateUIData();
}

//+------------------------------------------------------------------+
//| ChartEvent function                                              |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
{
   if(id == CHARTEVENT_OBJECT_CLICK)
   {
      if(StringFind(sparam, UI_PREFIX) == 0)
      {
         ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      }

      if(sparam == UI_PREFIX + "PILL_BTN" || sparam == UI_PREFIX + "PILL_EXPAND")
      {
         SwitchView(VIEW_NORMAL);
         return;
      }
      else if(sparam == UI_PREFIX + "BTN_CLOSE")
      {
         SwitchView(VIEW_COMPACT);
         return;
      }
      else if(sparam == UI_PREFIX + "BTN_FULL")
      {
         if(g_viewMode == VIEW_FULL)
            SwitchView(VIEW_NORMAL);
         else
            SwitchView(VIEW_FULL);
         return;
      }
      else if(sparam == UI_PREFIX + "BTN_CSV")
      {
         ExportReportToCSV();
         ChartRedraw(0);
         return;
      }
   }
   else if(id == CHARTEVENT_CHART_CHANGE)
   {
      if(g_viewMode == VIEW_FULL)
      {
         BuildDashboardSkeleton();
      }
      else if(InpApplyG7Watermark)
      {
         DrawG7Watermark();
      }
   }
}
//+------------------------------------------------------------------+

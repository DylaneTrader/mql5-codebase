//+------------------------------------------------------------------+
//|                                Azimuth_Midnight_Drawdown_HUD.mq5 |
//|                                  Copyright 2026, Azimuth Studio  |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
// Read-only chart HUD indicator for MetaTrader 5 (zero trading orders,
// zero DLLs, zero network calls):
//   1. Tracks real-time daily floating drawdown from the configurable
//      server reset time (default 00:00) using Max(Balance, Equity),
//      Balance-Only, or Equity-Only reference modes.
//   2. Persists today's midnight anchor & worst intraday floating DD
//      across terminal restarts via Account-scoped GlobalVariables
//      (automatically isolated when running inside Strategy Tester).
//   3. Breaks down floating P&L (including swaps) + closed daily P&L
//      by Magic Number so multi-EA traders can spot which strategy is
//      consuming their daily drawdown allowance.
//   4. Monitors live Bid/Ask spread vs session median & highlights
//      23:00-00:15 rollover spread spikes on the chart HUD.
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Azimuth Studio"
#property link        "https://www.mql5.com"
#property version     "1.10"
#property description "Read-only Server-Midnight Daily Floating Drawdown & Rollover Spread HUD."
#property description "Tracks Max(Balance, Equity) daily reset, worst intraday DD peak, per-Magic P&L, and rollover spread widening."
#property indicator_chart_window
#property indicator_plots 0

enum ENUM_AZM_DD_ANCHOR_MODE
  {
   AZM_ANCHOR_MAX_BAL_EQ = 0, // Max(Balance, Equity) at Reset (FTMO / Standard Prop)
   AZM_ANCHOR_BALANCE    = 1, // Balance Only at Reset
   AZM_ANCHOR_EQUITY     = 2  // Equity Only at Reset
  };

input group "=== Daily Drawdown Reset & Limits ==="
input ENUM_AZM_DD_ANCHOR_MODE InpAnchorMode        = AZM_ANCHOR_MAX_BAL_EQ; // Daily Reference Formula
input int                     InpResetHour         = 0;                     // Server Reset Hour (0..23)
input int                     InpResetMinute       = 0;                     // Server Reset Minute (0..59)
input double                  InpMaxDailyLossPct   = 5.0;                   // Daily Loss Limit (%)
input double                  InpWarnRatioPct      = 80.0;                  // Warning Threshold (% of Limit, e.g. 80% = 4.0% DD)

input group "=== Rollover Spread Monitor & Display ==="
input double                  InpRolloverSpikePips = 3.0;                   // Highlight Spread Above (Pips)
input int                     InpCornerX           = 16;                    // HUD Left Offset (px)
input int                     InpCornerY           = 28;                    // HUD Top Offset (px)
input bool                    InpAlertSoundOnWarn  = false;                 // Play Sound Once When Warning Threshold Hit

#define AZM_HUD_PREFIX "AZM_DDHUD_"

//--- Runtime state
int      g_dayKey           = -1;
double   g_dayAnchor        = 0.0;
double   g_worstDdPctToday  = 0.0;
double   g_maxSpreadPipsDay = 0.0;
double   g_rolloverMaxPips  = 0.0;
bool     g_warnedToday      = false;
bool     g_isTester         = false;

//+------------------------------------------------------------------+
//| Pip size helper (handles 5-digit FX, 3-digit JPY, 2-digit XAU)   |
//+------------------------------------------------------------------+
double AzmPipSize(const string sym)
  {
   int digits = (int)SymbolInfoInteger(sym, SYMBOL_DIGITS);
   double pt  = SymbolInfoDouble(sym, SYMBOL_POINT);
   if(pt <= 0.0)
      return 0.0001;
   if(digits == 5 || digits == 3)
      return pt * 10.0;
   if(digits == 2 || digits == 1)
      return pt * 10.0;
   return pt;
  }

//+------------------------------------------------------------------+
//| Compute current reset-day integer key YYYYMMDD shifted by reset  |
//+------------------------------------------------------------------+
int AzmComputeResetDayKey(const datetime serverNow, datetime &resetStartOut)
  {
   int effHour = MathMax(0, MathMin(23, InpResetHour));
   int effMin  = MathMax(0, MathMin(59, InpResetMinute));
   int shiftSec = effHour * 3600 + effMin * 60;

   datetime shifted = serverNow - shiftSec;
   MqlDateTime dt;
   TimeToStruct(shifted, dt);

   MqlDateTime dayStartStruct = dt;
   dayStartStruct.hour = 0;
   dayStartStruct.min  = 0;
   dayStartStruct.sec  = 0;
   resetStartOut = StructToTime(dayStartStruct) + shiftSec;

   return dt.year * 10000 + dt.mon * 100 + dt.day;
  }

//+------------------------------------------------------------------+
//| Compute reference anchor value for a fresh trading day           |
//+------------------------------------------------------------------+
double AzmFreshAnchorValue()
  {
   double bal = AccountInfoDouble(ACCOUNT_BALANCE);
   double eq  = AccountInfoDouble(ACCOUNT_EQUITY);
   if(InpAnchorMode == AZM_ANCHOR_BALANCE)
      return bal;
   if(InpAnchorMode == AZM_ANCHOR_EQUITY)
      return eq;
   return MathMax(bal, eq);
  }

//+------------------------------------------------------------------+
//| Build account-scoped GlobalVariable names                        |
//+------------------------------------------------------------------+
string AzmGvName(const string suffix)
  {
   long login = AccountInfoInteger(ACCOUNT_LOGIN);
   return StringFormat("AZM_DDHUD_%I64d_%d_%s", login, (int)InpAnchorMode, suffix);
  }

//+------------------------------------------------------------------+
//| Synchronize or initialize daily anchor & peak drawdown           |
//+------------------------------------------------------------------+
void AzmSyncDailyState(const int currentKey)
  {
   if(g_dayKey == currentKey && g_dayAnchor > 0.0)
      return;

   if(!g_isTester)
     {
      string gvDay   = AzmGvName("DAY");
      string gvAnc   = AzmGvName("ANCHOR");
      string gvWorst = AzmGvName("WORST_DD");
      string gvRSpd  = AzmGvName("ROLL_SPD");

      if(GlobalVariableCheck(gvDay) && GlobalVariableCheck(gvAnc))
        {
         int savedDay = (int)MathRound(GlobalVariableGet(gvDay));
         double savedAnc = GlobalVariableGet(gvAnc);
         if(savedDay == currentKey && savedAnc > 0.0)
           {
            g_dayKey          = currentKey;
            g_dayAnchor       = savedAnc;
            g_worstDdPctToday = GlobalVariableCheck(gvWorst) ? GlobalVariableGet(gvWorst) : 0.0;
            g_rolloverMaxPips = GlobalVariableCheck(gvRSpd)  ? GlobalVariableGet(gvRSpd)  : 0.0;
            g_warnedToday     = false;
            return;
           }
        }
     }

   g_dayKey           = currentKey;
   g_dayAnchor        = AzmFreshAnchorValue();
   g_worstDdPctToday  = 0.0;
   g_maxSpreadPipsDay = 0.0;
   g_rolloverMaxPips  = 0.0;
   g_warnedToday      = false;

   if(!g_isTester && g_dayAnchor > 0.0)
     {
      GlobalVariableSet(AzmGvName("DAY"),      (double)g_dayKey);
      GlobalVariableSet(AzmGvName("ANCHOR"),   g_dayAnchor);
      GlobalVariableSet(AzmGvName("WORST_DD"), 0.0);
      GlobalVariableSet(AzmGvName("ROLL_SPD"), 0.0);
     }
  }

//+------------------------------------------------------------------+
//| Persist intraday worst drawdown peak if exceeded                 |
//+------------------------------------------------------------------+
void AzmPersistPeaks()
  {
   if(g_isTester)
      return;
   GlobalVariableSet(AzmGvName("WORST_DD"), g_worstDdPctToday);
   GlobalVariableSet(AzmGvName("ROLL_SPD"), g_rolloverMaxPips);
  }

//+------------------------------------------------------------------+
//| Aggregate closed + floating P&L per Magic Number since reset     |
//+------------------------------------------------------------------+
int AzmCollectMagicBreakdown(const datetime resetStart, long &magics[], double &netPnls[], int &openCounts[])
  {
   ArrayResize(magics, 0);
   ArrayResize(netPnls, 0);
   ArrayResize(openCounts, 0);

   // 1. Open positions (profit + swap)
   int posTotal = PositionsTotal();
   for(int i = 0; i < posTotal; i++)
     {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0)
         continue;
      long mg = PositionGetInteger(POSITION_MAGIC);
      double pnl = PositionGetDouble(POSITION_PROFIT) + PositionGetDouble(POSITION_SWAP);

      int idx = -1;
      int curLen = ArraySize(magics);
      for(int k = 0; k < curLen; k++)
        {
         if(magics[k] == mg)
           {
            idx = k;
            break;
           }
        }
      if(idx < 0)
        {
         idx = curLen;
         ArrayResize(magics, curLen + 1);
         ArrayResize(netPnls, curLen + 1);
         ArrayResize(openCounts, curLen + 1);
         magics[idx]     = mg;
         netPnls[idx]    = 0.0;
         openCounts[idx] = 0;
        }
      netPnls[idx]    += pnl;
      openCounts[idx] += 1;
     }

   // 2. Closed deals since today's reset timestamp
   if(HistorySelect(resetStart, TimeCurrent() + 60))
     {
      int deals = HistoryDealsTotal();
      for(int i = 0; i < deals; i++)
        {
         ulong dTicket = HistoryDealGetTicket(i);
         if(dTicket == 0)
            continue;
         long entryType = HistoryDealGetInteger(dTicket, DEAL_ENTRY);
         if(entryType != DEAL_ENTRY_OUT && entryType != DEAL_ENTRY_INOUT && entryType != DEAL_ENTRY_OUT_BY)
            continue;
         long dtype = HistoryDealGetInteger(dTicket, DEAL_TYPE);
         if(dtype != DEAL_TYPE_BUY && dtype != DEAL_TYPE_SELL)
            continue;

         long mg = HistoryDealGetInteger(dTicket, DEAL_MAGIC);
         double dNet = HistoryDealGetDouble(dTicket, DEAL_PROFIT)
                     + HistoryDealGetDouble(dTicket, DEAL_SWAP)
                     + HistoryDealGetDouble(dTicket, DEAL_COMMISSION)
                     + HistoryDealGetDouble(dTicket, DEAL_FEE);

         int idx = -1;
         int curLen = ArraySize(magics);
         for(int k = 0; k < curLen; k++)
           {
            if(magics[k] == mg)
              {
               idx = k;
               break;
              }
           }
         if(idx < 0)
           {
            idx = curLen;
            ArrayResize(magics, curLen + 1);
            ArrayResize(netPnls, curLen + 1);
            ArrayResize(openCounts, curLen + 1);
            magics[idx]     = mg;
            netPnls[idx]    = 0.0;
            openCounts[idx] = 0;
           }
         netPnls[idx] += dNet;
        }
     }

   // Sort by worst P&L ascending so the biggest drawdown contributor is always shown first
   int n = ArraySize(magics);
   for(int i = 0; i < n - 1; i++)
     {
      for(int j = i + 1; j < n; j++)
        {
         if(netPnls[j] < netPnls[i])
           {
            long   tm = magics[i];     magics[i]     = magics[j];     magics[j]     = tm;
            double tp = netPnls[i];    netPnls[i]    = netPnls[j];    netPnls[j]    = tp;
            int    tc = openCounts[i]; openCounts[i] = openCounts[j]; openCounts[j] = tc;
           }
        }
     }
   return n;
  }

//+------------------------------------------------------------------+
//| UI helper: create or update background rectangle                 |
//+------------------------------------------------------------------+
void AzmUpsertRect(const string name, const int x, const int y, const int w, const int h, const color bg, const color brd)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
     }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, bg);
   ObjectSetInteger(0, name, OBJPROP_COLOR, brd);
  }

//+------------------------------------------------------------------+
//| UI helper: create or update text label                           |
//+------------------------------------------------------------------+
void AzmUpsertLabel(const string name, const int x, const int y, const string txt, const color clr, const int fontSize = 9, const bool bold = false)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, fontSize);
   ObjectSetString(0, name, OBJPROP_FONT, bold ? "Consolas Bold" : "Consolas");
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetString(0, name, OBJPROP_TEXT, txt);
  }

//+------------------------------------------------------------------+
//| Refresh HUD calculation & chart objects                          |
//+------------------------------------------------------------------+
void AzmRefreshHud()
  {
   datetime nowSrv = TimeTradeServer();
   if(nowSrv <= 0)
      nowSrv = TimeCurrent();

   datetime resetStart = 0;
   int dayKey = AzmComputeResetDayKey(nowSrv, resetStart);
   AzmSyncDailyState(dayKey);

   double eq   = AccountInfoDouble(ACCOUNT_EQUITY);
   double bal  = AccountInfoDouble(ACCOUNT_BALANCE);
   string ccy  = AccountInfoString(ACCOUNT_CURRENCY);
   if(StringLen(ccy) == 0)
      ccy = "USD";

   double ddCash = MathMax(0.0, g_dayAnchor - eq);
   double ddPct  = (g_dayAnchor > 0.0) ? (ddCash / g_dayAnchor) * 100.0 : 0.0;
   bool peakUpdated = false;
   if(ddPct > g_worstDdPctToday)
     {
      g_worstDdPctToday = ddPct;
      peakUpdated = true;
     }

   // Live Bid/Ask spread & rollover window (23:00 - 00:15 server time)
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double pip = AzmPipSize(_Symbol);
   double curSpreadPips = (ask > 0.0 && bid > 0.0 && ask >= bid && pip > 0.0) ? (ask - bid) / pip : 0.0;
   if(curSpreadPips > g_maxSpreadPipsDay)
      g_maxSpreadPipsDay = curSpreadPips;

   MqlDateTime srvDt;
   TimeToStruct(nowSrv, srvDt);
   bool inRollover = (srvDt.hour == 23 || (srvDt.hour == 0 && srvDt.min <= 15));
   if(inRollover && curSpreadPips > g_rolloverMaxPips)
     {
      g_rolloverMaxPips = curSpreadPips;
      peakUpdated = true;
     }
   if(peakUpdated)
      AzmPersistPeaks();

   double limitPct = MathMax(0.1, InpMaxDailyLossPct);
   double warnPct  = limitPct * MathMax(10.0, MathMin(100.0, InpWarnRatioPct)) / 100.0;
   double remPct   = limitPct - ddPct;
   double remCash  = (g_dayAnchor > 0.0) ? (remPct / 100.0) * g_dayAnchor : 0.0;

   color statusClr = C'34,197,94';  // Green OK
   color borderClr = C'45,55,72';
   string statusTag = "SAFE";
   if(ddPct >= limitPct)
     {
      statusClr = C'239,68,68';     // Red Breach
      borderClr = C'239,68,68';
      statusTag = "BREACH";
     }
   else if(ddPct >= warnPct)
     {
      statusClr = C'245,158,11';    // Amber Warning
      borderClr = C'245,158,11';
      statusTag = "WARNING";
      if(!g_warnedToday && InpAlertSoundOnWarn && !g_isTester)
        {
         PlaySound("alert.wav");
         g_warnedToday = true;
        }
     }

   long   magics[];
   double netPnls[];
   int    openCounts[];
   int magicRows = AzmCollectMagicBreakdown(resetStart, magics, netPnls, openCounts);
   int showMagics = MathMin(3, magicRows);

   int boxW = 372;
   int boxH = 184 + (showMagics > 0 ? (20 + showMagics * 16) : 18);

   AzmUpsertRect(AZM_HUD_PREFIX + "BG", InpCornerX, InpCornerY, boxW, boxH, C'15,23,42', borderClr);
   AzmUpsertRect(AZM_HUD_PREFIX + "ACCENT", InpCornerX + 1, InpCornerY + 1, boxW - 2, 3, C'56,189,248', C'56,189,248');

   string modeShort = (InpAnchorMode == AZM_ANCHOR_MAX_BAL_EQ) ? "Max(Bal,Eq)" : ((InpAnchorMode == AZM_ANCHOR_BALANCE) ? "Balance" : "Equity");
   int xPad = InpCornerX + 10;
   int yCur = InpCornerY + 10;

   AzmUpsertLabel(
      AZM_HUD_PREFIX + "TITLE",
      xPad,
      yCur,
      StringFormat("AZIMUTH STUDIO · DAILY DD HUD [%s]", statusTag),
      statusClr,
      9,
      true
   );
   yCur += 18;

   AzmUpsertLabel(
      AZM_HUD_PREFIX + "RESET",
      xPad,
      yCur,
      StringFormat("Reset %02d:%02d (%s): %.2f %s", InpResetHour, InpResetMinute, modeShort, g_dayAnchor, ccy),
      C'148,163,184',
      8
   );
   yCur += 16;

   AzmUpsertLabel(
      AZM_HUD_PREFIX + "EQBAL",
      xPad,
      yCur,
      StringFormat("Equity: %.2f %s  |  Bal: %.2f", eq, ccy, bal),
      C'226,232,240',
      8
   );
   yCur += 18;

   AzmUpsertLabel(
      AZM_HUD_PREFIX + "CURDD",
      xPad,
      yCur,
      StringFormat("Live Daily DD : -%.2f%% (-%.2f %s)", ddPct, ddCash, ccy),
      statusClr,
      9,
      true
   );
   yCur += 16;

   AzmUpsertLabel(
      AZM_HUD_PREFIX + "PEAKDD",
      xPad,
      yCur,
      StringFormat("Today Peak DD : -%.2f%%  |  Limit: %.2f%%", g_worstDdPctToday, limitPct),
      C'203,213,225',
      8
   );
   yCur += 16;

   AzmUpsertLabel(
      AZM_HUD_PREFIX + "BUFFER",
      xPad,
      yCur,
      StringFormat("Buffer Left   : %+.2f%% (%+.2f %s)", remPct, remCash, ccy),
      remPct > 1.0 ? C'56,189,248' : statusClr,
      8
   );
   yCur += 18;

   color spdClr = (curSpreadPips >= InpRolloverSpikePips) ? C'245,158,11' : C'148,163,184';
   AzmUpsertLabel(
      AZM_HUD_PREFIX + "SPREAD",
      xPad,
      yCur,
      StringFormat(
         "%s Spread: %.2fp (Max %.2fp | 23h %.2fp)%s",
         _Symbol,
         curSpreadPips,
         g_maxSpreadPipsDay,
         g_rolloverMaxPips,
         inRollover ? " [ROLL]" : ""
      ),
      spdClr,
      8
   );
   yCur += 18;

   if(showMagics == 0)
     {
      AzmUpsertLabel(AZM_HUD_PREFIX + "M_HDR", xPad, yCur, "Magic Attribution: no active/closed trades today", C'100,116,139', 8);
      for(int m = 0; m < 3; m++)
         ObjectDelete(0, AZM_HUD_PREFIX + StringFormat("M_%d", m));
      yCur += 18;
     }
   else
     {
      AzmUpsertLabel(AZM_HUD_PREFIX + "M_HDR", xPad, yCur, "Today P&L by Magic (Closed + Floating + Swap):", C'148,163,184', 8);
      yCur += 16;
      for(int m = 0; m < 3; m++)
        {
         string mName = AZM_HUD_PREFIX + StringFormat("M_%d", m);
         if(m < showMagics)
           {
            string mgLbl = (magics[m] == 0) ? "Manual (0)" : StringFormat("#%I64d", magics[m]);
            color  mClr  = (netPnls[m] < 0.0) ? C'248,113,113' : C'74,222,128';
            AzmUpsertLabel(
               mName,
               xPad,
               yCur,
               StringFormat(" %-12s : %+.2f %s (%d open)", mgLbl, netPnls[m], ccy, openCounts[m]),
               mClr,
               8
            );
            yCur += 16;
           }
         else
           {
            ObjectDelete(0, mName);
           }
        }
      yCur += 4;
     }

   AzmUpsertLabel(
      AZM_HUD_PREFIX + "BRAND",
      xPad,
      yCur,
      "Azimuth Studio · Read-Only Prop Risk & Rollover Guard",
      C'100,116,139',
      8,
      false
   );

   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   g_isTester = (MQLInfoInteger(MQL_TESTER) != 0);
   EventSetTimer(1);
   AzmRefreshHud();
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0, AZM_HUD_PREFIX);
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Timer handler (updates HUD even during quiet tick intervals)     |
//+------------------------------------------------------------------+
void OnTimer()
  {
   AzmRefreshHud();
  }

//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(
   const int rates_total,
   const int prev_calculated,
   const datetime &time[],
   const double &open[],
   const double &high[],
   const double &low[],
   const double &close[],
   const long &tick_volume[],
   const long &volume[],
   const int &spread[]
)
  {
   AzmRefreshHud();
   return(rates_total);
  }
//+------------------------------------------------------------------+

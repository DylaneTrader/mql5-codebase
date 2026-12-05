//+------------------------------------------------------------------+
//|                       PropFirm_Consistency_Drawdown_Monitor.mq5 |
//|                                    Copyright 2026, Nazim Yurtcan |
//|                             https://www.mql5.com/en/users/nzmyrtcn |
//+------------------------------------------------------------------+
#property strict
#property copyright   "Copyright 2026, Nazim Yurtcan"
#property link        "https://www.mql5.com/en/users/nzmyrtcn"
#property description "Read-only PropFirm daily/total drawdown and consistency monitor // closed-bar shift >= 1, zero-divide guards."
#property version     "1.00"
#property indicator_chart_window
#property indicator_buffers 4
#property indicator_plots   4
#property indicator_type1   DRAW_NONE
#property indicator_label1  "Monitor State (0=OK,1=Warn,2=Breach)"
#property indicator_type2   DRAW_NONE
#property indicator_label2  "Daily Drawdown (%)"
#property indicator_type3   DRAW_NONE
#property indicator_label3  "Total Drawdown (%)"
#property indicator_type4   DRAW_NONE
#property indicator_label4  "Consistency Ratio (%)"

#include "propfirm_consistency_and_drawdown_core.mqh"

//--- Input parameters (documented)
input double InpInitialBalance    = 100000.0; // Initial Account Balance (Account Currency)
input double InpMaxDailyDdPct     = 5.0;      // Max Daily Drawdown Limit (%)
input double InpMaxTotalDdPct     = 10.0;     // Max Total Drawdown Limit (%)
input double InpConsistencyCapPct = 30.0;     // Consistency Cap: Max Single-Day Share (%)
input int    InpClosedBarShift    = 1;        // Closed Bar Shift (>= 1, Anti-Repaint)
input int    InpLookbackDays      = 30;       // Closed Trade History Lookback (Days)
input int    InpPanelX            = 20;       // HUD Panel X Offset (Top-Right)
input int    InpPanelY            = 20;       // HUD Panel Y Offset (Top-Right)
input bool   InpShowHud           = true;     // Display Read-Only Chart HUD Panel

//--- HUD constants
const string PFCD_HUD_PREFIX = "PFCD_HUD_";
const color  CLR_HUD_BG      = C'20,24,33';
const color  CLR_HUD_BORDER  = C'58,68,88';
const color  CLR_HUD_HDR     = C'230,236,245';
const color  CLR_HUD_TEXT    = C'195,205,220';
const color  CLR_HUD_OK      = C'46,204,113';
const color  CLR_HUD_WARN    = C'243,156,18';
const color  CLR_HUD_BREACH  = C'255,75,75';

//--- Indicator buffers
double ExtStateBuf[];
double ExtDailyDdBuf[];
double ExtTotalDdBuf[];
double ExtConsistencyBuf[];

//--- Runtime state
double g_peakEquity     = 0.0;
double g_dayStartEquity = 0.0;
int    g_activeDayKey   = -1;
ulong  g_lastHudMs      = 0;
ulong  g_lastHistMs     = 0;
double g_cachedDailyProfits[];

//+------------------------------------------------------------------+
//| Compute YYYYMMDD integer day key                                 |
//+------------------------------------------------------------------+
int PfcdDayKey(const datetime ts)
  {
   MqlDateTime dt;
   TimeToStruct(ts, dt);
   return(dt.year * 10000 + dt.mon * 100 + dt.day);
  }

//+------------------------------------------------------------------+
//| Aggregate closed-deal realized PnL per trading day               |
//+------------------------------------------------------------------+
void CollectDailyProfits(const datetime end_time, const int lookback_days, double &daily_profits[])
  {
   ArrayResize(daily_profits, 0);
   int safe_days = MathMax(1, lookback_days);
   datetime start_time = end_time - (datetime)safe_days * 86400;
   if(!HistorySelect(start_time, end_time))
      return;

   int    day_keys[];
   int    total_deals = HistoryDealsTotal();
   for(int i = 0; i < total_deals; i++)
     {
      ulong ticket = HistoryDealGetTicket(i);
      if(ticket == 0)
         continue;
      long entry_type = HistoryDealGetInteger(ticket, DEAL_ENTRY);
      if(entry_type != DEAL_ENTRY_OUT && entry_type != DEAL_ENTRY_OUT_BY)
         continue;
      long deal_type = HistoryDealGetInteger(ticket, DEAL_TYPE);
      if(deal_type != DEAL_TYPE_BUY && deal_type != DEAL_TYPE_SELL)
         continue;

      datetime deal_time = (datetime)HistoryDealGetInteger(ticket, DEAL_TIME);
      int key = PfcdDayKey(deal_time);
      double pnl = HistoryDealGetDouble(ticket, DEAL_PROFIT)
                 + HistoryDealGetDouble(ticket, DEAL_SWAP)
                 + HistoryDealGetDouble(ticket, DEAL_COMMISSION);

      int found = -1;
      int sz = ArraySize(day_keys);
      for(int k = 0; k < sz; k++)
        {
         if(day_keys[k] == key)
           {
            found = k;
            break;
           }
        }
      if(found >= 0)
        {
         daily_profits[found] += pnl;
        }
      else
        {
         ArrayResize(day_keys, sz + 1);
         ArrayResize(daily_profits, sz + 1);
         day_keys[sz]      = key;
         daily_profits[sz] = pnl;
        }
     }
  }

//+------------------------------------------------------------------+
//| Create or update HUD rectangle label                             |
//+------------------------------------------------------------------+
void HudSetRect(const string name, const int x, const int y, const int w, const int h)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_RIGHT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, CLR_HUD_BG);
   ObjectSetInteger(0, name, OBJPROP_COLOR, CLR_HUD_BORDER);
  }

//+------------------------------------------------------------------+
//| Create or update HUD text label                                  |
//+------------------------------------------------------------------+
void HudSetLabel(const string name, const int x, const int y, const string text, const color clr, const int font_size = 9)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_RIGHT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, font_size);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
  }

//+------------------------------------------------------------------+
//| Render read-only HUD panel                                       |
//+------------------------------------------------------------------+
void RenderHud(const SPfcdMetricsResult &res, const int state_code)
  {
   if(!InpShowHud)
      return;
   ulong now_ms = GetTickCount64();
   if(g_lastHudMs != 0 && (now_ms - g_lastHudMs) < 250)
      return;
   g_lastHudMs = now_ms;

   int box_w = 320;
   int box_h = 132;
   int x0    = MathMax(10, InpPanelX) + box_w;
   int y0    = MathMax(10, InpPanelY);

   HudSetRect(PFCD_HUD_PREFIX + "BG", x0, y0, box_w, box_h);
   HudSetLabel(PFCD_HUD_PREFIX + "HDR", x0 - 12, y0 + 10, "PROPFIRM CONSISTENCY & DD MONITOR", CLR_HUD_HDR, 9);

   string status_txt = (state_code == 2) ? "BREACH" : ((state_code == 1) ? "WARNING" : "OK");
   color  status_clr = (state_code == 2) ? CLR_HUD_BREACH : ((state_code == 1) ? CLR_HUD_WARN : CLR_HUD_OK);
   HudSetLabel(PFCD_HUD_PREFIX + "STS", x0 - 12, y0 + 30, StringFormat("Status: %s (Shift=%d)", status_txt, res.closed_bar_shift_used), status_clr, 9);
   HudSetLabel(PFCD_HUD_PREFIX + "DDD", x0 - 12, y0 + 50, StringFormat("Daily DD: %.2f%% / %.2f%%", res.daily_drawdown_pct, InpMaxDailyDdPct), CLR_HUD_TEXT, 9);
   HudSetLabel(PFCD_HUD_PREFIX + "TDD", x0 - 12, y0 + 70, StringFormat("Total DD: %.2f%% / %.2f%%", res.drawdown_pct, InpMaxTotalDdPct), CLR_HUD_TEXT, 9);
   HudSetLabel(PFCD_HUD_PREFIX + "CON", x0 - 12, y0 + 90, StringFormat("Consistency: %.2f%% / %.2f%%", res.consistency_ratio_pct, InpConsistencyCapPct), CLR_HUD_TEXT, 9);
   HudSetLabel(PFCD_HUD_PREFIX + "PNL", x0 - 12, y0 + 110, StringFormat("Net: %.2f | BestDay: %.2f", res.total_net_profit, res.max_day_profit), CLR_HUD_TEXT, 9);
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(!(InpInitialBalance > 1e-9) || InpMaxDailyDdPct <= 0.0 || InpMaxTotalDdPct <= 0.0 ||
      InpConsistencyCapPct <= 0.0 || InpClosedBarShift < 1 || InpLookbackDays < 1)
     {
      Print("INIT_PARAMETERS_INCORRECT: Check balance > 0, limits > 0, ClosedBarShift >= 1.");
      return(INIT_PARAMETERS_INCORRECT);
     }

   SetIndexBuffer(0, ExtStateBuf, INDICATOR_DATA);
   SetIndexBuffer(1, ExtDailyDdBuf, INDICATOR_DATA);
   SetIndexBuffer(2, ExtTotalDdBuf, INDICATOR_DATA);
   SetIndexBuffer(3, ExtConsistencyBuf, INDICATOR_DATA);

   ArraySetAsSeries(ExtStateBuf, true);
   ArraySetAsSeries(ExtDailyDdBuf, true);
   ArraySetAsSeries(ExtTotalDdBuf, true);
   ArraySetAsSeries(ExtConsistencyBuf, true);

   IndicatorSetString(INDICATOR_SHORTNAME, "PropFirm Consistency & DD Monitor");
   IndicatorSetInteger(INDICATOR_DIGITS, 2);

   double eq = AccountInfoDouble(ACCOUNT_EQUITY);
   g_peakEquity     = MathMax(InpInitialBalance, eq);
   g_dayStartEquity = (eq > 1e-9) ? eq : InpInitialBalance;
   g_activeDayKey   = -1;
   g_lastHudMs      = 0;
   g_lastHistMs     = 0;
   ArrayResize(g_cachedDailyProfits, 0);

   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, PFCD_HUD_PREFIX);
   ChartRedraw(0);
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
   if(rates_total <= 1 || prev_calculated < 0 || prev_calculated > rates_total)
      return(0);

   int shift = PfcdEnforceClosedBarShift(InpClosedBarShift);
   if(rates_total <= shift)
      return(0);

   int closed_idx = ArrayGetAsSeries(time) ? shift : (rates_total - 1 - shift);
   datetime closed_bar_time = time[closed_idx];

   double current_equity = AccountInfoDouble(ACCOUNT_EQUITY);
   if(!(current_equity > 1e-9))
      current_equity = AccountInfoDouble(ACCOUNT_BALANCE);
   if(!(current_equity > 1e-9))
      current_equity = InpInitialBalance;

   if(current_equity > g_peakEquity)
      g_peakEquity = current_equity;
   if(!(g_peakEquity > 1e-9))
      g_peakEquity = InpInitialBalance;

   int day_key = PfcdDayKey(closed_bar_time);
   bool day_changed = (day_key != g_activeDayKey);
   if(day_changed)
     {
      g_activeDayKey   = day_key;
      g_dayStartEquity = (current_equity > 1e-9) ? current_equity : InpInitialBalance;
     }

   ulong now_hist_ms = GetTickCount64();
   if(day_changed || g_lastHistMs == 0 || (now_hist_ms - g_lastHistMs) >= 2000)
     {
      CollectDailyProfits(closed_bar_time, InpLookbackDays, g_cachedDailyProfits);
      g_lastHistMs = now_hist_ms;
     }

   SPfcdMetricsResult res;
   if(!PfcdEvaluateMetrics(InpInitialBalance,
                           g_peakEquity,
                           g_dayStartEquity,
                           current_equity,
                           g_cachedDailyProfits,
                           InpConsistencyCapPct,
                           InpMaxDailyDdPct,
                           InpMaxTotalDdPct,
                           shift,
                           res))
      return(0);

   int state_code = 0;
   if(res.max_drawdown_breached || res.daily_drawdown_breached || res.consistency_breached)
      state_code = 2;
   else if((InpMaxDailyDdPct > 1e-9 && (res.daily_drawdown_pct / InpMaxDailyDdPct) >= 0.8) ||
           (InpMaxTotalDdPct > 1e-9 && (res.drawdown_pct / InpMaxTotalDdPct) >= 0.8) ||
           (InpConsistencyCapPct > 1e-9 && (res.consistency_ratio_pct / InpConsistencyCapPct) >= 0.8))
      state_code = 1;

   int limit = (prev_calculated == 0) ? (rates_total - 1) : (rates_total - prev_calculated);
   if(limit < shift)
      limit = shift;
   if(limit >= rates_total)
      limit = rates_total - 1;

   for(int i = shift; i <= limit; i++)
     {
      ExtStateBuf[i]       = (double)state_code;
      ExtDailyDdBuf[i]     = res.daily_drawdown_pct;
      ExtTotalDdBuf[i]     = res.drawdown_pct;
      ExtConsistencyBuf[i] = res.consistency_ratio_pct;
     }

   RenderHud(res, state_code);
   return(rates_total);
  }
//+------------------------------------------------------------------+

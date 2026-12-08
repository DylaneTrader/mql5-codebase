//+------------------------------------------------------------------+
//|                                      ExecutionCostInspector.mq5  |
//|                                                  Maksim Agarkov  |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Maksim Agarkov"
#property link      "https://www.mql5.com"
#property version   "1.00"
#property description "Read-only MT5 utility that audits hidden broker execution costs per MagicNumber: commissions, swaps, slippage, and estimated spread drag."
#property description "Includes 7D/30D/90D/YTD/ALL range filtering, CSV ledger export, and Strategy Tester sample preview mode. Uses zero DLLs or trading functions."

#define ECI_BRAND_NAME      "Execution Cost Inspector"
#define ECI_EXPORT_DIR      "ExecutionCostInspector"
#define ECI_MAX_MAGICS      64
#define ECI_UI_PREFIX       "ECI_UI_"

// Color palette (Slate Dark + Cyan / Emerald / Rose / Amber)
#define ECI_CLR_BG_MAIN     C'15,23,42'
#define ECI_CLR_BG_CARD     C'30,41,59'
#define ECI_CLR_BG_HEADER   C'2,6,23'
#define ECI_CLR_BG_ROW_ALT  C'22,32,50'
#define ECI_CLR_BORDER      C'51,65,85'
#define ECI_CLR_ACCENT      C'56,189,248'
#define ECI_CLR_TEXT_MAIN   C'241,245,249'
#define ECI_CLR_TEXT_MUTED  C'148,163,184'
#define ECI_CLR_POS         C'74,222,128'
#define ECI_CLR_NEG         C'248,113,113'
#define ECI_CLR_WARN        C'251,191,36'
#define ECI_CLR_BTN_BG      C'51,65,85'
#define ECI_CLR_BTN_ACTIVE  C'14,116,144'

//+------------------------------------------------------------------+
//| History lookback presets                                         |
//+------------------------------------------------------------------+
enum ENUM_ECI_RANGE
  {
   ECI_RANGE_7D   = 0,  // Last 7 days
   ECI_RANGE_30D  = 1,  // Last 30 days
   ECI_RANGE_90D  = 2,  // Last 90 days
   ECI_RANGE_YTD  = 3,  // Year to date
   ECI_RANGE_ALL  = 4   // All available history
  };

//+------------------------------------------------------------------+
//| Dashboard view tabs                                              |
//+------------------------------------------------------------------+
enum ENUM_ECI_TAB
  {
   ECI_TAB_COSTS  = 0,  // Execution Drag Breakdown
   ECI_TAB_LEDGER = 1   // MagicNumber PnL Ledger
  };

//--- Input parameters
input ENUM_ECI_RANGE InpDefaultRange  = ECI_RANGE_30D; // Default History Range
input long           InpFilterMagic   = -1;            // Filter Magic (-1 = All)
input bool           InpIncludeManual = true;          // Include Manual Trades (Magic 0)
input int            InpPanelX        = 16;            // Panel X Offset (px)
input int            InpPanelY        = 24;            // Panel Y Offset (px)
input int            InpRefreshSec    = 30;            // Auto-Refresh Interval (sec)

//+------------------------------------------------------------------+
//| Reconstructed closed position deal record                        |
//+------------------------------------------------------------------+
struct SEciDealRecord
  {
   ulong             position_id;
   long              magic;
   string            symbol;
   string            comment;
   int               direction;
   double            volume;
   datetime          open_time;
   datetime          close_time;
   double            gross_profit;
   double            commission;
   double            swap;
   double            fee;
   double            net_profit;
   double            slippage_money;
   double            spread_cost_est;
   double            hold_minutes;
  };

//+------------------------------------------------------------------+
//| Opening deal cache entry for matching entry commission & slippage|
//+------------------------------------------------------------------+
struct SEciEntryInfo
  {
   ulong             pos_id;
   datetime          open_time;
   double            req_price;
   double            fill_price;
   double            commission;
   double            fee;
   long              magic;
   string            comment;
   int               direction;
  };

//+------------------------------------------------------------------+
//| Per-MagicNumber aggregated cost and performance statistics       |
//+------------------------------------------------------------------+
struct SEciMagicStats
  {
   long              magic;
   string            label;
   string            primary_symbol;
   int               trades;
   int               wins;
   int               losses;
   double            gross_profit_pos;
   double            gross_loss_neg;
   double            net_profit;
   double            gross_pnl;
   double            total_commission;
   double            total_swap;
   double            total_fee;
   double            total_slippage;
   double            total_spread_est;
   double            win_rate_pct;
   double            profit_factor;
   double            max_dd_pct;
   double            cost_drag_pct;
   double            avg_hold_minutes;
  };

//+------------------------------------------------------------------+
//| Account-wide summary totals                                      |
//+------------------------------------------------------------------+
struct SEciSummary
  {
   bool              is_sample_demo;
   datetime          range_from;
   datetime          range_to;
   string            currency;
   double            account_balance;
   int               total_trades;
   int               magic_count;
   double            total_gross_pnl;
   double            total_net_pnl;
   double            total_commission;
   double            total_swap;
   double            total_fee;
   double            total_slippage;
   double            total_spread_est;
   double            total_floating_pnl;
   double            portfolio_pf;
   double            portfolio_win_rate;
  };

//+------------------------------------------------------------------+
//| Read-only Execution Cost Inspector Expert Class                  |
//+------------------------------------------------------------------+
class CExecutionCostInspector
  {
private:
   long              m_chart_id;
   int               m_x;
   int               m_y;
   int               m_w;
   int               m_h;
   double            m_scale;
   double            m_font_scale;
   bool              m_collapsed;
   ENUM_ECI_TAB      m_tab;
   ENUM_ECI_RANGE    m_range;
   long              m_filter_magic;
   bool              m_include_manual;
   int               m_refresh_sec;
   int               m_scroll_offset;
   string            m_status_msg;

   SEciDealRecord    m_deals[];
   SEciMagicStats    m_magics[];
   SEciSummary       m_summary;

   //--- Layout scaling helpers
   int               ScalePx(const int px) const { return (int)MathRound(px * m_scale); }
   int               ScalePt(const int pt) const { return (int)MathMax(7, MathRound(pt * m_font_scale)); }

   datetime          ResolveRangeStart(const ENUM_ECI_RANGE range, const datetime now_ts) const;
   void              GetSymbolMetrics(const string symbol, double &pip_size, double &money_pt_lot, double &spread_pts) const;
   int               FindOrAddMagic(const long magic, const string symbol, const string comment);
   void              LoadSampleData(const ENUM_ECI_RANGE range);
   bool              AnalyzeAccount(void);
   bool              ExportCsv(string &out_rel_path) const;

   void              RecalcScale(void);
   void              CreateRect(const string name, const int x, const int y, const int w, const int h,
                                const color bg, const color border, const int z = 10) const;
   void              CreateLabel(const string name, const int x, const int y, const string text,
                                 const color clr, const int font_sz, const string font = "Arial",
                                 const int anchor = ANCHOR_LEFT_UPPER, const int z = 20) const;
   void              CreateButton(const string name, const int x, const int y, const int w, const int h,
                                  const string text, const color bg, const color txt_clr,
                                  const int font_sz = 8, const int z = 30) const;
   void              DrawKpiCard(const int idx, const int x, const int y, const int w, const int h,
                                 const string title, const string val, const string sub, const color val_clr) const;
   void              DrawRowCells(const string row_id, const int tx, const int tw, const int ry,
                                  const string &vals[], const double &pcts[], const int &aligns[],
                                  const color &clrs[], const int col_cnt, const int font_sz, const string font) const;
   string            FmtMoney(const double v, const string cur = "") const;
   void              RenderPanel(void);

public:
                     CExecutionCostInspector(void);
                    ~CExecutionCostInspector(void) {}

   int               OnInitHandler(const ENUM_ECI_RANGE default_range, const long filter_magic,
                                   const bool include_manual, const int x, const int y, const int refresh_sec);
   void              OnDeinitHandler(const int reason);
   void              OnTimerHandler(void);
   void              OnChartEventHandler(const int id, const long &lparam, const double &dparam, const string &sparam);
  };

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CExecutionCostInspector::CExecutionCostInspector(void) : m_chart_id(0),
                                                         m_x(16),
                                                         m_y(24),
                                                         m_w(780),
                                                         m_h(410),
                                                         m_scale(1.0),
                                                         m_font_scale(1.0),
                                                         m_collapsed(false),
                                                         m_tab(ECI_TAB_COSTS),
                                                         m_range(ECI_RANGE_30D),
                                                         m_filter_magic(-1),
                                                         m_include_manual(true),
                                                         m_refresh_sec(30),
                                                         m_scroll_offset(0),
                                                         m_status_msg("Read-Only Audit Active")
  {
   ZeroMemory(m_summary);
  }

//+------------------------------------------------------------------+
//| Resolve lookback start time for selected preset                  |
//+------------------------------------------------------------------+
datetime CExecutionCostInspector::ResolveRangeStart(const ENUM_ECI_RANGE range, const datetime now_ts) const
  {
   MqlDateTime dt;
   TimeToStruct(now_ts, dt);
   switch(range)
     {
      case ECI_RANGE_7D:   return now_ts - 7 * 86400;
      case ECI_RANGE_30D:  return now_ts - 30 * 86400;
      case ECI_RANGE_90D:  return now_ts - 90 * 86400;
      case ECI_RANGE_YTD:
        dt.mon = 1;
        dt.day = 1;
        dt.hour = 0;
        dt.min = 0;
        dt.sec = 0;
        return StructToTime(dt);
      case ECI_RANGE_ALL:
      default:             return 0;
     }
  }

//+------------------------------------------------------------------+
//| Query symbol tick value and spread metrics                       |
//+------------------------------------------------------------------+
void CExecutionCostInspector::GetSymbolMetrics(const string symbol, double &pip_size,
                                               double &money_pt_lot, double &spread_pts) const
  {
   pip_size     = 0.0001;
   money_pt_lot = 0.0;
   spread_pts   = 0.0;

   double pt = SymbolInfoDouble(symbol, SYMBOL_POINT);
   int digits = (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS);
   if(pt > 0.0)
      pip_size = (digits == 3 || digits == 5) ? pt * 10.0 : pt;

   double tick_val  = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_VALUE);
   double tick_size = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_SIZE);
   if(pt > 0.0 && tick_size > 0.0 && tick_val > 0.0)
      money_pt_lot = (tick_val / tick_size) * pt;

   long sp = SymbolInfoInteger(symbol, SYMBOL_SPREAD);
   if(sp > 0)
      spread_pts = (double)sp;
  }

//+------------------------------------------------------------------+
//| Find existing MagicNumber bucket or create a new one             |
//+------------------------------------------------------------------+
int CExecutionCostInspector::FindOrAddMagic(const long magic, const string symbol, const string comment)
  {
   int n = ArraySize(m_magics);
   for(int i = 0; i < n; i++)
     {
      if(m_magics[i].magic == magic)
         return i;
     }
   if(n >= ECI_MAX_MAGICS)
      return -1;

   ArrayResize(m_magics, n + 1);
   ZeroMemory(m_magics[n]);
   m_magics[n].magic = magic;
   m_magics[n].primary_symbol = symbol;

   if(magic == 0)
      m_magics[n].label = "Manual (Magic 0)";
   else if(StringLen(comment) > 0 && StringFind(comment, "[") != 0)
      m_magics[n].label = StringSubstr(comment, 0, 18);
   else
      m_magics[n].label = "EA #" + IntegerToString(magic);

   return n;
  }

//+------------------------------------------------------------------+
//| Populate realistic sample deals in Strategy Tester Visual Mode   |
//+------------------------------------------------------------------+
void CExecutionCostInspector::LoadSampleData(const ENUM_ECI_RANGE range)
  {
   ArrayResize(m_deals, 0);
   ArrayResize(m_magics, 0);
   ZeroMemory(m_summary);

   datetime now_ts = TimeCurrent();
   if(now_ts < 1700000000)
      now_ts = D'2026.12.01 12:00:00';
   datetime from_ts = ResolveRangeStart(range, now_ts);
   if(from_ts == 0)
      from_ts = now_ts - 90 * 86400;

   m_summary.is_sample_demo  = true;
   m_summary.range_from      = from_ts;
   m_summary.range_to        = now_ts;
   m_summary.currency        = "USD";
   m_summary.account_balance = 10000.0;

   long   s_magic[4] = {10101, 20202, 30303, 0};
   string s_label[4] = {"London Breakout", "Gold MeanRev", "Index Momentum", "Manual (Magic 0)"};
   string s_sym[4]   = {"EURUSD", "XAUUSD", "US30", "GBPUSD"};
   int    s_cnt[4]   = {24, 18, 15, 9};
   double s_win[4]   = {78.0, 115.0, 94.0, 65.0};
   double s_loss[4]  = {-48.0, -92.0, -56.0, -70.0};
   double s_wr[4]    = {0.54, 0.44, 0.53, 0.44};
   double s_slip[4]  = {-4.2, -9.5, -6.8, -2.1};
   double s_comm[4]  = {-3.5, -5.0, -4.0, -3.0};
   double s_swap[4]  = {-1.8, -6.2, -2.5, -1.2};
   double s_hold[4]  = {185.0, 410.0, 95.0, 240.0};

   int total_span_days = (int)MathMax(7, MathMin(90, (now_ts - from_ts) / 86400));
   int idx = 0;

   for(int e = 0; e < 4; e++)
     {
      for(int k = 0; k < s_cnt[e]; k++)
        {
         int day_off = (k * total_span_days) / MathMax(1, s_cnt[e]);
         datetime c_ts = now_ts - (total_span_days - day_off) * 86400 + (k % 8) * 1800;
         if(c_ts < from_ts)
            continue;

         bool is_win = (((k * 7 + e * 3) % 100) < (int)(s_wr[e] * 100.0));
         double gross  = is_win ? s_win[e] * (0.8 + ((k % 5) * 0.1))
                                : s_loss[e] * (0.85 + ((k % 4) * 0.1));
         double comm   = s_comm[e];
         double swap   = (k % 3 == 0) ? s_swap[e] : 0.0;
         double slip   = s_slip[e] * (0.7 + (k % 3) * 0.3);
         double sp_est = MathAbs(comm) * 1.4;

         ArrayResize(m_deals, idx + 1);
         ZeroMemory(m_deals[idx]);
         m_deals[idx].position_id     = (ulong)(900000 + idx);
         m_deals[idx].magic           = s_magic[e];
         m_deals[idx].symbol          = s_sym[e];
         m_deals[idx].comment         = s_label[e];
         m_deals[idx].direction       = (k % 2 == 0) ? 1 : -1;
         m_deals[idx].volume          = (e == 1) ? 0.15 : 0.25;
         m_deals[idx].hold_minutes    = s_hold[e] * (0.7 + (k % 4) * 0.2);
         m_deals[idx].close_time      = c_ts;
         m_deals[idx].open_time       = c_ts - (datetime)(m_deals[idx].hold_minutes * 60.0);
         m_deals[idx].gross_profit    = gross;
         m_deals[idx].commission      = comm;
         m_deals[idx].swap            = swap;
         m_deals[idx].fee             = 0.0;
         m_deals[idx].net_profit      = gross + comm + swap;
         m_deals[idx].slippage_money  = slip;
         m_deals[idx].spread_cost_est = sp_est;
         idx++;
        }
     }
  }

//+------------------------------------------------------------------+
//| Reconstruct position history and aggregate execution costs       |
//+------------------------------------------------------------------+
bool CExecutionCostInspector::AnalyzeAccount(void)
  {
   ArrayResize(m_deals, 0);
   ArrayResize(m_magics, 0);
   ZeroMemory(m_summary);

   datetime now_ts = TimeCurrent();
   if(now_ts <= 0)
      now_ts = TimeLocal();
   datetime from_ts = ResolveRangeStart(m_range, now_ts);

   if(MQLInfoInteger(MQL_TESTER))
     {
      LoadSampleData(m_range);
     }
   else
     {
      m_summary.is_sample_demo  = false;
      m_summary.range_from      = from_ts;
      m_summary.range_to        = now_ts;
      m_summary.currency        = AccountInfoString(ACCOUNT_CURRENCY);
      if(StringLen(m_summary.currency) == 0)
         m_summary.currency = "USD";
      m_summary.account_balance = AccountInfoDouble(ACCOUNT_BALANCE);

      if(!HistorySelect(from_ts, now_ts + 86400))
         return false;

      int total_deals = HistoryDealsTotal();
      SEciEntryInfo entries[];
      int entry_cnt = 0;

      //--- Pass 1: index entry deals by position_id
      for(int i = 0; i < total_deals; i++)
        {
         ulong dticket = HistoryDealGetTicket(i);
         if(dticket == 0)
            continue;
         ENUM_DEAL_TYPE dtype = (ENUM_DEAL_TYPE)HistoryDealGetInteger(dticket, DEAL_TYPE);
         if(dtype != DEAL_TYPE_BUY && dtype != DEAL_TYPE_SELL)
            continue;

         ENUM_DEAL_ENTRY dentry = (ENUM_DEAL_ENTRY)HistoryDealGetInteger(dticket, DEAL_ENTRY);
         if(dentry == DEAL_ENTRY_IN || dentry == DEAL_ENTRY_INOUT)
           {
            ulong pos_id = (ulong)HistoryDealGetInteger(dticket, DEAL_POSITION_ID);
            ulong ord_id = (ulong)HistoryDealGetInteger(dticket, DEAL_ORDER);
            double req_p = (ord_id > 0) ? HistoryOrderGetDouble(ord_id, ORDER_PRICE_OPEN) : 0.0;

            ArrayResize(entries, entry_cnt + 1);
            entries[entry_cnt].pos_id     = pos_id;
            entries[entry_cnt].open_time  = (datetime)HistoryDealGetInteger(dticket, DEAL_TIME);
            entries[entry_cnt].req_price  = req_p;
            entries[entry_cnt].fill_price = HistoryDealGetDouble(dticket, DEAL_PRICE);
            entries[entry_cnt].commission = HistoryDealGetDouble(dticket, DEAL_COMMISSION);
            entries[entry_cnt].fee        = HistoryDealGetDouble(dticket, DEAL_FEE);
            entries[entry_cnt].magic      = HistoryDealGetInteger(dticket, DEAL_MAGIC);
            entries[entry_cnt].comment    = HistoryDealGetString(dticket, DEAL_COMMENT);
            entries[entry_cnt].direction  = (dtype == DEAL_TYPE_BUY) ? 1 : -1;
            entry_cnt++;
           }
        }

      //--- Pass 2: match closing deals and calculate slippage & spread drag
      int d_idx = 0;
      for(int i = 0; i < total_deals; i++)
        {
         ulong dticket = HistoryDealGetTicket(i);
         if(dticket == 0)
            continue;
         ENUM_DEAL_TYPE dtype = (ENUM_DEAL_TYPE)HistoryDealGetInteger(dticket, DEAL_TYPE);
         if(dtype != DEAL_TYPE_BUY && dtype != DEAL_TYPE_SELL)
            continue;

         ENUM_DEAL_ENTRY dentry = (ENUM_DEAL_ENTRY)HistoryDealGetInteger(dticket, DEAL_ENTRY);
         if(dentry != DEAL_ENTRY_OUT && dentry != DEAL_ENTRY_INOUT && dentry != DEAL_ENTRY_OUT_BY)
            continue;

         long magic = HistoryDealGetInteger(dticket, DEAL_MAGIC);
         if(m_filter_magic >= 0 && magic != m_filter_magic)
            continue;
         if(!m_include_manual && magic == 0)
            continue;

         ulong pos_id   = (ulong)HistoryDealGetInteger(dticket, DEAL_POSITION_ID);
         ulong ord_id   = (ulong)HistoryDealGetInteger(dticket, DEAL_ORDER);
         string sym     = HistoryDealGetString(dticket, DEAL_SYMBOL);
         double vol     = HistoryDealGetDouble(dticket, DEAL_VOLUME);
         double gross   = HistoryDealGetDouble(dticket, DEAL_PROFIT);
         double comm    = HistoryDealGetDouble(dticket, DEAL_COMMISSION);
         double swap    = HistoryDealGetDouble(dticket, DEAL_SWAP);
         double fee     = HistoryDealGetDouble(dticket, DEAL_FEE);
         double c_fill  = HistoryDealGetDouble(dticket, DEAL_PRICE);
         double c_req   = (ord_id > 0) ? HistoryOrderGetDouble(ord_id, ORDER_PRICE_OPEN) : 0.0;
         datetime c_ts  = (datetime)HistoryDealGetInteger(dticket, DEAL_TIME);
         string comment = HistoryDealGetString(dticket, DEAL_COMMENT);

         datetime o_ts = c_ts;
         double o_req = 0.0, o_fill = 0.0;
         int dir = (dtype == DEAL_TYPE_SELL) ? 1 : -1;

         for(int e = 0; e < entry_cnt; e++)
           {
            if(entries[e].pos_id == pos_id)
              {
               o_ts   = entries[e].open_time;
               o_req  = entries[e].req_price;
               o_fill = entries[e].fill_price;
               comm  += entries[e].commission;
               fee   += entries[e].fee;
               dir    = entries[e].direction;
               if(magic == 0 && entries[e].magic != 0)
                  magic = entries[e].magic;
               if(StringLen(comment) == 0)
                  comment = entries[e].comment;
               break;
              }
           }

         double pip_sz = 0.0001, money_pt_lot = 0.0, cur_sp_pts = 0.0;
         GetSymbolMetrics(sym, pip_sz, money_pt_lot, cur_sp_pts);
         double pt = SymbolInfoDouble(sym, SYMBOL_POINT);

         double slip_pts = 0.0;
         if(pt > 0.0)
           {
            if(o_req > 0.0 && o_fill > 0.0)
               slip_pts += ((dir > 0) ? (o_req - o_fill) : (o_fill - o_req)) / pt;
            if(c_req > 0.0 && c_fill > 0.0)
               slip_pts += ((dir > 0) ? (c_fill - c_req) : (c_req - c_fill)) / pt;
           }

         double slip_money = slip_pts * money_pt_lot * vol;
         double spread_est = cur_sp_pts * money_pt_lot * vol;

         ArrayResize(m_deals, d_idx + 1);
         ZeroMemory(m_deals[d_idx]);
         m_deals[d_idx].position_id     = pos_id;
         m_deals[d_idx].magic           = magic;
         m_deals[d_idx].symbol          = sym;
         m_deals[d_idx].comment         = comment;
         m_deals[d_idx].direction       = dir;
         m_deals[d_idx].volume          = vol;
         m_deals[d_idx].open_time       = o_ts;
         m_deals[d_idx].close_time      = c_ts;
         m_deals[d_idx].gross_profit    = gross;
         m_deals[d_idx].commission      = comm;
         m_deals[d_idx].swap            = swap;
         m_deals[d_idx].fee             = fee;
         m_deals[d_idx].net_profit      = gross + comm + swap + fee;
         m_deals[d_idx].slippage_money  = slip_money;
         m_deals[d_idx].spread_cost_est = spread_est;
         m_deals[d_idx].hold_minutes    = MathMax(0.0, (double)(c_ts - o_ts) / 60.0);
         d_idx++;
        }
     }

   //--- Aggregate closed deals into per-MagicNumber statistics
   int n_deals = ArraySize(m_deals);
   for(int i = 0; i < n_deals; i++)
     {
      int m = FindOrAddMagic(m_deals[i].magic, m_deals[i].symbol, m_deals[i].comment);
      if(m < 0)
         continue;

      m_magics[m].trades++;
      m_magics[m].gross_pnl        += m_deals[i].gross_profit;
      m_magics[m].net_profit       += m_deals[i].net_profit;
      m_magics[m].total_commission += m_deals[i].commission;
      m_magics[m].total_swap       += m_deals[i].swap;
      m_magics[m].total_fee        += m_deals[i].fee;
      m_magics[m].total_slippage   += m_deals[i].slippage_money;
      m_magics[m].total_spread_est += m_deals[i].spread_cost_est;
      m_magics[m].avg_hold_minutes += m_deals[i].hold_minutes;

      if(m_deals[i].net_profit > 0.0)
        {
         m_magics[m].wins++;
         m_magics[m].gross_profit_pos += m_deals[i].net_profit;
        }
      else if(m_deals[i].net_profit < 0.0)
        {
         m_magics[m].losses++;
         m_magics[m].gross_loss_neg += m_deals[i].net_profit;
        }

      m_summary.total_trades++;
      m_summary.total_gross_pnl  += m_deals[i].gross_profit;
      m_summary.total_net_pnl    += m_deals[i].net_profit;
      m_summary.total_commission += m_deals[i].commission;
      m_summary.total_swap       += m_deals[i].swap;
      m_summary.total_fee        += m_deals[i].fee;
      m_summary.total_slippage   += m_deals[i].slippage_money;
      m_summary.total_spread_est += m_deals[i].spread_cost_est;
     }

   //--- Include current floating PnL across open positions
   if(!m_summary.is_sample_demo)
     {
      int open_cnt = PositionsTotal();
      for(int p = 0; p < open_cnt; p++)
        {
         ulong pticket = PositionGetTicket(p);
         if(pticket == 0)
            continue;
         long magic = PositionGetInteger(POSITION_MAGIC);
         if(m_filter_magic >= 0 && magic != m_filter_magic)
            continue;
         if(!m_include_manual && magic == 0)
            continue;
         m_summary.total_floating_pnl += PositionGetDouble(POSITION_PROFIT) + PositionGetDouble(POSITION_SWAP);
        }
     }
   else
     {
      m_summary.total_floating_pnl = 23.50;
     }

   int n_magics = ArraySize(m_magics);
   m_summary.magic_count = n_magics;

   double tot_pos = 0.0, tot_neg = 0.0;
   int tot_wins = 0;
   double base_eq = (m_summary.account_balance > 0.0) ? m_summary.account_balance : 10000.0;

   for(int m = 0; m < n_magics; m++)
     {
      double eq = 0.0, peak = 0.0, max_dd = 0.0;
      for(int i = 0; i < n_deals; i++)
        {
         if(m_deals[i].magic != m_magics[m].magic)
            continue;
         eq += m_deals[i].net_profit;
         if(eq > peak)
            peak = eq;
         double dd = peak - eq;
         if(dd > max_dd)
            max_dd = dd;
        }
      m_magics[m].max_dd_pct = (max_dd / base_eq) * 100.0;

      if(m_magics[m].trades > 0)
        {
         m_magics[m].win_rate_pct     = 100.0 * m_magics[m].wins / m_magics[m].trades;
         m_magics[m].avg_hold_minutes = m_magics[m].avg_hold_minutes / m_magics[m].trades;
        }
      if(MathAbs(m_magics[m].gross_loss_neg) > 1e-6)
         m_magics[m].profit_factor = m_magics[m].gross_profit_pos / MathAbs(m_magics[m].gross_loss_neg);
      else if(m_magics[m].gross_profit_pos > 0.0)
         m_magics[m].profit_factor = 99.99;

      double total_costs = MathAbs(m_magics[m].total_commission)
                         + MathAbs(m_magics[m].total_swap)
                         + MathAbs(m_magics[m].total_fee)
                         + MathAbs(MathMin(0.0, m_magics[m].total_slippage))
                         + m_magics[m].total_spread_est;
      double gross_mag = MathAbs(m_magics[m].gross_pnl) + total_costs;
      m_magics[m].cost_drag_pct = (gross_mag > 1e-6) ? (total_costs / gross_mag) * 100.0 : 0.0;

      tot_pos  += m_magics[m].gross_profit_pos;
      tot_neg  += MathAbs(m_magics[m].gross_loss_neg);
      tot_wins += m_magics[m].wins;
     }

   if(m_summary.total_trades > 0)
      m_summary.portfolio_win_rate = 100.0 * tot_wins / m_summary.total_trades;
   if(tot_neg > 1e-6)
      m_summary.portfolio_pf = tot_pos / tot_neg;
   else if(tot_pos > 0.0)
      m_summary.portfolio_pf = 99.99;

   //--- Sort buckets descending by net realized profit
   for(int i = 0; i < n_magics - 1; i++)
     {
      int best = i;
      for(int j = i + 1; j < n_magics; j++)
        {
         if(m_magics[j].net_profit > m_magics[best].net_profit)
            best = j;
        }
      if(best != i)
        {
         SEciMagicStats tmp = m_magics[i];
         m_magics[i]    = m_magics[best];
         m_magics[best] = tmp;
        }
     }

   m_status_msg = StringFormat("Updated %s | %d Magics | %d deals",
                               TimeToString(TimeLocal(), TIME_MINUTES | TIME_SECONDS),
                               n_magics, m_summary.total_trades);
   return true;
  }

//+------------------------------------------------------------------+
//| Export MagicNumber execution cost ledger to CSV                  |
//+------------------------------------------------------------------+
bool CExecutionCostInspector::ExportCsv(string &out_rel_path) const
  {
   FolderCreate(ECI_EXPORT_DIR);
   string ts = TimeToString(TimeLocal(), TIME_DATE);
   StringReplace(ts, ".", "");
   out_rel_path = ECI_EXPORT_DIR + "\\CostLedger_" + ts + ".csv";

   int h = FileOpen(out_rel_path, FILE_WRITE | FILE_TXT | FILE_ANSI);
   if(h == INVALID_HANDLE)
      return false;

   FileWriteString(h, "Magic,Label,Symbol,Trades,WinRatePct,ProfitFactor,GrossPnL,NetPnL,Commission,Swap,Slippage,EstSpreadCost,CostDragPct,MaxDDPct,AvgHoldMin\n");
   int n = ArraySize(m_magics);
   for(int i = 0; i < n; i++)
     {
      string row = StringFormat("%s,\"%s\",\"%s\",%d,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.1f\n",
                                IntegerToString(m_magics[i].magic),
                                m_magics[i].label,
                                m_magics[i].primary_symbol,
                                m_magics[i].trades,
                                m_magics[i].win_rate_pct,
                                m_magics[i].profit_factor,
                                m_magics[i].gross_pnl,
                                m_magics[i].net_profit,
                                m_magics[i].total_commission,
                                m_magics[i].total_swap,
                                m_magics[i].total_slippage,
                                m_magics[i].total_spread_est,
                                m_magics[i].cost_drag_pct,
                                m_magics[i].max_dd_pct,
                                m_magics[i].avg_hold_minutes);
      FileWriteString(h, row);
     }
   FileClose(h);
   return true;
  }

//+------------------------------------------------------------------+
//| Adapt panel dimensions cleanly for DPI and chart size            |
//+------------------------------------------------------------------+
void CExecutionCostInspector::RecalcScale(void)
  {
   int dpi = (int)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   double dpi_s = MathMax(1.0, MathMin(1.35, (double)dpi / 96.0));
   int cw = (int)ChartGetInteger(m_chart_id, CHART_WIDTH_IN_PIXELS);
   int ch = (int)ChartGetInteger(m_chart_id, CHART_HEIGHT_IN_PIXELS);
   if(cw <= 0)
      cw = 1160;
   if(ch <= 0)
      ch = 680;

   int eff_w = MathMin(cw, 1140);
   int eff_h = MathMin(ch, 650);
   double max_sx = (double)MathMax(480, eff_w - m_x - 16) / (double)m_w;
   double max_sy = (double)MathMax(320, eff_h - m_y - 40) / (double)m_h;
   m_scale = MathMax(0.75, MathMin(dpi_s, MathMin(max_sx, max_sy)));
   m_font_scale = (dpi >= 144) ? MathMin(0.88, m_scale * 0.68) : MathMax(0.82, MathMin(1.05, m_scale));
  }

//+------------------------------------------------------------------+
//| Create flat panel rectangle object                               |
//+------------------------------------------------------------------+
void CExecutionCostInspector::CreateRect(const string name, const int x, const int y, const int w, const int h,
                                         const color bg, const color border, const int z) const
  {
   string full = ECI_UI_PREFIX + name;
   if(ObjectFind(m_chart_id, full) < 0)
      ObjectCreate(m_chart_id, full, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   ObjectSetInteger(m_chart_id, full, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(m_chart_id, full, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(m_chart_id, full, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(m_chart_id, full, OBJPROP_XSIZE, w);
   ObjectSetInteger(m_chart_id, full, OBJPROP_YSIZE, h);
   ObjectSetInteger(m_chart_id, full, OBJPROP_BGCOLOR, bg);
   ObjectSetInteger(m_chart_id, full, OBJPROP_COLOR, border);
   ObjectSetInteger(m_chart_id, full, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(m_chart_id, full, OBJPROP_WIDTH, 1);
   ObjectSetInteger(m_chart_id, full, OBJPROP_ZORDER, z);
   ObjectSetInteger(m_chart_id, full, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(m_chart_id, full, OBJPROP_HIDDEN, true);
  }

//+------------------------------------------------------------------+
//| Create aligned chart label object                                |
//+------------------------------------------------------------------+
void CExecutionCostInspector::CreateLabel(const string name, const int x, const int y, const string text,
                                          const color clr, const int font_sz, const string font,
                                          const int anchor, const int z) const
  {
   string full = ECI_UI_PREFIX + name;
   if(ObjectFind(m_chart_id, full) < 0)
      ObjectCreate(m_chart_id, full, OBJ_LABEL, 0, 0, 0);
   ObjectSetInteger(m_chart_id, full, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(m_chart_id, full, OBJPROP_ANCHOR, anchor);
   ObjectSetInteger(m_chart_id, full, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(m_chart_id, full, OBJPROP_YDISTANCE, y);
   ObjectSetString(m_chart_id, full, OBJPROP_TEXT, text);
   ObjectSetString(m_chart_id, full, OBJPROP_FONT, font);
   ObjectSetInteger(m_chart_id, full, OBJPROP_FONTSIZE, ScalePt(font_sz));
   ObjectSetInteger(m_chart_id, full, OBJPROP_COLOR, clr);
   ObjectSetInteger(m_chart_id, full, OBJPROP_ZORDER, z);
   ObjectSetInteger(m_chart_id, full, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(m_chart_id, full, OBJPROP_HIDDEN, true);
  }

//+------------------------------------------------------------------+
//| Create interactive dashboard button                              |
//+------------------------------------------------------------------+
void CExecutionCostInspector::CreateButton(const string name, const int x, const int y, const int w, const int h,
                                           const string text, const color bg, const color txt_clr,
                                           const int font_sz, const int z) const
  {
   string full = ECI_UI_PREFIX + name;
   if(ObjectFind(m_chart_id, full) < 0)
      ObjectCreate(m_chart_id, full, OBJ_BUTTON, 0, 0, 0);
   ObjectSetInteger(m_chart_id, full, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(m_chart_id, full, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(m_chart_id, full, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(m_chart_id, full, OBJPROP_XSIZE, w);
   ObjectSetInteger(m_chart_id, full, OBJPROP_YSIZE, h);
   ObjectSetString(m_chart_id, full, OBJPROP_TEXT, text);
   ObjectSetString(m_chart_id, full, OBJPROP_FONT, "Arial");
   ObjectSetInteger(m_chart_id, full, OBJPROP_FONTSIZE, ScalePt(font_sz));
   ObjectSetInteger(m_chart_id, full, OBJPROP_BGCOLOR, bg);
   ObjectSetInteger(m_chart_id, full, OBJPROP_COLOR, txt_clr);
   ObjectSetInteger(m_chart_id, full, OBJPROP_BORDER_COLOR, ECI_CLR_BORDER);
   ObjectSetInteger(m_chart_id, full, OBJPROP_STATE, false);
   ObjectSetInteger(m_chart_id, full, OBJPROP_ZORDER, z);
   ObjectSetInteger(m_chart_id, full, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(m_chart_id, full, OBJPROP_HIDDEN, true);
  }

//+------------------------------------------------------------------+
//| Draw single top summary KPI card                                 |
//+------------------------------------------------------------------+
void CExecutionCostInspector::DrawKpiCard(const int idx, const int x, const int y, const int w, const int h,
                                          const string title, const string val, const string sub, const color val_clr) const
  {
   string p = "KPI_" + IntegerToString(idx) + "_";
   CreateRect(p + "BG", x, y, w, h, ECI_CLR_BG_CARD, ECI_CLR_BORDER, 15);
   CreateLabel(p + "T", x + ScalePx(10), y + ScalePx(7), title, ECI_CLR_TEXT_MUTED, 7, "Arial Bold");
   CreateLabel(p + "V", x + ScalePx(10), y + ScalePx(24), val, val_clr, 11, "Arial Bold");
   CreateLabel(p + "S", x + ScalePx(10), y + ScalePx(47), sub, ECI_CLR_TEXT_MUTED, 7, "Arial");
  }

//+------------------------------------------------------------------+
//| Draw pixel-aligned table row cells                               |
//+------------------------------------------------------------------+
void CExecutionCostInspector::DrawRowCells(const string row_id, const int tx, const int tw, const int ry,
                                           const string &vals[], const double &pcts[], const int &aligns[],
                                           const color &clrs[], const int col_cnt, const int font_sz, const string font) const
  {
   for(int c = 0; c < col_cnt; c++)
     {
      int cx = tx + (int)MathRound(tw * pcts[c]);
      int anch = (aligns[c] > 0) ? ANCHOR_RIGHT_UPPER : ANCHOR_LEFT_UPPER;
      CreateLabel(row_id + "_C" + IntegerToString(c), cx, ry, vals[c], clrs[c], font_sz, font, anch, 20);
     }
  }

//+------------------------------------------------------------------+
//| Format currency figure with explicit sign                        |
//+------------------------------------------------------------------+
string CExecutionCostInspector::FmtMoney(const double v, const string cur) const
  {
   string sign = (v > 0.005) ? "+" : "";
   if(StringLen(cur) > 0)
      return StringFormat("%s%.2f %s", sign, v, cur);
   return StringFormat("%s%.2f", sign, v);
  }

//+------------------------------------------------------------------+
//| Render full read-only execution cost dashboard                   |
//+------------------------------------------------------------------+
void CExecutionCostInspector::RenderPanel(void)
  {
   RecalcScale();
   ObjectsDeleteAll(m_chart_id, ECI_UI_PREFIX);

   int bx = m_x;
   int by = m_y;
   int bw = ScalePx(m_w);
   int hh = ScalePx(36);
   int bh = m_collapsed ? hh : ScalePx(m_h);

   CreateRect("SHELL", bx, by, bw, bh, ECI_CLR_BG_MAIN, ECI_CLR_BORDER, 5);
   CreateRect("HDR", bx, by, bw, hh, ECI_CLR_BG_HEADER, ECI_CLR_BORDER, 8);

   string badge = m_summary.is_sample_demo ? "  [TESTER SAMPLE DEMO]" : "  [READ-ONLY LIVE]";
   CreateLabel("TITLE", bx + ScalePx(12), by + ScalePx(9), ECI_BRAND_NAME + badge, ECI_CLR_ACCENT, 10, "Arial Bold");

   CreateButton("BTN_REFRESH", bx + bw - ScalePx(116), by + ScalePx(6), ScalePx(72), ScalePx(24), "Refresh", ECI_CLR_BTN_BG, ECI_CLR_TEXT_MAIN, 8);
   CreateButton("BTN_COLLAPSE", bx + bw - ScalePx(36), by + ScalePx(6), ScalePx(26), ScalePx(24), m_collapsed ? "+" : "-", ECI_CLR_BTN_BG, ECI_CLR_TEXT_MAIN, 9);

   if(m_collapsed)
     {
      ChartRedraw(m_chart_id);
      return;
     }

   //--- Range buttons & view selector
   int ry = by + hh + ScalePx(8);
   string r_labels[5] = {"7D", "30D", "90D", "YTD", "ALL"};
   for(int r = 0; r < 5; r++)
     {
      bool act = (m_range == r);
      CreateButton("RANGE_" + IntegerToString(r), bx + ScalePx(12) + r * ScalePx(52), ry, ScalePx(46), ScalePx(24),
                   r_labels[r], act ? ECI_CLR_BTN_ACTIVE : ECI_CLR_BTN_BG, ECI_CLR_TEXT_MAIN, 8);
     }

   CreateButton("TAB_0", bx + ScalePx(300), ry, ScalePx(116), ScalePx(24),
                "Execution Costs", (m_tab == ECI_TAB_COSTS) ? ECI_CLR_BTN_ACTIVE : ECI_CLR_BG_CARD, ECI_CLR_TEXT_MAIN, 8);
   CreateButton("TAB_1", bx + ScalePx(422), ry, ScalePx(110), ScalePx(24),
                "Magic Ledger", (m_tab == ECI_TAB_LEDGER) ? ECI_CLR_BTN_ACTIVE : ECI_CLR_BG_CARD, ECI_CLR_TEXT_MAIN, 8);
   CreateButton("BTN_EXPORT_CSV", bx + bw - ScalePx(104), ry, ScalePx(92), ScalePx(24), "Export CSV", ECI_CLR_BTN_BG, ECI_CLR_ACCENT, 8);

   //--- KPI cards
   int cy    = ry + ScalePx(32);
   int k_gap = ScalePx(10);
   int k_w   = (bw - ScalePx(24) - 3 * k_gap) / 4;
   int k_h   = ScalePx(66);
   double total_drag = m_summary.total_commission + m_summary.total_swap + m_summary.total_fee + m_summary.total_slippage;

   DrawKpiCard(0, bx + ScalePx(12), cy, k_w, k_h,
               "NET REALIZED PNL",
               FmtMoney(m_summary.total_net_pnl, m_summary.currency),
               StringFormat("Gross: %.0f | Float: %+.0f", m_summary.total_gross_pnl, m_summary.total_floating_pnl),
               (m_summary.total_net_pnl >= 0.0) ? ECI_CLR_POS : ECI_CLR_NEG);

   DrawKpiCard(1, bx + ScalePx(12) + (k_w + k_gap), cy, k_w, k_h,
               "PORTFOLIO PF / WR",
               StringFormat("%.2f  /  %.1f%%", m_summary.portfolio_pf, m_summary.portfolio_win_rate),
               StringFormat("%d closed | %d Magics", m_summary.total_trades, m_summary.magic_count),
               (m_summary.portfolio_pf >= 1.2) ? ECI_CLR_POS : ((m_summary.portfolio_pf >= 1.0) ? ECI_CLR_WARN : ECI_CLR_NEG));

   DrawKpiCard(2, bx + ScalePx(12) + 2 * (k_w + k_gap), cy, k_w, k_h,
               "COSTS & SLIPPAGE",
               FmtMoney(total_drag, m_summary.currency),
               StringFormat("Comm+Sw: %.0f | Slip: %.0f", m_summary.total_commission + m_summary.total_swap, m_summary.total_slippage),
               ECI_CLR_WARN);

   DrawKpiCard(3, bx + ScalePx(12) + 3 * (k_w + k_gap), cy, k_w, k_h,
               "EST. SPREAD DRAG",
               FmtMoney(-m_summary.total_spread_est, m_summary.currency),
               "Total explicit + hidden execution friction",
               ECI_CLR_ACCENT);

   //--- Table container
   int ty = cy + k_h + ScalePx(10);
   int th = by + bh - ty - ScalePx(28);
   int tx = bx + ScalePx(12);
   int tw = bw - ScalePx(24);
   CreateRect("TBL_BG", tx, ty, tw, th, ECI_CLR_BG_CARD, ECI_CLR_BORDER, 10);
   CreateRect("TBL_HDR", tx, ty, tw, ScalePx(28), ECI_CLR_BG_HEADER, ECI_CLR_BORDER, 12);

   int n = ArraySize(m_magics);
   int row_h = ScalePx(26);
   int max_rows = (int)MathMax(1, (th - ScalePx(34)) / row_h);

   if(n > max_rows)
     {
      CreateButton("BTN_SCROLL_UP", tx + tw - ScalePx(56), ty + ScalePx(4), ScalePx(24), ScalePx(20), "^", ECI_CLR_BTN_BG, ECI_CLR_TEXT_MAIN, 8, 30);
      CreateButton("BTN_SCROLL_DN", tx + tw - ScalePx(28), ty + ScalePx(4), ScalePx(24), ScalePx(20), "v", ECI_CLR_BTN_BG, ECI_CLR_TEXT_MAIN, 8, 30);
     }

   double pcts[9];
   int    aligns[9];
   string hvals[9];
   color  hclrs[9];
   int    col_cnt = 0;

   if(m_tab == ECI_TAB_COSTS)
     {
      col_cnt = 8;
      double p[8] = {0.015, 0.11, 0.37, 0.48, 0.59, 0.72, 0.85, 0.98};
      int    a[8] = {0,     0,    1,    1,    1,    1,    1,    1};
      string hv[8]= {"MAGIC", "STRATEGY", "TRADES", "COMM", "SWAP", "SLIPPAGE", "SPREAD~", "DRAG%"};
      for(int c = 0; c < col_cnt; c++) { pcts[c] = p[c]; aligns[c] = a[c]; hvals[c] = hv[c]; hclrs[c] = ECI_CLR_ACCENT; }
     }
   else
     {
      col_cnt = 9;
      double p[9] = {0.015, 0.10, 0.27, 0.45, 0.53, 0.61, 0.73, 0.87, 0.98};
      int    a[9] = {0,     0,    0,    1,    1,    1,    1,    1,    1};
      string hv[9]= {"MAGIC", "STRATEGY", "SYMBOL", "TRADES", "WR%", "PF", "GROSS", "NET PNL", "DD%"};
      for(int c = 0; c < col_cnt; c++) { pcts[c] = p[c]; aligns[c] = a[c]; hvals[c] = hv[c]; hclrs[c] = ECI_CLR_ACCENT; }
     }

   DrawRowCells("HDR", tx, tw, ty + ScalePx(7), hvals, pcts, aligns, hclrs, col_cnt, 8, "Arial Bold");

   if(n == 0)
     {
      CreateLabel("EMPTY_MSG", tx + ScalePx(16), ty + ScalePx(44),
                  "No closed deals found in selected range. Expand range to 90D / ALL.",
                  ECI_CLR_TEXT_MUTED, 9, "Arial");
     }
   else
     {
      int end_idx = MathMin(n, m_scroll_offset + max_rows);
      for(int i = m_scroll_offset; i < end_idx; i++)
        {
         int vis = i - m_scroll_offset;
         int rrow_y = ty + ScalePx(30) + vis * row_h;
         if(vis % 2 == 1)
            CreateRect("ROW_BG_" + IntegerToString(vis), tx + 1, rrow_y, tw - 2, row_h, ECI_CLR_BG_ROW_ALT, ECI_CLR_BG_ROW_ALT, 11);

         string rvals[9];
         color  rclrs[9];
         for(int c = 0; c < col_cnt; c++)
            rclrs[c] = ECI_CLR_TEXT_MAIN;

         if(m_tab == ECI_TAB_COSTS)
           {
            rvals[0] = IntegerToString(m_magics[i].magic);
            rvals[1] = StringSubstr(m_magics[i].label, 0, 18);
            rvals[2] = IntegerToString(m_magics[i].trades);
            rvals[3] = StringFormat("%.2f", m_magics[i].total_commission);
            rvals[4] = StringFormat("%.2f", m_magics[i].total_swap);
            rvals[5] = StringFormat("%.2f", m_magics[i].total_slippage);
            rvals[6] = StringFormat("%.2f", -m_magics[i].total_spread_est);
            rvals[7] = StringFormat("%.1f%%", m_magics[i].cost_drag_pct);
            rclrs[7] = (m_magics[i].cost_drag_pct > 25.0) ? ECI_CLR_NEG : ((m_magics[i].cost_drag_pct > 12.0) ? ECI_CLR_WARN : ECI_CLR_POS);
           }
         else
           {
            rvals[0] = IntegerToString(m_magics[i].magic);
            rvals[1] = StringSubstr(m_magics[i].label, 0, 18);
            rvals[2] = StringSubstr(m_magics[i].primary_symbol, 0, 8);
            rvals[3] = IntegerToString(m_magics[i].trades);
            rvals[4] = StringFormat("%.1f%%", m_magics[i].win_rate_pct);
            rvals[5] = StringFormat("%.2f", m_magics[i].profit_factor);
            rvals[6] = StringFormat("%.2f", m_magics[i].gross_pnl);
            rvals[7] = FmtMoney(m_magics[i].net_profit);
            rvals[8] = StringFormat("%.1f%%", m_magics[i].max_dd_pct);
            rclrs[5] = (m_magics[i].profit_factor >= 1.2) ? ECI_CLR_POS : ((m_magics[i].profit_factor >= 1.0) ? ECI_CLR_WARN : ECI_CLR_NEG);
            rclrs[7] = (m_magics[i].net_profit >= 0.0) ? ECI_CLR_POS : ECI_CLR_NEG;
           }

         DrawRowCells("R_" + IntegerToString(vis), tx, tw, rrow_y + ScalePx(5), rvals, pcts, aligns, rclrs, col_cnt, 8, "Arial");
        }
     }

   //--- Footer bar
   int fy = by + bh - ScalePx(22);
   CreateLabel("FOOTER_L", bx + ScalePx(12), fy, m_status_msg, ECI_CLR_TEXT_MUTED, 7, "Arial");
   CreateLabel("FOOTER_R", bx + bw - ScalePx(12), fy, "Execution Cost Inspector | Open-Source Read-Only Utility",
               ECI_CLR_TEXT_MUTED, 7, "Arial", ANCHOR_RIGHT_UPPER);

   ChartRedraw(m_chart_id);
  }

//+------------------------------------------------------------------+
//| Expert initialization                                            |
//+------------------------------------------------------------------+
int CExecutionCostInspector::OnInitHandler(const ENUM_ECI_RANGE default_range, const long filter_magic,
                                           const bool include_manual, const int x, const int y, const int refresh_sec)
  {
   m_chart_id       = ChartID();
   m_range          = default_range;
   m_filter_magic   = filter_magic;
   m_include_manual = include_manual;
   m_x              = x;
   m_y              = y;
   m_refresh_sec    = MathMax(5, refresh_sec);

   if(MQLInfoInteger(MQL_OPTIMIZATION))
      return INIT_SUCCEEDED;

   AnalyzeAccount();
   RenderPanel();
   if(!MQLInfoInteger(MQL_TESTER))
      EventSetTimer(m_refresh_sec);
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
//| Expert deinitialization                                          |
//+------------------------------------------------------------------+
void CExecutionCostInspector::OnDeinitHandler(const int reason)
  {
   if(MQLInfoInteger(MQL_OPTIMIZATION))
      return;
   if(!MQLInfoInteger(MQL_TESTER))
      EventKillTimer();
   ObjectsDeleteAll(m_chart_id, ECI_UI_PREFIX);
   ChartRedraw(m_chart_id);
  }

//+------------------------------------------------------------------+
//| Periodic live history refresh                                    |
//+------------------------------------------------------------------+
void CExecutionCostInspector::OnTimerHandler(void)
  {
   if(!MQLInfoInteger(MQL_TESTER) && !MQLInfoInteger(MQL_OPTIMIZATION))
     {
      AnalyzeAccount();
      RenderPanel();
     }
  }

//+------------------------------------------------------------------+
//| UI button click handler                                          |
//+------------------------------------------------------------------+
void CExecutionCostInspector::OnChartEventHandler(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(MQLInfoInteger(MQL_OPTIMIZATION) || id != CHARTEVENT_OBJECT_CLICK)
      return;
   if(StringFind(sparam, ECI_UI_PREFIX) != 0)
      return;

   string key = StringSubstr(sparam, StringLen(ECI_UI_PREFIX));
   ObjectSetInteger(m_chart_id, sparam, OBJPROP_STATE, false);

   if(key == "BTN_COLLAPSE")
     {
      m_collapsed = !m_collapsed;
      RenderPanel();
      return;
     }
   if(key == "BTN_REFRESH")
     {
      AnalyzeAccount();
      RenderPanel();
      return;
     }
   if(key == "BTN_EXPORT_CSV")
     {
      string path = "";
      if(ExportCsv(path))
         m_status_msg = "Exported CSV: MQL5\\Files\\" + path;
      else
         m_status_msg = "CSV export failed (error " + IntegerToString(GetLastError()) + ")";
      RenderPanel();
      return;
     }
   if(key == "BTN_SCROLL_UP")
     {
      if(m_scroll_offset > 0)
         m_scroll_offset--;
      RenderPanel();
      return;
     }
   if(key == "BTN_SCROLL_DN")
     {
      if(m_scroll_offset + 8 < ArraySize(m_magics))
         m_scroll_offset++;
      RenderPanel();
      return;
     }
   if(StringFind(key, "RANGE_") == 0)
     {
      int r = (int)StringToInteger(StringSubstr(key, 6));
      if(r >= ECI_RANGE_7D && r <= ECI_RANGE_ALL)
        {
         m_range = (ENUM_ECI_RANGE)r;
         m_scroll_offset = 0;
         AnalyzeAccount();
         RenderPanel();
        }
      return;
     }
   if(StringFind(key, "TAB_") == 0)
     {
      int t = (int)StringToInteger(StringSubstr(key, 4));
      if(t == ECI_TAB_COSTS || t == ECI_TAB_LEDGER)
        {
         m_tab = (ENUM_ECI_TAB)t;
         m_scroll_offset = 0;
         RenderPanel();
        }
     }
  }

//--- Global instance
CExecutionCostInspector g_inspector;

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
   return g_inspector.OnInitHandler(InpDefaultRange, InpFilterMagic, InpIncludeManual,
                                    InpPanelX, InpPanelY, InpRefreshSec);
  }

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   g_inspector.OnDeinitHandler(reason);
  }

//+------------------------------------------------------------------+
//| Timer function                                                   |
//+------------------------------------------------------------------+
void OnTimer()
  {
   g_inspector.OnTimerHandler();
  }

//+------------------------------------------------------------------+
//| ChartEvent function                                              |
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   g_inspector.OnChartEventHandler(id, lparam, dparam, sparam);
  }
//+------------------------------------------------------------------+

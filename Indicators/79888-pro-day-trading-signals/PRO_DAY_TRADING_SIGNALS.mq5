//+------------------------------------------------------------------+
//|                                  PRO_DAY_TRADING_SIGNALS_v2.mq5  |
//|                     PRO DAY TRADING SIGNALS v2.0                 |
//|                     CONSERVATIVE EDITION + LIVE DASHBOARD        |
//+------------------------------------------------------------------+
#property copyright   "PRO Day Trading Signals"
#property version     "2.30"
#property description "PRO Day Trading Signals v2.0 - Conservative Edition"
#property description "M15 entry | H4/H1 trend filter | liquidity sweep at EMA20/50 zone"
#property description "Non-repainting (signals only on closed bars) + real-trading dashboard"

#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots   2

#property indicator_label1  "BUY"
#property indicator_type1   DRAW_ARROW
#property indicator_color1  clrLime
#property indicator_width1  2

#property indicator_label2  "SELL"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  clrRed
#property indicator_width2  2

//+------------------------------------------------------------------+
//| INPUTS                                                           |
//+------------------------------------------------------------------+
input group "TREND SETTINGS"
input int    EMA_Fast   = 20;          // Fast EMA period (H1 trend + M15 zone)
input int    EMA_Medium = 50;          // Medium EMA period (H1 trend + M15 zone)
input int    EMA_Slow   = 200;         // Slow EMA period (H4 / H1 trend filter)

input group "RSI SETTINGS"
input int    RSI_Period     = 14;      // RSI period (M15)
input double RSI_Buy_Level  = 52.0;    // Minimum RSI for a BUY signal
input double RSI_Sell_Level = 48.0;    // Maximum RSI for a SELL signal

input group "LIQUIDITY SETTINGS"
input int    Sweep_Lookback = 10;      // Bars used to find the liquidity high/low to sweep
input double Min_Candle_ATR = 0.30;    // Minimum candle body size (x ATR)

input group "ATR SETTINGS"
input int    ATR_Period    = 14;       // ATR period (M15)
input double SL_ATR_Buffer = 0.20;     // Stop-loss buffer beyond the sweep wick (x ATR)

input group "RISK REWARD"
input double TP1_RR = 2.0;             // Take profit 1 (risk:reward multiple)
input double TP2_RR = 3.0;             // Take profit 2 (risk:reward multiple)

input group "SIGNAL SETTINGS"
input int    Max_Historical_Bars = 3000;   // Maximum number of history bars to calculate
input double Arrow_Offset_ATR    = 0.15;   // Arrow distance from the candle (x ATR)
input bool   Enable_Alerts       = true;   // Enable alerts (master switch)
input bool   Enable_Sound        = true;   // Play sound on signal
input bool   Enable_Push         = false;  // Send push notification to mobile
input bool   Enable_Email        = false;  // Send email notification
input string Alert_Sound_File    = "alert.wav";   // Alert sound file name

input group "REAL TRADING FILTERS / RISK"
input double Risk_Percent        = 1.0;    // Risk per trade (% of account balance)
input int    Max_Spread_Points   = 0;      // Max spread in points (0 = off, warning only)
input int    Max_Entry_Age_Bars  = 2;      // Signal is "late" after this many bars
input double Max_Chase_R         = 0.5;    // Price already beyond this many R = "chasing"

input group "DISPLAY"
input bool   Show_Dashboard      = true;   // Show dashboard panel
input bool   Show_SL_TP_Lines    = true;   // Show entry / SL / TP lines for the active setup
input int    Line_Extend_Bars    = 20;     // Length of SL/TP lines (bars to the right)
input int    Dashboard_X         = 10;     // Dashboard X position (pixels from left)
input int    Dashboard_Y         = 20;     // Dashboard Y position (pixels from top)
input int    Dashboard_FontSize  = 9;      // Dashboard font size
input int    Dashboard_Border_Width = 3;   // Gold frame thickness in pixels (0 = none)
input string Dashboard_Font      = "Consolas";   // Dashboard font (monospaced: Consolas, Courier New)

//+------------------------------------------------------------------+
//| CONSTANTS                                                        |
//+------------------------------------------------------------------+
#define DASH_MAX_ROWS 40
#define LABEL_CH      12     // max characters in the label column
#define VALUE_CH      32     // max characters in the value column

#define C_BG      clrNavy
#define C_BANNER  C'0,0,70'
#define C_BORDER  C'70,100,200'
#define C_LABEL   C'170,180,215'
#define C_TEXT    C'225,230,240'
#define C_GREEN   C'38,210,130'
#define C_RED     C'240,75,75'
#define C_AMBER   C'255,190,60'
#define C_BLUE    C'90,165,255'
#define C_GRAY    C'150,160,195'

#define OUT_OPEN       (0)
#define OUT_TP1        (1)
#define OUT_TP2        (2)
#define OUT_SL         (-1)
#define OUT_SL_AFTER   (-2)

enum ENUM_DTS_STATE
{
   DTS_INIT = 0,
   DTS_LIVE,
   DTS_WRONG_TF,
   DTS_LOADING,
   DTS_SHORT_HISTORY
};

//+------------------------------------------------------------------+
//| TYPES                                                            |
//+------------------------------------------------------------------+
struct SigInfo
{
   bool   valid;
   int    signal;
   bool   bullTrend, bearTrend;
   bool   zoneOK, bodyOK;
   bool   bullSweep, bearSweep;
   bool   buyMom, sellMom;
   double entry, sl, tp1, tp2;
   double rsi, atr, ema20, ema50;
   double closeH4, ema200H4;
   double closeH1, ema20H1, ema50H1, ema200H1;
};

struct SigRec
{
   datetime t;       // signal bar open time
   datetime scanT;   // last bar already scanned for outcome
   int      dir;     // +1 buy / -1 sell
   int      state;   // OUT_*
   double   entry, sl, tp1, tp2;
};

//+------------------------------------------------------------------+
//| GLOBALS                                                          |
//+------------------------------------------------------------------+
const string PREFIX = "PRO_DTS_";

double BuyBuffer[];
double SellBuffer[];

int hEMA200_H4 = INVALID_HANDLE;
int hEMA20_H1  = INVALID_HANDLE, hEMA50_H1 = INVALID_HANDLE, hEMA200_H1 = INVALID_HANDLE;
int hEMA20_M15 = INVALID_HANDLE, hEMA50_M15 = INVALID_HANDLE;
int hRSI_M15   = INVALID_HANDLE, hATR_M15  = INVALID_HANDLE;

//--- cached indicator data (all series: index 0 = newest)
double   g_e20[], g_e50[], g_rsi[], g_atr[];
int      g_nM15 = 0;

double   g_h4_e200[], g_h4_close[];
datetime g_h4_time[];
int      g_h4_n = 0, g_h4_total = 0;

double   g_h1_e20[], g_h1_e50[], g_h1_e200[], g_h1_close[];
datetime g_h1_time[];
int      g_h1_n = 0, g_h1_total = 0;

//--- state
ENUM_DTS_STATE g_state = DTS_INIT;
int       g_warm = 0;
datetime  g_bar0 = 0;
datetime  g_lastAlertBar = 0;
double    g_hi0 = 0, g_lo0 = 0;
SigInfo   g_info;
int       g_live = OUT_OPEN;

//--- signal records
SigRec g_rec[];
int    g_recN = 0;

//--- stats
int g_st_n = 0, g_st_w = 0, g_st_l = 0, g_st_open = 0, g_st_tp2 = 0;

//--- lines
string g_lineKey = "";

//--- dashboard
int    g_rowH = 16, g_dashW = 340, g_valX = 112, g_dashH = 0;
bool   g_dirty = false;
int    g_bannerH = 40;
string g_bnText = "";
color  g_bnColor = clrNONE;
bool   g_fastTimer = true;   // 200 ms timer until data is loaded, then 1 s
string g_cL[DASH_MAX_ROWS];
string g_cV[DASH_MAX_ROWS];
color  g_cLc[DASH_MAX_ROWS];
color  g_cVc[DASH_MAX_ROWS];

//+------------------------------------------------------------------+
//| SMALL HELPERS                                                    |
//+------------------------------------------------------------------+
bool IsVal(const double x)
{
   return (x != EMPTY_VALUE && MathIsValidNumber(x));
}

string Px(const double v)
{
   return DoubleToString(v, _Digits);
}

string Money(const double v)
{
   return DoubleToString(v, (MathAbs(v) >= 100000.0) ? 0 : 2);
}

string PtsStr(const double priceDist)
{
   return IntegerToString((long)MathRound(priceDist / _Point));
}

string SignedPts(const double priceDist)
{
   return StringFormat("%+d", (int)MathRound(priceDist / _Point));
}

int VolDigits(const double step)
{
   int d = 0;
   double s = step;
   while(d < 8 && MathAbs(s - MathRound(s)) > 1e-8)
   {
      s *= 10.0;
      d++;
   }
   return d;
}

int InitFail(const string msg)
{
   Print("PRO DTS: invalid parameter - ", msg);
   return INIT_PARAMETERS_INCORRECT;
}

bool LogFail(const string what)
{
   static datetime lastLog = 0;
   datetime now = TimeLocal();
   if(now - lastLog >= 30)
   {
      Print("PRO DTS: data not ready (", what, "), will retry.");
      lastLog = now;
   }
   return false;
}

//--- smallest index idx with arr[idx] <= t on a SERIES time array (0 = newest)
int FindShift(const datetime &arr[], const int n, const datetime t)
{
   if(n <= 0)
      return -1;
   if(arr[n - 1] > t)
      return -1;                 // t is older than the oldest cached bar
   int lo = 0, hi = n - 1, res = -1;
   while(lo <= hi)
   {
      int mid = (lo + hi) >> 1;
      if(arr[mid] <= t)
      {
         res = mid;
         hi = mid - 1;
      }
      else
         lo = mid + 1;
   }
   return res;
}

void ResetInfo(SigInfo &s)
{
   s.valid = false;
   s.signal = 0;
   s.bullTrend = false; s.bearTrend = false;
   s.zoneOK = false;    s.bodyOK = false;
   s.bullSweep = false; s.bearSweep = false;
   s.buyMom = false;    s.sellMom = false;
   s.entry = 0; s.sl = 0; s.tp1 = 0; s.tp2 = 0;
   s.rsi = 0; s.atr = 0; s.ema20 = 0; s.ema50 = 0;
   s.closeH4 = 0; s.ema200H4 = 0;
   s.closeH1 = 0; s.ema20H1 = 0; s.ema50H1 = 0; s.ema200H1 = 0;
}

//+------------------------------------------------------------------+
//| DATA LOADING (copies only what is needed, once per calculation)  |
//+------------------------------------------------------------------+
bool HandlesReady()
{
   return (BarsCalculated(hEMA200_H4) > 0 && BarsCalculated(hEMA20_H1)  > 0 &&
           BarsCalculated(hEMA50_H1)  > 0 && BarsCalculated(hEMA200_H1) > 0 &&
           BarsCalculated(hEMA20_M15) > 0 && BarsCalculated(hEMA50_M15) > 0 &&
           BarsCalculated(hRSI_M15)   > 0 && BarsCalculated(hATR_M15)   > 0);
}

int HtfCount(const ENUM_TIMEFRAMES tf, const datetime oldest)
{
   const int avail = Bars(_Symbol, tf);
   if(avail <= 0)
      return 0;
   const int sh  = iBarShift(_Symbol, tf, oldest, false);
   const int cnt = (sh < 0) ? avail : sh + 3;
   return MathMin(cnt, avail);
}

bool LoadCaches(const int limit, const datetime oldest)
{
   const int need = limit + 2;

   if(CopyBuffer(hEMA20_M15, 0, 0, need, g_e20) != need) return LogFail("EMA20 M15");
   if(CopyBuffer(hEMA50_M15, 0, 0, need, g_e50) != need) return LogFail("EMA50 M15");
   if(CopyBuffer(hRSI_M15,   0, 0, need, g_rsi) != need) return LogFail("RSI M15");
   if(CopyBuffer(hATR_M15,   0, 0, need, g_atr) != need) return LogFail("ATR M15");
   g_nM15 = need;

   const int c4 = HtfCount(PERIOD_H4, oldest);
   const int c1 = HtfCount(PERIOD_H1, oldest);
   if(c4 <= 0 || c1 <= 0)
      return LogFail("H4/H1 history");

   if(CopyTime(_Symbol, PERIOD_H4, 0, c4, g_h4_time)   != c4) return LogFail("H4 time");
   if(CopyClose(_Symbol, PERIOD_H4, 0, c4, g_h4_close) != c4) return LogFail("H4 close");
   if(CopyBuffer(hEMA200_H4, 0, 0, c4, g_h4_e200)      != c4) return LogFail("EMA200 H4");

   if(CopyTime(_Symbol, PERIOD_H1, 0, c1, g_h1_time)   != c1) return LogFail("H1 time");
   if(CopyClose(_Symbol, PERIOD_H1, 0, c1, g_h1_close) != c1) return LogFail("H1 close");
   if(CopyBuffer(hEMA20_H1,  0, 0, c1, g_h1_e20)       != c1) return LogFail("EMA20 H1");
   if(CopyBuffer(hEMA50_H1,  0, 0, c1, g_h1_e50)       != c1) return LogFail("EMA50 H1");
   if(CopyBuffer(hEMA200_H1, 0, 0, c1, g_h1_e200)      != c1) return LogFail("EMA200 H1");

   g_h4_n = c4;
   g_h1_n = c1;
   g_h4_total = Bars(_Symbol, PERIOD_H4);
   g_h1_total = Bars(_Symbol, PERIOD_H1);
   return true;
}

//+------------------------------------------------------------------+
//| SIGNAL ENGINE (same logic as v1.1, evaluated on closed bars)     |
//+------------------------------------------------------------------+
bool EvalBar(const int i,
             const datetime &time[], const double &open[], const double &high[],
             const double &low[], const double &close[], SigInfo &s)
{
   ResetInfo(s);
   if(i < 0 || i >= g_nM15)
      return false;
   if(i + Sweep_Lookback >= ArraySize(high))
      return false;

   //--- last CLOSED H4 / H1 bar relative to M15 bar i (no look-ahead)
   const int ix4 = FindShift(g_h4_time, g_h4_n, time[i]);
   const int ix1 = FindShift(g_h1_time, g_h1_n, time[i]);
   if(ix4 < 0 || ix1 < 0)
      return false;
   const int sh4 = ix4 + 1;
   const int sh1 = ix1 + 1;
   if(sh4 >= g_h4_n || sh1 >= g_h1_n)
      return false;
   if(sh4 + EMA_Slow > g_h4_total || sh1 + EMA_Slow > g_h1_total)
      return false;                       // EMA200 not warmed up

   const double e200H4 = g_h4_e200[sh4];
   const double cH4    = g_h4_close[sh4];
   const double e20H1  = g_h1_e20[sh1];
   const double e50H1  = g_h1_e50[sh1];
   const double e200H1 = g_h1_e200[sh1];
   const double cH1    = g_h1_close[sh1];

   const double ema20 = g_e20[i];
   const double ema50 = g_e50[i];
   const double rsi   = g_rsi[i];
   const double atr   = g_atr[i];

   if(!IsVal(e200H4) || !IsVal(cH4) || !IsVal(e20H1) || !IsVal(e50H1) ||
      !IsVal(e200H1) || !IsVal(cH1) || !IsVal(ema20) || !IsVal(ema50) ||
      !IsVal(rsi) || !IsVal(atr))
      return false;
   if(atr <= 0.0 || cH4 <= 0.0 || cH1 <= 0.0)
      return false;

   s.valid = true;
   s.atr = atr; s.rsi = rsi; s.ema20 = ema20; s.ema50 = ema50;
   s.closeH4 = cH4; s.ema200H4 = e200H4;
   s.closeH1 = cH1; s.ema20H1 = e20H1; s.ema50H1 = e50H1; s.ema200H1 = e200H1;
   s.entry = close[i];

   s.bodyOK = (MathAbs(close[i] - open[i]) >= atr * Min_Candle_ATR);

   const double upperEMA = MathMax(ema20, ema50);
   const double lowerEMA = MathMin(ema20, ema50);
   s.zoneOK = (low[i] <= upperEMA && high[i] >= lowerEMA);

   double prevLow = DBL_MAX, prevHigh = -DBL_MAX;
   for(int j = 1; j <= Sweep_Lookback; j++)
   {
      if(low[i + j]  < prevLow)  prevLow  = low[i + j];
      if(high[i + j] > prevHigh) prevHigh = high[i + j];
   }
   s.bullSweep = (low[i]  < prevLow  && close[i] > prevLow);
   s.bearSweep = (high[i] > prevHigh && close[i] < prevHigh);

   s.bullTrend = (cH4 > e200H4 && e20H1 > e50H1 && cH1 > e200H1);
   s.bearTrend = (cH4 < e200H4 && e20H1 < e50H1 && cH1 < e200H1);

   s.buyMom  = (close[i] > open[i] && close[i] > ema20 && rsi >= RSI_Buy_Level);
   s.sellMom = (close[i] < open[i] && close[i] < ema20 && rsi <= RSI_Sell_Level);

   if(!s.bodyOK || !s.zoneOK)
      return true;

   if(s.bullTrend && s.bullSweep && s.buyMom)
   {
      const double sl   = low[i] - atr * SL_ATR_Buffer;
      const double risk = close[i] - sl;
      if(risk <= 0.0)
         return true;
      s.sl = sl;
      s.tp1 = close[i] + risk * TP1_RR;
      s.tp2 = close[i] + risk * TP2_RR;
      s.signal = 1;
   }
   else if(s.bearTrend && s.bearSweep && s.sellMom)
   {
      const double sl   = high[i] + atr * SL_ATR_Buffer;
      const double risk = sl - close[i];
      if(risk <= 0.0)
         return true;
      s.sl = sl;
      s.tp1 = close[i] - risk * TP1_RR;
      s.tp2 = close[i] - risk * TP2_RR;
      s.signal = -1;
   }
   return true;
}

//+------------------------------------------------------------------+
//| SIGNAL RECORDS / OUTCOMES / STATS                                |
//+------------------------------------------------------------------+
int TrimRecords(const datetime fromTime)
{
   int removed = 0;
   while(g_recN > 0 && g_rec[g_recN - 1].t >= fromTime)
   {
      g_recN--;
      removed++;
   }
   return removed;
}

void RecAdd(const datetime t, const SigInfo &s)
{
   if(g_recN >= ArraySize(g_rec))
      ArrayResize(g_rec, g_recN + 128);
   g_rec[g_recN].t     = t;
   g_rec[g_recN].scanT = t;
   g_rec[g_recN].dir   = s.signal;
   g_rec[g_recN].state = OUT_OPEN;
   g_rec[g_recN].entry = s.entry;
   g_rec[g_recN].sl    = s.sl;
   g_rec[g_recN].tp1   = s.tp1;
   g_rec[g_recN].tp2   = s.tp2;
   g_recN++;
}

//--- closed bars only; if SL and TP are touched in the same bar, SL is assumed first
void ScanOutcomes(const datetime &time[], const double &high[], const double &low[], const int total)
{
   for(int r = 0; r < g_recN; r++)
   {
      int st = g_rec[r].state;
      if(st == OUT_SL || st == OUT_TP2 || st == OUT_SL_AFTER)
         continue;

      const int s0 = FindShift(time, total, g_rec[r].scanT);
      if(s0 < 0)
         continue;

      const bool d = (g_rec[r].dir > 0);
      datetime lastT = g_rec[r].scanT;

      for(int k = s0 - 1; k >= 1; k--)
      {
         const bool hitSL  = d ? (low[k]  <= g_rec[r].sl)  : (high[k] >= g_rec[r].sl);
         const bool hitTP1 = d ? (high[k] >= g_rec[r].tp1) : (low[k]  <= g_rec[r].tp1);
         const bool hitTP2 = d ? (high[k] >= g_rec[r].tp2) : (low[k]  <= g_rec[r].tp2);

         if(st == OUT_OPEN)
         {
            if(hitSL)  { st = OUT_SL;  break; }
            if(hitTP2) { st = OUT_TP2; break; }
            if(hitTP1) st = OUT_TP1;
         }
         else // TP1 already reached, still running
         {
            if(hitSL)  { st = OUT_SL_AFTER; break; }
            if(hitTP2) { st = OUT_TP2;      break; }
         }
         lastT = time[k];
      }
      g_rec[r].state = st;
      g_rec[r].scanT = lastT;
   }
}

void UpdateStats()
{
   g_st_n = g_recN;
   g_st_w = 0; g_st_l = 0; g_st_open = 0; g_st_tp2 = 0;
   for(int r = 0; r < g_recN; r++)
   {
      switch(g_rec[r].state)
      {
         case OUT_OPEN:     g_st_open++;              break;
         case OUT_SL:       g_st_l++;                 break;
         case OUT_TP1:      g_st_w++;                 break;
         case OUT_TP2:      g_st_w++; g_st_tp2++;     break;
         case OUT_SL_AFTER: g_st_w++;                 break;
      }
   }
}

//--- live state of the latest signal, including the forming bar (display only)
int LiveState()
{
   if(g_recN == 0)
      return OUT_OPEN;
   const SigRec r = g_rec[g_recN - 1];
   const int st = r.state;
   if(st == OUT_SL || st == OUT_TP2 || st == OUT_SL_AFTER)
      return st;

   const bool d = (r.dir > 0);
   const bool hitSL  = d ? (g_lo0 <= r.sl)  : (g_hi0 >= r.sl);
   const bool hitTP1 = d ? (g_hi0 >= r.tp1) : (g_lo0 <= r.tp1);
   const bool hitTP2 = d ? (g_hi0 >= r.tp2) : (g_lo0 <= r.tp2);

   if(st == OUT_OPEN)
   {
      if(hitSL)  return OUT_SL;
      if(hitTP2) return OUT_TP2;
      if(hitTP1) return OUT_TP1;
      return OUT_OPEN;
   }
   if(hitSL)  return OUT_SL_AFTER;
   if(hitTP2) return OUT_TP2;
   return OUT_TP1;
}

//+------------------------------------------------------------------+
//| POSITION SIZING                                                  |
//+------------------------------------------------------------------+
double CalcLots(const double slDist, double &riskMoney, double &riskActualPct)
{
   riskMoney = 0.0;
   riskActualPct = 0.0;

   const double bal      = AccountInfoDouble(ACCOUNT_BALANCE);
   const double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double tickVal        = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE_LOSS);
   if(tickVal <= 0.0)
      tickVal = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   const double vmin  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   const double vmax  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   const double vstep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);

   if(bal <= 0.0 || tickSize <= 0.0 || tickVal <= 0.0 || slDist <= 0.0 || vstep <= 0.0)
      return 0.0;

   riskMoney = bal * Risk_Percent / 100.0;
   const double lossPerLot = slDist / tickSize * tickVal;
   if(lossPerLot <= 0.0)
      return 0.0;

   double lots = riskMoney / lossPerLot;
   lots = MathFloor(lots / vstep + 1e-9) * vstep;
   if(lots < vmin) lots = vmin;
   if(lots > vmax) lots = vmax;
   lots = NormalizeDouble(lots, VolDigits(vstep));

   riskActualPct = lots * lossPerLot / bal * 100.0;
   return lots;
}

void PositionSummary(int &cnt, double &netLots, double &pnl)
{
   cnt = 0; netLots = 0.0; pnl = 0.0;
   const int total = PositionsTotal();
   for(int k = 0; k < total; k++)
   {
      if(PositionGetSymbol(k) != _Symbol)
         continue;
      cnt++;
      const double v = PositionGetDouble(POSITION_VOLUME);
      netLots += (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY) ? v : -v;
      pnl += PositionGetDouble(POSITION_PROFIT) + PositionGetDouble(POSITION_SWAP);
   }
}

//+------------------------------------------------------------------+
//| ALERTS                                                           |
//+------------------------------------------------------------------+
void DoAlert(const SigRec &r)
{
   if(!Enable_Alerts)
      return;

   double riskMoney, riskPct;
   const double lots = CalcLots(MathAbs(r.entry - r.sl), riskMoney, riskPct);
   const int lotDigits = VolDigits(SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP));

   string msg = "PRO DTS " + (r.dir > 0 ? "BUY " : "SELL ") + _Symbol + " M15" +
                " | Entry " + Px(r.entry) +
                " | SL "    + Px(r.sl) +
                " | TP1 "   + Px(r.tp1) +
                " | TP2 "   + Px(r.tp2);
   if(lots > 0.0)
      msg += " | Lot " + DoubleToString(lots, lotDigits) + " (" + DoubleToString(Risk_Percent, 1) + "%)";

   const long spr = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   if(Max_Spread_Points > 0 && spr > Max_Spread_Points)
      msg += " | SPREAD HIGH " + IntegerToString(spr);

   Alert(msg);

   if(Enable_Sound)
      PlaySound(Alert_Sound_File);

   if(Enable_Push)
   {
      if(TerminalInfoInteger(TERMINAL_NOTIFICATIONS_ENABLED) != 0)
      {
         if(!SendNotification(StringSubstr(msg, 0, 250)))
            Print("PRO DTS: SendNotification failed, error ", GetLastError());
      }
      else
         Print("PRO DTS: push notifications are not enabled in terminal options.");
   }

   if(Enable_Email)
   {
      if(TerminalInfoInteger(TERMINAL_EMAIL_ENABLED) != 0)
      {
         if(!SendMail("PRO DTS " + _Symbol, msg))
            Print("PRO DTS: SendMail failed, error ", GetLastError());
      }
      else
         Print("PRO DTS: email is not enabled in terminal options.");
   }
}

//+------------------------------------------------------------------+
//| CHART LINES (active setup only)                                  |
//+------------------------------------------------------------------+
void DeleteLines()
{
   ObjectsDeleteAll(0, PREFIX + "LN_");
}

void DrawLevel(const string key, const datetime t1, const datetime t2,
               const double price, const color clr, const ENUM_LINE_STYLE style,
               const string text)
{
   const string nm = PREFIX + "LN_" + key;
   const string tn = nm + "_T";

   if(ObjectFind(0, nm) < 0)
   {
      if(!ObjectCreate(0, nm, OBJ_TREND, 0, t1, price, t2, price))
         return;
      ObjectSetInteger(0, nm, OBJPROP_RAY_RIGHT, false);
      ObjectSetInteger(0, nm, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, nm, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, nm, OBJPROP_BACK, true);
      ObjectSetInteger(0, nm, OBJPROP_WIDTH, 1);
   }
   ObjectSetInteger(0, nm, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, nm, OBJPROP_STYLE, style);
   ObjectMove(0, nm, 0, t1, price);
   ObjectMove(0, nm, 1, t2, price);

   if(ObjectFind(0, tn) < 0)
   {
      if(!ObjectCreate(0, tn, OBJ_TEXT, 0, t2, price))
         return;
      ObjectSetInteger(0, tn, OBJPROP_ANCHOR, ANCHOR_LEFT);
      ObjectSetInteger(0, tn, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, tn, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, tn, OBJPROP_FONTSIZE, 8);
      ObjectSetString(0, tn, OBJPROP_FONT, Dashboard_Font);
   }
   ObjectSetInteger(0, tn, OBJPROP_COLOR, clr);
   ObjectSetString(0, tn, OBJPROP_TEXT, text);
   ObjectMove(0, tn, 0, t2, price);
}

void UpdateLines()
{
   if(!Show_SL_TP_Lines || g_recN == 0 || g_bar0 == 0)
   {
      if(g_lineKey != "") { DeleteLines(); g_lineKey = ""; }
      return;
   }

   const SigRec r = g_rec[g_recN - 1];
   if(g_live == OUT_SL || g_live == OUT_TP2 || g_live == OUT_SL_AFTER)
   {
      if(g_lineKey != "") { DeleteLines(); g_lineKey = ""; }
      return;
   }

   const string key = IntegerToString((long)r.t) + "|" + IntegerToString(g_live) + "|" +
                      IntegerToString((long)g_bar0);
   if(key == g_lineKey)
      return;
   g_lineKey = key;

   const datetime t1 = r.t;
   const datetime t2 = (datetime)((long)g_bar0 + (long)PeriodSeconds() * Line_Extend_Bars);
   const bool tp1Done = (g_live == OUT_TP1);

   DrawLevel("ENTRY", t1, t2, r.entry, C_GRAY,    STYLE_DOT,  "ENTRY " + Px(r.entry));
   DrawLevel("SL",    t1, t2, r.sl,    clrRed,    STYLE_DASH, "SL " + Px(r.sl));
   DrawLevel("TP1",   t1, t2, r.tp1,   clrDodgerBlue, tp1Done ? STYLE_DOT : STYLE_DASH,
             tp1Done ? "TP1 reached" : "TP1 " + Px(r.tp1));
   DrawLevel("TP2",   t1, t2, r.tp2,   clrLime,   STYLE_DASH, "TP2 " + Px(r.tp2));
}

//+------------------------------------------------------------------+
//| DASHBOARD                                                        |
//+------------------------------------------------------------------+
bool DashLabel(const string name, const int x, const int y)
{
   if(ObjectFind(0, name) >= 0)
      return false;
   if(!ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0))
      return false;
   ObjectSetString(0, name, OBJPROP_TEXT, "");      // never show the default "Label" text
   ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, Dashboard_FontSize);
   ObjectSetString(0, name, OBJPROP_FONT, Dashboard_Font);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   ObjectSetInteger(0, name, OBJPROP_BACK, false);
   return true;
}

void DashRect(const string name, const int x, const int y, const int w, const int h, const color bgc)
{
   ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, bgc);
   ObjectSetInteger(0, name, OBJPROP_COLOR, bgc);
   ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   ObjectSetInteger(0, name, OBJPROP_BACK, false);
}

//--- gold frame = outer gold rectangle ("BD") + inner navy rectangle ("BG") inset by the frame width
void DashEnsureBG()
{
   const string bd = PREFIX + "BD";
   const string bg = PREFIX + "BG";
   if(ObjectFind(0, bg) >= 0 && ObjectFind(0, bd) >= 0)
      return;

   //--- frame/background must be created FIRST (z-order = creation order): drop children, they are rebuilt
   ObjectDelete(0, bd);
   ObjectDelete(0, bg);
   ObjectsDeleteAll(0, PREFIX + "L");
   ObjectsDeleteAll(0, PREFIX + "V");
   ObjectsDeleteAll(0, PREFIX + "BN_");
   g_lineKey = "";

   const int bw = MathMax(0, Dashboard_Border_Width);
   if(!ObjectCreate(0, bd, OBJ_RECTANGLE_LABEL, 0, 0, 0))
      return;
   DashRect(bd, Dashboard_X, Dashboard_Y, g_dashW, 100, clrGold);
   if(!ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0))
      return;
   DashRect(bg, Dashboard_X + bw, Dashboard_Y + bw, g_dashW - 2 * bw, 100 - 2 * bw, C_BG);

   g_dashH = 0;
   g_dirty = true;
}

void DashInit()
{
   //--- layout is computed from character counts so label/value columns can never overlap
   int dpi = (int)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   if(dpi < 72 || dpi > 600)
      dpi = 96;
   const double fontPx = Dashboard_FontSize * dpi / 72.0;        // font height in pixels
   const double charW  = fontPx * 0.62;                          // generous monospaced char width
   g_rowH  = (int)MathCeil(fontPx * 1.5);
   g_valX  = 8 + MathMax(0, Dashboard_Border_Width) + (int)MathCeil((LABEL_CH + 1) * charW);          // value column x offset
   g_dashW = g_valX + (int)MathCeil((VALUE_CH + 1) * charW) + 8 + MathMax(0, Dashboard_Border_Width); // panel width
   g_dashH = 0;
   g_bannerH = g_rowH * 2 + 8;
   g_bnText = "";
   g_bnColor = clrNONE;
   ObjectsDeleteAll(0, PREFIX + "L");               // leftovers of a previous run
   ObjectsDeleteAll(0, PREFIX + "V");
   for(int k = 0; k < DASH_MAX_ROWS; k++)
   {
      g_cL[k] = "";  g_cV[k] = "";
      g_cLc[k] = clrNONE; g_cVc[k] = clrNONE;
   }
   DashEnsureBG();
}

void DashRow(const int row, const string labelIn, const string valueIn,
             const color vc, const color lc = C_LABEL)
{
   if(row < 0 || row >= DASH_MAX_ROWS)
      return;

   const int y = Dashboard_Y + 6 + MathMax(0, Dashboard_Border_Width) + g_bannerH + row * g_rowH;
   const string label = StringSubstr(labelIn, 0, LABEL_CH);
   const string value = StringSubstr(valueIn, 0, VALUE_CH);
   const string nl = PREFIX + "L" + IntegerToString(row);
   const string nv = PREFIX + "V" + IntegerToString(row);

   if(DashLabel(nl, Dashboard_X + 8 + MathMax(0, Dashboard_Border_Width), y))
   {
      g_cL[row] = "<#>";
      g_cLc[row] = clrNONE;
   }
   if(DashLabel(nv, Dashboard_X + g_valX, y))
   {
      g_cV[row] = "<#>";
      g_cVc[row] = clrNONE;
   }

   if(g_cL[row] != label)
   {
      ObjectSetString(0, nl, OBJPROP_TEXT, label);
      g_cL[row] = label;
      g_dirty = true;
   }
   if(g_cLc[row] != lc)
   {
      ObjectSetInteger(0, nl, OBJPROP_COLOR, lc);
      g_cLc[row] = lc;
      g_dirty = true;
   }
   if(g_cV[row] != value)
   {
      ObjectSetString(0, nv, OBJPROP_TEXT, value);
      g_cV[row] = value;
      g_dirty = true;
   }
   if(g_cVc[row] != vc)
   {
      ObjectSetInteger(0, nv, OBJPROP_COLOR, vc);
      g_cVc[row] = vc;
      g_dirty = true;
   }
}

void DashSection(const int row, const string title, const string value, const color vc)
{
   DashRow(row, "[" + title + "]", value, vc, C_BLUE);
}

void DashClearFrom(const int fromRow)
{
   for(int k = fromRow; k < DASH_MAX_ROWS; k++)
   {
      if(g_cL[k] == "" && g_cV[k] == "")
         continue;
      const string nl = PREFIX + "L" + IntegerToString(k);
      const string nv = PREFIX + "V" + IntegerToString(k);
      ObjectSetString(0, nl, OBJPROP_TEXT, "");
      ObjectSetString(0, nv, OBJPROP_TEXT, "");
      g_cL[k] = "";
      g_cV[k] = "";
      g_dirty = true;
   }
}

//--- +1 BUY / -1 SELL only while the latest signal is still a VALID ENTRY, else 0 (neutral)
int ActiveSignalDir()
{
   if(g_state != DTS_LIVE || g_recN == 0 || g_live != OUT_OPEN || g_bar0 == 0)
      return 0;
   const SigRec s = g_rec[g_recN - 1];
   const int ageBars = (int)(((long)g_bar0 - (long)s.t) / PeriodSeconds());
   if(ageBars > Max_Entry_Age_Bars)
      return 0;
   const double risk = MathAbs(s.entry - s.sl);
   if(risk <= 0.0)
      return 0;
   const double px = (s.dir > 0) ? SymbolInfoDouble(_Symbol, SYMBOL_BID)
                                 : SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   if(s.dir * (px - s.entry) / risk > Max_Chase_R)
      return 0;
   return s.dir;
}

void DashBanner(const int dir)
{
   string txt;
   color  c;
   if(dir > 0)      { txt = "BUY SIGNAL";  c = clrLime; }
   else if(dir < 0) { txt = "SELL SIGNAL"; c = clrRed;  }
   else             { txt = "NEUTRAL";     c = clrGold; }

   const string nb = PREFIX + "BN_BG";
   const string nt = PREFIX + "BN_TX";

   if(ObjectFind(0, nb) < 0)
   {
      if(ObjectCreate(0, nb, OBJ_RECTANGLE_LABEL, 0, 0, 0))
      {
         ObjectSetInteger(0, nb, OBJPROP_CORNER, CORNER_LEFT_UPPER);
         ObjectSetInteger(0, nb, OBJPROP_XDISTANCE, Dashboard_X + 6 + MathMax(0, Dashboard_Border_Width));
         ObjectSetInteger(0, nb, OBJPROP_YDISTANCE, Dashboard_Y + 6 + MathMax(0, Dashboard_Border_Width));
         ObjectSetInteger(0, nb, OBJPROP_XSIZE, g_dashW - 12 - 2 * MathMax(0, Dashboard_Border_Width));
         ObjectSetInteger(0, nb, OBJPROP_YSIZE, g_bannerH - 4);
         ObjectSetInteger(0, nb, OBJPROP_BGCOLOR, C_BANNER);
         ObjectSetInteger(0, nb, OBJPROP_BORDER_TYPE, BORDER_FLAT);
         ObjectSetInteger(0, nb, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, nb, OBJPROP_HIDDEN, true);
         ObjectSetInteger(0, nb, OBJPROP_BACK, false);
         g_bnColor = clrNONE;
      }
   }
   if(ObjectFind(0, nt) < 0)
   {
      if(ObjectCreate(0, nt, OBJ_LABEL, 0, 0, 0))
      {
         ObjectSetInteger(0, nt, OBJPROP_CORNER, CORNER_LEFT_UPPER);
         ObjectSetInteger(0, nt, OBJPROP_ANCHOR, ANCHOR_CENTER);
         ObjectSetInteger(0, nt, OBJPROP_XDISTANCE, Dashboard_X + g_dashW / 2);
         ObjectSetInteger(0, nt, OBJPROP_YDISTANCE, Dashboard_Y + 6 + MathMax(0, Dashboard_Border_Width) + (g_bannerH - 4) / 2);
         ObjectSetInteger(0, nt, OBJPROP_FONTSIZE, Dashboard_FontSize + 5);
         ObjectSetString(0, nt, OBJPROP_FONT, "Arial Black");
         ObjectSetInteger(0, nt, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, nt, OBJPROP_HIDDEN, true);
         ObjectSetInteger(0, nt, OBJPROP_BACK, false);
         g_bnText = "<#>";
         g_bnColor = clrNONE;
      }
   }

   if(g_bnText != txt)
   {
      ObjectSetString(0, nt, OBJPROP_TEXT, txt);
      g_bnText = txt;
      g_dirty = true;
   }
   if(g_bnColor != c)
   {
      ObjectSetInteger(0, nt, OBJPROP_COLOR, c);
      ObjectSetInteger(0, nb, OBJPROP_COLOR, c);     // border follows signal colour
      g_bnColor = c;
      g_dirty = true;
   }
}

string SetupStr(const bool t, const bool z, const bool s, const bool b, const bool m)
{
   return "T" + (t ? "+" : "-") + " Z" + (z ? "+" : "-") + " S" + (s ? "+" : "-") +
          " B" + (b ? "+" : "-") + " M" + (m ? "+" : "-");
}

color SetupColor(const bool t, const bool z, const bool s, const bool b, const bool m)
{
   const int c = (t ? 1 : 0) + (z ? 1 : 0) + (s ? 1 : 0) + (b ? 1 : 0) + (m ? 1 : 0);
   if(c == 5) return C_GREEN;
   if(c >= 3) return C_AMBER;
   return C_GRAY;
}

void DashFinish(const int rows)
{
   const int h = g_bannerH + rows * g_rowH + 12 + 2 * MathMax(0, Dashboard_Border_Width);
   if(h != g_dashH)
   {
      const int bw = MathMax(0, Dashboard_Border_Width);
      ObjectSetInteger(0, PREFIX + "BD", OBJPROP_YSIZE, h);
      ObjectSetInteger(0, PREFIX + "BG", OBJPROP_YSIZE, h - 2 * bw);
      g_dashH = h;
      g_dirty = true;
   }
   if(g_dirty)
   {
      ChartRedraw(0);
      g_dirty = false;
   }
}

void UpdateDashboard(const bool force = false)
{
   if(!Show_Dashboard)
      return;

   static uint lastTick = 0;
   const uint nowTick = GetTickCount();
   if(!force && (nowTick - lastTick) < 250)
      return;
   lastTick = nowTick;

   DashEnsureBG();
   DashBanner(ActiveSignalDir());

   int r = 0;

   //--- header / state
   string stTxt = "";
   color  stCol = C_AMBER;
   string msg = "";
   switch(g_state)
   {
      case DTS_LIVE:          stTxt = "LIVE";            stCol = C_GREEN; break;
      case DTS_WRONG_TF:      stTxt = "WRONG TIMEFRAME"; stCol = C_RED;   msg = "Use an M15 chart"; break;
      case DTS_LOADING:       stTxt = "LOADING DATA";    stCol = C_AMBER; msg = "Waiting for H4/H1/M15 data"; break;
      case DTS_SHORT_HISTORY: stTxt = "SHORT HISTORY";   stCol = C_AMBER; msg = "Not enough M15 bars"; break;
      default:                stTxt = "INIT";            stCol = C_AMBER; msg = "Initializing..."; break;
   }
   DashRow(r++, "PRO DTS v2.3", stTxt, stCol, C_TEXT);

   if(g_state != DTS_LIVE)
   {
      DashRow(r++, "INFO", msg, C_AMBER);
      DashClearFrom(r);
      DashFinish(r);
      return;
   }

   //--- live market data
   const double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   const double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   const long   spr = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   const double atr = g_info.valid ? g_info.atr : 0.0;

   //=== MARKET
   DashSection(r++, "MARKET", "", C_TEXT);
   DashRow(r++, "SYMBOL", _Symbol + " " + Px(bid) + " / " + Px(ask), C_TEXT);

   {
      const double sp = ask - bid;
      string t = IntegerToString(spr) + " pts";
      color  c = C_GREEN;
      if(atr > 0.0)
      {
         const double pct = sp / atr * 100.0;
         t += StringFormat(" | %.1f%% ATR", pct);
         if(pct > 15.0) c = C_AMBER;
      }
      if(Max_Spread_Points > 0 && spr > Max_Spread_Points)
      {
         t += " HIGH";
         c = C_RED;
      }
      DashRow(r++, "SPREAD", t, c);
   }

   {
      const bool conn = (TerminalInfoInteger(TERMINAL_CONNECTED) != 0);
      const datetime srv = TimeTradeServer();
      long age = (long)(srv - (datetime)SymbolInfoInteger(_Symbol, SYMBOL_TIME));
      if(age < 0) age = 0;
      long left = (g_bar0 > 0) ? (long)g_bar0 + PeriodSeconds() - (long)srv : 0;
      if(left < 0) left = 0;
      string t;
      color  c;
      if(!conn)
      {
         t = "DISCONNECTED";
         c = C_RED;
      }
      else
      {
         t = (age > 120 ? "STALE " : "LIVE ") + IntegerToString(age) + "s";
         c = (age > 120) ? C_AMBER : C_GREEN;
      }
      t += StringFormat(" | bar %02d:%02d", (int)(left / 60), (int)(left % 60));
      DashRow(r++, "FEED", t, c);
   }

   {
      const double dh = iHigh(_Symbol, PERIOD_D1, 0);
      const double dl = iLow(_Symbol, PERIOD_D1, 0);
      const double dopen = iOpen(_Symbol, PERIOD_D1, 0);
      if(dh > 0.0 && dl > 0.0 && dopen > 0.0)
      {
         const double chg = (bid - dopen) / dopen * 100.0;
         DashRow(r++, "DAY", "range " + PtsStr(dh - dl) + " pts | " + StringFormat("%+.2f%%", chg),
                 chg >= 0.0 ? C_GREEN : C_RED);
      }
      else
         DashRow(r++, "DAY", "--", C_GRAY);
   }

   //=== TREND
   if(g_info.valid)
   {
      string bias = "NEUTRAL";
      color  bc   = C_AMBER;
      if(g_info.bullTrend) { bias = "BULLISH"; bc = C_GREEN; }
      if(g_info.bearTrend) { bias = "BEARISH"; bc = C_RED; }
      DashSection(r++, "TREND", bias, bc);

      const double d4 = (g_info.closeH4 - g_info.ema200H4) / g_info.ema200H4 * 100.0;
      DashRow(r++, "H4 EMA" + IntegerToString(EMA_Slow),
              (d4 >= 0.0 ? "ABOVE " : "BELOW ") + StringFormat("%+.2f%%", d4),
              d4 >= 0.0 ? C_GREEN : C_RED);

      const bool up1 = (g_info.ema20H1 > g_info.ema50H1);
      DashRow(r++, "H1 FAST/MED",
              up1 ? "FAST > MEDIUM" : "FAST < MEDIUM", up1 ? C_GREEN : C_RED);

      const double d1 = (g_info.closeH1 - g_info.ema200H1) / g_info.ema200H1 * 100.0;
      DashRow(r++, "H1 EMA" + IntegerToString(EMA_Slow),
              (d1 >= 0.0 ? "ABOVE " : "BELOW ") + StringFormat("%+.2f%%", d1),
              d1 >= 0.0 ? C_GREEN : C_RED);

      //=== MOMENTUM
      DashSection(r++, "MOMENTUM", "M15", C_TEXT);
      color rc = C_TEXT;
      if(g_info.rsi >= RSI_Buy_Level)  rc = C_GREEN;
      if(g_info.rsi <= RSI_Sell_Level) rc = C_RED;
      DashRow(r++, "RSI", DoubleToString(g_info.rsi, 1) + "  B>=" + DoubleToString(RSI_Buy_Level, 1) +
              " S<=" + DoubleToString(RSI_Sell_Level, 1), rc);
      DashRow(r++, "ATR", PtsStr(g_info.atr) + " pts | body>=" + PtsStr(g_info.atr * Min_Candle_ATR), C_TEXT);

      //=== SETUP CHECK
      DashSection(r++, "SETUP", "trend zone sweep body mom", C_GRAY);
      DashRow(r++, "BUY",
              SetupStr(g_info.bullTrend, g_info.zoneOK, g_info.bullSweep, g_info.bodyOK, g_info.buyMom),
              SetupColor(g_info.bullTrend, g_info.zoneOK, g_info.bullSweep, g_info.bodyOK, g_info.buyMom));
      DashRow(r++, "SELL",
              SetupStr(g_info.bearTrend, g_info.zoneOK, g_info.bearSweep, g_info.bodyOK, g_info.sellMom),
              SetupColor(g_info.bearTrend, g_info.zoneOK, g_info.bearSweep, g_info.bodyOK, g_info.sellMom));
   }
   else
   {
      DashSection(r++, "TREND", "n/a", C_GRAY);
      DashRow(r++, "INFO", "H4/H1 history too short", C_AMBER);
      DashSection(r++, "MOMENTUM", "n/a", C_GRAY);
      DashSection(r++, "SETUP", "n/a", C_GRAY);
   }

   //=== LAST SIGNAL
   double lots = 0.0;
   double riskActualPct = 0.0;
   int    sigDir = 0;
   double entryNow = 0.0;

   if(g_recN > 0)
   {
      const SigRec s = g_rec[g_recN - 1];
      sigDir = s.dir;
      const double risk = MathAbs(s.entry - s.sl);
      const int ageBars = (int)(((long)g_bar0 - (long)s.t) / PeriodSeconds());
      const string head = (s.dir > 0 ? "BUY " : "SELL ") + TimeToString(s.t, TIME_DATE | TIME_MINUTES) +
                          " (" + IntegerToString(ageBars) + "b)";
      DashSection(r++, "SIGNAL", head, s.dir > 0 ? C_GREEN : C_RED);

      DashRow(r++, "ENTRY", Px(s.entry), C_TEXT);
      DashRow(r++, "SL",  Px(s.sl)  + " (" + SignedPts(s.sl  - s.entry) + " pts)", C_RED);
      DashRow(r++, "TP1", Px(s.tp1) + " (" + SignedPts(s.tp1 - s.entry) + ") " +
              DoubleToString(TP1_RR, 1) + "R", C_BLUE);
      DashRow(r++, "TP2", Px(s.tp2) + " (" + SignedPts(s.tp2 - s.entry) + ") " +
              DoubleToString(TP2_RR, 1) + "R", C_GREEN);

      const double px = (s.dir > 0) ? bid : ask;                 // exit side price
      const double fr = (risk > 0.0) ? s.dir * (px - s.entry) / risk : 0.0;

      string stTxt2;
      color  stCol2;
      string rTxt;
      color  rCol;
      switch(g_live)
      {
         case OUT_SL:
            stTxt2 = "SL HIT";  stCol2 = C_RED;
            rTxt = "-1.00 R (closed)"; rCol = C_RED; break;
         case OUT_SL_AFTER:
            stTxt2 = "STOPPED AFTER TP1"; stCol2 = C_AMBER;
            rTxt = "SL hit after TP1"; rCol = C_AMBER; break;
         case OUT_TP2:
            stTxt2 = "TP2 REACHED"; stCol2 = C_GREEN;
            rTxt = StringFormat("%+.2f R (closed)", TP2_RR); rCol = C_GREEN; break;
         case OUT_TP1:
            stTxt2 = "TP1 REACHED - manage trade"; stCol2 = C_BLUE;
            rTxt = StringFormat("%+.2f R", fr); rCol = fr >= 0.0 ? C_GREEN : C_RED; break;
         default:
            rTxt = StringFormat("%+.2f R", fr); rCol = fr >= 0.0 ? C_GREEN : C_RED;
            if(ageBars > Max_Entry_Age_Bars)      { stTxt2 = "LATE ENTRY (" + IntegerToString(ageBars) + " bars)"; stCol2 = C_AMBER; }
            else if(fr > Max_Chase_R)             { stTxt2 = "CHASING (" + StringFormat("%+.2fR", fr) + ")";       stCol2 = C_AMBER; }
            else                                  { stTxt2 = "VALID ENTRY";                                        stCol2 = C_GREEN; }
            break;
      }
      DashRow(r++, "STATUS", stTxt2, stCol2);
      DashRow(r++, "FLOAT R", rTxt, rCol);

      //--- lot for a market entry right now (only while the setup is still open)
      if(g_live == OUT_OPEN)
      {
         entryNow = (s.dir > 0) ? ask : bid;
         const bool sideOK = (s.dir > 0) ? (entryNow > s.sl) : (entryNow < s.sl);
         if(sideOK)
         {
            double rm, rp;
            lots = CalcLots(MathAbs(entryNow - s.sl), rm, rp);
            riskActualPct = rp;
         }
      }
   }
   else
   {
      DashSection(r++, "SIGNAL", "NONE", C_GRAY);
      DashRow(r++, "ENTRY", "--", C_GRAY);
      DashRow(r++, "SL", "--", C_GRAY);
      DashRow(r++, "TP1", "--", C_GRAY);
      DashRow(r++, "TP2", "--", C_GRAY);
      DashRow(r++, "STATUS", "WAITING FOR SETUP", C_GRAY);
      DashRow(r++, "FLOAT R", "--", C_GRAY);
   }

   //=== RISK / ACCOUNT
   {
      const double bal = AccountInfoDouble(ACCOUNT_BALANCE);
      const double eq  = AccountInfoDouble(ACCOUNT_EQUITY);
      const string ccy = AccountInfoString(ACCOUNT_CURRENCY);
      DashSection(r++, "RISK", DoubleToString(Risk_Percent, 1) + "% = " +
                  Money(bal * Risk_Percent / 100.0) + " " + ccy, C_TEXT);
      DashRow(r++, "ACCOUNT", "BAL " + Money(bal) + " EQ " + Money(eq), C_TEXT);

      if(lots > 0.0)
      {
         const int ld = VolDigits(SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP));
         const bool over = (riskActualPct > Risk_Percent * 1.05);
         DashRow(r++, "LOT", DoubleToString(lots, ld) + "  (risk " + DoubleToString(riskActualPct, 2) + "%)" +
                 (over ? " MIN LOT" : ""), over ? C_AMBER : C_GREEN);

         double margin = 0.0;
         if(OrderCalcMargin(sigDir > 0 ? ORDER_TYPE_BUY : ORDER_TYPE_SELL, _Symbol, lots, entryNow, margin))
            DashRow(r++, "MARGIN", Money(margin) + " | free " +
                    Money(AccountInfoDouble(ACCOUNT_MARGIN_FREE)), C_TEXT);
         else
            DashRow(r++, "MARGIN", "n/a", C_GRAY);
      }
      else
      {
         DashRow(r++, "LOT", "-- (no open setup)", C_GRAY);
         DashRow(r++, "MARGIN", "--", C_GRAY);
      }

      int pc; double pl; double pp;
      PositionSummary(pc, pl, pp);
      DashRow(r++, "POS/NET/PL", IntegerToString(pc) + " | " + StringFormat("%+.2f", pl) +
              " | " + StringFormat("%+.2f", pp), pc == 0 ? C_GRAY : (pp >= 0.0 ? C_GREEN : C_RED));
   }

   //=== BACKTEST STATS (indicative)
   DashSection(r++, "STATS", IntegerToString(g_st_n) + " sig (indicative)", C_TEXT);
   {
      const int res = g_st_w + g_st_l;
      if(res > 0)
      {
         const double wr = 100.0 * g_st_w / res;
         DashRow(r++, "WIN RATE", StringFormat("%.1f%% | W%d L%d | open %d", wr, g_st_w, g_st_l, g_st_open),
                 wr >= 50.0 ? C_GREEN : C_AMBER);

         const double netR = g_st_w * TP1_RR - g_st_l;
         string pf = (g_st_l > 0) ? StringFormat("%.2f", g_st_w * TP1_RR / g_st_l) : "inf";
         DashRow(r++, "NET R", StringFormat("%+.1fR PF ", netR) + pf +
                 StringFormat(" TP2 %.0f%%", 100.0 * g_st_tp2 / res),
                 netR >= 0.0 ? C_GREEN : C_RED);
      }
      else
      {
         DashRow(r++, "WIN RATE", "--", C_GRAY);
         DashRow(r++, "NET R", "--", C_GRAY);
      }
   }

   DashClearFrom(r);
   DashFinish(r);
}

//+------------------------------------------------------------------+
//| INIT / DEINIT / TIMER                                            |
//+------------------------------------------------------------------+
int OnInit()
{
   if(EMA_Fast < 1 || EMA_Medium < 1 || EMA_Slow < 1)
      return InitFail("EMA periods must be >= 1");
   if(RSI_Period < 1 || ATR_Period < 1)
      return InitFail("RSI/ATR period must be >= 1");
   if(Sweep_Lookback < 2)
      return InitFail("Sweep_Lookback must be >= 2");
   if(RSI_Buy_Level < 0.0 || RSI_Buy_Level > 100.0 || RSI_Sell_Level < 0.0 || RSI_Sell_Level > 100.0)
      return InitFail("RSI levels must be between 0 and 100");
   if(Min_Candle_ATR < 0.0 || SL_ATR_Buffer < 0.0 || Arrow_Offset_ATR < 0.0)
      return InitFail("ATR multipliers must be >= 0");
   if(TP1_RR <= 0.0 || TP2_RR <= TP1_RR)
      return InitFail("TP1_RR must be > 0 and TP2_RR > TP1_RR");
   if(Max_Historical_Bars < 100)
      return InitFail("Max_Historical_Bars must be >= 100");
   if(Risk_Percent <= 0.0 || Risk_Percent > 100.0)
      return InitFail("Risk_Percent must be in (0, 100]");
   if(Max_Spread_Points < 0 || Max_Entry_Age_Bars < 0 || Max_Chase_R < 0.0 || Line_Extend_Bars < 1)
      return InitFail("filter/line values must not be negative");
   if(Dashboard_FontSize < 6 || Dashboard_FontSize > 20)
      return InitFail("Dashboard_FontSize must be between 6 and 20");

   SetIndexBuffer(0, BuyBuffer,  INDICATOR_DATA);
   SetIndexBuffer(1, SellBuffer, INDICATOR_DATA);
   ArraySetAsSeries(BuyBuffer,  true);
   ArraySetAsSeries(SellBuffer, true);

   PlotIndexSetInteger(0, PLOT_ARROW, 233);
   PlotIndexSetInteger(1, PLOT_ARROW, 234);
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);

   ArraySetAsSeries(g_e20, true);  ArraySetAsSeries(g_e50, true);
   ArraySetAsSeries(g_rsi, true);  ArraySetAsSeries(g_atr, true);
   ArraySetAsSeries(g_h4_e200, true); ArraySetAsSeries(g_h4_close, true); ArraySetAsSeries(g_h4_time, true);
   ArraySetAsSeries(g_h1_e20, true);  ArraySetAsSeries(g_h1_e50, true);
   ArraySetAsSeries(g_h1_e200, true); ArraySetAsSeries(g_h1_close, true); ArraySetAsSeries(g_h1_time, true);

   hEMA200_H4 = iMA(_Symbol, PERIOD_H4,  EMA_Slow,   0, MODE_EMA, PRICE_CLOSE);
   hEMA20_H1  = iMA(_Symbol, PERIOD_H1,  EMA_Fast,   0, MODE_EMA, PRICE_CLOSE);
   hEMA50_H1  = iMA(_Symbol, PERIOD_H1,  EMA_Medium, 0, MODE_EMA, PRICE_CLOSE);
   hEMA200_H1 = iMA(_Symbol, PERIOD_H1,  EMA_Slow,   0, MODE_EMA, PRICE_CLOSE);
   hEMA20_M15 = iMA(_Symbol, PERIOD_M15, EMA_Fast,   0, MODE_EMA, PRICE_CLOSE);
   hEMA50_M15 = iMA(_Symbol, PERIOD_M15, EMA_Medium, 0, MODE_EMA, PRICE_CLOSE);
   hRSI_M15   = iRSI(_Symbol, PERIOD_M15, RSI_Period, PRICE_CLOSE);
   hATR_M15   = iATR(_Symbol, PERIOD_M15, ATR_Period);

   if(hEMA200_H4 == INVALID_HANDLE || hEMA20_H1 == INVALID_HANDLE || hEMA50_H1 == INVALID_HANDLE ||
      hEMA200_H1 == INVALID_HANDLE || hEMA20_M15 == INVALID_HANDLE || hEMA50_M15 == INVALID_HANDLE ||
      hRSI_M15 == INVALID_HANDLE   || hATR_M15 == INVALID_HANDLE)
   {
      Print("PRO DTS: error creating indicator handles, error ", GetLastError());
      return INIT_FAILED;
   }

   g_warm = MathMax(MathMax(EMA_Fast, EMA_Medium), MathMax(RSI_Period, ATR_Period)) * 2;

   ResetInfo(g_info);
   g_recN = 0;
   g_lineKey = "";
   g_bar0 = 0;
   g_lastAlertBar = 0;
   g_live = OUT_OPEN;
   g_state = DTS_INIT;

   IndicatorSetString(INDICATOR_SHORTNAME, "PRO Day Trading Signals v2.0");
   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);

   if(Show_Dashboard)
   {
      DashInit();
      UpdateDashboard(true);
   }

   g_fastTimer = true;
   EventSetMillisecondTimer(200);      // fast polling until the data is loaded
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   EventKillTimer();

   int h[8];
   h[0] = hEMA200_H4; h[1] = hEMA20_H1;  h[2] = hEMA50_H1; h[3] = hEMA200_H1;
   h[4] = hEMA20_M15; h[5] = hEMA50_M15; h[6] = hRSI_M15;  h[7] = hATR_M15;
   for(int k = 0; k < 8; k++)
      if(h[k] != INVALID_HANDLE)
         IndicatorRelease(h[k]);

   ObjectsDeleteAll(0, PREFIX);
   ChartRedraw(0);
}

int RunCalc(const int rates_total, const int prev_calculated, const datetime &time[],
            const double &open[], const double &high[], const double &low[], const double &close[]);

//--- calculates by itself from the timer (OnCalculate is only called on ticks / weekend = never)
void TimerCalc()
{
   if(_Period != PERIOD_M15 || !HandlesReady())
      return;
   const int n = ArraySize(BuyBuffer);
   if(n <= 0)
      return;

   datetime t[];
   double   o[], h[], l[], c[];
   ArraySetAsSeries(t, true); ArraySetAsSeries(o, true); ArraySetAsSeries(h, true);
   ArraySetAsSeries(l, true); ArraySetAsSeries(c, true);
   if(CopyTime(_Symbol, _Period, 0, n, t)  != n) return;
   if(CopyOpen(_Symbol, _Period, 0, n, o)  != n) return;
   if(CopyHigh(_Symbol, _Period, 0, n, h)  != n) return;
   if(CopyLow(_Symbol, _Period, 0, n, l)   != n) return;
   if(CopyClose(_Symbol, _Period, 0, n, c) != n) return;

   RunCalc(n, 0, t, o, h, l, c);
   ChartRedraw(0);
}

void OnTimer()
{
   if(g_state != DTS_LIVE)
   {
      //--- nudges the terminal to download/synchronise higher timeframes
      SeriesInfoInteger(_Symbol, PERIOD_H4, SERIES_BARS_COUNT);
      SeriesInfoInteger(_Symbol, PERIOD_H1, SERIES_BARS_COUNT);
      if(g_state == DTS_LOADING || g_state == DTS_INIT)
         TimerCalc();
   }

   if(g_state == DTS_LIVE && g_fastTimer)
   {
      EventKillTimer();
      EventSetTimer(1);
      g_fastTimer = false;
   }
   UpdateDashboard(true);
}

//+------------------------------------------------------------------+
//| MAIN CALCULATION                                                 |
//+------------------------------------------------------------------+
int RunCalc(const int rates_total,
            const int prev_calculated,
            const datetime &time[],
            const double &open[],
            const double &high[],
            const double &low[],
            const double &close[])
{
   const bool full = (prev_calculated <= 0 || prev_calculated > rates_total);

   //--- strategy is defined for M15 only
   if(_Period != PERIOD_M15)
   {
      if(full)
      {
         ArrayInitialize(BuyBuffer,  EMPTY_VALUE);
         ArrayInitialize(SellBuffer, EMPTY_VALUE);
      }
      g_state = DTS_WRONG_TF;
      UpdateDashboard();
      return rates_total;
   }

   //--- history size
   int maxLimit = MathMin(rates_total - Sweep_Lookback - 2 - g_warm, Max_Historical_Bars);
   if(maxLimit < 2)
   {
      g_state = DTS_SHORT_HISTORY;
      UpdateDashboard();
      return 0;
   }

   //--- all indicator handles must be calculated
   if(!HandlesReady())
   {
      g_state = DTS_LOADING;
      UpdateDashboard();
      return 0;
   }

   int limit = full ? maxLimit : MathMin(rates_total - prev_calculated + 1, maxLimit);
   if(limit < 1)
      limit = 1;

   //--- copy all required data ONCE (instead of one CopyBuffer per bar per value)
   if(!LoadCaches(limit, time[limit]))
   {
      g_state = DTS_LOADING;
      UpdateDashboard();
      return 0;
   }

   bool recChanged = full;
   if(full)
   {
      ArrayInitialize(BuyBuffer,  EMPTY_VALUE);
      ArrayInitialize(SellBuffer, EMPTY_VALUE);
      g_recN = 0;
      g_lineKey = "";
   }
   else if(TrimRecords(time[limit]) > 0)
      recChanged = true;

   BuyBuffer[0]  = EMPTY_VALUE;
   SellBuffer[0] = EMPTY_VALUE;

   SigInfo s;
   int signalAtBar1 = 0;

   for(int i = limit; i >= 1; i--)
   {
      BuyBuffer[i]  = EMPTY_VALUE;
      SellBuffer[i] = EMPTY_VALUE;

      EvalBar(i, time, open, high, low, close, s);
      if(i == 1)
         g_info = s;

      if(!s.valid || s.signal == 0)
         continue;

      if(s.signal > 0) BuyBuffer[i]  = low[i]  - Arrow_Offset_ATR * s.atr;
      else             SellBuffer[i] = high[i] + Arrow_Offset_ATR * s.atr;

      RecAdd(time[i], s);
      recChanged = true;
      if(i == 1)
         signalAtBar1 = s.signal;
   }

   //--- bar bookkeeping
   const bool newBar = (time[0] != g_bar0);
   g_bar0 = time[0];
   g_hi0  = high[0];
   g_lo0  = low[0];

   if(full || newBar || recChanged)
   {
      ScanOutcomes(time, high, low, rates_total);
      UpdateStats();
   }
   g_live = LiveState();

   //--- alerts: only the latest closed bar, once, never for history / on attach
   if(full)
      g_lastAlertBar = time[1];
   else if(signalAtBar1 != 0 && time[1] != g_lastAlertBar && g_recN > 0)
   {
      g_lastAlertBar = time[1];
      DoAlert(g_rec[g_recN - 1]);
   }

   g_state = DTS_LIVE;
   UpdateLines();
   UpdateDashboard();

   return rates_total;
}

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
   ArraySetAsSeries(time,  true);
   ArraySetAsSeries(open,  true);
   ArraySetAsSeries(high,  true);
   ArraySetAsSeries(low,   true);
   ArraySetAsSeries(close, true);

   return RunCalc(rates_total, prev_calculated, time, open, high, low, close);
}
//+------------------------------------------------------------------+

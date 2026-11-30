//+------------------------------------------------------------------+
//|                                            SuperScalpEA.mq5      |
//|                                            Wyhue Solutions        |
//|                                                                   |
//|  Supertrend scalping system with a stacked filter set, converted  |
//|  from indicator to Expert Advisor. Parameter names and defaults   |
//|  follow the supplied .set file so settings carry straight over.   |
//|                                                                   |
//|  ================================================================ |
//|  MEASURED RESULT. READ BEFORE TRADING THIS.                       |
//|  ================================================================ |
//|                                                                   |
//|  The core was reconstructed from the .set file and tested on      |
//|  353,563 M5 XAUUSD bars (5 years) with that broker's real         |
//|  per-bar spread. Signal frequency matched the vendor's panel      |
//|  closely: 221 per 30 days here against their stated 250/month,    |
//|  so this is a fair replication, not a failed one.                 |
//|                                                                   |
//|  The win rate tracks the BREAKEVEN line at every target:          |
//|                                                                   |
//|    target        breakeven needed    win rate achieved            |
//|    1.5 ATR            66.7%               66.6%                   |
//|    1.85 ATR           61.8%               61.5%                   |
//|    3.0 ATR            50.0%               49.7%                   |
//|                                                                   |
//|  A win rate that lands on the breakeven line at EVERY setting is  |
//|  the signature of a signal carrying no information. The           |
//|  percentage is decided by where the target sits relative to the   |
//|  stop, which is geometry. Random entries produce the same table.  |
//|                                                                   |
//|  At zero cost: PF 0.996 / 0.985 / 0.987, t of -0.16 / -0.66 /     |
//|  -0.55. Flat. With real spread: -0.034 to -0.037 R per trade,     |
//|  t of -3.0 to -4.6, over 6,630 to 9,310 trades.                   |
//|                                                                   |
//|  The Probability filter contributes nothing measurable: off it    |
//|  scores -0.0327, at 0.7 it scores -0.0337, at 0.9 it scores       |
//|  -0.0283.                                                         |
//|                                                                   |
//|  WHY A HIGH WIN RATE APPEARS: Fibo TP closes at the nearest       |
//|  enabled level (0.5 x 3 ATR = 1.5 ATR) while the stop stays at    |
//|  the full 3.0 ATR. A nearer target buys win rate and nothing      |
//|  else. In the vendor panel this showed as 557 of 588 wins being   |
//|  Fibo TP exits.                                                   |
//|                                                                   |
//|  The dashboard below therefore reports BREAKEVEN WIN RATE beside  |
//|  the actual win rate, and charges real spread. If the actual is   |
//|  not clear of the breakeven figure, the system loses money no     |
//|  matter how large the percentage looks.                           |
//|                                                                   |
//|  ON THE FILTER BUTTONS: switching filters until the panel turns   |
//|  green is selection, not research. Judge any filter set on a      |
//|  later period that was not used to choose it.                     |
//+------------------------------------------------------------------+
#property copyright "Wyhue Solutions"
#property link      "https://www.mql5.com/en/users/wycky1994"
#property version   "1.01"

#include <Trade\Trade.mqh>
#include <Trade\PositionInfo.mqh>
#include <Canvas\Canvas.mqh>

#define PFX      "SSE_"
#define MAXSIG   4096

//==================== Supertrend ====================
input group "==== Supertrend Settings ===="
input int      ATR_Period                 = 14;     // ATR period used to build the Supertrend
input double   ATR_Multiplier             = 1.2;    // Supertrend band width (x ATR); smaller flips more often
input bool     UseSupertrendFilter        = true;   // Require price on the Supertrend side of the signal
input bool     Show_Supertrend_Lines      = true;   // Draw the Supertrend line on the chart
input int      SupertrendDrawBars         = 400;   // segments drawn, 0 = none

//==================== SL / TP ====================
input group "==== SL/TP Settings ===="
input double   SL_ATR_Multiplier          = 3.0;    // Stop loss distance (x ATR)
input double   TP_ATR_Multiplier          = 3.0;    // Take profit distance (x ATR) when Fibo TP is off
input bool     Show_SL                    = true;   // Draw stop loss levels
input bool     Show_TP                    = true;   // Draw take profit levels
input bool     LimitSLTPDisplay           = true;   // Only draw SL/TP for recent bars (faster chart)
input int      MaxSLTPDisplayBars         = 500;    // How many recent bars get SL/TP drawn

//==================== Confirmation ====================
input group "==== Signal Confirmation ===="
input bool     ConfirmOnClosedBar         = true;   // Signal only on a closed bar (no repainting)
input bool     AllowReentrySameDirection  = true;   // Allow a new signal in the same direction as the last one
input bool     EnableCandleCloseConfirmation = false;// Require the signal candle to close in the trade direction
input bool     EnableWickFilter           = false;  // Skip signal candles with long wicks
input double   MaxWickToBodyRatio         = 1.0;    // Largest wick allowed, as a multiple of the candle body

//==================== Filters ====================
input group "==== Distance / ATR filters ===="
input bool     EnableDistanceFilter       = false;  // Skip entries too far from the Supertrend line
input double   MaxDistanceATR             = 2.5;    // Max distance from the Supertrend line (x ATR)
input bool     EnableATRFilter            = false;  // Trade only when ATR is inside the range below
input double   MinATRValue                = 0.5;    // Minimum ATR (price units)
input double   MaxATRValue                = 2.5;    // Maximum ATR (price units)
input bool     EnableATROverExtFilter     = false;  // Skip a signal bar that is much bigger than recent bars
input int      ATR_OverExt_Lookback       = 5;      // Bars used to measure the normal bar size
input double   ATR_OverExt_Multiplier     = 2.0;    // Signal bar range limit (x normal bar size)
input bool     EnableATRStrengthFilter    = false;  // Require volatility to be rising
input int      ATR_Recent_Period          = 1;      // Bars in the recent ATR average
input int      ATR_Reference_Period       = 14;     // Bars in the reference ATR average
input double   ATR_Strength_Threshold     = 0.0;    // Required rise of recent vs reference ATR (0.1 = +10%)

input group "==== ADX / DI ===="
input bool     EnableADXFilter            = false;  // Require trend strength (ADX) inside the range below
input int      ADX_Period                 = 14;     // ADX period
input double   ADX_Threshold              = 20.0;   // Minimum ADX (trend strong enough)
input double   ADX_MaxThreshold           = 80.0;   // Maximum ADX (skip overstretched trends)
input bool     EnableDIFilter             = false;  // Require +DI above -DI for buys (and the reverse for sells)

input group "==== RSI ===="
input bool     EnableRSIFilter            = true;   // Skip buys when overbought and sells when oversold
input int      RSI_Period                 = 14;     // RSI period
input double   RSI_Oversold               = 30.0;   // RSI oversold level
input double   RSI_Overbought             = 70.0;   // RSI overbought level

input group "==== MACD divergence ===="
input bool     EnableMACDDivergenceFilter = false;  // Skip signals against a MACD divergence
input int      MACD_Fast                  = 5;      // MACD fast EMA period
input int      MACD_Slow                  = 12;     // MACD slow EMA period
input int      MACD_Signal                = 3;      // MACD signal period
input int      MACD_Lookback              = 10;     // Bars searched for a divergence

input group "==== Bollinger ===="
input bool     Enable_BB_Filter           = false;  // Use the Bollinger Bands filter
input int      BB_Mode                    = 0;      // 0 inside, 1 outside
input int      BB_Period                  = 20;     // Bollinger Bands period
input double   BB_Deviations              = 1.5;    // Bollinger Bands width (standard deviations)
input bool     BB_RequireBreakout         = false;  // Require a close outside the band in the trade direction

input group "==== EMA filters ===="
input int      Fast_EMA_Period            = 50;     // Fast EMA period
input int      Slow_EMA_Period            = 200;    // Slow EMA period
input int      Trend_EMA_Period           = 400;    // Long trend EMA period
input bool     UseEMATrendFilter          = false;  // Trade only on the trend EMA side of price
input bool     UseFastSlowEMAFilter       = true;   // Require fast EMA above slow EMA for buys (below for sells)
input bool     UseEMASlopeFilter          = true;   // Require the EMAs below to slope in the trade direction
input bool     UseShortEMASlope           = true;   // Check the fast EMA slope
input bool     UseLongEMASlope            = true;   // Check the slow EMA slope
input bool     UseTrendEMASlope           = true;   // Check the trend EMA slope
input double   EMASlopeThreshold          = 0.0;    // Minimum slope per bar (price units, 0 = any slope)
input bool     EnableEMAPriceZoneFilter   = false;  // Require price close to the fast EMA (pullback entries)
input double   EMA_Zone_Tolerance_ATR     = 1.5;    // Max distance from the fast EMA (x ATR)

input group "==== VWAP / spacing ===="
input bool     UseVWAPFilter              = false;  // Use the rolling VWAP filter
input int      VWAP_Period                = 20;     // Rolling VWAP period (bars)
input bool     VWAP_PriceAbove            = false;  // Require price above VWAP for every signal (otherwise per direction)
input bool     EnableMinBarsBetweenSignals = false; // Enforce a gap between signals
input int      MinBarsBetweenSignals      = 20;     // Minimum bars between two signals

input group "==== Support & Resistance ===="
input bool     EnableSRFilter             = false;  // Skip entries too close to swing support/resistance
input int      SwingDepth                 = 2;      // Bars on each side that define a swing high/low
input int      LookbackBarsSR             = 20;     // Bars searched for swing levels
input double   MinDistanceFromSR_ATR      = 0.5;    // Minimum distance from the nearest level (x ATR)
input bool     UseSROnlyForOpposite       = true;   // Only check the level in the way (resistance for buys, support for sells)
input bool     DrawSRLevels               = false;  // Draw the swing levels on the chart

//==================== Probability ====================
input group "==== Probability ===="
input bool     Use_Probability_Threshold  = true;   // Require a minimum share of all checks to agree
input double   Probability_Threshold      = 0.7;    // Share of the 14 checks that must agree (0.7 = 70%)

//==================== Fibonacci ====================
input group "==== Fibonacci TP ===="
input bool     EnableFiboTP               = true;   // Take profit at the nearest enabled Fibonacci level
input int      Fibo_ATR_Period            = 14;     // ATR period for the Fibonacci range
input double   Fibo_ATR_Multiplier        = 3.0;    // Fibonacci range (x ATR); levels are fractions of it
input double   Fibo_Ratio1                = 0.236;  // Fibonacci level 1
input double   Fibo_Ratio2                = 0.382;  // Fibonacci level 2
input double   Fibo_Ratio3                = 0.5;    // Fibonacci level 3
input double   Fibo_Ratio4                = 0.618;  // Fibonacci level 4
input double   Fibo_Ratio5                = 1.0;    // Fibonacci level 5
input bool     FiboTP_UseLevel1           = false;  // Allow level 1 as a target
input bool     FiboTP_UseLevel2           = false;  // Allow level 2 as a target
input bool     FiboTP_UseLevel3           = true;   // Allow level 3 as a target
input bool     FiboTP_UseLevel4           = true;   // Allow level 4 as a target
input bool     FiboTP_UseLevel5           = true;   // Allow level 5 as a target

//==================== Early close ====================
input group "==== Early close on reversal ===="
input bool     EnableEarlyCloseOnReversal = false;  // Close open trades early when the Supertrend flips
input bool     CloseOnOppositeSignal      = false;  // Close when the Supertrend flips against the trade
input bool     CloseOnSameDirectionReversal = false;// Close when a new flip in the trade direction appears

//==================== Time filter ====================
input group "==== Time filter ===="
input bool     InpUseTimeFilter           = false;  // Trade only inside the server-time window below
input int      InpStartHour               = 5;      // Window start hour (server time)
input int      InpStartMinute             = 0;      // Window start minute
input int      InpEndHour                 = 23;     // Window end hour (server time)
input int      InpEndMinute               = 0;      // Window end minute

//==================== Direction ====================
input group "==== Signal direction ===="
input bool     EnableBuy                  = true;   // Allow buy signals and trades
input bool     EnableSell                 = true;   // Allow sell signals and trades

//==================== Trading ====================
input group "==== Trading ===="
input bool     EnableTrading              = true;   // Place real orders (off = signals and statistics only)
input double   RiskPercent                = 0.75;   // Risk per trade (% of balance), from the stop distance
input double   FixedLots                  = 0.0;    // Fixed lot size (0 = use risk %)
input double   MaxLotCap                  = 5.0;    // Largest lot the EA may ever send
input int      MaxPositions               = 1;      // Max open positions for this EA
input double   MaxDailyLossPct            = 3.0;    // Stop trading for the day after this % equity loss
input int      MagicNumber                = 911400; // Magic number that identifies this EA's trades
input string   TradeComment               = "SSE";  // Comment attached to each order
input int      SlippagePoints             = 30;     // Max slippage allowed on market orders (points)
input double   MaxSpreadFracOfRisk        = 0.15;   // Skip a trade if spread exceeds this fraction of the stop distance

//==================== Statistics ====================
input group "==== Self-measuring statistics ===="
input bool     EnableSimulation           = true;   // Replay recent history to measure the current settings
input int      SimulationMonths           = 3;      // Months of history replayed
input int      ReplaySlippagePoints       = 3;      // Slippage charged each way in the replay (points)
input int      LiveHistoryDays            = 90;     // Days of account history shown on the panel
input bool     ShowStatisticsPanel        = true;   // Show the statistics panel

//==================== Display ====================
input group "==== Display ===="
input bool     EnableControlPanel         = true;   // Show the filter on/off buttons
input int      Panel_X                    = 10;     // Panel distance from the left edge (pixels)
input int      Panel_Y                    = 26;     // Panel distance from the top edge (pixels)
input int      PanelScale                 = 1;      // Panel size multiplier (1 to 3)
input int      TextBoost                  = 0;      // Extra font size on the panel
input color    ProfitLineColor            = clrLime;// Color of winning trade lines
input color    LossLineColor              = clrRed; // Color of losing trade lines
input color    BuyColor                   = clrDodgerBlue;// Buy signal color
input color    SellColor                  = clrOrangeRed;// Sell signal color
input bool     Show_Text_Labels           = true;   // strength text at each arrow
input int      Keep_Labels_Bars           = 600;    // labels only within this many bars
input int      SignalArrowSize            = 2;      // Signal arrow size
input bool     EnableProfitLossDrawing    = true;   // entry-to-exit connection lines
input int      ConnectionLineWidth        = 1;      // Width of entry-to-exit lines
input ENUM_LINE_STYLE ConnectionLineStyle = STYLE_DOT;// Style of entry-to-exit lines

//==================== Alerts ====================
input group "==== Alerts ===="
input bool     EnableAlerts               = true;   // Alert on new signals
input bool     PopupAlerts                = true;   // Show a popup alert
input bool     PushAlerts                 = false;  // Send a push notification to the phone

//==================== palette ====================
#define C_BG     C'12,15,22'
#define C_PANEL  C'24,30,43'
#define C_LINE   C'72,85,110'
#define C_TEXT   C'240,245,255'
#define C_DIM    C'205,216,234'
#define C_ACC    C'255,206,84'
#define C_GOOD   C'126,240,150'
#define C_BAD    C'255,128,118'
#define C_TEAL   C'45,212,191'

//==================== state ====================
CTrade        trade;
CPositionInfo pos;
CCanvas       cv;

struct SigRec
  {
   datetime time, xtime;
   double   price, sl, tp, xprice, prob;
   int      dir, outcome;
   double   r;
   string   why;
  };
SigRec   g_sig[MAXSIG];
int      g_sig_n = 0;

int      hATR = INVALID_HANDLE, hRSI = INVALID_HANDLE, hADX = INVALID_HANDLE;
int      hMACD = INVALID_HANDLE, hBB = INVALID_HANDLE;
int      hEMAf = INVALID_HANDLE, hEMAs = INVALID_HANDLE, hEMAt = INVALID_HANDLE;

double   g_point, g_val_per_point;
int      g_digits;
double   g_lot_min, g_lot_max, g_lot_step;
datetime g_last_bar = 0;
datetime g_fire_bar = 0;
int      g_last_sig_bar = -99999;
int      g_last_dir = 0;

// live readout
int      g_live_dir = 0;
double   g_prob = 0, g_atr = 0, g_st_line = 0;
int      g_st_dir = 0;
string   g_block = "";
double   g_spread_pts = 0, g_spread_frac = 0;

// replay stats
int      s_n = 0, s_w = 0, s_l = 0;
double   s_sumR = 0, s_gw = 0, s_gl = 0, s_best = 0, s_worst = 0;
int      s_cw = 0, s_cl = 0;
double   s_dd = 0, s_be_wr = 0, s_be_net = 0;
double   s_be_g_sum = 0, s_be_n_sum = 0;
int      s_tp = 0, s_sl = 0, s_fibo = 0;
double   s_eq[600];
int      s_eq_n = 0;
datetime s_from = 0;

// live record
struct LiveRec { int n, win, loss; double net, best, worst, gw, gl; int open_n; double open_pl; };
LiveRec  L_today, L_all;
datetime L_calc = 0;

double   g_day_eq = 0;
datetime g_day = 0;
bool     g_halt = false;
bool     g_panel = false;

// control-panel toggles, flipped by clicking
bool     T_super, T_rsi, T_adx, T_di, T_macd, T_bb, T_emat, T_emafs, T_slope;
bool     T_zone, T_vwap, T_minbars, T_prob, T_fibotp, T_sr, T_dist, T_atr, T_time;

//--- Scale a pixel size by the PanelScale input
int S(const int v) { return v * MathMax(1, MathMin(3, PanelScale)); }
//--- Scale a font size, including the TextBoost input
int F(const int b) { return MathMax(7, S(b) + TextBoost); }
//--- Color with transparency, in the format the canvas expects
uint A(const color c, const uchar a = 255) { return ColorToARGB(c, a); }

//--- Bulk series, all newest-first. Everything is loaded once and both the
//--- live path and the historical replay read the SAME arrays through the
//--- SAME evaluator. Writing two versions of the signal is precisely how a
//--- backtest and a live account end up disagreeing.
MqlRates A_r[];
double   A_atr[], A_rsi[], A_adx[], A_dip[], A_dim[], A_macd[];
double   A_bbu[], A_bbl[], A_emaf[], A_emas[], A_emat[], A_stl[];
int      A_st[];
int      A_n = 0;

//--- Load price history and every indicator buffer into the bulk arrays.
//--- Returns false if there is not yet enough data to work with.
bool LoadAll(const int bars)
  {
   ArraySetAsSeries(A_r, true);
   A_n = CopyRates(_Symbol, _Period, 0, bars, A_r);
   if(A_n < 100) return false;
   int n = A_n;

   // Every buffer is copied with its return value checked, and the usable
   // length is cut back to the SHORTEST one. An unchecked CopyBuffer on a
   // freshly opened chart returns fewer bars than asked for and leaves the
   // tail of the array uninitialised, which then quietly feeds garbage into
   // the oldest part of the replay.
   ArraySetAsSeries(A_atr, true);
   ArraySetAsSeries(A_rsi, true);
   ArraySetAsSeries(A_adx, true);
   ArraySetAsSeries(A_dip, true);
   ArraySetAsSeries(A_dim, true);
   ArraySetAsSeries(A_macd, true);
   ArraySetAsSeries(A_bbu, true);
   ArraySetAsSeries(A_bbl, true);
   ArraySetAsSeries(A_emaf, true);
   ArraySetAsSeries(A_emas, true);
   ArraySetAsSeries(A_emat, true);

   int got = n;
   int c1 = CopyBuffer(hATR,  0, 0, n, A_atr);  if(c1 < got) got = c1;
   int c2 = CopyBuffer(hRSI,  0, 0, n, A_rsi);  if(c2 < got) got = c2;
   int c3 = CopyBuffer(hADX,  0, 0, n, A_adx);  if(c3 < got) got = c3;
   int c4 = CopyBuffer(hADX,  1, 0, n, A_dip);  if(c4 < got) got = c4;
   int c5 = CopyBuffer(hADX,  2, 0, n, A_dim);  if(c5 < got) got = c5;
   int c6 = CopyBuffer(hMACD, 0, 0, n, A_macd); if(c6 < got) got = c6;
   int c7 = CopyBuffer(hBB,   1, 0, n, A_bbu);  if(c7 < got) got = c7;
   int c8 = CopyBuffer(hBB,   2, 0, n, A_bbl);  if(c8 < got) got = c8;
   int c9 = CopyBuffer(hEMAf, 0, 0, n, A_emaf); if(c9 < got) got = c9;
   int c10 = CopyBuffer(hEMAs, 0, 0, n, A_emas); if(c10 < got) got = c10;
   int c11 = CopyBuffer(hEMAt, 0, 0, n, A_emat); if(c11 < got) got = c11;

   if(got < 300) { A_n = 0; return false; }
   A_n = got;
   n = got;

   // supertrend computed once across the whole range, oldest to newest
   ArrayResize(A_st, n);  ArrayInitialize(A_st, 0);
   ArrayResize(A_stl, n); ArrayInitialize(A_stl, 0.0);
   int dir = 1; double fu = 0, fl = 0; bool init = false;
   for(int i = n - 1; i >= 0; i--)
     {
      double at = A_atr[i];
      if(at <= 0 || !MathIsValidNumber(at)) continue;
      double hl2 = (A_r[i].high + A_r[i].low) / 2.0;
      double up = hl2 + ATR_Multiplier * at;
      double dn = hl2 - ATR_Multiplier * at;
      if(!init) { fu = up; fl = dn; dir = 1; init = true; A_st[i] = dir; A_stl[i] = fl; continue; }
      double pc = A_r[i + 1].close;
      fu = (up < fu || pc > fu) ? up : fu;
      fl = (dn > fl || pc < fl) ? dn : fl;
      if(dir == 1) dir = (A_r[i].close < fl) ? -1 : 1;
      else         dir = (A_r[i].close > fu) ? 1 : -1;
      A_st[i] = dir;
      A_stl[i] = (dir == 1) ? fl : fu;
     }
   return true;
  }

//+------------------------------------------------------------------+
//| helpers                                                          |
//+------------------------------------------------------------------+
double NormLots(double l)
  {
   if(g_lot_step > 0) l = MathFloor(l / g_lot_step + 1e-9) * g_lot_step;
   l = MathMax(l, g_lot_min);
   l = MathMin(l, MathMin(g_lot_max, MaxLotCap));
   return NormalizeDouble(l, 2);
  }

//--- Read one value from an indicator buffer (0.0 if unavailable)
double Buf(const int handle, const int buf, const int shift)
  {
   double a[];
   if(handle == INVALID_HANDLE) return 0.0;
   if(CopyBuffer(handle, buf, shift, 1, a) < 1) return 0.0;
   return a[0];
  }

//--- True when the server time is inside the trading window
//--- (handles windows that cross midnight)
bool InTime()
  {
   if(!T_time) return true;
   MqlDateTime dt; TimeToStruct(TimeCurrent(), dt);
   int now = dt.hour * 60 + dt.min;
   int a = InpStartHour * 60 + InpStartMinute;
   int b = InpEndHour * 60 + InpEndMinute;
   return (a <= b) ? (now >= a && now <= b) : (now >= a || now <= b);
  }

//+------------------------------------------------------------------+
//| SIGNAL AT BAR i                                                  |
//|                                                                  |
//| Returns +1 / -1 on a Supertrend flip at bar i, 0 otherwise. The   |
//| flip is read from closed bars, so bar i is actionable at the open |
//| of bar i-1. No peeking: nothing below this line reads an index    |
//| lower than i.                                                    |
//+------------------------------------------------------------------+
int FlipAt(const int i)
  {
   if(i < 0 || i + 1 >= A_n) return 0;
   if(A_st[i] == 0 || A_st[i + 1] == 0) return 0;
   if(A_st[i] == 1 && A_st[i + 1] == -1) return 1;
   if(A_st[i] == -1 && A_st[i + 1] == 1) return -1;
   return 0;
  }

//+------------------------------------------------------------------+
//| FILTER STACK                                                     |
//|                                                                  |
//| Each enabled filter votes. Hard filters veto outright; the rest   |
//| feed the probability score, which is the share of enabled checks  |
//| that agree. Measured note: on five years of M5 gold this score    |
//| changed nothing (off -0.0327 R, at 0.7 -0.0337, at 0.9 -0.0283).  |
//|                                                                  |
//| Reads only the bulk arrays at index i, so the live evaluation at  |
//| i = 1 and the replay at i = k run byte-identical code.            |
//+------------------------------------------------------------------+
//+------------------------------------------------------------------+
//| THE CHECKS                                                       |
//|                                                                  |
//| Every check is evaluated for every signal, whether or not its     |
//| button is on, and the results are packed into a bitmask. Two      |
//| things fall out of that:                                          |
//|                                                                  |
//|  1. "Filter strength" becomes a real number (the share of ALL     |
//|     checks that agree) instead of always reading 100%. In the     |
//|     previous build each enabled filter vetoed on failure, so any  |
//|     signal that survived had agreement by construction.           |
//|  2. A filter combination can then be scored without re-reading    |
//|     price at all, so toggling a filter button re-scores instantly.|
//+------------------------------------------------------------------+
#define NCHECK 14

string CheckName(const int b)
  {
   switch(b)
     {
      case 0:  return "Supertrend side";
      case 1:  return "RSI";
      case 2:  return "ADX";
      case 3:  return "DI";
      case 4:  return "MACD";
      case 5:  return "Bollinger";
      case 6:  return "EMA trend";
      case 7:  return "EMA 50/200";
      case 8:  return "EMA slope";
      case 9:  return "EMA zone";
      case 10: return "VWAP";
      case 11: return "ATR band";
      case 12: return "Distance";
      case 13: return "S/R";
     }
   return "";
  }

//--- which checks the buttons currently demand
uint ReqMask()
  {
   uint m = 0;
   if(T_super)  m |= 1 << 0;
   if(T_rsi)    m |= 1 << 1;
   if(T_adx)    m |= 1 << 2;
   if(T_di)     m |= 1 << 3;
   if(T_macd)   m |= 1 << 4;
   if(T_bb)     m |= 1 << 5;
   if(T_emat)   m |= 1 << 6;
   if(T_emafs)  m |= 1 << 7;
   if(T_slope)  m |= 1 << 8;
   if(T_zone)   m |= 1 << 9;
   if(T_vwap)   m |= 1 << 10;
   if(T_atr)    m |= 1 << 11;
   if(T_dist)   m |= 1 << 12;
   if(T_sr)     m |= 1 << 13;
   return m;
  }

//--- Number of checks that agreed (set bits in the check mask)
int PopCount(uint v)
  {
   int n = 0;
   while(v) { n += (int)(v & 1); v >>= 1; }
   return n;
  }

//+------------------------------------------------------------------+
uint Checks(const int dir, const int i, double &atr_out, bool &valid)
  {
   uint m = 0;
   valid = false;
   atr_out = 0;
   if(i < 0 || i >= A_n) return 0;

   double atr = A_atr[i];
   if(atr <= 0 || !MathIsValidNumber(atr)) return 0;
   atr_out = atr;

   if(dir > 0 && !EnableBuy)  return 0;
   if(dir < 0 && !EnableSell) return 0;

   int back = MathMax(VWAP_Period, MACD_Lookback) + ATR_Reference_Period + 4;
   if(i + back >= A_n) return 0;

   double c = A_r[i].close;

   // ---- hard gates: inputs with no button of their own. Off by default.
   if(EnableWickFilter)
     {
      double body = MathAbs(A_r[i].close - A_r[i].open);
      double wick = (A_r[i].high - A_r[i].low) - body;
      if(body <= 0 || wick / body > MaxWickToBodyRatio) return 0;
     }
   if(EnableCandleCloseConfirmation)
     {
      bool okc = (dir > 0) ? (A_r[i].close > A_r[i].open) : (A_r[i].close < A_r[i].open);
      if(!okc) return 0;
     }
   if(EnableATROverExtFilter)
     {
      double mm = 0; int cnt = 0;
      for(int k = i + 1; k <= i + ATR_OverExt_Lookback && k < A_n; k++)
        { mm += (A_r[k].high - A_r[k].low); cnt++; }
      mm = (cnt > 0) ? mm / cnt : 0;
      if(mm > 0 && (A_r[i].high - A_r[i].low) > ATR_OverExt_Multiplier * mm) return 0;
     }
   if(EnableATRStrengthFilter)
     {
      double rec = 0, ref = 0; int rn = 0, fn = 0;
      for(int k = i; k < i + ATR_Recent_Period && k < A_n; k++)    { rec += A_atr[k]; rn++; }
      for(int k = i; k < i + ATR_Reference_Period && k < A_n; k++) { ref += A_atr[k]; fn++; }
      rec = (rn > 0) ? rec / rn : 0;
      ref = (fn > 0) ? ref / fn : 0;
      if(ref > 0 && (rec / ref - 1.0) < ATR_Strength_Threshold) return 0;
     }

   valid = true;

   // ---- 0  Supertrend side
   if(A_stl[i] <= 0 || ((dir > 0) ? (c > A_stl[i]) : (c < A_stl[i]))) m |= 1 << 0;
   // ---- 1  RSI
   if((dir > 0) ? (A_rsi[i] < RSI_Overbought) : (A_rsi[i] > RSI_Oversold)) m |= 1 << 1;
   // ---- 2  ADX band
   if(A_adx[i] >= ADX_Threshold && A_adx[i] <= ADX_MaxThreshold) m |= 1 << 2;
   // ---- 3  DI
   if((dir > 0) ? (A_dip[i] > A_dim[i]) : (A_dim[i] > A_dip[i])) m |= 1 << 3;
   // ---- 4  MACD slope over the lookback, standing in for divergence
   double md = A_macd[i] - A_macd[i + MACD_Lookback];
   if((dir > 0) ? (md > 0.0) : (md < 0.0)) m |= 1 << 4;
   // ---- 5  Bollinger
     {
      double up = A_bbu[i], lo = A_bbl[i];
      bool okb;
      if(BB_RequireBreakout) okb = (dir > 0) ? (c > up) : (c < lo);
      else { bool inside = (c < up && c > lo); okb = (BB_Mode == 0) ? inside : !inside; }
      if(okb) m |= 1 << 5;
     }
   // ---- 6  three-EMA stack
   if((dir > 0) ? (A_emaf[i] > A_emas[i] && A_emas[i] > A_emat[i])
                : (A_emaf[i] < A_emas[i] && A_emas[i] < A_emat[i])) m |= 1 << 6;
   // ---- 7  fast vs slow EMA
   if((dir > 0) ? (A_emaf[i] > A_emas[i]) : (A_emaf[i] < A_emas[i])) m |= 1 << 7;
   // ---- 8  EMA slope
     {
      bool oks = true;
      if(UseShortEMASlope)
        { double d1 = A_emaf[i] - A_emaf[i + 1];
          oks = oks && ((dir > 0) ? (d1 > EMASlopeThreshold) : (-d1 > EMASlopeThreshold)); }
      if(UseLongEMASlope)
        { double d2 = A_emas[i] - A_emas[i + 1];
          oks = oks && ((dir > 0) ? (d2 > EMASlopeThreshold) : (-d2 > EMASlopeThreshold)); }
      if(UseTrendEMASlope)
        { double d3 = A_emat[i] - A_emat[i + 1];
          oks = oks && ((dir > 0) ? (d3 > EMASlopeThreshold) : (-d3 > EMASlopeThreshold)); }
      if(oks) m |= 1 << 8;
     }
   // ---- 9  EMA price zone
   if(MathAbs(c - A_emaf[i]) <= EMA_Zone_Tolerance_ATR * atr) m |= 1 << 9;
   // ---- 10 VWAP proxy over VWAP_Period
     {
      double sum = 0, vol = 0;
      for(int k = i; k < i + VWAP_Period; k++)
        { double tp = (A_r[k].high + A_r[k].low + A_r[k].close) / 3.0;
          double v = (double)MathMax(1, (int)A_r[k].tick_volume);
          sum += tp * v; vol += v; }
      double vwap = (vol > 0) ? sum / vol : c;
      bool okv = VWAP_PriceAbove ? (c > vwap) : ((dir > 0) ? (c > vwap) : (c < vwap));
      if(okv) m |= 1 << 10;
     }
   // ---- 11 ATR band
   if(atr >= MinATRValue && atr <= MaxATRValue) m |= 1 << 11;
   // ---- 12 distance from the supertrend line
   if(A_stl[i] <= 0 || MathAbs(c - A_stl[i]) <= MaxDistanceATR * atr) m |= 1 << 12;
   // ---- 13 support / resistance clearance
     {
      double lvl = 0, bestd = DBL_MAX;
      int lo_i = i + SwingDepth, hi_i = i + LookbackBarsSR + SwingDepth;
      for(int k = lo_i; k <= hi_i && k + SwingDepth < A_n; k++)
        {
         bool ph = true, pl = true;
         for(int q = 1; q <= SwingDepth; q++)
           {
            if(A_r[k].high < A_r[k - q].high || A_r[k].high < A_r[k + q].high) ph = false;
            if(A_r[k].low  > A_r[k - q].low  || A_r[k].low  > A_r[k + q].low)  pl = false;
           }
         if(ph) { double dd = MathAbs(c - A_r[k].high); if(dd < bestd) { bestd = dd; lvl = A_r[k].high; } }
         if(pl) { double dd = MathAbs(c - A_r[k].low);  if(dd < bestd) { bestd = dd; lvl = A_r[k].low;  } }
        }
      bool okr = true;
      if(lvl > 0)
        {
         bool opposite = (dir > 0) ? (lvl > c) : (lvl < c);
         if(!UseSROnlyForOpposite || opposite) okr = (bestd >= MinDistanceFromSR_ATR * atr);
        }
      if(okr) m |= 1 << 13;
     }
   return m;
  }

//+------------------------------------------------------------------+
//| live-path wrapper: same masks, plus a readable rejection reason    |
//+------------------------------------------------------------------+
bool Filters(const int dir, const int i, double &prob, double &atr_out, string &reason)
  {
   bool valid = false;
   reason = "";
   uint m = Checks(dir, i, atr_out, valid);
   prob = (double)PopCount(m) / NCHECK;
   if(!valid) { reason = "not eligible"; prob = 0; return false; }

   uint req = ReqMask();
   uint fail = req & ~m;
   if(fail != 0)
     {
      for(int b = 0; b < NCHECK; b++)
         if((fail & (uint)(1 << b)) != 0) { reason = CheckName(b); break; }
      return false;
     }
   if(T_prob && prob < Probability_Threshold) { reason = "probability"; return false; }
   return true;
  }

//+------------------------------------------------------------------+
//| Fibonacci target. With levels 3/4/5 enabled against a 3.0 ATR     |
//| range, the nearest is 0.5 x 3 = 1.5 ATR while the stop stays at   |
//| 3.0 ATR. That is a 0.5:1 payoff and a 66.7% breakeven, which is   |
//| exactly where the measured win rate landed.                       |
//+------------------------------------------------------------------+
double FiboTargetAt(const int dir, const double entry, const double atr,
                    const bool use_fibo)
  {
   if(!use_fibo) return entry + dir * TP_ATR_Multiplier * atr;
   double rng = Fibo_ATR_Multiplier * atr;
   double best = 0;
   double rr[5]; bool en[5];
   rr[0] = Fibo_Ratio1; rr[1] = Fibo_Ratio2; rr[2] = Fibo_Ratio3;
   rr[3] = Fibo_Ratio4; rr[4] = Fibo_Ratio5;
   en[0] = FiboTP_UseLevel1; en[1] = FiboTP_UseLevel2; en[2] = FiboTP_UseLevel3;
   en[3] = FiboTP_UseLevel4; en[4] = FiboTP_UseLevel5;
   for(int i = 0; i < 5; i++)
     {
      if(!en[i]) continue;
      double d = rr[i] * rng;
      if(d <= 0) continue;
      if(best == 0 || d < best) best = d;      // nearest enabled level
     }
   if(best == 0) best = TP_ATR_Multiplier * atr;
   return entry + dir * best;
  }

//--- Take profit price using the current Fibo TP setting
double FiboTarget(const int dir, const double entry, const double atr)
  { return FiboTargetAt(dir, entry, atr, T_fibotp); }

//--- Win rate needed to break even for a given stop and target.
//--- Example: stop 3 ATR, target 1.5 ATR -> 66.7% just to break even.
double BreakevenWinRate(const double risk, const double reward)
  {
   if(risk <= 0 || reward <= 0) return 0;
   return 100.0 * risk / (risk + reward);
  }
//+------------------------------------------------------------------+

//--- derived replay figures
double s_avgw = 0, s_avgl = 0, s_expR = 0, s_pf = 0, s_wr = 0;
int    s_cw_run = 0, s_cl_run = 0;
int    s_sig_n_gross = 0;      // signals generated, before the one-at-a-time rule
double s_grossR = 0;           // total R with NO cost charged, for the comparison row

//+------------------------------------------------------------------+
//| THE FLIP LIST                                                    |
//|                                                                  |
//| Every Supertrend flip in the measured window is resolved ONCE:    |
//| its check bitmask, and its outcome under both possible targets    |
//| (the nearest Fibonacci level, and the plain TP). Nothing stored   |
//| here depends on which filters are switched on, so a filter set    |
//| can afterwards be scored by scanning this list instead of         |
//| re-reading price. That is what makes filter toggling instant.     |
//|                                                                  |
//| Cost model, the part most panels get wrong: barriers go where the |
//| strategy puts them, and the round-trip cost (the bar's own        |
//| recorded spread plus slippage both ways) is charged AGAINST the   |
//| result. Shifting the entry by the spread and deriving the         |
//| barriers from the shifted entry moves the barriers with it, every |
//| trade scores exactly +/-1.00 R, and the cost never bites. The     |
//| tell is a best and worst trade both exactly 1.00.                 |
//|                                                                  |
//| When one bar straddles both barriers the STOP is assumed first.   |
//| The optimistic assumption is what turns a losing system into a    |
//| winning backtest.                                                 |
//+------------------------------------------------------------------+
struct FlipRec
  {
   int    bar;              // entry bar index (higher = older)
   int    dir;
   uint   mask;             // which checks agreed
   double atr, entry, cost, risk;
   double rew_f, rew_p;     // reward distance: fibo target / plain TP
   int    xi_f, xi_p;       // exit bar index for each
   int    out_f, out_p;     // +1 target, -1 stop
   double r_f, r_p;         // net R for each
   double g_f, g_p;         // gross R (no cost) for each
  };
FlipRec  g_fl[];
int      g_fl_n = 0;
datetime g_fl_stamp = 0;

//--- Follow one historical trade bar by bar until the stop or the target
//--- is hit (stop assumed first if both fall in one bar). Returns the
//--- exit bar, the outcome, and the result in R with and without costs.
void ResolveLeg(const int bar, const int dir, const double entry, const double risk,
                const double rew, const double cost, const double sl,
                int &xi, int &out, double &r, double &g)
  {
   double tp = entry + dir * rew;
   for(int j = bar - 1; j >= 0; j--)
     {
      bool hit_sl = (dir > 0) ? (A_r[j].low  <= sl) : (A_r[j].high >= sl);
      bool hit_tp = (dir > 0) ? (A_r[j].high >= tp) : (A_r[j].low  <= tp);
      if(hit_sl) { out = -1; g = -1.0;       r = -(risk + cost) / risk; xi = j; return; }
      if(hit_tp) { out =  1; g = rew / risk; r = (rew - cost) / risk;   xi = j; return; }
     }
   double mv = dir * (A_r[0].close - entry);
   g = mv / risk;
   r = (mv - cost) / risk;
   out = (r > 0) ? 1 : -1;
   xi = 0;
  }

//--- Build the list of every Supertrend flip in the replay window, with
//--- its check mask and its outcome under both target types.
void BuildFlips()
  {
   g_fl_n = 0;
   if(A_n < 500) return;

   datetime cut = TimeCurrent() - (datetime)SimulationMonths * 30 * 86400;
   int start = A_n - 2;
   for(int i = 0; i < A_n; i++)
      if(A_r[i].time < cut) { start = i; break; }
   int warm = Trend_EMA_Period + MathMax(VWAP_Period, MACD_Lookback)
              + ATR_Reference_Period + LookbackBarsSR + 30;
   if(start > A_n - warm) start = A_n - warm;
   if(start < 10) return;
   s_from = A_r[start].time;

   ArrayResize(g_fl, 8192);

   for(int i = start; i >= 1; i--)
     {
      int dir = FlipAt(i);
      if(dir == 0) continue;

      double atr = 0; bool valid = false;
      uint m = Checks(dir, i, atr, valid);
      if(!valid) continue;

      double entry = A_r[i].close;
      double risk  = SL_ATR_Multiplier * atr;
      if(risk <= 0) continue;
      double sl = entry - dir * risk;

      double rew_f = MathAbs(FiboTargetAt(dir, entry, atr, true)  - entry);
      double rew_p = MathAbs(FiboTargetAt(dir, entry, atr, false) - entry);
      if(rew_f <= 0 || rew_p <= 0) continue;

      double cost = (double)A_r[i].spread * g_point
                    + 2.0 * ReplaySlippagePoints * g_point;

      if(g_fl_n >= ArraySize(g_fl)) ArrayResize(g_fl, g_fl_n + 4096);
      g_fl[g_fl_n].bar   = i;
      g_fl[g_fl_n].dir   = dir;
      g_fl[g_fl_n].mask  = m;
      g_fl[g_fl_n].atr   = atr;
      g_fl[g_fl_n].entry = entry;
      g_fl[g_fl_n].cost  = cost;
      g_fl[g_fl_n].risk  = risk;
      g_fl[g_fl_n].rew_f = rew_f;
      g_fl[g_fl_n].rew_p = rew_p;
      ResolveLeg(i, dir, entry, risk, rew_f, cost, sl,
                 g_fl[g_fl_n].xi_f, g_fl[g_fl_n].out_f, g_fl[g_fl_n].r_f, g_fl[g_fl_n].g_f);
      ResolveLeg(i, dir, entry, risk, rew_p, cost, sl,
                 g_fl[g_fl_n].xi_p, g_fl[g_fl_n].out_p, g_fl[g_fl_n].r_p, g_fl[g_fl_n].g_p);
      g_fl_n++;
     }

   g_fl_stamp = (datetime)SeriesInfoInteger(_Symbol, _Period, SERIES_LASTBAR_DATE);
  }

//+------------------------------------------------------------------+
//| SCORING ONE FILTER SET                                           |
//+------------------------------------------------------------------+
struct ComboStat
  {
   int    n, w, l, cw, cl, tp, sl, fibo;
   double sumR, sumR2, gw, gl, best, worst, grossR, be_g, be_n, dd;
  };

//--- Reset a statistics record
void ZeroCombo(ComboStat &c)
  {
   c.n = 0; c.w = 0; c.l = 0; c.cw = 0; c.cl = 0;
   c.tp = 0; c.sl = 0; c.fibo = 0;
   c.sumR = 0; c.sumR2 = 0; c.gw = 0; c.gl = 0;
   c.best = 0; c.worst = 0; c.grossR = 0; c.be_g = 0; c.be_n = 0; c.dd = 0;
  }

//--- from..to are indices into g_fl. record=true also fills the chart signals
//--- and the equity curve, so it is used only for the live display pass.
void EvalCombo(const uint req, const bool fibo, const bool minbars, const bool useprob,
               const int from, const int to, ComboStat &c, const bool record)
  {
   ZeroCombo(c);
   if(record) { g_sig_n = 0; s_eq_n = 0; s_sig_n_gross = 0; }

   int busy = 2147483647;      // exit bar of the open trade; entry must be newer
   int last_bar = 2147483647;
   int last_dir = 0;
   int cwr = 0, clr = 0, stride = 1, seen = 0;
   double eq = 0, peak = 0;

   for(int k = from; k < to && k < g_fl_n; k++)
     {
      if((g_fl[k].mask & req) != req) continue;
      if(useprob && (double)PopCount(g_fl[k].mask) / NCHECK < Probability_Threshold) continue;
      if(record) s_sig_n_gross++;

      if(g_fl[k].bar >= busy) continue;
      if(minbars && (last_bar - g_fl[k].bar) < MinBarsBetweenSignals) continue;
      if(!AllowReentrySameDirection && g_fl[k].dir == last_dir) continue;

      last_bar = g_fl[k].bar;
      last_dir = g_fl[k].dir;

      double r   = fibo ? g_fl[k].r_f   : g_fl[k].r_p;
      double g   = fibo ? g_fl[k].g_f   : g_fl[k].g_p;
      int    out = fibo ? g_fl[k].out_f : g_fl[k].out_p;
      int    xi  = fibo ? g_fl[k].xi_f  : g_fl[k].xi_p;
      double rew = fibo ? g_fl[k].rew_f : g_fl[k].rew_p;
      busy = xi;

      c.n++;
      c.sumR   += r;
      c.sumR2  += r * r;
      c.grossR += g;
      c.be_g   += 100.0 * g_fl[k].risk / (g_fl[k].risk + rew);
      c.be_n   += 100.0 * (g_fl[k].risk + g_fl[k].cost) / (g_fl[k].risk + rew);

      if(r > 0)
        {
         c.w++; c.gw += r; cwr++; clr = 0;
         if(cwr > c.cw) c.cw = cwr;
         if(r > c.best) c.best = r;
        }
      else
        {
         c.l++; c.gl += -r; clr++; cwr = 0;
         if(clr > c.cl) c.cl = clr;
         if(r < c.worst) c.worst = r;
        }
      if(out > 0) { if(fibo) c.fibo++; else c.tp++; } else c.sl++;

      eq += r;
      if(eq > peak) peak = eq;
      if(peak - eq > c.dd) c.dd = peak - eq;

      if(record)
        {
         seen++;
         if(seen % stride == 0)
           {
            if(s_eq_n >= 600)
              { for(int q = 0; q < 300; q++) s_eq[q] = s_eq[q * 2];
                s_eq_n = 300; stride *= 2; }
            s_eq[s_eq_n] = eq; s_eq_n++;
           }
         if(g_sig_n < MAXSIG)
           {
            double tpx = g_fl[k].entry + g_fl[k].dir * rew;
            double slx = g_fl[k].entry - g_fl[k].dir * g_fl[k].risk;
            g_sig[g_sig_n].time    = A_r[g_fl[k].bar].time;
            g_sig[g_sig_n].xtime   = A_r[xi].time;
            g_sig[g_sig_n].price   = g_fl[k].entry;
            g_sig[g_sig_n].xprice  = (xi == 0) ? A_r[0].close : ((out > 0) ? tpx : slx);
            g_sig[g_sig_n].sl      = slx;
            g_sig[g_sig_n].tp      = tpx;
            g_sig[g_sig_n].dir     = g_fl[k].dir;
            g_sig[g_sig_n].outcome = out;
            g_sig[g_sig_n].r       = r;
            g_sig[g_sig_n].prob    = (double)PopCount(g_fl[k].mask) / NCHECK;
            g_sig[g_sig_n].why     = "";
            g_sig_n++;
           }
        }
     }

   if(c.n > 0) { c.be_g /= c.n; c.be_n /= c.n; }
   if(record && s_eq_n < 600) { s_eq[s_eq_n] = eq; s_eq_n++; }
  }

//+------------------------------------------------------------------+
//| the display pass: current buttons, whole window                   |
//+------------------------------------------------------------------+
void RunReplay()
  {
   datetime now_bar = (datetime)SeriesInfoInteger(_Symbol, _Period, SERIES_LASTBAR_DATE);
   if(g_fl_n == 0 || g_fl_stamp != now_bar) BuildFlips();

   ComboStat c;
   EvalCombo(ReqMask(), T_fibotp, T_minbars, T_prob, 0, g_fl_n, c, true);

   s_n = c.n; s_w = c.w; s_l = c.l;
   s_sumR = c.sumR; s_gw = c.gw; s_gl = c.gl;
   s_best = c.best; s_worst = c.worst;
   s_cw = c.cw; s_cl = c.cl; s_dd = c.dd;
   s_tp = c.tp; s_sl = c.sl; s_fibo = c.fibo;
   s_grossR = c.grossR;
   s_be_wr = c.be_g; s_be_net = c.be_n;
   s_wr   = (s_n > 0) ? 100.0 * s_w / s_n : 0;
   s_expR = (s_n > 0) ? s_sumR / s_n : 0;
   s_pf   = (s_gl > 0) ? s_gw / s_gl : 0;
   s_avgw = (s_w > 0) ? s_gw / s_w : 0;
   s_avgl = (s_l > 0) ? s_gl / s_l : 0;
  }


//+------------------------------------------------------------------+
//| LIVE RECORD                                                      |
//|                                                                  |
//| Grouped by position id so the opening deal's commission is        |
//| counted against the position that incurred it. Summing deal       |
//| profit alone drops entry commission and flatters the net.         |
//+------------------------------------------------------------------+
void ZeroRec(LiveRec &x)
  {
   x.n = 0; x.win = 0; x.loss = 0; x.net = 0;
   x.best = 0; x.worst = 0; x.gw = 0; x.gl = 0;
   x.open_n = 0; x.open_pl = 0;
  }

//--- Read this EA's real closed trades from the account history and
//--- build the "today" and "all" figures shown on the panel.
void ComputeLive()
  {
   ZeroRec(L_today); ZeroRec(L_all);

   datetime now = TimeCurrent();
   MqlDateTime dt; TimeToStruct(now, dt);
   dt.hour = 0; dt.min = 0; dt.sec = 0;
   datetime day0 = StructToTime(dt);

   if(!HistorySelect(now - (datetime)MathMax(1, LiveHistoryDays) * 86400, now + 3600)) return;

   int total = HistoryDealsTotal();
   ulong ids[];
   double net[];
   datetime when[];      // last deal: when the position closed
   datetime began[];     // first deal: when the position was opened
   int cnt = 0;
   ArrayResize(ids, 512); ArrayResize(net, 512);
   ArrayResize(when, 512); ArrayResize(began, 512);

   for(int k = 0; k < total; k++)
     {
      ulong tk = HistoryDealGetTicket(k);
      if(tk == 0) continue;
      if(HistoryDealGetString(tk, DEAL_SYMBOL) != _Symbol) continue;
      if((long)HistoryDealGetInteger(tk, DEAL_MAGIC) != MagicNumber) continue;
      long et = HistoryDealGetInteger(tk, DEAL_ENTRY);
      if(et != DEAL_ENTRY_IN && et != DEAL_ENTRY_OUT && et != DEAL_ENTRY_OUT_BY) continue;

      ulong pid = (ulong)HistoryDealGetInteger(tk, DEAL_POSITION_ID);
      double p = HistoryDealGetDouble(tk, DEAL_PROFIT)
                 + HistoryDealGetDouble(tk, DEAL_SWAP)
                 + HistoryDealGetDouble(tk, DEAL_COMMISSION);
      datetime t = (datetime)HistoryDealGetInteger(tk, DEAL_TIME);

      int at = -1;
      for(int q = 0; q < cnt; q++) if(ids[q] == pid) { at = q; break; }
      if(at < 0)
        {
         if(cnt >= ArraySize(ids))
           {
            ArrayResize(ids, cnt + 256);   ArrayResize(net, cnt + 256);
            ArrayResize(when, cnt + 256);  ArrayResize(began, cnt + 256);
           }
         at = cnt; cnt++;
         ids[at] = pid; net[at] = 0; when[at] = 0; began[at] = t;
        }
      net[at] += p;
      if(t > when[at]) when[at] = t;
      if(t < began[at]) began[at] = t;
     }

   // a position is only counted once it is actually closed
   for(int q = 0; q < cnt; q++)
     {
      bool still_open = false;
      for(int pi = PositionsTotal() - 1; pi >= 0; pi--)
         if(pos.SelectByIndex(pi) && pos.Identifier() == (long)ids[q]) { still_open = true; break; }
      if(still_open) continue;

      L_all.n++;
      L_all.net += net[q];
      if(net[q] >= 0) { L_all.win++;  L_all.gw += net[q]; if(net[q] > L_all.best)  L_all.best = net[q]; }
      else            { L_all.loss++; L_all.gl += -net[q]; if(net[q] < L_all.worst) L_all.worst = net[q]; }

      // bucketed by when the trade was OPENED, which is what "today's
      // trades" means to anyone looking at the panel. Bucketing by close
      // time files a trade opened last night under today.
      if(began[q] >= day0)
        {
         L_today.n++;
         L_today.net += net[q];
         if(net[q] >= 0) { L_today.win++;  L_today.gw += net[q]; if(net[q] > L_today.best)  L_today.best = net[q]; }
         else            { L_today.loss++; L_today.gl += -net[q]; if(net[q] < L_today.worst) L_today.worst = net[q]; }
        }
     }

   for(int pi = PositionsTotal() - 1; pi >= 0; pi--)
     {
      if(!pos.SelectByIndex(pi)) continue;
      if(pos.Symbol() != _Symbol || pos.Magic() != MagicNumber) continue;
      double fl = pos.Commission() + pos.Swap() + pos.Profit();
      L_all.open_n++;
      L_all.open_pl += fl;
      if(pos.Time() >= day0) { L_today.open_n++; L_today.open_pl += fl; }
     }
   L_calc = TimeCurrent();
  }

//+------------------------------------------------------------------+
//| POSITION SIZING                                                  |
//|                                                                  |
//| Lots come from the stop distance, not from a fixed number. The    |
//| stop is SL_ATR_Multiplier x ATR, so the lot size falls as         |
//| volatility rises and the dollar risk per trade stays put. The     |
//| cap exists because ATR on a quiet night can compute a lot size    |
//| no prop firm would allow through.                                 |
//+------------------------------------------------------------------+
double CalcLots(const double risk_px)
  {
   // FixedLots > 0 overrides the percentage model outright
   if(FixedLots > 0.0) return NormLots(FixedLots);
   if(RiskPercent <= 0.0) return NormLots(g_lot_min);
   if(risk_px <= 0 || g_val_per_point <= 0) return NormLots(g_lot_min);

   double bal  = AccountInfoDouble(ACCOUNT_BALANCE);
   double cash = bal * RiskPercent / 100.0;
   double pts  = risk_px / g_point;
   double per  = pts * g_val_per_point;              // loss per 1.00 lot
   if(per <= 0) return NormLots(g_lot_min);
   return NormLots(cash / per);
  }

//--- Number of open positions belonging to this EA on this symbol
int OpenCount()
  {
   int n = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
      if(pos.SelectByIndex(i) && pos.Symbol() == _Symbol && pos.Magic() == MagicNumber) n++;
   return n;
  }

//+------------------------------------------------------------------+
//| Daily loss guard. Equity measured against the figure at the first |
//| tick of the day, so an open drawdown counts too.                  |
//+------------------------------------------------------------------+
void DailyGuard()
  {
   MqlDateTime dt; TimeToStruct(TimeCurrent(), dt);
   dt.hour = 0; dt.min = 0; dt.sec = 0;
   datetime d0 = StructToTime(dt);
   if(d0 != g_day)
     {
      g_day = d0;
      g_day_eq = AccountInfoDouble(ACCOUNT_EQUITY);
      g_halt = false;
     }
   if(MaxDailyLossPct <= 0 || g_day_eq <= 0) return;
   double eq = AccountInfoDouble(ACCOUNT_EQUITY);
   if((g_day_eq - eq) / g_day_eq * 100.0 >= MaxDailyLossPct) g_halt = true;
  }

//+------------------------------------------------------------------+
//| Early close on reversal                                          |
//+------------------------------------------------------------------+
void EarlyClose(const int flip)
  {
   if(!EnableEarlyCloseOnReversal || flip == 0) return;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      if(!pos.SelectByIndex(i)) continue;
      if(pos.Symbol() != _Symbol || pos.Magic() != MagicNumber) continue;
      int pd = (pos.PositionType() == POSITION_TYPE_BUY) ? 1 : -1;
      bool go = false;
      if(CloseOnOppositeSignal && flip == -pd) go = true;
      if(CloseOnSameDirectionReversal && flip == pd) go = true;
      if(!go) continue;
      trade.PositionClose(pos.Ticket());
      if(EnableAlerts)
        {
         string m = StringFormat("%s %s: early close on reversal", TradeComment, _Symbol);
         if(PopupAlerts) Alert(m);
         if(PushAlerts)  SendNotification(m);
        }
     }
  }

//+------------------------------------------------------------------+
//| ENTRY                                                            |
//|                                                                  |
//| The spread gate is a fraction of the trade's OWN risk, not an     |
//| absolute point count. A cap of "60 points" means 60 cents on gold |
//| and six cents on bitcoin: the same number is a loose gate on one  |
//| symbol and a total block on the other. As a share of risk it      |
//| means the same thing everywhere.                                  |
//+------------------------------------------------------------------+
void TryTrade(const int dir, const double atr, const double prob)
  {
   g_block = "";
   if(!EnableTrading)        { g_block = "trading off"; return; }
   if(g_halt)                { g_block = "daily loss cap"; return; }
   if(!InTime())             { g_block = "outside session"; return; }
   if(OpenCount() >= MaxPositions) { g_block = "max positions"; return; }
   if(dir == 0 || atr <= 0)  return;

   double risk_px = SL_ATR_Multiplier * atr;
   if(risk_px <= 0)          { g_block = "no risk distance"; return; }

   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double spr_px = ask - bid;
   double spr_pts = spr_px / g_point;
   g_spread_pts = spr_pts;
   g_spread_frac = (risk_px > 0) ? 100.0 * spr_px / risk_px : 0;

   if(MaxSpreadFracOfRisk > 0.0 && spr_px > MaxSpreadFracOfRisk * risk_px)
     {
      g_block = StringFormat("spread %.0f pts = %.1f%% of risk (cap %.0f%%)",
                             spr_pts, g_spread_frac, 100.0 * MaxSpreadFracOfRisk);
      return;
     }

   double entry = (dir > 0) ? ask : bid;
   double sl = entry - dir * risk_px;
   double tp = FiboTarget(dir, entry, atr);

   // broker minimum distances
   long stops = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL);
   long frz   = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_FREEZE_LEVEL);
   double mind = (double)MathMax(stops, frz) * g_point;
   if(mind > 0)
     {
      if(MathAbs(entry - sl) < mind) sl = entry - dir * mind * 1.05;
      if(MathAbs(tp - entry) < mind) tp = entry + dir * mind * 1.05;
     }

   double lots = CalcLots(MathAbs(entry - sl));
   if(lots <= 0) { g_block = "lot size 0"; return; }

   double free = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
   double need = 0;
   if(OrderCalcMargin(dir > 0 ? ORDER_TYPE_BUY : ORDER_TYPE_SELL,
                      _Symbol, lots, entry, need) && need > free * 0.9)
     { g_block = "not enough margin"; return; }

   trade.SetExpertMagicNumber(MagicNumber);
   trade.SetDeviationInPoints((ulong)MathMax(SlippagePoints, (int)(spr_pts * 2)));

   sl = NormalizeDouble(sl, g_digits);
   tp = NormalizeDouble(tp, g_digits);

   bool ok = (dir > 0) ? trade.Buy(lots, _Symbol, 0.0, sl, tp, TradeComment)
                       : trade.Sell(lots, _Symbol, 0.0, sl, tp, TradeComment);
   if(!ok)
     {
      g_block = StringFormat("order failed %d", trade.ResultRetcode());
      return;
     }

   g_last_dir = dir;
   g_last_sig_bar = (int)Bars(_Symbol, _Period);
   L_calc = 0;

   if(EnableAlerts)
     {
      double rr = MathAbs(tp - entry) / MathAbs(entry - sl);
      string m = StringFormat("%s %s %s %.2f lots  prob %.0f%%  %.2f:1  breakeven %.1f%%",
                              TradeComment, _Symbol, dir > 0 ? "BUY" : "SELL", lots,
                              prob * 100.0, rr,
                              BreakevenWinRate(MathAbs(entry - sl), MathAbs(tp - entry)));
      if(PopupAlerts) Alert(m);
      if(PushAlerts)  SendNotification(m);
     }
  }

//+------------------------------------------------------------------+
//| CHART DRAWING                                                    |
//|                                                                  |
//| Everything drawn here comes out of the replay above, so the       |
//| arrows on the chart and the numbers on the panel are the same     |
//| trades. An arrow set drawn by one rule and a win rate computed    |
//| by another is how a chart ends up disagreeing with its own panel. |
//+------------------------------------------------------------------+
void Clean()
  {
   ObjectsDeleteAll(0, PFX);
  }

//--- Create or move a trend-line segment (SL/TP lines, trade connections)
void Seg(const string nm, const datetime t1, const double p1,
         const datetime t2, const double p2, const color c,
         const int w, const ENUM_LINE_STYLE st)
  {
   if(ObjectFind(0, nm) < 0) ObjectCreate(0, nm, OBJ_TREND, 0, t1, p1, t2, p2);
   else { ObjectMove(0, nm, 0, t1, p1); ObjectMove(0, nm, 1, t2, p2); }
   ObjectSetInteger(0, nm, OBJPROP_COLOR, c);
   ObjectSetInteger(0, nm, OBJPROP_WIDTH, w);
   ObjectSetInteger(0, nm, OBJPROP_STYLE, st);
   ObjectSetInteger(0, nm, OBJPROP_RAY_RIGHT, false);
   ObjectSetInteger(0, nm, OBJPROP_RAY_LEFT, false);
   ObjectSetInteger(0, nm, OBJPROP_BACK, true);
   ObjectSetInteger(0, nm, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, nm, OBJPROP_HIDDEN, true);
  }

//--- Create or move a signal arrow
void Arrow(const string nm, const datetime t, const double p,
           const int code, const color c, const int sz, const bool below)
  {
   if(ObjectFind(0, nm) < 0) ObjectCreate(0, nm, OBJ_ARROW, 0, t, p);
   else ObjectMove(0, nm, 0, t, p);
   ObjectSetInteger(0, nm, OBJPROP_ARROWCODE, code);
   ObjectSetInteger(0, nm, OBJPROP_COLOR, c);
   ObjectSetInteger(0, nm, OBJPROP_WIDTH, sz);
   ObjectSetInteger(0, nm, OBJPROP_ANCHOR, below ? ANCHOR_TOP : ANCHOR_BOTTOM);
   ObjectSetInteger(0, nm, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, nm, OBJPROP_HIDDEN, true);
  }

//--- Create or move a text label on the chart
void Txt(const string nm, const datetime t, const double p, const string s,
         const color c, const int sz, const bool below)
  {
   if(ObjectFind(0, nm) < 0) ObjectCreate(0, nm, OBJ_TEXT, 0, t, p);
   else ObjectMove(0, nm, 0, t, p);
   ObjectSetString(0, nm, OBJPROP_TEXT, s);
   ObjectSetString(0, nm, OBJPROP_FONT, "Arial Black");
   ObjectSetInteger(0, nm, OBJPROP_FONTSIZE, sz);
   ObjectSetInteger(0, nm, OBJPROP_COLOR, c);
   ObjectSetInteger(0, nm, OBJPROP_ANCHOR, below ? ANCHOR_UPPER : ANCHOR_LOWER);
   ObjectSetInteger(0, nm, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, nm, OBJPROP_HIDDEN, true);
  }

//--- Redraw everything on the price chart: Supertrend, signals,
//--- SL/TP levels and entry-to-exit lines from the replay.
void DrawChart()
  {
   ObjectsDeleteAll(0, PFX "ST_");
   ObjectsDeleteAll(0, PFX "SIG");

   // ---- Supertrend, one segment per bar, coloured by the side it is on
   if(Show_Supertrend_Lines && SupertrendDrawBars > 0)
     {
      int lim = MathMin(SupertrendDrawBars, A_n - 2);
      for(int i = lim; i >= 1; i--)
        {
         if(A_stl[i] <= 0 || A_stl[i - 1] <= 0) continue;
         if(A_st[i] == 0) continue;
         // a flip breaks the line rather than drawing a vertical jump
         if(A_st[i] != A_st[i - 1]) continue;
         Seg(PFX "ST_" + IntegerToString(i), A_r[i].time, A_stl[i],
             A_r[i - 1].time, A_stl[i - 1],
             (A_st[i] == 1) ? C_GOOD : C_BAD, 2, STYLE_SOLID);
        }
     }

   // ---- signals from the replay
   datetime label_cut = (Keep_Labels_Bars > 0 && Keep_Labels_Bars < A_n)
                        ? A_r[Keep_Labels_Bars].time : 0;
   datetime sltp_cut  = (LimitSLTPDisplay && MaxSLTPDisplayBars > 0
                         && MaxSLTPDisplayBars < A_n)
                        ? A_r[MaxSLTPDisplayBars].time : 0;

   for(int k = 0; k < g_sig_n; k++)
     {
      string id = PFX "SIG" + IntegerToString(k);
      bool up = (g_sig[k].dir > 0);
      color ac = up ? BuyColor : SellColor;

      Arrow(id + "_A", g_sig[k].time, g_sig[k].price,
            up ? 233 : 234, ac, MathMax(1, SignalArrowSize), !up);

      if(Show_Text_Labels && g_sig[k].time >= label_cut)
        {
         // strength is the share of enabled filters that agreed, and the
         // breakeven figure beside it is what that trade's geometry needs
         string s = StringFormat("%s %.0f%%  be %.0f%%",
                                 up ? "BUY" : "SELL",
                                 g_sig[k].prob * 100.0,
                                 BreakevenWinRate(MathAbs(g_sig[k].price - g_sig[k].sl),
                                                  MathAbs(g_sig[k].tp - g_sig[k].price)));
         double off = (g_atr > 0 ? g_atr : (A_r[0].high - A_r[0].low)) * 0.6;
         Txt(id + "_T", g_sig[k].time, g_sig[k].price + (up ? -off : off),
             s, ac, MathMax(7, S(8) + TextBoost), !up);
        }

      if(g_sig[k].time >= sltp_cut)
        {
         if(Show_SL)
            Seg(id + "_SL", g_sig[k].time, g_sig[k].sl, g_sig[k].xtime, g_sig[k].sl,
                C_BAD, 1, STYLE_DOT);
         if(Show_TP)
            Seg(id + "_TP", g_sig[k].time, g_sig[k].tp, g_sig[k].xtime, g_sig[k].tp,
                C_TEAL, 1, STYLE_DOT);
        }

      if(EnableProfitLossDrawing)
        {
         color lc = (g_sig[k].outcome > 0) ? ProfitLineColor : LossLineColor;
         Seg(id + "_PL", g_sig[k].time, g_sig[k].price,
             g_sig[k].xtime, g_sig[k].xprice, lc,
             MathMax(1, ConnectionLineWidth), ConnectionLineStyle);
         if(Show_Text_Labels && g_sig[k].time >= label_cut)
            Txt(id + "_R", g_sig[k].xtime, g_sig[k].xprice,
                StringFormat("%+.2fR", g_sig[k].r), lc,
                MathMax(7, S(7) + TextBoost), (g_sig[k].outcome <= 0));
        }
     }

   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| PANEL METRICS                                                    |
//|                                                                  |
//| Sized for reading, not for fitting. The panel runs in TWO        |
//| columns so the type can be large without the panel growing       |
//| taller than the chart window.                                    |
//+------------------------------------------------------------------+
int  g_rh = 20, g_ct = 24;   // set by Layout(); shrink before anything is dropped
int RH()     { return g_rh; }                                 // data row
int CT()     { return g_ct; }                                 // card title strip
int RH_BASE() { return MathMax(19, S(20) + TextBoost * 2); }
int CT_BASE() { return MathMax(23, S(24) + TextBoost * 2); }
int FB()     { return MathMax(9, g_rh - 9); }                 // body font, tied to the row
int HERO()   { return MathMax(60, S(64) + TextBoost * 3); }   // headline block
int  g_cv_h   = 0;         // height the canvas was actually created at
int  g_graphh = 42;        // set by Layout() to whatever the chart has room for
bool g_graph  = true;
int GRAPHH() { return g_graphh; }
int COLW()   { return MathMax(400, S(400) + TextBoost * 8); }
//--- Total panel width (two columns plus margins)
int PW()     { return COLW() * 2 + S(24); }

// LEFT  : measured history (6), win/loss anatomy (6), how trades ended (3)
// RIGHT : live signal (6), this account (7), equity graph
int ColLeftH()
  {
   return 2 * (CT() + 6 * RH() + S(12)) + (CT() + 3 * RH() + S(12));
  }
//--- Height of the right-hand panel column
int ColRightH()
  {
   int h = (CT() + 6 * RH() + S(12)) + (CT() + 7 * RH() + S(12));
   if(g_graph) h += CT() + GRAPHH() + S(12);
   return h;
  }
//+------------------------------------------------------------------+
//| Fit the panel to the chart rather than hoping it lands. The equity |
//| graph is the first thing to shrink and the first thing to go,      |
//| because it is the only card whose absence costs no information.    |
//+------------------------------------------------------------------+
int AvailH()
  {
   int a = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS) - Panel_Y - S(6);
   return (a > 240) ? a : 240;
  }

//--- Choose row heights and whether the equity graph fits, so the
//--- whole panel stays inside the visible chart.
void Layout()
  {
   int avail = AvailH();
   g_graph  = true;
   g_rh     = RH_BASE();
   g_ct     = CT_BASE();
   g_graphh = MathMax(42, S(46) + TextBoost * 2);

   // give back space in the order that costs the least: a little off the
   // graph, then tighter rows (the body font follows the row height down,
   // with a floor), and only then the graph card itself.
   while(PanelH() > avail && g_graphh > 34) g_graphh -= 4;
   while(PanelH() > avail && g_rh > 17) { g_rh--; g_ct--; }
   while(PanelH() > avail && g_graphh > 26) g_graphh -= 4;
   if(PanelH() > avail) g_graph = false;
  }

//--- Total panel height for the current layout
int PanelH()
  {
   int h = S(36);                                   // header strip
   h += HERO() + S(10);                             // headline figures
   h += MathMax(ColLeftH(), ColRightH());           // the two columns
   h += RH() + S(4);                                // footer line
   return h;
  }

//+------------------------------------------------------------------+
//| CONTROL PANEL                                                    |
//|                                                                  |
//| Each filter is a button. Clicking one re-runs the whole replay,   |
//| so the panel's numbers always describe the filter set that is     |
//| actually switched on. That is the point of having it: you can see |
//| what each filter does to the measured result instead of trusting  |
//| a claim about it.                                                 |
//+------------------------------------------------------------------+
#define NBTN 18
string BtnLabel(const int i)
  {
   switch(i)
     {
      case 0:  return "Supertrend";
      case 1:  return "RSI";
      case 2:  return "ADX";
      case 3:  return "DI";
      case 4:  return "MACD";
      case 5:  return "Bollinger";
      case 6:  return "EMA trend";
      case 7:  return "EMA 50/200";
      case 8:  return "EMA slope";
      case 9:  return "EMA zone";
      case 10: return "VWAP";
      case 11: return "Min bars";
      case 12: return "Probability";
      case 13: return "Fibo TP";
      case 14: return "S/R";
      case 15: return "Distance";
      case 16: return "ATR band";
      case 17: return "Time filter";
     }
   return "";
  }

//--- Current on/off state of filter button i
bool BtnState(const int i)
  {
   switch(i)
     {
      case 0:  return T_super;   case 1:  return T_rsi;
      case 2:  return T_adx;     case 3:  return T_di;
      case 4:  return T_macd;    case 5:  return T_bb;
      case 6:  return T_emat;    case 7:  return T_emafs;
      case 8:  return T_slope;   case 9:  return T_zone;
      case 10: return T_vwap;    case 11: return T_minbars;
      case 12: return T_prob;    case 13: return T_fibotp;
      case 14: return T_sr;      case 15: return T_dist;
      case 16: return T_atr;     case 17: return T_time;
     }
   return false;
  }

//--- Toggle the filter behind button i
void BtnFlip(const int i)
  {
   switch(i)
     {
      case 0:  T_super   = !T_super;   break;
      case 1:  T_rsi     = !T_rsi;     break;
      case 2:  T_adx     = !T_adx;     break;
      case 3:  T_di      = !T_di;      break;
      case 4:  T_macd    = !T_macd;    break;
      case 5:  T_bb      = !T_bb;      break;
      case 6:  T_emat    = !T_emat;    break;
      case 7:  T_emafs   = !T_emafs;   break;
      case 8:  T_slope   = !T_slope;   break;
      case 9:  T_zone    = !T_zone;    break;
      case 10: T_vwap    = !T_vwap;    break;
      case 11: T_minbars = !T_minbars; break;
      case 12: T_prob    = !T_prob;    break;
      case 13: T_fibotp  = !T_fibotp;  break;
      case 14: T_sr      = !T_sr;      break;
      case 15: T_dist    = !T_dist;    break;
      case 16: T_atr     = !T_atr;     break;
      case 17: T_time    = !T_time;    break;
     }
  }

// wide enough for "off  EMA 50/200" at the panel font. Too narrow and the
// labels clip, which is what made the first build unreadable.
int BtnW() { return MathMax(186, S(186) + TextBoost * 8); }
int BtnH() { return MathMax(22, S(24) + TextBoost * 2); }

//--- Create or refresh the filter on/off buttons
void BuildButtons()
  {
   if(!EnableControlPanel) return;
   // placed BESIDE the panel, not under it. Stacking 18 buttons below a
   // 760-pixel panel puts the last ones off the bottom of the chart.
   int x = Panel_X + (ShowStatisticsPanel ? PW() + S(8) : 0);
   int y = Panel_Y;

   for(int i = 0; i < NBTN; i++)
     {
      string nm = PFX "BTN" + IntegerToString(i);
      if(ObjectFind(0, nm) < 0) ObjectCreate(0, nm, OBJ_BUTTON, 0, 0, 0);
      ObjectSetInteger(0, nm, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, nm, OBJPROP_XDISTANCE, x);
      ObjectSetInteger(0, nm, OBJPROP_YDISTANCE, y + i * (BtnH() + 3));
      ObjectSetInteger(0, nm, OBJPROP_XSIZE, BtnW());
      ObjectSetInteger(0, nm, OBJPROP_YSIZE, BtnH());
      ObjectSetString(0, nm, OBJPROP_TEXT,
                      (BtnState(i) ? "ON  " : "off  ") + BtnLabel(i));
      ObjectSetString(0, nm, OBJPROP_FONT, "Arial Black");
      ObjectSetInteger(0, nm, OBJPROP_FONTSIZE, F(10));
      ObjectSetInteger(0, nm, OBJPROP_COLOR, BtnState(i) ? C_BG : C_DIM);
      ObjectSetInteger(0, nm, OBJPROP_BGCOLOR, BtnState(i) ? C_ACC : C_PANEL);
      ObjectSetInteger(0, nm, OBJPROP_BORDER_COLOR, C_LINE);
      ObjectSetInteger(0, nm, OBJPROP_STATE, false);
      ObjectSetInteger(0, nm, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, nm, OBJPROP_HIDDEN, true);
     }
  }

//+------------------------------------------------------------------+
//| STATISTICS PANEL                                                 |
//|                                                                  |
//| The row that matters is WIN RATE against BREAKEVEN. A target      |
//| nearer than the stop buys a high win rate and nothing else: with  |
//| the supplied settings the stop is 3.0 ATR and the nearest enabled |
//| Fibonacci target is 0.5 x 3.0 = 1.5 ATR, so 66.7% of trades must  |
//| win just to break even before costs. Measured on five years of    |
//| M5 gold the strategy won 66.6%. That is the breakeven line, not   |
//| an edge, which is why the net figure below it is negative.        |
//|                                                                  |
//| GROSS and NET are both shown. Gross is what a panel that charges  |
//| nothing displays. The gap is the spread.                          |
//+------------------------------------------------------------------+
int p_y = 0;
int p_cx = 0, p_cw = 0;
int p_colx = 0, p_colw = 0;

//--- Start a new panel column at the given position
void BeginCol(const int x, const int w, const int y)
  { p_colx = x; p_colw = w; p_y = y; }

//--- Draw a panel card (box with a title bar) with room for some rows
void CardH(const string title, const int rows, const int extra)
  {
   int h = CT() + rows * RH() + extra + S(4);
   int x = p_colx, w = p_colw;
   cv.FillRectangle(x, p_y, x + w, p_y + h, A(C_PANEL));
   cv.Rectangle(x, p_y, x + w, p_y + h, A(C_LINE));
   cv.FillRectangle(x + 1, p_y + 1, x + w - 1, p_y + CT() - 2, A(C_LINE, 120));
   cv.FontSet("Arial Black", FB());
   cv.TextOut(x + S(10), p_y + (CT() - FB() - 6) / 2, title, A(C_ACC));
   p_cx = x; p_cw = w;
   p_y += CT();
  }

//--- Card with no extra space below the rows
void Card(const string title, const int rows) { CardH(title, rows, 0); }

//--- Move down past the card just drawn
void EndCard() { p_y += S(4) + S(8); }

//--- One "label ..... value" row inside a card
void Cell(const string k, const string v, const color vc)
  {
   cv.FontSet("Arial Black", FB());
   cv.TextOut(p_cx + S(11), p_y + 2, k, A(C_DIM));
   int w = cv.TextWidth(v);
   cv.TextOut(p_cx + p_cw - S(11) - w, p_y + 2, v, A(vc));
   p_y += RH();
  }

//--- the three figures that decide whether this system makes money,
//--- set large enough that nobody has to hunt for them
void HeroTile(const int x, const int w, const string lab,
              const string val, const string sub, const color vc)
  {
   int h = HERO();
   cv.FillRectangle(x, p_y, x + w, p_y + h, A(C_PANEL));
   cv.Rectangle(x, p_y, x + w, p_y + h, A(C_LINE));
   cv.FontSet("Arial Black", F(10));
   int lw = cv.TextWidth(lab);
   cv.TextOut(x + S(12), p_y + S(7), lab, A(C_DIM));
   cv.FontSet("Arial Black", F(23));
   cv.TextOut(x + S(12), p_y + S(23), val, A(vc));
   // the qualifier sits on the LABEL line, right-aligned. Put it under the
   // big number and it collides with it as soon as the number gets wide.
   if(sub != "")
     {
      cv.FontSet("Arial Black", F(9));
      int sw = cv.TextWidth(sub);
      if(lw + sw + S(30) <= w)
         cv.TextOut(x + w - S(12) - sw, p_y + S(8), sub, A(C_DIM));
     }
  }

//--- equity curve of the replay, in R
void Spark()
  {
   int w = p_cw - S(20), h = GRAPHH() - S(6);
   int x0 = p_cx + S(10), y0 = p_y + 2;
   cv.FillRectangle(x0, y0, x0 + w, y0 + h, A(C_BG));
   cv.Rectangle(x0, y0, x0 + w, y0 + h, A(C_LINE));
   if(s_eq_n < 2) { p_y += h + S(6); return; }

   double lo = s_eq[0], hi = s_eq[0];
   for(int i = 1; i < s_eq_n; i++)
     { if(s_eq[i] < lo) lo = s_eq[i]; if(s_eq[i] > hi) hi = s_eq[i]; }
   if(hi - lo < 1e-9) hi = lo + 1;

   // zero line, so a curve sitting below it is unmistakable
   if(lo < 0 && hi > 0)
     {
      int zy = y0 + h - (int)((0 - lo) / (hi - lo) * (h - 4)) - 2;
      cv.LineHorizontal(x0 + 1, x0 + w - 1, zy, A(C_LINE, 200));
     }
   for(int i = 1; i < s_eq_n; i++)
     {
      int xa = x0 + (int)((double)(i - 1) / (s_eq_n - 1) * (w - 2)) + 1;
      int xb = x0 + (int)((double)i / (s_eq_n - 1) * (w - 2)) + 1;
      int ya = y0 + h - (int)((s_eq[i - 1] - lo) / (hi - lo) * (h - 4)) - 2;
      int yb = y0 + h - (int)((s_eq[i] - lo) / (hi - lo) * (h - 4)) - 2;
      color lc = (s_eq[s_eq_n - 1] >= 0) ? C_GOOD : C_BAD;
      cv.LineAA(xa, ya, xb, yb, A(lc));
      cv.LineAA(xa, ya + 1, xb, yb + 1, A(lc));
     }
   // on a squeezed chart the graph gets short; two corner labels then
   // collide, so drop them rather than print one over the other
   if(h >= F(9) * 2 + 14)
     {
      cv.FontSet("Arial Black", F(9));
      cv.TextOut(x0 + 5, y0 + 3, StringFormat("%+.1f R", hi), A(C_DIM));
      cv.TextOut(x0 + 5, y0 + h - F(9) - 5, StringFormat("%+.1f R", lo), A(C_DIM));
     }
   p_y += h + S(6);
  }

//--- Draw the whole statistics panel on its canvas
void DrawPanel()
  {
   if(!ShowStatisticsPanel) return;
   cv.Erase(A(C_BG, 243));

   int W = PW();

   // ================= header =================
   cv.FillRectangle(0, 0, W - 1, S(34), A(C_PANEL));
   cv.Rectangle(0, 0, W - 1, S(34), A(C_LINE));
   cv.FontSet("Arial Black", F(15));
   cv.TextOut(S(11), S(6), "SUPERTREND SCALPER", A(C_TEXT));   // panel title, matches the CodeBase name
   cv.FontSet("Arial Black", F(11));
   string tf = StringSubstr(EnumToString((ENUM_TIMEFRAMES)_Period), 7);
   string hd = _Symbol + "   " + tf + "   " + IntegerToString(SimulationMonths) + "M SAMPLE";
   cv.TextOut(W - S(11) - cv.TextWidth(hd), S(11), hd, A(C_ACC));
   p_y = S(36);

   // ================= headline figures =================
   double edge = s_wr - s_be_net;
   int gap = S(8);
   int tw = (W - 2 * S(8) - 2 * gap) / 3;
   int tx = S(8);

   HeroTile(tx, tw, "WIN RATE",
            s_n > 0 ? StringFormat("%.1f%%", s_wr) : "--",
            s_n > 0 ? StringFormat("%+.1f pts", edge) : "",
            s_n > 0 ? (edge > 0 ? C_GOOD : C_BAD) : C_DIM);
   tx += tw + gap;
   HeroTile(tx, tw, "BREAKEVEN",
            s_be_net > 0 ? StringFormat("%.1f%%", s_be_net) : "--",
            "spread included",
            C_ACC);
   tx += tw + gap;
   HeroTile(tx, tw, "NET PER TRADE",
            s_n > 0 ? StringFormat("%+.4f R", s_expR) : "--",
            s_n > 0 ? StringFormat("PF %.3f", s_pf) : "",
            s_expR > 0 ? C_GOOD : C_BAD);
   p_y += HERO() + S(10);

   int coly = p_y;
   int lx = S(8);
   int rx = S(8) + COLW() + S(8);

   // ================= LEFT COLUMN: what the sample says =================
   BeginCol(lx, COLW(), coly);

   Card(StringFormat("MEASURED  last %d months", SimulationMonths), 6);
   Cell("Signals generated", IntegerToString(s_sig_n_gross), C_TEXT);
   Cell("Trades taken", IntegerToString(s_n), C_TEXT);
   Cell("Win rate", s_n > 0 ? StringFormat("%.1f%%  (%d W / %d L)", s_wr, s_w, s_l) : "-",
        C_TEXT);
   Cell("Breakeven: gross / with cost",
        s_be_wr > 0 ? StringFormat("%.1f%%  /  %.1f%%", s_be_wr, s_be_net) : "-", C_ACC);
   Cell("Profit factor, net of cost", s_pf > 0 ? StringFormat("%.3f", s_pf) : "-",
        s_pf > 1.0 ? C_GOOD : C_BAD);
   Cell("Total R  gross / net",
        s_n > 0 ? StringFormat("%+.1f  /  %+.1f", s_grossR, s_sumR) : "-",
        s_sumR > 0 ? C_GOOD : C_BAD);
   EndCard();

   Card("WIN / LOSS ANATOMY", 6);
   Cell("Average win", s_w > 0 ? StringFormat("%+.3f R", s_avgw) : "-", C_GOOD);
   Cell("Average loss", s_l > 0 ? StringFormat("-%.3f R", s_avgl) : "-", C_BAD);
   Cell("Best trade", s_n > 0 ? StringFormat("%+.3f R", s_best) : "-", C_GOOD);
   Cell("Worst trade", s_n > 0 ? StringFormat("%+.3f R", s_worst) : "-", C_BAD);
   Cell("Max consecutive wins", IntegerToString(s_cw), C_GOOD);
   Cell("Max consecutive losses", IntegerToString(s_cl), C_BAD);
   EndCard();

   Card("HOW TRADES ENDED", 3);
   int tot = MathMax(1, s_n);
   Cell("Fibonacci target hit",
        StringFormat("%d  (%.1f%%)", s_fibo, 100.0 * s_fibo / tot), C_TEAL);
   Cell("Plain TP hit",
        StringFormat("%d  (%.1f%%)", s_tp, 100.0 * s_tp / tot), C_GOOD);
   Cell("Stop hit",
        StringFormat("%d  (%.1f%%)", s_sl, 100.0 * s_sl / tot), C_BAD);
   EndCard();

   // ================= RIGHT COLUMN: what is happening now =================
   BeginCol(rx, COLW(), coly);

   Card("LIVE SIGNAL", 6);
   string ds = (g_st_dir > 0) ? "UP" : (g_st_dir < 0 ? "DOWN" : "-");
   Cell("Supertrend", ds, g_st_dir > 0 ? C_GOOD : (g_st_dir < 0 ? C_BAD : C_DIM));
   Cell("Supertrend line", g_st_line > 0 ? DoubleToString(g_st_line, g_digits) : "-", C_TEXT);
   Cell("ATR (" + IntegerToString(ATR_Period) + ")",
        g_atr > 0 ? DoubleToString(g_atr, g_digits) : "-", C_TEXT);
   Cell("Filter strength", g_prob > 0 ? StringFormat("%.0f%%", g_prob * 100.0) : "-",
        g_prob >= Probability_Threshold ? C_GOOD : C_DIM);
   Cell("Spread", StringFormat("%.0f pts = %.1f%% of risk", g_spread_pts, g_spread_frac),
        (MaxSpreadFracOfRisk > 0 && g_spread_frac > 100.0 * MaxSpreadFracOfRisk)
          ? C_BAD : C_GOOD);
   Cell("Status", g_block == "" ? (EnableTrading ? "armed" : "trading off") : g_block,
        g_block == "" ? C_GOOD : C_ACC);
   EndCard();

   // Trades this EA actually opened on this account, under this magic number,
   // grouped by position id and bucketed by the time the trade was OPENED.
   Card("TRADES THIS EA HAS OPENED", 7);
   string cur = AccountInfoString(ACCOUNT_CURRENCY);
   double twr = (L_today.n > 0) ? 100.0 * L_today.win / L_today.n : 0;
   double awr = (L_all.n   > 0) ? 100.0 * L_all.win   / L_all.n   : 0;

   Cell("Opened today",
        StringFormat("%d closed  +  %d open", L_today.n, L_today.open_n),
        (L_today.n + L_today.open_n) > 0 ? C_TEXT : C_DIM);
   Cell("Today  won / lost",
        L_today.n > 0 ? StringFormat("%d W / %d L   (%.0f%%)", L_today.win, L_today.loss, twr)
                      : "none closed yet",
        L_today.n > 0 ? (twr >= 50.0 ? C_GOOD : C_BAD) : C_DIM);
   Cell("Today net", StringFormat("%+.2f %s", L_today.net, cur),
        L_today.net > 0 ? C_GOOD : (L_today.net < 0 ? C_BAD : C_DIM));
   Cell(StringFormat("Opened, last %d days", LiveHistoryDays),
        IntegerToString(L_all.n), L_all.n > 0 ? C_TEXT : C_DIM);
   Cell("Won / lost",
        L_all.n > 0 ? StringFormat("%d W / %d L   (%.1f%%)", L_all.win, L_all.loss, awr)
                    : "no closed trades yet",
        L_all.n > 0 ? (awr >= 50.0 ? C_GOOD : C_BAD) : C_DIM);
   Cell("Period net", StringFormat("%+.2f %s", L_all.net, cur),
        L_all.net > 0 ? C_GOOD : (L_all.net < 0 ? C_BAD : C_DIM));
   Cell("Open right now",
        StringFormat("%d   (%+.2f %s)", L_all.open_n, L_all.open_pl, cur),
        L_all.open_n == 0 ? C_DIM : (L_all.open_pl >= 0 ? C_GOOD : C_BAD));
   EndCard();

   if(g_graph)
     {
      CardH("EQUITY OF THE MEASURED PERIOD, IN R", 0, GRAPHH());
      Spark();
      EndCard();
     }

   // ================= footer =================
   p_y = coly + MathMax(ColLeftH(), ColRightH());
   cv.FontSet("Arial Black", F(9));
   string f;
   color  fc;
   if(s_n > 0 && edge <= 0)
     { f = "Win rate sits ON the breakeven line: the target is nearer than the stop, so the percentage is geometry, not edge.";
       fc = C_BAD; }
   else
     { f = "Net figures charge the bar's own recorded spread plus slippage both ways.";
       fc = C_DIM; }
   cv.TextOut(S(11), p_y, f, A(fc));

   cv.Update();
  }

//+------------------------------------------------------------------+
//| recalculation: load, replay, draw. Run once per closed bar and on |
//| every control-panel click, so the numbers always describe the     |
//| filter set currently switched on.                                 |
//+------------------------------------------------------------------+
int BarsNeeded()
  {
   int ppd = (int)(86400 / PeriodSeconds());
   if(ppd < 1) ppd = 1;
   long need = (long)SimulationMonths * 31 * ppd
               + Trend_EMA_Period + MathMax(VWAP_Period, MACD_Lookback) + 800;
   long have = Bars(_Symbol, _Period);
   if(need > 400000) need = 400000;
   if(have > 0 && need > have) need = have;
   return (int)need;
  }

//--- Reload data, rerun the replay and redraw the chart
void Recalc()
  {
   if(!LoadAll(BarsNeeded())) return;
   RunReplay();
   DrawChart();
  }

//+------------------------------------------------------------------+
//| live readout, taken from the same arrays the replay uses          |
//+------------------------------------------------------------------+
void ReadLive(int &flip_out, double &atr_out, double &prob_out)
  {
   flip_out = 0; atr_out = 0; prob_out = 0;
   int li = ConfirmOnClosedBar ? 1 : 0;
   if(A_n <= li + 2) return;

   g_st_dir  = A_st[li];
   g_st_line = A_stl[li];
   g_atr     = A_atr[li];

   int dir = FlipAt(li);
   double prob = 0, atr = 0;
   string why = "";
   if(dir == 0) { g_live_dir = 0; g_prob = 0; return; }

   g_live_dir = dir;
   // stateful gates live here, as in the replay
   int bar_now = (int)Bars(_Symbol, _Period);
   if(T_minbars && (bar_now - g_last_sig_bar) < MinBarsBetweenSignals)
     { g_block = "min bars between signals"; return; }
   if(!AllowReentrySameDirection && dir == g_last_dir)
     { g_block = "no re-entry same direction"; return; }

   if(!Filters(dir, li, prob, atr, why))
     { g_prob = prob; g_block = "filtered: " + why; return; }

   g_prob = prob;
   flip_out = dir; atr_out = atr; prob_out = prob;
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   g_point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   g_digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   g_lot_min  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   g_lot_max  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   g_lot_step = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   double tv = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double ts = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   g_val_per_point = (ts > 0) ? tv * (g_point / ts) : tv;

   hATR  = iATR(_Symbol, _Period, ATR_Period);
   hRSI  = iRSI(_Symbol, _Period, RSI_Period, PRICE_CLOSE);
   hADX  = iADX(_Symbol, _Period, ADX_Period);
   hMACD = iMACD(_Symbol, _Period, MACD_Fast, MACD_Slow, MACD_Signal, PRICE_CLOSE);
   hBB   = iBands(_Symbol, _Period, BB_Period, 0, BB_Deviations, PRICE_CLOSE);
   hEMAf = iMA(_Symbol, _Period, Fast_EMA_Period, 0, MODE_EMA, PRICE_CLOSE);
   hEMAs = iMA(_Symbol, _Period, Slow_EMA_Period, 0, MODE_EMA, PRICE_CLOSE);
   hEMAt = iMA(_Symbol, _Period, Trend_EMA_Period, 0, MODE_EMA, PRICE_CLOSE);

   if(hATR == INVALID_HANDLE || hRSI == INVALID_HANDLE || hADX == INVALID_HANDLE ||
      hMACD == INVALID_HANDLE || hBB == INVALID_HANDLE || hEMAf == INVALID_HANDLE ||
      hEMAs == INVALID_HANDLE || hEMAt == INVALID_HANDLE)
     {
      Print("indicator handle failed");
      return INIT_FAILED;
     }

   // toggles start from the inputs, then the control panel owns them
   T_super   = UseSupertrendFilter;
   T_rsi     = EnableRSIFilter;
   T_adx     = EnableADXFilter;
   T_di      = EnableDIFilter;
   T_macd    = EnableMACDDivergenceFilter;
   T_bb      = Enable_BB_Filter;
   T_emat    = UseEMATrendFilter;
   T_emafs   = UseFastSlowEMAFilter;
   T_slope   = UseEMASlopeFilter;
   T_zone    = EnableEMAPriceZoneFilter;
   T_vwap    = UseVWAPFilter;
   T_minbars = EnableMinBarsBetweenSignals;
   T_prob    = Use_Probability_Threshold;
   T_fibotp  = EnableFiboTP;
   T_sr      = EnableSRFilter;
   T_dist    = EnableDistanceFilter;
   T_atr     = EnableATRFilter;
   T_time    = InpUseTimeFilter;

   trade.SetExpertMagicNumber(MagicNumber);
   trade.SetTypeFillingBySymbol(_Symbol);
   trade.SetAsyncMode(false);

   ZeroRec(L_today); ZeroRec(L_all);
   g_day_eq = AccountInfoDouble(ACCOUNT_EQUITY);

   if(ShowStatisticsPanel)
     {
      Layout();
      g_cv_h = PanelH();
      // created ONCE. Recreating a canvas on every tick leaks handles and
      // eventually takes the terminal down with it.
      if(!cv.CreateBitmapLabel(0, 0, PFX "CV", Panel_X, Panel_Y,
                               PW(), g_cv_h, COLOR_FORMAT_ARGB_NORMALIZE))
        { Print("canvas create failed"); }
      else
        {
         ObjectSetInteger(0, PFX "CV", OBJPROP_CORNER, CORNER_LEFT_UPPER);
         ObjectSetInteger(0, PFX "CV", OBJPROP_BACK, false);
         ObjectSetInteger(0, PFX "CV", OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, PFX "CV", OBJPROP_HIDDEN, true);
         g_panel = true;
        }
     }

   Recalc();
   ComputeLive();
   BuildButtons();
   if(g_panel) DrawPanel();

   EventSetTimer(2);
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   if(g_panel) cv.Destroy();
   Clean();
   if(hATR  != INVALID_HANDLE) IndicatorRelease(hATR);
   if(hRSI  != INVALID_HANDLE) IndicatorRelease(hRSI);
   if(hADX  != INVALID_HANDLE) IndicatorRelease(hADX);
   if(hMACD != INVALID_HANDLE) IndicatorRelease(hMACD);
   if(hBB   != INVALID_HANDLE) IndicatorRelease(hBB);
   if(hEMAf != INVALID_HANDLE) IndicatorRelease(hEMAf);
   if(hEMAs != INVALID_HANDLE) IndicatorRelease(hEMAs);
   if(hEMAt != INVALID_HANDLE) IndicatorRelease(hEMAt);
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
void OnTick()
  {
   DailyGuard();

   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   if(g_point > 0) g_spread_pts = (ask - bid) / g_point;

   datetime bt = (datetime)SeriesInfoInteger(_Symbol, _Period, SERIES_LASTBAR_DATE);
   bool new_bar = (bt != g_last_bar);
   if(!new_bar && ConfirmOnClosedBar) return;
   if(new_bar) g_last_bar = bt;

   if(new_bar) Recalc();

   g_block = "";
   int flip = 0; double atr = 0, prob = 0;
   ReadLive(flip, atr, prob);

   EarlyClose(FlipAt(ConfirmOnClosedBar ? 1 : 0));

   if(flip != 0 && bt != g_fire_bar)
     {
      g_fire_bar = bt;
      TryTrade(flip, atr, prob);
     }

   if(new_bar)
     {
      ComputeLive();
      if(g_panel) DrawPanel();
     }
  }

//+------------------------------------------------------------------+
void OnTimer()
  {
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   if(g_point > 0)
     {
      g_spread_pts = (ask - bid) / g_point;
      double risk_px = SL_ATR_Multiplier * g_atr;
      g_spread_frac = (risk_px > 0) ? 100.0 * (ask - bid) / risk_px : 0;
     }
   if(TimeCurrent() - L_calc > 10) ComputeLive();
   if(g_panel) DrawPanel();
  }

//+------------------------------------------------------------------+
void OnTradeTransaction(const MqlTradeTransaction &t,
                        const MqlTradeRequest &rq,
                        const MqlTradeResult &rs)
  {
   if(t.type == TRADE_TRANSACTION_DEAL_ADD) L_calc = 0;
  }

//+------------------------------------------------------------------+
void Refit()
  {
   if(!g_panel) return;
   Layout();
   int h = PanelH();
   if(h == g_cv_h) return;
   cv.Destroy();
   g_cv_h = h;
   if(cv.CreateBitmapLabel(0, 0, PFX "CV", Panel_X, Panel_Y,
                           PW(), g_cv_h, COLOR_FORMAT_ARGB_NORMALIZE))
     {
      ObjectSetInteger(0, PFX "CV", OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, PFX "CV", OBJPROP_BACK, false);
      ObjectSetInteger(0, PFX "CV", OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, PFX "CV", OBJPROP_HIDDEN, true);
     }
   else g_panel = false;
  }

//--- Chart events: refit the panel when the chart is resized, and
//--- react to filter button clicks by rescoring the replay
void OnChartEvent(const int id, const long &lp, const double &dp, const string &sp)
  {
   if(id == CHARTEVENT_CHART_CHANGE)
     {
      Refit();
      BuildButtons();
      if(g_panel) DrawPanel();
      return;
     }
   if(id != CHARTEVENT_OBJECT_CLICK) return;
   if(StringFind(sp, PFX "BTN") != 0) return;

   int i = (int)StringToInteger(StringSubstr(sp, StringLen(PFX "BTN")));
   if(i < 0 || i >= NBTN) return;

   BtnFlip(i);
   ObjectSetInteger(0, sp, OBJPROP_STATE, false);
   BuildButtons();

   // the whole measurement is redone with the new filter set, so the panel
   // never shows numbers from a configuration that is no longer active
   RunReplay();
   DrawChart();
   if(g_panel) DrawPanel();
   ChartRedraw(0);
  }
//+------------------------------------------------------------------+
//+------------------------------------------------------------------+
//|                                     Wolfe Wave Dashboard.mq5     |
//|                                                                  |
//|                Professional Trading Utility for MetaTrader 5     |
//|                            Copyright (c) 2026 Marian Beceanu     |
//|                        https://www.mql5.com/en/users/zorbacc     |
//|                              Email: marian.beceanu@gmail.com     |
//|                                                                  |
//+------------------------------------------------------------------+
#property copyright "Wolfe Wave Dashboard"
#property version   "1.30"
#property description "Wolfe Wave scanner - multi symbol / multi timeframe, closed-bar based"
#property indicator_separate_window
#property indicator_buffers 1
#property indicator_plots   1
#property indicator_type1   DRAW_NONE
#property indicator_minimum 0.0
#property indicator_maximum 1.0

//--------------------------- ENUMS -----------------------------------
enum ENUM_PERF_MODE
{
   PERF_NORMAL = 0,   // NORMAL
   PERF_ECO    = 1    // ECO (low resource usage)
};

enum ENUM_DETECT_RESULT
{
   DET_NODATA = -1,
   DET_NONE   = 0,
   DET_FOUND  = 1
};

//--------------------------- INPUTS ----------------------------------
input group "=== Dashboard Settings ==="
input string  InpSymbols        = "EURUSD,GBPUSD,USDCAD,USDJPY"; // Symbols (comma separated, up to 20)
input string  InpSymbolPrefix   = "";     // Symbol Prefix
input string  InpSymbolSuffix   = "";     // Symbol Suffix
input bool    InpEnableM1       = false;  // Enable M1
input bool    InpEnableM5       = true;   // Enable M5
input bool    InpEnableM15      = true;   // Enable M15
input bool    InpEnableM30      = true;   // Enable M30
input bool    InpEnableH1       = true;   // Enable H1
input bool    InpEnableH4       = true;   // Enable H4
input bool    InpEnableD1       = true;   // Enable D1
input bool    InpEnableW1       = true;   // Enable W1
input bool    InpEnableMN       = false;  // Enable MN1
input int     InpVisibleRows    = 20;     // Visible dashboard rows
input int     InpDashboardScale = 220;    // Dashboard Scale % (100=normal)
input int     InpFontSize       = 16;     // Dashboard Font Size

input group "=== Performance Settings ==="
input ENUM_PERF_MODE InpPerfMode = PERF_NORMAL; // Mode: NORMAL / ECO (low CPU, fewer wake-ups)
input int     InpScanSeconds     = 1;     // NORMAL: timer interval (seconds, min 1) - 1 = alert right at bar open
input int     InpMaxScansPerTick = 20;    // NORMAL: max real scans per timer tick (0 = all)
input int     InpEcoScanSeconds  = 30;    // ECO: timer interval (seconds)
input int     InpEcoMaxScans     = 10;    // ECO: max real scans per timer tick
input bool    InpVerboseLogging  = false; // Verbose logging (Experts log)

input group "=== Wolfe Wave Settings ==="
input int     InpPivotStrength   = 2;     // Pivot Strength (bars each side)
input int     InpP5Confirm       = 1;     // Arrow (P5) confirmation bars: 0 = alert/arrow on the just-closed candle (instant), 1..N = wait N bars (no repaint)
input int     InpMinPatternBars  = 15;    // Min Pattern Bars
input int     InpMaxPatternBars  = 200;   // Max Pattern Bars
input int     InpMaxHistoryBars  = 300;   // Max History Bars (upper cap, lower = faster)
input double  InpLineTolerance   = 0.35;  // Line Tolerance (fraction of pattern height) - higher = more signals
input double  InpConvergenceMin  = 0.05;  // Convergence Min - lower = more signals
input int     InpPatternLookback = 8;     // Pattern search depth (1 = newest pivots only, higher = more signals)
input bool    InpRequireP5Beyond3 = true; // Classic strict Wolfe: point 5 must go beyond point 3 (below for bullish, above for bearish)
input bool    InpHideAfterTarget = true;  // Remove pattern once price reaches the 1-4 target line
input bool    InpHideIfBroken    = true;  // Remove pattern if price broke beyond point 5 (pattern failed)

input group "=== Chart Display Settings ==="
input bool    InpShowArrows      = true;
input bool    InpShowLabels      = true;
input bool    InpShowTargetLine  = true;   // Show 1-4 target line (EPA)
input bool    InpShowTPLines     = true;   // Show TP1/TP2/TP3 Fibonacci lines (retracement of the 4-5 leg)
input double  InpTP1Fib          = 0.382;  // TP1 level (fraction of 4-5 leg)
input double  InpTP2Fib          = 0.618;  // TP2 level (fraction of 4-5 leg)
input double  InpTP3Fib          = 1.000;  // TP3 level (1.0 = back to point 4)
input color   InpTPColor         = clrYellow; // TP line color
input int     InpTPLineWidth     = 1;      // (not used since v1.30: lines are always 1px dotted)
input color   InpTPLabelColor    = clrBlue;   // TP label fill
input bool    InpShowSL          = true;   // Show SL line + label
input double  InpSLBuffer        = 0.10;   // SL distance beyond point 5 (fraction of 4-5 leg)
input color   InpSLColor         = clrMaroon; // SL line / label fill
input color   InpLabelBorder     = clrGold;   // Label border color
input int     InpLabelFontSize   = 16;     // TP/SL label font size
input int     InpLineBars        = 3;      // (not used since v1.29)
input color   InpBullColor       = clrLime;
input color   InpBearColor       = clrRed;
input color   InpFillColor       = clrYellow;
input color   InpLineColor       = clrBlack;
input color   InpTargetColor     = clrDodgerBlue;

input group "=== Alert Settings ==="
input string  InpAlertTitle      = "Wolfe Wave Dashboard";
input int     InpAlertMaxAge     = 5;      // Alert only if pattern age <= N closed bars (0 = any age)
input bool    InpPopupAlert      = true;
input bool    InpSoundAlert      = true;
input string  InpSoundFile       = "alert2.wav";
input bool    InpEmailAlert      = false;
input bool    InpPushAlert       = true;

//--------------------------- BUFFERS ----------------------------------
double DummyBuffer[];

//--------------------------- TYPES -------------------------------------
struct PivotPoint
{
   int      idx;
   datetime time;
   double   price;
   int      type; // 1 = high, -1 = low
};

struct WolfePattern
{
   string   symbol;
   ENUM_TIMEFRAMES tf;
   string   tfName;
   bool     bullish;
   bool     valid;
   double   p1,p2,p3,p4,p5;
   datetime t1,t2,t3,t4,t5;
   double   slope13, slope24;
   int      age;
   bool     alerted;
   datetime lastBarTime;   // bar-0 time seen at the last successful scan
   datetime nextBarTime;   // earliest server time at which a new bar can exist
   ulong    retryTick;     // do not touch this slot before this GetTickCount64() value
   int      fails;         // consecutive data failures
};

struct PendingOpen
{
   long          chartId;
   WolfePattern  p;
   ulong         startTick;
   int           stage;    // 0 = wait history, 1 = fit zoom, 2 = draw
   int           scale;
   int           shift1;
};

//--------------------------- GLOBALS -----------------------------------
string          g_symbols[];
ENUM_TIMEFRAMES g_timeframes[];
string          g_tfNames[];
WolfePattern    g_patterns[];
PendingOpen     g_pending[];
string          g_prefix = "";
string          g_suffix = "";

// Effective (clamped) settings
bool            g_eco = false;
int             g_pivotStrength = 2;
int             g_p5Right       = 0;
double          g_dashScale = 2.2;
int             g_fontSize = 16;
int             g_maxHistoryBars = 300;
int             g_barsNeeded = 300;
int             g_visibleRows = 20;
int             g_minPatternBars = 15;
int             g_maxPatternBars = 200;
int             g_maxScansPerTick = 20;
int             g_timerSec = 10;
int             g_retryDelaySec = 5;
int             g_alertMaxAge = 5;
int             g_lookback = 8;
int             g_lineBars = 3;
double          g_convMin = 0.05;
double          g_lineTol = 0.35;

// Scan scheduling
int             g_scanCursor   = 0;
bool            g_warmup       = true;
ulong           g_warmStart    = 0;
ulong           g_lastScanTick = 0;
ulong           g_lastOpenTick = 0;
ulong           g_lastRetryTick = 0;

// Layout (computed once)
int             g_colX[7], g_colW[7];
int             g_rowH = 30, g_rowStep = 34, g_headerY = 8, g_firstY = 48;

// Dashboard render cache
bool            g_headerDrawn      = false;
int             g_lastRenderedRows = 0;
int             g_sortedIdx[];
int             g_sortedTotal      = 0;
bool            g_dashDirty        = true;

// Cache last drawn text/color so we only touch objects when content really changes
string          g_lastText[][7];
color           g_lastBg[][7];
color           g_lastTxt[][7];

// Avg TTT persistent stats (in-memory totals + unsaved deltas)
string          g_statKey[];
double          g_statSum[];
int             g_statCount[];
double          g_dSum[];
int             g_dCnt[];
bool            g_statDirty = false;
const string    G_STAT_FILE = "WolfeWaveDashboard_TTT.csv";

bool            g_warnedDisconnected = false;
bool            g_symbolsPending    = false;
int             g_symbolRetryCount  = 0;
const int       G_MAX_SYMBOL_RETRIES = 15;
bool            g_anyTransientFailure = false;
bool            g_marketWatchFull = false;
const int       ERR_MARKET_SELECT_LIMIT_CODE = 4306;

const int       G_MAX_PENDING_OPEN = 5;

//+------------------------------------------------------------------+
int OnInit()
{
   SetIndexBuffer(0, DummyBuffer, INDICATOR_DATA);
   PlotIndexSetInteger(0, PLOT_DRAW_TYPE, DRAW_NONE);
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);

   g_eco = (InpPerfMode == PERF_ECO);
   IndicatorSetString(INDICATOR_SHORTNAME, g_eco ? "Wolfe Wave Dashboard [ECO]" : "Wolfe Wave Dashboard");

   g_prefix = InpSymbolPrefix;
   g_suffix = InpSymbolSuffix;
   StringTrimLeft(g_prefix);  StringTrimRight(g_prefix);
   StringTrimLeft(g_suffix);  StringTrimRight(g_suffix);

   ArrayResize(g_patterns, 0);
   ArrayResize(g_pending, 0);

   // Clamp all tunable inputs to safe ranges
   g_pivotStrength   = (int)MathMax(1, MathMin(10, InpPivotStrength));
   g_p5Right         = (int)MathMax(0, MathMin(g_pivotStrength, InpP5Confirm));
   g_maxHistoryBars  = (int)MathMax(50, MathMin(500, InpMaxHistoryBars));
   g_visibleRows     = (int)MathMax(1, MathMin(30, InpVisibleRows));
   g_minPatternBars  = (int)MathMax(5, InpMinPatternBars);
   g_maxPatternBars  = (int)MathMax(g_minPatternBars + 5, MathMin(300, InpMaxPatternBars));
   g_dashScale       = MathMax(50, MathMin(300, InpDashboardScale)) / 100.0;
   g_fontSize        = (int)MathMax(6, MathMin(30, InpFontSize));
   g_lookback        = (int)MathMax(1, MathMin(30, InpPatternLookback));
   g_lineBars        = (int)MathMax(0, MathMin(50, InpLineBars));
   g_convMin         = MathMax(0.0, InpConvergenceMin);
   g_lineTol         = MathMax(0.0, InpLineTolerance);
   g_alertMaxAge     = (int)MathMax(0, InpAlertMaxAge);

   // Only as many bars as the detector can really use (lossless optimisation)
   int searchWindow  = g_maxPatternBars + g_pivotStrength * 4 + 30;
   g_barsNeeded      = (int)MathMin(g_maxHistoryBars, searchWindow + g_pivotStrength + 2);

   // Performance mode
   int normSec = (int)MathMax(1, InpScanSeconds);
   if(g_eco)
   {
      g_timerSec        = (int)MathMax(normSec, MathMax(10, InpEcoScanSeconds));
      g_maxScansPerTick = (int)MathMax(1, MathMin(40, InpEcoMaxScans));
      g_retryDelaySec   = 30;
   }
   else
   {
      g_timerSec        = normSec;
      g_maxScansPerTick = (InpMaxScansPerTick <= 0) ? 0 : (int)MathMax(1, MathMin(60, InpMaxScansPerTick));
      g_retryDelaySec   = 5;
   }

   g_scanCursor        = 0;
   g_headerDrawn       = false;
   g_lastRenderedRows  = 0;
   g_warnedDisconnected = false;
   g_dashDirty         = true;
   g_warmup            = true;
   g_warmStart         = GetTickCount64();
   g_lastScanTick      = 0;
   g_lastOpenTick      = 0;
   g_lastRetryTick     = 0;

   LoadTTTStats();

   ParseSymbols();
   BuildTimeframeList();
   BuildPatternSlots();
   ComputeLayout();

   // Prepare text/color cache for dashboard (avoids unnecessary ObjectSet calls)
   ArrayResize(g_lastText, g_visibleRows);
   ArrayResize(g_lastBg,   g_visibleRows);
   ArrayResize(g_lastTxt,  g_visibleRows);
   for(int r=0; r<g_visibleRows; r++)
   {
      for(int c=0; c<7; c++)
      {
         g_lastText[r][c] = "";
         g_lastBg[r][c]   = clrNONE;
         g_lastTxt[r][c]  = clrNONE;
      }
   }

   g_symbolsPending   = false;
   g_symbolRetryCount = 0;
   if((ArraySize(g_symbols) == 0 || g_anyTransientFailure) && !g_marketWatchFull && ArraySize(g_timeframes) > 0)
   {
      g_symbolsPending = true;
      Print("WolfeWaveDashboard: not all symbols resolved yet - will retry automatically on the timer.");
   }
   else if(g_marketWatchFull)
   {
      Print("WolfeWaveDashboard: Market Watch is full - free some symbols (Ctrl+M). No automatic retries.");
   }

   if(ArraySize(g_timeframes) == 0)
      Print("WolfeWaveDashboard: no timeframe enabled - dashboard will stay empty.");

   int totalCombos = ArraySize(g_symbols) * ArraySize(g_timeframes);
   PrintFormat("WolfeWaveDashboard v1.27: mode=%s, timer=%ds, max scans/tick=%d, combinations=%d, bars/scan=%d",
               g_eco ? "ECO" : "NORMAL", g_timerSec, g_maxScansPerTick, totalCombos, g_barsNeeded);

   ApplyTimer();

   DrawDashboard();   // header now, rows appear as the warm-up scan progresses
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   EventKillTimer();
   SaveTTTStats();
   ObjectsDeleteAll(0, "WWD_");
}

//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[],
                 const double &open[], const double &high[], const double &low[], const double &close[],
                 const long &tick_volume[], const long &volume[], const int &spread[])
{
   // Dummy buffer only - all real work is done on the timer to avoid per-tick load
   int from = (prev_calculated > 0) ? prev_calculated - 1 : 0;
   for(int i = from; i < rates_total; i++)
      DummyBuffer[i] = EMPTY_VALUE;
   return(rates_total);
}

//+------------------------------------------------------------------+
int CurIntervalSec()
{
   return (g_warmup && ArraySize(g_patterns) > 0) ? 2 : g_timerSec;
}

//+------------------------------------------------------------------+
void ApplyTimer()
{
   EventKillTimer();
   bool ok;
   if(ArraySize(g_pending) > 0)
      ok = EventSetMillisecondTimer(250);        // fast timer only while a chart is being prepared
   else
      ok = EventSetTimer(CurIntervalSec());
   if(!ok)
      PrintFormat("WolfeWaveDashboard: timer could not be set (err=%d).", GetLastError());
}

//+------------------------------------------------------------------+
void OnTimer()
{
   RepositionAllCharts();      // keep TP/SL tags aligned with their price levels

   // 1) Non-blocking preparation of charts opened with the "Open" button
   if(ArraySize(g_pending) > 0)
   {
      ProcessPending();
      if(ArraySize(g_pending) > 0)
      {
         // fast timer still running: scan only when the normal interval has elapsed
         ulong nowT = GetTickCount64();
         if(g_lastScanTick != 0 && (nowT - g_lastScanTick) < (ulong)CurIntervalSec() * 1000)
            return;
      }
   }
   g_lastScanTick = GetTickCount64();

   // 2) Connection guard
   if(!TerminalInfoInteger(TERMINAL_CONNECTED))
   {
      if(InpVerboseLogging && !g_warnedDisconnected)
      {
         Print("WolfeWaveDashboard: terminal disconnected, scanning paused.");
         g_warnedDisconnected = true;
      }
      return;
   }
   g_warnedDisconnected = false;

   // 3) Bounded symbol retry
   if(g_symbolsPending)
   {
      ulong nt = GetTickCount64();
      if(g_lastRetryTick == 0 || (nt - g_lastRetryTick) >= (ulong)MathMax(5, g_timerSec) * 1000)
      {
         g_lastRetryTick = nt;
         RetrySymbols();
      }
   }

   // 4) Scan only what is due
   ScanBatch();

   // 5) Deferred, merged save of TTT statistics
   if(g_statDirty)
      SaveTTTStats();

   // 6) Redraw only when something changed
   if(g_dashDirty && DrawDashboard())
      g_dashDirty = false;
}

//+------------------------------------------------------------------+
void RetrySymbols()
{
   g_symbolRetryCount++;
   int prevCount = ArraySize(g_symbols);
   ParseSymbols();
   bool changed = (ArraySize(g_symbols) != prevCount);

   if(changed)
   {
      BuildPatternSlots();      // keeps the state of slots that already existed
      g_scanCursor = 0;
      g_dashDirty  = true;
      g_warmup     = true;
      g_warmStart  = GetTickCount64();
      ApplyTimer();
   }

   if(ArraySize(g_symbols) > 0 && !g_anyTransientFailure)
   {
      PrintFormat("WolfeWaveDashboard: symbols resolved after %d retr%s.",
                   g_symbolRetryCount, (g_symbolRetryCount==1?"y":"ies"));
      g_symbolsPending = false;
   }

   if(g_symbolsPending && g_marketWatchFull)
   {
      Print("WolfeWaveDashboard: Market Watch full - stopping retries.");
      g_symbolsPending = false;
   }
   else if(g_symbolsPending && g_symbolRetryCount >= G_MAX_SYMBOL_RETRIES)
   {
      PrintFormat("WolfeWaveDashboard: gave up after %d retries - some symbols still unresolved.", g_symbolRetryCount);
      g_symbolsPending = false;
   }
}

//+------------------------------------------------------------------+
void ParseSymbols()
{
   string raw = InpSymbols;
   string parts[];
   int n = StringSplit(raw, ',', parts);
   ArrayResize(g_symbols, 0, 20);
   g_anyTransientFailure = false;
   g_marketWatchFull     = false;

   if(n > 20)
      PrintFormat("WolfeWaveDashboard: only the first 20 symbols are used (%d entered).", n);

   for(int i=0; i<n && i<20; i++)
   {
      string s = parts[i];
      StringTrimLeft(s);
      StringTrimRight(s);
      if(StringLen(s)==0) continue;
      string full = g_prefix + s + g_suffix;
      if(StringLen(full) == 0) continue;

      // skip duplicates
      bool dup = false;
      for(int j=0; j<ArraySize(g_symbols); j++)
         if(g_symbols[j] == full) { dup = true; break; }
      if(dup) continue;

      ResetLastError();
      if(!SymbolSelect(full, true))
      {
         int    err      = GetLastError();
         ResetLastError();
         bool   isCustom = false;
         bool   exists   = SymbolExist(full, isCustom);
         bool   limitHit = (err == ERR_MARKET_SELECT_LIMIT_CODE);

         if(limitHit)
            g_marketWatchFull = true;
         else if(exists)
            g_anyTransientFailure = true;

         string reason;
         if(limitHit)
            reason = "Market Watch FULL - remove unused symbols (Ctrl+M).";
         else if(exists)
            reason = "Exists but select failed - will auto-retry.";
         else
            reason = "Does NOT exist on this server - check name/prefix/suffix.";

         PrintFormat("WolfeWaveDashboard: symbol '%s' not selected (err=%d, exists=%s). %s",
                      full, err, (exists?"yes":"no"), reason);
         continue;
      }

      int sz = ArraySize(g_symbols);
      ArrayResize(g_symbols, sz+1, 20);
      g_symbols[sz] = full;
   }

   if(ArraySize(g_symbols) == 0)
      Print("WolfeWaveDashboard: no valid symbols - dashboard empty.");
}

//+------------------------------------------------------------------+
void BuildTimeframeList()
{
   ArrayResize(g_timeframes, 0);
   ArrayResize(g_tfNames, 0);
   AddTF(InpEnableM1,  PERIOD_M1,  "M1");
   AddTF(InpEnableM5,  PERIOD_M5,  "M5");
   AddTF(InpEnableM15, PERIOD_M15, "M15");
   AddTF(InpEnableM30, PERIOD_M30, "M30");
   AddTF(InpEnableH1,  PERIOD_H1,  "H1");
   AddTF(InpEnableH4,  PERIOD_H4,  "H4");
   AddTF(InpEnableD1,  PERIOD_D1,  "D1");
   AddTF(InpEnableW1,  PERIOD_W1,  "W1");
   AddTF(InpEnableMN,  PERIOD_MN1, "MN");
}

void AddTF(bool enabled, ENUM_TIMEFRAMES tf, string name)
{
   if(!enabled) return;
   int sz = ArraySize(g_timeframes);
   ArrayResize(g_timeframes, sz+1);
   ArrayResize(g_tfNames, sz+1);
   g_timeframes[sz] = tf;
   g_tfNames[sz]    = name;
}

//+------------------------------------------------------------------+
//| TTT statistics (persistent, merged on save)                      |
//+------------------------------------------------------------------+
int FindKey(string &keys[], const string key)
{
   int n = ArraySize(keys);
   for(int i=0; i<n; i++)
      if(keys[i] == key) return i;
   return -1;
}

bool ReadStatsFile(string &keys[], double &sums[], int &cnts[])
{
   ArrayResize(keys, 0);
   ArrayResize(sums, 0);
   ArrayResize(cnts, 0);

   if(!FileIsExist(G_STAT_FILE)) return true;

   int fh = FileOpen(G_STAT_FILE, FILE_READ|FILE_CSV|FILE_ANSI|FILE_SHARE_READ|FILE_SHARE_WRITE, ',');
   if(fh == INVALID_HANDLE) return false;

   for(int h=0; h<3 && !FileIsEnding(fh); h++)
      FileReadString(fh);                         // header: key,sum,count

   while(!FileIsEnding(fh))
   {
      string key = FileReadString(fh);
      if(StringLen(key) == 0) break;
      double sum = FileReadNumber(fh);
      int    cnt = (int)FileReadNumber(fh);
      if(cnt <= 0 || sum < 0.0) continue;

      int idx = FindKey(keys, key);
      if(idx < 0)
      {
         idx = ArraySize(keys);
         ArrayResize(keys, idx+1, 32);
         ArrayResize(sums, idx+1, 32);
         ArrayResize(cnts, idx+1, 32);
         keys[idx] = key;
      }
      sums[idx] = sum;
      cnts[idx] = cnt;
   }
   FileClose(fh);
   return true;
}

void LoadTTTStats()
{
   ReadStatsFile(g_statKey, g_statSum, g_statCount);
   int n = ArraySize(g_statKey);
   ArrayResize(g_dSum, n);
   ArrayResize(g_dCnt, n);
   for(int i=0; i<n; i++)
   {
      g_dSum[i] = 0.0;
      g_dCnt[i] = 0;
   }
   g_statDirty = false;
}

int FindOrAddStat(const string key)
{
   int idx = FindKey(g_statKey, key);
   if(idx >= 0) return idx;

   int n = ArraySize(g_statKey);
   ArrayResize(g_statKey,   n+1, 32);
   ArrayResize(g_statSum,   n+1, 32);
   ArrayResize(g_statCount, n+1, 32);
   ArrayResize(g_dSum,      n+1, 32);
   ArrayResize(g_dCnt,      n+1, 32);
   g_statKey[n]   = key;
   g_statSum[n]   = 0.0;
   g_statCount[n] = 0;
   g_dSum[n]      = 0.0;
   g_dCnt[n]      = 0;
   return n;
}

void RecordTTTSample(const string sym, const string tfName, const int barsToTarget)
{
   if(barsToTarget < 0) return;
   int idx = FindOrAddStat(sym + "|" + tfName);
   g_statSum[idx]   += barsToTarget;
   g_statCount[idx] += 1;
   g_dSum[idx]      += barsToTarget;
   g_dCnt[idx]      += 1;
   g_statDirty = true;                 // written on the timer / on deinit, not on every sample
}

// Re-reads the file, adds only OUR unsaved deltas, writes it back.
// Safe with several dashboards on different charts; if the file is busy it is retried later.
void SaveTTTStats()
{
   if(!g_statDirty) return;

   string fk[];
   double fs[];
   int    fc[];
   if(!ReadStatsFile(fk, fs, fc)) return;

   for(int i=0; i<ArraySize(g_statKey); i++)
   {
      if(g_dCnt[i] <= 0) continue;
      int idx = FindKey(fk, g_statKey[i]);
      if(idx < 0)
      {
         idx = ArraySize(fk);
         ArrayResize(fk, idx+1, 32);
         ArrayResize(fs, idx+1, 32);
         ArrayResize(fc, idx+1, 32);
         fk[idx] = g_statKey[i];
         fs[idx] = 0.0;
         fc[idx] = 0;
      }
      fs[idx] += g_dSum[i];
      fc[idx] += g_dCnt[i];
   }

   int fh = FileOpen(G_STAT_FILE, FILE_WRITE|FILE_CSV|FILE_ANSI|FILE_SHARE_READ, ',');
   if(fh == INVALID_HANDLE) return;

   FileWrite(fh, "key", "sum", "count");
   for(int i=0; i<ArraySize(fk); i++)
      FileWrite(fh, fk[i], (long)MathRound(fs[i]), fc[i]);
   FileClose(fh);

   // memory = merged file content, no unsaved deltas left
   int n = ArraySize(fk);
   ArrayResize(g_statKey,   n);
   ArrayResize(g_statSum,   n);
   ArrayResize(g_statCount, n);
   ArrayResize(g_dSum,      n);
   ArrayResize(g_dCnt,      n);
   for(int i=0; i<n; i++)
   {
      g_statKey[i]   = fk[i];
      g_statSum[i]   = fs[i];
      g_statCount[i] = fc[i];
      g_dSum[i]      = 0.0;
      g_dCnt[i]      = 0;
   }
   g_statDirty = false;
}

string GetAvgTTTText(const string sym, const string tfName)
{
   int idx = FindKey(g_statKey, sym + "|" + tfName);
   if(idx < 0 || g_statCount[idx] <= 0) return "-";
   double avg = g_statSum[idx] / g_statCount[idx];
   return IntegerToString((int)MathRound(avg)) + " (" + IntegerToString(g_statCount[idx]) + ")";
}

//+------------------------------------------------------------------+
//| Pattern slots                                                    |
//+------------------------------------------------------------------+
void InitPattern(WolfePattern &p)
{
   p.symbol      = "";
   p.tf          = PERIOD_CURRENT;
   p.tfName      = "";
   p.bullish     = false;
   p.valid       = false;
   p.p1 = 0.0; p.p2 = 0.0; p.p3 = 0.0; p.p4 = 0.0; p.p5 = 0.0;
   p.t1 = 0;   p.t2 = 0;   p.t3 = 0;   p.t4 = 0;   p.t5 = 0;
   p.slope13     = 0.0;
   p.slope24     = 0.0;
   p.age         = 0;
   p.alerted     = false;
   p.lastBarTime = 0;
   p.nextBarTime = 0;
   p.retryTick   = 0;
   p.fails       = 0;
}

void CopyGeometry(WolfePattern &dst, const WolfePattern &src)
{
   dst.bullish = src.bullish;
   dst.p1 = src.p1; dst.p2 = src.p2; dst.p3 = src.p3; dst.p4 = src.p4; dst.p5 = src.p5;
   dst.t1 = src.t1; dst.t2 = src.t2; dst.t3 = src.t3; dst.t4 = src.t4; dst.t5 = src.t5;
   dst.slope13 = src.slope13;
   dst.slope24 = src.slope24;
   dst.age     = src.age;
}

void BuildPatternSlots()
{
   // keep the state of slots that already exist (no duplicate alerts, no lost patterns)
   int oldCount = ArraySize(g_patterns);
   WolfePattern old[];
   ArrayResize(old, oldCount);
   for(int a=0; a<oldCount; a++)
      old[a] = g_patterns[a];

   int total = ArraySize(g_symbols) * ArraySize(g_timeframes);
   ArrayResize(g_patterns, total);
   int k = 0;
   for(int i=0; i<ArraySize(g_symbols); i++)
   {
      for(int j=0; j<ArraySize(g_timeframes); j++)
      {
         int found = -1;
         for(int a=0; a<oldCount; a++)
            if(old[a].symbol == g_symbols[i] && old[a].tf == g_timeframes[j]) { found = a; break; }

         if(found >= 0)
            g_patterns[k] = old[found];
         else
         {
            InitPattern(g_patterns[k]);
            g_patterns[k].symbol = g_symbols[i];
            g_patterns[k].tf     = g_timeframes[j];
            g_patterns[k].tfName = g_tfNames[j];
         }
         k++;
      }
   }
   if(g_scanCursor >= total) g_scanCursor = 0;
}

//+------------------------------------------------------------------+
//| Scanning                                                         |
//+------------------------------------------------------------------+
int MinBarGap(const ENUM_TIMEFRAMES tf)
{
   if(tf == PERIOD_MN1) return 28 * 86400;    // months vary, 28 days is the safe lower bound
   int s = PeriodSeconds(tf);
   return (s > 0) ? s : 60;
}

bool SlotDue(const int i, const datetime nowSrv, const ulong nowTick)
{
   if(g_patterns[i].retryTick != 0 && nowTick < g_patterns[i].retryTick) return false;
   // a new bar cannot exist before lastBar + period: skip with zero API calls
   if(g_patterns[i].nextBarTime != 0 && nowSrv != 0 && nowSrv < g_patterns[i].nextBarTime) return false;
   return true;
}

void RegisterFail(const int i)
{
   int f = g_patterns[i].fails + 1;
   if(f > 1000) f = 1000;
   g_patterns[i].fails = f;
   int mult = (int)MathMin(f, 10);                    // gentle back-off
   g_patterns[i].retryTick = GetTickCount64() + (ulong)(g_retryDelaySec * 1000 * mult);
   if(f >= 5 && g_patterns[i].valid)                  // data really gone - do not show a stale signal
   {
      g_patterns[i].valid = false;
      g_dashDirty = true;
   }
}

void ScanBatch()
{
   int total = ArraySize(g_patterns);
   if(total <= 0)
   {
      if(g_warmup && !g_symbolsPending)
      {
         g_warmup = false;
         ApplyTimer();
      }
      return;
   }

   int budget = g_maxScansPerTick;
   ulong sliceUs;
   if(g_warmup)
   {
      budget  = (g_maxScansPerTick <= 0) ? total : (int)MathMax(g_maxScansPerTick, 25);
      sliceUs = 100000;                               // 100 ms
   }
   else
   {
      if(budget <= 0) budget = total;
      sliceUs = g_eco ? 20000 : 50000;                // 20 ms ECO / 50 ms NORMAL
   }
   budget = (int)MathMin(budget, total);

   datetime nowSrv  = TimeCurrent();
   ulong    nowTick = GetTickCount64();
   ulong    t0      = GetMicrosecondCount();
   int      scanned = 0;
   int      start   = g_scanCursor;

   for(int k=0; k<total; k++)
   {
      int i = (start + k) % total;
      if(!SlotDue(i, nowSrv, nowTick)) continue;

      if(ScanOne(i))
      {
         scanned++;
         if(scanned >= budget || (GetMicrosecondCount() - t0) >= sliceUs)
         {
            g_scanCursor = (i + 1) % total;
            break;
         }
      }
   }

   // leave warm-up when every slot got one successful scan (or after 4 minutes)
   if(g_warmup)
   {
      bool allDone = true;
      for(int i=0; i<total; i++)
         if(g_patterns[i].lastBarTime == 0) { allDone = false; break; }

      if(allDone || (GetTickCount64() - g_warmStart) > 240000)
      {
         g_warmup = false;
         ApplyTimer();
         if(InpVerboseLogging) Print("WolfeWaveDashboard: warm-up finished.");
      }
   }
}

//+------------------------------------------------------------------+
//| returns true when a real detection was executed                  |
//+------------------------------------------------------------------+
bool ScanOne(const int i)
{
   string sym = g_patterns[i].symbol;
   ENUM_TIMEFRAMES tf = g_patterns[i].tf;

   datetime latestBar = iTime(sym, tf, 0);
   if(latestBar <= 0)
   {
      RegisterFail(i);
      return false;
   }

   // no new bar since the last successful scan: nothing to do
   if(g_patterns[i].lastBarTime != 0 && latestBar == g_patterns[i].lastBarTime)
      return false;

   int  barsToTarget = -1;
   bool wasValid     = g_patterns[i].valid;
   datetime prevT5   = wasValid ? g_patterns[i].t5 : 0;

   WolfePattern found;
   InitPattern(found);

   ENUM_DETECT_RESULT res = DetectPattern(sym, tf, found, barsToTarget, prevT5);

   if(res == DET_NODATA)
   {
      // history not ready: keep previous state, do NOT mark this bar as scanned, retry later
      RegisterFail(i);
      return true;
   }

   g_patterns[i].fails       = 0;
   g_patterns[i].retryTick   = 0;
   g_patterns[i].lastBarTime = latestBar;
   g_patterns[i].nextBarTime = latestBar + (datetime)MinBarGap(tf);

   // the pattern shown before reached its target: record it even if another pattern replaced it
   if(wasValid && barsToTarget >= 0)
      RecordTTTSample(sym, g_patterns[i].tfName, barsToTarget);

   if(res == DET_FOUND)
   {
      bool same = (wasValid && g_patterns[i].t5 == found.t5 && g_patterns[i].bullish == found.bullish);
      bool alerted = same ? g_patterns[i].alerted : false;
      if(!same || g_patterns[i].age != found.age)
         g_dashDirty = true;

      CopyGeometry(g_patterns[i], found);
      g_patterns[i].valid   = true;
      g_patterns[i].alerted = alerted;

      if(!g_patterns[i].alerted)
      {
         g_patterns[i].alerted = true;                       // never alert twice for the same pattern
         if(g_alertMaxAge <= 0 || g_patterns[i].age <= g_alertMaxAge)
            FireAlert(g_patterns[i]);
         else if(InpVerboseLogging)
            PrintFormat("WolfeWaveDashboard: %s %s pattern is %d bars old - shown, alert skipped.",
                        sym, g_patterns[i].tfName, g_patterns[i].age);
      }
   }
   else
   {
      if(wasValid)
      {
         g_patterns[i].valid = false;
         g_dashDirty = true;
      }
   }
   return true;
}

//+------------------------------------------------------------------+
//| Detect most recent valid Wolfe Wave                              |
//+------------------------------------------------------------------+
ENUM_DETECT_RESULT DetectPattern(const string sym, const ENUM_TIMEFRAMES tf, WolfePattern &out,
                                 int &barsToTarget, const datetime prevT5)
{
   barsToTarget = -1;

   MqlRates rates[];
   ResetLastError();
   int cr = CopyRates(sym, tf, 1, g_barsNeeded, rates);   // start at 1 = closed bars only
   if(cr <= 0)
   {
      if(InpVerboseLogging)
         PrintFormat("WolfeWaveDashboard: no data for %s %s (err=%d).", sym, EnumToString(tf), GetLastError());
      return DET_NODATA;
   }
   // fewer bars than requested while the series is still synchronising -> try again later
   if(cr < g_barsNeeded && !(bool)SeriesInfoInteger(sym, tf, SERIES_SYNCHRONIZED))
      return DET_NODATA;

   int n = cr;
   if(n < g_pivotStrength*2 + 5) return DET_NONE;

   ArraySetAsSeries(rates, false); // oldest first

   // Only the most recent pivots matter and a pattern cannot be wider than g_maxPatternBars
   int searchWindow = g_maxPatternBars + g_pivotStrength * 4 + 30;
   int startSearch  = (int)MathMax(g_pivotStrength, n - searchWindow);
   int endSearch    = n - g_p5Right;   // last candidates may have fewer right-side bars (early P5)
   if(endSearch <= startSearch) return DET_NONE;

   PivotPoint rawPivots[];
   ArrayResize(rawPivots, endSearch - startSearch);
   int rp = 0;

   for(int i = startSearch; i < endSearch; i++)
   {
      double h = rates[i].high;
      double l = rates[i].low;

      bool isHigh = true;
      for(int k=1; k<=g_pivotStrength; k++)
      {
         if(h <= rates[i-k].high || (i+k < n && h <= rates[i+k].high))
         {
            isHigh = false;
            break;
         }
      }

      if(isHigh)
      {
         rawPivots[rp].idx   = i;
         rawPivots[rp].time  = rates[i].time;
         rawPivots[rp].price = h;
         rawPivots[rp].type  = 1;
         rp++;
         continue;   // cannot be both high and low
      }

      bool isLow = true;
      for(int k=1; k<=g_pivotStrength; k++)
      {
         if(l >= rates[i-k].low || (i+k < n && l >= rates[i+k].low))
         {
            isLow = false;
            break;
         }
      }

      if(isLow)
      {
         rawPivots[rp].idx   = i;
         rawPivots[rp].time  = rates[i].time;
         rawPivots[rp].price = l;
         rawPivots[rp].type  = -1;
         rp++;
      }
   }

   if(rp < 5) return DET_NONE;

   PivotPoint pivots[];
   int cnt = CleanPivots(rawPivots, rp, pivots);
   if(cnt < 5) return DET_NONE;

   double pointSize = SymbolInfoDouble(sym, SYMBOL_POINT);
   if(pointSize <= 0.0) pointSize = 0.00001;

   // Test the newest 5-pivot set first, then progressively older sets
   int lastStart = (int)MathMax(0, cnt - 5 - (g_lookback - 1));

   for(int start = cnt - 5; start >= lastStart; start--)
   {
      PivotPoint p1 = pivots[start];
      PivotPoint p2 = pivots[start+1];
      PivotPoint p3 = pivots[start+2];
      PivotPoint p4 = pivots[start+3];
      PivotPoint p5 = pivots[start+4];

      bool bullish = (p1.type==-1 && p2.type==1 && p3.type==-1 && p4.type==1 && p5.type==-1);
      bool bearish = (p1.type== 1 && p2.type==-1 && p3.type== 1 && p4.type==-1 && p5.type== 1);
      if(!bullish && !bearish) continue;

      if(bullish)
      {
         if(!(p3.price < p1.price && p4.price < p2.price)) continue;
      }
      else
      {
         if(!(p3.price > p1.price && p4.price > p2.price)) continue;
      }

      if(InpRequireP5Beyond3)
      {
         if(bullish ? !(p5.price < p3.price) : !(p5.price > p3.price)) continue;
      }

      int width = p5.idx - p1.idx;
      if(width < g_minPatternBars || width > g_maxPatternBars) continue;

      if(p3.idx == p1.idx || p4.idx == p2.idx || p4.idx == p1.idx) continue;

      double slope13 = (p3.price - p1.price) / (double)(p3.idx - p1.idx);
      double slope24 = (p4.price - p2.price) / (double)(p4.idx - p2.idx);
      if(MathAbs(slope13 - slope24) < 1e-12) continue;

      double denom = slope24 - slope13;
      double x_int = (p1.price - p2.price - slope13*p1.idx + slope24*p2.idx) / denom;
      if(x_int <= p5.idx) continue; // must converge in the future

      double hi = MathMax(MathMax(p1.price, p2.price), MathMax(p3.price, MathMax(p4.price, p5.price)));
      double lo = MathMin(MathMin(p1.price, p2.price), MathMin(p3.price, MathMin(p4.price, p5.price)));
      double patternHeight = hi - lo;
      if(patternHeight <= pointSize) continue;

      double convergenceAngle = MathAbs(slope13 - slope24) * width / patternHeight;
      if(convergenceAngle < g_convMin) continue;

      double line13_at5 = p1.price + slope13 * (p5.idx - p1.idx);
      double dist5 = MathAbs(p5.price - line13_at5) / patternHeight;
      if(dist5 > g_lineTol) continue;

      // Failed pattern check - price went beyond point 5 against the entry direction
      if(InpHideIfBroken)
      {
         bool broken = false;
         for(int chk = p5.idx + 1; chk <= n-1; chk++)
         {
            if(bullish ? (rates[chk].low < p5.price) : (rates[chk].high > p5.price))
            {
               broken = true;
               break;
            }
         }
         if(broken) continue;
      }

      // Target reached check - scan from point 5 to the end of available data
      if(InpHideAfterTarget)
      {
         double slope14 = (p4.price - p1.price) / (double)(p4.idx - p1.idx);
         bool targetReached = false;
         for(int chk = p5.idx; chk <= n-1; chk++)
         {
            double targetAtChk = p1.price + slope14 * (chk - p1.idx);
            if(bullish ? (rates[chk].high >= targetAtChk) : (rates[chk].low <= targetAtChk))
            {
               targetReached = true;
               // record time-to-target only for the pattern that was shown before
               if(prevT5 != 0 && p5.time == prevT5)
                  barsToTarget = chk - p5.idx;
               break;
            }
         }
         if(targetReached) continue;
      }

      out.bullish = bullish;
      out.p1=p1.price; out.p2=p2.price; out.p3=p3.price; out.p4=p4.price; out.p5=p5.price;
      out.t1=p1.time;  out.t2=p2.time;  out.t3=p3.time;  out.t4=p4.time;  out.t5=p5.time;
      out.slope13 = slope13; out.slope24 = slope24;
      out.age = (n-1) - p5.idx;
      out.valid = true;
      return DET_FOUND;
   }

   return DET_NONE;
}

//+------------------------------------------------------------------+
int CleanPivots(PivotPoint &src[], const int srcCount, PivotPoint &dst[])
{
   ArrayResize(dst, srcCount);
   int cnt = 0;
   for(int i=0; i<srcCount; i++)
   {
      if(cnt > 0 && dst[cnt-1].type == src[i].type)
      {
         if(src[i].type == 1)
         {
            if(src[i].price > dst[cnt-1].price) dst[cnt-1] = src[i];
         }
         else
         {
            if(src[i].price < dst[cnt-1].price) dst[cnt-1] = src[i];
         }
      }
      else
      {
         dst[cnt] = src[i];
         cnt++;
      }
   }
   return cnt;
}

//+------------------------------------------------------------------+
void FireAlert(const WolfePattern &p)
{
   string dir = p.bullish ? "BULLISH WOLFE WAVE (BUY)" : "BEARISH WOLFE WAVE (SELL)";
   string msg = InpAlertTitle + ": " + p.symbol + " " + dir + " on " + p.tfName;

   Print(msg);
   if(InpPopupAlert) Alert(msg);
   if(InpSoundAlert && StringLen(InpSoundFile) > 0)
   {
      ResetLastError();
      if(!PlaySound(InpSoundFile))
         PrintFormat("WolfeWaveDashboard: PlaySound('%s') failed (err=%d).", InpSoundFile, GetLastError());
   }
   if(InpEmailAlert)
   {
      ResetLastError();
      if(!SendMail(InpAlertTitle, msg))
         PrintFormat("WolfeWaveDashboard: SendMail failed (err=%d) - check Tools > Options > Email.", GetLastError());
   }
   if(InpPushAlert)
   {
      ResetLastError();
      if(!SendNotification(msg))
         PrintFormat("WolfeWaveDashboard: SendNotification failed (err=%d) - check MetaQuotes ID in Options.", GetLastError());
   }
}

//+------------------------------------------------------------------+
//| Dashboard                                                        |
//+------------------------------------------------------------------+
void ComputeLayout()
{
   int baseColX[7] = {5,90,170,260,400,460,535};
   int baseColW[7] = {80,75,85,135,55,70,80};

   for(int c=0; c<7; c++)
   {
      g_colX[c] = (int)MathRound(baseColX[c] * g_dashScale);
      g_colW[c] = (int)MathRound(baseColW[c] * g_dashScale);
   }

   g_rowH = (int)MathRound(16 * g_dashScale);
   int minH = (int)MathCeil(g_fontSize * 2.0);          // text must always fit in the cell
   if(g_rowH < minH) g_rowH = minH;

   g_rowStep = (int)MathRound(18 * g_dashScale);
   if(g_rowStep < g_rowH + 2) g_rowStep = g_rowH + 2;

   g_headerY = (int)MathRound(4 * g_dashScale);
   g_firstY  = (int)MathRound(22 * g_dashScale);
   if(g_firstY < g_headerY + g_rowH + 4) g_firstY = g_headerY + g_rowH + 4;
}

string CellName(const int r, const int c)
{
   return "WWD_ROW_" + IntegerToString(r) + "_" + IntegerToString(c);
}

//+------------------------------------------------------------------+
bool DrawDashboard()
{
   int sub = ChartWindowFind();
   if(sub < 1) return false;            // sub-window not ready yet - try again on the next timer

   if(!g_headerDrawn || ObjectFind(0, "WWD_HDR_0") < 0)
   {
      string headers[7] = {"Symbol","Timeframe","Direction","Pattern","Age","Avg TTT","Chart"};
      for(int c=0; c<7; c++)
         PutButton("WWD_HDR_"+IntegerToString(c), headers[c], g_colX[c], g_headerY, g_colW[c], g_rowH,
                   clrWhite, clrDimGray, sub, true, false);
      g_headerDrawn = true;
   }

   BuildSortedIndex();

   int rows = (int)MathMin(g_sortedTotal, g_visibleRows);

   for(int r=0; r<rows; r++)
   {
      int idx = g_sortedIdx[r];
      bool bull = g_patterns[idx].bullish;
      color bg     = bull ? InpBullColor : InpBearColor;
      color txtClr = clrBlack;                       // black text on both green and red cells
      int y = g_firstY + r*g_rowStep;

      string texts[7];
      texts[0] = g_patterns[idx].symbol;
      texts[1] = g_patterns[idx].tfName;
      texts[2] = bull ? "Bullish" : "Bearish";
      texts[3] = bull ? "Bullish Wolfe" : "Bearish Wolfe";
      texts[4] = IntegerToString(g_patterns[idx].age);
      texts[5] = GetAvgTTTText(g_patterns[idx].symbol, g_patterns[idx].tfName);
      texts[6] = "Open";

      bool rowMissing = (ObjectFind(0, CellName(r, 0)) < 0);

      for(int c=0; c<7; c++)
      {
         color cb = (c == 6) ? clrDodgerBlue : bg;
         color ct = (c == 6) ? clrWhite      : txtClr;

         bool changed = (texts[c] != g_lastText[r][c] || cb != g_lastBg[r][c] || ct != g_lastTxt[r][c]);
         if(!changed && !rowMissing) continue;

         PutButton(CellName(r, c), texts[c], g_colX[c], y, g_colW[c], g_rowH, ct, cb, sub, (c==6), (c==6));
         g_lastText[r][c] = texts[c];
         g_lastBg[r][c]   = cb;
         g_lastTxt[r][c]  = ct;
      }
   }

   // Rows that are no longer needed are DELETED (a blank cell would keep its red/green colour)
   for(int r=rows; r<g_lastRenderedRows && r<g_visibleRows; r++)
   {
      for(int c=0; c<7; c++)
      {
         ObjectDelete(0, CellName(r, c));
         g_lastText[r][c] = "";
         g_lastBg[r][c]   = clrNONE;
         g_lastTxt[r][c]  = clrNONE;
      }
   }
   g_lastRenderedRows = rows;

   ChartRedraw(0);
   return true;
}

//+------------------------------------------------------------------+
void BuildSortedIndex()
{
   int total = ArraySize(g_patterns);
   ArrayResize(g_sortedIdx, total);

   int cnt = 0;
   for(int i=0; i<total; i++)
      if(g_patterns[i].valid) { g_sortedIdx[cnt] = i; cnt++; }

   ArrayResize(g_sortedIdx, cnt);
   g_sortedTotal = cnt;

   // Insertion sort by age (freshest first)
   for(int a=1; a<cnt; a++)
   {
      int key    = g_sortedIdx[a];
      int keyAge = g_patterns[key].age;
      int b      = a-1;
      while(b>=0 && g_patterns[g_sortedIdx[b]].age > keyAge)
      {
         g_sortedIdx[b+1] = g_sortedIdx[b];
         b--;
      }
      g_sortedIdx[b+1] = key;
   }
}

//+------------------------------------------------------------------+
// Creates the button once (static style) and afterwards only updates text / colours
void PutButton(const string name, const string text, const int x, const int y, const int w, const int h,
               const color txtClr, const color bgClr, const int sub, const bool bold, const bool clickable)
{
   if(ObjectFind(0, name) < 0)
   {
      if(!ObjectCreate(0, name, OBJ_BUTTON, sub, 0, 0))
      {
         if(InpVerboseLogging)
            PrintFormat("WolfeWaveDashboard: ObjectCreate failed for %s (err=%d).", name, GetLastError());
         return;
      }
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
      ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
      ObjectSetInteger(0, name, OBJPROP_XSIZE, w);
      ObjectSetInteger(0, name, OBJPROP_YSIZE, h);
      ObjectSetString (0, name, OBJPROP_FONT, bold ? "Arial Bold" : "Arial");
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, g_fontSize);
      ObjectSetInteger(0, name, OBJPROP_BORDER_COLOR, clrBlack);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_SELECTED, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_ZORDER, clickable ? 1 : 0);
   }
   ObjectSetString (0, name, OBJPROP_TEXT, text);
   ObjectSetInteger(0, name, OBJPROP_COLOR, txtClr);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, bgClr);
   ObjectSetInteger(0, name, OBJPROP_STATE, false);
}

//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
{
   if(id != CHARTEVENT_OBJECT_CLICK) return;
   if(StringFind(sparam, "WWD_") != 0) return;

   // release the pressed look immediately (header / data cells are not actionable)
   ObjectSetInteger(0, sparam, OBJPROP_STATE, false);

   if(StringFind(sparam, "WWD_ROW_") != 0)
   {
      ChartRedraw(0);
      return;
   }

   string tmp = StringSubstr(sparam, 8);
   int us = StringFind(tmp, "_");
   if(us < 0) return;
   int rowNum = (int)StringToInteger(StringSubstr(tmp, 0, us));
   int colNum = (int)StringToInteger(StringSubstr(tmp, us+1));

   ChartRedraw(0);

   if(colNum != 6) return;                       // only "Open" column is actionable
   if(rowNum < 0 || rowNum >= g_sortedTotal || rowNum >= ArraySize(g_sortedIdx)) return;

   int idx = g_sortedIdx[rowNum];
   if(idx < 0 || idx >= ArraySize(g_patterns)) return;
   if(!g_patterns[idx].valid) return;

   // the row on screen must still be the pattern we are about to open (never open a wrong chart)
   if(ObjectGetString(0, CellName(rowNum, 0), OBJPROP_TEXT) != g_patterns[idx].symbol ||
      ObjectGetString(0, CellName(rowNum, 1), OBJPROP_TEXT) != g_patterns[idx].tfName)
   {
      g_dashDirty = true;
      return;
   }

   // anti double-click
   ulong nowT = GetTickCount64();
   if(g_lastOpenTick != 0 && (nowT - g_lastOpenTick) < 600) return;
   g_lastOpenTick = nowT;

   if(ArraySize(g_pending) >= G_MAX_PENDING_OPEN)
   {
      Print("WolfeWaveDashboard: too many charts are still being prepared - wait a moment.");
      return;
   }

   WolfePattern p = g_patterns[idx];

   ResetLastError();
   long chartId = ChartOpen(p.symbol, p.tf);
   if(chartId == 0)
   {
      Print("WolfeWaveDashboard: could not open chart for ", p.symbol, " ", p.tfName,
            " (error ", GetLastError(), ")");
      return;
   }
   ChartSetInteger(chartId, CHART_BRING_TO_TOP, true);

   // The rest (history sync, zoom, drawing) runs on the fast timer - nothing blocks the terminal
   int n = ArraySize(g_pending);
   ArrayResize(g_pending, n+1);
   g_pending[n].chartId   = chartId;
   g_pending[n].p         = p;
   g_pending[n].startTick = GetTickCount64();
   g_pending[n].stage     = 0;
   g_pending[n].scale     = 3;
   g_pending[n].shift1    = -1;
   ApplyTimer();
}

//+------------------------------------------------------------------+
void RemovePending(const int k)
{
   int n = ArraySize(g_pending);
   for(int j=k; j<n-1; j++)
      g_pending[j] = g_pending[j+1];
   ArrayResize(g_pending, n-1);
}

void ProcessPending()
{
   for(int k=ArraySize(g_pending)-1; k>=0; k--)
   {
      if(StepPending(k))
         RemovePending(k);
   }
   if(ArraySize(g_pending) == 0)
      ApplyTimer();                       // back to the normal (slow) timer
}

// returns true when the job is finished (or must be abandoned)
bool StepPending(const int k)
{
   long cid = g_pending[k].chartId;
   if(ChartSymbol(cid) == "") return true;                    // chart was closed by the user

   string sym = g_pending[k].p.symbol;
   ENUM_TIMEFRAMES tf = g_pending[k].p.tf;

   switch(g_pending[k].stage)
   {
      case 0:
      {
         bool synced = (bool)SeriesInfoInteger(sym, tf, SERIES_SYNCHRONIZED);
         if(!synced && (GetTickCount64() - g_pending[k].startTick) < 3000)
            return false;                                     // wait (max ~3 s) without blocking

         g_pending[k].shift1 = iBarShift(sym, tf, g_pending[k].p.t1, false);

         // latest bar with free space on the right (TP/SL lines live there, not over candles)
         ChartSetInteger(cid, CHART_AUTOSCROLL, true);
         ChartSetInteger(cid, CHART_SHIFT, true);
         ChartSetDouble (cid, CHART_SHIFT_SIZE, 35.0);
         ChartNavigate(cid, CHART_END, 0);
         g_pending[k].scale = 3;
         ChartSetInteger(cid, CHART_SCALE, 3);
         ChartRedraw(cid);
         g_pending[k].stage = (g_pending[k].shift1 >= 0) ? 1 : 2;
         return false;
      }
      case 1:
      {
         // choose the largest zoom at which the whole pattern still fits
         long wBars = ChartGetInteger(cid, CHART_WIDTH_IN_BARS);
         int  sc    = g_pending[k].scale;
         if(wBars * 0.65 >= g_pending[k].shift1 + 5 || sc <= 0)
         {
            g_pending[k].stage = 2;
            return false;
         }
         sc--;
         g_pending[k].scale = sc;
         ChartSetInteger(cid, CHART_SCALE, sc);
         ChartRedraw(cid);
         return false;
      }
      default:
      {
         DrawPatternOnChart(cid, g_pending[k].p);
         return true;
      }
   }
   return true;
}

//+------------------------------------------------------------------+
void DrawPatternOnChart(long chartId, const WolfePattern &p)
{
   ObjectsDeleteAll(chartId, "WWD_PAT_");
   color mainColor = p.bullish ? InpBullColor : InpBearColor;

   CreateTrend(chartId, "WWD_PAT_L13", p.t1, p.p1, p.t3, p.p3, InpLineColor, STYLE_SOLID, false);
   CreateTrend(chartId, "WWD_PAT_L24", p.t2, p.p2, p.t4, p.p4, InpLineColor, STYLE_SOLID, false);

   ObjectCreate(chartId, "WWD_PAT_TRI", OBJ_TRIANGLE, 0, p.t1, p.p1, p.t3, p.p3, p.t5, p.p5);
   ObjectSetInteger(chartId, "WWD_PAT_TRI", OBJPROP_COLOR, InpFillColor);
   ObjectSetInteger(chartId, "WWD_PAT_TRI", OBJPROP_FILL, true);
   ObjectSetInteger(chartId, "WWD_PAT_TRI", OBJPROP_BACK, true);
   ObjectSetInteger(chartId, "WWD_PAT_TRI", OBJPROP_SELECTABLE, false);

   if(InpShowLabels)
   {
      CreatePointLabel(chartId, "WWD_PAT_T1", p.t1, p.p1, "1", mainColor);
      CreatePointLabel(chartId, "WWD_PAT_T2", p.t2, p.p2, "2", mainColor);
      CreatePointLabel(chartId, "WWD_PAT_T3", p.t3, p.p3, "3", mainColor);
      CreatePointLabel(chartId, "WWD_PAT_T4", p.t4, p.p4, "4", mainColor);
      CreatePointLabel(chartId, "WWD_PAT_T5", p.t5, p.p5, "5", mainColor);
   }

   if(InpShowArrows)
   {
      string arrowName = "WWD_PAT_ARROW";
      ObjectCreate(chartId, arrowName, OBJ_ARROW, 0, p.t5, p.p5);
      ObjectSetInteger(chartId, arrowName, OBJPROP_ARROWCODE, p.bullish ? 233 : 234);
      ObjectSetInteger(chartId, arrowName, OBJPROP_COLOR, mainColor);
      ObjectSetInteger(chartId, arrowName, OBJPROP_WIDTH, 4);

      CreatePointLabel(chartId, "WWD_PAT_ENTRYTXT", p.t5, p.p5,
                       p.bullish ? "BUY ENTRY" : "SELL ENTRY", mainColor);
   }

   if(InpShowTargetLine)
   {
      CreateTrend(chartId, "WWD_PAT_TARGET", p.t1, p.p1, p.t4, p.p4, InpTargetColor, STYLE_DASH, true);
   }

   // --- TP / SL: dotted level lines over the whole chart + fixed-size tags in the right margin
   int dg    = (int)SymbolInfoInteger(p.symbol, SYMBOL_DIGITS);
   int fsz   = (int)MathMax(6, MathMin(40, InpLabelFontSize));
   int lineW = 1;                                   // always 1px dotted

   string tgName[4]; string tgTxt[4]; double tgPx[4]; color tgFill[4]; color tgLine[4];
   int nTag = 0;
   if(InpShowTPLines)
   {
      double fibs[3];
      fibs[0] = InpTP1Fib; fibs[1] = InpTP2Fib; fibs[2] = InpTP3Fib;
      for(int k=0; k<3; k++)
      {
         double tp = p.p5 + fibs[k] * (p.p4 - p.p5);
         tgName[nTag] = "WWD_PAT_TP" + IntegerToString(k+1);
         tgTxt[nTag]  = "TP" + IntegerToString(k+1) + " " + DoubleToString(tp, dg);
         tgPx[nTag]   = tp;
         tgFill[nTag] = InpTPLabelColor;
         tgLine[nTag] = InpTPColor;
         nTag++;
      }
   }
   if(InpShowSL)
   {
      double sl = p.p5 - InpSLBuffer * (p.p4 - p.p5);
      tgName[nTag] = "WWD_PAT_SL";
      tgTxt[nTag]  = "SL " + DoubleToString(sl, dg);
      tgPx[nTag]   = sl;
      tgFill[nTag] = InpSLColor;
      tgLine[nTag] = InpSLColor;
      nTag++;
   }

   if(nTag > 0)
   {
      // exact text size in pixels -> box just big enough for the longest tag (same width for all)
      TextSetFont("Arial Bold", -fsz * 10);
      int maxW = 0, maxH = 0;
      for(int k=0; k<nTag; k++)
      {
         uint tw = 0, th = 0;
         TextGetSize(tgTxt[k], tw, th);
         if((int)tw > maxW) maxW = (int)tw;
         if((int)th > maxH) maxH = (int)th;
      }
      int boxW   = maxW + 16;
      int boxH   = maxH + 8;
      int margin = 4;                                   // gap between the tag and the price scale

      // keep the right margin of the chart free so candles never run under the tags
      long chartW = ChartGetInteger(chartId, CHART_WIDTH_IN_PIXELS, 0);
      if(chartW > 0)
      {
         double pct = MathCeil((boxW + margin + 24) * 100.0 / (double)chartW);
         pct = MathMax(10.0, MathMin(50.0, pct));
         ChartSetInteger(chartId, CHART_SHIFT, true);
         ChartSetDouble (chartId, CHART_SHIFT_SIZE, pct);
      }

      for(int k=0; k<nTag; k++)
      {
         CreateLevelLine(chartId, tgName[k] + "_LINE", tgPx[k], tgLine[k], lineW);
         CreateRightTag(chartId, tgName[k], tgPx[k], tgTxt[k], tgFill[k], InpLabelBorder,
                        clrWhite, fsz, boxW, boxH, margin);
      }
   }

   ChartRedraw(chartId);
}

// Dotted (width 1) horizontal level line across the whole chart, behind the candles
void CreateLevelLine(long chartId, string name, double price, color clr, int width)
{
   if(ObjectFind(chartId, name) >= 0) ObjectDelete(chartId, name);
   ObjectCreate(chartId, name, OBJ_HLINE, 0, 0, price);
   ObjectSetInteger(chartId, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(chartId, name, OBJPROP_STYLE, STYLE_DOT);
   ObjectSetInteger(chartId, name, OBJPROP_WIDTH, width);
   ObjectSetInteger(chartId, name, OBJPROP_BACK, true);
   ObjectSetInteger(chartId, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(chartId, name, OBJPROP_HIDDEN, true);
}

// Top Y (pixels) of a tag centred on 'price', clamped inside the chart
int TagTopY(long chartId, double price, int boxH)
{
   long   chartH = ChartGetInteger(chartId, CHART_HEIGHT_IN_PIXELS, 0);
   double pMax   = ChartGetDouble(chartId, CHART_PRICE_MAX, 0);
   double pMin   = ChartGetDouble(chartId, CHART_PRICE_MIN, 0);
   if(chartH <= 0 || pMax <= pMin) return 0;
   double y   = (pMax - price) / (pMax - pMin) * (double)chartH;
   int    top = (int)MathRound(y - boxH / 2.0);
   int    maxTop = (int)chartH - boxH;
   if(maxTop < 0) maxTop = 0;
   if(top < 0) top = 0;
   if(top > maxTop) top = maxTop;
   return top;
}

// Tag glued to the right edge of the chart (pixel-anchored): filled box + border + centred text
void CreateRightTag(long chartId, string name, double price, string text, color fillClr, color borderClr,
                    color txtClr, int fontSize, int boxW, int boxH, int margin)
{
   string bg = name + "_BG", tx = name + "_TX";
   ObjectDelete(chartId, bg); ObjectDelete(chartId, tx);
   int top = TagTopY(chartId, price, boxH);

   ObjectCreate(chartId, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   ObjectSetInteger(chartId, bg, OBJPROP_CORNER, CORNER_RIGHT_UPPER);
   // rectangle label: the anchor is its upper-LEFT corner, so offset by the full width
   ObjectSetInteger(chartId, bg, OBJPROP_XDISTANCE, margin + boxW);
   ObjectSetInteger(chartId, bg, OBJPROP_YDISTANCE, top);
   ObjectSetInteger(chartId, bg, OBJPROP_XSIZE, boxW);
   ObjectSetInteger(chartId, bg, OBJPROP_YSIZE, boxH);
   ObjectSetInteger(chartId, bg, OBJPROP_BGCOLOR, fillClr);
   ObjectSetInteger(chartId, bg, OBJPROP_COLOR, borderClr);
   ObjectSetInteger(chartId, bg, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(chartId, bg, OBJPROP_BACK, false);
   ObjectSetInteger(chartId, bg, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(chartId, bg, OBJPROP_HIDDEN, true);
   ObjectSetInteger(chartId, bg, OBJPROP_ZORDER, 10);

   ObjectCreate(chartId, tx, OBJ_LABEL, 0, 0, 0);
   ObjectSetInteger(chartId, tx, OBJPROP_CORNER, CORNER_RIGHT_UPPER);
   ObjectSetInteger(chartId, tx, OBJPROP_ANCHOR, ANCHOR_CENTER);
   ObjectSetInteger(chartId, tx, OBJPROP_XDISTANCE, margin + boxW / 2);
   ObjectSetInteger(chartId, tx, OBJPROP_YDISTANCE, top + boxH / 2);
   ObjectSetString (chartId, tx, OBJPROP_TEXT, text);
   ObjectSetString (chartId, tx, OBJPROP_FONT, "Arial Bold");
   ObjectSetInteger(chartId, tx, OBJPROP_FONTSIZE, fontSize);
   ObjectSetInteger(chartId, tx, OBJPROP_COLOR, txtClr);
   ObjectSetInteger(chartId, tx, OBJPROP_BACK, false);
   ObjectSetInteger(chartId, tx, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(chartId, tx, OBJPROP_HIDDEN, true);
   ObjectSetInteger(chartId, tx, OBJPROP_ZORDER, 12);
}

// Re-align the tags with their price levels (price scale changes when new bars arrive / chart is scrolled)
void RepositionTags(long chartId)
{
   string nm[4] = {"WWD_PAT_TP1", "WWD_PAT_TP2", "WWD_PAT_TP3", "WWD_PAT_SL"};
   bool changed = false;
   for(int i=0; i<4; i++)
   {
      string ln = nm[i] + "_LINE", bg = nm[i] + "_BG", tx = nm[i] + "_TX";
      if(ObjectFind(chartId, ln) < 0 || ObjectFind(chartId, bg) < 0 || ObjectFind(chartId, tx) < 0) continue;
      double price = ObjectGetDouble(chartId, ln, OBJPROP_PRICE);
      int    boxH  = (int)ObjectGetInteger(chartId, bg, OBJPROP_YSIZE);
      int    top   = TagTopY(chartId, price, boxH);
      if((int)ObjectGetInteger(chartId, bg, OBJPROP_YDISTANCE) == top) continue;
      ObjectSetInteger(chartId, bg, OBJPROP_YDISTANCE, top);
      ObjectSetInteger(chartId, tx, OBJPROP_YDISTANCE, top + boxH / 2);
      changed = true;
   }
   if(changed) ChartRedraw(chartId);
}

void RepositionAllCharts()
{
   long cid = ChartFirst();
   while(cid >= 0)
   {
      if(ObjectFind(cid, "WWD_PAT_TP1_LINE") >= 0 || ObjectFind(cid, "WWD_PAT_SL_LINE") >= 0)
         RepositionTags(cid);
      cid = ChartNext(cid);
   }
}

void CreateTrend(long chartId, string name, datetime t1, double p1, datetime t2, double p2, color clr, int style, bool rayRight)
{
   if(ObjectFind(chartId, name) >= 0) ObjectDelete(chartId, name);
   ObjectCreate(chartId, name, OBJ_TREND, 0, t1, p1, t2, p2);
   ObjectSetInteger(chartId, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(chartId, name, OBJPROP_STYLE, style);
   ObjectSetInteger(chartId, name, OBJPROP_WIDTH, 2);
   ObjectSetInteger(chartId, name, OBJPROP_RAY_RIGHT, rayRight);
   ObjectSetInteger(chartId, name, OBJPROP_RAY_LEFT, false);
   ObjectSetInteger(chartId, name, OBJPROP_SELECTABLE, false);
}

void CreatePointLabel(long chartId, string name, datetime t, double price, string text, color clr)
{
   if(ObjectFind(chartId, name) >= 0) ObjectDelete(chartId, name);
   ObjectCreate(chartId, name, OBJ_TEXT, 0, t, price);
   ObjectSetString(chartId, name, OBJPROP_TEXT, text);
   ObjectSetInteger(chartId, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(chartId, name, OBJPROP_FONTSIZE, 9);
   ObjectSetInteger(chartId, name, OBJPROP_ANCHOR, ANCHOR_LOWER);
   ObjectSetInteger(chartId, name, OBJPROP_SELECTABLE, false);
}
//+------------------------------------------------------------------+

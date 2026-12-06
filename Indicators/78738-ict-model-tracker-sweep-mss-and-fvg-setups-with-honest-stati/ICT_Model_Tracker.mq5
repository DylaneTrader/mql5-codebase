//+------------------------------------------------------------------+
//|                                            ICT_Model_Tracker.mq5 |
//|                                                  SantiagoAlarcon |
//|                    https://www.mql5.com/en/users/santiagoalarcon |
//+------------------------------------------------------------------+
#property copyright   "SantiagoAlarcon"
#property link        "https://www.mql5.com/en/users/santiagoalarcon"
#property version     "1.05"
#property description "ICT Model Tracker: killzone liquidity sweep, then MSS with displacement (A) or iFVG (B), then a retrace entry with SL and TP."
#property description "Indicator only: it never trades. Closed bars only, never repaints. Alerts, EA buffers and a worst-case statistics panel."
#property indicator_chart_window
#property indicator_buffers 12
#property indicator_plots   12

//+------------------------------------------------------------------+
//| How it works (closed bars only, processed oldest to newest)      |
//|  1. Liquidity: previous day, Asian and London range highs and    |
//|     lows, plus swing highs and lows, stay live until traded.     |
//|  2. Sweep: inside a killzone (New York time) a bar trades        |
//|     through a live level. A swept high opens a short setup, a    |
//|     swept low a long one.                                        |
//|  3. Confirmation within InpMaxBarsToConfirm bars:                |
//|     A - a close beyond the last swing before the sweep extreme   |
//|         (MSS) and a displacement candle that leaves an FVG;      |
//|     B - a displacement candle closes through an opposite FVG     |
//|         formed into the sweep (iFVG).                            |
//|  4. Order: a limit at the zone edge (or its 50%), SL beyond the  |
//|     sweep extreme, TP at the nearest opposite liquidity at least |
//|     InpMinRR away, or InpFixedRR when there is none.             |
//|  5. Outcome: TP, SL, time exit, expiry or miss, resolved with    |
//|     the simulated spread and the worst case on ambiguous bars.   |
//| Long and short setups are tracked separately and can be live at  |
//| the same time: this is a measuring tool, not a trading system.   |
//| Buffers 0-9 hold one value per event and never change later:     |
//|  0 signal (+1 long, -1 short), 1 entry, 2 SL, 3 TP,              |
//|  4/5 long/short order (1 filled, 0 cancelled),                   |
//|  6/7 long/short result in R, 8/9 level swept by a short/long.    |
//| Buffers 10/11 are the chart arrows.                              |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Enums                                                            |
//+------------------------------------------------------------------+
enum ENUM_ICT_MODEL
  {
   MODEL_A    = 0,   // A: MSS + displacement FVG
   MODEL_B    = 1,   // B: iFVG (inversion)
   MODEL_BOTH = 2    // A and B, first confirmation wins
  };

enum ENUM_ENTRY_MODE
  {
   ENTRY_PROXIMAL = 0, // Proximal edge of the zone
   ENTRY_CE       = 1  // Consequent encroachment (50%)
  };

enum ENUM_TP_MODE
  {
   TP_LIQUIDITY = 0, // Nearest opposing liquidity
   TP_FIXED_R   = 1  // Fixed R multiple
  };

enum ENUM_SERVER_TZ
  {
   TZ_NY_PLUS7 = 0, // New York + 7h (GMT+2/+3 on US DST)
   TZ_EU_DST   = 1, // GMT+X with European DST
   TZ_FIXED    = 2  // GMT+X without DST
  };

enum ENUM_BIAS_MODE
  {
   BIAS_OFF      = 0, // Off
   BIAS_HTF      = 1, // HTF market structure
   BIAS_MIDNIGHT = 2  // New York midnight open
  };

//+------------------------------------------------------------------+
//| Inputs                                                           |
//| Note for EA developers: in iCustom/IndicatorCreate every         |
//| "input group" counts as one string parameter (max 64 in total).  |
//+------------------------------------------------------------------+
input group "Model"
input ENUM_ICT_MODEL   InpModel             = MODEL_A;        // Confirmation model
input int              InpMSSStrength       = 1;              // MSS reference swing strength (1 = 3 candles)
input int              InpMaxBarsToConfirm  = 12;             // Max bars from sweep to confirmation
input double           InpDispBodyATR       = 1.0;            // Displacement candle min body (x ATR)
input double           InpMinFVGATR         = 0.15;           // Min FVG size (x ATR)
input int              InpIFVGLookback      = 20;             // iFVG: bars before the sweep to search

input group "Entry, SL and TP"
input ENUM_ENTRY_MODE  InpEntryMode         = ENTRY_PROXIMAL; // Entry price
input int              InpMaxBarsToEntry    = 12;             // Max bars to fill the limit order
input double           InpSLBufferATR       = 0.10;           // SL beyond the sweep extreme (x ATR)
input ENUM_TP_MODE     InpTPMode            = TP_LIQUIDITY;   // Take profit
input double           InpMinRR             = 1.0;            // Liquidity TP: min distance (x risk)
input double           InpFixedRR           = 2.0;            // Fixed and fallback TP (x risk)
input string           InpTimeExitNY        = "16:00";        // Time exit, NY time (empty = off)

input group "Liquidity"
input bool             InpUsePrevDay        = true;           // Previous day high / low
input bool             InpUseAsia           = true;           // Asian range high / low
input string           InpAsiaStart         = "20:00";        // Asian range start (NY)
input string           InpAsiaEnd           = "00:00";        // Asian range end (NY)
input bool             InpUseLondon         = true;           // London range high / low (02:00-05:00 NY)
input bool             InpUseSwings         = true;           // Swing highs / lows
input int              InpLiqSwingStrength  = 3;              // Swing strength
input int              InpLiqLookback       = 200;            // Max swing age (bars)

input group "Killzones (New York time)"
input bool             InpKZ1On             = true;           // London killzone
input string           InpKZ1Start          = "02:00";        // London start
input string           InpKZ1End            = "05:00";        // London end
input bool             InpKZ2On             = true;           // NY AM killzone
input string           InpKZ2Start          = "08:30";        // NY AM start
input string           InpKZ2End            = "11:00";        // NY AM end
input bool             InpKZ3On             = true;           // NY PM killzone
input string           InpKZ3Start          = "13:30";        // NY PM start
input string           InpKZ3End            = "16:00";        // NY PM end

input group "Server time"
input ENUM_SERVER_TZ   InpServerTZ          = TZ_NY_PLUS7;    // Broker server time
input int              InpServerGMTWinter   = 2;              // Server GMT offset in winter (EU DST / fixed)

input group "HTF bias"
input ENUM_BIAS_MODE   InpBias              = BIAS_OFF;       // Bias filter
input ENUM_TIMEFRAMES  InpBiasTF            = PERIOD_H1;      // Structure timeframe (H1 to D1)
input int              InpBiasSwingStrength = 2;              // HTF swing strength

input group "Statistics"
input int              InpHistoryDays       = 120;            // Days processed
input int              InpSpreadPoints      = -1;             // Simulation spread, points (-1 = median, 0 = none)
input bool             InpExportCSV         = false;          // Export events to CSV (Common Files folder)
input string           InpExportFile        = "";             // CSV file name (empty = ICTMT_<symbol>_<TF>.csv)

input group "Alerts"
input bool             InpAlertSweep        = false;          // Alert on sweep
input bool             InpAlertSetup        = true;           // Alert on setup
input bool             InpAlertFill         = true;           // Alert on fill
input bool             InpAlertResult       = false;          // Alert on result
input bool             InpAlertPopup        = true;           // Popup
input bool             InpAlertSound        = false;          // Sound
input bool             InpAlertPush         = false;          // Push notification
input bool             InpAlertEmail        = false;          // Email

input group "Drawing"
input int              InpDrawDays          = 10;             // Days drawn
input bool             InpShowKZ            = true;           // Killzone boxes
input bool             InpShowLiquidity     = true;           // Session liquidity levels
input bool             InpShowSwingLevels   = false;          // Swing liquidity levels
input bool             InpShowAllSweeps     = false;          // Sweeps that gave no setup (small gray marks)
input bool             InpShowPanel         = true;           // Statistics panel
input ENUM_BASE_CORNER InpPanelCorner       = CORNER_LEFT_UPPER; // Panel corner
input color            InpColSetup          = clrDodgerBlue;  // Setup structure (sweep, MSS, FVG, iFVG)
input color            InpColBuy            = clrLimeGreen;   // Buy arrow and entry line
input color            InpColSell           = clrRed;         // Sell arrow and entry line
input color            InpColTarget         = clrLimeGreen;   // Target zone
input color            InpColRisk           = clrRed;         // Risk zone
input int              InpZoneShade         = 25;             // Zone shading (% of the color over the background)
input color            InpColLiquidity      = clrGoldenrod;   // Liquidity color
input color            InpColKZ             = clrSlateGray;   // Killzone color
input color            InpColPanel          = clrSilver;      // Panel text color

//+------------------------------------------------------------------+
//| Constants                                                        |
//+------------------------------------------------------------------+
#define PFX        "ICTMT_"
#define LT_PD      0
#define LT_LON     1
#define LT_ASIA    2
#define LT_SWING   3
#define ST_NONE    0
#define ST_WAIT    1
#define ST_PENDING 2
#define ST_OPEN    3
#define OC_TP      1
#define OC_SL      2
#define OC_TIME    3
#define D_LONG     0
#define D_SHORT    1

//+------------------------------------------------------------------+
//| Buffers (EA contract: 0-9; arrows: 10-11)                        |
//+------------------------------------------------------------------+
double BufSignal[];
double BufEntry[];
double BufSL[];
double BufTP[];
double BufLongOrder[];
double BufShortOrder[];
double BufLongR[];
double BufShortR[];
double BufBSL[];
double BufSSL[];
double BufArrUp[];
double BufArrDn[];

//+------------------------------------------------------------------+
//| Structures                                                       |
//+------------------------------------------------------------------+
struct SLevel
  {
   double            price;
   int               type;
   bool              isHigh;
   bool              alive;
   int               bar;
   string            obj;
  };

struct SSetup
  {
   int               id;
   int               state;
   int               sIdx;
   int               kz;
   int               sweptType;
   double            sweptPrice;
   int               sweptBar;
   int               tpType;
   int               tpBar;
   double            E;
   int               eIdx;
   bool              mssDone;
   bool              mssFailed;
   int               cIdx;
   double            R;
   int               rIdx;
   datetime          exitNY;
   int               model;
   int               confIdx;
   int               zoneK;
   double            zoneLo;
   double            zoneHi;
   double            entry;
   double            sl;
   double            tp;
   double            risk;
   double            plannedR;
   bool              tpFallback;
   bool              drawn;
   bool              cut;
  };

struct STrade
  {
   int               dir;
   int               kz;
   int               model;
   int               outcome;
   double            r;
  };

struct SSession
  {
   bool              active;
   bool              partial;
   long              key;
   double            hi;
   double            lo;
   int               hiBar;
   int               loBar;
  };

struct SStats
  {
   int               trades;
   int               wins;
   int               maxStreak;
   double            sum;
   double            pos;
   double            neg;
   double            mdd;
  };

//+------------------------------------------------------------------+
//| Globals                                                          |
//+------------------------------------------------------------------+
datetime g_t[];
double   g_o[];
double   g_h[];
double   g_l[];
double   g_c[];
double   g_atr[];
datetime g_ny[];
int      g_nyMin[];
int      g_kzOf[];

SLevel   g_lv[];
SSetup   g_su[2];
STrade   g_tr[];
SSession g_day;
SSession g_asia;
SSession g_lon;

int      g_cur      = -1;
int      g_startIdx = -1;
int      g_lastIdx  = -1;
datetime g_lastTime = 0;
datetime g_drawFrom = 0;
double   g_S        = 0.0;
bool     g_alerts   = false;
int      g_setupId  = 0;
int      g_objId    = 0;
bool     g_pdReady  = false;
int      g_period   = 300;
color    g_bgSeen   = clrNONE;

int      g_kzOn[3];
int      g_kzS[3];
int      g_kzE[3];
string   g_kzName[3] = {"London", "NY AM", "NY PM"};
int      g_asiaS   = 1200;
int      g_asiaE   = 0;
int      g_lonS    = 120;
int      g_lonE    = 300;
int      g_exitMin = 960;

bool     g_htfOK   = false;
int      g_htfP    = 3600;
double   g_hh[];
double   g_hl[];
double   g_hc[];
bool     g_htfHas  = false;
long     g_htfKey  = 0;
double   g_htfH    = 0.0;
double   g_htfL    = 0.0;
double   g_htfC    = 0.0;
int      g_htfBias = 0;
double   g_htfSH   = 0.0;
double   g_htfSL   = 0.0;
bool     g_htfSHok = false;
bool     g_htfSLok = false;

long     g_midDay  = -1;
double   g_midOpen = 0.0;
bool     g_midOK   = false;

int      g_boxKz   = -1;
long     g_boxDay  = -1;
string   g_boxObj  = "";
double   g_boxHi   = 0.0;
double   g_boxLo   = 0.0;

int      g_nSetups   = 0;
int      g_nMissed   = 0;
int      g_nExpired  = 0;
int      g_nWorst    = 0;
int      g_nNoConf   = 0;
int      g_nConflict = 0;
int      g_nBias     = 0;

int      g_csv = INVALID_HANDLE;

int      g_dstYear[];
datetime g_usS[];
datetime g_usE[];
datetime g_euS[];
datetime g_euE[];

//+------------------------------------------------------------------+
//| Time: server -> New York                                         |
//+------------------------------------------------------------------+
datetime NthSunday(const int year, const int mon, const int n)
  {
   MqlDateTime s;
   ZeroMemory(s);
   s.year = year;
   s.mon  = mon;
   s.day  = 1;
   datetime first = StructToTime(s);
   MqlDateTime f;
   TimeToStruct(first, f);
   int offset = (7 - f.day_of_week) % 7;
   return first + (offset + 7 * (n - 1)) * 86400;
  }

datetime LastSunday(const int year, const int mon)
  {
   MqlDateTime s;
   ZeroMemory(s);
   s.year = (mon == 12) ? year + 1 : year;
   s.mon  = (mon == 12) ? 1 : mon + 1;
   s.day  = 1;
   datetime last = StructToTime(s) - 86400;
   MqlDateTime l;
   TimeToStruct(last, l);
   return last - l.day_of_week * 86400;
  }

int DstSlot(const int year)
  {
   int n = ArraySize(g_dstYear);
   for(int i = 0; i < n; i++)
      if(g_dstYear[i] == year)
         return i;
   ArrayResize(g_dstYear, n + 1);
   ArrayResize(g_usS, n + 1);
   ArrayResize(g_usE, n + 1);
   ArrayResize(g_euS, n + 1);
   ArrayResize(g_euE, n + 1);
   g_dstYear[n] = year;
   g_usS[n] = NthSunday(year, 3, 2) + 7 * 3600;   // 02:00 EST
   g_usE[n] = NthSunday(year, 11, 1) + 6 * 3600;  // 02:00 EDT
   g_euS[n] = LastSunday(year, 3) + 3600;         // 01:00 UTC
   g_euE[n] = LastSunday(year, 10) + 3600;        // 01:00 UTC
   return n;
  }

bool IsUSDst(const datetime utc)
  {
   MqlDateTime s;
   TimeToStruct(utc, s);
   int k = DstSlot(s.year);
   return (utc >= g_usS[k] && utc < g_usE[k]);
  }

bool IsEUDst(const datetime utc)
  {
   MqlDateTime s;
   TimeToStruct(utc, s);
   int k = DstSlot(s.year);
   return (utc >= g_euS[k] && utc < g_euE[k]);
  }

datetime ServerToNY(const datetime srv)
  {
   if(InpServerTZ == TZ_NY_PLUS7)
      return srv - 7 * 3600;
   datetime utc = srv - InpServerGMTWinter * 3600;
   if(InpServerTZ == TZ_EU_DST && IsEUDst(utc))
      utc -= 3600;
   return utc - 5 * 3600 + (IsUSDst(utc) ? 3600 : 0);
  }

//+------------------------------------------------------------------+
//| Small helpers                                                    |
//+------------------------------------------------------------------+
int ParseHHMM(const string txt)
  {
   string s = txt;
   StringTrimLeft(s);
   StringTrimRight(s);
   int p = StringFind(s, ":");
   if(p < 1)
      return -1;
   int h = (int)StringToInteger(StringSubstr(s, 0, p));
   int m = (int)StringToInteger(StringSubstr(s, p + 1));
   if(h < 0 || h > 23 || m < 0 || m > 59)
      return -1;
   return h * 60 + m;
  }

bool IsBlank(const string txt)
  {
   string s = txt;
   StringTrimLeft(s);
   StringTrimRight(s);
   return (StringLen(s) == 0);
  }

bool InWin(const int minute, const int s, const int e)
  {
   if(s < 0 || e < 0 || s == e)
      return false;
   if(s < e)
      return (minute >= s && minute < e);
   return (minute >= s || minute < e);
  }

int DirOf(const int d)
  {
   return (d == D_LONG) ? 1 : -1;
  }

string Px(const double p)
  {
   return DoubleToString(NormalizeDouble(p, _Digits), _Digits);  // same rounding as the EA buffers
  }

string FormatR(const double r)
  {
   return (r >= 0.0 ? "+" : "") + DoubleToString(r, 2) + "R";
  }

string TFName()
  {
   return StringSubstr(EnumToString((ENUM_TIMEFRAMES)_Period), 7);
  }

string KZName(const int k)
  {
   return (k >= 0 && k < 3) ? g_kzName[k] : "-";
  }

string LevelName(const int type, const bool isHigh)
  {
   if(type == LT_PD)
      return isHigh ? "PDH" : "PDL";
   if(type == LT_LON)
      return isHigh ? "London H" : "London L";
   if(type == LT_ASIA)
      return isHigh ? "Asia H" : "Asia L";
   return isHigh ? "Swing H" : "Swing L";
  }

string TZName()
  {
   if(InpServerTZ == TZ_NY_PLUS7)
      return "NY+7";
   return StringFormat("GMT%+d%s", InpServerGMTWinter, (InpServerTZ == TZ_EU_DST) ? " EU DST" : "");
  }

//+------------------------------------------------------------------+
//| Data copy (closed bars, chronological)                           |
//+------------------------------------------------------------------+
void EnsureSize(const int n)
  {
   if(ArraySize(g_t) >= n)
      return;
   ArrayResize(g_t, n, 10000);
   ArrayResize(g_o, n, 10000);
   ArrayResize(g_h, n, 10000);
   ArrayResize(g_l, n, 10000);
   ArrayResize(g_c, n, 10000);
   ArrayResize(g_atr, n, 10000);
   ArrayResize(g_ny, n, 10000);
   ArrayResize(g_nyMin, n, 10000);
   ArrayResize(g_kzOf, n, 10000);
  }

void CopyRange(const int from, const int to, const datetime &time[], const double &open[],
               const double &high[], const double &low[], const double &close[])
  {
   EnsureSize(to + 1);
   for(int i = from; i <= to; i++)
     {
      g_t[i]     = time[i];
      g_o[i]     = open[i];
      g_h[i]     = high[i];
      g_l[i]     = low[i];
      g_c[i]     = close[i];
      g_ny[i]    = ServerToNY(time[i]);
      g_nyMin[i] = (int)(((long)g_ny[i] % 86400) / 60);
      g_kzOf[i]  = -1;
      for(int k = 0; k < 3; k++)
         if(g_kzOn[k] != 0 && InWin(g_nyMin[i], g_kzS[k], g_kzE[k]))
           {
            g_kzOf[i] = k;
            break;
           }
      // ATR(i): simple mean of the true range of the 14 bars before i
      g_atr[i] = 0.0;
      if(i >= 15)
        {
         double sum = 0.0;
         for(int j = i - 14; j < i; j++)
            sum += MathMax(g_h[j], g_c[j - 1]) - MathMin(g_l[j], g_c[j - 1]);
         g_atr[i] = sum / 14.0;
        }
     }
  }

double MedianSpread(const int &spread[], const int from, const int to)
  {
   int cnt = to - from + 1;
   if(cnt <= 0)
      return 0.0;
   int tmp[];
   ArrayResize(tmp, cnt);
   for(int i = 0; i < cnt; i++)
      tmp[i] = spread[from + i];
   ArraySort(tmp);
   if(cnt % 2 == 1)
      return (double)tmp[cnt / 2];
   return (tmp[cnt / 2 - 1] + tmp[cnt / 2]) / 2.0;
  }

//+------------------------------------------------------------------+
//| Drawing primitives                                               |
//+------------------------------------------------------------------+
void SetCommon(const string nm)
  {
   ObjectSetInteger(0, nm, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, nm, OBJPROP_HIDDEN, true);
  }

void MakeTrend(const string nm, const datetime t1, const double p1, const datetime t2, const double p2,
               const color c, const ENUM_LINE_STYLE st)
  {
   if(ObjectFind(0, nm) < 0 && !ObjectCreate(0, nm, OBJ_TREND, 0, t1, p1, t2, p2))
      return;
   ObjectSetInteger(0, nm, OBJPROP_COLOR, c);
   ObjectSetInteger(0, nm, OBJPROP_STYLE, st);
   ObjectSetInteger(0, nm, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, nm, OBJPROP_RAY_RIGHT, false);
   SetCommon(nm);
  }

void MakeText(const string nm, const datetime t, const double p, const string txt, const color c,
              const ENUM_ANCHOR_POINT a)
  {
   if(ObjectFind(0, nm) < 0 && !ObjectCreate(0, nm, OBJ_TEXT, 0, t, p))
      return;
   ObjectSetString(0, nm, OBJPROP_TEXT, txt);
   ObjectSetString(0, nm, OBJPROP_FONT, "Arial");
   ObjectSetInteger(0, nm, OBJPROP_FONTSIZE, 7);
   ObjectSetInteger(0, nm, OBJPROP_COLOR, c);
   ObjectSetInteger(0, nm, OBJPROP_ANCHOR, a);
   SetCommon(nm);
  }

void MakeRect(const string nm, const datetime t1, const double p1, const datetime t2, const double p2,
              const color c)
  {
   if(ObjectFind(0, nm) < 0 && !ObjectCreate(0, nm, OBJ_RECTANGLE, 0, t1, p1, t2, p2))
      return;
   ObjectSetInteger(0, nm, OBJPROP_COLOR, c);
   ObjectSetInteger(0, nm, OBJPROP_FILL, false);
   ObjectSetInteger(0, nm, OBJPROP_BACK, true);
   ObjectSetInteger(0, nm, OBJPROP_WIDTH, 1);
   SetCommon(nm);
  }

//+------------------------------------------------------------------+
//| Liquidity levels                                                 |
//+------------------------------------------------------------------+
void KillLevel(const int i, const int t)
  {
   g_lv[i].alive = false;
   if(g_lv[i].obj != "" && ObjectFind(0, g_lv[i].obj) >= 0)
     {
      ObjectSetInteger(0, g_lv[i].obj, OBJPROP_RAY_RIGHT, false);
      ObjectSetInteger(0, g_lv[i].obj, OBJPROP_TIME, 1, (long)g_t[t]);
     }
  }

void AddLevel(const double price, const int type, const bool isHigh, const int bar, const int t)
  {
   int n = ArraySize(g_lv);
   if(type != LT_SWING)
      for(int i = 0; i < n; i++)
         if(g_lv[i].alive && g_lv[i].type == type && g_lv[i].isHigh == isHigh)
            KillLevel(i, t);
   ArrayResize(g_lv, n + 1, 256);
   g_lv[n].price  = price;
   g_lv[n].type   = type;
   g_lv[n].isHigh = isHigh;
   g_lv[n].alive  = true;
   g_lv[n].bar    = bar;
   g_lv[n].obj    = "";
   bool show = InpShowLiquidity && (type != LT_SWING || InpShowSwingLevels);
   if(!show || g_t[t] < g_drawFrom)
      return;
   string nm = PFX + "L" + IntegerToString(++g_objId);
   if(!ObjectCreate(0, nm, OBJ_TREND, 0, g_t[bar], price, g_t[t], price))
      return;
   ObjectSetInteger(0, nm, OBJPROP_COLOR, InpColLiquidity);
   ObjectSetInteger(0, nm, OBJPROP_STYLE, (type == LT_SWING) ? STYLE_DOT : STYLE_SOLID);
   ObjectSetInteger(0, nm, OBJPROP_RAY_RIGHT, true);
   ObjectSetInteger(0, nm, OBJPROP_BACK, true);
   ObjectSetString(0, nm, OBJPROP_TOOLTIP, LevelName(type, isHigh) + " " + Px(price));
   SetCommon(nm);
   g_lv[n].obj = nm;
   if(type != LT_SWING)
      MakeText(nm + "t", g_t[bar], price, LevelName(type, isHigh), InpColLiquidity,
               isHigh ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER);
  }

void CompactLevels()
  {
   int n = ArraySize(g_lv);
   if(n < 300)
      return;
   int w = 0;
   for(int i = 0; i < n; i++)
      if(g_lv[i].alive)
        {
         if(w != i)
            g_lv[w] = g_lv[i];
         w++;
        }
   ArrayResize(g_lv, w, 256);
  }

//+------------------------------------------------------------------+
//| Structure primitives (never read beyond the current bar)         |
//+------------------------------------------------------------------+
bool IsSwingHigh(const int j, const int n)
  {
   if(j - n < 0 || j + n > g_cur)
      return false;
   for(int k = 1; k <= n; k++)
      if(g_h[j - k] >= g_h[j] || g_h[j + k] > g_h[j])
         return false;
   return true;
  }

bool IsSwingLow(const int j, const int n)
  {
   if(j - n < 0 || j + n > g_cur)
      return false;
   for(int k = 1; k <= n; k++)
      if(g_l[j - k] <= g_l[j] || g_l[j + k] < g_l[j])
         return false;
   return true;
  }

bool BearFVG(const int k)
  {
   return (k >= 1 && k + 1 <= g_cur && g_l[k - 1] > g_h[k + 1]);
  }

bool BullFVG(const int k)
  {
   return (k >= 1 && k + 1 <= g_cur && g_h[k - 1] < g_l[k + 1]);
  }

//+------------------------------------------------------------------+
//| Sessions: previous day, Asia, London                             |
//+------------------------------------------------------------------+
long DayKey(const int i)
  {
   return ((long)g_ny[i] + 7 * 3600) / 86400;    // trading day from 17:00 NY
  }

long SessKey(const int i, const int s, const int e)
  {
   long d = (long)g_ny[i] / 86400;
   if(s > e && g_nyMin[i] < e)
      d--;
   return d;
  }

void Accumulate(SSession &ss, const int t, const long key)
  {
   if(!ss.active)
     {
      ss.active  = true;
      ss.partial = (t == g_startIdx);
      ss.key     = key;
      ss.hi      = g_h[t];
      ss.lo      = g_l[t];
      ss.hiBar   = t;
      ss.loBar   = t;
      return;
     }
   if(g_h[t] > ss.hi)
     {
      ss.hi    = g_h[t];
      ss.hiBar = t;
     }
   if(g_l[t] < ss.lo)
     {
      ss.lo    = g_l[t];
      ss.loBar = t;
     }
  }

void CloseSession(SSession &ss, const bool use, const int type, const int t)
  {
   if(!ss.partial && use)
     {
      AddLevel(ss.hi, type, true, ss.hiBar, t);
      AddLevel(ss.lo, type, false, ss.loBar, t);
     }
   ss.active = false;
  }

void RegisterLevels(const int t)
  {
   if(g_day.active && DayKey(t) != g_day.key)
     {
      if(!g_day.partial)
         g_pdReady = true;
      CloseSession(g_day, InpUsePrevDay, LT_PD, t);
     }
   if(g_asia.active && (!InWin(g_nyMin[t], g_asiaS, g_asiaE) || SessKey(t, g_asiaS, g_asiaE) != g_asia.key))
      CloseSession(g_asia, InpUseAsia, LT_ASIA, t);
   if(g_lon.active && (!InWin(g_nyMin[t], g_lonS, g_lonE) || SessKey(t, g_lonS, g_lonE) != g_lon.key))
      CloseSession(g_lon, InpUseLondon, LT_LON, t);
   if(InpUseSwings)
     {
      int n = InpLiqSwingStrength;
      int j = t - 1 - n;                        // confirmed at the close of t-1
      if(IsSwingHigh(j, n))
         AddLevel(g_h[j], LT_SWING, true, j, t);
      if(IsSwingLow(j, n))
         AddLevel(g_l[j], LT_SWING, false, j, t);
      int sz = ArraySize(g_lv);
      for(int i = 0; i < sz; i++)
         if(g_lv[i].alive && g_lv[i].type == LT_SWING && g_lv[i].bar < t - InpLiqLookback)
            KillLevel(i, t);
     }
  }

void UpdateSessions(const int t)
  {
   Accumulate(g_day, t, DayKey(t));
   if(InWin(g_nyMin[t], g_asiaS, g_asiaE))
      Accumulate(g_asia, t, SessKey(t, g_asiaS, g_asiaE));
   if(InWin(g_nyMin[t], g_lonS, g_lonE))
      Accumulate(g_lon, t, SessKey(t, g_lonS, g_lonE));
  }

//+------------------------------------------------------------------+
//| Bias context                                                     |
//+------------------------------------------------------------------+
void FinalizeHTF()
  {
   if(!g_htfHas)
      return;
   int n = ArraySize(g_hh);
   ArrayResize(g_hh, n + 1, 1000);
   ArrayResize(g_hl, n + 1, 1000);
   ArrayResize(g_hc, n + 1, 1000);
   g_hh[n] = g_htfH;
   g_hl[n] = g_htfL;
   g_hc[n] = g_htfC;
   if(g_htfSHok && g_htfC > g_htfSH)
      g_htfBias = 1;
   if(g_htfSLok && g_htfC < g_htfSL)
      g_htfBias = -1;
   int m = InpBiasSwingStrength;
   int j = n - m;
   if(j - m >= 0)
     {
      bool isSH = true, isSL = true;
      for(int q = 1; q <= m; q++)
        {
         if(g_hh[j - q] >= g_hh[j] || g_hh[j + q] > g_hh[j])
            isSH = false;
         if(g_hl[j - q] <= g_hl[j] || g_hl[j + q] < g_hl[j])
            isSL = false;
        }
      if(isSH)
        {
         g_htfSH   = g_hh[j];
         g_htfSHok = true;
        }
      if(isSL)
        {
         g_htfSL   = g_hl[j];
         g_htfSLok = true;
        }
     }
   g_htfHas = false;
  }

void StepHTF(const int t)
  {
   if(!g_htfOK)
      return;
   long key = (long)g_t[t] / g_htfP;
   if(g_htfHas && key != g_htfKey)
      FinalizeHTF();
   if(!g_htfHas)
     {
      g_htfHas = true;
      g_htfKey = key;
      g_htfH   = g_h[t];
      g_htfL   = g_l[t];
      g_htfC   = g_c[t];
     }
   else
     {
      if(g_h[t] > g_htfH)
         g_htfH = g_h[t];
      if(g_l[t] < g_htfL)
         g_htfL = g_l[t];
      g_htfC = g_c[t];
     }
   if((long)g_t[t] + g_period >= (key + 1) * g_htfP)
      FinalizeHTF();                            // HTF bar complete at the close of t
  }

void StepMidnight(const int t)
  {
   long day = (long)g_ny[t] / 86400;
   if(day != g_midDay)
     {
      g_midDay  = day;
      g_midOpen = g_o[t];
      g_midOK   = (t != g_startIdx);
     }
  }

bool BiasAllows(const int dir, const double E)
  {
   if(InpBias == BIAS_HTF)
      return g_htfOK ? (g_htfBias == dir) : true;
   if(InpBias == BIAS_MIDNIGHT)
     {
      if(!g_midOK)
         return false;
      return (dir < 0) ? (E > g_midOpen) : (E < g_midOpen);
     }
   return true;
  }

//+------------------------------------------------------------------+
//| Statistics                                                       |
//+------------------------------------------------------------------+
void ComputeStats(SStats &st)
  {
   ZeroMemory(st);
   int n = ArraySize(g_tr);
   st.trades = n;
   int    streak = 0;
   double cum = 0.0, peak = 0.0;
   for(int i = 0; i < n; i++)
     {
      double r = g_tr[i].r;
      st.sum += r;
      if(r > 0.0)
        {
         st.wins++;
         st.pos += r;
        }
      if(r < 0.0)
        {
         st.neg -= r;
         streak++;
         if(streak > st.maxStreak)
            st.maxStreak = streak;
        }
      else
         streak = 0;
      cum += r;
      if(cum > peak)
         peak = cum;
      if(peak - cum > st.mdd)
         st.mdd = peak - cum;
     }
  }

//+------------------------------------------------------------------+
//| Alerts and CSV                                                   |
//+------------------------------------------------------------------+
void Notify(const string msg)
  {
   if(!g_alerts)
      return;
   if(InpAlertPopup)
      Alert(msg);
   if(InpAlertSound)
      PlaySound("alert.wav");
   if(InpAlertPush)
      SendNotification(msg);
   if(InpAlertEmail)
      SendMail("ICT Model Tracker", msg);
  }

string Head(const int dir)
  {
   return "ICT Model Tracker | " + _Symbol + " " + TFName() + " | " + (dir > 0 ? "LONG" : "SHORT");
  }

void CsvOpen(const int last)
  {
   if(!InpExportCSV)
      return;
   string fn = IsBlank(InpExportFile) ? "ICTMT_" + _Symbol + "_" + TFName() + ".csv" : InpExportFile;
   int slash = -1;
   for(int i = StringLen(fn) - 1; i >= 0; i--)
     {
      ushort ch = StringGetCharacter(fn, i);
      if(ch == '\\' || ch == '/')
        {
         slash = i;
         break;
        }
     }
   if(slash > 0)
      FolderCreate(StringSubstr(fn, 0, slash), FILE_COMMON);
   g_csv = FileOpen(fn, FILE_WRITE | FILE_CSV | FILE_ANSI | FILE_SHARE_READ | FILE_COMMON, ',');
   if(g_csv == INVALID_HANDLE)
     {
      PrintFormat("ICT Model Tracker: cannot open %s in Common\\Files (error %d)", fn, GetLastError());
      return;
     }
   FileWrite(g_csv, "META", "version=1.05", "symbol=" + _Symbol, "tf=" + TFName(),
             "window_start=" + TimeToString(g_t[g_startIdx], TIME_DATE | TIME_MINUTES),
             "last_bar=" + TimeToString(g_t[last], TIME_DATE | TIME_MINUTES),
             "spread_points=" + DoubleToString(g_S / _Point, 1), "point=" + DoubleToString(_Point, 8),
             "digits=" + IntegerToString(_Digits), "server_tz=" + TZName(),
             "history_days=" + IntegerToString(InpHistoryDays), "model=" + IntegerToString((int)InpModel),
             "mss_strength=" + IntegerToString(InpMSSStrength), "max_confirm=" + IntegerToString(InpMaxBarsToConfirm),
             "disp_body_atr=" + DoubleToString(InpDispBodyATR, 6), "min_fvg_atr=" + DoubleToString(InpMinFVGATR, 6),
             "ifvg_lookback=" + IntegerToString(InpIFVGLookback), "entry_mode=" + IntegerToString((int)InpEntryMode),
             "max_entry=" + IntegerToString(InpMaxBarsToEntry), "sl_buffer_atr=" + DoubleToString(InpSLBufferATR, 6),
             "tp_mode=" + IntegerToString((int)InpTPMode), "min_rr=" + DoubleToString(InpMinRR, 6),
             "fixed_rr=" + DoubleToString(InpFixedRR, 6), "time_exit=" + InpTimeExitNY,
             "use_prev_day=" + (InpUsePrevDay ? "1" : "0"), "use_asia=" + (InpUseAsia ? "1" : "0"),
             "asia=" + InpAsiaStart + "|" + InpAsiaEnd, "use_london=" + (InpUseLondon ? "1" : "0"),
             "use_swings=" + (InpUseSwings ? "1" : "0"), "liq_strength=" + IntegerToString(InpLiqSwingStrength),
             "liq_lookback=" + IntegerToString(InpLiqLookback),
             "kz1=" + (InpKZ1On ? "1" : "0") + "|" + InpKZ1Start + "|" + InpKZ1End,
             "kz2=" + (InpKZ2On ? "1" : "0") + "|" + InpKZ2Start + "|" + InpKZ2End,
             "kz3=" + (InpKZ3On ? "1" : "0") + "|" + InpKZ3Start + "|" + InpKZ3End,
             "bias=" + IntegerToString((int)InpBias), "bias_tf_sec=" + IntegerToString(PeriodSeconds(InpBiasTF)),
             "bias_strength=" + IntegerToString(InpBiasSwingStrength), "spread_input=" + IntegerToString(InpSpreadPoints));
   FileWrite(g_csv, "time_server", "time_ny", "event", "setup_id", "dir", "killzone", "model", "swept",
             "swept_price", "E", "entry", "sl", "tp", "zone_lo", "zone_hi", "R");
  }

void CsvEvent(const string ev, const SSetup &s, const int dir, const int t, const double r)
  {
   if(g_csv == INVALID_HANDLE)
      return;
   string model = (s.model == 0) ? "A" : ((s.model == 1) ? "B" : "");
   FileWrite(g_csv, TimeToString(g_t[t], TIME_DATE | TIME_MINUTES), TimeToString(g_ny[t], TIME_DATE | TIME_MINUTES),
             ev, IntegerToString(s.id), (dir > 0 ? "LONG" : "SHORT"), KZName(s.kz), model,
             LevelName(s.sweptType, dir < 0), Px(s.sweptPrice), Px(s.E), Px(s.entry), Px(s.sl), Px(s.tp),
             Px(s.zoneLo), Px(s.zoneHi), DoubleToString(r, 4));
  }

void CsvStats(const string tag)
  {
   if(g_csv == INVALID_HANDLE || g_lastIdx < 0)
      return;
   SStats st;
   ComputeStats(st);
   FileWrite(g_csv, tag, "setups=" + IntegerToString(g_nSetups), "trades=" + IntegerToString(st.trades),
             "wins=" + IntegerToString(st.wins), "sumR=" + DoubleToString(st.sum, 6),
             "posR=" + DoubleToString(st.pos, 6), "negR=" + DoubleToString(st.neg, 6),
             "maxLossStreak=" + IntegerToString(st.maxStreak), "maxDDR=" + DoubleToString(st.mdd, 6),
             "missed=" + IntegerToString(g_nMissed), "expired=" + IntegerToString(g_nExpired),
             "worstCase=" + IntegerToString(g_nWorst), "noconf=" + IntegerToString(g_nNoConf),
             "conflict=" + IntegerToString(g_nConflict), "bias=" + IntegerToString(g_nBias),
             "last_bar=" + TimeToString(g_t[g_lastIdx], TIME_DATE | TIME_MINUTES));
   FileFlush(g_csv);
  }

//+------------------------------------------------------------------+
//| Setup drawing                                                    |
//+------------------------------------------------------------------+
string SName(const SSetup &s, const string part)
  {
   return PFX + "S" + IntegerToString(s.id) + "_" + part;
  }

// Color c laid over the chart background at InpZoneShade percent (MT5 objects have no alpha).
color Shade(const color c)
  {
   double a  = MathMax(0, MathMin(100, InpZoneShade)) / 100.0;
   int    bg = (int)ChartGetInteger(0, CHART_COLOR_BACKGROUND);
   int    fg = (int)c;
   int    r  = (int)MathRound((1.0 - a) * (bg & 0xFF) + a * (fg & 0xFF));
   int    g  = (int)MathRound((1.0 - a) * ((bg >> 8) & 0xFF) + a * ((fg >> 8) & 0xFF));
   int    b  = (int)MathRound((1.0 - a) * ((bg >> 16) & 0xFF) + a * ((fg >> 16) & 0xFF));
   return (color)(r | (g << 8) | (b << 16));
  }

void MakeZone(const string nm, const datetime t1, const double p1, const datetime t2, const double p2,
              const color c)
  {
   if(ObjectFind(0, nm) < 0 && !ObjectCreate(0, nm, OBJ_RECTANGLE, 0, t1, p1, t2, p2))
      return;
   ObjectSetInteger(0, nm, OBJPROP_COLOR, c);
   ObjectSetInteger(0, nm, OBJPROP_FILL, true);
   ObjectSetInteger(0, nm, OBJPROP_BACK, true);
   SetCommon(nm);
  }

// The sweep that opened the setup. Confirmed: setup color, label and the swept level drawn
// from where it formed. Not confirmed (optional): a small gray mark.
void DrawSweep(const SSetup &s, const int dir, const bool confirmed)
  {
   string   nm = SName(s, "sw");
   datetime ts = g_t[s.sIdx];
   if(ObjectFind(0, nm) < 0 && !ObjectCreate(0, nm, OBJ_ARROW, 0, ts, s.sweptPrice))
      return;
   ObjectSetInteger(0, nm, OBJPROP_ARROWCODE, 251);
   ObjectSetInteger(0, nm, OBJPROP_COLOR, confirmed ? InpColSetup : clrGray);
   ObjectSetInteger(0, nm, OBJPROP_WIDTH, confirmed ? 2 : 1);
   ObjectSetInteger(0, nm, OBJPROP_ANCHOR, (dir < 0) ? ANCHOR_BOTTOM : ANCHOR_TOP);
   ObjectSetString(0, nm, OBJPROP_TOOLTIP, "Sweep " + LevelName(s.sweptType, dir < 0) + " " + Px(s.sweptPrice) +
                   " (" + KZName(s.kz) + ")" + (confirmed ? "" : ", no setup"));
   SetCommon(nm);
   if(!confirmed)
      return;
   if(s.sweptType == LT_SWING || !InpShowLiquidity)
      MakeTrend(SName(s, "swl"), g_t[s.sweptBar], s.sweptPrice, ts, s.sweptPrice, InpColLiquidity,
                (s.sweptType == LT_SWING) ? STYLE_DOT : STYLE_SOLID);
   MakeText(SName(s, "swt"), ts, s.sweptPrice, "Sweep " + LevelName(s.sweptType, dir < 0) + "    ", InpColSetup,
            (dir < 0) ? ANCHOR_RIGHT_LOWER : ANCHOR_RIGHT_UPPER);
  }

void DrawSetup(const SSetup &s, const int dir, const int t)
  {
   if(!s.drawn)
      return;
   color    cs = InpColSetup;
   color    cd = (dir > 0) ? InpColBuy : InpColSell;
   datetime tc = g_t[t];
   datetime te = tc + g_period;
   datetime z0 = g_t[MathMax(s.zoneK - 1, 0)];
//--- position: target and risk zones first, so every outline stays on top of them
   MakeZone(SName(s, "pt"), te, s.entry, te, s.tp, Shade(InpColTarget));   // the order can fill from the next bar
   MakeZone(SName(s, "ps"), te, s.entry, te, s.sl, Shade(InpColRisk));
//--- sweep and swept level
   DrawSweep(s, dir, true);
//--- confirmation
   if(s.model == 1)
     {
      // iFVG: the original gap until the candle that inverts it, then the inverted zone
      MakeRect(SName(s, "zf"), z0, s.zoneHi, tc, s.zoneLo, cs);
      ObjectSetInteger(0, SName(s, "zf"), OBJPROP_STYLE, STYLE_DOT);
      MakeText(SName(s, "zft"), z0, (dir > 0) ? s.zoneHi : s.zoneLo, "FVG", cs,
               (dir > 0) ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER);
      MakeRect(SName(s, "z"), tc, s.zoneHi, te, s.zoneLo, cs);
      MakeText(SName(s, "zt"), tc, (dir > 0) ? s.zoneLo : s.zoneHi, "iFVG", cs,
               (dir > 0) ? ANCHOR_LEFT_UPPER : ANCHOR_LEFT_LOWER);
     }
   else
     {
      MakeRect(SName(s, "z"), z0, s.zoneHi, te, s.zoneLo, cs);
      MakeText(SName(s, "zt"), z0, (dir < 0) ? s.zoneHi : s.zoneLo, "FVG", cs,
               (dir < 0) ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER);
      if(s.rIdx >= 0 && s.cIdx >= 0)
        {
         MakeTrend(SName(s, "m"), g_t[s.rIdx], s.R, g_t[s.cIdx], s.R, cs, STYLE_DASH);
         MakeText(SName(s, "mt"), g_t[s.rIdx], s.R, "MSS", cs, (dir < 0) ? ANCHOR_LEFT_UPPER : ANCHOR_LEFT_LOWER);
        }
     }
   ObjectSetInteger(0, SName(s, "z"), OBJPROP_WIDTH, 2);
//--- swing level used as target
   if(s.tpType >= 0 && (s.tpType == LT_SWING || !InpShowLiquidity))
      MakeTrend(SName(s, "tpl"), g_t[s.tpBar], s.tp, tc, s.tp, InpColLiquidity,
                (s.tpType == LT_SWING) ? STYLE_DOT : STYLE_SOLID);
//--- entry line and order label
   MakeTrend(SName(s, "e"), tc, s.entry, te, s.entry, cd, STYLE_SOLID);
   ObjectSetInteger(0, SName(s, "e"), OBJPROP_WIDTH, 2);
   string tpName = (s.tpType >= 0) ? LevelName(s.tpType, dir > 0) + " " : "";
   MakeText(SName(s, "et"), te, s.entry,
            StringFormat(" %s %s | TP %s%.2fR", (dir > 0) ? "BUY" : "SELL", Px(s.entry), tpName, s.plannedR),
            (color)ChartGetInteger(0, CHART_COLOR_FOREGROUND), (dir > 0) ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER);
  }

void ExtendSetup(const SSetup &s, const int t)
  {
   if(!s.drawn)
      return;
   long te = (long)(g_t[t] + g_period);
   ObjectSetInteger(0, SName(s, "z"), OBJPROP_TIME, 1, te);
   ObjectSetInteger(0, SName(s, "e"), OBJPROP_TIME, 1, te);
   string zt = s.cut ? "pt2" : "pt", zs = s.cut ? "ps2" : "ps";
   ObjectSetInteger(0, SName(s, zt), OBJPROP_TIME, 1, te);
   ObjectSetInteger(0, SName(s, zs), OBJPROP_TIME, 1, te);
  }

// MT5 mixes the colors of overlapping filled rectangles. When a new setup starts while the
// other direction is still live, the older one stops its shading there and goes on as outlines.
void CutZones(SSetup &s, const int t)
  {
   if(!s.drawn || s.cut)
      return;
   datetime tc = g_t[t] + g_period;                // where the new setup's zones begin
   ObjectSetInteger(0, SName(s, "pt"), OBJPROP_TIME, 1, (long)tc);
   ObjectSetInteger(0, SName(s, "ps"), OBJPROP_TIME, 1, (long)tc);
   MakeRect(SName(s, "pt2"), tc, s.entry, tc + g_period, s.tp, InpColTarget);
   MakeRect(SName(s, "ps2"), tc, s.entry, tc + g_period, s.sl, InpColRisk);
   ObjectSetInteger(0, SName(s, "pt2"), OBJPROP_STYLE, STYLE_DOT);
   ObjectSetInteger(0, SName(s, "ps2"), OBJPROP_STYLE, STYLE_DOT);
   s.cut = true;
  }

//+------------------------------------------------------------------+
//| Setup lifecycle                                                  |
//+------------------------------------------------------------------+
datetime ExitFor(const int t)
  {
   if(g_exitMin < 0)
      return 0;
   long ny = (long)g_ny[t];
   long ex = ny - ny % 86400 + (long)g_exitMin * 60;
   if(ex <= ny)
      ex += 86400;
   return (datetime)ex;
  }

void ResetSetup(SSetup &s)
  {
   ZeroMemory(s);
   s.state   = ST_NONE;
   s.cIdx    = -1;
   s.rIdx    = -1;
   s.model   = -1;
   s.confIdx = -1;
   s.zoneK   = -1;
  }

void StartSetup(SSetup &s, const int dir, const int t, const int kz, const int type, const double price,
                const int lvBar)
  {
   ResetSetup(s);
   s.id         = ++g_setupId;
   s.state      = ST_WAIT;
   s.sIdx       = t;
   s.kz         = kz;
   s.sweptType  = type;
   s.sweptPrice = price;
   s.sweptBar   = lvBar;
   s.E          = (dir < 0) ? g_h[t] : g_l[t];
   s.eIdx       = t;
   s.exitNY     = ExitFor(t);
   s.drawn      = (g_t[t] >= g_drawFrom);
   if(dir < 0)
      BufBSL[t] = price;
   else
      BufSSL[t] = price;
   CsvEvent("SWEEP", s, dir, t, 0.0);
   if(InpAlertSweep)
      Notify(Head(dir) + " sweep | " + KZName(kz) + " | " + LevelName(type, dir < 0) + " " + Px(price));
   if(s.drawn && InpShowAllSweeps)
      DrawSweep(s, dir, false);
  }

void Discard(SSetup &s, const int dir, const int t, const string why)
  {
   if(why == "CONFLICT")
      g_nConflict++;
   else
      if(why == "BIAS")
         g_nBias++;
      else
         g_nNoConf++;
   CsvEvent(why, s, dir, t, 0.0);
   s.state = ST_NONE;
  }

// Model A: MSS (close beyond the reference swing) + displacement FVG between E and the MSS candle.
int CheckModelA(SSetup &s, const int dir, const int t, double &lo, double &hi)
  {
   int n = InpMSSStrength;
   if(!s.mssDone)
     {
      s.rIdx = -1;
      int lim = MathMax(s.eIdx - InpLiqLookback, n);
      for(int j = s.eIdx - 1; j >= lim; j--)
        {
         if(j + n > t)
            continue;
         bool sw = (dir < 0) ? IsSwingLow(j, n) : IsSwingHigh(j, n);
         if(sw)
           {
            s.rIdx = j;
            s.R    = (dir < 0) ? g_l[j] : g_h[j];
            break;
           }
        }
      if(s.rIdx < 0)
         return -1;
      if(!((dir < 0) ? (g_c[t] < s.R) : (g_c[t] > s.R)))
         return -1;
      s.mssDone = true;
      s.cIdx    = t;
     }
   if(s.mssFailed)
      return -1;
   int kMax = MathMin(s.cIdx, t - 1);
   for(int k = kMax; k > s.eIdx; k--)
     {
      double atr = g_atr[k];
      if(atr <= 0.0)
         continue;
      if(dir < 0)
        {
         if(!BearFVG(k))
            continue;
         if(g_l[k - 1] - g_h[k + 1] < InpMinFVGATR * atr || g_o[k] - g_c[k] < InpDispBodyATR * atr)
            continue;
         bool isOpen = true;
         for(int j = k + 2; j <= t; j++)
            if(g_c[j] > g_l[k - 1])
              {
               isOpen = false;
               break;
              }
         if(!isOpen)
            continue;
         lo = g_h[k + 1];
         hi = g_l[k - 1];
        }
      else
        {
         if(!BullFVG(k))
            continue;
         if(g_l[k + 1] - g_h[k - 1] < InpMinFVGATR * atr || g_c[k] - g_o[k] < InpDispBodyATR * atr)
            continue;
         bool isOpen = true;
         for(int j = k + 2; j <= t; j++)
            if(g_c[j] < g_h[k - 1])
              {
               isOpen = false;
               break;
              }
         if(!isOpen)
            continue;
         lo = g_h[k - 1];
         hi = g_l[k + 1];
        }
      return k;
     }
   if(t >= s.cIdx + 1)
      s.mssFailed = true;                       // MSS without displacement: wait for a new extreme
   return -1;
  }

// Model B: first close through an opposite FVG formed into the sweep, by a displacement candle.
int CheckModelB(const SSetup &s, const int dir, const int t, double &lo, double &hi)
  {
   double atrT = g_atr[t];
   if(atrT <= 0.0)
      return -1;
   double body = (dir < 0) ? g_o[t] - g_c[t] : g_c[t] - g_o[t];
   if(body <= 0.0 || body < InpDispBodyATR * atrT)
      return -1;
   int kMin = MathMax(s.sIdx - InpIFVGLookback, 1);
   for(int k = s.eIdx; k >= kMin; k--)
     {
      if(k + 1 > t - 1)
         continue;
      double atr = g_atr[k];
      if(atr <= 0.0)
         continue;
      if(dir < 0)
        {
         if(!BullFVG(k) || g_l[k + 1] - g_h[k - 1] < InpMinFVGATR * atr)
            continue;
         double edge = g_h[k - 1];
         if(g_c[t] >= edge)
            continue;
         bool before = false;
         for(int j = k + 2; j < t; j++)
            if(g_c[j] < edge)
              {
               before = true;
               break;
              }
         if(before)
            continue;
         lo = edge;
         hi = g_l[k + 1];
        }
      else
        {
         if(!BearFVG(k) || g_l[k - 1] - g_h[k + 1] < InpMinFVGATR * atr)
            continue;
         double edge = g_l[k - 1];
         if(g_c[t] <= edge)
            continue;
         bool before = false;
         for(int j = k + 2; j < t; j++)
            if(g_c[j] > edge)
              {
               before = true;
               break;
              }
         if(before)
            continue;
         lo = g_h[k + 1];
         hi = edge;
        }
      return k;
     }
   return -1;
  }

bool StepWaiting(SSetup &s, const int dir, const int t, int &model, int &k, double &lo, double &hi)
  {
   model = -1;
   k     = -1;
   if(t - s.sIdx > InpMaxBarsToConfirm)
     {
      Discard(s, dir, t, "NOCONF");
      return false;
     }
   if(s.exitNY > 0 && g_ny[t] + g_period >= s.exitNY)
     {
      Discard(s, dir, t, "NOCONF");
      return false;
     }
   if(t == s.sIdx)
      return false;
   if((dir < 0) ? (g_h[t] > s.E) : (g_l[t] < s.E))
     {
      s.E         = (dir < 0) ? g_h[t] : g_l[t];
      s.eIdx      = t;
      s.mssDone   = false;
      s.mssFailed = false;
      s.cIdx      = -1;
      s.rIdx      = -1;
      return false;
     }
   double aLo = 0.0, aHi = 0.0, bLo = 0.0, bHi = 0.0;
   int    kA = -1, kB = -1;
   if(InpModel != MODEL_B)
      kA = CheckModelA(s, dir, t, aLo, aHi);
   if(InpModel != MODEL_A)
      kB = CheckModelB(s, dir, t, bLo, bHi);
   if(kA >= 0)
     {
      model = 0;
      k     = kA;
      lo    = aLo;
      hi    = aHi;
      return true;
     }
   if(kB >= 0)
     {
      model = 1;
      k     = kB;
      lo    = bLo;
      hi    = bHi;
      return true;
     }
   return false;
  }

void Confirm(SSetup &s, const int dir, const int t, const int model, const int k, const double lo, const double hi)
  {
   double atr   = g_atr[t];
   double entry = (InpEntryMode == ENTRY_CE) ? (lo + hi) / 2.0 : ((dir < 0) ? lo : hi);
   double sl    = (dir < 0) ? s.E + InpSLBufferATR * atr : s.E - InpSLBufferATR * atr;
   double risk  = (dir < 0) ? sl - entry : entry - sl;
   if(risk <= _Point)
     {
      Discard(s, dir, t, "NORISK");
      return;
     }
   double tp = 0.0;
   int    tpType = -1, tpBar = 0;
   bool   fb = (InpTPMode == TP_FIXED_R);
   if(!fb)
     {
      bool found = false;
      int  n = ArraySize(g_lv);
      for(int i = 0; i < n; i++)
        {
         if(!g_lv[i].alive)
            continue;
         double p = g_lv[i].price;
         if(dir < 0)
           {
            if(g_lv[i].isHigh || p >= entry || entry - p < InpMinRR * risk)
               continue;
            if(!found || p > tp)
              {
               tp     = p;
               tpType = g_lv[i].type;
               tpBar  = g_lv[i].bar;
               found  = true;
              }
           }
         else
           {
            if(!g_lv[i].isHigh || p <= entry || p - entry < InpMinRR * risk)
               continue;
            if(!found || p < tp)
              {
               tp     = p;
               tpType = g_lv[i].type;
               tpBar  = g_lv[i].bar;
               found  = true;
              }
           }
        }
      if(!found)
         fb = true;
     }
   if(fb)
     {
      tp     = (dir < 0) ? entry - InpFixedRR * risk : entry + InpFixedRR * risk;
      tpType = -1;
     }
   s.tpType     = tpType;
   s.tpBar      = tpBar;
   s.model      = model;
   s.zoneK      = k;
   s.zoneLo     = lo;
   s.zoneHi     = hi;
   s.entry      = entry;
   s.sl         = sl;
   s.tp         = tp;
   s.risk       = risk;
   s.tpFallback = fb && (InpTPMode == TP_LIQUIDITY);
   s.plannedR   = MathAbs(tp - entry) / risk;
   s.confIdx    = t;
   s.state      = ST_PENDING;
   g_nSetups++;
   BufSignal[t] = dir;
   BufEntry[t]  = NormalizeDouble(entry, _Digits);
   BufSL[t]     = NormalizeDouble(sl, _Digits);
   BufTP[t]     = NormalizeDouble(tp, _Digits);
   if(dir > 0)
      BufArrUp[t] = g_l[t];
   else
      BufArrDn[t] = g_h[t];
   CsvEvent("CONFIRM", s, dir, t, s.plannedR);
   if(InpAlertSetup)
      Notify(Head(dir) + " setup | " + KZName(s.kz) + " | Swept " + LevelName(s.sweptType, dir < 0) +
             " | Entry " + Px(entry) + " SL " + Px(sl) + " TP " + Px(tp) + " (" + DoubleToString(s.plannedR, 2) + "R)");
   int other = (dir > 0) ? D_SHORT : D_LONG;
   if(s.drawn && (g_su[other].state == ST_PENDING || g_su[other].state == ST_OPEN))
      CutZones(g_su[other], t);
   DrawSetup(s, dir, t);
  }

void SetOrderBuf(const int dir, const int t, const double v)
  {
   if(dir > 0)
      BufLongOrder[t] = v;
   else
      BufShortOrder[t] = v;
  }

void EndSetup(SSetup &s, const int t, const string label, const color c)
  {
   if(s.drawn)
     {
      ExtendSetup(s, t);
      MakeText(SName(s, "res"), g_t[t] + g_period, s.entry, label, c, ANCHOR_LEFT);
     }
   s.state = ST_NONE;
  }

void CancelOrder(SSetup &s, const int dir, const int t, const bool missed)
  {
   if(missed)
      g_nMissed++;
   else
      g_nExpired++;
   SetOrderBuf(dir, t, 0.0);
   CsvEvent(missed ? "MISSED" : "EXPIRED", s, dir, t, 0.0);
   EndSetup(s, t, missed ? "MISS" : "EXP", clrGray);
  }

void FillOrder(SSetup &s, const int dir, const int t)
  {
   SetOrderBuf(dir, t, 1.0);
   CsvEvent("FILL", s, dir, t, 0.0);
   if(InpAlertFill)
      Notify(Head(dir) + " filled at " + Px(s.entry) + " | SL " + Px(s.sl) + " TP " + Px(s.tp));
  }

void CloseTrade(SSetup &s, const int dir, const int t, const double r, const int oc)
  {
   int n = ArraySize(g_tr);
   ArrayResize(g_tr, n + 1, 256);
   g_tr[n].dir     = dir;
   g_tr[n].kz      = s.kz;
   g_tr[n].model   = s.model;
   g_tr[n].outcome = oc;
   g_tr[n].r       = r;
   if(dir > 0)
      BufLongR[t] = r;
   else
      BufShortR[t] = r;
   string ev = (oc == OC_TP) ? "TP" : ((oc == OC_SL) ? "SL" : "TIME");
   CsvEvent(ev, s, dir, t, r);
   if(InpAlertResult)
      Notify(Head(dir) + " " + ev + " " + FormatR(r));
   EndSetup(s, t, FormatR(r), (r > 0.0) ? clrLimeGreen : ((r < 0.0) ? clrRed : clrGray));
  }

double ExitR(const SSetup &s, const int dir, const double px)
  {
   return (dir < 0) ? (s.entry - (px + g_S)) / s.risk : (px - s.entry) / s.risk;
  }

void StepPending(SSetup &s, const int dir, const int t)
  {
   if(s.exitNY > 0 && g_ny[t] >= s.exitNY)
     {
      CancelOrder(s, dir, t, false);
      return;
     }
   double S     = g_S;
   bool   fill  = (dir < 0) ? (g_h[t] >= s.entry) : (g_l[t] <= s.entry - S);
   bool   slHit = (dir < 0) ? (g_h[t] >= s.sl - S) : (g_l[t] <= s.sl);
   bool   tpHit = (dir < 0) ? (g_l[t] <= s.tp - S) : (g_h[t] >= s.tp);
   if(fill)
     {
      if(slHit)
        {
         if(tpHit)
            g_nWorst++;
         FillOrder(s, dir, t);
         CloseTrade(s, dir, t, -1.0, OC_SL);
         return;
        }
      if(tpHit)
        {
         g_nWorst++;                            // fill and target in one bar: order unknown, counted as missed
         CancelOrder(s, dir, t, true);
         return;
        }
      FillOrder(s, dir, t);
      s.state = ST_OPEN;
      if(s.exitNY > 0 && g_ny[t] + g_period >= s.exitNY)
         CloseTrade(s, dir, t, ExitR(s, dir, g_c[t]), OC_TIME);
      return;
     }
   if(tpHit)
     {
      CancelOrder(s, dir, t, true);
      return;
     }
   if(t - s.confIdx >= InpMaxBarsToEntry || (s.exitNY > 0 && g_ny[t] + g_period >= s.exitNY))
      CancelOrder(s, dir, t, false);
  }

void StepOpen(SSetup &s, const int dir, const int t)
  {
   if(s.exitNY > 0 && g_ny[t] >= s.exitNY)
     {
      CloseTrade(s, dir, t, ExitR(s, dir, g_o[t]), OC_TIME);
      return;
     }
   double S     = g_S;
   bool   slHit = (dir < 0) ? (g_h[t] >= s.sl - S) : (g_l[t] <= s.sl);
   bool   tpHit = (dir < 0) ? (g_l[t] <= s.tp - S) : (g_h[t] >= s.tp);
   if(slHit)
     {
      if(tpHit)
         g_nWorst++;
      bool gap = (dir < 0) ? (g_o[t] >= s.sl - S) : (g_o[t] <= s.sl);
      CloseTrade(s, dir, t, gap ? ExitR(s, dir, g_o[t]) : -1.0, OC_SL);
      return;
     }
   if(tpHit)
     {
      CloseTrade(s, dir, t, s.plannedR, OC_TP);
      return;
     }
   if(s.exitNY > 0 && g_ny[t] + g_period >= s.exitNY)
      CloseTrade(s, dir, t, ExitR(s, dir, g_c[t]), OC_TIME);
  }

//+------------------------------------------------------------------+
//| Liquidity consumption and sweeps                                 |
//+------------------------------------------------------------------+
void StepLevels(const int t)
  {
   int    bType = 99, sType = 99, bBar = 0, sBar = 0;
   double bPx = 0.0, sPx = 0.0;
   int    n = ArraySize(g_lv);
   for(int i = 0; i < n; i++)
     {
      if(!g_lv[i].alive)
         continue;
      double p  = g_lv[i].price;
      int    ty = g_lv[i].type;
      if(g_lv[i].isHigh)
        {
         if(g_h[t] <= p)
            continue;
         if(ty < bType || (ty == bType && p > bPx))
           {
            bType = ty;
            bPx   = p;
            bBar  = g_lv[i].bar;
           }
        }
      else
        {
         if(g_l[t] >= p)
            continue;
         if(ty < sType || (ty == sType && p < sPx))
           {
            sType = ty;
            sPx   = p;
            sBar  = g_lv[i].bar;
           }
        }
      KillLevel(i, t);
     }
   int kz = g_kzOf[t];
   if(kz < 0 || !g_pdReady || t - g_startIdx < InpLiqLookback)
      return;
   if(bType < 99 && (g_su[D_SHORT].state == ST_NONE || g_su[D_SHORT].state == ST_WAIT))
      StartSetup(g_su[D_SHORT], -1, t, kz, bType, bPx, bBar);
   if(sType < 99 && (g_su[D_LONG].state == ST_NONE || g_su[D_LONG].state == ST_WAIT))
      StartSetup(g_su[D_LONG], 1, t, kz, sType, sPx, sBar);
  }

//+------------------------------------------------------------------+
//| Killzone boxes                                                   |
//+------------------------------------------------------------------+
void StepKZBox(const int t)
  {
   if(!InpShowKZ || g_t[t] < g_drawFrom)
      return;
   int kz = g_kzOf[t];
   if(kz < 0)
     {
      g_boxKz = -1;
      return;
     }
   long     day = SessKey(t, g_kzS[kz], g_kzE[kz]);
   datetime te  = g_t[t] + g_period;
   if(kz != g_boxKz || day != g_boxDay)
     {
      g_boxKz  = kz;
      g_boxDay = day;
      g_boxObj = PFX + "K" + IntegerToString(++g_objId);
      g_boxHi  = g_h[t];
      g_boxLo  = g_l[t];
      if(ObjectCreate(0, g_boxObj, OBJ_RECTANGLE, 0, g_t[t], g_boxHi, te, g_boxLo))
        {
         ObjectSetInteger(0, g_boxObj, OBJPROP_COLOR, InpColKZ);
         ObjectSetInteger(0, g_boxObj, OBJPROP_STYLE, STYLE_DOT);
         ObjectSetInteger(0, g_boxObj, OBJPROP_FILL, false);
         ObjectSetInteger(0, g_boxObj, OBJPROP_BACK, true);
         SetCommon(g_boxObj);
        }
      MakeText(g_boxObj + "t", g_t[t], g_boxHi, g_kzName[kz], InpColKZ, ANCHOR_LEFT_LOWER);
      return;
     }
   if(g_h[t] > g_boxHi)
      g_boxHi = g_h[t];
   if(g_l[t] < g_boxLo)
      g_boxLo = g_l[t];
   ObjectSetDouble(0, g_boxObj, OBJPROP_PRICE, 0, g_boxHi);
   ObjectSetDouble(0, g_boxObj, OBJPROP_PRICE, 1, g_boxLo);
   ObjectSetInteger(0, g_boxObj, OBJPROP_TIME, 1, (long)te);
   ObjectSetDouble(0, g_boxObj + "t", OBJPROP_PRICE, 0, g_boxHi);
  }

//+------------------------------------------------------------------+
//| Statistics panel                                                 |
//+------------------------------------------------------------------+
string Brk(const int mode, const int key)
  {
   int    n = 0, w = 0;
   double sum = 0.0;
   int    sz = ArraySize(g_tr);
   for(int i = 0; i < sz; i++)
     {
      int v = (mode == 0) ? g_tr[i].kz : ((mode == 1) ? g_tr[i].dir : g_tr[i].model);
      if(v != key)
         continue;
      n++;
      sum += g_tr[i].r;
      if(g_tr[i].r > 0.0)
         w++;
     }
   if(n == 0)
      return "n=0";
   return StringFormat("n=%d  WR %.1f%%  avg %+.2fR", n, 100.0 * w / n, sum / n);
  }

// Zone shading is mixed with the chart background, so it is redone when the background changes
// (for example, when the user switches the color scheme after loading the indicator).
void RecolorZones()
  {
   color bg = (color)ChartGetInteger(0, CHART_COLOR_BACKGROUND);
   if(bg == g_bgSeen)
      return;
   g_bgSeen = bg;
   color  fg   = (color)ChartGetInteger(0, CHART_COLOR_FOREGROUND);
   color  tgt  = Shade(InpColTarget);
   color  rsk  = Shade(InpColRisk);
   string head = PFX + "S";
   for(int i = ObjectsTotal(0, 0, -1) - 1; i >= 0; i--)
     {
      string nm  = ObjectName(0, i, 0, -1);
      int    len = StringLen(nm);
      if(len < 4 || StringFind(nm, head) != 0)
         continue;
      string tail = StringSubstr(nm, len - 3);
      if(tail == "_pt")
         ObjectSetInteger(0, nm, OBJPROP_COLOR, tgt);
      else
         if(tail == "_ps")
            ObjectSetInteger(0, nm, OBJPROP_COLOR, rsk);
         else
            if(tail == "_et")
               ObjectSetInteger(0, nm, OBJPROP_COLOR, fg);
     }
  }

void UpdatePanel()
  {
   RecolorZones();
   if(!InpShowPanel)
      return;
   SStats st;
   ComputeStats(st);
   int    n  = st.trades;
   string pf = (st.neg > 0.0) ? DoubleToString(st.pos / st.neg, 2) : ((st.pos > 0.0) ? "inf" : "-");
   string L[14];
   L[0]  = StringFormat("ICT Model Tracker 1.05 | %s %s", _Symbol, TFName());
   L[1]  = StringFormat("Window %d days | Spread %.0f pts | Server %s", InpHistoryDays, g_S / _Point, TZName());
   L[2]  = StringFormat("Setups %d | Trades %d | Missed %d | Expired %d", g_nSetups, n, g_nMissed, g_nExpired);
   L[3]  = StringFormat("Win rate %.1f%% | Avg %+.2fR | PF %s", (n > 0) ? 100.0 * st.wins / n : 0.0,
                        (n > 0) ? st.sum / n : 0.0, pf);
   L[4]  = StringFormat("Max loss streak %d | Max DD %.1fR | Worst-case bars %d", st.maxStreak, st.mdd, g_nWorst);
   L[5]  = "London   " + Brk(0, 0);
   L[6]  = "NY AM    " + Brk(0, 1);
   L[7]  = "NY PM    " + Brk(0, 2);
   L[8]  = "Long     " + Brk(1, 1);
   L[9]  = "Short    " + Brk(1, -1);
   L[10] = "Model A  " + Brk(2, 0);
   L[11] = "Model B  " + Brk(2, 1);
   L[12] = "Bar-based simulation, constant spread,";
   L[13] = "worst case on ambiguous bars. Not a tick backtest.";
   int  lines = 14, lh = 14, boxW = 430, m = 10;
   // size the box to the text, which grows with the Windows display scaling
   TextSetFont("Consolas", -80);
   for(int i = 0; i < lines; i++)
     {
      uint tw = 0, th = 0;
      if(TextGetSize(L[i], tw, th))
        {
         boxW = MathMax(boxW, (int)tw + 16);
         lh   = MathMax(lh, (int)th + 2);
        }
     }
   int  boxH = lines * lh + 12;
   int  W = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
   int  H = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);
   bool right = (InpPanelCorner == CORNER_RIGHT_UPPER || InpPanelCorner == CORNER_RIGHT_LOWER);
   bool lower = (InpPanelCorner == CORNER_LEFT_LOWER || InpPanelCorner == CORNER_RIGHT_LOWER);
   int  x0 = right ? MathMax(W - m - boxW, 0) : m;
   int  y0 = lower ? MathMax(H - m - boxH, 0) : 24;
   string bg = PFX + "PBG";
   if(ObjectFind(0, bg) < 0 && ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0))
     {
      ObjectSetInteger(0, bg, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, bg, OBJPROP_BGCOLOR, C'18,18,26');
      ObjectSetInteger(0, bg, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, bg, OBJPROP_COLOR, clrDimGray);
      ObjectSetInteger(0, bg, OBJPROP_BACK, false);
      SetCommon(bg);
     }
   ObjectSetInteger(0, bg, OBJPROP_XDISTANCE, x0);
   ObjectSetInteger(0, bg, OBJPROP_YDISTANCE, y0);
   ObjectSetInteger(0, bg, OBJPROP_XSIZE, boxW);
   ObjectSetInteger(0, bg, OBJPROP_YSIZE, boxH);
   for(int i = 0; i < lines; i++)
     {
      string nm = PFX + "PL" + IntegerToString(i);
      if(ObjectFind(0, nm) < 0 && ObjectCreate(0, nm, OBJ_LABEL, 0, 0, 0))
        {
         ObjectSetInteger(0, nm, OBJPROP_CORNER, CORNER_LEFT_UPPER);
         ObjectSetInteger(0, nm, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
         ObjectSetString(0, nm, OBJPROP_FONT, "Consolas");
         ObjectSetInteger(0, nm, OBJPROP_FONTSIZE, 8);
         SetCommon(nm);
        }
      ObjectSetInteger(0, nm, OBJPROP_XDISTANCE, x0 + 8);
      ObjectSetInteger(0, nm, OBJPROP_YDISTANCE, y0 + 6 + i * lh);
      ObjectSetInteger(0, nm, OBJPROP_COLOR, (i == 0) ? clrWhite : ((i >= 12) ? clrGray : InpColPanel));
      ObjectSetString(0, nm, OBJPROP_TEXT, L[i]);
     }
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| One closed bar                                                   |
//+------------------------------------------------------------------+
void ClearBuffers(const int i)
  {
   BufSignal[i]     = EMPTY_VALUE;
   BufEntry[i]      = EMPTY_VALUE;
   BufSL[i]         = EMPTY_VALUE;
   BufTP[i]         = EMPTY_VALUE;
   BufLongOrder[i]  = EMPTY_VALUE;
   BufShortOrder[i] = EMPTY_VALUE;
   BufLongR[i]      = EMPTY_VALUE;
   BufShortR[i]     = EMPTY_VALUE;
   BufBSL[i]        = EMPTY_VALUE;
   BufSSL[i]        = EMPTY_VALUE;
   BufArrUp[i]      = EMPTY_VALUE;
   BufArrDn[i]      = EMPTY_VALUE;
  }

void ProcessBar(const int t)
  {
   g_cur = t;
   ClearBuffers(t);
   CompactLevels();
//--- 0) levels completed by the previous bars
   RegisterLevels(t);
//--- 1) pending orders and open trades
   for(int d = 0; d < 2; d++)
     {
      if(g_su[d].state == ST_PENDING)
         StepPending(g_su[d], DirOf(d), t);
      else
         if(g_su[d].state == ST_OPEN)
            StepOpen(g_su[d], DirOf(d), t);
     }
//--- 2) liquidity consumption and sweeps
   StepLevels(t);
   StepHTF(t);
   StepMidnight(t);
//--- 3) setups waiting for confirmation
   int    m0 = -1, m1 = -1, k0 = -1, k1 = -1;
   double lo0 = 0.0, hi0 = 0.0, lo1 = 0.0, hi1 = 0.0;
   bool   c0 = (g_su[D_LONG].state == ST_WAIT) && StepWaiting(g_su[D_LONG], 1, t, m0, k0, lo0, hi0);
   bool   c1 = (g_su[D_SHORT].state == ST_WAIT) && StepWaiting(g_su[D_SHORT], -1, t, m1, k1, lo1, hi1);
   if(c0 && c1)
     {
      Discard(g_su[D_LONG], 1, t, "CONFLICT");
      Discard(g_su[D_SHORT], -1, t, "CONFLICT");
     }
   else
     {
      if(c0)
        {
         if(BiasAllows(1, g_su[D_LONG].E))
            Confirm(g_su[D_LONG], 1, t, m0, k0, lo0, hi0);
         else
            Discard(g_su[D_LONG], 1, t, "BIAS");
        }
      if(c1)
        {
         if(BiasAllows(-1, g_su[D_SHORT].E))
            Confirm(g_su[D_SHORT], -1, t, m1, k1, lo1, hi1);
         else
            Discard(g_su[D_SHORT], -1, t, "BIAS");
        }
     }
//--- 4) session accumulators and drawings
   UpdateSessions(t);
   StepKZBox(t);
   for(int d = 0; d < 2; d++)
      if(g_su[d].state == ST_PENDING || g_su[d].state == ST_OPEN)
         ExtendSetup(g_su[d], t);
  }

void ResetAll()
  {
   ObjectsDeleteAll(0, PFX);
   ArrayResize(g_lv, 0);
   ArrayResize(g_tr, 0);
   ArrayResize(g_hh, 0);
   ArrayResize(g_hl, 0);
   ArrayResize(g_hc, 0);
   ResetSetup(g_su[D_LONG]);
   ResetSetup(g_su[D_SHORT]);
   ZeroMemory(g_day);
   ZeroMemory(g_asia);
   ZeroMemory(g_lon);
   g_htfHas    = false;
   g_htfBias   = 0;
   g_htfSHok   = false;
   g_htfSLok   = false;
   g_midDay    = -1;
   g_midOK     = false;
   g_boxKz     = -1;
   g_boxDay    = -1;
   g_nSetups   = 0;
   g_nMissed   = 0;
   g_nExpired  = 0;
   g_nWorst    = 0;
   g_nNoConf   = 0;
   g_nConflict = 0;
   g_nBias     = 0;
   g_setupId   = 0;
   g_objId     = 0;
   g_pdReady   = false;
   if(g_csv != INVALID_HANDLE)
     {
      FileClose(g_csv);
      g_csv = INVALID_HANDLE;
     }
  }

//+------------------------------------------------------------------+
//| Init                                                             |
//+------------------------------------------------------------------+
int OnInit()
  {
   SetIndexBuffer(0, BufSignal, INDICATOR_DATA);
   SetIndexBuffer(1, BufEntry, INDICATOR_DATA);
   SetIndexBuffer(2, BufSL, INDICATOR_DATA);
   SetIndexBuffer(3, BufTP, INDICATOR_DATA);
   SetIndexBuffer(4, BufLongOrder, INDICATOR_DATA);
   SetIndexBuffer(5, BufShortOrder, INDICATOR_DATA);
   SetIndexBuffer(6, BufLongR, INDICATOR_DATA);
   SetIndexBuffer(7, BufShortR, INDICATOR_DATA);
   SetIndexBuffer(8, BufBSL, INDICATOR_DATA);
   SetIndexBuffer(9, BufSSL, INDICATOR_DATA);
   SetIndexBuffer(10, BufArrUp, INDICATOR_DATA);
   SetIndexBuffer(11, BufArrDn, INDICATOR_DATA);
   ArraySetAsSeries(BufSignal, false);
   ArraySetAsSeries(BufEntry, false);
   ArraySetAsSeries(BufSL, false);
   ArraySetAsSeries(BufTP, false);
   ArraySetAsSeries(BufLongOrder, false);
   ArraySetAsSeries(BufShortOrder, false);
   ArraySetAsSeries(BufLongR, false);
   ArraySetAsSeries(BufShortR, false);
   ArraySetAsSeries(BufBSL, false);
   ArraySetAsSeries(BufSSL, false);
   ArraySetAsSeries(BufArrUp, false);
   ArraySetAsSeries(BufArrDn, false);
   string labels[12] = {"Signal (+1 long, -1 short)", "Entry", "SL", "TP",
                        "Long order (1 filled, 0 cancelled)", "Short order (1 filled, 0 cancelled)",
                        "Long result (R)", "Short result (R)", "BSL swept (short setup)",
                        "SSL swept (long setup)", "Long setup", "Short setup"
                       };
   for(int i = 0; i < 12; i++)
     {
      PlotIndexSetInteger(i, PLOT_DRAW_TYPE, (i < 10) ? DRAW_NONE : DRAW_ARROW);
      PlotIndexSetDouble(i, PLOT_EMPTY_VALUE, EMPTY_VALUE);
      PlotIndexSetString(i, PLOT_LABEL, labels[i]);
     }
   PlotIndexSetInteger(10, PLOT_ARROW, 233);
   PlotIndexSetInteger(11, PLOT_ARROW, 234);
   PlotIndexSetInteger(10, PLOT_LINE_COLOR, InpColBuy);
   PlotIndexSetInteger(11, PLOT_LINE_COLOR, InpColSell);
   PlotIndexSetInteger(10, PLOT_LINE_WIDTH, 2);
   PlotIndexSetInteger(11, PLOT_LINE_WIDTH, 2);
   PlotIndexSetInteger(10, PLOT_ARROW_SHIFT, 14);
   PlotIndexSetInteger(11, PLOT_ARROW_SHIFT, -14);
//--- killzones and session times
   g_kzOn[0] = InpKZ1On ? 1 : 0;
   g_kzOn[1] = InpKZ2On ? 1 : 0;
   g_kzOn[2] = InpKZ3On ? 1 : 0;
   g_kzS[0]  = ParseHHMM(InpKZ1Start);
   g_kzE[0]  = ParseHHMM(InpKZ1End);
   g_kzS[1]  = ParseHHMM(InpKZ2Start);
   g_kzE[1]  = ParseHHMM(InpKZ2End);
   g_kzS[2]  = ParseHHMM(InpKZ3Start);
   g_kzE[2]  = ParseHHMM(InpKZ3End);
   for(int k = 0; k < 3; k++)
      if(g_kzOn[k] != 0 && (g_kzS[k] < 0 || g_kzE[k] < 0 || g_kzS[k] == g_kzE[k]))
        {
         PrintFormat("ICT Model Tracker: invalid %s killzone times (use HH:MM)", g_kzName[k]);
         return INIT_PARAMETERS_INCORRECT;
        }
   g_asiaS = ParseHHMM(InpAsiaStart);
   g_asiaE = ParseHHMM(InpAsiaEnd);
   if(InpUseAsia && (g_asiaS < 0 || g_asiaE < 0 || g_asiaS == g_asiaE))
     {
      Print("ICT Model Tracker: invalid Asian range times (use HH:MM)");
      return INIT_PARAMETERS_INCORRECT;
     }
   g_exitMin = IsBlank(InpTimeExitNY) ? -1 : ParseHHMM(InpTimeExitNY);
   if(!IsBlank(InpTimeExitNY) && g_exitMin < 0)
     {
      Print("ICT Model Tracker: invalid time exit (use HH:MM, or leave it empty)");
      return INIT_PARAMETERS_INCORRECT;
     }
   if(InpMSSStrength < 1 || InpLiqSwingStrength < 1 || InpBiasSwingStrength < 1 || InpMaxBarsToConfirm < 1 ||
      InpMaxBarsToEntry < 1 || InpIFVGLookback < 1 || InpLiqLookback < 10 || InpHistoryDays < 2 ||
      InpDrawDays < 0 || InpDispBodyATR < 0.0 || InpMinFVGATR < 0.0 || InpSLBufferATR < 0.0 ||
      InpMinRR < 0.0 || InpFixedRR <= 0.0)
     {
      Print("ICT Model Tracker: a numeric input is out of range");
      return INIT_PARAMETERS_INCORRECT;
     }
   g_period = PeriodSeconds();
   g_htfP   = PeriodSeconds(InpBiasTF);
   g_htfOK  = (InpBias == BIAS_HTF && g_htfP > g_period && g_htfP <= 86400 && g_htfP % g_period == 0);
   if(InpBias == BIAS_HTF && !g_htfOK)
      Print("ICT Model Tracker: the HTF bias needs a timeframe above the chart's, up to D1. Bias filter disabled.");
   IndicatorSetString(INDICATOR_SHORTNAME, "ICT Model Tracker");
   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);
   g_lastIdx = -1;
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, PFX);
   if(g_csv != INVALID_HANDLE)
     {
      CsvStats("STATS_END");
      FileClose(g_csv);
      g_csv = INVALID_HANDLE;
     }
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Calculation                                                      |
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
   if(rates_total < 100)
      return 0;
   ArraySetAsSeries(time, false);
   ArraySetAsSeries(open, false);
   ArraySetAsSeries(high, false);
   ArraySetAsSeries(low, false);
   ArraySetAsSeries(close, false);
   ArraySetAsSeries(spread, false);
   int  last = rates_total - 2;                  // last closed bar
   bool full = (prev_calculated == 0 || g_lastIdx < 0 || g_lastIdx > last || time[g_lastIdx] != g_lastTime);
   if(full)
     {
      uint t0 = GetTickCount();
      ResetAll();
      ArrayInitialize(BufSignal, EMPTY_VALUE);
      ArrayInitialize(BufEntry, EMPTY_VALUE);
      ArrayInitialize(BufSL, EMPTY_VALUE);
      ArrayInitialize(BufTP, EMPTY_VALUE);
      ArrayInitialize(BufLongOrder, EMPTY_VALUE);
      ArrayInitialize(BufShortOrder, EMPTY_VALUE);
      ArrayInitialize(BufLongR, EMPTY_VALUE);
      ArrayInitialize(BufShortR, EMPTY_VALUE);
      ArrayInitialize(BufBSL, EMPTY_VALUE);
      ArrayInitialize(BufSSL, EMPTY_VALUE);
      ArrayInitialize(BufArrUp, EMPTY_VALUE);
      ArrayInitialize(BufArrDn, EMPTY_VALUE);
      CopyRange(0, last, time, open, high, low, close);
      datetime cutoff = (datetime)((long)time[last] - (long)InpHistoryDays * 86400);
      int st = 0;
      while(st < last && time[st] < cutoff)
         st++;
      g_startIdx = MathMax(st, 2 * MathMax(InpLiqSwingStrength, InpMSSStrength) + 20);
      g_drawFrom = (datetime)((long)time[last] - (long)InpDrawDays * 86400);
      g_S = (InpSpreadPoints >= 0) ? InpSpreadPoints * _Point : MedianSpread(spread, g_startIdx, last) * _Point;
      CsvOpen(last);
      g_alerts = false;
      for(int t = g_startIdx; t <= last; t++)
         ProcessBar(t);
      g_lastIdx  = last;
      g_lastTime = time[last];
      CsvStats("STATS_FULL");
      PrintFormat("ICT Model Tracker 1.05: %d bars processed in %u ms (%s %s, %d days)", last - g_startIdx + 1,
                  GetTickCount() - t0, _Symbol, TFName(), InpHistoryDays);
      UpdatePanel();
     }
   else
      if(last > g_lastIdx)
        {
         CopyRange(g_lastIdx + 1, last, time, open, high, low, close);
         for(int t = g_lastIdx + 1; t <= last; t++)
           {
            g_alerts = (t == last);              // alerts only for the bar that just closed
            ProcessBar(t);
           }
         g_alerts   = false;
         g_lastIdx  = last;
         g_lastTime = time[last];
         if(g_csv != INVALID_HANDLE)
            FileFlush(g_csv);
         UpdatePanel();
        }
   ClearBuffers(rates_total - 1);
   return rates_total;
  }

void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id == CHARTEVENT_CHART_CHANGE && g_lastIdx >= 0)
      UpdatePanel();
  }
//+------------------------------------------------------------------+

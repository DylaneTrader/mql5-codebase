//+------------------------------------------------------------------+
//| NoiseBandMomentum.mq5                                            |
//| Intraday momentum with a "noise band" around the session open    |
//| Rules: Zarattini, Aziz & Barbon (2024), "Beat the Market: An     |
//| Effective Intraday Momentum Strategy for S&P500 ETF (SPY)",      |
//| Swiss Finance Institute Research Paper 24-97.                    |
//|  sigma(minute) = average of |close/open - 1| at that minute of   |
//|  the session over the last N sessions;                           |
//|  upper = max(open, previous close) x (1 + sigma)                 |
//|  lower = min(open, previous close) x (1 - sigma)                 |
//|  every 30 min from 10:00 New York: long above the upper band,    |
//|  short below the lower band; exit when price is back inside the  |
//|  band or crosses the session VWAP; flat at 16:00 New York.       |
//+------------------------------------------------------------------+
#property copyright "Augusto Martin D'anna"
#property version   "1.00"
#property description "Intraday momentum on US indices (Nasdaq 100): trades breakouts of a noise band built from the last 14 sessions,"
#property description "checked every 30 minutes from 10:00 New York, exits back inside the band or across the session VWAP, flat at 16:00."
#property description "Rules from Zarattini, Aziz & Barbon (2024). Not financial advice."

#include <Trade\Trade.mqh>

enum ENUM_SERVER_CLOCK
  {
   CLOCK_NY7  = 0, // New York + 7 (most brokers: 00:00 = 17:00 NY)
   CLOCK_EU   = 1, // Central Europe (UTC+1, summer UTC+2)
   CLOCK_UTC  = 2, // UTC
   CLOCK_AUTO = 3  // Automatic (live accounts only, not in the tester)
  };

enum ENUM_SIZE_MODE
  {
   SIZE_EXPOSURE = 0, // Exposure: notional as % of balance
   SIZE_FIXED    = 1  // Fixed lot
  };

input group "Position size"
input ENUM_SIZE_MODE    InpSizeMode  = SIZE_EXPOSURE; // Size mode
input double            InpExposure  = 100;           // Notional, % of balance (100 = 1x, no leverage)
input double            InpFixedLot  = 0.1;           // Fixed lot
input double            InpMaxLot    = 0;             // Maximum lot (0 = broker maximum)
input double            InpStopPct   = 0;             // Emergency stop, % of price (0 = off; the paper has none)

input group "Strategy (paper values)"
input int    InpLookback  = 14;    // Sessions in the noise average
input int    InpOpenNy    = 570;   // Session open, minutes after 00:00 NY (570 = 09:30)
input int    InpFirstNy   = 600;   // First check (600 = 10:00)
input int    InpLastNy    = 930;   // Last check (930 = 15:30)
input int    InpEveryMin  = 30;    // Minutes between checks
input int    InpFlatNy    = 960;   // Flat at (960 = 16:00)
input bool   InpUseVwap   = true;  // Trail the exit with the session VWAP

input group "Broker"
input ENUM_SERVER_CLOCK InpClock     = CLOCK_NY7; // Broker server clock
input double            InpMaxSpread = 0;         // Skip entries if spread is above (points, 0 = off)
input long              InpMagic     = 20261121;  // Magic number
input string            InpComment   = "NoiseBand"; // Order comment

CTrade   trade;
datetime g_lastBar = 0;
datetime g_nextTry = 0;

//--- time --------------------------------------------------------------
int DayOfWeek(datetime t) { MqlDateTime s; TimeToStruct(t, s); return s.day_of_week; }
int YearOf(datetime t)    { MqlDateTime s; TimeToStruct(t, s); return s.year; }
datetime MakeDate(int y, int m, int d) { MqlDateTime s; ZeroMemory(s); s.year = y; s.mon = m; s.day = d; return StructToTime(s); }
datetime NthSunday(int y, int m, int n) { datetime d = MakeDate(y, m, 1); while(DayOfWeek(d) != 0) d += 86400; return d + (n - 1) * 7 * 86400; }
datetime LastSunday(int y, int m) { datetime d = MakeDate(y, m, 31); while(DayOfWeek(d) != 0) d -= 86400; return d; }
bool UsSummer(datetime utc) { int y = YearOf(utc); return utc >= NthSunday(y, 3, 2) + 7 * 3600 && utc < NthSunday(y, 11, 1) + 6 * 3600; }
bool EuSummer(datetime utc) { int y = YearOf(utc); return utc >= LastSunday(y, 3) + 3600 && utc < LastSunday(y, 10) + 3600; }
datetime UtcToNy(datetime utc) { return utc - (UsSummer(utc) ? 4 : 5) * 3600; }
datetime NyToUtc(datetime ny) { datetime u = ny + 4 * 3600; return UsSummer(u) ? u : ny + 5 * 3600; }

datetime ServerToUtc(datetime srv)
  {
   switch(InpClock)
     {
      case CLOCK_NY7: return NyToUtc(srv - 7 * 3600);
      case CLOCK_EU:  { datetime u = srv - 2 * 3600; return EuSummer(u) ? u : srv - 3600; }
      case CLOCK_UTC: return srv;
      default:        { long off = (long)MathRound((double)(TimeTradeServer() - TimeGMT()) / 900.0) * 900; return (datetime)(srv - off); }
     }
  }

datetime ServerToNy(datetime srv) { return UtcToNy(ServerToUtc(srv)); }
int MinuteOfDay(datetime t) { return (int)((t % 86400) / 60); }

//--- sessions ---------------------------------------------------------------
// One regular session (NY open .. flat): open price, last close and |close/open - 1| for every minute (carried forward
// over missing bars). Sessions missing the opening minute or ending early (half days) are not used for sigma.
struct Session
  {
   long   day;
   double open;
   double close;
   bool   full;
   double move[];
  };

int SessionLength() { return InpFlatNy - InpOpenNy; }

// Builds the sessions found in the closed M1 bars m[0..last] (oldest first). Today's session is the last one.
int BuildSessions(const MqlRates &m[], int last, Session &s[])
  {
   int len = SessionLength(), k = -1;
   ArrayResize(s, 0, 64);
   for(int i = 0; i <= last; i++)
     {
      datetime ny = ServerToNy(m[i].time);
      int j = MinuteOfDay(ny) - InpOpenNy;
      if(j < 0 || j >= len) continue;
      long day = (long)ny / 86400;
      if(k < 0 || s[k].day != day)
        {
         if(j != 0) continue;                       // the session must start with its opening bar
         k++;
         ArrayResize(s, k + 1, 64);
         s[k].day = day; s[k].open = m[i].open; s[k].full = false;
         ArrayResize(s[k].move, len);
         ArrayInitialize(s[k].move, EMPTY_VALUE);
        }
      s[k].close = m[i].close;
      s[k].move[j] = MathAbs(m[i].close / s[k].open - 1.0);
      if(j >= len - 10) s[k].full = true;           // reached the last 10 minutes: a regular session
     }
   for(int a = 0; a <= k; a++)                        // carry forward over missing minutes
      for(int j = 1; j < len; j++)
         if(s[a].move[j] == EMPTY_VALUE) s[a].move[j] = s[a].move[j - 1];
   return k + 1;
  }

// Session VWAP of today up to bar `last` (typical price x tick volume; plain average if there is no volume)
double SessionVwap(const MqlRates &m[], int last, long day)
  {
   double pv = 0, vol = 0, sum = 0;
   int cnt = 0;
   for(int i = last; i >= 0; i--)
     {
      datetime ny = ServerToNy(m[i].time);
      if((long)ny / 86400 != day || MinuteOfDay(ny) < InpOpenNy) break;
      double tp = (m[i].high + m[i].low + m[i].close) / 3.0;
      pv += tp * (double)m[i].tick_volume; vol += (double)m[i].tick_volume; sum += tp; cnt++;
     }
   if(cnt == 0) return 0;
   return vol > 0 ? pv / vol : sum / cnt;
  }

//--- trading helpers ----------------------------------------------------------
int MyPosition(ulong &ticket)
  {
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong t = PositionGetTicket(i);
      if(t == 0) continue;
      if(PositionGetString(POSITION_SYMBOL) == _Symbol && PositionGetInteger(POSITION_MAGIC) == InpMagic)
        {
         ticket = t;
         return PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY ? 1 : -1;
        }
     }
   return 0;
  }

double NormalizeLot(double lot)
  {
   double step = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP), mn = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double mx = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   if(InpMaxLot > 0) mx = MathMin(mx, InpMaxLot);
   if(step <= 0) step = mn;
   lot = MathFloor(lot / step + 1e-9) * step;
   if(lot < mn) return 0;
   return NormalizeDouble(MathMin(lot, mx), 8);
  }

double LotFor(double price)
  {
   if(InpSizeMode == SIZE_FIXED) return NormalizeLot(InpFixedLot);
   double cs = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_CONTRACT_SIZE);
   double profit = 0;                                 // value of a 1% move on one lot, in account currency
   if(!OrderCalcProfit(ORDER_TYPE_BUY, _Symbol, 1.0, price, price * 1.01, profit) || profit <= 0 || cs <= 0) return 0;
   double notionalPerLot = profit * 100.0;
   return NormalizeLot(AccountInfoDouble(ACCOUNT_BALANCE) * InpExposure / 100.0 / notionalPerLot);
  }

bool EnoughMargin(ENUM_ORDER_TYPE type, double lot, double price)
  {
   double need = 0;
   if(!OrderCalcMargin(type, _Symbol, lot, price, need)) return false;
   return need < AccountInfoDouble(ACCOUNT_MARGIN_FREE);
  }

void Open(int dir)
  {
   if(InpMaxSpread > 0 && SymbolInfoInteger(_Symbol, SYMBOL_SPREAD) > InpMaxSpread)
     { PrintFormat("Entry skipped: spread %d > %.0f", SymbolInfoInteger(_Symbol, SYMBOL_SPREAD), InpMaxSpread); return; }
   double price = dir > 0 ? SymbolInfoDouble(_Symbol, SYMBOL_ASK) : SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double lot = LotFor(price);
   if(lot <= 0) { Print("Entry skipped: lot below the broker minimum"); return; }
   ENUM_ORDER_TYPE type = dir > 0 ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
   if(!EnoughMargin(type, lot, price)) { Print("Entry skipped: not enough free margin (lower the exposure)"); return; }
   double sl = 0;
   if(InpStopPct > 0) sl = NormalizeDouble(price * (1.0 - dir * InpStopPct / 100.0), _Digits);
   bool ok = dir > 0 ? trade.Buy(lot, _Symbol, 0, sl, 0, InpComment) : trade.Sell(lot, _Symbol, 0, sl, 0, InpComment);
   if(!ok) PrintFormat("%s failed: %d %s", dir > 0 ? "Buy" : "Sell", trade.ResultRetcode(), trade.ResultRetcodeDescription());
  }

//--- decision (once per new M1 bar, at the check times) -------------------------
void Decide()
  {
   int len = SessionLength();
   MqlRates m[];
   ArraySetAsSeries(m, false);
   int want = (InpLookback + 8) * 1440;               // enough calendar days of M1 bars for the lookback
   int n = CopyRates(_Symbol, PERIOD_M1, 1, want, m);  // closed bars only
   if(n < 100) return;
   int u = n - 1;
   datetime nyClose = ServerToNy(m[u].time) + 60;      // the last closed bar ends now
   int now = MinuteOfDay(nyClose);
   if(now < InpFirstNy || now > InpLastNy || (now - InpFirstNy) % InpEveryMin != 0) return;
   int dow = DayOfWeek(nyClose);
   if(dow < 1 || dow > 5) return;

   Session s[];
   int k = BuildSessions(m, u, s);
   if(k < 2 || s[k - 1].day != (long)nyClose / 86400) return;   // today has no session open bar
   int j = now - 1 - InpOpenNy;                        // minute index of the last closed bar
   if(j < 0 || j >= len) return;
   // sigma: average of the same minute over the previous regular sessions
   double sum = 0;
   int cnt = 0;
   for(int a = k - 2; a >= 0 && cnt < InpLookback; a--)
      if(s[a].full) { sum += s[a].move[j]; cnt++; }
   if(cnt < InpLookback) { Print("Not enough history for the noise band yet"); return; }
   int prev = k - 2;
   while(prev >= 0 && !s[prev].full) prev--;
   if(prev < 0) return;
   double sigma = sum / cnt, o = s[k - 1].open, pc = s[prev].close;
   double upper = MathMax(o, pc) * (1 + sigma), lower = MathMin(o, pc) * (1 - sigma);
   double vwap = InpUseVwap ? SessionVwap(m, u, s[k - 1].day) : 0;
   double p = m[u].close;

   ulong t;
   int pos = MyPosition(t);
   if(pos > 0 && p < (InpUseVwap ? MathMax(upper, vwap) : upper)) { if(trade.PositionClose(t)) pos = 0; }
   else if(pos < 0 && p > (InpUseVwap ? MathMin(lower, vwap) : lower)) { if(trade.PositionClose(t)) pos = 0; }
   if(pos == 0 && now < InpFlatNy)
     {
      if(p > upper) Open(1);
      else if(p < lower) Open(-1);
     }
   PrintFormat("%02d:%02d NY | price %.2f | band %.2f - %.2f | VWAP %.2f | position %d", now / 60, now % 60, p, lower, upper, vwap, MyPosition(t));
  }

void FlatAtClose()
  {
   ulong t;
   if(MyPosition(t) == 0) return;
   datetime nowSrv = TimeCurrent();
   if(MinuteOfDay(ServerToNy(nowSrv)) < InpFlatNy || nowSrv < g_nextTry) return;
   if(!trade.PositionClose(t)) g_nextTry = nowSrv + 300;        // market closed: retry every 5 minutes
  }

//--- events ---------------------------------------------------------------------
int OnInit()
  {
   if(InpLookback < 1 || InpEveryMin < 1 || InpOpenNy < 0 || InpFlatNy <= InpOpenNy || InpFirstNy <= InpOpenNy || InpLastNy >= InpFlatNy)
     { Print("Check the time inputs: open < first check <= last check < flat"); return INIT_PARAMETERS_INCORRECT; }
   if(InpSizeMode == SIZE_EXPOSURE && InpExposure <= 0) { Print("Exposure must be above 0"); return INIT_PARAMETERS_INCORRECT; }
   if(InpClock == CLOCK_AUTO && MQLInfoInteger(MQL_TESTER)) Print("Automatic clock does not work in the tester: choose the broker clock");
   trade.SetExpertMagicNumber(InpMagic);
   trade.SetDeviationInPoints(50);
   trade.SetTypeFillingBySymbol(_Symbol);
   return INIT_SUCCEEDED;
  }

void OnTick()
  {
   FlatAtClose();
   datetime bar = iTime(_Symbol, PERIOD_M1, 0);
   if(bar == 0 || bar == g_lastBar) return;
   g_lastBar = bar;
   Decide();
  }
//+------------------------------------------------------------------+

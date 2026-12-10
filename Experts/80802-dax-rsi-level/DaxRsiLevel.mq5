//+------------------------------------------------------------------+
//| DaxRsiLevel.mq5                                                  |
//| Long-only H1 momentum for the DAX (GER40 / DE40 / DAX40 / GER30):|
//|  signal on the last closed H1 bar: RSI(10) > 70 and close >      |
//|  SMA(100); buy at the open of the next bar if it opens between   |
//|  17:00 and 19:59 Madrid time; target entry + 1.5 x ATR(14),      |
//|  stop entry - 1.5 x ATR(14); closed after 12 hours otherwise.    |
//| Idea from an Instagram video; the stop, the 12-hour time exit    |
//| and the exit rules were set by us. Not financial advice.         |
//+------------------------------------------------------------------+
#property copyright "Augusto Martin D'anna"
#property version   "1.00"
#property description "Long-only DAX H1 momentum: RSI(10) > 70 above the SMA(100), entries 17:00-19:59 Madrid time,"
#property description "target and stop 1.5 x ATR(14) (Wilder), time exit after 12 hours. Runs on the chart symbol."
#property description "Experimental/educational: the edge in our tests is small and not statistically significant. Not financial advice."

#include <Trade\Trade.mqh>

enum ENUM_SERVER_CLOCK
  {
   CLOCK_AUTO = 0, // Automatic (TimeGMT; in the tester: New York + 7)
   CLOCK_NY7  = 1, // New York + 7 (most brokers: 00:00 = 17:00 NY)
   CLOCK_EU   = 2, // Central Europe (UTC+1, summer UTC+2)
   CLOCK_UTC  = 3  // UTC
  };

enum ENUM_SIZE_MODE
  {
   SIZE_RISK  = 0, // Risk % of balance at the stop
   SIZE_FIXED = 1  // Fixed lot
  };

input group "Strategy"
input int    RsiPeriod       = 10;   // RSI period (Wilder)
input double RsiLevel        = 70;   // RSI above
input int    SmaPeriod       = 100;  // SMA period (close above it)
input int    AtrPeriod       = 14;   // ATR period
input double TpAtrMult       = 1.5;  // Target, x ATR
input double StopAtrMult     = 1.5;  // Stop, x ATR (not in the original video)
input int    StartHourMadrid = 17;   // First entry hour, Madrid time
input int    EndHourMadrid   = 20;   // Entries before this hour, Madrid time
input int    MaxHoldHours    = 12;   // Close after this many hours (0 = off)

input group "Position size"
input ENUM_SIZE_MODE SizeMode    = SIZE_RISK; // Size mode
input double         RiskPercent = 0.5;       // Risk per trade, % of balance
input double         FixedLot    = 0.1;       // Fixed lot

input group "Broker"
input ENUM_SERVER_CLOCK ServerClock = CLOCK_AUTO; // Broker server clock
input long              MagicNumber = 20261209;   // Magic number
input string            OrderComment = "DaxRsiLevel"; // Order comment

CTrade   trade;
int      hRsi = INVALID_HANDLE, hSma = INVALID_HANDLE;
datetime g_lastBar = 0;

//--- time ------------------------------------------------------------------
int YearOf(datetime t)    { MqlDateTime s; TimeToStruct(t, s); return s.year; }
int HourOf(datetime t)    { MqlDateTime s; TimeToStruct(t, s); return s.hour; }
int DayOfWeek(datetime t) { MqlDateTime s; TimeToStruct(t, s); return s.day_of_week; }
datetime MakeDate(int y, int m, int d) { MqlDateTime s; ZeroMemory(s); s.year = y; s.mon = m; s.day = d; return StructToTime(s); }
datetime NthSunday(int y, int m, int n) { datetime d = MakeDate(y, m, 1); while(DayOfWeek(d) != 0) d += 86400; return d + (n - 1) * 7 * 86400; }
datetime LastSunday(int y, int m) { datetime d = MakeDate(y, m, 31); while(DayOfWeek(d) != 0) d -= 86400; return d; }
// EU summer time: last Sunday of March 01:00 UTC to last Sunday of October 01:00 UTC
bool EuSummer(datetime utc) { int y = YearOf(utc); return utc >= LastSunday(y, 3) + 3600 && utc < LastSunday(y, 10) + 3600; }
bool UsSummer(datetime utc) { int y = YearOf(utc); return utc >= NthSunday(y, 3, 2) + 7 * 3600 && utc < NthSunday(y, 11, 1) + 6 * 3600; }
datetime UtcToMadrid(datetime utc) { return utc + (EuSummer(utc) ? 2 : 1) * 3600; }

datetime ServerToUtc(datetime srv)
  {
   ENUM_SERVER_CLOCK c = ServerClock;
   if(c == CLOCK_AUTO && MQLInfoInteger(MQL_TESTER)) c = CLOCK_NY7;   // TimeGMT() equals server time in the tester
   switch(c)
     {
      case CLOCK_NY7: { datetime u = srv - 7 * 3600 + 4 * 3600; return UsSummer(u) ? u : srv - 7 * 3600 + 5 * 3600; }
      case CLOCK_EU:  { datetime u = srv - 2 * 3600; return EuSummer(u) ? u : srv - 3600; }
      case CLOCK_UTC: return srv;
      default:        { long off = (long)MathRound((double)(TimeTradeServer() - TimeGMT()) / 900.0) * 900; return (datetime)(srv - off); }
     }
  }

//--- helpers -------------------------------------------------------------------
bool MyPosition(ulong &ticket)
  {
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong t = PositionGetTicket(i);
      if(t == 0) continue;
      if(PositionGetString(POSITION_SYMBOL) == _Symbol && PositionGetInteger(POSITION_MAGIC) == MagicNumber)
        { ticket = t; return true; }
     }
   return false;
  }

double NormalizeLot(double lot)
  {
   double step = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP), mn = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double mx = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   if(step <= 0) step = mn;
   if(step <= 0) return 0;
   lot = MathFloor(lot / step + 1e-9) * step;
   if(lot < mn) return 0;
   return NormalizeDouble(MathMin(lot, mx), 8);
  }

double LotFor(double price, double sl)
  {
   if(SizeMode == SIZE_FIXED) return NormalizeLot(FixedLot);
   double loss = 0;                                    // loss of one lot at the stop, account currency (negative)
   if(!OrderCalcProfit(ORDER_TYPE_BUY, _Symbol, 1.0, price, sl, loss) || loss >= 0) return 0;
   return NormalizeLot(AccountInfoDouble(ACCOUNT_BALANCE) * RiskPercent / 100.0 / -loss);
  }

// Wilder ATR (as in the backtest) of the last closed H1 bar. The built-in iATR is a simple average of the true range.
bool WilderAtr(double &atr)
  {
   int want = MathMax(50 * AtrPeriod, 500);            // warm-up: the seed weighs (1 - 1/n)^bars, negligible here
   MqlRates r[];
   int n = CopyRates(_Symbol, PERIOD_H1, 1, want, r);   // oldest first, closed bars only
   if(n < AtrPeriod * 3) return false;
   atr = r[0].high - r[0].low;
   for(int i = 1; i < n; i++)
     {
      double tr = MathMax(r[i].high, r[i - 1].close) - MathMin(r[i].low, r[i - 1].close);
      atr += (tr - atr) / AtrPeriod;
     }
   return atr > 0;
  }

bool Read(int handle, int buffer, double &v)
  {
   double b[1];
   if(CopyBuffer(handle, buffer, 1, 1, b) != 1 || b[0] == EMPTY_VALUE) return false;
   v = b[0];
   return true;
  }

//--- entry -----------------------------------------------------------------------
void TryEntry(datetime barOpen)
  {
   int hm = HourOf(UtcToMadrid(ServerToUtc(barOpen)));
   if(hm < StartHourMadrid || hm >= EndHourMadrid) return;
   double rsi, sma, atr, close1 = iClose(_Symbol, PERIOD_H1, 1);
   if(!Read(hRsi, 0, rsi) || !Read(hSma, 0, sma) || !WilderAtr(atr) || close1 <= 0 || atr <= 0) return;
   if(!(rsi > RsiLevel && close1 > sma)) return;

   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK), bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   if(ask <= 0 || bid <= 0) return;
   double sl = NormalizeDouble(ask - StopAtrMult * atr, _Digits), tp = NormalizeDouble(ask + TpAtrMult * atr, _Digits);
   double minDist = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL) * _Point;
   if(bid - sl <= minDist || tp - bid <= minDist)
     { Print("Entry skipped: stop/target closer than the broker stops level"); return; }
   double lot = LotFor(ask, sl);
   if(lot <= 0) { Print("Entry skipped: lot below the broker minimum (raise RiskPercent or use a fixed lot)"); return; }
   double margin = 0;
   if(!OrderCalcMargin(ORDER_TYPE_BUY, _Symbol, lot, ask, margin) || margin >= AccountInfoDouble(ACCOUNT_MARGIN_FREE))
     { Print("Entry skipped: not enough free margin"); return; }
   if(!trade.Buy(lot, _Symbol, 0, sl, tp, OrderComment))
      PrintFormat("Buy failed: %u %s", trade.ResultRetcode(), trade.ResultRetcodeDescription());
  }

//--- events ------------------------------------------------------------------------
int OnInit()
  {
   if(RsiPeriod < 2 || SmaPeriod < 1 || AtrPeriod < 1 || TpAtrMult <= 0 || StopAtrMult <= 0 || RiskPercent <= 0 ||
      StartHourMadrid < 0 || EndHourMadrid > 24 || StartHourMadrid >= EndHourMadrid || MaxHoldHours < 0)
     { Print("Invalid inputs"); return INIT_PARAMETERS_INCORRECT; }
   hRsi = iRSI(_Symbol, PERIOD_H1, RsiPeriod, PRICE_CLOSE);
   hSma = iMA(_Symbol, PERIOD_H1, SmaPeriod, 0, MODE_SMA, PRICE_CLOSE);
   if(hRsi == INVALID_HANDLE || hSma == INVALID_HANDLE)
     { Print("Could not create the indicators"); return INIT_FAILED; }
   trade.SetExpertMagicNumber(MagicNumber);
   trade.SetTypeFillingBySymbol(_Symbol);
   trade.SetDeviationInPoints(50);
   g_lastBar = iTime(_Symbol, PERIOD_H1, 0);           // no late entry in the bar the EA is attached in
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   if(hRsi != INVALID_HANDLE) IndicatorRelease(hRsi);
   if(hSma != INVALID_HANDLE) IndicatorRelease(hSma);
  }

void OnTick()
  {
   ulong ticket;
   bool open = MyPosition(ticket);
   if(open && MaxHoldHours > 0 && TimeCurrent() - (datetime)PositionGetInteger(POSITION_TIME) >= MaxHoldHours * 3600)
     {
      if(!trade.PositionClose(ticket))
         PrintFormat("Time exit failed: %u %s", trade.ResultRetcode(), trade.ResultRetcodeDescription());
      return;
     }
   datetime bar = iTime(_Symbol, PERIOD_H1, 0);
   if(bar == 0 || bar == g_lastBar) return;
   g_lastBar = bar;                                    // one decision per new H1 bar, at its first tick
   if(!open && SymbolInfoInteger(_Symbol, SYMBOL_TRADE_MODE) == SYMBOL_TRADE_MODE_FULL) TryEntry(bar);
  }
//+------------------------------------------------------------------+

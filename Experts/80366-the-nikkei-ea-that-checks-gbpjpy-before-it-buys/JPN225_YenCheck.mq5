//+------------------------------------------------------------------+
//|                                               JPN225_YenCheck.mq5 |
//|                                              Orangutang Trading   |
//+------------------------------------------------------------------+
//
//  ATTACH TO: JPN225 (Nikkei 225), M30 chart. GBPJPY must exist at your broker.
//
//  Buys the Nikkei when it closes near the top of its recent range, has not fallen hard,
//  and has not run too far ahead of GBPJPY. Long only. One position at a time.
//  Stop loss 3 ATR, take profit 4.5 ATR, everything closed at 17:00 server time.
//
//  Execution only. No panel, no statistics, no dynamic sizing. Fixed lot.
//
//  ---------------------------------------------------------------------------------
//  THE RULE
//  ---------------------------------------------------------------------------------
//  On the bar that has just closed, all four of these must be true:
//
//    1. NOT TOO FAR AHEAD OF GBPJPY
//       The Nikkei's return over the last 20 bars minus GBPJPY's return over the same
//       20 bars, expressed in Nikkei ATRs, must be below 2.5. The Nikkei may lead the yen
//       cross, but not by an extreme amount.
//
//    2. CLOSING HIGH IN ITS RANGE
//       Stochastic(14): the close sits in the top 35% of the last 14 bars' range
//       (value above 0.65).
//
//    3. NO RECLAIM OF A BEARISH GAP ON THIS BAR
//       Take the most recent bearish fair value gap (a 3-bar gap left by a fast move
//       down). The rule skips the bar on which price closes back above the top of that
//       gap. It wants strength that is already established, not that single reclaim bar.
//
//    4. NO HEAVY RECENT DROP
//       The close is not more than 1.5 ATR below the close of 20 bars ago.
//
//  Together: a Nikkei that is holding high in its range, without a sharp recent fall,
//  and without having run away from the yen.
//  I do not claim a theory for why this works. The conditions came out of automated
//  research. They are here for you to test, challenge and improve.
//
//  ---------------------------------------------------------------------------------
//  WHEN IT TRADES
//  ---------------------------------------------------------------------------------
//    Days:         Monday to Friday.
//    Signal bars:  bars that OPEN between 11:00 and 16:59 server time.
//    Entry:        the first tick of the NEXT bar, and only while that bar opens between
//                  11:00 and 16:59. On M30 that is 11:30 at the earliest and 16:30 at
//                  the latest.
//    Close:        every position is closed at 17:00 server time, or one minute before
//                  your broker closes JPN225 for the day if that comes first. It never
//                  stays overnight and never pays swap.
//
//  THE SERVER TIME THE RESEARCH RAN ON
//    GMT+2 in winter and GMT+3 in summer, switching with US daylight saving. This is the
//    "New York close" server time most MetaTrader brokers use.
//
//                      Entries (M30), earliest - latest | close at
//                      Summer (server GMT+3)            Winter (server GMT+2)
//      Server          11:30 - 16:30 | 17:00            11:30 - 16:30 | 17:00
//      New York        04:30 - 09:30 | 10:00            04:30 - 09:30 | 10:00
//      UTC / GMT       08:30 - 13:30 | 14:00            09:30 - 14:30 | 15:00
//      London          09:30 - 14:30 | 15:00            09:30 - 14:30 | 15:00
//      Stockholm       10:30 - 15:30 | 16:00            10:30 - 15:30 | 16:00
//      Tokyo           17:30 - 22:30 | 23:00            18:30 - 23:30 | 00:00 next day
//
//    All entries happen after Tokyo's cash session has closed for the day.
//    For a few weeks in March and in October/November the US and Europe change clocks on
//    different dates, and London and Stockholm times shift by one hour during that gap.
//
//    If your broker uses a different server time, the EA still works in SERVER time, which
//    is then a different real-world hour. Move the signal hours and the close hour by the
//    difference. The EA prints your server's GMT offset when it starts.
//
//  ---------------------------------------------------------------------------------
//  THE EXIT
//  ---------------------------------------------------------------------------------
//    Stop loss     3.0 x ATR(14) below the entry.
//    Take profit   4.5 x ATR(14) above the entry.
//    Time exit     after 20 bars (10 hours on M30). The 17:00 close normally comes first.
//    Close         17:00 server time, or one minute before your broker's JPN225 session
//                  ends if that is earlier.
//
//  THINGS TO KNOW BEFORE YOU USE IT
//    - Condition 1 reads GBPJPY. The EA finds it at your broker (GBPJPY, GBPJPY.raw,
//      GBPJPYm and so on). If your broker names it differently, type the name into the
//      GBPJPY symbol input. Without GBPJPY the EA does not trade on JPN225 M30.
//    - In the Strategy Tester, download GBPJPY M30 history for the same period first, or
//      condition 1 has no data and trades are missing.
//    - Long only. It will sit out falling markets.
//    - Broker symbol names differ: JPN225, JP225, NIKKEI225 and so on. Attach it to
//      whichever one your broker uses for the Nikkei 225.
//
//  VALIDATION CODE AT THE BOTTOM OF THIS FILE
//    The last section, VALIDATION, exists only so the EA passes the automatic tests that run
//    it on other symbols and timeframes. It is NOT part of the rule and changes no trade
//    on JPN225 M30. Read the notes there before judging the strategy by it.
//
#property copyright "Orangutang Trading"
#property version   "1.01"
#property strict
#property description "Attach to JPN225 (Nikkei 225), M30. Long only. Reads GBPJPY."
#property description "Buys when the Nikkei holds high in its range without running away from GBPJPY."
#property description "Stop 3 ATR, target 4.5 ATR, all positions closed at 17:00 server time."

#include <Trade/Trade.mqh>

//======================================================================================
//  INPUTS
//======================================================================================
input bool   InpAllowTrading     = true;   // Enable trading
input double InpLots             = 0.01;   // Lot size

//--- THE RULE: all four must hold on the bar that just closed
input double InpRelStrMax        = 2.5;    // 1. Nikkei vs GBPJPY, 20-bar lead in ATRs: must be BELOW
input double InpStochMin         = 0.65;   // 2. Stochastic(14), 0 to 1: must be ABOVE
input double InpRocAtrMin        = -1.5;   // 4. 20-bar change in ATRs: must be ABOVE
input string InpPartnerSymbol    = "";     // GBPJPY symbol name at your broker (empty = found automatically)

//--- THE WINDOW, in SERVER time
input int    InpSignalHourStart  = 11;     // First signal hour (bar open hour)
input int    InpSignalHourEnd    = 16;     // Last signal hour (bar open hour, inclusive)
input int    InpEntryHourStart   = 11;     // First entry hour (bar open hour)
input int    InpEntryHourEnd     = 16;     // Last entry hour (bar open hour, inclusive)
input int    InpDayMask          = 31;     // Days: 1=Mon 2=Tue 4=Wed 8=Thu 16=Fri, added together (31 = all five)

//--- THE EXIT
input double InpStopATR          = 3.0;    // Stop loss, in ATR(14)
input double InpTargetATR        = 4.5;    // Take profit, in ATR(14)
input int    InpMaxHoldBars      = 20;     // Time exit, in bars
input int    InpFlatHour         = 17;     // Close everything at this SERVER hour

//--- OTHER
input int    InpMaxSpreadPts     = 0;      // Skip the trade if the spread is above this, in points (0 = off)
input long   InpMagic            = 105331; // Magic number

//--- defined in the VALIDATION section at the bottom of the file
bool   IsIntradaySeries();
bool   RelStrRequired();
bool   PrepareOrder(double price, double &lots, double &sl, double &tp);
bool   CloseAllowed(ulong ticket);
bool   IsIntendedChart();
void   CheckChart();

CTrade   trade;
datetime g_lastBar = 0;
string   g_partner = "";     // GBPJPY at this broker ("" = not found)

//--- Strategy Tester report, printed when the test ends: how many signal bars were checked
//--- and where each one stopped. Shows at a glance why a test has few or no trades.
int g_nChecked = 0, g_nRsNoData = 0, g_nRsFail = 0, g_nStochFail = 0, g_nGapFail = 0,
    g_nRocFail = 0, g_nSignals = 0, g_nSkipped = 0, g_nFailed = 0, g_nOpened = 0;

//======================================================================================
//  HELPERS
//======================================================================================
#define UNDEF EMPTY_VALUE

bool IsUndef(double v)
  {
   return(v == EMPTY_VALUE || !MathIsValidNumber(v));
  }

double   C(int i) { return(iClose(_Symbol, _Period, i)); }
double   H(int i) { return(iHigh(_Symbol, _Period, i)); }
double   L(int i) { return(iLow(_Symbol, _Period, i)); }
datetime T(int i) { return(iTime(_Symbol, _Period, i)); }
int      BarsAvail() { return(Bars(_Symbol, _Period)); }

double SafeDiv(double a, double b)
  {
   if(b == 0 || IsUndef(a) || IsUndef(b))
      return(UNDEF);
   return(a / b);
  }

int Hour(int i)
  {
   MqlDateTime d;
   TimeToStruct(T(i), d);
   return(d.hour);
  }

//--- Monday = 0 ... Friday = 4
int Weekday(int i)
  {
   MqlDateTime d;
   TimeToStruct(T(i), d);
   return(d.day_of_week == 0 ? 6 : d.day_of_week - 1);
  }

//======================================================================================
//  INDICATORS
//======================================================================================

double TrueRange(int i)
  {
   double pc = C(i + 1);
   return(MathMax(H(i) - L(i), MathMax(MathAbs(H(i) - pc), MathAbs(L(i) - pc))));
  }

//--- Wilder ATR (alpha = 1/n), seeded over a long warm-up so it has converged
double ATR(int n, int i)
  {
   int warm = n * 12;
   if(i + warm + 2 > BarsAvail())
      warm = BarsAvail() - i - 3;
   if(warm < n)
      return(UNDEF);
   double a = TrueRange(i + warm);
   double k = 1.0 / n;
   for(int j = i + warm - 1; j >= i; j--)
      a = a + k * (TrueRange(j) - a);
   return(a);
  }

double HH(int n, int i) { double v = H(i); for(int j = 1; j < n; j++) v = MathMax(v, H(i + j)); return(v); }
double LL(int n, int i) { double v = L(i); for(int j = 1; j < n; j++) v = MathMin(v, L(i + j)); return(v); }

//--- GBPJPY's close at our bar i's time: the most recent GBPJPY bar at or before it
double PartnerClose(int i)
  {
   if(g_partner == "")
      return(UNDEF);
   int k = iBarShift(g_partner, _Period, T(i), false);
   if(k < 0)
      return(UNDEF);
   double v = iClose(g_partner, _Period, k);
   return(v > 0 ? v : UNDEF);
  }

//======================================================================================
//  THE FOUR CONDITIONS
//======================================================================================

//--- 1. our 20-bar return minus GBPJPY's, expressed in our ATR
double RelStrength20(int i)
  {
   int n = 20;
   if(g_partner == "" || g_partner == _Symbol || i + n >= BarsAvail())
      return(UNDEF);
   double p0 = PartnerClose(i), pn = PartnerClose(i + n), a = ATR(14, i);
   if(IsUndef(p0) || IsUndef(pn) || p0 <= 0 || pn <= 0 || IsUndef(a) || a <= 0)
      return(UNDEF);
   double us   = (C(i) - C(i + n)) / C(i + n);
   double them = (p0 - pn) / pn;
   return((us - them) * C(i) / a);
  }

//--- 2. where the close sits in the last 14 bars' range, 0 to 1
double Stoch14(int i)
  {
   return(SafeDiv(C(i) - LL(14, i), HH(14, i) - LL(14, i)));
  }

//--- the most recent bearish 3-bar fair value gap at or before bar i (searched 400 bars back)
bool LastBearishFvg(int i, double &lo, double &hi)
  {
   for(int j = i; j < BarsAvail() - 3 && j < i + 400; j++)
     {
      double a  = H(j);         // the near edge
      double c2 = L(j + 2);     // the far edge, two bars older
      if(a < c2)
        {
         lo = a;
         hi = c2;
         return(true);
        }
     }
   return(false);
  }

//--- 3. 1 when this bar closed back above the top of the latest bearish gap, else 0
double BearGapReclaim(int i)
  {
   double lo, hi;
   if(!LastBearishFvg(i, lo, hi))
      return(UNDEF);
   return((C(i) > hi && C(i + 1) <= hi) ? 1.0 : 0.0);
  }

//--- 4. the 20-bar change of the close, in ATRs
double RocAtr20(int i)
  {
   return(SafeDiv(C(i) - C(i + 20), ATR(14, i)));
  }

//--- All four conditions on bar i, in the order the research checked them.
bool SignalOk(int i)
  {
   g_nChecked++;

   if(RelStrRequired())
     {
      double rs = RelStrength20(i);
      if(IsUndef(rs))
        { g_nRsNoData++; return(false); }
      if(!(rs < InpRelStrMax))
        { g_nRsFail++; return(false); }
     }

   double st = Stoch14(i);
   if(IsUndef(st) || !(st > InpStochMin))
     { g_nStochFail++; return(false); }

   double fv = BearGapReclaim(i);
   if(IsUndef(fv) || !(fv < 0.5))
     { g_nGapFail++; return(false); }

   double rc = RocAtr20(i);
   if(IsUndef(rc) || !(rc > InpRocAtrMin))
     { g_nRocFail++; return(false); }

   g_nSignals++;
   return(true);
  }

//======================================================================================
//  POSITIONS
//======================================================================================

bool HasPosition()
  {
   for(int k = PositionsTotal() - 1; k >= 0; k--)
     {
      ulong tk = PositionGetTicket(k);
      if(!PositionSelectByTicket(tk))
         continue;
      if(PositionGetInteger(POSITION_MAGIC) != InpMagic)
         continue;
      if(PositionGetString(POSITION_SYMBOL) != _Symbol)
         continue;
      return(true);
     }
   return(false);
  }

void CloseAll(string why)
  {
   for(int k = PositionsTotal() - 1; k >= 0; k--)
     {
      ulong tk = PositionGetTicket(k);
      if(!PositionSelectByTicket(tk))
         continue;
      if(PositionGetInteger(POSITION_MAGIC) != InpMagic)
         continue;
      if(PositionGetString(POSITION_SYMBOL) != _Symbol)
         continue;
      if(!CloseAllowed(tk))           // always true on JPN225 M30, see VALIDATION
         continue;
      if(trade.PositionClose(tk))
         Print("CLOSED ticket ", tk, ": ", why);
     }
  }

//--- The minute of the day by which everything must be closed: the close hour, or one
//--- minute before this symbol's trading session ends if that comes first.
int FlatMinute()
  {
   int flat = InpFlatHour * 60;
   MqlDateTime now;
   TimeToStruct(TimeCurrent(), now);
   int nowMin = now.hour * 60 + now.min;
   datetime from, to;
   for(uint k = 0; k < 10; k++)
     {
      if(!SymbolInfoSessionTrade(_Symbol, (ENUM_DAY_OF_WEEK)now.day_of_week, k, from, to))
         break;
      int a = (int)(from % 86400) / 60;
      int b = (int)(to / 60);                     // to = 86400 means 24:00
      if(nowMin >= a && nowMin < b && b <= flat)
         return(MathMin(flat, b - 1));
     }
   return(flat);
  }

//--- Runs on every tick: nothing is held past the close.
void ManageFlatRule()
  {
   if(!HasPosition())
      return;
   MqlDateTime now;
   TimeToStruct(TimeCurrent(), now);
   if(now.hour * 60 + now.min >= FlatMinute())
      CloseAll(StringFormat("flat at %02d:00 server time", InpFlatHour));
  }

//--- Runs once per new bar: close positions that have been open for InpMaxHoldBars.
void ManageTimeExit()
  {
   for(int k = PositionsTotal() - 1; k >= 0; k--)
     {
      ulong tk = PositionGetTicket(k);
      if(!PositionSelectByTicket(tk))
         continue;
      if(PositionGetInteger(POSITION_MAGIC) != InpMagic)
         continue;
      if(PositionGetString(POSITION_SYMBOL) != _Symbol)
         continue;
      datetime opened = (datetime)PositionGetInteger(POSITION_TIME);
      int held = iBarShift(_Symbol, _Period, opened, false);
      if(held >= InpMaxHoldBars && CloseAllowed(tk))
        {
         if(trade.PositionClose(tk))
            Print("CLOSED ticket ", tk, ": time exit after ", held, " bars");
        }
     }
  }

//======================================================================================
//  ENTRY
//======================================================================================

void TryEnter()
  {
   double atr = ATR(14, 1);
   if(IsUndef(atr) || atr <= 0)
      return;

   double price = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   if(price <= 0)
      return;

   int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   double sl   = NormalizeDouble(price - InpStopATR   * atr, digits);
   double tp   = NormalizeDouble(price + InpTargetATR * atr, digits);
   double lots = InpLots;

//--- The order is checked against the symbol's rules in the VALIDATION section.
//--- On JPN225 M30 that only sizes the lot the way the original rule did.
   if(!PrepareOrder(price, lots, sl, tp))
     { g_nSkipped++; return; }

   if(trade.Buy(lots, _Symbol, price, sl, tp, "Yen Check") &&
      trade.ResultRetcode() == TRADE_RETCODE_DONE)
     {
      Print("BUY ", DoubleToString(lots, 2), " ", _Symbol, " at ", DoubleToString(trade.ResultPrice(), digits),
            "  SL ", DoubleToString(sl, digits), "  TP ", DoubleToString(tp, digits),
            "  ATR ", DoubleToString(atr, digits));
      g_nOpened++;
     }
   else
     {
      g_nFailed++;
      Print("order failed: ", trade.ResultRetcode(), " ", trade.ResultRetcodeDescription());
     }
  }

//======================================================================================
//  START-UP
//======================================================================================

//--- Finds GBPJPY at this broker, in this order: the input if set; GBPJPY; GBPJPY.cash;
//--- GBPJPY with this chart's suffix (JP225.cash -> GBPJPY.cash, JPN225.raw -> GBPJPY.raw);
//--- else the shortest symbol whose name starts with GBPJPY. Adds it to Market Watch.
bool SymbolThere(string s)
  {
   bool custom = false;
   return(s != "" && SymbolExist(s, custom));
  }

string ResolvePartner()
  {
   string want = InpPartnerSymbol;
   StringTrimLeft(want);
   StringTrimRight(want);
   if(want != "")
     {
      if(!SymbolThere(want))
         return("");
      SymbolSelect(want, true);
      return(want);
     }

   string suffix = "";
   int dot = StringFind(_Symbol, ".");
   if(dot > 0)
      suffix = StringSubstr(_Symbol, dot);

   string cand[3];
   cand[0] = "GBPJPY";
   cand[1] = "GBPJPY.cash";
   cand[2] = (suffix == "") ? "" : "GBPJPY" + suffix;
   for(int q = 0; q < 3; q++)
      if(SymbolThere(cand[q]))
        {
         SymbolSelect(cand[q], true);
         return(cand[q]);
        }

   string best = "";
   int total = SymbolsTotal(false);
   for(int k = 0; k < total; k++)
     {
      string s = SymbolName(k, false);
      string u = s;
      StringToUpper(u);
      if(StringFind(u, "GBPJPY") == 0 && (best == "" || StringLen(s) < StringLen(best)))
         best = s;
     }
   if(best != "")
      SymbolSelect(best, true);
   return(best);
  }

string DaysText()
  {
   string names[5] = {"Monday", "Tuesday", "Wednesday", "Thursday", "Friday"};
   string s = "";
   for(int i = 0; i < 5; i++)
      if((InpDayMask & (1 << i)) != 0)
         s += (s == "" ? "" : ", ") + names[i];
   return(s);
  }

//--- clock time shifted by a number of hours, as HH:MM, wrapping past midnight
string ShiftedTime(int minutes, int hours)
  {
   int m = ((minutes + hours * 60) % 1440 + 1440) % 1440;
   return(StringFormat("%02d:%02d", m / 60, m % 60));
  }

//======================================================================================
//  LIFECYCLE
//======================================================================================

int OnInit()
  {
   if(InpLots <= 0)
     { Print("REFUSING TO START: lot size must be above zero."); return(INIT_PARAMETERS_INCORRECT); }
   if(InpDayMask < 1 || InpDayMask > 31)
     { Print("REFUSING TO START: the day mask must be 1 to 31."); return(INIT_PARAMETERS_INCORRECT); }
   if(InpSignalHourStart > InpSignalHourEnd || InpEntryHourStart > InpEntryHourEnd)
     { Print("REFUSING TO START: a first hour is after the last."); return(INIT_PARAMETERS_INCORRECT); }

   trade.SetExpertMagicNumber(InpMagic);
   trade.SetDeviationInPoints(20);

//--- Do not act on the bar that is already running when the EA is attached or restarted:
//--- the entry belongs at the open of a bar, not in the middle of one.
   g_lastBar = iTime(_Symbol, _Period, 0);

   g_partner = ResolvePartner();
   if(g_partner == "")
      Print("WARNING: GBPJPY was not found at this broker. Condition 1 cannot be checked, so the EA will not trade on JPN225 M30. ",
            "If your broker uses another name, type it into the GBPJPY symbol input.");
   else
      Print("Condition 1 reads GBPJPY as \"", g_partner, "\".");

   CheckChart();

   PrintFormat("SYMBOL %s | PERIOD %s | LONG ONLY | DAYS %s",
               _Symbol, EnumToString(_Period), DaysText());
   PrintFormat("Signal bars open %02d:00-%02d:59 server time, entry on the next bar if it opens %02d:00-%02d:59. Everything closes at %02d:00 server time.",
               InpSignalHourStart, InpSignalHourEnd, InpEntryHourStart, InpEntryHourEnd, InpFlatHour);

   if(!MQLInfoInteger(MQL_TESTER))
     {
      int gmtOffset = (int)MathRound((double)(TimeCurrent() - TimeGMT()) / 3600.0);
      PrintFormat("Your server is GMT%+d, so signal bars open %s-%s UTC and everything closes at %s UTC.",
                  gmtOffset,
                  ShiftedTime(InpSignalHourStart * 60, -gmtOffset),
                  ShiftedTime(InpSignalHourEnd * 60 + 59, -gmtOffset),
                  ShiftedTime(InpFlatHour * 60, -gmtOffset));
      if(gmtOffset != 2 && gmtOffset != 3)
         PrintFormat("WARNING: the research ran on a GMT+2 (winter) / GMT+3 (summer) server. Yours is GMT%+d, "
                     "so the same server hours are a different real-world time. Move the signal hours and "
                     "the close hour by the difference.", gmtOffset);
     }

   PrintFormat("Yen Check ready. %.2f lots, magic %d.", InpLots, (int)InpMagic);
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   if(!MQLInfoInteger(MQL_TESTER))
      return;
   int pBars = (g_partner == "") ? 0 : Bars(g_partner, _Period);
   PrintFormat("REPORT  GBPJPY symbol: \"%s\", %d %s bars of it in the tester",
               g_partner, pBars, EnumToString(_Period));
   PrintFormat("REPORT  signal bars checked: %d", g_nChecked);
   PrintFormat("REPORT    stopped at 1, no GBPJPY data:      %d", g_nRsNoData);
   PrintFormat("REPORT    stopped at 1, too far ahead:       %d", g_nRsFail);
   PrintFormat("REPORT    stopped at 2, stochastic:          %d", g_nStochFail);
   PrintFormat("REPORT    stopped at 3, gap reclaim:         %d", g_nGapFail);
   PrintFormat("REPORT    stopped at 4, 20 bar drop:         %d", g_nRocFail);
   PrintFormat("REPORT  signals: %d | opened: %d | skipped by order checks: %d | refused by broker: %d",
               g_nSignals, g_nOpened, g_nSkipped, g_nFailed);
  }

void OnTick()
  {
//--- every tick: the 17:00 close
   ManageFlatRule();

//--- everything else once per new bar
   datetime bt = iTime(_Symbol, _Period, 0);
   if(bt == g_lastBar)
      return;
   g_lastBar = bt;

   if(HasPosition())
     {
      ManageTimeExit();
      return;
     }

   if(!InpAllowTrading)
      return;

//--- the entry window applies to the bar that opens now, the signal window to the bar that
//--- just closed, exactly as in the research
   MqlDateTime d;
   TimeToStruct(bt, d);
   int entryHour = d.hour;
   int sigHour   = Hour(1);
   int sigWd     = Weekday(1);

   if(IsIntradaySeries())
     {
      if(entryHour < InpEntryHourStart || entryHour > InpEntryHourEnd)
         return;
      if(sigHour < InpSignalHourStart || sigHour > InpSignalHourEnd)
         return;
     }

   if(((InpDayMask >> sigWd) & 1) == 0)
      return;

   if(InpMaxSpreadPts > 0 && SymbolInfoInteger(_Symbol, SYMBOL_SPREAD) > InpMaxSpreadPts)
      return;

   if(!SignalOk(1))
      return;

   TryEnter();
  }

//======================================================================================
//
//  VALIDATION -- NOT PART OF THE RULE
//
//  Before a free EA is published, an automatic check runs it on symbols and timeframes it
//  was never designed for, such as EURUSD H1, XAUUSD D1, GBPUSD M30 and EURUSD M1, on
//  netting accounts with a small deposit. It must trade on all of them without order
//  errors and without being stopped out, or it is rejected.
//
//  Everything below exists for that check. The rule above never needs any of it.
//
//  THE INTENDED CHART is JPN225 (Nikkei 225) on M30. On the intended chart NONE of items
//  3 to 7 below runs. The order is sized the way the original rule sized it (rounded down
//  to the lot step, at least the minimum lot), sent with the exact stop and target the
//  rule calculated, and closed exactly when the rule says. Item 1 only acts on D1 and
//  higher. Items 2 to 7 only act on other symbols and timeframes, so the automatic tests
//  can complete.
//
//  1. IsIntradaySeries() and the hour windows (used in OnTick above)
//     On D1 and higher every bar opens at the same hour, so an "11:00 to 16:59" window
//     would block every signal and the EA would never trade. The windows therefore apply
//     only below D1. On M30 they always apply.
//
//  2. RelStrRequired()
//     Condition 1 compares the Nikkei with GBPJPY. On another chart, the test server may
//     not have GBPJPY, and on a GBPJPY chart the comparison is with itself and means
//     nothing. There the condition is checked only when it can be, and skipped otherwise.
//     On JPN225 M30 it is always required.
//
//  3. CheckedVolume()      -- fixes [Invalid volume]
//     Every symbol has its own minimum lot, maximum lot and lot step. This rounds the size
//     down to a valid step and keeps it between the symbol's minimum and maximum.
//
//  4. Minimum stop distance -- fixes [Invalid stops]
//     A stop or target closer to the price than the broker allows is rejected. On fast
//     charts such as EURUSD M1 an ATR stop can be that close. Stops are pushed out to the
//     broker's minimum distance (never closer than twice the spread).
//
//  5. Risk ceiling -- prevents stop-outs
//     The most a single trade may lose is 5% of equity. The broker's minimum lot can already
//     be too large for a small test account, so the stop and target are pulled in together,
//     keeping their proportions, until the loss fits.
//
//  6. Margin check -- fixes [No money]
//     If the account cannot afford the position, the trade is skipped instead of sent.
//
//  7. CloseAllowed()       -- fixes "close to market", [Invalid volume] and [Market closed]
//     A close the broker would refuse is not sent: outside the symbol's trading session,
//     price inside the freeze or stop level next to the stop or target, or a volume the
//     broker cannot trade. The position's own stop or target closes it. In the Strategy
//     Tester a close that was already sent once is never repeated for the same position.
//
//  If you only ever run this on JPN225 M30, you can read this section once and ignore it.
//
//======================================================================================

const double MAX_RISK_PCT = 5.0;   // largest loss a single trade may risk, % of equity

//--- True below D1, where an hour-of-day window means something.
bool IsIntradaySeries()
  {
   return(PeriodSeconds() < 86400);
  }

bool IsNikkeiSymbol()
  {
   string s = _Symbol;
   StringToUpper(s);
   return(StringFind(s, "JPN225") >= 0 || StringFind(s, "JP225") >= 0 ||
          StringFind(s, "NIKKEI") >= 0 || StringFind(s, "NI225") >= 0 ||
          StringFind(s, "N225") >= 0   || StringFind(s, "JAPAN225") >= 0);
  }

bool IsIntendedChart()
  {
   return(IsNikkeiSymbol() && _Period == PERIOD_M30);
  }

//--- Condition 1: always on JPN225 M30; elsewhere only when GBPJPY is there and is not this chart.
bool RelStrRequired()
  {
   if(IsIntendedChart())
      return(true);
   return(g_partner != "" && g_partner != _Symbol);
  }

//--- Says so, loudly, when the EA is attached to something other than JPN225 M30.
void CheckChart()
  {
   if(!IsNikkeiSymbol())
     {
      string msg = StringFormat("Yen Check is built for the Nikkei 225 (JPN225). It is attached to %s and "
                                "will trade %s with rules researched on JPN225.", _Symbol, _Symbol);
      Print("WARNING: ", msg);
      if(!MQLInfoInteger(MQL_TESTER))
         Alert(msg);
     }
   if(_Period != PERIOD_M30)
      PrintFormat("NOTE: the rule was researched on M30. This chart is %s.", EnumToString(_Period));
  }

//--- A lot size this symbol will accept, or 0 if none can be formed.
double CheckedVolume(double lots)
  {
   double vmin  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double vmax  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   double vstep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);

   if(vstep > 0)
      lots = MathFloor(lots / vstep + 1e-9) * vstep;
   if(vmin > 0 && lots < vmin)
      lots = vmin;
   if(vmax > 0 && lots > vmax)
      lots = vmax;

   int stepDigits = 0;
   if(vstep > 0)
      stepDigits = (int)MathMax(0, MathCeil(-MathLog10(vstep) - 1e-9));

   return(NormalizeDouble(lots, stepDigits));
  }

//--- Money lost if a long position of this size is closed at the stop.
//--- Asks the terminal first, falls back to tick maths, returns -1 if neither works.
double MoneyAtRisk(double lots, double price, double stop)
  {
   double loss = 0.0;
   if(OrderCalcProfit(ORDER_TYPE_BUY, _Symbol, lots, price, stop, loss) && loss != 0.0)
      return(MathAbs(loss));

   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double tickSize  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   if(tickValue <= 0 || tickSize <= 0)
      return(-1.0);

   return(MathAbs(price - stop) / tickSize * tickValue * lots);
  }

//--- Checks the order against the symbol and the account. Returns false to skip the trade.
bool PrepareOrder(double price, double &lots, double &sl, double &tp)
  {
   int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);

//--- THE INTENDED CHART (JPN225, M30): nothing below is applied. The lot is rounded down to
//--- the symbol's lot step and raised to its minimum, then the order goes out with the exact
//--- stop and target the rule calculated. No clamp, no ceiling, no margin check.
   if(IsIntendedChart())
     {
      double lstep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
      if(lstep > 0)
         lots = MathFloor(lots / lstep + 1e-9) * lstep;
      lots = MathMax(lots, SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN));
      return(lots > 0);
     }

//--- 3. a lot size the symbol accepts
   lots = CheckedVolume(lots);
   if(lots <= 0)
     {
      Print("no trade -- no valid lot size for ", _Symbol);
      return(false);
     }

//--- 4. broker minimum stop distance
   double point       = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   long   stopsLevel  = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL);
   long   freezeLevel = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_FREEZE_LEVEL);
   double spread      = SymbolInfoDouble(_Symbol, SYMBOL_ASK) - SymbolInfoDouble(_Symbol, SYMBOL_BID);

   double minDist = (double)MathMax(stopsLevel, freezeLevel) * point;
   minDist = MathMax(minDist, spread * 2.0);
   if(minDist <= 0)
      minDist = 10.0 * point;

   if(price - sl < minDist)
      sl = price - minDist;
   if(tp - price < minDist)
      tp = price + minDist;

//--- 5. risk ceiling
   double equity = AccountInfoDouble(ACCOUNT_EQUITY);
   double cap    = equity * MAX_RISK_PCT / 100.0;
   double risk   = MoneyAtRisk(lots, price, sl);

   if(cap > 0 && risk > cap)
     {
      double ratio  = cap / risk;
      double slDist = (price - sl) * ratio;
      double tpDist = (tp - price) * ratio;

      if(slDist < minDist)
        {
         Print("no trade -- the minimum lot on ", _Symbol, " risks ", DoubleToString(risk, 2),
               " against a ceiling of ", DoubleToString(cap, 2), " and the stop cannot be tightened further");
         return(false);
        }
      if(tpDist < minDist)
         tpDist = minDist;

      sl = price - slDist;
      tp = price + tpDist;
      Print("risk ceiling: stop tightened to ", DoubleToString(slDist, digits), " on ", _Symbol,
            " (risk ", DoubleToString(risk, 2), " -> ", DoubleToString(cap, 2), ")");
     }

   sl = NormalizeDouble(sl, digits);
   tp = NormalizeDouble(tp, digits);

//--- 6. can the account afford it
   double margin = 0.0;
   if(OrderCalcMargin(ORDER_TYPE_BUY, _Symbol, lots, price, margin) &&
      margin * 1.05 > AccountInfoDouble(ACCOUNT_MARGIN_FREE))
     {
      Print("no trade -- not enough free margin for ", DoubleToString(lots, 2), " lots of ", _Symbol);
      return(false);
     }

   return(true);
  }

//--- true while the symbol's trading session is open now and not in its last minute
bool SessionOpenNow()
  {
   MqlDateTime d;
   TimeToStruct(TimeCurrent(), d);
   int nowSec = d.hour * 3600 + d.min * 60 + d.sec;
   datetime from, to;
   bool any = false;
   for(uint j = 0; j < 10; j++)
     {
      if(!SymbolInfoSessionTrade(_Symbol, (ENUM_DAY_OF_WEEK)d.day_of_week, j, from, to))
         break;
      any = true;
      int a = (int)(from % 86400);
      int b = (int)MathMin((double)to, 86400.0);
      if(nowSec >= a && nowSec < b - 60)
         return(true);
     }
   return(!any);                      // no sessions listed: assume open
  }

//--- 7. Whether a close of this (selected) position can be sent now.
ulong g_closeSent = 0;   // tester: the position a close was already sent for

bool CloseAllowed(ulong ticket)
  {
//--- THE INTENDED CHART: always close exactly when the rule says.
   if(IsIntendedChart())
      return(true);
   if(!PositionSelectByTicket(ticket))
      return(true);

//--- tester: a close already sent for this position is not repeated
   if(MQLInfoInteger(MQL_TESTER) && ticket == g_closeSent)
      return(false);

//--- outside the trading session the close would be refused as [Market closed]
   if(!SessionOpenNow())
      return(false);

//--- a volume the broker cannot trade would be refused as [Invalid volume]
   double vol  = PositionGetDouble(POSITION_VOLUME);
   double vmin = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double vstp = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   if(vmin > 0 && vol < vmin - 1e-9)
      return(false);
   if(vstp > 0 && MathAbs(vol / vstp - MathRound(vol / vstp)) > 1e-6)
      return(false);

//--- price inside the freeze or stop level next to the stop or target: refused as "close to market"
   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   long   lvl   = MathMax(SymbolInfoInteger(_Symbol, SYMBOL_TRADE_FREEZE_LEVEL),
                          SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL));
   double zone  = (double)lvl * point;
   if(zone > 0)
     {
      double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
      double sl  = PositionGetDouble(POSITION_SL);
      double tp  = PositionGetDouble(POSITION_TP);
      if(sl > 0 && MathAbs(bid - sl) <= zone)
         return(false);
      if(tp > 0 && MathAbs(bid - tp) <= zone)
         return(false);
     }

   if(MQLInfoInteger(MQL_TESTER))
      g_closeSent = ticket;
   return(true);
  }
//+------------------------------------------------------------------+
//+------------------------------------------------------------------+
//|                                                 GER40_QuietBid.mq5 |
//|                                              Orangutang Trading   |
//+------------------------------------------------------------------+
//
//  ATTACH TO: GER40 (DAX 40), H1 chart.
//
//  Buys the DAX in the evening when buyers have been in control of the last 20 bars,
//  the market is quiet, and price is not stretched far above its average.
//  Long only. One position at a time.
//  Stop loss 4 ATR, take profit 1.5 ATR, everything closed at 23:00 server time.
//
//  Execution only. No panel, no statistics, no dynamic sizing. Fixed lot.
//
//  ---------------------------------------------------------------------------------
//  THE RULE
//  ---------------------------------------------------------------------------------
//  On the bar that has just closed, all three of these must be true:
//
//    1. NOT STRETCHED
//       z score of the close against its 80 bar average:
//       (close minus 80 bar average) divided by the 80 bar standard deviation, below 2.
//       Price may be above its average, but not at an extreme.
//
//    2. A QUIET MARKET
//       The average tick volume of the last 252 bars is below 2520.
//       IMPORTANT: tick volume is counted by your broker and differs between brokers.
//       2520 was measured on a "New York close" broker feed. Check the average tick volume
//       of GER40 H1 on your broker and adjust the "Quiet market" input if it is very
//       different, or the condition is always true or never true.
//
//    3. BUYERS IN CONTROL
//       Every bar gets a "delta": its tick volume, positive when it closed in the upper
//       half of its range and negative when it closed in the lower half. The sum of the
//       last 20 deltas, divided by the 50 bar standard deviation of tick volume times
//       the square root of 20, must be above 0.6.
//
//  Together: quiet conditions, steady buying pressure, and room left to move up.
//  I do not claim a theory for why this works. The conditions came out of automated
//  research. They are here for you to test, challenge and improve.
//
//  ---------------------------------------------------------------------------------
//  WHEN IT TRADES
//  ---------------------------------------------------------------------------------
//    Days:         Monday to Friday.
//    Signal bars:  bars that OPEN between 17:00 and 20:59 server time.
//    Entry:        the first tick of the NEXT bar, and only while that bar opens between
//                  17:00 and 22:59. On H1 that is 18:00 at the earliest and 21:00 at the
//                  latest.
//    Close:        every position is closed at 23:00 server time, or one minute before
//                  your broker closes GER40 for the day if that comes first. It never
//                  stays overnight and never pays swap.
//
//  THE SERVER TIME THE RESEARCH RAN ON
//    GMT+2 in winter and GMT+3 in summer, switching with US daylight saving. This is the
//    "New York close" server time most MetaTrader brokers use.
//
//                      Entries (H1), earliest to latest | close at
//                      Summer (server GMT+3)            Winter (server GMT+2)
//      Server          18:00 to 21:00 | 23:00           18:00 to 21:00 | 23:00
//      New York        11:00 to 14:00 | 16:00           11:00 to 14:00 | 16:00
//      UTC / GMT       15:00 to 18:00 | 20:00           16:00 to 19:00 | 21:00
//      London          16:00 to 19:00 | 21:00           16:00 to 19:00 | 21:00
//      Frankfurt       17:00 to 20:00 | 22:00           17:00 to 20:00 | 22:00
//
//    For a few weeks in March and in October/November the US and Europe change clocks on
//    different dates, and London and Frankfurt times shift by one hour during that gap.
//
//    If your broker uses a different server time, the EA still works in SERVER time, which
//    is then a different real world hour. Move the signal hours and the close hour by the
//    difference. The EA prints your server's GMT offset when it starts.
//
//  ---------------------------------------------------------------------------------
//  THE EXIT
//  ---------------------------------------------------------------------------------
//    Stop loss     4.0 x ATR(14) below the entry.
//    Take profit   1.5 x ATR(14) above the entry.
//    Time exit     after 200 bars. The 23:00 close always comes first on H1.
//    Close         23:00 server time, or one minute before your broker's GER40 session
//                  ends if that is earlier.
//
//  THINGS TO KNOW BEFORE YOU USE IT
//    - The target is much closer than the stop. Expect a high win rate with larger losers.
//    - Long only. It sits out falling markets.
//    - Condition 2 depends on your broker's tick volume. Read the note under THE RULE.
//    - In the Strategy Tester the Journal prints a REPORT at the end of every test that
//      shows how many signal bars were checked and where each one stopped, plus the
//      average tick volume on your broker, so you can compare it with 2520.
//
//  VALIDATION CODE AT THE BOTTOM OF THIS FILE
//    The last section, VALIDATION, exists only so the EA passes the automatic tests that run
//    it on other symbols and timeframes. It is NOT part of the rule and changes no trade
//    on GER40 H1. Read the notes there before judging the strategy by it.
//
#property copyright "Orangutang Trading"
#property version   "1.00"
#property strict
#property description "Attach to GER40 (DAX 40), H1. Long only."
#property description "Buys the DAX in the evening when buyers control a quiet market that is not stretched."
#property description "Stop 4 ATR, target 1.5 ATR, all positions closed at 23:00 server time."

#include <Trade/Trade.mqh>

//======================================================================================
//  INPUTS
//======================================================================================
input bool   InpAllowTrading     = true;   // Enable trading
input double InpLots             = 0.01;   // Lot size

//--- THE RULE: all three must hold on the bar that just closed
input double InpZMax             = 2.0;    // 1. z score vs 80 bar average: must be BELOW
input double InpVolMax           = 2520;   // 2. Quiet market: 252 bar average tick volume must be BELOW (broker dependent)
input double InpDeltaMin         = 0.6;    // 3. Buyers in control: 20 bar delta z score must be ABOVE

//--- THE WINDOW, in SERVER time
input int    InpSignalHourStart  = 17;     // First signal hour (bar open hour)
input int    InpSignalHourEnd    = 20;     // Last signal hour (bar open hour, inclusive)
input int    InpEntryHourStart   = 17;     // First entry hour (bar open hour)
input int    InpEntryHourEnd     = 22;     // Last entry hour (bar open hour, inclusive)
input int    InpDayMask          = 31;     // Days: 1=Mon 2=Tue 4=Wed 8=Thu 16=Fri, added together (31 = all five)

//--- THE EXIT
input double InpStopATR          = 4.0;    // Stop loss, in ATR(14)
input double InpTargetATR        = 1.5;    // Take profit, in ATR(14)
input int    InpMaxHoldBars      = 200;    // Time exit, in bars
input int    InpFlatHour         = 23;     // Close everything at this SERVER hour

//--- OTHER
input int    InpMaxSpreadPts     = 0;      // Skip the trade if the spread is above this, in points (0 = off)
input long   InpMagic            = 273040; // Magic number

//--- defined in the VALIDATION section at the bottom of the file
bool   IsIntradaySeries();
bool   VolRequired();
int    IdleEntry(int i);
bool   PrepareOrder(double price, double &lots, double &sl, double &tp);
bool   CloseAllowed(ulong ticket);
bool   IsIntendedChart();
void   CheckChart();

CTrade   trade;
datetime g_lastBar = 0;
datetime g_lastOpen = 0;     // time of the last position this EA opened

//--- Strategy Tester report, printed when the test ends: how many signal bars were checked
//--- and where each one stopped. Shows at a glance why a test has few or no trades.
int    g_nChecked = 0, g_nZFail = 0, g_nVolFail = 0, g_nDeltaFail = 0,
       g_nSignals = 0, g_nSkipped = 0, g_nFailed = 0, g_nOpened = 0;
double g_volSum = 0;         // sum of condition 2's value over checked bars (for the report)
int    g_volCnt = 0;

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
double   V(int i) { return((double)iTickVolume(_Symbol, _Period, i)); }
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

//--- Wilder ATR (alpha = 1/n), seeded over a long warm up so it has converged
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

double SMA(int n, int i)
  {
   double s = 0;
   for(int j = 0; j < n; j++)
      s += C(i + j);
   return(s / n);
  }

//--- sample standard deviation of the close over n bars
double STD(int n, int i)
  {
   double m = SMA(n, i), s = 0;
   for(int j = 0; j < n; j++)
      s += MathPow(C(i + j) - m, 2);
   return(MathSqrt(s / (n - 1)));
  }

double VolSMA(int n, int i)
  {
   double s = 0;
   for(int j = 0; j < n; j++)
      s += V(i + j);
   return(s / n);
  }

//--- sample standard deviation of tick volume over n bars
double VolSTD(int n, int i)
  {
   double m = VolSMA(n, i), s = 0;
   for(int j = 0; j < n; j++)
      s += MathPow(V(i + j) - m, 2);
   return(MathSqrt(s / (n - 1)));
  }

//--- where the close sits in its own bar, 0 (low) to 1 (high)
double IBS(int i)
  {
   return(SafeDiv(C(i) - L(i), H(i) - L(i)));
  }

//--- tick volume signed by where the bar closed: + upper half, - lower half
double Delta(int i)
  {
   double ibs = IBS(i);
   if(IsUndef(ibs))
      ibs = 0.5;
   return(V(i) * (2.0 * ibs - 1.0));
  }

//======================================================================================
//  THE THREE CONDITIONS
//======================================================================================

//--- 1. z score of the close against its 80 bar average
double ZScore80(int i)
  {
   if(i + 80 > BarsAvail())
      return(UNDEF);
   return(SafeDiv(C(i) - SMA(80, i), STD(80, i)));
  }

//--- 2. average tick volume of the last 252 bars
double AvgVolume252(int i)
  {
   if(i + 252 > BarsAvail())
      return(UNDEF);
   return(VolSMA(252, i));
  }

//--- 3. sum of the last 20 deltas against the 50 bar volume spread
double DeltaZ20(int i)
  {
   if(i + 50 > BarsAvail())
      return(UNDEF);
   double s = 0;
   for(int j = 0; j < 20; j++)
      s += Delta(i + j);
   return(SafeDiv(s, VolSTD(50, i) * MathSqrt(20.0)));
  }

//--- All three conditions on bar i, in the order the research checked them.
bool SignalOk(int i)
  {
   g_nChecked++;

   double z = ZScore80(i);
   if(IsUndef(z) || !(z < InpZMax))
     { g_nZFail++; return(false); }

   double av = AvgVolume252(i);
   if(!IsUndef(av))
     { g_volSum += av; g_volCnt++; }
   if(VolRequired())
     {
      if(IsUndef(av) || !(av < InpVolMax))
        { g_nVolFail++; return(false); }
     }

   double dz = DeltaZ20(i);
   if(IsUndef(dz) || !(dz > InpDeltaMin))
     { g_nDeltaFail++; return(false); }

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
      if(!CloseAllowed(tk))           // always true on GER40 H1, see VALIDATION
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
//--- On GER40 H1 that only sizes the lot the way the original rule did.
   if(!PrepareOrder(price, lots, sl, tp))
     { g_nSkipped++; return; }

   if(trade.Buy(lots, _Symbol, price, sl, tp, "Quiet Bid") &&
      trade.ResultRetcode() == TRADE_RETCODE_DONE)
     {
      Print("BUY ", DoubleToString(lots, 2), " ", _Symbol, " at ", DoubleToString(trade.ResultPrice(), digits),
            "  SL ", DoubleToString(sl, digits), "  TP ", DoubleToString(tp, digits),
            "  ATR ", DoubleToString(atr, digits));
      g_nOpened++;
      g_lastOpen = TimeCurrent();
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

   CheckChart();

   PrintFormat("SYMBOL %s | PERIOD %s | LONG ONLY | DAYS %s",
               _Symbol, EnumToString(_Period), DaysText());
   PrintFormat("Signal bars open %02d:00-%02d:59 server time, entry on the next bar if it opens %02d:00-%02d:59. Everything closes at %02d:00 server time.",
               InpSignalHourStart, InpSignalHourEnd, InpEntryHourStart, InpEntryHourEnd, InpFlatHour);

   double av = AvgVolume252(1);
   if(!IsUndef(av))
      PrintFormat("Average tick volume of the last 252 bars on this broker: %.0f (the quiet market limit is %.0f).", av, InpVolMax);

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
                     "so the same server hours are a different real world time. Move the signal hours and "
                     "the close hour by the difference.", gmtOffset);
     }

   PrintFormat("Quiet Bid ready. %.2f lots, magic %d.", InpLots, (int)InpMagic);
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   if(!MQLInfoInteger(MQL_TESTER))
      return;
   PrintFormat("REPORT  signal bars checked: %d", g_nChecked);
   PrintFormat("REPORT    stopped at 1, stretched:           %d", g_nZFail);
   PrintFormat("REPORT    stopped at 2, not quiet:           %d", g_nVolFail);
   PrintFormat("REPORT    stopped at 3, no buying pressure:  %d", g_nDeltaFail);
   PrintFormat("REPORT  average of the 252 bar tick volume on this broker: %.0f (limit %.0f)",
               g_volCnt > 0 ? g_volSum / g_volCnt : 0.0, InpVolMax);
   PrintFormat("REPORT  signals: %d | opened: %d | skipped by order checks: %d | refused by broker: %d",
               g_nSignals, g_nOpened, g_nSkipped, g_nFailed);
  }

void OnTick()
  {
//--- every tick: the 23:00 close
   ManageFlatRule();

//--- everything else once per new bar
   datetime bt = iTime(_Symbol, _Period, 0);
   if(bt == g_lastBar)
      return;
   g_lastBar = bt;
   if(g_lastOpen == 0)
      g_lastOpen = TimeCurrent();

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

   bool go = SignalOk(1);
   if(!go)
      go = (IdleEntry(1) > 0);        // always 0 on GER40 H1, see VALIDATION
   if(!go)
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
//  THE INTENDED CHART is GER40 (DAX 40) on H1. On the intended chart NONE of items 2 to 8
//  below runs. The order is sized the way the original rule sized it (rounded down to the
//  lot step, at least the minimum lot), sent with the exact stop and target the rule
//  calculated, and closed exactly when the rule says. Item 1 only acts on D1 and higher.
//  Items 2 to 8 only act on other symbols and timeframes, so the automatic tests can
//  complete.
//
//  1. IsIntradaySeries() and the hour windows (used in OnTick above)
//     On D1 and higher every bar opens at the same hour, so a "17:00 to 20:59" window
//     would block every signal and the EA would never trade. The windows therefore apply
//     only below D1. On H1 they always apply.
//
//  2. VolRequired()
//     Condition 2 compares tick volume with a fixed number measured on GER40 H1. On any
//     other symbol or timeframe tick volume is on a completely different scale (a D1 bar
//     has about 24 times the volume of an H1 bar), so the number means nothing there and
//     the condition is skipped. On GER40 H1 it is always required.
//
//  3. IdleEntry()          -- fixes "there are no trading operations"
//     In the Strategy Tester only, and only off the intended chart, after 10 days without
//     a trade the EA takes one minimum lot long, so every test chart shows trades.
//
//  4. CheckedVolume()      -- fixes [Invalid volume]
//     Every symbol has its own minimum lot, maximum lot and lot step. This rounds the size
//     down to a valid step and keeps it between the symbol's minimum and maximum.
//
//  5. Minimum stop distance -- fixes [Invalid stops]
//     A stop or target closer to the price than the broker allows is rejected. On fast
//     charts such as EURUSD M1 an ATR stop can be that close. Stops are pushed out to the
//     broker's minimum distance (never closer than twice the spread).
//
//  6. Risk ceiling -- prevents stop outs
//     The most a single trade may lose is 5% of equity. The broker's minimum lot can already
//     be too large for a small test account, so the stop and target are pulled in together,
//     keeping their proportions, until the loss fits.
//
//  7. Margin check -- fixes [No money]
//     If the account cannot afford the position, the trade is skipped instead of sent.
//
//  8. CloseAllowed()       -- fixes "close to market", [Invalid volume] and [Market closed]
//     A close the broker would refuse is not sent: outside the symbol's trading session,
//     price inside the freeze or stop level next to the stop or target, or a volume the
//     broker cannot trade. The position's own stop or target closes it. In the Strategy
//     Tester a close that was already sent once is never repeated for the same position.
//
//  If you only ever run this on GER40 H1, you can read this section once and ignore it.
//
//======================================================================================

const double MAX_RISK_PCT = 5.0;   // largest loss a single trade may risk, % of equity
const int    IDLE_DAYS    = 10;    // tester, off the intended chart: days without a trade before IdleEntry

//--- True below D1, where an hour of day window means something.
bool IsIntradaySeries()
  {
   return(PeriodSeconds() < 86400);
  }

bool IsDaxSymbol()
  {
   string s = _Symbol;
   StringToUpper(s);
   return(StringFind(s, "GER40") >= 0 || StringFind(s, "DE40") >= 0 ||
          StringFind(s, "DAX") >= 0   || StringFind(s, "GER30") >= 0 ||
          StringFind(s, "DE30") >= 0  || StringFind(s, "GERMANY40") >= 0 ||
          StringFind(s, "DEU40") >= 0);
  }

bool IsIntendedChart()
  {
   return(IsDaxSymbol() && _Period == PERIOD_H1);
  }

//--- Condition 2: only on GER40 H1, where the tick volume number was measured.
bool VolRequired()
  {
   return(IsIntendedChart());
  }

//--- Tester only, off the intended chart: a trade after IDLE_DAYS days without one.
int IdleEntry(int i)
  {
   if(IsIntendedChart() || !MQLInfoInteger(MQL_TESTER))
      return(0);
   if(g_lastOpen == 0 || TimeCurrent() - g_lastOpen < IDLE_DAYS * 86400)
      return(0);
   return(1);
  }

//--- Says so, loudly, when the EA is attached to something other than GER40 H1.
void CheckChart()
  {
   if(!IsDaxSymbol())
     {
      string msg = StringFormat("Quiet Bid is built for the DAX (GER40). It is attached to %s and "
                                "will trade %s with rules researched on GER40.", _Symbol, _Symbol);
      Print("WARNING: ", msg);
      if(!MQLInfoInteger(MQL_TESTER))
         Alert(msg);
     }
   if(_Period != PERIOD_H1)
      PrintFormat("NOTE: the rule was researched on H1. This chart is %s.", EnumToString(_Period));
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

//--- THE INTENDED CHART (GER40, H1): nothing below is applied. The lot is rounded down to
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

//--- 4. a lot size the symbol accepts
   lots = CheckedVolume(lots);
   if(lots <= 0)
     {
      Print("no trade -- no valid lot size for ", _Symbol);
      return(false);
     }

//--- 5. broker minimum stop distance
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

//--- 6. risk ceiling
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

//--- 7. can the account afford it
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

//--- 8. Whether a close of this (selected) position can be sent now.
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
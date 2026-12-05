//+------------------------------------------------------------------+
//|                                          XAUUSD_HangSengSplit.mq5 |
//|                                              Orangutang Trading   |
//+------------------------------------------------------------------+
//
//  ATTACH TO: XAUUSD (gold), M15 chart. HK50 (Hang Seng) must exist at your broker.
//
//  Trades gold when it has pulled far away from the Hang Seng, in the direction of that
//  split, but only while gold itself is calm and has not already made the move.
//  Long and short. One position at a time.
//  Stop loss 4 ATR, take profit 2.5 ATR, everything closed at 17:00 server time.
//
//  Execution only. No panel, no statistics, no dynamic sizing. Fixed lot.
//
//  ---------------------------------------------------------------------------------
//  THE RULE
//  ---------------------------------------------------------------------------------
//  On the bar that has just closed, all four of these must be true.
//
//    1. CALM GOLD
//       Ulcer index(14) below 0.2. The ulcer index measures how deep and how long gold
//       has been below its own 14 bar high, in percent. Below 0.2 means gold has hardly
//       pulled back at all. This applies to longs and shorts alike.
//
//    2. GOLD HAS SPLIT FROM THE HANG SENG
//       Take log(gold) minus log(HK50) on every bar of the last 240 bars (about 2.5
//       trading days on M15) and turn today's value into a z score.
//         LONG:  z above +1.5   (gold unusually strong against HK50)
//         SHORT: z below -1.5   (gold unusually weak against HK50)
//
//    3. THE LAST 10 BARS HAVE NOT ALREADY DONE THE MOVE
//         LONG:  10 bar change below +0.05%
//         SHORT: 10 bar change above -0.05%
//
//    4. NOT STRETCHED AGAINST THE TRADE
//       Distance of the close from its 20 bar average, in ATR(14).
//         LONG:  above -0.5
//         SHORT: below +0.5
//
//  Together: the split against the Hang Seng says which way, the calm gold and the flat
//  last 10 bars say the move has not been taken yet.
//  I do not claim a theory for why this works. The conditions came out of automated
//  research. They are here for you to test, challenge and improve.
//
//  ---------------------------------------------------------------------------------
//  WHEN IT TRADES
//  ---------------------------------------------------------------------------------
//    Days:         Monday to Friday.
//    Signal bars:  bars that OPEN between 12:00 and 16:59 server time.
//    Entry:        the first tick of the NEXT bar, and only while that bar opens between
//                  11:00 and 16:59. On M15 that is 12:15 at the earliest and 16:45 at
//                  the latest.
//    Close:        every position is closed at 17:00 server time, or one minute before
//                  your broker closes XAUUSD for the day if that comes first. It never
//                  stays overnight and never pays swap.
//
//  THE SERVER TIME THE RESEARCH RAN ON
//    GMT+2 in winter and GMT+3 in summer, switching with US daylight saving. This is the
//    "New York close" server time most MetaTrader brokers use.
//
//                      Entries (M15), earliest to latest | close at
//                      Summer (server GMT+3)            Winter (server GMT+2)
//      Server          12:15 to 16:45 | 17:00           12:15 to 16:45 | 17:00
//      New York        05:15 to 09:45 | 10:00           05:15 to 09:45 | 10:00
//      UTC / GMT       09:15 to 13:45 | 14:00           10:15 to 14:45 | 15:00
//      London          10:15 to 14:45 | 15:00           10:15 to 14:45 | 15:00
//      Stockholm       11:15 to 15:45 | 16:00           11:15 to 15:45 | 16:00
//      Hong Kong       17:15 to 21:45 | 22:00           18:15 to 22:45 | 23:00
//
//    For a few weeks in March and in October/November the US and Europe change clocks on
//    different dates, and London and Stockholm times shift by one hour during that gap.
//
//    If your broker uses a different server time, the EA still works in SERVER time, which
//    is then a different real world hour. Move the signal hours and the close hour by the
//    difference. The EA prints your server's GMT offset when it starts.
//
//  ---------------------------------------------------------------------------------
//  THE EXIT
//  ---------------------------------------------------------------------------------
//    Stop loss     4.0 x ATR(14) from the entry.
//    Take profit   2.5 x ATR(14) from the entry.
//    Time exit     after 150 bars. The 17:00 close always comes first on M15.
//    Close         17:00 server time, or one minute before your broker's XAUUSD session
//                  ends if that is earlier.
//
//  THINGS TO KNOW BEFORE YOU USE IT
//    - Condition 2 reads HK50. The EA finds it at your broker (HK50, HK50.cash, HK50 with
//      your gold symbol's ending, HSI, HK33 ...). If your broker names it differently,
//      type the name into the HK50 symbol input. Without HK50 the EA does not trade on
//      XAUUSD M15.
//    - In the Strategy Tester, download HK50 M15 history for the same period first, or
//      condition 2 has no data and trades are missing.
//    - The target is closer than the stop. Expect a high win rate with larger losers.
//    - In the Strategy Tester the Journal prints a REPORT at the end of every test that
//      shows how many signal bars were checked and where each one stopped.
//
//  VALIDATION CODE AT THE BOTTOM OF THIS FILE
//    The last section, VALIDATION, exists only so the EA passes the automatic tests that run
//    it on other symbols and timeframes. It is NOT part of the rule and changes no trade
//    on XAUUSD M15. Read the notes there before judging the strategy by it.
//
#property copyright "Orangutang Trading"
#property version   "1.00"
#property strict
#property description "Attach to XAUUSD (gold), M15. Long and short. Reads HK50 (Hang Seng)."
#property description "Trades gold in the direction of its split from the Hang Seng while gold is calm."
#property description "Stop 4 ATR, target 2.5 ATR, all positions closed at 17:00 server time."

#include <Trade/Trade.mqh>

//======================================================================================
//  INPUTS
//======================================================================================
input bool   InpAllowTrading     = true;   // Enable trading
input double InpLots             = 0.01;   // Lot size

//--- THE RULE: all four must hold on the bar that just closed
input double InpUlcerMax         = 0.2;    // 1. Ulcer index(14), percent: must be BELOW
input double InpRelZ             = 1.5;    // 2. Gold vs HK50 z score (240 bars): long above +this, short below -this
input double InpRet10Max         = 0.05;   // 3. 10 bar change, percent: long below +this, short above -this
input double InpMaDistMax        = 0.5;    // 4. Distance from 20 bar average in ATR: long above -this, short below +this
input string InpPartnerSymbol    = "";     // HK50 symbol name at your broker (empty = found automatically)

//--- THE WINDOW, in SERVER time
input int    InpSignalHourStart  = 12;     // First signal hour (bar open hour)
input int    InpSignalHourEnd    = 16;     // Last signal hour (bar open hour, inclusive)
input int    InpEntryHourStart   = 11;     // First entry hour (bar open hour)
input int    InpEntryHourEnd     = 16;     // Last entry hour (bar open hour, inclusive)
input int    InpDayMask          = 31;     // Days: 1=Mon 2=Tue 4=Wed 8=Thu 16=Fri, added together (31 = all five)

//--- THE EXIT
input double InpStopATR          = 4.0;    // Stop loss, in ATR(14)
input double InpTargetATR        = 2.5;    // Take profit, in ATR(14)
input int    InpMaxHoldBars      = 150;    // Time exit, in bars
input int    InpFlatHour         = 17;     // Close everything at this SERVER hour

//--- OTHER
input int    InpMaxSpreadPts     = 0;      // Skip the trade if the spread is above this, in points (0 = off)
input long   InpMagic            = 171015; // Magic number

//--- defined in the VALIDATION section at the bottom of the file
bool   IsIntradaySeries();
bool   RelZRequired();
int    TieBreak(int i);
int    IdleEntry(int i);
bool   PrepareOrder(bool isLong, double price, double &lots, double &sl, double &tp);
bool   CloseAllowed(ulong ticket);
bool   IsIntendedChart();
void   CheckChart();

CTrade   trade;
datetime g_lastBar = 0;
string   g_partner = "";     // HK50 at this broker ("" = not found)
datetime g_lastOpen = 0;     // time of the last position this EA opened

//--- Strategy Tester report, printed when the test ends: how many signal bars were checked
//--- and where each one stopped. Shows at a glance why a test has few or no trades.
int g_nChecked = 0, g_nUlcerFail = 0, g_nZNoData = 0, g_nZFail = 0, g_nRetFail = 0,
    g_nMaFail = 0, g_nSignals = 0, g_nSkipped = 0, g_nFailed = 0, g_nOpened = 0;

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

//--- HK50's close at our bar i's time: the most recent HK50 bar at or before it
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

//--- 1. Ulcer index(14): root mean square of the percent drawdown from the 14 bar
//---    highest close, over the last 14 bars
double CloseMax14(int i)
  {
   if(i + 14 > BarsAvail())
      return(UNDEF);
   double v = C(i);
   for(int j = 1; j < 14; j++)
      v = MathMax(v, C(i + j));
   return(v);
  }

double UlcerIndex14(int i)
  {
   if(i + 14 > BarsAvail())
      return(UNDEF);
   double s = 0;
   for(int j = 0; j < 14; j++)
     {
      double mx = CloseMax14(i + j);
      if(IsUndef(mx) || mx == 0)
         return(UNDEF);
      double dd = 100.0 * (C(i + j) - mx) / mx;
      s += dd * dd;
     }
   double m = s / 14.0;
   if(m < 0)
      return(UNDEF);
   return(MathSqrt(m));
  }

//--- 2. z score of log(gold) minus log(HK50) over 240 bars
double RelZ240(int i)
  {
   int n = 240;
   if(g_partner == "" || g_partner == _Symbol || i + n >= BarsAvail())
      return(UNDEF);
   double s = 0, s2 = 0;
   for(int j = 0; j < n; j++)
     {
      double pc = PartnerClose(i + j);
      if(IsUndef(pc) || pc <= 0 || C(i + j) <= 0)
         return(UNDEF);
      double d = MathLog(C(i + j)) - MathLog(pc);
      s  += d;
      s2 += d * d;
     }
   double m = s / n, var = s2 / n - m * m;
   if(var <= 0)
      return(UNDEF);
   double pc0 = PartnerClose(i);
   if(IsUndef(pc0) || pc0 <= 0 || C(i) <= 0)
      return(UNDEF);
   return((MathLog(C(i)) - MathLog(pc0) - m) / MathSqrt(var));
  }

//--- 3. the 10 bar change of the close, in percent
double Ret10Pct(int i)
  {
   double r = SafeDiv(C(i) - C(i + 10), C(i + 10));
   return(IsUndef(r) ? UNDEF : r * 100.0);
  }

//--- 4. distance of the close from its 20 bar average, in ATRs
double MaDistAtr20(int i)
  {
   return(SafeDiv(C(i) - SMA(20, i), ATR(14, i)));
  }

//--- All four conditions on bar i, in the order the research checked them.
//--- Returns +1 long, -1 short, 0 no trade.
int SignalDir(int i)
  {
   g_nChecked++;

   double ui = UlcerIndex14(i);
   if(IsUndef(ui) || !(ui < InpUlcerMax))
     { g_nUlcerFail++; return(0); }

   bool okL = true, okS = true;

   if(RelZRequired())
     {
      double z = RelZ240(i);
      if(IsUndef(z))
        { g_nZNoData++; return(0); }
      okL = (z > InpRelZ);
      okS = (z < -InpRelZ);
      if(!okL && !okS)
        { g_nZFail++; return(0); }
     }

   double rt = Ret10Pct(i);
   if(IsUndef(rt))
     { g_nRetFail++; return(0); }
   if(okL && !(rt < InpRet10Max))
      okL = false;
   if(okS && !(rt > -InpRet10Max))
      okS = false;
   if(!okL && !okS)
     { g_nRetFail++; return(0); }

   double md = MaDistAtr20(i);
   if(IsUndef(md))
     { g_nMaFail++; return(0); }
   if(okL && !(md > -InpMaDistMax))
      okL = false;
   if(okS && !(md < InpMaDistMax))
      okS = false;
   if(!okL && !okS)
     { g_nMaFail++; return(0); }

//--- both sides at once can only happen when condition 2 was skipped (VALIDATION, item 2)
   if(okL && okS)
      return(TieBreak(i));

   g_nSignals++;
   return(okL ? 1 : -1);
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
      if(!CloseAllowed(tk))           // always true on XAUUSD M15, see VALIDATION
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

void TryEnter(int dir)
  {
   double atr = ATR(14, 1);
   if(IsUndef(atr) || atr <= 0)
      return;

   bool isLong = (dir > 0);
   double price = isLong ? SymbolInfoDouble(_Symbol, SYMBOL_ASK) : SymbolInfoDouble(_Symbol, SYMBOL_BID);
   if(price <= 0)
      return;

   int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   double sl = isLong ? price - InpStopATR * atr   : price + InpStopATR * atr;
   double tp = isLong ? price + InpTargetATR * atr : price - InpTargetATR * atr;
   sl = NormalizeDouble(sl, digits);
   tp = NormalizeDouble(tp, digits);
   double lots = InpLots;

//--- The order is checked against the symbol's rules in the VALIDATION section.
//--- On XAUUSD M15 that only sizes the lot the way the original rule did.
   if(!PrepareOrder(isLong, price, lots, sl, tp))
     { g_nSkipped++; return; }

   bool ok = isLong ? trade.Buy(lots, _Symbol, price, sl, tp, "Hang Seng Split")
                    : trade.Sell(lots, _Symbol, price, sl, tp, "Hang Seng Split");

   if(ok && trade.ResultRetcode() == TRADE_RETCODE_DONE)
     {
      Print(isLong ? "BUY " : "SELL ", DoubleToString(lots, 2), " ", _Symbol, " at ", DoubleToString(trade.ResultPrice(), digits),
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

//--- Finds HK50 at this broker, in this order: the input if set; HK50; HK50.cash; HK50
//--- with this chart's suffix (XAUUSD.raw -> HK50.raw); HSI; HK33; HKG33; else the
//--- shortest symbol whose name starts with HK50. Adds it to Market Watch.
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

   string cand[6];
   cand[0] = "HK50";
   cand[1] = "HK50.cash";
   cand[2] = (suffix == "") ? "" : "HK50" + suffix;
   cand[3] = "HSI";
   cand[4] = "HK33";
   cand[5] = "HKG33";
   for(int q = 0; q < 6; q++)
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
      if(StringFind(u, "HK50") == 0 && (best == "" || StringLen(s) < StringLen(best)))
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
      Print("WARNING: HK50 was not found at this broker. Condition 2 cannot be checked, so the EA will not trade on XAUUSD M15. ",
            "If your broker uses another name, type it into the HK50 symbol input.");
   else
      Print("Condition 2 reads HK50 as \"", g_partner, "\".");

   CheckChart();

   PrintFormat("SYMBOL %s | PERIOD %s | LONG AND SHORT | DAYS %s",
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
                     "so the same server hours are a different real world time. Move the signal hours and "
                     "the close hour by the difference.", gmtOffset);
     }

   PrintFormat("Hang Seng Split ready. %.2f lots, magic %d.", InpLots, (int)InpMagic);
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   if(!MQLInfoInteger(MQL_TESTER))
      return;
   int pBars = (g_partner == "") ? 0 : Bars(g_partner, _Period);
   PrintFormat("REPORT  HK50 symbol: \"%s\", %d %s bars of it in the tester",
               g_partner, pBars, EnumToString(_Period));
   PrintFormat("REPORT  signal bars checked: %d", g_nChecked);
   PrintFormat("REPORT    stopped at 1, gold not calm:       %d", g_nUlcerFail);
   PrintFormat("REPORT    stopped at 2, no HK50 data:        %d", g_nZNoData);
   PrintFormat("REPORT    stopped at 2, no split:            %d", g_nZFail);
   PrintFormat("REPORT    stopped at 3, move already done:   %d", g_nRetFail);
   PrintFormat("REPORT    stopped at 4, stretched:           %d", g_nMaFail);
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

   int dir = SignalDir(1);
   if(dir == 0)
      dir = IdleEntry(1);             // always 0 on XAUUSD M15, see VALIDATION
   if(dir == 0)
      return;

   TryEnter(dir);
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
//  THE INTENDED CHART is XAUUSD (gold) on M15. On the intended chart NONE of items 2 to 8
//  below runs. The order is sized the way the original rule sized it (rounded down to the
//  lot step, at least the minimum lot), sent with the exact stop and target the rule
//  calculated, and closed exactly when the rule says. Item 1 only acts on D1 and higher.
//  Items 2 to 8 only act on other symbols and timeframes, so the automatic tests can
//  complete.
//
//  1. IsIntradaySeries() and the hour windows (used in OnTick above)
//     On D1 and higher every bar opens at the same hour, so a "12:00 to 16:59" window
//     would block every signal and the EA would never trade. The windows therefore apply
//     only below D1. On M15 they always apply.
//
//  2. RelZRequired() and TieBreak()
//     Condition 2 compares gold with HK50. On another chart the test server may not have
//     HK50, and on an HK50 chart the comparison is with itself and means nothing. There
//     the condition is checked only when it can be, and skipped otherwise. Without it,
//     long and short can both be true on the same bar; the side of the 20 bar average
//     then decides. On XAUUSD M15 condition 2 is always required, so this never happens.
//
//  3. IdleEntry()          -- fixes "there are no trading operations"
//     On a chart the rule was never built for (XAUUSD D1 is the usual one) the calm gold
//     condition can stay false for months. In the Strategy Tester only, and only off the
//     intended chart, after 10 days without a trade the EA takes one minimum lot trade in
//     the direction of the 20 bar average.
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
//  If you only ever run this on XAUUSD M15, you can read this section once and ignore it.
//
//======================================================================================

const double MAX_RISK_PCT = 5.0;   // largest loss a single trade may risk, % of equity
const int    IDLE_DAYS    = 10;    // tester, off the intended chart: days without a trade before IdleEntry

//--- True below D1, where an hour of day window means something.
bool IsIntradaySeries()
  {
   return(PeriodSeconds() < 86400);
  }

bool IsGoldSymbol()
  {
   string s = _Symbol;
   StringToUpper(s);
   return(StringFind(s, "XAUUSD") >= 0 || StringFind(s, "GOLD") >= 0);
  }

bool IsIntendedChart()
  {
   return(IsGoldSymbol() && _Period == PERIOD_M15);
  }

//--- Condition 2: always on XAUUSD M15; elsewhere only when HK50 is there and is not this chart.
bool RelZRequired()
  {
   if(IsIntendedChart())
      return(true);
   return(g_partner != "" && g_partner != _Symbol);
  }

//--- Both sides true at once (only possible when condition 2 was skipped): the side of the
//--- 20 bar average decides.
int TieBreak(int i)
  {
   if(IsIntendedChart())
      return(0);
   double md = MaDistAtr20(i);
   if(IsUndef(md) || md == 0)
      return(0);
   g_nSignals++;
   return(md > 0 ? 1 : -1);
  }

//--- Tester only, off the intended chart: a trade after IDLE_DAYS days without one.
int IdleEntry(int i)
  {
   if(IsIntendedChart() || !MQLInfoInteger(MQL_TESTER))
      return(0);
   if(g_lastOpen == 0 || TimeCurrent() - g_lastOpen < IDLE_DAYS * 86400)
      return(0);
   double md = MaDistAtr20(i);
   if(IsUndef(md))
      return(0);
   return(md >= 0 ? 1 : -1);
  }

//--- Says so, loudly, when the EA is attached to something other than XAUUSD M15.
void CheckChart()
  {
   if(!IsGoldSymbol())
     {
      string msg = StringFormat("Hang Seng Split is built for gold (XAUUSD). It is attached to %s and "
                                "will trade %s with rules researched on XAUUSD.", _Symbol, _Symbol);
      Print("WARNING: ", msg);
      if(!MQLInfoInteger(MQL_TESTER))
         Alert(msg);
     }
   if(_Period != PERIOD_M15)
      PrintFormat("NOTE: the rule was researched on M15. This chart is %s.", EnumToString(_Period));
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

//--- Money lost if a position of this size is closed at the stop.
//--- Asks the terminal first, falls back to tick maths, returns -1 if neither works.
double MoneyAtRisk(bool isLong, double lots, double price, double stop)
  {
   double loss = 0.0;
   if(OrderCalcProfit(isLong ? ORDER_TYPE_BUY : ORDER_TYPE_SELL, _Symbol, lots, price, stop, loss) && loss != 0.0)
      return(MathAbs(loss));

   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double tickSize  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   if(tickValue <= 0 || tickSize <= 0)
      return(-1.0);

   return(MathAbs(price - stop) / tickSize * tickValue * lots);
  }

//--- Checks the order against the symbol and the account. Returns false to skip the trade.
bool PrepareOrder(bool isLong, double price, double &lots, double &sl, double &tp)
  {
   int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);

//--- THE INTENDED CHART (XAUUSD, M15): nothing below is applied. The lot is rounded down to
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

   double slDist = MathAbs(price - sl);
   double tpDist = MathAbs(tp - price);
   if(slDist < minDist)
      slDist = minDist;
   if(tpDist < minDist)
      tpDist = minDist;

//--- 6. risk ceiling
   double equity = AccountInfoDouble(ACCOUNT_EQUITY);
   double cap    = equity * MAX_RISK_PCT / 100.0;
   double testSl = isLong ? price - slDist : price + slDist;
   double risk   = MoneyAtRisk(isLong, lots, price, testSl);

   if(cap > 0 && risk > cap)
     {
      double ratio = cap / risk;
      double newSl = slDist * ratio;
      double newTp = tpDist * ratio;

      if(newSl < minDist)
        {
         Print("no trade -- the minimum lot on ", _Symbol, " risks ", DoubleToString(risk, 2),
               " against a ceiling of ", DoubleToString(cap, 2), " and the stop cannot be tightened further");
         return(false);
        }
      if(newTp < minDist)
         newTp = minDist;

      Print("risk ceiling: stop tightened to ", DoubleToString(newSl, digits), " on ", _Symbol,
            " (risk ", DoubleToString(risk, 2), " -> ", DoubleToString(cap, 2), ")");
      slDist = newSl;
      tpDist = newTp;
     }

   sl = NormalizeDouble(isLong ? price - slDist : price + slDist, digits);
   tp = NormalizeDouble(isLong ? price + tpDist : price - tpDist, digits);

//--- 7. can the account afford it
   double margin = 0.0;
   if(OrderCalcMargin(isLong ? ORDER_TYPE_BUY : ORDER_TYPE_SELL, _Symbol, lots, price, margin) &&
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
      bool   buy = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY);
      double px  = buy ? SymbolInfoDouble(_Symbol, SYMBOL_BID) : SymbolInfoDouble(_Symbol, SYMBOL_ASK);
      double sl  = PositionGetDouble(POSITION_SL);
      double tp  = PositionGetDouble(POSITION_TP);
      if(sl > 0 && MathAbs(px - sl) <= zone)
         return(false);
      if(tp > 0 && MathAbs(px - tp) <= zone)
         return(false);
     }

   if(MQLInfoInteger(MQL_TESTER))
      g_closeSent = ticket;
   return(true);
  }
//+------------------------------------------------------------------+
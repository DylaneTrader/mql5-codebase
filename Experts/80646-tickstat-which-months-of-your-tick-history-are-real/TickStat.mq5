//+------------------------------------------------------------------+
//|                                                     TickStat.mq5 |
//|  Tick history probe. Does not trade.                             |
//|  Run it in the strategy tester with "Every tick based on real    |
//|  ticks". For every month it reports how many minutes had a       |
//|  constant spread from first to last tick. Recorded tick data     |
//|  has a moving spread; ticks the tester builds from M1 bars carry |
//|  one spread per minute. A month near 100% is generated data.     |
//|  Optional per-minute CSV in Common\Files\tickstat_<symbol>.csv.  |
//+------------------------------------------------------------------+
#property copyright "Volodymyr Bobal"
#property link      "https://www.mql5.com/en/users/cresceent"
#property version   "1.00"
#property description "Tick history probe, does not trade. Run in the tester with real ticks."
#property description "Prints per month: ticks per minute, mean spread, share of minutes with a constant spread."
#property description "A share near 100% means the tester builds ticks from M1 bars for that month."

input bool InpWriteCsv  = false; // Write one CSV line per minute
input int  InpMinTicks  = 3;     // Ignore minutes with fewer ticks

//--- current minute
datetime g_min = 0;
long     g_n   = 0;
double   g_sum = 0.0, g_lo = 0.0, g_hi = 0.0;
//--- current month
int      g_mon = -1;
long     m_minutes = 0, m_flat = 0, m_ticks = 0;
double   m_spread = 0.0;
int      g_csv = INVALID_HANDLE;

//+------------------------------------------------------------------+
void MonthReport()
{
   if(m_minutes == 0) return;
   double flat = 100.0 * (double)m_flat / (double)m_minutes;
   PrintFormat("%04d-%02d  minutes %6I64d  ticks/min %7.1f  mean spread %6.1f  constant-spread minutes %5.1f%%  %s",
               g_mon / 100, g_mon % 100, m_minutes, (double)m_ticks / m_minutes, m_spread / m_minutes, flat,
               flat > 90.0 ? "GENERATED" : (flat > 30.0 ? "mixed" : "recorded"));
   m_minutes = 0; m_flat = 0; m_ticks = 0; m_spread = 0.0;
}

//+------------------------------------------------------------------+
void CloseMinute()
{
   if(g_n < InpMinTicks) return;
   MqlDateTime d;
   TimeToStruct(g_min, d);
   int mon = d.year * 100 + d.mon;
   if(mon != g_mon) { MonthReport(); g_mon = mon; }
   m_minutes++;
   m_ticks  += g_n;
   m_spread += g_sum / (double)g_n;
   if(g_lo == g_hi) m_flat++;
   if(g_csv != INVALID_HANDLE)
      FileWrite(g_csv, TimeToString(g_min, TIME_DATE | TIME_MINUTES), IntegerToString(g_n),
                DoubleToString(g_sum / (double)g_n, 2), DoubleToString(g_lo, 0), DoubleToString(g_hi, 0));
}

//+------------------------------------------------------------------+
int OnInit()
{
   if(!MQLInfoInteger(MQL_TESTER))
      Print("TickStat: meant for the strategy tester; on a live chart it measures the incoming feed.");
   if(InpWriteCsv)
   {
      g_csv = FileOpen("tickstat_" + _Symbol + ".csv", FILE_WRITE | FILE_CSV | FILE_ANSI | FILE_COMMON, ',');
      if(g_csv == INVALID_HANDLE) { Print("TickStat: cannot open CSV, error ", GetLastError()); return(INIT_FAILED); }
      FileWrite(g_csv, "minute", "ticks", "spread_mean", "spread_min", "spread_max");
   }
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   CloseMinute();
   MonthReport();
   if(g_csv != INVALID_HANDLE) FileClose(g_csv);
}

//+------------------------------------------------------------------+
void OnTick()
{
   MqlTick t;
   if(!SymbolInfoTick(_Symbol, t)) return;
   datetime m = t.time - (t.time % 60);
   if(m != g_min)
   {
      if(g_min != 0) CloseMinute();
      g_min = m; g_n = 0; g_sum = 0.0; g_lo = DBL_MAX; g_hi = -DBL_MAX;
   }
   double sp = MathRound((t.ask - t.bid) / _Point);
   g_n++;
   g_sum += sp;
   if(sp < g_lo) g_lo = sp;
   if(sp > g_hi) g_hi = sp;
}
//+------------------------------------------------------------------+

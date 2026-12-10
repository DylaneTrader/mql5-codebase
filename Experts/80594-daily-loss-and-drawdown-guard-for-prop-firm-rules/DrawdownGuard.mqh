//+------------------------------------------------------------------+
//|                                               DrawdownGuard.mqh  |
//|                        Copyright 2026, Dhashan Naidoo            |
//|                     https://www.mql5.com/en/users/dhashan        |
//+------------------------------------------------------------------+
//  A small risk guard for prop-firm style rules.
//
//  It tracks three drawdowns from equity:
//    - daily   : from the equity at the start of the server day
//    - weekly  : from the equity at the start of the server week (Monday)
//    - total   : from the highest equity ever seen (high-water mark)
//
//  When a limit is reached the guard returns false, so the EA can stop
//  opening trades. Optionally it closes the EA's own positions once.
//
//  State is stored in terminal GlobalVariables, so a restart, a
//  recompile or a VPS reboot does not reset the day/week/peak.
//
//  Limits are percentages. Set a limit to 0 to disable that check.
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Dhashan Naidoo"
#property link      "https://www.mql5.com/en/users/dhashan"
#property version   "1.00"
#property strict

#include <Trade\Trade.mqh>

#define DDG_OK     0
#define DDG_DAILY  1
#define DDG_WEEKLY 2
#define DDG_TOTAL  3

class CDrawdownGuard
  {
private:
   string            m_key;
   double            m_dailyLimit;
   double            m_weeklyLimit;
   double            m_totalLimit;
   bool              m_closeOnBreach;
   ulong             m_magic;
   CTrade            m_trade;

   double            m_dayStart;
   double            m_weekStart;
   double            m_peak;
   long              m_dayStamp;
   long              m_weekStamp;
   int               m_reason;

   //--- start of the server day (00:00)
   datetime          DayStart(const datetime t) const
     {
      MqlDateTime d;
      TimeToStruct(t,d);
      d.hour=0; d.min=0; d.sec=0;
      return StructToTime(d);
     }

   //--- start of the server week (Monday 00:00)
   datetime          WeekStart(const datetime t) const
     {
      MqlDateTime d;
      TimeToStruct(t,d);
      int dow=d.day_of_week;          // 0 = Sunday
      if(dow==0) dow=7;
      d.hour=0; d.min=0; d.sec=0;
      return StructToTime(d)-(datetime)((dow-1)*86400);
     }

   void              Load()
     {
      m_dayStart  = GlobalVariableCheck(m_key+"_day")  ? GlobalVariableGet(m_key+"_day")  : 0.0;
      m_weekStart = GlobalVariableCheck(m_key+"_week") ? GlobalVariableGet(m_key+"_week") : 0.0;
      m_peak      = GlobalVariableCheck(m_key+"_peak") ? GlobalVariableGet(m_key+"_peak") : 0.0;
      m_dayStamp  = GlobalVariableCheck(m_key+"_dts")  ? (long)GlobalVariableGet(m_key+"_dts")  : 0;
      m_weekStamp = GlobalVariableCheck(m_key+"_wts")  ? (long)GlobalVariableGet(m_key+"_wts")  : 0;
     }

   void              Save()
     {
      GlobalVariableSet(m_key+"_day",  m_dayStart);
      GlobalVariableSet(m_key+"_week", m_weekStart);
      GlobalVariableSet(m_key+"_peak", m_peak);
      GlobalVariableSet(m_key+"_dts",  (double)m_dayStamp);
      GlobalVariableSet(m_key+"_wts",  (double)m_weekStamp);
     }

   double            Percent(const double from,const double now) const
     {
      if(from<=0.0) return 0.0;
      return (from-now)/from*100.0;
     }

public:
                     CDrawdownGuard(): m_dailyLimit(0),m_weeklyLimit(0),m_totalLimit(0),
                                       m_closeOnBreach(false),m_magic(0),
                                       m_dayStart(0),m_weekStart(0),m_peak(0),
                                       m_dayStamp(0),m_weekStamp(0),m_reason(DDG_OK) {}

   //--- call once in OnInit()
   bool              Init(const string prefix,const double dailyPct,const double weeklyPct,
                          const double totalPct,const bool closeOnBreach,const ulong magic,
                          const int slippage=10)
     {
      m_dailyLimit    = dailyPct;
      m_weeklyLimit   = weeklyPct;
      m_totalLimit    = totalPct;
      m_closeOnBreach = closeOnBreach;
      m_magic         = magic;

      //--- one state per account and magic number
      m_key=prefix+"_"+IntegerToString((long)AccountInfoInteger(ACCOUNT_LOGIN))+"_"+
            IntegerToString((long)magic);
      if(StringLen(m_key)>50)
         m_key=StringSubstr(m_key,0,50);

      m_trade.SetExpertMagicNumber(magic);
      m_trade.SetDeviationInPoints(slippage);
      m_trade.SetTypeFillingBySymbol(_Symbol);

      Load();
      return(true);
     }

   //--- call at the start of OnTick(); false = stop opening trades
   bool              Refresh()
     {
      double   eq =AccountInfoDouble(ACCOUNT_EQUITY);
      datetime now=TimeCurrent();

      long ds=(long)DayStart(now);
      long ws=(long)WeekStart(now);

      if(ds!=m_dayStamp || m_dayStart<=0.0)
        {
         m_dayStart =eq;
         m_dayStamp =ds;
        }

      if(ws!=m_weekStamp || m_weekStart<=0.0)
        {
         m_weekStart=eq;
         m_weekStamp=ws;
        }

      if(eq>m_peak)
         m_peak=eq;

      m_reason=DDG_OK;

      double ddDay =Percent(m_dayStart, eq);
      double ddWeek=Percent(m_weekStart,eq);
      double ddTot =Percent(m_peak,     eq);

      if(m_dailyLimit>0.0  && ddDay >=m_dailyLimit)  m_reason=DDG_DAILY;
      else if(m_weeklyLimit>0.0 && ddWeek>=m_weeklyLimit) m_reason=DDG_WEEKLY;
      else if(m_totalLimit>0.0  && ddTot >=m_totalLimit)  m_reason=DDG_TOTAL;

      Save();

      if(m_reason!=DDG_OK && m_closeOnBreach)
         CloseAll();

      return(m_reason==DDG_OK);
     }

   //--- close only the positions that belong to this EA
   void              CloseAll()
     {
      for(int i=PositionsTotal()-1; i>=0; i--)
        {
         ulong ticket=PositionGetTicket(i);
         if(ticket==0) continue;
         if(PositionGetInteger(POSITION_MAGIC)!=(long)m_magic) continue;
         m_trade.PositionClose(ticket);
        }
     }

   //--- readings for comments, panels or logs
   double            DailyDD()  const { return Percent(m_dayStart, AccountInfoDouble(ACCOUNT_EQUITY)); }
   double            WeeklyDD() const { return Percent(m_weekStart,AccountInfoDouble(ACCOUNT_EQUITY)); }
   double            TotalDD()  const { return Percent(m_peak,     AccountInfoDouble(ACCOUNT_EQUITY)); }
   bool              Blocked()  const { return (m_reason!=DDG_OK); }
   int               Reason()   const { return m_reason; }

   string            ReasonText() const
     {
      switch(m_reason)
        {
         case DDG_DAILY:  return("daily limit reached");
         case DDG_WEEKLY: return("weekly limit reached");
         case DDG_TOTAL:  return("total drawdown limit reached");
        }
      return("trading allowed");
     }

   string            Status() const
     {
      return(StringFormat("Equity %.2f | day %.2f%% | week %.2f%% | total %.2f%% | %s",
                          AccountInfoDouble(ACCOUNT_EQUITY),
                          DailyDD(),WeeklyDD(),TotalDD(),ReasonText()));
     }

   //--- forget the stored state (use after a manual reset only)
   void              Reset()
     {
      m_dayStart=0.0; m_weekStart=0.0; m_peak=0.0;
      m_dayStamp=0;   m_weekStamp=0;  m_reason=DDG_OK;
      Save();
     }
  };
//+------------------------------------------------------------------+

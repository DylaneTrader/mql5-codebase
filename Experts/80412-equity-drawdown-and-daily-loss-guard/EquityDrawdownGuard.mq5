//+------------------------------------------------------------------+
//|                                          EquityDrawdownGuard.mq5 |
//|                                                   app.develop.sk |
//+------------------------------------------------------------------+
#property copyright "app.develop.sk"
#property version   "1.00"
#property description "Closes all open positions when the equity drawdown from its peak or the daily loss"
#property description "reaches a limit. It never opens trades. Works with manual trades and other Expert Advisors."
#include <Trade/Trade.mqh>

//--- input parameters
input double InpMaxDrawdownPct = 10.0;  // Close all when equity falls this % below its peak (0 = off)
input double InpDailyLossPct   = 5.0;   // Close all when today's loss reaches this % of day-start equity (0 = off)
input bool   InpStayFlat       = true;  // After a stop, keep closing new positions until the next day
input long   InpMagic          = 0;     // Close only this magic number (0 = all positions)
input int    InpDeviation      = 20;    // Maximum price deviation when closing (points)

CTrade   ExtTrade;
double   ExtPeakEquity  = 0.0;
double   ExtDayEquity   = 0.0;
datetime ExtDayStart    = 0;
bool     ExtHalted      = false;
string   ExtHaltReason  = "";
//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- check the input parameters
   if(InpMaxDrawdownPct<0.0 || InpMaxDrawdownPct>=100.0 || InpDailyLossPct<0.0 || InpDailyLossPct>=100.0 || InpDeviation<0)
     {
      Print("Invalid input parameters");
      return(INIT_PARAMETERS_INCORRECT);
     }
   ExtTrade.SetDeviationInPoints(InpDeviation);
   ExtPeakEquity=AccountInfoDouble(ACCOUNT_EQUITY);
   StartNewDay();
//--- a timer keeps the guard active when the chart symbol has no ticks
   EventSetTimer(1);
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   Comment("");
  }
//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
   CheckAccount();
  }
//+------------------------------------------------------------------+
//| Timer function                                                   |
//+------------------------------------------------------------------+
void OnTimer()
  {
   CheckAccount();
  }
//+------------------------------------------------------------------+
//| Remember the day-start equity and clear the daily halt           |
//+------------------------------------------------------------------+
void StartNewDay()
  {
   ExtDayStart=iTime(_Symbol,PERIOD_D1,0);
   if(ExtDayStart==0)
      ExtDayStart=TimeCurrent()-TimeCurrent()%86400;
   ExtDayEquity=AccountInfoDouble(ACCOUNT_EQUITY);
   ExtHalted=false;
   ExtHaltReason="";
  }
//+------------------------------------------------------------------+
//| Close every position in scope                                    |
//+------------------------------------------------------------------+
int CloseAll()
  {
   int closed=0;
   for(int i=PositionsTotal()-1; i>=0; i--)
     {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0)
         continue;
      if(InpMagic!=0 && PositionGetInteger(POSITION_MAGIC)!=InpMagic)
         continue;
      if(ExtTrade.PositionClose(ticket))
         closed++;
     }
   return(closed);
  }
//+------------------------------------------------------------------+
//| Compare equity with the limits and close positions when needed   |
//+------------------------------------------------------------------+
void CheckAccount()
  {
   double equity=AccountInfoDouble(ACCOUNT_EQUITY);
//--- a new server day resets the daily reference
   datetime day=iTime(_Symbol,PERIOD_D1,0);
   if(day!=0 && day!=ExtDayStart)
      StartNewDay();
   if(equity>ExtPeakEquity)
      ExtPeakEquity=equity;
//--- drawdown from the equity peak and loss since the start of the day
   double dd_pct=(ExtPeakEquity>0.0) ? (ExtPeakEquity-equity)/ExtPeakEquity*100.0 : 0.0;
   double day_pct=(ExtDayEquity>0.0) ? (ExtDayEquity-equity)/ExtDayEquity*100.0 : 0.0;
   if(!ExtHalted)
     {
      if(InpMaxDrawdownPct>0.0 && dd_pct>=InpMaxDrawdownPct)
        {
         ExtHalted=true;
         ExtHaltReason="max drawdown";
         //--- the peak restarts from the current equity after a stop
         ExtPeakEquity=equity;
        }
      else
         if(InpDailyLossPct>0.0 && day_pct>=InpDailyLossPct)
           {
            ExtHalted=true;
            ExtHaltReason="daily loss";
           }
      if(ExtHalted)
         PrintFormat("Guard triggered (%s): closed %d position(s)",ExtHaltReason,CloseAll());
     }
   else
      if(InpStayFlat)
         CloseAll();
//--- status on the chart
   Comment(StringFormat("Equity drawdown guard\nDrawdown from peak: %.2f%% (limit %.2f%%)\nToday's loss: %.2f%% (limit %.2f%%)\nStatus: %s",
                        dd_pct,InpMaxDrawdownPct,MathMax(day_pct,0.0),InpDailyLossPct,
                        ExtHalted ? "STOPPED - "+ExtHaltReason : "watching"));
  }
//+------------------------------------------------------------------+

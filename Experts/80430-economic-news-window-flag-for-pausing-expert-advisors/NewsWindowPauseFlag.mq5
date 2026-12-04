//+------------------------------------------------------------------+
//|                                          NewsWindowPauseFlag.mq5 |
//|                                                   app.develop.sk |
//+------------------------------------------------------------------+
#property copyright "app.develop.sk"
#property version   "1.00"
#property description "Reads the MetaTrader 5 economic calendar and sets a terminal global variable"
#property description "to 1 from a few minutes before to a few minutes after important events."
#property description "Other Expert Advisors can read the flag and skip new entries during the news."

//--- input parameters
input int    InpMinImportance = 3;                 // Minimum importance (1 low, 2 moderate, 3 high)
input string InpCurrencies    = "USD,EUR,GBP,JPY"; // Watched currencies, comma separated
input int    InpMinutesBefore = 30;                // Window start, minutes before the event
input int    InpMinutesAfter  = 15;                // Window end, minutes after the event
input string InpFlagName      = "NEWS_PAUSE";      // Name of the terminal global variable
input int    InpLookAheadHrs  = 48;                // Hours searched for the next event

string ExtCurrencies[];      // parsed currency codes
bool   ExtInWindow=false;    // current state of the flag
//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- check the input parameters
   if(InpMinImportance<1 || InpMinImportance>3 || InpMinutesBefore<0 || InpMinutesAfter<0 ||
      InpLookAheadHrs<1 || StringLen(InpFlagName)==0)
     {
      Print("Invalid input parameters");
      return(INIT_PARAMETERS_INCORRECT);
     }
//--- split the currency list
   string list=InpCurrencies;
   StringReplace(list," ","");
   StringToUpper(list);
   if(StringSplit(list,',',ExtCurrencies)<1)
     {
      Print("The currency list is empty");
      return(INIT_PARAMETERS_INCORRECT);
     }
   GlobalVariableSet(InpFlagName,0.0);
   EventSetTimer(30);
   Refresh();
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
//--- leave the flag cleared when the utility is removed
   GlobalVariableSet(InpFlagName,0.0);
   Comment("");
  }
//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
  }
//+------------------------------------------------------------------+
//| Timer function                                                   |
//+------------------------------------------------------------------+
void OnTimer()
  {
   Refresh();
  }
//+------------------------------------------------------------------+
//| Check whether the currency is in the watched list                |
//+------------------------------------------------------------------+
bool IsWatched(const string currency)
  {
   for(int i=0; i<ArraySize(ExtCurrencies); i++)
      if(ExtCurrencies[i]==currency)
         return(true);
   return(false);
  }
//+------------------------------------------------------------------+
//| Update the flag and the chart comment from the calendar          |
//+------------------------------------------------------------------+
void Refresh()
  {
//--- the calendar is not available in the Strategy Tester
   if(MQLInfoInteger(MQL_TESTER) || MQLInfoInteger(MQL_OPTIMIZATION))
     {
      Comment("News window flag: the economic calendar is not available in the Strategy Tester");
      return;
     }
   datetime now=TimeTradeServer();
   datetime from=now-(datetime)InpMinutesAfter*60;
   datetime to=now+(datetime)InpLookAheadHrs*3600;
   MqlCalendarValue values[];
   int total=CalendarValueHistory(values,from,to);
   bool     in_window=false;
   string   active_name="";
   datetime next_time=0;
   string   next_name="";
   for(int i=0; i<total; i++)
     {
      MqlCalendarEvent event;
      if(!CalendarEventById(values[i].event_id,event))
         continue;
      if((int)event.importance<InpMinImportance)
         continue;
      MqlCalendarCountry country;
      if(!CalendarCountryById(event.country_id,country) || !IsWatched(country.currency))
         continue;
      datetime t=values[i].time;
      //--- the event is inside the pause window
      if(now>=t-(datetime)InpMinutesBefore*60 && now<=t+(datetime)InpMinutesAfter*60)
        {
         in_window=true;
         active_name=country.currency+" "+event.event_code;
        }
      //--- remember the nearest future event
      if(t>now && (next_time==0 || t<next_time))
        {
         next_time=t;
         next_name=country.currency+" "+event.event_code;
        }
     }
//--- publish the state for other programs
   GlobalVariableSet(InpFlagName,in_window ? 1.0 : 0.0);
   if(in_window!=ExtInWindow)
     {
      ExtInWindow=in_window;
      Print(InpFlagName," = ",(in_window ? "1, news window started: "+active_name : "0, news window ended"));
     }
//--- show the state on the chart
   string text="News window flag "+InpFlagName+" = "+(in_window ? "1 (pause)" : "0 (normal)");
   if(in_window)
      text+="\nActive event: "+active_name;
   if(next_time>0)
     {
      int minutes=(int)((next_time-now)/60);
      text+="\nNext event: "+next_name;
      text+=StringFormat("\nAt %s server time (in %d h %02d min)",
                         TimeToString(next_time,TIME_DATE|TIME_MINUTES),minutes/60,minutes%60);
     }
   else
      text+="\nNo matching event in the next "+IntegerToString(InpLookAheadHrs)+" hours";
   Comment(text);
  }
//+------------------------------------------------------------------+

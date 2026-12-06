//+------------------------------------------------------------------+
//|                                             FXEA_News_Marker.mq5 |
//|                                                        FXEA365   |
//|         Economic calendar event markers                          |
//+------------------------------------------------------------------+
#property copyright "FXEA365"
#property link      "https://www.mql5.com/en/users/app.develop.sk"
#property version   "1.10"
#property description "Economic calendar event markers."
#property description "Draws a vertical line at the release time of each calendar event,"
#property description "coloured by impact, using the built-in MetaTrader 5 economic calendar."
#property indicator_chart_window
#property indicator_plots   0
#property indicator_buffers 0

input int    InpDaysBack    = 2;             // Days of history to display
input int    InpDaysForward = 3;             // Days ahead to display
input int    InpImportance  = 2;             // Minimum impact (1 = low, 2 = medium, 3 = high)
input string InpCurrencies  = "USD,EUR,JPY"; // Currencies to include (comma separated, empty = all)
input color  InpHighColor   = clrTomato;     // High-impact colour
input color  InpMidColor    = clrGoldenrod;  // Medium-impact colour
input color  InpLowColor    = clrGray;       // Low-impact colour

string g_prefix = "FXEA_NWS_";
bool   g_tester = false;   // the calendar is not available in the strategy tester
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   g_tester = (bool)MQLInfoInteger(MQL_TESTER);
   IndicatorSetString(INDICATOR_SHORTNAME,"FXEA News Marker");
   if(g_tester)
      return(INIT_SUCCEEDED);
   DrawNews();
   EventSetTimer(300);
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0,g_prefix);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//| Custom indicator iteration function: redraw once per new bar     |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,const int prev_calculated,
                const datetime &time[],const double &open[],
                const double &high[],const double &low[],
                const double &close[],const long &tick_volume[],
                const long &volume[],const int &spread[])
  {
   static datetime lastbar = 0;
   if(g_tester || rates_total<1)
      return(rates_total);
   if(prev_calculated>0 && time[rates_total-1]==lastbar)
      return(rates_total);
   lastbar = time[rates_total-1];
   DrawNews();
   return(rates_total);
  }
//+------------------------------------------------------------------+
//| Timer: pick up new calendar values every 5 minutes               |
//+------------------------------------------------------------------+
void OnTimer()
  {
   DrawNews();
  }
//+------------------------------------------------------------------+
//| Remove the old lines and draw the events of every selected currency|
//+------------------------------------------------------------------+
void DrawNews()
  {
   ObjectsDeleteAll(0,g_prefix);
   datetime from = TimeCurrent()-(datetime)InpDaysBack*86400;
   datetime to   = TimeCurrent()+(datetime)InpDaysForward*86400;

   string curList[];
   int    nc = (InpCurrencies!="") ? StringSplit(InpCurrencies,(ushort)',',curList) : 0;
   if(nc<=0)
      ProcessRange(from,to,NULL);
   else
     {
      for(int c=0; c<nc; c++)
        {
         string cur = curList[c];
         StringTrimLeft(cur);
         StringTrimRight(cur);
         if(cur!="")
            ProcessRange(from,to,cur);
        }
     }
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//| Draw one vertical line per calendar value of the given currency  |
//+------------------------------------------------------------------+
void ProcessRange(datetime from,datetime to,string currency)
  {
   MqlCalendarValue values[];
   int total = CalendarValueHistory(values,from,to,NULL,currency);
   for(int i=0; i<total; i++)
     {
      MqlCalendarEvent event;
      if(!CalendarEventById(values[i].event_id,event))
         continue;
      //--- importance: 0 none, 1 low, 2 medium, 3 high
      int imp = (int)event.importance;
      if(imp<InpImportance)
         continue;
      color clr = (imp>=3) ? InpHighColor : (imp>=2 ? InpMidColor : InpLowColor);

      string ccy = "";
      MqlCalendarCountry country;
      if(CalendarCountryById((long)event.country_id,country))
         ccy = country.currency;

      string name = g_prefix+(string)values[i].id;
      if(ObjectFind(0,name)<0)
         ObjectCreate(0,name,OBJ_VLINE,0,0,0);
      ObjectSetInteger(0,name,OBJPROP_TIME,0,values[i].time);
      ObjectSetInteger(0,name,OBJPROP_COLOR,clr);
      ObjectSetInteger(0,name,OBJPROP_STYLE,STYLE_DOT);
      ObjectSetInteger(0,name,OBJPROP_WIDTH,1);
      ObjectSetInteger(0,name,OBJPROP_BACK,true);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
      ObjectSetString(0,name,OBJPROP_TOOLTIP,(ccy!="" ? ccy+": " : "")+event.name);
     }
  }
//+------------------------------------------------------------------+

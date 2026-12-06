//+------------------------------------------------------------------+
//|                                              RangeBreakAlert.mq5 |
//|                                 Copyright 2026, Mykyta Samoiliuk |
//|                         https://www.mql5.com/en/users/nikita9995 |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Mykyta Samoiliuk"
#property link      "https://www.mql5.com/en/users/nikita9995"
#property version   "1.01"
#property description "Highest high and lowest low of the last N completed days,"
#property description "with one alert per break and none of them on history."
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots   2

#property indicator_label1  "Upper"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrTomato
#property indicator_style1  STYLE_SOLID
#property indicator_width1  1

#property indicator_label2  "Lower"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrDodgerBlue
#property indicator_style2  STYLE_SOLID
#property indicator_width2  1

#include "AlertKit.mqh"

//--- inputs
input int    InpDays=5;                 // Days in the range
input bool   InpPopup=true;             // Popup alert
input bool   InpPush=false;             // Push to the phone
input bool   InpMail=false;             // Email
input bool   InpSound=false;            // Sound
input string InpSoundFile="alert.wav";  // Sound file
input int    InpCooldown=0;             // Seconds between alerts (0 is off)
input string InpLogFile="";             // Log file for the checker (empty is off)

//--- buffers
double ExtUpper[];
double ExtLower[];

//--- days are folded out of the chart's own bars. Asking the D1 series for
//--- them looks tidier and breaks the moment that series is not synchronised,
//--- which on a quiet market means the indicator draws nothing at all.
double   ExtDayHigh[];
double   ExtDayLow[];
int      ExtDayFirstBar[];
int      ExtDayCount=0;

CAlertKit ExtAlerts;
int       ExtPeriodDays=5;

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit(void)
  {
   ExtPeriodDays=InpDays;
   if(ExtPeriodDays<1)
     {
      ExtPeriodDays=1;
      PrintFormat("Days must be at least 1, %d given, using %d", InpDays, ExtPeriodDays);
     }
   if(ExtPeriodDays>250)
     {
      ExtPeriodDays=250;
      PrintFormat("Days above 250 make no practical sense, %d given, using %d",
                  InpDays, ExtPeriodDays);
     }

   SetIndexBuffer(0, ExtUpper, INDICATOR_DATA);
   SetIndexBuffer(1, ExtLower, INDICATOR_DATA);
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, 0.0);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, 0.0);
   PlotIndexSetInteger(0, PLOT_DRAW_BEGIN, 0);
   PlotIndexSetInteger(1, PLOT_DRAW_BEGIN, 0);
   IndicatorSetString(INDICATOR_SHORTNAME, "RangeBreak(" + IntegerToString(ExtPeriodDays) + ")");
   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);

   ExtDayCount=0;
   ExtAlerts.Channels(InpPopup, InpPush, InpMail, InpSound, InpSoundFile);
   ExtAlerts.Cooldown(InpCooldown);
//--- everything at or before this bar is history and stays silent
   ExtAlerts.Init(_Symbol, iTime(_Symbol, _Period, 1), InpLogFile);
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ExtAlerts.Deinit();
  }
//+------------------------------------------------------------------+
//| Folds the bars into days, keeping the high and low of each       |
//+------------------------------------------------------------------+
void BuildDays(const int rates_total,
               const datetime &time[], const double &high[], const double &low[])
  {
   ArrayResize(ExtDayHigh, 0);
   ArrayResize(ExtDayLow, 0);
   ArrayResize(ExtDayFirstBar, 0);
   ExtDayCount=0;

   MqlDateTime dt;
   int last_day=-1, last_month=-1, last_year=-1;
   for(int i=0; i<rates_total && !IsStopped(); i++)
     {
      TimeToStruct(time[i], dt);
      if(dt.day!=last_day || dt.mon!=last_month || dt.year!=last_year)
        {
         ExtDayCount++;
         ArrayResize(ExtDayHigh, ExtDayCount);
         ArrayResize(ExtDayLow, ExtDayCount);
         ArrayResize(ExtDayFirstBar, ExtDayCount);
         ExtDayHigh[ExtDayCount-1]=high[i];
         ExtDayLow[ExtDayCount-1]=low[i];
         ExtDayFirstBar[ExtDayCount-1]=i;
         last_day=dt.day;
         last_month=dt.mon;
         last_year=dt.year;
         continue;
        }
      if(high[i]>ExtDayHigh[ExtDayCount-1])
         ExtDayHigh[ExtDayCount-1]=high[i];
      if(low[i]<ExtDayLow[ExtDayCount-1])
         ExtDayLow[ExtDayCount-1]=low[i];
     }
  }
//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
  {
   if(rates_total<2)
      return(0);

//--- the whole series is folded again, it costs one pass and removes every
//--- question about partially updated days
   BuildDays(rates_total, time, high, low);
   if(ExtDayCount<=ExtPeriodDays)
     {
      ArrayInitialize(ExtUpper, 0.0);
      ArrayInitialize(ExtLower, 0.0);
      return(rates_total);
     }

   int day=0;
   double upper=0.0, lower=0.0;
   for(int i=0; i<rates_total && !IsStopped(); i++)
     {
      while(day+1<ExtDayCount && ExtDayFirstBar[day+1]<=i)
        {
         day++;
         upper=0.0;
        }
      if(day<ExtPeriodDays)
        {
         ExtUpper[i]=0.0;
         ExtLower[i]=0.0;
         continue;
        }
      if(upper==0.0)
        {
         upper=ExtDayHigh[day-ExtPeriodDays];
         lower=ExtDayLow[day-ExtPeriodDays];
         for(int d=day-ExtPeriodDays+1; d<day; d++)
           {
            if(ExtDayHigh[d]>upper)
               upper=ExtDayHigh[d];
            if(ExtDayLow[d]<lower)
               lower=ExtDayLow[d];
           }
        }
      ExtUpper[i]=upper;
      ExtLower[i]=lower;
     }

//--- the forming bar is rates_total-1, so the freshest finished one is below it
   int closed=rates_total-2;
   if(closed<1 || ExtUpper[closed]<=0.0 || ExtUpper[closed-1]<=0.0)
      return(rates_total);

//--- a break is a crossing, not a location. Reporting every bar that merely
//--- sits beyond the level is the spam this module exists to stop.
   bool was_above=(close[closed-1]>ExtUpper[closed-1]);
   bool was_below=(close[closed-1]<ExtLower[closed-1]);
   if(close[closed]>ExtUpper[closed] && !was_above)
      ExtAlerts.Fire("break_up", time[closed],
                     "closed above " + DoubleToString(ExtUpper[closed], _Digits));
   else
      if(close[closed]<ExtLower[closed] && !was_below)
         ExtAlerts.Fire("break_down", time[closed],
                        "closed below " + DoubleToString(ExtLower[closed], _Digits));

   return(rates_total);
  }
//+------------------------------------------------------------------+

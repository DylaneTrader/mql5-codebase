//+------------------------------------------------------------------+
//|                                         SpreadSpikeHistogram.mq5 |
//|                                                   app.develop.sk |
//+------------------------------------------------------------------+
#property copyright "app.develop.sk"
#property version   "1.00"
#property description "Spread of every bar as a histogram in a separate window with its moving"
#property description "average. Bars where the spread is above the average times a factor or above"
#property description "a fixed ceiling are colored, and an optional alert is given on a new spike."
#property indicator_separate_window
#property indicator_buffers 3
#property indicator_plots   2
//--- plot Spread
#property indicator_label1  "Spread"
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_color1  clrSilver,clrRed
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2
//--- plot Average
#property indicator_label2  "Average"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrDodgerBlue
#property indicator_style2  STYLE_SOLID
#property indicator_width2  1
#property indicator_minimum 0

//--- input parameters
input int    InpAvgPeriod   = 50;    // Period of the spread average (bars)
input double InpSpikeFactor = 2.0;   // Spike when spread > average x factor
input int    InpCeiling     = 0;     // Fixed spread ceiling in points (0 = off)
input bool   InpAlert       = false; // Alert on a new spike of the current bar

//--- indicator buffers
double ExtSpreadBuffer[];
double ExtColorBuffer[];
double ExtAvgBuffer[];

datetime ExtLastAlert=0;   // bar time of the last alert
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- check the input parameters
   if(InpAvgPeriod<2 || InpSpikeFactor<=1.0 || InpCeiling<0)
     {
      Print("Invalid input parameters");
      return(INIT_PARAMETERS_INCORRECT);
     }
//--- indicator buffers mapping
   SetIndexBuffer(0,ExtSpreadBuffer,INDICATOR_DATA);
   SetIndexBuffer(1,ExtColorBuffer,INDICATOR_COLOR_INDEX);
   SetIndexBuffer(2,ExtAvgBuffer,INDICATOR_DATA);
   PlotIndexSetInteger(1,PLOT_DRAW_BEGIN,InpAvgPeriod-1);
   IndicatorSetInteger(INDICATOR_DIGITS,0);
   IndicatorSetString(INDICATOR_SHORTNAME,
                      StringFormat("Spread Spike (%d, x%.1f)",InpAvgPeriod,InpSpikeFactor));
   return(INIT_SUCCEEDED);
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
   if(rates_total<InpAvgPeriod)
      return(0);
   int start=(prev_calculated>1) ? prev_calculated-1 : 0;
   for(int i=start; i<rates_total; i++)
     {
      //--- the current bar uses the live spread, history uses the bar spread
      double value=(double)spread[i];
      if(i==rates_total-1)
        {
         long live=SymbolInfoInteger(_Symbol,SYMBOL_SPREAD);
         if(live>0)
            value=(double)live;
        }
      ExtSpreadBuffer[i]=value;
      //--- simple average of the previous bars, without the current one
      if(i<InpAvgPeriod)
        {
         ExtAvgBuffer[i]=EMPTY_VALUE;
         ExtColorBuffer[i]=0;
         continue;
        }
      double sum=0.0;
      for(int k=1; k<=InpAvgPeriod; k++)
         sum+=ExtSpreadBuffer[i-k];
      ExtAvgBuffer[i]=sum/InpAvgPeriod;
      ExtColorBuffer[i]=IsSpike(value,ExtAvgBuffer[i]) ? 1 : 0;
     }
//--- alert once per bar on a spike of the current bar
   int last=rates_total-1;
   if(InpAlert && ExtColorBuffer[last]==1 && time[last]!=ExtLastAlert && prev_calculated>0)
     {
      ExtLastAlert=time[last];
      Alert(StringFormat("%s spread spike: %d points (average %.1f)",
                         _Symbol,(int)ExtSpreadBuffer[last],ExtAvgBuffer[last]));
     }
   return(rates_total);
  }
//+------------------------------------------------------------------+
//| Check the spread against the factor and the fixed ceiling        |
//+------------------------------------------------------------------+
bool IsSpike(const double value,const double average)
  {
   if(average>0.0 && value>average*InpSpikeFactor)
      return(true);
   if(InpCeiling>0 && value>InpCeiling)
      return(true);
   return(false);
  }
//+------------------------------------------------------------------+

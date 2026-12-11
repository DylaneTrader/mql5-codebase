// Kito ATR Regime Classifier | Standalone open-source indicator
#property copyright "Kito Market Systems"
#property version   "1.00"
#property indicator_separate_window
#property indicator_buffers 2
#property indicator_plots 1
#property indicator_type1 DRAW_COLOR_HISTOGRAM
#property indicator_color1 clrDeepSkyBlue,clrSlateGray,clrOrangeRed
#property indicator_width1 3
#property indicator_label1 "ATR percentile"
#property indicator_minimum 0
#property indicator_maximum 100
#property indicator_level1 20
#property indicator_level2 80
#property indicator_levelcolor clrGray
input int ATRPeriod=14;
input int PercentileLookback=100;
input double CompressionBelow=20.0;
input double ExpansionAbove=80.0;
input int HistoryBars=3000;
double Rank[],Regime[];
int atr=INVALID_HANDLE;
datetime last_bar=0;
int OnInit()
  {
   if(ATRPeriod<2 || ATRPeriod>500 || PercentileLookback<10 || PercentileLookback>1000 ||
      CompressionBelow<=0 || ExpansionAbove>=100 || CompressionBelow>=ExpansionAbove ||
      HistoryBars<100 || HistoryBars>20000)
      return INIT_PARAMETERS_INCORRECT;
   SetIndexBuffer(0,Rank,INDICATOR_DATA);
   SetIndexBuffer(1,Regime,INDICATOR_COLOR_INDEX);
   ArraySetAsSeries(Rank,true);
   ArraySetAsSeries(Regime,true);
   PlotIndexSetDouble(0,PLOT_EMPTY_VALUE,EMPTY_VALUE);
   IndicatorSetDouble(INDICATOR_LEVELVALUE,0,CompressionBelow);
   IndicatorSetDouble(INDICATOR_LEVELVALUE,1,ExpansionAbove);
   IndicatorSetInteger(INDICATOR_DIGITS,1);
   IndicatorSetString(INDICATOR_SHORTNAME,"Kito ATR Regime ("+IntegerToString(ATRPeriod)+","+IntegerToString(PercentileLookback)+")");
   atr=iATR(_Symbol,_Period,ATRPeriod);
   return atr==INVALID_HANDLE ? INIT_FAILED : INIT_SUCCEEDED;
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void OnDeinit(const int reason) { if(atr!=INVALID_HANDLE) IndicatorRelease(atr); }
int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
                const double &open[],const double &high[],const double &low[],const double &close[],
                const long &tick_volume[],const long &volume[],const int &spread[])
  {
   ArraySetAsSeries(time,true);
   if(prev_calculated==0)
     {
      ArrayInitialize(Rank,EMPTY_VALUE);
      ArrayInitialize(Regime,1);
     }
   if(rates_total<ATRPeriod+PercentileLookback+2)
      return 0;
   if(prev_calculated==rates_total && last_bar==time[0])
      return rates_total;
   int n=(int)MathMin(rates_total,HistoryBars+PercentileLookback+1);
   if(BarsCalculated(atr)<n)
      return prev_calculated;
   double a[];
   ArraySetAsSeries(a,true);
   if(CopyBuffer(atr,0,0,n,a)!=n)
      return prev_calculated;
// Compare each closed ATR against preceding closed ATR values only.
// Midrank tie handling: a constant series produces percentile 50.
   ArrayInitialize(Rank,EMPTY_VALUE);
   ArrayInitialize(Regime,1);
   int limit=(int)MathMin(HistoryBars,MathMin(n-PercentileLookback-1,rates_total-ATRPeriod-PercentileLookback-1));
   for(int i=limit;i>=1;--i)
     {
      if(!MathIsValidNumber(a[i]) || a[i]<=0 || a[i]==EMPTY_VALUE)
         continue;
      int lower=0,equal=0,valid=0;
      for(int j=1;j<=PercentileLookback;j++)
        {
         double v=a[i+j];
         if(!MathIsValidNumber(v) || v<=0 || v==EMPTY_VALUE)
            continue;
         valid++;
         double eps=1e-12*MathMax(MathAbs(v),MathAbs(a[i]));
         if(MathAbs(v-a[i])<=eps)
            equal++;
         else
            if(v<a[i])
               lower++;
        }
      if(valid!=PercentileLookback)
         continue;
      Rank[i]=100.0*(lower+0.5*equal)/valid;
      Regime[i]=Rank[i]<=CompressionBelow ? 0 : (Rank[i]>=ExpansionAbove ? 2 : 1);
     }
   Rank[0]=EMPTY_VALUE; // no forming-bar classification
   last_bar=time[0];
   return rates_total;
  }
//+------------------------------------------------------------------+

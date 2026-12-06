//+------------------------------------------------------------------+
//|                                               SqueezeScanner.mq5 |
//|   Bollinger-inside-Keltner volatility squeeze + momentum         |
//|                          https://www.mql5.com/en/users/sgupta30  |
//+------------------------------------------------------------------+
#property copyright   "Shipra Gupta (SGupta30)"
#property link        "https://www.mql5.com/en/users/sgupta30"
#property version     "1.00"
#property description "Red dot: Bollinger Bands inside Keltner Channel (volatility compressed)."
#property description "Green dot: squeeze released. Histogram: direction of the release."
#property description "Completed-bar values only, no repaint. Works on any symbol/timeframe."
#property indicator_separate_window
#property indicator_buffers 7
#property indicator_plots   2

#property indicator_label1  "Momentum"
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_color1  clrSeaGreen,clrMediumSeaGreen,clrIndianRed,clrFireBrick
#property indicator_width1  3
#property indicator_label2  "Squeeze"
#property indicator_type2   DRAW_COLOR_ARROW
#property indicator_color2  clrRed,clrLime
#property indicator_width2  2

input int    InpLength   = 20;   // Length (BB, KC, momentum)
input double InpBBMult   = 2.0;  // Bollinger multiplier
input double InpKCMult   = 1.5;  // Keltner ATR multiplier
input bool   InpAlertFire= false;// Alert when squeeze fires

double Mom[],MomClr[],Dot[],DotClr[],Atr[],Sqz[],Mid[];
datetime g_last_alert=0;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpLength<5 || InpLength>500 || InpBBMult<=0.0 || InpKCMult<=0.0)
      return(INIT_PARAMETERS_INCORRECT);
   SetIndexBuffer(0,Mom,INDICATOR_DATA);
   SetIndexBuffer(1,MomClr,INDICATOR_COLOR_INDEX);
   SetIndexBuffer(2,Dot,INDICATOR_DATA);
   SetIndexBuffer(3,DotClr,INDICATOR_COLOR_INDEX);
   SetIndexBuffer(4,Atr,INDICATOR_CALCULATIONS);
   SetIndexBuffer(5,Sqz,INDICATOR_CALCULATIONS);
   SetIndexBuffer(6,Mid,INDICATOR_CALCULATIONS);
   PlotIndexSetInteger(1,PLOT_ARROW,159);
   for(int p=0;p<2;p++)
     {
      PlotIndexSetDouble(p,PLOT_EMPTY_VALUE,EMPTY_VALUE);
      PlotIndexSetInteger(p,PLOT_DRAW_BEGIN,InpLength*2);
     }
   IndicatorSetString(INDICATOR_SHORTNAME,StringFormat("SqueezeScanner(%d,%.1f,%.1f)",InpLength,InpBBMult,InpKCMult));
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,const int prev_calculated,
                const datetime &time[],const double &open[],const double &high[],
                const double &low[],const double &close[],const long &tick_volume[],
                const long &volume[],const int &spread[])
  {
   int L=InpLength;
   if(rates_total<2*L+2)
      return(0);
   int start=(prev_calculated==0)?1:prev_calculated-1;
   if(prev_calculated==0)
     {
      Atr[0]=high[0]-low[0];
      Mom[0]=Dot[0]=EMPTY_VALUE;
      MomClr[0]=DotClr[0]=Sqz[0]=0;
      Mid[0]=close[0];
     }
   for(int i=start;i<rates_total && !IsStopped();i++)
     {
      //--- Wilder ATR (RMA)
      double tr=MathMax(high[i],close[i-1])-MathMin(low[i],close[i-1]);
      Atr[i]=(i<L)?((Atr[i-1]*(i-1)+tr)/i):((Atr[i-1]*(L-1)+tr)/L);
      Mom[i]=EMPTY_VALUE;
      Dot[i]=EMPTY_VALUE;
      MomClr[i]=0;
      DotClr[i]=0;
      Sqz[i]=0;
      Mid[i]=close[i];
      if(i<2*L)
         continue;

      //--- SMA and standard deviation
      double sum=0.0,sum2=0.0;
      for(int k=i-L+1;k<=i;k++)
        {
         sum+=close[k];
         sum2+=close[k]*close[k];
        }
      double sma=sum/L;
      double sd =MathSqrt(MathMax(0.0,sum2/L-sma*sma));
      double bbU=sma+InpBBMult*sd,bbL=sma-InpBBMult*sd;
      double kcU=sma+InpKCMult*Atr[i],kcL=sma-InpKCMult*Atr[i];
      Sqz[i]=(bbU<kcU && bbL>kcL)?1.0:0.0;

      //--- momentum: close vs. average of Donchian mid and SMA
      int ih=ArrayMaximum(high,i-L+1,L);
      int il=ArrayMinimum(low,i-L+1,L);
      Mid[i]=((high[ih]+low[il])*0.5+sma)*0.5;
      Mom[i]=close[i]-Mid[i];
      double prev=(Mom[i-1]==EMPTY_VALUE)?0.0:Mom[i-1];
      if(Mom[i]>=0.0)
         MomClr[i]=(Mom[i]>=prev)?0:1;
      else
         MomClr[i]=(Mom[i]<=prev)?3:2;

      Dot[i]=0.0;
      DotClr[i]=(Sqz[i]>0.5)?0:1;
     }

   //--- alert on the first closed bar after a squeeze
   int c=rates_total-2;
   if(InpAlertFire && prev_calculated>0 && c>2*L && time[c]!=g_last_alert)
     {
      if(Sqz[c-1]>0.5 && Sqz[c]<0.5)
         Alert(StringFormat("%s %s squeeze fired %s",_Symbol,EnumToString(_Period),Mom[c]>0?"UP":"DOWN"));
      g_last_alert=time[c];
     }
   return(rates_total);
  }
//+------------------------------------------------------------------+

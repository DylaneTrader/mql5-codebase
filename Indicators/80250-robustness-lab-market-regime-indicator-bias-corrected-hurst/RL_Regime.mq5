//+------------------------------------------------------------------+
//|                                                    RL_Regime.mq5 |
//|      Robustness Lab - market regime: trend / mean-reversion / noise
//|                                                                  |
//| Three classic, public measures combined:                         |
//|  1. Hurst exponent by rescaled range, corrected for small-sample |
//|     bias: R/S is measured against the Anis-Lloyd / Peters        |
//|     expectation and the remaining offset is calibrated on noise. |
//|     Plain R/S reads about 0.58 on pure noise with 128 returns.   |
//|     Even corrected, a 128-return estimate has a standard error   |
//|     near 0.08: use it as context, not as a stand-alone signal.   |
//|  2. Kaufman efficiency ratio: net move / total path travelled.   |
//|  3. Volatility percentile: current ATR vs. its own history.      |
//|                                                                  |
//| Trend:          Hurst >= upper level AND ER >= ER level          |
//| Mean-reversion: Hurst <= lower level                             |
//| Noise:          everything else                                  |
//| A panel shows the regime on M15, H1, H4 and D1 at the same time. |
//+------------------------------------------------------------------+
#property copyright   "Robustness Lab"
#property version     "1.00"
#property description "Market regime from bias-corrected Hurst exponent, efficiency ratio and volatility percentile."
#property description "Colour strip: green = trend, orange = mean-reversion, grey = noise. Multi-timeframe panel included."
#property indicator_separate_window
#property indicator_minimum 0.0
#property indicator_maximum 1.0
#property indicator_buffers 7
#property indicator_plots   4
#property indicator_level1  0.45
#property indicator_level2  0.50
#property indicator_level3  0.55
#property indicator_levelcolor clrDimGray
#property indicator_levelstyle STYLE_DOT

#property indicator_label1  "Hurst (bias-corrected)"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrDodgerBlue
#property indicator_width1  2

#property indicator_label2  "Efficiency ratio"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrGold
#property indicator_width2  1

#property indicator_label3  "Volatility percentile"
#property indicator_type3   DRAW_LINE
#property indicator_color3  clrSilver
#property indicator_style3  STYLE_DOT

#property indicator_label4  "Regime"
#property indicator_type4   DRAW_COLOR_HISTOGRAM2
#property indicator_color4  clrMediumSeaGreen,clrDarkOrange,clrDimGray
#property indicator_width4  3

#include <RobustnessLab\RL_Common.mqh>

input int    InpHurstWindow = 128;   // Hurst window (returns, >= 32)
input int    InpERPeriod    = 20;    // Efficiency ratio period
input int    InpATRPeriod   = 14;    // ATR period
input int    InpVolLookback = 250;   // Volatility percentile lookback
input double InpHTrend      = 0.55;  // Hurst level for trend
input double InpHMeanRev    = 0.45;  // Hurst level for mean-reversion
input double InpERTrend     = 0.30;  // Efficiency ratio level for trend
input int    InpMaxBars     = 3000;  // Bars to calculate
input bool   InpPanel       = true;  // Show multi-timeframe panel

double g_hurst[],g_er[],g_vol[],g_lo[],g_hi[],g_clr[];
double g_ret[];
double g_ers[8];            // expected R/S for scales 8,16,32,...
int    g_nScales=0;
double g_hOffset=0.0;       // calibration offset (noise -> 0.5)
int    g_hATR=INVALID_HANDLE;
datetime g_lastBarTime=0;

#define PFX "RLREG_"

//+------------------------------------------------------------------+
//| Log-gamma (Lanczos, g=7)                                         |
//+------------------------------------------------------------------+
double LogGamma(double x)
  {
   double c[9]= {0.99999999999980993,676.5203681218851,-1259.1392167224028,771.32342877765313,
                 -176.61502916214059,12.507343278686905,-0.13857109526572012,
                 9.9843695780195716e-6,1.5056327351493116e-7
                };
   if(x<0.5)                                   // reflection
      return(MathLog(M_PI/MathAbs(MathSin(M_PI*x)))-LogGamma(1.0-x));
   x-=1.0;
   double a=c[0];
   double t=x+7.5;
   for(int i=1; i<9; i++)
      a+=c[i]/(x+i);
   return(0.5*MathLog(2.0*M_PI)+(x+0.5)*MathLog(t)-t+MathLog(a));
  }

//+------------------------------------------------------------------+
//| Expected R/S of independent noise (Anis-Lloyd, Peters 1994)      |
//+------------------------------------------------------------------+
double ExpectedRS(int n)
  {
   double s=0.0;
   for(int i=1; i<n; i++)
      s+=MathSqrt((double)(n-i)/i);
   double f;
   if(n<=340)
      f=MathExp(LogGamma((n-1)/2.0)-LogGamma(n/2.0))/MathSqrt(M_PI);
   else
      f=1.0/MathSqrt(n*M_PI/2.0);
   return(((n-0.5)/n)*f*s);
  }

//+------------------------------------------------------------------+
//| Hurst on ret[end-W+1 .. end], R/S relative to the Anis-Lloyd /   |
//| Peters expectation for noise (0.5 + slope)                       |
//+------------------------------------------------------------------+
double HurstRaw(const double &ret[],int end,int W)
  {
   double xs[8],ys[8];
   int ns=0;
   int s=4;
   for(int k=0; k<g_nScales; k++)
     {
      s*=2;
      int chunks=W/s;
      double rsSum=0.0;
      int    rsN=0;
      for(int c=0; c<chunks; c++)
        {
         int st=end-W+1+c*s;
         double m=0.0;
         for(int i=0; i<s; i++)
            m+=ret[st+i];
         m/=s;
         double y=0.0,ymax=0.0,ymin=0.0,ss=0.0;
         for(int i=0; i<s; i++)
           {
            double d=ret[st+i]-m;
            y+=d;
            if(i==0 || y>ymax)
               ymax=y;
            if(i==0 || y<ymin)
               ymin=y;
            ss+=d*d;
           }
         double sd=MathSqrt(ss/s);
         if(sd>0.0)
           {
            rsSum+=(ymax-ymin)/sd;
            rsN++;
           }
        }
      if(rsN>0 && g_ers[k]>0.0)
        {
         xs[ns]=MathLog((double)s);
         ys[ns]=MathLog((rsSum/rsN)/g_ers[k]);
         ns++;
        }
     }
   if(ns<2)
      return(0.5);
   double mx=0,my=0;
   for(int i=0; i<ns; i++)
     {
      mx+=xs[i];
      my+=ys[i];
     }
   mx/=ns;
   my/=ns;
   double sxy=0,sxx=0;
   for(int i=0; i<ns; i++)
     {
      sxy+=(xs[i]-mx)*(ys[i]-my);
      sxx+=(xs[i]-mx)*(xs[i]-mx);
     }
   return(sxx>0.0 ? 0.5+sxy/sxx : 0.5);
  }

//+------------------------------------------------------------------+
//| Final estimate: residual small-sample bias removed with a Monte  |
//| Carlo calibration on Gaussian noise (see CalibrateHurst)         |
//+------------------------------------------------------------------+
double HurstAL(const double &ret[],int end,int W)
  {
   double h=HurstRaw(ret,end,W)-g_hOffset;
   return(MathMax(0.0,MathMin(1.0,h)));
  }

double Gauss()
  {
   double u1=(MathRand()+1.0)/32768.0;
   double u2=(MathRand()+1.0)/32768.0;
   return(MathSqrt(-2.0*MathLog(u1))*MathCos(2.0*M_PI*u2));
  }

//--- average estimate on pure noise should be 0.5; store the difference
void CalibrateHurst()
  {
   double buf[];
   ArrayResize(buf,InpHurstWindow+1);
   MathSrand(12345);
   int    N=300;
   double sum=0.0;
   for(int k=0; k<N; k++)
     {
      for(int i=0; i<=InpHurstWindow; i++)
         buf[i]=Gauss();
      sum+=HurstRaw(buf,InpHurstWindow,InpHurstWindow);
     }
   g_hOffset=sum/N-0.5;
  }

//+------------------------------------------------------------------+
double EfficiencyRatio(const double &c[],int i,int n)
  {
   double path=0.0;
   for(int j=i-n+1; j<=i; j++)
      path+=MathAbs(c[j]-c[j-1]);
   return(path>0.0 ? MathAbs(c[i]-c[i-n])/path : 0.0);
  }

int Classify(double h,double er)
  {
   if(h>=InpHTrend && er>=InpERTrend)
      return(0);
   if(h<=InpHMeanRev)
      return(1);
   return(2);
  }

string RegimeName(int r)
  {
   if(r==0)
      return("TREND");
   if(r==1)
      return("MEAN-REV");
   return("NOISE");
  }

color RegimeColor(int r)
  {
   if(r==0)
      return(clrMediumSeaGreen);
   if(r==1)
      return(clrDarkOrange);
   return(clrDarkGray);
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpHurstWindow<32 || InpERPeriod<2 || InpATRPeriod<1 || InpVolLookback<20)
      return(INIT_PARAMETERS_INCORRECT);
   SetIndexBuffer(0,g_hurst,INDICATOR_DATA);
   SetIndexBuffer(1,g_er,INDICATOR_DATA);
   SetIndexBuffer(2,g_vol,INDICATOR_DATA);
   SetIndexBuffer(3,g_lo,INDICATOR_DATA);
   SetIndexBuffer(4,g_hi,INDICATOR_DATA);
   SetIndexBuffer(5,g_clr,INDICATOR_COLOR_INDEX);
   SetIndexBuffer(6,g_ret,INDICATOR_CALCULATIONS);
   for(int p=0; p<4; p++)
      PlotIndexSetDouble(p,PLOT_EMPTY_VALUE,EMPTY_VALUE);
   IndicatorSetInteger(INDICATOR_DIGITS,3);
   IndicatorSetString(INDICATOR_SHORTNAME,StringFormat("RL Regime (%d,%d)",InpHurstWindow,InpERPeriod));
//--- expected R/S table
   g_nScales=0;
   for(int s=8; s<=InpHurstWindow/2 && g_nScales<8; s*=2)
      g_ers[g_nScales++]=ExpectedRS(s);
   CalibrateHurst();
   g_hATR=iATR(_Symbol,_Period,InpATRPeriod);
   if(g_hATR==INVALID_HANDLE)
      return(INIT_FAILED);
   if(InpPanel)
      EventSetTimer(60);
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   if(g_hATR!=INVALID_HANDLE)
      IndicatorRelease(g_hATR);
   ObjectsDeleteAll(0,PFX);
  }

//+------------------------------------------------------------------+
//| Regime of another timeframe (last closed bar)                    |
//+------------------------------------------------------------------+
bool RegimeTF(ENUM_TIMEFRAMES tf,double &h,double &er,double &vp,int &reg)
  {
   int need=MathMax(InpHurstWindow+2,MathMax(InpERPeriod+2,InpVolLookback+InpATRPeriod+2));
   MqlRates r[];
   if(CopyRates(_Symbol,tf,1,need,r)<need)
      return(false);
   int n=ArraySize(r);
   double c[],ret[];
   ArrayResize(c,n);
   ArrayResize(ret,n);
   for(int i=0; i<n; i++)
     {
      c[i]=r[i].close;
      ret[i]=(i>0 && r[i-1].close>0.0 && r[i].close>0.0 ? MathLog(r[i].close/r[i-1].close) : 0.0);
     }
   h=HurstAL(ret,n-1,InpHurstWindow);
   er=EfficiencyRatio(c,n-1,InpERPeriod);
//--- ATR (simple average of true range) and its percentile
   double tr[],atr[];
   ArrayResize(tr,n);
   ArrayResize(atr,n);
   for(int i=0; i<n; i++)
      tr[i]=(i==0 ? r[i].high-r[i].low :
             MathMax(r[i].high-r[i].low,MathMax(MathAbs(r[i].high-r[i-1].close),MathAbs(r[i].low-r[i-1].close))));
   for(int i=0; i<n; i++)
     {
      if(i<InpATRPeriod-1)
        {
         atr[i]=0.0;
         continue;
        }
      double s=0.0;
      for(int j=i-InpATRPeriod+1; j<=i; j++)
         s+=tr[j];
      atr[i]=s/InpATRPeriod;
     }
   int cnt=0;
   for(int j=n-InpVolLookback; j<n; j++)
      if(atr[j]<=atr[n-1])
         cnt++;
   vp=(double)cnt/InpVolLookback;
   reg=Classify(h,er);
   return(true);
  }

//+------------------------------------------------------------------+
void PanelLabel(string name,int sub,int x,int y,string text,color clr,int size=8)
  {
   if(ObjectFind(0,name)<0)
     {
      ObjectCreate(0,name,OBJ_LABEL,sub,0,0);
      ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
      ObjectSetString(0,name,OBJPROP_FONT,"Consolas");
     }
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,size);
   ObjectSetString(0,name,OBJPROP_TEXT,text);
  }

void UpdatePanel()
  {
   if(!InpPanel)
      return;
   int sub=ChartWindowFind();
   if(sub<0)
      return;
   ENUM_TIMEFRAMES tfs[4]= {PERIOD_M15,PERIOD_H1,PERIOD_H4,PERIOD_D1};
   string names[4]= {"M15","H1 ","H4 ","D1 "};
   int x=60;
   for(int k=0; k<4; k++)
     {
      double h,er,vp;
      int reg;
      string txt;
      color clr;
      if(RegimeTF(tfs[k],h,er,vp,reg))
        {
         string volTag=(vp>=0.8 ? "high vol" : (vp<=0.2 ? "low vol" : "normal vol"));
         txt=StringFormat("%s %-8s H %.2f  ER %.2f  %s",names[k],RegimeName(reg),h,er,volTag);
         clr=RegimeColor(reg);
        }
      else
        {
         txt=names[k]+" loading history...";
         clr=clrDimGray;
        }
      PanelLabel(PFX+"tf"+IntegerToString(k),sub,x,20+k*14,txt,clr);   // below the sub-window title
     }
  }

void OnTimer()
  {
   UpdatePanel();
  }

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
   int minStart=MathMax(InpHurstWindow+1,MathMax(InpERPeriod+1,InpVolLookback+InpATRPeriod));
   if(rates_total<=minStart+1)
      return(0);
   if(BarsCalculated(g_hATR)<rates_total)
      return(prev_calculated);
   double atr[];
   if(CopyBuffer(g_hATR,0,0,rates_total,atr)!=rates_total)
      return(prev_calculated);
//--- log returns (calculation buffer)
   int startRet=(prev_calculated>1 ? prev_calculated-1 : 1);
   if(prev_calculated==0)
      g_ret[0]=0.0;
   for(int i=startRet; i<rates_total; i++)
      g_ret[i]=(close[i]>0.0 && close[i-1]>0.0 ? MathLog(close[i]/close[i-1]) : 0.0);
//--- first bar to draw
   int first=MathMax(minStart,rates_total-InpMaxBars);
   int start;
   if(prev_calculated==0)
     {
      for(int i=0; i<first; i++)
        {
         g_hurst[i]=EMPTY_VALUE;
         g_er[i]=EMPTY_VALUE;
         g_vol[i]=EMPTY_VALUE;
         g_lo[i]=EMPTY_VALUE;
         g_hi[i]=EMPTY_VALUE;
         g_clr[i]=2;
        }
      start=first;
     }
   else
      start=MathMax(first,prev_calculated-1);
//--- main loop
   for(int i=start; i<rates_total; i++)
     {
      double h =HurstAL(g_ret,i,InpHurstWindow);
      double er=EfficiencyRatio(close,i,InpERPeriod);
      int cnt=0;
      for(int j=i-InpVolLookback+1; j<=i; j++)
         if(atr[j]<=atr[i])
            cnt++;
      double vp=(double)cnt/InpVolLookback;
      g_hurst[i]=h;
      g_er[i]=er;
      g_vol[i]=vp;
      g_lo[i]=0.0;
      g_hi[i]=0.06;
      g_clr[i]=Classify(h,er);
     }
//--- panel on a new bar
   if(time[rates_total-1]!=g_lastBarTime)
     {
      g_lastBarTime=time[rates_total-1];
      UpdatePanel();
     }
   return(rates_total);
  }
//+------------------------------------------------------------------+

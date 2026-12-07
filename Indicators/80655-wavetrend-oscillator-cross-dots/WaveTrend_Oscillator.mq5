//+------------------------------------------------------------------+
//|                                           WaveTrend_Oscillator   |
//|                                   Copyright 2026, Deian Ivanov   |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Deian Ivanov"
#property link      "https://www.mql5.com/en/users/deianivanov"
#property version   "1.00"
#property description "WaveTrend Oscillator - momentum oscillator with overbought/oversold levels."
#property description "Dots mark WT1/WT2 crosses in the extreme zones."
#property indicator_separate_window
#property indicator_buffers 9
#property indicator_plots   4
#property indicator_label1  "WT1"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrLimeGreen
#property indicator_width1  2
#property indicator_label2  "WT2"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrRed
#property indicator_style2  STYLE_DOT
#property indicator_label3  "Buy cross"
#property indicator_type3   DRAW_ARROW
#property indicator_color3  clrLime
#property indicator_width3  3
#property indicator_label4  "Sell cross"
#property indicator_type4   DRAW_ARROW
#property indicator_color4  clrRed
#property indicator_width4  3
#property indicator_level1  60
#property indicator_level2  53
#property indicator_level3  0
#property indicator_level4  -53
#property indicator_level5  -60
#property indicator_minimum -100
#property indicator_maximum 100

input int  ChannelLength = 10;    // Channel length (n1)
input int  AverageLength = 21;    // Average length (n2)
input int  OBLevel       = 53;    // Overbought level for signals
input int  OSLevel       = -53;   // Oversold level for signals
input bool OnlyExtremes  = true;  // Signals only in OB/OS zones
input bool AlertsOn      = true;  // Popup alerts
input bool PushOn        = false; // Push notifications

double Wt1[],Wt2[],BuyB[],SellB[],ApB[],EsaB[],AbsB[],DB[],CiB[];

int OnInit()
  {
   SetIndexBuffer(0,Wt1,INDICATOR_DATA);
   SetIndexBuffer(1,Wt2,INDICATOR_DATA);
   SetIndexBuffer(2,BuyB,INDICATOR_DATA);
   SetIndexBuffer(3,SellB,INDICATOR_DATA);
   SetIndexBuffer(4,ApB,INDICATOR_CALCULATIONS);
   SetIndexBuffer(5,EsaB,INDICATOR_CALCULATIONS);
   SetIndexBuffer(6,AbsB,INDICATOR_CALCULATIONS);
   SetIndexBuffer(7,DB,INDICATOR_CALCULATIONS);
   SetIndexBuffer(8,CiB,INDICATOR_CALCULATIONS);
   for(int p=0;p<4;p++) { IxEmpty(p); IxBegin(p,ChannelLength+AverageLength); }
   IxArrow(2,108); IxArrow(3,108);
   IndicatorSetString(INDICATOR_SHORTNAME,"WaveTrend ("+IntegerToString(ChannelLength)+","+IntegerToString(AverageLength)+")");
   IndicatorSetInteger(INDICATOR_DIGITS,2);
   return(INIT_SUCCEEDED);
  }

int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
                const double &open[],const double &high[],const double &low[],const double &close[],
                const long &tick_volume[],const long &volume[],const int &spread[])
  {
   ArraySetAsSeries(time,false); ArraySetAsSeries(open,false); ArraySetAsSeries(high,false);
   ArraySetAsSeries(low,false); ArraySetAsSeries(close,false); ArraySetAsSeries(tick_volume,false);
   BufNS(Wt1); BufNS(Wt2); BufNS(BuyB); BufNS(SellB); BufNS(ApB); BufNS(EsaB); BufNS(AbsB); BufNS(DB); BufNS(CiB);
   int first=ChannelLength+AverageLength;
   if(rates_total<first+5) return(0);
   int start=(prev_calculated>1)?prev_calculated-1:0;
   for(int i=start;i<rates_total;i++)
     {
      ApB[i]=(high[i]+low[i]+close[i])/3.0;
      EsaB[i]=EmaNext(i>0?EsaB[i-1]:0,ApB[i],ChannelLength,i);
      AbsB[i]=MathAbs(ApB[i]-EsaB[i]);
      DB[i]=EmaNext(i>0?DB[i-1]:0,AbsB[i],ChannelLength,i);
      CiB[i]=(DB[i]!=0)?(ApB[i]-EsaB[i])/(0.015*DB[i]):0;
      // WT1 is kept in its own buffer from bar 0 so the EMA is continuous
      Wt1[i]=EmaNext(i>0?Wt1[i-1]:0,CiB[i],AverageLength,i);
      Wt2[i]=SMAat(Wt1,i,4);
      BuyB[i]=EMPTY_VALUE; SellB[i]=EMPTY_VALUE;
      if(i<first) continue;
      bool crossUp=(Wt1[i]>Wt2[i] && Wt1[i-1]<=Wt2[i-1]);
      bool crossDn=(Wt1[i]<Wt2[i] && Wt1[i-1]>=Wt2[i-1]);
      bool buy =crossUp && (!OnlyExtremes || Wt2[i]<=OSLevel);
      bool sell=crossDn && (!OnlyExtremes || Wt2[i]>=OBLevel);
      if(buy)  BuyB[i]=Wt2[i];
      if(sell) SellB[i]=Wt2[i];
      if(prev_calculated>0 && i==rates_total-2)
        {
         if(buy)  DoAlert(AlertsOn,PushOn,true,"WaveTrend BUY cross",time[i]);
         if(sell) DoAlert(AlertsOn,PushOn,false,"WaveTrend SELL cross",time[i]);
        }
     }
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Common helpers                                                   |
//+------------------------------------------------------------------+
void IxArrow(int p,int code)
  {
  PlotIndexSetInteger(p,PLOT_ARROW,code);
  }
void IxEmpty(int p)
  {
  PlotIndexSetDouble(p,PLOT_EMPTY_VALUE,EMPTY_VALUE);
  }
void IxLabel(int p,string s)
  {
  PlotIndexSetString(p,PLOT_LABEL,s);
  }
void IxBegin(int p,int n)
  {
  PlotIndexSetInteger(p,PLOT_DRAW_BEGIN,n);
  }
void BufNS(double &b[])
  {
   ArraySetAsSeries(b,false);
  }
void ArrNS(double &a[],int n)
  {
   ArraySetAsSeries(a,false);
   if(ArraySize(a)<n) ArrayResize(a,n,1000);
  }
double TrueRange(const double &h[],const double &l[],const double &c[],int i)
  {
   if(i<=0) return h[i]-l[i];
   return MathMax(h[i],c[i-1])-MathMin(l[i],c[i-1]);
  }
double SMAat(const double &a[],int i,int n)
  {
   if(n<1) n=1;
   if(i<n-1) n=i+1;
   double s=0;
   for(int k=0;k<n;k++) s+=a[i-k];
   return s/n;
  }
double StdAt(const double &a[],int i,int n)
  {
   if(n<1) n=1;
   if(i<n-1) n=i+1;
   double m=SMAat(a,i,n),s=0;
   for(int k=0;k<n;k++) s+=(a[i-k]-m)*(a[i-k]-m);
   return MathSqrt(s/n);
  }
double WMAat(const double &a[],int i,int n)
  {
   if(n<1) n=1;
   if(i<n-1) n=i+1;
   double s=0,w=0;
   for(int k=0;k<n;k++) { double wk=n-k; s+=a[i-k]*wk; w+=wk; }
   return s/w;
  }
double HighestAt(const double &a[],int i,int n)
  {
   if(i<n-1) n=i+1;
   double v=a[i];
   for(int k=1;k<n;k++) if(a[i-k]>v) v=a[i-k];
   return v;
  }
double LowestAt(const double &a[],int i,int n)
  {
   if(i<n-1) n=i+1;
   double v=a[i];
   for(int k=1;k<n;k++) if(a[i-k]<v) v=a[i-k];
   return v;
  }
double EmaNext(double prev,double x,int n,int i)
  {
   if(i<=0) return x;
   double k=2.0/(n+1.0);
   return prev+k*(x-prev);
  }
double RmaNext(double prev,double x,int n,int i)
  {
   if(i<=0) return x;
   return (prev*(n-1)+x)/n;
  }
double LinRegAt(const double &a[],int i,int n)
  {
   if(i<n-1) n=i+1;
   if(n<2) return a[i];
   double sx=0,sy=0,sxy=0,sxx=0;
   for(int k=0;k<n;k++)
     {
      double x=k,y=a[i-(n-1)+k];
      sx+=x; sy+=y; sxy+=x*y; sxx+=x*x;
     }
   double den=n*sxx-sx*sx;
   if(den==0) return a[i];
   double slope=(n*sxy-sx*sy)/den;
   double icp=(sy-slope*sx)/n;
   return icp+slope*(n-1);
  }
void ColorLine(double &up[],double &dn[],int i,double v,bool isUp)
  {
   if(isUp)
     {
      up[i]=v; dn[i]=EMPTY_VALUE;
      if(i>0 && up[i-1]==EMPTY_VALUE && dn[i-1]!=EMPTY_VALUE) up[i-1]=dn[i-1];
     }
   else
     {
      dn[i]=v; up[i]=EMPTY_VALUE;
      if(i>0 && dn[i-1]==EMPTY_VALUE && up[i-1]!=EMPTY_VALUE) dn[i-1]=up[i-1];
     }
  }
datetime g_lastAlertBuy=0,g_lastAlertSell=0;
void DoAlert(bool on,bool push,bool isBuy,string what,datetime t)
  {
   if(!on && !push) return;
   if(isBuy) { if(t==g_lastAlertBuy) return; g_lastAlertBuy=t; }
   else      { if(t==g_lastAlertSell) return; g_lastAlertSell=t; }
   string msg=MQLInfoString(MQL_PROGRAM_NAME)+" "+_Symbol+" "+TfName(_Period)+": "+what;
   if(on) Alert(msg);
   if(push) SendNotification(msg);
  }
string TfName(int tf)
  {
   switch(tf)
     {
      case PERIOD_M1: return "M1";  case PERIOD_M5: return "M5";  case PERIOD_M15: return "M15";
      case PERIOD_M30: return "M30"; case PERIOD_H1: return "H1"; case PERIOD_H4: return "H4";
      case PERIOD_D1: return "D1";  case PERIOD_W1: return "W1";  case PERIOD_MN1: return "MN1";
     }
   return IntegerToString(tf);
  }

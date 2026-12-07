//+------------------------------------------------------------------+
//|                                               Squeeze_Momentum   |
//|                                   Copyright 2026, Deian Ivanov   |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Deian Ivanov"
#property link      "https://www.mql5.com/en/users/deianivanov"
#property version   "1.00"
#property description "Squeeze Momentum - Bollinger Bands inside Keltner Channel = squeeze (orange-red dot)."
#property description "Gray dot = squeeze released. Histogram = momentum (linear regression)."
#property indicator_separate_window
#property indicator_buffers 9
#property indicator_plots   7
#property indicator_label1  "Up rising"
#property indicator_type1   DRAW_HISTOGRAM
#property indicator_color1  clrLime
#property indicator_width1  3
#property indicator_label2  "Up falling"
#property indicator_type2   DRAW_HISTOGRAM
#property indicator_color2  clrGreen
#property indicator_width2  3
#property indicator_label3  "Down falling"
#property indicator_type3   DRAW_HISTOGRAM
#property indicator_color3  clrRed
#property indicator_width3  3
#property indicator_label4  "Down rising"
#property indicator_type4   DRAW_HISTOGRAM
#property indicator_color4  clrMaroon
#property indicator_width4  3
#property indicator_label5  "Squeeze On"
#property indicator_type5   DRAW_ARROW
#property indicator_color5  clrOrangeRed
#property indicator_width5  2
#property indicator_label6  "Squeeze Off"
#property indicator_type6   DRAW_ARROW
#property indicator_color6  clrGray
#property indicator_width6  2
#property indicator_label7  "No Squeeze"
#property indicator_type7   DRAW_ARROW
#property indicator_color7  clrDodgerBlue
#property indicator_width7  2
#property indicator_level1  0

input int    BBLength   = 20;    // Bollinger length
input double BBMult     = 2.0;   // Bollinger multiplier
input int    KCLength   = 20;    // Keltner length
input double KCMult     = 1.5;   // Keltner multiplier
input bool   UseTrueRange = true;// Use True Range for Keltner
input bool   AlertsOn   = false; // Alert when squeeze releases
input bool   PushOn     = false; // Push notifications

double H1[],H2[],H3[],H4[],SqOn[],SqOff[],SqNo[],RngB[],DeltaB[];

int OnInit()
  {
   SetIndexBuffer(0,H1,INDICATOR_DATA);
   SetIndexBuffer(1,H2,INDICATOR_DATA);
   SetIndexBuffer(2,H3,INDICATOR_DATA);
   SetIndexBuffer(3,H4,INDICATOR_DATA);
   SetIndexBuffer(4,SqOn,INDICATOR_DATA);
   SetIndexBuffer(5,SqOff,INDICATOR_DATA);
   SetIndexBuffer(6,SqNo,INDICATOR_DATA);
   SetIndexBuffer(7,RngB,INDICATOR_CALCULATIONS);
   SetIndexBuffer(8,DeltaB,INDICATOR_CALCULATIONS);
   int b=MathMax(BBLength,KCLength);
   for(int p=0;p<7;p++) { IxEmpty(p); IxBegin(p,b*2); }
   IxArrow(4,159); IxArrow(5,159); IxArrow(6,159);
   IndicatorSetString(INDICATOR_SHORTNAME,"Squeeze Momentum");
   IndicatorSetInteger(INDICATOR_DIGITS,_Digits);
   return(INIT_SUCCEEDED);
  }

int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
                const double &open[],const double &high[],const double &low[],const double &close[],
                const long &tick_volume[],const long &volume[],const int &spread[])
  {
   ArraySetAsSeries(time,false); ArraySetAsSeries(open,false); ArraySetAsSeries(high,false);
   ArraySetAsSeries(low,false); ArraySetAsSeries(close,false); ArraySetAsSeries(tick_volume,false);
   BufNS(H1); BufNS(H2); BufNS(H3); BufNS(H4); BufNS(SqOn); BufNS(SqOff); BufNS(SqNo); BufNS(RngB); BufNS(DeltaB);
   int b=MathMax(BBLength,KCLength);
   if(rates_total<b*2+2) return(0);
   int start=(prev_calculated>1)?prev_calculated-1:0;
   for(int i=start;i<rates_total;i++)
     {
      RngB[i]=UseTrueRange?TrueRange(high,low,close,i):(high[i]-low[i]);
      double hh=HighestAt(high,i,KCLength),ll=LowestAt(low,i,KCLength);
      double smaK=SMAat(close,i,KCLength);
      DeltaB[i]=close[i]-((hh+ll)/2.0+smaK)/2.0;
      H1[i]=EMPTY_VALUE; H2[i]=EMPTY_VALUE; H3[i]=EMPTY_VALUE; H4[i]=EMPTY_VALUE;
      SqOn[i]=EMPTY_VALUE; SqOff[i]=EMPTY_VALUE; SqNo[i]=EMPTY_VALUE;
      if(i<b*2) continue;
      double basis=SMAat(close,i,BBLength);
      double dev=BBMult*StdAt(close,i,BBLength);
      double upBB=basis+dev,loBB=basis-dev;
      double rma=SMAat(RngB,i,KCLength);
      double upKC=smaK+rma*KCMult,loKC=smaK-rma*KCMult;
      bool sqzOn =(loBB>loKC && upBB<upKC);
      bool sqzOff=(loBB<loKC && upBB>upKC);
      double val=LinRegAt(DeltaB,i,KCLength);
      double valPrev=LinRegAt(DeltaB,i-1,KCLength);
      if(val>0) { if(val>valPrev) H1[i]=val; else H2[i]=val; }
      else      { if(val<valPrev) H3[i]=val; else H4[i]=val; }
      if(sqzOn) SqOn[i]=0; else if(sqzOff) SqOff[i]=0; else SqNo[i]=0;
      if(prev_calculated>0 && i==rates_total-2 && sqzOff && SqOn[i-1]!=EMPTY_VALUE)
         DoAlert(AlertsOn,PushOn,val>0,val>0?"Squeeze released UP":"Squeeze released DOWN",time[i]);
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

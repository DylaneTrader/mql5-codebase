//+------------------------------------------------------------------+
//|                                           Heiken_Ashi_Smoothed   |
//|                                   Copyright 2026, Deian Ivanov   |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Deian Ivanov"
#property link      "https://www.mql5.com/en/users/deianivanov"
#property version   "1.00"
#property description "Heiken Ashi Smoothed - double smoothed Heiken Ashi candles drawn over price, with arrows on color change."
#property indicator_chart_window
#property indicator_buffers 7
#property indicator_plots   3
#property indicator_label1  "HA Open;HA High;HA Low;HA Close"
#property indicator_type1   DRAW_COLOR_CANDLES
#property indicator_color1  clrDodgerBlue,clrOrangeRed
#property indicator_label2  "Turn Up"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  clrDodgerBlue
#property indicator_width2  2
#property indicator_label3  "Turn Down"
#property indicator_type3   DRAW_ARROW
#property indicator_color3  clrOrangeRed
#property indicator_width3  2

input int  Smooth1    = 6;     // First smoothing (EMA)
input int  Smooth2    = 2;     // Second smoothing (EMA)
input bool ShowArrows = true;  // Arrows on color change
input bool AlertsOn   = false; // Popup alerts
input bool PushOn     = false; // Push notifications

double OB[],HB[],LB[],CB[],ClrB[],UpA[],DnA[];
double sO[],sH[],sL[],sC[],hO[],hC[],fO[],fH[],fL[],fC[];

int OnInit()
  {
   SetIndexBuffer(0,OB,INDICATOR_DATA);
   SetIndexBuffer(1,HB,INDICATOR_DATA);
   SetIndexBuffer(2,LB,INDICATOR_DATA);
   SetIndexBuffer(3,CB,INDICATOR_DATA);
   SetIndexBuffer(4,ClrB,INDICATOR_COLOR_INDEX);
   SetIndexBuffer(5,UpA,INDICATOR_DATA);
   SetIndexBuffer(6,DnA,INDICATOR_DATA);
   PlotIndexSetDouble(0,PLOT_EMPTY_VALUE,EMPTY_VALUE);
   IxEmpty(1); IxEmpty(2);
   IxArrow(1,233); IxArrow(2,234);
   IndicatorSetString(INDICATOR_SHORTNAME,"Heiken Ashi Smoothed ("+IntegerToString(Smooth1)+","+IntegerToString(Smooth2)+")");
   return(INIT_SUCCEEDED);
  }

int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
                const double &open[],const double &high[],const double &low[],const double &close[],
                const long &tick_volume[],const long &volume[],const int &spread[])
  {
   ArraySetAsSeries(time,false); ArraySetAsSeries(open,false); ArraySetAsSeries(high,false);
   ArraySetAsSeries(low,false); ArraySetAsSeries(close,false); ArraySetAsSeries(tick_volume,false);
   BufNS(OB); BufNS(HB); BufNS(LB); BufNS(CB); BufNS(ClrB);
   BufNS(UpA); BufNS(DnA);
   if(rates_total<Smooth1+Smooth2+3) return(0);
   int n=rates_total;
   ArrNS(sO,n); ArrNS(sH,n); ArrNS(sL,n); ArrNS(sC,n); ArrNS(hO,n); ArrNS(hC,n);
   ArrNS(fO,n); ArrNS(fH,n); ArrNS(fL,n); ArrNS(fC,n);
   int start=(prev_calculated>1)?prev_calculated-1:0;
   for(int i=start;i<rates_total;i++)
     {
      sO[i]=EmaNext(i>0?sO[i-1]:0,open[i],Smooth1,i);
      sH[i]=EmaNext(i>0?sH[i-1]:0,high[i],Smooth1,i);
      sL[i]=EmaNext(i>0?sL[i-1]:0,low[i],Smooth1,i);
      sC[i]=EmaNext(i>0?sC[i-1]:0,close[i],Smooth1,i);
      hC[i]=(sO[i]+sH[i]+sL[i]+sC[i])/4.0;
      hO[i]=(i>0)?(hO[i-1]+hC[i-1])/2.0:(sO[i]+sC[i])/2.0;
      double hH=MathMax(sH[i],MathMax(hO[i],hC[i]));
      double hL=MathMin(sL[i],MathMin(hO[i],hC[i]));
      fO[i]=EmaNext(i>0?fO[i-1]:0,hO[i],Smooth2,i);
      fC[i]=EmaNext(i>0?fC[i-1]:0,hC[i],Smooth2,i);
      fH[i]=EmaNext(i>0?fH[i-1]:0,hH,Smooth2,i);
      fL[i]=EmaNext(i>0?fL[i-1]:0,hL,Smooth2,i);
      bool bull=(fC[i]>=fO[i]);
      UpA[i]=EMPTY_VALUE; DnA[i]=EMPTY_VALUE;
      OB[i]=fO[i]; HB[i]=fH[i]; LB[i]=fL[i]; CB[i]=fC[i]; ClrB[i]=bull?0:1;
      if(i<Smooth1+Smooth2+2) continue;
      bool bullPrev=(fC[i-1]>=fO[i-1]);
      bool buy=(bull && !bullPrev), sell=(!bull && bullPrev);
      double off=(fH[i]-fL[i])*0.6;
      if(ShowArrows && buy)  UpA[i]=fL[i]-off;
      if(ShowArrows && sell) DnA[i]=fH[i]+off;
      if(prev_calculated>0 && i==rates_total-2)
        {
         if(buy)  DoAlert(AlertsOn,PushOn,true,"HA Smoothed turned UP",time[i]);
         if(sell) DoAlert(AlertsOn,PushOn,false,"HA Smoothed turned DOWN",time[i]);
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

//+------------------------------------------------------------------+
//|                                              HalfTrend_Signals   |
//|                                   Copyright 2026, Deian Ivanov   |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Deian Ivanov"
#property link      "https://www.mql5.com/en/users/deianivanov"
#property version   "1.00"
#property description "HalfTrend - trend line that only flips after a confirmed swing, with arrows and alerts."
#property indicator_chart_window
#property indicator_buffers 12
#property indicator_plots   4
#property indicator_label1  "HalfTrend Up"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrDodgerBlue
#property indicator_width1  2
#property indicator_label2  "HalfTrend Down"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrCrimson
#property indicator_width2  2
#property indicator_label3  "Buy"
#property indicator_type3   DRAW_ARROW
#property indicator_color3  clrDodgerBlue
#property indicator_width3  2
#property indicator_label4  "Sell"
#property indicator_type4   DRAW_ARROW
#property indicator_color4  clrCrimson
#property indicator_width4  2

input int    Amplitude = 2;     // Amplitude
input bool   AlertsOn  = true;  // Popup alerts
input bool   PushOn    = false; // Push notifications

double UpL[],DnL[],BuyB[],SellB[],TrB[],AtrB[],TrendB[],NextB[],MaxLowB[],MinHighB[],UpB[],DownB[];

int OnInit()
  {
   SetIndexBuffer(0,UpL,INDICATOR_DATA);
   SetIndexBuffer(1,DnL,INDICATOR_DATA);
   SetIndexBuffer(2,BuyB,INDICATOR_DATA);
   SetIndexBuffer(3,SellB,INDICATOR_DATA);
   SetIndexBuffer(4,TrB,INDICATOR_CALCULATIONS);
   SetIndexBuffer(5,AtrB,INDICATOR_CALCULATIONS);
   SetIndexBuffer(6,TrendB,INDICATOR_CALCULATIONS);
   SetIndexBuffer(7,NextB,INDICATOR_CALCULATIONS);
   SetIndexBuffer(8,MaxLowB,INDICATOR_CALCULATIONS);
   SetIndexBuffer(9,MinHighB,INDICATOR_CALCULATIONS);
   SetIndexBuffer(10,UpB,INDICATOR_CALCULATIONS);
   SetIndexBuffer(11,DownB,INDICATOR_CALCULATIONS);
   for(int p=0;p<4;p++) { IxEmpty(p); IxBegin(p,Amplitude+2); }
   IxArrow(2,233);
   IxArrow(3,234);
   IndicatorSetString(INDICATOR_SHORTNAME,"HalfTrend ("+IntegerToString(Amplitude)+")");
   return(INIT_SUCCEEDED);
  }

int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
                const double &open[],const double &high[],const double &low[],const double &close[],
                const long &tick_volume[],const long &volume[],const int &spread[])
  {
   ArraySetAsSeries(time,false); ArraySetAsSeries(open,false); ArraySetAsSeries(high,false);
   ArraySetAsSeries(low,false); ArraySetAsSeries(close,false); ArraySetAsSeries(tick_volume,false);
   BufNS(UpL); BufNS(DnL); BufNS(BuyB); BufNS(SellB); BufNS(TrB); BufNS(AtrB); BufNS(TrendB);
   BufNS(NextB); BufNS(MaxLowB); BufNS(MinHighB); BufNS(UpB); BufNS(DownB);
   if(rates_total<Amplitude+3) return(0);
   int start=(prev_calculated>1)?prev_calculated-1:0;
   for(int i=start;i<rates_total;i++)
     {
      TrB[i]=TrueRange(high,low,close,i);
      AtrB[i]=RmaNext(i>0?AtrB[i-1]:0,TrB[i],100,i);
      UpL[i]=EMPTY_VALUE; DnL[i]=EMPTY_VALUE; BuyB[i]=EMPTY_VALUE; SellB[i]=EMPTY_VALUE;
      if(i==0)
        {
         TrendB[i]=0; NextB[i]=0; MaxLowB[i]=low[i]; MinHighB[i]=high[i]; UpB[i]=low[i]; DownB[i]=0;
         continue;
        }
      double atr2=AtrB[i]/2.0;
      double highPrice=HighestAt(high,i,Amplitude);
      double lowPrice =LowestAt(low,i,Amplitude);
      double highma=SMAat(high,i,Amplitude);
      double lowma =SMAat(low,i,Amplitude);
      double trend=TrendB[i-1],next=NextB[i-1],maxLow=MaxLowB[i-1],minHigh=MinHighB[i-1];
      if(next==1)
        {
         maxLow=MathMax(lowPrice,maxLow);
         if(highma<maxLow && close[i]<low[i-1]) { trend=1; next=0; minHigh=highPrice; }
        }
      else
        {
         minHigh=MathMin(highPrice,minHigh);
         if(lowma>minHigh && close[i]>high[i-1]) { trend=0; next=1; maxLow=lowPrice; }
        }
      double up=UpB[i-1],down=DownB[i-1];
      if(trend==0)
        {
         if(TrendB[i-1]!=0) up=(DownB[i-1]==0)?maxLow:DownB[i-1];
         else up=(UpB[i-1]==0)?maxLow:MathMax(maxLow,UpB[i-1]);
         down=0;
        }
      else
        {
         if(TrendB[i-1]!=1) down=(UpB[i-1]==0)?minHigh:UpB[i-1];
         else down=(DownB[i-1]==0)?minHigh:MathMin(minHigh,DownB[i-1]);
         up=0;
        }
      TrendB[i]=trend; NextB[i]=next; MaxLowB[i]=maxLow; MinHighB[i]=minHigh; UpB[i]=up; DownB[i]=down;
      if(i<=Amplitude+1) continue;
      double ht=(trend==0)?up:down;
      ColorLine(UpL,DnL,i,ht,trend==0);
      bool buy =(trend==0 && TrendB[i-1]==1);
      bool sell=(trend==1 && TrendB[i-1]==0);
      if(buy)  BuyB[i]=up-atr2;
      if(sell) SellB[i]=down+atr2;
      if(prev_calculated>0 && i==rates_total-2)
        {
         if(buy)  DoAlert(AlertsOn,PushOn,true,"HalfTrend BUY",time[i]);
         if(sell) DoAlert(AlertsOn,PushOn,false,"HalfTrend SELL",time[i]);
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

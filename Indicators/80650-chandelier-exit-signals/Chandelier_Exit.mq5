//+------------------------------------------------------------------+
//|                                                Chandelier_Exit   |
//|                                   Copyright 2026, Deian Ivanov   |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Deian Ivanov"
#property link      "https://www.mql5.com/en/users/deianivanov"
#property version   "1.00"
#property description "Chandelier Exit - ATR based trailing stops for long and short, with direction-change arrows."
#property indicator_chart_window
#property indicator_buffers 9
#property indicator_plots   4
#property indicator_label1  "Long Stop"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrLimeGreen
#property indicator_width1  2
#property indicator_label2  "Short Stop"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrRed
#property indicator_width2  2
#property indicator_label3  "Buy"
#property indicator_type3   DRAW_ARROW
#property indicator_color3  clrLime
#property indicator_width3  2
#property indicator_label4  "Sell"
#property indicator_type4   DRAW_ARROW
#property indicator_color4  clrRed
#property indicator_width4  2

input int    AtrPeriod  = 22;    // ATR period
input double Multiplier = 3.0;   // ATR multiplier
input bool   UseClose   = true;  // Use close price for extremums
input bool   AlertsOn   = true;  // Popup alerts
input bool   PushOn     = false; // Push notifications

double LsL[],SsL[],BuyB[],SellB[],TrB[],AtrB[],LsB[],SsB[],DirB[];

int OnInit()
  {
   SetIndexBuffer(0,LsL,INDICATOR_DATA);
   SetIndexBuffer(1,SsL,INDICATOR_DATA);
   SetIndexBuffer(2,BuyB,INDICATOR_DATA);
   SetIndexBuffer(3,SellB,INDICATOR_DATA);
   SetIndexBuffer(4,TrB,INDICATOR_CALCULATIONS);
   SetIndexBuffer(5,AtrB,INDICATOR_CALCULATIONS);
   SetIndexBuffer(6,LsB,INDICATOR_CALCULATIONS);
   SetIndexBuffer(7,SsB,INDICATOR_CALCULATIONS);
   SetIndexBuffer(8,DirB,INDICATOR_CALCULATIONS);
   for(int p=0;p<4;p++) { IxEmpty(p); IxBegin(p,AtrPeriod+1); }
   IxArrow(2,233);
   IxArrow(3,234);
   IndicatorSetString(INDICATOR_SHORTNAME,"Chandelier Exit ("+IntegerToString(AtrPeriod)+","+DoubleToString(Multiplier,1)+")");
   return(INIT_SUCCEEDED);
  }

int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
                const double &open[],const double &high[],const double &low[],const double &close[],
                const long &tick_volume[],const long &volume[],const int &spread[])
  {
   ArraySetAsSeries(time,false); ArraySetAsSeries(open,false); ArraySetAsSeries(high,false);
   ArraySetAsSeries(low,false); ArraySetAsSeries(close,false); ArraySetAsSeries(tick_volume,false);
   BufNS(LsL); BufNS(SsL); BufNS(BuyB); BufNS(SellB); BufNS(TrB); BufNS(AtrB); BufNS(LsB); BufNS(SsB); BufNS(DirB);
   if(rates_total<AtrPeriod+2) return(0);
   int start=(prev_calculated>1)?prev_calculated-1:0;
   for(int i=start;i<rates_total;i++)
     {
      TrB[i]=TrueRange(high,low,close,i);
      AtrB[i]=RmaNext(i>0?AtrB[i-1]:0,TrB[i],AtrPeriod,i);
      double atr=Multiplier*AtrB[i];
      double hh=UseClose?HighestAt(close,i,AtrPeriod):HighestAt(high,i,AtrPeriod);
      double ll=UseClose?LowestAt(close,i,AtrPeriod):LowestAt(low,i,AtrPeriod);
      double ls=hh-atr,ss=ll+atr;
      LsL[i]=EMPTY_VALUE; SsL[i]=EMPTY_VALUE; BuyB[i]=EMPTY_VALUE; SellB[i]=EMPTY_VALUE;
      if(i==0) { LsB[i]=ls; SsB[i]=ss; DirB[i]=1; continue; }
      if(close[i-1]>LsB[i-1]) ls=MathMax(ls,LsB[i-1]);
      if(close[i-1]<SsB[i-1]) ss=MathMin(ss,SsB[i-1]);
      double dir=DirB[i-1];
      if(close[i]>SsB[i-1]) dir=1;
      else if(close[i]<LsB[i-1]) dir=-1;
      LsB[i]=ls; SsB[i]=ss; DirB[i]=dir;
      if(i<=AtrPeriod) continue;
      if(dir>0) LsL[i]=ls; else SsL[i]=ss;
      bool buy =(dir>0 && DirB[i-1]<0);
      bool sell=(dir<0 && DirB[i-1]>0);
      if(buy)  BuyB[i]=ls-AtrB[i]*0.3;
      if(sell) SellB[i]=ss+AtrB[i]*0.3;
      if(prev_calculated>0 && i==rates_total-2)
        {
         if(buy)  DoAlert(AlertsOn,PushOn,true,"Chandelier Exit BUY",time[i]);
         if(sell) DoAlert(AlertsOn,PushOn,false,"Chandelier Exit SELL",time[i]);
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

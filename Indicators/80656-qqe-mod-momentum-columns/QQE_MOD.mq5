//+------------------------------------------------------------------+
//|                                                        QQE_MOD   |
//|                                   Copyright 2026, Deian Ivanov   |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Deian Ivanov"
#property link      "https://www.mql5.com/en/users/deianivanov"
#property version   "1.00"
#property description "QQE MOD - two QQE lines combined with a Bollinger filter."
#property description "Blue columns = strong bullish, red = strong bearish, gray = no clear direction."
#property indicator_separate_window
#property indicator_buffers 6
#property indicator_plots   6
#property indicator_label1  "Bullish"
#property indicator_type1   DRAW_HISTOGRAM
#property indicator_color1  clrDeepSkyBlue
#property indicator_width1  3
#property indicator_label2  "Bearish"
#property indicator_type2   DRAW_HISTOGRAM
#property indicator_color2  clrRed
#property indicator_width2  3
#property indicator_label3  "Neutral"
#property indicator_type3   DRAW_HISTOGRAM
#property indicator_color3  clrDimGray
#property indicator_width3  3
#property indicator_label4  "QQE Line"
#property indicator_type4   DRAW_LINE
#property indicator_color4  clrWhite
#property indicator_width4  2
#property indicator_label5  "Buy"
#property indicator_type5   DRAW_ARROW
#property indicator_color5  clrDeepSkyBlue
#property indicator_width5  2
#property indicator_label6  "Sell"
#property indicator_type6   DRAW_ARROW
#property indicator_color6  clrRed
#property indicator_width6  2
#property indicator_level1  0

input int    RsiPeriod1  = 6;     // QQE1: RSI period
input int    Smoothing1  = 5;     // QQE1: RSI smoothing
input double QqeFactor1  = 3.0;   // QQE1: fast QQE factor
input int    RsiPeriod2  = 6;     // QQE2: RSI period
input int    Smoothing2  = 5;     // QQE2: RSI smoothing
input double QqeFactor2  = 1.61;  // QQE2: fast QQE factor
input double Threshold2  = 3.0;   // QQE2: threshold
input int    BBLength    = 50;    // Bollinger length
input double BBMult      = 0.35;  // Bollinger multiplier
input bool   ShowArrows  = true;  // Arrows when color turns blue/red
input bool   AlertsOn    = true;  // Popup alerts
input bool   PushOn      = false; // Push notifications

double BullB[],BearB[],NeutB[],LineB[],BuyB[],SellB[];

class CQqe
  {
public:
   int      P,SF;
   double   Q;
   double   gain[],loss[],rsi[],rsima[],atr[],maatr[],dar[],lb[],sb[],tl[],trd[];
   void     Init(int p,int sf,double q) { P=p; SF=sf; Q=q; }
   void     Size(int n)
     {
      ArrNS(gain,n); ArrNS(loss,n); ArrNS(rsi,n); ArrNS(rsima,n); ArrNS(atr,n); ArrNS(maatr,n);
      ArrNS(dar,n); ArrNS(lb,n); ArrNS(sb,n); ArrNS(tl,n); ArrNS(trd,n);
     }
   void     Calc(const double &src[],int i)
     {
      int wp=P*2-1;
      double ch=(i>0)?src[i]-src[i-1]:0;
      gain[i]=RmaNext(i>0?gain[i-1]:0,MathMax(ch,0),P,i);
      loss[i]=RmaNext(i>0?loss[i-1]:0,MathMax(-ch,0),P,i);
      rsi[i]=(loss[i]==0)?((gain[i]==0)?50:100):100.0-100.0/(1.0+gain[i]/loss[i]);
      rsima[i]=EmaNext(i>0?rsima[i-1]:0,rsi[i],SF,i);
      atr[i]=(i>0)?MathAbs(rsima[i-1]-rsima[i]):0;
      maatr[i]=EmaNext(i>0?maatr[i-1]:0,atr[i],wp,i);
      dar[i]=EmaNext(i>0?dar[i-1]:0,maatr[i],wp,i)*1.0;
      double d=dar[i]*Q;
      double r=rsima[i];
      double nsb=r+d,nlb=r-d;
      if(i==0) { lb[i]=nlb; sb[i]=nsb; trd[i]=1; tl[i]=nlb; return; }
      double r1=rsima[i-1];
      lb[i]=(r1>lb[i-1] && r>lb[i-1])?MathMax(lb[i-1],nlb):nlb;
      sb[i]=(r1<sb[i-1] && r<sb[i-1])?MathMin(sb[i-1],nsb):nsb;
      bool crossUp=(r>sb[i-1] && r1<=((i>1)?sb[i-2]:sb[i-1]));
      bool crossDn=(lb[i-1]>r && ((i>1)?lb[i-2]:lb[i-1])<=r1);
      trd[i]=crossUp?1:(crossDn?-1:trd[i-1]);
      tl[i]=(trd[i]==1)?lb[i]:sb[i];
     }
  };

CQqe q1,q2;
double tlm[];

int OnInit()
  {
   SetIndexBuffer(0,BullB,INDICATOR_DATA);
   SetIndexBuffer(1,BearB,INDICATOR_DATA);
   SetIndexBuffer(2,NeutB,INDICATOR_DATA);
   SetIndexBuffer(3,LineB,INDICATOR_DATA);
   SetIndexBuffer(4,BuyB,INDICATOR_DATA);
   SetIndexBuffer(5,SellB,INDICATOR_DATA);
   for(int p=0;p<6;p++) { IxEmpty(p); IxBegin(p,BBLength+RsiPeriod1*4); }
   IxArrow(4,233); IxArrow(5,234);
   q1.Init(RsiPeriod1,Smoothing1,QqeFactor1);
   q2.Init(RsiPeriod2,Smoothing2,QqeFactor2);
   IndicatorSetString(INDICATOR_SHORTNAME,"QQE MOD");
   IndicatorSetInteger(INDICATOR_DIGITS,2);
   return(INIT_SUCCEEDED);
  }

int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
                const double &open[],const double &high[],const double &low[],const double &close[],
                const long &tick_volume[],const long &volume[],const int &spread[])
  {
   ArraySetAsSeries(time,false); ArraySetAsSeries(open,false); ArraySetAsSeries(high,false);
   ArraySetAsSeries(low,false); ArraySetAsSeries(close,false); ArraySetAsSeries(tick_volume,false);
   BufNS(BullB); BufNS(BearB); BufNS(NeutB); BufNS(LineB); BufNS(BuyB); BufNS(SellB);
   int first=BBLength+RsiPeriod1*4;
   if(rates_total<first+5) return(0);
   q1.Size(rates_total); q2.Size(rates_total); ArrNS(tlm,rates_total);
   int start=(prev_calculated>1)?prev_calculated-1:0;
   for(int i=start;i<rates_total;i++)
     {
      q1.Calc(close,i);
      q2.Calc(close,i);
      tlm[i]=q1.tl[i]-50.0;
      BullB[i]=EMPTY_VALUE; BearB[i]=EMPTY_VALUE; NeutB[i]=EMPTY_VALUE; LineB[i]=EMPTY_VALUE;
      BuyB[i]=EMPTY_VALUE; SellB[i]=EMPTY_VALUE;
      if(i<first) continue;
      double basis=SMAat(tlm,i,BBLength);
      double dev=BBMult*StdAt(tlm,i,BBLength);
      double upper=basis+dev,lower=basis-dev;
      double h2=q2.rsima[i]-50.0;
      double h1=q1.rsima[i]-50.0;
      bool green=(h2>Threshold2 && h1>upper);
      bool red  =(h2<-Threshold2 && h1<lower);
      if(green) BullB[i]=h2; else if(red) BearB[i]=h2; else NeutB[i]=h2;
      LineB[i]=q2.tl[i]-50.0;
      if(!ShowArrows) continue;
      bool buy =(green && BullB[i-1]==EMPTY_VALUE);
      bool sell=(red && BearB[i-1]==EMPTY_VALUE);
      if(buy)  BuyB[i]=MathMin(h2,0)-8;
      if(sell) SellB[i]=MathMax(h2,0)+8;
      if(prev_calculated>0 && i==rates_total-2)
        {
         if(buy)  DoAlert(AlertsOn,PushOn,true,"QQE MOD turned BULLISH",time[i]);
         if(sell) DoAlert(AlertsOn,PushOn,false,"QQE MOD turned BEARISH",time[i]);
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

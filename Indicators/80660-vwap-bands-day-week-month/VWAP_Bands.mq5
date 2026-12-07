//+------------------------------------------------------------------+
//|                                                     VWAP_Bands   |
//|                                   Copyright 2026, Deian Ivanov   |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Deian Ivanov"
#property link      "https://www.mql5.com/en/users/deianivanov"
#property version   "1.00"
#property description "VWAP (Volume Weighted Average Price) anchored to Day, Week or Month, with two standard deviation bands."
#property description "Uses tick volume. Works on intraday charts."
#property indicator_chart_window
#property indicator_buffers 5
#property indicator_plots   5
#property indicator_label1  "VWAP"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrGold
#property indicator_width1  2
#property indicator_label2  "Upper 1"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrMediumSeaGreen
#property indicator_style2  STYLE_DOT
#property indicator_label3  "Lower 1"
#property indicator_type3   DRAW_LINE
#property indicator_color3  clrMediumSeaGreen
#property indicator_style3  STYLE_DOT
#property indicator_label4  "Upper 2"
#property indicator_type4   DRAW_LINE
#property indicator_color4  clrTomato
#property indicator_style4  STYLE_DOT
#property indicator_label5  "Lower 2"
#property indicator_type5   DRAW_LINE
#property indicator_color5  clrTomato
#property indicator_style5  STYLE_DOT

enum ENUM_VWAP_ANCHOR { ANCHOR_DAY=0, ANCHOR_WEEK=1, ANCHOR_MONTH=2 };

input ENUM_VWAP_ANCHOR Anchor   = ANCHOR_DAY; // Anchor period
input double           Band1    = 1.0;        // Band 1 multiplier (0 = off)
input double           Band2    = 2.0;        // Band 2 multiplier (0 = off)
input bool             UseRealVolume = false; // Use real volume if available

double VwB[],U1[],L1[],U2[],L2[];
double sV[],sPV[],sPV2[];

long PeriodKey(datetime t)
  {
   long days=(long)(t/86400);
   if(Anchor==ANCHOR_DAY)  return days;
   if(Anchor==ANCHOR_WEEK) return (days+3)/7;
   MqlDateTime dt; TimeToStruct(t,dt);
   return (long)dt.year*12+dt.mon;
  }

int OnInit()
  {
   SetIndexBuffer(0,VwB,INDICATOR_DATA);
   SetIndexBuffer(1,U1,INDICATOR_DATA);
   SetIndexBuffer(2,L1,INDICATOR_DATA);
   SetIndexBuffer(3,U2,INDICATOR_DATA);
   SetIndexBuffer(4,L2,INDICATOR_DATA);
   for(int p=0;p<5;p++) IxEmpty(p);
   IndicatorSetString(INDICATOR_SHORTNAME,"VWAP Bands");
   return(INIT_SUCCEEDED);
  }

int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
                const double &open[],const double &high[],const double &low[],const double &close[],
                const long &tick_volume[],const long &volume[],const int &spread[])
  {
   ArraySetAsSeries(time,false); ArraySetAsSeries(open,false); ArraySetAsSeries(high,false);
   ArraySetAsSeries(low,false); ArraySetAsSeries(close,false); ArraySetAsSeries(tick_volume,false);
   ArraySetAsSeries(volume,false);
   BufNS(VwB); BufNS(U1); BufNS(L1); BufNS(U2); BufNS(L2);
   if(rates_total<2) return(0);
   ArrNS(sV,rates_total); ArrNS(sPV,rates_total); ArrNS(sPV2,rates_total);
   int start=(prev_calculated>1)?prev_calculated-1:0;
   for(int i=start;i<rates_total;i++)
     {
      double tp=(high[i]+low[i]+close[i])/3.0;
      double v=(double)((UseRealVolume && volume[i]>0)?volume[i]:tick_volume[i]);
      if(v<=0) v=1;
      bool reset=(i==0 || PeriodKey(time[i])!=PeriodKey(time[i-1]));
      if(reset) { sV[i]=v; sPV[i]=v*tp; sPV2[i]=v*tp*tp; }
      else      { sV[i]=sV[i-1]+v; sPV[i]=sPV[i-1]+v*tp; sPV2[i]=sPV2[i-1]+v*tp*tp; }
      double vw=sPV[i]/sV[i];
      double var=sPV2[i]/sV[i]-vw*vw;
      double sd=(var>0)?MathSqrt(var):0;
      VwB[i]=vw;
      U1[i]=(Band1>0)?vw+Band1*sd:EMPTY_VALUE;
      L1[i]=(Band1>0)?vw-Band1*sd:EMPTY_VALUE;
      U2[i]=(Band2>0)?vw+Band2*sd:EMPTY_VALUE;
      L2[i]=(Band2>0)?vw-Band2*sd:EMPTY_VALUE;
      if(reset && i>0)
        {
         // break the line between periods
         VwB[i-1]=EMPTY_VALUE; U1[i-1]=EMPTY_VALUE; L1[i-1]=EMPTY_VALUE; U2[i-1]=EMPTY_VALUE; L2[i-1]=EMPTY_VALUE;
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

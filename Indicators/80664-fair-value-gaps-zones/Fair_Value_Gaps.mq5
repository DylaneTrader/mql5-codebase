//+------------------------------------------------------------------+
//|                                                Fair_Value_Gaps   |
//|                                   Copyright 2026, Deian Ivanov   |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Deian Ivanov"
#property link      "https://www.mql5.com/en/users/deianivanov"
#property version   "1.00"
#property description "Fair Value Gaps (FVG / imbalance) - 3-candle gaps drawn as zones that extend until price fills them."
#property description "Filled gaps are removed or shown faded. Alert when a new gap forms."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input int    LookbackBars  = 500;               // Bars to analyse
input double MinGapPoints  = 0;                 // Minimum gap size in points (0 = any)
input double MinGapAtr     = 0.1;               // Minimum gap size as ATR(14) fraction
input bool   ShowFilled    = false;             // Keep filled gaps (faded)
input int    MaxActive     = 20;                // Max unfilled gaps per side
input color  BullColor     = C'20,90,60';       // Bullish FVG color
input color  BearColor     = C'110,30,40';      // Bearish FVG color
input color  FilledColor   = C'50,50,50';       // Filled FVG color
input bool   AlertsOn      = false;             // Alert on new FVG
input bool   PushOn        = false;             // Push notifications

string PFX="FVG_";
datetime g_lastBar=0;

int OnInit()
  {
   IndicatorSetString(INDICATOR_SHORTNAME,"Fair Value Gaps");
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0,PFX);
  }

int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
                const double &open[],const double &high[],const double &low[],const double &close[],
                const long &tick_volume[],const long &volume[],const int &spread[])
  {
   ArraySetAsSeries(time,false); ArraySetAsSeries(open,false); ArraySetAsSeries(high,false);
   ArraySetAsSeries(low,false); ArraySetAsSeries(close,false); ArraySetAsSeries(tick_volume,false);
   if(rates_total<20) return(0);
   if(time[rates_total-1]==g_lastBar && prev_calculated>0) return(rates_total);
   g_lastBar=time[rates_total-1];
   ObjectsDeleteAll(0,PFX);
   int last=rates_total-2;
   int from=MathMax(16,rates_total-LookbackBars);
   datetime tEnd=time[rates_total-1]+PeriodSeconds(_Period)*5;
   int bullAct=0,bearAct=0;
   // newest first so MaxActive keeps the most recent gaps
   for(int i=last;i>=from;i--)
     {
      double atr=0;
      for(int k=0;k<14;k++) atr+=TrueRange(high,low,close,i-k);
      atr/=14.0;
      double minSize=MathMax(MinGapPoints*_Point,MinGapAtr*atr);
      // bullish: low of candle i above high of candle i-2
      if(low[i]>high[i-2] && low[i]-high[i-2]>=minSize)
        {
         double top=low[i],bot=high[i-2];
         int filledAt=-1;
         for(int m=i+1;m<=rates_total-1;m++) if(low[m]<=bot) { filledAt=m; break; }
         string id=PFX+"b"+IntegerToString(i);
         if(filledAt<0 && bullAct<MaxActive) { ObjRect(id,time[i-1],top,tEnd,bot,BullColor,true); bullAct++; }
         else if(filledAt>=0 && ShowFilled) ObjRect(id,time[i-1],top,time[filledAt],bot,FilledColor,true);
         if(i==last && prev_calculated>0) DoAlert(AlertsOn,PushOn,true,"new Bullish FVG",time[i]);
        }
      // bearish: high of candle i below low of candle i-2
      if(high[i]<low[i-2] && low[i-2]-high[i]>=minSize)
        {
         double top=low[i-2],bot=high[i];
         int filledAt=-1;
         for(int m=i+1;m<=rates_total-1;m++) if(high[m]>=top) { filledAt=m; break; }
         string id=PFX+"s"+IntegerToString(i);
         if(filledAt<0 && bearAct<MaxActive) { ObjRect(id,time[i-1],top,tEnd,bot,BearColor,true); bearAct++; }
         else if(filledAt>=0 && ShowFilled) ObjRect(id,time[i-1],top,time[filledAt],bot,FilledColor,true);
         if(i==last && prev_calculated>0) DoAlert(AlertsOn,PushOn,false,"new Bearish FVG",time[i]);
        }
     }
   ChartRedraw();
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

//+------------------------------------------------------------------+
//| Object helpers                                                   |
//+------------------------------------------------------------------+
void ObjSeg(string name,datetime t1,datetime t2,double p1,double p2,color clr,int style,int width)
  {
   if(ObjectFind(0,name)<0) ObjectCreate(0,name,OBJ_TREND,0,t1,p1,t2,p2);
   ObjectMove(0,name,0,t1,p1);
   ObjectMove(0,name,1,t2,p2);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,name,OBJPROP_STYLE,style);
   ObjectSetInteger(0,name,OBJPROP_WIDTH,width);
  ObjectSetInteger(0,name,OBJPROP_RAY_RIGHT,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_BACK,true);
  }
void ObjText(string name,datetime t,double p,string txt,color clr,int size,int anchor)
  {
   if(ObjectFind(0,name)<0) ObjectCreate(0,name,OBJ_TEXT,0,t,p);
   ObjectMove(0,name,0,t,p);
   ObjectSetString(0,name,OBJPROP_TEXT,txt);
   ObjectSetString(0,name,OBJPROP_FONT,"Arial");
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,size);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,anchor);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
  }
void ObjRect(string name,datetime t1,double p1,datetime t2,double p2,color clr,bool fill)
  {
   if(ObjectFind(0,name)<0) ObjectCreate(0,name,OBJ_RECTANGLE,0,t1,p1,t2,p2);
   ObjectMove(0,name,0,t1,p1);
   ObjectMove(0,name,1,t2,p2);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,name,OBJPROP_BACK,fill);
  ObjectSetInteger(0,name,OBJPROP_FILL,fill);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
  }

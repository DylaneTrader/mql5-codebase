//+------------------------------------------------------------------+
//|                                                   Order_Blocks   |
//|                                   Copyright 2026, Deian Ivanov   |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Deian Ivanov"
#property link      "https://www.mql5.com/en/users/deianivanov"
#property version   "1.00"
#property description "Order Blocks - when price breaks a swing high/low, the last opposite candle before the move is marked as an order block zone."
#property description "Zones extend right until price closes through them (then they are removed or faded)."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input int   SwingLength  = 10;             // Swing length (bars left/right)
input int   LookbackBars = 1500;           // Bars to analyse
input int   MaxActive    = 5;              // Max active blocks per side
input bool  ShowBroken   = false;          // Keep broken blocks (faded)
input bool  UseWicks     = true;           // Zone uses full candle (wicks) instead of body
input color BullColor    = C'20,70,110';   // Bullish OB color
input color BearColor    = C'110,60,20';   // Bearish OB color
input color BrokenColor  = C'50,50,50';    // Broken OB color
input bool  AlertsOn     = false;          // Alert when price enters an active block
input bool  PushOn       = false;          // Push notifications

string PFX="OBK_";
datetime g_lastBar=0;

struct OBZone { double top; double bot; int bar; int brokenAt; bool bull; };
OBZone g_z[];

int OnInit()
  {
   IndicatorSetString(INDICATOR_SHORTNAME,"Order Blocks");
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0,PFX);
  }

bool PivH(const double &h[],int j,int L,int total)
  {
   if(j-L<0 || j+L>=total) return false;
   for(int k=1;k<=L;k++) { if(h[j-k]>=h[j]) return false; if(h[j+k]>h[j]) return false; }
   return true;
  }
bool PivL(const double &l[],int j,int L,int total)
  {
   if(j-L<0 || j+L>=total) return false;
   for(int k=1;k<=L;k++) { if(l[j-k]<=l[j]) return false; if(l[j+k]<l[j]) return false; }
   return true;
  }

void AddZone(double top,double bot,int bar,bool bull)
  {
   int n=ArraySize(g_z);
   ArrayResize(g_z,n+1);
   g_z[n].top=top; g_z[n].bot=bot; g_z[n].bar=bar; g_z[n].brokenAt=-1; g_z[n].bull=bull;
  }

int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
                const double &open[],const double &high[],const double &low[],const double &close[],
                const long &tick_volume[],const long &volume[],const int &spread[])
  {
   ArraySetAsSeries(time,false); ArraySetAsSeries(open,false); ArraySetAsSeries(high,false);
   ArraySetAsSeries(low,false); ArraySetAsSeries(close,false); ArraySetAsSeries(tick_volume,false);
   int L=SwingLength;
   if(rates_total<L*2+5) return(0);
   int last=rates_total-2;
   // alert when the live price touches an active block (checked every tick)
   if(prev_calculated>0 && (AlertsOn || PushOn))
     {
      double c=close[rates_total-1];
      for(int z=0;z<ArraySize(g_z);z++)
        {
         if(g_z[z].brokenAt>=0) continue;
         if(c<=g_z[z].top && c>=g_z[z].bot)
           {
            if(ObjectFind(0,PFX+IntegerToString(g_z[z].bar)+(g_z[z].bull?"b":"s"))<0) continue;
            DoAlert(AlertsOn,PushOn,g_z[z].bull,"price inside "+(g_z[z].bull?"Bullish":"Bearish")+" Order Block",time[rates_total-1]);
           }
        }
     }
   if(time[rates_total-1]==g_lastBar && prev_calculated>0) return(rates_total);
   g_lastBar=time[rates_total-1];
   ObjectsDeleteAll(0,PFX);
   ArrayResize(g_z,0);
   int from=MathMax(L,rates_total-LookbackBars);
   double lastH=0,lastL=0; int lastHi=-1,lastLi=-1; bool hBroken=true,lBroken=true;
   for(int i=from;i<=last;i++)
     {
      int j=i-L;
      if(j>=0 && PivH(high,j,L,i+1)) { lastH=high[j]; lastHi=j; hBroken=false; }
      if(j>=0 && PivL(low,j,L,i+1))  { lastL=low[j];  lastLi=j; lBroken=false; }
      if(!hBroken && lastHi>=0 && close[i]>lastH)
        {
         hBroken=true;
         // bullish OB: lowest bearish candle between the swing high and the break
         int best=-1; double bl=DBL_MAX;
         for(int k=i-1;k>lastHi && k>=0;k--)
            if(close[k]<open[k] && low[k]<bl) { bl=low[k]; best=k; }
         if(best<0) for(int k=i-1;k>lastHi && k>=0;k--) if(low[k]<bl) { bl=low[k]; best=k; }
         if(best>=0)
           {
            double top=UseWicks?high[best]:MathMax(open[best],close[best]);
            double bot=UseWicks?low[best]:MathMin(open[best],close[best]);
            AddZone(top,bot,best,true);
           }
        }
      if(!lBroken && lastLi>=0 && close[i]<lastL)
        {
         lBroken=true;
         int best=-1; double bh=0;
         for(int k=i-1;k>lastLi && k>=0;k--)
            if(close[k]>open[k] && high[k]>bh) { bh=high[k]; best=k; }
         if(best<0) for(int k=i-1;k>lastLi && k>=0;k--) if(high[k]>bh) { bh=high[k]; best=k; }
         if(best>=0)
           {
            double top=UseWicks?high[best]:MathMax(open[best],close[best]);
            double bot=UseWicks?low[best]:MathMin(open[best],close[best]);
            AddZone(top,bot,best,false);
           }
        }
     }
   // find where each block was broken (close through it)
   for(int z=0;z<ArraySize(g_z);z++)
     {
      for(int m=g_z[z].bar+1;m<=last;m++)
        {
         if(g_z[z].bull && close[m]<g_z[z].bot) { g_z[z].brokenAt=m; break; }
         if(!g_z[z].bull && close[m]>g_z[z].top) { g_z[z].brokenAt=m; break; }
        }
     }
   datetime tEnd=time[rates_total-1]+PeriodSeconds(_Period)*5;
   int bullAct=0,bearAct=0;
   for(int z=ArraySize(g_z)-1;z>=0;z--)
     {
      string id=PFX+IntegerToString(g_z[z].bar)+(g_z[z].bull?"b":"s");
      if(g_z[z].brokenAt<0)
        {
         if(g_z[z].bull) { if(bullAct>=MaxActive) continue; bullAct++; }
         else            { if(bearAct>=MaxActive) continue; bearAct++; }
         ObjRect(id,time[g_z[z].bar],g_z[z].top,tEnd,g_z[z].bot,g_z[z].bull?BullColor:BearColor,true);
        }
      else if(ShowBroken)
         ObjRect(id,time[g_z[z].bar],g_z[z].top,time[g_z[z].brokenAt],g_z[z].bot,BrokenColor,true);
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

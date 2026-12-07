//+------------------------------------------------------------------+
//|                                              Previous_High_Low   |
//|                                   Copyright 2026, Deian Ivanov   |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Deian Ivanov"
#property link      "https://www.mql5.com/en/users/deianivanov"
#property version   "1.00"
#property description "Previous Day / Week / Month High, Low and Close levels (PDH, PDL, PWH, PWL, PMH, PML) with labels and break alerts."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input bool   ShowDay      = true;           // Show previous day
input bool   ShowWeek     = true;           // Show previous week
input bool   ShowMonth    = false;          // Show previous month
input bool   ShowClose    = false;          // Show previous close
input int    DaysBack     = 5;              // Days of history to draw
input color  ColorDay     = clrDeepSkyBlue; // Day color
input color  ColorWeek    = clrGold;        // Week color
input color  ColorMonth   = clrMagenta;     // Month color
input int    LineWidth    = 1;              // Line width
input int    FontSize     = 8;              // Label font size
input bool   AlertsOn     = false;          // Alert when price breaks a level
input bool   PushOn       = false;          // Push notifications

string PFX="PHL_";
datetime g_lastBar=0;
double g_lv[6];
string g_nm[6];
bool   g_done[6];
datetime g_lvTime=0;

int OnInit()
  {
   IndicatorSetString(INDICATOR_SHORTNAME,"Previous High Low");
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0,PFX);
  }

void DrawTf(ENUM_TIMEFRAMES tf,string tag,int count,color clr,int lvIndex)
  {
   for(int k=0;k<count;k++)
     {
      datetime t1=iTime(_Symbol,tf,k);
      if(t1==0) continue;
      datetime t2=(k==0)?TimeCurrent()+PeriodSeconds(_Period)*10:iTime(_Symbol,tf,k-1);
      double H=iHigh(_Symbol,tf,k+1),L=iLow(_Symbol,tf,k+1),C=iClose(_Symbol,tf,k+1);
      if(H==0) continue;
      string id=PFX+tag+IntegerToString(k);
      ObjSeg(id+"H",t1,t2,H,H,clr,STYLE_SOLID,LineWidth);
      ObjSeg(id+"L",t1,t2,L,L,clr,STYLE_SOLID,LineWidth);
      if(ShowClose) ObjSeg(id+"C",t1,t2,C,C,clr,STYLE_DOT,1);
      if(k==0)
        {
         ObjText(id+"Ht",t2,H,"P"+tag+"H "+DoubleToString(H,_Digits),clr,FontSize,ANCHOR_RIGHT_LOWER);
         ObjText(id+"Lt",t2,L,"P"+tag+"L "+DoubleToString(L,_Digits),clr,FontSize,ANCHOR_RIGHT_UPPER);
         if(ShowClose) ObjText(id+"Ct",t2,C,"P"+tag+"C",clr,FontSize,ANCHOR_RIGHT_LOWER);
         g_lv[lvIndex]=H;   g_nm[lvIndex]="P"+tag+"H";
         g_lv[lvIndex+1]=L; g_nm[lvIndex+1]="P"+tag+"L";
        }
     }
  }

int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
                const double &open[],const double &high[],const double &low[],const double &close[],
                const long &tick_volume[],const long &volume[],const int &spread[])
  {
   ArraySetAsSeries(time,false); ArraySetAsSeries(open,false); ArraySetAsSeries(high,false);
   ArraySetAsSeries(low,false); ArraySetAsSeries(close,false); ArraySetAsSeries(tick_volume,false);
   if(rates_total<2) return(0);
   if(time[rates_total-1]!=g_lastBar || prev_calculated==0)
     {
      if(iTime(_Symbol,PERIOD_D1,1)==0 || (ShowWeek && iTime(_Symbol,PERIOD_W1,1)==0)) return(rates_total); // history not ready yet
      g_lastBar=time[rates_total-1];
      ObjectsDeleteAll(0,PFX);
      ArrayInitialize(g_lv,0);
      if(ShowDay && _Period<PERIOD_D1)   DrawTf(PERIOD_D1,"D",DaysBack,ColorDay,0);
      if(ShowWeek && _Period<PERIOD_W1)  DrawTf(PERIOD_W1,"W",MathMax(1,DaysBack/5),ColorWeek,2);
      if(ShowMonth && _Period<PERIOD_MN1)DrawTf(PERIOD_MN1,"M",1,ColorMonth,4);
      datetime d=iTime(_Symbol,PERIOD_D1,0);
      if(d!=g_lvTime) { g_lvTime=d; for(int z=0;z<6;z++) g_done[z]=false; }
      ChartRedraw();
     }
   if(prev_calculated>0 && (AlertsOn || PushOn))
     {
      double c=close[rates_total-1],c1=close[rates_total-2];
      for(int k=0;k<6;k++)
        {
         if(g_lv[k]==0 || g_done[k]) continue;
         bool up=(k%2==0);
         if((up && c>g_lv[k] && c1<=g_lv[k]) || (!up && c<g_lv[k] && c1>=g_lv[k]))
           {
            g_done[k]=true;
            DoAlert(AlertsOn,PushOn,up,"price broke "+g_nm[k]+" "+DoubleToString(g_lv[k],_Digits),time[rates_total-1]+k);
           }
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

//+------------------------------------------------------------------+
//|                                     Market_Structure_BOS_CHoCH   |
//|                                   Copyright 2026, Deian Ivanov   |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Deian Ivanov"
#property link      "https://www.mql5.com/en/users/deianivanov"
#property version   "1.00"
#property description "Market Structure - marks swing highs/lows (HH, HL, LH, LL) and draws BOS (break of structure)"
#property description "and CHoCH (change of character) when a candle closes beyond the last swing. Alerts on new breaks."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input int   SwingLength  = 5;               // Swing length (bars left/right)
input int   LookbackBars = 1500;            // Bars to analyse
input bool  ShowSwings   = true;            // Show HH/HL/LH/LL labels
input bool  ShowBOS      = true;            // Show BOS
input bool  ShowCHoCH    = true;            // Show CHoCH
input color BullColor    = clrLimeGreen;    // Bullish color
input color BearColor    = clrTomato;       // Bearish color
input int   FontSize     = 8;               // Font size
input bool  AlertsOn     = true;            // Popup alerts
input bool  PushOn       = false;           // Push notifications

string PFX="MSB_";
datetime g_lastBar=0;
datetime g_lastBreak=0;

int OnInit()
  {
   IndicatorSetString(INDICATOR_SHORTNAME,"Market Structure BOS/CHoCH");
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0,PFX);
  }

bool IsPivotHigh(const double &h[],int j,int L,int total)
  {
   if(j-L<0 || j+L>=total) return false;
   for(int k=1;k<=L;k++) { if(h[j-k]>=h[j]) return false; if(h[j+k]>h[j]) return false; }
   return true;
  }
bool IsPivotLow(const double &l[],int j,int L,int total)
  {
   if(j-L<0 || j+L>=total) return false;
   for(int k=1;k<=L;k++) { if(l[j-k]<=l[j]) return false; if(l[j+k]<l[j]) return false; }
   return true;
  }

int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
                const double &open[],const double &high[],const double &low[],const double &close[],
                const long &tick_volume[],const long &volume[],const int &spread[])
  {
   ArraySetAsSeries(time,false); ArraySetAsSeries(open,false); ArraySetAsSeries(high,false);
   ArraySetAsSeries(low,false); ArraySetAsSeries(close,false); ArraySetAsSeries(tick_volume,false);
   if(rates_total<SwingLength*2+5) return(0);
   if(time[rates_total-1]==g_lastBar && prev_calculated>0) return(rates_total);
   g_lastBar=time[rates_total-1];
   ObjectsDeleteAll(0,PFX);
   int L=SwingLength;
   int from=MathMax(L,rates_total-LookbackBars);
   int last=rates_total-2;            // last closed bar
   double lastH=0,lastL=0,prevH=0,prevL=0;
   int lastHi=-1,lastLi=-1;
   bool hBroken=true,lBroken=true;
   int trend=0;
   int newestBreakBar=-1; bool newestBull=false; string newestTxt="";
   for(int i=from;i<=last;i++)
     {
      int j=i-L;                      // pivot candidate confirmed at bar i
      if(j>=0 && IsPivotHigh(high,j,L,i+1))
        {
         prevH=lastH; lastH=high[j]; lastHi=j; hBroken=false;
         if(ShowSwings)
           {
            string t=(prevH==0)?"H":((lastH>prevH)?"HH":"LH");
            ObjText(PFX+"sh"+IntegerToString(j),time[j],high[j],t,BearColor,FontSize,ANCHOR_LOWER);
           }
        }
      if(j>=0 && IsPivotLow(low,j,L,i+1))
        {
         prevL=lastL; lastL=low[j]; lastLi=j; lBroken=false;
         if(ShowSwings)
           {
            string t=(prevL==0)?"L":((lastL<prevL)?"LL":"HL");
            ObjText(PFX+"sl"+IntegerToString(j),time[j],low[j],t,BullColor,FontSize,ANCHOR_UPPER);
           }
        }
      if(!hBroken && lastHi>=0 && close[i]>lastH)
        {
         hBroken=true;
         bool choch=(trend==-1);
         trend=1;
         if((choch && ShowCHoCH) || (!choch && ShowBOS))
           {
            string txt=choch?"CHoCH":"BOS";
            string id=PFX+"bu"+IntegerToString(i);
            ObjSeg(id,time[lastHi],time[i],lastH,lastH,BullColor,choch?STYLE_SOLID:STYLE_DASH,1);
            datetime mid=time[(lastHi+i)/2];
            ObjText(id+"t",mid,lastH,txt,BullColor,FontSize,ANCHOR_LOWER);
            newestBreakBar=i; newestBull=true; newestTxt=txt;
           }
        }
      if(!lBroken && lastLi>=0 && close[i]<lastL)
        {
         lBroken=true;
         bool choch=(trend==1);
         trend=-1;
         if((choch && ShowCHoCH) || (!choch && ShowBOS))
           {
            string txt=choch?"CHoCH":"BOS";
            string id=PFX+"bd"+IntegerToString(i);
            ObjSeg(id,time[lastLi],time[i],lastL,lastL,BearColor,choch?STYLE_SOLID:STYLE_DASH,1);
            datetime mid=time[(lastLi+i)/2];
            ObjText(id+"t",mid,lastL,txt,BearColor,FontSize,ANCHOR_UPPER);
            newestBreakBar=i; newestBull=false; newestTxt=txt;
           }
        }
     }
   if(prev_calculated>0 && newestBreakBar==last && time[last]!=g_lastBreak)
     {
      g_lastBreak=time[last];
      DoAlert(AlertsOn,PushOn,newestBull,(newestBull?"Bullish ":"Bearish ")+newestTxt,time[last]);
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

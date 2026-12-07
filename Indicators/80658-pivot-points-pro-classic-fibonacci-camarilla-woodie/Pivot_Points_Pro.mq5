//+------------------------------------------------------------------+
//|                                               Pivot_Points_Pro   |
//|                                   Copyright 2026, Deian Ivanov   |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Deian Ivanov"
#property link      "https://www.mql5.com/en/users/deianivanov"
#property version   "1.00"
#property description "Pivot Points - Classic, Fibonacci, Camarilla or Woodie levels for Daily, Weekly or Monthly periods, with price labels."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

enum ENUM_PIVOT_TYPE { PIVOT_CLASSIC=0, PIVOT_FIBONACCI=1, PIVOT_CAMARILLA=2, PIVOT_WOODIE=3 };
enum ENUM_PIVOT_TF   { PTF_DAY=0, PTF_WEEK=1, PTF_MONTH=2 };

input ENUM_PIVOT_TYPE PivotType   = PIVOT_CLASSIC; // Pivot type
input ENUM_PIVOT_TF   PivotPeriod = PTF_DAY;       // Pivot period
input int             PeriodsBack = 5;             // How many periods to draw
input bool            ShowLabels  = true;          // Show labels
input bool            ShowPrices  = true;          // Show prices in labels
input color           ColorP      = clrGold;       // Pivot color
input color           ColorR      = clrTomato;     // Resistance color
input color           ColorS      = clrMediumSeaGreen; // Support color
input int             LineWidth   = 1;             // Line width
input ENUM_LINE_STYLE LineStyle   = STYLE_SOLID;   // Line style
input int             FontSize    = 8;             // Label font size

string PFX="PPP_";
datetime g_lastBar=0;

ENUM_TIMEFRAMES PTf()
  {
   if(PivotPeriod==PTF_WEEK)  return PERIOD_W1;
   if(PivotPeriod==PTF_MONTH) return PERIOD_MN1;
   return PERIOD_D1;
  }

int OnInit()
  {
   IndicatorSetString(INDICATOR_SHORTNAME,"Pivot Points Pro");
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0,PFX);
  }

void DrawLevel(string id,datetime t1,datetime t2,double price,string txt,color clr)
  {
   string n=PFX+id;
   ObjSeg(n,t1,t2,price,price,clr,LineStyle,LineWidth);
   if(ShowLabels)
     {
      string s=txt;
      if(ShowPrices) s=s+" "+DoubleToString(price,_Digits);
      ObjText(n+"_t",t2,price,s,clr,FontSize,ANCHOR_RIGHT_LOWER);
     }
  }

bool DrawAll()
  {
   ENUM_TIMEFRAMES tf=PTf();
   int bars=iBars(_Symbol,tf);
   if(bars<PeriodsBack+2 || iTime(_Symbol,tf,0)==0) return false;
   for(int k=0;k<PeriodsBack;k++)
     {
      datetime t1=iTime(_Symbol,tf,k);
      datetime t2=(k==0)?t1+PeriodSeconds(tf):iTime(_Symbol,tf,k-1);
      if(k==0 && tf==PERIOD_MN1) t2=t1+31*86400;
      double H=iHigh(_Symbol,tf,k+1),L=iLow(_Symbol,tf,k+1),C=iClose(_Symbol,tf,k+1),O=iOpen(_Symbol,tf,k);
      if(H==0 || L==0 || C==0) continue;
      double R=H-L,P=(H+L+C)/3.0;
      double r1,r2,r3,s1,s2,s3,r4=0,s4=0;
      if(PivotType==PIVOT_FIBONACCI)
        { r1=P+0.382*R; r2=P+0.618*R; r3=P+R; s1=P-0.382*R; s2=P-0.618*R; s3=P-R; }
      else if(PivotType==PIVOT_CAMARILLA)
        {
         r1=C+R*1.1/12.0; r2=C+R*1.1/6.0; r3=C+R*1.1/4.0; r4=C+R*1.1/2.0;
         s1=C-R*1.1/12.0; s2=C-R*1.1/6.0; s3=C-R*1.1/4.0; s4=C-R*1.1/2.0;
        }
      else if(PivotType==PIVOT_WOODIE)
        {
         P=(H+L+2.0*O)/4.0;
         r1=2*P-L; s1=2*P-H; r2=P+R; s2=P-R; r3=H+2*(P-L); s3=L-2*(H-P);
        }
      else
        { r1=2*P-L; s1=2*P-H; r2=P+R; s2=P-R; r3=H+2*(P-L); s3=L-2*(H-P); }
      string k_=IntegerToString(k)+"_";
      if(PivotType!=PIVOT_CAMARILLA) DrawLevel(k_+"P",t1,t2,P,"P",ColorP);
      DrawLevel(k_+"R1",t1,t2,r1,"R1",ColorR);
      DrawLevel(k_+"R2",t1,t2,r2,"R2",ColorR);
      DrawLevel(k_+"R3",t1,t2,r3,"R3",ColorR);
      DrawLevel(k_+"S1",t1,t2,s1,"S1",ColorS);
      DrawLevel(k_+"S2",t1,t2,s2,"S2",ColorS);
      DrawLevel(k_+"S3",t1,t2,s3,"S3",ColorS);
      if(PivotType==PIVOT_CAMARILLA)
        {
         DrawLevel(k_+"R4",t1,t2,r4,"R4",ColorR);
         DrawLevel(k_+"S4",t1,t2,s4,"S4",ColorS);
        }
     }
   return true;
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
      ObjectsDeleteAll(0,PFX);
      if(DrawAll()) g_lastBar=time[rates_total-1];
      ChartRedraw();
     }
   return(rates_total);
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

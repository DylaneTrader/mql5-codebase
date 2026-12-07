//+------------------------------------------------------------------+
//|                                               Trading_Sessions   |
//|                                   Copyright 2026, Deian Ivanov   |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Deian Ivanov"
#property link      "https://www.mql5.com/en/users/deianivanov"
#property version   "1.00"
#property description "Trading Sessions - boxes for the Asian, London and New York sessions with high/low and range in points."
#property description "Session times are in broker (server) time - set them for your broker. Use on M1-H1 charts."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input int    DaysBack     = 10;            // Days to draw
input bool   ShowAsia     = true;          // Show Asian session
input string AsiaStart    = "02:00";       // Asia start (server time)
input string AsiaEnd      = "10:00";       // Asia end (server time)
input color  AsiaColor    = C'40,40,90';   // Asia color
input bool   ShowLondon   = true;          // Show London session
input string LondonStart  = "10:00";       // London start (server time)
input string LondonEnd    = "18:00";       // London end (server time)
input color  LondonColor  = C'30,80,50';   // London color
input bool   ShowNewYork  = true;          // Show New York session
input string NewYorkStart = "15:00";       // New York start (server time)
input string NewYorkEnd   = "23:00";       // New York end (server time)
input color  NewYorkColor = C'90,50,30';   // New York color
input bool   FillBoxes    = true;          // Filled boxes
input bool   ShowLabels   = true;          // Show session name and range
input int    FontSize     = 8;             // Font size

string PFX="TSS_";
datetime g_lastBar=0;

int ParseHM(string s)
  {
   string parts[];
   if(StringSplit(s,':',parts)<2) return 0;
   return (int)StringToInteger(parts[0])*3600+(int)StringToInteger(parts[1])*60;
  }

int OnInit()
  {
   IndicatorSetString(INDICATOR_SHORTNAME,"Trading Sessions");
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0,PFX);
  }

void DrawSession(string name,datetime day,string sStart,string sEnd,color clr,int idx)
  {
   int a=ParseHM(sStart),b=ParseHM(sEnd);
   datetime t1=day+a;
   datetime t2=day+b;
   if(b<=a) t2+=86400;
   if(t1>TimeCurrent()) return;
   int s1=iBarShift(_Symbol,_Period,t1,false);
   int s2=iBarShift(_Symbol,_Period,(t2<TimeCurrent()?t2:TimeCurrent())-1,false);
   if(s1<0 || s2<0) return;
   double hi=0,lo=DBL_MAX;
   for(int s=s1;s>=s2;s--)
     {
      datetime bt=iTime(_Symbol,_Period,s);
      if(bt<t1 || bt>=t2) continue;
      hi=MathMax(hi,iHigh(_Symbol,_Period,s));
      lo=MathMin(lo,iLow(_Symbol,_Period,s));
     }
   if(hi==0 || lo==DBL_MAX) return;
   string id=PFX+name+IntegerToString(idx);
   ObjRect(id,t1,hi,t2,lo,clr,FillBoxes);
   if(ShowLabels)
     {
      double pts=(hi-lo)/_Point;
      ObjText(id+"_t",t1,hi,name+" "+DoubleToString(pts,0)+" pts",clrSilver,FontSize,ANCHOR_LEFT_LOWER);
     }
  }

int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
                const double &open[],const double &high[],const double &low[],const double &close[],
                const long &tick_volume[],const long &volume[],const int &spread[])
  {
   ArraySetAsSeries(time,false); ArraySetAsSeries(open,false); ArraySetAsSeries(high,false);
   ArraySetAsSeries(low,false); ArraySetAsSeries(close,false); ArraySetAsSeries(tick_volume,false);
   if(rates_total<2) return(0);
   if(_Period>PERIOD_H1) return(rates_total);
   if(time[rates_total-1]==g_lastBar && prev_calculated>0) return(rates_total);
   if(iTime(_Symbol,PERIOD_D1,0)==0) return(rates_total); // daily history not ready yet
   g_lastBar=time[rates_total-1];
   ObjectsDeleteAll(0,PFX);
   for(int k=0;k<DaysBack;k++)
     {
      datetime day=iTime(_Symbol,PERIOD_D1,k);
      if(day==0) continue;
      if(ShowAsia)    DrawSession("Asia",day,AsiaStart,AsiaEnd,AsiaColor,k);
      if(ShowLondon)  DrawSession("London",day,LondonStart,LondonEnd,LondonColor,k);
      if(ShowNewYork) DrawSession("New York",day,NewYorkStart,NewYorkEnd,NewYorkColor,k);
     }
   ChartRedraw();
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

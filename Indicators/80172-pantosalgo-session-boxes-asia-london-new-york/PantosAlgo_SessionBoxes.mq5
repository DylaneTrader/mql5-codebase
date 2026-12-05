//+------------------------------------------------------------------+
//| PantosAlgo_SessionBoxes.mq5                                      |
//| Draws Asia / London / New York session high-low boxes            |
//+------------------------------------------------------------------+
#property copyright "PantosAlgo"
#property version   "1.01"
#property indicator_chart_window
#property indicator_plots 0

input int    InpDaysBack    = 10;          // Days to draw
input string InpAsiaStart   = "00:00";     // Asia start (server time)
input string InpAsiaEnd     = "08:00";     // Asia end
input string InpLondonStart = "08:00";     // London start
input string InpLondonEnd   = "16:00";     // London end
input string InpNYStart     = "13:00";     // New York start
input string InpNYEnd       = "21:00";     // New York end
input color  InpAsiaColor   = C'40,70,120';
input color  InpLondonColor = C'30,100,70';
input color  InpNYColor     = C'120,45,55';
input bool   InpFill        = true;        // Filled boxes
input bool   InpShowLabels  = true;        // Show session names

#define PREFIX "PSB_"

int TimeToMinutes(string s)
{
   string p[]; if(StringSplit(s,':',p)!=2) return 0;
   return (int)StringToInteger(p[0])*60+(int)StringToInteger(p[1]);
}

void DrawSession(datetime day,string name,string st,string en,color clr)
{
   datetime t1=day+TimeToMinutes(st)*60;
   datetime t2=day+TimeToMinutes(en)*60;
   if(t2<=t1) t2+=86400;
   datetime now=TimeCurrent();
   if(t1>now) return;
   datetime tEnd=(t2>now)?now:t2;
   double hi[],lo[];
   if(CopyHigh(_Symbol,_Period,t1,tEnd-1,hi)<=0) return;
   if(CopyLow(_Symbol,_Period,t1,tEnd-1,lo)<=0) return;
   double h=hi[ArrayMaximum(hi)], l=lo[ArrayMinimum(lo)];
   string id=PREFIX+name+"_"+TimeToString(day,TIME_DATE);
   if(ObjectFind(0,id)<0) ObjectCreate(0,id,OBJ_RECTANGLE,0,t1,h,t2,l);
   else { ObjectMove(0,id,0,t1,h); ObjectMove(0,id,1,t2,l); }
   ObjectSetInteger(0,id,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,id,OBJPROP_FILL,InpFill);
   ObjectSetInteger(0,id,OBJPROP_BACK,true);
   ObjectSetInteger(0,id,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,id,OBJPROP_HIDDEN,true);
   if(InpShowLabels)
   {
      string lb=id+"_L";
      if(ObjectFind(0,lb)<0) ObjectCreate(0,lb,OBJ_TEXT,0,t1,h);
      else ObjectMove(0,lb,0,t1,h);
      ObjectSetString(0,lb,OBJPROP_TEXT,name);
      ObjectSetInteger(0,lb,OBJPROP_COLOR,clrSilver);
      ObjectSetInteger(0,lb,OBJPROP_FONTSIZE,8);
      ObjectSetInteger(0,lb,OBJPROP_ANCHOR,ANCHOR_LEFT_LOWER);
      ObjectSetInteger(0,lb,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,lb,OBJPROP_HIDDEN,true);
   }
}

void DrawAll()
{
   if(PeriodSeconds(_Period)>PeriodSeconds(PERIOD_H1)) return;
   datetime last=iTime(_Symbol,_Period,0); if(last==0) return;
   datetime day0=last-(last%86400);
   for(int d=0; d<InpDaysBack; d++)
   {
      datetime day=day0-d*86400;
      DrawSession(day,"Asia",InpAsiaStart,InpAsiaEnd,InpAsiaColor);
      DrawSession(day,"London",InpLondonStart,InpLondonEnd,InpLondonColor);
      DrawSession(day,"New York",InpNYStart,InpNYEnd,InpNYColor);
   }
   ChartRedraw();
}

int OnInit(){ EventSetTimer(10); return(INIT_SUCCEEDED); }
void OnDeinit(const int reason){ EventKillTimer(); ObjectsDeleteAll(0,PREFIX); }
void OnTimer(){ DrawAll(); }

int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
                const double &open[],const double &high[],const double &low[],const double &close[],
                const long &tick_volume[],const long &volume[],const int &spread[])
{
   if(prev_calculated==0 || rates_total!=prev_calculated) DrawAll();
   return(rates_total);
}

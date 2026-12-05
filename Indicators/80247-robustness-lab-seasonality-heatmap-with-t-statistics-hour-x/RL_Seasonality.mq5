//+------------------------------------------------------------------+
//|                                               RL_Seasonality.mq5 |
//|      Robustness Lab - hour x weekday seasonality with statistics |
//|                                                                  |
//| For every weekday/hour cell it measures, over the lookback:      |
//|   mean return per bar, t-statistic of that mean, hit rate        |
//|   (share of rising bars) and mean range in points.               |
//| Cells with |t| above the threshold are framed. Because many      |
//| cells are tested at once, the panel also shows how many such     |
//| cells you would expect by pure chance - so you do not mistake    |
//| noise for an edge. Hover any cell for its full statistics.       |
//+------------------------------------------------------------------+
#property copyright   "Robustness Lab"
#property version     "1.00"
#property description "Hour x weekday seasonality map: mean return, t-statistic, hit rate or range."
#property description "Significant cells are framed and the panel shows how many would appear by chance."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

#include <RobustnessLab\RL_Common.mqh>

enum ENUM_RL_SEAS_METRIC
  {
   RL_SEAS_TSTAT=0, // t-statistic of the mean return
   RL_SEAS_MEAN =1, // Mean return per bar, %
   RL_SEAS_HIT  =2, // Hit rate (share of rising bars)
   RL_SEAS_RANGE=3  // Mean range, points
  };

input ENUM_TIMEFRAMES     InpTF         = PERIOD_H1;     // Bars used for the statistics (M5...H1)
input int                 InpDays       = 730;           // Lookback, calendar days
input ENUM_RL_SEAS_METRIC InpMetric     = RL_SEAS_TSTAT; // Colour by
input int                 InpShiftHours = 0;             // Shift from server time, hours
input double              InpSigT       = 2.0;           // |t| threshold for the frame
input int                 InpMinSamples = 20;            // Minimum bars per cell
input bool                InpWeekend    = false;         // Show Saturday and Sunday
input int                 InpX          = 10;            // Panel X, px
input int                 InpY          = 30;            // Panel Y, px
input int                 InpCellW      = 30;            // Cell width, px
input int                 InpCellH      = 20;            // Cell height, px
input int                 InpFontSize   = 7;             // Font size

#define PFX "RLSEAS_"

//--- cell statistics [weekday 0=Sun..6=Sat][hour 0..23]
int    g_n[7][24];
int    g_up[7][24];
double g_sum[7][24];
double g_sum2[7][24];
double g_rng[7][24];
bool   g_done=false;
int    g_lastDay=-1;

string DayName(int d)
  {
   string n[7]= {"Sun","Mon","Tue","Wed","Thu","Fri","Sat"};
   return(n[d]);
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   if(PeriodSeconds(InpTF)>PeriodSeconds(PERIOD_H1))
     {
      Print("Robustness Lab Seasonality: choose a bar size of H1 or smaller.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   IndicatorSetString(INDICATOR_SHORTNAME,"RL Seasonality");
   EventSetTimer(30);
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0,PFX);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
bool Compute()
  {
   MqlRates r[];
   datetime to=TimeCurrent();
   datetime from=to-(datetime)((long)InpDays*86400);
   int got=CopyRates(_Symbol,InpTF,from,to,r);
   if(got<50)
      return(false);                   // history still loading
   ArrayInitialize(g_n,0);
   ArrayInitialize(g_up,0);
   ArrayInitialize(g_sum,0.0);
   ArrayInitialize(g_sum2,0.0);
   ArrayInitialize(g_rng,0.0);
   for(int i=0; i<got; i++)
     {
      if(r[i].open<=0.0)
         continue;
      double ret=(r[i].close-r[i].open)/r[i].open*100.0;
      MqlDateTime t;
      TimeToStruct((datetime)((long)r[i].time+(long)InpShiftHours*3600),t);
      int d=t.day_of_week,h=t.hour;
      g_n[d][h]++;
      g_sum[d][h]+=ret;
      g_sum2[d][h]+=ret*ret;
      g_rng[d][h]+=(r[i].high-r[i].low)/_Point;
      if(r[i].close>r[i].open)
         g_up[d][h]++;
     }
   return(true);
  }

//+------------------------------------------------------------------+
void CellStats(int d,int h,double &mean,double &t,double &hit,double &rng)
  {
   int n=g_n[d][h];
   mean=0;
   t=0;
   hit=0;
   rng=0;
   if(n<=0)
      return;
   mean=g_sum[d][h]/n;
   hit=(double)g_up[d][h]/n;
   rng=g_rng[d][h]/n;
   if(n>1)
     {
      double var=(g_sum2[d][h]-n*mean*mean)/(n-1);
      if(var>0.0)
         t=mean/MathSqrt(var/n);
     }
  }

//+------------------------------------------------------------------+
void Rect(string name,int x,int y,int w,int h,color bg,color border,int width,string tip)
  {
   if(ObjectFind(0,name)<0)
     {
      ObjectCreate(0,name,OBJ_RECTANGLE_LABEL,0,0,0);
      ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,name,OBJPROP_BORDER_TYPE,BORDER_FLAT);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,name,OBJPROP_BACK,false);
     }
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,bg);
   ObjectSetInteger(0,name,OBJPROP_COLOR,border);
   ObjectSetInteger(0,name,OBJPROP_WIDTH,width);
   ObjectSetString(0,name,OBJPROP_TOOLTIP,tip);
  }

void Label(string name,int x,int y,string text,color clr,int size,ENUM_ANCHOR_POINT anchor,string tip="\n")
  {
   if(ObjectFind(0,name)<0)
     {
      ObjectCreate(0,name,OBJ_LABEL,0,0,0);
      ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
      ObjectSetString(0,name,OBJPROP_FONT,"Arial");
     }
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,anchor);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,size);
   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetString(0,name,OBJPROP_TOOLTIP,tip);
  }

//+------------------------------------------------------------------+
color RangeColor(double v,double vmax)
  {
   double t=(vmax>0.0 ? MathMin(1.0,v/vmax) : 0.0);
   return(RL_RGB((int)(40+(255-40)*t),(int)(50+(170-50)*t),(int)(70+(60-70)*t)));
  }

//+------------------------------------------------------------------+
void Render()
  {
   int days[7];
   int nd=0;
   int order[7]= {1,2,3,4,5,6,0};          // Monday first
   for(int k=0; k<7; k++)
     {
      int d=order[k];
      int tot=0;
      for(int h=0; h<24; h++)
         tot+=g_n[d][h];
      if((d==0 || d==6) && (!InpWeekend || tot==0))
         continue;
      days[nd++]=d;
     }
//--- scale for colours
   double vmax=0.0;
   for(int k=0; k<nd; k++)
      for(int h=0; h<24; h++)
        {
         if(g_n[days[k]][h]<InpMinSamples)
            continue;
         double mean,t,hit,rng;
         CellStats(days[k],h,mean,t,hit,rng);
         double v=0;
         switch(InpMetric)
           {
            case RL_SEAS_TSTAT:
               v=MathAbs(t);
               break;
            case RL_SEAS_MEAN:
               v=MathAbs(mean);
               break;
            case RL_SEAS_HIT:
               v=MathAbs(hit-0.5);
               break;
            default:
               v=rng;
               break;
           }
         vmax=MathMax(vmax,v);
        }
   if(InpMetric==RL_SEAS_TSTAT)
      vmax=MathMax(vmax,3.0);
//--- layout
   int x0=InpX+34,y0=InpY+34;
   int W=34+24*InpCellW+8,H=34+nd*InpCellH+60;
   Rect(PFX+"bg",InpX-4,InpY-4,W+8,H+8,RL_RGB(22,24,29),RL_RGB(60,66,78),1,"\n");
   string metricName[4]= {"t-statistic","mean return %","hit rate","range (pts)"};
   Label(PFX+"title",InpX,InpY,StringFormat("Seasonality %s %s | %s | %dd | server%+dh",_Symbol,
         StringSubstr(EnumToString(InpTF),7),metricName[(int)InpMetric],InpDays,InpShiftHours),
         clrWhite,InpFontSize+1,ANCHOR_LEFT_UPPER);
   for(int h=0; h<24; h++)
      Label(PFX+"h"+IntegerToString(h),x0+h*InpCellW+InpCellW/2,y0-12,IntegerToString(h),
            RL_RGB(154,163,173),InpFontSize,ANCHOR_CENTER);
   int sigCells=0,tested=0;
   for(int k=0; k<nd; k++)
     {
      int d=days[k];
      int y=y0+k*InpCellH;
      Label(PFX+"d"+IntegerToString(k),InpX,y+InpCellH/2,DayName(d),RL_RGB(154,163,173),InpFontSize,ANCHOR_LEFT);
      for(int h=0; h<24; h++)
        {
         string id=IntegerToString(k)+"_"+IntegerToString(h);
         int x=x0+h*InpCellW;
         int n=g_n[d][h];
         double mean,t,hit,rng;
         CellStats(d,h,mean,t,hit,rng);
         string tip=StringFormat("%s %02d:00 (server%+dh)\nbars: %d\nmean: %+.4f%%   t: %+.2f\nhit rate: %.1f%%   range: %.0f pts",
                                 DayName(d),h,InpShiftHours,n,mean,t,hit*100.0,rng);
         color bg=clrNONE;
         string txt="";
         bool sig=false;
         if(n<InpMinSamples)
           {
            bg=RL_RGB(36,39,46);
            tip+="\n(too few bars)";
           }
         else
           {
            tested++;
            sig=(MathAbs(t)>=InpSigT);
            if(sig)
               sigCells++;
            switch(InpMetric)
              {
               case RL_SEAS_TSTAT:
                  bg=RL_DivergingColor(t,vmax);
                  txt=DoubleToString(t,1);
                  break;
               case RL_SEAS_MEAN:
                  bg=RL_DivergingColor(mean,vmax);
                  txt=DoubleToString(mean,3);
                  break;
               case RL_SEAS_HIT:
                  bg=RL_DivergingColor(hit-0.5,vmax);
                  txt=IntegerToString((int)MathRound(hit*100.0));
                  break;
               default:
                  bg=RangeColor(rng,vmax);
                  txt=DoubleToString(rng,0);
                  break;
              }
           }
         Rect(PFX+"c"+id,x,y,InpCellW-1,InpCellH-1,bg,(sig ? clrGold : bg),(sig ? 2 : 1),tip);
         if(InpCellW>=24 && txt!="")
            Label(PFX+"t"+id,x+InpCellW/2,y+InpCellH/2,txt,RL_TextOn(bg),InpFontSize-1,ANCHOR_CENTER,tip);
         else
            ObjectDelete(0,PFX+"t"+id);
        }
     }
//--- remove rows that are no longer shown
   for(int k=nd; k<7; k++)
     {
      ObjectDelete(0,PFX+"d"+IntegerToString(k));
      for(int h=0; h<24; h++)
        {
         ObjectDelete(0,PFX+"c"+IntegerToString(k)+"_"+IntegerToString(h));
         ObjectDelete(0,PFX+"t"+IntegerToString(k)+"_"+IntegerToString(h));
        }
     }
//--- multiple-testing note
   double pTail=0.0455;                          // two-sided P(|Z|>=2)
   if(InpSigT>=2.5)
      pTail=0.0124;
   if(InpSigT>=3.0)
      pTail=0.0027;
   double expected=tested*pTail;
   int yb=y0+nd*InpCellH+8;
//--- chart labels hold at most 63 characters, so the note uses three short lines
   Label(PFX+"note1",InpX,yb,StringFormat("Gold frame: |t| >= %.1f, at least %d bars per cell.",InpSigT,InpMinSamples),
         RL_RGB(230,230,230),InpFontSize,ANCHOR_LEFT_UPPER);
   Label(PFX+"note2",InpX,yb+16,StringFormat("Framed: %d of %d cells. Expected by chance alone: %.1f",sigCells,tested,expected),
         (sigCells>2.0*expected+1.0 ? RL_RGB(95,211,141) : RL_RGB(255,122,122)),InpFontSize,ANCHOR_LEFT_UPPER);
   Label(PFX+"note3",InpX,yb+32,"Treat a single framed cell with caution.",
         RL_RGB(154,163,173),InpFontSize,ANCHOR_LEFT_UPPER);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
void Refresh(bool force)
  {
   MqlDateTime t;
   TimeToStruct(TimeCurrent(),t);
   if(!force && g_done && t.day_of_year==g_lastDay)
      return;
   if(Compute())
     {
      g_done=true;
      g_lastDay=t.day_of_year;
      Render();
     }
  }

void OnTimer()
  {
   Refresh(false);
  }

int OnCalculate(const int rates_total,const int prev_calculated,const int begin,const double &price[])
  {
   if(prev_calculated==0)
      Refresh(true);
   return(rates_total);
  }
//+------------------------------------------------------------------+

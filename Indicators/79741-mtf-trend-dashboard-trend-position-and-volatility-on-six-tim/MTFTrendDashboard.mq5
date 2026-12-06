//+------------------------------------------------------------------+
//|                                            MTFTrendDashboard.mq5 |
//|   Multi-timeframe trend and volatility dashboard (M15 -> W1)     |
//|                          https://www.mql5.com/en/users/sgupta30  |
//+------------------------------------------------------------------+
#property copyright   "Shipra Gupta (SGupta30)"
#property link        "https://www.mql5.com/en/users/sgupta30"
#property version     "1.00"
#property description "One table, six timeframes: EMA slope, price vs EMA, Donchian position,"
#property description "ATR percentile and a combined regime (UP / DOWN / RANGE)."
#property description "Completed bars only. Light: one handle pair per timeframe."
#property indicator_chart_window
#property indicator_plots 0

input int    InpEMA      = 100;           // Trend EMA period
input int    InpSlope    = 3;             // EMA slope look-back (bars)
input int    InpDonchian = 50;            // Donchian length for position %
input int    InpATRRank  = 250;           // ATR percentile look-back
input int    InpX        = 12;            // X offset
input int    InpY        = 24;            // Y offset
input ENUM_BASE_CORNER InpCorner = CORNER_RIGHT_UPPER; // Corner
input color  InpBg       = C'16,22,30';   // Background

#define PFX "MTFD_"
ENUM_TIMEFRAMES TFS[6]={PERIOD_M15,PERIOD_H1,PERIOD_H4,PERIOD_D1,PERIOD_W1,PERIOD_MN1};
string          TFN[6]={"M15","H1","H4","D1","W1","MN1"};
int hE[6],hA[6];
const int COLX[6]={0,52,122,190,260,326};
const int W=400;

//+------------------------------------------------------------------+
void Txt(const string n,const int x,const int y,const string s,const color c,const bool bold=false)
  {
   string name=PFX+n;
   if(ObjectFind(0,name)<0)
     {
      ObjectCreate(0,name,OBJ_LABEL,0,0,0);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,name,OBJPROP_ANCHOR,ANCHOR_LEFT_UPPER);
     }
   bool right=(InpCorner==CORNER_RIGHT_UPPER || InpCorner==CORNER_RIGHT_LOWER);
   ObjectSetInteger(0,name,OBJPROP_CORNER,InpCorner);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,right?InpX+W-x-6:InpX+x+6);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,InpY+y);
   if(right) ObjectSetInteger(0,name,OBJPROP_ANCHOR,ANCHOR_RIGHT_UPPER);
   ObjectSetString(0,name,OBJPROP_TEXT,s);
   ObjectSetString(0,name,OBJPROP_FONT,bold?"Arial Bold":"Consolas");
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,9);
   ObjectSetInteger(0,name,OBJPROP_COLOR,c);
  }

//+------------------------------------------------------------------+
//| Evaluate one timeframe                                           |
//+------------------------------------------------------------------+
bool Eval(const int k,int &slope,int &side,double &dpos,int &arank,int &regime)
  {
   double e[],a[],h[],l[],c[];
   if(CopyBuffer(hE[k],0,1,InpSlope+1,e)!=InpSlope+1) return(false);
   if(CopyClose(_Symbol,TFS[k],1,1,c)!=1) return(false);
   slope=(e[InpSlope]>e[0])?1:(e[InpSlope]<e[0]?-1:0);
   side =(c[0]>e[InpSlope])?1:-1;
   dpos=50.0;
   if(CopyHigh(_Symbol,TFS[k],1,InpDonchian,h)==InpDonchian && CopyLow(_Symbol,TFS[k],1,InpDonchian,l)==InpDonchian)
     {
      double hh=h[ArrayMaximum(h)],ll=l[ArrayMinimum(l)];
      if(hh>ll) dpos=(c[0]-ll)/(hh-ll)*100.0;
     }
   arank=-1;
   int n=CopyBuffer(hA[k],0,1,InpATRRank,a);
   if(n>20)
     {
      int below=0;
      for(int i=0;i<n-1;i++) if(a[i]<a[n-1]) below++;
      arank=below*100/(n-1);
     }
   regime=(slope>0 && side>0)?1:((slope<0 && side<0)?-1:0);
   return(true);
  }

//+------------------------------------------------------------------+
void Draw()
  {
   string bg=PFX+"BG";
   if(ObjectFind(0,bg)<0)
     {
      ObjectCreate(0,bg,OBJ_RECTANGLE_LABEL,0,0,0);
      ObjectSetInteger(0,bg,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,bg,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,bg,OBJPROP_BORDER_TYPE,BORDER_FLAT);
     }
   bool right=(InpCorner==CORNER_RIGHT_UPPER || InpCorner==CORNER_RIGHT_LOWER);
   ObjectSetInteger(0,bg,OBJPROP_CORNER,InpCorner);
   ObjectSetInteger(0,bg,OBJPROP_XDISTANCE,right?InpX+W:InpX);
   ObjectSetInteger(0,bg,OBJPROP_YDISTANCE,InpY-4);
   ObjectSetInteger(0,bg,OBJPROP_XSIZE,W);
   ObjectSetInteger(0,bg,OBJPROP_YSIZE,22+7*18);
   ObjectSetInteger(0,bg,OBJPROP_BGCOLOR,InpBg);
   ObjectSetInteger(0,bg,OBJPROP_COLOR,clrDimGray);

   string hd[6]={"TF","EMA slope","vs EMA","Donchian","ATR pct","REGIME"};
   for(int j=0;j<6;j++) Txt("h"+(string)j,COLX[j],0,hd[j],clrGold,true);
   for(int k=0;k<6;k++)
     {
      int y=20+k*18,sl,sd,ar,rg; double dp;
      Txt("r"+(string)k+"0",COLX[0],y,TFN[k],clrSilver,true);
      if(!Eval(k,sl,sd,dp,ar,rg))
        { Txt("r"+(string)k+"1",COLX[1],y,"loading...",clrDimGray); continue; }
      Txt("r"+(string)k+"1",COLX[1],y,sl>0?"rising":(sl<0?"falling":"flat"),sl>0?clrLime:(sl<0?clrTomato:clrSilver));
      Txt("r"+(string)k+"2",COLX[2],y,sd>0?"above":"below",sd>0?clrLime:clrTomato);
      Txt("r"+(string)k+"3",COLX[3],y,StringFormat("%3.0f%%",dp),dp>80?clrLime:(dp<20?clrTomato:clrSilver));
      Txt("r"+(string)k+"4",COLX[4],y,ar<0?"-":StringFormat("%3d%%",ar),ar>80?clrOrange:(ar>=0 && ar<20?clrDeepSkyBlue:clrSilver));
      Txt("r"+(string)k+"5",COLX[5],y,rg>0?"UP":(rg<0?"DOWN":"RANGE"),rg>0?clrLime:(rg<0?clrTomato:clrKhaki),true);
     }
   Txt("foot",COLX[0],20+6*18,StringFormat("%s  EMA%d  completed bars",_Symbol,InpEMA),clrDimGray);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpEMA<2 || InpSlope<1 || InpDonchian<5 || InpATRRank<30)
      return(INIT_PARAMETERS_INCORRECT);
   for(int k=0;k<6;k++)
     {
      hE[k]=iMA(_Symbol,TFS[k],InpEMA,0,MODE_EMA,PRICE_CLOSE);
      hA[k]=iATR(_Symbol,TFS[k],14);
      if(hE[k]==INVALID_HANDLE || hA[k]==INVALID_HANDLE) return(INIT_FAILED);
     }
   EventSetTimer(5);
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   for(int k=0;k<6;k++) { IndicatorRelease(hE[k]); IndicatorRelease(hA[k]); }
   ObjectsDeleteAll(0,PFX);
   ChartRedraw();
  }

void OnTimer() { Draw(); }

int OnCalculate(const int rates_total,const int prev_calculated,const int begin,const double &price[])
  {
   if(prev_calculated==0) Draw();
   return(rates_total);
  }
//+------------------------------------------------------------------+

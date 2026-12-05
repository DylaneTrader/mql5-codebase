//+------------------------------------------------------------------+
//|                                            GoldWeekendGapMap.mq5 |
//|                                 Copyright 2026, Pavel Polikarpov |
//|                         https://www.mql5.com/en/users/krechet233 |
//+------------------------------------------------------------------+
#property copyright "Pavel Polikarpov"
#property link      "https://www.mql5.com/en/users/krechet233"
#property version   "1.00"
#property description "Gold Weekend Gap Map: every weekend gap of the symbol on one chart,"
#property description "its size in price and in ADR, whether and how fast it was filled,"
#property description "and the fill statistics of recent weeks. Display only, it does not trade."
#property indicator_chart_window
#property indicator_plots   0
#property indicator_buffers 0

//+------------------------------------------------------------------+
input group "1. Gap detection"
input int    InpMinBreakHours  = 36;    // A gap is a pause in quotes of at least N hours
input bool   InpWeekendOnly    = true;  // Count only openings on Sunday or Monday
input int    InpAdrDays        = 14;    // ADR period, completed daily bars
input int    InpStatsWeeks     = 104;   // Statistics lookback, number of gaps
input int    InpFillDays       = 5;     // Longest fill window counted in the table, trading days

input group "2. Chart marks"
input int    InpDrawGaps       = 12;    // Gaps drawn on the chart (latest)
input bool   InpShowLabels     = true;  // Size and fill labels next to each gap
input int    InpMinZoneHours   = 24;    // Minimum drawn width of a gap zone, hours
input bool   InpShowOpenTarget = true;  // Dashed line at Friday close while a gap is open

input group "3. Alert"
input bool   InpAlertNewGap    = false; // Alert when the week opens with a large gap
input double InpAlertAdr       = 0.20;  // Alert threshold, gap size in ADR
input bool   InpAlertPush      = false; // Also send a push notification

input group "4. Panel"
input bool   InpShowPanel      = true;  // Show the information panel
input int    InpPanelX         = 12;    // Panel X offset, pixels
input int    InpPanelY         = 24;    // Panel Y offset, pixels
input int    InpFontSize       = 8;     // Font size
input string InpFontName       = "Consolas"; // Font

input group "5. Colors"
input color  InpColUp          = C'46,178,120';  // Up gap
input color  InpColDown        = C'214,86,86';   // Down gap
input color  InpColTarget      = C'224,184,74';  // Open gap target (Friday close)
input color  InpColPanelBg     = C'7,26,20';     // Panel background
input color  InpColHeaderBg    = C'11,61,46';    // Panel header
input color  InpColBorder      = C'212,175,55';  // Panel border and accent
input color  InpColText        = C'234,246,239'; // Panel text
input color  InpColDim         = C'138,168,152'; // Panel secondary text

//+------------------------------------------------------------------+
#define PFX "GWGM_"

struct GapInfo
  {
   datetime          t_prev;     // last bar before the pause
   datetime          t_open;     // first bar after the pause
   double            prev_close;
   double            open;
   double            gap;        // open - prev_close
   double            adr;        // ADR before the gap (0 if unknown)
   int               fill_bars;  // H1 bars until filled (0 = first hour), -1 = not yet
   datetime          t_fill;
   int               bars_since; // H1 bars available after the open
  };

GapInfo  g_gaps[];
datetime g_last_build = 0;
datetime g_last_alert_gap = 0;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpMinBreakHours<6 || InpAdrDays<1 || InpStatsWeeks<4 || InpFillDays<1)
     {
      Print("Gold Weekend Gap Map: check the inputs (break hours >= 6, ADR days >= 1, lookback >= 4).");
      return(INIT_PARAMETERS_INCORRECT);
     }
   IndicatorSetString(INDICATOR_SHORTNAME,"Gold Weekend Gap Map");
   EventSetTimer(5);
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0,PFX);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
void OnTimer()
  {
   Build();
  }
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
                const double &open[],const double &high[],const double &low[],const double &close[],
                const long &tick_volume[],const long &volume[],const int &spread[])
  {
   if(prev_calculated==0 || TimeCurrent()-g_last_build>=5)
      Build();
   return(rates_total);
  }
//+------------------------------------------------------------------+
double AdrBefore(const MqlRates &d1[],const int n,const datetime t)
  {
// d1[] is in time order; take InpAdrDays completed days that ended before t
   const datetime day=t-(t%86400);
   double sum=0.0;
   int cnt=0;
   for(int i=n-1;i>=0 && cnt<InpAdrDays;i--)
     {
      if(d1[i].time>=day)
         continue;
      sum+=d1[i].high-d1[i].low;
      cnt++;
     }
   return(cnt==InpAdrDays ? sum/cnt : 0.0);
  }
//+------------------------------------------------------------------+
bool Build()
  {
   g_last_build=TimeCurrent();
   const int want=MathMin((InpStatsWeeks+4)*130+InpFillDays*24+200,200000);
   MqlRates h1[];
   ArraySetAsSeries(h1,false);
   const int n=CopyRates(_Symbol,PERIOD_H1,0,want,h1);
   if(n<200)
      return(false);
   MqlRates d1[];
   ArraySetAsSeries(d1,false);
   const int nd=CopyRates(_Symbol,PERIOD_D1,0,MathMin((InpStatsWeeks+4)*7+InpAdrDays+20,20000),d1);
   if(nd<InpAdrDays+2)
      return(false);

   ArrayResize(g_gaps,0);
   const int pause=InpMinBreakHours*3600;
   for(int i=1;i<n;i++)
     {
      if(h1[i].time-h1[i-1].time<pause)
         continue;
      MqlDateTime dt;
      TimeToStruct(h1[i].time,dt);
      if(InpWeekendOnly && dt.day_of_week!=0 && dt.day_of_week!=1)
         continue;
      GapInfo g;
      g.t_prev=h1[i-1].time;
      g.t_open=h1[i].time;
      g.prev_close=h1[i-1].close;
      g.open=h1[i].open;
      g.gap=g.open-g.prev_close;
      g.adr=AdrBefore(d1,nd,g.t_open);
      g.fill_bars=-1;
      g.t_fill=0;
      g.bars_since=n-i;
      for(int k=i;k<n;k++)
        {
         const bool hit=(g.gap>=0.0) ? (h1[k].low<=g.prev_close) : (h1[k].high>=g.prev_close);
         if(hit)
           {
            g.fill_bars=k-i;
            g.t_fill=h1[k].time;
            break;
           }
        }
      const int sz=ArraySize(g_gaps);
      ArrayResize(g_gaps,sz+1);
      g_gaps[sz]=g;
     }
   Draw(h1[n-1].time,SymbolInfoDouble(_Symbol,SYMBOL_BID));
   CheckAlert();
   return(true);
  }
//+------------------------------------------------------------------+
string Fmt(const double v,const int digits)
  {
   return(DoubleToString(v,digits));
  }
//+------------------------------------------------------------------+
string Signed(const double v,const int digits)
  {
   return((v>=0.0 ? "+" : "")+DoubleToString(v,digits));
  }
//+------------------------------------------------------------------+
string FillText(const GapInfo &g)
  {
   if(g.fill_bars<0)
      return("open");
   if(g.fill_bars==0)
      return("filled in 1st hour");
   if(g.fill_bars<24)
      return("filled in "+IntegerToString(g.fill_bars+1)+"h");
   return("filled in "+DoubleToString((g.fill_bars+1)/24.0,1)+"d");
  }
//+------------------------------------------------------------------+
string ShortFill(const GapInfo &g)
  {
   if(g.fill_bars<0)
      return("OPEN");
   if(g.fill_bars<24)
      return("filled "+IntegerToString(g.fill_bars+1)+"h");
   return("filled "+DoubleToString((g.fill_bars+1)/24.0,1)+"d");
  }
//+------------------------------------------------------------------+
void SetText(const string name,const datetime t,const double p,const string txt,const color c,const ENUM_ANCHOR_POINT a)
  {
   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_TEXT,0,t,p);
   ObjectSetInteger(0,name,OBJPROP_TIME,0,t);
   ObjectSetDouble(0,name,OBJPROP_PRICE,0,p);
   ObjectSetString(0,name,OBJPROP_TEXT,txt);
   ObjectSetString(0,name,OBJPROP_FONT,InpFontName);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,InpFontSize);
   ObjectSetInteger(0,name,OBJPROP_COLOR,c);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,a);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
  }
//+------------------------------------------------------------------+
void SetRect(const string name,const datetime t1,const double p1,const datetime t2,const double p2,const color c,const bool fill)
  {
   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_RECTANGLE,0,t1,p1,t2,p2);
   ObjectSetInteger(0,name,OBJPROP_TIME,0,t1);
   ObjectSetDouble(0,name,OBJPROP_PRICE,0,p1);
   ObjectSetInteger(0,name,OBJPROP_TIME,1,t2);
   ObjectSetDouble(0,name,OBJPROP_PRICE,1,p2);
   ObjectSetInteger(0,name,OBJPROP_COLOR,c);
   ObjectSetInteger(0,name,OBJPROP_FILL,fill);
   ObjectSetInteger(0,name,OBJPROP_BACK,true);
   ObjectSetInteger(0,name,OBJPROP_WIDTH,1);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
  }
//+------------------------------------------------------------------+
void SetLine(const string name,const datetime t1,const datetime t2,const double p,const color c)
  {
   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_TREND,0,t1,p,t2,p);
   ObjectSetInteger(0,name,OBJPROP_TIME,0,t1);
   ObjectSetDouble(0,name,OBJPROP_PRICE,0,p);
   ObjectSetInteger(0,name,OBJPROP_TIME,1,t2);
   ObjectSetDouble(0,name,OBJPROP_PRICE,1,p);
   ObjectSetInteger(0,name,OBJPROP_COLOR,c);
   ObjectSetInteger(0,name,OBJPROP_STYLE,STYLE_DASH);
   ObjectSetInteger(0,name,OBJPROP_RAY_RIGHT,false);
   ObjectSetInteger(0,name,OBJPROP_BACK,true);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
  }
//+------------------------------------------------------------------+
color Mix(const color a,const color b,const double w)
  {
   const int ra=(int)(a&0xFF),ga=(int)((a>>8)&0xFF),ba=(int)((a>>16)&0xFF);
   const int rb=(int)(b&0xFF),gb=(int)((b>>8)&0xFF),bb=(int)((b>>16)&0xFF);
   const int r=(int)MathRound(ra*(1.0-w)+rb*w);
   const int g=(int)MathRound(ga*(1.0-w)+gb*w);
   const int bl=(int)MathRound(ba*(1.0-w)+bb*w);
   return((color)(r|(g<<8)|(bl<<16)));
  }
//+------------------------------------------------------------------+
void Draw(const datetime last_time,const double bid)
  {
   ObjectsDeleteAll(0,PFX+"G");
   const int total=ArraySize(g_gaps);
   const int digits=(int)SymbolInfoInteger(_Symbol,SYMBOL_DIGITS);
   const int pd=(digits>2 ? 2 : digits);
   const color bg=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
   const int first=MathMax(0,total-InpDrawGaps);
   for(int i=first;i<total;i++)
     {
      const GapInfo g=g_gaps[i];
      const color c=(g.gap>=0.0 ? InpColUp : InpColDown);
      datetime t_end=(g.fill_bars>=0 ? g.t_fill+3600 : last_time+3600);
      if(t_end<g.t_open+InpMinZoneHours*3600)
         t_end=g.t_open+InpMinZoneHours*3600;
      const string id=PFX+"G"+IntegerToString((long)g.t_open);
      SetRect(id+"_z",g.t_prev,g.prev_close,t_end,g.open,Mix(bg,c,0.55),true);
      SetRect(id+"_b",g.t_prev,g.prev_close,t_end,g.open,c,false);
      if(g.fill_bars<0 && InpShowOpenTarget)
         SetLine(id+"_t",g.t_prev,last_time+6*3600,g.prev_close,InpColTarget);
      if(InpShowLabels)
        {
         string s=Signed(g.gap,pd);
         if(g.adr>0.0)
            s+=" | "+DoubleToString(MathAbs(g.gap)/g.adr,2)+" ADR";
         s+=" | "+ShortFill(g);
         const double p=(g.gap>=0.0 ? MathMax(g.open,g.prev_close) : MathMin(g.open,g.prev_close));
         SetText(id+"_l",g.t_open,p,s,(g.fill_bars<0 ? InpColTarget : c),
                 (g.gap>=0.0 ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER));
        }
     }
   if(InpShowPanel)
      DrawPanel(bid,pd);
   else
      ObjectsDeleteAll(0,PFX+"P");
   ChartRedraw();
  }
//+------------------------------------------------------------------+
double Median(double &v[])
  {
   const int n=ArraySize(v);
   if(n==0)
      return(0.0);
   ArraySort(v);
   return(n%2==1 ? v[n/2] : 0.5*(v[n/2-1]+v[n/2]));
  }
//+------------------------------------------------------------------+
double Quantile(double &v[],const double q)
  {
   const int n=ArraySize(v);
   if(n==0)
      return(0.0);
   ArraySort(v);
   const double pos=q*(n-1);
   const int lo=(int)MathFloor(pos);
   const int hi=MathMin(lo+1,n-1);
   return(v[lo]+(v[hi]-v[lo])*(pos-lo));
  }
//+------------------------------------------------------------------+
// share of gaps filled within h bars; a gap that is still open and younger than h is not counted
string FillRate(const int from,const int to,const int h,int &eligible)
  {
   int ok=0;
   eligible=0;
   for(int i=from;i<to;i++)
     {
      const bool filled=(g_gaps[i].fill_bars>=0 && g_gaps[i].fill_bars<h);
      if(filled || g_gaps[i].bars_since>=h)
        {
         eligible++;
         if(filled)
            ok++;
        }
     }
   if(eligible==0)
      return("n/a");
   return(DoubleToString(100.0*ok/eligible,0)+"%");
  }
//+------------------------------------------------------------------+
void PanelBox(const string name,const int x,const int y,const int w,const int h,const color bg,const color bd)
  {
   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_RECTANGLE_LABEL,0,0,0);
   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,bg);
   ObjectSetInteger(0,name,OBJPROP_BORDER_TYPE,BORDER_FLAT);
   ObjectSetInteger(0,name,OBJPROP_COLOR,bd);
   ObjectSetInteger(0,name,OBJPROP_WIDTH,1);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
  }
//+------------------------------------------------------------------+
void PanelText(const string name,const int x,const int y,const string txt,const color c,const int size)
  {
   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_LABEL,0,0,0);
   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetString(0,name,OBJPROP_TEXT,txt);
   ObjectSetString(0,name,OBJPROP_FONT,InpFontName);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,size);
   ObjectSetInteger(0,name,OBJPROP_COLOR,c);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
  }
//+------------------------------------------------------------------+
void DrawPanel(const double bid,const int pd)
  {
   ObjectsDeleteAll(0,PFX+"P");
   const int total=ArraySize(g_gaps);
   const int from=MathMax(0,total-InpStatsWeeks);
   const int cnt=total-from;
   const int lh=InpFontSize+7;
   const int w=InpFontSize*36;
   const int rows=15;
   const int h=lh*rows+InpFontSize*6+18;
   const int x0=InpPanelX;
   const int y0=InpPanelY;
   const int bx=x0;
   const int by=y0;
   PanelBox(PFX+"P_bg",bx,by,w,h,InpColPanelBg,InpColBorder);
   PanelBox(PFX+"P_hd",bx,by,w,lh+8,InpColHeaderBg,InpColBorder);
   const int tx=x0+10;
   int y=y0+5;
   int k=0;
   PanelText(PFX+"P_t"+IntegerToString(k++),tx,y,"GOLD WEEKEND GAP MAP",InpColBorder,InpFontSize+1);
   y+=lh+8;
   string sub=_Symbol+"  H1 history  last "+IntegerToString(cnt)+" gaps";
   PanelText(PFX+"P_t"+IntegerToString(k++),tx,y,sub,InpColDim,InpFontSize);
   y+=lh+2;
   if(cnt==0)
     {
      PanelText(PFX+"P_t"+IntegerToString(k++),tx,y,"Not enough H1 history yet.",InpColText,InpFontSize);
      return;
     }
   const GapInfo last=g_gaps[total-1];
   const color lc=(last.gap>=0.0 ? InpColUp : InpColDown);
   PanelText(PFX+"P_t"+IntegerToString(k++),tx,y,
             "Last open  "+TimeToString(last.t_open,TIME_DATE|TIME_MINUTES),InpColText,InpFontSize);
   y+=lh;
   string ls="Gap        "+Signed(last.gap,pd);
   if(last.adr>0.0)
      ls+="   "+DoubleToString(MathAbs(last.gap)/last.adr,2)+" ADR";
   PanelText(PFX+"P_t"+IntegerToString(k++),tx,y,ls,lc,InpFontSize);
   y+=lh;
   string st;
   if(last.fill_bars>=0)
      st="Status     "+FillText(last);
   else
      st="Status     open, "+DoubleToString(MathAbs(bid-last.prev_close),pd)+" to Friday close";
   PanelText(PFX+"P_t"+IntegerToString(k++),tx,y,st,(last.fill_bars>=0 ? InpColText : InpColTarget),InpFontSize);
   y+=lh+6;

// statistics
   double absg[],inadr[];
   ArrayResize(absg,0);
   ArrayResize(inadr,0);
   int up=0,open_now=0;
   for(int i=from;i<total;i++)
     {
      const int a=ArraySize(absg);
      ArrayResize(absg,a+1);
      absg[a]=MathAbs(g_gaps[i].gap);
      if(g_gaps[i].adr>0.0)
        {
         const int b=ArraySize(inadr);
         ArrayResize(inadr,b+1);
         inadr[b]=MathAbs(g_gaps[i].gap)/g_gaps[i].adr;
        }
      if(g_gaps[i].gap>0.0)
         up++;
      if(g_gaps[i].fill_bars<0)
         open_now++;
     }
   double tmp[];
   ArrayCopy(tmp,absg);
   const double med=Median(absg);
   const double p90=Quantile(tmp,0.90);
   const double medadr=Median(inadr);
   int e1=0,e24=0,ed=0;
   const string f1=FillRate(from,total,1,e1);
   const string f24=FillRate(from,total,24,e24);
   const string fd=FillRate(from,total,InpFillDays*24,ed);

   string lines[9];
   lines[0]="Median |gap|      "+Fmt(med,pd);
   lines[1]="90th percentile   "+Fmt(p90,pd);
   lines[2]="Median in ADR     "+DoubleToString(medadr,2);
   lines[3]="Up gaps           "+DoubleToString(100.0*up/cnt,0)+"%";
   lines[4]="Filled 1st hour   "+f1;
   lines[5]="Filled <= 24 h    "+f24;
   lines[6]="Filled <= "+IntegerToString(InpFillDays)+" days  "+fd;
   lines[7]="Still open        "+IntegerToString(open_now);
   lines[8]="";
   for(int i=0;i<8;i++)
     {
      const color c=(i>=4 && i<=6 ? InpColBorder : InpColText);
      PanelText(PFX+"P_t"+IntegerToString(k++),tx,y,lines[i],c,InpFontSize);
      y+=lh;
     }

// mini bars: the latest gaps, height = size in ADR
   const int nb=MathMin(26,cnt);
   const int bw=MathMax(3,(w-20)/MathMax(nb,1)-2);
   const int base=y+InpFontSize*3+4;
   double mx=0.0;
   for(int i=total-nb;i<total;i++)
      if(g_gaps[i].adr>0.0)
         mx=MathMax(mx,MathAbs(g_gaps[i].gap)/g_gaps[i].adr);
   if(mx<=0.0)
      mx=1.0;
   const int maxh=InpFontSize*3;
   for(int j=0;j<nb;j++)
     {
      const GapInfo g=g_gaps[total-nb+j];
      const double v=(g.adr>0.0 ? MathAbs(g.gap)/g.adr : 0.0);
      const int bh=MathMax(2,(int)MathRound(maxh*v/mx));
      const int bxj=tx+j*(bw+2);
      const int x_obj=bxj;
      const int y_obj=base-bh;
      color c=(g.gap>=0.0 ? InpColUp : InpColDown);
      if(g.fill_bars<0)
         c=InpColTarget;
      PanelBox(PFX+"P_b"+IntegerToString(j),x_obj,y_obj,bw,bh,c,c);
     }
   y=base+3;
   PanelText(PFX+"P_t"+IntegerToString(k++),tx,y,
             "Latest "+IntegerToString(nb)+" gaps, height = size in ADR",InpColDim,InpFontSize-1);
   y+=lh;
   PanelText(PFX+"P_t"+IntegerToString(k++),tx,y,
             "Statistics only. Not a trade signal.",InpColDim,InpFontSize-1);
  }
//+------------------------------------------------------------------+
void CheckAlert()
  {
   if(!InpAlertNewGap)
      return;
   const int total=ArraySize(g_gaps);
   if(total==0)
      return;
   const GapInfo g=g_gaps[total-1];
   if(g.t_open==g_last_alert_gap || g.adr<=0.0)
      return;
   if(TimeCurrent()-g.t_open>6*3600)
     {
      g_last_alert_gap=g.t_open;
      return;
     }
   if(MathAbs(g.gap)/g.adr<InpAlertAdr)
     {
      g_last_alert_gap=g.t_open;
      return;
     }
   g_last_alert_gap=g.t_open;
   const string msg=_Symbol+" week opened with a gap of "+DoubleToString(g.gap,_Digits)+
                    " ("+DoubleToString(MathAbs(g.gap)/g.adr,2)+" ADR)";
   Alert(msg);
   if(InpAlertPush)
      SendNotification(msg);
  }
//+------------------------------------------------------------------+

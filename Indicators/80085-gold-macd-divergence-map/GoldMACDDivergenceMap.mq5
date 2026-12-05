//+------------------------------------------------------------------+
//| GoldMACDDivergenceMap.mq5                                        |
//| Display-only map of closed-bar MACD(12,26,9) divergences.        |
//| No orders, no DLL, no WebRequest.                                |
//+------------------------------------------------------------------+
#property copyright   "krechet233"
#property version     "1.00"
#property description "Maps regular and hidden MACD divergences on closed bars only."
#property description "A panel shows honest first-touch statistics versus ATR."
#property description "Display only: it does not place, modify or close orders."
#property indicator_chart_window
#property indicator_buffers 4
#property indicator_plots   4
#property indicator_type1  DRAW_ARROW
#property indicator_type2  DRAW_ARROW
#property indicator_type3  DRAW_ARROW
#property indicator_type4  DRAW_ARROW
#property indicator_label1 "Regular bull"
#property indicator_label2 "Regular bear"
#property indicator_label3 "Hidden bull"
#property indicator_label4 "Hidden bear"

enum ENUM_GMD_LANG { GMD_EN=0, GMD_RU=1 };
enum ENUM_GMD_THEME { GMD_LIGHT=0, GMD_DARK=1 };

input group "1. MACD and swings"
input int            InpFast      = 12;  // MACD fast EMA
input int            InpSlow      = 26;  // MACD slow EMA
input int            InpPivotL    = 5;   // Pivot confirmation, bars left/right
input int            InpMinSep    = 5;   // Minimum bars between two pivots
input int            InpMaxSep    = 60;  // Maximum bars between two pivots

input group "2. Statistics window"
input int            InpFwdBars   = 24;  // Forward bars after confirmation (H1: 24, H4: 12)
input int            InpAtrPeriod = 14;  // ATR period (Wilder)

input group "3. Display"
input bool           InpShowRegular = true;  // Show regular divergences
input bool           InpShowHidden  = true;  // Show hidden divergences
input bool           InpShowLines   = true;  // Draw lines between the two pivots
input bool           InpShowPanel   = true;  // Show the statistics panel
input ENUM_GMD_LANG  InpLanguage    = GMD_EN;
input ENUM_GMD_THEME InpTheme       = GMD_LIGHT;
input int            InpPanelX      = 16;
input int            InpPanelY      = 28;
input int            InpArrowShift  = 12; // Arrow offset, pixels

input group "4. Colours (used in Custom theme only if you retint later)"
input color          InpBull      = C'31,138,91';
input color          InpBear      = C'193,57,43';
input color          InpAccent    = C'24,58,199';

#define GMD_PRE "GMD_"
#define GMD_MAX 256

double BufRegBull[], BufRegBear[], BufHidBull[], BufHidBear[];

struct GmdEvent
  {
   datetime t_conf;
   int      typ;     // 0 reg bull, 1 reg bear, 2 hid bull, 3 hid bear
   int      i1,i2,ic;
   double   p1,p2,entry,atr;
   bool     scored;
   bool     hit1,hit2,cont1;
   int      first;   // 0 neither, 1 reversal, 2 continuation, 3 both same bar
  };

GmdEvent g_ev[];
int      g_nev=0;
int      g_atr_h=INVALID_HANDLE;

color C_BG,C_BD,C_TX,C_MU,C_AC,C_BU,C_BE;

string L(const string en,const string ru)
  {
   return(InpLanguage==GMD_RU ? ru : en);
  }

void SetTheme()
  {
   C_BU=InpBull; C_BE=InpBear; C_AC=InpAccent;
   if(InpTheme==GMD_LIGHT)
     {
      C_BG=C'238,242,250';
      C_BD=C'213,220,232';
      C_TX=C'27,36,48';
      C_MU=C'91,100,114';
     }
   else
     {
      C_BG=C'16,21,32';
      C_BD=C'40,48,64';
      C_TX=C'226,230,238';
      C_MU=C'140,148,164';
     }
  }

double EmaAt(const double &src[],const int i,const int per,const int completed)
  {
   if(i<0 || i>=completed) return(0.0);
   const double a=2.0/(per+1.0);
   // seed with SMA of first 'per' completed bars
   if(completed<per) return(src[i]);
   double s=0.0;
   for(int k=0;k<per;k++) s+=src[k];
   double e=s/per;
   for(int k=per;k<=i;k++)
      e=a*src[k]+(1.0-a)*e;
   return(e);
  }

void BuildMacd(const double &close[],const int completed,double &macd[])
  {
   ArrayResize(macd,completed);
   if(completed<=0) return;
   const double af=2.0/(InpFast+1.0);
   const double as_=2.0/(InpSlow+1.0);
   const int seed=MathMax(InpFast,InpSlow);
   if(completed<seed)
     {
      ArrayInitialize(macd,0.0);
      return;
     }
   double sf=0.0,ss=0.0;
   for(int k=0;k<InpFast;k++) sf+=close[k];
   for(int k=0;k<InpSlow;k++) ss+=close[k];
   double ef=sf/InpFast;
   double es=ss/InpSlow;
   for(int i=0;i<completed;i++)
     {
      if(i==0)
        { ef=close[0]; es=close[0]; }
      else
        {
         if(i>=InpFast-1) ef=af*close[i]+(1.0-af)*ef;
         else { /* keep running toward seed */ ef=af*close[i]+(1.0-af)*ef; }
         if(i>=InpSlow-1) es=as_*close[i]+(1.0-as_)*es;
         else es=as_*close[i]+(1.0-as_)*es;
        }
      macd[i]=(i>=seed-1 ? ef-es : 0.0);
     }
  }

bool IsPivot(const double &v[],const int i,const int L,const bool is_low,const int last)
  {
   if(i<L || i+L>last) return(false);
   if(is_low)
     {
      for(int k=i-L;k<=i+L;k++)
        {
         if(k==i) continue;
         if(v[k]<v[i]) return(false);
         if(v[k]==v[i] && k<i) return(false);
        }
      return(true);
     }
   for(int k=i-L;k<=i+L;k++)
     {
      if(k==i) continue;
      if(v[k]>v[i]) return(false);
      if(v[k]==v[i] && k<i) return(false);
     }
   return(true);
  }

void CollectPivots(const double &v[],const int last,const int L,const bool is_low,int &idx[],int &n)
  {
   n=0;
   ArrayResize(idx,64);
   for(int i=L;i<=last-L;i++)
     {
      if(!IsPivot(v,i,L,is_low,last)) continue;
      if(n>=ArraySize(idx)) ArrayResize(idx,n+64);
      idx[n++]=i;
     }
  }

int TypeCode(const bool hidden,const bool bull)
  {
   if(!hidden && bull) return(0);
   if(!hidden && !bull) return(1);
   if(hidden && bull) return(2);
   return(3);
  }

void AddEvent(const int typ,const int i1,const int i2,const int ic,
              const double p1,const double p2,const double entry,const double atr,
              const datetime tc)
  {
   if(g_nev>=ArraySize(g_ev)) ArrayResize(g_ev,g_nev+64);
   GmdEvent e;
   e.t_conf=tc; e.typ=typ; e.i1=i1; e.i2=i2; e.ic=ic;
   e.p1=p1; e.p2=p2; e.entry=entry; e.atr=atr;
   e.scored=false; e.hit1=false; e.hit2=false; e.cont1=false; e.first=0;
   g_ev[g_nev++]=e;
  }

void ScoreEvent(GmdEvent &e,const double &high[],const double &low[],const int last)
  {
   if(e.atr<=0.0) return;
   const int t0=e.ic;
   const int end=MathMin(last,t0+InpFwdBars);
   if(end<=t0+1) return;
   const bool bull=(e.typ==0 || e.typ==2);
   double mfe=0.0,mae=0.0;
   int bar1=-1,bar2=-1,barc=-1;
   for(int i=t0+1;i<=end;i++)
     {
      const double fav= bull ? (high[i]-e.entry) : (e.entry-low[i]);
      const double adv= bull ? (e.entry-low[i])  : (high[i]-e.entry);
      if(fav>mfe) mfe=fav;
      if(adv>mae) mae=adv;
      if(bar1<0 && mfe>=e.atr) bar1=i-t0;
      if(bar2<0 && mfe>=2.0*e.atr) bar2=i-t0;
      if(barc<0 && mae>=e.atr) barc=i-t0;
     }
   e.hit1=(bar1>0); e.hit2=(bar2>0); e.cont1=(barc>0);
   if(bar1>0 && barc>0 && bar1==barc) e.first=3;
   else if(bar1>0 && (barc<0 || bar1<barc)) e.first=1;
   else if(barc>0) e.first=2;
   else e.first=0;
   e.scored=(end>=t0+InpFwdBars); // only count fully elapsed windows in the table
  }

void RebuildEvents(const datetime &time[],const double &high[],const double &low[],
                   const double &close[],const double &macd[],const int last)
  {
   g_nev=0;
   int lows[],highs[],nl=0,nh=0;
   CollectPivots(low,last,InpPivotL,true,lows,nl);
   CollectPivots(high,last,InpPivotL,false,highs,nh);
   for(int k=1;k<nl;k++)
     {
      const int i1=lows[k-1], i2=lows[k];
      const int sep=i2-i1;
      if(sep<InpMinSep || sep>InpMaxSep) continue;
      const int ic=i2+InpPivotL;
      if(ic>last) continue;
      const bool hid=(close[i2]>close[i1] && macd[i2]<macd[i1]);
      const bool reg=(close[i2]<close[i1] && macd[i2]>macd[i1]);
      if(!hid && !reg) continue;
      const int typ=TypeCode(hid,true);
      if(!InpShowRegular && typ<2) continue;
      if(!InpShowHidden && typ>=2) continue;
      double atr=0.0;
      if(g_atr_h!=INVALID_HANDLE)
        {
         double b[];
         if(CopyBuffer(g_atr_h,0,rates_total_from_last(last,ic),1,b)==1)
            atr=b[0];
        }
      if(atr<=0.0) atr=MathMax(high[ic]-low[ic],_Point);
      AddEvent(typ,i1,i2,ic,close[i1],close[i2],close[ic],atr,time[ic]);
     }
   for(int k=1;k<nh;k++)
     {
      const int i1=highs[k-1], i2=highs[k];
      const int sep=i2-i1;
      if(sep<InpMinSep || sep>InpMaxSep) continue;
      const int ic=i2+InpPivotL;
      if(ic>last) continue;
      const bool hid=(close[i2]<close[i1] && macd[i2]>macd[i1]);
      const bool reg=(close[i2]>close[i1] && macd[i2]<macd[i1]);
      if(!hid && !reg) continue;
      const int typ=TypeCode(hid,false);
      if(!InpShowRegular && typ<2) continue;
      if(!InpShowHidden && typ>=2) continue;
      double atr=0.0;
      if(g_atr_h!=INVALID_HANDLE)
        {
         double b[];
         if(CopyBuffer(g_atr_h,0,rates_total_from_last(last,ic),1,b)==1)
            atr=b[0];
        }
      if(atr<=0.0) atr=MathMax(high[ic]-low[ic],_Point);
      AddEvent(typ,i1,i2,ic,close[i1],close[i2],close[ic],atr,time[ic]);
     }
  }

// CopyBuffer uses shift from current bar; last is the last completed index in as-series? we use non-series arrays (oldest first).
int rates_total_from_last(const int last,const int ic)
  {
   // shift of bar ic when bar 'last' is the latest completed (rates_total-2 if current is forming)
   return(last+1-ic);
  }

void FillBuffersAndScore(const int last,const double &high[],const double &low[],
                         const datetime &time[])
  {
   ArrayInitialize(BufRegBull,EMPTY_VALUE);
   ArrayInitialize(BufRegBear,EMPTY_VALUE);
   ArrayInitialize(BufHidBull,EMPTY_VALUE);
   ArrayInitialize(BufHidBear,EMPTY_VALUE);
   for(int n=0;n<g_nev;n++)
     {
      ScoreEvent(g_ev[n],high,low,last);
      const int ic=g_ev[n].ic;
      if(ic<0 || ic>last) continue;
      const int typ=g_ev[n].typ;
      const double price=(typ==0 || typ==2) ? low[ic] : high[ic];
      if(typ==0) BufRegBull[ic]=price;
      else if(typ==1) BufRegBear[ic]=price;
      else if(typ==2) BufHidBull[ic]=price;
      else BufHidBear[ic]=price;
     }
  }

void DelObjects()
  {
   ObjectsDeleteAll(0,GMD_PRE);
  }

void DrawLines(const datetime &time[])
  {
   if(!InpShowLines) return;
   const int cap=MathMin(g_nev,80);
   const int start=MathMax(0,g_nev-cap);
   for(int n=start;n<g_nev;n++)
     {
      const color clr=(g_ev[n].typ==0 || g_ev[n].typ==2) ? C_BU : C_BE;
      const ENUM_LINE_STYLE st=(g_ev[n].typ>=2 ? STYLE_DOT : STYLE_SOLID);
      const string nm=GMD_PRE+"L"+IntegerToString(n);
      if(ObjectFind(0,nm)<0)
         ObjectCreate(0,nm,OBJ_TREND,0,time[g_ev[n].i1],g_ev[n].p1,time[g_ev[n].i2],g_ev[n].p2);
      ObjectSetInteger(0,nm,OBJPROP_COLOR,clr);
      ObjectSetInteger(0,nm,OBJPROP_STYLE,st);
      ObjectSetInteger(0,nm,OBJPROP_WIDTH,1);
      ObjectSetInteger(0,nm,OBJPROP_RAY_RIGHT,false);
      ObjectSetInteger(0,nm,OBJPROP_RAY_LEFT,false);
      ObjectSetInteger(0,nm,OBJPROP_BACK,true);
      ObjectSetInteger(0,nm,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,nm,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,nm,OBJPROP_TIME,0,time[g_ev[n].i1]);
      ObjectSetDouble(0,nm,OBJPROP_PRICE,0,g_ev[n].p1);
      ObjectSetInteger(0,nm,OBJPROP_TIME,1,time[g_ev[n].i2]);
      ObjectSetDouble(0,nm,OBJPROP_PRICE,1,g_ev[n].p2);
     }
  }

void ObjRect(const string name,const int x,const int y,const int w,const int h,const color bg,const color bd)
  {
   if(ObjectFind(0,name)<0) ObjectCreate(0,name,OBJ_RECTANGLE_LABEL,0,0,0);
   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,bg);
   ObjectSetInteger(0,name,OBJPROP_COLOR,bd);
   ObjectSetInteger(0,name,OBJPROP_BORDER_TYPE,BORDER_FLAT);
   ObjectSetInteger(0,name,OBJPROP_WIDTH,1);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,100);
  }

void ObjTxt(const string name,const int x,const int y,const string s,const color clr,const int sz,const bool bold)
  {
   if(ObjectFind(0,name)<0) ObjectCreate(0,name,OBJ_LABEL,0,0,0);
   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetString(0,name,OBJPROP_TEXT,s);
   ObjectSetString(0,name,OBJPROP_FONT,bold?"Bahnschrift SemiBold":"Bahnschrift");
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,sz);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,101);
  }

string Pct(const int num,const int den)
  {
   if(den<=0) return("-");
   return(DoubleToString(100.0*(double)num/(double)den,1)+"%");
  }

void DrawPanel()
  {
   if(!InpShowPanel) return;
   int n_reg=0,n_hid=0,r_hit1=0,h_hit1=0,r_first=0,h_first=0,r_contf=0,h_contf=0,n_scored=0;
   for(int i=0;i<g_nev;i++)
     {
      if(!g_ev[i].scored) continue;
      n_scored++;
      const bool hid=(g_ev[i].typ>=2);
      if(hid) { n_hid++; if(g_ev[i].hit1) h_hit1++; if(g_ev[i].first==1) h_first++; if(g_ev[i].first==2) h_contf++; }
      else    { n_reg++; if(g_ev[i].hit1) r_hit1++; if(g_ev[i].first==1) r_first++; if(g_ev[i].first==2) r_contf++; }
     }
   const int w=336, row=18, h=20+row*11+18;
   ObjRect(GMD_PRE+"bg",InpPanelX,InpPanelY,w,h,C_BG,C_BD);
   int y=InpPanelY+8;
   ObjTxt(GMD_PRE+"t",InpPanelX+12,y,L("Gold MACD Divergence Map","Карта дивергенций MACD"),C_AC,11,true);
   y+=22;
   ObjTxt(GMD_PRE+"s",InpPanelX+12,y,
          L("Closed bars only. Not a signal.","Только закрытые бары. Это не сигнал."),C_MU,8,false);
   y+=20;
   ObjTxt(GMD_PRE+"w",InpPanelX+12,y,
          L("Window after confirm: "+IntegerToString(InpFwdBars)+" bars",
            "Окно после подтверждения: "+IntegerToString(InpFwdBars)+" бар."),C_TX,8,false);
   y+=20;
   ObjTxt(GMD_PRE+"h1",InpPanelX+12,y,L("Set","Набор"),C_MU,8,false);
   ObjTxt(GMD_PRE+"h2",InpPanelX+110,y,"n",C_MU,8,false);
   ObjTxt(GMD_PRE+"h3",InpPanelX+150,y,L(">=1 ATR","больше 1 ATR"),C_MU,8,false);
   ObjTxt(GMD_PRE+"h4",InpPanelX+230,y,L("Rev. first","Разв. первым"),C_MU,8,false);
   y+=18;
   ObjTxt(GMD_PRE+"r1",InpPanelX+12,y,L("Regular","Классич."),C_TX,9,false);
   ObjTxt(GMD_PRE+"r2",InpPanelX+110,y,IntegerToString(n_reg),C_TX,9,true);
   ObjTxt(GMD_PRE+"r3",InpPanelX+150,y,Pct(r_hit1,n_reg),C_TX,9,true);
   ObjTxt(GMD_PRE+"r4",InpPanelX+230,y,Pct(r_first,n_reg),C_AC,9,true);
   y+=18;
   ObjTxt(GMD_PRE+"d1",InpPanelX+12,y,L("Hidden","Скрытые"),C_TX,9,false);
   ObjTxt(GMD_PRE+"d2",InpPanelX+110,y,IntegerToString(n_hid),C_TX,9,true);
   ObjTxt(GMD_PRE+"d3",InpPanelX+150,y,Pct(h_hit1,n_hid),C_TX,9,true);
   ObjTxt(GMD_PRE+"d4",InpPanelX+230,y,Pct(h_first,n_hid),C_AC,9,true);
   y+=20;
   const int alln=n_reg+n_hid;
   const int allf=r_first+h_first;
   const int allc=r_contf+h_contf;
   ObjTxt(GMD_PRE+"a1",InpPanelX+12,y,L("First touch 1x ATR","Кто первый дошёл до 1x ATR"),C_MU,8,false);
   y+=16;
   ObjTxt(GMD_PRE+"a2",InpPanelX+12,y,
          L("Reversal first  "+Pct(allf,alln)+"    Continuation first  "+Pct(allc,alln),
            "Сначала разворот  "+Pct(allf,alln)+"    Сначала импульс  "+Pct(allc,alln)),
          C_TX,8,false);
   y+=18;
   ObjTxt(GMD_PRE+"n",InpPanelX+12,y,
          L("A rate near 50% is a coin toss, not an edge.",
            "Доля около 50% — это монетка, а не преимущество."),C_MU,8,false);
  }

int OnInit()
  {
   if(InpFast<2 || InpSlow<=InpFast || InpPivotL<2 || InpMinSep<1 || InpMaxSep<InpMinSep)
      return(INIT_PARAMETERS_INCORRECT);
   if(InpFwdBars<4 || InpAtrPeriod<2)
      return(INIT_PARAMETERS_INCORRECT);
   SetTheme();
   SetIndexBuffer(0,BufRegBull,INDICATOR_DATA);
   SetIndexBuffer(1,BufRegBear,INDICATOR_DATA);
   SetIndexBuffer(2,BufHidBull,INDICATOR_DATA);
   SetIndexBuffer(3,BufHidBear,INDICATOR_DATA);
   PlotIndexSetInteger(0,PLOT_ARROW,233);
   PlotIndexSetInteger(1,PLOT_ARROW,234);
   PlotIndexSetInteger(2,PLOT_ARROW,241);
   PlotIndexSetInteger(3,PLOT_ARROW,242);
   PlotIndexSetInteger(0,PLOT_ARROW_SHIFT,-InpArrowShift);
   PlotIndexSetInteger(1,PLOT_ARROW_SHIFT, InpArrowShift);
   PlotIndexSetInteger(2,PLOT_ARROW_SHIFT,-InpArrowShift);
   PlotIndexSetInteger(3,PLOT_ARROW_SHIFT, InpArrowShift);
   PlotIndexSetInteger(0,PLOT_LINE_COLOR,C_BU);
   PlotIndexSetInteger(1,PLOT_LINE_COLOR,C_BE);
   PlotIndexSetInteger(2,PLOT_LINE_COLOR,C'90,170,140');
   PlotIndexSetInteger(3,PLOT_LINE_COLOR,C'200,120,110');
   PlotIndexSetDouble(0,PLOT_EMPTY_VALUE,EMPTY_VALUE);
   PlotIndexSetDouble(1,PLOT_EMPTY_VALUE,EMPTY_VALUE);
   PlotIndexSetDouble(2,PLOT_EMPTY_VALUE,EMPTY_VALUE);
   PlotIndexSetDouble(3,PLOT_EMPTY_VALUE,EMPTY_VALUE);
   ArraySetAsSeries(BufRegBull,false);
   ArraySetAsSeries(BufRegBear,false);
   ArraySetAsSeries(BufHidBull,false);
   ArraySetAsSeries(BufHidBear,false);
   g_atr_h=iATR(_Symbol,_Period,InpAtrPeriod);
   if(g_atr_h==INVALID_HANDLE) return(INIT_FAILED);
   IndicatorSetString(INDICATOR_SHORTNAME,"Gold MACD Divergence Map");
   ArrayResize(g_ev,64);
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   DelObjects();
   if(g_atr_h!=INVALID_HANDLE) IndicatorRelease(g_atr_h);
  }

int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
  {
   if(rates_total<InpSlow+InpPivotL*2+InpFwdBars+10)
      return(0);
   // last completed bar index in non-series arrays
   const int last=rates_total-2;
   static int last_done=-1;
   if(last==last_done && prev_calculated>0)
     {
      DrawPanel();
      return(rates_total);
     }
   double macd[];
   BuildMacd(close,last+1,macd);
   RebuildEvents(time,high,low,close,macd,last);
   FillBuffersAndScore(last,high,low,time);
   DelObjects();
   DrawLines(time);
   DrawPanel();
   last_done=last;
   return(rates_total);
  }
//+------------------------------------------------------------------+


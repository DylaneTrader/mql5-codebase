//+----------------------------------------------------------------------------------+
//| RIEZX Mouteki-DeMark Enhanced with FDI & Hurst Exponent, MT5 v1.00               |
//| Based on Mouteki-Demark_trend_new.mq4 (GreenDog / GameOver).                     |
//| Original credits: parts from Ind-TD-DeMark-3-1.mq4 [Kara].                       |
//| Native standalone implementation. No external indicators.                        |
//+----------------------------------------------------------------------------------+
#property copyright "Original: GreenDog / GameOver / Kara; MT5 adaptation: RIEZX"
#property version "1.10"
#property strict
#property indicator_chart_window
#property indicator_buffers 6
#property indicator_plots 6
#property indicator_label1 "DeMark high"
#property indicator_type1 DRAW_ARROW
#property indicator_color1 clrTomato
#property indicator_label2 "DeMark low"
#property indicator_type2 DRAW_ARROW
#property indicator_color2 clrDeepSkyBlue
#property indicator_label3 "FDI (closed-bar)"
#property indicator_type3 DRAW_NONE
#property indicator_label4 "Hurst R/S (closed-bar)"
#property indicator_type4 DRAW_NONE
#property indicator_label5 "Buy breakout level"
#property indicator_type5 DRAW_NONE
#property indicator_label6 "Sell breakout level"
#property indicator_type6 DRAW_NONE

input group "=== MOUTEKI / DEMARK ==="
input int InpShowBars=200;             // 0 = all loaded bars
input int InpPivotLevel=2;             // Bars on each side; confirmed pivots only
input int InpSteps=1;                  // 1..3 pairs of trendlines
input int InpBackStep=0;
input int InpStartBar=0;               // 0 = current; 1 = next-bar projection
input int InpTrend=0;                  // 0 both, 1 support only, -1 resistance only
input bool InpTrendLines=true;
input bool InpBreakLevels=true;
input bool InpChannels=false;
input bool InpTargetLines=true;
input bool InpPivotDots=true;
input bool InpBreakArrows=true;
input bool InpClosedBreakouts=true;    // Ignore unfinished bar in breakout analysis
input group "=== FDI / HURST ==="
input int InpFDIPeriod=64;             // Normalized price-path fractal dimension
input int InpHurstPeriod=256;          // R/S slope on log returns; >=64
input int InpMetricHistory=300;        // Recent completed bars for Data Window
input double InpFDITrend=1.45;
input double InpFDIRange=1.55;
input double InpHurstTrend=0.55;
input double InpHurstRevert=0.45;
input bool InpUseRegimeFilter=false;   // Gates dashboard verdict only, preserves TD logic
input group "=== SIGNAL / INVALID / EARLY CLOSE ALERTS ==="
input bool InpPushAlert=true;
input bool InpPCAlert=true;
input bool InpPrintAlert=true;
input bool InpSignalAlert=true;
input bool InpInvalidAlert=true;
input bool InpEarlyCloseAlert=true;
input bool InpAlertAllSteps=false;     // false = primary step only
input double InpExitFDIMin=1.55;       // Sideways: BOTH FDI >= this and Hurst <= max
input double InpExitHurstMax=0.55;     // Includes random-like / mean-reverting market
input group "=== PREMIUM DASHBOARD ==="
input bool InpDashboard=true;
input string InpInstanceID="MAIN";    // Unique for multiple instances on same chart
input int InpPanelX=16;
input int InpPanelY=24;
input int InpPanelWidth=750;
input int InpFontSize=9;
input color InpBackground=C'12,19,32';
input color InpCard=C'19,30,46';
input color InpText=C'227,235,245';
input color InpMuted=C'137,156,181';
input color InpAccent=C'40,210,226';
input color InpGold=C'234,192,98';

struct TDState
  {
   bool              valid;
   int               nearbar,farbar,extbar,breakbar,cancelbar;
   double            nearprice,farprice,level,source,targets[4];
   string            status,qualifiers,currentqual;
  };
TDState td[6];
double HighDot[],LowDot[],FDIBuffer[],HurstBuffer[],BuyLevel[],SellLevel[];
string prefix;
datetime lastbar=0;
double fdi=EMPTY_VALUE,hurst=EMPTY_VALUE;
bool ready=false;
color bull=clrMediumSpringGreen,bear=clrSalmon;

// Alert lifecycle is independent of redrawn trendlines. No trading functions.
struct AlertLife
  {
   bool              active,warned;
   datetime          signalTime;
   double            extreme,cancelLevel;
  };
AlertLife life[6];
datetime seenSignal[6],processedAlertBar=0;
bool alertsPrimed=false;
string pushQueue[];
int pushRetry=0;
string pushRateKey="MOUTEKI_PUSH_NEXT_V110"; // shared by these indicator instances

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
bool SidewaysExit()
  {
   return fdi!=EMPTY_VALUE && hurst!=EMPTY_VALUE &&
          fdi>=InpExitFDIMin && hurst<=InpExitHurstMax;
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
string AlertHead(string event,bool buy,int step,datetime when)
  {
   string tf=EnumToString((ENUM_TIMEFRAMES)_Period);
   StringReplace(tf,"PERIOD_","");
   return event+" "+(buy?"BUY":"SELL")+" | "+_Symbol+" "+tf+
          (InpAlertAllSteps?" | STEP "+IntegerToString(step):"")+" | "+
          TimeToString(when,TIME_DATE|TIME_MINUTES);
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void EmitEvent(string message)
  {
// Explicit message contains no author, account, or indicator name.
   if(InpPrintAlert)
      Print(message);
   if(InpPCAlert && !MQLInfoInteger(MQL_TESTER))
      Alert(message);
   if(!InpPushAlert || MQLInfoInteger(MQL_TESTER))
      return;
   if(!TerminalInfoInteger(TERMINAL_NOTIFICATIONS_ENABLED))
     {
      if(InpPrintAlert)
         Print("PUSH UNAVAILABLE | Enable Notifications and set MetaQuotes ID in MT5 Options.");
      return;
     }
   int n=ArraySize(pushQueue);
   if(n>=128)
     {
      if(InpPrintAlert)
         Print("PUSH QUEUE FULL | "+message);
      return;
     }
   ArrayResize(pushQueue,n+1);
   pushQueue[n]=StringSubstr(message,0,255);
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void DropPush()
  {
   int n=ArraySize(pushQueue);
   for(int i=1;i<n;i++)
      pushQueue[i-1]=pushQueue[i];
   ArrayResize(pushQueue,n-1);
   pushRetry=0;
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void FlushPush()
  {
   if(!InpPushAlert || ArraySize(pushQueue)==0 || MQLInfoInteger(MQL_TESTER))
      return;
   if(!TerminalInfoInteger(TERMINAL_NOTIFICATIONS_ENABLED))
      return;
   if(!GlobalVariableCheck(pushRateKey))
      GlobalVariableSet(pushRateKey,0);
   double next=GlobalVariableGet(pushRateKey),now=(double)TimeLocal();
   if(now<next)
      return;
// Atomic shared reservation: at most one push every 7 seconds across v1.10 instances.
// Other EAs/indicators sending notifications have their own terminal-wide usage.
   if(!GlobalVariableSetOnCondition(pushRateKey,now+7,next))
      return;
   ResetLastError();
   if(SendNotification(pushQueue[0]))
      DropPush();
   else
     {
      int error=GetLastError();
      pushRetry++;
      if(InpPrintAlert)
         Print("PUSH FAILED | ERROR ",error," | ",pushQueue[0]);
      if(pushRetry>=3)
         DropPush();
     }
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void ProcessAlerts(bool reset,const datetime &t[],const double &h[],const double &l[],const double &c[])
  {
// Attach, timeframe/input changes and history rebuilds never replay old signals.
   if(reset || !alertsPrimed)
     {
      for(int i=0;i<6;i++)
        {
         life[i].active=false;
         life[i].warned=false;
         seenSignal[i]=t[1];
        }
      processedAlertBar=t[1];
      alertsPrimed=true;
      return;
     }
   if(t[1]==processedAlertBar)
      return;
   processedAlertBar=t[1];
   int steps=InpAlertAllSteps?InpSteps:1;
   for(int step=0;step<steps;step++)
      for(int side=0;side<2;side++)
        {
         int idx=step*2+side;
         bool buy=side==0;
         if(buy?InpTrend>0:InpTrend<0)
            continue;
         // Monitor the ORIGINAL alerted setup even if new pivots replace chart lines.
         if(life[idx].active)
           {
            bool invalid=buy?(l[1]<life[idx].extreme || c[1]<life[idx].cancelLevel):
                         (h[1]>life[idx].extreme || c[1]>life[idx].cancelLevel);
            if(invalid)
              {
               if(InpInvalidAlert)
                  EmitEvent(AlertHead("INVALID",buy,step+1,t[1])+" | CLOSE "+Price(c[1])+" | DEMARK CANCEL");
               life[idx].active=false;
              }
            else
               if(InpEarlyCloseAlert && !life[idx].warned && SidewaysExit())
                 {
                  EmitEvent(AlertHead("CLOSE EARLY",buy,step+1,t[1])+" | SIDEWAYS | FDI "+Num(fdi)+" | HURST "+Num(hurst));
                  life[idx].warned=true;
                 }
           }
         // Fresh closed-bar break ONLY; never notify a historical reconstructed break.
         if(!td[idx].valid || td[idx].status!="QUALIFIED BREAK" || td[idx].breakbar!=1 || seenSignal[idx]==t[1])
            continue;
         seenSignal[idx]=t[1];
         if(InpUseRegimeFilter && !RegimeOK())
            continue;
         int ext=td[idx].extbar;
         life[idx].active=true;
         life[idx].warned=false;
         life[idx].signalTime=t[1];
         life[idx].extreme=buy?l[ext]:h[ext];
         life[idx].cancelLevel=buy?l[ext]+(td[idx].nearprice-l[ext])*0.236:
                               h[ext]-(h[ext]-td[idx].nearprice)*0.236;
         if(InpSignalAlert)
            EmitEvent(AlertHead("SIGNAL",buy,step+1,t[1])+" | LEVEL "+Price(td[idx].source)+" | Q "+td[idx].qualifiers+" | FDI "+Num(fdi)+" | HURST "+Num(hurst));
         // A valid TD break can occur in a sideways market with regime filter OFF.
         // Emit its exit warning immediately rather than waiting a further candle.
         if(InpEarlyCloseAlert && SidewaysExit())
           {
            EmitEvent(AlertHead("CLOSE EARLY",buy,step+1,t[1])+" | SIDEWAYS | FDI "+Num(fdi)+" | HURST "+Num(hurst));
            life[idx].warned=true;
           }
        }
   FlushPush();
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
string Price(double v) { return v==EMPTY_VALUE || !MathIsValidNumber(v)?"N/A":DoubleToString(v,_Digits); }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
string Num(double v,int d=3) { return v==EMPTY_VALUE || !MathIsValidNumber(v)?"N/A":DoubleToString(v,d); }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
string OnOff(bool v) { return v?"ON":"OFF"; }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
string Regime()
  {
   if(fdi==EMPTY_VALUE || hurst==EMPTY_VALUE)
      return "WARMING UP";
   if(fdi<InpFDITrend && hurst>InpHurstTrend)
      return "TREND / PERSISTENT";
   if(SidewaysExit())
      return "SIDEWAYS / EARLY EXIT";
   if(fdi>InpFDIRange && hurst<InpHurstRevert)
      return "CHOP / MEAN REVERT";
   return "MIXED / TRANSITION";
  }
bool RegimeOK() { return fdi!=EMPTY_VALUE && hurst!=EMPTY_VALUE && fdi<InpFDITrend && hurst>InpHurstTrend; }

// Normalized path FDI: D = 1 + log(2*L)/log(2*(N-1)).
// Both time and price are normalized. A flat window is undefined, not a trend.
double CalcFDI(const double &c[],int shift,int total)
  {
   int n=InpFDIPeriod;
   if(shift+n>total)
      return EMPTY_VALUE;
   double hi=c[shift],lo=hi;
   for(int j=1;j<n;j++)
     {
      hi=MathMax(hi,c[shift+j]);
      lo=MathMin(lo,c[shift+j]);
     }
   double range=hi-lo;
   if(range<=0)
      return EMPTY_VALUE;
   double dx=1.0/(n-1),length=0;
   for(int j=0;j<n-1;j++)
     { double dy=(c[shift+j]-c[shift+j+1])/range;length+=MathSqrt(dx*dx+dy*dy); }
   return 1.0+MathLog(2.0*length)/MathLog(2.0*(n-1));
  }

// Genuine multi-scale rescaled-range regression, NOT H=2-FDI.
// Non-overlapping blocks of log returns, scales 8,16,...,window/2.
// H is the OLS slope of log(mean R/S) against log(block length).
double CalcHurst(const double &c[],int shift,int total)
  {
   int n=InpHurstPeriod;
   if(shift+n>=total)
      return EMPTY_VALUE;
   double ret[];
   ArrayResize(ret,n);
   for(int j=0;j<n;j++)
     {
      double a=c[shift+n-1-j],b=c[shift+n-j];
      if(a<=0 || b<=0)
         return EMPTY_VALUE;
      ret[j]=MathLog(a/b);
     }
   double sx=0,sy=0,sxx=0,sxy=0;
   int scales=0;
   for(int size=8;size<=n/2;size*=2)
     {
      double sumrs=0;
      int valid=0;
      for(int offset=0;offset+size<=n;offset+=size)
        {
         double mean=0;
         for(int j=0;j<size;j++)
            mean+=ret[offset+j];
         mean/=size;
         double variance=0,cum=0,highest=0,lowest=0;
         for(int j=0;j<size;j++)
           { double d=ret[offset+j]-mean;variance+=d*d;cum+=d;highest=MathMax(highest,cum);lowest=MathMin(lowest,cum); }
         double sd=MathSqrt(variance/size);
         if(sd>1e-15 && highest>lowest)
           {
            sumrs+=(highest-lowest)/sd;
            valid++;
           }
        }
      if(valid>0 && sumrs>0)
        {double x=MathLog((double)size),y=MathLog(sumrs/valid);sx+=x;sy+=y;sxx+=x*x;sxy+=x*y;scales++;}
     }
   double den=scales*sxx-sx*sx;
   if(scales<3 || den<=1e-15)
      return EMPTY_VALUE;
// Raw estimate intentionally not clamped; finite-sample estimates may exceed [0,1].
   return (scales*sxy-sx*sy)/den;
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
string Qualify(bool up,int bar,double level,const double &o[],const double &h[],const double &l[],const double &c[],int total)
  {
   if(bar+2>=total)
      return "";
   string q="";
   if(up?c[bar+1]<c[bar+2]:c[bar+1]>c[bar+2])
      q="1";
   if(bar>=0 && (up?o[bar]>level:o[bar]<level))
      q+=(q==""?"":"+")+"2";
   if(up?2*c[bar+1]-l[bar+1]<level:2*c[bar+1]-h[bar+1]>level)
      q+=(q==""?"":"+")+"3";
   return q;
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void Line(string id,ENUM_OBJECT type,datetime t1,double p1,datetime t2,double p2,color col,int width=1,bool dotted=false)
  {
   string name=prefix+"G_"+id;
   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,type,0,t1,p1,t2,p2);
   ObjectMove(0,name,0,t1,p1);
   if(type==OBJ_TREND)
     {
      ObjectMove(0,name,1,t2,p2);
      ObjectSetInteger(0,name,OBJPROP_RAY_RIGHT,true);
     }
   ObjectSetInteger(0,name,OBJPROP_COLOR,col);
   ObjectSetInteger(0,name,OBJPROP_WIDTH,width);
   ObjectSetInteger(0,name,OBJPROP_STYLE,dotted?STYLE_DOT:STYLE_SOLID);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_BACK,true);
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void Arrow(string id,datetime t,double price,color col,int code)
  {
   string name=prefix+"G_"+id;
   ObjectCreate(0,name,OBJ_ARROW,0,t,price);
   ObjectSetInteger(0,name,OBJPROP_COLOR,col);
   ObjectSetInteger(0,name,OBJPROP_ARROWCODE,code);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void BuildTD(int idx,int step,bool up,int limit,int total,const datetime &t[],const double &o[],const double &h[],const double &l[],const double &c[],bool alertsOnly=false)
  {
   td[idx].valid=false;
   td[idx].status="NOT ENOUGH PIVOTS";
   td[idx].breakbar=-1;
   td[idx].cancelbar=-1;
   td[idx].source=EMPTY_VALUE;
   td[idx].qualifiers="";
   td[idx].currentqual="";
   int count=0,a=-1,b=-1;
   for(int i=InpPivotLevel+1;i<=limit;i++)
     {
      double v=up?HighDot[i]:LowDot[i];
      if(v!=EMPTY_VALUE && ++count==step+InpBackStep)
        {
         a=i;
         break;
        }
     }
   if(a<0)
      return;
   for(int i=a+1;i<=limit;i++)
     {
      double v=up?HighDot[i]:LowDot[i];
      if(v!=EMPTY_VALUE && (up?v>h[a]:v<l[a]))
        {
         b=i;
         break;
        }
     }
   if(b<=a+1)
      return;
   double pa=up?h[a]:l[a],pb=up?h[b]:l[b];
   double slope=(pa-pb)/(b-a); // forward in time
   double level=pb+slope*b;
   if(step+InpBackStep==1)
      level+=slope*InpStartBar;
   int ext=a+1,closeext=a;
   for(int i=a+1;i<b;i++)
     {
      if(up?l[i]<l[ext]:h[i]>h[ext])
         ext=i;
      if(up?c[i]<c[closeext]:c[i]>c[closeext])
         closeext=i;
     }
   td[idx].valid=true;
   td[idx].nearbar=a;
   td[idx].farbar=b;
   td[idx].extbar=ext;
   td[idx].nearprice=pa;
   td[idx].farprice=pb;
   td[idx].level=level;
   double lineext=pb+slope*(b-ext),lineclose=pb+slope*(b-closeext);
   if(up)
     {
      td[idx].targets[0]=level+lineext-l[ext];
      td[idx].targets[1]=level+lineext-c[ext];
      td[idx].targets[2]=level+lineclose-c[closeext];
      td[idx].targets[3]=l[ext]+(pa-l[ext])*1.618;
     }
   else
     {
      td[idx].targets[0]=level-(h[ext]-lineext);
      td[idx].targets[1]=level-(c[ext]-lineext);
      td[idx].targets[2]=level-(c[closeext]-lineclose);
      td[idx].targets[3]=h[ext]-(h[ext]-pa)*1.618;
     }
   int end=(InpClosedBreakouts || alertsOnly)?1:0;
   bool falsebreak=false;
   td[idx].status="NO BREAKOUT";
   for(int i=a;i>=end;i--)
     {
      double line=pb+slope*(b-i);
      if(!(up?h[i]>line:l[i]<line))
         continue;
      string q=Qualify(up,i,line,o,h,l,c,total);
      if(q=="")
        {
         falsebreak=true;
         continue;
        }
      td[idx].status="QUALIFIED BREAK";
      td[idx].breakbar=i;
      td[idx].source=line;
      td[idx].qualifiers=q;
      for(int j=i-1;j>=end;j--)
        {
         bool cancel=up?(l[j]<l[ext] || c[j]<l[ext]+(pa-l[ext])*0.236)
                     :(h[j]>h[ext] || c[j]>h[ext]-(h[ext]-pa)*0.236);
         if(cancel)
           {
            td[idx].status="CANCELLED";
            td[idx].cancelbar=j;
            break;
           }
        }
      break;
     }
   if(td[idx].breakbar<0 && falsebreak)
      td[idx].status="FALSE BREAK";
   td[idx].currentqual=Qualify(up,InpStartBar>0?-1:0,level,o,h,l,c,total);
   if(alertsOnly)
      return;
   color col=up?(step==1?clrTomato:step==2?clrCoral:clrSandyBrown):(step==1?clrDeepSkyBlue:step==2?clrAqua:clrMediumSeaGreen);
   string id=IntegerToString(idx);
   if(InpTrendLines)
      Line(id+"TL",OBJ_TREND,t[b],pb,t[a],pa,col,step==1?2:1);
   if(InpBreakLevels && step+InpBackStep==1)
      Line(id+"BR",OBJ_HLINE,t[0],level,0,0,col);
   if(InpChannels)
     { double anchor=up?l[ext]:h[ext];Line(id+"CH",OBJ_TREND,t[ext],anchor,t[0],anchor+slope*ext,col,1,true); }
   if(InpTargetLines)
      for(int k=0;k<4;k++)
         Line(id+"TP"+IntegerToString(k+1),OBJ_HLINE,t[0],td[idx].targets[k],0,0,col,1,true);
   if(InpBreakArrows && td[idx].breakbar>=0)
     {
      int at=td[idx].cancelbar>=0?td[idx].cancelbar:td[idx].breakbar;
      double pad=MathMax((h[at]-l[at])*0.12,3*_Point);
      Arrow(id+"AR",t[at],up?l[at]-pad:h[at]+pad,col,td[idx].cancelbar>=0?251:(up?241:242));
     }
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void Box(string id,int x,int y,int w,int h,color bg,color border)
  {
   string n=prefix+"UI_"+id;
   if(ObjectFind(0,n)<0)
      ObjectCreate(0,n,OBJ_RECTANGLE_LABEL,0,0,0);
   ObjectSetInteger(0,n,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,n,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,n,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,n,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,n,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,n,OBJPROP_BGCOLOR,bg);
   ObjectSetInteger(0,n,OBJPROP_COLOR,border);
   ObjectSetInteger(0,n,OBJPROP_BORDER_TYPE,BORDER_FLAT);
   ObjectSetInteger(0,n,OBJPROP_BACK,false);
   ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,n,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,n,OBJPROP_ZORDER,10);
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void Text(string id,int x,int y,string value,color col,int size=0)
  {
   string n=prefix+"UI_"+id;
   if(ObjectFind(0,n)<0)
      ObjectCreate(0,n,OBJ_LABEL,0,0,0);
   ObjectSetInteger(0,n,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,n,OBJPROP_ANCHOR,ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0,n,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,n,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,n,OBJPROP_COLOR,col);
   ObjectSetInteger(0,n,OBJPROP_FONTSIZE,size>0?size:InpFontSize);
   ObjectSetString(0,n,OBJPROP_FONT,"Consolas");
   ObjectSetString(0,n,OBJPROP_TEXT,value);
   ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,n,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,n,OBJPROP_ZORDER,11);
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void Panel()
  {
   if(!InpDashboard)
      return;
   int x=InpPanelX,y=InpPanelY,w=InpPanelWidth;
   int row=InpFontSize+9,cardh=row*11+12,top=270;
   int height=top+InpSteps*cardh+44;
   Box("BASE",x,y,w,height,InpBackground,InpMuted);
   Box("STRIPE",x,y,4,height,InpAccent,InpAccent);
   Text("TITLE",x+18,y+13,"RIEZX  /  MOUTEKI - DEMARK",InpText,InpFontSize+4);
   Text("SUB",x+18,y+40,_Symbol+"  |  "+EnumToString((ENUM_TIMEFRAMES)_Period)+"  |  QUANT MARKET PANEL",InpAccent);
   MqlTick tick;
   bool has=SymbolInfoTick(_Symbol,tick);
   double live=has?(tick.last>0?tick.last:tick.bid):0;
   Text("PRICE",x+18,y+66,has?Price(live):"WAITING FOR TICK",InpText,InpFontSize+12);
   Text("FEED",x+w/2,y+72,"PRICE: "+(has && tick.last>0?"LAST":"BID")+"  |  SPREAD "+(has?DoubleToString((tick.ask-tick.bid)/_Point,0):"N/A")+" pts",InpMuted);
   Text("BIDASK",x+18,y+106,"BID "+(has?Price(tick.bid):"N/A")+"   ASK "+(has?Price(tick.ask):"N/A"),InpMuted);
   MqlRates day[];
   int copied=CopyRates(_Symbol,PERIOD_D1,0,1,day);
   double dh=EMPTY_VALUE,dl=EMPTY_VALUE,range=EMPTY_VALUE;
   if(copied==1)
     {
      dh=day[0].high;
      dl=day[0].low;
      range=dh-dl;
     }
   Text("DAILY",x+18,y+132,"DAY HIGH "+Price(dh)+"   |   DAY LOW "+Price(dl),InpGold);
   Text("RANGE",x+18,y+153,"DAILY RANGE "+Price(range)+"  /  "+(range==EMPTY_VALUE?"N/A":DoubleToString(range/_Point,0))+" points  |  BROKER D1",InpMuted);
   Text("FDI",x+18,y+181,"FDI  "+Num(fdi)+"  "+(fdi==EMPTY_VALUE?"NO DATA":fdi<InpFDITrend?"TREND":fdi>InpFDIRange?"ROUGH / RANGE":"TRANSITION"),InpAccent);
   Text("HURST",x+w/2,y+181,"HURST  "+Num(hurst)+"  "+(hurst==EMPTY_VALUE?"NO DATA":hurst>InpHurstTrend?"PERSISTENT":hurst<InpHurstRevert?"MEAN REVERT":"RANDOM-LIKE"),InpGold);
   Text("REGIME",x+18,y+205,Regime()+"  |  FILTER "+OnOff(InpUseRegimeFilter),RegimeOK()?bull:InpMuted);
   Text("OPTS",x+18,y+228,"TL "+OnOff(InpTrendLines)+"  CH "+OnOff(InpChannels)+"  BREAK "+OnOff(InpBreakLevels)+"  TP "+OnOff(InpTargetLines)+"  |  BACKSTEP "+IntegerToString(InpBackStep),InpMuted);
   Text("MODE",x+18,y+248,(InpClosedBreakouts?"TD: CLOSED BARS":"TD: LIVE / PROVISIONAL")+"  |  FDI & HURST: CLOSED BARS  |  PROJECTION +"+IntegerToString(InpStartBar),InpMuted);
   for(int s=0;s<InpSteps;s++)
      for(int side=0;side<2;side++)
        {
         int idx=s*2+side,cx=x+12+side*((w-24)/2),cy=y+top+s*cardh,cw=(w-30)/2;
         bool up=side==0,enabled=up?InpTrend<=0:InpTrend>=0;
         color col=up?bull:bear;
         Box("CARD"+IntegerToString(idx),cx,cy,cw,cardh-6,InpCard,InpCard);
         string key="TD"+IntegerToString(idx);
         Text(key+"0",cx+10,cy+6,(up?"BUY / RESISTANCE":"SELL / SUPPORT")+"   STEP "+IntegerToString(s+1),col);
         string state=enabled?(ready?td[idx].status:"LOADING HISTORY"):"DISABLED";
         Text(key+"1",cx+10,cy+6+row,state,InpText);
         bool valid=ready && enabled && td[idx].valid;
         Text(key+"2",cx+10,cy+6+row*2,"PIVOTS "+(valid?Price(td[idx].farprice)+" > "+Price(td[idx].nearprice):"N/A"),InpMuted);
         Text(key+"3",cx+10,cy+6+row*3,"LEVEL  "+(valid?Price(td[idx].level):"N/A")+"  Q:"+(valid && td[idx].currentqual!=""?td[idx].currentqual:"-"),InpText);
         Text(key+"4",cx+10,cy+6+row*4,"SOURCE "+(valid?Price(td[idx].source):"N/A")+"  Q:"+(valid && td[idx].qualifiers!=""?td[idx].qualifiers:"-"),InpMuted);
         for(int k=0;k<4;k++)
           {
            double distance=valid?(up?td[idx].targets[k]-td[idx].level:td[idx].level-td[idx].targets[k])/_Point:EMPTY_VALUE;
            Text(key+"T"+IntegerToString(k),cx+10,cy+6+row*(5+k),"T"+IntegerToString(k+1)+" "+(valid?Price(td[idx].targets[k]):"N/A")+"  ("+Num(distance,0)+" pts)",InpGold);
           }
         string when="BREAK TIME: -";
         if(valid && td[idx].breakbar>=0)
            when="BREAK "+TimeToString(iTime(_Symbol,_Period,td[idx].breakbar),TIME_DATE|TIME_MINUTES);
         Text(key+"9",cx+10,cy+6+row*9,when,InpMuted);
         string verdict="WAIT";
         if(valid && td[idx].status=="QUALIFIED BREAK")
            verdict=InpUseRegimeFilter?(RegimeOK()?"PASS REGIME":"REGIME BLOCK"):"TD QUALIFIED";
         if(life[idx].active && life[idx].warned)
            verdict="CLOSE EARLY / SIDEWAYS";
         Text(key+"10",cx+10,cy+6+row*10,verdict,col);
        }
   Text("FOOT",x+18,y+height-32,"v1.10  |  "+TimeToString(has?tick.time:TimeCurrent(),TIME_DATE|TIME_SECONDS)+"  SERVER  |  "+(ready?"READY":"LOADING"),InpMuted);
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpExitFDIMin<=1 || InpExitFDIMin>=2 || InpExitHurstMax<=0 || InpExitHurstMax>=1 || InpShowBars<0 || InpPivotLevel<1 || InpPivotLevel>100 || InpSteps<1 || InpSteps>3 || InpBackStep<0 || InpStartBar<0 || InpStartBar>1 || InpTrend<-1 || InpTrend>1 || InpFDIPeriod<8 || InpFDIPeriod>4096 || InpHurstPeriod<64 || InpHurstPeriod>4096 || InpMetricHistory<1 || InpMetricHistory>5000 || InpPanelX<0 || InpPanelY<0 || InpPanelWidth<680 || InpFontSize<7 || InpFontSize>12 || InpFDITrend<=1 || InpFDIRange>=2 || InpFDITrend>=InpFDIRange || InpHurstRevert<=0 || InpHurstTrend>=1 || InpHurstRevert>=InpHurstTrend || StringLen(InpInstanceID)==0)
     {Print("Invalid inputs: check periods, thresholds, panel and DeMark parameters.");return INIT_PARAMETERS_INCORRECT;}
   prefix="RZXMD_"+InpInstanceID+"_";
// Same instance ID on a chart would cause object collisions: fail explicitly.
   if(ObjectFind(0,prefix+"LOCK")>=0)
     {
      Print("Use a unique InpInstanceID for every instance on this chart.");
      return INIT_PARAMETERS_INCORRECT;
     }
   ObjectCreate(0,prefix+"LOCK",OBJ_LABEL,0,0,0);
   ObjectSetString(0,prefix+"LOCK",OBJPROP_TEXT,"");
   SetIndexBuffer(0,HighDot,INDICATOR_DATA);
   SetIndexBuffer(1,LowDot,INDICATOR_DATA);
   SetIndexBuffer(2,FDIBuffer,INDICATOR_DATA);
   SetIndexBuffer(3,HurstBuffer,INDICATOR_DATA);
   SetIndexBuffer(4,BuyLevel,INDICATOR_DATA);
   SetIndexBuffer(5,SellLevel,INDICATOR_DATA);
   ArraySetAsSeries(HighDot,true);
   ArraySetAsSeries(LowDot,true);
   ArraySetAsSeries(FDIBuffer,true);
   ArraySetAsSeries(HurstBuffer,true);
   ArraySetAsSeries(BuyLevel,true);
   ArraySetAsSeries(SellLevel,true);
   for(int i=0;i<6;i++)
      PlotIndexSetDouble(i,PLOT_EMPTY_VALUE,EMPTY_VALUE);
   PlotIndexSetInteger(0,PLOT_ARROW,161);
   PlotIndexSetInteger(1,PLOT_ARROW,161);
   if(!InpPivotDots)
     {
      PlotIndexSetInteger(0,PLOT_DRAW_TYPE,DRAW_NONE);
      PlotIndexSetInteger(1,PLOT_DRAW_TYPE,DRAW_NONE);
     }
   IndicatorSetString(INDICATOR_SHORTNAME,"RIEZX Mouteki-DeMark | FDI + Hurst");
   EventSetTimer(1);
   Panel();
   return INIT_SUCCEEDED;
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
// Failed duplicate initialization must never delete another instance's objects.
   if(reason==REASON_INITFAILED)
      return;
   ObjectsDeleteAll(0,prefix);
   ChartRedraw(0);
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void OnTimer() {FlushPush();Panel();}
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {if(id==CHARTEVENT_CHART_CHANGE) Panel();}
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],const double &open[],const double &high[],const double &low[],const double &close[],const long &tick_volume[],const long &volume[],const int &spread[])
  {
   ArraySetAsSeries(time,true);
   ArraySetAsSeries(open,true);
   ArraySetAsSeries(high,true);
   ArraySetAsSeries(low,true);
   ArraySetAsSeries(close,true);
   if(rates_total<2*InpPivotLevel+4)
      return 0;
   bool reset=prev_calculated==0,newbar=time[0]!=lastbar;
   if(reset)
     {ArrayInitialize(HighDot,EMPTY_VALUE);ArrayInitialize(LowDot,EMPTY_VALUE);ArrayInitialize(FDIBuffer,EMPTY_VALUE);ArrayInitialize(HurstBuffer,EMPTY_VALUE);ArrayInitialize(BuyLevel,EMPTY_VALUE);ArrayInitialize(SellLevel,EMPTY_VALUE);}
   if(reset || newbar || !InpClosedBreakouts)
     {
      int limit=rates_total-InpPivotLevel-1;
      if(InpShowBars>0)
         limit=MathMin(limit,InpShowBars);
      // Includes closed bars on BOTH sides of each confirmed pivot.
      int dotend=reset?limit:MathMin(limit,InpPivotLevel+1);
      for(int i=dotend;i>=0;i--)
        {
         HighDot[i]=EMPTY_VALUE;
         LowDot[i]=EMPTY_VALUE;
         if(i<=InpPivotLevel || i+InpPivotLevel>=rates_total)
            continue;
         bool ph=true,pl=true;
         for(int j=1;j<=InpPivotLevel;j++)
           {if(!(high[i]>=high[i+j] && high[i]>high[i-j]))ph=false;if(!(low[i]<=low[i+j] && low[i]<low[i-j]))pl=false;}
         if(ph)
            HighDot[i]=high[i];
         if(pl)
            LowDot[i]=low[i];
        }
      if(limit+1<rates_total)
        {
         HighDot[limit+1]=EMPTY_VALUE;
         LowDot[limit+1]=EMPTY_VALUE;
        }
      if(reset || newbar)
        {
         int from=reset?MathMin(InpMetricHistory,rates_total-1):1;
         for(int i=from;i>=1;i--)
           {
            FDIBuffer[i]=CalcFDI(close,i,rates_total);
            HurstBuffer[i]=CalcHurst(close,i,rates_total);
           }
         FDIBuffer[0]=EMPTY_VALUE;
         HurstBuffer[0]=EMPTY_VALUE;
         if(InpMetricHistory+1<rates_total)
           {
            FDIBuffer[InpMetricHistory+1]=EMPTY_VALUE;
            HurstBuffer[InpMetricHistory+1]=EMPTY_VALUE;
           }
         fdi=FDIBuffer[1];
         hurst=HurstBuffer[1];
        }
      ObjectsDeleteAll(0,prefix+"G_");
      for(int s=0;s<InpSteps;s++)
        {
         if(InpTrend<=0)
            BuildTD(s*2,s+1,true,limit,rates_total,time,open,high,low,close);
         if(InpTrend>=0)
            BuildTD(s*2+1,s+1,false,limit,rates_total,time,open,high,low,close);
        }
      BuyLevel[0]=InpTrend<=0 && td[0].valid?td[0].level:EMPTY_VALUE;
      SellLevel[0]=InpTrend>=0 && td[1].valid?td[1].level:EMPTY_VALUE;
      if(!InpClosedBreakouts && (reset || newbar))
        {
         // Alerts always use a closed-bar snapshot, even when chart display is live.
         TDState display[6];
         for(int k=0;k<6;k++)
            display[k]=td[k];
         for(int step=0;step<InpSteps;step++)
           {
            if(InpTrend<=0)
               BuildTD(step*2,step+1,true,limit,rates_total,time,open,high,low,close,true);
            if(InpTrend>=0)
               BuildTD(step*2+1,step+1,false,limit,rates_total,time,open,high,low,close,true);
           }
         ProcessAlerts(reset,time,high,low,close);
         for(int k=0;k<6;k++)
            td[k]=display[k];
        }
      else
         ProcessAlerts(reset,time,high,low,close);
      ready=true;
      lastbar=time[0];
     }
   Panel();
   return rates_total;
  }
//+------------------------------------------------------------------+

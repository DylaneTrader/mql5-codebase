//+------------------------------------------------------------------+
//|                                      GoldVolatilityRiskMeter.mq5 |
//|                                 Copyright 2026, Pavel Polikarpov |
//|                         https://www.mql5.com/en/users/krechet233 |
//+------------------------------------------------------------------+
#property copyright "Pavel Polikarpov"
#property link      "https://www.mql5.com/en/users/krechet233"
#property version   "1.00"
#property description "Gold Volatility Regime and Risk Meter: where today's daily ATR stands"
#property description "against the last 1, 3 and 5 years, and what an ATR stop costs in money"
#property description "at your risk settings. Completed bars only. Display only, it does not trade."
#property indicator_chart_window
#property indicator_plots   0
#property indicator_buffers 0

enum ENUM_RISK_BASE
  {
   RISK_BASE_EQUITY  = 0, // Account equity
   RISK_BASE_BALANCE = 1, // Account balance
   RISK_BASE_FIXED   = 2  // Fixed amount (input below)
  };

//+------------------------------------------------------------------+
input group "1. Volatility"
input int    InpAtrPeriod      = 14;    // ATR period (Wilder), daily and stop timeframe
input int    InpRegimeYears    = 3;     // Regime is judged on this window, years (1, 3 or 5)
input int    InpStripMonths    = 24;    // Months in the history strip

input group "2. Stop and risk"
input ENUM_TIMEFRAMES InpStopTF = PERIOD_H1; // Timeframe of the stop ATR
input double InpStopAtrMult    = 2.0;   // Stop distance = k x ATR of that timeframe
input double InpRiskPercent    = 1.0;   // Risk per trade, percent
input ENUM_RISK_BASE InpRiskBase = RISK_BASE_EQUITY; // Risk base
input double InpFixedAmount    = 1000.0;// Fixed amount, account currency

input group "3. Panel"
input int    InpPanelX         = 12;    // Panel X offset, pixels
input int    InpPanelY         = 24;    // Panel Y offset, pixels
input int    InpFontSize       = 8;     // Font size
input string InpFontName       = "Consolas"; // Font
input bool   InpShowStopLines  = true;  // Show bid +/- stop distance on the chart

input group "4. Colors"
input color  InpColCalm        = C'70,150,200';  // Calm regime
input color  InpColNormal      = C'46,178,120';  // Normal regime
input color  InpColHigh        = C'224,184,74';  // Elevated regime
input color  InpColExtreme     = C'214,86,86';   // Extreme regime
input color  InpColPanelBg     = C'7,26,20';     // Panel background
input color  InpColHeaderBg    = C'11,61,46';    // Panel header
input color  InpColBorder      = C'212,175,55';  // Panel border and accent
input color  InpColText        = C'234,246,239'; // Panel text
input color  InpColDim         = C'138,168,152'; // Panel secondary text

//+------------------------------------------------------------------+
#define PFX "GVRM_"
datetime g_last_build=0;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpAtrPeriod<2 || InpStopAtrMult<=0.0 || InpRiskPercent<=0.0 || InpStripMonths<3 ||
      (InpRegimeYears!=1 && InpRegimeYears!=3 && InpRegimeYears!=5))
     {
      Print("Gold Volatility Risk Meter: check the inputs (regime window 1, 3 or 5 years; positive stop and risk).");
      return(INIT_PARAMETERS_INCORRECT);
     }
   IndicatorSetString(INDICATOR_SHORTNAME,"Gold Volatility Risk Meter");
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
// Wilder ATR over rates in time order. atr[i] is valid from index period.
int WilderAtr(const MqlRates &r[],const int n,const int period,double &atr[])
  {
   ArrayResize(atr,n);
   ArrayInitialize(atr,0.0);
   if(n<=period+1)
      return(0);
   double sum=0.0;
   for(int i=1;i<=period;i++)
      sum+=TrueRange(r,i);
   atr[period]=sum/period;
   for(int i=period+1;i<n;i++)
      atr[i]=(atr[i-1]*(period-1)+TrueRange(r,i))/period;
   return(n);
  }
//+------------------------------------------------------------------+
double TrueRange(const MqlRates &r[],const int i)
  {
   const double pc=r[i-1].close;
   return(MathMax(r[i].high,pc)-MathMin(r[i].low,pc));
  }
//+------------------------------------------------------------------+
// percentile rank of v among the last 'len' values before index 'end' (exclusive), from index 'first'
double PctRank(const double &a[],const int first,const int end,const int len,const double v,int &used)
  {
   const int from=MathMax(first,end-len);
   used=0;
   int below=0;
   for(int i=from;i<end;i++)
     {
      used++;
      if(a[i]<v)
         below++;
      else
         if(a[i]==v)
            below++;
     }
   if(used==0)
      return(-1.0);
   return(100.0*below/used);
  }
//+------------------------------------------------------------------+
double MedianOf(const double &a[],const int from,const int to)
  {
   double t[];
   const int n=to-from;
   if(n<=0)
      return(0.0);
   ArrayResize(t,n);
   for(int i=0;i<n;i++)
      t[i]=a[from+i];
   ArraySort(t);
   return(n%2==1 ? t[n/2] : 0.5*(t[n/2-1]+t[n/2]));
  }
//+------------------------------------------------------------------+
string RegimeName(const double pct)
  {
   if(pct<25.0)
      return("CALM");
   if(pct<75.0)
      return("NORMAL");
   if(pct<95.0)
      return("ELEVATED");
   return("EXTREME");
  }
//+------------------------------------------------------------------+
color RegimeColor(const double pct)
  {
   if(pct<25.0)
      return(InpColCalm);
   if(pct<75.0)
      return(InpColNormal);
   if(pct<95.0)
      return(InpColHigh);
   return(InpColExtreme);
  }
//+------------------------------------------------------------------+
void Box(const string name,const int x,const int y,const int w,const int h,const color bg,const color bd)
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
void Text(const string name,const int x,const int y,const string txt,const color c,const int size)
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
void HLine(const string name,const double p,const color c,const string tip)
  {
   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_HLINE,0,0,p);
   ObjectSetDouble(0,name,OBJPROP_PRICE,0,p);
   ObjectSetInteger(0,name,OBJPROP_COLOR,c);
   ObjectSetInteger(0,name,OBJPROP_STYLE,STYLE_DOT);
   ObjectSetInteger(0,name,OBJPROP_BACK,true);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetString(0,name,OBJPROP_TOOLTIP,tip);
  }
//+------------------------------------------------------------------+
string Pct(const double v)
  {
   return(v<0.0 ? "n/a" : DoubleToString(v,0)+"%");
  }
//+------------------------------------------------------------------+
bool Build()
  {
   g_last_build=TimeCurrent();
   MqlRates d1[];
   ArraySetAsSeries(d1,false);
   const int nd=CopyRates(_Symbol,PERIOD_D1,0,1320+InpAtrPeriod+40,d1);
   if(nd<InpAtrPeriod+30)
      return(false);
   double atr[];
   WilderAtr(d1,nd,InpAtrPeriod,atr);
   const datetime now=(TimeTradeServer()>0 ? TimeTradeServer() : TimeCurrent());
   const int cur=(d1[nd-1].time+86400<=now ? nd-1 : nd-2);   // last completed daily bar
   const double a_now=atr[cur];
   const int first=InpAtrPeriod;
   int u1=0,u3=0,u5=0;
   const double p1=PctRank(atr,first,cur,250,a_now,u1);
   const double p3=PctRank(atr,first,cur,750,a_now,u3);
   const double p5=PctRank(atr,first,cur,1250,a_now,u5);
   const double preg=(InpRegimeYears==1 ? p1 : (InpRegimeYears==3 ? p3 : p5));
   const int reglen=InpRegimeYears*250;
   const double med_reg=MedianOf(atr,MathMax(first,cur-reglen),cur);
   const double price=d1[cur].close;

// stop timeframe ATR
   MqlRates rs[];
   ArraySetAsSeries(rs,false);
   const int ns=CopyRates(_Symbol,InpStopTF,0,InpAtrPeriod*20+10,rs);
   double atr_s[];
   double a_stop=0.0;
   if(ns>InpAtrPeriod+2)
     {
      WilderAtr(rs,ns,InpAtrPeriod,atr_s);
      a_stop=atr_s[ns-2];
     }
   const double stop=InpStopAtrMult*a_stop;
   const double stop_med=(a_now>0.0 ? stop*med_reg/a_now : 0.0);

// money
   const double tv=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_VALUE);
   const double ts=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_SIZE);
   const double vmin=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN);
   const double vstep=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   double base=InpFixedAmount;
   if(InpRiskBase==RISK_BASE_EQUITY)
      base=AccountInfoDouble(ACCOUNT_EQUITY);
   if(InpRiskBase==RISK_BASE_BALANCE)
      base=AccountInfoDouble(ACCOUNT_BALANCE);
   const string ccy=AccountInfoString(ACCOUNT_CURRENCY);
   const double per_lot=(ts>0.0 ? stop/ts*tv : 0.0);  // money lost at the stop with 1.0 lot
   const double budget=base*InpRiskPercent/100.0;
   double lot=0.0;
   if(per_lot>0.0 && vstep>0.0)
      lot=MathFloor(budget/per_lot/vstep)*vstep;
   const double minlot_risk=(base>0.0 ? vmin*per_lot/base*100.0 : 0.0);
   const double need=(InpRiskPercent>0.0 ? vmin*per_lot*100.0/InpRiskPercent : 0.0);

// ----- panel
   ObjectsDeleteAll(0,PFX);
   const int fs=InpFontSize;
   const int lh=fs+7;
   const int w=fs*38;
   const int x0=InpPanelX,y0=InpPanelY,tx=x0+10;
   const int h=lh*17+fs*5+30;
   const color rc=RegimeColor(preg);
   Box(PFX+"bg",x0,y0,w,h,InpColPanelBg,InpColBorder);
   Box(PFX+"hd",x0,y0,w,lh+8,InpColHeaderBg,InpColBorder);
   int y=y0+5,k=0;
   Text(PFX+"t"+IntegerToString(k++),tx,y,"GOLD VOLATILITY & RISK METER",InpColBorder,fs+1);
   y+=lh+8;
   const int dg=(_Digits>2 ? 2 : _Digits);
   Text(PFX+"t"+IntegerToString(k++),tx,y,_Symbol+"  D1 ATR("+IntegerToString(InpAtrPeriod)+"), completed bars",InpColDim,fs);
   y+=lh+2;
   Text(PFX+"t"+IntegerToString(k++),tx,y,"Daily ATR   "+DoubleToString(a_now,dg)+"   "+
        DoubleToString(price>0.0 ? 100.0*a_now/price : 0.0,2)+"% of price",InpColText,fs);
   y+=lh;
// regime badge
   Box(PFX+"badge",tx,y,w-20,lh+6,rc,rc);
   Text(PFX+"t"+IntegerToString(k++),tx+8,y+3,"REGIME "+RegimeName(preg)+"   "+Pct(preg)+" of "+
        IntegerToString(InpRegimeYears)+"y",InpColPanelBg,fs+1);
   y+=lh+12;
// percentile ladder
   string yrs[3]= {"1y","3y","5y"};
   double pv[3];
   pv[0]=p1;
   pv[1]=p3;
   pv[2]=p5;
   int uv[3];
   uv[0]=u1;
   uv[1]=u3;
   uv[2]=u5;
   const int bar_w=w-20-fs*13;
   for(int i=0;i<3;i++)
     {
      Text(PFX+"t"+IntegerToString(k++),tx,y,"Rank "+yrs[i]+"  "+StringFormat("%4s",Pct(pv[i])),InpColText,fs);
      const int bx=tx+fs*12;
      Box(PFX+"lad"+IntegerToString(i),bx,y+3,bar_w,fs,C'18,53,42',C'31,90,70');
      if(pv[i]>=0.0)
        {
         const int fw=MathMax(2,(int)MathRound(bar_w*pv[i]/100.0));
         Box(PFX+"lf"+IntegerToString(i),bx,y+3,fw,fs,RegimeColor(pv[i]),RegimeColor(pv[i]));
        }
      y+=lh;
     }
   if(u5<1250)
     {
      Text(PFX+"t"+IntegerToString(k++),tx,y,"(5y uses "+IntegerToString(u5)+" days of history)",InpColDim,fs-1);
      y+=lh;
     }
   y+=4;
// monthly strip
   double mval[];
   string mlab[];
   ArrayResize(mval,0);
   ArrayResize(mlab,0);
   MqlDateTime dt;
   int mcur=-1,ycur=-1,from=-1;
   for(int i=first;i<=cur;i++)
     {
      TimeToStruct(d1[i].time,dt);
      if(dt.mon!=mcur || dt.year!=ycur)
        {
         if(from>=0)
           {
            const int sz=ArraySize(mval);
            ArrayResize(mval,sz+1);
            ArrayResize(mlab,sz+1);
            mval[sz]=MedianOf(atr,from,i);
            mlab[sz]=StringFormat("%02d.%02d",mcur,ycur%100);
           }
         from=i;
         mcur=dt.mon;
         ycur=dt.year;
        }
     }
   if(from>=0)
     {
      const int sz=ArraySize(mval);
      ArrayResize(mval,sz+1);
      ArrayResize(mlab,sz+1);
      mval[sz]=MedianOf(atr,from,cur+1);
      mlab[sz]=StringFormat("%02d.%02d",mcur,ycur%100);
     }
   const int nm=MathMin(InpStripMonths,ArraySize(mval));
   const int m0=ArraySize(mval)-nm;
   double mx=0.0;
   for(int i=m0;i<m0+nm;i++)
      mx=MathMax(mx,mval[i]);
   const int maxh=fs*4;
   const int bw=MathMax(3,(w-20)/MathMax(nm,1)-2);
   const int basey=y+maxh;
   for(int j=0;j<nm;j++)
     {
      const double v=mval[m0+j];
      int r=0;
      const double pr=PctRank(atr,first,cur,reglen,v,r);
      const int bh=MathMax(2,(int)MathRound(maxh*v/(mx>0.0 ? mx : 1.0)));
      const color c=(j==nm-1 ? InpColBorder : RegimeColor(pr));
      Box(PFX+"m"+IntegerToString(j),tx+j*(bw+2),basey-bh,bw,bh,c,c);
     }
   y=basey+3;
   if(nm>0)
     {
      Text(PFX+"t"+IntegerToString(k++),tx,y,mlab[m0],InpColDim,fs-1);
      Text(PFX+"t"+IntegerToString(k++),tx+w-20-fs*5,y,mlab[m0+nm-1],InpColDim,fs-1);
     }
   y+=lh;
   Text(PFX+"t"+IntegerToString(k++),tx,y,"Monthly median of daily ATR",InpColDim,fs-1);
   y+=lh+4;
// risk translator
   const string tfn=StringSubstr(EnumToString(InpStopTF),7);
   Text(PFX+"t"+IntegerToString(k++),tx,y,"Stop "+DoubleToString(InpStopAtrMult,1)+" x ATR "+tfn+"  "+DoubleToString(stop,dg)+
        "  (at "+IntegerToString(InpRegimeYears)+"y median "+DoubleToString(stop_med,dg)+")",InpColText,fs);
   y+=lh;
   Text(PFX+"t"+IntegerToString(k++),tx,y,"Per "+DoubleToString(vmin,2)+" lot   "+DoubleToString(vmin*per_lot,2)+" "+ccy,InpColText,fs);
   y+=lh;
   const string bname=(InpRiskBase==RISK_BASE_FIXED ? "fixed" : (InpRiskBase==RISK_BASE_EQUITY ? "equity" : "balance"));
   Text(PFX+"t"+IntegerToString(k++),tx,y,"Lot for "+DoubleToString(InpRiskPercent,1)+"% of "+DoubleToString(base,0)+" ("+bname+")  "+
        (lot>=vmin ? DoubleToString(lot,2) : "below min"),
        (lot>=vmin ? InpColBorder : InpColExtreme),fs);
   y+=lh;
   Text(PFX+"t"+IntegerToString(k++),tx,y,"Min lot risks "+DoubleToString(minlot_risk,2)+"%   needs "+DoubleToString(need,0)+" "+ccy+" for "+
        DoubleToString(InpRiskPercent,1)+"%",(minlot_risk>InpRiskPercent ? InpColExtreme : InpColText),fs);
   y+=lh+2;
   Text(PFX+"t"+IntegerToString(k++),tx,y,"Measurement only. Not a trade signal.",InpColDim,fs-1);
   y+=lh;
   ObjectSetInteger(0,PFX+"bg",OBJPROP_YSIZE,y-y0+4);

   if(InpShowStopLines && stop>0.0)
     {
      const double bid=SymbolInfoDouble(_Symbol,SYMBOL_BID);
      HLine(PFX+"su",bid+stop,InpColBorder,"bid + stop distance");
      HLine(PFX+"sd",bid-stop,InpColBorder,"bid - stop distance");
     }
   ChartRedraw();
   return(true);
  }
//+------------------------------------------------------------------+

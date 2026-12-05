//+------------------------------------------------------------------+
//| Smart Money Concepts - MT5 Port                                  |
//| Original Pine Script: Smart Money Concepts [LuxAlgo]             |
//| Original copyright: LuxAlgo                                      |
//| Original license: CC BY-NC-SA 4.0                                |
//| https://creativecommons.org/licenses/by-nc-sa/4.0/               |
//|                                                                  |
//| MT5 port/adaptation credit: Majid ul Hassan                      |
//| NON-COMMERCIAL USE ONLY.                                         |
//|                                                                  |
//| This is an independent MQL5 adaptation of the supplied Pine      |
//| Script. The original attribution and license are retained.       |
//| Any redistribution of adaptations must comply with CC BY-NC-SA   |
//| 4.0, including attribution, non-commercial use and ShareAlike.   |
//+------------------------------------------------------------------+
#property copyright "Original work: LuxAlgo | MT5 port/adaptation: Majid ul Hassan | CC BY-NC-SA 4.0"
#property link      "https://creativecommons.org/licenses/by-nc-sa/4.0/"
#property version   "1.11"
#property description "Smart Money Concepts MT5 adaptation of LuxAlgo Pine Script. Non-commercial use only. OB parsed extremes and structure line styling refined."
#property indicator_chart_window
#property indicator_plots 0

//--- Main settings
enum ENUM_SMC_MODE { SMC_HISTORICAL=0, SMC_PRESENT=1 };
enum ENUM_SMC_STYLE { SMC_COLORED=0, SMC_MONOCHROME=1 };
enum ENUM_SMC_FILTER { SMC_ATR=0, SMC_CUMULATIVE_MEAN_RANGE=1 };
enum ENUM_SMC_MITIGATION { SMC_CLOSE=0, SMC_HIGH_LOW=1 };
enum ENUM_SMC_STRUCTURE_FILTER { SMC_ALL=0, SMC_BOS=1, SMC_CHOCH=2 };

input group "Smart Money Concepts"
input ENUM_SMC_MODE InpMode=SMC_HISTORICAL;
input ENUM_SMC_STYLE InpStyle=SMC_COLORED;
input bool InpColorCandles=false;

input group "Real Time Internal Structure"
input bool InpShowInternals=true;
input ENUM_SMC_STRUCTURE_FILTER InpInternalBull=SMC_ALL;
input color InpInternalBullColor=C'8,153,129';
input ENUM_SMC_STRUCTURE_FILTER InpInternalBear=SMC_ALL;
input color InpInternalBearColor=C'242,54,69';
input bool InpInternalConfluence=false;
input int InpInternalLabelSize=8;

input group "Real Time Swing Structure"
input bool InpShowSwingStructure=true;
input ENUM_SMC_STRUCTURE_FILTER InpSwingBull=SMC_ALL;
input color InpSwingBullColor=C'8,153,129';
input ENUM_SMC_STRUCTURE_FILTER InpSwingBear=SMC_ALL;
input color InpSwingBearColor=C'242,54,69';
input int InpSwingLabelSize=9;
input bool InpShowSwingPoints=false;
input int InpSwingLength=50;
input bool InpShowStrongWeak=true;

input group "Order Blocks"
input bool InpShowInternalOB=true;
input int InpInternalOBCount=5;
input bool InpShowSwingOB=false;
input int InpSwingOBCount=5;
input ENUM_SMC_FILTER InpOBFilter=SMC_ATR;
input ENUM_SMC_MITIGATION InpOBMitigation=SMC_HIGH_LOW;
input color InpInternalBullOB=C'49,121,245';
input color InpInternalBearOB=C'247,124,128';
input color InpSwingBullOB=C'24,72,204';
input color InpSwingBearOB=C'178,40,51';

input group "Equal Highs / Lows"
input bool InpShowEqual=true;
input int InpEqualBars=3;
input double InpEqualThreshold=0.10;
input int InpEqualLabelSize=8;

input group "Fair Value Gaps"
input bool InpShowFVG=false;
input bool InpFVGAutoThreshold=true;
input ENUM_TIMEFRAMES InpFVGTimeframe=PERIOD_CURRENT;
input color InpBullFVGColor=C'0,255,104';
input color InpBearFVGColor=C'255,0,8';
input int InpFVGExtendBars=1;

input group "Highs & Lows MTF"
input bool InpShowDaily=false;
input ENUM_LINE_STYLE InpDailyStyle=STYLE_SOLID;
input color InpDailyColor=clrRoyalBlue;
input bool InpShowWeekly=false;
input ENUM_LINE_STYLE InpWeeklyStyle=STYLE_SOLID;
input color InpWeeklyColor=clrRoyalBlue;
input bool InpShowMonthly=false;
input ENUM_LINE_STYLE InpMonthlyStyle=STYLE_SOLID;
input color InpMonthlyColor=clrRoyalBlue;

input group "Premium & Discount Zones"
input bool InpShowPremiumDiscount=false;
input color InpPremiumColor=clrTomato;
input color InpEquilibriumColor=clrGray;
input color InpDiscountColor=clrMediumSeaGreen;

input group "Alerts"
input bool InpEnableAlerts=false;
input bool InpAlertPopup=true;
input bool InpAlertPush=false;
input bool InpAlertEmail=false;

//--- internal structures
struct PivotData { double current; double previous; bool crossed; datetime t; int index; };
struct OBData { double hi,lo; datetime t; int bias; bool internal; };
struct GapData { double hi,lo; datetime left; int bias; };

PivotData gSwingHigh,gSwingLow,gInternalHigh,gInternalLow,gEqualHigh,gEqualLow;
OBData gOBs[];
GapData gGaps[];
int gSwingBias=0,gInternalBias=0;
double gTrailHigh=0,gTrailLow=0;
datetime gTrailHighTime=0,gTrailLowTime=0,gLastAlertBar=0;
string PREFIX="MUH_SMC_";
bool gSuppressAlerts=false;

//--- helpers
color BullColor(){ return (InpStyle==SMC_MONOCHROME ? clrSilver : InpSwingBullColor); }
color BearColor(){ return (InpStyle==SMC_MONOCHROME ? clrDimGray : InpSwingBearColor); }
color WithAlpha(color c,uchar alpha){ return (color)ColorToARGB(c,alpha); }
string SafeName(string s){ return PREFIX+s; }
void DeleteByPrefix(string pfx)
{
   for(int i=ObjectsTotal(0,0,-1)-1;i>=0;i--){ string n=ObjectName(0,i,0,-1); if(StringFind(n,pfx)==0) ObjectDelete(0,n); }
}
void PutText(string name,datetime t,double price,string txt,color clr,int size=8,ENUM_ANCHOR_POINT anchor=ANCHOR_LEFT)
{
   name=SafeName(name);
   if(ObjectFind(0,name)<0) ObjectCreate(0,name,OBJ_TEXT,0,t,price);
   ObjectMove(0,name,0,t,price); ObjectSetString(0,name,OBJPROP_TEXT,txt);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clr); ObjectSetInteger(0,name,OBJPROP_FONTSIZE,size);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,anchor); ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
}
void PutLine(string name,datetime t1,double p1,datetime t2,double p2,color clr,ENUM_LINE_STYLE style=STYLE_SOLID,int width=1)
{
   name=SafeName(name);
   if(ObjectFind(0,name)<0) ObjectCreate(0,name,OBJ_TREND,0,t1,p1,t2,p2);
   ObjectMove(0,name,0,t1,p1); ObjectMove(0,name,1,t2,p2);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clr); ObjectSetInteger(0,name,OBJPROP_STYLE,style);
   ObjectSetInteger(0,name,OBJPROP_WIDTH,width); ObjectSetInteger(0,name,OBJPROP_RAY_RIGHT,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
}
void PutRect(string name,datetime t1,double top,datetime t2,double bottom,color clr,bool back=true)
{
   name=SafeName(name);
   if(ObjectFind(0,name)<0) ObjectCreate(0,name,OBJ_RECTANGLE,0,t1,top,t2,bottom);
   ObjectMove(0,name,0,t1,top); ObjectMove(0,name,1,t2,bottom);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clr); ObjectSetInteger(0,name,OBJPROP_FILL,true);
   ObjectSetInteger(0,name,OBJPROP_BACK,back); ObjectSetInteger(0,name,OBJPROP_STYLE,STYLE_SOLID);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
}
void FireAlert(string msg)
{
   if(gSuppressAlerts || !InpEnableAlerts) return;
   if(InpAlertPopup) Alert("SMC | ",_Symbol," | ",msg);
   if(InpAlertPush) SendNotification("SMC | "+_Symbol+" | "+msg);
   if(InpAlertEmail) SendMail("SMC Alert - "+_Symbol,msg);
}
void DrawStructure(string key,datetime t,double price,string tag,color clr,int width)
{
   datetime now=iTime(_Symbol,_Period,0); if(now==0) now=TimeCurrent();
   PutLine(key+"_line",t,price,now,price,clr,STYLE_SOLID,width);
   PutText(key+"_label",t+(now-t)/2,price,tag,clr,width+1,ANCHOR_CENTER);
}
void AddOB(datetime t,double hi,double lo,int bias,bool internal)
{
   int n=ArraySize(gOBs); if(n>=100){ ArrayResize(gOBs,n-1); n=ArraySize(gOBs); }
   ArrayResize(gOBs,n+1); for(int i=n;i>0;i--) gOBs[i]=gOBs[i-1];
   gOBs[0].t=t; gOBs[0].hi=hi; gOBs[0].lo=lo; gOBs[0].bias=bias; gOBs[0].internal=internal;
}
void UpdateOrderBlocks(const MqlRates &r[],int total)
{
   double mitBear=(InpOBMitigation==SMC_CLOSE ? r[1].close : r[1].high);
   double mitBull=(InpOBMitigation==SMC_CLOSE ? r[1].close : r[1].low);
   for(int i=ArraySize(gOBs)-1;i>=0;i--)
   {
      bool removed=(gOBs[i].bias<0 && mitBear>gOBs[i].hi) || (gOBs[i].bias>0 && mitBull<gOBs[i].lo);
      if(removed){ if(gOBs[i].internal) FireAlert(gOBs[i].bias>0?"Bullish Internal OB Breakout":"Bearish Internal OB Breakout"); else FireAlert(gOBs[i].bias>0?"Bullish Swing OB Breakout":"Bearish Swing OB Breakout");
         for(int j=i;j<ArraySize(gOBs)-1;j++) gOBs[j]=gOBs[j+1]; ArrayResize(gOBs,ArraySize(gOBs)-1); }
   }
   datetime right=r[0].time+PeriodSeconds(_Period)*500;
   int drawnInternal=0,drawnSwing=0;
   for(int i=0;i<ArraySize(gOBs);i++)
   {
      if(gOBs[i].internal && (!InpShowInternalOB || drawnInternal>=InpInternalOBCount)) continue;
      if(!gOBs[i].internal && (!InpShowSwingOB || drawnSwing>=InpSwingOBCount)) continue;
      color c;
      if(gOBs[i].internal) c=(gOBs[i].bias>0?InpInternalBullOB:InpInternalBearOB); else c=(gOBs[i].bias>0?InpSwingBullOB:InpSwingBearOB);
      PutRect("ob_"+(string)i,gOBs[i].t,gOBs[i].hi,right,gOBs[i].lo,WithAlpha(c,51),true);
      if(gOBs[i].internal) drawnInternal++; else drawnSwing++;
   }
}

// Detect a confirmed pivot at shift+len using the same left/right-window concept.
bool IsPivotHigh(const MqlRates &r[],int total,int shift,int len)
{
   if(shift+len>=total || shift-len<0) return false; double v=r[shift].high;
   for(int k=1;k<=len;k++) if(r[shift+k].high>=v || r[shift-k].high>v) return false; return true;
}
bool IsPivotLow(const MqlRates &r[],int total,int shift,int len)
{
   if(shift+len>=total || shift-len<0) return false; double v=r[shift].low;
   for(int k=1;k<=len;k++) if(r[shift+k].low<=v || r[shift-k].low<v) return false; return true;
}
double ATRAt(const MqlRates &r[],int total,int shift,int period=200)
{
   int end=MathMin(total-1,shift+period); if(end<=shift) return _Point*10; double sum=0; int n=0;
   for(int i=shift;i<end;i++){ double tr=MathMax(r[i].high-r[i].low,MathMax(MathAbs(r[i].high-r[i+1].close),MathAbs(r[i].low-r[i+1].close))); sum+=tr; n++; }
   return (n>0?sum/n:_Point*10);
}
void ProcessPivot(PivotData &p,const MqlRates &r[],int total,int len,bool internal,bool detectHigh,bool equalCheck=false)
{
   int sh=len;
   bool isHigh=detectHigh;
   if(isHigh ? !IsPivotHigh(r,total,sh,len) : !IsPivotLow(r,total,sh,len)) return; double val=(isHigh?r[sh].high:r[sh].low); datetime pt=r[sh].time;
   if(equalCheck)
   {
      if(p.current>0 && MathAbs(p.current-val)<=InpEqualThreshold*ATRAt(r,total,sh))
      {
         string tag=isHigh?"EQH":"EQL"; color c=isHigh?BearColor():BullColor();
         PutLine("equal_"+tag+"_"+(string)pt,p.t,p.current,r[0].time,val,c,STYLE_DOT,1);
         PutText("equal_lbl_"+tag+"_"+(string)pt,r[0].time,val,tag,c,InpEqualLabelSize,ANCHOR_LEFT);
         FireAlert(isHigh?"Equal Highs detected":"Equal Lows detected");
      }
   }
   p.previous=p.current; p.current=val; p.crossed=false; p.t=pt; p.index=sh;
   if(!internal && !equalCheck && InpShowSwingPoints)
   {
      string tag=isHigh?(val>p.previous?"HH":"LH"):(val<p.previous?"LL":"HL");
      PutText("swingpt_"+(string)pt,pt,val,tag,isHigh?BearColor():BullColor(),8,isHigh?ANCHOR_LOWER:ANCHOR_UPPER);
   }
}
void CheckBreak(PivotData &p,const MqlRates &r[],int total,bool internal,bool isHigh)
{
   if(p.current<=0 || p.crossed) return;
   bool crossed=(isHigh ? r[1].close>p.current && r[2].close<=p.current : r[1].close<p.current && r[2].close>=p.current);
   if(!crossed) return;
   int bias=(internal?gInternalBias:gSwingBias); string tag=(bias==(isHigh?-1:1)?"CHoCH":"BOS");
   color c=(isHigh?(internal?InpInternalBullColor:InpSwingBullColor):(internal?InpInternalBearColor:InpSwingBearColor));
   bool allowed=true; ENUM_SMC_STRUCTURE_FILTER f=(internal?(isHigh?InpInternalBull:InpInternalBear):(isHigh?InpSwingBull:InpSwingBear));
   if((internal&&!InpShowInternals)||(!internal&&!InpShowSwingStructure)) allowed=false;
   if(f==SMC_BOS && tag!="BOS") allowed=false; if(f==SMC_CHOCH && tag!="CHoCH") allowed=false;
   if(allowed) DrawStructure((internal?"internal":"swing")+string(isHigh?"_bull_":"_bear_")+(string)r[1].time,r[p.index].time,p.current,tag,c,internal?1:2);
   p.crossed=true;
   if(internal) gInternalBias=(isHigh?1:-1); else gSwingBias=(isHigh?1:-1);
   string alertName=(internal?"Internal ":"")+(isHigh?"Bullish ":"Bearish ")+tag; FireAlert(alertName+" formed");
   if((internal&&InpShowInternalOB)||(!internal&&InpShowSwingOB))
   {
      int best=-1; double extreme=(isHigh?-DBL_MAX:DBL_MAX); int start=MathMin(p.index,total-2);
      for(int k=1;k<=start;k++){ if(isHigh && r[k].high>extreme){extreme=r[k].high;best=k;} if(!isHigh&&r[k].low<extreme){extreme=r[k].low;best=k;} }
      if(best>0) AddOB(r[best].time,r[best].high,r[best].low,isHigh?1:-1,internal);
   }
}
void DrawMTF(ENUM_TIMEFRAMES tf,string key,bool show,color c,ENUM_LINE_STYLE style)
{
   if(!show) { ObjectDelete(0,SafeName(key+"_H")); ObjectDelete(0,SafeName(key+"_L")); ObjectDelete(0,SafeName(key+"_HT")); ObjectDelete(0,SafeName(key+"_LT")); return; }
   if(PeriodSeconds(_Period)>PeriodSeconds(tf)) return;
   MqlRates htf[]; ArraySetAsSeries(htf,true); if(CopyRates(_Symbol,tf,1,2,htf)<1) return;
   datetime left=htf[0].time, right=iTime(_Symbol,_Period,0)+PeriodSeconds(_Period)*25;
   PutLine(key+"_H",left,htf[0].high,right,htf[0].high,c,style,1); PutLine(key+"_L",left,htf[0].low,right,htf[0].low,c,style,1);
   PutText(key+"_HT",right,htf[0].high,"P"+key+"H",c,8,ANCHOR_LEFT); PutText(key+"_LT",right,htf[0].low,"P"+key+"L",c,8,ANCHOR_LEFT);
}
void ProcessFVG(const MqlRates &r[],int total)
{
   if(!InpShowFVG) return;
   ENUM_TIMEFRAMES tf=(InpFVGTimeframe==PERIOD_CURRENT?_Period:InpFVGTimeframe);
   MqlRates x[]; ArraySetAsSeries(x,true); if(CopyRates(_Symbol,tf,0,5,x)<5) return;
   double avg=MathAbs(x[1].close-x[1].open)/MathMax(x[1].open,_Point);
   bool bull=x[1].low>x[3].high && x[1].close>x[3].high;
   bool bear=x[1].high<x[3].low && x[1].close<x[3].low;
   if(InpFVGAutoThreshold){ bull=bull && avg>0.0001; bear=bear && avg>0.0001; }
   if(bull||bear)
   {
      int n=ArraySize(gGaps); ArrayResize(gGaps,n+1); gGaps[n].bias=(bull?1:-1); gGaps[n].hi=(bull?x[1].low:x[3].low); gGaps[n].lo=(bull?x[3].high:x[1].high); gGaps[n].left=x[3].time;
      FireAlert(bull?"Bullish FVG formed":"Bearish FVG formed");
   }
   datetime right=TimeCurrent()+PeriodSeconds(_Period)*MathMax(1,InpFVGExtendBars+10);
   for(int i=ArraySize(gGaps)-1;i>=0;i--)
   {
      bool filled=(gGaps[i].bias>0?r[1].low<gGaps[i].lo:r[1].high>gGaps[i].hi);
      if(filled){ ObjectDelete(0,SafeName("fvg_"+(string)i)); for(int j=i;j<ArraySize(gGaps)-1;j++)gGaps[j]=gGaps[j+1]; ArrayResize(gGaps,ArraySize(gGaps)-1); continue; }
      color c=(gGaps[i].bias>0?InpBullFVGColor:InpBearFVGColor); PutRect("fvg_"+(string)i,gGaps[i].left,gGaps[i].hi,right,gGaps[i].lo,WithAlpha(c,51),true);
   }
}
void DrawPremiumDiscount()
{
   if(!InpShowPremiumDiscount || gTrailHigh<=gTrailLow || gTrailLow<=0) return;
   datetime left=(gTrailHighTime<gTrailLowTime?gTrailHighTime:gTrailLowTime), right=TimeCurrent()+PeriodSeconds(_Period)*20;
   double range=gTrailHigh-gTrailLow, eq=(gTrailHigh+gTrailLow)/2.0;
   PutRect("premium",left,gTrailHigh,right,gTrailHigh-0.05*range,WithAlpha(InpPremiumColor,45),true);
   PutRect("equilibrium",left,eq+0.025*range,right,eq-0.025*range,WithAlpha(InpEquilibriumColor,45),true);
   PutRect("discount",left,gTrailLow+0.05*range,right,gTrailLow,WithAlpha(InpDiscountColor,45),true);
   PutText("premium_lbl",right,gTrailHigh,"Premium",InpPremiumColor,9);
   PutText("equilibrium_lbl",right,eq,"Equilibrium",InpEquilibriumColor,9);
   PutText("discount_lbl",right,gTrailLow,"Discount",InpDiscountColor,9);
}

int OnInit()
{
   IndicatorSetString(INDICATOR_SHORTNAME,"Smart Money Concepts [LuxAlgo] - MT5 | Majid ul Hassan");
   ArrayResize(gOBs,0); ArrayResize(gGaps,0);
   return INIT_SUCCEEDED;
}
void OnDeinit(const int reason){ DeleteByPrefix(PREFIX); }

//--- Historical replay helpers. Rates are series arrays: index 0 is newest.
bool ReplayPivotHigh(const MqlRates &r[],int total,int candidate,int len)
{
   if(candidate-len<0 || candidate+len>=total) return false;
   double v=r[candidate].high;
   for(int k=1;k<=len;k++) if(r[candidate-k].high>=v || r[candidate+k].high>v) return false;
   return true;
}
bool ReplayPivotLow(const MqlRates &r[],int total,int candidate,int len)
{
   if(candidate-len<0 || candidate+len>=total) return false;
   double v=r[candidate].low;
   for(int k=1;k<=len;k++) if(r[candidate-k].low<=v || r[candidate+k].low<v) return false;
   return true;
}
void ReplaySetPivot(PivotData &p,const MqlRates &r[],int candidate,bool highPivot)
{
   p.previous=p.current;
   p.current=(highPivot?r[candidate].high:r[candidate].low);
   p.crossed=false; p.t=r[candidate].time; p.index=candidate;
}
void ReplayDrawStructureAt(string key,datetime pivotTime,datetime eventTime,double price,string tag,color clr,int width,ENUM_LINE_STYLE style)
{
   // Pine uses dashed lines for internal structure and solid lines for swing structure.
   PutLine(key+"_line",pivotTime,price,eventTime,price,clr,style,width);
   PutText(key+"_label",pivotTime+(eventTime-pivotTime)/2,price,tag,clr,width+1,ANCHOR_CENTER);
}

// Reproduce LuxAlgo's volatility-adjusted parsed candle extremes used by OB selection.
double OBVolatilityAt(const MqlRates &r[],int total,int shift)
{
   if(InpOBFilter==SMC_ATR) return ATRAt(r,total,shift,200);
   // Pine's RANGE option uses cumulative mean true range from the chart's first bar.
   double sum=0.0; int count=0;
   for(int j=total-2;j>=shift;j--)
   {
      double tr=MathMax(r[j].high-r[j].low,MathMax(MathAbs(r[j].high-r[j+1].close),MathAbs(r[j].low-r[j+1].close)));
      sum+=tr; count++;
   }
   return (count>0 ? sum/count : _Point*10);
}
double ParsedHighAt(const MqlRates &r[],int total,int shift)
{
   double volatility=OBVolatilityAt(r,total,shift);
   bool highVolatility=(r[shift].high-r[shift].low)>=2.0*volatility;
   return (highVolatility ? r[shift].low : r[shift].high);
}
double ParsedLowAt(const MqlRates &r[],int total,int shift)
{
   double volatility=OBVolatilityAt(r,total,shift);
   bool highVolatility=(r[shift].high-r[shift].low)>=2.0*volatility;
   return (highVolatility ? r[shift].high : r[shift].low);
}
void ReplayStructureBreak(PivotData &p,const MqlRates &r[],int i,bool internal,bool highPivot)
{
   if(p.current<=0 || p.crossed || i+1>=ArraySize(r)) return;
   bool crossed=(highPivot ? (r[i].close>p.current && r[i+1].close<=p.current)
                           : (r[i].close<p.current && r[i+1].close>=p.current));
   if(!crossed) return;
   int oldBias=(internal?gInternalBias:gSwingBias);
   string tag=(oldBias==(highPivot?-1:1) ? "CHoCH" : "BOS");
   bool bullish=highPivot;
   color c=(internal ? (bullish?InpInternalBullColor:InpInternalBearColor)
                     : (bullish?InpSwingBullColor:InpSwingBearColor));
   ENUM_SMC_STRUCTURE_FILTER filter=(internal ? (bullish?InpInternalBull:InpInternalBear)
                                                : (bullish?InpSwingBull:InpSwingBear));
   bool visible=(internal?InpShowInternals:InpShowSwingStructure);
   if(visible && (filter==SMC_ALL || (filter==SMC_BOS && tag=="BOS") || (filter==SMC_CHOCH && tag=="CHoCH")))
   {
      string key=(internal?"hist_int_":"hist_swing_")+(bullish?"bull_":"bear_")+(string)r[i].time;
      ReplayDrawStructureAt(key,p.t,r[i].time,p.current,tag,c,internal?1:2,internal?STYLE_DASH:STYLE_SOLID);
   }
   p.crossed=true;
   if(internal) gInternalBias=(bullish?1:-1); else gSwingBias=(bullish?1:-1);
   FireAlert((internal?"Internal ":"")+(bullish?"Bullish ":"Bearish ")+tag+" formed");
   if((internal&&InpShowInternalOB)||(!internal&&InpShowSwingOB))
   {
      int best=-1; double extreme=(bullish?DBL_MAX:-DBL_MAX);
      // LuxAlgo stores parsed (volatility-adjusted) candle extremes, not raw candle wicks.
      // The source selects the minimum parsed low for bullish OBs and maximum parsed high
      // for bearish OBs from the pivot-to-break interval.
      for(int k=p.index-1;k>=i;k--)
      {
         if(bullish)
         {
            double candidate=ParsedLowAt(r,ArraySize(r),k);
            if(candidate<extreme){extreme=candidate;best=k;}
         }
         else
         {
            double candidate=ParsedHighAt(r,ArraySize(r),k);
            if(candidate>extreme){extreme=candidate;best=k;}
         }
      }
      if(best>=0) AddOB(r[best].time,ParsedHighAt(r,ArraySize(r),best),ParsedLowAt(r,ArraySize(r),best),bullish?1:-1,internal);
   }
}
void ReplayEqual(PivotData &p,const MqlRates &r[],int candidate,bool highPivot)
{
   double value=(highPivot?r[candidate].high:r[candidate].low);
   if(p.current>0 && MathAbs(p.current-value)<=InpEqualThreshold*ATRAt(r,ArraySize(r),candidate))
   {
      string tag=(highPivot?"EQH":"EQL"); color c=(highPivot?BearColor():BullColor());
      string key="hist_equal_"+tag+"_"+(string)r[candidate].time;
      PutLine(key+"_line",p.t,p.current,r[candidate].time,value,c,STYLE_DOT,1);
      PutText(key+"_text",r[candidate].time,value,tag,c,InpEqualLabelSize,ANCHOR_CENTER);
      FireAlert(highPivot?"Equal Highs detected":"Equal Lows detected");
   }
   ReplaySetPivot(p,r,candidate,highPivot);
}
void ReplayFVG(const MqlRates &r[],int total,int i)
{
   if(!InpShowFVG || i+2>=total) return;
   bool bull=(r[i].low>r[i+2].high && r[i].close>r[i+2].high);
   bool bear=(r[i].high<r[i+2].low && r[i].close<r[i+2].low);
   if(!bull && !bear) return;
   double gap=(bull?r[i].low-r[i+2].high:r[i+2].low-r[i].high);
   double threshold=0;
   if(InpFVGAutoThreshold)
   {
      double tr=(r[i].high-r[i].low);
      threshold=(r[i].close!=0 ? (tr/MathAbs(r[i].close))*0.0001 : 0);
   }
   if(InpFVGAutoThreshold && gap<=threshold) return;
   string key="hist_fvg_"+(string)r[i].time;
   datetime right=r[0].time+PeriodSeconds(_Period)*MathMax(1,InpFVGExtendBars+10);
   color c=(bull?InpBullFVGColor:InpBearFVGColor);
   PutRect(key,r[i+2].time,(bull?r[i].low:r[i+2].low),right,(bull?r[i+2].high:r[i].high),WithAlpha(c,70),true);
   FireAlert(bull?"Bullish FVG formed":"Bearish FVG formed");
}

int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],const double &open[],const double &high[],const double &low[],const double &close[],const long &tick_volume[],const long &volume[],const int &spread[])
{
   int maxLen=MathMax(InpSwingLength,MathMax(5,InpEqualBars));
   if(rates_total<MathMax(maxLen*2+10,220)) return 0;
   // Rebuild a bounded history window deterministically. This is essential: processing only
   // the latest pivot (the previous version) cannot reproduce historical BOS/CHoCH markings.
   int request=MathMin(rates_total,2500);
   MqlRates r[]; ArraySetAsSeries(r,true);
   int copied=CopyRates(_Symbol,_Period,0,request,r);
   if(copied<maxLen*2+10) return prev_calculated;

   gSuppressAlerts=true;
   DeleteByPrefix(PREFIX);
   ArrayResize(gOBs,0); ArrayResize(gGaps,0);
   ZeroMemory(gSwingHigh); ZeroMemory(gSwingLow); ZeroMemory(gInternalHigh); ZeroMemory(gInternalLow);
   ZeroMemory(gEqualHigh); ZeroMemory(gEqualLow);
   gSwingBias=0; gInternalBias=0;
   gTrailHigh=r[copied-1].high; gTrailLow=r[copied-1].low;
   gTrailHighTime=r[copied-1].time; gTrailLowTime=r[copied-1].time;

   // Replay bars oldest -> newest, confirming each pivot only after its right-side bars exist.
   for(int i=copied-maxLen-1;i>=1;i--)
   {
      int swingCandidate=i+InpSwingLength;
      if(ReplayPivotHigh(r,copied,swingCandidate,InpSwingLength))
      {
         ReplaySetPivot(gSwingHigh,r,swingCandidate,true);
         if(InpShowSwingPoints)
         {
            string tag=(gSwingHigh.previous>0 && gSwingHigh.current>gSwingHigh.previous?"HH":"LH");
            PutText("hist_swingpoint_hi_"+(string)r[swingCandidate].time,r[swingCandidate].time,gSwingHigh.current,tag,BearColor(),8,ANCHOR_LOWER);
         }
         gTrailHigh=gSwingHigh.current; gTrailHighTime=gSwingHigh.t;
      }
      if(ReplayPivotLow(r,copied,swingCandidate,InpSwingLength))
      {
         ReplaySetPivot(gSwingLow,r,swingCandidate,false);
         if(InpShowSwingPoints)
         {
            string tag=(gSwingLow.previous>0 && gSwingLow.current<gSwingLow.previous?"LL":"HL");
            PutText("hist_swingpoint_lo_"+(string)r[swingCandidate].time,r[swingCandidate].time,gSwingLow.current,tag,BullColor(),8,ANCHOR_UPPER);
         }
         gTrailLow=gSwingLow.current; gTrailLowTime=gSwingLow.t;
      }
      int internalCandidate=i+5;
      if(ReplayPivotHigh(r,copied,internalCandidate,5)) ReplaySetPivot(gInternalHigh,r,internalCandidate,true);
      if(ReplayPivotLow(r,copied,internalCandidate,5)) ReplaySetPivot(gInternalLow,r,internalCandidate,false);
      if(InpShowEqual)
      {
         int eqCandidate=i+InpEqualBars;
         if(ReplayPivotHigh(r,copied,eqCandidate,InpEqualBars)) ReplayEqual(gEqualHigh,r,eqCandidate,true);
         if(ReplayPivotLow(r,copied,eqCandidate,InpEqualBars)) ReplayEqual(gEqualLow,r,eqCandidate,false);
      }
      ReplayStructureBreak(gInternalHigh,r,i,true,true);
      ReplayStructureBreak(gInternalLow,r,i,true,false);
      ReplayStructureBreak(gSwingHigh,r,i,false,true);
      ReplayStructureBreak(gSwingLow,r,i,false,false);
      ReplayFVG(r,copied,i);
   }

   // Keep only configured OB counts and remove mitigated blocks before drawing.
   UpdateOrderBlocks(r,copied);
   if(InpShowStrongWeak)
   {
      datetime rt=r[0].time+PeriodSeconds(_Period)*20;
      PutLine("strongweak_hi",gTrailHighTime,gTrailHigh,rt,gTrailHigh,BearColor());
      PutLine("strongweak_lo",gTrailLowTime,gTrailLow,rt,gTrailLow,BullColor());
      PutText("strongweak_hitxt",rt,gTrailHigh,(gSwingBias<0?"Strong High":"Weak High"),BearColor(),8);
      PutText("strongweak_lotxt",rt,gTrailLow,(gSwingBias>0?"Strong Low":"Weak Low"),BullColor(),8);
   }
   DrawPremiumDiscount();
   DrawMTF(PERIOD_D1,"D",InpShowDaily,InpDailyColor,InpDailyStyle);
   DrawMTF(PERIOD_W1,"W",InpShowWeekly,InpWeeklyColor,InpWeeklyStyle);
   DrawMTF(PERIOD_MN1,"M",InpShowMonthly,InpMonthlyColor,InpMonthlyStyle);
   if(InpColorCandles)
   {
      ChartSetInteger(0,CHART_COLOR_CANDLE_BULL,BullColor());
      ChartSetInteger(0,CHART_COLOR_CANDLE_BEAR,BearColor());
   }
   ChartRedraw(0);
   gSuppressAlerts=false;
   return rates_total;
}
//+------------------------------------------------------------------+
//| Alert mapping implemented: internal/swing BOS & CHoCH, order     |
//| block mitigation, EQH/EQL and bullish/bearish FVG.               |
//| Note: MT5 chart rendering and Pine's realtime execution model     |
//| differ; validate behavior on a demo chart before relying on it.   |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| FairValueGaps.mq5                                               |
//| Copyright 2026 gepabene                                       |
//| iCustom buffer indices: 0 state, 1 top, 2 bottom, 3 direction. |
//| State: 0 none, 1 active, 2 touched, 3 mitigated.              |
//| Direction: +1 bullish, -1 bearish, 0 none.                    |
//| Values are written on the candle-3 bar.                       |
//| Zones evicted by InpMaxZones keep their last buffer state.    |
//| Example (all input defaults used):                             |
//| int h = iCustom(_Symbol, _Period, "FairValueGaps");           |
//| double values[1]; if(h != INVALID_HANDLE)                        |
//|   { CopyBuffer(h, 0, 1, 1, values); IndicatorRelease(h); }      |
//+------------------------------------------------------------------+
#property copyright "gepabene"
#property link      "https://www.mql5.com/en/users/gepabene"
#property description "Detects and tracks bullish and bearish fair value gaps."
#property version   "1.00"
#property indicator_chart_window
#property indicator_buffers 4
#property indicator_plots 4
#property indicator_label1 "State"
#property indicator_type1 DRAW_NONE
#property indicator_label2 "Top"
#property indicator_type2 DRAW_NONE
#property indicator_label3 "Bottom"
#property indicator_type3 DRAW_NONE
#property indicator_label4 "Direction"
#property indicator_type4 DRAW_NONE

enum ENUM_MIN_SIZE_MODE { MIN_POINTS, MIN_ATR_FRACTION };
enum ENUM_MITIGATION { MIT_TOUCH, MIT_FULL_FILL };
input ENUM_MIN_SIZE_MODE InpMinSizeMode=MIN_POINTS;
input double InpMinSize=0.0;
input int InpAtrPeriod=14;
input ENUM_MITIGATION InpMitigation=MIT_FULL_FILL;
input color InpBullColor=clrLimeGreen;
input color InpBearColor=clrTomato;
input color InpMitigatedColor=clrGray;
input bool InpShowMitigated=true;
input int InpMaxZones=100;
input int InpHistoryBars=3000;

double StateBuffer[], TopBuffer[], BottomBuffer[], DirectionBuffer[];
struct Zone
  {
   datetime created;
   datetime start;
   datetime mitigated;
   double top;
   double bottom;
   int direction;
   int state;
   string name;
  };
Zone zones[];
int zone_count=0;
int atr_handle=INVALID_HANDLE;
datetime last_closed=0;
bool creation_error_logged=false;
string object_prefix;

int FindShift(const datetime &times[],const int count,const datetime target)
  {
   int left=0, right=count-1;
   while(left<=right)
     {
      int mid=left+(right-left)/2;
      if(times[mid]==target) return mid;
      if(times[mid]>target) left=mid+1;
      else right=mid-1;
     }
   return -1;
  }

void DrawZone(const int index,const datetime right_edge)
  {
   if(zones[index].state==3 && !InpShowMitigated)
     {
      ObjectDelete(0,zones[index].name);
      return;
     }
   datetime end_time=(zones[index].state==3 ? zones[index].mitigated : right_edge);
   if(ObjectFind(0,zones[index].name)<0)
     {
      if(!ObjectCreate(0,zones[index].name,OBJ_RECTANGLE,0,zones[index].start,zones[index].top,end_time,zones[index].bottom))
        {
         if(!creation_error_logged)
           {
            Print("FairValueGaps: ObjectCreate failed, error ",GetLastError());
            creation_error_logged=true;
           }
         return;
        }
     }
   ObjectMove(0,zones[index].name,0,zones[index].start,zones[index].top);
   ObjectMove(0,zones[index].name,1,end_time,zones[index].bottom);
   color zone_color=(zones[index].state==3 ? InpMitigatedColor : (zones[index].direction==1 ? InpBullColor : InpBearColor));
   ObjectSetInteger(0,zones[index].name,OBJPROP_COLOR,(long)zone_color);
   ObjectSetInteger(0,zones[index].name,OBJPROP_FILL,(long)true);
   ObjectSetInteger(0,zones[index].name,OBJPROP_BACK,(long)true);
   ObjectSetInteger(0,zones[index].name,OBJPROP_SELECTABLE,(long)false);
   ObjectSetInteger(0,zones[index].name,OBJPROP_HIDDEN,(long)true);
  }

void UpdateZones(const int shift,const int rates_total,const datetime &time[],const double &high[],const double &low[])
  {
   for(int z=0;z<zone_count;z++)
     {
      if(zones[z].state==3) continue;
      bool touched=(zones[z].direction==1 ? low[shift]<=zones[z].top : high[shift]>=zones[z].bottom);
      bool filled=(zones[z].direction==1 ? low[shift]<=zones[z].bottom : high[shift]>=zones[z].top);
      int new_state=zones[z].state;
      if((InpMitigation==MIT_TOUCH && touched) || (InpMitigation==MIT_FULL_FILL && filled)) new_state=3;
      else if(InpMitigation==MIT_FULL_FILL && touched) new_state=2;
      if(new_state!=zones[z].state)
        {
         zones[z].state=new_state;
         if(new_state==3) zones[z].mitigated=time[shift];
         int creation_shift=FindShift(time,rates_total,zones[z].created);
         if(creation_shift>=0) StateBuffer[creation_shift]=(double)new_state;
        }
     }
  }

void AddZone(const int shift,const datetime &time[],const double top,const double bottom,const int direction)
  {
   if(zone_count==InpMaxZones)
     {
      ObjectDelete(0,zones[0].name);
      for(int z=1;z<zone_count;z++) zones[z-1]=zones[z];
      zone_count--;
     }
   int n=zone_count;
   zones[n].created=time[shift];
   zones[n].start=time[shift+2];
   zones[n].mitigated=0;
   zones[n].top=top;
   zones[n].bottom=bottom;
   zones[n].direction=direction;
   zones[n].state=1;
   zones[n].name=object_prefix+(direction==1 ? "B_" : "S_")+IntegerToString((long)time[shift]);
   zone_count++;
   StateBuffer[shift]=1.0;
   TopBuffer[shift]=top;
   BottomBuffer[shift]=bottom;
   DirectionBuffer[shift]=(double)direction;
  }

int OnInit()
  {
   zone_count=0;
   last_closed=0;
   creation_error_logged=false;
   object_prefix="FVGZ_"+IntegerToString(_Period)+"_";
   IndicatorSetString(INDICATOR_SHORTNAME,"Fair Value Gaps");
   if(!MathIsValidNumber(InpMinSize) || InpMinSize<0.0 || InpAtrPeriod<1 || InpAtrPeriod>500 || InpMaxZones<1 || InpMaxZones>5000 || InpHistoryBars<100 || InpHistoryBars>100000)
      return INIT_PARAMETERS_INCORRECT;
   if(!SetIndexBuffer(0,StateBuffer,INDICATOR_DATA) || !SetIndexBuffer(1,TopBuffer,INDICATOR_DATA) || !SetIndexBuffer(2,BottomBuffer,INDICATOR_DATA) || !SetIndexBuffer(3,DirectionBuffer,INDICATOR_DATA)) return INIT_FAILED;
   ArraySetAsSeries(StateBuffer,true);
   ArraySetAsSeries(TopBuffer,true);
   ArraySetAsSeries(BottomBuffer,true);
   ArraySetAsSeries(DirectionBuffer,true);
   PlotIndexSetDouble(0,PLOT_EMPTY_VALUE,EMPTY_VALUE);
   PlotIndexSetDouble(1,PLOT_EMPTY_VALUE,EMPTY_VALUE);
   PlotIndexSetDouble(2,PLOT_EMPTY_VALUE,EMPTY_VALUE);
   PlotIndexSetDouble(3,PLOT_EMPTY_VALUE,EMPTY_VALUE);
   if(ArrayResize(zones,InpMaxZones)!=InpMaxZones) return INIT_FAILED;
   atr_handle=iATR(_Symbol,_Period,InpAtrPeriod);
   if(atr_handle==INVALID_HANDLE) return INIT_FAILED;
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0,object_prefix);
   if(atr_handle!=INVALID_HANDLE) IndicatorRelease(atr_handle);
   ChartRedraw();
  }

int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],const double &open[],const double &high[],const double &low[],const double &close[],const long &tick_volume[],const long &volume[],const int &spread[])
  {
   ArraySetAsSeries(time,true);
   ArraySetAsSeries(high,true);
   ArraySetAsSeries(low,true);
   if(BarsCalculated(atr_handle)<rates_total) return 0;
   if(rates_total<4) return 0;
   bool reset=(prev_calculated==0 || last_closed==0);
   int previous_shift=-1;
   if(!reset)
     {
      previous_shift=FindShift(time,rates_total,last_closed);
      if(previous_shift<1) reset=true;
     }
   int oldest;
   if(reset) oldest=(int)MathMin(InpHistoryBars,rates_total-3);
   else oldest=previous_shift-1;
   double atr[];
   if(InpMinSizeMode==MIN_ATR_FRACTION && oldest>=1)
     {
      ArraySetAsSeries(atr,true);
      if(CopyBuffer(atr_handle,0,0,oldest+1,atr)!=oldest+1) return 0;
     }
   if(reset)
     {
      ArrayInitialize(StateBuffer,0.0);
      ArrayInitialize(TopBuffer,EMPTY_VALUE);
      ArrayInitialize(BottomBuffer,EMPTY_VALUE);
      ArrayInitialize(DirectionBuffer,0.0);
      ObjectsDeleteAll(0,object_prefix);
      zone_count=0;
     }
   else
     {
      for(int i=oldest;i>=0;i--)
        {
         StateBuffer[i]=0.0;
         TopBuffer[i]=EMPTY_VALUE;
         BottomBuffer[i]=EMPTY_VALUE;
         DirectionBuffer[i]=0.0;
        }
     }
   if(!reset && oldest==0) return rates_total;
   for(int i=oldest;i>=1;i--)
     {
      UpdateZones(i,rates_total,time,high,low);
      if(i+2>=rates_total) continue;
      double top=0.0,bottom=0.0;
      int direction=0;
      if(high[i+2]<low[i]) { top=low[i]; bottom=high[i+2]; direction=1; }
      else if(low[i+2]>high[i]) { top=low[i+2]; bottom=high[i]; direction=-1; }
      if(direction!=0)
        {
         double minimum=(InpMinSizeMode==MIN_POINTS ? InpMinSize*_Point : InpMinSize*atr[i]);
         if(top-bottom>=minimum) AddZone(i,time,top,bottom,direction);
        }
     }
   datetime right_edge=time[0]+(datetime)PeriodSeconds(_Period);
   for(int z=0;z<zone_count;z++) DrawZone(z,right_edge);
   last_closed=time[1];
   ChartRedraw();
   return rates_total;
  }

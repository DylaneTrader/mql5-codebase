//+------------------------------------------------------------------+
//|                                                WavesAutoTrend.mq5|
//|  MQL5 port of "Waves Auto Trend Indicator" (WATL)                |
//|  Original open source by idealfx (indofx-trader.net)             |
//+------------------------------------------------------------------+
#property copyright "WATL © Open Source"
#property link        "https://www.mql5.com/en/users/trendhunter"
#property version   "1.00"
#property description "Waves Auto Trend Indicator: wave pivots (semafors) and automatic trend lines."
#property description "Open source. Original author: idealfx."

#property indicator_chart_window
#property indicator_buffers 3
#property indicator_plots   3

#property indicator_label1  "High pivot"
#property indicator_type1   DRAW_ARROW
#property indicator_color1  clrRed
#property indicator_width1  1

#property indicator_label2  "Low pivot"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  clrDarkGoldenrod
#property indicator_width2  1

#property indicator_label3  "Lowest pivot"
#property indicator_type3   DRAW_ARROW
#property indicator_color3  clrBlueViolet
#property indicator_width3  1
//+------------------------------------------------------------------+
//| Input parameters                                                 |
//+------------------------------------------------------------------+
input int  High_period           =70;     // High period
input int  Low_period            =21;     // Low period
input int  Trigger_Sens          =2;      // Trigger sensitivity (points)
input bool ForecastHighTrendLine =true;   // Forecast high trend line
input bool StayLinesAfterDelete  =false;  // Keep lines after indicator removal
input bool ShowAuthorLabel       =true;   // Show author label on chart

input group "***** Semafor Drawing Adjustment"
input bool DrawHighPivotSemafor   =true;  // Draw high pivot semafor
input bool DrawLowPivotSemafor    =true;  // Draw low pivot semafor
input bool DrawLowestPivotSemafor =true;  // Draw lowest pivot semafor

input group "***** High Trend Lines Adjustment"
input bool            HTL_Draw                   =true;         // HTL: draw lines
input color           HTL_ResColor               =clrRed;       // HTL: resistance color
input color           HTL_SupColor               =clrMaroon;    // HTL: support color
input ENUM_LINE_STYLE HTL_Style                  =STYLE_DASH;   // HTL: line style
input int             HTL_Width                  =2;            // HTL: line width
input double          HTL_Ext                    =1.5;          // HTL: extension factor
input int             HTL_InMemory               =10;           // HTL: lines kept on chart
input int             HTL_MinPivotDifferentIgnore=5;            // HTL: min bars between pivots

input group "***** Low Trend Lines Adjustment"
input bool            LTL_Draw                   =true;         // LTL: draw lines
input color           LTL_ResColor               =clrGold;      // LTL: resistance color
input color           LTL_SupColor               =clrGoldenrod; // LTL: support color
input ENUM_LINE_STYLE LTL_Style                  =STYLE_SOLID;  // LTL: line style
input int             LTL_Width                  =1;            // LTL: line width
input double          LTL_Ext                    =1.5;          // LTL: extension factor
input int             LTL_InMemory               =30;           // LTL: lines kept on chart
input int             LTL_MinPivotDifferentIgnore=4;            // LTL: min bars between pivots

input group "***** High Semafor Adjustment"
input bool   HighPivotTextAlarm        =true;         // High pivot: text alert
input string HighPivotSoundAlarm       ="alert.wav";  // High pivot: sound file
input int    HighPivotSemaforDrawOffset=28;           // High pivot: arrow offset (points)
input int    HighSemaforSymbol         =142;          // High pivot: arrow code

input group "***** Low Semafor Adjustment"
input bool   LowPivotTextAlarm         =false;        // Low pivot: text alert
input string LowPivotSoundAlarm        ="";           // Low pivot: sound file
input int    LowPivotSemaforDrawOffset =18;           // Low pivot: arrow offset (points)
input int    LowSemaforSymbol          =141;          // Low pivot: arrow code

input group "***** Lowest Semafor Adjustment"
input int    LowestSemaforSymbol       =115;          // Lowest pivot: arrow code

input group "***** Forecast Trend Line Adjustment"
input color           FTL_Color=clrDeepPink;          // FTL: color
input ENUM_LINE_STYLE FTL_Style=STYLE_DASH;           // FTL: line style
input int             FTL_Width=2;                    // FTL: line width
input double          FTL_Ext  =1.05;                 // FTL: extension factor
//+------------------------------------------------------------------+
//| Constants                                                        |
//+------------------------------------------------------------------+
#define OBJ_PREFIX "WATL_"
#define FTL_NAME   "WATL_FTL"
#define LAB_NAME   "WATL_Label"
//+------------------------------------------------------------------+
//| Wave description                                                 |
//+------------------------------------------------------------------+
struct SWave
  {
   int               type;       // 1 - up wave (high pivot), 2 - down wave (low pivot)
   datetime          time_start; // wave start time
   datetime          time_end;   // wave end time
   double            price;      // pivot price
   int               bar;        // pivot bar shift at the moment of creation
   datetime          pivot_time; // pivot bar time
  };
//+------------------------------------------------------------------+
//| Trend line description                                           |
//+------------------------------------------------------------------+
struct SLine
  {
   datetime          time1;      // first point time
   double            price1;     // first point price
   datetime          time2;      // second point time
   double            price2;     // second point price
   int               type;       // 1 - resistance, 2 - support
   int               id;         // sequence number
  };
//+------------------------------------------------------------------+
//| Wave channel class                                               |
//+------------------------------------------------------------------+
class CWaveChannel
  {
public:
   int               m_fast;        // fast SMA period
   int               m_slow;        // slow LWMA period
   datetime          m_wave_start;  // current wave start time
   datetime          m_wave_new;    // new wave start time
   int               m_wave_type;   // current wave type
   bool              m_new_flag;    // new wave found on the last processed bar
   SWave             m_waves[];     // found waves
   string            m_names[];     // names of created trend lines
   SLine             m_pending[];   // trend lines waiting to be created
   color             m_color_res;   // resistance line color
   color             m_color_sup;   // support line color
   ENUM_LINE_STYLE   m_style;       // line style
   int               m_width;       // line width
   double            m_ext;         // extension factor
   int               m_in_memory;   // number of lines kept on chart
   int               m_min_ignore;  // minimal bars between pivots
   string            m_tag;         // object name tag
   int               m_counter;     // line counter

   void              Reset(void);
  };
//+------------------------------------------------------------------+
//| Clear the channel state                                          |
//+------------------------------------------------------------------+
void CWaveChannel::Reset(void)
  {
   m_wave_start=0;
   m_wave_new  =0;
   m_wave_type =-1;
   m_new_flag  =false;
   m_counter   =0;
   ArrayResize(m_waves,0);
   ArrayResize(m_names,0);
   ArrayResize(m_pending,0);
  }
//--- indicator buffers
double     BufHigh[];
double     BufLow[];
double     BufLowest[];
//--- global state
CWaveChannel *g_channels[3];
string     g_tf;
double     g_pow;
double     g_sens;
int        g_bars=0;
//--- series copies of price data
datetime   g_time[];
double     g_high[];
double     g_low[];
double     g_close[];
double     g_weighted[];
//--- processing state
datetime   g_done_time=0;
datetime   g_last_bar =0;
bool       g_history  =false;
//--- forecast trend line state
bool       g_ftl_on  =false;
datetime   g_ftl_time=0;
double     g_ftl_price=0.0;
int        g_ftl_type=0;
bool       g_ftl_req =false;
datetime   g_req_time=0;
double     g_req_price=0.0;
int        g_req_type=0;
//+------------------------------------------------------------------+
//| Get bar shift by time (binary search in series array)            |
//+------------------------------------------------------------------+
int BarShift(datetime time_value,bool exact)
  {
   if(g_bars<=0)
      return(-1);
//--- find the smallest index with time <= time_value
   int low =0;
   int high=g_bars;
   while(low<high)
     {
      int mid=(low+high)/2;
      if(g_time[mid]<=time_value)
         high=mid;
      else
         low=mid+1;
     }
   if(low>=g_bars)
      return(-1);
   if(exact && g_time[low]!=time_value)
      return(-1);
   return(low);
  }
//+------------------------------------------------------------------+
//| Simple moving average at the given shift                         |
//+------------------------------------------------------------------+
bool SmaAt(const double &src[],int shift,int period,double &out)
  {
   if(period<1 || shift<0 || shift+period>g_bars)
      return(false);
   double sum=0.0;
   for(int k=0; k<period; k++)
      sum+=src[shift+k];
   out=sum/period;
   return(true);
  }
//+------------------------------------------------------------------+
//| Linear weighted moving average at the given shift                |
//+------------------------------------------------------------------+
bool LwmaAt(const double &src[],int shift,int period,double &out)
  {
   if(period<1 || shift<0 || shift+period>g_bars)
      return(false);
   double sum=0.0;
   for(int k=0; k<period; k++)
      sum+=src[shift+k]*(period-k);
   out=sum/(period*(period+1)/2.0);
   return(true);
  }
//+------------------------------------------------------------------+
//| Wave type at the given shift                                     |
//| 0 - flat zone, 1 - fast above slow, 2 - fast below slow,         |
//| -1 - can not be calculated                                       |
//+------------------------------------------------------------------+
int WaveTypeAt(int fast,int slow,int shift)
  {
   double sma,lwma;
   if(!SmaAt(g_close,shift,fast,sma))
      return(-1);
   if(!LwmaAt(g_weighted,shift,slow,lwma))
      return(-1);
   double diff=(sma-lwma)*g_pow;
   if(MathAbs(diff)<=g_sens)
      return(0);
   if(diff>0.0)
      return(1);
   if(diff<0.0)
      return(2);
   return(-1);
  }
//+------------------------------------------------------------------+
//| Find the nearest flat zone starting from the shift               |
//+------------------------------------------------------------------+
double FindZeroFromShift(int fast,int slow,int &shift)
  {
   int max_period=MathMax(fast,slow);
   for(int k=0; shift+k<g_bars; k++)
     {
      if(shift+k+max_period>g_bars)
         break;
      if(WaveTypeAt(fast,slow,shift+k)==0)
        {
         shift+=k;
         return((double)g_time[shift]);
        }
     }
   return(-55555);
  }
//+------------------------------------------------------------------+
//| Find the nearest bar with a non-flat wave type                   |
//+------------------------------------------------------------------+
int FirstWaveFromShift(int fast,int slow,int &shift)
  {
   int max_period=MathMax(fast,slow);
   for(int k=0; shift+k<g_bars; k++)
     {
      if(shift+k+max_period>g_bars)
         break;
      int type=WaveTypeAt(fast,slow,shift+k);
      if(type>0)
        {
         shift+=k;
         return(type);
        }
     }
   return(-55555);
  }
//+------------------------------------------------------------------+
//| Find the start of the first wave                                 |
//+------------------------------------------------------------------+
void FindFirstWave(CWaveChannel *channel,int shift)
  {
   if(g_bars-shift<channel.m_slow*2)
      return;
   int type=WaveTypeAt(channel.m_fast,channel.m_slow,shift);
   int start_shift=shift;
   channel.m_wave_start=0;
   channel.m_wave_type =0;
//--- current bar already belongs to a wave
   if(type>0)
     {
      double zero=FindZeroFromShift(channel.m_fast,channel.m_slow,start_shift);
      if(zero<=0.0)
         return;
     }
   else
     {
      type=FirstWaveFromShift(channel.m_fast,channel.m_slow,start_shift);
      if(type<=0)
         return;
      double zero=FindZeroFromShift(channel.m_fast,channel.m_slow,start_shift);
      if(zero<=0.0)
         return;
     }
   channel.m_wave_start=g_time[start_shift];
   channel.m_wave_type =type;
  }
//+------------------------------------------------------------------+
//| Check whether a new wave has started on the bar                  |
//+------------------------------------------------------------------+
void FindNextWave(CWaveChannel *channel,int shift)
  {
   int type=WaveTypeAt(channel.m_fast,channel.m_slow,shift);
   if(channel.m_wave_start==0 || channel.m_wave_type<=0)
      return;
   if(type<=0 || type==channel.m_wave_type)
     {
      channel.m_wave_new=0;
      return;
     }
   channel.m_wave_new=g_time[shift];
  }
//+------------------------------------------------------------------+
//| Find the pivot time inside the finished wave                     |
//+------------------------------------------------------------------+
datetime FindPivot(datetime time_start,datetime time_end,int type)
  {
   if(type<1 || time_start==0 || time_end==0)
      return(0);
   int shift_start=BarShift(time_start,true);
   int shift_end  =BarShift(time_end,true);
   if(shift_start<0 || shift_end<0)
      return(0);
   int count=shift_start-shift_end+1;
   if(count<1)
      return(0);
   int best=shift_end;
//--- up wave: highest high
   if(type==1)
     {
      for(int i=shift_end; i<shift_end+count; i++)
         if(g_high[i]>g_high[best])
            best=i;
      return(g_time[best]);
     }
//--- down wave: lowest low
   if(type==2)
     {
      for(int i=shift_end; i<shift_end+count; i++)
         if(g_low[i]<g_low[best])
            best=i;
      return(g_time[best]);
     }
   return(0);
  }
//+------------------------------------------------------------------+
//| Add the finished wave to the channel                             |
//+------------------------------------------------------------------+
void AddWave(CWaveChannel *channel)
  {
   int total=ArraySize(channel.m_waves)+1;
   ArrayResize(channel.m_waves,total);
   SWave wave;
   wave.type      =channel.m_wave_type;
   wave.time_start=channel.m_wave_start;
   wave.time_end  =channel.m_wave_new;
   wave.price     =0.0;
   wave.bar       =0;
   wave.pivot_time=0;
   datetime pivot=FindPivot(channel.m_wave_start,channel.m_wave_new,channel.m_wave_type);
   if(pivot!=0)
     {
      int bar=BarShift(pivot,false);
      if(bar>=0)
        {
         wave.bar       =bar;
         wave.pivot_time=pivot;
         if(channel.m_wave_type==1)
            wave.price=g_high[bar];
         else
            if(channel.m_wave_type==2)
               wave.price=g_low[bar];
        }
     }
   channel.m_waves[total-1]=wave;
  }
//+------------------------------------------------------------------+
//| Calculate the extended end point of a trend line                 |
//+------------------------------------------------------------------+
void CountExtension(double ext,datetime time1,double price1,datetime time2,double price2,
                    datetime &time_ext,double &price_ext)
  {
   int shift1=BarShift(time1,false);
   int shift2=BarShift(time2,false);
   if(shift1<0 || shift2<0)
     {
      time_ext =time2;
      price_ext=price2;
      return;
     }
   int    diff =shift1-shift2;
   int    add  =(int)MathRound(diff*ext);
   double delta=MathAbs(price2-price1);
   if(add==0 || diff==0)
      price_ext=price2;
   else
      if(price2>price1)
         price_ext=NormalizeDouble(price2+add*delta/diff,_Digits);
      else
         if(price2<price1)
            price_ext=NormalizeDouble(price2-add*delta/diff,_Digits);
         else
            price_ext=price2;
   time_ext=g_time[shift2]+(datetime)((long)PeriodSeconds()*add);
  }
//+------------------------------------------------------------------+
//| Price correction so that the line passes through the point       |
//+------------------------------------------------------------------+
double CorrectLine(string name,datetime time_value,double price)
  {
   ResetLastError();
   double value=ObjectGetValueByTime(0,name,time_value,0);
   if(GetLastError()>0 || value==0.0)
      return(0.0);
   double diff=value-price;
   if(MathAbs(diff)<=2.0*_Point)
      return(0.0);
   return(-diff);
  }
//+------------------------------------------------------------------+
//| Register the line name and remove the oldest lines               |
//+------------------------------------------------------------------+
void AddLineName(CWaveChannel *channel,string name)
  {
   if(channel.m_in_memory<=0)
     {
      ObjectDelete(0,name);
      return;
     }
   int total=ArraySize(channel.m_names);
   if(total+1>channel.m_in_memory && total>0)
     {
      ObjectDelete(0,channel.m_names[0]);
      ArrayRemove(channel.m_names,0,1);
     }
   total=ArraySize(channel.m_names);
   ArrayResize(channel.m_names,total+1);
   channel.m_names[total]=name;
  }
//+------------------------------------------------------------------+
//| Create the trend line object                                     |
//+------------------------------------------------------------------+
void CreateTrendLine(CWaveChannel *channel,SLine &line)
  {
   string name=StringFormat("%s%s_%s_%s_%d",OBJ_PREFIX,channel.m_tag,g_tf,
                            (line.type==2 ? "Sup" : "Res"),line.id);
   double price1=NormalizeDouble(line.price1,_Digits);
   double price2=NormalizeDouble(line.price2,_Digits);
   if(!ObjectCreate(0,name,OBJ_TREND,0,line.time1,price1,line.time2,price2))
      return;
   ObjectSetInteger(0,name,OBJPROP_RAY_RIGHT,false);
   ObjectSetInteger(0,name,OBJPROP_COLOR,(line.type==2 ? channel.m_color_sup : channel.m_color_res));
   ObjectSetInteger(0,name,OBJPROP_STYLE,channel.m_style);
   ObjectSetInteger(0,name,OBJPROP_WIDTH,channel.m_width);
//--- extend the line to the right
   if(channel.m_ext>1.0)
     {
      datetime time_ext;
      double   price_ext;
      CountExtension(channel.m_ext,line.time1,price1,line.time2,price2,time_ext,price_ext);
      ObjectMove(0,name,1,time_ext,price_ext);
      int    count=0;
      double corr =CorrectLine(name,line.time2,price2);
      while(corr!=0.0)
        {
         price_ext+=corr;
         ObjectMove(0,name,1,time_ext,price_ext);
         corr=CorrectLine(name,line.time2,price2);
         count++;
         if(count>20)
            break;
        }
     }
   AddLineName(channel,name);
  }
//+------------------------------------------------------------------+
//| Build the trend line (deferred while history is processed)       |
//+------------------------------------------------------------------+
void BuildLine(CWaveChannel *channel,int type,datetime time1,double price1,
               datetime time2,double price2)
  {
   channel.m_counter++;
   SLine line;
   line.time1 =time1;
   line.price1=price1;
   line.time2 =time2;
   line.price2=price2;
   line.type  =type;
   line.id    =channel.m_counter;
//--- while history is loading only the last lines are needed
   if(g_history)
     {
      int total=ArraySize(channel.m_pending);
      ArrayResize(channel.m_pending,total+1);
      channel.m_pending[total]=line;
      int max_lines=MathMax(channel.m_in_memory,0);
      while(ArraySize(channel.m_pending)>max_lines && ArraySize(channel.m_pending)>0)
         ArrayRemove(channel.m_pending,0,1);
      return;
     }
   CreateTrendLine(channel,line);
  }
//+------------------------------------------------------------------+
//| Build a trend line through the last two same-type pivots         |
//+------------------------------------------------------------------+
void BuildTrendLines(CWaveChannel *channel)
  {
   int total=ArraySize(channel.m_waves);
   if(total<1)
      return;
   int current=total-1;
   int type   =channel.m_waves[current].type;
   if(type<=0)
      return;
//--- look for the previous wave of the same type
   int previous=current-1;
   while(previous>=0 && channel.m_waves[previous].type!=type)
      previous--;
   if(previous<0)
      return;
   double price_cur =channel.m_waves[current].price;
   double price_prev=channel.m_waves[previous].price;
   if(price_cur==0.0 || price_prev==0.0)
      return;
   datetime time_cur =channel.m_waves[current].pivot_time;
   datetime time_prev=channel.m_waves[previous].pivot_time;
   if(time_cur==0 || time_prev==0)
      return;
//--- ignore pivots that are too close to each other
   if(channel.m_min_ignore>0)
     {
      int shift_cur =BarShift(time_cur,false);
      int shift_prev=BarShift(time_prev,false);
      if(shift_prev-shift_cur<=channel.m_min_ignore)
         return;
     }
   if(type==1)
     {
      if(price_cur<price_prev)
         BuildLine(channel,type,time_prev,price_prev,time_cur,price_cur);
     }
   else
      if(type==2)
        {
         if(price_cur>price_prev)
            BuildLine(channel,type,time_prev,price_prev,time_cur,price_cur);
        }
  }
//+------------------------------------------------------------------+
//| Second point of the forecast trend line                          |
//+------------------------------------------------------------------+
double FtlSecondPoint(int shift,datetime time1,int type)
  {
   if(shift==0 || time1==0)
      return(0.0);
   int pivot_shift=BarShift(time1,false);
   if(pivot_shift<0)
      return(0.0);
   int    period=(int)(1.1*pivot_shift);
   double value =0.0;
   if(type==1)
     {
      if(!LwmaAt(g_high,shift,period,value))
         return(0.0);
     }
   else
      if(type==2)
        {
         if(!LwmaAt(g_low,shift,period,value))
            return(0.0);
        }
   return(value);
  }
//+------------------------------------------------------------------+
//| Redraw the forecast trend line                                   |
//+------------------------------------------------------------------+
void FtlRedraw(int shift)
  {
   if(ObjectFind(0,FTL_NAME)<0)
      return;
   double price=FtlSecondPoint(shift,g_ftl_time,g_ftl_type);
   if(price==0.0)
      return;
   datetime time_value=g_time[shift];
   ObjectMove(0,FTL_NAME,1,time_value,price);
   if(FTL_Ext>0.0)
     {
      datetime time_ext=0;
      double   price_ext=0.0;
      CountExtension(FTL_Ext,g_ftl_time,g_ftl_price,time_value,price,time_ext,price_ext);
      if(time_ext==0 || price_ext==0.0)
         return;
      ObjectMove(0,FTL_NAME,1,time_ext,price_ext);
     }
  }
//+------------------------------------------------------------------+
//| Create the forecast trend line                                   |
//+------------------------------------------------------------------+
void FtlCreate(int shift,datetime time1,double price1,int type)
  {
   if(ObjectFind(0,FTL_NAME)>=0)
      ObjectDelete(0,FTL_NAME);
   g_ftl_on=false;
   double price2=FtlSecondPoint(shift,time1,type);
   if(price2==0.0)
      return;
   if(ObjectCreate(0,FTL_NAME,OBJ_TREND,0,time1,price1,g_time[shift],price2))
     {
      ObjectSetInteger(0,FTL_NAME,OBJPROP_RAY_RIGHT,false);
      ObjectSetInteger(0,FTL_NAME,OBJPROP_COLOR,FTL_Color);
      ObjectSetInteger(0,FTL_NAME,OBJPROP_STYLE,FTL_Style);
      ObjectSetInteger(0,FTL_NAME,OBJPROP_WIDTH,FTL_Width);
      g_ftl_time =time1;
      g_ftl_price=price1;
      g_ftl_type =type;
      g_ftl_on   =true;
      FtlRedraw(shift);
     }
  }
//+------------------------------------------------------------------+
//| Request the forecast line (deferred while history is processed)  |
//+------------------------------------------------------------------+
void FtlRequest(int shift,datetime time1,double price1,int type)
  {
   if(g_history)
     {
      g_ftl_req  =true;
      g_req_time =time1;
      g_req_price=price1;
      g_req_type =type;
      return;
     }
   FtlCreate(shift,time1,price1,type);
  }
//+------------------------------------------------------------------+
//| Alert text                                                       |
//+------------------------------------------------------------------+
string PrepareAlertText(datetime now,int type,double price,datetime pivot_time)
  {
   string text=TimeToString(now,TIME_DATE)+" "+TimeToString(now,TIME_MINUTES)+" : ";
   if(type==1)
      text+="The top maximum is generated : ";
   if(type==2)
      text+="The bottom minimum is generated : ";
   text+=TimeToString(pivot_time,TIME_DATE)+" "+TimeToString(pivot_time,TIME_MINUTES)+" Price Value: ";
   text+=DoubleToString(price,_Digits);
   return(text);
  }
//+------------------------------------------------------------------+
//| Process one bar for one wave channel                             |
//+------------------------------------------------------------------+
void ProcessChannel(int index,int shift,double &buffer[],bool draw,int offset,
                    bool text_alert,string sound,bool is_high)
  {
   CWaveChannel *channel=g_channels[index];
   channel.m_new_flag=false;
//--- first wave is not found yet
   if(channel.m_wave_start==0)
     {
      FindFirstWave(channel,shift);
      return;
     }
//--- keep the forecast line up to date
   if(is_high && ForecastHighTrendLine && !g_history && g_ftl_on)
      FtlRedraw(shift);
//--- look for the start of a new wave
   if(channel.m_wave_new==0)
     {
      FindNextWave(channel,shift);
      if(channel.m_wave_new==0)
         return;
     }
   AddWave(channel);
   channel.m_new_flag=true;
   int   total=ArraySize(channel.m_waves);
   SWave wave =channel.m_waves[total-1];
   if(wave.pivot_time!=0)
     {
      //--- draw the semafor
      if(draw)
        {
         double value=wave.price;
         if(channel.m_wave_type==1)
            value+=offset*_Point;
         else
            if(channel.m_wave_type==2)
               value-=offset*_Point;
         buffer[wave.bar]=value;
         //--- alerts only for live bars
         if(!g_history && shift<50)
           {
            if(sound!="")
               PlaySound(sound);
            if(text_alert)
               Alert(PrepareAlertText(g_time[0],channel.m_wave_type,wave.price,wave.pivot_time));
           }
        }
      if(is_high && ForecastHighTrendLine)
         FtlRequest(shift,wave.pivot_time,wave.price,channel.m_wave_type);
     }
//--- the next wave has the opposite type
   channel.m_wave_start=channel.m_wave_new;
   if(channel.m_wave_type==1)
      channel.m_wave_type=2;
   else
      if(channel.m_wave_type==2)
         channel.m_wave_type=1;
      else
         channel.m_wave_type=-1;
   channel.m_wave_new=0;
  }
//+------------------------------------------------------------------+
//| Create the author label                                          |
//+------------------------------------------------------------------+
void CheckLabel(void)
  {
   if(!ShowAuthorLabel)
      return;
   if(ObjectFind(0,LAB_NAME)<0)
     {
      ObjectCreate(0,LAB_NAME,OBJ_LABEL,0,0,0);
      ObjectSetInteger(0,LAB_NAME,OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,LAB_NAME,OBJPROP_XDISTANCE,225);
      ObjectSetInteger(0,LAB_NAME,OBJPROP_YDISTANCE,8);
      ObjectSetInteger(0,LAB_NAME,OBJPROP_COLOR,clrSaddleBrown);
      ObjectSetInteger(0,LAB_NAME,OBJPROP_FONTSIZE,10);
      ObjectSetInteger(0,LAB_NAME,OBJPROP_SELECTABLE,false);
      ObjectSetString(0,LAB_NAME,OBJPROP_FONT,"Arial");
      ObjectSetString(0,LAB_NAME,OBJPROP_TEXT,"Waves Auto Trend Indicator Open by ideal");
     }
  }
//+------------------------------------------------------------------+
//| Reset the state of the indicator                                 |
//+------------------------------------------------------------------+
void FullReset(void)
  {
   for(int i=0; i<3; i++)
      if(CheckPointer(g_channels[i])!=POINTER_INVALID)
         g_channels[i].Reset();
   ObjectsDeleteAll(0,OBJ_PREFIX+"HTL_"+g_tf+"_");
   ObjectsDeleteAll(0,OBJ_PREFIX+"LTL_"+g_tf+"_");
   ObjectDelete(0,FTL_NAME);
   g_ftl_on   =false;
   g_ftl_req  =false;
   g_done_time=0;
   g_last_bar =0;
   g_history  =false;
  }
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- check input parameters
   if(High_period<=0 && Low_period<=0)
     {
      Alert("High_period and Low_period are both 0. At least one must be greater than 0");
      return(INIT_PARAMETERS_INCORRECT);
     }
   g_sens=Trigger_Sens;
   if(Trigger_Sens<=0)
     {
      g_sens=2;
      Alert("<Trigger_Sens> cannot be zero or less. It is set to the default value (2)");
     }
   g_tf =StringSubstr(EnumToString(_Period),7);
   g_pow=MathPow(10.0,_Digits);
//--- indicator buffers mapping
   SetIndexBuffer(0,BufHigh,INDICATOR_DATA);
   SetIndexBuffer(1,BufLow,INDICATOR_DATA);
   SetIndexBuffer(2,BufLowest,INDICATOR_DATA);
   ArraySetAsSeries(BufHigh,true);
   ArraySetAsSeries(BufLow,true);
   ArraySetAsSeries(BufLowest,true);
   PlotIndexSetInteger(0,PLOT_ARROW,HighSemaforSymbol);
   PlotIndexSetInteger(1,PLOT_ARROW,LowSemaforSymbol);
   PlotIndexSetInteger(2,PLOT_ARROW,LowestSemaforSymbol);
   for(int i=0; i<3; i++)
      PlotIndexSetDouble(i,PLOT_EMPTY_VALUE,0.0);
//--- price arrays are used as series
   ArraySetAsSeries(g_time,true);
   ArraySetAsSeries(g_high,true);
   ArraySetAsSeries(g_low,true);
   ArraySetAsSeries(g_close,true);
   ArraySetAsSeries(g_weighted,true);
//--- create wave channels
   for(int i=0; i<3; i++)
      g_channels[i]=new CWaveChannel;
//--- periods (integer division as in the original indicator)
   g_channels[0].m_slow=MathMax(High_period,1);
   g_channels[0].m_fast=MathMax(High_period/7,1);
   g_channels[1].m_slow=MathMax(Low_period,1);
   g_channels[1].m_fast=MathMax(Low_period/5,1);
   g_channels[2].m_fast=2;
   g_channels[2].m_slow=5;
//--- high trend lines
   g_channels[0].m_tag       ="HTL";
   g_channels[0].m_color_res =HTL_ResColor;
   g_channels[0].m_color_sup =HTL_SupColor;
   g_channels[0].m_style     =HTL_Style;
   g_channels[0].m_width     =MathMax(HTL_Width,1);
   g_channels[0].m_ext       =HTL_Ext;
   g_channels[0].m_in_memory =HTL_InMemory;
   g_channels[0].m_min_ignore=HTL_MinPivotDifferentIgnore;
//--- low trend lines
   g_channels[1].m_tag       ="LTL";
   g_channels[1].m_color_res =LTL_ResColor;
   g_channels[1].m_color_sup =LTL_SupColor;
   g_channels[1].m_style     =LTL_Style;
   g_channels[1].m_width     =MathMax(LTL_Width,1);
   g_channels[1].m_ext       =LTL_Ext;
   g_channels[1].m_in_memory =LTL_InMemory;
   g_channels[1].m_min_ignore=LTL_MinPivotDifferentIgnore;
//--- lowest pivots have no trend lines
   g_channels[2].m_tag      ="LOW";
   g_channels[2].m_in_memory=0;
   for(int i=0; i<3; i++)
      g_channels[i].Reset();
//--- remove old objects of the current timeframe
   ObjectsDeleteAll(0,OBJ_PREFIX+"HTL_"+g_tf+"_");
   ObjectsDeleteAll(0,OBJ_PREFIX+"LTL_"+g_tf+"_");
   ObjectDelete(0,FTL_NAME);
   CheckLabel();
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectDelete(0,FTL_NAME);
   ObjectDelete(0,LAB_NAME);
   if(!StayLinesAfterDelete)
      ObjectsDeleteAll(0,OBJ_PREFIX);
   for(int i=0; i<3; i++)
      if(CheckPointer(g_channels[i])==POINTER_DYNAMIC)
        {
         delete g_channels[i];
         g_channels[i]=NULL;
        }
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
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
   if(rates_total<20)
      return(0);
//--- first call: reset buffers and state
   if(prev_calculated==0)
     {
      FullReset();
      ArrayInitialize(BufHigh,0.0);
      ArrayInitialize(BufLow,0.0);
      ArrayInitialize(BufLowest,0.0);
     }
   else
     {
      //--- clear buffers of the new bars
      int fresh=rates_total-prev_calculated;
      for(int i=0; i<fresh && i<rates_total; i++)
        {
         BufHigh[i]  =0.0;
         BufLow[i]   =0.0;
         BufLowest[i]=0.0;
        }
     }
//--- work only once per new bar
   if(g_last_bar==time[rates_total-1])
      return(rates_total);
//--- copy price data as series
   g_bars=rates_total;
   ArrayResize(g_time,g_bars);
   ArrayResize(g_high,g_bars);
   ArrayResize(g_low,g_bars);
   ArrayResize(g_close,g_bars);
   ArrayResize(g_weighted,g_bars);
   for(int i=0; i<g_bars; i++)
     {
      int k=g_bars-1-i;
      g_time[i]    =time[k];
      g_high[i]    =high[k];
      g_low[i]     =low[k];
      g_close[i]   =close[k];
      g_weighted[i]=(high[k]+low[k]+2.0*close[k])/4.0;
     }
//--- find the oldest bar to process
   int start;
   if(g_done_time==0)
      start=g_bars-1;
   else
     {
      int index=BarShift(g_done_time,true);
      if(index<0)
        {
         FullReset();
         ArrayInitialize(BufHigh,0.0);
         ArrayInitialize(BufLow,0.0);
         ArrayInitialize(BufLowest,0.0);
         start=g_bars-1;
        }
      else
         start=index-1;
     }
   g_history=(start>10);
//--- main loop from the oldest bar to the last closed bar
   for(int shift=start; shift>=1; shift--)
     {
      ProcessChannel(0,shift,BufHigh,DrawHighPivotSemafor,HighPivotSemaforDrawOffset,
                     HighPivotTextAlarm,HighPivotSoundAlarm,true);
      ProcessChannel(1,shift,BufLow,DrawLowPivotSemafor,LowPivotSemaforDrawOffset,
                     LowPivotTextAlarm,LowPivotSoundAlarm,false);
      ProcessChannel(2,shift,BufLowest,DrawLowestPivotSemafor,3,false,"",false);
      if(g_channels[0].m_new_flag && HTL_Draw)
         BuildTrendLines(g_channels[0]);
      if(g_channels[1].m_new_flag && LTL_Draw)
         BuildTrendLines(g_channels[1]);
     }
//--- create the objects deferred while history was processed
   if(g_history)
     {
      g_history=false;
      for(int ch=0; ch<2; ch++)
        {
         int total=ArraySize(g_channels[ch].m_pending);
         for(int j=0; j<total; j++)
            CreateTrendLine(g_channels[ch],g_channels[ch].m_pending[j]);
         ArrayResize(g_channels[ch].m_pending,0);
        }
      if(g_ftl_req && ForecastHighTrendLine)
         FtlCreate(1,g_req_time,g_req_price,g_req_type);
      g_ftl_req=false;
     }
   if(g_bars>1)
      g_done_time=g_time[1];
   g_last_bar=g_time[0];
   CheckLabel();
   ChartRedraw();
   return(rates_total);
  }
//+------------------------------------------------------------------+
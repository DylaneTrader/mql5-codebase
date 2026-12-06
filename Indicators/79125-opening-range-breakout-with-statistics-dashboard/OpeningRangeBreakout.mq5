#property copyright "gepabene"
#property link      "https://www.mql5.com/en/users/gepabene"
#property version   "1.00"
#property indicator_chart_window
#property indicator_plots 0
#property indicator_buffers 0

input string           InpRangeStart = "08:00";
input string           InpRangeEnd   = "09:00";
input int              InpLookbackDays = 60;
input double           InpTargetMult = 1.0;
input int              InpDaysToDraw = 20;
input color            InpBoxColor  = clrDarkSlateGray;
input color            InpHighColor = clrLimeGreen;
input color            InpLowColor  = clrTomato;
input color            InpTextColor = clrWhite;
input color            InpPanelBg   = clrBlack;
input int              InpLineWidth = 1;
input ENUM_BASE_CORNER InpCorner = CORNER_LEFT_UPPER;
input int              InpX = 10;
input int              InpY = 20;
input int              InpFontSize = 10;

struct DayResult
  {
   datetime day;
   double high;
   double low;
   bool valid;
   bool up;
   bool down;
   int first;
   int target;
  };

string   prefix;
bool     inactive=false;
int      start_minutes,end_minutes;
datetime processed_day=0,last_bar=0;
datetime drawn_days[];
int      days_count,up_count,down_count,both_count,none_count;
int      first_up_count,first_down_count,target_count,breakout_count;
double   range_sum;

bool ParseTime(const string value,int &minutes)
  {
   if(StringLen(value)!=5 || StringGetCharacter(value,2)!=':') return false;
   int a=(int)StringGetCharacter(value,0),b=(int)StringGetCharacter(value,1);
   int c=(int)StringGetCharacter(value,3),d=(int)StringGetCharacter(value,4);
   if(a<'0' || a>'9' || b<'0' || b>'9' || c<'0' || c>'9' || d<'0' || d>'9') return false;
   int hour=(a-'0')*10+b-'0',minute=(c-'0')*10+d-'0';
   if(hour>23 || minute>59) return false;
   minutes=hour*60+minute;
   return true;
  }

bool ValidColor(const color value)
  {
   // clrNONE and values outside the visible RGB range are invalid.
   long v=(long)value;
   return(v>=0 && v<=0xFFFFFF);
  }

datetime DayStart(const datetime t)
  {
   MqlDateTime s;
   if(!TimeToStruct(t,s)) return 0;
   s.hour=0; s.min=0; s.sec=0;
   return StructToTime(s);
  }

void ResetStats()
  {
   days_count=0; up_count=0; down_count=0; both_count=0; none_count=0;
   first_up_count=0; first_down_count=0; target_count=0; breakout_count=0;
   range_sum=0.0;
  }

bool ReservePrefix()
  {
   for(int attempt=0;attempt<10;attempt++)
     {
      string candidate=StringFormat("ORBS_%u_%I64u_",(uint)GetTickCount64(),GetMicrosecondCount());
      prefix=candidate;
      bool collision=false;
      int total=ObjectsTotal(0,-1,-1);
      for(int i=0;i<total;i++)
        {
         if(StringFind(ObjectName(0,i,-1,-1),candidate)==0) { collision=true; break; }
        }
      if(collision) continue;
      if(!ObjectCreate(0,candidate+"instance",OBJ_LABEL,0,0,0)) return false;
      ObjectSetInteger(0,prefix+"instance",OBJPROP_HIDDEN,true);
      return true;
     }
   return false;
  }

void ClearInstanceObjects()
  {
   int total=ObjectsTotal(0,-1,-1);
   for(int i=total-1;i>=0;i--)
     {
      string name=ObjectName(0,i,-1,-1);
      if(StringFind(name,prefix)==0 && name!=prefix+"instance") ObjectDelete(0,name);
     }
  }

void ShowInactiveNote()
  {
   string name=prefix+"note";
   if(!ObjectCreate(0,name,OBJ_LABEL,0,0,0)) return;
   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,10);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,10);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,8);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetString(0,name,OBJPROP_TEXT,"ORB: works on timeframes below H4 with range aligned to TF and at least one bar.");
  }

int OnInit()
  {
   inactive=false;
   if(!ParseTime(InpRangeStart,start_minutes) || !ParseTime(InpRangeEnd,end_minutes) || start_minutes>=end_minutes)
     { Print("Invalid range: use ASCII HH:MM with start before end on the same day."); return INIT_PARAMETERS_INCORRECT; }
   if(InpLookbackDays<1 || InpLookbackDays>1000)
     { Print("InpLookbackDays must be between 1 and 1000."); return INIT_PARAMETERS_INCORRECT; }
   if(!MathIsValidNumber(InpTargetMult) || InpTargetMult<=0.0 || InpTargetMult>20.0)
     { Print("InpTargetMult must be finite and in (0, 20]."); return INIT_PARAMETERS_INCORRECT; }
   if(InpDaysToDraw<1 || InpDaysToDraw>500)
     { Print("InpDaysToDraw must be between 1 and 500."); return INIT_PARAMETERS_INCORRECT; }
   if(!ValidColor(InpBoxColor) || !ValidColor(InpHighColor) || !ValidColor(InpLowColor) || !ValidColor(InpTextColor) || !ValidColor(InpPanelBg))
     { Print("Colors must be visible RGB values; clrNONE is invalid."); return INIT_PARAMETERS_INCORRECT; }
   if(InpLineWidth<1 || InpLineWidth>5)
     { Print("InpLineWidth must be between 1 and 5."); return INIT_PARAMETERS_INCORRECT; }
   if(InpCorner!=CORNER_LEFT_UPPER && InpCorner!=CORNER_RIGHT_UPPER && InpCorner!=CORNER_LEFT_LOWER && InpCorner!=CORNER_RIGHT_LOWER)
     { Print("InpCorner is invalid."); return INIT_PARAMETERS_INCORRECT; }
   if(InpX<0 || InpY<0 || InpFontSize<6 || InpFontSize>48)
     { Print("Coordinates must be nonnegative and font size must be between 6 and 48."); return INIT_PARAMETERS_INCORRECT; }
   long width=(long)InpFontSize*48+24,height=((long)InpFontSize*2+6)*9+16;
   if((long)InpX+width>2147483647 || (long)InpY+height>2147483647)
     { Print("Panel coordinates and dimensions exceed the supported integer range."); return INIT_PARAMETERS_INCORRECT; }
   if(!ReservePrefix()) Print("Failed to reserve indicator object prefix.");
   int seconds=PeriodSeconds(_Period);
   if(seconds<60 || seconds%60!=0 || seconds>=PeriodSeconds(PERIOD_H4))
     { inactive=true; ShowInactiveNote(); return INIT_SUCCEEDED; }
   int pm=seconds/60;
   if(start_minutes%pm!=0 || end_minutes%pm!=0 || end_minutes-start_minutes<pm)
     { inactive=true; ShowInactiveNote(); return INIT_SUCCEEDED; }
   processed_day=0; last_bar=0; ArrayResize(drawn_days,0); ResetStats();
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   if(prefix!="") ObjectsDeleteAll(0,prefix);
   ChartRedraw();
  }

// The group includes its current bar if present, but only indices <= last_closed
// can contribute prices. A bar opening at or after the end proves completion.
void EvaluateDay(const int first_index,const int last_index,const int last_closed,
                 const datetime &time[],const double &high[],const double &low[],
                 const double &close[],DayResult &r)
  {
   r.day=DayStart(time[first_index]); r.valid=false; r.up=false; r.down=false;
   r.first=0; r.target=0; r.high=0.0; r.low=0.0;
   datetime begin=r.day+start_minutes*60,end=r.day+end_minutes*60;
   bool complete=(time[last_closed+1]>=end),found=false;
   for(int i=first_index;i<=last_index;i++)
     {
      // Bar must lie fully inside the window (no post-range prices leak in).
      if(i<=last_closed && time[i]>=begin && time[i]+PeriodSeconds(_Period)<=end)
        {
         if(!found) { r.high=high[i]; r.low=low[i]; found=true; }
         else { r.high=MathMax(r.high,high[i]); r.low=MathMin(r.low,low[i]); }
        }
     }
   if(!complete || !found || r.high<=r.low) return;
   r.valid=true;
   double size=r.high-r.low;
   for(int i=first_index;i<=last_index && i<=last_closed;i++)
     {
      if(time[i]<end) continue;
      bool above=close[i]>r.high,below=close[i]<r.low;
      if(above) r.up=true;
      if(below) r.down=true;
      if(r.first==0)
        {
         if(above) r.first=1;
         else if(below) r.first=-1;
        }
      if(r.first!=0 && r.target==0)
        {
         // Opposite close takes precedence over target, including on the breakout bar.
         if((r.first==1 && below) || (r.first==-1 && above)) r.target=-1;
         else if((r.first==1 && high[i]>=r.high+InpTargetMult*size) ||
                 (r.first==-1 && low[i]<=r.low-InpTargetMult*size)) r.target=1;
        }
     }
  }

void AddStats(const DayResult &r)
  {
   days_count++;
   if(MathIsValidNumber(_Point) && _Point>0.0) range_sum+=(r.high-r.low)/_Point;
   if(r.up && r.down) both_count++;
   else if(r.up) up_count++;
   else if(r.down) down_count++;
   else none_count++;
   if(r.first==1) first_up_count++;
   if(r.first==-1) first_down_count++;
   if(r.first!=0) { breakout_count++; if(r.target==1) target_count++; }
  }

string DayKey(const datetime day) { return IntegerToString((long)day); }

void DeleteDay(const datetime day)
  {
   string key=prefix+DayKey(day);
   ObjectDelete(0,key+"_box"); ObjectDelete(0,key+"_high"); ObjectDelete(0,key+"_low");
  }

bool CreateObject(const string name,const ENUM_OBJECT type,const datetime t1=0,const double p1=0.0,const datetime t2=0,const double p2=0.0)
  {
   if(ObjectCreate(0,name,type,0,t1,p1,t2,p2)) return true;
   PrintFormat("Failed to create object %s (error %d)",name,GetLastError());
   return false;
  }

void CommonObject(const string name)
  {
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
  }

bool DrawDay(const DayResult &r)
  {
   string key=prefix+DayKey(r.day),box=key+"_box",hi=key+"_high",lo=key+"_low";
   datetime begin=r.day+start_minutes*60,end=r.day+end_minutes*60,finish=r.day+86400;
   DeleteDay(r.day);
   if(!CreateObject(box,OBJ_RECTANGLE,begin,r.high,end,r.low)) return false;
   if(!CreateObject(hi,OBJ_TREND,end,r.high,finish,r.high)) { DeleteDay(r.day); return false; }
   if(!CreateObject(lo,OBJ_TREND,end,r.low,finish,r.low)) { DeleteDay(r.day); return false; }
   CommonObject(box); CommonObject(hi); CommonObject(lo);
   ObjectSetInteger(0,box,OBJPROP_COLOR,InpBoxColor);
   ObjectSetInteger(0,box,OBJPROP_FILL,true);
   ObjectSetInteger(0,box,OBJPROP_BACK,true);
   ObjectSetInteger(0,hi,OBJPROP_COLOR,InpHighColor);
   ObjectSetInteger(0,lo,OBJPROP_COLOR,InpLowColor);
   ObjectSetInteger(0,hi,OBJPROP_WIDTH,InpLineWidth);
   ObjectSetInteger(0,lo,OBJPROP_WIDTH,InpLineWidth);
   ObjectSetInteger(0,hi,OBJPROP_RAY_LEFT,false);
   ObjectSetInteger(0,hi,OBJPROP_RAY_RIGHT,false);
   ObjectSetInteger(0,lo,OBJPROP_RAY_LEFT,false);
   ObjectSetInteger(0,lo,OBJPROP_RAY_RIGHT,false);
   return true;
  }

double Percent(const int value,const int total)
  {
   return(total>0 ? 100.0*value/total : 0.0);
  }

void DrawPanel()
  {
   const int count=9;
   string lines[9];
   lines[0]="OPENING RANGE BREAKOUT";
   lines[1]="Symbol: "+_Symbol;
   lines[2]="Window (server): "+InpRangeStart+" - "+InpRangeEnd;
   lines[3]=StringFormat("Days counted: %d / %d",days_count,InpLookbackDays);
   lines[4]=StringFormat("Up only / Down only: %.1f%% / %.1f%%",Percent(up_count,days_count),Percent(down_count,days_count));
   lines[5]=StringFormat("Both / None: %.1f%% / %.1f%%",Percent(both_count,days_count),Percent(none_count,days_count));
   lines[6]=StringFormat("First up / down: %d / %d",first_up_count,first_down_count);
   lines[7]=StringFormat("Target x%.2f reached before opposite: %.1f%%",InpTargetMult,Percent(target_count,breakout_count));
   lines[8]=StringFormat("Avg range: %.1f pts",days_count>0 ? range_sum/days_count : 0.0);
   int width=InpFontSize*48+24,step=InpFontSize*2+6,height=step*count+16;
   bool right=(InpCorner==CORNER_RIGHT_UPPER || InpCorner==CORNER_RIGHT_LOWER);
   bool lower=(InpCorner==CORNER_LEFT_LOWER || InpCorner==CORNER_RIGHT_LOWER);
   string panel=prefix+"panel";
   if(ObjectFind(0,panel)<0 && !CreateObject(panel,OBJ_RECTANGLE_LABEL)) return;
   CommonObject(panel);
   ObjectSetInteger(0,panel,OBJPROP_CORNER,InpCorner);
   ObjectSetInteger(0,panel,OBJPROP_XDISTANCE,InpX+(right ? width : 0));
   ObjectSetInteger(0,panel,OBJPROP_YDISTANCE,InpY+(lower ? height : 0));
   ObjectSetInteger(0,panel,OBJPROP_XSIZE,width);
   ObjectSetInteger(0,panel,OBJPROP_YSIZE,height);
   ObjectSetInteger(0,panel,OBJPROP_BGCOLOR,InpPanelBg);
   ObjectSetInteger(0,panel,OBJPROP_BORDER_TYPE,BORDER_FLAT);
   for(int i=0;i<count;i++)
     {
      string name=prefix+"label_"+IntegerToString(i);
      if(ObjectFind(0,name)<0 && !CreateObject(name,OBJ_LABEL)) continue;
      CommonObject(name);
      ObjectSetInteger(0,name,OBJPROP_CORNER,InpCorner);
      ENUM_ANCHOR_POINT anchor=ANCHOR_LEFT_UPPER;
      if(right && lower) anchor=ANCHOR_RIGHT_LOWER;
      else if(right) anchor=ANCHOR_RIGHT_UPPER;
      else if(lower) anchor=ANCHOR_LEFT_LOWER;
      ObjectSetInteger(0,name,OBJPROP_ANCHOR,anchor);
      ObjectSetInteger(0,name,OBJPROP_XDISTANCE,InpX+8);
      ObjectSetInteger(0,name,OBJPROP_YDISTANCE,InpY+8+(lower ? (count-1-i)*step : i*step));
      ObjectSetInteger(0,name,OBJPROP_COLOR,InpTextColor);
      ObjectSetInteger(0,name,OBJPROP_FONTSIZE,InpFontSize);
      ObjectSetString(0,name,OBJPROP_FONT,"Consolas");
      ObjectSetString(0,name,OBJPROP_TEXT,lines[i]);
     }
  }

void AddDrawing(const DayResult &r)
  {
   if(!DrawDay(r)) return;
   int n=ArraySize(drawn_days);
   if(ArrayResize(drawn_days,n+1)!=n+1)
     {
      Print("Failed to allocate the drawn-day list.");
      DeleteDay(r.day);
      return;
     }
   drawn_days[n]=r.day;
  }

void RefreshAll(const int rates_total,const datetime &time[],const double &high[],const double &low[],const double &close[])
  {
   ClearInstanceObjects(); ArrayResize(drawn_days,0); ResetStats();
   datetime today=DayStart(time[rates_total-1]);
   int end=rates_total-1,observed=0;
   // Lookback counts available completed day groups, not synthesized calendar days.
   while(end>=0)
     {
      datetime day=DayStart(time[end]);
      int begin=end;
      while(begin>0 && DayStart(time[begin-1])==day) begin--;
      bool completed=(day<today);
      DayResult r;
      EvaluateDay(begin,end,rates_total-2,time,high,low,close,r);
      if(completed && observed<InpLookbackDays)
        {
         observed++;
         if(r.valid) AddStats(r);
        }
      if(r.valid && ArraySize(drawn_days)<InpDaysToDraw) AddDrawing(r);
      if(observed>=InpLookbackDays && ArraySize(drawn_days)>=InpDaysToDraw) break;
      end=begin-1;
     }
   // The target percentage uses all first-breakout days as its denominator.
   DrawPanel();
   processed_day=today; last_bar=time[rates_total-1];
   ChartRedraw();
  }

void RefreshToday(const int rates_total,const datetime &time[],const double &high[],const double &low[],const double &close[])
  {
   int end=rates_total-1,begin=end;
   datetime today=DayStart(time[end]);
   while(begin>0 && DayStart(time[begin-1])==today) begin--;
   DayResult r;
   EvaluateDay(begin,end,rates_total-2,time,high,low,close,r);
   if(!r.valid) return;
   for(int i=0;i<ArraySize(drawn_days);i++) if(drawn_days[i]==today) return;
   if(!DrawDay(r)) return;
   // Full refresh stores drawings newest first; evict the oldest after drawing today.
   int n=ArraySize(drawn_days);
   if(n>=InpDaysToDraw)
     {
      DeleteDay(drawn_days[n-1]);
      drawn_days[n-1]=r.day;
     }
   else
     {
      if(ArrayResize(drawn_days,n+1)!=n+1)
        {
         Print("Failed to allocate the drawn-day list.");
         DeleteDay(r.day);
         return;
        }
      drawn_days[n]=r.day;
     }
   ChartRedraw();
  }

int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
                const double &open[],const double &high[],const double &low[],const double &close[],
                const long &tick_volume[],const long &volume[],const int &spread[])
  {
   if(inactive) return rates_total;
   ArraySetAsSeries(time,false); ArraySetAsSeries(open,false); ArraySetAsSeries(high,false);
   ArraySetAsSeries(low,false); ArraySetAsSeries(close,false); ArraySetAsSeries(tick_volume,false);
   ArraySetAsSeries(volume,false); ArraySetAsSeries(spread,false);
   if(prev_calculated==0)
     {
      ClearInstanceObjects(); ArrayResize(drawn_days,0); ResetStats();
      processed_day=0; last_bar=0;
     }
   if(rates_total<2) return rates_total;
   datetime today=DayStart(time[rates_total-1]);
   if(prev_calculated==0 || today!=processed_day)
      RefreshAll(rates_total,time,high,low,close);
   else if(time[rates_total-1]!=last_bar)
     {
      last_bar=time[rates_total-1];
      RefreshToday(rates_total,time,high,low,close);
     }
   return rates_total;
  }

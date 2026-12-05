//+------------------------------------------------------------------+
//|                                           SymbolTradingHours.mq5 |
//|                                     Copyright 2026, Felix Kufner |
//|                          https://www.mql5.com/en/users/carag5746 |
//+------------------------------------------------------------------+
#property copyright   "Felix Kufner"
#property link        "https://www.mql5.com/en/users/carag5746"
#property version     "1.00"
#property description "Reads the broker's weekly trade-session schedule for the chart symbol,"
#property description "shows whether trading is open with a live countdown to the next close or open,"
#property description "and marks bars that lie completely outside the trade sessions."

#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots   2

#property indicator_label1  "Outside trade session"
#property indicator_type1   DRAW_ARROW
#property indicator_color1  clrOrangeRed
#property indicator_width1  1

#property indicator_label2  "In trade session"
#property indicator_type2   DRAW_NONE
//--- input parameters
input ENUM_BASE_CORNER InpCorner   =CORNER_LEFT_LOWER; // Status label corner
input color            InpTextColor=clrSilver;         // Status label colour
input int              InpFontSize =9;                 // Status label font size
//---
#define SECONDS_PER_DAY  86400
#define SECONDS_PER_WEEK 604800
#define MIN_FONT_SIZE    6
#define ARROW_DOT        159
#define ARROW_SHIFT_PX   10
//---
const string LABEL_PREFIX="SymbolTradingHours_Status_";
const string DAY_NAMES[]= {"Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"};
//+------------------------------------------------------------------+
//| Trade session interval in seconds from Sunday 00:00 server time  |
//+------------------------------------------------------------------+
struct SessionInterval
  {
   int               start;
   int               end;      // an end beyond one week belongs to the next week
  };
//--- global variables
SessionInterval g_sessions[];
double          g_outsideMarker[];
double          g_inSession[];
string          g_labelName="";          // empty while no label exists
bool            g_recalculateAll=false;  // set when the schedule arrives after bars were marked
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- indicator buffers mapping
   SetIndexBuffer(0, g_outsideMarker, INDICATOR_DATA);
   SetIndexBuffer(1, g_inSession, INDICATOR_DATA);
   PlotIndexSetInteger(0, PLOT_ARROW, ARROW_DOT);
   PlotIndexSetInteger(0, PLOT_ARROW_SHIFT, ARROW_SHIFT_PX);
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
//--- read the session schedule
   LoadTradeSessions();
   if(ArraySize(g_sessions)==0)
      Print(_Symbol, ": the broker defines no trade sessions for this symbol.");
//--- status label and countdown timer
   CreateStatusLabel();
   if(!EventSetTimer(1))
      Print("Could not start the 1-second timer (error ", GetLastError(), "); the countdown will not update.");
   UpdateStatusLabel();
   return INIT_SUCCEEDED;
  }
//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   if(g_labelName!="")
      ObjectDelete(0, g_labelName);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//| Timer function: refreshes the status label every second          |
//+------------------------------------------------------------------+
void OnTimer()
  {
//--- the timer keeps the countdown running while the market is closed and no ticks arrive
   RetryEmptySchedule();
   UpdateStatusLabel();
  }
//+------------------------------------------------------------------+
//| Reads the schedule again while it is still empty                 |
//+------------------------------------------------------------------+
void RetryEmptySchedule()
  {
//--- right after a terminal start the symbol specification may not be synchronised yet,
//--- so an empty schedule is read again until it arrives
   if(ArraySize(g_sessions)>0)
      return;
   LoadTradeSessions();
   g_recalculateAll=(ArraySize(g_sessions)>0);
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
   int barSeconds=PeriodSeconds();
   int first=(prev_calculated>0 && !g_recalculateAll) ? prev_calculated-1 : 0;
   g_recalculateAll=false;
//--- mark every bar that does not touch a trade session
   for(int i=first; i<rates_total; i++)
     {
      bool inSession=OverlapsSession(WeekOffset(time[i]), barSeconds);
      g_inSession[i]    =inSession ? 1.0 : 0.0;
      g_outsideMarker[i]=inSession ? EMPTY_VALUE : low[i];
     }
   return rates_total;
  }
//+------------------------------------------------------------------+
//| Loads the weekly trade sessions of the chart symbol              |
//+------------------------------------------------------------------+
void LoadTradeSessions()
  {
   ArrayResize(g_sessions, 0);
   for(int day=SUNDAY; day<=SATURDAY; day++)
      for(uint index=0; ; index++)
        {
         datetime from, to;
         if(!SymbolInfoSessionTrade(_Symbol, (ENUM_DAY_OF_WEEK)day, index, from, to))
            break;
         if(from==to)
            continue;
         int start=day*SECONDS_PER_DAY+(int)from;
         int end  =day*SECONDS_PER_DAY+(int)to;
         //--- an end before the start means the session runs past midnight
         if(to<from)
            end+=SECONDS_PER_DAY;
         AppendSession(start, end);
        }
//--- order and join the sessions
   SortSessionsByStart();
   MergeSessions();
  }
//+------------------------------------------------------------------+
//| Appends one session interval to the schedule                     |
//+------------------------------------------------------------------+
void AppendSession(const int start, const int end)
  {
   int count=ArraySize(g_sessions);
   ArrayResize(g_sessions, count+1);
   g_sessions[count].start=start;
   g_sessions[count].end  =end;
  }
//+------------------------------------------------------------------+
//| Sorts the sessions by start time (insertion sort)                |
//+------------------------------------------------------------------+
void SortSessionsByStart()
  {
   int count=ArraySize(g_sessions);
   for(int i=1; i<count; i++)
     {
      SessionInterval current=g_sessions[i];
      int j=i-1;
      while(j>=0 && g_sessions[j].start>current.start)
        {
         g_sessions[j+1]=g_sessions[j];
         j--;
        }
      g_sessions[j+1]=current;
     }
  }
//+------------------------------------------------------------------+
//| Joins overlapping and touching sessions into one open period     |
//+------------------------------------------------------------------+
void MergeSessions()
  {
//--- touching sessions (Mon 00:00-24:00, Tue 00:00-...) form one open period, so the
//--- countdown points to the real close instead of midnight
   int count=ArraySize(g_sessions);
   int merged=0;
   for(int i=0; i<count; i++)
     {
      if(merged>0 && g_sessions[i].start<=g_sessions[merged-1].end)
         g_sessions[merged-1].end=MathMax(g_sessions[merged-1].end, g_sessions[i].end);
      else
         g_sessions[merged++]=g_sessions[i];
     }
   ArrayResize(g_sessions, merged);
   MergeWeekWrap();
  }
//+------------------------------------------------------------------+
//| Joins the last session of the week with the first one            |
//+------------------------------------------------------------------+
void MergeWeekWrap()
  {
//--- a Saturday session running into Sunday continues the first session of the week
   int count=ArraySize(g_sessions);
   if(count<2 || g_sessions[count-1].end<g_sessions[0].start+SECONDS_PER_WEEK)
      return;
   g_sessions[count-1].end=MathMax(g_sessions[count-1].end, g_sessions[0].end+SECONDS_PER_WEEK);
   ArrayRemove(g_sessions, 0, 1);
  }
//+------------------------------------------------------------------+
//| Checks whether one session covers the whole week                 |
//+------------------------------------------------------------------+
bool IsAlwaysOpen()
  {
   return ArraySize(g_sessions)==1 && g_sessions[0].end-g_sessions[0].start>=SECONDS_PER_WEEK;
  }
//+------------------------------------------------------------------+
//| Returns the seconds from Sunday 00:00 for a server time          |
//+------------------------------------------------------------------+
int WeekOffset(const datetime serverTime)
  {
   MqlDateTime parts;
   TimeToStruct(serverTime, parts);
   return parts.day_of_week*SECONDS_PER_DAY+parts.hour*3600+parts.min*60+parts.sec;
  }
//+------------------------------------------------------------------+
//| Checks whether a time range touches any trade session            |
//+------------------------------------------------------------------+
bool OverlapsSession(const int offset, const int length)
  {
//--- true when [offset, offset + length) touches any session in this, the previous or the next week
   int count=ArraySize(g_sessions);
   if(count>0 && length>=SECONDS_PER_WEEK)
      return true;
   for(int i=0; i<count; i++)
      for(int week=-1; week<=1; week++)
        {
         int shift=week*SECONDS_PER_WEEK;
         if(g_sessions[i].start+shift<offset+length && g_sessions[i].end+shift>offset)
            return true;
        }
   return false;
  }
//+------------------------------------------------------------------+
//| Returns the seconds until the current session closes             |
//+------------------------------------------------------------------+
int SecondsToClose(const int offset)
  {
//--- seconds until the open session containing offset ends, or -1 when no session contains it
   for(int i=ArraySize(g_sessions)-1; i>=0; i--)
      for(int week=-1; week<=0; week++)
        {
         int shift=week*SECONDS_PER_WEEK;
         if(g_sessions[i].start+shift<=offset && offset<g_sessions[i].end+shift)
            return g_sessions[i].end+shift-offset;
        }
   return -1;
  }
//+------------------------------------------------------------------+
//| Returns the seconds until the next session opens                 |
//+------------------------------------------------------------------+
int SecondsToOpen(const int offset)
  {
   int best=INT_MAX;
   for(int i=ArraySize(g_sessions)-1; i>=0; i--)
     {
      int wait=g_sessions[i].start-offset;
      if(wait<=0)
         wait+=SECONDS_PER_WEEK;
      best=MathMin(best, wait);
     }
   return best;
  }
//+------------------------------------------------------------------+
//| Formats a number of seconds as [Nd ]hh:mm:ss                     |
//+------------------------------------------------------------------+
string FormatCountdown(const int seconds)
  {
   int days=seconds/SECONDS_PER_DAY;
   string clock=StringFormat("%02d:%02d:%02d", (seconds%SECONDS_PER_DAY)/3600, (seconds%3600)/60, seconds%60);
   return (days>0) ? StringFormat("%dd %s", days, clock) : clock;
  }
//+------------------------------------------------------------------+
//| Formats a server time as weekday and hh:mm                       |
//+------------------------------------------------------------------+
string FormatEventTime(const datetime eventTime)
  {
   MqlDateTime parts;
   TimeToStruct(eventTime, parts);
   return DAY_NAMES[parts.day_of_week]+" "+TimeToString(eventTime, TIME_MINUTES);
  }
//+------------------------------------------------------------------+
//| Builds the text of the status label                              |
//+------------------------------------------------------------------+
string BuildStatusText()
  {
//--- cases without a countdown
   if(SymbolInfoInteger(_Symbol, SYMBOL_TRADE_MODE)==SYMBOL_TRADE_MODE_DISABLED)
      return _Symbol+": trading disabled by broker";
   if(ArraySize(g_sessions)==0)
      return _Symbol+": broker defines no trade sessions";
   if(IsAlwaysOpen())
      return _Symbol+": trade session OPEN, no scheduled close";
//--- open or closed with countdown
   datetime now=TimeTradeServer();
   int offset=WeekOffset(now);
   int toClose=SecondsToClose(offset);
   if(toClose>=0)
      return _Symbol+": trade session OPEN, closes "+FormatEventTime(now+toClose)+" in "+FormatCountdown(toClose);
   int toOpen=SecondsToOpen(offset);
   return _Symbol+": trade session CLOSED, opens "+FormatEventTime(now+toOpen)+" in "+FormatCountdown(toOpen);
  }
//+------------------------------------------------------------------+
//| Finds a label name that no other instance uses                   |
//+------------------------------------------------------------------+
string FindFreeLabelName()
  {
//--- each instance on the chart gets its own label, so one never overwrites or deletes another's
   int suffix=1;
   while(ObjectFind(0, LABEL_PREFIX+IntegerToString(suffix))>=0)
      suffix++;
   return LABEL_PREFIX+IntegerToString(suffix);
  }
//+------------------------------------------------------------------+
//| Creates the status label in the selected chart corner            |
//+------------------------------------------------------------------+
void CreateStatusLabel()
  {
   string name=FindFreeLabelName();
   if(!ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0))
     {
      Print("Could not create the status label (error ", GetLastError(), "); the status will not be shown.");
      return;
     }
   g_labelName=name;
//--- anchor the text to the chosen corner
   bool lowerCorner=(InpCorner==CORNER_LEFT_LOWER || InpCorner==CORNER_RIGHT_LOWER);
   bool rightCorner=(InpCorner==CORNER_RIGHT_UPPER || InpCorner==CORNER_RIGHT_LOWER);
   ENUM_ANCHOR_POINT anchor=lowerCorner ? (rightCorner ? ANCHOR_RIGHT_LOWER : ANCHOR_LEFT_LOWER)
                                        : (rightCorner ? ANCHOR_RIGHT_UPPER : ANCHOR_LEFT_UPPER);
//--- label properties
   ObjectSetInteger(0, g_labelName, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, g_labelName, OBJPROP_ANCHOR, anchor);
   ObjectSetInteger(0, g_labelName, OBJPROP_XDISTANCE, 10);
   ObjectSetInteger(0, g_labelName, OBJPROP_YDISTANCE, 20);
   ObjectSetInteger(0, g_labelName, OBJPROP_COLOR, InpTextColor);
   ObjectSetInteger(0, g_labelName, OBJPROP_FONTSIZE, MathMax(InpFontSize, MIN_FONT_SIZE));
   ObjectSetInteger(0, g_labelName, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, g_labelName, OBJPROP_HIDDEN, true);
  }
//+------------------------------------------------------------------+
//| Writes the current status into the label                         |
//+------------------------------------------------------------------+
void UpdateStatusLabel()
  {
//--- without a label the failure was already reported once in CreateStatusLabel
   if(g_labelName=="")
      return;
   ObjectSetString(0, g_labelName, OBJPROP_TEXT, BuildStatusText());
   ChartRedraw();
  }
//+------------------------------------------------------------------+

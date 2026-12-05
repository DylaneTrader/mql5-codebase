//+------------------------------------------------------------------+
//|                                                 PacificClock.mq5 |
//| Shows US Pacific time (PST/PDT, daylight saving handled) just    |
//| above the chart's time scale, next to the broker time, plus the  |
//| Pacific time of the candle under the mouse.                      |
//+------------------------------------------------------------------+
#property copyright   "ACTrades83"
#property version     "1.00"
#property description "US Pacific time (PST/PDT) shown just above the broker time scale."
#property description "Daylight saving is followed automatically (2nd Sunday of March to 1st Sunday of November)."
#property indicator_chart_window
#property indicator_plots 0

//--- input parameters
input string InpPrefix      = "Pacific";      // Text before the time
input bool   InpShowSeconds = true;           // Show seconds on the clock
input bool   InpShowServer  = true;           // Also show the broker (server) time on the clock line
input bool   InpShowCursor  = true;           // Show the Pacific time of the candle under the mouse
input int    InpFontSize    = 9;              // Font size
input string InpFont        = "Arial";        // Font
input color  InpColor       = clrDodgerBlue;  // Text colour
input int    InpXOffset     = 6;              // Clock: distance from the left edge (pixels)
input int    InpYOffset     = 3;              // Distance above the time scale (pixels)

//--- names of the two chart objects
#define CLOCK_NAME  "PacificClock_clock"
#define CURSOR_NAME "PacificClock_cursor"

//--- global variables
string   g_days[7] = {"Sun","Mon","Tue","Wed","Thu","Fri","Sat"};
datetime g_cursor_bar = 0;   // open time of the candle last under the mouse
//+------------------------------------------------------------------+
//| The n-th Sunday of a month, at 00:00 of that day                 |
//+------------------------------------------------------------------+
datetime NthSunday(const int year,const int month,const int n)
  {
   MqlDateTime t;
   ZeroMemory(t);
   t.year=year;
   t.mon=month;
   t.day=1;
   datetime first=StructToTime(t);
   MqlDateTime f;
   TimeToStruct(first,f);
   int to_sunday=(7-f.day_of_week)%7;
   return first+(datetime)((to_sunday+7*(n-1))*86400);
  }
//+------------------------------------------------------------------+
//| US Pacific time minus UTC, in seconds, at a UTC moment           |
//+------------------------------------------------------------------+
int PacificOffset(const datetime utc)
  {
   MqlDateTime u;
   TimeToStruct(utc,u);
   datetime dst_start=NthSunday(u.year,3,2)+10*3600;  // 02:00 PST = 10:00 UTC
   datetime dst_end  =NthSunday(u.year,11,1)+9*3600;  // 02:00 PDT = 09:00 UTC
   return (utc>=dst_start && utc<dst_end) ? -7*3600 : -8*3600;
  }
//+------------------------------------------------------------------+
//| PDT in summer time, PST in standard time                         |
//+------------------------------------------------------------------+
string ZoneName(const int offset) { return offset==-7*3600 ? "PDT" : "PST"; }
//+------------------------------------------------------------------+
//| Broker server time minus UTC, rounded to 15 minutes              |
//+------------------------------------------------------------------+
int ServerOffset()
  {
   double diff=(double)(TimeTradeServer()-TimeGMT());
   return (int)(MathRound(diff/900.0)*900);
  }
//+------------------------------------------------------------------+
//| Create a text label if it is missing and apply the settings      |
//+------------------------------------------------------------------+
void PrepareLabel(const string name,const ENUM_ANCHOR_POINT anchor)
  {
   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_LABEL,0,0,0);
   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_LOWER);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,anchor);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,InpFontSize);
   ObjectSetString(0,name,OBJPROP_FONT,InpFont);
   ObjectSetInteger(0,name,OBJPROP_COLOR,InpColor);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
  }
//+------------------------------------------------------------------+
//| Write the Pacific time (and the broker time) on the clock line   |
//+------------------------------------------------------------------+
void UpdateClock()
  {
   datetime utc=TimeGMT();
   int      off=PacificOffset(utc);
   int      fmt=InpShowSeconds ? (TIME_MINUTES|TIME_SECONDS) : TIME_MINUTES;
   string   txt=InpPrefix+" ("+ZoneName(off)+")  "+TimeToString(utc+off,fmt);
   if(InpShowServer)
      txt+="      Broker  "+TimeToString(TimeTradeServer(),fmt);
   PrepareLabel(CLOCK_NAME,ANCHOR_LEFT_LOWER);
   ObjectSetInteger(0,CLOCK_NAME,OBJPROP_XDISTANCE,InpXOffset);
   ObjectSetInteger(0,CLOCK_NAME,OBJPROP_YDISTANCE,InpYOffset);
   ObjectSetString(0,CLOCK_NAME,OBJPROP_TEXT,txt);
  }
//+------------------------------------------------------------------+
//| Find the candle under the mouse and label it                     |
//+------------------------------------------------------------------+
void UpdateCursor(const int x,const int y)
  {
   if(!InpShowCursor)
      return;
   int      sub=0;
   datetime bar_time=0;
   double   price=0;
//--- a candle is drawn centred on its time, so half a candle's width is added:
//--- the nearest candle is labelled, not the one to the left of the mouse
   int      half=(1<<(int)ChartGetInteger(0,CHART_SCALE))/2;
   if(!ChartXYToTimePrice(0,x+half,y,sub,bar_time,price) || bar_time<=0)
      return;
   int shift=iBarShift(_Symbol,_Period,bar_time);       // the candle that time falls in
   if(shift<0)
      return;
   g_cursor_bar=iTime(_Symbol,_Period,shift);
   DrawCursor();
  }
//+------------------------------------------------------------------+
//| Draw the candle label. It is tied to the candle (time/price),    |
//| not to a screen pixel, so it sits on the right candle after      |
//| scrolling and in saved screenshots                               |
//+------------------------------------------------------------------+
void DrawCursor()
  {
   if(!InpShowCursor || g_cursor_bar<=0)
      return;
//--- chart times are broker server time; the broker's offset from UTC right now is used for every candle
   datetime utc=g_cursor_bar-ServerOffset();
   int      off=PacificOffset(utc);
   datetime pac=utc+off;
   MqlDateTime p;
   TimeToStruct(pac,p);
   string txt=ZoneName(off)+" "+g_days[p.day_of_week]+" "+TimeToString(pac,TIME_MINUTES);
//--- price one text line above the clock line
   int      chart_h=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0);
   int      row=chart_h-(InpYOffset+InpFontSize*2+4);
   int      sub=0;
   datetime t=0;
   double   py=0;
   if(!ChartXYToTimePrice(0,10,row,sub,t,py))
      return;
   if(ObjectFind(0,CURSOR_NAME)<0)
      ObjectCreate(0,CURSOR_NAME,OBJ_TEXT,0,g_cursor_bar,py);
   ObjectMove(0,CURSOR_NAME,0,g_cursor_bar,py);
   ObjectSetInteger(0,CURSOR_NAME,OBJPROP_ANCHOR,ANCHOR_LOWER);
   ObjectSetInteger(0,CURSOR_NAME,OBJPROP_FONTSIZE,InpFontSize);
   ObjectSetString(0,CURSOR_NAME,OBJPROP_FONT,InpFont);
   ObjectSetInteger(0,CURSOR_NAME,OBJPROP_COLOR,InpColor);
   ObjectSetInteger(0,CURSOR_NAME,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,CURSOR_NAME,OBJPROP_HIDDEN,true);
   ObjectSetString(0,CURSOR_NAME,OBJPROP_TEXT,txt);
  }
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   ChartSetInteger(0,CHART_EVENT_MOUSE_MOVE,true);
   EventSetTimer(1);
   UpdateClock();
   ChartRedraw();
   return INIT_SUCCEEDED;
  }
//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectDelete(0,CLOCK_NAME);
   ObjectDelete(0,CURSOR_NAME);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//| Timer function: refresh the clock once a second                  |
//+------------------------------------------------------------------+
void OnTimer()
  {
   UpdateClock();
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//| ChartEvent function: mouse moves and chart changes               |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(id==CHARTEVENT_MOUSE_MOVE)
     {
      UpdateCursor((int)lparam,(int)dparam);
      ChartRedraw();
     }
   else
      if(id==CHARTEVENT_CHART_CHANGE)   // scrolled / zoomed / resized: keep the label one line above the clock
        {
         DrawCursor();
         ChartRedraw();
        }
  }
//+------------------------------------------------------------------+
//| Custom indicator iteration function (nothing to calculate)       |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
                const double &open[],const double &high[],const double &low[],const double &close[],
                const long &tick_volume[],const long &volume[],const int &spread[])
  {
   return rates_total;
  }
//+------------------------------------------------------------------+

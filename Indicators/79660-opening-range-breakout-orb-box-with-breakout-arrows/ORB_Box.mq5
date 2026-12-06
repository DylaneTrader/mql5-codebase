//+------------------------------------------------------------------+
//|                                                      ORB_Box.mq5 |
//|                                         Copyright 2026, Your Name |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Your Name"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Opening Range Breakout (ORB) box with breakout arrows."
#property description "Draws the high/low box of the first minutes of a session,"
#property description "extends the range levels through the session and marks the breakouts."

//--- the indicator is drawn in the main chart window
#property indicator_chart_window
#property indicator_buffers 4
#property indicator_plots   4

//--- plot 1: buy breakout arrow
#property indicator_label1  "ORB Buy"
#property indicator_type1   DRAW_ARROW
//--- plot 2: sell breakout arrow
#property indicator_label2  "ORB Sell"
#property indicator_type2   DRAW_ARROW
//--- plot 3: opening range high, extended through the session
#property indicator_label3  "ORB High"
#property indicator_type3   DRAW_LINE
//--- plot 4: opening range low, extended through the session
#property indicator_label4  "ORB Low"
#property indicator_type4   DRAW_LINE

//+------------------------------------------------------------------+
//| Enumerations                                                     |
//+------------------------------------------------------------------+
enum ENUM_ORB_BREAK_MODE
  {
   ORB_BREAK_CLOSE = 0,   // Bar close beyond the range
   ORB_BREAK_WICK  = 1    // Bar High/Low beyond the range
  };

//+------------------------------------------------------------------+
//| Input parameters                                                 |
//+------------------------------------------------------------------+
input group "Opening range (broker server time)"
input int                 InpStartHour         = 9;               // Range start: hour (0-23)
input int                 InpStartMinute       = 0;               // Range start: minute (0-59)
input int                 InpRangeMinutes      = 30;              // Range duration in minutes
input int                 InpSessionEndHour    = 17;              // Signals stop at: hour (0-23)
input int                 InpSessionEndMinute  = 0;               // Signals stop at: minute (0-59)

input group "Breakout rules"
input ENUM_ORB_BREAK_MODE InpBreakMode         = ORB_BREAK_CLOSE; // Breakout trigger
input int                 InpBreakBufferPoints = 0;               // Extra distance beyond the range (points)
input bool                InpFirstBreakoutOnly = true;            // true: one signal per day, false: one per direction

input group "Drawing"
input int                 InpDaysToDraw        = 10;              // Number of recent days with a drawn box
input color               InpBoxColor          = clrDodgerBlue;   // Box color
input ENUM_LINE_STYLE     InpBoxStyle          = STYLE_DASH;      // Box border style
input int                 InpBoxWidth          = 1;               // Box border width
input bool                InpFillBox           = false;           // Fill the box
input color               InpLevelColor        = clrSilver;       // Range high/low level color
input color               InpBuyColor          = clrLime;         // Buy arrow color
input color               InpSellColor         = clrRed;          // Sell arrow color
input int                 InpArrowSize         = 2;               // Arrow size (1-5)
input int                 InpArrowOffsetPoints = 30;              // Arrow distance from the bar (points)

input group "Alerts (sent once, on the closed breakout bar)"
input bool                InpAlertPopup        = true;            // Pop-up alert
input bool                InpAlertSound        = false;           // Play alert sound
input bool                InpAlertPush         = false;           // Push notification
input bool                InpAlertEmail        = false;           // E-mail notification

//+------------------------------------------------------------------+
//| Indicator buffers (plot order = buffer index, usable via iCustom)|
//+------------------------------------------------------------------+
double g_BuyBuffer[];    // 0: buy arrow price level or EMPTY_VALUE
double g_SellBuffer[];   // 1: sell arrow price level or EMPTY_VALUE
double g_HighBuffer[];   // 2: opening range high (after the range is complete)
double g_LowBuffer[];    // 3: opening range low (after the range is complete)

//+------------------------------------------------------------------+
//| Global variables                                                 |
//+------------------------------------------------------------------+
int      g_startMin;        // range start, minutes since midnight
int      g_rangeEndMin;     // range end (exclusive), minutes since midnight
int      g_endMin;          // session end (exclusive), minutes since midnight
int      g_rangeMin;        // effective range length in minutes (a whole number of bars)
bool     g_disabled;        // true on timeframes where an intraday range is impossible
string   g_prefix;          // unique prefix of the chart objects of this instance
datetime g_lastAlertBar;    // open time of the last bar already checked for alerts
int      g_lastCleanDay;    // day number for which old boxes were last removed

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- validate the time inputs
   if(InpStartHour<0 || InpStartHour>23 || InpStartMinute<0 || InpStartMinute>59 ||
      InpSessionEndHour<0 || InpSessionEndHour>23 || InpSessionEndMinute<0 || InpSessionEndMinute>59)
     {
      Print("ORB Box: hours must be 0-23 and minutes 0-59.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpRangeMinutes<1 || InpDaysToDraw<1 || InpBoxWidth<1 || InpArrowSize<1 || InpArrowSize>5 ||
      InpBreakBufferPoints<0 || InpArrowOffsetPoints<0)
     {
      Print("ORB Box: range minutes, days, widths and sizes must be positive; buffers must not be negative.");
      return(INIT_PARAMETERS_INCORRECT);
     }

//--- timeframe in minutes
   int tfMinutes=PeriodSeconds()/60;
   g_disabled=(tfMinutes>=1440);
   if(g_disabled)
      Print("ORB Box: daily and higher timeframes have no intraday opening range - nothing is drawn.");
   if(tfMinutes<1)
      tfMinutes=1;

//--- the range is rounded up to a whole number of bars of the current timeframe,
//--- so it is exact on any chart (e.g. 30 min on H1 becomes one H1 bar)
   g_rangeMin=((InpRangeMinutes+tfMinutes-1)/tfMinutes)*tfMinutes;
   if(g_rangeMin!=InpRangeMinutes && !g_disabled)
      PrintFormat("ORB Box: the range was rounded to %d minutes (whole bars of the current timeframe).",g_rangeMin);

//--- convert the session times to minutes since midnight
   g_startMin    = InpStartHour*60+InpStartMinute;
   g_rangeEndMin = g_startMin+g_rangeMin;
   g_endMin      = InpSessionEndHour*60+InpSessionEndMinute;

//--- the range and the breakout window must fit into one calendar day
   if(!g_disabled && g_rangeEndMin>=g_endMin)
     {
      Print("ORB Box: the session end must be later than the end of the opening range (same day).");
      return(INIT_PARAMETERS_INCORRECT);
     }

//--- indicator buffers
   SetIndexBuffer(0,g_BuyBuffer,INDICATOR_DATA);
   SetIndexBuffer(1,g_SellBuffer,INDICATOR_DATA);
   SetIndexBuffer(2,g_HighBuffer,INDICATOR_DATA);
   SetIndexBuffer(3,g_LowBuffer,INDICATOR_DATA);

//--- arrows: Wingdings 233 = up arrow, 234 = down arrow
   PlotIndexSetInteger(0,PLOT_ARROW,233);
   PlotIndexSetInteger(0,PLOT_LINE_COLOR,InpBuyColor);
   PlotIndexSetInteger(0,PLOT_LINE_WIDTH,InpArrowSize);
   PlotIndexSetInteger(1,PLOT_ARROW,234);
   PlotIndexSetInteger(1,PLOT_LINE_COLOR,InpSellColor);
   PlotIndexSetInteger(1,PLOT_LINE_WIDTH,InpArrowSize);

//--- range levels: thin dotted lines
   for(int p=2; p<=3; p++)
     {
      PlotIndexSetInteger(p,PLOT_LINE_COLOR,InpLevelColor);
      PlotIndexSetInteger(p,PLOT_LINE_STYLE,STYLE_DOT);
      PlotIndexSetInteger(p,PLOT_LINE_WIDTH,1);
     }

//--- empty values are not drawn (this also creates the gaps between days)
   for(int p=0; p<4; p++)
      PlotIndexSetDouble(p,PLOT_EMPTY_VALUE,EMPTY_VALUE);

//--- unique object prefix, so several instances do not interfere
   g_prefix       = StringFormat("ORB_%d_%d_%d_",g_startMin,g_rangeEndMin,g_endMin);
   g_lastAlertBar = 0;
   g_lastCleanDay = -1;

   IndicatorSetString(INDICATOR_SHORTNAME,
                      StringFormat("ORB Box(%02d:%02d, %d min)",InpStartHour,InpStartMinute,g_rangeMin));
   IndicatorSetInteger(INDICATOR_DIGITS,_Digits);
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//--- remove only the boxes created by this instance
   ObjectsDeleteAll(0,g_prefix,0,OBJ_RECTANGLE);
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
   if(rates_total<2)
      return(0);

//--- unsupported timeframe: keep the buffers empty
   if(g_disabled)
     {
      for(int i=(prev_calculated>0 ? prev_calculated-1 : 0); i<rates_total; i++)
        {
         g_BuyBuffer[i]  = EMPTY_VALUE;
         g_SellBuffer[i] = EMPTY_VALUE;
         g_HighBuffer[i] = EMPTY_VALUE;
         g_LowBuffer[i]  = EMPTY_VALUE;
        }
      return(rates_total);
     }

//--- 1) find the first bar to (re)calculate
   int start=0;
   if(prev_calculated>0)
     {
      //--- recalculate from the last known bar ...
      start=prev_calculated-1;
      //--- ... moved back to the first bar of its day, because the range
      //--- state (high/low, signals) is rebuilt for one day at a time
      int dayKey=(int)(time[start]/86400);
      while(start>0 && (int)(time[start-1]/86400)==dayKey)
         start--;
     }

//--- 2) values reused inside the loop
   const double buffer = InpBreakBufferPoints*_Point;     // breakout buffer in price
   const double offset = InpArrowOffsetPoints*_Point;     // arrow offset in price
   const datetime drawLimit=(datetime)(time[rates_total-1]-(long)InpDaysToDraw*86400);

//--- remove boxes that fell out of the drawing window (once per day)
   int lastDay=(int)(time[rates_total-1]/86400);
   if(lastDay!=g_lastCleanDay)
     {
      DeleteOldBoxes((int)(drawLimit/86400));
      g_lastCleanDay=lastDay;
     }

//--- 3) day state, rebuilt as the loop moves through the bars
   int    curDay    = -1;       // day number (days since 1970) of the current bar
   double rangeHigh = 0.0;      // high of the opening range
   double rangeLow  = 0.0;      // low of the opening range
   bool   haveRange = false;    // at least one bar of the range was found
   bool   buyDone   = false;    // a buy signal was already given today
   bool   sellDone  = false;    // a sell signal was already given today

   for(int i=start; i<rates_total && !IsStopped(); i++)
     {
      //--- clear the buffers of this bar
      g_BuyBuffer[i]  = EMPTY_VALUE;
      g_SellBuffer[i] = EMPTY_VALUE;
      g_HighBuffer[i] = EMPTY_VALUE;
      g_LowBuffer[i]  = EMPTY_VALUE;

      //--- a new day resets the state
      int day=(int)(time[i]/86400);
      if(day!=curDay)
        {
         curDay    = day;
         haveRange = false;
         buyDone   = false;
         sellDone  = false;
         rangeHigh = 0.0;
         rangeLow  = 0.0;
        }

      //--- time of the bar, in minutes since midnight
      int tod=(int)((time[i]%86400)/60);

      //--- A) bar inside the opening range: extend the range and the box
      if(tod>=g_startMin && tod<g_rangeEndMin)
        {
         if(!haveRange)
           {
            rangeHigh = high[i];
            rangeLow  = low[i];
            haveRange = true;
           }
         else
           {
            rangeHigh = MathMax(rangeHigh,high[i]);
            rangeLow  = MathMin(rangeLow,low[i]);
           }
         if(time[i]>=drawLimit)
            DrawBox(day,rangeHigh,rangeLow);
        }
      //--- B) range is complete and the session is still open: levels and breakouts
      else if(haveRange && tod>=g_rangeEndMin && tod<g_endMin)
        {
         g_HighBuffer[i] = rangeHigh;
         g_LowBuffer[i]  = rangeLow;

         bool up=false, down=false;
         if(InpBreakMode==ORB_BREAK_CLOSE)
           {
            up   = (close[i]>rangeHigh+buffer);
            down = (close[i]<rangeLow-buffer);
           }
         else
           {
            up   = (high[i]>rangeHigh+buffer);
            down = (low[i]<rangeLow-buffer);
           }

         //--- both sides broken on one bar: keep the side of the candle direction
         if(up && down)
           {
            if(close[i]>=open[i])
               down=false;
            else
               up=false;
           }

         //--- "first breakout only": nothing after the first signal of the day
         if(InpFirstBreakoutOnly && (buyDone || sellDone))
           {
            up   = false;
            down = false;
           }

         if(up && !buyDone)
           {
            g_BuyBuffer[i]=low[i]-offset;
            buyDone=true;
           }
         if(down && !sellDone)
           {
            g_SellBuffer[i]=high[i]+offset;
            sellDone=true;
           }
        }
     }

//--- 4) alerts: only for a new closed bar, never for the history
   int last=rates_total-2;                       // last fully closed bar
   if(prev_calculated==0)
      g_lastAlertBar=time[last];
   else
      if(time[last]>g_lastAlertBar)
        {
         g_lastAlertBar=time[last];
         if(g_BuyBuffer[last]!=EMPTY_VALUE)
            SendAlert("BUY",close[last]);
         if(g_SellBuffer[last]!=EMPTY_VALUE)
            SendAlert("SELL",close[last]);
        }

   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Creates or updates the box of the given day                      |
//+------------------------------------------------------------------+
void DrawBox(const int day,const double hi,const double lo)
  {
   string name=g_prefix+IntegerToString(day);

   if(ObjectFind(0,name)<0)
     {
      //--- box spans the opening range in time and High..Low in price
      datetime t1=(datetime)((long)day*86400+g_startMin*60);
      datetime t2=(datetime)((long)day*86400+g_rangeEndMin*60);
      if(!ObjectCreate(0,name,OBJ_RECTANGLE,0,t1,hi,t2,lo))
         return;
      ObjectSetInteger(0,name,OBJPROP_COLOR,InpBoxColor);
      ObjectSetInteger(0,name,OBJPROP_STYLE,InpBoxStyle);
      ObjectSetInteger(0,name,OBJPROP_WIDTH,InpBoxWidth);
      ObjectSetInteger(0,name,OBJPROP_FILL,InpFillBox);
      ObjectSetInteger(0,name,OBJPROP_BACK,true);          // behind the candles
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
      ObjectSetString(0,name,OBJPROP_TOOLTIP,"Opening range");
     }
   else
     {
      //--- update only when the range changed (avoids useless redraws)
      if(ObjectGetDouble(0,name,OBJPROP_PRICE,0)!=hi)
         ObjectSetDouble(0,name,OBJPROP_PRICE,0,hi);
      if(ObjectGetDouble(0,name,OBJPROP_PRICE,1)!=lo)
         ObjectSetDouble(0,name,OBJPROP_PRICE,1,lo);
     }
  }

//+------------------------------------------------------------------+
//| Deletes the boxes of this instance older than the given day      |
//+------------------------------------------------------------------+
void DeleteOldBoxes(const int cutoffDay)
  {
   int prefixLen=StringLen(g_prefix);
   for(int i=ObjectsTotal(0,0,OBJ_RECTANGLE)-1; i>=0; i--)
     {
      string name=ObjectName(0,i,0,OBJ_RECTANGLE);
      if(StringFind(name,g_prefix)!=0)
         continue;                                   // not our object
      int day=(int)StringToInteger(StringSubstr(name,prefixLen));
      if(day<cutoffDay)
         ObjectDelete(0,name);
     }
  }

//+------------------------------------------------------------------+
//| Sends the enabled alerts                                         |
//+------------------------------------------------------------------+
void SendAlert(const string direction,const double price)
  {
   string tf  = StringSubstr(EnumToString(Period()),7);   // PERIOD_M15 -> M15
   string msg = StringFormat("ORB Box: %s breakout on %s %s, close %s",
                             direction,_Symbol,tf,DoubleToString(price,_Digits));
   if(InpAlertPopup)
      Alert(msg);
   if(InpAlertSound)
      PlaySound("alert.wav");
   if(InpAlertPush)
      SendNotification(msg);
   if(InpAlertEmail)
      SendMail("ORB Box signal",msg);
  }
//+------------------------------------------------------------------+

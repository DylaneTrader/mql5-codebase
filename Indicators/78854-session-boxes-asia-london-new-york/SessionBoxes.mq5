//+------------------------------------------------------------------+
//|                                                 SessionBoxes.mq5 |
//|      Draws Asia, London and New York session boxes (high/low).   |
//+------------------------------------------------------------------+
#property copyright   "stille100"
#property link        "https://www.mql5.com/en/users/stille100"
#property version     "1.00"
#property description "Draws Asia, London and New York session boxes with each session's high and low."
#property description "Session hours are in broker server time. Works on M1-H1 charts."
#property indicator_chart_window
#property indicator_plots 0

//--- inputs
input int    InpDays        = 10;              // Number of days to draw
input int    InpAsiaStart   = 0;               // Asia start hour (server time)
input int    InpAsiaEnd     = 9;               // Asia end hour
input int    InpLondonStart = 8;               // London start hour
input int    InpLondonEnd   = 17;              // London end hour
input int    InpNYStart     = 13;              // New York start hour
input int    InpNYEnd       = 22;              // New York end hour
input color  InpAsiaColor   = clrMediumPurple; // Asia color
input color  InpLondonColor = clrDodgerBlue;   // London color
input color  InpNYColor     = clrDarkOrange;   // New York color
input bool   InpFill        = false;           // Fill boxes
input bool   InpShowLabels  = true;            // Show session names

#define PREFIX "SessBox_"

datetime g_lastRun = 0;

//+------------------------------------------------------------------+
int OnInit()
  {
   IndicatorSetString(INDICATOR_SHORTNAME, "Session Boxes");
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, PREFIX);
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Create or move a rectangle                                       |
//+------------------------------------------------------------------+
void SetRect(const string name, datetime t1, double p1, datetime t2, double p2, color clr)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_RECTANGLE, 0, t1, p1, t2, p2);
      ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
      ObjectSetInteger(0, name, OBJPROP_FILL, InpFill);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   else
     {
      ObjectMove(0, name, 0, t1, p1);
      ObjectMove(0, name, 1, t2, p2);
     }
  }

//+------------------------------------------------------------------+
//| Create or move a text label                                      |
//+------------------------------------------------------------------+
void SetLabel(const string name, datetime t, double p, const string text, color clr)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_TEXT, 0, t, p);
      ObjectSetString(0, name, OBJPROP_TEXT, text);
      ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 8);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_LOWER);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   else
      ObjectMove(0, name, 0, t, p);
  }

//+------------------------------------------------------------------+
//| Draw one session for one day                                     |
//+------------------------------------------------------------------+
void DrawSession(const string tag, datetime dayStart, int hStart, int hEnd, color clr)
  {
   datetime t1 = dayStart + hStart * 3600;
   datetime t2 = dayStart + hEnd * 3600;
   if(hEnd <= hStart)
      t2 += 86400;                     // session crosses midnight

   datetime now = TimeCurrent();
   if(t1 > now)
      return;                          // session not started yet

   datetime tStop = (t2 < now) ? t2 : now;

   double highs[], lows[];
   int n1 = CopyHigh(_Symbol, _Period, t1, tStop - 1, highs);
   int n2 = CopyLow(_Symbol, _Period, t1, tStop - 1, lows);
   if(n1 <= 0 || n2 <= 0)
      return;

   double hi = highs[ArrayMaximum(highs)];
   double lo = lows[ArrayMinimum(lows)];

   string name = PREFIX + tag + "_" + TimeToString(dayStart, TIME_DATE);
   SetRect(name, t1, hi, t2, lo, clr);
   if(InpShowLabels)
      SetLabel(name + "_lbl", t1, hi, tag, clr);
  }

//+------------------------------------------------------------------+
void DrawAll()
  {
   for(int i = 0; i < InpDays; i++)
     {
      datetime day = iTime(_Symbol, PERIOD_D1, i);
      if(day == 0)
         continue;
      DrawSession("Asia",     day, InpAsiaStart,   InpAsiaEnd,   InpAsiaColor);
      DrawSession("London",   day, InpLondonStart, InpLondonEnd, InpLondonColor);
      DrawSession("New York", day, InpNYStart,     InpNYEnd,     InpNYColor);
     }
   ChartRedraw(0);
  }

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
   //--- sessions only make sense on H1 and lower
   if(PeriodSeconds(_Period) > 3600)
     {
      ObjectsDeleteAll(0, PREFIX);
      return(rates_total);
     }

   //--- redraw at most once per second
   datetime now = TimeCurrent();
   if(prev_calculated == 0 || now != g_lastRun)
     {
      g_lastRun = now;
      DrawAll();
     }
   return(rates_total);
  }
//+------------------------------------------------------------------+

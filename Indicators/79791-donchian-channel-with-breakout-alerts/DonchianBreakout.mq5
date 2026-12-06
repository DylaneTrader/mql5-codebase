//+------------------------------------------------------------------+
//|                                              DonchianBreakout.mq5 |
//|                                         Copyright 2026, Author   |
//|                                         https://www.mql5.com     |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Author"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Donchian Channel with breakout arrows and alerts."
#property description "Upper = highest high, Lower = lowest low of the last N bars."
#property description "A breakout is signaled when price leaves the channel of the previous bar."

#property indicator_chart_window
#property indicator_buffers 7
#property indicator_plots   5

//--- plot 1: upper band
#property indicator_label1  "Upper"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrDodgerBlue
#property indicator_style1  STYLE_SOLID
#property indicator_width1  1
//--- plot 2: middle line
#property indicator_label2  "Middle"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrGray
#property indicator_style2  STYLE_DOT
#property indicator_width2  1
//--- plot 3: lower band
#property indicator_label3  "Lower"
#property indicator_type3   DRAW_LINE
#property indicator_color3  clrDodgerBlue
#property indicator_style3  STYLE_SOLID
#property indicator_width3  1
//--- plot 4: bullish breakout arrow
#property indicator_label4  "Breakout Up"
#property indicator_type4   DRAW_ARROW
#property indicator_color4  clrLime
#property indicator_width4  2
//--- plot 5: bearish breakout arrow
#property indicator_label5  "Breakout Down"
#property indicator_type5   DRAW_ARROW
#property indicator_color5  clrRed
#property indicator_width5  2

//+------------------------------------------------------------------+
//| What counts as a breakout of the previous channel                |
//+------------------------------------------------------------------+
enum ENUM_DON_BREAKOUT
  {
   DON_BREAKOUT_CLOSE   = 0, // Close beyond the previous channel
   DON_BREAKOUT_EXTREME = 1  // High above / Low below the previous channel
  };

//--- inputs
input group "Channel"
input int               InpPeriod        = 20;                    // Channel period in bars (2 or more)
input bool              InpShowMiddle    = true;                  // Show the middle line

input group "Breakout"
input ENUM_DON_BREAKOUT InpBreakoutBy    = DON_BREAKOUT_CLOSE;    // Breakout condition
input bool              InpShowArrows    = true;                  // Draw breakout arrows on the chart

input group "Alerts"
input bool              InpAlertPopup    = true;                  // Show an alert window
input bool              InpAlertPush     = false;                 // Send a push notification
input bool              InpAlertEmail    = false;                 // Send an e-mail
input bool              InpAlertOnBarClose = true;                // Alert on the closed bar (false = on the forming bar)

input group "Display"
input bool              InpShowInfoLabel = true;                  // Show label with channel values and status
input color             InpLabelColor    = clrSilver;             // Info label color

//--- indicator buffers
double BufUpper[];     // highest high of the last InpPeriod bars
double BufMiddle[];    // (upper + lower) / 2
double BufLower[];     // lowest low of the last InpPeriod bars
double BufArrowUp[];   // bullish breakout arrow (at the Low of the bar)
double BufArrowDn[];   // bearish breakout arrow (at the High of the bar)
double CalcState[];    // +1 price above the previous channel, -1 below, 0 inside
double CalcSignal[];   // +1 / -1 on the first bar of a breakout, otherwise 0

//--- globals
int      g_firstBar  = 0;   // first bar with a complete channel window
datetime g_alertTime = 0;   // time of the bar that was alerted last
int      g_alertDir  = 0;   // direction of the last alert (+1 / -1)
string   g_prefix    = "";  // prefix of the chart objects created by this instance

//+------------------------------------------------------------------+
//| Sends the alert through the selected channels                    |
//+------------------------------------------------------------------+
void SendAlert(const int dir, const double price)
  {
   string msg = StringFormat("%s %s: Donchian(%d) %s breakout, price %s",
                             _Symbol,
                             StringSubstr(EnumToString((ENUM_TIMEFRAMES)_Period), 7),
                             InpPeriod,
                             (dir > 0) ? "bullish" : "bearish",
                             DoubleToString(price, _Digits));
   if(InpAlertPopup)
      Alert(msg);
   if(InpAlertPush)
      SendNotification(msg);
   if(InpAlertEmail)
      SendMail("Donchian breakout " + _Symbol, msg);
  }
//+------------------------------------------------------------------+
//| Creates/updates the info label in the chart window               |
//+------------------------------------------------------------------+
void UpdateInfoLabel(const int last)
  {
   string name = g_prefix + "Info";
   if(ObjectFind(0, name) < 0)
     {
      if(!ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0))
         return;
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_XDISTANCE, 10);
      ObjectSetInteger(0, name, OBJPROP_YDISTANCE, 20);
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 9);
      ObjectSetString(0, name, OBJPROP_FONT, "Arial");
      ObjectSetInteger(0, name, OBJPROP_COLOR, InpLabelColor);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }

   string text = "Donchian(" + IntegerToString(InpPeriod) + "): n/a";
   if(BufUpper[last] != EMPTY_VALUE)
     {
      string status = "Inside";
      if(CalcState[last] > 0.5)
         status = "Breakout UP";
      if(CalcState[last] < -0.5)
         status = "Breakout DOWN";
      text = StringFormat("Donchian(%d) | Upper %s | Lower %s | Width %.0f pts | %s",
                          InpPeriod,
                          DoubleToString(BufUpper[last], _Digits),
                          DoubleToString(BufLower[last], _Digits),
                          (BufUpper[last] - BufLower[last]) / _Point,
                          status);
     }
   ObjectSetString(0, name, OBJPROP_TEXT, text);
  }
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- validate inputs
   if(InpPeriod < 2)
     {
      Print("InpPeriod must be 2 or more.");
      return(INIT_PARAMETERS_INCORRECT);
     }

   g_firstBar = InpPeriod - 1;

//--- indicator buffers
   SetIndexBuffer(0, BufUpper,   INDICATOR_DATA);
   SetIndexBuffer(1, BufMiddle,  INDICATOR_DATA);
   SetIndexBuffer(2, BufLower,   INDICATOR_DATA);
   SetIndexBuffer(3, BufArrowUp, INDICATOR_DATA);
   SetIndexBuffer(4, BufArrowDn, INDICATOR_DATA);
   SetIndexBuffer(5, CalcState,  INDICATOR_CALCULATIONS);
   SetIndexBuffer(6, CalcSignal, INDICATOR_CALCULATIONS);

//--- plot properties
   for(int p = 0; p < 5; p++)
      PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   for(int p = 0; p < 3; p++)
      PlotIndexSetInteger(p, PLOT_DRAW_BEGIN, g_firstBar);
   PlotIndexSetInteger(3, PLOT_ARROW, 233);        // up arrow
   PlotIndexSetInteger(4, PLOT_ARROW, 234);        // down arrow
   PlotIndexSetInteger(3, PLOT_ARROW_SHIFT, 10);   // below the bar
   PlotIndexSetInteger(4, PLOT_ARROW_SHIFT, -10);  // above the bar

   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);
   IndicatorSetString(INDICATOR_SHORTNAME, "Donchian (" + IntegerToString(InpPeriod) + ")");

   g_prefix = "DON_" + IntegerToString((long)GetMicrosecondCount()) + "_";
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//--- remove every object created by this instance
   ObjectsDeleteAll(0, g_prefix);
   ChartRedraw(0);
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
   if(rates_total < InpPeriod + 2)
      return(0);

   int start;
   if(prev_calculated == 0)
     {
      //--- full recalculation: clear all buffers and objects
      ArrayInitialize(BufUpper,   EMPTY_VALUE);
      ArrayInitialize(BufMiddle,  EMPTY_VALUE);
      ArrayInitialize(BufLower,   EMPTY_VALUE);
      ArrayInitialize(BufArrowUp, EMPTY_VALUE);
      ArrayInitialize(BufArrowDn, EMPTY_VALUE);
      ArrayInitialize(CalcState,  0.0);
      ArrayInitialize(CalcSignal, 0.0);
      ObjectsDeleteAll(0, g_prefix);
      start = g_firstBar;
     }
   else
     {
      //--- incremental update: only the forming bar and new bars
      start = prev_calculated - 1;
     }

   for(int i = MathMax(start, g_firstBar); i < rates_total && !IsStopped(); i++)
     {
      //--- 1) channel: highest high and lowest low of the last InpPeriod bars (including bar i)
      int idxHigh = ArrayMaximum(high, i - InpPeriod + 1, InpPeriod);
      int idxLow  = ArrayMinimum(low,  i - InpPeriod + 1, InpPeriod);
      if(idxHigh < 0 || idxLow < 0)
         continue;

      double upper = high[idxHigh];
      double lower = low[idxLow];
      BufUpper[i]  = upper;
      BufLower[i]  = lower;
      BufMiddle[i] = InpShowMiddle ? (upper + lower) / 2.0 : EMPTY_VALUE;

      //--- 2) breakout: compare the bar with the channel of the PREVIOUS bar.
      //---    (the current channel contains the bar itself and cannot be broken by it)
      int state = 0;
      int sig   = 0;
      if(i > g_firstBar)
        {
         double refUpper = BufUpper[i - 1];
         double refLower = BufLower[i - 1];

         if(InpBreakoutBy == DON_BREAKOUT_CLOSE)
           {
            if(close[i] > refUpper)
               state = 1;
            else
               if(close[i] < refLower)
                  state = -1;
           }
         else
           {
            bool brokeUp   = (high[i] > refUpper);
            bool brokeDown = (low[i] < refLower);
            if(brokeUp && !brokeDown)
               state = 1;
            else
               if(brokeDown && !brokeUp)
                  state = -1;
               else
                  if(brokeUp && brokeDown)
                     state = (close[i] >= open[i]) ? 1 : -1;  // both sides: follow the candle
           }

         //--- signal only on the first bar of a breakout, not on every bar outside the channel
         int prevState = (int)CalcState[i - 1];
         if(state != 0 && state != prevState)
            sig = state;
        }

      CalcState[i]  = (double)state;
      CalcSignal[i] = (double)sig;

      BufArrowUp[i] = (InpShowArrows && sig > 0) ? low[i] : EMPTY_VALUE;
      BufArrowDn[i] = (InpShowArrows && sig < 0) ? high[i] : EMPTY_VALUE;
     }

//--- 3) alerts: once per bar and direction, never for the history loaded at start
   int last = rates_total - 1;
   int j    = InpAlertOnBarClose ? last - 1 : last;
   if(j > g_firstBar)
     {
      int dir = (int)CalcSignal[j];
      if(prev_calculated == 0)
        {
         g_alertTime = time[j];
         g_alertDir  = dir;
        }
      else
         if(dir != 0 && (time[j] != g_alertTime || dir != g_alertDir))
           {
            g_alertTime = time[j];
            g_alertDir  = dir;
            SendAlert(dir, close[j]);
           }
     }

//--- info label refers to the last (forming) bar
   if(InpShowInfoLabel)
     {
      UpdateInfoLabel(last);
      ChartRedraw(0);
     }

   return(rates_total);
  }
//+------------------------------------------------------------------+

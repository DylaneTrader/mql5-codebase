//+------------------------------------------------------------------+
//|                                          SessionVWAP_SD_Bands.mq5 |
//|                                         Copyright 2026, Author   |
//|                                         https://www.mql5.com     |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Author"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Session VWAP with Standard Deviation Bands."
#property description "VWAP and the volume-weighted standard deviation are accumulated"
#property description "from the start of each session (daily, weekly or monthly)."

#property indicator_chart_window
#property indicator_buffers 8
#property indicator_plots   5

//--- plot 1: session VWAP
#property indicator_label1  "VWAP"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrDodgerBlue
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2
//--- plot 2: upper band 1
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrDarkOrange
#property indicator_style2  STYLE_DASH
#property indicator_width2  1
//--- plot 3: lower band 1
#property indicator_type3   DRAW_LINE
#property indicator_color3  clrDarkOrange
#property indicator_style3  STYLE_DASH
#property indicator_width3  1
//--- plot 4: upper band 2
#property indicator_type4   DRAW_LINE
#property indicator_color4  clrFireBrick
#property indicator_style4  STYLE_DOT
#property indicator_width4  1
//--- plot 5: lower band 2
#property indicator_type5   DRAW_LINE
#property indicator_color5  clrFireBrick
#property indicator_style5  STYLE_DOT
#property indicator_width5  1

//+------------------------------------------------------------------+
//| Session reset period                                             |
//+------------------------------------------------------------------+
enum ENUM_VWAP_SESSION
  {
   VWAP_SESSION_DAILY   = 0, // Daily
   VWAP_SESSION_WEEKLY  = 1, // Weekly (starts Monday)
   VWAP_SESSION_MONTHLY = 2  // Monthly
  };

//--- inputs
input group "Session"
input ENUM_VWAP_SESSION InpSession      = VWAP_SESSION_DAILY; // Session reset period
input int               InpStartHour    = 0;                  // Session start hour, server time (0-23)
input int               InpStartMinute  = 0;                  // Session start minute (0-59)

input group "Calculation"
input ENUM_APPLIED_PRICE  InpPrice      = PRICE_TYPICAL;      // Price used for each bar
input ENUM_APPLIED_VOLUME InpVolume     = VOLUME_TICK;        // Volume used as weight (tick or real)
input double              InpMult1      = 1.0;                // Inner band multiplier (SD), > 0
input double              InpMult2      = 2.0;                // Outer band multiplier (SD), > 0
input int                 InpHistoryBars = 5000;              // Bars to calculate on load (0 = all)

input group "Display"
input bool   InpGapBetweenSessions = true;                    // Break the lines at each session open
input bool   InpDrawSessionLines   = true;                    // Draw vertical lines at session starts
input color  InpSessionLineColor   = clrDimGray;              // Session line color
input bool   InpShowInfoLabel      = true;                    // Show VWAP / SD / Z-score label
input color  InpLabelColor         = clrGray;                 // Info label color

//--- plot buffers
double BufVWAP[];   // session VWAP
double BufUp1[];    // VWAP + InpMult1 * SD
double BufLo1[];    // VWAP - InpMult1 * SD
double BufUp2[];    // VWAP + InpMult2 * SD
double BufLo2[];    // VWAP - InpMult2 * SD
//--- calculation buffers (running state of the session at every bar)
double CalcW[];     // cumulative volume (weight)
double CalcMean[];  // running volume-weighted mean price (= VWAP)
double CalcS[];     // running weighted sum of squared deviations

//--- globals
long   g_offset = 0;   // session start offset from 00:00, seconds
int    g_first  = 0;   // first bar index included in the calculation
string g_prefix = "";  // prefix of all chart objects created by this instance

//+------------------------------------------------------------------+
//| Returns a number that is identical for all bars of one session   |
//+------------------------------------------------------------------+
long SessionKey(const datetime t)
  {
//--- shift time so that the session start becomes 00:00
   long shifted = (long)t - g_offset;
   long day     = shifted / 86400;

   switch(InpSession)
     {
      case VWAP_SESSION_WEEKLY:
         //--- 1970-01-01 was a Thursday, +3 makes the week start on Monday
         return((day + 3) / 7);
      case VWAP_SESSION_MONTHLY:
        {
         MqlDateTime dt;
         TimeToStruct((datetime)shifted, dt);
         return((long)dt.year * 12 + dt.mon);
        }
      default:
         return(day);
     }
  }
//+------------------------------------------------------------------+
//| Returns the price of bar i according to the selected price type  |
//+------------------------------------------------------------------+
double BarPrice(const int i,
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[])
  {
   switch(InpPrice)
     {
      case PRICE_OPEN:
         return(open[i]);
      case PRICE_HIGH:
         return(high[i]);
      case PRICE_LOW:
         return(low[i]);
      case PRICE_MEDIAN:
         return((high[i] + low[i]) / 2.0);
      case PRICE_TYPICAL:
         return((high[i] + low[i] + close[i]) / 3.0);
      case PRICE_WEIGHTED:
         return((high[i] + low[i] + 2.0 * close[i]) / 4.0);
      default:
         return(close[i]);
     }
  }
//+------------------------------------------------------------------+
//| Draws a vertical line at the start of a session                  |
//+------------------------------------------------------------------+
void DrawSessionLine(const datetime t)
  {
   string name = g_prefix + "S_" + IntegerToString((long)t);
   if(ObjectFind(0, name) >= 0)
      return;
   if(!ObjectCreate(0, name, OBJ_VLINE, 0, t, 0))
      return;
   ObjectSetInteger(0, name, OBJPROP_COLOR, InpSessionLineColor);
   ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_DOT);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, name, OBJPROP_BACK, true);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
  }
//+------------------------------------------------------------------+
//| Creates/updates the info label (VWAP, SD and Z-score of price)   |
//+------------------------------------------------------------------+
void UpdateInfoLabel(const int last, const double price)
  {
   string name = g_prefix + "Info";
   if(ObjectFind(0, name) < 0)
     {
      if(!ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0))
         return;
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_XDISTANCE, 10);
      ObjectSetInteger(0, name, OBJPROP_YDISTANCE, 25);
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 9);
      ObjectSetString(0, name, OBJPROP_FONT, "Arial");
      ObjectSetInteger(0, name, OBJPROP_COLOR, InpLabelColor);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }

   string text = "VWAP: n/a";
   if(CalcW[last] > 0.0)
     {
      double vwap = CalcMean[last];
      double sd   = MathSqrt(MathMax(CalcS[last] / CalcW[last], 0.0));
      double z    = (sd > 0.0) ? (price - vwap) / sd : 0.0;
      text = StringFormat("VWAP %s | SD %s | Z %.2f",
                          DoubleToString(vwap, _Digits),
                          DoubleToString(sd, _Digits),
                          z);
     }
   ObjectSetString(0, name, OBJPROP_TEXT, text);
  }
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- validate inputs
   if(InpStartHour < 0 || InpStartHour > 23 || InpStartMinute < 0 || InpStartMinute > 59)
     {
      Print("Session start time is out of range (hour 0-23, minute 0-59).");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpMult1 <= 0.0 || InpMult2 <= 0.0)
     {
      Print("Band multipliers must be greater than zero.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpHistoryBars < 0)
     {
      Print("InpHistoryBars must be zero or positive.");
      return(INIT_PARAMETERS_INCORRECT);
     }

//--- warn if the timeframe is too coarse for the selected session
   int minDays = 1;
   if(InpSession == VWAP_SESSION_WEEKLY)
      minDays = 7;
   if(InpSession == VWAP_SESSION_MONTHLY)
      minDays = 28;
   if(PeriodSeconds() >= minDays * 86400)
      Print("Warning: the chart timeframe is not smaller than the session; the indicator will not be informative.");

//--- indicator buffers
   SetIndexBuffer(0, BufVWAP,   INDICATOR_DATA);
   SetIndexBuffer(1, BufUp1,    INDICATOR_DATA);
   SetIndexBuffer(2, BufLo1,    INDICATOR_DATA);
   SetIndexBuffer(3, BufUp2,    INDICATOR_DATA);
   SetIndexBuffer(4, BufLo2,    INDICATOR_DATA);
   SetIndexBuffer(5, CalcW,     INDICATOR_CALCULATIONS);
   SetIndexBuffer(6, CalcMean,  INDICATOR_CALCULATIONS);
   SetIndexBuffer(7, CalcS,     INDICATOR_CALCULATIONS);

//--- plot properties
   for(int p = 0; p < 5; p++)
      PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetString(1, PLOT_LABEL, "Upper " + DoubleToString(InpMult1, 1) + " SD");
   PlotIndexSetString(2, PLOT_LABEL, "Lower " + DoubleToString(InpMult1, 1) + " SD");
   PlotIndexSetString(3, PLOT_LABEL, "Upper " + DoubleToString(InpMult2, 1) + " SD");
   PlotIndexSetString(4, PLOT_LABEL, "Lower " + DoubleToString(InpMult2, 1) + " SD");

   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);

   string sessionName = "Daily";
   if(InpSession == VWAP_SESSION_WEEKLY)
      sessionName = "Weekly";
   if(InpSession == VWAP_SESSION_MONTHLY)
      sessionName = "Monthly";
   IndicatorSetString(INDICATOR_SHORTNAME,
                      "Session VWAP (" + sessionName + ", " +
                      DoubleToString(InpMult1, 1) + "/" + DoubleToString(InpMult2, 1) + " SD)");

//--- session offset and unique object prefix for this instance
   g_offset = (long)InpStartHour * 3600 + (long)InpStartMinute * 60;
   g_prefix = "SVWAP_" + IntegerToString((long)GetMicrosecondCount()) + "_";

   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//--- remove every object created by this instance (lines and label)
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
   if(rates_total < 2)
      return(0);

   int start;
   if(prev_calculated == 0)
     {
      //--- full recalculation: reset buffers and objects
      g_first = 0;
      if(InpHistoryBars > 0 && InpHistoryBars < rates_total)
         g_first = rates_total - InpHistoryBars;

      ArrayInitialize(BufVWAP,  EMPTY_VALUE);
      ArrayInitialize(BufUp1,   EMPTY_VALUE);
      ArrayInitialize(BufLo1,   EMPTY_VALUE);
      ArrayInitialize(BufUp2,   EMPTY_VALUE);
      ArrayInitialize(BufLo2,   EMPTY_VALUE);
      ArrayInitialize(CalcW,    0.0);
      ArrayInitialize(CalcMean, 0.0);
      ArrayInitialize(CalcS,    0.0);

      ObjectsDeleteAll(0, g_prefix);
      start = g_first;
     }
   else
     {
      //--- incremental update: only the last (forming) bar and new bars
      start = prev_calculated - 1;
     }

   for(int i = start; i < rates_total && !IsStopped(); i++)
     {
      //--- a new session begins when the session key changes
      bool newSession = (i == g_first) || (SessionKey(time[i]) != SessionKey(time[i - 1]));

      double w     = (InpVolume == VOLUME_REAL) ? (double)volume[i] : (double)tick_volume[i];
      double price = BarPrice(i, open, high, low, close);

      //--- running state: restart on a new session, otherwise continue from the previous bar
      double wSum = 0.0, mean = 0.0, s = 0.0;
      if(!newSession)
        {
         wSum = CalcW[i - 1];
         mean = CalcMean[i - 1];
         s    = CalcS[i - 1];
        }

      //--- weighted incremental (Welford) update: numerically stable
      if(w > 0.0)
        {
         wSum += w;
         double delta = price - mean;
         mean += delta * w / wSum;
         s    += w * delta * (price - mean);
        }

      CalcW[i]    = wSum;
      CalcMean[i] = mean;
      CalcS[i]    = s;

      //--- plot values
      if(wSum > 0.0)
        {
         double sd = MathSqrt(MathMax(s / wSum, 0.0));
         BufVWAP[i] = mean;
         BufUp1[i]  = mean + InpMult1 * sd;
         BufLo1[i]  = mean - InpMult1 * sd;
         BufUp2[i]  = mean + InpMult2 * sd;
         BufLo2[i]  = mean - InpMult2 * sd;
        }
      else
        {
         BufVWAP[i] = EMPTY_VALUE;
         BufUp1[i]  = EMPTY_VALUE;
         BufLo1[i]  = EMPTY_VALUE;
         BufUp2[i]  = EMPTY_VALUE;
         BufLo2[i]  = EMPTY_VALUE;
        }

      if(newSession)
        {
         //--- an empty first value prevents a line connecting two sessions
         if(InpGapBetweenSessions)
           {
            BufVWAP[i] = EMPTY_VALUE;
            BufUp1[i]  = EMPTY_VALUE;
            BufLo1[i]  = EMPTY_VALUE;
            BufUp2[i]  = EMPTY_VALUE;
            BufLo2[i]  = EMPTY_VALUE;
           }
         if(InpDrawSessionLines)
            DrawSessionLine(time[i]);
        }
     }

//--- info label refers to the last (current) bar
   if(InpShowInfoLabel)
     {
      UpdateInfoLabel(rates_total - 1, close[rates_total - 1]);
      ChartRedraw(0);
     }

   return(rates_total);
  }
//+------------------------------------------------------------------+

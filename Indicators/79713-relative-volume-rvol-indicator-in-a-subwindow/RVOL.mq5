//+------------------------------------------------------------------+
//|                                                         RVOL.mq5 |
//|                         Relative Volume indicator in a subwindow |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026"
#property link      "https://www.mql5.com"
#property version   "1.00"
#property description "Relative Volume (RVOL) = volume of a bar / average volume."
#property description "The average is taken over the previous N bars, or over the same"
#property description "time of day on the previous N days (intraday timeframes)."

#property indicator_separate_window
#property indicator_buffers 3
#property indicator_plots   1
#property indicator_minimum 0.0

//--- plot 1: RVOL colored histogram (colors are set from the inputs)
#property indicator_label1  "RVOL"
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_color1  clrGray,clrDodgerBlue,clrOrangeRed
#property indicator_style1  STYLE_SOLID
#property indicator_width1  3

//--- horizontal levels (values are set from the inputs in OnInit)
#property indicator_level1  1.0
#property indicator_level2  1.5
#property indicator_level3  3.0
#property indicator_levelcolor clrDimGray
#property indicator_levelstyle STYLE_DOT
#property indicator_levelwidth 1

//+------------------------------------------------------------------+
//| Enumerations                                                     |
//+------------------------------------------------------------------+
//--- how the "normal" volume is measured
enum ENUM_RVOL_MODE
  {
   RVOL_MODE_BARS,         // Previous N bars
   RVOL_MODE_SAME_TIME     // Same time of day, previous N days (intraday only)
  };

//--- volume used in the calculation
enum ENUM_RVOL_VOLUME
  {
   RVOL_VOL_TICK,          // Tick volume
   RVOL_VOL_REAL           // Real volume (falls back to tick volume if 0)
  };

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Baseline"
input ENUM_RVOL_MODE   InpMode         = RVOL_MODE_BARS;       // Average volume mode
input int              InpPeriod       = 20;                   // N: number of bars (or days) in the average
input ENUM_RVOL_VOLUME InpVolumeType   = RVOL_VOL_TICK;        // Volume type

input group "Levels"
input double           InpHighLevel    = 1.5;                  // RVOL level marking elevated volume
input double           InpExtremeLevel = 3.0;                  // RVOL level marking extreme volume

input group "Colors and label"
input color            InpColorNormal  = clrGray;              // Histogram color: RVOL below the high level
input color            InpColorHigh    = clrDodgerBlue;        // Histogram color: RVOL at or above the high level
input color            InpColorExtreme = clrOrangeRed;         // Histogram color: RVOL at or above the extreme level
input bool             InpShowLabel    = true;                 // Show the text label with the latest values
input color            InpLabelColor   = clrGray;              // Text label color

//+------------------------------------------------------------------+
//| Indicator buffers                                                |
//+------------------------------------------------------------------+
double BufRvol[];          // 0: RVOL values (histogram)
double BufColor[];         // 1: color index of each histogram bar
double BufVol[];           // 2: volume of each bar as double (calculation buffer)

//+------------------------------------------------------------------+
//| Global state                                                     |
//+------------------------------------------------------------------+
ENUM_RVOL_MODE g_mode;        // effective mode (may differ from the input on D1 and above)
string         g_shortName;   // indicator short name
string         g_labelName;   // name of the text label object
string         g_lastText;    // last text written to the label (avoids needless updates)
int            g_minDays;     // minimum number of days required in the same-time mode

//+------------------------------------------------------------------+
//| Color index for an RVOL value                                    |
//+------------------------------------------------------------------+
int ColorIndexOf(const double rvol)
  {
   if(rvol >= InpExtremeLevel)
      return(2);
   if(rvol >= InpHighLevel)
      return(1);
   return(0);
  }

//+------------------------------------------------------------------+
//| Value to text                                                    |
//+------------------------------------------------------------------+
string FormatValue(const double rvol)
  {
   if(rvol == EMPTY_VALUE)
      return("n/a");
   return(DoubleToString(rvol, 2) + "x");
  }

//+------------------------------------------------------------------+
//| Find the bar with exactly the given open time in time[0..last-1] |
//| Returns its index or -1 if there is no such bar                  |
//+------------------------------------------------------------------+
int FindExactBar(const datetime &time[], const int last, const datetime t)
  {
   int lo = 0;
   int hi = last;                          // search in [lo, hi)
   while(lo < hi)
     {
      int mid = (lo + hi) >> 1;
      if(time[mid] < t)
         lo = mid + 1;
      else
         hi = mid;
     }
   if(lo < last && time[lo] == t)
      return(lo);
   return(-1);
  }

//+------------------------------------------------------------------+
//| Average volume of the N bars preceding bar i                     |
//| Returns the number of bars used (0 if there is not enough data)  |
//+------------------------------------------------------------------+
int AverageOfPreviousBars(const int i, double &average)
  {
   average = 0.0;
   if(i < InpPeriod)
      return(0);                           // the full window is required

   double sum = 0.0;
   for(int k = 1; k <= InpPeriod; k++)
      sum += BufVol[i - k];
   average = sum / InpPeriod;
   return(InpPeriod);
  }

//+------------------------------------------------------------------+
//| Average volume of the bars that opened at the same time of day   |
//| on the previous days (weekends and holidays are skipped).        |
//| Returns the number of days used.                                 |
//+------------------------------------------------------------------+
int AverageOfSameTime(const datetime &time[], const int i, double &average)
  {
   average = 0.0;
   int      found    = 0;
   double   sum      = 0.0;
   int      max_days = InpPeriod * 2 + 5;  // calendar days to look back
   datetime t        = time[i];

   for(int d = 1; d <= max_days && found < InpPeriod; d++)
     {
      t -= 86400;                          // same time, one day earlier
      if(t < time[0])
         break;
      int idx = FindExactBar(time, i, t);
      if(idx >= 0)
        {
         sum += BufVol[idx];
         found++;
        }
     }

   if(found < g_minDays)
      return(0);
   average = sum / found;
   return(found);
  }

//+------------------------------------------------------------------+
//| Create or refresh the text label in the indicator subwindow      |
//+------------------------------------------------------------------+
void UpdateLabel(const int rates_total)
  {
   if(!InpShowLabel)
      return;

   int sub = ChartWindowFind();             // subwindow where this indicator runs
   if(sub < 0)
      return;

//--- (re)create the label if it is missing or sits in another subwindow
   int found_in = ObjectFind(0, g_labelName);
   if(found_in != sub)
     {
      if(found_in >= 0)
         ObjectDelete(0, g_labelName);
      if(!ObjectCreate(0, g_labelName, OBJ_LABEL, sub, 0, 0))
         return;
      ObjectSetInteger(0, g_labelName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, g_labelName, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, g_labelName, OBJPROP_XDISTANCE, 6);
      ObjectSetInteger(0, g_labelName, OBJPROP_YDISTANCE, 4);
      ObjectSetInteger(0, g_labelName, OBJPROP_COLOR, InpLabelColor);
      ObjectSetInteger(0, g_labelName, OBJPROP_FONTSIZE, 8);
      ObjectSetString(0, g_labelName, OBJPROP_FONT, "Arial");
      ObjectSetInteger(0, g_labelName, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, g_labelName, OBJPROP_HIDDEN, true);
      g_lastText = "";
     }

//--- last closed bar and the live (still forming) bar
   double closed_value = (rates_total >= 2) ? BufRvol[rates_total - 2] : EMPTY_VALUE;
   double live_value   = BufRvol[rates_total - 1];

   string status = "";
   if(closed_value != EMPTY_VALUE)
     {
      if(closed_value >= InpExtremeLevel)
         status = " (EXTREME)";
      else
         if(closed_value >= InpHighLevel)
            status = " (HIGH)";
         else
            status = " (normal)";
     }

   string text = "RVOL closed: " + FormatValue(closed_value) + status +
                 "   live: " + FormatValue(live_value);
   if(text != g_lastText)
     {
      ObjectSetString(0, g_labelName, OBJPROP_TEXT, text);
      g_lastText = text;
     }
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- validate inputs
   if(InpPeriod < 1)
     {
      Print("RVOL: N must be at least 1.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpHighLevel <= 0.0 || InpExtremeLevel < InpHighLevel)
     {
      Print("RVOL: levels must satisfy 0 < high level <= extreme level.");
      return(INIT_PARAMETERS_INCORRECT);
     }

//--- the same-time mode needs several bars per day
   g_mode = InpMode;
   if(g_mode == RVOL_MODE_SAME_TIME && PeriodSeconds() >= 86400)
     {
      Print("RVOL: the same-time mode needs an intraday timeframe, using previous N bars instead.");
      g_mode = RVOL_MODE_BARS;
     }
   g_minDays = MathMin(3, InpPeriod);       // minimum days with data in the same-time mode

//--- bind buffers
   SetIndexBuffer(0, BufRvol, INDICATOR_DATA);
   SetIndexBuffer(1, BufColor, INDICATOR_COLOR_INDEX);
   SetIndexBuffer(2, BufVol, INDICATOR_CALCULATIONS);
   ArraySetAsSeries(BufRvol, false);        // chronological indexing, 0 = oldest bar
   ArraySetAsSeries(BufColor, false);
   ArraySetAsSeries(BufVol, false);

//--- plot setup
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetInteger(0, PLOT_COLOR_INDEXES, 3);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 0, InpColorNormal);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 1, InpColorHigh);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 2, InpColorExtreme);
   PlotIndexSetInteger(0, PLOT_DRAW_BEGIN, InpPeriod);

//--- horizontal levels: baseline, elevated, extreme
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 0, 1.0);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 1, InpHighLevel);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 2, InpExtremeLevel);

//--- names
   g_shortName = "RVOL(" + (g_mode == RVOL_MODE_BARS ? "Bars" : "SameTime") +
                 "," + IntegerToString(InpPeriod) + ")";
   g_labelName = "RVOL_Label_" + g_shortName;
   g_lastText  = "";
   IndicatorSetString(INDICATOR_SHORTNAME, g_shortName);
   IndicatorSetInteger(INDICATOR_DIGITS, 2);

   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//--- remove the text label (it is created again on the next start)
   ObjectDelete(0, g_labelName);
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
   if(rates_total < 1)
      return(0);

//--- first call: calculate everything; later: only the last (still changing) bar and new bars
   int start = (prev_calculated > 0) ? prev_calculated - 1 : 0;

   for(int i = start; i < rates_total; i++)
     {
      //--- volume of the bar (stored as double, the averages read it from the buffer)
      double vol = (double)tick_volume[i];
      if(InpVolumeType == RVOL_VOL_REAL && volume[i] > 0)
         vol = (double)volume[i];
      BufVol[i] = vol;

      //--- average volume over the baseline window
      double average = 0.0;
      int    used    = 0;
      if(g_mode == RVOL_MODE_SAME_TIME)
         used = AverageOfSameTime(time, i, average);
      else
         used = AverageOfPreviousBars(i, average);

      //--- RVOL = volume / average volume
      if(used > 0 && average > 0.0)
        {
         double rvol = vol / average;
         BufRvol[i]  = rvol;
         BufColor[i] = ColorIndexOf(rvol);
        }
      else
        {
         BufRvol[i]  = EMPTY_VALUE;
         BufColor[i] = 0;
        }
     }

   UpdateLabel(rates_total);

   return(rates_total);
  }
//+------------------------------------------------------------------+

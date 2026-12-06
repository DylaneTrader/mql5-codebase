//+------------------------------------------------------------------+
//|                                             DailyPOC_ValueArea.mq5 |
//|                                         Copyright 2026, Author   |
//|                                         https://www.mql5.com     |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Author"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Point of Control (POC) and Value Area lines for every day."
#property description "A volume profile is built from the volume of the bars of each day;"
#property description "POC, Value Area High (VAH) and Value Area Low (VAL) are drawn as lines."

#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//--- inputs
input group "Profile"
input int              InpDays             = 5;            // Number of days to display (1 or more)
input int              InpSessionStartHour = 0;            // Day start hour, server time (0-23)
input int              InpBinPoints        = 10;           // Profile row height in points (1 or more)
input double           InpValueAreaPercent = 70.0;         // Value Area, % of the day volume (1-100)
input ENUM_APPLIED_VOLUME InpVolume        = VOLUME_TICK;  // Volume used for the profile (tick or real)

input group "Display"
input bool             InpFillValueArea    = false;        // Fill the Value Area with a rectangle
input bool             InpExtendToday      = true;         // Extend the lines of the current day to the right
input bool             InpShowLabels       = true;         // Show price labels of the current day levels
input color            InpPOCColor         = clrDarkOrange; // POC line color
input color            InpVAColor          = clrDodgerBlue; // VAH / VAL line color
input color            InpFillColor        = clrLightSteelBlue; // Value Area rectangle color
input int              InpPOCWidth         = 2;            // POC line width (1-5)

//--- profile storage: one row per price bin, rows are anchored to an absolute price grid
const int HIST_SIZE = 20000;  // number of rows in the profile array
const int HIST_HALF = 10000;  // rows below the day's first price (profile is centered on it)

double   g_hist[];            // profile of the current day (volume per row)
long     g_base      = 0;     // absolute grid index of row 0
int      g_lo        = 0;     // lowest row that contains volume
int      g_hi        = -1;    // highest row that contains volume
long     g_dayKey    = -1;    // key of the day being accumulated (-1 = none)
datetime g_dayStart  = 0;     // time of the first bar of that day
datetime g_dayLast   = 0;     // time of the last closed bar added to that day
int      g_histBar   = 0;     // all bars with index below this are already in the profile
double   g_bin       = 0.0;   // row height in price units
long     g_offset    = 0;     // day start offset from 00:00, seconds
string   g_prefix    = "";    // prefix of all chart objects created by this instance
long     g_keys[];            // keys of the days that currently have objects on the chart
bool     g_clipWarned = false; // the "price out of profile range" message was printed

//+------------------------------------------------------------------+
//| Returns a number that is identical for all bars of one day       |
//+------------------------------------------------------------------+
long DayKey(const datetime t)
  {
   return(((long)t - g_offset) / 86400);
  }
//+------------------------------------------------------------------+
//| Converts a price to a profile row index (clipped to the array)   |
//+------------------------------------------------------------------+
int HistIndex(const double price)
  {
   long idx = (long)MathFloor(price / g_bin) - g_base;
   if(idx < 0 || idx >= HIST_SIZE)
     {
      if(!g_clipWarned)
        {
         Print("Price is outside of the profile range; increase InpBinPoints.");
         g_clipWarned = true;
        }
      idx = (idx < 0) ? 0 : HIST_SIZE - 1;
     }
   return((int)idx);
  }
//+------------------------------------------------------------------+
//| Adds (sign = 1) or removes (sign = -1) the volume of one bar.    |
//| The volume is spread evenly over all rows between Low and High.  |
//+------------------------------------------------------------------+
void AddVolume(const double lowPrice, const double highPrice, const double vol,
               const double sign, int &lo, int &hi)
  {
   int rowLow  = HistIndex(lowPrice);
   int rowHigh = HistIndex(highPrice);
   double share = sign * vol / (double)(rowHigh - rowLow + 1);

   for(int k = rowLow; k <= rowHigh; k++)
      g_hist[k] += share;

   if(rowLow < lo)
      lo = rowLow;
   if(rowHigh > hi)
      hi = rowHigh;
  }
//+------------------------------------------------------------------+
//| Finds POC and Value Area in rows lo..hi of the profile           |
//+------------------------------------------------------------------+
bool CalcLevels(const int lo, const int hi, double &poc, double &vah, double &val)
  {
   double total  = 0.0;
   double maxVol = -1.0;
   int    pocRow = lo;
   double middle = 0.5 * (double)(lo + hi);

//--- total volume and the row with the highest volume (ties: closest to the middle)
   for(int k = lo; k <= hi; k++)
     {
      double v = g_hist[k];
      total += v;
      if(v > maxVol || (v == maxVol && MathAbs((double)k - middle) < MathAbs((double)pocRow - middle)))
        {
         maxVol = v;
         pocRow = k;
        }
     }
   if(total <= 0.0)
      return(false);

//--- Value Area: starting at the POC, repeatedly add the pair of rows
//--- above or below that holds more volume, until the target share is reached
   double target = total * InpValueAreaPercent / 100.0;
   double acc    = maxVol;
   int    up     = pocRow;
   int    down   = pocRow;

   while(acc < target && (up < hi || down > lo))
     {
      double sumUp = 0.0, sumDown = 0.0;
      int    stepUp = 0, stepDown = 0;

      if(up < hi)
        {
         stepUp = (up + 2 <= hi) ? 2 : 1;
         for(int s = 1; s <= stepUp; s++)
            sumUp += g_hist[up + s];
        }
      if(down > lo)
        {
         stepDown = (down - 2 >= lo) ? 2 : 1;
         for(int s = 1; s <= stepDown; s++)
            sumDown += g_hist[down - s];
        }

      //--- take the side with more volume (or the only side that is left)
      if(stepDown == 0 || (stepUp > 0 && sumUp >= sumDown))
        {
         acc += sumUp;
         up  += stepUp;
        }
      else
        {
         acc  += sumDown;
         down -= stepDown;
        }
     }

//--- rows to prices: POC at the row center, VAH/VAL at the outer row edges
   poc = NormalizeDouble(((double)(g_base + pocRow) + 0.5) * g_bin, _Digits);
   vah = NormalizeDouble(((double)(g_base + up) + 1.0) * g_bin, _Digits);
   val = NormalizeDouble((double)(g_base + down) * g_bin, _Digits);
   return(true);
  }
//+------------------------------------------------------------------+
//| Creates or moves a horizontal trend line                         |
//+------------------------------------------------------------------+
void SetLine(const string name, const datetime t1, const datetime t2, const double price,
             const color clr, const ENUM_LINE_STYLE style, const int width,
             const bool rayRight, const string tip)
  {
   if(ObjectFind(0, name) < 0)
     {
      if(!ObjectCreate(0, name, OBJ_TREND, 0, t1, price, t2, price))
         return;
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_RAY_LEFT, false);
     }
   ObjectSetInteger(0, name, OBJPROP_TIME, 0, t1);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 0, price);
   ObjectSetInteger(0, name, OBJPROP_TIME, 1, t2);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 1, price);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_STYLE, style);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, width);
   ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, rayRight);
   ObjectSetString(0, name, OBJPROP_TOOLTIP, tip);
  }
//+------------------------------------------------------------------+
//| Creates or moves the Value Area rectangle                        |
//+------------------------------------------------------------------+
void SetBox(const string name, const datetime t1, const datetime t2,
            const double priceHigh, const double priceLow)
  {
   if(ObjectFind(0, name) < 0)
     {
      if(!ObjectCreate(0, name, OBJ_RECTANGLE, 0, t1, priceHigh, t2, priceLow))
         return;
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_FILL, true);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
     }
   ObjectSetInteger(0, name, OBJPROP_TIME, 0, t1);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 0, priceHigh);
   ObjectSetInteger(0, name, OBJPROP_TIME, 1, t2);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 1, priceLow);
   ObjectSetInteger(0, name, OBJPROP_COLOR, InpFillColor);
  }
//+------------------------------------------------------------------+
//| Creates or moves a price label                                   |
//+------------------------------------------------------------------+
void SetLabel(const string name, const datetime t, const double price,
              const string text, const color clr)
  {
   if(ObjectFind(0, name) < 0)
     {
      if(!ObjectCreate(0, name, OBJ_TEXT, 0, t, price))
         return;
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_LOWER);
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 8);
      ObjectSetString(0, name, OBJPROP_FONT, "Arial");
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, name, OBJPROP_TIME, 0, t);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 0, price);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
  }
//+------------------------------------------------------------------+
//| Draws (or updates) all objects of one day                        |
//+------------------------------------------------------------------+
void DrawDay(const long key, const datetime t1, datetime t2, const bool isToday,
             const double poc, const double vah, const double val)
  {
   string id = IntegerToString(key);
   string dt = TimeToString(t1, TIME_DATE);

//--- a line needs two different times
   if(t2 <= t1)
      t2 = t1 + (datetime)PeriodSeconds();

   bool ray = (isToday && InpExtendToday);

   SetLine(g_prefix + "POC_" + id, t1, t2, poc, InpPOCColor, STYLE_SOLID, InpPOCWidth, ray,
           "POC " + DoubleToString(poc, _Digits) + " (" + dt + ")");
   SetLine(g_prefix + "VAH_" + id, t1, t2, vah, InpVAColor, STYLE_DASH, 1, ray,
           "VAH " + DoubleToString(vah, _Digits) + " (" + dt + ")");
   SetLine(g_prefix + "VAL_" + id, t1, t2, val, InpVAColor, STYLE_DASH, 1, ray,
           "VAL " + DoubleToString(val, _Digits) + " (" + dt + ")");

   if(InpFillValueArea)
      SetBox(g_prefix + "BOX_" + id, t1, t2, vah, val);

//--- price labels only for the current day
   if(isToday && InpShowLabels)
     {
      SetLabel(g_prefix + "LBL_POC", t2, poc, "POC " + DoubleToString(poc, _Digits), InpPOCColor);
      SetLabel(g_prefix + "LBL_VAH", t2, vah, "VAH " + DoubleToString(vah, _Digits), InpVAColor);
      SetLabel(g_prefix + "LBL_VAL", t2, val, "VAL " + DoubleToString(val, _Digits), InpVAColor);
     }
  }
//+------------------------------------------------------------------+
//| Deletes the objects of one day                                   |
//+------------------------------------------------------------------+
void DeleteDay(const long key)
  {
   string id = IntegerToString(key);
   ObjectDelete(0, g_prefix + "POC_" + id);
   ObjectDelete(0, g_prefix + "VAH_" + id);
   ObjectDelete(0, g_prefix + "VAL_" + id);
   ObjectDelete(0, g_prefix + "BOX_" + id);
  }
//+------------------------------------------------------------------+
//| Completes the day being accumulated: final levels, no extension  |
//+------------------------------------------------------------------+
void FinalizeDay()
  {
   if(g_dayKey < 0 || g_hi < g_lo)
      return;

   double poc, vah, val;
   if(CalcLevels(g_lo, g_hi, poc, vah, val))
      DrawDay(g_dayKey, g_dayStart, g_dayLast, false, poc, vah, val);
  }
//+------------------------------------------------------------------+
//| Starts a new day: clears the profile and limits the object count |
//+------------------------------------------------------------------+
void StartNewDay(const long key, const datetime firstTime, const double firstPrice)
  {
   g_dayKey   = key;
   g_dayStart = firstTime;
   g_dayLast  = firstTime;

//--- price grid anchored at the first price of the day
   g_base = (long)MathFloor(firstPrice / g_bin) - HIST_HALF;
   ArrayInitialize(g_hist, 0.0);
   g_lo = HIST_SIZE;
   g_hi = -1;

//--- remember the day and remove the objects of days beyond InpDays
   int n = ArraySize(g_keys);
   ArrayResize(g_keys, n + 1);
   g_keys[n] = key;
   while(ArraySize(g_keys) > InpDays)
     {
      DeleteDay(g_keys[0]);
      ArrayRemove(g_keys, 0, 1);
     }
  }
//+------------------------------------------------------------------+
//| Returns the volume weight of a bar                               |
//+------------------------------------------------------------------+
double BarWeight(const int i, const long &tick_volume[], const long &volume[])
  {
   return((InpVolume == VOLUME_REAL) ? (double)volume[i] : (double)tick_volume[i]);
  }
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- validate inputs
   if(InpDays < 1 || InpBinPoints < 1 || InpPOCWidth < 1 || InpPOCWidth > 5)
     {
      Print("InpDays and InpBinPoints must be 1 or more; InpPOCWidth must be 1-5.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpSessionStartHour < 0 || InpSessionStartHour > 23)
     {
      Print("InpSessionStartHour must be between 0 and 23.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpValueAreaPercent < 1.0 || InpValueAreaPercent > 100.0)
     {
      Print("InpValueAreaPercent must be between 1 and 100.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(PeriodSeconds() >= 86400)
      Print("Warning: a daily profile needs a timeframe below D1.");

   g_bin    = (double)InpBinPoints * _Point;
   g_offset = (long)InpSessionStartHour * 3600;
   g_prefix = "POCVA_" + IntegerToString((long)GetMicrosecondCount()) + "_";

   ArrayResize(g_hist, HIST_SIZE);
   ArrayInitialize(g_hist, 0.0);
   ArrayResize(g_keys, 0);

   IndicatorSetString(INDICATOR_SHORTNAME,
                      "Daily POC/VA (" + IntegerToString(InpDays) + "d, " +
                      DoubleToString(InpValueAreaPercent, 0) + "%)");
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//--- remove every object created by this instance (lines, rectangles, labels)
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
   if(rates_total < 1)
      return(0);

   int last = rates_total - 1;

   if(prev_calculated == 0)
     {
      //--- full recalculation: reset the state and find the first bar of the oldest day shown
      ObjectsDeleteAll(0, g_prefix);
      ArrayResize(g_keys, 0);
      g_dayKey     = -1;
      g_clipWarned = false;

      int  firstBar = last;
      long key      = DayKey(time[last]);
      int  days     = 1;
      for(int i = last - 1; i >= 0; i--)
        {
         long k = DayKey(time[i]);
         if(k != key)
           {
            days++;
            key = k;
            if(days > InpDays)
               break;
           }
         firstBar = i;
        }
      g_histBar = firstBar;
     }

//--- 1) add the bars that have been closed since the last call to the profile
   for(int j = g_histBar; j < last; j++)
     {
      long key = DayKey(time[j]);
      if(key != g_dayKey)
        {
         FinalizeDay();
         StartNewDay(key, time[j], open[j]);
        }

      double w = BarWeight(j, tick_volume, volume);
      if(w > 0.0)
         AddVolume(low[j], high[j], w, 1.0, g_lo, g_hi);
      g_dayLast = time[j];
     }
   g_histBar = last;

//--- 2) the forming bar: if it opens a new day, finish the previous one
   long keyLast = DayKey(time[last]);
   if(keyLast != g_dayKey)
     {
      FinalizeDay();
      StartNewDay(keyLast, time[last], open[last]);
     }

//--- 3) levels of the current day = closed bars + forming bar.
//---    The forming bar is added temporarily and removed again after drawing.
   double wLast = BarWeight(last, tick_volume, volume);
   int    lo = g_lo, hi = g_hi;
   if(wLast > 0.0)
      AddVolume(low[last], high[last], wLast, 1.0, lo, hi);

   if(hi >= lo)
     {
      double poc, vah, val;
      if(CalcLevels(lo, hi, poc, vah, val))
         DrawDay(g_dayKey, g_dayStart, time[last], true, poc, vah, val);
     }

   if(wLast > 0.0)
     {
      int dummyLo = HIST_SIZE, dummyHi = -1;
      AddVolume(low[last], high[last], wLast, -1.0, dummyLo, dummyHi);
     }

   ChartRedraw(0);
   return(rates_total);
  }
//+------------------------------------------------------------------+

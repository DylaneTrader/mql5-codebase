// Session Boxes
// Tokyo, London and New York sessions of the last few days, drawn as boxes
// from each session's high to its low. Hours are broker server time.

#property copyright   "Copyright 2026, DuoFX"
#property link        "https://www.mql5.com/en/users/dragos27"
#property version     "1.00"
#property description "Tokyo, London and New York session boxes with their highs and lows. Hours are server time."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input int   Days         = 5;               // Days to show
input group "Session hours, broker server time (0-24)"
input int   TokyoStart   = 2;               // Tokyo start hour
input int   TokyoEnd     = 11;              // Tokyo end hour
input int   LondonStart  = 10;              // London start hour
input int   LondonEnd    = 19;              // London end hour
input int   NewYorkStart = 15;              // New York start hour
input int   NewYorkEnd   = 24;              // New York end hour
input group "Look"
input color TokyoColor   = C'28,46,82';     // Tokyo colour
input color LondonColor  = C'74,40,64';     // London colour
input color NewYorkColor = C'26,70,58';     // New York colour
input bool  FillBoxes    = true;            // Fill boxes
input bool  ShowLabels   = true;            // Show labels
input color LabelColor   = clrDarkGray;     // Label colour
input int   LabelSize    = 8;               // Label font size

#define PREFIX "SessionBoxes_"

string   names[3] = {"Tokyo", "London", "New York"};
int      starts[3], ends[3];
color    colours[3];
datetime lastDay = 0;

int OnInit()
{
   starts[0] = TokyoStart;   ends[0] = TokyoEnd;   colours[0] = TokyoColor;
   starts[1] = LondonStart;  ends[1] = LondonEnd;  colours[1] = LondonColor;
   starts[2] = NewYorkStart; ends[2] = NewYorkEnd; colours[2] = NewYorkColor;

   for(int i = 0; i < 3; i++)
      if(starts[i] < 0 || starts[i] > 23 || ends[i] < 1 || ends[i] > 24 || starts[i] == ends[i])
        {
         Print("Session Boxes: check the ", names[i], " hours (start 0-23, end 1-24)");
         return INIT_PARAMETERS_INCORRECT;
        }
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   ObjectsDeleteAll(0, PREFIX);
   ChartRedraw();
}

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
      return 0;
   // sessions dont line up with H4 and up bars
   if(PeriodSeconds() > 3600)
      return rates_total;

   ArraySetAsSeries(time, true);
   ArraySetAsSeries(high, true);
   ArraySetAsSeries(low, true);

   datetime today = time[0] - time[0] % 86400;
   if(today != lastDay)
     {
      ObjectsDeleteAll(0, PREFIX);
      lastDay = today;
     }

   datetime oldest = time[rates_total - 1];
   int shown = 0;
   for(datetime day = today; shown < Days && day + 86400 > oldest; day -= 86400)
     {
      bool any = false;
      for(int s = 0; s < 3; s++)
         if(DrawSession(s, day, time, high, low, rates_total))
            any = true;
      if(any)
         shown++;   // weekends dont count
     }
   return rates_total;
}

bool DrawSession(int s, datetime day, const datetime &time[], const double &high[], const double &low[], int total)
{
   datetime from = day + starts[s] * 3600;
   datetime to = day + ends[s] * 3600;
   if(ends[s] <= starts[s])
      to += 86400;   // runs past midnight

   int i = iBarShift(_Symbol, _Period, to - 1);
   if(i < 0)
      return false;

   double hi = 0, lo = DBL_MAX;
   for(; i < total && time[i] >= from; i++)
     {
      hi = MathMax(hi, high[i]);
      lo = MathMin(lo, low[i]);
     }
   if(hi == 0)
      return false;

   string name = PREFIX + names[s] + " " + TimeToString(day, TIME_DATE);
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_RECTANGLE, 0, from, hi, to, lo);
      ObjectSetInteger(0, name, OBJPROP_COLOR, colours[s]);
      ObjectSetInteger(0, name, OBJPROP_FILL, FillBoxes);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   ObjectMove(0, name, 0, from, hi);
   ObjectMove(0, name, 1, to, lo);

   if(ShowLabels)
     {
      // ny overlaps london and often shares its high/low, keep its labels inside the box so they dont collide
      bool inside = (s == 2);
      Label(name + " high", from, hi, names[s] + "  " + DoubleToString(hi, _Digits), inside ? ANCHOR_LEFT_UPPER : ANCHOR_LEFT_LOWER);
      Label(name + " low", from, lo, DoubleToString(lo, _Digits), inside ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER);
     }
   return true;
}

void Label(string name, datetime t, double price, string text, ENUM_ANCHOR_POINT anchor)
{
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_TEXT, 0, t, price);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
      ObjectSetInteger(0, name, OBJPROP_COLOR, LabelColor);
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, LabelSize);
      ObjectSetString(0, name, OBJPROP_FONT, "Arial");
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   ObjectMove(0, name, 0, t, price);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
}

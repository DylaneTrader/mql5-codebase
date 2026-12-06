//+------------------------------------------------------------------+
//|                                                SessionRange.mq5  |
//|  Draws Asia / London / New York session boxes (high-low range)   |
//|  and optionally alerts when price breaks the Asia range.         |
//|  Free tool. No signals, no financial advice.                     |
//+------------------------------------------------------------------+
#property copyright   "Maximilian Lukas Limbrunner"
#property link        "https://www.mql5.com/en/users/gamer1603"
#property version     "1.01"
#property description "Session high/low boxes for Asia, London and New York."
#property description "Session hours are in broker SERVER time. Optional Asia-range breakout alert."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//--- inputs
input group "Sessions (broker server time, hours 0-24)"
input int    InpAsiaStart    = 0;    // Asia start hour
input int    InpAsiaEnd      = 8;    // Asia end hour
input int    InpLondonStart  = 8;    // London start hour
input int    InpLondonEnd    = 16;   // London end hour
input int    InpNYStart      = 13;   // New York start hour
input int    InpNYEnd        = 21;   // New York end hour

input group "Display"
input int    InpDays         = 5;            // Number of days to draw
input bool   InpShowAsia     = true;         // Show Asia
input bool   InpShowLondon   = true;         // Show London
input bool   InpShowNY       = true;         // Show New York
input color  InpAsiaColor    = C'205,225,250'; // Asia box color
input color  InpLondonColor  = C'210,240,210'; // London box color
input color  InpNYColor      = C'250,220,205'; // New York box color
input bool   InpFill         = true;         // Fill boxes

input group "Alerts"
input bool   InpAlertAsiaBreak = false;      // Alert when price breaks the Asia range
input bool   InpPushAlert      = false;      // Also send push notification

//--- globals
const string PREFIX = "SR_";
datetime g_lastBar       = 0;
datetime g_alertHighDay  = 0;
datetime g_alertLowDay   = 0;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(!ValidHour(InpAsiaStart) || !ValidHour(InpAsiaEnd) ||
      !ValidHour(InpLondonStart) || !ValidHour(InpLondonEnd) ||
      !ValidHour(InpNYStart) || !ValidHour(InpNYEnd))
     {
      Print("SessionRange: hours must be between 0 and 24.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpDays < 1 || InpDays > 100)
     {
      Print("SessionRange: days must be between 1 and 100.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   IndicatorSetString(INDICATOR_SHORTNAME, "SessionRange");
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, PREFIX);
   Comment("");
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
   if(rates_total < 2)
      return(0);

   if(PeriodSeconds() > PeriodSeconds(PERIOD_H1))
     {
      Comment("SessionRange: use a timeframe of H1 or lower.");
      return(rates_total);
     }

//--- redraw all days on a new bar, otherwise only today
   datetime lastBar = time[rates_total - 1];
   int days = (lastBar != g_lastBar) ? InpDays : 1;
   g_lastBar = lastBar;

   for(int d = 0; d < days; d++)
     {
      datetime dayStart = iTime(_Symbol, PERIOD_D1, d);
      if(dayStart == 0)
         continue;
      if(InpShowAsia)
         DrawSession("Asia", dayStart, InpAsiaStart, InpAsiaEnd, InpAsiaColor);
      if(InpShowLondon)
         DrawSession("London", dayStart, InpLondonStart, InpLondonEnd, InpLondonColor);
      if(InpShowNY)
         DrawSession("NY", dayStart, InpNYStart, InpNYEnd, InpNYColor);
     }

   if(InpAlertAsiaBreak)
      CheckAsiaBreak(close[rates_total - 1]);

   return(rates_total);
  }

//+------------------------------------------------------------------+
bool ValidHour(const int h) { return(h >= 0 && h <= 24); }

//+------------------------------------------------------------------+
//| Session window for a given day. Handles sessions past midnight.  |
//+------------------------------------------------------------------+
void SessionWindow(const datetime dayStart, const int startH, const int endH,
                   datetime &t1, datetime &t2)
  {
   t1 = dayStart + startH * 3600;
   t2 = dayStart + endH * 3600;
   if(t2 <= t1)
      t2 += 86400;
  }

//+------------------------------------------------------------------+
//| High/low of the current timeframe bars inside [t1, t2).          |
//+------------------------------------------------------------------+
bool SessionHighLow(const datetime t1, const datetime t2, double &hi, double &lo)
  {
   MqlRates rates[];
   int n = CopyRates(_Symbol, _Period, t1, t2 - 1, rates);
   if(n <= 0)
      return(false);
   hi = rates[0].high;
   lo = rates[0].low;
   for(int i = 1; i < n; i++)
     {
      if(rates[i].high > hi)
         hi = rates[i].high;
      if(rates[i].low  < lo)
         lo = rates[i].low;
     }
   return(true);
  }

//+------------------------------------------------------------------+
void DrawSession(const string name, const datetime dayStart,
                 const int startH, const int endH, const color clr)
  {
   datetime t1, t2;
   SessionWindow(dayStart, startH, endH, t1, t2);
   datetime now = TimeCurrent();
   if(t1 > now)
      return;

   double hi, lo;
   if(!SessionHighLow(t1, t2, hi, lo))
      return;

   datetime right = (t2 < now) ? t2 : now;
   string obj = PREFIX + name + "_" + TimeToString(dayStart, TIME_DATE);

   if(ObjectFind(0, obj) < 0)
     {
      ObjectCreate(0, obj, OBJ_RECTANGLE, 0, t1, hi, right, lo);
      ObjectSetInteger(0, obj, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, obj, OBJPROP_FILL, InpFill);
      ObjectSetInteger(0, obj, OBJPROP_BACK, true);
      ObjectSetInteger(0, obj, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, obj, OBJPROP_HIDDEN, true);
     }
   else
     {
      ObjectMove(0, obj, 0, t1, hi);
      ObjectMove(0, obj, 1, right, lo);
     }

   int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   double pts = (hi - lo) / _Point;
   ObjectSetString(0, obj, OBJPROP_TOOLTIP,
                   StringFormat("%s  H %s  L %s  Range %.0f pts",
                                name, DoubleToString(hi, digits),
                                DoubleToString(lo, digits), pts));
  }

//+------------------------------------------------------------------+
//| One alert per side and day once the Asia session has closed.     |
//+------------------------------------------------------------------+
void CheckAsiaBreak(const double price)
  {
   datetime today = iTime(_Symbol, PERIOD_D1, 0);
   datetime t1, t2;
   SessionWindow(today, InpAsiaStart, InpAsiaEnd, t1, t2);
   if(TimeCurrent() < t2)
      return;

   double hi, lo;
   if(!SessionHighLow(t1, t2, hi, lo))
      return;

   if(price > hi && g_alertHighDay != today)
     {
      g_alertHighDay = today;
      SendAlert(StringFormat("%s: price above Asia high %s", _Symbol,
                             DoubleToString(hi, _Digits)));
     }
   if(price < lo && g_alertLowDay != today)
     {
      g_alertLowDay = today;
      SendAlert(StringFormat("%s: price below Asia low %s", _Symbol,
                             DoubleToString(lo, _Digits)));
     }
  }

//+------------------------------------------------------------------+
void SendAlert(const string msg)
  {
   Alert("SessionRange - ", msg);
   if(InpPushAlert)
      SendNotification("SessionRange - " + msg);
  }
//+------------------------------------------------------------------+

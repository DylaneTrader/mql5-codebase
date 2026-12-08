#property copyright   "by Ultimate Trading"
#property version     "1.00"
#property description "Asia, London and New York sessions drawn as boxes with their high and low."
#property description "The broker time zone is detected automatically. Optional alert when price breaks the Asia range."
#property indicator_chart_window
#property indicator_plots 0

enum TimeZoneMode
  {
   TZ_AUTO,       // Auto (measured on a live chart)
   TZ_NY_CLOSE,   // GMT+2 / GMT+3 (New York close broker)
   TZ_MANUAL      // Manual offset
  };

input group "Sessions (GMT, winter time)"
input bool   ShowAsia       = true;              // Show Asia
input string AsiaStart      = "00:00";           // Asia start
input string AsiaEnd        = "08:00";           // Asia end
input color  AsiaColor      = C'66,135,245';     // Asia color
input bool   ShowLondon     = true;              // Show London
input string LondonStart    = "08:00";           // London start
input string LondonEnd      = "16:30";           // London end
input color  LondonColor    = C'0,180,140';      // London color
input bool   ShowNewYork    = true;              // Show New York
input string NewYorkStart   = "13:30";           // New York start
input string NewYorkEnd     = "21:00";           // New York end
input color  NewYorkColor   = C'255,140,60';     // New York color
input bool   UseDST         = true;              // London and New York 1 hour earlier in summer

input group "Broker time"
input TimeZoneMode TimeZone = TZ_AUTO;           // Broker time zone
input int    ManualGMT      = 2;                 // Manual offset (Deriv = 0)

input group "Display"
input int    DaysToShow     = 5;                 // Trading days to show
input int    FillStrength   = 18;                // Box fill strength (0-100)
input bool   ShowLabels     = true;              // Session name and range
input bool   ExtendAsia     = true;              // Extend Asia high/low until New York close
input ENUM_TIMEFRAMES MaxTF = PERIOD_H1;         // Hide on timeframes above

input group "Alerts"
input bool   AlertAsiaBreak = false;             // Alert when price breaks the Asia range
input bool   AlertPopup     = true;              // Popup
input bool   AlertPush      = false;             // Push notification

string   prefix;
string   names[3] = {"Asia", "London", "New York"};
bool     show[3];
color    colors[3];
int      startMin[3], endMin[3];

datetime lastBar = 0;
bool     hidden  = false;

// today's Asia range, used by the alert
double   asiaHigh = 0, asiaLow = 0;
datetime asiaEndTime = 0, nyEndTime = 0;
int      alertDay = -1;
bool     alertedUp = false, alertedDown = false;

int OnInit()
  {
   prefix = "SBX_" + IntegerToString(ChartID()) + "_";

   show[0] = ShowAsia;
   show[1] = ShowLondon;
   show[2] = ShowNewYork;
   colors[0] = AsiaColor;
   colors[1] = LondonColor;
   colors[2] = NewYorkColor;

   if(!ReadTime(AsiaStart, startMin[0]) || !ReadTime(AsiaEnd, endMin[0]) ||
      !ReadTime(LondonStart, startMin[1]) || !ReadTime(LondonEnd, endMin[1]) ||
      !ReadTime(NewYorkStart, startMin[2]) || !ReadTime(NewYorkEnd, endMin[2]))
     {
      Print("Session Boxes: wrong time, use HH:MM (for example 08:00)");
      return INIT_PARAMETERS_INCORRECT;
     }

   IndicatorSetString(INDICATOR_SHORTNAME, "Session Boxes");
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, prefix);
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
   if(rates_total < 10)
      return 0;

   // sessions make no sense on daily or weekly charts
   if(PeriodSeconds() > PeriodSeconds(MaxTF))
     {
      if(!hidden)
        {
         ObjectsDeleteAll(0, prefix);
         hidden = true;
        }
      return rates_total;
     }
   hidden = false;

   int today = (int)(GmtNow() / 86400);

   // full redraw on a new bar, otherwise only today's boxes grow
   if(prev_calculated == 0 || time[rates_total - 1] != lastBar)
     {
      lastBar = time[rates_total - 1];
      ObjectsDeleteAll(0, prefix);
      int drawn = 0;
      for(int day = today; day > today - 40 && drawn < DaysToShow; day--)
         if(DrawDay(day, today, time, high, low, rates_total))
            drawn++;
     }
   else
      DrawDay(today, today, time, high, low, rates_total);

   if(AlertAsiaBreak)
      CheckAlert(today, close[rates_total - 1]);

   return rates_total;
  }

// draws the three sessions of one GMT day, returns false if the day has no bars
bool DrawDay(int day, int today, const datetime &time[], const double &high[], const double &low[], int total)
  {
   bool found = false;
   double aHigh = 0, aLow = 0;
   datetime aEnd = 0, t1, t2;

   for(int s = 0; s < 3; s++)
     {
      SessionTimes(day, s, t1, t2);
      int first = FindBar(time, total, t1);
      int last  = FindBar(time, total, t2) - 1;
      if(first >= total || last < first)
         continue;

      double hi = high[first], lo = low[first];
      for(int i = first + 1; i <= last; i++)
        {
         if(high[i] > hi) hi = high[i];
         if(low[i] < lo)  lo = low[i];
        }
      found = true;

      if(s == 0)
        {
         aHigh = hi;
         aLow  = lo;
         aEnd  = t2;
        }
      if(!show[s])
         continue;

      string id = prefix + IntegerToString(day) + "_" + IntegerToString(s);
      color bg = (color)ChartGetInteger(0, CHART_COLOR_BACKGROUND);
      Box(id + "_fill", t1, hi, t2, lo, Blend(bg, colors[s], FillStrength / 100.0), true);
      Box(id + "_line", t1, hi, t2, lo, Blend(bg, colors[s], 0.65), false);

      if(ShowLabels)
         Label(id + "_txt", t1, hi, names[s] + "  " + RangeText(hi - lo), colors[s]);
     }

   // Asia high and low carried forward until the New York close
   SessionTimes(day, 2, t1, t2);
   if(ExtendAsia && show[0] && aHigh > 0 && aEnd <= TimeCurrent())
     {
      string id = prefix + IntegerToString(day) + "_asia";
      Line(id + "_hi", aEnd, t2, aHigh, colors[0]);
      Line(id + "_lo", aEnd, t2, aLow, colors[0]);
     }

   if(day == today)
     {
      asiaHigh = aHigh;
      asiaLow = aLow;
      asiaEndTime = aEnd;
      nyEndTime = t2;
     }
   return found;
  }

// start and end of a session in broker time
void SessionTimes(int day, int s, datetime &t1, datetime &t2)
  {
   int a = startMin[s], b = endMin[s];
   datetime dayStart = (datetime)((long)day * 86400);
   datetime noon = dayStart + 12 * 3600;

   if(UseDST && ((s == 1 && IsEuDst(noon)) || (s == 2 && IsUsDst(noon))))
     {
      a = (a + 1380) % 1440;
      b = (b + 1380) % 1440;
     }

   datetime g1 = dayStart + a * 60;
   datetime g2 = dayStart + b * 60;
   if(b <= a)
      g1 -= 86400;   // session that starts the evening before

   t1 = g1 + BrokerOffset(g1) * 3600;
   t2 = g2 + BrokerOffset(g2) * 3600;
  }

// first bar opened at or after t (binary search, time[] goes from old to new)
int FindBar(const datetime &time[], int total, datetime t)
  {
   int lo = 0, hi = total;
   while(lo < hi)
     {
      int mid = (lo + hi) / 2;
      if(time[mid] < t)
         lo = mid + 1;
      else
         hi = mid;
     }
   return lo;
  }

void CheckAlert(int today, double price)
  {
   if(today != alertDay)
     {
      alertDay = today;
      alertedUp = false;
      alertedDown = false;
     }
   datetime now = TimeCurrent();
   if(asiaHigh <= 0 || now < asiaEndTime || now >= nyEndTime)
      return;

   if(!alertedUp && price > asiaHigh)
     {
      alertedUp = true;
      Notify("price broke the Asia high " + DoubleToString(asiaHigh, _Digits));
     }
   if(!alertedDown && price < asiaLow)
     {
      alertedDown = true;
      Notify("price broke the Asia low " + DoubleToString(asiaLow, _Digits));
     }
  }

void Notify(string text)
  {
   string msg = _Symbol + " " + StringSubstr(EnumToString(_Period), 7) + ": " + text;
   if(AlertPopup)
      Alert(msg);
   if(AlertPush)
      SendNotification(msg);
  }

// ---------- broker time ----------

datetime GmtNow()
  {
   datetime server = TimeCurrent();
   return server - BrokerOffset(server - 2 * 3600) * 3600;
  }

int BrokerOffset(datetime gmt)
  {
   if(TimeZone == TZ_MANUAL)
      return ManualGMT;

   // the tester cannot measure it, most brokers close with New York
   if(TimeZone == TZ_NY_CLOSE || MQLInfoInteger(MQL_TESTER))
      return IsUsDst(gmt) ? 3 : 2;

   static int offset = 0;
   static datetime checked = 0;
   if(checked == 0 || TimeLocal() - checked > 600)
     {
      offset = (int)MathRound((double)(TimeTradeServer() - TimeGMT()) / 3600.0);
      checked = TimeLocal();
     }
   return offset;
  }

// n-th Sunday of a month at 00:00 (n = 0 gives the last Sunday)
datetime Sunday(int year, int month, int n)
  {
   MqlDateTime t;
   ZeroMemory(t);
   t.year = year;
   t.mon = month;
   t.day = 1;

   if(n > 0)
     {
      datetime first = StructToTime(t);
      MqlDateTime f;
      TimeToStruct(first, f);
      return first + ((7 - f.day_of_week) % 7 + 7 * (n - 1)) * 86400;
     }

   t.mon = month % 12 + 1;
   if(month == 12)
      t.year = year + 1;
   datetime lastDay = StructToTime(t) - 86400;
   MqlDateTime l;
   TimeToStruct(lastDay, l);
   return lastDay - l.day_of_week * 86400;
  }

bool IsUsDst(datetime gmt)
  {
   MqlDateTime d;
   TimeToStruct(gmt, d);
   return gmt >= Sunday(d.year, 3, 2) + 7 * 3600 && gmt < Sunday(d.year, 11, 1) + 6 * 3600;
  }

bool IsEuDst(datetime gmt)
  {
   MqlDateTime d;
   TimeToStruct(gmt, d);
   return gmt >= Sunday(d.year, 3, 0) + 3600 && gmt < Sunday(d.year, 10, 0) + 3600;
  }

// ---------- drawing ----------

void Box(string name, datetime t1, double p1, datetime t2, double p2, color clr, bool fill)
  {
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_RECTANGLE, 0, t1, p1, t2, p2);
   ObjectSetInteger(0, name, OBJPROP_TIME, 0, t1);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 0, p1);
   ObjectSetInteger(0, name, OBJPROP_TIME, 1, t2);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 1, p2);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_FILL, fill);
   ObjectSetInteger(0, name, OBJPROP_STYLE, fill ? STYLE_SOLID : STYLE_DOT);
   ObjectSetInteger(0, name, OBJPROP_BACK, true);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
  }

void Line(string name, datetime t1, datetime t2, double price, color clr)
  {
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_TREND, 0, t1, price, t2, price);
   ObjectSetInteger(0, name, OBJPROP_TIME, 0, t1);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 0, price);
   ObjectSetInteger(0, name, OBJPROP_TIME, 1, t2);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 1, price);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_DASH);
   ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
   ObjectSetInteger(0, name, OBJPROP_BACK, true);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
  }

void Label(string name, datetime t, double price, string text, color clr)
  {
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_TEXT, 0, t, price);
   ObjectSetInteger(0, name, OBJPROP_TIME, t);
   ObjectSetDouble(0, name, OBJPROP_PRICE, price);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetString(0, name, OBJPROP_FONT, "Arial");
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 8);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_LOWER);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
  }

string RangeText(double range)
  {
   if(_Digits == 3 || _Digits == 5)
      return DoubleToString(range / (_Point * 10), 1) + " pips";
   return DoubleToString(range / _Point, 0) + " pts";
  }

// mixes two colors, t = 0 gives a and t = 1 gives b
color Blend(color a, color b, double t)
  {
   t = MathMax(0.0, MathMin(1.0, t));
   uint x = (uint)a, y = (uint)b;
   int r  = (int)MathRound((x & 0xFF) + ((int)(y & 0xFF) - (int)(x & 0xFF)) * t);
   int g  = (int)MathRound(((x >> 8) & 0xFF) + ((int)((y >> 8) & 0xFF) - (int)((x >> 8) & 0xFF)) * t);
   int bl = (int)MathRound(((x >> 16) & 0xFF) + ((int)((y >> 16) & 0xFF) - (int)((x >> 16) & 0xFF)) * t);
   return (color)(r | (g << 8) | (bl << 16));
  }

bool ReadTime(string text, int &minutes)
  {
   StringTrimLeft(text);
   StringTrimRight(text);
   int p = StringFind(text, ":");
   if(p < 1)
      return false;
   int h = (int)StringToInteger(StringSubstr(text, 0, p));
   int m = (int)StringToInteger(StringSubstr(text, p + 1));
   if(h < 0 || h > 23 || m < 0 || m > 59)
      return false;
   minutes = h * 60 + m;
   return true;
  }

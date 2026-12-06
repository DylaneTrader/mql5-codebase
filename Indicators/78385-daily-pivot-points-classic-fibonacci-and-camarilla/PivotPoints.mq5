//+------------------------------------------------------------------+
//| PivotPoints.mq5 - daily pivot points (Classic/Fibonacci/Camarilla)|
//+------------------------------------------------------------------+
#property copyright   "Free indicator"
#property version     "1.00"
#property description "Daily pivot point, three resistances and three supports calculated from the previous day."
#property description "Choose between Classic, Fibonacci and Camarilla formulas. Works on any symbol and timeframe."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

enum ENUM_PIVOT_TYPE
  {
   PIVOT_CLASSIC   = 0,   // Classic
   PIVOT_FIBONACCI = 1,   // Fibonacci
   PIVOT_CAMARILLA = 2    // Camarilla
  };

input ENUM_PIVOT_TYPE InpType = PIVOT_CLASSIC; // Formula
input int    InpDays     = 3;                  // Number of days to draw
input bool   InpLabels   = true;               // Show text labels
input color  InpPPColor  = clrGold;            // Pivot color
input color  InpResColor = clrTomato;          // Resistance color
input color  InpSupColor = clrMediumSeaGreen;  // Support color

const string PFX = "PP_";

//+------------------------------------------------------------------+
//| Indicator initialization function                                |
//+------------------------------------------------------------------+
int OnInit()
  {
   IndicatorSetString(INDICATOR_SHORTNAME, "PivotPoints");
   EventSetTimer(10);
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
//| Indicator deinitialization function: removes the objects         |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0, PFX);
  }

//+------------------------------------------------------------------+
//| Creates or moves one level segment and its label                 |
//+------------------------------------------------------------------+
void Level(const string key, const string name, datetime t0, datetime t1, double price, color clr)
  {
   string id = PFX + key + "_" + name;
   if(ObjectFind(0, id) < 0)
      ObjectCreate(0, id, OBJ_TREND, 0, t0, price, t1, price);
   ObjectSetInteger(0, id, OBJPROP_TIME, 0, t0);
   ObjectSetInteger(0, id, OBJPROP_TIME, 1, t1);
   ObjectSetDouble(0, id, OBJPROP_PRICE, 0, price);
   ObjectSetDouble(0, id, OBJPROP_PRICE, 1, price);
   ObjectSetInteger(0, id, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, id, OBJPROP_WIDTH, name == "PP" ? 2 : 1);
   ObjectSetInteger(0, id, OBJPROP_RAY_RIGHT, false);
   ObjectSetInteger(0, id, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, id, OBJPROP_BACK, true);
   if(!InpLabels) return;
   string lid = id + "_t";
   if(ObjectFind(0, lid) < 0)
      ObjectCreate(0, lid, OBJ_TEXT, 0, t0, price);
   ObjectSetInteger(0, lid, OBJPROP_TIME, 0, t0);
   ObjectSetDouble(0, lid, OBJPROP_PRICE, 0, price);
   ObjectSetString(0, lid, OBJPROP_TEXT, name + " " + DoubleToString(price, _Digits));
   ObjectSetInteger(0, lid, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, lid, OBJPROP_FONTSIZE, 8);
   ObjectSetInteger(0, lid, OBJPROP_ANCHOR, ANCHOR_LEFT_LOWER);
   ObjectSetInteger(0, lid, OBJPROP_SELECTABLE, false);
  }

//+------------------------------------------------------------------+
//| Calculates and draws the pivots of the day number d              |
//+------------------------------------------------------------------+
void DrawDay(int d)
  {
   double h = iHigh(_Symbol, PERIOD_D1, d + 1);
   double l = iLow(_Symbol, PERIOD_D1, d + 1);
   double c = iClose(_Symbol, PERIOD_D1, d + 1);
   datetime t0 = iTime(_Symbol, PERIOD_D1, d);
   if(h <= 0 || l <= 0 || c <= 0 || t0 == 0) return;
   datetime t1 = (d == 0) ? t0 + 86400 : iTime(_Symbol, PERIOD_D1, d - 1);
   double pp = (h + l + c) / 3.0, r = h - l;
   double r1, r2, r3, s1, s2, s3;
   if(InpType == PIVOT_FIBONACCI)
     {
      r1 = pp + 0.382 * r; r2 = pp + 0.618 * r; r3 = pp + r;
      s1 = pp - 0.382 * r; s2 = pp - 0.618 * r; s3 = pp - r;
     }
   else if(InpType == PIVOT_CAMARILLA)
     {
      r1 = c + r * 1.1 / 12; r2 = c + r * 1.1 / 6; r3 = c + r * 1.1 / 4;
      s1 = c - r * 1.1 / 12; s2 = c - r * 1.1 / 6; s3 = c - r * 1.1 / 4;
     }
   else
     {
      r1 = 2 * pp - l;  s1 = 2 * pp - h;
      r2 = pp + r;      s2 = pp - r;
      r3 = h + 2 * (pp - l);  s3 = l - 2 * (h - pp);
     }
   string key = TimeToString(t0, TIME_DATE);
   Level(key, "PP", t0, t1, pp, InpPPColor);
   Level(key, "R1", t0, t1, r1, InpResColor);
   Level(key, "R2", t0, t1, r2, InpResColor);
   Level(key, "R3", t0, t1, r3, InpResColor);
   Level(key, "S1", t0, t1, s1, InpSupColor);
   Level(key, "S2", t0, t1, s2, InpSupColor);
   Level(key, "S3", t0, t1, s3, InpSupColor);
  }

//+------------------------------------------------------------------+
//| Timer function: refreshes the levels (new day, new data)         |
//+------------------------------------------------------------------+
void OnTimer()
  {
   for(int d = 0; d < InpDays; d++)
      DrawDay(d);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Indicator iteration function                                     |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[],
                const double &open[], const double &high[], const double &low[],
                const double &close[], const long &tick_volume[], const long &volume[],
                const int &spread[])
  {
   if(prev_calculated == 0) OnTimer();
   return rates_total;
  }

//+------------------------------------------------------------------+
//|                                          PrevDay_FirstTouch.mq5 |
//| Draws the previous day's high and low for each of the last N     |
//| days and marks the FIRST touch of each level during the day.     |
//| A touch only counts after price has been away from the level by  |
//| a minimum distance, so a day that opens on the level is ignored. |
//+------------------------------------------------------------------+
#property copyright "Saad Ferdi"
#property version   "1.02"
#property description "Previous day high (PDH) and low (PDL) for the last N days, drawn over each day."
#property description "Marks the first touch of each level in the day, after price was at least MinDist % away from it."
#property description "Optional alert when today's first touch happens. Days follow the broker's server time."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input int    InpDays       = 10;            // Days to draw
input double InpMinDistPct = 0.075;         // Price must be this % away before a touch counts
input bool   InpAlert      = true;          // Alert on today's first touch
input color  InpHighColor  = clrTomato;     // PDH colour
input color  InpLowColor   = clrDodgerBlue; // PDL colour
input color  InpTouchColor = clrGoldenrod;  // First-touch marker colour

#define PFX "PDFT_"

datetime g_lastBar   = 0;     // last bar time fully drawn
bool     g_pending   = true;  // history not ready yet: retry from the timer
bool     g_daily     = false; // chart timeframe is D1 or higher: nothing to draw
datetime g_alertDay  = 0;
bool     g_alertHigh = false, g_alertLow = false;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpDays < 1 || InpMinDistPct < 0.0)
      return(INIT_PARAMETERS_INCORRECT);
   IndicatorSetString(INDICATOR_SHORTNAME, "PrevDay First Touch");
   g_daily = (PeriodSeconds() >= PeriodSeconds(PERIOD_D1));
   if(g_daily)
     {
      //--- on D1 and higher there is no intraday first touch to mark: load, draw nothing
      Print("PrevDay First Touch draws on intraday charts only (H4 or lower)");
      return(INIT_SUCCEEDED);
     }
   EventSetTimer(1);   // D1 history may not be loaded yet (e.g. weekend, no ticks)
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0, PFX);
  }

//+------------------------------------------------------------------+
void OnTimer()
  {
   if(g_pending && !g_daily)
      Redraw();
  }

//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[], const double &high[],
                const double &low[], const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   if(g_daily)
      return(rates_total);
   datetime cur = iTime(_Symbol, _Period, 0);
   if(g_pending || cur != g_lastBar)
      Redraw();
   else
      CheckAlerts();
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Draw all days; leaves g_pending=true if history is not ready      |
//+------------------------------------------------------------------+
void Redraw()
  {
   if(Bars(_Symbol, PERIOD_D1) < InpDays + 2)
     {
      g_pending = true;
      return;
     }
   datetime from = iTime(_Symbol, PERIOD_D1, InpDays - 1);
   MqlRates r[];
   if(from == 0 || CopyRates(_Symbol, _Period, from, TimeCurrent() + PeriodSeconds(), r) < 2)
     {
      g_pending = true;
      return;
     }
   ObjectsDeleteAll(0, PFX);
   int drawn = 0;
   for(int k = 1; k <= InpDays; k++)
      drawn += DrawDay(k, r, false);
   g_pending = (drawn == 0);
   g_lastBar = r[ArraySize(r) - 1].time;
   ChartRedraw();
  }

//+------------------------------------------------------------------+
void CheckAlerts()
  {
   datetime from = iTime(_Symbol, PERIOD_D1, 0);
   MqlRates r[];
   if(from == 0 || CopyRates(_Symbol, _Period, from, TimeCurrent() + PeriodSeconds(), r) < 1)
      return;
   DrawDay(1, r, true);
  }

//+------------------------------------------------------------------+
//| k = shift of the D1 bar whose high/low are used (1 = yesterday);  |
//| the levels are drawn over the following day (shift k-1).          |
//| Returns 1 if the day was drawn.                                   |
//+------------------------------------------------------------------+
int DrawDay(int k, const MqlRates &r[], bool alertsOnly)
  {
   int total = ArraySize(r);
   double pdh = iHigh(_Symbol, PERIOD_D1, k);
   double pdl = iLow(_Symbol, PERIOD_D1, k);
   datetime dayStart = iTime(_Symbol, PERIOD_D1, k - 1);
   if(pdh <= 0.0 || pdl <= 0.0 || dayStart == 0)
      return(0);
   datetime dayEnd = (k == 1) ? r[total - 1].time + PeriodSeconds() : iTime(_Symbol, PERIOD_D1, k - 2);

   int first = -1;
   for(int i = 0; i < total; i++)
      if(r[i].time >= dayStart)
        {
         first = i;
         break;
        }
   if(first < 0 || r[first].time >= dayEnd)
      return(0);

   string id = TimeToString(dayStart, TIME_DATE);
   if(!alertsOnly)
     {
      Level(PFX + "H" + id, dayStart, dayEnd, pdh, InpHighColor, "PDH " + DoubleToString(pdh, _Digits));
      Level(PFX + "L" + id, dayStart, dayEnd, pdl, InpLowColor, "PDL " + DoubleToString(pdl, _Digits));
     }

   double distH = pdh * InpMinDistPct / 100.0;
   double distL = pdl * InpMinDistPct / 100.0;
   bool armedH = (r[first].open <= pdh - distH);
   bool armedL = (r[first].open >= pdl + distL);
   bool doneH = false, doneL = false;

   for(int i = first; i < total && r[i].time < dayEnd; i++)
     {
      if(!doneH && armedH && r[i].high >= pdh)
        {
         doneH = true;
         if(!alertsOnly)
            Marker(PFX + "TH" + id, r[i].time, pdh, 234, "First touch PDH");
         if(k == 1 && i == total - 1)
            Notify(dayStart, true, pdh);
        }
      if(!doneL && armedL && r[i].low <= pdl)
        {
         doneL = true;
         if(!alertsOnly)
            Marker(PFX + "TL" + id, r[i].time, pdl, 233, "First touch PDL");
         if(k == 1 && i == total - 1)
            Notify(dayStart, false, pdl);
        }
      //--- a level is armed once price has been far enough away from it
      if(!armedH && r[i].high <= pdh - distH)
         armedH = true;
      if(!armedL && r[i].low >= pdl + distL)
         armedL = true;
     }
   return(1);
  }

//+------------------------------------------------------------------+
void Level(string name, datetime t1, datetime t2, double price, color clr, string tip)
  {
   ObjectCreate(0, name, OBJ_TREND, 0, t1, price, t2, price);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, 2);
   ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetString(0, name, OBJPROP_TOOLTIP, tip);
  }

//+------------------------------------------------------------------+
void Marker(string name, datetime t, double price, int code, string tip)
  {
   ObjectCreate(0, name, OBJ_ARROW, 0, t, price);
   ObjectSetInteger(0, name, OBJPROP_ARROWCODE, code);
   ObjectSetInteger(0, name, OBJPROP_COLOR, InpTouchColor);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, 3);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, code == 234 ? ANCHOR_BOTTOM : ANCHOR_TOP);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetString(0, name, OBJPROP_TOOLTIP, tip);
  }

//+------------------------------------------------------------------+
//| One alert per level per day                                      |
//+------------------------------------------------------------------+
void Notify(datetime day, bool isHigh, double price)
  {
   if(!InpAlert)
      return;
   if(day != g_alertDay)
     {
      g_alertDay = day;
      g_alertHigh = false;
      g_alertLow = false;
     }
   if(isHigh && !g_alertHigh)
     {
      g_alertHigh = true;
      Alert(_Symbol, ": first touch of previous day high ", DoubleToString(price, _Digits));
     }
   if(!isHigh && !g_alertLow)
     {
      g_alertLow = true;
      Alert(_Symbol, ": first touch of previous day low ", DoubleToString(price, _Digits));
     }
  }
//+------------------------------------------------------------------+

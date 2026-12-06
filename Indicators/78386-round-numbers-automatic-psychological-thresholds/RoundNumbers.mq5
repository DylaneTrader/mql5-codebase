//+------------------------------------------------------------------+
//| RoundNumbers.mq5 - psychological round number levels             |
//+------------------------------------------------------------------+
#property copyright   "Free indicator"
#property version     "1.00"
#property description "Draws horizontal lines on round numbers (1.1000, 1.1050, 2650.00, 30500...) around the visible price."
#property description "The step adapts to the zoom of the chart; every tenth step is drawn stronger. Works on any symbol."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input double InpStep       = 0.0;            // Step in price units (0 = automatic)
input int    InpMaxLines   = 14;             // Maximum number of lines on the screen (automatic step)
input color  InpMinorColor = clrDimGray;     // Minor level color
input color  InpMajorColor = clrDarkOrange;  // Major level color (every 10 steps)
input ENUM_LINE_STYLE InpStyle = STYLE_DOT;  // Minor line style

const string PFX = "RN_";
double g_lastMin = 0, g_lastMax = 0;

//+------------------------------------------------------------------+
//| Picks a step of the form 1, 2 or 5 x 10^n that fits the range    |
//+------------------------------------------------------------------+
double AutoStep(double range)
  {
   if(range <= 0) return _Point * 10;
   int e0 = (int)MathFloor(MathLog10(range / MathMax(InpMaxLines, 2))) - 1;
   for(int e = e0; e < e0 + 6; e++)
     {
      double base = MathPow(10.0, e);
      double m[3] = {1.0, 2.0, 5.0};
      for(int k = 0; k < 3; k++)
         if(range / (base * m[k]) <= InpMaxLines) return base * m[k];
     }
   return range / InpMaxLines;
  }

//+------------------------------------------------------------------+
//| Redraws the levels that fit the visible price range              |
//+------------------------------------------------------------------+
void Update()
  {
   double pmax = ChartGetDouble(0, CHART_PRICE_MAX);
   double pmin = ChartGetDouble(0, CHART_PRICE_MIN);
   if(pmax <= pmin) return;
   if(pmax == g_lastMax && pmin == g_lastMin) return;
   g_lastMax = pmax;
   g_lastMin = pmin;
   double step = InpStep > 0 ? InpStep : AutoStep(pmax - pmin);
   if(step <= 0) return;
   ObjectsDeleteAll(0, PFX);
   long k0 = (long)MathCeil(pmin / step - 1e-9);
   long k1 = (long)MathFloor(pmax / step + 1e-9);
   if(k1 - k0 > 200) return;
   for(long k = k0; k <= k1; k++)
     {
      double price = k * step;
      bool major = (k % 10 == 0);
      string id = PFX + IntegerToString(k);
      ObjectCreate(0, id, OBJ_HLINE, 0, 0, price);
      ObjectSetInteger(0, id, OBJPROP_COLOR, major ? InpMajorColor : InpMinorColor);
      ObjectSetInteger(0, id, OBJPROP_STYLE, major ? STYLE_SOLID : InpStyle);
      ObjectSetInteger(0, id, OBJPROP_WIDTH, 1);
      ObjectSetInteger(0, id, OBJPROP_BACK, true);
      ObjectSetInteger(0, id, OBJPROP_SELECTABLE, false);
      ObjectSetString(0, id, OBJPROP_TOOLTIP, DoubleToString(price, _Digits));
     }
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Indicator initialization function                                |
//+------------------------------------------------------------------+
int OnInit()
  {
   IndicatorSetString(INDICATOR_SHORTNAME, "RoundNumbers");
   EventSetTimer(2);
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
//| Timer function: follows zoom and scroll of the price scale       |
//+------------------------------------------------------------------+
void OnTimer()
  {
   Update();
  }

//+------------------------------------------------------------------+
//| Chart event function: redraws when the chart is changed          |
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id == CHARTEVENT_CHART_CHANGE) Update();
  }

//+------------------------------------------------------------------+
//| Indicator iteration function                                     |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[],
                const double &open[], const double &high[], const double &low[],
                const double &close[], const long &tick_volume[], const long &volume[],
                const int &spread[])
  {
   if(prev_calculated == 0) Update();
   return rates_total;
  }

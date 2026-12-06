//+------------------------------------------------------------------+
//|                                                 SR_FVG_Zones.mq5 |
//| Draws support/resistance levels from confirmed swing highs/lows  |
//| and the fair value gaps (3-candle gaps) that price has not filled |
//| yet. Rule-based, no repainting of past pivots once confirmed.     |
//+------------------------------------------------------------------+
#property copyright "Saad Ferdi"
#property version   "1.00"
#property description "Support/resistance from confirmed swing highs and lows (pivots), nearby levels merged by ATR."
#property description "Open fair value gaps: bullish when low > high two bars earlier, bearish when high < low two bars earlier."
#property description "A gap is removed as soon as price trades back through it. Levels above price are red, below are green."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//--- support / resistance
input int    InpPivotLen   = 10;    // Pivot length (bars on each side)
input int    InpMaxLevels  = 8;     // Number of S/R levels
input double InpMergeATR   = 0.5;   // Merge levels closer than x ATR
//--- fair value gaps
input double InpMinGapATR  = 0.1;   // Minimum FVG size, x ATR
input int    InpMaxGaps    = 15;    // Max open FVGs shown
//--- general
input int    InpLookback   = 1500;  // Bars to scan
input int    InpAtrPeriod  = 14;    // ATR period
input color  InpResColor   = clrTomato;      // Resistance colour
input color  InpSupColor   = clrMediumSeaGreen; // Support colour
input color  InpBullGap    = C'20,70,45';    // Bullish FVG fill
input color  InpBearGap    = C'80,25,25';    // Bearish FVG fill

#define PFX "SRFVG_"

int      g_atr = INVALID_HANDLE;
datetime g_lastBar = 0;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpPivotLen < 2 || InpMaxLevels < 1 || InpMaxGaps < 1 || InpLookback < 50)
      return(INIT_PARAMETERS_INCORRECT);
   g_atr = iATR(_Symbol, _Period, InpAtrPeriod);
   if(g_atr == INVALID_HANDLE)
      return(INIT_FAILED);
   IndicatorSetString(INDICATOR_SHORTNAME, "S/R + FVG");
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, PFX);
   if(g_atr != INVALID_HANDLE)
      IndicatorRelease(g_atr);
  }

//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[], const double &high[],
                const double &low[], const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   if(rates_total < InpAtrPeriod + 2 * InpPivotLen + 5)
      return(0);
   ArraySetAsSeries(time, false);
   ArraySetAsSeries(high, false);
   ArraySetAsSeries(low, false);
   ArraySetAsSeries(close, false);

   //--- recompute once per new bar (and on the first call)
   if(time[rates_total - 1] == g_lastBar && prev_calculated > 0)
     {
      UpdateColors(close[rates_total - 1]);
      return(rates_total);
     }

   double atr[];
   ArraySetAsSeries(atr, false);
   if(CopyBuffer(g_atr, 0, 0, rates_total, atr) != rates_total)
      return(prev_calculated);   // ATR not ready yet, try again next tick

   g_lastBar = time[rates_total - 1];
   ObjectsDeleteAll(0, PFX);

   int start = MathMax(InpAtrPeriod + InpPivotLen, rates_total - InpLookback);
   int last  = rates_total - 1;
   DrawLevels(start, last, time, high, low, close, atr);
   DrawGaps(start, last, time, high, low, atr);
   ChartRedraw();
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Confirmed pivots, newest first, merged within MergeATR x ATR      |
//+------------------------------------------------------------------+
void DrawLevels(int start, int last, const datetime &time[], const double &high[],
                const double &low[], const double &close[], const double &atr[])
  {
   double   lvl[];
   datetime lvlT[];
   int n = 0;
   ArrayResize(lvl, InpMaxLevels);
   ArrayResize(lvlT, InpMaxLevels);

   //--- walk back from the newest confirmed pivot so the most recent levels win
   for(int i = last - InpPivotLen; i >= start && n < InpMaxLevels; i--)
     {
      double tol = atr[i] * InpMergeATR;
      for(int side = 0; side < 2 && n < InpMaxLevels; side++)
        {
         double p = (side == 0) ? high[i] : low[i];
         bool pivot = true;
         for(int k = 1; k <= InpPivotLen && pivot; k++)
           {
            if(side == 0)
               pivot = (high[i] > high[i - k]) && (high[i] >= high[i + k]);
            else
               pivot = (low[i] < low[i - k]) && (low[i] <= low[i + k]);
           }
         if(!pivot)
            continue;
         bool near = false;
         for(int j = 0; j < n && !near; j++)
            near = (MathAbs(lvl[j] - p) < tol);
         if(near)
            continue;
         lvl[n] = p;
         lvlT[n] = time[i];
         n++;
        }
     }

   for(int j = 0; j < n; j++)
     {
      string name = PFX + "L" + IntegerToString(j);
      ObjectCreate(0, name, OBJ_TREND, 0, lvlT[j], lvl[j], time[last], lvl[j]);
      ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, true);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, 2);
      ObjectSetInteger(0, name, OBJPROP_COLOR, lvl[j] > close[last] ? InpResColor : InpSupColor);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetDouble(0, name, OBJPROP_PRICE, lvl[j]);
      ObjectSetString(0, name, OBJPROP_TOOLTIP, DoubleToString(lvl[j], _Digits));
     }
  }

//+------------------------------------------------------------------+
//| Fair value gaps that have not been filled by any later bar        |
//+------------------------------------------------------------------+
void DrawGaps(int start, int last, const datetime &time[], const double &high[],
              const double &low[], const double &atr[])
  {
   datetime right = time[last] + (datetime)PeriodSeconds() * 10;
   int shown = 0;

   //--- newest gaps first, stop once MaxGaps open gaps are drawn
   for(int i = last; i >= start + 2 && shown < InpMaxGaps; i--)
     {
      double minGap = atr[i] * InpMinGapATR;
      bool bull = (low[i] > high[i - 2]) && (low[i] - high[i - 2] > minGap);
      bool bear = (high[i] < low[i - 2]) && (low[i - 2] - high[i] > minGap);
      if(!bull && !bear)
         continue;
      double top = bull ? low[i] : low[i - 2];
      double bot = bull ? high[i - 2] : high[i];

      bool filled = false;
      for(int j = i + 1; j <= last && !filled; j++)
         filled = bull ? (low[j] <= bot) : (high[j] >= top);
      if(filled)
         continue;

      string name = PFX + "G" + IntegerToString(shown);
      ObjectCreate(0, name, OBJ_RECTANGLE, 0, time[i - 2], top, right, bot);
      ObjectSetInteger(0, name, OBJPROP_COLOR, bull ? InpBullGap : InpBearGap);
      ObjectSetInteger(0, name, OBJPROP_FILL, true);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetString(0, name, OBJPROP_TOOLTIP, (bull ? "Bullish FVG " : "Bearish FVG ") +
                      DoubleToString(bot, _Digits) + " - " + DoubleToString(top, _Digits));
      shown++;
     }
  }

//+------------------------------------------------------------------+
//| Recolour levels as price moves inside the current bar             |
//+------------------------------------------------------------------+
void UpdateColors(double price)
  {
   for(int j = 0; j < InpMaxLevels; j++)
     {
      string name = PFX + "L" + IntegerToString(j);
      if(ObjectFind(0, name) < 0)
         break;
      double p = ObjectGetDouble(0, name, OBJPROP_PRICE);
      ObjectSetInteger(0, name, OBJPROP_COLOR, p > price ? InpResColor : InpSupColor);
     }
  }
//+------------------------------------------------------------------+

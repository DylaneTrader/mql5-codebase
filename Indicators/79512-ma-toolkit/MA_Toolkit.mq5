//+------------------------------------------------------------------+
//|                                                   MA_Toolkit.mq5 |
//|                                          Copyright 2026, Your Name |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Your Name"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "MA Toolkit: two moving averages (SMA, EMA, LWMA) calculated from scratch."
#property description "The fast MA is colored by slope; optional crossover arrows, alerts and info panel."

#property indicator_chart_window
#property indicator_buffers 6
#property indicator_plots   4

//--- plot 1: fast MA, colored by slope (up / down / flat)
#property indicator_label1  "Fast MA"
#property indicator_type1   DRAW_COLOR_LINE
#property indicator_color1  clrDodgerBlue,clrOrangeRed,clrGray
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2
//--- plot 2: slow MA
#property indicator_label2  "Slow MA"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrGold
#property indicator_style2  STYLE_DASH
#property indicator_width2  1
//--- plot 3: bullish crossover arrow
#property indicator_label3  "Cross Up"
#property indicator_type3   DRAW_ARROW
#property indicator_color3  clrLime
#property indicator_width3  1
//--- plot 4: bearish crossover arrow
#property indicator_label4  "Cross Down"
#property indicator_type4   DRAW_ARROW
#property indicator_color4  clrRed
#property indicator_width4  1

//+------------------------------------------------------------------+
//| Moving average types                                             |
//+------------------------------------------------------------------+
enum ENUM_MA_KIND
  {
   MA_KIND_SMA,   // Simple (SMA)
   MA_KIND_EMA,   // Exponential (EMA)
   MA_KIND_LWMA   // Linear weighted (LWMA)
  };

//+------------------------------------------------------------------+
//| Input parameters                                                 |
//+------------------------------------------------------------------+
input group "Fast moving average"
input ENUM_MA_KIND       InpFastType      = MA_KIND_EMA;  // Fast MA: type
input int                InpFastPeriod    = 20;           // Fast MA: period (2 or more)

input group "Slow moving average"
input ENUM_MA_KIND       InpSlowType      = MA_KIND_SMA;  // Slow MA: type
input int                InpSlowPeriod    = 50;           // Slow MA: period (2 or more)

input group "Price and slope"
input ENUM_APPLIED_PRICE InpPrice         = PRICE_CLOSE;  // Applied price
input double             InpFlatThreshold = 0.0;          // Flat-slope threshold (points per bar)

input group "Display"
input bool               InpShowSlow      = true;         // Show the slow MA
input bool               InpShowCross     = true;         // Show crossover arrows
input int                InpArrowOffset   = 20;           // Arrow offset from the bar (points)
input bool               InpShowPanel     = true;         // Show the info panel
input color              InpPanelColor    = clrSilver;    // Info panel text color

input group "Alerts"
input bool               InpAlertOnCross  = false;        // Pop-up alert on crossover (closed bar)

//+------------------------------------------------------------------+
//| Indicator buffers and global variables                           |
//+------------------------------------------------------------------+
double   FastBuffer[];    // fast MA values
double   FastColor[];     // color index of the fast MA (0 = up, 1 = down, 2 = flat)
double   SlowBuffer[];    // slow MA values
double   BuyBuffer[];     // bullish crossover arrows
double   SellBuffer[];    // bearish crossover arrows
double   PriceBuffer[];   // applied price (calculation buffer)

int      g_fastPeriod;    // validated fast period
int      g_slowPeriod;    // validated slow period
int      g_startBar;      // first bar where a crossover can be detected
bool     g_needCross;     // true if crossovers must be calculated
string   g_prefix;        // unique prefix of the chart objects
datetime g_lastAlertTime; // time of the last bar checked for alerts

//+------------------------------------------------------------------+
//| Returns a short name of the MA type                              |
//+------------------------------------------------------------------+
string KindName(const ENUM_MA_KIND kind)
  {
   switch(kind)
     {
      case MA_KIND_SMA:
         return("SMA");
      case MA_KIND_EMA:
         return("EMA");
      case MA_KIND_LWMA:
         return("LWMA");
     }
   return("?");
  }

//+------------------------------------------------------------------+
//| Creates (or refreshes) a text label of the info panel            |
//+------------------------------------------------------------------+
void CreateLabel(const string name,const string text,const int y)
  {
   if(ObjectFind(0,name) < 0)
      ObjectCreate(0,name,OBJ_LABEL,0,0,0);
   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,10);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_COLOR,InpPanelColor);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,9);
   ObjectSetString(0,name,OBJPROP_FONT,"Consolas");
   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
  }

//+------------------------------------------------------------------+
//| Returns the applied price of the bar with index i                |
//+------------------------------------------------------------------+
double AppliedPrice(const int i,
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
//| Calculates one moving average value for the bar with index i     |
//|   price[] - applied price array, ma[] - the MA's own buffer      |
//|   (needed by the EMA, which uses its previous value)             |
//+------------------------------------------------------------------+
double CalcMA(const ENUM_MA_KIND kind,
              const int          period,
              const int          i,
              const double      &price[],
              const double      &ma[])
  {
//--- EMA: recursive formula, seeded with the first price
   if(kind == MA_KIND_EMA)
     {
      if(i == 0)
         return(price[0]);
      const double k = 2.0 / (period + 1.0);   // smoothing factor
      return(price[i] * k + ma[i - 1] * (1.0 - k));
     }
//--- SMA and LWMA need a full window of bars
   if(i < period - 1)
      return(EMPTY_VALUE);
   double sum = 0.0;
//--- SMA: arithmetic mean of the last 'period' prices
   if(kind == MA_KIND_SMA)
     {
      for(int j = 0; j < period; j++)
         sum += price[i - j];
      return(sum / period);
     }
//--- LWMA: the newest price has the weight 'period', the oldest has 1
   const double weightSum = period * (period + 1) / 2.0;
   for(int j = 0; j < period; j++)
      sum += price[i - j] * (period - j);
   return(sum / weightSum);
  }

//+------------------------------------------------------------------+
//| Updates the state line of the info panel                         |
//+------------------------------------------------------------------+
void UpdatePanel(const int total)
  {
   if(!InpShowPanel)
      return;
   const int last = total - 1;
   string state = "Fast/Slow: n/a";
   string slope = "flat";
   if(FastBuffer[last] != EMPTY_VALUE && SlowBuffer[last] != EMPTY_VALUE)
     {
      if(FastBuffer[last] > SlowBuffer[last])
         state = "Fast ABOVE Slow";
      else
         if(FastBuffer[last] < SlowBuffer[last])
            state = "Fast BELOW Slow";
         else
            state = "Fast = Slow";
     }
   if(FastColor[last] == 0.0)
      slope = "rising";
   else
      if(FastColor[last] == 1.0)
         slope = "falling";
   CreateLabel(g_prefix + "State",StringFormat("%s | slope: %s",state,slope),38);
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- validate the inputs
   g_fastPeriod = InpFastPeriod;
   g_slowPeriod = InpSlowPeriod;
   if(g_fastPeriod < 2 || g_slowPeriod < 2)
     {
      Print("MA Toolkit: both periods must be 2 or greater.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   g_startBar      = MathMax(g_fastPeriod,g_slowPeriod);
   g_needCross     = (InpShowCross || InpAlertOnCross);
   g_lastAlertTime = 0;
   g_prefix        = "MATK_" + IntegerToString(GetTickCount()) + "_";

//--- bind the buffers (a color line uses two buffers: data + color index)
   SetIndexBuffer(0,FastBuffer,INDICATOR_DATA);
   SetIndexBuffer(1,FastColor,INDICATOR_COLOR_INDEX);
   SetIndexBuffer(2,SlowBuffer,INDICATOR_DATA);
   SetIndexBuffer(3,BuyBuffer,INDICATOR_DATA);
   SetIndexBuffer(4,SellBuffer,INDICATOR_DATA);
   SetIndexBuffer(5,PriceBuffer,INDICATOR_CALCULATIONS);

//--- plot settings
   PlotIndexSetInteger(0,PLOT_DRAW_BEGIN,g_fastPeriod - 1);
   PlotIndexSetInteger(1,PLOT_DRAW_BEGIN,g_slowPeriod - 1);
   PlotIndexSetInteger(2,PLOT_DRAW_BEGIN,g_startBar);
   PlotIndexSetInteger(3,PLOT_DRAW_BEGIN,g_startBar);
   PlotIndexSetInteger(1,PLOT_DRAW_TYPE,InpShowSlow ? DRAW_LINE : DRAW_NONE);
   PlotIndexSetInteger(2,PLOT_DRAW_TYPE,InpShowCross ? DRAW_ARROW : DRAW_NONE);
   PlotIndexSetInteger(3,PLOT_DRAW_TYPE,InpShowCross ? DRAW_ARROW : DRAW_NONE);
   PlotIndexSetInteger(2,PLOT_ARROW,233);   // Wingdings: arrow up
   PlotIndexSetInteger(3,PLOT_ARROW,234);   // Wingdings: arrow down
   for(int p = 0; p < 4; p++)
      PlotIndexSetDouble(p,PLOT_EMPTY_VALUE,EMPTY_VALUE);

//--- names shown in the Data Window and the indicator list
   PlotIndexSetString(0,PLOT_LABEL,StringFormat("Fast %s(%d)",KindName(InpFastType),g_fastPeriod));
   PlotIndexSetString(1,PLOT_LABEL,StringFormat("Slow %s(%d)",KindName(InpSlowType),g_slowPeriod));
   IndicatorSetString(INDICATOR_SHORTNAME,StringFormat("MA Toolkit(%s %d, %s %d)",
                      KindName(InpFastType),g_fastPeriod,
                      KindName(InpSlowType),g_slowPeriod));
   IndicatorSetInteger(INDICATOR_DIGITS,_Digits);

//--- info panel (two text labels)
   if(InpShowPanel)
     {
      CreateLabel(g_prefix + "Title",
                  StringFormat("MA Toolkit | Fast %s(%d) / Slow %s(%d)",
                               KindName(InpFastType),g_fastPeriod,
                               KindName(InpSlowType),g_slowPeriod),20);
      CreateLabel(g_prefix + "State","",38);
     }
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//--- remove every object created by this indicator instance
   ObjectsDeleteAll(0,g_prefix);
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
//--- not enough history yet
   if(rates_total < g_startBar + 2)
      return(0);

//--- first call: clear the buffers and calculate the whole history.
//--- later calls: recalculate only the new bar(s) and the forming bar
   int start;
   if(prev_calculated == 0)
     {
      start = 0;
      ArrayInitialize(FastBuffer,EMPTY_VALUE);
      ArrayInitialize(FastColor,2.0);
      ArrayInitialize(SlowBuffer,EMPTY_VALUE);
      ArrayInitialize(BuyBuffer,EMPTY_VALUE);
      ArrayInitialize(SellBuffer,EMPTY_VALUE);
      ArrayInitialize(PriceBuffer,0.0);
     }
   else
      start = prev_calculated - 1;

   const double offset = InpArrowOffset * _Point;
   const double thr    = InpFlatThreshold * _Point;

   for(int i = start; i < rates_total; i++)
     {
      //--- applied price and both moving averages
      PriceBuffer[i] = AppliedPrice(i,open,high,low,close);
      FastBuffer[i]  = CalcMA(InpFastType,g_fastPeriod,i,PriceBuffer,FastBuffer);
      SlowBuffer[i]  = CalcMA(InpSlowType,g_slowPeriod,i,PriceBuffer,SlowBuffer);

      //--- slope color of the fast MA: 0 = rising, 1 = falling, 2 = flat
      FastColor[i] = 2.0;
      if(i > 0 && FastBuffer[i] != EMPTY_VALUE && FastBuffer[i - 1] != EMPTY_VALUE)
        {
         const double diff = FastBuffer[i] - FastBuffer[i - 1];
         if(diff > thr)
            FastColor[i] = 0.0;
         else
            if(diff < -thr)
               FastColor[i] = 1.0;
        }

      //--- crossover arrows
      BuyBuffer[i]  = EMPTY_VALUE;
      SellBuffer[i] = EMPTY_VALUE;
      if(g_needCross && i >= g_startBar)
        {
         const double d0 = FastBuffer[i]     - SlowBuffer[i];       // distance now
         const double d1 = FastBuffer[i - 1] - SlowBuffer[i - 1];   // distance on the previous bar
         if(d1 <= 0.0 && d0 > 0.0)
            BuyBuffer[i] = low[i] - offset;      // fast crossed above slow
         else
            if(d1 >= 0.0 && d0 < 0.0)
               SellBuffer[i] = high[i] + offset; // fast crossed below slow
        }
     }

//--- alert: only for the last CLOSED bar, once per bar
   if(InpAlertOnCross)
     {
      const int bar = rates_total - 2;
      if(prev_calculated == 0)
         g_lastAlertTime = time[bar];            // do not alert on history
      else
         if(time[bar] != g_lastAlertTime)
           {
            g_lastAlertTime = time[bar];
            const string tf = StringSubstr(EnumToString(_Period),7);
            if(BuyBuffer[bar] != EMPTY_VALUE)
               Alert("MA Toolkit ",_Symbol," ",tf,": fast MA crossed ABOVE slow MA");
            else
               if(SellBuffer[bar] != EMPTY_VALUE)
                  Alert("MA Toolkit ",_Symbol," ",tf,": fast MA crossed BELOW slow MA");
           }
     }

//--- refresh the info panel
   UpdatePanel(rates_total);
   return(rates_total);
  }
//+------------------------------------------------------------------+

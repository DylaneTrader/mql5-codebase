//+------------------------------------------------------------------+
//| EMA Crossover Alert                                              |
//| Copyright 2026, Bassam Saeed                                     |
//| Free indicator: draws two EMAs and alerts on crossover.          |
//+------------------------------------------------------------------+
#property copyright "Bassam Saeed"
#property version   "1.00"
#property description "Two exponential moving averages with crossover arrows and alerts."
#property indicator_chart_window
#property indicator_buffers 4
#property indicator_plots   4
#property indicator_label1  "Fast EMA"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrDodgerBlue
#property indicator_width1  2
#property indicator_label2  "Slow EMA"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrOrangeRed
#property indicator_width2  2
#property indicator_label3  "Buy signal"
#property indicator_type3   DRAW_ARROW
#property indicator_color3  clrLimeGreen
#property indicator_width3  2
#property indicator_label4  "Sell signal"
#property indicator_type4   DRAW_ARROW
#property indicator_color4  clrRed
#property indicator_width4  2

input int  FastPeriod = 9;      // Fast EMA period
input int  SlowPeriod = 21;     // Slow EMA period
input bool EnableAlerts = true; // Popup alert on crossover
input bool EnablePush   = false;// Push notification on crossover

double FastBuffer[], SlowBuffer[], BuyBuffer[], SellBuffer[];
int FastHandle, SlowHandle;
datetime LastAlertBar = 0;

int OnInit()
  {
   if(FastPeriod < 1 || SlowPeriod < 1 || FastPeriod >= SlowPeriod)
     { Print("Fast period must be smaller than slow period"); return INIT_PARAMETERS_INCORRECT; }
   SetIndexBuffer(0, FastBuffer, INDICATOR_DATA);
   SetIndexBuffer(1, SlowBuffer, INDICATOR_DATA);
   SetIndexBuffer(2, BuyBuffer, INDICATOR_DATA);
   SetIndexBuffer(3, SellBuffer, INDICATOR_DATA);
   PlotIndexSetInteger(2, PLOT_ARROW, 233);
   PlotIndexSetInteger(3, PLOT_ARROW, 234);
   PlotIndexSetDouble(2, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(3, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   FastHandle = iMA(_Symbol, _Period, FastPeriod, 0, MODE_EMA, PRICE_CLOSE);
   SlowHandle = iMA(_Symbol, _Period, SlowPeriod, 0, MODE_EMA, PRICE_CLOSE);
   if(FastHandle == INVALID_HANDLE || SlowHandle == INVALID_HANDLE)
      return INIT_FAILED;
   IndicatorSetString(INDICATOR_SHORTNAME,
      StringFormat("EMA Crossover Alert (%d/%d)", FastPeriod, SlowPeriod));
   return INIT_SUCCEEDED;
  }

int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[],
                const double &high[], const double &low[],
                const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   if(rates_total < SlowPeriod + 2) return 0;
   if(CopyBuffer(FastHandle, 0, 0, rates_total, FastBuffer) < rates_total) return 0;
   if(CopyBuffer(SlowHandle, 0, 0, rates_total, SlowBuffer) < rates_total) return 0;
   int start = MathMax(SlowPeriod + 1, prev_calculated - 1);
   for(int i = start; i < rates_total; i++)
     {
      BuyBuffer[i] = EMPTY_VALUE;
      SellBuffer[i] = EMPTY_VALUE;
      bool crossUp   = FastBuffer[i-1] <= SlowBuffer[i-1] && FastBuffer[i] > SlowBuffer[i];
      bool crossDown = FastBuffer[i-1] >= SlowBuffer[i-1] && FastBuffer[i] < SlowBuffer[i];
      double range = high[i] - low[i];
      if(crossUp)   BuyBuffer[i]  = low[i] - range * 0.3;
      if(crossDown) SellBuffer[i] = high[i] + range * 0.3;
      if(i == rates_total - 1 && time[i] != LastAlertBar && (crossUp || crossDown))
        {
         LastAlertBar = time[i];
         string msg = StringFormat("EMA %d/%d %s crossover on %s %s",
            FastPeriod, SlowPeriod, crossUp ? "bullish" : "bearish",
            _Symbol, EnumToString(_Period));
         if(EnableAlerts) Alert(msg);
         if(EnablePush)   SendNotification(msg);
        }
     }
   return rates_total;
  }
//+------------------------------------------------------------------+

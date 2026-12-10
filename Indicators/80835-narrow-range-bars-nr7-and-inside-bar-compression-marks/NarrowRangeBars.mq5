//+------------------------------------------------------------------+
//|                                              NarrowRangeBars.mq5 |
//|        Marks NR-N bars and NR-N inside bars on the price chart   |
//+------------------------------------------------------------------+
#property copyright   "Infotech Academy www.infotechacademy.lk"
#property version     "1.00"
#property description "Marks bars whose range is the narrowest of the last N bars (NR4, NR7 and so on)."
#property description "A narrow range bar that is also an inside bar gets its own colour."
#property description "Only closed bars are marked, so the marks never repaint."

#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots   2

//--- plot 1: narrow range bar
#property indicator_label1  "Narrow range bar"
#property indicator_type1   DRAW_ARROW
#property indicator_color1  clrDodgerBlue
#property indicator_width1  2
//--- plot 2: narrow range inside bar
#property indicator_label2  "Narrow range inside bar"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  clrOrangeRed
#property indicator_width2  2

//--- inputs
input int  InpBars       = 7;      // Number of bars to compare (7 = NR7)
input bool InpShowPlain  = true;   // Mark narrow range bars that are not inside bars
input int  InpMarkShift  = 10;     // Distance of the mark below the bar (pixels)
input bool InpAlertPopup = false;  // Popup alert on a new mark
input bool InpAlertPush  = false;  // Push notification on a new mark

//--- buffers
double ExtNarrowBuffer[];
double ExtInsideBuffer[];

//--- working values
int      ExtBars;
datetime ExtLastAlertBar = 0;

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- validate inputs
   ExtBars = (InpBars < 2) ? 2 : InpBars;
   if(ExtBars != InpBars)
      Print("The number of bars was out of range and has been adjusted.");

//--- buffers
   SetIndexBuffer(0, ExtNarrowBuffer, INDICATOR_DATA);
   SetIndexBuffer(1, ExtInsideBuffer, INDICATOR_DATA);
   ArraySetAsSeries(ExtNarrowBuffer, false);
   ArraySetAsSeries(ExtInsideBuffer, false);

//--- both plots are dots placed below the bar
   for(int plot = 0; plot < 2; plot++)
     {
      PlotIndexSetInteger(plot, PLOT_ARROW, 159);
      PlotIndexSetInteger(plot, PLOT_ARROW_SHIFT, MathAbs(InpMarkShift));
      PlotIndexSetInteger(plot, PLOT_DRAW_BEGIN, ExtBars);
      PlotIndexSetDouble(plot, PLOT_EMPTY_VALUE, EMPTY_VALUE);
     }

   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);
   IndicatorSetString(INDICATOR_SHORTNAME, StringFormat("NR%d", ExtBars));
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| True if bar i has the narrowest range of the last ExtBars bars   |
//+------------------------------------------------------------------+
bool IsNarrowest(const int i, const double &high[], const double &low[])
  {
   const double range = high[i] - low[i];
   for(int k = 1; k < ExtBars; k++)
      if(high[i - k] - low[i - k] <= range)
         return(false);
   return(true);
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
   if(rates_total <= ExtBars + 1)
      return(0);

   ArraySetAsSeries(time, false);
   ArraySetAsSeries(high, false);
   ArraySetAsSeries(low,  false);

//--- first bar to calculate
   int start;
   if(prev_calculated <= 0)
     {
      for(int i = 0; i < ExtBars; i++)
        {
         ExtNarrowBuffer[i] = EMPTY_VALUE;
         ExtInsideBuffer[i] = EMPTY_VALUE;
        }
      start = ExtBars;
     }
   else
      start = prev_calculated - 1;

//--- main loop
   for(int i = start; i < rates_total && !IsStopped(); i++)
     {
      ExtNarrowBuffer[i] = EMPTY_VALUE;
      ExtInsideBuffer[i] = EMPTY_VALUE;

      //--- the bar that is still forming is never marked
      if(i == rates_total - 1)
         continue;

      if(!IsNarrowest(i, high, low))
         continue;

      //--- inside bar: the whole bar is within the previous bar
      if(high[i] <= high[i - 1] && low[i] >= low[i - 1])
         ExtInsideBuffer[i] = low[i];
      else
         if(InpShowPlain)
            ExtNarrowBuffer[i] = low[i];
     }

//--- alerts on the last closed bar only, once per bar, never on history load
   if((InpAlertPopup || InpAlertPush) && prev_calculated > 0)
     {
      const int closed = rates_total - 2;
      if(time[closed] != ExtLastAlertBar)
        {
         ExtLastAlertBar = time[closed];
         string kind = "";
         if(ExtInsideBuffer[closed] != EMPTY_VALUE)
            kind = StringFormat("NR%d inside bar", ExtBars);
         else
            if(ExtNarrowBuffer[closed] != EMPTY_VALUE)
               kind = StringFormat("NR%d bar", ExtBars);
         if(kind != "")
           {
            const string msg = StringFormat("%s %s: %s closed, high %s, low %s",
                                            _Symbol, EnumToString((ENUM_TIMEFRAMES)_Period), kind,
                                            DoubleToString(high[closed], _Digits),
                                            DoubleToString(low[closed], _Digits));
            if(InpAlertPopup)
               Alert(msg);
            if(InpAlertPush)
               SendNotification(msg);
           }
        }
     }
   else
      if(prev_calculated <= 0)
         ExtLastAlertBar = time[rates_total - 2];

   return(rates_total);
  }
//+------------------------------------------------------------------+

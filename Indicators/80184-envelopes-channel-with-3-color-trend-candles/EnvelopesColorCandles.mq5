//+------------------------------------------------------------------+
//|                                        EnvelopesColorCandles.mq5 |
//|                     Envelopes Channel with 3-Color Trend Candles |
//+------------------------------------------------------------------+
#property copyright "Skynet 2026 / new indicators on our channel"
#property version   "1.00"
#property indicator_chart_window
#property indicator_buffers 8
#property indicator_plots   3

//--- Plot 1: Colored candles (3 colors: Inside channel, Above, Below)
#property indicator_label1  "Open;High;Low;Close"
#property indicator_type1   DRAW_COLOR_CANDLES
#property indicator_color1  clrGray, clrMediumSpringGreen, clrTomato
#property indicator_style1  STYLE_SOLID
#property indicator_width1  1

//--- Plot 2: Upper Envelopes band
#property indicator_label2  "Upper Band"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrDodgerBlue
#property indicator_style2  STYLE_DOT
#property indicator_width2  1

//--- Plot 3: Lower Envelopes band
#property indicator_label3  "Lower Band"
#property indicator_type3   DRAW_LINE
#property indicator_color3  clrDodgerBlue
#property indicator_style3  STYLE_DOT
#property indicator_width3  1

//--- Envelopes input parameters
input int                InpPeriod       = 20;          // Moving average period
input int                InpShift        = 0;           // Horizontal shift
input ENUM_MA_METHOD     InpMethod       = MODE_SMA;    // Smoothing method
input ENUM_APPLIED_PRICE InpAppliedPrice = PRICE_CLOSE; // Applied price
input double             InpDeviation    = 0.10;        // Deviation in percent (%)
input bool               InpShowBands    = true;        // Show channel bands

//--- Candle buffers
double ExtOpenBuffer[];
double ExtHighBuffer[];
double ExtLowBuffer[];
double ExtCloseBuffer[];
double ExtColorBuffer[];

//--- Channel band buffers
double ExtUpperBuffer[];
double ExtLowerBuffer[];

//--- Handle for standard Envelopes indicator
int    envHandle;

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   // Bind candle buffers
   SetIndexBuffer(0, ExtOpenBuffer, INDICATOR_DATA);
   SetIndexBuffer(1, ExtHighBuffer, INDICATOR_DATA);
   SetIndexBuffer(2, ExtLowBuffer, INDICATOR_DATA);
   SetIndexBuffer(3, ExtCloseBuffer, INDICATOR_DATA);
   SetIndexBuffer(4, ExtColorBuffer, INDICATOR_COLOR_INDEX);

   // Bind channel band buffers
   SetIndexBuffer(5, ExtUpperBuffer, INDICATOR_DATA);
   SetIndexBuffer(6, ExtLowerBuffer, INDICATOR_DATA);

   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, 0.0);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, 0.0);
   PlotIndexSetDouble(2, PLOT_EMPTY_VALUE, 0.0);

   // Hide band lines if disabled in settings
   if(!InpShowBands)
     {
      PlotIndexSetInteger(1, PLOT_DRAW_TYPE, DRAW_NONE);
      PlotIndexSetInteger(2, PLOT_DRAW_TYPE, DRAW_NONE);
     }

   // Create handle for the built-in Envelopes indicator
   envHandle = iEnvelopes(_Symbol, _Period, InpPeriod, InpShift, InpMethod, InpAppliedPrice, InpDeviation);
   if(envHandle == INVALID_HANDLE)
     {
      Print("Failed to create iEnvelopes indicator handle!");
      return(INIT_FAILED);
     }

   IndicatorSetString(INDICATOR_SHORTNAME, "Envelopes Candles(" + string(InpPeriod) + ", " + DoubleToString(InpDeviation, 2) + "%)");

   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   if(envHandle != INVALID_HANDLE)
      IndicatorRelease(envHandle);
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
   if(rates_total < InpPeriod)
      return(0);

   // Check if built-in Envelopes data is calculated
   int calculated = BarsCalculated(envHandle);
   if(calculated < rates_total)
      return(0);

   int to_copy;
   if(prev_calculated > rates_total || prev_calculated <= 0)
      to_copy = rates_total;
   else
     {
      to_copy = rates_total - prev_calculated;
      to_copy++;
     }

   // Copy upper (buffer 0) and lower (buffer 1) Envelopes band values
   if(CopyBuffer(envHandle, 0, 0, to_copy, ExtUpperBuffer) <= 0) return(0);
   if(CopyBuffer(envHandle, 1, 0, to_copy, ExtLowerBuffer) <= 0) return(0);

   int start = prev_calculated - 1;
   if(start < 0)
      start = 0;

   for(int i = start; i < rates_total && !IsStopped(); i++)
     {
      ExtOpenBuffer[i]  = open[i];
      ExtHighBuffer[i]  = high[i];
      ExtLowBuffer[i]   = low[i];
      ExtCloseBuffer[i] = close[i];

      // Determine candle color relative to channel bands
      if(close[i] > ExtUpperBuffer[i])
         ExtColorBuffer[i] = 1.0; // Above upper band (Green)
      else if(close[i] < ExtLowerBuffer[i])
         ExtColorBuffer[i] = 2.0; // Below lower band (Red)
      else
         ExtColorBuffer[i] = 0.0; // Inside channel (Gray)
     }

   return(rates_total);
  }
//+------------------------------------------------------------------+

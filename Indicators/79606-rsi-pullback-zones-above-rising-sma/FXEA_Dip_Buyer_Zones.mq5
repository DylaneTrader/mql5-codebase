//+------------------------------------------------------------------+
//|                                         FXEA_Dip_Buyer_Zones.mq5 |
//|                                                        FXEA365   |
//|         RSI pullback zones above a rising trend SMA              |
//+------------------------------------------------------------------+
#property copyright "FXEA365"
#property link      "https://www.mql5.com/en/users/app.develop.sk"
#property version   "1.10"
#property description "RSI pullback zones above a rising trend SMA."
#property description "Marks bars where the RSI of the previous bar is at or below a level"
#property description "while the previous close is above the SMA. Closed bars only."
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots   2
//--- trend SMA
#property indicator_label1  "Trend SMA"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrOrange
#property indicator_width1  2
//--- pullback marks
#property indicator_label2  "Dip-buy zone"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  clrLimeGreen
#property indicator_width2  2

input int    TrendSMA      = 200;   // Trend SMA period
input int    RSI_Period    = 14;    // RSI period
input double RSI_BuyLevel  = 40.0;  // RSI level (a pullback is RSI at or below it)
input bool   RequireRising = true;  // Require the SMA to be rising

double SmaBuf[];
double ZoneBuf[];

int    sma_handle = INVALID_HANDLE;
int    rsi_handle = INVALID_HANDLE;
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- indicator buffers
   SetIndexBuffer(0,SmaBuf,INDICATOR_DATA);
   SetIndexBuffer(1,ZoneBuf,INDICATOR_DATA);
//--- up arrow glyph and empty values
   PlotIndexSetInteger(1,PLOT_ARROW,233);
   PlotIndexSetDouble(0,PLOT_EMPTY_VALUE,0.0);
   PlotIndexSetDouble(1,PLOT_EMPTY_VALUE,0.0);
//--- SMA and RSI handles
   sma_handle = iMA(_Symbol,PERIOD_CURRENT,TrendSMA,0,MODE_SMA,PRICE_CLOSE);
   rsi_handle = iRSI(_Symbol,PERIOD_CURRENT,RSI_Period,PRICE_CLOSE);
   if(sma_handle==INVALID_HANDLE || rsi_handle==INVALID_HANDLE)
     {
      Print("Failed to create the indicator handles");
      return(INIT_FAILED);
     }
   IndicatorSetString(INDICATOR_SHORTNAME,
                      StringFormat("FXEA Dip Buyer Zones SMA%d/RSI%d",TrendSMA,RSI_Period));
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   if(sma_handle!=INVALID_HANDLE)
      IndicatorRelease(sma_handle);
   if(rsi_handle!=INVALID_HANDLE)
      IndicatorRelease(rsi_handle);
  }
//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,const int prev_calculated,
                const datetime &time[],const double &open[],
                const double &high[],const double &low[],
                const double &close[],const long &tick_volume[],
                const long &volume[],const int &spread[])
  {
   int need = TrendSMA + RSI_Period + 3;
   if(rates_total<need)
      return(0);
//--- SMA and RSI values for the whole history
   double sma[];
   double rsi[];
   ArraySetAsSeries(sma,false);
   ArraySetAsSeries(rsi,false);
   if(CopyBuffer(sma_handle,0,0,rates_total,sma)<rates_total)
      return(0);
   if(CopyBuffer(rsi_handle,0,0,rates_total,rsi)<rates_total)
      return(0);
//--- clear the buffers on the first pass
   if(prev_calculated==0)
     {
      ArrayInitialize(SmaBuf,0.0);
      ArrayInitialize(ZoneBuf,0.0);
     }
   int start = (prev_calculated>need) ? prev_calculated-1 : need;
   for(int i=start; i<rates_total; i++)
     {
      SmaBuf[i]  = sma[i];
      ZoneBuf[i] = 0.0;
      //--- conditions are taken from the previous (closed) bar
      bool aboveSma = (close[i-1]>sma[i]);
      bool rising   = (!RequireRising) || (sma[i]>sma[i-1]);
      bool oversold = (rsi[i-1]<=RSI_BuyLevel);
      //--- place the mark slightly below the bar
      if(aboveSma && rising && oversold)
         ZoneBuf[i] = low[i]*0.999;
     }
   return(rates_total);
  }
//+------------------------------------------------------------------+

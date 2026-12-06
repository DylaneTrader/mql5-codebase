//+------------------------------------------------------------------+
//|                                             FXEA_Pivot_Trend.mq5 |
//|                                                        FXEA365   |
//|         Confirmed swing pivots with a trend moving average       |
//+------------------------------------------------------------------+
#property copyright "FXEA365"
#property link      "https://www.mql5.com/en/users/app.develop.sk"
#property version   "1.10"
#property description "Confirmed swing pivots with a trend moving average."
#property description "A bar is marked as a swing high or low when it is the extreme"
#property description "of the bars on both sides of it. The mark appears after confirmation."
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots   2
//--- trend moving average
#property indicator_label1  "Trend MA"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrOrange
#property indicator_width1  2
//--- swing pivots
#property indicator_label2  "Swing pivot"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  clrDeepSkyBlue
#property indicator_width2  2

input int ZZDepth   = 12;  // Swing depth (bars on each side of a pivot)
input int MA_Period = 50;  // Trend moving average period

double MaBuf[];
double PivotBuf[];

int    ma_handle = INVALID_HANDLE;
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- indicator buffers
   SetIndexBuffer(0,MaBuf,INDICATOR_DATA);
   SetIndexBuffer(1,PivotBuf,INDICATOR_DATA);
//--- dot glyph and empty values
   PlotIndexSetInteger(1,PLOT_ARROW,159);
   PlotIndexSetDouble(0,PLOT_EMPTY_VALUE,0.0);
   PlotIndexSetDouble(1,PLOT_EMPTY_VALUE,0.0);
//--- moving average handle
   ma_handle = iMA(_Symbol,PERIOD_CURRENT,MA_Period,0,MODE_SMA,PRICE_CLOSE);
   if(ma_handle==INVALID_HANDLE)
     {
      Print("Failed to create the moving average handle");
      return(INIT_FAILED);
     }
   IndicatorSetString(INDICATOR_SHORTNAME,
                      StringFormat("FXEA Pivot Trend ZZ%d/MA%d",ZZDepth,MA_Period));
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   if(ma_handle!=INVALID_HANDLE)
      IndicatorRelease(ma_handle);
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
   int need = MA_Period + ZZDepth*3 + 2;
   if(rates_total<need)
      return(0);
//--- moving average values for the whole history
   double ma[];
   ArraySetAsSeries(ma,false);
   if(CopyBuffer(ma_handle,0,0,rates_total,ma)<rates_total)
      return(0);
//--- clear the buffers on the first pass
   if(prev_calculated==0)
     {
      ArrayInitialize(MaBuf,0.0);
      ArrayInitialize(PivotBuf,0.0);
     }
   int start = (prev_calculated>need) ? prev_calculated-1 : need;
   for(int i=start; i<rates_total; i++)
     {
      MaBuf[i]    = ma[i];
      PivotBuf[i] = 0.0;
      //--- confirm a swing at bar (i - ZZDepth): it is a pivot high if it is the
      //--- highest high of the +/- ZZDepth window around it, a pivot low if the lowest low
      int c = i - ZZDepth;
      if(c-ZZDepth<0)
         continue;
      bool isHigh = true;
      bool isLow  = true;
      double hc = high[c];
      double lc = low[c];
      for(int k=c-ZZDepth; k<=c+ZZDepth; k++)
        {
         if(k==c)
            continue;
         if(high[k]>=hc)
            isHigh = false;
         if(low[k]<=lc)
            isLow = false;
        }
      if(isHigh)
         PivotBuf[c] = high[c];
      else
         if(isLow)
            PivotBuf[c] = low[c];
     }
   return(rates_total);
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//|                                    FXEA_Crypto_Trend_Channel.mq5 |
//|                                                        FXEA365   |
//|         Donchian breakout channel with an SMA trend filter       |
//+------------------------------------------------------------------+
#property copyright "FXEA365"
#property link      "https://www.mql5.com/en/users/app.develop.sk"
#property version   "1.10"
#property description "Donchian breakout channel with an SMA trend filter."
#property description "Arrows mark closed-bar breakouts that are on the same side of the SMA."
#property description "Works on any symbol, including cryptocurrency pairs."
#property indicator_chart_window
#property indicator_buffers 4
#property indicator_plots   4
//--- upper channel
#property indicator_label1  "Donchian upper"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrDodgerBlue
#property indicator_width1  1
//--- lower channel
#property indicator_label2  "Donchian lower"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrDodgerBlue
#property indicator_width2  1
//--- trend SMA
#property indicator_label3  "Trend SMA"
#property indicator_type3   DRAW_LINE
#property indicator_color3  clrOrange
#property indicator_style3  STYLE_DASH
#property indicator_width3  1
//--- breakout arrows
#property indicator_label4  "Trend breakout"
#property indicator_type4   DRAW_ARROW
#property indicator_color4  clrGold
#property indicator_width4  2

input int  EntryChannel = 20;    // Donchian channel length (bars)
input int  TrendSMA     = 200;   // Trend filter SMA period
input bool LongOnly     = false; // Mark upward breakouts only

double UpBuf[];
double DnBuf[];
double SmaBuf[];
double ArrowBuf[];

int    sma_handle = INVALID_HANDLE;
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- indicator buffers
   SetIndexBuffer(0,UpBuf,INDICATOR_DATA);
   SetIndexBuffer(1,DnBuf,INDICATOR_DATA);
   SetIndexBuffer(2,SmaBuf,INDICATOR_DATA);
   SetIndexBuffer(3,ArrowBuf,INDICATOR_DATA);
//--- arrow glyph and empty values
   PlotIndexSetInteger(3,PLOT_ARROW,233);
   for(int i=0; i<4; i++)
      PlotIndexSetDouble(i,PLOT_EMPTY_VALUE,0.0);
//--- SMA handle
   sma_handle = iMA(_Symbol,PERIOD_CURRENT,TrendSMA,0,MODE_SMA,PRICE_CLOSE);
   if(sma_handle==INVALID_HANDLE)
     {
      Print("Failed to create the moving average handle");
      return(INIT_FAILED);
     }
   IndicatorSetString(INDICATOR_SHORTNAME,
                      StringFormat("FXEA Crypto Trend Channel %d/SMA%d",EntryChannel,TrendSMA));
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   if(sma_handle!=INVALID_HANDLE)
      IndicatorRelease(sma_handle);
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
   int need = EntryChannel + TrendSMA + 2;
   if(rates_total<need)
      return(0);
//--- SMA values for the whole history
   double sma[];
   ArraySetAsSeries(sma,false);
   if(CopyBuffer(sma_handle,0,0,rates_total,sma)<rates_total)
      return(0);
//--- clear the buffers on the first pass
   if(prev_calculated==0)
     {
      ArrayInitialize(UpBuf,0.0);
      ArrayInitialize(DnBuf,0.0);
      ArrayInitialize(SmaBuf,0.0);
      ArrayInitialize(ArrowBuf,0.0);
     }
   int start = (prev_calculated>need) ? prev_calculated-1 : need;
   for(int i=start; i<rates_total; i++)
     {
      //--- channel over the bars that closed before the previous bar
      double hi = -DBL_MAX;
      double lo = DBL_MAX;
      for(int k=i-EntryChannel-1; k<=i-2; k++)
        {
         if(k<0)
            continue;
         if(high[k]>hi)
            hi = high[k];
         if(low[k]<lo)
            lo = low[k];
        }
      if(hi==-DBL_MAX)
         continue;
      UpBuf[i]  = hi;
      DnBuf[i]  = lo;
      SmaBuf[i] = sma[i];
      //--- breakout of the previous (closed) bar on the same side of the SMA
      bool up   = (close[i-1]>hi) && (close[i-1]>sma[i]);
      bool down = (close[i-1]<lo) && (close[i-1]<sma[i]) && !LongOnly;
      //--- place the arrow slightly below or above the bar
      ArrowBuf[i] = 0.0;
      if(up || down)
         ArrowBuf[i] = up ? low[i]*0.999 : high[i]*1.001;
     }
   return(rates_total);
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//|                                          FXEA_Donchian_Trail.mq5 |
//|                                                        FXEA365   |
//|         Donchian breakout channel with ATR trailing stop         |
//+------------------------------------------------------------------+
#property copyright "FXEA365"
#property link      "https://www.mql5.com/en/users/app.develop.sk"
#property version   "1.10"
#property description "Donchian breakout channel with an ATR trailing stop line."
#property description "The channel is built from closed bars only."
#property description "Arrows mark the bar that follows a close outside the channel."
#property indicator_chart_window
#property indicator_buffers 5
#property indicator_plots   4
//--- upper channel
#property indicator_label1  "Donchian upper"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrDodgerBlue
#property indicator_style1  STYLE_SOLID
#property indicator_width1  1
//--- lower channel
#property indicator_label2  "Donchian lower"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrDodgerBlue
#property indicator_style2  STYLE_SOLID
#property indicator_width2  1
//--- trailing stop
#property indicator_label3  "ATR trailing stop"
#property indicator_type3   DRAW_COLOR_LINE
#property indicator_color3  clrLimeGreen,clrTomato
#property indicator_style3  STYLE_DOT
#property indicator_width3  2
//--- breakout arrows
#property indicator_label4  "Breakout"
#property indicator_type4   DRAW_ARROW
#property indicator_color4  clrGold
#property indicator_width4  2

input int    N_Channel  = 40;   // Donchian channel length (bars)
input double Trail_ATR  = 8.0;  // Trailing stop distance (ATR multiple)
input int    ATR_Period = 14;   // ATR period
input bool   ShowArrows = true; // Mark closed-bar breakouts with arrows

double UpBuf[];
double DnBuf[];
double TrailBuf[];
double TrailColBuf[];
double ArrowBuf[];

int    atr_handle = INVALID_HANDLE;
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- indicator buffers
   SetIndexBuffer(0,UpBuf,INDICATOR_DATA);
   SetIndexBuffer(1,DnBuf,INDICATOR_DATA);
   SetIndexBuffer(2,TrailBuf,INDICATOR_DATA);
   SetIndexBuffer(3,TrailColBuf,INDICATOR_COLOR_INDEX);
   SetIndexBuffer(4,ArrowBuf,INDICATOR_DATA);
//--- arrow glyph and empty values
   PlotIndexSetInteger(3,PLOT_ARROW,233);
   PlotIndexSetDouble(0,PLOT_EMPTY_VALUE,0.0);
   PlotIndexSetDouble(1,PLOT_EMPTY_VALUE,0.0);
   PlotIndexSetDouble(2,PLOT_EMPTY_VALUE,0.0);
   PlotIndexSetDouble(3,PLOT_EMPTY_VALUE,0.0);
//--- ATR handle
   atr_handle = iATR(_Symbol,PERIOD_CURRENT,ATR_Period);
   if(atr_handle==INVALID_HANDLE)
     {
      Print("Failed to create the ATR handle");
      return(INIT_FAILED);
     }
   IndicatorSetString(INDICATOR_SHORTNAME,
                      StringFormat("FXEA Donchian %d + ATR trail %.1f",N_Channel,Trail_ATR));
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   if(atr_handle!=INVALID_HANDLE)
      IndicatorRelease(atr_handle);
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
   int need = N_Channel + ATR_Period + 2;
   if(rates_total<need)
      return(0);
//--- ATR values for the whole history
   double atr[];
   ArraySetAsSeries(atr,false);
   if(CopyBuffer(atr_handle,0,0,rates_total,atr)<rates_total)
      return(0);
//--- clear the buffers on the first pass
   if(prev_calculated==0)
     {
      ArrayInitialize(UpBuf,0.0);
      ArrayInitialize(DnBuf,0.0);
      ArrayInitialize(TrailBuf,0.0);
      ArrayInitialize(TrailColBuf,0.0);
      ArrayInitialize(ArrowBuf,0.0);
     }
//--- recompute the last bar as well: it is the only one that can still change
   int start = (prev_calculated>need) ? prev_calculated-1 : need;
   for(int i=start; i<rates_total; i++)
     {
      //--- channel over the N bars that closed before the previous bar,
      //--- so a breakout is judged against a channel the current bar cannot alter
      double hi = -DBL_MAX;
      double lo = DBL_MAX;
      for(int k=i-N_Channel-1; k<=i-2; k++)
        {
         if(k<0)
            continue;
         if(high[k]>hi)
            hi = high[k];
         if(low[k]<lo)
            lo = low[k];
        }
      if(hi==-DBL_MAX || lo==DBL_MAX)
         continue;
      UpBuf[i] = hi;
      DnBuf[i] = lo;
      //--- breakout of the previous (closed) bar
      bool breakUp   = (close[i-1]>hi);
      bool breakDown = (close[i-1]<lo);
      ArrowBuf[i] = 0.0;
      if(ShowArrows && breakUp)
         ArrowBuf[i] = low[i] - atr[i]*0.4;
      if(ShowArrows && breakDown)
         ArrowBuf[i] = high[i] + atr[i]*0.4;
      //--- trailing stop: once a direction is active it only moves toward price
      double prevTrail = (i>0 && TrailBuf[i-1]!=0.0) ? TrailBuf[i-1] : 0.0;
      int    prevCol   = (i>0) ? (int)TrailColBuf[i-1] : 0;
      double dist      = Trail_ATR*atr[i];
      int    col   = prevCol;
      double trail = prevTrail;
      if(breakUp)
        {
         //--- upward breakout: stop below the close
         col = 0;
         trail = close[i] - dist;
        }
      else
         if(breakDown)
           {
            //--- downward breakout: stop above the close
            col = 1;
            trail = close[i] + dist;
           }
         else
            if(trail!=0.0)
              {
               if(col==0)
                 {
                  //--- upward direction: move the stop up only, hide it when crossed
                  double cand = close[i] - dist;
                  if(cand>trail)
                     trail = cand;
                  if(close[i]<trail)
                     trail = 0.0;
                 }
               else
                 {
                  //--- downward direction: move the stop down only, hide it when crossed
                  double cand = close[i] + dist;
                  if(cand<trail)
                     trail = cand;
                  if(close[i]>trail)
                     trail = 0.0;
                 }
              }
      TrailBuf[i]    = trail;
      TrailColBuf[i] = col;
     }
   return(rates_total);
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//|                                          GoldDonchianChannel.mq5 |
//|   Donchian breakout channel with confirmed, non-repainting       |
//|   arrows and an optional higher-timeframe EMA trend filter       |
//|                          https://www.mql5.com/en/users/sgupta30  |
//+------------------------------------------------------------------+
#property copyright   "Shipra Gupta (SGupta30)"
#property link        "https://www.mql5.com/en/users/sgupta30"
#property version     "1.00"
#property description "Highest high / lowest low of the N bars BEFORE each bar, plus midline."
#property description "Arrow = first close beyond the channel, confirmed on bar close (no repaint)."
#property description "Optional D1 EMA slope filter, as used by the author's gold breakout research."
#property indicator_chart_window
#property indicator_buffers 5
#property indicator_plots   5

#property indicator_label1  "Upper"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrDodgerBlue
#property indicator_width1  1
#property indicator_label2  "Lower"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrTomato
#property indicator_width2  1
#property indicator_label3  "Mid"
#property indicator_type3   DRAW_LINE
#property indicator_style3  STYLE_DOT
#property indicator_color3  clrSlateGray
#property indicator_label4  "Breakout up"
#property indicator_type4   DRAW_ARROW
#property indicator_color4  clrLime
#property indicator_width4  2
#property indicator_label5  "Breakout down"
#property indicator_type5   DRAW_ARROW
#property indicator_color5  clrRed
#property indicator_width5  2

input int             InpPeriod     = 120;        // Channel length (bars)
input bool            InpUseTrend   = true;       // Filter arrows by HTF EMA slope
input ENUM_TIMEFRAMES InpTrendTF    = PERIOD_D1;  // Trend timeframe
input int             InpTrendEMA   = 100;        // Trend EMA period
input int             InpSlopeBars  = 3;          // EMA slope lookback (HTF bars)
input bool            InpAlerts     = false;      // Alert on new arrow
input bool            InpPush       = false;      // Push notification on new arrow

double BufUp[],BufDn[],BufMid[],BufArrUp[],BufArrDn[];
int    hEMA=INVALID_HANDLE;
datetime g_last_alert=0;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpPeriod<2 || InpPeriod>2000 || InpTrendEMA<2 || InpSlopeBars<1)
      return(INIT_PARAMETERS_INCORRECT);
   SetIndexBuffer(0,BufUp,INDICATOR_DATA);
   SetIndexBuffer(1,BufDn,INDICATOR_DATA);
   SetIndexBuffer(2,BufMid,INDICATOR_DATA);
   SetIndexBuffer(3,BufArrUp,INDICATOR_DATA);
   SetIndexBuffer(4,BufArrDn,INDICATOR_DATA);
   PlotIndexSetInteger(3,PLOT_ARROW,233);
   PlotIndexSetInteger(4,PLOT_ARROW,234);
   for(int p=0;p<5;p++)
     {
      PlotIndexSetDouble(p,PLOT_EMPTY_VALUE,EMPTY_VALUE);
      PlotIndexSetInteger(p,PLOT_DRAW_BEGIN,InpPeriod);
     }
   if(InpUseTrend)
     {
      hEMA=iMA(_Symbol,InpTrendTF,InpTrendEMA,0,MODE_EMA,PRICE_CLOSE);
      if(hEMA==INVALID_HANDLE)
         return(INIT_FAILED);
     }
   IndicatorSetString(INDICATOR_SHORTNAME,StringFormat("GoldDonchian(%d)",InpPeriod));
   IndicatorSetInteger(INDICATOR_DIGITS,_Digits);
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   if(hEMA!=INVALID_HANDLE)
      IndicatorRelease(hEMA);
  }

//+------------------------------------------------------------------+
//| HTF trend at bar time t, using the LAST COMPLETED HTF bar only   |
//| +1 up, -1 down, 0 unknown                                        |
//+------------------------------------------------------------------+
int TrendAt(const datetime t)
  {
   if(!InpUseTrend)
      return(0);
   int sh=iBarShift(_Symbol,InpTrendTF,t,false);
   if(sh<0)
      return(0);
   double e[];
   //--- shift sh+1 = completed HTF bar before the one containing t
   if(CopyBuffer(hEMA,0,sh+1,InpSlopeBars+1,e)!=InpSlopeBars+1)
      return(0);
   //--- e[0] is oldest, e[InpSlopeBars] newest
   if(e[InpSlopeBars]>e[0]) return(1);
   if(e[InpSlopeBars]<e[0]) return(-1);
   return(0);
  }

//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,const int prev_calculated,
                const datetime &time[],const double &open[],const double &high[],
                const double &low[],const double &close[],const long &tick_volume[],
                const long &volume[],const int &spread[])
  {
   if(rates_total<=InpPeriod+1)
      return(0);
   if(InpUseTrend && BarsCalculated(hEMA)<=InpSlopeBars+1)
      return(prev_calculated);

   int start;
   if(prev_calculated==0)
     {
      for(int i=0;i<=InpPeriod && i<rates_total;i++)
        {
         BufUp[i]=BufDn[i]=BufMid[i]=BufArrUp[i]=BufArrDn[i]=EMPTY_VALUE;
        }
      start=InpPeriod+1;
     }
   else
      start=prev_calculated-1;

   for(int i=start;i<rates_total && !IsStopped();i++)
     {
      //--- channel of the N bars BEFORE bar i
      int ih=ArrayMaximum(high,i-InpPeriod,InpPeriod);
      int il=ArrayMinimum(low,i-InpPeriod,InpPeriod);
      BufUp[i]=high[ih];
      BufDn[i]=low[il];
      BufMid[i]=(BufUp[i]+BufDn[i])*0.5;
      BufArrUp[i]=EMPTY_VALUE;
      BufArrDn[i]=EMPTY_VALUE;

      //--- arrows only on closed bars (i < rates_total-1) => never repaint
      if(i>=rates_total-1 || BufUp[i-1]==EMPTY_VALUE)
         continue;
      bool up=(close[i]>BufUp[i] && close[i-1]<=BufUp[i-1]);
      bool dn=(close[i]<BufDn[i] && close[i-1]>=BufDn[i-1]);
      if(!up && !dn)
         continue;
      int tr=TrendAt(time[i]);
      if(up && (!InpUseTrend || tr>0))
         BufArrUp[i]=low[i]-(BufUp[i]-BufDn[i])*0.02;
      if(dn && (!InpUseTrend || tr<0))
         BufArrDn[i]=high[i]+(BufUp[i]-BufDn[i])*0.02;
     }

   //--- alert once per confirmed bar
   int last=rates_total-2;
   if((InpAlerts || InpPush) && prev_calculated>0 && time[last]!=g_last_alert)
     {
      if(BufArrUp[last]!=EMPTY_VALUE || BufArrDn[last]!=EMPTY_VALUE)
        {
         string msg=StringFormat("%s %s Donchian(%d) breakout %s at %s",_Symbol,EnumToString(_Period),InpPeriod,
                                 BufArrUp[last]!=EMPTY_VALUE?"UP":"DOWN",DoubleToString(close[last],_Digits));
         if(InpAlerts) Alert(msg);
         if(InpPush)   SendNotification(msg);
        }
      g_last_alert=time[last];
     }
   return(rates_total);
  }
//+------------------------------------------------------------------+

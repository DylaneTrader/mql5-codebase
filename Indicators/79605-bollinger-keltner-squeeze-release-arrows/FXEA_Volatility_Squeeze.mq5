//+------------------------------------------------------------------+
//|                                      FXEA_Volatility_Squeeze.mq5 |
//|                                                        FXEA365   |
//|         Bollinger inside Keltner squeeze with release arrows     |
//+------------------------------------------------------------------+
#property copyright "FXEA365"
#property link      "https://www.mql5.com/en/users/app.develop.sk"
#property version   "1.00"
#property description "Volatility squeeze: dots while the Bollinger band is inside the Keltner channel."
#property description "Arrows mark the bar where the squeeze ends."
#property description "All values are calculated from closed bars."
#property indicator_chart_window
#property indicator_buffers 10
#property indicator_plots   7
//--- Bollinger upper
#property indicator_label1  "Bollinger upper"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrDodgerBlue
#property indicator_style1  STYLE_SOLID
#property indicator_width1  1
//--- Bollinger lower
#property indicator_label2  "Bollinger lower"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrDodgerBlue
#property indicator_style2  STYLE_SOLID
#property indicator_width2  1
//--- Keltner upper
#property indicator_label3  "Keltner upper"
#property indicator_type3   DRAW_LINE
#property indicator_color3  clrGray
#property indicator_style3  STYLE_DOT
#property indicator_width3  1
//--- Keltner lower
#property indicator_label4  "Keltner lower"
#property indicator_type4   DRAW_LINE
#property indicator_color4  clrGray
#property indicator_style4  STYLE_DOT
#property indicator_width4  1
//--- squeeze dots
#property indicator_label5  "Squeeze (compression)"
#property indicator_type5   DRAW_ARROW
#property indicator_color5  clrOrange
#property indicator_width5  2
//--- release up
#property indicator_label6  "Release up"
#property indicator_type6   DRAW_ARROW
#property indicator_color6  clrLimeGreen
#property indicator_width6  2
//--- release down
#property indicator_label7  "Release down"
#property indicator_type7   DRAW_ARROW
#property indicator_color7  clrTomato
#property indicator_width7  2

input int    BBPeriod    = 20;   // Bollinger period
input double BBDev       = 2.0;  // Bollinger deviation
input int    KCPeriod    = 20;   // Keltner period (EMA)
input double KCMultATR   = 1.5;  // Keltner width (ATR multiple)
input int    ATRPeriod   = 14;   // ATR period
input int    MomLookback = 4;    // Momentum lookback (bars) for arrow direction
input bool   ShowArrows  = true; // Mark squeeze releases with arrows

double BBUpBuf[];
double BBDnBuf[];
double KCUpBuf[];
double KCDnBuf[];
double SqDotBuf[];
double ArrUpBuf[];
double ArrDnBuf[];
double KcMidBuf[];   // calculation buffer: Keltner middle line (EMA of closed-bar closes)
double AtrBuf[];     // calculation buffer: Wilder ATR of closed bars
double SqStateBuf[]; // calculation buffer: squeeze state, 1 or 0
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- check the input parameters
   if(BBPeriod<2 || KCPeriod<2 || ATRPeriod<1 || MomLookback<1 ||
      BBDev<=0.0 || KCMultATR<=0.0)
     {
      Print("Incorrect input parameters");
      return(INIT_PARAMETERS_INCORRECT);
     }
//--- indicator buffers
   SetIndexBuffer(0,BBUpBuf,INDICATOR_DATA);
   SetIndexBuffer(1,BBDnBuf,INDICATOR_DATA);
   SetIndexBuffer(2,KCUpBuf,INDICATOR_DATA);
   SetIndexBuffer(3,KCDnBuf,INDICATOR_DATA);
   SetIndexBuffer(4,SqDotBuf,INDICATOR_DATA);
   SetIndexBuffer(5,ArrUpBuf,INDICATOR_DATA);
   SetIndexBuffer(6,ArrDnBuf,INDICATOR_DATA);
   SetIndexBuffer(7,KcMidBuf,INDICATOR_CALCULATIONS);
   SetIndexBuffer(8,AtrBuf,INDICATOR_CALCULATIONS);
   SetIndexBuffer(9,SqStateBuf,INDICATOR_CALCULATIONS);
//--- glyphs: dot, up arrow, down arrow
   PlotIndexSetInteger(4,PLOT_ARROW,159);
   PlotIndexSetInteger(5,PLOT_ARROW,233);
   PlotIndexSetInteger(6,PLOT_ARROW,234);
   for(int p=0; p<7; p++)
      PlotIndexSetDouble(p,PLOT_EMPTY_VALUE,0.0);
   IndicatorSetString(INDICATOR_SHORTNAME,
                      StringFormat("FXEA Squeeze BB%d/%.1f KC%d/%.2f",BBPeriod,BBDev,KCPeriod,KCMultATR));
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| True range of bar k (uses the close of the bar before it)        |
//+------------------------------------------------------------------+
double TrueRangeAt(const int k,const double &high[],const double &low[],const double &close[])
  {
   double hl = high[k] - low[k];
   double hc = MathAbs(high[k] - close[k-1]);
   double lc = MathAbs(low[k] - close[k-1]);
   return(MathMax(hl,MathMax(hc,lc)));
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
   int maxP = MathMax(BBPeriod,MathMax(KCPeriod,ATRPeriod));
   int need = maxP + MomLookback + 3;
   if(rates_total<need+2)
      return(0);
//--- clear the buffers on the first pass
   if(prev_calculated==0)
     {
      ArrayInitialize(BBUpBuf,0.0);
      ArrayInitialize(BBDnBuf,0.0);
      ArrayInitialize(KCUpBuf,0.0);
      ArrayInitialize(KCDnBuf,0.0);
      ArrayInitialize(SqDotBuf,0.0);
      ArrayInitialize(ArrUpBuf,0.0);
      ArrayInitialize(ArrDnBuf,0.0);
      ArrayInitialize(KcMidBuf,0.0);
      ArrayInitialize(AtrBuf,0.0);
      ArrayInitialize(SqStateBuf,0.0);
     }
//--- recompute the last bar as well: it is the only one that can still change,
//--- and everything it shows is derived from bars that are already closed
   int start = (prev_calculated>need+1) ? prev_calculated-1 : need+1;
   for(int i=start; i<rates_total; i++)
     {
      //--- Bollinger band over the last BBPeriod closed bars (i-1 and older)
      double sum = 0.0;
      for(int k=i-BBPeriod; k<=i-1; k++)
         sum += close[k];
      double ma = sum/BBPeriod;
      double var = 0.0;
      for(int k=i-BBPeriod; k<=i-1; k++)
         var += (close[k]-ma)*(close[k]-ma);
      double sd = MathSqrt(var/BBPeriod);
      double bbUp = ma + BBDev*sd;
      double bbDn = ma - BBDev*sd;
      //--- Keltner middle line: EMA of closed-bar closes (recursive, seeded with an SMA)
      double prevEma = (i>0) ? KcMidBuf[i-1] : 0.0;
      if(prevEma<=0.0 || prevEma==EMPTY_VALUE)
        {
         double s2 = 0.0;
         for(int k=i-KCPeriod; k<=i-1; k++)
            s2 += close[k];
         KcMidBuf[i] = s2/KCPeriod;
        }
      else
         KcMidBuf[i] = prevEma + (2.0/(KCPeriod+1))*(close[i-1]-prevEma);
      //--- Wilder ATR of closed bars (recursive, seeded with a simple average)
      double prevAtr = (i>0) ? AtrBuf[i-1] : 0.0;
      if(prevAtr<=0.0 || prevAtr==EMPTY_VALUE)
        {
         double s3 = 0.0;
         for(int k=i-ATRPeriod; k<=i-1; k++)
            s3 += TrueRangeAt(k,high,low,close);
         AtrBuf[i] = s3/ATRPeriod;
        }
      else
         AtrBuf[i] = (prevAtr*(ATRPeriod-1) + TrueRangeAt(i-1,high,low,close))/ATRPeriod;
      double kcUp = KcMidBuf[i] + KCMultATR*AtrBuf[i];
      double kcDn = KcMidBuf[i] - KCMultATR*AtrBuf[i];
      BBUpBuf[i] = bbUp;
      BBDnBuf[i] = bbDn;
      KCUpBuf[i] = kcUp;
      KCDnBuf[i] = kcDn;
      //--- squeeze: Bollinger band fully inside the Keltner channel
      bool squeeze  = (bbUp<kcUp && bbDn>kcDn);
      SqStateBuf[i] = squeeze ? 1.0 : 0.0;
      SqDotBuf[i]   = squeeze ? ma : 0.0;
      //--- release: the squeeze was on and is now off, direction from closed-bar momentum
      ArrUpBuf[i] = 0.0;
      ArrDnBuf[i] = 0.0;
      if(ShowArrows && !squeeze && SqStateBuf[i-1]==1.0)
        {
         double mom = close[i-1] - close[i-1-MomLookback];
         if(mom>0.0)
            ArrUpBuf[i] = low[i] - 0.4*AtrBuf[i];
         else
            if(mom<0.0)
               ArrDnBuf[i] = high[i] + 0.4*AtrBuf[i];
        }
     }
   return(rates_total);
  }
//+------------------------------------------------------------------+

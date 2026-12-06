//+------------------------------------------------------------------+
//|                                             ATR_Trailing_Stop.mq5 |
//|                                     Copyright 2026, Your Name    |
//|                                              https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Your Name"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "ATR Trailing Stop Line (Chandelier Exit)."
#property description "Long stop = Highest High - Mult*ATR, Short stop = Lowest Low + Mult*ATR."
#property description "Stops only ratchet in the trade direction and flip when price closes beyond them."

#property indicator_chart_window
#property indicator_buffers 8
#property indicator_plots   4

//--- plot 1: long stop line (below price while the trend is up)
#property indicator_label1  "Long stop"
#property indicator_type1   DRAW_LINE
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2
//--- plot 2: short stop line (above price while the trend is down)
#property indicator_label2  "Short stop"
#property indicator_type2   DRAW_LINE
#property indicator_style2  STYLE_SOLID
#property indicator_width2  2
//--- plot 3: buy arrow (trend flips up)
#property indicator_label3  "Buy signal"
#property indicator_type3   DRAW_ARROW
#property indicator_width3  1
//--- plot 4: sell arrow (trend flips down)
#property indicator_label4  "Sell signal"
#property indicator_type4   DRAW_ARROW
#property indicator_width4  1

//--- arrow distance from the bar, in ATR units
#define ARROW_GAP 0.5

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Chandelier Exit"
input int    InpLookback    = 22;            // Lookback period for highest high / lowest low
input int    InpATRPeriod   = 22;            // ATR period (Wilder smoothing)
input double InpMultiplier  = 3.0;           // ATR multiplier (distance of the stop from the extreme)
input bool   InpUseClose    = false;         // Use closes instead of highs/lows for the extremes

input group "Display"
input bool   InpShowArrows  = true;          // Show buy/sell arrows on trend flips
input color  InpLongColor   = clrWhite;      // Long stop line color
input color  InpShortColor  = clrDarkGray;   // Short stop line color
input bool   InpShowStatus  = true;          // Show status label (trend, stop level, distance)
input ENUM_BASE_CORNER InpCorner = CORNER_LEFT_UPPER; // Label corner of the chart
input color  InpStatusColor = clrWhite;      // Status label color

input group "Alerts"
input bool   InpAlertPopup  = false;         // Popup alert when the trend flips (closed bar)
input bool   InpAlertPush   = false;         // Push notification when the trend flips (closed bar)

//+------------------------------------------------------------------+
//| Indicator buffers                                                |
//+------------------------------------------------------------------+
double BufLong[];                            // plotted long stop (EMPTY_VALUE while trend is down)
double BufShort[];                           // plotted short stop (EMPTY_VALUE while trend is up)
double BufBuy[];                             // buy arrows
double BufSell[];                            // sell arrows
double BufATR[];                             // ATR (calculation buffer)
double BufLongCalc[];                        // full long stop series (calculation buffer)
double BufShortCalc[];                       // full short stop series (calculation buffer)
double BufDir[];                             // trend direction: +1 up, -1 down (calculation buffer)

//+------------------------------------------------------------------+
//| Global state                                                     |
//+------------------------------------------------------------------+
int      g_first;                            // first bar with a valid stop
string   g_prefix;                           // unique prefix of the chart objects
string   g_labelName;                        // name of the status label
string   g_lastText;                         // last text written to the label
datetime g_alertTime;                        // bar time of the last alert check

//+------------------------------------------------------------------+
//| True range of bar i                                              |
//+------------------------------------------------------------------+
double TrueRange(const int i,const double &high[],const double &low[],const double &close[])
  {
   double hl=high[i]-low[i];
   if(i==0)
      return(hl);
   double hc=MathAbs(high[i]-close[i-1]);
   double lc=MathAbs(low[i]-close[i-1]);
   return(MathMax(hl,MathMax(hc,lc)));
  }

//+------------------------------------------------------------------+
//| Highest and lowest values of the lookback window ending at bar i |
//+------------------------------------------------------------------+
void Extremes(const int i,const double &high[],const double &low[],const double &close[],
              double &hh,double &ll)
  {
   int from=i-InpLookback+1;                 // first bar of the window
   if(InpUseClose)
     {
      hh=close[ArrayMaximum(close,from,InpLookback)];
      ll=close[ArrayMinimum(close,from,InpLookback)];
     }
   else
     {
      hh=high[ArrayMaximum(high,from,InpLookback)];
      ll=low[ArrayMinimum(low,from,InpLookback)];
     }
  }

//+------------------------------------------------------------------+
//| Creates the status label (once)                                  |
//+------------------------------------------------------------------+
void CreateLabel()
  {
   if(ObjectFind(0,g_labelName)>=0)
      return;
   if(!ObjectCreate(0,g_labelName,OBJ_LABEL,0,0,0))
     {
      Print(__FUNCTION__,": cannot create label, error ",GetLastError());
      return;
     }
   ObjectSetInteger(0,g_labelName,OBJPROP_CORNER,InpCorner);
   ObjectSetInteger(0,g_labelName,OBJPROP_XDISTANCE,10);
   ObjectSetInteger(0,g_labelName,OBJPROP_YDISTANCE,20);
   ObjectSetInteger(0,g_labelName,OBJPROP_COLOR,InpStatusColor);
   ObjectSetInteger(0,g_labelName,OBJPROP_FONTSIZE,10);
   ObjectSetString(0,g_labelName,OBJPROP_FONT,"Consolas");
   ObjectSetInteger(0,g_labelName,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,g_labelName,OBJPROP_HIDDEN,true);
   ObjectSetString(0,g_labelName,OBJPROP_TEXT," ");
  }

//+------------------------------------------------------------------+
//| Updates the status label from the last CLOSED bar                |
//+------------------------------------------------------------------+
void UpdateStatus(const int rates_total,const double lastPrice)
  {
   int idx=rates_total-2;                    // last closed bar (avoids flicker)
   if(idx<g_first)
      return;

   bool   up=(BufDir[idx]>0.0);
   double stop=up ? BufLongCalc[idx] : BufShortCalc[idx];
   double dist=MathAbs(lastPrice-stop)/_Point;
   string text="Chandelier Exit | "+(up ? "LONG" : "SHORT")+
               " | Stop: "+DoubleToString(stop,_Digits)+
               " | Dist: "+DoubleToString(dist,0)+" pts";

   if(text!=g_lastText)                      // redraw only when the text changes
     {
      g_lastText=text;
      ObjectSetString(0,g_labelName,OBJPROP_TEXT,text);
      ChartRedraw(0);
     }
  }

//+------------------------------------------------------------------+
//| Raises an alert once per new bar if the last closed bar flipped  |
//+------------------------------------------------------------------+
void CheckAlert(const int rates_total,const datetime &time[])
  {
   datetime barTime=time[rates_total-1];
   if(g_alertTime==0)                        // first run: remember the bar, do not alert
     {
      g_alertTime=barTime;
      return;
     }
   if(barTime==g_alertTime)                  // still the same bar: nothing new was closed
      return;
   g_alertTime=barTime;

   int idx=rates_total-2;                    // the bar that has just closed
   if(idx-1<g_first)
      return;
   if(BufDir[idx]==BufDir[idx-1])            // no flip
      return;

   string msg=StringFormat("%s %s: Chandelier Exit flipped to %s",_Symbol,
                           EnumToString((ENUM_TIMEFRAMES)_Period),
                           (BufDir[idx]>0.0) ? "LONG" : "SHORT");
   if(InpAlertPopup)
      Alert(msg);
   if(InpAlertPush)
      SendNotification(msg);
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- validate inputs
   if(InpLookback<1 || InpATRPeriod<1)
     {
      Print("Error: InpLookback and InpATRPeriod must be >= 1");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpMultiplier<=0.0)
     {
      Print("Error: InpMultiplier must be greater than 0");
      return(INIT_PARAMETERS_INCORRECT);
     }

//--- ATR is valid from bar InpATRPeriod, the window from bar InpLookback-1
   g_first=MathMax(InpATRPeriod,InpLookback-1);

//--- bind buffers
   SetIndexBuffer(0,BufLong,INDICATOR_DATA);
   SetIndexBuffer(1,BufShort,INDICATOR_DATA);
   SetIndexBuffer(2,BufBuy,INDICATOR_DATA);
   SetIndexBuffer(3,BufSell,INDICATOR_DATA);
   SetIndexBuffer(4,BufATR,INDICATOR_CALCULATIONS);
   SetIndexBuffer(5,BufLongCalc,INDICATOR_CALCULATIONS);
   SetIndexBuffer(6,BufShortCalc,INDICATOR_CALCULATIONS);
   SetIndexBuffer(7,BufDir,INDICATOR_CALCULATIONS);

//--- line plots
   PlotIndexSetInteger(0,PLOT_LINE_COLOR,InpLongColor);
   PlotIndexSetInteger(1,PLOT_LINE_COLOR,InpShortColor);
   PlotIndexSetInteger(0,PLOT_DRAW_BEGIN,g_first);
   PlotIndexSetInteger(1,PLOT_DRAW_BEGIN,g_first);

//--- arrow plots
   PlotIndexSetInteger(2,PLOT_ARROW,233);    // arrow up
   PlotIndexSetInteger(3,PLOT_ARROW,234);    // arrow down
   PlotIndexSetInteger(2,PLOT_LINE_COLOR,InpLongColor);
   PlotIndexSetInteger(3,PLOT_LINE_COLOR,InpShortColor);
   PlotIndexSetInteger(2,PLOT_DRAW_BEGIN,g_first+1);
   PlotIndexSetInteger(3,PLOT_DRAW_BEGIN,g_first+1);
   if(!InpShowArrows)
     {
      PlotIndexSetInteger(2,PLOT_DRAW_TYPE,DRAW_NONE);
      PlotIndexSetInteger(3,PLOT_DRAW_TYPE,DRAW_NONE);
      PlotIndexSetInteger(2,PLOT_SHOW_DATA,false);
      PlotIndexSetInteger(3,PLOT_SHOW_DATA,false);
     }
   for(int k=0; k<4; k++)
      PlotIndexSetDouble(k,PLOT_EMPTY_VALUE,EMPTY_VALUE);

   IndicatorSetString(INDICATOR_SHORTNAME,"Chandelier Exit("+IntegerToString(InpLookback)+","+
                      IntegerToString(InpATRPeriod)+","+DoubleToString(InpMultiplier,1)+")");
   IndicatorSetInteger(INDICATOR_DIGITS,_Digits);

//--- chart object (unique prefix allows several instances on one chart)
   g_prefix=StringFormat("ATRStop_%u_",GetTickCount());
   g_labelName=g_prefix+"Status";
   g_lastText="";
   g_alertTime=0;
   if(InpShowStatus)
      CreateLabel();

   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//--- remove every object created by this instance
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
//--- not enough history (two extra bars are needed for the flip/alert logic)
   if(rates_total<=g_first+2)
      return(0);

//--- first call: calculate everything; later calls: only the forming bar and new bars
   int start=(prev_calculated>0) ? prev_calculated-1 : 0;
   if(prev_calculated==0)
      g_alertTime=0;

   for(int i=start; i<rates_total; i++)
     {
      //--- 1) ATR with Wilder smoothing
      if(i<InpATRPeriod)
         BufATR[i]=0.0;
      else
         if(i==InpATRPeriod)
           {
            //--- seed: simple average of the first InpATRPeriod true ranges (bars 1..period)
            double sum=0.0;
            for(int j=1; j<=InpATRPeriod; j++)
               sum+=TrueRange(j,high,low,close);
            BufATR[i]=sum/InpATRPeriod;
           }
         else
            BufATR[i]=(BufATR[i-1]*(InpATRPeriod-1)+TrueRange(i,high,low,close))/InpATRPeriod;

      //--- default: nothing is drawn on this bar
      BufLong[i]=EMPTY_VALUE;
      BufShort[i]=EMPTY_VALUE;
      BufBuy[i]=EMPTY_VALUE;
      BufSell[i]=EMPTY_VALUE;

      //--- not enough bars for the first stop yet
      if(i<g_first)
        {
         BufLongCalc[i]=0.0;
         BufShortCalc[i]=0.0;
         BufDir[i]=0.0;
         continue;
        }

      //--- 2) raw chandelier levels
      double hh,ll;
      Extremes(i,high,low,close,hh,ll);
      double dist=InpMultiplier*BufATR[i];
      double longStop=hh-dist;               // protects a long position
      double shortStop=ll+dist;              // protects a short position

      if(i==g_first)
        {
         //--- first valid bar: no history to ratchet against, start in an up-trend
         BufDir[i]=1.0;
        }
      else
        {
         double prevLong=BufLongCalc[i-1];
         double prevShort=BufShortCalc[i-1];

         //--- 3) ratchet: a stop may only move in the direction of the trade
         if(close[i-1]>prevLong)
            longStop=MathMax(longStop,prevLong);
         if(close[i-1]<prevShort)
            shortStop=MathMin(shortStop,prevShort);

         //--- 4) trend direction: flips when the close breaks the opposite stop
         double dir=BufDir[i-1];
         if(close[i]>prevShort)
            dir=1.0;
         else
            if(close[i]<prevLong)
               dir=-1.0;
         BufDir[i]=dir;

         //--- 5) signal arrows on a flip
         if(dir>0.0 && BufDir[i-1]<0.0)
            BufBuy[i]=low[i]-ARROW_GAP*BufATR[i];
         if(dir<0.0 && BufDir[i-1]>0.0)
            BufSell[i]=high[i]+ARROW_GAP*BufATR[i];
        }

      BufLongCalc[i]=longStop;
      BufShortCalc[i]=shortStop;

      //--- 6) draw only the stop that belongs to the current trend
      if(BufDir[i]>0.0)
         BufLong[i]=longStop;
      else
         BufShort[i]=shortStop;
     }

//--- status label and alerts
   if(InpShowStatus)
     {
      CreateLabel();                         // re-create if the user deleted it
      UpdateStatus(rates_total,close[rates_total-1]);
     }
   if(InpAlertPopup || InpAlertPush)
      CheckAlert(rates_total,time);

   return(rates_total);
  }
//+------------------------------------------------------------------+

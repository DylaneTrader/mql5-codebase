//+------------------------------------------------------------------+
//|                                                  KAMA_Ribbon.mq5 |
//|                                     Copyright 2026, Your Name    |
//|                                              https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Your Name"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Kaufman Adaptive Moving Average (KAMA) Ribbon."
#property description "Several KAMA lines with growing Efficiency Ratio periods,"
#property description "drawn in a monochrome gradient. A label shows the ribbon state."

#property indicator_chart_window
#property indicator_buffers 9
#property indicator_plots   8

//--- plot settings (colors are assigned in OnInit as a gray gradient)
#property indicator_type1   DRAW_LINE
#property indicator_type2   DRAW_LINE
#property indicator_type3   DRAW_LINE
#property indicator_type4   DRAW_LINE
#property indicator_type5   DRAW_LINE
#property indicator_type6   DRAW_LINE
#property indicator_type7   DRAW_LINE
#property indicator_type8   DRAW_LINE
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2
#property indicator_width2  1
#property indicator_width3  1
#property indicator_width4  1
#property indicator_width5  1
#property indicator_width6  1
#property indicator_width7  1
#property indicator_width8  1

//--- maximum number of ribbon lines supported by the indicator
#define MAX_RIBBONS 8

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Ribbon"
input int   InpRibbonCount = 8;             // Number of KAMA lines (1..8)
input int   InpFirstER     = 5;             // ER period of the first (fastest) line
input int   InpERStep      = 3;             // ER period increment between lines

input group "Smoothing"
input int   InpFastPeriod  = 2;             // Fast EMA period (upper limit of adaptation)
input int   InpSlowPeriod  = 30;            // Slow EMA period (lower limit of adaptation)
input ENUM_APPLIED_PRICE InpPrice = PRICE_CLOSE; // Applied price

input group "Display"
input bool  InpShowStatus  = true;          // Show status label (trend state and width)
input ENUM_BASE_CORNER InpCorner = CORNER_LEFT_UPPER; // Label corner of the chart
input color InpStatusColor = clrWhite;      // Status label color

//+------------------------------------------------------------------+
//| Indicator buffers (one per ribbon line + one calculation buffer) |
//+------------------------------------------------------------------+
double Buf0[], Buf1[], Buf2[], Buf3[], Buf4[], Buf5[], Buf6[], Buf7[];
double g_price[];                           // applied price series (calculation buffer)

//+------------------------------------------------------------------+
//| Global state                                                     |
//+------------------------------------------------------------------+
int      g_count;                           // validated number of ribbon lines
int      g_period[MAX_RIBBONS];             // ER period of each line
int      g_maxPeriod;                       // ER period of the slowest line
double   g_fastSC;                          // 2/(fast+1)
double   g_slowSC;                          // 2/(slow+1)
string   g_prefix;                          // unique prefix of the chart objects
string   g_labelName;                       // name of the status label
string   g_lastText;                        // last text written to the label

//+------------------------------------------------------------------+
//| Returns the value of line k at bar i                             |
//+------------------------------------------------------------------+
double BufGet(const int k,const int i)
  {
   switch(k)
     {
      case 0:
         return(Buf0[i]);
      case 1:
         return(Buf1[i]);
      case 2:
         return(Buf2[i]);
      case 3:
         return(Buf3[i]);
      case 4:
         return(Buf4[i]);
      case 5:
         return(Buf5[i]);
      case 6:
         return(Buf6[i]);
      case 7:
         return(Buf7[i]);
     }
   return(EMPTY_VALUE);
  }

//+------------------------------------------------------------------+
//| Stores the value of line k at bar i                              |
//+------------------------------------------------------------------+
void BufSet(const int k,const int i,const double value)
  {
   switch(k)
     {
      case 0:
         Buf0[i]=value;
         break;
      case 1:
         Buf1[i]=value;
         break;
      case 2:
         Buf2[i]=value;
         break;
      case 3:
         Buf3[i]=value;
         break;
      case 4:
         Buf4[i]=value;
         break;
      case 5:
         Buf5[i]=value;
         break;
      case 6:
         Buf6[i]=value;
         break;
      case 7:
         Buf7[i]=value;
         break;
     }
  }

//+------------------------------------------------------------------+
//| Returns the applied price of bar i                               |
//+------------------------------------------------------------------+
double PriceAt(const int i,const double &open[],const double &high[],
               const double &low[],const double &close[])
  {
   switch(InpPrice)
     {
      case PRICE_OPEN:
         return(open[i]);
      case PRICE_HIGH:
         return(high[i]);
      case PRICE_LOW:
         return(low[i]);
      case PRICE_MEDIAN:
         return((high[i]+low[i])/2.0);
      case PRICE_TYPICAL:
         return((high[i]+low[i]+close[i])/3.0);
      case PRICE_WEIGHTED:
         return((high[i]+low[i]+2.0*close[i])/4.0);
      default:
         return(close[i]);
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
//| Updates the status label using the last CLOSED bar               |
//+------------------------------------------------------------------+
void UpdateStatus(const int rates_total)
  {
   int idx=rates_total-2;                   // last closed bar (avoids flicker)
   if(idx<g_maxPeriod-1)
      return;

   bool bull=true;                          // fastest line on top ... slowest at bottom
   bool bear=true;                          // fastest line at bottom ... slowest on top
   for(int k=0; k<g_count-1; k++)
     {
      double a=BufGet(k,idx);
      double b=BufGet(k+1,idx);
      if(!(a>b))
         bull=false;
      if(!(a<b))
         bear=false;
     }

   string state="MIXED";
   if(g_count>1 && bull)
      state="BULL";
   if(g_count>1 && bear)
      state="BEAR";

   double width=MathAbs(BufGet(0,idx)-BufGet(g_count-1,idx))/_Point;
   string text="KAMA Ribbon | "+state+" | Width: "+DoubleToString(width,0)+" pts";

   if(text!=g_lastText)                     // redraw only when the text changes
     {
      g_lastText=text;
      ObjectSetString(0,g_labelName,OBJPROP_TEXT,text);
      ChartRedraw(0);
     }
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- validate inputs
   if(InpRibbonCount<1 || InpRibbonCount>MAX_RIBBONS)
     {
      Print("Error: InpRibbonCount must be in the range 1..",MAX_RIBBONS);
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpFirstER<1 || InpERStep<1)
     {
      Print("Error: InpFirstER and InpERStep must be >= 1");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpFastPeriod<1 || InpSlowPeriod<=InpFastPeriod)
     {
      Print("Error: InpSlowPeriod must be greater than InpFastPeriod (both >= 1)");
      return(INIT_PARAMETERS_INCORRECT);
     }

   g_count=InpRibbonCount;
   g_fastSC=2.0/(InpFastPeriod+1.0);
   g_slowSC=2.0/(InpSlowPeriod+1.0);

//--- bind buffers
   SetIndexBuffer(0,Buf0,INDICATOR_DATA);
   SetIndexBuffer(1,Buf1,INDICATOR_DATA);
   SetIndexBuffer(2,Buf2,INDICATOR_DATA);
   SetIndexBuffer(3,Buf3,INDICATOR_DATA);
   SetIndexBuffer(4,Buf4,INDICATOR_DATA);
   SetIndexBuffer(5,Buf5,INDICATOR_DATA);
   SetIndexBuffer(6,Buf6,INDICATOR_DATA);
   SetIndexBuffer(7,Buf7,INDICATOR_DATA);
   SetIndexBuffer(8,g_price,INDICATOR_CALCULATIONS);

//--- configure every plot
   for(int k=0; k<MAX_RIBBONS; k++)
     {
      PlotIndexSetDouble(k,PLOT_EMPTY_VALUE,EMPTY_VALUE);
      if(k<g_count)
        {
         g_period[k]=InpFirstER+k*InpERStep;
         //--- gray gradient: fastest line white (255), slowest line dark gray (110)
         int level=255;
         if(g_count>1)
            level=255-(int)MathRound(k*145.0/(g_count-1));
         color clr=(color)(level+(level<<8)+(level<<16));
         PlotIndexSetInteger(k,PLOT_DRAW_TYPE,DRAW_LINE);
         PlotIndexSetInteger(k,PLOT_LINE_COLOR,clr);
         PlotIndexSetInteger(k,PLOT_DRAW_BEGIN,g_period[k]-1);
         PlotIndexSetString(k,PLOT_LABEL,"KAMA("+IntegerToString(g_period[k])+")");
        }
      else
        {
         g_period[k]=0;
         PlotIndexSetInteger(k,PLOT_DRAW_TYPE,DRAW_NONE);   // unused lines are hidden
         PlotIndexSetInteger(k,PLOT_SHOW_DATA,false);
        }
     }
   g_maxPeriod=g_period[g_count-1];

   IndicatorSetString(INDICATOR_SHORTNAME,"KAMA Ribbon("+IntegerToString(g_count)+","+
                      IntegerToString(InpFirstER)+","+IntegerToString(InpERStep)+")");
   IndicatorSetInteger(INDICATOR_DIGITS,_Digits);

//--- chart object (unique prefix allows several instances on one chart)
   g_prefix=StringFormat("KAMARibbon_%u_",GetTickCount());
   g_labelName=g_prefix+"Status";
   g_lastText="";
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
//--- not enough history for the slowest line
   if(rates_total<=g_maxPeriod)
      return(0);

//--- first call: calculate everything; later calls: only the last (forming) bar and new bars
   int start=(prev_calculated>0) ? prev_calculated-1 : 0;

   for(int i=start; i<rates_total; i++)
     {
      //--- applied price of the bar
      g_price[i]=PriceAt(i,open,high,low,close);

      for(int k=0; k<g_count; k++)
        {
         int n=g_period[k];

         //--- not enough bars for this line yet
         if(i<n-1)
           {
            BufSet(k,i,EMPTY_VALUE);
            continue;
           }

         //--- first valid bar: seed KAMA with the price itself
         if(i==n-1)
           {
            BufSet(k,i,g_price[i]);
            continue;
           }

         //--- Efficiency Ratio = |net change over n bars| / sum of |bar-to-bar changes|
         double change=MathAbs(g_price[i]-g_price[i-n]);
         double volatility=0.0;
         for(int j=0; j<n; j++)
            volatility+=MathAbs(g_price[i-j]-g_price[i-j-1]);
         double er=(volatility>0.0) ? change/volatility : 0.0;

         //--- smoothing constant: squared blend between slow and fast EMA constants
         double sc=er*(g_fastSC-g_slowSC)+g_slowSC;
         sc*=sc;

         //--- KAMA[i] = KAMA[i-1] + SC * (Price[i] - KAMA[i-1])
         double prev=BufGet(k,i-1);
         BufSet(k,i,prev+sc*(g_price[i]-prev));
        }

      //--- keep unused lines empty
      for(int k=g_count; k<MAX_RIBBONS; k++)
         BufSet(k,i,EMPTY_VALUE);
     }

//--- status label
   if(InpShowStatus)
     {
      CreateLabel();                        // re-create if the user deleted it
      UpdateStatus(rates_total);
     }

   return(rates_total);
  }
//+------------------------------------------------------------------+

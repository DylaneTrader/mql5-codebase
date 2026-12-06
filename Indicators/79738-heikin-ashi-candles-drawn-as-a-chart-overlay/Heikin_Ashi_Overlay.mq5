//+------------------------------------------------------------------+
//|                                          Heikin_Ashi_Overlay.mq5 |
//|                                     Copyright 2026, Your Name    |
//|                                              https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Your Name"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Heikin Ashi candles drawn as an overlay on the main chart."
#property description "Optionally hides the original candles and restores them on removal."
#property description "A status label shows the Heikin Ashi trend, its strength and run length."

#property indicator_chart_window
#property indicator_buffers 6
#property indicator_plots   1

//--- plot 1: Heikin Ashi candles (2 colors: bullish, bearish)
#property indicator_label1  "HA Open;HA High;HA Low;HA Close"
#property indicator_type1   DRAW_COLOR_CANDLES
#property indicator_color1  clrWhite,clrGray
#property indicator_style1  STYLE_SOLID
#property indicator_width1  1

//--- number of chart properties saved/changed when the original candles are hidden
#define PROP_COUNT 6

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Candles"
input color InpBullColor        = clrWhite;  // Bullish Heikin Ashi candle color
input color InpBearColor        = clrGray;   // Bearish Heikin Ashi candle color

input group "Chart"
input bool  InpHideChartCandles = true;      // Hide the original chart candles (restored on removal)

input group "Display"
input bool  InpShowStatus       = true;      // Show status label (trend, strength, run length)
input ENUM_BASE_CORNER InpCorner = CORNER_LEFT_UPPER; // Label corner of the chart
input color InpStatusColor      = clrWhite;  // Status label color

//+------------------------------------------------------------------+
//| Indicator buffers                                                |
//+------------------------------------------------------------------+
double BufOpen[];                            // HA open
double BufHigh[];                            // HA high
double BufLow[];                             // HA low
double BufClose[];                           // HA close
double BufColor[];                           // color index: 0 = bullish, 1 = bearish
double BufRun[];                             // number of consecutive candles of the same color (calculation buffer)

//+------------------------------------------------------------------+
//| Global state                                                     |
//+------------------------------------------------------------------+
//--- chart properties that are changed to hide the original candles
const ENUM_CHART_PROPERTY_INTEGER g_props[PROP_COUNT]=
  {
   CHART_COLOR_CANDLE_BULL,
   CHART_COLOR_CANDLE_BEAR,
   CHART_COLOR_CHART_UP,
   CHART_COLOR_CHART_DOWN,
   CHART_COLOR_CHART_LINE,
   CHART_FOREGROUND
  };
long     g_saved[PROP_COUNT];                // original values of those properties
bool     g_hidden;                           // true if this instance hid the original candles
string   g_prefix;                           // unique prefix of the chart objects
string   g_labelName;                        // name of the status label
string   g_lastText;                         // last text written to the label

//+------------------------------------------------------------------+
//| Hides the original candles: saves the chart properties, then     |
//| paints candles/bars/line with the background color               |
//+------------------------------------------------------------------+
void HideChartCandles()
  {
   long background=ChartGetInteger(0,CHART_COLOR_BACKGROUND);
   for(int k=0; k<PROP_COUNT; k++)
      g_saved[k]=ChartGetInteger(0,g_props[k]);
   for(int k=0; k<PROP_COUNT-1; k++)         // the five color properties
      ChartSetInteger(0,g_props[k],background);
   ChartSetInteger(0,CHART_FOREGROUND,false);// indicator is drawn above the (hidden) price
   g_hidden=true;
  }

//+------------------------------------------------------------------+
//| Restores the chart properties saved by HideChartCandles()        |
//+------------------------------------------------------------------+
void RestoreChartCandles()
  {
   if(!g_hidden)
      return;
   for(int k=0; k<PROP_COUNT; k++)
      ChartSetInteger(0,g_props[k],g_saved[k]);
   g_hidden=false;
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
void UpdateStatus(const int rates_total)
  {
   int idx=rates_total-2;                    // last closed bar (avoids flicker)
   if(idx<0)
      return;

   bool   bull=(BufColor[idx]==0.0);
   double eps=_Point*0.5;                    // tolerance for "no shadow"
   //--- a strong candle has no shadow against the trend:
   //--- bullish: open == low, bearish: open == high
   bool strong=bull ? (MathAbs(BufOpen[idx]-BufLow[idx])<eps)
                : (MathAbs(BufOpen[idx]-BufHigh[idx])<eps);

   string text="Heikin Ashi | "+(bull ? "BULL" : "BEAR")+(strong ? " (strong)" : "")+
               " | Run: "+IntegerToString((int)BufRun[idx])+" bars";

   if(text!=g_lastText)                      // redraw only when the text changes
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
//--- bind buffers (order is fixed by DRAW_COLOR_CANDLES: O, H, L, C, color)
   SetIndexBuffer(0,BufOpen,INDICATOR_DATA);
   SetIndexBuffer(1,BufHigh,INDICATOR_DATA);
   SetIndexBuffer(2,BufLow,INDICATOR_DATA);
   SetIndexBuffer(3,BufClose,INDICATOR_DATA);
   SetIndexBuffer(4,BufColor,INDICATOR_COLOR_INDEX);
   SetIndexBuffer(5,BufRun,INDICATOR_CALCULATIONS);

//--- plot colors
   PlotIndexSetInteger(0,PLOT_COLOR_INDEXES,2);
   PlotIndexSetInteger(0,PLOT_LINE_COLOR,0,InpBullColor);
   PlotIndexSetInteger(0,PLOT_LINE_COLOR,1,InpBearColor);
   PlotIndexSetDouble(0,PLOT_EMPTY_VALUE,EMPTY_VALUE);

   IndicatorSetString(INDICATOR_SHORTNAME,"Heikin Ashi Overlay");
   IndicatorSetInteger(INDICATOR_DIGITS,_Digits);

//--- chart changes and objects (unique prefix allows several instances on one chart)
   g_hidden=false;
   if(InpHideChartCandles)
      HideChartCandles();

   g_prefix=StringFormat("HAOverlay_%u_",GetTickCount());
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
//--- remove every object created by this instance and restore the chart
   ObjectsDeleteAll(0,g_prefix);
   RestoreChartCandles();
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
   if(rates_total<1)
      return(0);

//--- first call: calculate everything; later calls: only the forming bar and new bars
   int start=(prev_calculated>0) ? prev_calculated-1 : 0;

   for(int i=start; i<rates_total; i++)
     {
      //--- HA close: average of the four prices of the bar
      double haClose=(open[i]+high[i]+low[i]+close[i])/4.0;

      //--- HA open: midpoint of the previous HA candle body (first bar: midpoint of the real body)
      double haOpen;
      if(i==0)
         haOpen=(open[0]+close[0])/2.0;
      else
         haOpen=(BufOpen[i-1]+BufClose[i-1])/2.0;

      //--- HA high/low: extremes of the real range and of the HA body
      double haHigh=MathMax(high[i],MathMax(haOpen,haClose));
      double haLow=MathMin(low[i],MathMin(haOpen,haClose));

      BufOpen[i]=haOpen;
      BufHigh[i]=haHigh;
      BufLow[i]=haLow;
      BufClose[i]=haClose;

      //--- color: 0 = bullish (close above open), 1 = bearish; a doji keeps the previous color
      double clr;
      if(haClose>haOpen)
         clr=0.0;
      else
         if(haClose<haOpen)
            clr=1.0;
         else
            clr=(i>0) ? BufColor[i-1] : 0.0;
      BufColor[i]=clr;

      //--- run length: consecutive candles of the same color
      if(i>0 && BufColor[i-1]==clr)
         BufRun[i]=BufRun[i-1]+1.0;
      else
         BufRun[i]=1.0;
     }

//--- status label
   if(InpShowStatus)
     {
      CreateLabel();                         // re-create if the user deleted it
      UpdateStatus(rates_total);
     }

   return(rates_total);
  }
//+------------------------------------------------------------------+

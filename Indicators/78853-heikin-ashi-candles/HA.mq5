//+------------------------------------------------------------------+
//|                                                           HA.mq5 |
//|                                  Copyright 2026, MetaQuotes Ltd. |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, MetaQuotes Ltd."
#property link      "https://www.mql5.com"
#property version   "2.20"
#property description "Heikin Ashi candles (clean, incremental, non-repainting on closed bars)"
#property description "+ yellow horizontal line at (Open+High+Low+Close)/4 of the last closed normal H1 candle"
#property indicator_chart_window
#property indicator_buffers 5
#property indicator_plots   1

#property indicator_label1  "HA Open;HA High;HA Low;HA Close"
#property indicator_type1   DRAW_COLOR_CANDLES
#property indicator_color1  clrLimeGreen,clrRed
#property indicator_width1  1

//--- inputs ---------------------------------------------------------
input color InpBullColor  = clrLimeGreen; // Bullish HA candle colour
input color InpBearColor  = clrRed;       // Bearish HA candle colour
input bool  InpHideNative = true;         // Hide the normal candles (show only Heikin Ashi)
input int   InpMaxBars    = 0;            // Bars to calculate (0 = all available history)


input group "=== Line: (O+H+L+C)/4 of the last closed candle ==="
input bool             InpShowLines = true;          // Show the median line (true = attached, false = disabled)
input ENUM_TIMEFRAMES  InpLineTF    = PERIOD_H1;     // Timeframe of the normal candle that is read (CURRENT = chart TF)
input bool             InpLimitVis  = true;          // Visible only on the selected timeframe and lower (H1 -> M1)
input color            InpLineColor = clrYellow;     // Line colour
input int              InpLineWidth = 3;             // Line width

//--- buffers (plot order: Open, High, Low, Close, ColorIndex) -------
double BufO[],BufH[],BufL[],BufC[],BufCol[];

//--- state ----------------------------------------------------------
int    g_first   = -1;   // first calculated bar of the window (-1 = not initialised)
int    g_maxBars = 0;
double g_eps     = 0.0;  // tolerance used to classify a doji (keeps previous colour)


//--- line of the last closed candle ---------------------------------
#define LN_PREFIX "HAML_"
#define LN_AVG    "HAML_AVG"

const ENUM_TIMEFRAMES VIS_TF[21]=
{
   PERIOD_M1,PERIOD_M2,PERIOD_M3,PERIOD_M4,PERIOD_M5,PERIOD_M6,PERIOD_M10,PERIOD_M12,PERIOD_M15,
   PERIOD_M20,PERIOD_M30,PERIOD_H1,PERIOD_H2,PERIOD_H3,PERIOD_H4,PERIOD_H6,PERIOD_H8,PERIOD_H12,
   PERIOD_D1,PERIOD_W1,PERIOD_MN1
};
const int VIS_FLAG[21]=
{
   OBJ_PERIOD_M1,OBJ_PERIOD_M2,OBJ_PERIOD_M3,OBJ_PERIOD_M4,OBJ_PERIOD_M5,OBJ_PERIOD_M6,OBJ_PERIOD_M10,
   OBJ_PERIOD_M12,OBJ_PERIOD_M15,OBJ_PERIOD_M20,OBJ_PERIOD_M30,OBJ_PERIOD_H1,OBJ_PERIOD_H2,OBJ_PERIOD_H3,
   OBJ_PERIOD_H4,OBJ_PERIOD_H6,OBJ_PERIOD_H8,OBJ_PERIOD_H12,OBJ_PERIOD_D1,OBJ_PERIOD_W1,OBJ_PERIOD_MN1
};


ENUM_TIMEFRAMES g_lineTF  = PERIOD_H1;
int      g_lineW    = 3;
int      g_visMask  = OBJ_ALL_PERIODS;
datetime g_curBar   = 0;     // open time of the forming bar of the line TF the line was computed for
double   g_lastAvg  = 0.0;


//--- native chart colours backup ------------------------------------
#define BK_NAME "HAC_native_backup"
const int NATIVE_PROPS[5]=
{
   (int)CHART_COLOR_CANDLE_BULL,
   (int)CHART_COLOR_CANDLE_BEAR,
   (int)CHART_COLOR_CHART_UP,
   (int)CHART_COLOR_CHART_DOWN,
   (int)CHART_COLOR_CHART_LINE
};

//+------------------------------------------------------------------+
//| Hide native candles. The original colours are stored in a hidden |
//| chart object (persists with the chart profile) BEFORE hiding.    |
//+------------------------------------------------------------------+
void NativeHide()
{
   if(ObjectFind(0,BK_NAME)<0)
   {
      long v[5];
      bool allNone=true;
      for(int k=0;k<5;k++)
      {
         v[k]=ChartGetInteger(0,(ENUM_CHART_PROPERTY_INTEGER)NATIVE_PROPS[k]);
         if((color)v[k]!=clrNONE) allNone=false;
      }
      // chart already invisible (left over from an unclean exit of an older version): use safe defaults
      if(allNone)
      {
         v[0]=clrLimeGreen; v[1]=clrRed; v[2]=clrLimeGreen; v[3]=clrRed; v[4]=clrSilver;
      }
      string txt="";
      for(int k=0;k<5;k++) txt+=((k>0)?";":"")+IntegerToString(v[k]);

      if(!ObjectCreate(0,BK_NAME,OBJ_LABEL,0,0,0)) return;   // no backup, no hiding
      ObjectSetString (0,BK_NAME,OBJPROP_TEXT,txt);
      ObjectSetInteger(0,BK_NAME,OBJPROP_TIMEFRAMES,OBJ_NO_PERIODS);
      ObjectSetInteger(0,BK_NAME,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,BK_NAME,OBJPROP_HIDDEN,true);
   }
   for(int k=0;k<5;k++)
      ChartSetInteger(0,(ENUM_CHART_PROPERTY_INTEGER)NATIVE_PROPS[k],clrNONE);
   ChartRedraw();
}

//+------------------------------------------------------------------+
void NativeRestore()
{
   if(ObjectFind(0,BK_NAME)<0) return;
   string parts[];
   int n=StringSplit(ObjectGetString(0,BK_NAME,OBJPROP_TEXT),';',parts);
   if(n==5)
      for(int k=0;k<5;k++)
         ChartSetInteger(0,(ENUM_CHART_PROPERTY_INTEGER)NATIVE_PROPS[k],StringToInteger(parts[k]));
   ObjectDelete(0,BK_NAME);
   ChartRedraw();
}


//+------------------------------------------------------------------+
//| Normal (not Heikin Ashi) candle of the selected timeframe.        |
//| shift 1 = last CLOSED candle. avg = (Open+High+Low+Close)/4       |
//+------------------------------------------------------------------+
bool LastClosedAvg(double &avg)
{
   MqlRates r[];
   if(CopyRates(_Symbol,g_lineTF,1,1,r)!=1) return false;           // history not synchronised yet
   if(r[0].open<=0.0 || r[0].high<=0.0 || r[0].low<=0.0 || r[0].close<=0.0) return false;   // invalid bar
   avg=NormalizeDouble((r[0].open+r[0].close+r[0].high+r[0].low)/4.0,_Digits);
   return true;
}

//+------------------------------------------------------------------+
//| force=false (every tick): O(1) - does nothing until a new bar of  |
//|                           the line TF appears or the object is    |
//|                           missing. No history copy on normal ticks.|
//| force=true  (1s timer)  : recomputes anyway, so late history      |
//|                           corrections are picked up too.          |
//+------------------------------------------------------------------+
void UpdateLines(const bool force)
{
   if(!InpShowLines) return;

   const datetime cur=iTime(_Symbol,g_lineTF,0);                    // forming bar of the line TF
   if(cur<=0) return;                                               // series not ready, timer retries
   const bool exists=(ObjectFind(0,LN_AVG)>=0);
   if(!force && exists && cur==g_curBar) return;                    // same bar, nothing to do

   double avg;
   if(!LastClosedAvg(avg)) return;

   if(!exists)
   {
      if(!ObjectCreate(0,LN_AVG,OBJ_HLINE,0,0,avg)) return;
      ObjectSetInteger(0,LN_AVG,OBJPROP_COLOR,InpLineColor);
      ObjectSetInteger(0,LN_AVG,OBJPROP_STYLE,STYLE_SOLID);
      ObjectSetInteger(0,LN_AVG,OBJPROP_WIDTH,g_lineW);
      ObjectSetInteger(0,LN_AVG,OBJPROP_BACK,false);
      ObjectSetInteger(0,LN_AVG,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,LN_AVG,OBJPROP_SELECTED,false);
      ObjectSetInteger(0,LN_AVG,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,LN_AVG,OBJPROP_TIMEFRAMES,g_visMask);
   }
   else if(MathAbs(avg-g_lastAvg)<_Point*0.5)
   {
      g_curBar=cur;                                                 // value unchanged, remember the bar
      return;
   }
   else
      ObjectSetDouble(0,LN_AVG,OBJPROP_PRICE,avg);

   const string tf=StringSubstr(EnumToString(g_lineTF),7);          // "PERIOD_H1" -> "H1"
   ObjectSetString(0,LN_AVG,OBJPROP_TOOLTIP,"(O+H+L+C)/4 last closed "+tf+"  "+DoubleToString(avg,_Digits));
   g_lastAvg=avg;
   g_curBar =cur;
   ChartRedraw(0);
}

//+------------------------------------------------------------------+
int OnInit()
{
   if(!SetIndexBuffer(0,BufO,  INDICATOR_DATA)         ||
      !SetIndexBuffer(1,BufH,  INDICATOR_DATA)         ||
      !SetIndexBuffer(2,BufL,  INDICATOR_DATA)         ||
      !SetIndexBuffer(3,BufC,  INDICATOR_DATA)         ||
      !SetIndexBuffer(4,BufCol,INDICATOR_COLOR_INDEX))
   {
      Print("HA Candles: SetIndexBuffer failed, error ",GetLastError());
      return INIT_FAILED;
   }
   ArraySetAsSeries(BufO,false);
   ArraySetAsSeries(BufH,false);
   ArraySetAsSeries(BufL,false);
   ArraySetAsSeries(BufC,false);
   ArraySetAsSeries(BufCol,false);

   PlotIndexSetDouble (0,PLOT_EMPTY_VALUE,EMPTY_VALUE);
   PlotIndexSetInteger(0,PLOT_COLOR_INDEXES,2);
   PlotIndexSetInteger(0,PLOT_LINE_COLOR,0,InpBullColor);
   PlotIndexSetInteger(0,PLOT_LINE_COLOR,1,InpBearColor);
   IndicatorSetInteger(INDICATOR_DIGITS,_Digits);
   IndicatorSetString (INDICATOR_SHORTNAME,"HA Candles");

   g_maxBars=MathMax(0,InpMaxBars);
   g_eps=_Point*0.001;
   g_first=-1;

   //--- line of the last closed candle
   ObjectsDeleteAll(0,LN_PREFIX);                // clean slate (leftovers of a crash / old settings, incl. old HA lines)
   g_lineTF   =(InpLineTF==PERIOD_CURRENT)? (ENUM_TIMEFRAMES)_Period : InpLineTF;
   g_lineW    =MathMax(1,MathMin(5,InpLineWidth));
   g_curBar   =0;
   g_lastAvg  =0.0;

   g_visMask  =OBJ_ALL_PERIODS;
   if(InpLimitVis)
   {
      g_visMask=0;
      const int selSec=PeriodSeconds(g_lineTF);
      for(int k=0;k<21;k++)
         if(PeriodSeconds(VIS_TF[k])<=selSec) g_visMask|=VIS_FLAG[k];
   }
   if(InpShowLines && !EventSetTimer(1))         // timer = retry while data syncs / market closed
      Print("HA Candles: EventSetTimer failed, error ",GetLastError());

   if(InpHideNative) NativeHide();
   else              NativeRestore();   // option switched off while a backup exists
   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   EventKillTimer();
   ObjectsDeleteAll(0,LN_PREFIX);

   // Parameter / timeframe / symbol change and recompile re-initialise the indicator right away:
   // keep the chart as is (no flicker). In every other case give the chart its colours back.
   switch(reason)
   {
      case REASON_REMOVE:
      case REASON_CHARTCLOSE:
      case REASON_CLOSE:
      case REASON_TEMPLATE:
      case REASON_INITFAILED:
      case REASON_PROGRAM:
         NativeRestore();
         break;
      default:
         break;
   }
}

//+------------------------------------------------------------------+
//| Heikin Ashi                                                       |
//|   HA close = (O+H+L+C)/4                                          |
//|   HA open  = (prev HA open + prev HA close)/2  (first: (O+C)/2)   |
//|   HA high  = max(H, HA open, HA close)                            |
//|   HA low   = min(L, HA open, HA close)                            |
//| Colour index: 0 = bullish, 1 = bearish, doji keeps previous.      |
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
   if(rates_total<1) return 0;

   int from;
   if(prev_calculated<=0 || prev_calculated>rates_total || g_first<0)
   {
      // full (re)calculation
      g_first=(g_maxBars>0)? MathMax(0,rates_total-g_maxBars) : 0;
      for(int i=0;i<g_first;i++)
      {
         BufO[i]=EMPTY_VALUE; BufH[i]=EMPTY_VALUE; BufL[i]=EMPTY_VALUE; BufC[i]=EMPTY_VALUE;
         BufCol[i]=0.0;
      }
      PlotIndexSetInteger(0,PLOT_DRAW_BEGIN,g_first);
      from=g_first;
   }
   else
      from=MathMax(g_first,prev_calculated-1);   // re-do the bar that was still forming

   double po=0.0,pc=0.0;
   int    pdir=1;
   if(from>g_first)
   {
      po=BufO[from-1];
      pc=BufC[from-1];
      pdir=(BufCol[from-1]<0.5)? 1 : -1;
   }

   for(int i=from;i<rates_total;i++)
   {
      const double c4=(open[i]+high[i]+low[i]+close[i])*0.25;
      const double o4=(i==g_first)? (open[i]+close[i])*0.5 : (po+pc)*0.5;

      BufO[i]=o4;
      BufC[i]=c4;
      BufH[i]=MathMax(high[i],MathMax(o4,c4));
      BufL[i]=MathMin(low[i], MathMin(o4,c4));

      int dir=pdir;
      if(c4>o4+g_eps)      dir=1;
      else if(c4<o4-g_eps) dir=-1;
      BufCol[i]=(dir>0)? 0.0 : 1.0;

      po=o4; pc=c4; pdir=dir;
   }
   UpdateLines(false);
   return rates_total;
}

//+------------------------------------------------------------------+
void OnTimer()
{
   UpdateLines(true);
}
//+------------------------------------------------------------------+

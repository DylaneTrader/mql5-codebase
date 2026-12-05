//+------------------------------------------------------------------+
//| Inside Bar Engulfing Scanner                      XPro by Xander |
//| Version 1.0  |  2026-11-30  |  MetaTrader 5                      |
//| Developer: Cristhian Gaibor (Xander)                             |
//| Profile:   https://www.mql5.com/en/users/09151993a               |
//+------------------------------------------------------------------+
// XPro by Xander. Tested code, compiles clean and runs on demo and
// live accounts as it is. Built from more than 10 years of trading
// and coding experience, so you can use it today or take it as the
// base for your own EA or indicator. You will find more tools like
// this one on my profile. If something is not clear, ask in the
// comments and I will answer. Results depend on your settings, your
// broker and your risk management, so test your configuration first.
// Provided as is, use at your own risk.
// Updates and new tools first on my MQL5 channel:
// https://www.mql5.com/en/channels/xander
//+------------------------------------------------------------------+
// CHANGELOG
// v1.0 - 2026-11-30 - Initial release
//                     Bullish and bearish engulfing, inside bar
//                     Body or full candle engulfing, ATR body filter
//                     Optional EMA trend filter, mother bar box, alerts
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Cristhian Gaibor (Xander)"
#property link        "https://www.mql5.com/en/users/09151993a"
#property version     "1.00"
#property description "XPro by Xander. Tested code, compiles clean, ready for demo and live accounts."
#property description "Marks bullish and bearish engulfing candles and inside bars on closed bars, with the mother bar range as a box."
#property description "More tools on my profile. Updates first on my MQL5 channel: mql5.com/en/channels/xander"

#property indicator_chart_window
#property indicator_buffers 3
#property indicator_plots   3

#property indicator_label1  "Bullish engulfing"
#property indicator_type1   DRAW_ARROW
#property indicator_color1  clrDodgerBlue
#property indicator_width1  2

#property indicator_label2  "Bearish engulfing"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  clrTomato
#property indicator_width2  2

#property indicator_label3  "Inside bar"
#property indicator_type3   DRAW_ARROW
#property indicator_color3  clrGold
#property indicator_width3  1

//--- what the engulfing candle has to cover
enum ENUM_XP_ENGULF
  {
   XP_ENGULF_BODY  = 0,   // Body covers the previous body
   XP_ENGULF_RANGE = 1    // Body covers the previous full candle (high to low)
  };

//+------------------------------------------------------------------+
//| INPUTS                                                           |
//+------------------------------------------------------------------+
input string sep0               = "★ Inside Bar Engulfing Scanner";    // ══ XPro by Xander ══
input string sep1               = "══════ PATTERNS ══════";            // ─────────────────────
input bool   InpShowBullEngulf  = true;      // Bullish engulfing
input bool   InpShowBearEngulf  = true;      // Bearish engulfing
input bool   InpShowInside      = true;      // Inside bar
input ENUM_XP_ENGULF InpEngulfMode = XP_ENGULF_BODY;   // Engulfing rule
input double InpMinBodyATR      = 0.0;       // Minimum body of the engulfing candle (x ATR, 0 = off)
input bool   InpInsideEqual     = false;     // Inside bar may touch the mother bar high or low
input int    InpATRPeriod       = 14;        // ATR period (body filter and arrow distance)

input string sep2               = "══════ FILTERS ══════";             // ─────────────────────
input int    InpTrendEMA        = 0;         // Trend EMA period (0 = off). Bullish only above, bearish only below

input string sep3               = "══════ DISPLAY ══════";             // ─────────────────────
input color  InpBullColor       = clrDodgerBlue;   // Bullish engulfing arrow colour
input color  InpBearColor       = clrTomato;       // Bearish engulfing arrow colour
input color  InpInsideColor     = clrGold;         // Inside bar mark colour
input double InpArrowGap        = 0.3;       // Arrow distance from the candle (x ATR)
input bool   InpShowMotherBox   = true;      // Box on the mother bar range of each inside bar
input int    InpBoxExtend       = 5;         // Bars the box extends to the right
input int    InpMaxBoxes        = 5;         // Maximum boxes on the chart (newest first)
input color  InpBoxColor        = C'60,60,30';     // Box colour
input int    InpMaxBars         = 2000;      // Bars to scan (0 = all)

input string sep4               = "══════ ALERTS ══════";              // ─────────────────────
input bool   InpAlertBull       = false;     // Alert on a new bullish engulfing
input bool   InpAlertBear       = false;     // Alert on a new bearish engulfing
input bool   InpAlertInside     = false;     // Alert on a new inside bar
input bool   InpAlertPopup      = true;      // Popup alert
input bool   InpAlertPush       = false;     // Push notification to the phone
input bool   InpAlertSound      = false;     // Play a sound
input string InpAlertSoundFile  = "alert.wav";   // Sound file

input string sep5               = "══════ INDICATOR SETTINGS ══════";  // ─────────────────────
input string InpPrefix          = "XP_IBE_"; // Object prefix (change it to run two copies)

//+------------------------------------------------------------------+
//| GLOBALS                                                          |
//+------------------------------------------------------------------+
#define XP_NAME "Inside Bar Engulfing Scanner"

//--- pattern codes returned by XP_Pattern
#define XP_PAT_NONE     0
#define XP_PAT_BULL     1
#define XP_PAT_BEAR     2
#define XP_PAT_INSIDE   4

double   XP_bullBuf[];
double   XP_bearBuf[];
double   XP_insideBuf[];

int      XP_atrHandle   = INVALID_HANDLE;
int      XP_emaHandle   = INVALID_HANDLE;
datetime XP_lastBarTime = 0;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpATRPeriod<1 || InpTrendEMA<0 || InpBoxExtend<0 || InpMaxBoxes<0)
     {
      Print("[",XP_NAME,"] ATR period must be 1 or more, EMA period and box settings 0 or more.");
      return(INIT_PARAMETERS_INCORRECT);
     }

   SetIndexBuffer(0,XP_bullBuf,INDICATOR_DATA);
   SetIndexBuffer(1,XP_bearBuf,INDICATOR_DATA);
   SetIndexBuffer(2,XP_insideBuf,INDICATOR_DATA);
   ArraySetAsSeries(XP_bullBuf,false);
   ArraySetAsSeries(XP_bearBuf,false);
   ArraySetAsSeries(XP_insideBuf,false);

   PlotIndexSetInteger(0,PLOT_ARROW,233);
   PlotIndexSetInteger(1,PLOT_ARROW,234);
   PlotIndexSetInteger(2,PLOT_ARROW,159);
   PlotIndexSetInteger(0,PLOT_LINE_COLOR,InpBullColor);
   PlotIndexSetInteger(1,PLOT_LINE_COLOR,InpBearColor);
   PlotIndexSetInteger(2,PLOT_LINE_COLOR,InpInsideColor);
   for(int p=0;p<3;p++)
      PlotIndexSetDouble(p,PLOT_EMPTY_VALUE,EMPTY_VALUE);

   XP_atrHandle=iATR(_Symbol,_Period,InpATRPeriod);
   if(XP_atrHandle==INVALID_HANDLE)
     {
      Print("[",XP_NAME,"] Could not create the ATR handle, error ",GetLastError());
      return(INIT_FAILED);
     }
   if(InpTrendEMA>0)
     {
      XP_emaHandle=iMA(_Symbol,_Period,InpTrendEMA,0,MODE_EMA,PRICE_CLOSE);
      if(XP_emaHandle==INVALID_HANDLE)
        {
         Print("[",XP_NAME,"] Could not create the EMA handle, error ",GetLastError());
         return(INIT_FAILED);
        }
     }
   IndicatorSetString(INDICATOR_SHORTNAME,XP_NAME);
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0,InpPrefix);
   if(XP_atrHandle!=INVALID_HANDLE)
      IndicatorRelease(XP_atrHandle);
   if(XP_emaHandle!=INVALID_HANDLE)
      IndicatorRelease(XP_emaHandle);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Patterns are read once per new bar, on closed candles only       |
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
   if(rates_total<InpATRPeriod+3)
      return(0);

   ArraySetAsSeries(time,false);
   ArraySetAsSeries(open,false);
   ArraySetAsSeries(high,false);
   ArraySetAsSeries(low,false);
   ArraySetAsSeries(close,false);

//--- the forming candle never gets a mark
   XP_bullBuf[rates_total-1]=EMPTY_VALUE;
   XP_bearBuf[rates_total-1]=EMPTY_VALUE;
   XP_insideBuf[rates_total-1]=EMPTY_VALUE;

   if(prev_calculated>0 && time[rates_total-1]==XP_lastBarTime)
      return(rates_total);

   if(BarsCalculated(XP_atrHandle)<rates_total)
      return(prev_calculated);
   double atr[];
   ArraySetAsSeries(atr,false);
   if(CopyBuffer(XP_atrHandle,0,0,rates_total,atr)!=rates_total)
      return(prev_calculated);

   double ema[];
   ArraySetAsSeries(ema,false);
   if(XP_emaHandle!=INVALID_HANDLE)
     {
      if(BarsCalculated(XP_emaHandle)<rates_total)
         return(prev_calculated);
      if(CopyBuffer(XP_emaHandle,0,0,rates_total,ema)!=rates_total)
         return(prev_calculated);
     }

   bool firstPass=(prev_calculated==0 || XP_lastBarTime==0);
   XP_lastBarTime=time[rates_total-1];

   int lastClosed=rates_total-2;
   int first;
   if(firstPass)
     {
      ArrayInitialize(XP_bullBuf,EMPTY_VALUE);
      ArrayInitialize(XP_bearBuf,EMPTY_VALUE);
      ArrayInitialize(XP_insideBuf,EMPTY_VALUE);
      first=MathMax(1,InpATRPeriod);
      if(InpMaxBars>0 && lastClosed-InpMaxBars>first)
         first=lastClosed-InpMaxBars;
     }
   else
      first=MathMax(1,prev_calculated-2);

   for(int i=first;i<=lastClosed;i++)
     {
      XP_bullBuf[i]=EMPTY_VALUE;
      XP_bearBuf[i]=EMPTY_VALUE;
      XP_insideBuf[i]=EMPTY_VALUE;

      double emaValue=(XP_emaHandle!=INVALID_HANDLE) ? ema[i] : 0.0;
      int pat=XP_Pattern(i,open,high,low,close,atr[i],emaValue);
      double gap=atr[i]*InpArrowGap;

      if((pat&XP_PAT_BULL)!=0)
         XP_bullBuf[i]=low[i]-gap;
      if((pat&XP_PAT_BEAR)!=0)
         XP_bearBuf[i]=high[i]+gap;
      if((pat&XP_PAT_INSIDE)!=0)
         XP_insideBuf[i]=high[i]+gap;

      //--- alerts only for the candle that just closed
      if(!firstPass && i==lastClosed)
        {
         if((pat&XP_PAT_BULL)!=0 && InpAlertBull)
            XP_Alert("Bullish engulfing",close[i]);
         if((pat&XP_PAT_BEAR)!=0 && InpAlertBear)
            XP_Alert("Bearish engulfing",close[i]);
         if((pat&XP_PAT_INSIDE)!=0 && InpAlertInside)
            XP_Alert("Inside bar",close[i]);
        }
     }

   XP_DrawBoxes(lastClosed,time,high,low);
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Pattern of the closed candle i compared with candle i-1          |
//| Returns XP_PAT_BULL, XP_PAT_BEAR, XP_PAT_INSIDE or a sum of them |
//+------------------------------------------------------------------+
int XP_Pattern(const int i,const double &open[],const double &high[],
               const double &low[],const double &close[],
               const double atrValue,const double emaValue)
  {
   if(i<1)
      return(XP_PAT_NONE);
   int result=XP_PAT_NONE;

   double body     =MathAbs(close[i]-open[i]);
   double bodyTop  =MathMax(open[i],close[i]);
   double bodyBot  =MathMin(open[i],close[i]);
   double prevTop  =MathMax(open[i-1],close[i-1]);
   double prevBot  =MathMin(open[i-1],close[i-1]);
   double prevBody =prevTop-prevBot;

//--- what the body has to cover
   double needTop=prevTop,needBot=prevBot;
   if(InpEngulfMode==XP_ENGULF_RANGE)
     {
      needTop=high[i-1];
      needBot=low[i-1];
     }
   bool covers  =(bodyTop>=needTop && bodyBot<=needBot && body>prevBody);
   bool bodyOk  =(InpMinBodyATR<=0.0 || body>=atrValue*InpMinBodyATR);

//--- bullish engulfing: bearish candle, then a bullish candle that covers it
   if(InpShowBullEngulf && covers && bodyOk && close[i-1]<open[i-1] && close[i]>open[i])
     {
      if(XP_emaHandle==INVALID_HANDLE || close[i]>emaValue)
         result|=XP_PAT_BULL;
     }

//--- bearish engulfing: bullish candle, then a bearish candle that covers it
   if(InpShowBearEngulf && covers && bodyOk && close[i-1]>open[i-1] && close[i]<open[i])
     {
      if(XP_emaHandle==INVALID_HANDLE || close[i]<emaValue)
         result|=XP_PAT_BEAR;
     }

//--- inside bar: the whole candle stays inside the previous one
   if(InpShowInside)
     {
      bool inside=InpInsideEqual ? (high[i]<=high[i-1] && low[i]>=low[i-1])
                                 : (high[i]<high[i-1] && low[i]>low[i-1]);
      if(inside)
         result|=XP_PAT_INSIDE;
     }
   return(result);
  }

//+------------------------------------------------------------------+
//| Mother bar boxes for the newest inside bars                      |
//+------------------------------------------------------------------+
void XP_DrawBoxes(const int lastClosed,const datetime &time[],
                  const double &high[],const double &low[])
  {
   ObjectsDeleteAll(0,InpPrefix);
   if(!InpShowInside || !InpShowMotherBox || InpMaxBoxes==0)
     {
      ChartRedraw();
      return;
     }
   int drawn=0;
   int limit=(InpMaxBars>0) ? MathMax(1,lastClosed-InpMaxBars) : 1;
   for(int i=lastClosed;i>=limit && drawn<InpMaxBoxes;i--)
     {
      if(XP_insideBuf[i]==EMPTY_VALUE)
         continue;
      datetime t1=time[i-1];
      datetime t2=time[i]+PeriodSeconds(_Period)*InpBoxExtend;
      string id=InpPrefix+"BOX_"+IntegerToString((long)time[i-1]);
      if(ObjectCreate(0,id,OBJ_RECTANGLE,0,t1,high[i-1],t2,low[i-1]))
        {
         ObjectSetInteger(0,id,OBJPROP_COLOR,InpBoxColor);
         ObjectSetInteger(0,id,OBJPROP_FILL,true);
         ObjectSetInteger(0,id,OBJPROP_BACK,true);
         ObjectSetInteger(0,id,OBJPROP_SELECTABLE,false);
         ObjectSetInteger(0,id,OBJPROP_HIDDEN,true);
         ObjectSetString(0,id,OBJPROP_TOOLTIP,"Mother bar range "+DoubleToString(low[i-1],_Digits)+
                         " - "+DoubleToString(high[i-1],_Digits));
        }
      drawn++;
     }
   ChartRedraw();
  }

//+------------------------------------------------------------------+
void XP_Alert(const string what,const double price)
  {
   string msg=StringFormat("[%s] %s %s: %s, close %s",XP_NAME,_Symbol,
                           StringSubstr(EnumToString(_Period),7),what,
                           DoubleToString(price,_Digits));
   if(InpAlertPopup)
      Alert(msg);
   if(InpAlertPush)
      SendNotification(msg);
   if(InpAlertSound)
      PlaySound(InpAlertSoundFile);
  }
//+------------------------------------------------------------------+

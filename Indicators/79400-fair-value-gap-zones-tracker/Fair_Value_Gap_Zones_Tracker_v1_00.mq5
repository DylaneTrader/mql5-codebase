//+------------------------------------------------------------------+
//| Fair Value Gap Zones Tracker                     XPro by Xander  |
//| Version 1.0  |  2026-11-02  |  MetaTrader 5                      |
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
// v1.0 - 2026-11-02 - Initial release
//                     Three candle gaps on closed bars, ATR size filter
//                     The open part of each gap shrinks as price fills it
//                     Mitigation by touch, by midline or by full fill
//                     Alerts for a new gap and for the first touch
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Cristhian Gaibor (Xander)"
#property link        "https://www.mql5.com/en/users/09151993a"
#property version     "1.00"
#property description "XPro by Xander. Tested code, compiles clean, ready for demo and live accounts."
#property description "Fair value gaps on closed candles. The open part shrinks as price fills it, mitigated gaps are dimmed."
#property description "More tools on my profile. Updates first on my MQL5 channel: mql5.com/en/channels/xander"

#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//--- how a gap is considered mitigated
enum ENUM_XP_MITIGATION
  {
   XP_MIT_TOUCH = 0,   // Touch (price enters the gap)
   XP_MIT_MID   = 1,   // Midline (price reaches 50 percent)
   XP_MIT_FULL  = 2    // Full fill (price crosses the far edge)
  };

//+------------------------------------------------------------------+
//| INPUTS                                                           |
//+------------------------------------------------------------------+
input string sep0               = "★ Fair Value Gap Zones Tracker";  // ══ XPro by Xander ══
input string sep1               = "══════ STRATEGY ══════";          // ─────────────────────
input double InpMinGapATR       = 0.20;    // Minimum gap size (fraction of ATR, 0 = any size)
input int    InpATRPeriod       = 14;      // ATR period for the size filter
input ENUM_XP_MITIGATION InpMitigation = XP_MIT_MID; // Mitigation rule
input bool   InpShrinkOnFill    = true;    // Shrink the box to the part still unfilled
input int    InpMaxBars         = 1000;    // Bars to scan (0 = all)

input string sep2               = "══════ DISPLAY ══════";           // ─────────────────────
input bool   InpShowBullish     = true;    // Show bullish gaps
input bool   InpShowBearish     = true;    // Show bearish gaps
input bool   InpShowMitigated   = true;    // Keep mitigated gaps on the chart (dimmed)
input bool   InpShowMidline     = true;    // Draw the 50 percent line
input int    InpMaxActive       = 10;      // Maximum open gaps per side (0 = no limit)
input int    InpMaxMitigated    = 10;      // Maximum mitigated gaps kept on the chart
input color  InpBullColor       = C'22,120,96';   // Bullish gap colour
input color  InpBearColor       = C'150,45,45';   // Bearish gap colour
input color  InpMitigatedColor  = C'70,70,70';    // Mitigated gap colour
input color  InpMidlineColor    = clrSilver;      // Midline colour

input string sep3               = "══════ ALERTS ══════";            // ─────────────────────
input bool   InpAlertNew        = false;   // Alert when a new gap forms
input bool   InpAlertTouch      = false;   // Alert when price first touches an open gap
input bool   InpAlertPopup      = true;    // Popup alert
input bool   InpAlertPush       = false;   // Push notification to the phone
input bool   InpAlertSound      = false;   // Play a sound
input string InpAlertSoundFile  = "alert.wav"; // Sound file

input string sep4               = "══════ INDICATOR SETTINGS ══════"; // ─────────────────────
input string InpPrefix          = "XP_FVG_"; // Object prefix (change it to run two copies)

//+------------------------------------------------------------------+
//| GLOBALS                                                          |
//+------------------------------------------------------------------+
#define XP_NAME "Fair Value Gap Zones Tracker"

struct SXPGap
  {
   datetime          start;      // time of the middle (impulse) candle
   double            top;        // current top of the open part
   double            bottom;     // current bottom of the open part
   double            origTop;    // original top
   double            origBottom; // original bottom
   bool              bull;       // true = bullish gap
   bool              mitigated;  // mitigation rule met
   bool              touched;    // price has entered the gap at least once
   datetime          endTime;    // time of the mitigation bar (0 = still open)
  };

SXPGap   XP_gaps[];
int      XP_atrHandle   = INVALID_HANDLE;
datetime XP_lastBarTime = 0;

//+------------------------------------------------------------------+
//| Init                                                             |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpATRPeriod<1)
     {
      Print("[",XP_NAME,"] ATR period must be 1 or more.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   XP_atrHandle=iATR(_Symbol,_Period,InpATRPeriod);
   if(XP_atrHandle==INVALID_HANDLE)
     {
      Print("[",XP_NAME,"] Could not create the ATR handle, error ",GetLastError());
      return(INIT_FAILED);
     }
   IndicatorSetString(INDICATOR_SHORTNAME,XP_NAME);
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Deinit: remove only our objects                                  |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0,InpPrefix);
   if(XP_atrHandle!=INVALID_HANDLE)
      IndicatorRelease(XP_atrHandle);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Calculation: everything is rebuilt once per closed bar           |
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
   if(rates_total<InpATRPeriod+5)
      return(0);

   //--- arrays in natural order: index 0 is the oldest bar
   ArraySetAsSeries(time,false);
   ArraySetAsSeries(high,false);
   ArraySetAsSeries(low,false);
   ArraySetAsSeries(close,false);

   //--- only work when a new bar opens (closed bars never change)
   if(prev_calculated>0 && time[rates_total-1]==XP_lastBarTime)
      return(rates_total);

   double atr[];
   ArraySetAsSeries(atr,false);
   if(CopyBuffer(XP_atrHandle,0,0,rates_total,atr)!=rates_total)
      return(prev_calculated); // ATR not ready yet, try again on the next tick

   bool firstPass=(XP_lastBarTime==0);
   XP_lastBarTime=time[rates_total-1];

   int lastClosed=rates_total-2;
   int first=2;
   if(InpMaxBars>0 && lastClosed-InpMaxBars>first)
      first=lastClosed-InpMaxBars;
   first=MathMax(first,InpATRPeriod+2);   // start where ATR is already formed

   ArrayResize(XP_gaps,0);
   for(int j=first;j<=lastClosed;j++)
     {
      //--- 1) gaps already found are filled or mitigated by bar j
      XP_UpdateGaps(j,time,high,low,!firstPass && j==lastClosed);
      //--- 2) a new gap whose third candle is bar j
      XP_FindGap(j,time,high,low,atr,!firstPass && j==lastClosed);
     }

   XP_Draw(time[rates_total-1]);
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Three candles: j-2, j-1 (impulse) and j                          |
//+------------------------------------------------------------------+
void XP_FindGap(const int j,const datetime &time[],const double &high[],
                const double &low[],const double &atr[],const bool live)
  {
   double minSize=(InpMinGapATR>0.0 && atr[j]>0.0) ? InpMinGapATR*atr[j] : 0.0;

   //--- bullish: low of candle 3 above high of candle 1
   if(InpShowBullish && low[j]>high[j-2] && (low[j]-high[j-2])>=minSize)
     {
      XP_AddGap(time[j-1],low[j],high[j-2],true);
      if(live && InpAlertNew)
         XP_Alert("New bullish FVG",low[j]);
     }
   //--- bearish: high of candle 3 below low of candle 1
   if(InpShowBearish && high[j]<low[j-2] && (low[j-2]-high[j])>=minSize)
     {
      XP_AddGap(time[j-1],low[j-2],high[j],false);
      if(live && InpAlertNew)
         XP_Alert("New bearish FVG",high[j]);
     }
  }

//+------------------------------------------------------------------+
void XP_AddGap(const datetime t,const double top,const double bottom,const bool bull)
  {
   int n=ArraySize(XP_gaps);
   ArrayResize(XP_gaps,n+1);
   XP_gaps[n].start=t;
   XP_gaps[n].top=top;
   XP_gaps[n].bottom=bottom;
   XP_gaps[n].origTop=top;
   XP_gaps[n].origBottom=bottom;
   XP_gaps[n].bull=bull;
   XP_gaps[n].mitigated=false;
   XP_gaps[n].touched=false;
   XP_gaps[n].endTime=0;
  }

//+------------------------------------------------------------------+
//| Bar j fills part of the open gaps that came before it            |
//+------------------------------------------------------------------+
void XP_UpdateGaps(const int j,const datetime &time[],const double &high[],
                   const double &low[],const bool live)
  {
   int n=ArraySize(XP_gaps);
   for(int k=0;k<n;k++)
     {
      if(XP_gaps[k].mitigated)
         continue;
      //--- a gap is only tested by bars after its third candle
      if(time[j]<=XP_gaps[k].start || (j>0 && time[j-1]<=XP_gaps[k].start))
         continue;

      double mid=(XP_gaps[k].origTop+XP_gaps[k].origBottom)/2.0;
      if(XP_gaps[k].bull)
        {
         //--- bullish gap below price: filled from the top down
         if(low[j]<XP_gaps[k].top)
           {
            if(!XP_gaps[k].touched && live && InpAlertTouch)
               XP_Alert("Price entered a bullish FVG",XP_gaps[k].top);
            XP_gaps[k].touched=true;
            if(InpShrinkOnFill)
               XP_gaps[k].top=MathMax(low[j],XP_gaps[k].bottom);
           }
         bool done=(InpMitigation==XP_MIT_TOUCH && XP_gaps[k].touched) ||
                   (InpMitigation==XP_MIT_MID   && low[j]<=mid) ||
                   (InpMitigation==XP_MIT_FULL  && low[j]<=XP_gaps[k].origBottom);
         if(done)
           {
            XP_gaps[k].mitigated=true;
            XP_gaps[k].endTime=time[j];
           }
        }
      else
        {
         //--- bearish gap above price: filled from the bottom up
         if(high[j]>XP_gaps[k].bottom)
           {
            if(!XP_gaps[k].touched && live && InpAlertTouch)
               XP_Alert("Price entered a bearish FVG",XP_gaps[k].bottom);
            XP_gaps[k].touched=true;
            if(InpShrinkOnFill)
               XP_gaps[k].bottom=MathMin(high[j],XP_gaps[k].top);
           }
         bool done=(InpMitigation==XP_MIT_TOUCH && XP_gaps[k].touched) ||
                   (InpMitigation==XP_MIT_MID   && high[j]>=mid) ||
                   (InpMitigation==XP_MIT_FULL  && high[j]>=XP_gaps[k].origTop);
         if(done)
           {
            XP_gaps[k].mitigated=true;
            XP_gaps[k].endTime=time[j];
           }
        }
     }
  }

//+------------------------------------------------------------------+
//| Drawing: plain rectangles and lines, no canvas                   |
//+------------------------------------------------------------------+
void XP_Draw(const datetime nowTime)
  {
   ObjectsDeleteAll(0,InpPrefix);
   int n=ArraySize(XP_gaps);
   int openBull=0,openBear=0,shownMit=0;

   //--- newest first, so the limit keeps the most recent open gaps
   for(int k=n-1;k>=0;k--)
     {
      bool isOpen=!XP_gaps[k].mitigated;
      if(!isOpen)
        {
         if(!InpShowMitigated || shownMit>=InpMaxMitigated)
            continue;
         shownMit++;
        }
      if(isOpen && InpMaxActive>0)
        {
         if(XP_gaps[k].bull)
           {
            if(openBull>=InpMaxActive)
               continue;
            openBull++;
           }
         else
           {
            if(openBear>=InpMaxActive)
               continue;
            openBear++;
           }
        }

      datetime t2=isOpen ? nowTime+PeriodSeconds(_Period)*5 : XP_gaps[k].endTime;
      //--- a mitigated box keeps its original size, an open one shows what is left
      double top   =isOpen ? XP_gaps[k].top    : XP_gaps[k].origTop;
      double bottom=isOpen ? XP_gaps[k].bottom : XP_gaps[k].origBottom;
      color  clr   =isOpen ? (XP_gaps[k].bull ? InpBullColor : InpBearColor) : InpMitigatedColor;

      string id=InpPrefix+(XP_gaps[k].bull ? "B_" : "S_")+IntegerToString((long)XP_gaps[k].start);
      if(ObjectCreate(0,id,OBJ_RECTANGLE,0,XP_gaps[k].start,top,t2,bottom))
        {
         ObjectSetInteger(0,id,OBJPROP_COLOR,clr);
         ObjectSetInteger(0,id,OBJPROP_FILL,true);
         ObjectSetInteger(0,id,OBJPROP_BACK,true);
         ObjectSetInteger(0,id,OBJPROP_SELECTABLE,false);
         ObjectSetInteger(0,id,OBJPROP_HIDDEN,true);
         ObjectSetString(0,id,OBJPROP_TOOLTIP,(XP_gaps[k].bull ? "Bullish FVG" : "Bearish FVG")+
                         (isOpen ? (XP_gaps[k].touched ? " (partly filled)" : " (open)") : " (mitigated)"));
        }

      if(InpShowMidline && isOpen)
        {
         double mid=(XP_gaps[k].origTop+XP_gaps[k].origBottom)/2.0;
         string ml=id+"_M";
         if(ObjectCreate(0,ml,OBJ_TREND,0,XP_gaps[k].start,mid,t2,mid))
           {
            ObjectSetInteger(0,ml,OBJPROP_COLOR,InpMidlineColor);
            ObjectSetInteger(0,ml,OBJPROP_STYLE,STYLE_DOT);
            ObjectSetInteger(0,ml,OBJPROP_RAY_RIGHT,false);
            ObjectSetInteger(0,ml,OBJPROP_SELECTABLE,false);
            ObjectSetInteger(0,ml,OBJPROP_HIDDEN,true);
            ObjectSetInteger(0,ml,OBJPROP_BACK,true);
           }
        }
     }
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Alerts, only for the bar that has just closed                    |
//+------------------------------------------------------------------+
void XP_Alert(const string what,const double level)
  {
   string msg=StringFormat("[%s] %s %s: %s at %s",XP_NAME,_Symbol,
                           StringSubstr(EnumToString(_Period),7),what,
                           DoubleToString(level,_Digits));
   if(InpAlertPopup)
      Alert(msg);
   if(InpAlertPush)
      SendNotification(msg);
   if(InpAlertSound)
      PlaySound(InpAlertSoundFile);
  }
//+------------------------------------------------------------------+

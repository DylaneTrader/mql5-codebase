//+------------------------------------------------------------------+
//| Order Blocks Zones                               XPro by Xander  |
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
//                     Order block = last opposite candle before the leg
//                     that breaks a confirmed swing, on closed bars only
//                     Impulse filter by candle body against ATR
//                     Fresh, tested and broken states, alerts
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Cristhian Gaibor (Xander)"
#property link        "https://www.mql5.com/en/users/09151993a"
#property version     "1.00"
#property description "XPro by Xander. Tested code, compiles clean, ready for demo and live accounts."
#property description "The last opposite candle before a move that breaks structure becomes a zone. Closed bars only."
#property description "More tools on my profile. Updates first on my MQL5 channel: mql5.com/en/channels/xander"

#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//--- which part of the candle becomes the zone
enum ENUM_XP_OBZONE
  {
   XP_ZONE_WICK = 0,   // Full candle (high to low)
   XP_ZONE_BODY = 1    // Body only (open to close)
  };

//+------------------------------------------------------------------+
//| INPUTS                                                           |
//+------------------------------------------------------------------+
input string sep0               = "★ Order Blocks Zones";            // ══ XPro by Xander ══
input string sep1               = "══════ STRATEGY ══════";          // ─────────────────────
input int    InpSwingLength     = 5;       // Swing length: bars on each side of a swing high/low
input double InpImpulseATR      = 1.0;     // Impulse filter: largest body in the leg (x ATR, 0 = off)
input int    InpATRPeriod       = 14;      // ATR period
input ENUM_XP_OBZONE InpZoneType = XP_ZONE_WICK; // Zone drawn from the candle
input int    InpMaxBars         = 1500;    // Bars to scan (0 = all)

input string sep2               = "══════ DISPLAY ══════";           // ─────────────────────
input bool   InpShowBullish     = true;    // Show bullish order blocks
input bool   InpShowBearish     = true;    // Show bearish order blocks
input int    InpMaxZones        = 5;       // Maximum live zones per side (0 = no limit)
input bool   InpShowBroken      = false;   // Keep broken zones on the chart
input color  InpBullColor       = C'20,95,140';   // Bullish zone colour (fresh)
input color  InpBearColor       = C'140,60,20';   // Bearish zone colour (fresh)
input color  InpTestedColor     = C'90,90,110';   // Tested zone colour
input color  InpBrokenColor     = C'60,60,60';    // Broken zone colour

input string sep3               = "══════ ALERTS ══════";            // ─────────────────────
input bool   InpAlertNew        = false;   // Alert when a new order block forms
input bool   InpAlertTouch      = false;   // Alert when price first returns to a fresh zone
input bool   InpAlertPopup      = true;    // Popup alert
input bool   InpAlertPush       = false;   // Push notification to the phone
input bool   InpAlertSound      = false;   // Play a sound
input string InpAlertSoundFile  = "alert.wav"; // Sound file

input string sep4               = "══════ INDICATOR SETTINGS ══════"; // ─────────────────────
input string InpPrefix          = "XP_OB_"; // Object prefix (change it to run two copies)

//+------------------------------------------------------------------+
//| GLOBALS                                                          |
//+------------------------------------------------------------------+
#define XP_NAME "Order Blocks Zones"

struct SXPZone
  {
   datetime          start;      // time of the order block candle
   double            top;
   double            bottom;
   bool              bull;
   int               state;      // 0 fresh, 1 tested, 2 broken
   datetime          endTime;    // bar that broke it
  };

SXPZone  XP_zones[];
int      XP_atrHandle   = INVALID_HANDLE;
datetime XP_lastBarTime = 0;

//--- structure tracked while scanning
double   XP_shPrice; int XP_shBar; bool XP_shUsed;
double   XP_slPrice; int XP_slBar; bool XP_slUsed;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpSwingLength<1 || InpATRPeriod<1)
     {
      Print("[",XP_NAME,"] Swing length and ATR period must be 1 or more.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   XP_atrHandle=iATR(_Symbol,_Period,InpATRPeriod);
   if(XP_atrHandle==INVALID_HANDLE)
     {
      Print("[",XP_NAME,"] Could not create the ATR handle, error ",GetLastError());
      return(INIT_FAILED);
     }
   IndicatorSetString(INDICATOR_SHORTNAME,XP_NAME+" ("+IntegerToString(InpSwingLength)+")");
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0,InpPrefix);
   if(XP_atrHandle!=INVALID_HANDLE)
      IndicatorRelease(XP_atrHandle);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Rebuilt once per closed bar, closed bars never change            |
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
   int n=InpSwingLength;
   if(rates_total<2*n+InpATRPeriod+5)
      return(0);

   ArraySetAsSeries(time,false);
   ArraySetAsSeries(open,false);
   ArraySetAsSeries(high,false);
   ArraySetAsSeries(low,false);
   ArraySetAsSeries(close,false);

   if(prev_calculated>0 && time[rates_total-1]==XP_lastBarTime)
      return(rates_total);

   double atr[];
   ArraySetAsSeries(atr,false);
   if(CopyBuffer(XP_atrHandle,0,0,rates_total,atr)!=rates_total)
      return(prev_calculated);

   bool firstPass=(XP_lastBarTime==0);
   XP_lastBarTime=time[rates_total-1];

   int lastClosed=rates_total-2;
   int first=2*n;
   if(InpMaxBars>0 && lastClosed-InpMaxBars>first)
      first=lastClosed-InpMaxBars;
   first=MathMax(first,InpATRPeriod+2);   // start where ATR is already formed

   ArrayResize(XP_zones,0);
   XP_shPrice=0.0; XP_shBar=-1; XP_shUsed=true;
   XP_slPrice=0.0; XP_slBar=-1; XP_slUsed=true;

   for(int j=first;j<=lastClosed;j++)
     {
      bool live=(!firstPass && j==lastClosed);
      XP_UpdateZones(j,time,high,low,close,live);
      XP_ConfirmSwing(j-n,n,lastClosed,high,low);
      XP_CheckBreak(j,time,open,high,low,close,atr,live);
     }

   XP_Draw(time[rates_total-1]);
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Swing at bar s is confirmed when n bars closed after it          |
//+------------------------------------------------------------------+
void XP_ConfirmSwing(const int s,const int n,const int lastClosed,
                     const double &high[],const double &low[])
  {
   if(s-n<0 || s+n>lastClosed)
      return;
   bool isHigh=true,isLow=true;
   for(int k=1;k<=n && (isHigh || isLow);k++)
     {
      if(high[s]<=high[s-k] || high[s]<high[s+k]) isHigh=false;
      if(low[s] >=low[s-k]  || low[s] >low[s+k])  isLow=false;
     }
   if(isHigh)
     {
      XP_shPrice=high[s];
      XP_shBar=s;
      XP_shUsed=false;
     }
   if(isLow)
     {
      XP_slPrice=low[s];
      XP_slBar=s;
      XP_slUsed=false;
     }
  }

//+------------------------------------------------------------------+
//| A close beyond the last swing creates the order block            |
//+------------------------------------------------------------------+
void XP_CheckBreak(const int j,const datetime &time[],const double &open[],
                   const double &high[],const double &low[],const double &close[],
                   const double &atr[],const bool live)
  {
   //--- bullish break: close above the last swing high
   if(!XP_shUsed && XP_shBar>=0 && close[j]>XP_shPrice)
     {
      XP_shUsed=true;
      if(InpShowBullish)
        {
         //--- lowest point of the leg between the swing and the break
         int m=XP_shBar;
         for(int k=XP_shBar;k<=j;k++)
            if(low[k]<low[m]) m=k;
         //--- last bearish candle at or before that low
         int ob=-1;
         for(int k=m;k>=XP_shBar;k--)
            if(close[k]<open[k]) { ob=k; break; }
         if(ob>=0 && XP_ImpulseOk(ob+1,j,open,close,atr[j]))
           {
            XP_AddZone(time[ob],open,high,low,close,ob,true);
            if(live && InpAlertNew)
               XP_Alert("New bullish order block",high[ob]);
           }
        }
     }

   //--- bearish break: close below the last swing low
   if(!XP_slUsed && XP_slBar>=0 && close[j]<XP_slPrice)
     {
      XP_slUsed=true;
      if(InpShowBearish)
        {
         int m=XP_slBar;
         for(int k=XP_slBar;k<=j;k++)
            if(high[k]>high[m]) m=k;
         int ob=-1;
         for(int k=m;k>=XP_slBar;k--)
            if(close[k]>open[k]) { ob=k; break; }
         if(ob>=0 && XP_ImpulseOk(ob+1,j,open,close,atr[j]))
           {
            XP_AddZone(time[ob],open,high,low,close,ob,false);
            if(live && InpAlertNew)
               XP_Alert("New bearish order block",low[ob]);
           }
        }
     }
  }

//+------------------------------------------------------------------+
//| At least one candle of the leg must have a real body             |
//+------------------------------------------------------------------+
bool XP_ImpulseOk(const int from,const int to,const double &open[],
                  const double &close[],const double atrValue)
  {
   if(InpImpulseATR<=0.0 || atrValue<=0.0)
      return(true);
   double need=InpImpulseATR*atrValue;
   for(int k=from;k<=to;k++)
      if(MathAbs(close[k]-open[k])>=need)
         return(true);
   return(false);
  }

//+------------------------------------------------------------------+
void XP_AddZone(const datetime t,const double &open[],const double &high[],
                const double &low[],const double &close[],const int k,const bool bull)
  {
   int n=ArraySize(XP_zones);
   ArrayResize(XP_zones,n+1);
   XP_zones[n].start=t;
   if(InpZoneType==XP_ZONE_BODY)
     {
      XP_zones[n].top=MathMax(open[k],close[k]);
      XP_zones[n].bottom=MathMin(open[k],close[k]);
     }
   else
     {
      XP_zones[n].top=high[k];
      XP_zones[n].bottom=low[k];
     }
   XP_zones[n].bull=bull;
   XP_zones[n].state=0;
   XP_zones[n].endTime=0;
  }

//+------------------------------------------------------------------+
//| Bar j tests or breaks the zones found before it                  |
//+------------------------------------------------------------------+
void XP_UpdateZones(const int j,const datetime &time[],const double &high[],
                    const double &low[],const double &close[],const bool live)
  {
   int n=ArraySize(XP_zones);
   for(int k=0;k<n;k++)
     {
      if(XP_zones[k].state==2 || time[j]<=XP_zones[k].start)
         continue;
      if(XP_zones[k].bull)
        {
         if(close[j]<XP_zones[k].bottom)
           {
            XP_zones[k].state=2;
            XP_zones[k].endTime=time[j];
           }
         else if(XP_zones[k].state==0 && low[j]<=XP_zones[k].top && XP_IsAfterBreak(k,time[j]))
           {
            XP_zones[k].state=1;
            if(live && InpAlertTouch)
               XP_Alert("Price returned to a bullish order block",XP_zones[k].top);
           }
        }
      else
        {
         if(close[j]>XP_zones[k].top)
           {
            XP_zones[k].state=2;
            XP_zones[k].endTime=time[j];
           }
         else if(XP_zones[k].state==0 && high[j]>=XP_zones[k].bottom && XP_IsAfterBreak(k,time[j]))
           {
            XP_zones[k].state=1;
            if(live && InpAlertTouch)
               XP_Alert("Price returned to a bearish order block",XP_zones[k].bottom);
           }
        }
     }
  }

//+------------------------------------------------------------------+
//| Zones are added on the break bar, so every later bar is a return |
//+------------------------------------------------------------------+
bool XP_IsAfterBreak(const int k,const datetime barTime)
  {
   return(barTime>XP_zones[k].start);
  }

//+------------------------------------------------------------------+
//| Drawing: rectangles only, no canvas                              |
//+------------------------------------------------------------------+
void XP_Draw(const datetime nowTime)
  {
   ObjectsDeleteAll(0,InpPrefix);
   int n=ArraySize(XP_zones);
   int liveBull=0,liveBear=0;

   for(int k=n-1;k>=0;k--)
     {
      bool broken=(XP_zones[k].state==2);
      if(broken && !InpShowBroken)
         continue;
      if(!broken && InpMaxZones>0)
        {
         if(XP_zones[k].bull)
           {
            if(liveBull>=InpMaxZones) continue;
            liveBull++;
           }
         else
           {
            if(liveBear>=InpMaxZones) continue;
            liveBear++;
           }
        }

      color clr=XP_zones[k].bull ? InpBullColor : InpBearColor;
      if(XP_zones[k].state==1) clr=InpTestedColor;
      if(broken)               clr=InpBrokenColor;
      datetime t2=broken ? XP_zones[k].endTime : nowTime+PeriodSeconds(_Period)*5;

      string id=InpPrefix+(XP_zones[k].bull ? "B_" : "S_")+IntegerToString((long)XP_zones[k].start);
      if(ObjectCreate(0,id,OBJ_RECTANGLE,0,XP_zones[k].start,XP_zones[k].top,t2,XP_zones[k].bottom))
        {
         ObjectSetInteger(0,id,OBJPROP_COLOR,clr);
         ObjectSetInteger(0,id,OBJPROP_FILL,true);
         ObjectSetInteger(0,id,OBJPROP_BACK,true);
         ObjectSetInteger(0,id,OBJPROP_SELECTABLE,false);
         ObjectSetInteger(0,id,OBJPROP_HIDDEN,true);
         string st=(XP_zones[k].state==0 ? "fresh" : (XP_zones[k].state==1 ? "tested" : "broken"));
         ObjectSetString(0,id,OBJPROP_TOOLTIP,(XP_zones[k].bull ? "Bullish order block, " : "Bearish order block, ")+st);
        }
     }
   ChartRedraw();
  }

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

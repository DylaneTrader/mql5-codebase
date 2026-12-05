//+------------------------------------------------------------------+
//| Breaker Block Retest Zones                        XPro by Xander |
//| Version 1.0  |  2026-11-27  |  MetaTrader 5                      |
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
// v1.0 - 2026-11-27 - Initial release
//                     Order block found on closed bars, kept hidden
//                     A close through it turns it into a breaker block
//                     Waiting, retested and failed states, alerts
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Cristhian Gaibor (Xander)"
#property link        "https://www.mql5.com/en/users/09151993a"
#property version     "1.00"
#property description "XPro by Xander. Tested code, compiles clean, ready for demo and live accounts."
#property description "An order block that price closes through flips into a breaker block. Shows the flip and the first retest. Closed bars only."
#property description "More tools on my profile. Updates first on my MQL5 channel: mql5.com/en/channels/xander"

#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//--- which part of the candle becomes the zone
enum ENUM_XP_BBZONE
  {
   XP_ZONE_WICK = 0,   // Full candle (high to low)
   XP_ZONE_BODY = 1    // Body only (open to close)
  };

//+------------------------------------------------------------------+
//| INPUTS                                                           |
//+------------------------------------------------------------------+
input string sep0               = "★ Breaker Block Retest Zones";      // ══ XPro by Xander ══
input string sep1               = "══════ STRATEGY ══════";            // ─────────────────────
input int    InpSwingLength     = 5;         // Swing length: bars on each side of a swing high/low
input double InpImpulseATR      = 1.0;       // Impulse filter: largest body in the leg (x ATR, 0 = off)
input int    InpATRPeriod       = 14;        // ATR period
input ENUM_XP_BBZONE InpZoneType = XP_ZONE_WICK;   // Zone drawn from the candle
input int    InpMaxBlockAge     = 300;       // Bars an order block can wait to be broken (0 = no limit)
input int    InpMaxBars         = 1500;      // Bars to scan (0 = all)

input string sep2               = "══════ DISPLAY ══════";             // ─────────────────────
input bool   InpShowBullish     = true;      // Show bullish breakers (support, below price)
input bool   InpShowBearish     = true;      // Show bearish breakers (resistance, above price)
input int    InpMaxZones        = 3;         // Maximum live breakers per side (0 = no limit)
input bool   InpShowFailed      = false;     // Keep failed breakers on the chart
input bool   InpShowLabels      = true;      // Text label on the bar that made the breaker
input color  InpBullColor       = C'20,95,140';    // Bullish breaker colour (waiting for the retest)
input color  InpBearColor       = C'140,60,20';    // Bearish breaker colour (waiting for the retest)
input color  InpRetestColor     = C'90,90,110';    // Retested breaker colour
input color  InpFailedColor     = C'60,60,60';     // Failed breaker colour
input color  InpLabelColor      = clrSilver;       // Label colour

input string sep3               = "══════ ALERTS ══════";              // ─────────────────────
input bool   InpAlertNew        = false;     // Alert when a breaker block forms
input bool   InpAlertRetest     = false;     // Alert on the first retest of a breaker
input bool   InpAlertPopup      = true;      // Popup alert
input bool   InpAlertPush       = false;     // Push notification to the phone
input bool   InpAlertSound      = false;     // Play a sound
input string InpAlertSoundFile  = "alert.wav";   // Sound file

input string sep4               = "══════ INDICATOR SETTINGS ══════";  // ─────────────────────
input string InpPrefix          = "XP_BB_";  // Object prefix (change it to run two copies)

//+------------------------------------------------------------------+
//| GLOBALS                                                          |
//+------------------------------------------------------------------+
#define XP_NAME "Breaker Block Retest Zones"

//--- life of a zone
#define XP_ST_BLOCK    0    // hidden order block, not broken yet
#define XP_ST_WAITING  1    // breaker, price has not come back
#define XP_ST_RETESTED 2    // breaker, price came back to it
#define XP_ST_FAILED   3    // breaker, price closed back through it
#define XP_ST_EXPIRED  4    // order block that was never broken in time

struct SXPZone
  {
   datetime          start;      // time of the order block candle
   int               bar;        // index of that candle in this pass
   double            top;
   double            bottom;
   bool              bull;       // block: bullish order block. breaker: bullish breaker
   int               state;
   datetime          flipTime;   // bar that closed through the block
   datetime          endTime;    // bar that made the breaker fail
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
   first=MathMax(first,InpATRPeriod+2);    // start where ATR is already formed

   ArrayResize(XP_zones,0);
   XP_shPrice=0.0; XP_shBar=-1; XP_shUsed=true;
   XP_slPrice=0.0; XP_slBar=-1; XP_slUsed=true;

   for(int j=first;j<=lastClosed;j++)
     {
      bool live=(!firstPass && j==lastClosed);
      XP_UpdateZones(j,time,high,low,close,live);
      XP_ConfirmSwing(j-n,n,lastClosed,high,low);
      XP_CheckBreak(j,time,open,high,low,close,atr);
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
//| A close beyond the last swing creates the hidden order block     |
//+------------------------------------------------------------------+
void XP_CheckBreak(const int j,const datetime &time[],const double &open[],
                   const double &high[],const double &low[],const double &close[],
                   const double &atr[])
  {
//--- bullish break: close above the last swing high
   if(!XP_shUsed && XP_shBar>=0 && close[j]>XP_shPrice)
     {
      XP_shUsed=true;
      //--- lowest point of the leg between the swing and the break
      int m=XP_shBar;
      for(int k=XP_shBar;k<=j;k++)
         if(low[k]<low[m]) m=k;
      //--- last bearish candle at or before that low
      int ob=-1;
      for(int k=m;k>=XP_shBar;k--)
         if(close[k]<open[k]) { ob=k; break; }
      if(ob>=0 && XP_ImpulseOk(ob+1,j,open,close,atr[j]))
         XP_AddBlock(time[ob],open,high,low,close,ob,true);
     }

//--- bearish break: close below the last swing low
   if(!XP_slUsed && XP_slBar>=0 && close[j]<XP_slPrice)
     {
      XP_slUsed=true;
      int m=XP_slBar;
      for(int k=XP_slBar;k<=j;k++)
         if(high[k]>high[m]) m=k;
      int ob=-1;
      for(int k=m;k>=XP_slBar;k--)
         if(close[k]>open[k]) { ob=k; break; }
      if(ob>=0 && XP_ImpulseOk(ob+1,j,open,close,atr[j]))
         XP_AddBlock(time[ob],open,high,low,close,ob,false);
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
void XP_AddBlock(const datetime t,const double &open[],const double &high[],
                 const double &low[],const double &close[],const int k,const bool bull)
  {
   int n=ArraySize(XP_zones);
//--- the same candle is never stored twice
   for(int i=n-1;i>=0;i--)
      if(XP_zones[i].start==t)
         return;
   ArrayResize(XP_zones,n+1,64);
   XP_zones[n].start=t;
   XP_zones[n].bar=k;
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
   XP_zones[n].state=XP_ST_BLOCK;
   XP_zones[n].flipTime=0;
   XP_zones[n].endTime=0;
  }

//+------------------------------------------------------------------+
//| Bar j breaks order blocks and retests or fails the breakers      |
//+------------------------------------------------------------------+
void XP_UpdateZones(const int j,const datetime &time[],const double &high[],
                    const double &low[],const double &close[],const bool live)
  {
   int n=ArraySize(XP_zones);
   for(int k=0;k<n;k++)
     {
      int st=XP_zones[k].state;
      if(st==XP_ST_FAILED || st==XP_ST_EXPIRED || time[j]<=XP_zones[k].start)
         continue;

      //--- hidden order block: a close through it makes the breaker
      if(st==XP_ST_BLOCK)
        {
         if(InpMaxBlockAge>0 && j-XP_zones[k].bar>InpMaxBlockAge)
           {
            XP_zones[k].state=XP_ST_EXPIRED;
            continue;
           }
         if(XP_zones[k].bull && close[j]<XP_zones[k].bottom)
           {
            //--- bullish order block lost: now a bearish breaker above price
            XP_zones[k].bull=false;
            XP_zones[k].state=XP_ST_WAITING;
            XP_zones[k].flipTime=time[j];
            if(live && InpAlertNew && InpShowBearish)
               XP_Alert("New bearish breaker block",XP_zones[k].bottom);
           }
         else
            if(!XP_zones[k].bull && close[j]>XP_zones[k].top)
              {
               //--- bearish order block lost: now a bullish breaker below price
               XP_zones[k].bull=true;
               XP_zones[k].state=XP_ST_WAITING;
               XP_zones[k].flipTime=time[j];
               if(live && InpAlertNew && InpShowBullish)
                  XP_Alert("New bullish breaker block",XP_zones[k].top);
              }
         continue;
        }

      //--- breaker: only bars after the one that made it
      if(time[j]<=XP_zones[k].flipTime)
         continue;
      if(XP_zones[k].bull)
        {
         if(close[j]<XP_zones[k].bottom)
           {
            XP_zones[k].state=XP_ST_FAILED;
            XP_zones[k].endTime=time[j];
           }
         else
            if(st==XP_ST_WAITING && low[j]<=XP_zones[k].top)
              {
               XP_zones[k].state=XP_ST_RETESTED;
               if(live && InpAlertRetest && InpShowBullish)
                  XP_Alert("First retest of a bullish breaker block",XP_zones[k].top);
              }
        }
      else
        {
         if(close[j]>XP_zones[k].top)
           {
            XP_zones[k].state=XP_ST_FAILED;
            XP_zones[k].endTime=time[j];
           }
         else
            if(st==XP_ST_WAITING && high[j]>=XP_zones[k].bottom)
              {
               XP_zones[k].state=XP_ST_RETESTED;
               if(live && InpAlertRetest && InpShowBearish)
                  XP_Alert("First retest of a bearish breaker block",XP_zones[k].bottom);
              }
        }
     }
  }

//+------------------------------------------------------------------+
//| Drawing: rectangles and text only, no canvas                     |
//+------------------------------------------------------------------+
void XP_Draw(const datetime nowTime)
  {
   ObjectsDeleteAll(0,InpPrefix);
   int n=ArraySize(XP_zones);
   int liveBull=0,liveBear=0;

   for(int k=n-1;k>=0;k--)
     {
      int st=XP_zones[k].state;
      if(st==XP_ST_BLOCK || st==XP_ST_EXPIRED)
         continue;
      if(XP_zones[k].bull && !InpShowBullish)
         continue;
      if(!XP_zones[k].bull && !InpShowBearish)
         continue;
      bool failed=(st==XP_ST_FAILED);
      if(failed && !InpShowFailed)
         continue;
      if(!failed && InpMaxZones>0)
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
      if(st==XP_ST_RETESTED) clr=InpRetestColor;
      if(failed)             clr=InpFailedColor;
      datetime t2=failed ? XP_zones[k].endTime : nowTime+PeriodSeconds(_Period)*5;
      string stText=(st==XP_ST_WAITING ? "waiting for the retest" : (st==XP_ST_RETESTED ? "retested" : "failed"));
      string kind=(XP_zones[k].bull ? "Bullish breaker block, " : "Bearish breaker block, ");
      string key=(XP_zones[k].bull ? "B_" : "S_")+IntegerToString((long)XP_zones[k].start);

      string id=InpPrefix+key;
      if(ObjectCreate(0,id,OBJ_RECTANGLE,0,XP_zones[k].start,XP_zones[k].top,t2,XP_zones[k].bottom))
        {
         ObjectSetInteger(0,id,OBJPROP_COLOR,clr);
         ObjectSetInteger(0,id,OBJPROP_FILL,true);
         ObjectSetInteger(0,id,OBJPROP_BACK,true);
         ObjectSetInteger(0,id,OBJPROP_SELECTABLE,false);
         ObjectSetInteger(0,id,OBJPROP_HIDDEN,true);
         ObjectSetString(0,id,OBJPROP_TOOLTIP,kind+stText);
        }

      if(InpShowLabels)
        {
         string lb=InpPrefix+"T_"+key;
         double price=XP_zones[k].bull ? XP_zones[k].bottom : XP_zones[k].top;
         if(ObjectCreate(0,lb,OBJ_TEXT,0,XP_zones[k].flipTime,price))
           {
            ObjectSetString(0,lb,OBJPROP_TEXT,XP_zones[k].bull ? "BB+" : "BB-");
            ObjectSetString(0,lb,OBJPROP_FONT,"Arial");
            ObjectSetInteger(0,lb,OBJPROP_FONTSIZE,8);
            ObjectSetInteger(0,lb,OBJPROP_COLOR,InpLabelColor);
            ObjectSetInteger(0,lb,OBJPROP_ANCHOR,XP_zones[k].bull ? ANCHOR_LEFT_UPPER : ANCHOR_LEFT_LOWER);
            ObjectSetInteger(0,lb,OBJPROP_SELECTABLE,false);
            ObjectSetInteger(0,lb,OBJPROP_HIDDEN,true);
            ObjectSetString(0,lb,OBJPROP_TOOLTIP,kind+stText);
           }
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

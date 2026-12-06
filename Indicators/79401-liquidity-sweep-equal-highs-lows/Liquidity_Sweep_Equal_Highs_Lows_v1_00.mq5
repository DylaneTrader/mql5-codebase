//+------------------------------------------------------------------+
//| Liquidity Sweep Equal Highs Lows                 XPro by Xander  |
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
//                     Equal highs and equal lows from confirmed swings,
//                     tolerance measured against ATR
//                     Sweep = wick through the level and close back,
//                     Taken = close beyond the level
//                     Alerts for new levels and for sweeps
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Cristhian Gaibor (Xander)"
#property link        "https://www.mql5.com/en/users/09151993a"
#property version     "1.00"
#property description "XPro by Xander. Tested code, compiles clean, ready for demo and live accounts."
#property description "Equal highs and lows as liquidity lines, marked as swept when a wick runs them and the candle closes back."
#property description "More tools on my profile. Updates first on my MQL5 channel: mql5.com/en/channels/xander"

#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//+------------------------------------------------------------------+
//| INPUTS                                                           |
//+------------------------------------------------------------------+
input string sep0               = "★ Liquidity Sweep Equal Highs Lows"; // ══ XPro by Xander ══
input string sep1               = "══════ STRATEGY ══════";          // ─────────────────────
input int    InpSwingLength     = 3;       // Swing length: bars on each side of a swing high/low
input double InpToleranceATR    = 0.10;    // Equal when the two swings differ less than (x ATR)
input int    InpATRPeriod       = 14;      // ATR period
input int    InpMaxDistance     = 100;     // Maximum bars between the two swings
input int    InpMaxBars         = 1500;    // Bars to scan (0 = all)

input string sep2               = "══════ DISPLAY ══════";           // ─────────────────────
input bool   InpShowHighs       = true;    // Show equal highs (buy side liquidity)
input bool   InpShowLows        = true;    // Show equal lows (sell side liquidity)
input int    InpMaxLevels       = 6;       // Maximum active levels per side (0 = no limit)
input int    InpMaxSwept        = 6;       // Maximum swept levels kept per side
input bool   InpShowTaken       = false;   // Keep levels closed through (taken) on the chart
input color  InpHighColor       = C'230,120,40';  // Equal highs colour
input color  InpLowColor        = C'40,150,230';  // Equal lows colour
input color  InpSweptColor      = clrGold;        // Swept level colour
input color  InpTakenColor      = C'80,80,80';    // Taken level colour
input int    InpLineWidth       = 2;       // Line width
input int    InpFontSize        = 8;       // Label font size

input string sep3               = "══════ ALERTS ══════";            // ─────────────────────
input bool   InpAlertNew        = false;   // Alert when a new equal high/low forms
input bool   InpAlertSweep      = false;   // Alert when a level is swept
input bool   InpAlertPopup      = true;    // Popup alert
input bool   InpAlertPush       = false;   // Push notification to the phone
input bool   InpAlertSound      = false;   // Play a sound
input string InpAlertSoundFile  = "alert.wav"; // Sound file

input string sep4               = "══════ INDICATOR SETTINGS ══════"; // ─────────────────────
input string InpPrefix          = "XP_LIQ_"; // Object prefix (change it to run two copies)

//+------------------------------------------------------------------+
//| GLOBALS                                                          |
//+------------------------------------------------------------------+
#define XP_NAME     "Liquidity Sweep Equal Highs Lows"
#define XP_MAX_SW   60

struct SXPSwing
  {
   int               bar;
   double            price;
  };

struct SXPLevel
  {
   datetime          t1;         // time of the first swing of the level
   double            price;      // the level (highest high or lowest low of its swings)
   bool              isHigh;
   int               touches;    // number of swings that built it
   int               state;      // 0 active, 1 swept, 2 taken
   datetime          endTime;
   int               lastBar;    // bar of the last swing added
  };

SXPSwing XP_hi[];
SXPSwing XP_lo[];
SXPLevel XP_lv[];
int      XP_atrHandle   = INVALID_HANDLE;
datetime XP_lastBarTime = 0;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpSwingLength<1 || InpATRPeriod<1 || InpMaxDistance<2)
     {
      Print("[",XP_NAME,"] Check the inputs: swing length and ATR period 1 or more, distance 2 or more.");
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
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0,InpPrefix);
   if(XP_atrHandle!=INVALID_HANDLE)
      IndicatorRelease(XP_atrHandle);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Rebuilt once per closed bar                                      |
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

   ArrayResize(XP_hi,0);
   ArrayResize(XP_lo,0);
   ArrayResize(XP_lv,0);

   for(int j=first;j<=lastClosed;j++)
     {
      bool live=(!firstPass && j==lastClosed);
      XP_CheckSweeps(j,time,high,low,close,live);
      XP_ConfirmSwing(j-n,n,lastClosed,time,high,low,atr,live);
     }

   XP_Draw(time[rates_total-1]);
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Bar j sweeps or takes the active levels                          |
//+------------------------------------------------------------------+
void XP_CheckSweeps(const int j,const datetime &time[],const double &high[],
                    const double &low[],const double &close[],const bool live)
  {
   int n=ArraySize(XP_lv);
   for(int k=0;k<n;k++)
     {
      if(XP_lv[k].state!=0 || j<=XP_lv[k].lastBar+InpSwingLength)
         continue;
      if(XP_lv[k].isHigh && high[j]>XP_lv[k].price)
        {
         XP_lv[k].state=(close[j]<XP_lv[k].price) ? 1 : 2;
         XP_lv[k].endTime=time[j];
         if(live && InpAlertSweep && XP_lv[k].state==1)
            XP_Alert("Equal highs swept (buy side liquidity taken, close back below)",XP_lv[k].price);
        }
      else if(!XP_lv[k].isHigh && low[j]<XP_lv[k].price)
        {
         XP_lv[k].state=(close[j]>XP_lv[k].price) ? 1 : 2;
         XP_lv[k].endTime=time[j];
         if(live && InpAlertSweep && XP_lv[k].state==1)
            XP_Alert("Equal lows swept (sell side liquidity taken, close back above)",XP_lv[k].price);
        }
     }
  }

//+------------------------------------------------------------------+
//| Swing at bar s, confirmed now that n bars closed after it        |
//+------------------------------------------------------------------+
void XP_ConfirmSwing(const int s,const int n,const int lastClosed,const datetime &time[],
                     const double &high[],const double &low[],const double &atr[],const bool live)
  {
   if(s-n<0 || s+n>lastClosed)
      return;
   bool isHigh=true,isLow=true;
   for(int k=1;k<=n && (isHigh || isLow);k++)
     {
      if(high[s]<=high[s-k] || high[s]<high[s+k]) isHigh=false;
      if(low[s] >=low[s-k]  || low[s] >low[s+k])  isLow=false;
     }
   double a=atr[s];
   if(a<=0.0 || a==EMPTY_VALUE)
      return;   // ATR not formed yet on this bar
   double tol=InpToleranceATR*a;
   if(isHigh && InpShowHighs)
      XP_AddSwing(true,s,high[s],tol,time,high,low,live);
   if(isLow && InpShowLows)
      XP_AddSwing(false,s,low[s],tol,time,high,low,live);
  }

//+------------------------------------------------------------------+
//| A new swing joins an active level or pairs with an older swing   |
//+------------------------------------------------------------------+
void XP_AddSwing(const bool isHigh,const int s,const double price,const double tol,
                 const datetime &time[],const double &high[],const double &low[],const bool live)
  {
   //--- 1) joins an active level of the same side
   int n=ArraySize(XP_lv);
   for(int k=n-1;k>=0;k--)
     {
      if(XP_lv[k].state!=0 || XP_lv[k].isHigh!=isHigh)
         continue;
      if(MathAbs(price-XP_lv[k].price)<=tol)
        {
         XP_lv[k].touches++;
         XP_lv[k].lastBar=s;
         XP_lv[k].price=isHigh ? MathMax(XP_lv[k].price,price) : MathMin(XP_lv[k].price,price);
         XP_PushSwing(isHigh,s,price);
         return;
        }
     }

   //--- 2) pairs with the most recent older swing that is equal to it
   int cnt=isHigh ? ArraySize(XP_hi) : ArraySize(XP_lo);
   for(int i=cnt-1;i>=0;i--)
     {
      int    b=isHigh ? XP_hi[i].bar   : XP_lo[i].bar;
      double p=isHigh ? XP_hi[i].price : XP_lo[i].price;
      if(s-b>InpMaxDistance)
         break;
      if(s-b<2 || MathAbs(price-p)>tol)
         continue;
      double level=isHigh ? MathMax(price,p) : MathMin(price,p);
      //--- nothing between the two swings may have run the level already
      bool clean=true;
      for(int k=b+1;k<s && clean;k++)
        {
         if(isHigh  && high[k]>level) clean=false;
         if(!isHigh && low[k] <level) clean=false;
        }
      if(!clean)
         continue;

      int m=ArraySize(XP_lv);
      ArrayResize(XP_lv,m+1);
      XP_lv[m].t1=time[b];
      XP_lv[m].price=level;
      XP_lv[m].isHigh=isHigh;
      XP_lv[m].touches=2;
      XP_lv[m].state=0;
      XP_lv[m].endTime=0;
      XP_lv[m].lastBar=s;
      if(live && InpAlertNew)
         XP_Alert(isHigh ? "New equal highs" : "New equal lows",level);
      break;
     }
   XP_PushSwing(isHigh,s,price);
  }

//+------------------------------------------------------------------+
//| Keep a short history of swings per side                          |
//+------------------------------------------------------------------+
void XP_PushSwing(const bool isHigh,const int bar,const double price)
  {
   if(isHigh)
     {
      int c=ArraySize(XP_hi);
      if(c>=XP_MAX_SW)
        {
         ArrayRemove(XP_hi,0,1);
         c--;
        }
      ArrayResize(XP_hi,c+1);
      XP_hi[c].bar=bar;
      XP_hi[c].price=price;
     }
   else
     {
      int c=ArraySize(XP_lo);
      if(c>=XP_MAX_SW)
        {
         ArrayRemove(XP_lo,0,1);
         c--;
        }
      ArrayResize(XP_lo,c+1);
      XP_lo[c].bar=bar;
      XP_lo[c].price=price;
     }
  }

//+------------------------------------------------------------------+
//| Drawing: trend lines and labels, no canvas                       |
//+------------------------------------------------------------------+
void XP_Draw(const datetime nowTime)
  {
   ObjectsDeleteAll(0,InpPrefix);
   int n=ArraySize(XP_lv);
   int actH=0,actL=0,swH=0,swL=0;

   for(int k=n-1;k>=0;k--)
     {
      int st=XP_lv[k].state;
      bool hi=XP_lv[k].isHigh;
      if(st==2 && !InpShowTaken)
         continue;
      if(st==0 && InpMaxLevels>0)
        {
         if(hi) { if(actH>=InpMaxLevels) continue; actH++; }
         else   { if(actL>=InpMaxLevels) continue; actL++; }
        }
      if(st==1)
        {
         if(hi) { if(swH>=InpMaxSwept) continue; swH++; }
         else   { if(swL>=InpMaxSwept) continue; swL++; }
        }

      color clr=(st==0) ? (hi ? InpHighColor : InpLowColor) : (st==1 ? InpSweptColor : InpTakenColor);
      datetime t2=(st==0) ? nowTime+PeriodSeconds(_Period)*3 : XP_lv[k].endTime;
      string id=InpPrefix+(hi ? "H_" : "L_")+IntegerToString((long)XP_lv[k].t1);

      if(ObjectCreate(0,id,OBJ_TREND,0,XP_lv[k].t1,XP_lv[k].price,t2,XP_lv[k].price))
        {
         ObjectSetInteger(0,id,OBJPROP_COLOR,clr);
         ObjectSetInteger(0,id,OBJPROP_WIDTH,(st==2) ? 1 : InpLineWidth);
         ObjectSetInteger(0,id,OBJPROP_STYLE,(st==2) ? STYLE_DOT : STYLE_SOLID);
         ObjectSetInteger(0,id,OBJPROP_RAY_RIGHT,false);
         ObjectSetInteger(0,id,OBJPROP_SELECTABLE,false);
         ObjectSetInteger(0,id,OBJPROP_HIDDEN,true);
         ObjectSetInteger(0,id,OBJPROP_BACK,true);
        }

      string txt=(hi ? "EQH x" : "EQL x")+IntegerToString(XP_lv[k].touches);
      if(st==1) txt=(hi ? "BSL sweep" : "SSL sweep");
      if(st==2) txt=(hi ? "EQH taken" : "EQL taken");
      string lb=id+"_T";
      if(ObjectCreate(0,lb,OBJ_TEXT,0,t2,XP_lv[k].price))
        {
         ObjectSetString(0,lb,OBJPROP_TEXT,txt);
         ObjectSetString(0,lb,OBJPROP_FONT,"Arial");
         ObjectSetInteger(0,lb,OBJPROP_FONTSIZE,InpFontSize);
         ObjectSetInteger(0,lb,OBJPROP_COLOR,clr);
         ObjectSetInteger(0,lb,OBJPROP_ANCHOR,hi ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER);
         ObjectSetInteger(0,lb,OBJPROP_SELECTABLE,false);
         ObjectSetInteger(0,lb,OBJPROP_HIDDEN,true);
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

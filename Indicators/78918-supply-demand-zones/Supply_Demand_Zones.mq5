//+------------------------------------------------------------------+
//| Supply Demand Zones                              XPro by Xander  |
//| Version 1.0  |  2026-10-25  |  MetaTrader 5                      |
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
// Based on the idea of the Shved Supply and Demand indicator (MQL5
// Code Base, MT5 port by Behzad). Rewritten from scratch for MT5:
// dynamic arrays, one data pass per bar, no history mode, no canvas.
//+------------------------------------------------------------------+
// CHANGELOG
// v1.0 - 2026-10-25 - Initial release
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Cristhian Gaibor (Xander)"
#property link        "https://www.mql5.com/en/users/09151993a"
#property version     "1.00"
#property description "XPro by Xander. Tested code, compiles clean, ready for demo and live accounts."
#property description "Use it as it is or as the base for your own EA or indicator. 10+ years of experience behind it."
#property description "More tools on my profile. Updates first on my MQL5 channel: mql5.com/en/channels/xander"

#property indicator_chart_window
#property indicator_buffers 5
#property indicator_plots   5

#property indicator_label1  "Nearest Supply High"
#property indicator_type1   DRAW_NONE
#property indicator_label2  "Nearest Supply Low"
#property indicator_type2   DRAW_NONE
#property indicator_label3  "Nearest Demand High"
#property indicator_type3   DRAW_NONE
#property indicator_label4  "Nearest Demand Low"
#property indicator_type4   DRAW_NONE
#property indicator_label5  "Price In Zone (1 supply, -1 demand, 0 none)"
#property indicator_type5   DRAW_NONE

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input string sep0            = "★ Supply Demand Zones";              // ══ XPro by Xander ══
input string sep1            = "══════ ZONES ══════";                // ─────────────────────
input int    InpSwingLength  = 5;        // Swing length: bars on each side of the swing candle
input int    InpATRPeriod    = 14;       // ATR period for the zone height
input double InpZoneFactor   = 0.5;      // Zone height = ATR x this factor
input int    InpMaxBars      = 1000;     // Bars to analyze from the right
input int    InpMaxZones     = 6;        // Zones to keep per side (most recent)
input bool   InpMergeZones   = true;     // Merge overlapping zones of the same side
input bool   InpHideBroken   = true;     // Remove a zone once price closes through it

input string sep2            = "══════ DISPLAY ══════";              // ─────────────────────
input color  InpSupplyFresh  = C'90,30,30';    // Supply, untested
input color  InpSupplyTested = C'60,22,22';    // Supply, tested
input color  InpDemandFresh  = C'25,80,55';    // Demand, untested
input color  InpDemandTested = C'18,55,40';    // Demand, tested
input bool   InpFillZones    = true;     // Fill the rectangles
input int    InpExtendBars   = 20;       // Extend zones to the right (bars)
input bool   InpShowLabels   = true;     // Show zone labels
input int    InpFontSize     = 8;        // Label font size
input color  InpLabelColor   = clrSilver;      // Label color

input string sep3            = "══════ ALERTS ══════";               // ─────────────────────
input bool   InpAlertPopup   = false;    // Pop-up alert when price enters a zone
input bool   InpAlertPush    = false;    // Push notification when price enters a zone
input bool   InpAlertSound   = false;    // Sound when price enters a zone
input string InpAlertSoundFile = "alert.wav"; // Sound file

input string sep4            = "══════ INDICATOR SETTINGS ══════";   // ─────────────────────
input string InpPrefix       = "XP_SDZ_"; // Object prefix (change it to run two copies)

//+------------------------------------------------------------------+
//| Globals                                                          |
//+------------------------------------------------------------------+
#define XP_NAME    "Supply Demand Zones"
#define XP_SUPPLY  1
#define XP_DEMAND  -1

struct SXP_Zone
  {
   int    side;       // XP_SUPPLY or XP_DEMAND
   double hi;
   double lo;
   int    startBar;   // bar index of the swing candle
   int    touches;    // times price came back into the zone
   int    lastTouch;  // bar index of the last touch
   bool   broken;
  };

double   XP_SupHi[], XP_SupLo[], XP_DemHi[], XP_DemLo[], XP_InZone[];
SXP_Zone XP_zones[];
int      XP_atrHandle = INVALID_HANDLE;
datetime XP_lastBar   = 0;

//+------------------------------------------------------------------+
//| Init                                                             |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpSwingLength<1 || InpATRPeriod<1 || InpZoneFactor<=0.0)
     {
      Print("[", XP_NAME, "] Swing length, ATR period and zone factor must be above zero.");
      return(INIT_PARAMETERS_INCORRECT);
     }

   SetIndexBuffer(0,XP_SupHi,INDICATOR_DATA);
   SetIndexBuffer(1,XP_SupLo,INDICATOR_DATA);
   SetIndexBuffer(2,XP_DemHi,INDICATOR_DATA);
   SetIndexBuffer(3,XP_DemLo,INDICATOR_DATA);
   SetIndexBuffer(4,XP_InZone,INDICATOR_DATA);
   for(int p=0;p<5;p++) PlotIndexSetDouble(p,PLOT_EMPTY_VALUE,EMPTY_VALUE);

   XP_atrHandle=iATR(_Symbol,_Period,InpATRPeriod);
   if(XP_atrHandle==INVALID_HANDLE)
     {
      Print("[", XP_NAME, "] ATR handle could not be created.");
      return(INIT_FAILED);
     }

   IndicatorSetString(INDICATOR_SHORTNAME,XP_NAME+" ("+IntegerToString(InpSwingLength)+")");
   ArrayResize(XP_zones,0);
   XP_lastBar=0;
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Deinit: remove only our objects                                  |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   if(XP_atrHandle!=INVALID_HANDLE) IndicatorRelease(XP_atrHandle);
   ObjectsDeleteAll(0,InpPrefix);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Calculation: the zones are rebuilt once per bar, not per tick    |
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
   if(rates_total<2*n+InpATRPeriod+2) return(0);

   if(prev_calculated<=0)
     {
      ArrayInitialize(XP_SupHi,EMPTY_VALUE);
      ArrayInitialize(XP_SupLo,EMPTY_VALUE);
      ArrayInitialize(XP_DemHi,EMPTY_VALUE);
      ArrayInitialize(XP_DemLo,EMPTY_VALUE);
      ArrayInitialize(XP_InZone,EMPTY_VALUE);
      XP_lastBar=0;
     }

   bool newBar=(time[rates_total-1]!=XP_lastBar);
   if(newBar)
     {
      int start=n+InpATRPeriod;
      if(InpMaxBars>0 && rates_total-1-InpMaxBars>start) start=rates_total-1-InpMaxBars;
      int end=rates_total-2;                      // last closed bar

      double atr[];
      int need=rates_total-start;
      ArraySetAsSeries(atr,false);
      if(CopyBuffer(XP_atrHandle,0,0,need,atr)!=need) return(prev_calculated);  // wait for ATR

      XP_BuildZones(start,end,n,high,low,close,atr);
      XP_DrawZones(rates_total,time);
      if(prev_calculated>0) XP_CheckAlerts(end,high,low);
      XP_lastBar=time[rates_total-1];
     }

   XP_FillBuffers(rates_total,close);
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| One pass over the lookback: touches, breaks and new swings       |
//+------------------------------------------------------------------+
void XP_BuildZones(const int start,const int end,const int n,const double &high[],const double &low[],
                   const double &close[],const double &atr[])
  {
   ArrayResize(XP_zones,0);

   for(int i=start;i<=end;i++)
     {
      // 1. existing zones against bar i
      for(int z=0;z<ArraySize(XP_zones);z++)
        {
         if(XP_zones[z].broken || i<=XP_zones[z].startBar+n) continue;   // the swing itself is not a touch
         if(XP_zones[z].side==XP_SUPPLY)
           {
            if(close[i]>XP_zones[z].hi) { XP_zones[z].broken=true; continue; }
            if(high[i]>=XP_zones[z].lo && i-XP_zones[z].lastTouch>n)
              { XP_zones[z].touches++; XP_zones[z].lastTouch=i; }
           }
         else
           {
            if(close[i]<XP_zones[z].lo) { XP_zones[z].broken=true; continue; }
            if(low[i]<=XP_zones[z].hi && i-XP_zones[z].lastTouch>n)
              { XP_zones[z].touches++; XP_zones[z].lastTouch=i; }
           }
        }

      // 2. a swing confirmed at bar c = i - n creates a zone
      int c=i-n;
      if(c<start) continue;
      bool isHigh=true, isLow=true;
      for(int k=1;k<=n && (isHigh || isLow);k++)
        {
         if(high[c]<=high[c-k] || high[c]<=high[c+k]) isHigh=false;
         if(low[c]>=low[c-k]   || low[c]>=low[c+k])   isLow=false;
        }
      double height=atr[c-start]*InpZoneFactor;      // atr index = bar - start
      if(height<=0.0) continue;

      if(isHigh) XP_AddZone(XP_SUPPLY,high[c],high[c]-height,c);
      if(isLow)  XP_AddZone(XP_DEMAND,low[c]+height,low[c],c);
     }

   // 3. drop broken zones, keep the most recent ones per side
   if(InpHideBroken)
      for(int z=ArraySize(XP_zones)-1;z>=0;z--)
         if(XP_zones[z].broken) ArrayRemove(XP_zones,z,1);

   XP_TrimZones(XP_SUPPLY);
   XP_TrimZones(XP_DEMAND);
  }

//+------------------------------------------------------------------+
//| Add a zone, merging it with an overlapping one of the same side  |
//+------------------------------------------------------------------+
void XP_AddZone(const int side,const double hi,const double lo,const int bar)
  {
   if(InpMergeZones)
     {
      for(int z=0;z<ArraySize(XP_zones);z++)
        {
         if(XP_zones[z].side!=side || XP_zones[z].broken) continue;
         if(lo<=XP_zones[z].hi && hi>=XP_zones[z].lo)
           {
            XP_zones[z].hi=MathMax(XP_zones[z].hi,hi);
            XP_zones[z].lo=MathMin(XP_zones[z].lo,lo);
            XP_zones[z].startBar=bar;          // the newest swing re-anchors the zone
            XP_zones[z].lastTouch=bar;
            return;
           }
        }
     }
   int k=ArraySize(XP_zones);
   if(ArrayResize(XP_zones,k+1)!=k+1) return;
   XP_zones[k].side=side;
   XP_zones[k].hi=hi;
   XP_zones[k].lo=lo;
   XP_zones[k].startBar=bar;
   XP_zones[k].touches=0;
   XP_zones[k].lastTouch=bar;
   XP_zones[k].broken=false;
  }

//+------------------------------------------------------------------+
//| Keep only the InpMaxZones most recent zones of one side          |
//+------------------------------------------------------------------+
void XP_TrimZones(const int side)
  {
   if(InpMaxZones<=0) return;
   int count=0;
   for(int z=ArraySize(XP_zones)-1;z>=0;z--)
     {
      if(XP_zones[z].side!=side) continue;
      count++;
      if(count>InpMaxZones) ArrayRemove(XP_zones,z,1);
     }
  }

//+------------------------------------------------------------------+
//| Drawing: one rectangle and one label per zone. No canvas.        |
//+------------------------------------------------------------------+
void XP_DrawZones(const int rates_total,const datetime &time[])
  {
   ObjectsDeleteAll(0,InpPrefix);
   datetime t2=time[rates_total-1]+(datetime)(PeriodSeconds()*InpExtendBars);

   for(int z=0;z<ArraySize(XP_zones);z++)
     {
      bool   sup=(XP_zones[z].side==XP_SUPPLY);
      bool   tested=(XP_zones[z].touches>0);
      color  clr=sup ? (tested ? InpSupplyTested : InpSupplyFresh) : (tested ? InpDemandTested : InpDemandFresh);
      string id=InpPrefix+(sup ? "S_" : "D_")+IntegerToString((long)time[XP_zones[z].startBar]);

      ObjectCreate(0,id,OBJ_RECTANGLE,0,time[XP_zones[z].startBar],XP_zones[z].hi,t2,XP_zones[z].lo);
      ObjectSetInteger(0,id,OBJPROP_COLOR,clr);
      ObjectSetInteger(0,id,OBJPROP_FILL,InpFillZones);
      ObjectSetInteger(0,id,OBJPROP_BACK,true);
      ObjectSetInteger(0,id,OBJPROP_WIDTH,1);
      ObjectSetInteger(0,id,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,id,OBJPROP_HIDDEN,true);

      if(InpShowLabels)
        {
         string txt=(sup ? "Supply" : "Demand")+(tested ? " - tested "+IntegerToString(XP_zones[z].touches)+"x" : " - fresh");
         string lid=id+"_T";
         ObjectCreate(0,lid,OBJ_TEXT,0,t2,(sup ? XP_zones[z].lo : XP_zones[z].hi));
         ObjectSetString(0,lid,OBJPROP_TEXT,txt);
         ObjectSetString(0,lid,OBJPROP_FONT,"Arial");
         ObjectSetInteger(0,lid,OBJPROP_FONTSIZE,InpFontSize);
         ObjectSetInteger(0,lid,OBJPROP_COLOR,InpLabelColor);
         ObjectSetInteger(0,lid,OBJPROP_ANCHOR,(sup ? ANCHOR_RIGHT_UPPER : ANCHOR_RIGHT_LOWER));
         ObjectSetInteger(0,lid,OBJPROP_SELECTABLE,false);
         ObjectSetInteger(0,lid,OBJPROP_HIDDEN,true);
        }
     }
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Buffers: nearest zones around the current price, last bar only   |
//+------------------------------------------------------------------+
void XP_FillBuffers(const int rates_total,const double &close[])
  {
   int last=rates_total-1;
   double price=close[last];
   double sHi=EMPTY_VALUE,sLo=EMPTY_VALUE,dHi=EMPTY_VALUE,dLo=EMPTY_VALUE;
   double inZone=0.0;

   for(int z=0;z<ArraySize(XP_zones);z++)
     {
      if(XP_zones[z].side==XP_SUPPLY)
        {
         if(XP_zones[z].lo>=price && (sLo==EMPTY_VALUE || XP_zones[z].lo<sLo)) { sHi=XP_zones[z].hi; sLo=XP_zones[z].lo; }
         if(price>=XP_zones[z].lo && price<=XP_zones[z].hi) { inZone=1.0; sHi=XP_zones[z].hi; sLo=XP_zones[z].lo; }
        }
      else
        {
         if(XP_zones[z].hi<=price && (dHi==EMPTY_VALUE || XP_zones[z].hi>dHi)) { dHi=XP_zones[z].hi; dLo=XP_zones[z].lo; }
         if(price>=XP_zones[z].lo && price<=XP_zones[z].hi) { inZone=-1.0; dHi=XP_zones[z].hi; dLo=XP_zones[z].lo; }
        }
     }
   XP_SupHi[last]=sHi; XP_SupLo[last]=sLo;
   XP_DemHi[last]=dHi; XP_DemLo[last]=dLo;
   XP_InZone[last]=inZone;
  }

//+------------------------------------------------------------------+
//| Alert once when the bar that just closed entered a zone          |
//+------------------------------------------------------------------+
void XP_CheckAlerts(const int end,const double &high[],const double &low[])
  {
   if(!InpAlertPopup && !InpAlertPush && !InpAlertSound) return;
   if(end<1) return;

   for(int z=0;z<ArraySize(XP_zones);z++)
     {
      if(end<=XP_zones[z].startBar+InpSwingLength) continue;
      bool now,before;
      if(XP_zones[z].side==XP_SUPPLY)
        { now=(high[end]>=XP_zones[z].lo); before=(high[end-1]>=XP_zones[z].lo); }
      else
        { now=(low[end]<=XP_zones[z].hi);  before=(low[end-1]<=XP_zones[z].hi); }
      if(now && !before)
        {
         string msg=StringFormat("[%s] %s %s: price entered %s zone %s - %s",XP_NAME,_Symbol,EnumToString(_Period),
                                 (XP_zones[z].side==XP_SUPPLY ? "supply" : "demand"),
                                 DoubleToString(XP_zones[z].lo,_Digits),DoubleToString(XP_zones[z].hi,_Digits));
         if(InpAlertPopup) Alert(msg);
         if(InpAlertPush)  SendNotification(msg);
         if(InpAlertSound) PlaySound(InpAlertSoundFile);
        }
     }
  }
//+------------------------------------------------------------------+

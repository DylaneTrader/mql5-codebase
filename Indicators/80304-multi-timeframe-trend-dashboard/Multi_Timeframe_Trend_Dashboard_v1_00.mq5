//+------------------------------------------------------------------+
//| Multi Timeframe Trend Dashboard                   XPro by Xander |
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
//                     Trend of up to 6 timeframes in one simple panel
//                     Fast and slow EMA on the last closed bar
//                     Distance to the slow EMA in points, alignment alert
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Cristhian Gaibor (Xander)"
#property link        "https://www.mql5.com/en/users/09151993a"
#property version     "1.00"
#property description "XPro by Xander. Tested code, compiles clean, ready for demo and live accounts."
#property description "Trend of up to 6 timeframes in one panel: fast and slow EMA on the last closed bar of each one, with an alignment alert."
#property description "More tools on my profile. Updates first on my MQL5 channel: mql5.com/en/channels/xander"

#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//+------------------------------------------------------------------+
//| INPUTS                                                           |
//+------------------------------------------------------------------+
input string sep0               = "★ Multi Timeframe Trend Dashboard"; // ══ XPro by Xander ══
input string sep1               = "══════ TIMEFRAMES ══════";          // ─────────────────────
input ENUM_TIMEFRAMES InpTF1    = PERIOD_M5;     // Timeframe 1
input ENUM_TIMEFRAMES InpTF2    = PERIOD_M15;    // Timeframe 2
input ENUM_TIMEFRAMES InpTF3    = PERIOD_H1;     // Timeframe 3
input ENUM_TIMEFRAMES InpTF4    = PERIOD_H4;     // Timeframe 4
input ENUM_TIMEFRAMES InpTF5    = PERIOD_D1;     // Timeframe 5
input ENUM_TIMEFRAMES InpTF6    = PERIOD_W1;     // Timeframe 6
input int    InpRows            = 6;         // Timeframes shown (1 to 6, from the top of the list)

input string sep2               = "══════ TREND RULE ══════";          // ─────────────────────
input int    InpFastEMA         = 20;        // Fast EMA period
input int    InpSlowEMA         = 50;        // Slow EMA period
input ENUM_APPLIED_PRICE InpPrice = PRICE_CLOSE;   // Applied price
input double InpFlatPoints      = 0;         // Flat zone around the slow EMA (points, 0 = off)

input string sep3               = "══════ PANEL ══════";               // ─────────────────────
input int    InpX               = 15;        // Distance from the left edge (pixels)
input int    InpY               = 25;        // Distance from the top edge (pixels)
input int    InpFontSize        = 9;         // Font size
input color  InpBgColor         = C'25,25,30';     // Background colour
input color  InpTextColor       = clrSilver;       // Text colour
input color  InpUpColor         = clrDodgerBlue;   // Up colour
input color  InpDownColor       = clrTomato;       // Down colour
input color  InpFlatColor       = clrGray;         // Flat colour
input int    InpRefreshSec      = 5;         // Refresh every (seconds)

input string sep4               = "══════ ALERTS ══════";              // ─────────────────────
input bool   InpAlertAlign      = false;     // Alert when all shown timeframes point the same way
input bool   InpAlertPopup      = true;      // Popup alert
input bool   InpAlertPush       = false;     // Push notification to the phone
input bool   InpAlertSound      = false;     // Play a sound
input string InpAlertSoundFile  = "alert.wav";   // Sound file

input string sep5               = "══════ INDICATOR SETTINGS ══════";  // ─────────────────────
input string InpPrefix          = "XP_MTF_"; // Object prefix (change it to run two copies)

//+------------------------------------------------------------------+
//| GLOBALS                                                          |
//+------------------------------------------------------------------+
#define XP_NAME  "Multi Timeframe Trend Dashboard"
#define XP_MAXTF 6

//--- trend states
#define XP_TR_WAIT  -2   // data of that timeframe not loaded yet
#define XP_TR_DOWN  -1
#define XP_TR_FLAT   0
#define XP_TR_UP     1

ENUM_TIMEFRAMES XP_tf[XP_MAXTF];
int      XP_fast[XP_MAXTF];
int      XP_slow[XP_MAXTF];
int      XP_rows      = 6;
int      XP_lastAlign = 99;   // 99 = not read yet
int      XP_rowH      = 18;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpFastEMA<1 || InpSlowEMA<1 || InpFastEMA>=InpSlowEMA)
     {
      Print("[",XP_NAME,"] EMA periods must be 1 or more and the fast one shorter than the slow one.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   XP_rows=MathMax(1,MathMin(XP_MAXTF,InpRows));

   ENUM_TIMEFRAMES list[XP_MAXTF];
   list[0]=InpTF1; list[1]=InpTF2; list[2]=InpTF3;
   list[3]=InpTF4; list[4]=InpTF5; list[5]=InpTF6;

   for(int k=0;k<XP_MAXTF;k++)
     {
      XP_tf[k]=(list[k]==PERIOD_CURRENT) ? (ENUM_TIMEFRAMES)_Period : list[k];
      XP_fast[k]=INVALID_HANDLE;
      XP_slow[k]=INVALID_HANDLE;
      if(k>=XP_rows)
         continue;
      XP_fast[k]=iMA(_Symbol,XP_tf[k],InpFastEMA,0,MODE_EMA,InpPrice);
      XP_slow[k]=iMA(_Symbol,XP_tf[k],InpSlowEMA,0,MODE_EMA,InpPrice);
      if(XP_fast[k]==INVALID_HANDLE || XP_slow[k]==INVALID_HANDLE)
        {
         Print("[",XP_NAME,"] Could not create the EMA handles for ",XP_TfName(XP_tf[k]),", error ",GetLastError());
         return(INIT_FAILED);
        }
     }

   XP_rowH=(int)MathRound(InpFontSize*2.0);
   XP_CreatePanel();
   EventSetTimer(MathMax(1,InpRefreshSec));
   IndicatorSetString(INDICATOR_SHORTNAME,XP_NAME);
   XP_Update();
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0,InpPrefix);
   for(int k=0;k<XP_MAXTF;k++)
     {
      if(XP_fast[k]!=INVALID_HANDLE) IndicatorRelease(XP_fast[k]);
      if(XP_slow[k]!=INVALID_HANDLE) IndicatorRelease(XP_slow[k]);
     }
   ChartRedraw();
  }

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
   if(prev_calculated==0)
      XP_Update();
   return(rates_total);
  }

//+------------------------------------------------------------------+
void OnTimer()
  {
   XP_Update();
  }

//+------------------------------------------------------------------+
//| Trend of one timeframe on its last closed bar                    |
//| Up: close above the slow EMA and fast EMA above the slow EMA     |
//| Down: the opposite. Anything else is flat                        |
//+------------------------------------------------------------------+
int XP_Trend(const int k,double &distPoints)
  {
   distPoints=0.0;
   double f[],s[];
   if(CopyBuffer(XP_fast[k],0,1,1,f)!=1 || CopyBuffer(XP_slow[k],0,1,1,s)!=1)
      return(XP_TR_WAIT);
   double c=iClose(_Symbol,XP_tf[k],1);
   if(c<=0.0)
      return(XP_TR_WAIT);

   distPoints=(c-s[0])/_Point;
   double flat=InpFlatPoints*_Point;
   if(c>s[0]+flat && f[0]>s[0])
      return(XP_TR_UP);
   if(c<s[0]-flat && f[0]<s[0])
      return(XP_TR_DOWN);
   return(XP_TR_FLAT);
  }

//+------------------------------------------------------------------+
//| Reads every timeframe and refreshes the panel                    |
//+------------------------------------------------------------------+
void XP_Update()
  {
   int up=0,down=0,flat=0,wait=0;
   for(int k=0;k<XP_rows;k++)
     {
      double dist=0.0;
      int tr=XP_Trend(k,dist);
      string state;
      color  clr;
      switch(tr)
        {
         case XP_TR_UP:   state="UP";   clr=InpUpColor;   up++;   break;
         case XP_TR_DOWN: state="DOWN"; clr=InpDownColor; down++; break;
         case XP_TR_FLAT: state="FLAT"; clr=InpFlatColor; flat++; break;
         default:         state="...";  clr=InpFlatColor; wait++; break;
        }
      XP_SetText("S"+IntegerToString(k),state,clr);
      string d=(tr==XP_TR_WAIT) ? "" : StringFormat("%+.0f pts",dist);
      XP_SetText("D"+IntegerToString(k),d,InpTextColor);
     }

//--- summary line and alignment alert
   int align=0;
   string sum;
   color  sumClr=InpTextColor;
   if(wait>0)
     {
      sum="Loading data...";
      align=99;
     }
   else
      if(up==XP_rows)
        {
         sum="ALL UP ("+IntegerToString(up)+"/"+IntegerToString(XP_rows)+")";
         sumClr=InpUpColor;
         align=1;
        }
      else
         if(down==XP_rows)
           {
            sum="ALL DOWN ("+IntegerToString(down)+"/"+IntegerToString(XP_rows)+")";
            sumClr=InpDownColor;
            align=-1;
           }
         else
            sum=StringFormat("Mixed: %d up, %d down, %d flat",up,down,flat);
   XP_SetText("SUM",sum,sumClr);

   if(align!=99)
     {
      if(InpAlertAlign && XP_lastAlign!=99 && align!=0 && align!=XP_lastAlign)
         XP_Alert(align==1 ? "all timeframes up" : "all timeframes down");
      XP_lastAlign=align;
     }
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Panel: flat background and plain labels, no canvas               |
//+------------------------------------------------------------------+
void XP_CreatePanel()
  {
   ObjectsDeleteAll(0,InpPrefix);
   int width =InpFontSize*21;
   int height=XP_rowH*(XP_rows+3)+8;

   string bg=InpPrefix+"BG";
   if(ObjectCreate(0,bg,OBJ_RECTANGLE_LABEL,0,0,0))
     {
      ObjectSetInteger(0,bg,OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,bg,OBJPROP_XDISTANCE,InpX);
      ObjectSetInteger(0,bg,OBJPROP_YDISTANCE,InpY);
      ObjectSetInteger(0,bg,OBJPROP_XSIZE,width);
      ObjectSetInteger(0,bg,OBJPROP_YSIZE,height);
      ObjectSetInteger(0,bg,OBJPROP_BGCOLOR,InpBgColor);
      ObjectSetInteger(0,bg,OBJPROP_BORDER_TYPE,BORDER_FLAT);
      ObjectSetInteger(0,bg,OBJPROP_COLOR,InpBgColor);
      ObjectSetInteger(0,bg,OBJPROP_BACK,false);
      ObjectSetInteger(0,bg,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,bg,OBJPROP_HIDDEN,true);
     }

   int x0=InpX+8;
   int y=InpY+6;
   XP_Label("TITLE",x0,y,"MTF Trend  EMA "+IntegerToString(InpFastEMA)+"/"+IntegerToString(InpSlowEMA),InpTextColor);
   y+=XP_rowH+4;
   for(int k=0;k<XP_rows;k++)
     {
      XP_Label("T"+IntegerToString(k),x0,y,XP_TfName(XP_tf[k]),InpTextColor);
      XP_Label("S"+IntegerToString(k),x0+InpFontSize*6,y,"...",InpFlatColor);
      XP_Label("D"+IntegerToString(k),x0+InpFontSize*12,y,"",InpTextColor);
      y+=XP_rowH;
     }
   y+=4;
   XP_Label("SUM",x0,y,"Loading data...",InpTextColor);
  }

//+------------------------------------------------------------------+
void XP_Label(const string key,const int x,const int y,const string text,const color clr)
  {
   string id=InpPrefix+key;
   if(ObjectFind(0,id)<0)
      ObjectCreate(0,id,OBJ_LABEL,0,0,0);
   ObjectSetInteger(0,id,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,id,OBJPROP_ANCHOR,ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0,id,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,id,OBJPROP_YDISTANCE,y);
   ObjectSetString(0,id,OBJPROP_FONT,"Arial");
   ObjectSetInteger(0,id,OBJPROP_FONTSIZE,InpFontSize);
   ObjectSetString(0,id,OBJPROP_TEXT,text);
   ObjectSetInteger(0,id,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,id,OBJPROP_BACK,false);
   ObjectSetInteger(0,id,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,id,OBJPROP_HIDDEN,true);
  }

//+------------------------------------------------------------------+
void XP_SetText(const string key,const string text,const color clr)
  {
   string id=InpPrefix+key;
   if(ObjectFind(0,id)<0)
      return;
   ObjectSetString(0,id,OBJPROP_TEXT,text);
   ObjectSetInteger(0,id,OBJPROP_COLOR,clr);
  }

//+------------------------------------------------------------------+
string XP_TfName(const ENUM_TIMEFRAMES tf)
  {
   return(StringSubstr(EnumToString(tf),7));
  }

//+------------------------------------------------------------------+
void XP_Alert(const string what)
  {
   string msg=StringFormat("[%s] %s: %s (EMA %d/%d)",XP_NAME,_Symbol,what,InpFastEMA,InpSlowEMA);
   if(InpAlertPopup)
      Alert(msg);
   if(InpAlertPush)
      SendNotification(msg);
   if(InpAlertSound)
      PlaySound(InpAlertSoundFile);
  }
//+------------------------------------------------------------------+

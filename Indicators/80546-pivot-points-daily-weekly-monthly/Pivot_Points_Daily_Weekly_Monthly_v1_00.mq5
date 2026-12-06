//+------------------------------------------------------------------+
//| Pivot Points Daily Weekly Monthly                 XPro by Xander |
//| Version 1.0  |  2026-12-05  |  MetaTrader 5                      |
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
// v1.0 - 2026-12-05 - Initial release
//                     Classic or Fibonacci pivots from the previous
//                     day, week or month, drawn for each period
//                     Alert when a candle closes across a level
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Cristhian Gaibor (Xander)"
#property link        "https://www.mql5.com/en/users/09151993a"
#property version     "1.00"
#property description "XPro by Xander. Tested code, compiles clean, ready for demo and live accounts."
#property description "Classic or Fibonacci pivot points (P, R1 to R3, S1 to S3) from the previous day, week or month, one set per period."
#property description "More tools on my profile. Updates first on my MQL5 channel: mql5.com/en/channels/xander"

#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//--- period that gives the high, low and close
enum ENUM_XP_PIVOT_TF
  {
   XP_PIV_DAY   = 0,   // Daily (previous day)
   XP_PIV_WEEK  = 1,   // Weekly (previous week)
   XP_PIV_MONTH = 2    // Monthly (previous month)
  };

//--- formula
enum ENUM_XP_PIVOT_TYPE
  {
   XP_PIV_CLASSIC   = 0,   // Classic
   XP_PIV_FIBONACCI = 1    // Fibonacci
  };

//+------------------------------------------------------------------+
//| INPUTS                                                           |
//+------------------------------------------------------------------+
input string sep0               = "★ Pivot Points Daily Weekly Monthly"; // ══ XPro by Xander ══
input string sep1               = "══════ PIVOTS ══════";              // ─────────────────────
input ENUM_XP_PIVOT_TF   InpPivotTF   = XP_PIV_DAY;       // Pivot period
input ENUM_XP_PIVOT_TYPE InpPivotType = XP_PIV_CLASSIC;   // Formula
input int    InpPeriods         = 5;         // Periods to draw (current one included)
input bool   InpShowLevel3      = true;      // Draw R3 and S3

input string sep2               = "══════ DISPLAY ══════";             // ─────────────────────
input color  InpPivotColor      = C'150,150,160';  // Pivot (P) colour
input color  InpResColor        = C'160,70,50';    // Resistance colour
input color  InpSupColor        = C'40,110,160';   // Support colour
input ENUM_LINE_STYLE InpStyle  = STYLE_SOLID;     // Line style
input bool   InpShowLabels      = true;      // Level name and price at the start of each line
input color  InpTextColor       = clrSilver;       // Text colour

input string sep3               = "══════ ALERTS ══════";              // ─────────────────────
input bool   InpAlertCross      = false;     // Alert when a candle closes across a level
input bool   InpAlertPopup      = true;      // Popup alert
input bool   InpAlertPush       = false;     // Push notification to the phone
input bool   InpAlertSound      = false;     // Play a sound
input string InpAlertSoundFile  = "alert.wav";   // Sound file

input string sep4               = "══════ INDICATOR SETTINGS ══════";  // ─────────────────────
input string InpPrefix          = "XP_PIV_"; // Object prefix (change it to run two copies)

//+------------------------------------------------------------------+
//| GLOBALS                                                          |
//+------------------------------------------------------------------+
#define XP_NAME "Pivot Points Daily Weekly Monthly"

//--- levels in this order: P, R1, R2, R3, S1, S2, S3
string   XP_names[7]={"P","R1","R2","R3","S1","S2","S3"};
double   XP_now[7];               // levels of the current period
bool     XP_nowOk       = false;
datetime XP_lastBarTime = 0;
ENUM_TIMEFRAMES XP_tf   = PERIOD_D1;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpPeriods<1)
     {
      Print("[",XP_NAME,"] Periods to draw must be 1 or more.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   XP_tf=(InpPivotTF==XP_PIV_WEEK) ? PERIOD_W1 : (InpPivotTF==XP_PIV_MONTH ? PERIOD_MN1 : PERIOD_D1);
   if(PeriodSeconds(_Period)>=PeriodSeconds(XP_tf))
      Print("[",XP_NAME,"] Use a chart timeframe lower than the pivot period to see the lines.");
   IndicatorSetString(INDICATOR_SHORTNAME,XP_NAME);
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0,InpPrefix);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Redrawn once per new bar of the chart                            |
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
   if(rates_total<3)
      return(0);
   ArraySetAsSeries(time,false);
   ArraySetAsSeries(close,false);

   if(prev_calculated>0 && time[rates_total-1]==XP_lastBarTime)
      return(rates_total);
   bool firstPass=(XP_lastBarTime==0);
   XP_lastBarTime=time[rates_total-1];

   ObjectsDeleteAll(0,InpPrefix);
   XP_nowOk=false;
   datetime lastEnd=time[rates_total-1]+PeriodSeconds(_Period)*5;

//--- k=0 is the current period, its levels come from period k+1
   for(int k=0;k<InpPeriods;k++)
     {
      double lv[7];
      if(!XP_Calc(k+1,lv))
         continue;
      datetime t1=iTime(_Symbol,XP_tf,k);
      if(t1==0)
         continue;
      datetime t2=(k==0) ? lastEnd : iTime(_Symbol,XP_tf,k-1);
      XP_DrawSet(k,lv,t1,t2);
      if(k==0)
        {
         ArrayCopy(XP_now,lv);
         XP_nowOk=true;
        }
     }

//--- the candle that just closed against the one before it
   if(!firstPass && InpAlertCross && XP_nowOk)
      XP_CheckCross(close[rates_total-3],close[rates_total-2]);

   ChartRedraw();
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Levels from the high, low and close of the pivot bar at shift s  |
//+------------------------------------------------------------------+
bool XP_Calc(const int s,double &lv[])
  {
   double h=iHigh(_Symbol,XP_tf,s);
   double l=iLow(_Symbol,XP_tf,s);
   double c=iClose(_Symbol,XP_tf,s);
   if(h<=0.0 || l<=0.0 || c<=0.0)
      return(false);

   double p=(h+l+c)/3.0;
   double r=h-l;
   lv[0]=p;
   if(InpPivotType==XP_PIV_FIBONACCI)
     {
      lv[1]=p+0.382*r; lv[2]=p+0.618*r; lv[3]=p+1.000*r;
      lv[4]=p-0.382*r; lv[5]=p-0.618*r; lv[6]=p-1.000*r;
     }
   else
     {
      lv[1]=2.0*p-l;   lv[2]=p+r;       lv[3]=h+2.0*(p-l);
      lv[4]=2.0*p-h;   lv[5]=p-r;       lv[6]=l-2.0*(h-p);
     }
   return(true);
  }

//+------------------------------------------------------------------+
//| One set of lines for the period that starts at t1                |
//+------------------------------------------------------------------+
void XP_DrawSet(const int k,const double &lv[],const datetime t1,const datetime t2)
  {
   for(int j=0;j<7;j++)
     {
      if(!InpShowLevel3 && (j==3 || j==6))
         continue;
      color clr=(j==0) ? InpPivotColor : (j<=3 ? InpResColor : InpSupColor);
      double price=NormalizeDouble(lv[j],_Digits);
      string id=InpPrefix+IntegerToString(k)+"_"+XP_names[j];
      if(ObjectCreate(0,id,OBJ_TREND,0,t1,price,t2,price))
        {
         ObjectSetInteger(0,id,OBJPROP_COLOR,clr);
         ObjectSetInteger(0,id,OBJPROP_STYLE,InpStyle);
         ObjectSetInteger(0,id,OBJPROP_WIDTH,(j==0) ? 2 : 1);
         ObjectSetInteger(0,id,OBJPROP_RAY_RIGHT,false);
         ObjectSetInteger(0,id,OBJPROP_BACK,true);
         ObjectSetInteger(0,id,OBJPROP_SELECTABLE,false);
         ObjectSetInteger(0,id,OBJPROP_HIDDEN,true);
         ObjectSetString(0,id,OBJPROP_TOOLTIP,XP_names[j]+" "+DoubleToString(price,_Digits));
        }
      if(InpShowLabels)
        {
         string lb=id+"_T";
         if(ObjectCreate(0,lb,OBJ_TEXT,0,t1,price))
           {
            ObjectSetString(0,lb,OBJPROP_TEXT,XP_names[j]+" "+DoubleToString(price,_Digits));
            ObjectSetString(0,lb,OBJPROP_FONT,"Arial");
            ObjectSetInteger(0,lb,OBJPROP_FONTSIZE,7);
            ObjectSetInteger(0,lb,OBJPROP_COLOR,InpTextColor);
            ObjectSetInteger(0,lb,OBJPROP_ANCHOR,ANCHOR_LEFT_LOWER);
            ObjectSetInteger(0,lb,OBJPROP_SELECTABLE,false);
            ObjectSetInteger(0,lb,OBJPROP_HIDDEN,true);
           }
        }
     }
  }

//+------------------------------------------------------------------+
//| Alert for every level of the current period between two closes   |
//+------------------------------------------------------------------+
void XP_CheckCross(const double prevClose,const double lastClose)
  {
   for(int j=0;j<7;j++)
     {
      if(!InpShowLevel3 && (j==3 || j==6))
         continue;
      double lv=XP_now[j];
      if(prevClose<lv && lastClose>lv)
         XP_Alert("closed above "+XP_names[j]+" "+DoubleToString(lv,_Digits));
      if(prevClose>lv && lastClose<lv)
         XP_Alert("closed below "+XP_names[j]+" "+DoubleToString(lv,_Digits));
     }
  }

//+------------------------------------------------------------------+
void XP_Alert(const string what)
  {
   string msg=StringFormat("[%s] %s %s: %s",XP_NAME,_Symbol,
                           StringSubstr(EnumToString(_Period),7),what);
   if(InpAlertPopup)
      Alert(msg);
   if(InpAlertPush)
      SendNotification(msg);
   if(InpAlertSound)
      PlaySound(InpAlertSoundFile);
  }
//+------------------------------------------------------------------+

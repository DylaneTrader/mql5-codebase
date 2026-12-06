//+------------------------------------------------------------------+
//| Auto Fibonacci Retracement                       XPro by Xander  |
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
#property indicator_buffers 3
#property indicator_plots   3

#property indicator_label1  "Swing High"
#property indicator_type1   DRAW_NONE
#property indicator_label2  "Swing Low"
#property indicator_type2   DRAW_NONE
#property indicator_label3  "Direction (1 up, -1 down)"
#property indicator_type3   DRAW_NONE

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input string sep0            = "★ Auto Fibonacci Retracement";       // ══ XPro by Xander ══
input string sep1            = "══════ SWINGS ══════";               // ─────────────────────
input int    InpSwingLength  = 10;       // Swing length: bars on each side of the swing candle
input int    InpMaxBars      = 600;      // Bars to analyze from the right
input bool   InpUseLastLeg   = true;     // Use the last completed leg (off = highest high to lowest low)

input string sep2            = "══════ LEVELS ══════";               // ─────────────────────
input bool   InpShow236      = true;     // Show 23.6
input bool   InpShow382      = true;     // Show 38.2
input bool   InpShow500      = true;     // Show 50.0
input bool   InpShow618      = true;     // Show 61.8
input bool   InpShow786      = true;     // Show 78.6
input bool   InpShowExt1272  = false;    // Show the 127.2 extension
input bool   InpShowExt1618  = false;    // Show the 161.8 extension

input string sep3            = "══════ DISPLAY ══════";              // ─────────────────────
input color  InpUpColor      = clrMediumSeaGreen;  // Colour when the leg goes up
input color  InpDownColor    = clrIndianRed;       // Colour when the leg goes down
input color  InpGoldenColor  = clrGoldenrod;       // Colour of the 61.8 level
input int    InpLineWidth    = 1;        // Line width
input ENUM_LINE_STYLE InpLineStyle = STYLE_DOT; // Line style
input int    InpExtendBars   = 20;       // Extend the levels to the right (bars)
input bool   InpShowPrices   = true;     // Show the price of each level
input string InpFont         = "Arial";  // Font
input int    InpFontSize     = 8;        // Font size

input string sep4            = "══════ ALERTS ══════";               // ─────────────────────
input bool   InpAlertOn618   = false;    // Alert when price touches the 61.8 level
input bool   InpAlertPopup   = false;    // Pop-up alert
input bool   InpAlertSound   = false;    // Sound alert
input string InpAlertSoundFile = "alert.wav"; // Sound file

input string sep5            = "══════ INDICATOR SETTINGS ══════";   // ─────────────────────
input string InpPrefix       = "XP_FIB_"; // Object prefix (change it to run two copies)

//+------------------------------------------------------------------+
//| Globals                                                          |
//+------------------------------------------------------------------+
#define XP_NAME "Auto Fibonacci Retracement"

double   XP_High[], XP_Low[], XP_Dir[];
datetime XP_lastBar    = 0;
double   XP_level618   = 0.0;
datetime XP_alertedBar = 0;

//+------------------------------------------------------------------+
//| Init                                                             |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpSwingLength<1)
     {
      Print("[", XP_NAME, "] Swing length must be 1 or more.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   SetIndexBuffer(0,XP_High,INDICATOR_DATA);
   SetIndexBuffer(1,XP_Low,INDICATOR_DATA);
   SetIndexBuffer(2,XP_Dir,INDICATOR_DATA);
   for(int p=0;p<3;p++) PlotIndexSetDouble(p,PLOT_EMPTY_VALUE,EMPTY_VALUE);

   IndicatorSetString(INDICATOR_SHORTNAME,XP_NAME+" ("+IntegerToString(InpSwingLength)+")");
   XP_lastBar=0;
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Deinit: remove only our objects                                  |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0,InpPrefix);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Calculation                                                      |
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
   if(rates_total<2*n+3) return(0);

   if(prev_calculated<=0)
     {
      ArrayInitialize(XP_High,EMPTY_VALUE);
      ArrayInitialize(XP_Low,EMPTY_VALUE);
      ArrayInitialize(XP_Dir,EMPTY_VALUE);
      XP_lastBar=0;
     }

   if(time[rates_total-1]!=XP_lastBar)
     {
      XP_lastBar=time[rates_total-1];
      XP_Build(rates_total,n,time,high,low);
     }

   if(InpAlertOn618) XP_CheckAlert(rates_total,time,high,low);
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Find the leg and draw the levels                                 |
//+------------------------------------------------------------------+
void XP_Build(const int rates_total,const int n,const datetime &time[],
              const double &high[],const double &low[])
  {
   int start=n;
   if(InpMaxBars>0 && rates_total-1-InpMaxBars>start) start=rates_total-1-InpMaxBars;
   int end=rates_total-2-n;                     // last bar that can hold a confirmed swing
   if(end<=start) return;

   int    hiBar=-1,loBar=-1;
   double hiVal=0.0,loVal=0.0;

   if(InpUseLastLeg)
     {
      // walk back from the right and keep the two most recent confirmed swings
      for(int c=end;c>=start && (hiBar<0 || loBar<0);c--)
        {
         bool isHigh=true,isLow=true;
         for(int k=1;k<=n && (isHigh || isLow);k++)
           {
            if(c-k<0 || c+k>=rates_total) { isHigh=false; isLow=false; break; }
            if(high[c]<=high[c-k] || high[c]<=high[c+k]) isHigh=false;
            if(low[c]>=low[c-k]   || low[c]>=low[c+k])   isLow=false;
           }
         if(isHigh && hiBar<0) { hiBar=c; hiVal=high[c]; }
         if(isLow  && loBar<0) { loBar=c; loVal=low[c];  }
        }
     }
   else
     {
      for(int c=start;c<=end;c++)
        {
         if(hiBar<0 || high[c]>hiVal) { hiBar=c; hiVal=high[c]; }
         if(loBar<0 || low[c]<loVal)  { loBar=c; loVal=low[c];  }
        }
     }

   if(hiBar<0 || loBar<0 || hiVal<=loVal) return;

   bool legUp=(loBar<hiBar);               // the low came first, the leg goes up
   int  fromBar=(legUp ? loBar : hiBar);
   int  last=rates_total-1;

   XP_High[last]=hiVal;
   XP_Low[last]=loVal;
   XP_Dir[last]=(legUp ? 1.0 : -1.0);

   ObjectsDeleteAll(0,InpPrefix);
   datetime t1=time[fromBar];
   datetime t2=time[last]+(datetime)(PeriodSeconds()*InpExtendBars);
   color base=(legUp ? InpUpColor : InpDownColor);

   XP_Level(t1,t2,hiVal,(legUp ? "0.0" : "100.0"),base);   // 0.0 at the end of the leg
   XP_Level(t1,t2,loVal,(legUp ? "100.0" : "0.0"),base);   // 100.0 at the start
   if(InpShow236) XP_Ratio(t1,t2,hiVal,loVal,legUp,0.236,"23.6",base);
   if(InpShow382) XP_Ratio(t1,t2,hiVal,loVal,legUp,0.382,"38.2",base);
   if(InpShow500) XP_Ratio(t1,t2,hiVal,loVal,legUp,0.500,"50.0",base);
   if(InpShow618) XP_Ratio(t1,t2,hiVal,loVal,legUp,0.618,"61.8",InpGoldenColor);
   if(InpShow786) XP_Ratio(t1,t2,hiVal,loVal,legUp,0.786,"78.6",base);
   if(InpShowExt1272) XP_Ratio(t1,t2,hiVal,loVal,legUp,1.272,"127.2",base);
   if(InpShowExt1618) XP_Ratio(t1,t2,hiVal,loVal,legUp,1.618,"161.8",base);

   XP_level618=XP_Price(hiVal,loVal,legUp,0.618);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Price of one ratio. The retracement runs against the leg.        |
//+------------------------------------------------------------------+
double XP_Price(const double hiVal,const double loVal,const bool legUp,const double ratio)
  {
   double range=hiVal-loVal;
   return(legUp ? hiVal-range*ratio : loVal+range*ratio);
  }

void XP_Ratio(const datetime t1,const datetime t2,const double hiVal,const double loVal,
              const bool legUp,const double ratio,const string tag,const color clr)
  {
   XP_Level(t1,t2,XP_Price(hiVal,loVal,legUp,ratio),tag,clr);
  }

//+------------------------------------------------------------------+
//| One horizontal segment plus its label                            |
//+------------------------------------------------------------------+
void XP_Level(const datetime t1,const datetime t2,const double price,const string tag,const color clr)
  {
   string id=InpPrefix+tag;
   StringReplace(id,".","_");

   ObjectCreate(0,id,OBJ_TREND,0,t1,price,t2,price);
   ObjectSetInteger(0,id,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,id,OBJPROP_STYLE,InpLineStyle);
   ObjectSetInteger(0,id,OBJPROP_WIDTH,InpLineWidth);
   ObjectSetInteger(0,id,OBJPROP_RAY_RIGHT,false);
   ObjectSetInteger(0,id,OBJPROP_RAY_LEFT,false);
   ObjectSetInteger(0,id,OBJPROP_BACK,true);
   ObjectSetInteger(0,id,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,id,OBJPROP_HIDDEN,true);

   string txt=tag;
   if(InpShowPrices) txt=tag+"   "+DoubleToString(price,_Digits);
   string lid=id+"_T";
   ObjectCreate(0,lid,OBJ_TEXT,0,t2,price);
   ObjectSetString(0,lid,OBJPROP_TEXT,txt);
   ObjectSetString(0,lid,OBJPROP_FONT,InpFont);
   ObjectSetInteger(0,lid,OBJPROP_FONTSIZE,InpFontSize);
   ObjectSetInteger(0,lid,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,lid,OBJPROP_ANCHOR,ANCHOR_RIGHT_LOWER);
   ObjectSetInteger(0,lid,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,lid,OBJPROP_HIDDEN,true);
  }

//+------------------------------------------------------------------+
//| Alert once per bar when price touches the 61.8 level             |
//+------------------------------------------------------------------+
void XP_CheckAlert(const int rates_total,const datetime &time[],
                   const double &high[],const double &low[])
  {
   if(XP_level618<=0.0) return;
   int last=rates_total-1;
   if(time[last]==XP_alertedBar) return;
   if(low[last]>XP_level618 || high[last]<XP_level618) return;

   XP_alertedBar=time[last];
   string msg=StringFormat("[%s] %s %s: price is at the 61.8 level %s",XP_NAME,_Symbol,
                           EnumToString(_Period),DoubleToString(XP_level618,_Digits));
   if(InpAlertPopup) Alert(msg);
   if(InpAlertSound) PlaySound(InpAlertSoundFile);
  }
//+------------------------------------------------------------------+

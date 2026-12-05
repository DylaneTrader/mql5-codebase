//+------------------------------------------------------------------+
//| Round Number Levels Session Grid                  XPro by Xander |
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
//                     Major and minor round levels around price
//                     Session open lines for Asia, London, New York
//                     Alert when a candle closes across a major level
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Cristhian Gaibor (Xander)"
#property link        "https://www.mql5.com/en/users/09151993a"
#property version     "1.00"
#property description "XPro by Xander. Tested code, compiles clean, ready for demo and live accounts."
#property description "Major and minor round number levels around price plus a session grid: Asia, London and New York open lines."
#property description "More tools on my profile. Updates first on my MQL5 channel: mql5.com/en/channels/xander"

#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//+------------------------------------------------------------------+
//| INPUTS                                                           |
//+------------------------------------------------------------------+
input string sep0               = "★ Round Number Levels Session Grid"; // ══ XPro by Xander ══
input string sep1               = "══════ ROUND LEVELS ══════";        // ─────────────────────
input int    InpMajorStep       = 1000;      // Major step (points)
input int    InpMinorStep       = 500;       // Minor step (points, 0 = off)
input int    InpLevels          = 5;         // Major levels above and below price
input color  InpMajorColor      = C'90,90,110';    // Major level colour
input ENUM_LINE_STYLE InpMajorStyle = STYLE_SOLID; // Major level style
input int    InpMajorWidth      = 1;         // Major level width
input color  InpMinorColor      = C'55,55,65';     // Minor level colour
input ENUM_LINE_STYLE InpMinorStyle = STYLE_DOT;   // Minor level style
input bool   InpShowPrices      = true;      // Price label on the right of each major level
input color  InpPriceColor      = clrSilver;       // Price label colour

input string sep2               = "══════ SESSION GRID ══════";        // ─────────────────────
input bool   InpShowSessions    = true;      // Draw session open lines
input int    InpDays            = 5;         // Days of sessions to draw
input string InpSession1        = "01:00";   // Session 1 open (server time, HH:MM, empty = off)
input string InpSession1Name    = "Asia";    // Session 1 name
input string InpSession2        = "10:00";   // Session 2 open (server time, HH:MM, empty = off)
input string InpSession2Name    = "London";  // Session 2 name
input string InpSession3        = "16:30";   // Session 3 open (server time, HH:MM, empty = off)
input string InpSession3Name    = "New York";// Session 3 name
input color  InpSessionColor    = C'70,70,85';     // Session line colour
input color  InpSessionText     = clrDarkGray;     // Session name colour

input string sep3               = "══════ ALERTS ══════";              // ─────────────────────
input bool   InpAlertCross      = false;     // Alert when a candle closes across a major level
input bool   InpAlertPopup      = true;      // Popup alert
input bool   InpAlertPush       = false;     // Push notification to the phone
input bool   InpAlertSound      = false;     // Play a sound
input string InpAlertSoundFile  = "alert.wav";   // Sound file

input string sep4               = "══════ INDICATOR SETTINGS ══════";  // ─────────────────────
input string InpPrefix          = "XP_RN_";  // Object prefix (change it to run two copies)

//+------------------------------------------------------------------+
//| GLOBALS                                                          |
//+------------------------------------------------------------------+
#define XP_NAME "Round Number Levels Session Grid"

datetime XP_lastBarTime = 0;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpMajorStep<1 || InpMinorStep<0 || InpLevels<1 || InpDays<0)
     {
      Print("[",XP_NAME,"] Major step and levels must be 1 or more, minor step and days 0 or more.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpMinorStep>0 && InpMinorStep>=InpMajorStep)
      Print("[",XP_NAME,"] Minor step is not smaller than the major step, minor levels are off.");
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
//| Everything is redrawn once per new bar                           |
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
   XP_DrawLevels(close[rates_total-1],time[rates_total-1]);
   if(InpShowSessions)
      XP_DrawSessions();

//--- the candle that just closed against the one before it
   if(!firstPass && InpAlertCross)
      XP_CheckCross(close[rates_total-3],close[rates_total-2]);

   ChartRedraw();
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Major and minor levels around the given price                    |
//+------------------------------------------------------------------+
void XP_DrawLevels(const double price,const datetime lastTime)
  {
   double major=InpMajorStep*_Point;
   double minor=(InpMinorStep>0 && InpMinorStep<InpMajorStep) ? InpMinorStep*_Point : 0.0;
   double base =MathFloor(price/major)*major;          // first major level at or below price
   double lowest =base-(InpLevels-1)*major;            // InpLevels majors at or below price
   double highest=base+InpLevels*major;                // InpLevels majors above price

//--- major levels
   for(int k=0;k<2*InpLevels;k++)
     {
      double lv=NormalizeDouble(lowest+k*major,_Digits);
      XP_HLine("M_"+DoubleToString(lv,_Digits),lv,InpMajorColor,InpMajorStyle,InpMajorWidth);
      if(InpShowPrices)
         XP_PriceLabel(lv,lastTime);
     }

//--- minor levels between the majors
   if(minor>0.0)
     {
      int n=(int)MathRound((highest-lowest)/minor);
      for(int k=0;k<=n;k++)
        {
         double lv=NormalizeDouble(lowest+k*minor,_Digits);
         if(XP_IsMajor(lv,major))
            continue;
         XP_HLine("m_"+DoubleToString(lv,_Digits),lv,InpMinorColor,InpMinorStyle,1);
        }
     }
  }

//+------------------------------------------------------------------+
bool XP_IsMajor(const double lv,const double major)
  {
   double nearest=MathRound(lv/major)*major;
   return(MathAbs(lv-nearest)<_Point*0.5);
  }

//+------------------------------------------------------------------+
//| Session open lines for the last InpDays trading days             |
//+------------------------------------------------------------------+
void XP_DrawSessions()
  {
   string opens[3];
   string names[3];
   opens[0]=InpSession1; names[0]=InpSession1Name;
   opens[1]=InpSession2; names[1]=InpSession2Name;
   opens[2]=InpSession3; names[2]=InpSession3Name;

   datetime now=TimeCurrent();
   for(int d=0;d<InpDays;d++)
     {
      datetime dayStart=iTime(_Symbol,PERIOD_D1,d);
      if(dayStart==0)
         break;
      for(int s=0;s<3;s++)
        {
         int minutes=XP_ParseHHMM(opens[s]);
         if(minutes<0)
            continue;
         datetime t=dayStart+minutes*60;
         if(t>now)
            continue;
         string id=InpPrefix+"S_"+IntegerToString(s)+"_"+IntegerToString((long)t);
         if(ObjectCreate(0,id,OBJ_VLINE,0,t,0))
           {
            ObjectSetInteger(0,id,OBJPROP_COLOR,InpSessionColor);
            ObjectSetInteger(0,id,OBJPROP_STYLE,STYLE_DOT);
            ObjectSetInteger(0,id,OBJPROP_BACK,true);
            ObjectSetInteger(0,id,OBJPROP_SELECTABLE,false);
            ObjectSetInteger(0,id,OBJPROP_HIDDEN,true);
            ObjectSetString(0,id,OBJPROP_TOOLTIP,names[s]+" open "+opens[s]);
           }
         //--- session name at the open price of the first bar of the session
         int shift=iBarShift(_Symbol,_Period,t,false);
         if(shift<0)
            continue;
         double openPrice=iOpen(_Symbol,_Period,shift);
         string lb=id+"_T";
         if(ObjectCreate(0,lb,OBJ_TEXT,0,t,openPrice))
           {
            ObjectSetString(0,lb,OBJPROP_TEXT," "+names[s]);
            ObjectSetString(0,lb,OBJPROP_FONT,"Arial");
            ObjectSetInteger(0,lb,OBJPROP_FONTSIZE,8);
            ObjectSetInteger(0,lb,OBJPROP_COLOR,InpSessionText);
            ObjectSetInteger(0,lb,OBJPROP_ANCHOR,ANCHOR_LEFT_LOWER);
            ObjectSetInteger(0,lb,OBJPROP_SELECTABLE,false);
            ObjectSetInteger(0,lb,OBJPROP_HIDDEN,true);
           }
        }
     }
  }

//+------------------------------------------------------------------+
//| "HH:MM" to minutes after midnight, -1 when empty or wrong        |
//+------------------------------------------------------------------+
int XP_ParseHHMM(const string text)
  {
   string t=text;
   StringTrimLeft(t);
   StringTrimRight(t);
   if(StringLen(t)==0)
      return(-1);
   string parts[];
   if(StringSplit(t,':',parts)!=2)
      return(-1);
   int h=(int)StringToInteger(parts[0]);
   int m=(int)StringToInteger(parts[1]);
   if(h<0 || h>23 || m<0 || m>59)
      return(-1);
   return(h*60+m);
  }

//+------------------------------------------------------------------+
//| Alert for every major level between the two closes               |
//+------------------------------------------------------------------+
void XP_CheckCross(const double prevClose,const double lastClose)
  {
   double major=InpMajorStep*_Point;
   double lo=MathMin(prevClose,lastClose);
   double hi=MathMax(prevClose,lastClose);
   double lv=MathCeil(lo/major)*major;
   while(lv<=hi)
     {
      if(lv>lo)
         XP_Alert((lastClose>prevClose ? "closed above " : "closed below ")+DoubleToString(lv,_Digits));
      lv+=major;
     }
  }

//+------------------------------------------------------------------+
void XP_HLine(const string key,const double price,const color clr,
              const ENUM_LINE_STYLE style,const int width)
  {
   string id=InpPrefix+key;
   if(ObjectCreate(0,id,OBJ_HLINE,0,0,price))
     {
      ObjectSetInteger(0,id,OBJPROP_COLOR,clr);
      ObjectSetInteger(0,id,OBJPROP_STYLE,style);
      ObjectSetInteger(0,id,OBJPROP_WIDTH,width);
      ObjectSetInteger(0,id,OBJPROP_BACK,true);
      ObjectSetInteger(0,id,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,id,OBJPROP_HIDDEN,true);
      ObjectSetString(0,id,OBJPROP_TOOLTIP,"Round level "+DoubleToString(price,_Digits));
     }
  }

//+------------------------------------------------------------------+
void XP_PriceLabel(const double price,const datetime lastTime)
  {
   string id=InpPrefix+"P_"+DoubleToString(price,_Digits);
   datetime t=lastTime+PeriodSeconds(_Period)*3;
   if(ObjectCreate(0,id,OBJ_TEXT,0,t,price))
     {
      ObjectSetString(0,id,OBJPROP_TEXT,DoubleToString(price,_Digits));
      ObjectSetString(0,id,OBJPROP_FONT,"Arial");
      ObjectSetInteger(0,id,OBJPROP_FONTSIZE,8);
      ObjectSetInteger(0,id,OBJPROP_COLOR,InpPriceColor);
      ObjectSetInteger(0,id,OBJPROP_ANCHOR,ANCHOR_LEFT_LOWER);
      ObjectSetInteger(0,id,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,id,OBJPROP_HIDDEN,true);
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

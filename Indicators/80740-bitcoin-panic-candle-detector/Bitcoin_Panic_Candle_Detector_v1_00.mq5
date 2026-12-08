//+------------------------------------------------------------------+
//| Bitcoin Panic Candle Detector                     XPro by Xander |
//| Version 1.0  |  2026-12-08  |  MetaTrader 5                      |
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
// v1.0 - 2026-12-08 - Initial release
//                     Marks closed candles that are N x ATR long,
//                     close near one end and come with heavy tick
//                     volume, with an alert on the candle that closed
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Cristhian Gaibor (Xander)"
#property link        "https://www.mql5.com/en/users/09151993a"
#property version     "1.00"
#property description "XPro by Xander. Tested code, compiles clean, ready for demo and live accounts."
#property description "Marks panic candles on Bitcoin and any symbol: range of several ATR, close near the low or the high, heavy tick volume."
#property description "More tools on my profile. Updates first on my MQL5 channel: mql5.com/en/channels/xander"

#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots   2

#property indicator_label1  "Panic sell candle"
#property indicator_type1   DRAW_ARROW
#property indicator_color1  clrTomato
#property indicator_width1  2

#property indicator_label2  "Panic buy candle"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  C'60,170,100'
#property indicator_width2  2

//+------------------------------------------------------------------+
//| INPUTS                                                           |
//+------------------------------------------------------------------+
input string sep0               = "★ Bitcoin Panic Candle Detector";   // ══ XPro by Xander ══
input string sep1               = "══════ PANIC CANDLE ══════";        // ─────────────────────
input int    InpATRPeriod       = 14;        // ATR period (read on the bar before the candle)
input double InpRangeATR        = 2.5;       // Candle range of at least this many ATR
input double InpClosePct        = 30.0;      // Close in the last % of the range (near the low or the high)
input bool   InpShowBuy         = true;      // Also mark panic buy candles (close near the high)

input string sep2               = "══════ TICK VOLUME ══════";         // ─────────────────────
input bool   InpUseVolume       = true;      // Require heavy tick volume
input int    InpVolPeriod       = 20;        // Bars for the average tick volume
input double InpVolMult         = 2.0;       // Tick volume of at least the average x this

input string sep3               = "══════ DISPLAY ══════";             // ─────────────────────
input double InpArrowGap        = 0.3;       // Arrow distance from the candle (x ATR)
input int    InpMaxBars         = 2000;      // Bars to scan (0 = all)

input string sep4               = "══════ ALERTS ══════";              // ─────────────────────
input bool   InpAlerts          = false;     // Alert when a panic candle closes
input bool   InpAlertPopup      = true;      // Popup alert
input bool   InpAlertPush       = false;     // Push notification to the phone
input bool   InpAlertSound      = false;     // Play a sound
input string InpAlertSoundFile  = "alert.wav";   // Sound file

//+------------------------------------------------------------------+
//| GLOBALS                                                          |
//+------------------------------------------------------------------+
#define XP_NAME "Bitcoin Panic Candle Detector"

double   XP_sell[];
double   XP_buy[];
int      XP_atrHandle  = INVALID_HANDLE;
datetime XP_lastAlert  = 0;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpATRPeriod<1 || InpRangeATR<=0.0 || InpClosePct<=0.0 || InpClosePct>=50.0 ||
      InpVolPeriod<1 || InpVolMult<=0.0 || InpArrowGap<0.0 || InpMaxBars<0)
     {
      Print("[",XP_NAME,"] Check the inputs: close % between 0 and 50, periods and multipliers above 0.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   SetIndexBuffer(0,XP_sell,INDICATOR_DATA);
   SetIndexBuffer(1,XP_buy,INDICATOR_DATA);
   ArraySetAsSeries(XP_sell,false);
   ArraySetAsSeries(XP_buy,false);
   PlotIndexSetInteger(0,PLOT_ARROW,234);
   PlotIndexSetInteger(1,PLOT_ARROW,233);
   PlotIndexSetDouble(0,PLOT_EMPTY_VALUE,EMPTY_VALUE);
   PlotIndexSetDouble(1,PLOT_EMPTY_VALUE,EMPTY_VALUE);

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
   if(XP_atrHandle!=INVALID_HANDLE)
      IndicatorRelease(XP_atrHandle);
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
   int minBars=MathMax(InpATRPeriod,InpVolPeriod)+3;
   if(rates_total<minBars)
      return(0);
   ArraySetAsSeries(time,false);
   ArraySetAsSeries(high,false);
   ArraySetAsSeries(low,false);
   ArraySetAsSeries(close,false);
   ArraySetAsSeries(tick_volume,false);

   if(BarsCalculated(XP_atrHandle)<rates_total)
      return(prev_calculated);
   double atr[];
   ArraySetAsSeries(atr,false);
   if(CopyBuffer(XP_atrHandle,0,0,rates_total,atr)!=rates_total)
      return(prev_calculated);

   int first=MathMax(InpATRPeriod,InpVolPeriod)+1;
   if(prev_calculated==0)
     {
      ArrayInitialize(XP_sell,EMPTY_VALUE);
      ArrayInitialize(XP_buy,EMPTY_VALUE);
      if(InpMaxBars>0 && rates_total-1-InpMaxBars>first)
         first=rates_total-1-InpMaxBars;
     }
   else
      first=MathMax(first,prev_calculated-2);

   for(int i=first;i<rates_total;i++)
     {
      XP_sell[i]=EMPTY_VALUE;
      XP_buy[i]=EMPTY_VALUE;
      if(i==rates_total-1)
         continue;                // the candle still forming is never marked
      int side=XP_PanicSide(i,high,low,close,tick_volume,atr);
      double gap=atr[i-1]*InpArrowGap;
      if(side<0)
         XP_sell[i]=high[i]+gap;
      if(side>0)
         XP_buy[i]=low[i]-gap;
     }

//--- alert for the candle that just closed, once per bar
   if(InpAlerts && prev_calculated>0)
     {
      int last=rates_total-2;
      if(time[last]!=XP_lastAlert)
        {
         if(XP_sell[last]!=EMPTY_VALUE)
            XP_Alert("panic sell candle closed at "+DoubleToString(close[last],_Digits));
         if(XP_buy[last]!=EMPTY_VALUE)
            XP_Alert("panic buy candle closed at "+DoubleToString(close[last],_Digits));
         XP_lastAlert=time[last];
        }
     }
   else
      if(rates_total>=2)
         XP_lastAlert=time[rates_total-2];
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| -1 panic sell, +1 panic buy, 0 nothing, for closed bar i         |
//+------------------------------------------------------------------+
int XP_PanicSide(const int i,const double &high[],const double &low[],const double &close[],
                 const long &tick_volume[],const double &atr[])
  {
   double a=atr[i-1];
   if(a<=0.0)
      return(0);
   double range=high[i]-low[i];
   if(range<a*InpRangeATR)
      return(0);

   if(InpUseVolume)
     {
      double sum=0.0;
      for(int k=i-InpVolPeriod;k<i;k++)
         sum+=(double)tick_volume[k];
      double avg=sum/InpVolPeriod;
      if(avg<=0.0 || (double)tick_volume[i]<avg*InpVolMult)
         return(0);
     }

   double pos=(close[i]-low[i])/range;      // 0 = closed at the low, 1 = at the high
   if(pos<=InpClosePct/100.0)
      return(-1);
   if(InpShowBuy && pos>=1.0-InpClosePct/100.0)
      return(1);
   return(0);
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

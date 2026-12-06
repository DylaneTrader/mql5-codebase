//+------------------------------------------------------------------+
//| Supertrend Gold Signals.mq5 - XPro by Xander                     |
//| Version 1.00 - 2026.11.10 - MetaTrader 5                         |
//| Developer: Cristhian Gaibor (Xander)                             |
//| Profile: https://www.mql5.com/en/users/09151993a                 |
//+------------------------------------------------------------------+
// XPro by Xander. Tested code, compiles clean and runs on demo and live
// accounts as it is. Built from more than 10 years of trading and coding
// experience, so you can use it today or take it as the base for your own
// EA or indicator. You will find more tools like this one on my profile.
// If something is not clear, ask in the comments and I will answer.
// Results depend on your settings, your broker and your risk management,
// so test your configuration first. Provided as is, use at your own risk.
// Updates and new tools first on my MQL5 channel:
// https://www.mql5.com/en/channels/xander
//
// CHANGELOG
// 1.00 (2026.11.10) First release: Supertrend line in two colours,
//                   arrows on the closed candle of the flip, alerts.
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Cristhian Gaibor (Xander)"
#property link      "https://www.mql5.com/en/users/09151993a"
#property version   "1.00"
#property description "XPro by Xander. Tested code, compiles clean, ready for demo and live accounts."
#property description "Use it as it is or as the base for your own EA or indicator. 10+ years of experience behind it."
#property description "More tools on my profile. Updates first on my MQL5 channel: mql5.com/en/channels/xander"

#property indicator_chart_window
#property indicator_buffers 8
#property indicator_plots   4

#property indicator_label1  "Supertrend Up"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrLimeGreen
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

#property indicator_label2  "Supertrend Down"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrTomato
#property indicator_style2  STYLE_SOLID
#property indicator_width2  2

#property indicator_label3  "Buy signal"
#property indicator_type3   DRAW_ARROW
#property indicator_color3  clrLimeGreen
#property indicator_width3  2

#property indicator_label4  "Sell signal"
#property indicator_type4   DRAW_ARROW
#property indicator_color4  clrTomato
#property indicator_width4  2

//--- inputs
input string InpBrand        = "★ Supertrend Gold Signals"; // ══ XPro by Xander ══
input string InpSecStrategy  = "══════ SUPERTREND ══════";  // ------------------------------
input int    InpAtrPeriod    = 10;                          // ATR period (bars)
input double InpMultiplier   = 3.0;                         // ATR multiplier
input string InpSecSignals   = "══════ SIGNALS ══════";     // ------------------------------
input bool   InpShowArrows   = true;                        // Show arrows on the closed candle of the flip
input double InpArrowOffset  = 0.5;                         // Arrow distance from the candle (ATR multiples)
input string InpSecAlerts    = "══════ ALERTS ══════";      // ------------------------------
input bool   InpAlertPopup   = true;                        // Popup alert when a candle closes with a flip
input bool   InpAlertPush    = false;                       // Push notification to the phone
input bool   InpAlertSound   = false;                       // Play a sound
input string InpSoundFile    = "alert.wav";                 // Sound file

//--- buffers
double XP_UpLine[];
double XP_DnLine[];
double XP_BuyArrow[];
double XP_SellArrow[];
double XP_Upper[];
double XP_Lower[];
double XP_Trend[];
double XP_Atr[];

//--- globals
int      XP_atrHandle    = INVALID_HANDLE;
datetime XP_lastAlertBar = 0;

#define XP_NAME "Supertrend Gold Signals"

//+------------------------------------------------------------------+
//| Init                                                             |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpAtrPeriod < 1 || InpMultiplier <= 0.0 || InpArrowOffset < 0.0)
     {
      Print("[", XP_NAME, "] Wrong inputs: ATR period must be 1 or more, multiplier above 0, arrow distance 0 or more.");
      return(INIT_PARAMETERS_INCORRECT);
     }

   SetIndexBuffer(0, XP_UpLine,    INDICATOR_DATA);
   SetIndexBuffer(1, XP_DnLine,    INDICATOR_DATA);
   SetIndexBuffer(2, XP_BuyArrow,  INDICATOR_DATA);
   SetIndexBuffer(3, XP_SellArrow, INDICATOR_DATA);
   SetIndexBuffer(4, XP_Upper,     INDICATOR_CALCULATIONS);
   SetIndexBuffer(5, XP_Lower,     INDICATOR_CALCULATIONS);
   SetIndexBuffer(6, XP_Trend,     INDICATOR_CALCULATIONS);
   SetIndexBuffer(7, XP_Atr,       INDICATOR_CALCULATIONS);

   ArraySetAsSeries(XP_UpLine,    false);
   ArraySetAsSeries(XP_DnLine,    false);
   ArraySetAsSeries(XP_BuyArrow,  false);
   ArraySetAsSeries(XP_SellArrow, false);
   ArraySetAsSeries(XP_Upper,     false);
   ArraySetAsSeries(XP_Lower,     false);
   ArraySetAsSeries(XP_Trend,     false);
   ArraySetAsSeries(XP_Atr,       false);

   for(int p = 0; p < 4; p++)
     {
      PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);
      PlotIndexSetInteger(p, PLOT_DRAW_BEGIN, InpAtrPeriod);
     }
   PlotIndexSetInteger(2, PLOT_ARROW, 233);
   PlotIndexSetInteger(3, PLOT_ARROW, 234);

   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);
   IndicatorSetString(INDICATOR_SHORTNAME,
                      StringFormat("%s (%d, %.1f)", XP_NAME, InpAtrPeriod, InpMultiplier));

   XP_atrHandle = iATR(_Symbol, _Period, InpAtrPeriod);
   if(XP_atrHandle == INVALID_HANDLE)
     {
      Print("[", XP_NAME, "] Could not create the ATR handle. Error ", GetLastError());
      return(INIT_FAILED);
     }
   XP_lastAlertBar = 0;
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Deinit                                                           |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   if(XP_atrHandle != INVALID_HANDLE)
      IndicatorRelease(XP_atrHandle);
  }

//+------------------------------------------------------------------+
//| Sends the alerts chosen in the inputs                            |
//+------------------------------------------------------------------+
void XP_Notify(const bool isBuy, const double closePrice, const datetime barTime)
  {
   string msg = StringFormat("[%s] %s %s: Supertrend turned %s on the closed candle of %s. Close %s",
                             XP_NAME, _Symbol, EnumToString((ENUM_TIMEFRAMES)_Period),
                             isBuy ? "UP (buy signal)" : "DOWN (sell signal)",
                             TimeToString(barTime, TIME_DATE | TIME_MINUTES),
                             DoubleToString(closePrice, _Digits));
   if(InpAlertPopup)
      Alert(msg);
   else
      Print(msg);
   if(InpAlertPush)
      SendNotification(msg);
   if(InpAlertSound)
      PlaySound(InpSoundFile);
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
   if(rates_total < InpAtrPeriod + 3)
      return(0);
   if(BarsCalculated(XP_atrHandle) < rates_total)
      return(0);

   ArraySetAsSeries(time,  false);
   ArraySetAsSeries(high,  false);
   ArraySetAsSeries(low,   false);
   ArraySetAsSeries(close, false);

   bool fullRun = (prev_calculated <= 0 || prev_calculated > rates_total);
   int  toCopy  = fullRun ? rates_total : rates_total - prev_calculated + 1;
   if(CopyBuffer(XP_atrHandle, 0, 0, toCopy, XP_Atr) <= 0)
      return(0);

   int start;
   if(fullRun)
     {
      int first = InpAtrPeriod;
      for(int k = 0; k < first; k++)
        {
         XP_UpLine[k]    = EMPTY_VALUE;
         XP_DnLine[k]    = EMPTY_VALUE;
         XP_BuyArrow[k]  = EMPTY_VALUE;
         XP_SellArrow[k] = EMPTY_VALUE;
         XP_Upper[k]     = 0.0;
         XP_Lower[k]     = 0.0;
         XP_Trend[k]     = 1.0;
        }
      double mid0 = (high[first] + low[first]) / 2.0;
      XP_Upper[first]     = mid0 + InpMultiplier * XP_Atr[first];
      XP_Lower[first]     = mid0 - InpMultiplier * XP_Atr[first];
      XP_Trend[first]     = 1.0;
      XP_UpLine[first]    = XP_Lower[first];
      XP_DnLine[first]    = EMPTY_VALUE;
      XP_BuyArrow[first]  = EMPTY_VALUE;
      XP_SellArrow[first] = EMPTY_VALUE;
      start = first + 1;
     }
   else
      start = prev_calculated - 1;

   for(int i = start; i < rates_total; i++)
     {
      double atr = XP_Atr[i];
      double mid = (high[i] + low[i]) / 2.0;
      double up  = mid + InpMultiplier * atr;
      double dn  = mid - InpMultiplier * atr;

      //--- bands only move in favour of the trend
      XP_Upper[i] = (up < XP_Upper[i - 1] || close[i - 1] > XP_Upper[i - 1]) ? up : XP_Upper[i - 1];
      XP_Lower[i] = (dn > XP_Lower[i - 1] || close[i - 1] < XP_Lower[i - 1]) ? dn : XP_Lower[i - 1];

      //--- trend flips when the close crosses the active band
      bool wasUp = (XP_Trend[i - 1] > 0.0);
      bool isUp  = wasUp;
      if(wasUp && close[i] < XP_Lower[i])
         isUp = false;
      else
         if(!wasUp && close[i] > XP_Upper[i])
            isUp = true;
      XP_Trend[i] = isUp ? 1.0 : -1.0;

      //--- line
      if(isUp)
        {
         XP_UpLine[i] = XP_Lower[i];
         XP_DnLine[i] = EMPTY_VALUE;
        }
      else
        {
         XP_UpLine[i] = EMPTY_VALUE;
         XP_DnLine[i] = XP_Upper[i];
        }

      //--- arrows only on closed candles, the forming candle never gets one
      XP_BuyArrow[i]  = EMPTY_VALUE;
      XP_SellArrow[i] = EMPTY_VALUE;
      bool closedBar = (i < rates_total - 1);
      if(InpShowArrows && closedBar && isUp != wasUp)
        {
         if(isUp)
            XP_BuyArrow[i] = low[i] - InpArrowOffset * atr;
         else
            XP_SellArrow[i] = high[i] + InpArrowOffset * atr;
        }
     }

   //--- alert once per closed candle with a flip, not on the first load
   if(!fullRun && (InpAlertPopup || InpAlertPush || InpAlertSound))
     {
      int s = rates_total - 2;
      bool nowUp  = (XP_Trend[s] > 0.0);
      bool prevUp = (XP_Trend[s - 1] > 0.0);
      if(nowUp != prevUp && time[s] != XP_lastAlertBar)
        {
         XP_lastAlertBar = time[s];
         XP_Notify(nowUp, close[s], time[s]);
        }
     }

   return(rates_total);
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//|                                   SQ_Asia_Session_Sweep_Zones.mq5 |
//|                                        Copyright 2026, Shahzaib  |
//|                                             https://www.mql5.com |
//|   Plots daily Asia Session High/Low range boxes, session level   |
//|   extensions, non-repainting Liquidity Sweep arrows (BSL/SSL),   |
//|   and live session range & spread dashboard for MetaTrader 5.    |
//+------------------------------------------------------------------+
#property copyright   "Shahzaib Quant"
#property link        "https://www.mql5.com"
#property version     "1.01"
#property description "Daily Asia Session High/Low Range Box + Non-Repainting Liquidity Sweep Arrows (BSL/SSL) + Live Range & Spread Status"

#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots   2

//--- Plot 1: Buy-Side Liquidity Sweep (Asia High Swept)
#property indicator_label1  "Asia High Sweep (BSL)"
#property indicator_type1   DRAW_ARROW
#property indicator_color1  clrTomato
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//--- Plot 2: Sell-Side Liquidity Sweep (Asia Low Swept)
#property indicator_label2  "Asia Low Sweep (SSL)"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  clrMediumSpringGreen
#property indicator_style2  STYLE_SOLID
#property indicator_width2  2

//--- Session Time Settings (Broker Server Time)
input int    InpAsiaStartHour     = 0;                    // Asia Session Start Hour (0-23)
input int    InpAsiaEndHour       = 7;                    // Asia Session End Hour Inclusive (0-23)
input int    InpExtendEndHour     = 20;                   // Level Extension End Hour (0-23)
input int    InpDaysToDraw        = 15;                   // Number of Recent Days to Draw Boxes

//--- Liquidity Sweep Detection
input double InpSweepBufferPips   = 5.0;                  // Min Pips Beyond Asia High/Low for Sweep
input bool   InpFirstSweepOnly    = true;                 // Mark Only First Sweep Per Side Per Day
input double InpArrowOffsetPips   = 8.0;                  // Arrow Distance From Candle High/Low (Pips)

//--- Visual Styling
input color  InpBoxColor          = C'28,45,78';          // Asia Range Shaded Box Color
input color  InpHighLineColor     = clrTomato;            // Asia High Extension Line Color
input color  InpLowLineColor      = clrMediumSpringGreen; // Asia Low Extension Line Color
input bool   InpShowDashboard     = true;                 // Show Live Asia Range & Spread HUD
input color  InpHudTextColor      = clrGainsboro;         // Dashboard Text Color
input string InpObjPrefix         = "SQ_ASIA_";           // Chart Object Prefix

//--- Alerts (Off by Default)
input bool   InpEnablePopupAlert  = false;                // Enable MT5 Popup Alert on Live Sweep
input bool   InpEnablePushAlert   = false;                // Enable Mobile Push Alert on Live Sweep

//--- Indicator Buffers
double SweepHighBuffer[];
double SweepLowBuffer[];

//--- Internal State
double   g_pipMultiplier   = 0.0;
datetime g_lastHighAlertBar = 0;
datetime g_lastLowAlertBar  = 0;

//+------------------------------------------------------------------+
//| Helper: Compute day start timestamp (00:00:00) for a given time  |
//+------------------------------------------------------------------+
datetime GetDayStart(const datetime t)
{
   return (datetime)(t - (t % 86400));
}

//+------------------------------------------------------------------+
//| Helper: Draw or update shaded Asia session rectangle             |
//+------------------------------------------------------------------+
void DrawAsiaBox(const datetime dayStart, const datetime t1, const datetime t2,
                 const double asiaHigh, const double asiaLow)
{
   string name = InpObjPrefix + "BOX_" + IntegerToString((long)dayStart);
   if(ObjectFind(0, name) < 0)
   {
      if(!ObjectCreate(0, name, OBJ_RECTANGLE, 0, t1, asiaHigh, t2, asiaLow))
         return;
      ObjectSetInteger(0, name, OBJPROP_COLOR, InpBoxColor);
      ObjectSetInteger(0, name, OBJPROP_FILL, true);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   }
   else
   {
      ObjectSetInteger(0, name, OBJPROP_TIME, 0, t1);
      ObjectSetDouble(0, name, OBJPROP_PRICE, 0, asiaHigh);
      ObjectSetInteger(0, name, OBJPROP_TIME, 1, t2);
      ObjectSetDouble(0, name, OBJPROP_PRICE, 1, asiaLow);
   }
}

//+------------------------------------------------------------------+
//| Helper: Draw or update Asia High / Low extension trendline       |
//+------------------------------------------------------------------+
void DrawLevelLine(const string suffix, const datetime dayStart, const datetime t1,
                   const datetime t2, const double price, const color lineColor)
{
   string name = InpObjPrefix + suffix + "_" + IntegerToString((long)dayStart);
   if(ObjectFind(0, name) < 0)
   {
      if(!ObjectCreate(0, name, OBJ_TREND, 0, t1, price, t2, price))
         return;
      ObjectSetInteger(0, name, OBJPROP_COLOR, lineColor);
      ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_DASH);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
      ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   }
   else
   {
      ObjectSetInteger(0, name, OBJPROP_TIME, 0, t1);
      ObjectSetDouble(0, name, OBJPROP_PRICE, 0, price);
      ObjectSetInteger(0, name, OBJPROP_TIME, 1, t2);
      ObjectSetDouble(0, name, OBJPROP_PRICE, 1, price);
   }
}

//+------------------------------------------------------------------+
//| Helper: Update clean live HUD label in top-left corner           |
//+------------------------------------------------------------------+
void UpdateDashboard(const double asiaHigh, const double asiaLow,
                     const bool highSwept, const bool lowSwept)
{
   if(!InpShowDashboard)
      return;

   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double spreadPips = (g_pipMultiplier > 0.0 && ask > 0.0 && bid > 0.0)
                       ? (ask - bid) / g_pipMultiplier
                       : 0.0;
   double rangePips  = (g_pipMultiplier > 0.0 && asiaHigh > 0.0 && asiaLow > 0.0)
                       ? (asiaHigh - asiaLow) / g_pipMultiplier
                       : 0.0;

   string sweepState = "Waiting";
   if(highSwept && lowSwept)
      sweepState = "Both Swept";
   else if(highSwept)
      sweepState = "High Swept (BSL)";
   else if(lowSwept)
      sweepState = "Low Swept (SSL)";

   string lines[4];
   lines[0] = "Shahzaib Quant | Asia Liquidity Zones";
   lines[1] = StringFormat("Asia High: %s  |  Asia Low: %s",
                           (asiaHigh > 0.0 ? DoubleToString(asiaHigh, _Digits) : "--"),
                           (asiaLow  > 0.0 ? DoubleToString(asiaLow,  _Digits) : "--"));
   lines[2] = StringFormat("Asia Range: %.1f pips  |  Spread: %.1f pips", rangePips, spreadPips);
   lines[3] = "Today Sweep Status: " + sweepState;

   string bgName = InpObjPrefix + "HUD_BG";
   if(ObjectFind(0, bgName) < 0)
   {
      if(ObjectCreate(0, bgName, OBJ_RECTANGLE_LABEL, 0, 0, 0))
      {
         ObjectSetInteger(0, bgName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
         ObjectSetInteger(0, bgName, OBJPROP_XDISTANCE, 10);
         ObjectSetInteger(0, bgName, OBJPROP_YDISTANCE, 42);
         ObjectSetInteger(0, bgName, OBJPROP_XSIZE, 360);
         ObjectSetInteger(0, bgName, OBJPROP_YSIZE, 106);
         ObjectSetInteger(0, bgName, OBJPROP_BGCOLOR, C'12,18,32');
         ObjectSetInteger(0, bgName, OBJPROP_BORDER_TYPE, BORDER_FLAT);
         ObjectSetInteger(0, bgName, OBJPROP_COLOR, C'180,150,90');
         ObjectSetInteger(0, bgName, OBJPROP_WIDTH, 1);
         ObjectSetInteger(0, bgName, OBJPROP_BACK, false);
         ObjectSetInteger(0, bgName, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, bgName, OBJPROP_HIDDEN, true);
      }
   }

   for(int row = 0; row < 4; row++)
   {
      string objName = InpObjPrefix + "HUD_" + IntegerToString(row);
      if(ObjectFind(0, objName) < 0)
      {
         if(!ObjectCreate(0, objName, OBJ_LABEL, 0, 0, 0))
            continue;
         ObjectSetInteger(0, objName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
         ObjectSetInteger(0, objName, OBJPROP_XDISTANCE, 22);
         ObjectSetInteger(0, objName, OBJPROP_YDISTANCE, 52 + row * 22);
         ObjectSetString(0, objName, OBJPROP_FONT, "Consolas");
         ObjectSetInteger(0, objName, OBJPROP_FONTSIZE, (row == 0 ? 10 : 9));
         ObjectSetInteger(0, objName, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, objName, OBJPROP_HIDDEN, true);
      }
      color txtColor = (row == 0) ? clrGold : InpHudTextColor;
      ObjectSetInteger(0, objName, OBJPROP_COLOR, txtColor);
      ObjectSetString(0, objName, OBJPROP_TEXT, lines[row]);
   }
}

//+------------------------------------------------------------------+
//| Helper: Send optional live sweep notification                    |
//+------------------------------------------------------------------+
void NotifySweep(const string sideLabel, const double levelPrice, const datetime barTime)
{
   if(!InpEnablePopupAlert && !InpEnablePushAlert)
      return;

   string msg = StringFormat("[%s %s %s] %s at %s",
                             _Symbol,
                             EnumToString(_Period),
                             TimeToString(barTime, TIME_MINUTES),
                             sideLabel,
                             DoubleToString(levelPrice, _Digits));

   if(InpEnablePopupAlert)
      Alert(msg);
   if(InpEnablePushAlert)
   {
      if(!SendNotification(msg))
         Print("SQ_Asia_Session_Sweep_Zones: SendNotification failed, error ", GetLastError());
   }
}

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
   if(InpAsiaStartHour < 0 || InpAsiaStartHour > 23 ||
      InpAsiaEndHour   < 0 || InpAsiaEndHour   > 23 ||
      InpExtendEndHour < 0 || InpExtendEndHour > 23 ||
      InpAsiaStartHour > InpAsiaEndHour ||
      InpExtendEndHour < InpAsiaEndHour ||
      InpDaysToDraw <= 0 ||
      InpSweepBufferPips < 0.0 ||
      InpArrowOffsetPips < 0.0)
   {
      Print("SQ_Asia_Session_Sweep_Zones: Invalid input parameters.");
      return(INIT_PARAMETERS_INCORRECT);
   }

   if(_Point <= 0.0)
      return(INIT_FAILED);

   g_pipMultiplier = (_Digits == 3 || _Digits == 5 || _Digits == 2) ? 10.0 * _Point : _Point;

   SetIndexBuffer(0, SweepHighBuffer, INDICATOR_DATA);
   SetIndexBuffer(1, SweepLowBuffer,  INDICATOR_DATA);

   PlotIndexSetInteger(0, PLOT_ARROW, 234); // Down Arrow (Sell-side reaction after BSL sweep)
   PlotIndexSetInteger(1, PLOT_ARROW, 233); // Up Arrow   (Buy-side reaction after SSL sweep)
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);

   IndicatorSetString(INDICATOR_SHORTNAME, "SQ Asia Session & Sweep Zones");
   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);

   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   ObjectsDeleteAll(0, InpObjPrefix);
   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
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
   if(rates_total < 2 || g_pipMultiplier <= 0.0)
      return(0);

   int startIdx = 0;
   if(prev_calculated == 0)
   {
      ArrayInitialize(SweepHighBuffer, EMPTY_VALUE);
      ArrayInitialize(SweepLowBuffer,  EMPTY_VALUE);
      ObjectsDeleteAll(0, InpObjPrefix);
      startIdx = 0;
   }
   else
   {
      // Re-scan only the current trading day cleanly for live tick updates
      datetime latestDay = GetDayStart(time[rates_total - 1]);
      startIdx = rates_total - 1;
      while(startIdx > 0 && GetDayStart(time[startIdx - 1]) == latestDay)
         startIdx--;
   }

   datetime drawCutoff = GetDayStart(time[rates_total - 1]) - (datetime)((InpDaysToDraw - 1) * 86400);
   double   sweepBuf   = InpSweepBufferPips * g_pipMultiplier;
   double   arrowOff   = InpArrowOffsetPips * g_pipMultiplier;

   datetime curDay       = 0;
   double   asiaHigh     = 0.0;
   double   asiaLow      = 0.0;
   datetime asiaStartTs  = 0;
   datetime asiaEndTs    = 0;
   bool     highSwept    = false;
   bool     lowSwept     = false;

   for(int i = startIdx; i < rates_total; i++)
   {
      SweepHighBuffer[i] = EMPTY_VALUE;
      SweepLowBuffer[i]  = EMPTY_VALUE;

      datetime barDay = GetDayStart(time[i]);
      if(barDay != curDay)
      {
         curDay      = barDay;
         asiaHigh    = 0.0;
         asiaLow     = 0.0;
         asiaStartTs = 0;
         asiaEndTs   = 0;
         highSwept   = false;
         lowSwept    = false;
      }

      MqlDateTime dt;
      if(!TimeToStruct(time[i], dt))
         continue;

      bool inAsia = (dt.hour >= InpAsiaStartHour && dt.hour <= InpAsiaEndHour);

      if(inAsia)
      {
         if(asiaStartTs == 0)
            asiaStartTs = time[i];
         asiaEndTs = time[i];

         if(asiaHigh <= 0.0 || high[i] > asiaHigh)
            asiaHigh = high[i];
         if(asiaLow <= 0.0 || low[i] < asiaLow)
            asiaLow = low[i];

         if(barDay >= drawCutoff && asiaHigh > 0.0 && asiaLow > 0.0)
            DrawAsiaBox(barDay, asiaStartTs, asiaEndTs, asiaHigh, asiaLow);
      }
      else if(dt.hour > InpAsiaEndHour && asiaHigh > 0.0 && asiaLow > 0.0)
      {
         if(barDay >= drawCutoff)
         {
            datetime extEnd = barDay + (datetime)(InpExtendEndHour * 3600);
            if(extEnd < time[i])
               extEnd = time[i];
            datetime lineStart = (asiaEndTs > 0) ? asiaEndTs : asiaStartTs;
            DrawAsiaBox(barDay, asiaStartTs, lineStart, asiaHigh, asiaLow);
            DrawLevelLine("HIGH", barDay, lineStart, extEnd, asiaHigh, InpHighLineColor);
            DrawLevelLine("LOW",  barDay, lineStart, extEnd, asiaLow,  InpLowLineColor);
         }

         // Confirm sweep strictly on completed bars (i < rates_total - 1) for non-repainting signals
         bool isClosedBar = (i < rates_total - 1);
         if(isClosedBar && dt.hour <= InpExtendEndHour)
         {
            if(high[i] > (asiaHigh + sweepBuf))
            {
               if(!InpFirstSweepOnly || !highSwept)
               {
                  SweepHighBuffer[i] = high[i] + arrowOff;
                  if(prev_calculated > 0 && i == rates_total - 2 && g_lastHighAlertBar != time[i])
                  {
                     g_lastHighAlertBar = time[i];
                     NotifySweep("Asia High Swept (BSL)", asiaHigh, time[i]);
                  }
               }
               highSwept = true;
            }

            if(low[i] < (asiaLow - sweepBuf))
            {
               if(!InpFirstSweepOnly || !lowSwept)
               {
                  SweepLowBuffer[i] = low[i] - arrowOff;
                  if(prev_calculated > 0 && i == rates_total - 2 && g_lastLowAlertBar != time[i])
                  {
                     g_lastLowAlertBar = time[i];
                     NotifySweep("Asia Low Swept (SSL)", asiaLow, time[i]);
                  }
               }
               lowSwept = true;
            }
         }
      }
   }

   UpdateDashboard(asiaHigh, asiaLow, highSwept, lowSwept);
   return(rates_total);
}
//+------------------------------------------------------------------+

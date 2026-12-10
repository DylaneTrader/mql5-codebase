//+------------------------------------------------------------------+
//|                                    SQ_Key_Levels_PDH_PDL_HUD.mq5 |
//|                                        Copyright 2026, Shahzaib  |
//|                                             https://www.mql5.com |
//|   Plots Previous Day High/Low/Midpoint (PDH/PDL/PDM), Current    |
//|   Daily Open (DO), and Previous Week High/Low (PWH/PWL) with     |
//|   non-repainting closed-bar breakout arrows and a DPI-aware HUD. |
//+------------------------------------------------------------------+
#property copyright   "Shahzaib Quant"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Previous Day (PDH/PDL/PDM), Daily Open (DO) & Previous Week (PWH/PWL) Key Levels with Non-Repainting Breakout Arrows & Live Distance HUD"

#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots   2

//--- Plot 1: Bullish PDH Breakout (Closed Bar Above PDH)
#property indicator_label1  "PDH Bullish Breakout"
#property indicator_type1   DRAW_ARROW
#property indicator_color1  clrMediumSpringGreen
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//--- Plot 2: Bearish PDL Breakout (Closed Bar Below PDL)
#property indicator_label2  "PDL Bearish Breakout"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  clrTomato
#property indicator_style2  STYLE_SOLID
#property indicator_width2  2

//--- Distance Unit Mode
enum ENUM_SQ_UNIT_MODE
{
   SQ_UNIT_AUTO_PIPS = 0,  // Auto Pips (Forex / Metals)
   SQ_UNIT_POINTS    = 1,  // Raw Points (_Point)
   SQ_UNIT_TICKS     = 2   // Native Tick Size (Futures / Indices)
};

//--- Key Levels Display
input bool              InpShowPDH_PDL       = true;                 // Show Previous Day High / Low (PDH / PDL)
input bool              InpShowPDM           = true;                 // Show Previous Day Midpoint (50% Eq)
input bool              InpShowDailyOpen     = true;                 // Show Current Daily Open (DO)
input bool              InpShowPWH_PWL       = true;                 // Show Previous Week High / Low (PWH / PWL)
input bool              InpShowRightLabels   = true;                 // Show Right-Edge Price Labels

//--- Breakout Signals & Units
input ENUM_SQ_UNIT_MODE InpUnitMode          = SQ_UNIT_AUTO_PIPS;    // Distance Unit (Pips / Points / Ticks)
input bool              InpShowBreakArrows   = true;                 // Plot Closed-Bar PDH/PDL Breakout Arrows
input bool              InpFirstBreakOnly    = true;                 // Mark Only First Breakout Per Side Per Day
input double            InpArrowOffsetUnits  = 6.0;                  // Arrow Offset Distance (Selected Units)

//--- Visual Styling & HUD
input color             InpPDHColor          = clrTomato;            // PDH Line & Label Color
input color             InpPDLColor          = clrMediumSpringGreen; // PDL Line & Label Color
input color             InpPDMColor          = clrSlateGray;         // Previous Day Midpoint Color
input color             InpDOColor           = clrGold;              // Current Daily Open Color
input color             InpWeeklyColor       = clrDodgerBlue;        // Previous Week High/Low Color
input bool              InpShowHUD           = true;                 // Show Live Key-Levels HUD
input int               InpHudOffsetX        = 12;                   // HUD X Offset (px at 96 DPI)
input int               InpHudOffsetY        = 36;                   // HUD Y Offset (px at 96 DPI)
input string            InpObjPrefix         = "SQ_KL_";             // Chart Object Prefix

//--- Alerts (Off by Default)
input bool              InpPopupAlert        = false;                // Enable MT5 Popup Alert on PDH/PDL Break
input bool              InpPushAlert         = false;                // Enable Mobile Push Alert on PDH/PDL Break

//--- Indicator Buffers
double BreakHighBuffer[];
double BreakLowBuffer[];

//--- Internal State
double   g_unitSize         = 0.0;
string   g_unitLabel        = "pips";
datetime g_lastHighAlertBar = 0;
datetime g_lastLowAlertBar  = 0;

//+------------------------------------------------------------------+
//| Helper: Compute UTC/Server Day Start (00:00:00)                  |
//+------------------------------------------------------------------+
datetime GetDayStart(const datetime t)
{
   return (datetime)(t - (t % 86400));
}

//+------------------------------------------------------------------+
//| Helper: Safe Unit Size Resolution                                |
//+------------------------------------------------------------------+
bool ResolveUnitSize(double &unitSize, string &unitLabel)
{
   if(_Point <= 0.0)
      return false;

   if(InpUnitMode == SQ_UNIT_POINTS)
   {
      unitSize  = _Point;
      unitLabel = "pts";
   }
   else if(InpUnitMode == SQ_UNIT_TICKS)
   {
      double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
      unitSize  = (tickSize > 0.0) ? tickSize : _Point;
      unitLabel = "ticks";
   }
   else
   {
      unitSize  = (_Digits == 3 || _Digits == 5 || _Digits == 2) ? 10.0 * _Point : _Point;
      unitLabel = "pips";
   }

   return (unitSize > 0.0);
}

//+------------------------------------------------------------------+
//| Helper: Delete Single Chart Object if Present                    |
//+------------------------------------------------------------------+
void DeleteObj(const string suffix)
{
   string name = InpObjPrefix + suffix;
   if(ObjectFind(0, name) >= 0)
      ObjectDelete(0, name);
}

//+------------------------------------------------------------------+
//| Helper: Draw or Update Horizontal Key-Level Segment + Tag        |
//+------------------------------------------------------------------+
void DrawKeyLevel(const string keyId,
                  const string labelText,
                  const datetime tStart,
                  const datetime tEnd,
                  const datetime tLabel,
                  const double price,
                  const color lineColor,
                  const ENUM_LINE_STYLE lineStyle,
                  const int lineWidth)
{
   string lineName = InpObjPrefix + "LN_" + keyId;
   if(ObjectFind(0, lineName) < 0)
   {
      if(!ObjectCreate(0, lineName, OBJ_TREND, 0, tStart, price, tEnd, price))
         return;
      ObjectSetInteger(0, lineName, OBJPROP_RAY_RIGHT, false);
      ObjectSetInteger(0, lineName, OBJPROP_RAY_LEFT, false);
      ObjectSetInteger(0, lineName, OBJPROP_BACK, false);
      ObjectSetInteger(0, lineName, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, lineName, OBJPROP_HIDDEN, true);
   }
   else
   {
      ObjectSetInteger(0, lineName, OBJPROP_TIME, 0, tStart);
      ObjectSetDouble(0, lineName, OBJPROP_PRICE, 0, price);
      ObjectSetInteger(0, lineName, OBJPROP_TIME, 1, tEnd);
      ObjectSetDouble(0, lineName, OBJPROP_PRICE, 1, price);
   }
   ObjectSetInteger(0, lineName, OBJPROP_COLOR, lineColor);
   ObjectSetInteger(0, lineName, OBJPROP_STYLE, lineStyle);
   ObjectSetInteger(0, lineName, OBJPROP_WIDTH, lineWidth);

   string lblName = InpObjPrefix + "LB_" + keyId;
   if(!InpShowRightLabels)
   {
      if(ObjectFind(0, lblName) >= 0)
         ObjectDelete(0, lblName);
      return;
   }

   if(ObjectFind(0, lblName) < 0)
   {
      if(!ObjectCreate(0, lblName, OBJ_TEXT, 0, tLabel, price))
         return;
      ObjectSetString(0, lblName, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, lblName, OBJPROP_FONTSIZE, 8);
      ObjectSetInteger(0, lblName, OBJPROP_ANCHOR, ANCHOR_LEFT);
      ObjectSetInteger(0, lblName, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, lblName, OBJPROP_HIDDEN, true);
   }
   else
   {
      ObjectSetInteger(0, lblName, OBJPROP_TIME, 0, tLabel);
      ObjectSetDouble(0, lblName, OBJPROP_PRICE, 0, price);
   }
   ObjectSetInteger(0, lblName, OBJPROP_COLOR, lineColor);
   ObjectSetString(0, lblName, OBJPROP_TEXT, " " + labelText + " " + DoubleToString(price, _Digits));
}

//+------------------------------------------------------------------+
//| Helper: Send Optional Breakout Notification                      |
//+------------------------------------------------------------------+
void NotifyBreakout(const string directionLabel, const double levelPrice, const datetime barTime)
{
   if(!InpPopupAlert && !InpPushAlert)
      return;

   string msg = StringFormat("[%s %s %s] %s (%s)",
                             _Symbol,
                             EnumToString(_Period),
                             TimeToString(barTime, TIME_MINUTES),
                             directionLabel,
                             DoubleToString(levelPrice, _Digits));

   if(InpPopupAlert)
      Alert(msg);

   if(InpPushAlert)
   {
      if(!SendNotification(msg))
         Print("SQ_Key_Levels_PDH_PDL_HUD: SendNotification failed, error ", GetLastError());
   }
}

//+------------------------------------------------------------------+
//| Helper: Draw DPI-Aware Live Key-Levels HUD                       |
//+------------------------------------------------------------------+
void UpdateHUD(const double pdh,
               const double pdl,
               const double dailyOpen,
               const double todayHigh,
               const double todayLow,
               const double pwh,
               const double pwl)
{
   if(!InpShowHUD)
      return;

   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   if(bid <= 0.0 || g_unitSize <= 0.0)
      return;

   double spreadUnits = (ask > bid) ? (ask - bid) / g_unitSize : 0.0;
   double distPDH     = (pdh - bid) / g_unitSize;
   double distPDL     = (bid - pdl) / g_unitSize;

   string pdhDistStr = (distPDH >= 0.0)
                       ? StringFormat("+%.1f %s above", distPDH, g_unitLabel)
                       : StringFormat("SWEPT (+%.1f %s)", MathAbs(distPDH), g_unitLabel);

   string pdlDistStr = (distPDL >= 0.0)
                       ? StringFormat("-%.1f %s below", distPDL, g_unitLabel)
                       : StringFormat("SWEPT (-%.1f %s)", MathAbs(distPDL), g_unitLabel);

   string biasStr = "Neutral";
   if(dailyOpen > 0.0)
   {
      double doDiff = (bid - dailyOpen) / g_unitSize;
      if(doDiff > 0.0)
         biasStr = StringFormat("Bullish (+%.1f %s vs DO)", doDiff, g_unitLabel);
      else if(doDiff < 0.0)
         biasStr = StringFormat("Bearish (%.1f %s vs DO)", doDiff, g_unitLabel);
      else
         biasStr = "At Daily Open";
   }

   double prevRange  = MathMax(0.0, pdh - pdl);
   double todayRange = MathMax(0.0, todayHigh - todayLow);
   double rangePct   = (prevRange > 0.0) ? (todayRange / prevRange) * 100.0 : 0.0;

   string weekPos = "Inside Prev Week";
   if(pwh > 0.0 && bid > pwh)
      weekPos = "Above PWH (Breakout)";
   else if(pwl > 0.0 && bid < pwl)
      weekPos = "Below PWL (Breakdown)";
   else if(pwh <= 0.0 || pwl <= 0.0)
      weekPos = "Loading W1 Data...";

   const int totalRows = 7;
   string rows[7];
   color  rowColors[7];

   rows[0] = StringFormat("Shahzaib Quant | Key Levels (%s)", _Symbol);
   rows[1] = StringFormat("PDH: %s  (%s)", DoubleToString(pdh, _Digits), pdhDistStr);
   rows[2] = StringFormat("PDL: %s  (%s)", DoubleToString(pdl, _Digits), pdlDistStr);
   rows[3] = StringFormat("Bias: %s", biasStr);
   rows[4] = StringFormat("Today Range: %.1f %s (%.0f%% of Prev Day)", todayRange / g_unitSize, g_unitLabel, rangePct);
   rows[5] = StringFormat("Weekly Zone: %s", weekPos);
   rows[6] = StringFormat("Spread: %.1f %s  |  PWH: %s  PWL: %s",
                          spreadUnits,
                          g_unitLabel,
                          (pwh > 0.0 ? DoubleToString(pwh, _Digits) : "--"),
                          (pwl > 0.0 ? DoubleToString(pwl, _Digits) : "--"));

   rowColors[0] = clrGold;
   rowColors[1] = (distPDH < 0.0) ? clrMediumSpringGreen : InpPDHColor;
   rowColors[2] = (distPDL < 0.0) ? clrTomato : InpPDLColor;
   rowColors[3] = (dailyOpen > 0.0 && bid >= dailyOpen) ? clrMediumSpringGreen : clrTomato;
   rowColors[4] = clrGainsboro;
   rowColors[5] = InpWeeklyColor;
   rowColors[6] = clrSilver;

   int maxChars = 0;
   for(int r = 0; r < totalRows; r++)
   {
      int len = StringLen(rows[r]);
      if(len > maxChars)
         maxChars = len;
   }

   double dpiScale = MathMax(1.0, (double)TerminalInfoInteger(TERMINAL_SCREEN_DPI) / 96.0);
   int x0    = (int)MathRound(InpHudOffsetX * dpiScale);
   int y0    = (int)MathRound(InpHudOffsetY * dpiScale);
   int padX  = (int)MathRound(12.0 * dpiScale);
   int padY  = (int)MathRound(10.0 * dpiScale);
   int rowH  = (int)MathRound(20.0 * dpiScale);
   int charW = (int)MathRound(7.6 * dpiScale);
   int boxW  = MathMax((int)MathRound(340.0 * dpiScale), padX * 2 + maxChars * charW + (int)MathRound(16.0 * dpiScale));
   int boxH  = padY * 2 + totalRows * rowH;

   string bgName = InpObjPrefix + "HUD_BG";
   if(ObjectFind(0, bgName) < 0)
   {
      if(ObjectCreate(0, bgName, OBJ_RECTANGLE_LABEL, 0, 0, 0))
      {
         ObjectSetInteger(0, bgName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
         ObjectSetInteger(0, bgName, OBJPROP_BGCOLOR, C'12,18,32');
         ObjectSetInteger(0, bgName, OBJPROP_BORDER_TYPE, BORDER_FLAT);
         ObjectSetInteger(0, bgName, OBJPROP_COLOR, C'180,150,90');
         ObjectSetInteger(0, bgName, OBJPROP_WIDTH, 1);
         ObjectSetInteger(0, bgName, OBJPROP_BACK, false);
         ObjectSetInteger(0, bgName, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, bgName, OBJPROP_HIDDEN, true);
      }
   }
   ObjectSetInteger(0, bgName, OBJPROP_XDISTANCE, x0);
   ObjectSetInteger(0, bgName, OBJPROP_YDISTANCE, y0);
   ObjectSetInteger(0, bgName, OBJPROP_XSIZE, boxW);
   ObjectSetInteger(0, bgName, OBJPROP_YSIZE, boxH);

   for(int r = 0; r < totalRows; r++)
   {
      string objName = InpObjPrefix + "HUD_" + IntegerToString(r);
      if(ObjectFind(0, objName) < 0)
      {
         if(!ObjectCreate(0, objName, OBJ_LABEL, 0, 0, 0))
            continue;
         ObjectSetInteger(0, objName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
         ObjectSetString(0, objName, OBJPROP_FONT, "Consolas");
         ObjectSetInteger(0, objName, OBJPROP_FONTSIZE, (r == 0 ? 10 : 9));
         ObjectSetInteger(0, objName, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, objName, OBJPROP_HIDDEN, true);
      }
      ObjectSetInteger(0, objName, OBJPROP_XDISTANCE, x0 + padX);
      ObjectSetInteger(0, objName, OBJPROP_YDISTANCE, y0 + padY + r * rowH);
      ObjectSetInteger(0, objName, OBJPROP_COLOR, rowColors[r]);
      ObjectSetString(0, objName, OBJPROP_TEXT, rows[r]);
   }
}

//+------------------------------------------------------------------+
//| Custom Indicator Initialization Function                         |
//+------------------------------------------------------------------+
int OnInit()
{
   if(InpArrowOffsetUnits < 0.0 || InpHudOffsetX < 0 || InpHudOffsetY < 0 || StringLen(InpObjPrefix) == 0)
   {
      Print("SQ_Key_Levels_PDH_PDL_HUD: Invalid input parameters.");
      return(INIT_PARAMETERS_INCORRECT);
   }

   if(!ResolveUnitSize(g_unitSize, g_unitLabel))
   {
      Print("SQ_Key_Levels_PDH_PDL_HUD: Failed to resolve symbol unit size.");
      return(INIT_FAILED);
   }

   SetIndexBuffer(0, BreakHighBuffer, INDICATOR_DATA);
   SetIndexBuffer(1, BreakLowBuffer,  INDICATOR_DATA);

   PlotIndexSetInteger(0, PLOT_ARROW, 233); // Up Arrow (Bullish PDH Breakout)
   PlotIndexSetInteger(1, PLOT_ARROW, 234); // Down Arrow (Bearish PDL Breakout)
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);

   IndicatorSetString(INDICATOR_SHORTNAME, "SQ Key Levels (PDH/PDL/PWH/PWL)");
   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);

   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Custom Indicator Deinitialization Function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   ObjectsDeleteAll(0, InpObjPrefix);
   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| Custom Indicator Iteration Function                              |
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
   if(rates_total < 3 || g_unitSize <= 0.0)
      return(0);

   //--- Read current & previous Daily / Weekly candles cleanly
   int d1Bars = iBars(_Symbol, PERIOD_D1);
   if(d1Bars < 2)
      return(0);

   double pdh       = iHigh(_Symbol, PERIOD_D1, 1);
   double pdl       = iLow(_Symbol,  PERIOD_D1, 1);
   double dailyOpen = iOpen(_Symbol, PERIOD_D1, 0);
   double todayHigh = iHigh(_Symbol, PERIOD_D1, 0);
   double todayLow  = iLow(_Symbol,  PERIOD_D1, 0);

   if(pdh <= 0.0 || pdl <= 0.0)
      return(0);

   double pdm = (pdh + pdl) * 0.5;

   double pwh = 0.0;
   double pwl = 0.0;
   if(iBars(_Symbol, PERIOD_W1) >= 2)
   {
      pwh = iHigh(_Symbol, PERIOD_W1, 1);
      pwl = iLow(_Symbol,  PERIOD_W1, 1);
   }

   //--- Compute non-repainting closed-bar PDH/PDL breakout arrows (intraday timeframes)
   int startIdx = 0;
   if(prev_calculated == 0)
   {
      ArrayInitialize(BreakHighBuffer, EMPTY_VALUE);
      ArrayInitialize(BreakLowBuffer,  EMPTY_VALUE);
      ObjectsDeleteAll(0, InpObjPrefix);
      startIdx = MathMax(1, rates_total - 1500);
   }
   else
   {
      datetime latestDay = GetDayStart(time[rates_total - 1]);
      startIdx = rates_total - 1;
      while(startIdx > 1 && GetDayStart(time[startIdx - 1]) == latestDay)
         startIdx--;
   }

   if(InpShowBreakArrows && _Period < PERIOD_D1)
   {
      double   arrowOffset = InpArrowOffsetUnits * g_unitSize;
      datetime curDay      = 0;
      double   barPDH      = 0.0;
      double   barPDL      = 0.0;
      bool     brokeHigh   = false;
      bool     brokeLow    = false;

      for(int i = startIdx; i < rates_total; i++)
      {
         BreakHighBuffer[i] = EMPTY_VALUE;
         BreakLowBuffer[i]  = EMPTY_VALUE;

         // Strictly evaluate completed bars (i < rates_total - 1) so arrows never repaint
         if(i >= rates_total - 1)
            continue;

         datetime barDay = GetDayStart(time[i]);
         if(barDay != curDay)
         {
            curDay    = barDay;
            brokeHigh = false;
            brokeLow  = false;
            barPDH    = 0.0;
            barPDL    = 0.0;

            int dShift = iBarShift(_Symbol, PERIOD_D1, time[i], false);
            if(dShift >= 0 && (dShift + 1) < d1Bars)
            {
               barPDH = iHigh(_Symbol, PERIOD_D1, dShift + 1);
               barPDL = iLow(_Symbol,  PERIOD_D1, dShift + 1);
            }
         }

         if(barPDH <= 0.0 || barPDL <= 0.0)
            continue;

         // Closed-bar bullish breakout above Previous Day High
         if(close[i] > barPDH && close[i - 1] <= barPDH)
         {
            if(!InpFirstBreakOnly || !brokeHigh)
            {
               BreakHighBuffer[i] = low[i] - arrowOffset;
               if(prev_calculated > 0 && i == rates_total - 2 && g_lastHighAlertBar != time[i])
               {
                  g_lastHighAlertBar = time[i];
                  NotifyBreakout("PDH Bullish Breakout", barPDH, time[i]);
               }
            }
            brokeHigh = true;
         }

         // Closed-bar bearish breakdown below Previous Day Low
         if(close[i] < barPDL && close[i - 1] >= barPDL)
         {
            if(!InpFirstBreakOnly || !brokeLow)
            {
               BreakLowBuffer[i] = high[i] + arrowOffset;
               if(prev_calculated > 0 && i == rates_total - 2 && g_lastLowAlertBar != time[i])
               {
                  g_lastLowAlertBar = time[i];
                  NotifyBreakout("PDL Bearish Breakdown", barPDL, time[i]);
               }
            }
            brokeLow = true;
         }
      }
   }
   else if(prev_calculated == 0)
   {
      ArrayInitialize(BreakHighBuffer, EMPTY_VALUE);
      ArrayInitialize(BreakLowBuffer,  EMPTY_VALUE);
   }

   //--- Draw Clean Current-Day Key-Level Lines & Right-Edge Tags
   int barSec = PeriodSeconds(_Period);
   if(barSec <= 0)
      barSec = 3600;

   datetime dayStart = iTime(_Symbol, PERIOD_D1, 0);
   if(dayStart <= 0)
      dayStart = GetDayStart(time[rates_total - 1]);

   datetime tStart = (_Period >= PERIOD_D1) ? time[MathMax(0, rates_total - 15)] : dayStart;
   datetime tEnd   = time[rates_total - 1] + (datetime)(barSec * 6);
   datetime tLabel = tEnd;

   if(InpShowPDH_PDL)
   {
      DrawKeyLevel("PDH", "PDH", tStart, tEnd, tLabel, pdh, InpPDHColor, STYLE_SOLID, 2);
      DrawKeyLevel("PDL", "PDL", tStart, tEnd, tLabel, pdl, InpPDLColor, STYLE_SOLID, 2);
   }
   else
   {
      DeleteObj("LN_PDH"); DeleteObj("LB_PDH");
      DeleteObj("LN_PDL"); DeleteObj("LB_PDL");
   }

   if(InpShowPDM)
      DrawKeyLevel("PDM", "PDM", tStart, tEnd, tLabel, pdm, InpPDMColor, STYLE_DOT, 1);
   else
   {
      DeleteObj("LN_PDM"); DeleteObj("LB_PDM");
   }

   if(InpShowDailyOpen && dailyOpen > 0.0)
      DrawKeyLevel("DO", "DO", tStart, tEnd, tLabel, dailyOpen, InpDOColor, STYLE_DASH, 1);
   else
   {
      DeleteObj("LN_DO"); DeleteObj("LB_DO");
   }

   if(InpShowPWH_PWL && pwh > 0.0 && pwl > 0.0)
   {
      // Avoid overlapping labels if Weekly level coincides with Daily level
      datetime tPwhLbl = (InpShowPDH_PDL && MathAbs(pwh - pdh) <= 2.0 * _Point) ? (tLabel + (datetime)(barSec * 14)) : tLabel;
      datetime tPwlLbl = (InpShowPDH_PDL && MathAbs(pwl - pdl) <= 2.0 * _Point) ? (tLabel + (datetime)(barSec * 14)) : tLabel;
      DrawKeyLevel("PWH", "PWH", tStart, tEnd, tPwhLbl, pwh, InpWeeklyColor, STYLE_DASHDOT, 1);
      DrawKeyLevel("PWL", "PWL", tStart, tEnd, tPwlLbl, pwl, InpWeeklyColor, STYLE_DASHDOT, 1);
   }
   else
   {
      DeleteObj("LN_PWH"); DeleteObj("LB_PWH");
      DeleteObj("LN_PWL"); DeleteObj("LB_PWL");
   }

   //--- Update Live Key-Levels HUD
   UpdateHUD(pdh, pdl, dailyOpen, todayHigh, todayLow, pwh, pwl);

   return(rates_total);
}
//+------------------------------------------------------------------+

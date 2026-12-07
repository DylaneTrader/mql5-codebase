//+------------------------------------------------------------------+
//|                                           HighLowFinderLines.mq5 |
//|                                  Copyright 2026, Custom Indicator|
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Finds and plots the highest high and lowest low over a specified lookback period."
#property description "Includes a vertical lookback boundary line, price labels, and optional push notifications."
#property indicator_chart_window
#property indicator_plots 0

//--- Input parameters
input int             InpLookbackBars  = 23;            // Number of lookback bars (X) to scan for High & Low
input color           InpHighColor     = clrDodgerBlue; // Highest price line and label color
input color           InpLowColor      = clrCrimson;    // Lowest price line and label color
input ENUM_LINE_STYLE InpLineStyle     = STYLE_SOLID;   // Horizontal line style
input int             InpLineWidth     = 1;             // Horizontal line width
input color           InpVLineColor    = clrGray;       // Vertical lookback boundary line color
input bool            InpSendPushNotif = false;         // Send mobile Push Notification on new bar
input int             InpFontSize      = 9;             // Price label font size

//--- Unique object names on the chart
string highLineName = "HLF_HighestLine";
string lowLineName  = "HLF_LowestLine";
string vLineName    = "HLF_LookbackVLine";
string highTextName = "HLF_HighestText";
string lowTextName  = "HLF_LowestText";

//--- Global variable to prevent log spam on every tick
datetime lastBarTime = 0;

//+------------------------------------------------------------------+
//| Helper function to create or update a horizontal line            |
//+------------------------------------------------------------------+
void DrawHorizontalLine(string objName, double price, color lineColor, string tooltipText)
  {
   if(ObjectFind(0, objName) < 0)
     {
      ObjectCreate(0, objName, OBJ_HLINE, 0, 0, price);
      ObjectSetInteger(0, objName, OBJPROP_COLOR, lineColor);
      ObjectSetInteger(0, objName, OBJPROP_STYLE, InpLineStyle);
      ObjectSetInteger(0, objName, OBJPROP_WIDTH, InpLineWidth);
      ObjectSetInteger(0, objName, OBJPROP_BACK, false);      // Display in front of candles
      ObjectSetInteger(0, objName, OBJPROP_SELECTABLE, false); // Prevent accidental dragging
     }
   else
     {
      // Update price level if the object already exists
      ObjectSetDouble(0, objName, OBJPROP_PRICE, price);
     }

   ObjectSetString(0, objName, OBJPROP_TOOLTIP, tooltipText);
  }

//+------------------------------------------------------------------+
//| Helper function to draw a dotted vertical line at the X-th bar   |
//+------------------------------------------------------------------+
void DrawVerticalLine(string objName, datetime barTime, color lineColor, string tooltipText)
  {
   if(ObjectFind(0, objName) < 0)
     {
      ObjectCreate(0, objName, OBJ_VLINE, 0, barTime, 0);
      ObjectSetInteger(0, objName, OBJPROP_COLOR, lineColor);
      ObjectSetInteger(0, objName, OBJPROP_STYLE, STYLE_DOT); // Dotted line style
      ObjectSetInteger(0, objName, OBJPROP_WIDTH, 1);         // Width must be 1 for STYLE_DOT to render properly
      ObjectSetInteger(0, objName, OBJPROP_BACK, true);       // Display behind candles
      ObjectSetInteger(0, objName, OBJPROP_SELECTABLE, false);
     }
   else
     {
      // Update vertical line timestamp when a new bar forms
      ObjectSetInteger(0, objName, OBJPROP_TIME, barTime);
     }

   ObjectSetString(0, objName, OBJPROP_TOOLTIP, tooltipText);
  }

//+------------------------------------------------------------------+
//| Helper function to draw price labels directly above the lines    |
//+------------------------------------------------------------------+
void DrawPriceLabel(string objName, datetime barTime, double price, color textColor, string labelText)
  {
   if(ObjectFind(0, objName) < 0)
     {
      ObjectCreate(0, objName, OBJ_TEXT, 0, barTime, price);
      ObjectSetString(0, objName, OBJPROP_FONT, "Arial Bold");
      ObjectSetInteger(0, objName, OBJPROP_FONTSIZE, InpFontSize);
      ObjectSetInteger(0, objName, OBJPROP_ANCHOR, ANCHOR_LEFT_LOWER); // Anchor text directly above the line
      ObjectSetInteger(0, objName, OBJPROP_BACK, false);
      ObjectSetInteger(0, objName, OBJPROP_SELECTABLE, false);
     }
   else
     {
      // Update label time and price coordinates dynamically
      ObjectMove(0, objName, 0, barTime, price);
     }

   ObjectSetInteger(0, objName, OBJPROP_COLOR, textColor);
   ObjectSetString(0, objName, OBJPROP_TEXT, labelText);
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpLookbackBars <= 0)
     {
      Print("Error: Lookback bars must be greater than 0!");
      return(INIT_PARAMETERS_INCORRECT);
     }

   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   // Clean up all chart objects when indicator is removed or timeframe changes
   ObjectDelete(0, highLineName);
   ObjectDelete(0, lowLineName);
   ObjectDelete(0, vLineName);
   ObjectDelete(0, highTextName);
   ObjectDelete(0, lowTextName);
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
   if(rates_total < InpLookbackBars)
     {
      Print("Insufficient chart history for ", InpLookbackBars, " bars.");
      return(0);
     }

   // Set array indexing as timeseries (index 0 = current/latest bar)
   ArraySetAsSeries(high, true);
   ArraySetAsSeries(low, true);
   ArraySetAsSeries(time, true);

   // Find the highest and lowest bar indices within InpLookbackBars
   int highestBarIndex = ArrayMaximum(high, 0, InpLookbackBars);
   int lowestBarIndex  = ArrayMinimum(low, 0, InpLookbackBars);

   if(highestBarIndex < 0 || lowestBarIndex < 0)
      return(0);

   double highestPrice  = high[highestBarIndex];
   double lowestPrice   = low[lowestBarIndex];
   datetime highestTime = time[highestBarIndex];
   datetime lowestTime  = time[lowestBarIndex];

   // Draw or update horizontal lines in real time
   string highTooltip = StringFormat("Highest (%d bars): %.*f", InpLookbackBars, _Digits, highestPrice);
   string lowTooltip  = StringFormat("Lowest (%d bars): %.*f", InpLookbackBars, _Digits, lowestPrice);

   DrawHorizontalLine(highLineName, highestPrice, InpHighColor, highTooltip);
   DrawHorizontalLine(lowLineName, lowestPrice, InpLowColor, lowTooltip);

   // Draw vertical boundary line at the X-th bar (index: InpLookbackBars - 1)
   datetime lookbackStartTime = time[InpLookbackBars - 1];
   string vLineTooltip = StringFormat("Lookback Limit: Bar %d (%s)", InpLookbackBars, TimeToString(lookbackStartTime));
   DrawVerticalLine(vLineName, lookbackStartTime, InpVLineColor, vLineTooltip);

   // Display price labels directly above each horizontal line
   string highLabel = StringFormat(" High (%d): %.*f", InpLookbackBars, _Digits, highestPrice);
   string lowLabel  = StringFormat(" Low (%d): %.*f", InpLookbackBars, _Digits, lowestPrice);

   DrawPriceLabel(highTextName, lookbackStartTime, highestPrice, InpHighColor, highLabel);
   DrawPriceLabel(lowTextName, lookbackStartTime, lowestPrice, InpLowColor, lowLabel);

   ChartRedraw(0);

   // Print results to the Experts tab and send Push Notification once per new bar
   if(time[0] != lastBarTime)
     {
      lastBarTime = time[0];

      PrintFormat("=== %d-Bar Scan Result (%s) ===", InpLookbackBars, _Symbol);
      PrintFormat("Highest High : %.*f | Time: %s (Bar #%d)",
                  _Digits, highestPrice, TimeToString(highestTime), highestBarIndex);
      PrintFormat("Lowest Low   : %.*f | Time: %s (Bar #%d)",
                  _Digits, lowestPrice, TimeToString(lowestTime), lowestBarIndex);

      if(InpSendPushNotif)
        {
         string pushMsg = StringFormat("%s (%s) %d-Bar Scan | High: %.*f (Bar %d - %s) | Low: %.*f (Bar %d - %s)",
                                       _Symbol,
                                       EnumToString(_Period),
                                       InpLookbackBars,
                                       _Digits, highestPrice, highestBarIndex, TimeToString(highestTime, TIME_MINUTES),
                                       _Digits, lowestPrice, lowestBarIndex, TimeToString(lowestTime, TIME_MINUTES));

         if(!SendNotification(pushMsg))
            Print("Failed to send Push Notification. Error code: ", GetLastError());
        }
     }

   return(rates_total);
  }
//+------------------------------------------------------------------+
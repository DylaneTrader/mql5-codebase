//+------------------------------------------------------------------+
//|                                          RiskLotFromStopLine.mq5 |
//|  Drag a stop line on the chart and see the position size for a   |
//|  given risk. Works for any symbol: Forex, metals, indices, CFD.  |
//+------------------------------------------------------------------+
#property copyright   "Andrii Lysenko"
#property link        "https://www.mql5.com/en/users/lap1108"
#property version     "1.00"
#property description "Drag the dashed stop line. The panel shows the volume for the chosen risk,"
#property description "the real risk after rounding to the volume step, and a warning when even"
#property description "the minimum volume risks more than planned. Direction: stop below price = buy,"
#property description "stop above price = sell. The indicator does not open trades."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//--- input parameters
input double InpRiskPercent = 1.0;            // Risk, % of the base
input double InpRiskBase    = 0.0;            // Base amount (0 = current balance)
input double InpWarnMult    = 2.0;            // Warn if minimum volume risk > N x planned
input color  InpLineColor   = clrOrangeRed;   // Stop line color
input color  InpTextColor   = clrBlack;       // Panel text color
input ENUM_BASE_CORNER InpCorner = CORNER_LEFT_UPPER; // Panel corner
input int    InpFontSize    = 10;             // Panel font size

//--- object names
#define LINE_NAME  "RLFS_StopLine"
#define LABEL_PREF "RLFS_Label_"
#define LABELS     5
#define PANEL_NAME "RLFS_Panel"

int g_atr = INVALID_HANDLE;

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpRiskPercent <= 0.0 || InpRiskBase < 0.0 || InpWarnMult < 1.0)
      return(INIT_PARAMETERS_INCORRECT);
   g_atr = iATR(_Symbol, _Period, 14);
   if(g_atr == INVALID_HANDLE)
      return(INIT_FAILED);
   IndicatorSetString(INDICATOR_SHORTNAME, "Risk Lot From Stop Line");
   ChartSetInteger(0, CHART_EVENT_OBJECT_DELETE, true);
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   for(int i = 0; i < LABELS; i++)
      ObjectDelete(0, LABEL_PREF + IntegerToString(i));
   ObjectDelete(0, PANEL_NAME);
//--- keep the line when only the timeframe or the inputs change
   if(reason == REASON_REMOVE || reason == REASON_CHARTCLOSE)
      ObjectDelete(0, LINE_NAME);
   if(g_atr != INVALID_HANDLE)
      IndicatorRelease(g_atr);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Create the stop line one ATR below the price if it is missing    |
//+------------------------------------------------------------------+
bool EnsureLine()
  {
   if(ObjectFind(0, LINE_NAME) >= 0)
      return(true);
   double atr[1];
   if(CopyBuffer(g_atr, 0, 1, 1, atr) != 1 || atr[0] <= 0.0)
      return(false);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   if(bid <= 0.0)
      return(false);
   if(!ObjectCreate(0, LINE_NAME, OBJ_HLINE, 0, 0, NormalizeDouble(bid - atr[0], _Digits)))
      return(false);
   ObjectSetInteger(0, LINE_NAME, OBJPROP_COLOR, InpLineColor);
   ObjectSetInteger(0, LINE_NAME, OBJPROP_STYLE, STYLE_DASH);
   ObjectSetInteger(0, LINE_NAME, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, LINE_NAME, OBJPROP_SELECTABLE, true);
   ObjectSetInteger(0, LINE_NAME, OBJPROP_SELECTED, true);
   ObjectSetString(0, LINE_NAME, OBJPROP_TEXT, "Stop (drag me)");
   return(true);
  }

//+------------------------------------------------------------------+
//| Background of the panel (chart background color, thin border)    |
//+------------------------------------------------------------------+
void EnsurePanel()
  {
   if(ObjectFind(0, PANEL_NAME) >= 0)
      return;
   int step = InpFontSize * 2;
   ObjectCreate(0, PANEL_NAME, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   ObjectSetInteger(0, PANEL_NAME, OBJPROP_CORNER, InpCorner);
   int  w     = InpFontSize * 46;
   int  h     = LABELS * step + 8;
   bool right = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER);
   bool lower = (InpCorner == CORNER_LEFT_LOWER || InpCorner == CORNER_RIGHT_LOWER);
//--- a rectangle label is anchored by its top-left point in every corner
   ObjectSetInteger(0, PANEL_NAME, OBJPROP_XDISTANCE, right ? 4 + w : 4);
   ObjectSetInteger(0, PANEL_NAME, OBJPROP_YDISTANCE, lower ? 18 + h : 18);
   ObjectSetInteger(0, PANEL_NAME, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, PANEL_NAME, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, PANEL_NAME, OBJPROP_BGCOLOR, (color)ChartGetInteger(0, CHART_COLOR_BACKGROUND));
   ObjectSetInteger(0, PANEL_NAME, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, PANEL_NAME, OBJPROP_COLOR, clrGray);
   ObjectSetInteger(0, PANEL_NAME, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, PANEL_NAME, OBJPROP_HIDDEN, true);
  }

//+------------------------------------------------------------------+
//| Write one panel line                                             |
//+------------------------------------------------------------------+
void SetLabel(const int idx, const string text, const color clr)
  {
   string name = LABEL_PREF + IntegerToString(idx);
   if(ObjectFind(0, name) < 0)
     {
      EnsurePanel();
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, InpCorner);
      bool right = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER);
      bool lower = (InpCorner == CORNER_LEFT_LOWER || InpCorner == CORNER_RIGHT_LOWER);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, right ? (lower ? ANCHOR_RIGHT_LOWER : ANCHOR_RIGHT_UPPER)
                                                       : (lower ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER));
      int step = InpFontSize * 2;
      ObjectSetInteger(0, name, OBJPROP_XDISTANCE, 12);
      ObjectSetInteger(0, name, OBJPROP_YDISTANCE, lower ? 24 + (LABELS - 1 - idx) * step : 24 + idx * step);
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpFontSize);
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
  }

//+------------------------------------------------------------------+
//| Money lost per 1.0 lot if the stop is hit. 0 = cannot calculate  |
//+------------------------------------------------------------------+
double LossPerLot(const bool buy, const double entry, const double stop)
  {
//--- the terminal's own calculation (correct for every calculation mode)
   double profit = 0.0;
   ENUM_ORDER_TYPE type = buy ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
   if(OrderCalcProfit(type, _Symbol, 1.0, entry, stop, profit) && profit < 0.0)
      return(-profit);
//--- fallback: tick value (OrderCalcProfit may return 0 before the account is connected)
   double tv = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE_LOSS);
   double ts = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   if(tv <= 0.0)
      tv = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   if(tv <= 0.0 || ts <= 0.0)
      return(0.0);
   return(MathAbs(entry - stop) / ts * tv);
  }

//+------------------------------------------------------------------+
//| Recalculate the panel                                            |
//+------------------------------------------------------------------+
void Update()
  {
   if(!EnsureLine())
      return;
   double stop = ObjectGetDouble(0, LINE_NAME, OBJPROP_PRICE, 0);
   double bid  = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double ask  = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   string ccy  = AccountInfoString(ACCOUNT_CURRENCY);
   double base = (InpRiskBase > 0.0) ? InpRiskBase : AccountInfoDouble(ACCOUNT_BALANCE);
   double want = base * InpRiskPercent / 100.0;

//--- stop below the price = buy at Ask, above = sell at Bid
   bool   buy   = (stop < bid);
   double entry = buy ? ask : bid;
   double dist  = MathAbs(entry - stop);
   double loss  = (dist > 0.0) ? LossPerLot(buy, entry, stop) : 0.0;

   SetLabel(0, StringFormat("%s  %s  risk %.2f%% of %.2f %s", buy ? "BUY" : "SELL", _Symbol,
                            InpRiskPercent, base, ccy), InpTextColor);
   SetLabel(1, StringFormat("Entry %s  Stop %s  (%.0f points)", DoubleToString(entry, _Digits),
                            DoubleToString(stop, _Digits), dist / _Point), InpTextColor);
   if(loss <= 0.0)
     {
      SetLabel(2, "Move the line away from the price", clrRed);
      SetLabel(3, " ", InpTextColor);
      SetLabel(4, " ", InpTextColor);
      ChartRedraw();
      return;
     }

   double vmin  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double vmax  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   double vstep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   int    vdig  = (int)MathMax(0, MathCeil(-MathLog10(vstep)));
//--- round DOWN to the volume step, so the risk never exceeds the plan
   double lots = MathFloor(want / loss / vstep + 1e-9) * vstep;
   lots = MathMin(lots, vmax);

   if(lots < vmin)
     {
      double minRisk = vmin * loss;
      bool   tooBig  = (minRisk > want * InpWarnMult);
      SetLabel(2, StringFormat("Volume %s (minimum)", DoubleToString(vmin, vdig)), tooBig ? clrRed : InpTextColor);
      SetLabel(3, StringFormat("Risk %.2f %s = %.2f%% (planned %.2f)", minRisk, ccy, 100.0 * minRisk / base, want),
               tooBig ? clrRed : InpTextColor);
      SetLabel(4, tooBig ? StringFormat("Minimum volume risks %.1f x the plan: skip or move the stop", minRisk / want)
                         : "Minimum volume is slightly above the plan", tooBig ? clrRed : InpTextColor);
     }
   else
     {
      double risk = lots * loss;
      SetLabel(2, StringFormat("Volume %s", DoubleToString(lots, vdig)), InpTextColor);
      SetLabel(3, StringFormat("Risk %.2f %s = %.2f%% (planned %.2f)", risk, ccy, 100.0 * risk / base, want), InpTextColor);
      SetLabel(4, StringFormat("Loss per 1.0 lot: %.2f %s", loss, ccy), InpTextColor);
     }
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const int begin, const double &price[])
  {
   Update();
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Chart events: the line was dragged, edited or deleted            |
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(sparam != LINE_NAME)
      return;
   if(id == CHARTEVENT_OBJECT_DRAG || id == CHARTEVENT_OBJECT_CHANGE || id == CHARTEVENT_OBJECT_DELETE)
      Update();
  }
//+------------------------------------------------------------------+

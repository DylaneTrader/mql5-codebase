//+------------------------------------------------------------------+
//| InfoPanel.mq5 - candle countdown, spread, ATR and daily range    |
//+------------------------------------------------------------------+
#property copyright   "Free indicator"
#property version     "1.00"
#property description "Compact on-chart panel: time left in the candle, spread, daily ATR, daily range used."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input int   InpAtrPeriod = 14;            // Daily ATR period
input ENUM_BASE_CORNER InpCorner = CORNER_LEFT_UPPER; // Corner
input int   InpX         = 10;            // X offset
input int   InpY         = 20;            // Y offset
input int   InpFont      = 10;            // Font size
input color InpColor     = clrWhite;      // Text color

const string PFX = "IP_";
int atrH = INVALID_HANDLE;

//+------------------------------------------------------------------+
//| Indicator initialization function                                |
//+------------------------------------------------------------------+
int OnInit()
  {
   IndicatorSetString(INDICATOR_SHORTNAME, "InfoPanel");
   atrH = iATR(_Symbol, PERIOD_D1, InpAtrPeriod);
   EventSetTimer(1);
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
//| Indicator deinitialization function: removes the panel           |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   if(atrH != INVALID_HANDLE) IndicatorRelease(atrH);
   ObjectsDeleteAll(0, PFX);
  }

//+------------------------------------------------------------------+
//| Creates or updates one text line of the panel                    |
//+------------------------------------------------------------------+
void Line(int idx, string text, color clr)
  {
   string id = PFX + IntegerToString(idx);
   if(ObjectFind(0, id) < 0)
     {
      ObjectCreate(0, id, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, id, OBJPROP_CORNER, InpCorner);
      ObjectSetInteger(0, id, OBJPROP_XDISTANCE, InpX);
      ObjectSetInteger(0, id, OBJPROP_YDISTANCE, InpY + idx * (InpFont + 8));
      ObjectSetString(0, id, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, id, OBJPROP_FONTSIZE, InpFont);
      ObjectSetInteger(0, id, OBJPROP_SELECTABLE, false);
     }
   ObjectSetString(0, id, OBJPROP_TEXT, text);
   ObjectSetInteger(0, id, OBJPROP_COLOR, clr);
  }

//+------------------------------------------------------------------+
//| Timer function: countdown, spread, ATR and daily range           |
//+------------------------------------------------------------------+
void OnTimer()
  {
   long left = (long)(iTime(_Symbol, _Period, 0) + PeriodSeconds() - TimeCurrent());
   if(left < 0) left = 0;
   string cd;
   if(left >= 3600)
      cd = StringFormat("%02d:%02d:%02d", (int)(left / 3600), (int)(left % 3600 / 60), (int)(left % 60));
   else
      cd = StringFormat("%02d:%02d", (int)(left / 60), (int)(left % 60));
   Line(0, _Symbol + "  " + cd, InpColor);

   long sp = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   Line(1, "Spread  " + IntegerToString((int)sp) + " pts", sp > 30 ? clrTomato : InpColor);

   double atr[1];
   double hi = iHigh(_Symbol, PERIOD_D1, 0), lo = iLow(_Symbol, PERIOD_D1, 0);
   if(atrH != INVALID_HANDLE && CopyBuffer(atrH, 0, 1, 1, atr) == 1 && atr[0] > 0)
     {
      Line(2, "ATR(" + IntegerToString(InpAtrPeriod) + ") D1  " + DoubleToString(atr[0] / _Point, 0) + " pts", InpColor);
      double used = (hi - lo) / atr[0] * 100.0;
      Line(3, "Range today  " + DoubleToString(used, 0) + "% of ATR", used > 100 ? clrGold : InpColor);
     }
   else
      Line(2, "ATR: loading...", InpColor);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Indicator iteration function                                     |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[],
                const double &open[], const double &high[], const double &low[],
                const double &close[], const long &tick_volume[], const long &volume[],
                const int &spread[])
  {
   return rates_total;
  }

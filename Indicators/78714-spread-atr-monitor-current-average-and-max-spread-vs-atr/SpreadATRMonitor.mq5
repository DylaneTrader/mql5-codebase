//+------------------------------------------------------------------+
//|                                             SpreadATRMonitor.mq5 |
//|  Shows the current spread next to its recent average and maximum |
//|  and compares it with ATR, so you can see when trading costs are |
//|  too high relative to the normal movement of the symbol.         |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Connect Funded - Jefry Rodriguez"
#property version   "1.00"
#property description "Spread monitor: current, average and maximum spread over the last N ticks, ATR in points and the spread/ATR ratio."
#property description "Turns the warning colour on when the spread is above a configurable percentage of ATR."
#property indicator_chart_window
#property indicator_plots 0

input int    InpTicks        = 200;            // Ticks used for average / max spread
input int    InpATRPeriod    = 14;             // ATR period (current timeframe)
input double InpWarnRatioPct = 10.0;           // Warning when spread > this % of ATR
input int    InpCorner       = CORNER_RIGHT_UPPER; // Panel corner (0-3)
input int    InpX            = 10;             // X offset (pixels)
input int    InpY            = 40;             // Y offset (pixels)
input color  InpTextColor    = clrWhite;       // Normal text colour
input color  InpWarnColor    = clrOrange;      // Warning text colour

const string PFX = "SAM_";
int    g_atr = INVALID_HANDLE;
double g_buf[];
int    g_count = 0, g_pos = 0;

//+------------------------------------------------------------------+
void SetLine(const int i, const string text, const color clr)
  {
   string name = PFX + IntegerToString(i);
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, InpCorner);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR,
                       (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER) ? ANCHOR_RIGHT_UPPER : ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_XDISTANCE, InpX);
      ObjectSetInteger(0, name, OBJPROP_YDISTANCE, InpY + i * 16);
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 9);
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpTicks < 1 || InpATRPeriod < 1)
      return(INIT_PARAMETERS_INCORRECT);
   g_atr = iATR(_Symbol, _Period, InpATRPeriod);
   if(g_atr == INVALID_HANDLE)
     {
      Print("SpreadATRMonitor: cannot create ATR, error ", GetLastError());
      return(INIT_FAILED);
     }
   ArrayResize(g_buf, InpTicks);
   ArrayInitialize(g_buf, 0.0);
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   if(g_atr != INVALID_HANDLE)
      IndicatorRelease(g_atr);
   ObjectsDeleteAll(0, PFX);
  }

//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[], const double &high[],
                const double &low[], const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   if(ask <= 0.0 || bid <= 0.0)
      return(rates_total);

   double cur = (ask - bid) / _Point;
   g_buf[g_pos] = cur;
   g_pos = (g_pos + 1) % InpTicks;
   if(g_count < InpTicks)
      g_count++;

   double sum = 0.0, mx = 0.0;
   for(int i = 0; i < g_count; i++)
     {
      sum += g_buf[i];
      if(g_buf[i] > mx)
         mx = g_buf[i];
     }
   double avg = sum / g_count;

   double atrVal[1];
   double atrPts = 0.0;
   if(CopyBuffer(g_atr, 0, 1, 1, atrVal) == 1)   // last closed bar
      atrPts = atrVal[0] / _Point;

   double ratio = (atrPts > 0.0) ? 100.0 * cur / atrPts : 0.0;
   bool warn = (atrPts > 0.0 && ratio > InpWarnRatioPct);
   color c = warn ? InpWarnColor : InpTextColor;

   SetLine(0, "Spread / ATR - " + _Symbol + " " + StringSubstr(EnumToString(_Period), 7), InpTextColor);
   SetLine(1, StringFormat("Spread now : %.1f pts", cur), c);
   SetLine(2, StringFormat("Avg / Max  : %.1f / %.1f pts (%d ticks)", avg, mx, g_count), InpTextColor);
   SetLine(3, StringFormat("ATR(%d)    : %.1f pts", InpATRPeriod, atrPts), InpTextColor);
   SetLine(4, StringFormat("Spread/ATR : %.1f %%%s", ratio, warn ? "  HIGH" : ""), c);
   return(rates_total);
  }
//+------------------------------------------------------------------+

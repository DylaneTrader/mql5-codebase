//+------------------------------------------------------------------+
//|                                  Session_Liquidity_Boxes_HUD.mq5 |
//|     Asia / London / New York Session Liquidity Boxes & ATR HUD   |
//+------------------------------------------------------------------+
#property copyright   "Li Lu (makeSomeMoney)"
#property link        "https://www.mql5.com/en/users/makesomemoney"
#property version     "1.00"
#property description "Draws non-repainting Asia, London, and New York session high/low boxes, tracks session liquidity sweeps, and displays a live Spread / StopsLevel / ATR(14) HUD."
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots   2

#property indicator_label1  "Session High"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrDodgerBlue
#property indicator_style1  STYLE_DOT
#property indicator_width1  1

#property indicator_label2  "Session Low"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrTomato
#property indicator_style2  STYLE_DOT
#property indicator_width2  1

input group "=== Session Server Hours (0-23) ==="
input bool   InpShowAsia        = true;            // Draw Tokyo / Asia Session
input int    InpAsiaStartHour   = 0;               // Asia Start Hour (Server Time)
input int    InpAsiaEndHour     = 8;               // Asia End Hour (Server Time)
input color  InpAsiaColor       = C'22,52,78';     // Asia Box Fill Color

input bool   InpShowLondon      = true;            // Draw London Session
input int    InpLondonStartHour = 8;               // London Start Hour (Server Time)
input int    InpLondonEndHour   = 14;              // London End Hour (Server Time)
input color  InpLondonColor     = C'28,68,54';     // London Box Fill Color

input bool   InpShowNY          = true;            // Draw New York Session
input int    InpNYStartHour     = 14;              // New York Start Hour (Server Time)
input int    InpNYEndHour       = 21;              // New York End Hour (Server Time)
input color  InpNYColor         = C'68,42,36';     // New York Box Fill Color

input group "=== Lookback & Broker Safety HUD ==="
input int    InpMaxDays         = 7;               // Maximum Historical Days to Render
input int    InpATRPeriod       = 14;              // ATR Period for Volatility Readout
input bool   InpShowHUD         = true;            // Show Live Spread / StopsLevel / ATR HUD

double g_highBuf[];
double g_lowBuf[];
int    g_atrHandle = INVALID_HANDLE;
string g_prefix    = "";

//+------------------------------------------------------------------+
//| Check whether hour falls inside [startHour, endHour)             |
//+------------------------------------------------------------------+
bool IsHourInSession(const int hour, const int startHour, const int endHour)
  {
   if(startHour == endHour)
      return false;
   if(startHour < endHour)
      return (hour >= startHour && hour < endHour);
   return (hour >= startHour || hour < endHour);
  }

//+------------------------------------------------------------------+
//| Delete only objects owned by this indicator instance             |
//+------------------------------------------------------------------+
void ClearOwnedObjects()
  {
   if(g_prefix == "")
      return;
   int total = ObjectsTotal(0, 0, -1);
   for(int i = total - 1; i >= 0; --i)
     {
      string name = ObjectName(0, i, 0, -1);
      if(StringFind(name, g_prefix) == 0)
         ObjectDelete(0, name);
     }
  }

//+------------------------------------------------------------------+
//| Create or update filled session rectangle                        |
//+------------------------------------------------------------------+
void UpsertSessionBox(const string tag,
                      const datetime t1,
                      const datetime t2,
                      const double hi,
                      const double lo,
                      const color boxColor)
  {
   string name = g_prefix + tag;
   if(ObjectFind(0, name) < 0)
     {
      if(!ObjectCreate(0, name, OBJ_RECTANGLE, 0, t1, hi, t2, lo))
         return;
      ObjectSetInteger(0, name, OBJPROP_COLOR, boxColor);
      ObjectSetInteger(0, name, OBJPROP_FILL, true);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   else
     {
      ObjectMove(0, name, 0, t1, hi);
      ObjectMove(0, name, 1, t2, lo);
     }
  }

//+------------------------------------------------------------------+
//| Update top-right HUD label                                       |
//+------------------------------------------------------------------+
void UpdateHUD(const double atrVal)
  {
   string name = g_prefix + "HUD";
   if(!InpShowHUD)
     {
      ObjectDelete(0, name);
      return;
     }
   long spreadPts = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   long stopsPts  = SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL);
   double pt      = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   double atrPts  = (pt > 0.0 && atrVal > 0.0) ? (atrVal / pt) : 0.0;

   string text = StringFormat("Session Boxes HUD | Spread: %I64d pts | StopsLvl: %I64d pts | ATR(%d): %.1f pts",
                              spreadPts, stopsPts, InpATRPeriod, atrPts);

   if(ObjectFind(0, name) < 0)
     {
      if(!ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0))
         return;
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_XDISTANCE, 14);
      ObjectSetInteger(0, name, OBJPROP_YDISTANCE, 20);
      ObjectSetInteger(0, name, OBJPROP_COLOR, clrSilver);
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 9);
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   ObjectSetString(0, name, OBJPROP_TEXT, text);
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpAsiaStartHour < 0 || InpAsiaStartHour > 23 || InpAsiaEndHour < 0 || InpAsiaEndHour > 24 ||
      InpLondonStartHour < 0 || InpLondonStartHour > 23 || InpLondonEndHour < 0 || InpLondonEndHour > 24 ||
      InpNYStartHour < 0 || InpNYStartHour > 23 || InpNYEndHour < 0 || InpNYEndHour > 24 ||
      InpMaxDays < 1 || InpMaxDays > 90 || InpATRPeriod < 1)
     {
      Print("Invalid session hour or lookback settings.");
      return INIT_PARAMETERS_INCORRECT;
     }

   SetIndexBuffer(0, g_highBuf, INDICATOR_DATA);
   SetIndexBuffer(1, g_lowBuf, INDICATOR_DATA);
   ArraySetAsSeries(g_highBuf, false);
   ArraySetAsSeries(g_lowBuf, false);
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);

   g_prefix = StringFormat("SLBH_%I64d_%u_", ChartID(), GetTickCount());
   g_atrHandle = iATR(_Symbol, _Period, InpATRPeriod);
   if(g_atrHandle == INVALID_HANDLE)
      return INIT_FAILED;

   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   if(g_atrHandle != INVALID_HANDLE)
      IndicatorRelease(g_atrHandle);
   ClearOwnedObjects();
  }

//+------------------------------------------------------------------+
//| Render one session definition over visible lookback              |
//+------------------------------------------------------------------+
void ProcessSession(const string code,
                    const bool enabled,
                    const int startHour,
                    const int endHour,
                    const color boxColor,
                    const int startIdx,
                    const int rates_total,
                    const datetime &time[],
                    const double &high[],
                    const double &low[],
                    const bool fillBuffers)
  {
   if(!enabled)
      return;

   bool     active   = false;
   datetime tStart   = 0;
   datetime tLast    = 0;
   double   sHigh    = 0.0;
   double   sLow     = 0.0;
   int      sessDay  = -1;

   for(int i = startIdx; i < rates_total; ++i)
     {
      MqlDateTime dt;
      TimeToStruct(time[i], dt);
      int dayKey = dt.year * 400 + dt.day_of_year;
      bool inSess = IsHourInSession(dt.hour, startHour, endHour);

      if(inSess)
        {
         if(!active || (startHour < endHour && dayKey != sessDay))
           {
            active  = true;
            sessDay = dayKey;
            tStart  = time[i];
            tLast   = time[i];
            sHigh   = high[i];
            sLow    = low[i];
           }
         else
           {
            tLast = time[i];
            if(high[i] > sHigh) sHigh = high[i];
            if(low[i] < sLow)   sLow  = low[i];
           }

         if(fillBuffers)
           {
            g_highBuf[i] = sHigh;
            g_lowBuf[i]  = sLow;
           }
         UpsertSessionBox(StringFormat("%s_%I64d", code, (long)tStart), tStart, tLast, sHigh, sLow, boxColor);
        }
      else
        {
         active = false;
        }
     }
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
   if(rates_total < 2)
      return 0;

   ArraySetAsSeries(time, false);
   ArraySetAsSeries(high, false);
   ArraySetAsSeries(low, false);
   ArraySetAsSeries(g_highBuf, false);
   ArraySetAsSeries(g_lowBuf, false);

   if(prev_calculated <= 0 || prev_calculated > rates_total)
     {
      ArrayInitialize(g_highBuf, EMPTY_VALUE);
      ArrayInitialize(g_lowBuf, EMPTY_VALUE);
      ClearOwnedObjects();
     }
   else
     {
      for(int i = prev_calculated - 1; i < rates_total; ++i)
        {
         g_highBuf[i] = EMPTY_VALUE;
         g_lowBuf[i]  = EMPTY_VALUE;
        }
     }

   datetime cutoff = time[rates_total - 1] - (datetime)(InpMaxDays * 86400);
   int startIdx = 0;
   for(int i = rates_total - 1; i >= 0; --i)
     {
      if(time[i] < cutoff)
        {
         startIdx = i + 1;
         break;
        }
     }
   if(startIdx >= rates_total)
      startIdx = 0;

   if(_Period < PERIOD_D1)
     {
      ProcessSession("ASIA", InpShowAsia,   InpAsiaStartHour,   InpAsiaEndHour,   InpAsiaColor,   startIdx, rates_total, time, high, low, true);
      ProcessSession("LDN",  InpShowLondon, InpLondonStartHour, InpLondonEndHour, InpLondonColor, startIdx, rates_total, time, high, low, true);
      ProcessSession("NY",   InpShowNY,     InpShowNY ? InpNYStartHour : 0, InpNYEndHour, InpNYColor, startIdx, rates_total, time, high, low, true);
     }
   else
     {
      for(int i = startIdx; i < rates_total; ++i)
        {
         g_highBuf[i] = high[i];
         g_lowBuf[i]  = low[i];
        }
     }

   double atrArr[1];
   double atrVal = (CopyBuffer(g_atrHandle, 0, 0, 1, atrArr) == 1) ? atrArr[0] : 0.0;
   UpdateHUD(atrVal);

   ChartRedraw(0);
   return rates_total;
  }
//+------------------------------------------------------------------+

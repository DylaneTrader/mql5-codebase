//+------------------------------------------------------------------+
//|                                             EzoO_Prev_Levels.mq5 |
//|                                Copyright 2026, EzoO Bots |
//|  Previous day high / low / open / close, previous week high/low  |
//|  and today's open, drawn for the last N days with price labels.  |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, EzoO Bots"
#property version   "1.00"
#property description "Previous day high/low/open/close, previous week high/low and today's open."
#property description "Each day gets its own segment, the current day is extended to the right with price labels."
#property indicator_chart_window
#property indicator_plots 0

input group "=== General ==="
input int             InpDays    = 5;            // Days to draw
input bool            InpLabels  = true;         // Show labels with price
input ENUM_LINE_STYLE InpStyle   = STYLE_SOLID;  // Line style
input int             InpWidth   = 1;            // Line width

input group "=== Previous day ==="
input bool  InpPDH  = true;           // Previous day high
input bool  InpPDL  = true;           // Previous day low
input bool  InpPDO  = false;          // Previous day open
input bool  InpPDC  = true;           // Previous day close
input color InpColHigh  = clrNONE;        // High colour (None = auto)
input color InpColLow  = clrNONE;        // Low colour (None = auto)
input color InpColOC  = clrNONE;        // Open / close colour (None = auto)

input group "=== Week / today ==="
input bool  InpPWHL = true;           // Previous week high / low
input color InpColWeek   = clrNONE;        // Week colour (None = auto)
input bool  InpTO   = true;           // Today's open
input color InpColOpen  = clrNONE;        // Today's open colour (None = auto)

string   PFX = "EzPL_";
datetime g_last = 0;

//--- helpers: light / dark chart background and screen DPI scale
bool IsLightBg()
  {
   color bg = (color)ChartGetInteger(0, CHART_COLOR_BACKGROUND);
   uint u = (uint)bg;
   int r = (int)(u & 0xFF), g = (int)((u >> 8) & 0xFF), b = (int)((u >> 16) & 0xFF);
   return((r * 299 + g * 587 + b * 114) / 1000 > 128);
  }
color Pick(const color user, const color onLight, const color onDark)
  {
   if(user != clrNONE) return(user);
   return(IsLightBg() ? onLight : onDark);
  }
int S(const int v)
  {
   double k = TerminalInfoInteger(TERMINAL_SCREEN_DPI) / 96.0;
   if(k < 1.0) k = 1.0;
   return((int)MathRound(v * k));
  }


//+------------------------------------------------------------------+
int OnInit()
  {
   if(_Period >= PERIOD_D1) Print("EzoO Prev Levels: use a timeframe below D1");
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, PFX);
   ChartRedraw();
  }

int OnCalculate(const int rates_total, const int prev_calculated, const int begin, const double &price[])
  {
   if(_Period >= PERIOD_D1) return(rates_total);
   datetime b = iTime(_Symbol, _Period, 0);
   if(prev_calculated == 0 || b != g_last)
     {
      g_last = b;
      DrawAll();
     }
   return(rates_total);
  }

//+------------------------------------------------------------------+
void Level(const string id, const datetime t0, const datetime t1, const bool ray,
           const double p, const color c, const string tag)
  {
   if(p <= 0) return;
   string n = PFX + id;
   if(ObjectFind(0, n) < 0) ObjectCreate(0, n, OBJ_TREND, 0, t0, p, t1, p);
   ObjectSetInteger(0, n, OBJPROP_TIME, 0, t0);
   ObjectSetDouble(0, n, OBJPROP_PRICE, 0, p);
   ObjectSetInteger(0, n, OBJPROP_TIME, 1, t1);
   ObjectSetDouble(0, n, OBJPROP_PRICE, 1, p);
   ObjectSetInteger(0, n, OBJPROP_COLOR, c);
   ObjectSetInteger(0, n, OBJPROP_STYLE, InpStyle);
   ObjectSetInteger(0, n, OBJPROP_WIDTH, InpWidth);
   ObjectSetInteger(0, n, OBJPROP_RAY_RIGHT, ray);
   ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
   ObjectSetInteger(0, n, OBJPROP_BACK, true);

   if(!InpLabels) return;
   string l = n + "_t";
   if(ObjectFind(0, l) < 0) ObjectCreate(0, l, OBJ_TEXT, 0, t0, p);
   ObjectSetInteger(0, l, OBJPROP_TIME, 0, t0);
   ObjectSetDouble(0, l, OBJPROP_PRICE, 0, p);
   ObjectSetInteger(0, l, OBJPROP_ANCHOR, ANCHOR_LEFT_LOWER);
   ObjectSetString(0, l, OBJPROP_TEXT, tag + " " + DoubleToString(p, _Digits));
   ObjectSetInteger(0, l, OBJPROP_COLOR, c);
   ObjectSetInteger(0, l, OBJPROP_FONTSIZE, 8);
   ObjectSetInteger(0, l, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, l, OBJPROP_HIDDEN, true);
  }

//+------------------------------------------------------------------+
void DrawAll()
  {
   ObjectsDeleteAll(0, PFX);
   color cHi = Pick(InpColHigh, clrGreen, clrLimeGreen);
   color cLo = Pick(InpColLow, clrRed, clrTomato);
   color cOC = Pick(InpColOC, clrDimGray, clrGray);
   color cW  = Pick(InpColWeek,  clrBlue, clrDodgerBlue);
   color cTO = Pick(InpColOpen, clrDarkOrange, clrGold);
   int days = MathMax(1, InpDays);
   for(int d = 0; d < days; d++)
     {
      datetime t0 = iTime(_Symbol, PERIOD_D1, d);
      if(t0 == 0) break;
      bool     ray = (d == 0);
      datetime t1  = ray ? t0 + 86400 : iTime(_Symbol, PERIOD_D1, d - 1);
      if(t1 <= t0) t1 = t0 + 86400;
      string sfx = "_" + IntegerToString(d);
      if(InpPDH) Level("pdh" + sfx, t0, t1, ray, iHigh(_Symbol, PERIOD_D1, d + 1),  cHi, "PDH");
      if(InpPDL) Level("pdl" + sfx, t0, t1, ray, iLow(_Symbol, PERIOD_D1, d + 1),   cLo, "PDL");
      if(InpPDO) Level("pdo" + sfx, t0, t1, ray, iOpen(_Symbol, PERIOD_D1, d + 1),  cOC, "PDO");
      if(InpPDC) Level("pdc" + sfx, t0, t1, ray, iClose(_Symbol, PERIOD_D1, d + 1), cOC, "PDC");
      if(InpTO)  Level("to"  + sfx, t0, t1, ray, iOpen(_Symbol, PERIOD_D1, d),      cTO, "Open");
     }
   if(InpPWHL)
     {
      datetime w0 = iTime(_Symbol, PERIOD_W1, 0);
      if(w0 > 0)
        {
         Level("pwh", w0, w0 + 7 * 86400, true, iHigh(_Symbol, PERIOD_W1, 1), cW, "PWH");
         Level("pwl", w0, w0 + 7 * 86400, true, iLow(_Symbol, PERIOD_W1, 1),  cW, "PWL");
        }
     }
   ChartRedraw();
  }
//+------------------------------------------------------------------+

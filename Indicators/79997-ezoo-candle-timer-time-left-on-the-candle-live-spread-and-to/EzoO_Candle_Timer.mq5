//+------------------------------------------------------------------+
//|                                            EzoO_Candle_Timer.mq5 |
//|                                Copyright 2026, EzoO Bots |
//|  Time left on the current candle, live spread and today's range. |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, EzoO Bots"
#property version   "1.00"
#property description "Shows the time left on the current candle, the live spread and today's range."
#property description "Placed next to the current price or in a chart corner. Works on every timeframe."
#property indicator_chart_window
#property indicator_plots 0

enum ENUM_TIMER_POS
  {
   POS_PRICE  = 0,   // Next to the current price
   POS_CORNER = 1    // Fixed chart corner
  };

input ENUM_TIMER_POS   InpPos        = POS_PRICE;          // Position
input ENUM_BASE_CORNER InpCorner     = CORNER_RIGHT_LOWER; // Corner (corner mode)
input bool             InpShowSpread = true;               // Show spread (points)
input bool             InpShowRange  = true;               // Show today's range (points)
input int              InpWarnSec    = 30;                 // Warning colour when fewer seconds are left
input color            InpTextColor      = clrNONE;            // Text colour (None = auto for light/dark chart)
input color            InpWarnColor  = clrOrange;          // Warning colour
input int              InpFontSize   = 9;                  // Font size
input string           InpFont       = "Consolas";         // Font

string PFX = "EzCT_";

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
   EventSetTimer(1);
   Draw();
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0, PFX);
   ChartRedraw();
  }

int OnCalculate(const int rates_total, const int prev_calculated, const int begin, const double &price[])
  {
   Draw();
   return(rates_total);
  }

void OnTimer() { Draw(); }

void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id == CHARTEVENT_CHART_CHANGE) Draw();
  }

//+------------------------------------------------------------------+
string Fmt(long s)
  {
   if(s < 0) s = 0;
   int d = (int)(s / 86400);
   int h = (int)((s % 86400) / 3600);
   int m = (int)((s % 3600) / 60);
   int x = (int)(s % 60);
   if(d > 0) return(StringFormat("%dd %02d:%02d:%02d", d, h, m, x));
   if(h > 0) return(StringFormat("%d:%02d:%02d", h, m, x));
   return(StringFormat("%02d:%02d", m, x));
  }

datetime BarEnd(const datetime open)
  {
   if(_Period == PERIOD_MN1)
     {
      MqlDateTime t; TimeToStruct(open, t);
      t.mon++; if(t.mon > 12) { t.mon = 1; t.year++; }
      t.day = 1; t.hour = 0; t.min = 0; t.sec = 0;
      return(StructToTime(t));
     }
   return(open + PeriodSeconds(_Period));
  }

//+------------------------------------------------------------------+
void Draw()
  {
   datetime open = iTime(_Symbol, _Period, 0);
   if(open == 0) return;
   datetime now  = TimeTradeServer();
   long left = (long)(BarEnd(open) - now);

   string txt;
   bool warn = false;
   if(left < 0 || left > PeriodSeconds(_Period) * 2 + 60)
      txt = "closed";
   else
     {
      txt  = Fmt(left);
      warn = (left <= InpWarnSec);
     }
   if(InpShowSpread)
      txt += "  spr " + IntegerToString(SymbolInfoInteger(_Symbol, SYMBOL_SPREAD));
   if(InpShowRange)
     {
      double hi = iHigh(_Symbol, PERIOD_D1, 0), lo = iLow(_Symbol, PERIOD_D1, 0);
      if(hi > 0 && lo > 0)
         txt += "  rng " + DoubleToString((hi - lo) / _Point, 0);
     }

   string n = PFX + "t";
   color  c = warn ? InpWarnColor : Pick(InpTextColor, clrBlack, clrSilver);

   if(InpPos == POS_PRICE)
     {
      // label on the right edge of the chart, at the height of the current price
      if(ObjectFind(0, n) < 0) ObjectCreate(0, n, OBJ_LABEL, 0, 0, 0);
      double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
      int x = 0, y = 0;
      if(!ChartTimePriceToXY(0, 0, open, bid, x, y)) y = S(20);
      int h = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);
      if(y < S(10)) y = S(10);
      if(h > 0 && y > h - S(10)) y = h - S(10);
      ObjectSetInteger(0, n, OBJPROP_CORNER, CORNER_RIGHT_UPPER);
      ObjectSetInteger(0, n, OBJPROP_ANCHOR, ANCHOR_RIGHT_LOWER);
      ObjectSetInteger(0, n, OBJPROP_XDISTANCE, S(6));
      ObjectSetInteger(0, n, OBJPROP_YDISTANCE, y - S(2));
     }
   else
     {
      if(ObjectFind(0, n) < 0) ObjectCreate(0, n, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, n, OBJPROP_CORNER, InpCorner);
      ENUM_ANCHOR_POINT a = ANCHOR_LEFT_UPPER;
      if(InpCorner == CORNER_RIGHT_UPPER) a = ANCHOR_RIGHT_UPPER;
      if(InpCorner == CORNER_LEFT_LOWER)  a = ANCHOR_LEFT_LOWER;
      if(InpCorner == CORNER_RIGHT_LOWER) a = ANCHOR_RIGHT_LOWER;
      ObjectSetInteger(0, n, OBJPROP_ANCHOR, a);
      ObjectSetInteger(0, n, OBJPROP_XDISTANCE, S(10));
      ObjectSetInteger(0, n, OBJPROP_YDISTANCE, S(10));
     }
   ObjectSetString(0, n, OBJPROP_TEXT, txt);
   ObjectSetString(0, n, OBJPROP_FONT, InpFont);
   ObjectSetInteger(0, n, OBJPROP_FONTSIZE, InpFontSize);
   ObjectSetInteger(0, n, OBJPROP_COLOR, c);
   ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
   ChartRedraw();
  }
//+------------------------------------------------------------------+

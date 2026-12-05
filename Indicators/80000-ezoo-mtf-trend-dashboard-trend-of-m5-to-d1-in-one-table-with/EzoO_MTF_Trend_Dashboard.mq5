//+------------------------------------------------------------------+
//|                                     EzoO_MTF_Trend_Dashboard.mq5 |
//|                                Copyright 2026, EzoO Bots |
//|  Trend of six timeframes in one small table: price vs fast EMA   |
//|  vs slow EMA, plus RSI, and an overall bias.                     |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, EzoO Bots"
#property version   "1.00"
#property description "Multi-timeframe trend table (M5 to D1): price vs fast EMA vs slow EMA, RSI and an overall bias."
#property description "UP = close > fast EMA > slow EMA, DOWN = close < fast EMA < slow EMA, otherwise FLAT."
#property indicator_chart_window
#property indicator_plots 0

input int              InpFast   = 20;                 // Fast EMA period
input int              InpSlow   = 50;                 // Slow EMA period
input int              InpRSI    = 14;                 // RSI period
input bool             InpClosed = true;               // Use the last closed candle (no flicker)
input ENUM_BASE_CORNER InpCorner = CORNER_RIGHT_UPPER; // Corner
input int              InpX      = 10;                 // X offset
input int              InpY      = 20;                 // Y offset
input color            InpUp     = clrLimeGreen;       // UP colour
input color            InpDown   = clrTomato;          // DOWN colour
input color            InpFlat   = clrGray;            // FLAT colour
input color            InpText   = clrSilver;          // Text colour
input color            InpBg     = C'20,20,20';        // Background colour

ENUM_TIMEFRAMES TF[6]   = {PERIOD_M5, PERIOD_M15, PERIOD_M30, PERIOD_H1, PERIOD_H4, PERIOD_D1};
string          TFN[6]  = {"M5", "M15", "M30", "H1", "H4", "D1"};
int             hF[6], hS[6], hR[6];
string          PFX = "EzMT_";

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
   for(int i = 0; i < 6; i++)
     {
      hF[i] = iMA(_Symbol, TF[i], InpFast, 0, MODE_EMA, PRICE_CLOSE);
      hS[i] = iMA(_Symbol, TF[i], InpSlow, 0, MODE_EMA, PRICE_CLOSE);
      hR[i] = iRSI(_Symbol, TF[i], InpRSI, PRICE_CLOSE);
      if(hF[i] == INVALID_HANDLE || hS[i] == INVALID_HANDLE || hR[i] == INVALID_HANDLE)
         return(INIT_FAILED);
     }
   EventSetTimer(2);
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   for(int i = 0; i < 6; i++)
     {
      IndicatorRelease(hF[i]);
      IndicatorRelease(hS[i]);
      IndicatorRelease(hR[i]);
     }
   ObjectsDeleteAll(0, PFX);
   ChartRedraw();
  }

int OnCalculate(const int rates_total, const int prev_calculated, const int begin, const double &price[])
  {
   return(rates_total);
  }

void OnTimer() { Draw(); }

//+------------------------------------------------------------------+
bool One(const int h, const int shift, double &v)
  {
   double b[];
   if(CopyBuffer(h, 0, shift, 1, b) != 1) return(false);
   v = b[0];
   return(true);
  }

void Cell(const string id, const int x, const int y, const string txt, const color c)
  {
   string n = PFX + id;
   if(ObjectFind(0, n) < 0) ObjectCreate(0, n, OBJ_LABEL, 0, 0, 0);
   bool right = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER);
   bool lower = (InpCorner == CORNER_LEFT_LOWER  || InpCorner == CORNER_RIGHT_LOWER);
   ObjectSetInteger(0, n, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, n, OBJPROP_ANCHOR, right ? (lower ? ANCHOR_RIGHT_LOWER : ANCHOR_RIGHT_UPPER)
                                                : (lower ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER));
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, S(x));
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, S(y));
   ObjectSetString(0, n, OBJPROP_TEXT, txt);
   ObjectSetString(0, n, OBJPROP_FONT, "Consolas");
   ObjectSetInteger(0, n, OBJPROP_FONTSIZE, 9);
   ObjectSetInteger(0, n, OBJPROP_COLOR, c);
   ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
  }

void Background(const int w, const int h)
  {
   string n = PFX + "bg";
   if(ObjectFind(0, n) < 0) ObjectCreate(0, n, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   bool right = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER);
   bool lower = (InpCorner == CORNER_LEFT_LOWER  || InpCorner == CORNER_RIGHT_LOWER);
   ObjectSetInteger(0, n, OBJPROP_CORNER, InpCorner);
   // rectangle label is anchored at its top-left, so shift it for right / lower corners
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, S(right ? InpX + w - 4 : InpX - 6));
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, S(lower ? InpY + h - 4 : InpY - 6));
   ObjectSetInteger(0, n, OBJPROP_XSIZE, S(w + 10));
   ObjectSetInteger(0, n, OBJPROP_YSIZE, S(h + 10));
   ObjectSetInteger(0, n, OBJPROP_BGCOLOR, InpBg);
   ObjectSetInteger(0, n, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, n, OBJPROP_COLOR, C'60,60,60');
   ObjectSetInteger(0, n, OBJPROP_BACK, false);
   ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
  }

//+------------------------------------------------------------------+
void Draw()
  {
   int shift = InpClosed ? 1 : 0;
   int rowH = 16, w = 170, h = rowH * 8;
   bool lower = (InpCorner == CORNER_LEFT_LOWER || InpCorner == CORNER_RIGHT_LOWER);
   Background(w, h);

   int ups = 0, downs = 0;
   string lines[8];
   color  cols[8];
   lines[0] = StringFormat("%-4s %-5s %5s", "TF", "TREND", "RSI");
   cols[0]  = InpText;
   for(int i = 0; i < 6; i++)
     {
      double f = 0, s = 0, r = 0;
      double c = iClose(_Symbol, TF[i], shift);
      if(c <= 0 || !One(hF[i], shift, f) || !One(hS[i], shift, s) || !One(hR[i], shift, r))
        {
         lines[i + 1] = StringFormat("%-4s %-5s %5s", TFN[i], "...", "-");
         cols[i + 1]  = InpFlat;
         continue;
        }
      string t = "FLAT"; color col = InpFlat;
      if(c > f && f > s) { t = "UP";   col = InpUp;   ups++;   }
      if(c < f && f < s) { t = "DOWN"; col = InpDown; downs++; }
      lines[i + 1] = StringFormat("%-4s %-5s %5.1f", TFN[i], t, r);
      cols[i + 1]  = col;
     }
   string bias = "MIXED"; color bc = InpFlat;
   if(ups >= 4 && downs == 0)   { bias = "BULLISH"; bc = InpUp;   }
   if(downs >= 4 && ups == 0)   { bias = "BEARISH"; bc = InpDown; }
   lines[7] = "Bias: " + bias + " (" + IntegerToString(ups) + "/" + IntegerToString(downs) + ")";
   cols[7]  = bc;

   for(int k = 0; k < 8; k++)
     {
      int row = lower ? 7 - k : k;
      Cell("r" + IntegerToString(k), InpX, InpY + row * rowH, lines[k], cols[k]);
     }
   ChartRedraw();
  }
//+------------------------------------------------------------------+

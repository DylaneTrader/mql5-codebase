//+------------------------------------------------------------------+
//|                                             EzoO Smart Fibo.mq5  |
//|                                Copyright 2026, Sewak Enterprises |
//|  Two-click Fibonacci: press F (or the button), click the swing   |
//|  start and the swing end. The points snap to the candle high or  |
//|  low and every level gets its own colour and a price label.      |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Sewak Enterprises"
#property version   "1.00"
#property description "Two-click Fibonacci with snap to candle high/low, a colour per level and price labels."
#property description "F or the FIBO button = draw (click start, then end).  D = delete all.  Esc = cancel."
#property indicator_chart_window
#property indicator_plots 0

input group "=== Levels (%, colour) ==="
input double InpL1 = 0.0;    input color InpC1 = clrSilver;
input double InpL2 = 23.6;   input color InpC2 = clrDodgerBlue;
input double InpL3 = 38.2;   input color InpC3 = clrDeepSkyBlue;
input double InpL4 = 50.0;   input color InpC4 = clrGold;
input double InpL5 = 61.8;   input color InpC5 = clrOrange;
input double InpL6 = 78.6;   input color InpC6 = clrOrangeRed;
input double InpL7 = 100.0;  input color InpC7 = clrSilver;
input double InpL8 = 127.2;  input color InpC8 = clrMediumSeaGreen;
input double InpL9 = 161.8;  input color InpC9 = clrLimeGreen;

input group "=== Drawing ==="
input bool            InpSnap      = true;          // Snap clicks to the candle high / low
input bool            InpExtend    = true;          // Extend levels to the right
input ENUM_LINE_STYLE InpStyle     = STYLE_SOLID;   // Level line style
input int             InpWidth     = 1;             // Level line width
input bool            InpShowPrice = true;          // Show price in the level labels

string PFX  = "EzSF_";
int    g_step = 0;          // 0 = idle, 1 = waiting first click, 2 = waiting second click
datetime g_t1 = 0;
double   g_p1 = 0;
int      g_count = 0;
uint     g_armTick = 0;

//+------------------------------------------------------------------+
int OnInit()
  {
   ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, false);
   Button();
   Status("Smart Fibo: press F or FIBO, then click start and end");
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   ObjectDelete(0, PFX + "btn");
   ObjectDelete(0, PFX + "st");
   ChartRedraw();
  }

int OnCalculate(const int rates_total, const int prev_calculated, const int begin, const double &price[])
  {
   return(rates_total);
  }

//+------------------------------------------------------------------+
void Button()
  {
   string n = PFX + "btn";
   if(ObjectFind(0, n) < 0) ObjectCreate(0, n, OBJ_BUTTON, 0, 0, 0);
   ObjectSetInteger(0, n, OBJPROP_CORNER, CORNER_RIGHT_UPPER);
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, 80);
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, 24);
   ObjectSetInteger(0, n, OBJPROP_XSIZE, 64);
   ObjectSetInteger(0, n, OBJPROP_YSIZE, 22);
   ObjectSetString(0, n, OBJPROP_TEXT, "FIBO");
   ObjectSetInteger(0, n, OBJPROP_BGCOLOR, clrGoldenrod);
   ObjectSetInteger(0, n, OBJPROP_COLOR, clrBlack);
   ObjectSetInteger(0, n, OBJPROP_STATE, false);
   ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
  }

void Status(const string s)
  {
   string n = PFX + "st";
   if(ObjectFind(0, n) < 0)
     {
      ObjectCreate(0, n, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, n, OBJPROP_CORNER, CORNER_RIGHT_UPPER);
      ObjectSetInteger(0, n, OBJPROP_ANCHOR, ANCHOR_RIGHT_UPPER);
      ObjectSetInteger(0, n, OBJPROP_XDISTANCE, 12);
      ObjectSetInteger(0, n, OBJPROP_YDISTANCE, 50);
      ObjectSetInteger(0, n, OBJPROP_FONTSIZE, 8);
      ObjectSetInteger(0, n, OBJPROP_COLOR, clrGray);
      ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
     }
   ObjectSetString(0, n, OBJPROP_TEXT, s);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| snap a clicked point to the nearest of the bar's high / low      |
//+------------------------------------------------------------------+
void ClickToPoint(const int x, const int y, datetime &t, double &p)
  {
   int sub = 0;
   ChartXYToTimePrice(0, x, y, sub, t, p);
   if(!InpSnap) return;
   int sh = iBarShift(_Symbol, _Period, t, false);
   if(sh < 0) return;
   double h = iHigh(_Symbol, _Period, sh), l = iLow(_Symbol, _Period, sh);
   t = iTime(_Symbol, _Period, sh);
   p = (MathAbs(p - h) <= MathAbs(p - l)) ? h : l;
  }

//+------------------------------------------------------------------+
void DrawFibo(const datetime t1, const double p1, const datetime t2, const double p2)
  {
   g_count++;
   string n = PFX + "fib" + IntegerToString((long)TimeLocal()) + "_" + IntegerToString(g_count);
   // OBJ_FIBO: 0% at the second point, 100% at the first point (swing start)
   if(!ObjectCreate(0, n, OBJ_FIBO, 0, t1, p1, t2, p2)) return;
   double lv[9] = {InpL1, InpL2, InpL3, InpL4, InpL5, InpL6, InpL7, InpL8, InpL9};
   color  cl[9] = {InpC1, InpC2, InpC3, InpC4, InpC5, InpC6, InpC7, InpC8, InpC9};
   int dg = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   ObjectSetInteger(0, n, OBJPROP_LEVELS, 9);
   for(int i = 0; i < 9; i++)
     {
      double v = lv[i] / 100.0;
      ObjectSetDouble(0, n, OBJPROP_LEVELVALUE, i, v);
      ObjectSetInteger(0, n, OBJPROP_LEVELCOLOR, i, cl[i]);
      ObjectSetInteger(0, n, OBJPROP_LEVELSTYLE, i, InpStyle);
      ObjectSetInteger(0, n, OBJPROP_LEVELWIDTH, i, InpWidth);
      double price = p2 + (p1 - p2) * v;
      string txt = DoubleToString(lv[i], 1) + "%";
      if(InpShowPrice) txt += "  " + DoubleToString(price, dg);
      ObjectSetString(0, n, OBJPROP_LEVELTEXT, i, txt);
     }
   ObjectSetInteger(0, n, OBJPROP_COLOR, clrDimGray);
   ObjectSetInteger(0, n, OBJPROP_RAY_RIGHT, InpExtend);
   ObjectSetInteger(0, n, OBJPROP_SELECTABLE, true);
   ChartRedraw();
  }

void DeleteAll()
  {
   for(int i = ObjectsTotal(0, 0, OBJ_FIBO) - 1; i >= 0; i--)
     {
      string n = ObjectName(0, i, 0, OBJ_FIBO);
      if(StringFind(n, PFX + "fib") == 0) ObjectDelete(0, n);
     }
   ChartRedraw();
  }

void Arm()
  {
   g_step = 1;
   g_armTick = GetTickCount();
   ObjectSetInteger(0, PFX + "btn", OBJPROP_STATE, true);
   Status("Click the swing START (100%)");
  }

void Disarm(const string msg)
  {
   g_step = 0;
   ObjectSetInteger(0, PFX + "btn", OBJPROP_STATE, false);
   Status(msg);
  }

//+------------------------------------------------------------------+
bool OnButton(const int x, const int y)
  {
   int w = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
   return(x >= w - 100 && y <= 60);
  }

//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id == CHARTEVENT_OBJECT_CLICK && sparam == PFX + "btn")
     {
      if(g_step == 0) Arm(); else Disarm("Cancelled");
      return;
     }
   if(id == CHARTEVENT_KEYDOWN)
     {
      if(lparam == 'F') { Arm(); return; }
      if(lparam == 'D') { DeleteAll(); Disarm("All Smart Fibo drawings deleted"); return; }
      if(lparam == 27)  { Disarm("Cancelled"); return; }
     }
   if(id == CHARTEVENT_CLICK && g_step > 0)
     {
      if(OnButton((int)lparam, (int)dparam) || GetTickCount() - g_armTick < 300) return;   // the button click itself
      datetime t; double p;
      ClickToPoint((int)lparam, (int)dparam, t, p);
      if(t == 0 || p <= 0) return;
      if(g_step == 1)
        {
         g_t1 = t; g_p1 = p; g_step = 2;
         Status("Now click the swing END (0%)");
        }
      else
        {
         if(t == g_t1 && p == g_p1) return;
         DrawFibo(g_t1, g_p1, t, p);
         Disarm("Done - press F to draw another, D to delete all");
        }
     }
  }
//+------------------------------------------------------------------+

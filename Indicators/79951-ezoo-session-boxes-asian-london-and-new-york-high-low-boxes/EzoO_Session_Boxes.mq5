//+------------------------------------------------------------------+
//|                                          EzoO Session Boxes.mq5  |
//|                                Copyright 2026, Sewak Enterprises |
//|  Draws Asian, London and New York session boxes (high / low) for |
//|  the last N days. Session hours are set in GMT; the broker's GMT |
//|  offset is detected automatically on live charts.                |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Sewak Enterprises"
#property version   "1.00"
#property description "Asian / London / New York session high-low boxes for the last N days."
#property description "Session hours in GMT, broker offset detected automatically (or set manually)."
#property indicator_chart_window
#property indicator_plots 0

input group "=== General ==="
input int   InpDays       = 10;     // Days to draw
input bool  InpAutoOffset = true;   // Detect broker GMT offset automatically (live charts)
input int   InpManualGMT  = 2;      // Broker GMT offset if auto is off / in the tester (hours)
input bool  InpFill       = true;   // Fill the boxes
input bool  InpLabels     = true;   // Show session name and range

input group "=== Asian session (GMT) ==="
input bool  InpAsia       = true;   // Show Asian session
input int   InpAsiaStart  = 0;      // Start hour (GMT)
input int   InpAsiaEnd    = 8;      // End hour (GMT)
input color InpAsiaColor  = C'22,38,66';

input group "=== London session (GMT) ==="
input bool  InpLon        = true;   // Show London session
input int   InpLonStart   = 7;      // Start hour (GMT)
input int   InpLonEnd     = 16;     // End hour (GMT)
input color InpLonColor   = C'18,56,36';

input group "=== New York session (GMT) ==="
input bool  InpNY         = true;   // Show New York session
input int   InpNYStart    = 12;     // Start hour (GMT)
input int   InpNYEnd      = 21;     // End hour (GMT)
input color InpNYColor    = C'66,30,22';

string PFX = "EzSB_";
datetime g_lastBar = 0;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(_Period >= PERIOD_D1) Print("EzoO Session Boxes: use a timeframe below D1");
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, PFX);
   ChartRedraw();
  }

int BrokerOffsetHours()
  {
   if(!InpAutoOffset || MQLInfoInteger(MQL_TESTER)) return(InpManualGMT);
   long diff = (long)(TimeTradeServer() - TimeGMT());
   return((int)MathRound(diff / 3600.0));
  }

//+------------------------------------------------------------------+
void DrawSession(const string tag, const datetime day0Gmt, const int hs, const int he, const color c, const int off)
  {
   datetime gs = day0Gmt + hs * 3600;
   datetime ge = day0Gmt + (he > hs ? he : he + 24) * 3600;
   datetime ts = gs + off * 3600;        // to server time
   datetime te = ge + off * 3600;
   datetime nowSrv = TimeCurrent();
   if(ts > nowSrv) return;
   datetime tEnd = (te > nowSrv) ? nowSrv : te;

   int i1 = iBarShift(_Symbol, _Period, ts, false);
   int i2 = iBarShift(_Symbol, _Period, tEnd, false);
   if(i1 < 0 || i2 < 0) return;
   if(iTime(_Symbol, _Period, i1) < ts && i1 > 0) i1--;   // first bar inside the session
   if(i1 < i2) return;
   int cnt = i1 - i2 + 1;
   int hiI = iHighest(_Symbol, _Period, MODE_HIGH, cnt, i2);
   int loI = iLowest(_Symbol, _Period, MODE_LOW, cnt, i2);
   if(hiI < 0 || loI < 0) return;
   double hi = iHigh(_Symbol, _Period, hiI), lo = iLow(_Symbol, _Period, loI);

   string n = PFX + tag + TimeToString(day0Gmt, TIME_DATE);
   if(ObjectFind(0, n) < 0) ObjectCreate(0, n, OBJ_RECTANGLE, 0, ts, hi, te, lo);
   ObjectSetInteger(0, n, OBJPROP_TIME, 0, ts);
   ObjectSetDouble(0, n, OBJPROP_PRICE, 0, hi);
   ObjectSetInteger(0, n, OBJPROP_TIME, 1, te);
   ObjectSetDouble(0, n, OBJPROP_PRICE, 1, lo);
   ObjectSetInteger(0, n, OBJPROP_COLOR, c);
   ObjectSetInteger(0, n, OBJPROP_FILL, InpFill);
   ObjectSetInteger(0, n, OBJPROP_BACK, true);
   ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);

   if(InpLabels)
     {
      string l = n + "_t";
      if(ObjectFind(0, l) < 0) ObjectCreate(0, l, OBJ_TEXT, 0, ts, hi);
      ObjectSetInteger(0, l, OBJPROP_TIME, 0, ts);
      ObjectSetDouble(0, l, OBJPROP_PRICE, 0, hi);
      ObjectSetInteger(0, l, OBJPROP_ANCHOR, ANCHOR_LEFT_LOWER);
      ObjectSetInteger(0, l, OBJPROP_COLOR, clrSilver);
      ObjectSetInteger(0, l, OBJPROP_FONTSIZE, 7);
      ObjectSetInteger(0, l, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, l, OBJPROP_HIDDEN, true);
      double pts = (hi - lo) / SymbolInfoDouble(_Symbol, SYMBOL_POINT);
      ObjectSetString(0, l, OBJPROP_TEXT, tag + " " + DoubleToString(pts, 0) + " pts");
     }
  }

void DrawAll()
  {
   int off = BrokerOffsetHours();
   datetime nowGmt = TimeCurrent() - off * 3600;
   datetime today0 = nowGmt - (nowGmt % 86400);
   for(int d = 0; d < InpDays + 3; d++)
     {
      datetime day0 = today0 - d * 86400;
      MqlDateTime s; TimeToStruct(day0, s);
      if(s.day_of_week == 0 || s.day_of_week == 6) continue;
      if(InpAsia) DrawSession("Asia ",   day0, InpAsiaStart, InpAsiaEnd, InpAsiaColor, off);
      if(InpLon)  DrawSession("London ", day0, InpLonStart,  InpLonEnd,  InpLonColor,  off);
      if(InpNY)   DrawSession("NY ",     day0, InpNYStart,   InpNYEnd,   InpNYColor,   off);
     }
   ChartRedraw();
  }

int OnCalculate(const int rates_total, const int prev_calculated, const int begin, const double &price[])
  {
   if(_Period >= PERIOD_D1) return(rates_total);
   datetime b = iTime(_Symbol, _Period, 0);
   if(prev_calculated == 0 || b != g_lastBar)
     {
      g_lastBar = b;
      DrawAll();
     }
   return(rates_total);
  }
//+------------------------------------------------------------------+

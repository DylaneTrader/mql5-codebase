//+------------------------------------------------------------------+
//|                                          Round_Number_Levels.mq5 |
//|  Auto-scaled round-number (psychological) levels with a          |
//|  distance panel. Works on any symbol: gold, oil, forex, indices. |
//+------------------------------------------------------------------+
#property copyright "Teddy Meyn"
#property link      "https://www.mql5.com/en/users/teddymeyn"
#property version   "1.00"
#property description "Round-number levels whose step scales to the symbol's daily ATR."
#property description "Major, half and quarter levels, nearest-level panel, optional cross alerts."
#property description "Information only: it does not trade."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//--- how the major step is chosen
enum ENUM_STEP_MODE
  {
   STEP_AUTO_ATR = 0, // Auto (from daily ATR)
   STEP_MANUAL   = 1  // Manual (price step below)
  };

//--- which levels raise an alert when price crosses them
enum ENUM_ALERT_LEVEL
  {
   ALERT_OFF     = 0, // Off
   ALERT_MAJOR   = 1, // Major levels only
   ALERT_HALF    = 2, // Major + half levels
   ALERT_ALL     = 3  // All drawn levels
  };

input group "Step"
input ENUM_STEP_MODE InpStepMode     = STEP_AUTO_ATR; // Step mode
input double         InpManualStep   = 0.0;           // Manual major step in price (e.g. 100 for gold, 0.01 for EURUSD)
input int            InpAtrPeriod    = 14;            // Daily ATR period (auto mode)
input double         InpAtrMultiple  = 0.75;          // Major step >= ATR x this (auto mode)

input group "Levels"
input int    InpLevelsEachSide = 4;                 // Major levels above and below price
input bool   InpShowHalf       = true;              // Show half levels
input bool   InpShowQuarter    = false;             // Show quarter levels
input color  InpMajorColor     = C'255,193,7';      // Major level colour
input color  InpHalfColor      = C'120,144,156';    // Half level colour
input color  InpQuarterColor   = C'69,90,100';      // Quarter level colour
input int    InpMajorWidth     = 2;                 // Major line width
input bool   InpShowLabels     = true;              // Show price labels on the right
input bool   InpLinesInBack    = true;              // Draw lines behind candles

input group "Panel"
input bool             InpShowPanel   = true;              // Show info panel
input ENUM_BASE_CORNER InpCorner      = CORNER_LEFT_UPPER; // Panel corner
input int              InpX           = 10;                // Panel X offset
input int              InpY           = 25;                // Panel Y offset
input int              InpFontSize    = 9;                 // Panel font size
input color            InpPanelBg     = C'22,27,34';       // Panel background
input color            InpPanelBorder = C'60,68,80';       // Panel border
input color            InpPanelText   = C'201,209,217';    // Panel text

input group "Alerts"
input ENUM_ALERT_LEVEL InpAlertLevel  = ALERT_OFF; // Alert when price crosses
input bool             InpAlertPopup  = true;      // Popup alert
input bool             InpAlertPush   = false;     // Push notification

//--- globals
const string PFX = "RNL_";          // object name prefix
int     g_atr = INVALID_HANDLE;     // daily ATR handle (auto mode)
double  g_step = 0.0;               // current major step
double  g_drawnLo = 0.0, g_drawnHi = 0.0; // price band covered by drawn lines
double  g_lastBid = 0.0;            // for cross detection
datetime g_lastAlertBar = 0;
double  g_lastAlertLevel = 0.0;

//+------------------------------------------------------------------+
//| Smallest "nice" number (1, 2.5, 5 x 10^k) that is >= x           |
//+------------------------------------------------------------------+
double NiceCeil(double x)
  {
   if(x <= 0.0) return 0.0;
   double p = MathPow(10.0, MathFloor(MathLog10(x)));
   double m[] = {1.0, 2.5, 5.0, 10.0};   // classic 00 / 25 / 50 steps
   for(int i = 0; i < ArraySize(m); i++)
      if(m[i] * p >= x * (1.0 - 1e-9)) return m[i] * p;
   return 10.0 * p;
  }

//+------------------------------------------------------------------+
//| Daily ATR in price (0 if not ready)                              |
//+------------------------------------------------------------------+
double DailyAtr()
  {
   if(g_atr == INVALID_HANDLE) return 0.0;
   double v[];
   if(CopyBuffer(g_atr, 0, 1, 1, v) != 1) return 0.0;   // last completed day
   return v[0];
  }

//+------------------------------------------------------------------+
//| Major step in price for the current mode                         |
//+------------------------------------------------------------------+
double ComputeStep()
  {
   if(InpStepMode == STEP_MANUAL)
      return (InpManualStep > 0.0 ? InpManualStep : 0.0);
   double atr = DailyAtr();
   if(atr <= 0.0) return 0.0;
   return NiceCeil(atr * MathMax(0.1, InpAtrMultiple));
  }

//+------------------------------------------------------------------+
//| Text with enough decimals to show the step cleanly               |
//+------------------------------------------------------------------+
string Px(double v)
  {
   return DoubleToString(v, _Digits);
  }

//+------------------------------------------------------------------+
//| Level kind: 0 major, 1 half, 2 quarter                           |
//+------------------------------------------------------------------+
int LevelKind(int quarterIndex)
  {
   int r = ((quarterIndex % 4) + 4) % 4;
   if(r == 0) return 0;
   if(r == 2) return 1;
   return 2;
  }

//+------------------------------------------------------------------+
//| Draw one horizontal level with an optional label                 |
//+------------------------------------------------------------------+
void DrawLevel(double price, int kind)
  {
   string name = PFX + "L_" + Px(price);
   color  clr  = (kind == 0 ? InpMajorColor : kind == 1 ? InpHalfColor : InpQuarterColor);
   ENUM_LINE_STYLE st = (kind == 0 ? STYLE_SOLID : kind == 1 ? STYLE_DASH : STYLE_DOT);
   int    w    = (kind == 0 ? MathMax(1, InpMajorWidth) : 1);
   if(ObjectFind(0, name) < 0) ObjectCreate(0, name, OBJ_HLINE, 0, 0, price);
   ObjectSetDouble(0, name, OBJPROP_PRICE, price);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_STYLE, st);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, w);
   ObjectSetInteger(0, name, OBJPROP_BACK, InpLinesInBack);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   ObjectSetString(0, name, OBJPROP_TOOLTIP, (kind == 0 ? "Major " : kind == 1 ? "Half " : "Quarter ") + Px(price));
  }

//+------------------------------------------------------------------+
//| Price labels sit just right of the newest bar                    |
//+------------------------------------------------------------------+
void UpdateLabels(datetime t0)
  {
   if(!InpShowLabels) return;
   datetime tl = t0 + (datetime)PeriodSeconds() * 2;
   int total = ObjectsTotal(0, 0, OBJ_HLINE);
   for(int i = total - 1; i >= 0; i--)
     {
      string ln = ObjectName(0, i, 0, OBJ_HLINE);
      if(StringFind(ln, PFX + "L_") != 0) continue;
      double p = ObjectGetDouble(0, ln, OBJPROP_PRICE);
      string tn = PFX + "T_" + StringSubstr(ln, StringLen(PFX) + 2);
      if(ObjectFind(0, tn) < 0) ObjectCreate(0, tn, OBJ_TEXT, 0, tl, p);
      ObjectSetInteger(0, tn, OBJPROP_TIME, 0, tl);
      ObjectSetDouble(0, tn, OBJPROP_PRICE, 0, p);
      ObjectSetString(0, tn, OBJPROP_TEXT, Px(p));
      ObjectSetString(0, tn, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, tn, OBJPROP_FONTSIZE, 8);
      ObjectSetInteger(0, tn, OBJPROP_COLOR, (color)ObjectGetInteger(0, ln, OBJPROP_COLOR));
      ObjectSetInteger(0, tn, OBJPROP_ANCHOR, ANCHOR_LEFT_LOWER);
      ObjectSetInteger(0, tn, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, tn, OBJPROP_HIDDEN, true);
     }
  }

//+------------------------------------------------------------------+
//| Rebuild all lines around the given price                         |
//+------------------------------------------------------------------+
void RebuildLines(double price)
  {
   ObjectsDeleteAll(0, PFX + "L_");
   ObjectsDeleteAll(0, PFX + "T_");
   if(g_step <= 0.0) return;
   double q = g_step / 4.0;
   long   base = (long)MathFloor(price / g_step);
   int    n = MathMax(1, InpLevelsEachSide);
   for(long k = (base - n + 1) * 4; k <= (base + n) * 4; k++)
     {
      int kind = LevelKind((int)(k % 4));
      if(kind == 1 && !InpShowHalf) continue;
      if(kind == 2 && !InpShowQuarter) continue;
      DrawLevel(NormalizeDouble(k * q, _Digits), kind);
     }
   g_drawnLo = (base - n + 1) * g_step;
   g_drawnHi = (base + n) * g_step;
  }

//+------------------------------------------------------------------+
//| Panel helpers                                                    |
//+------------------------------------------------------------------+
void PanelLine(int row, string text)
  {
   string name = PFX + "P_" + IntegerToString(row);
   if(ObjectFind(0, name) < 0) ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
   int lh = (int)MathRound(InpFontSize * 1.9);
   ObjectSetInteger(0, name, OBJPROP_CORNER, InpCorner);
   bool right = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER);
   bool lower = (InpCorner == CORNER_LEFT_LOWER || InpCorner == CORNER_RIGHT_LOWER);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, right ? (lower ? ANCHOR_RIGHT_LOWER : ANCHOR_RIGHT_UPPER)
                                                    : (lower ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER));
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, InpX + 8);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, lower ? InpY + 8 + (7 - row) * lh : InpY + 6 + row * lh);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpFontSize);
   ObjectSetInteger(0, name, OBJPROP_COLOR, row == 0 ? InpMajorColor : InpPanelText);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
  }

void PanelBox(int rows)
  {
   string name = PFX + "P_bg";
   if(ObjectFind(0, name) < 0) ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   int lh = (int)MathRound(InpFontSize * 1.9);
   int w  = (int)MathRound(InpFontSize * 30);
   int h  = rows * lh + 12;
   bool right = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER);
   bool lower = (InpCorner == CORNER_LEFT_LOWER || InpCorner == CORNER_RIGHT_LOWER);
   ObjectSetInteger(0, name, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, right ? InpX + w : InpX);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, lower ? InpY + h : InpY);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, InpPanelBg);
   ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, name, OBJPROP_COLOR, InpPanelBorder);
   ObjectSetInteger(0, name, OBJPROP_BACK, false);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
  }

//+------------------------------------------------------------------+
//| Distance text: price, points and % of daily ATR                  |
//+------------------------------------------------------------------+
string DistText(double d, double atr)
  {
   string s = DoubleToString(d, _Digits) + "  (" + DoubleToString(d / _Point, 0) + " pts";
   if(atr > 0.0) s += ", " + DoubleToString(100.0 * d / atr, 0) + "% ATR";
   return s + ")";
  }

void UpdatePanel(double bid)
  {
   if(!InpShowPanel) return;
   double atr = DailyAtr();
   PanelBox(8);
   PanelLine(0, "Round Number Levels  " + _Symbol);
   if(g_step <= 0.0)
     {
      PanelLine(1, InpStepMode == STEP_MANUAL ? "Set a manual step > 0" : "Waiting for daily history...");
      for(int r = 2; r < 8; r++) PanelLine(r, " ");
      return;
     }
   double minor = g_step / (InpShowQuarter ? 4.0 : InpShowHalf ? 2.0 : 1.0);
   double up  = MathCeil(bid / g_step) * g_step;  if(up - bid < _Point * 0.5) up += g_step;
   double dn  = MathFloor(bid / g_step) * g_step;
   double upm = MathCeil(bid / minor) * minor;     if(upm - bid < _Point * 0.5) upm += minor;
   double dnm = MathFloor(bid / minor) * minor;
   //--- levels touched inside today's range
   double dh = iHigh(_Symbol, PERIOD_D1, 0), dl = iLow(_Symbol, PERIOD_D1, 0);
   int crossed = 0;
   if(dh > 0.0 && dl > 0.0)
      crossed = (int)(MathFloor(dh / g_step) - MathCeil(dl / g_step) + 1);
   PanelLine(1, "Major step : " + Px(g_step) + (InpStepMode == STEP_AUTO_ATR && atr > 0.0 ?
             "  (D1 ATR " + Px(atr) + ")" : "  (manual)"));
   PanelLine(2, "Major above: " + Px(up));
   PanelLine(3, "  distance : " + DistText(up - bid, atr));
   PanelLine(4, "Major below: " + Px(dn));
   PanelLine(5, "  distance : " + DistText(bid - dn, atr));
   PanelLine(6, "Next minor : " + Px(upm) + " / " + Px(dnm));
   PanelLine(7, "Majors in today's range: " + IntegerToString(MathMax(0, crossed)));
  }

//+------------------------------------------------------------------+
//| Cross alerts                                                      |
//+------------------------------------------------------------------+
void CheckCross(double bid)
  {
   if(InpAlertLevel == ALERT_OFF || g_step <= 0.0) { g_lastBid = bid; return; }
   if(g_lastBid <= 0.0) { g_lastBid = bid; return; }
   double unit = g_step / (InpAlertLevel == ALERT_MAJOR ? 1.0 : InpAlertLevel == ALERT_HALF ? 2.0 : (InpShowQuarter ? 4.0 : 2.0));
   double lo = MathMin(g_lastBid, bid), hi = MathMax(g_lastBid, bid);
   double lvl = MathCeil(lo / unit) * unit;
   if(lvl > lo && lvl <= hi && !(lvl == g_lastAlertLevel && iTime(_Symbol, _Period, 0) == g_lastAlertBar))
     {
      string msg = StringFormat("%s crossed %s level %s (%s)", _Symbol,
                                MathAbs(MathRound(lvl / g_step) * g_step - lvl) < _Point * 0.5 ? "major" : "round",
                                Px(lvl), bid > g_lastBid ? "up" : "down");
      if(InpAlertPopup) Alert(msg);
      if(InpAlertPush)  SendNotification(msg);
      g_lastAlertLevel = lvl;
      g_lastAlertBar   = iTime(_Symbol, _Period, 0);
     }
   g_lastBid = bid;
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpStepMode == STEP_AUTO_ATR)
     {
      g_atr = iATR(_Symbol, PERIOD_D1, MathMax(1, InpAtrPeriod));
      if(g_atr == INVALID_HANDLE)
        {
         Print("Round Number Levels: cannot create daily ATR, error ", GetLastError());
         return INIT_FAILED;
        }
     }
   IndicatorSetString(INDICATOR_SHORTNAME, "Round Number Levels");
   g_step = 0.0; g_drawnLo = 0.0; g_drawnHi = 0.0; g_lastBid = 0.0;
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, PFX);
   if(g_atr != INVALID_HANDLE) IndicatorRelease(g_atr);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[], const double &high[],
                const double &low[], const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   if(rates_total < 2) return 0;
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   if(bid <= 0.0) bid = close[rates_total - 1];
   //--- recompute the step (cheap); rebuild lines only when step changes
   //--- or price nears the edge of the drawn band
   double st = ComputeStep();
   bool rebuild = (prev_calculated == 0) || (st != g_step);
   double edge = (InpLevelsEachSide > 1 ? g_step : 0.0);
   if(g_step > 0.0 && (bid < g_drawnLo + edge || bid > g_drawnHi - edge)) rebuild = true;
   g_step = st;
   if(rebuild) RebuildLines(bid);
   UpdateLabels(time[rates_total - 1]);
   UpdatePanel(bid);
   CheckCross(bid);
   ChartRedraw();
   return rates_total;
  }
//+------------------------------------------------------------------+

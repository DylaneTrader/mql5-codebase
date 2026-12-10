//+------------------------------------------------------------------+
//|                                      Market_Structure_Swings.mq5 |
//|  Confirmed swing highs/lows labelled HH / HL / LH / LL, break of |
//|  structure (BOS) and trend-change (CHoCH) marks, structure state |
//|  and a small info panel. Information only: it never trades.      |
//+------------------------------------------------------------------+
#property copyright "Teddy Meyn"
#property link      "https://www.mql5.com/en/users/teddymeyn"
#property version   "1.00"
#property description "Confirmed fractal swings labelled HH / HL / LH / LL with optional ATR size filter."
#property description "Break-of-structure (BOS) and trend-change (CHoCH) marks, Bullish/Bearish/Neutral state, info panel."
#property description "Swings confirm after N right bars and never repaint afterwards. Information only: it does not trade."
#property indicator_chart_window
#property indicator_buffers 5
#property indicator_plots   4

//--- plot 0: confirmed swing highs (dot above the high)
#property indicator_label1  "Swing high"
#property indicator_type1   DRAW_ARROW
#property indicator_color1  C'239,83,80'
#property indicator_width1  1
//--- plot 1: confirmed swing lows (dot below the low)
#property indicator_label2  "Swing low"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  C'38,166,154'
#property indicator_width2  1
//--- plot 2: structure state per bar (+1 bullish, -1 bearish, 0 neutral) - Data Window / iCustom only
#property indicator_label3  "Structure state"
#property indicator_type3   DRAW_NONE
//--- plot 3: break event on the bar (+1 bull BOS, -1 bear BOS, +2 bull CHoCH, -2 bear CHoCH, 0 none)
#property indicator_label4  "Break event"
#property indicator_type4   DRAW_NONE

//--- inputs ---------------------------------------------------------
input group "Swing detection"
input int    InpLeftBars      = 5;     // Left bars (swing must exceed this many bars before it)
input int    InpRightBars     = 5;     // Right bars (confirmation delay in bars)
input bool   InpUseAtrFilter  = true;  // Filter small swings by ATR
input int    InpAtrPeriod     = 14;    // ATR period
input double InpMinSwingAtr   = 0.5;   // Minimum swing leg size in ATR multiples
input int    InpBarsToCalc    = 3000;  // Bars to calculate (0 = all history)

input group "Display"
input bool   InpShowLabels    = true;              // Show HH / HL / LH / LL labels
input bool   InpShowBos       = true;              // Show BOS lines
input bool   InpShowChoch     = true;              // Show CHoCH (trend change) lines
input int    InpLabelFontSize = 8;                 // Label font size
input color  InpBullColor     = C'38,166,154';     // Bullish colour (HH, HL, bullish breaks)
input color  InpBearColor     = C'239,83,80';      // Bearish colour (LH, LL, bearish breaks)
input color  InpChochColor    = C'255,193,7';      // CHoCH line colour

input group "Panel"
input bool             InpShowPanel   = true;              // Show info panel
input ENUM_BASE_CORNER InpCorner      = CORNER_LEFT_UPPER; // Panel corner
input int              InpX           = 10;                // Panel X offset
input int              InpY           = 25;                // Panel Y offset
input int              InpFontSize    = 9;                 // Panel font size
input color            InpPanelBg     = C'22,27,34';       // Panel background
input color            InpPanelBorder = C'60,68,80';       // Panel border
input color            InpPanelText   = C'201,209,217';    // Panel text

input group "Alerts (closed bars only)"
input bool   InpAlertBos      = false; // Alert on BOS
input bool   InpAlertChoch    = false; // Alert on trend change (CHoCH)
input bool   InpAlertPopup    = true;  // Popup alert
input bool   InpAlertPush     = false; // Push notification

//--- buffers --------------------------------------------------------
double BufHigh[];      // swing high price at the pivot bar
double BufLow[];       // swing low price at the pivot bar
double BufState[];     // +1 / -1 / 0
double BufEvent[];     // break event code
double BufAtr[];       // internal Wilder ATR

//--- constants and state --------------------------------------------
const string PFX = "MSS_";      // prefix of every chart object we create
const int    PANEL_ROWS = 6;

int      g_left, g_right, g_atrPer;   // validated inputs
int      g_nextBar   = 0;             // next closed bar to process (non-series index)
bool     g_live      = false;         // true after the first full history pass
int      g_state     = 0;             // +1 bullish, -1 bearish, 0 neutral

double   g_lastHigh  = 0.0, g_lastLow  = 0.0;   // last confirmed swing prices
int      g_lastHighBar = -1, g_lastLowBar = -1; // their bar indices
datetime g_lastHighTime = 0, g_lastLowTime = 0;
bool     g_highBroken = true, g_lowBroken = true; // each swing can be broken only once
int      g_lastSwingBar = -1;         // most recent accepted swing of either type
int      g_lastBreakBar = -1;         // bar of the most recent BOS / CHoCH
int      g_lastBreakCode = 0;
datetime g_lastAlertTime = 0;

//+------------------------------------------------------------------+
//| Reset all calculation state (full recalculation)                 |
//+------------------------------------------------------------------+
void ResetState()
  {
   g_nextBar = 0; g_live = false; g_state = 0;
   g_lastHigh = g_lastLow = 0.0;
   g_lastHighBar = g_lastLowBar = -1;
   g_lastHighTime = g_lastLowTime = 0;
   g_highBroken = g_lowBroken = true;
   g_lastSwingBar = -1;
   g_lastBreakBar = -1; g_lastBreakCode = 0;
   ObjectsDeleteAll(0, PFX);
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   g_left   = MathMax(1, InpLeftBars);
   g_right  = MathMax(1, InpRightBars);
   g_atrPer = MathMax(1, InpAtrPeriod);

   SetIndexBuffer(0, BufHigh,  INDICATOR_DATA);
   SetIndexBuffer(1, BufLow,   INDICATOR_DATA);
   SetIndexBuffer(2, BufState, INDICATOR_DATA);
   SetIndexBuffer(3, BufEvent, INDICATOR_DATA);
   SetIndexBuffer(4, BufAtr,   INDICATOR_CALCULATIONS);
   ArraySetAsSeries(BufHigh, false);  ArraySetAsSeries(BufLow, false);
   ArraySetAsSeries(BufState, false); ArraySetAsSeries(BufEvent, false);
   ArraySetAsSeries(BufAtr, false);

   PlotIndexSetInteger(0, PLOT_ARROW, 159);        // small dot
   PlotIndexSetInteger(1, PLOT_ARROW, 159);
   // dots sit just outside the candle, or outside the HH/HL/LH/LL label when labels are shown
   int shift = InpShowLabels ? MathMax(6, InpLabelFontSize) * 2 + 3 : 6;
   PlotIndexSetInteger(0, PLOT_ARROW_SHIFT, -shift); // above the high
   PlotIndexSetInteger(1, PLOT_ARROW_SHIFT,  shift); // below the low
   for(int p = 0; p < 4; p++)
      PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, InpBearColor);
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, InpBullColor);

   IndicatorSetString(INDICATOR_SHORTNAME,
                      StringFormat("Market Structure Swings (%d/%d)", g_left, g_right));
   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);
   ResetState();
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, PFX);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Object helpers                                                   |
//+------------------------------------------------------------------+
void DrawText(const string name, datetime t, double price, const string txt,
              color clr, ENUM_ANCHOR_POINT anchor, int size)
  {
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_TEXT, 0, t, price);
   else
      ObjectMove(0, name, 0, t, price);
   ObjectSetString(0, name, OBJPROP_TEXT, txt);
   ObjectSetString(0, name, OBJPROP_FONT, "Arial");
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, size);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
  }

void DrawSegment(const string name, datetime t1, datetime t2, double price,
                 color clr, ENUM_LINE_STYLE style)
  {
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_TREND, 0, t1, price, t2, price);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_STYLE, style);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
   ObjectSetInteger(0, name, OBJPROP_RAY_LEFT, false);
   ObjectSetInteger(0, name, OBJPROP_BACK, true);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
  }

//+------------------------------------------------------------------+
//| Wilder ATR, incremental (non-series arrays)                      |
//+------------------------------------------------------------------+
void CalcAtr(const int from, const int rates_total, const double &high[],
             const double &low[], const double &close[])
  {
   for(int i = from; i < rates_total; i++)
     {
      double tr = (i == 0) ? high[i] - low[i]
                  : MathMax(high[i], close[i-1]) - MathMin(low[i], close[i-1]);
      if(i < g_atrPer)
        {
         // simple average while there are fewer bars than the period
         double prev = (i == 0) ? 0.0 : BufAtr[i-1];
         BufAtr[i] = (prev * i + tr) / (i + 1);
        }
      else
         BufAtr[i] = (BufAtr[i-1] * (g_atrPer - 1) + tr) / g_atrPer;
     }
  }

//+------------------------------------------------------------------+
//| Pivot tests: strictly above the left bars, not exceeded on right |
//+------------------------------------------------------------------+
bool IsPivotHigh(const int p, const double &high[])
  {
   for(int k = 1; k <= g_left; k++)  if(high[p-k] >= high[p]) return false;
   for(int k = 1; k <= g_right; k++) if(high[p+k] >  high[p]) return false;
   return true;
  }
bool IsPivotLow(const int p, const double &low[])
  {
   for(int k = 1; k <= g_left; k++)  if(low[p-k] <= low[p]) return false;
   for(int k = 1; k <= g_right; k++) if(low[p+k] <  low[p]) return false;
   return true;
  }

//+------------------------------------------------------------------+
//| Alert on a closed-bar break (only in live mode, once per bar)     |
//+------------------------------------------------------------------+
void FireAlert(const int code, const double level, const datetime barTime)
  {
   if(!g_live || barTime == g_lastAlertTime) return;
   bool choch = (MathAbs(code) == 2);
   if(choch && !InpAlertChoch) return;
   if(!choch && !InpAlertBos) return;
   g_lastAlertTime = barTime;
   string what = choch ? (code > 0 ? "trend change to BULLISH (CHoCH up)" : "trend change to BEARISH (CHoCH down)")
                       : (code > 0 ? "bullish BOS" : "bearish BOS");
   string msg = StringFormat("Market Structure Swings: %s %s %s, close beyond %s (bar %s)",
                             _Symbol, StringSubstr(EnumToString(_Period), 7), what,
                             DoubleToString(level, _Digits), TimeToString(barTime, TIME_DATE|TIME_MINUTES));
   if(InpAlertPopup) Alert(msg);
   if(InpAlertPush)  SendNotification(msg);
  }

//+------------------------------------------------------------------+
//| Process one CLOSED bar i: check breaks, then confirm pivot i-R   |
//+------------------------------------------------------------------+
void ProcessBar(const int i, const datetime &time[], const double &high[],
                const double &low[], const double &close[])
  {
   BufEvent[i] = 0.0;

   //--- 1) breaks of the last confirmed swings (close beyond the level)
   if(!g_highBroken && g_lastHighBar >= 0 && close[i] > g_lastHigh)
     {
      g_highBroken = true;
      int code = (g_state == -1) ? 2 : 1;          // against a bearish trend = CHoCH
      g_state = 1;
      g_lastBreakBar = i; g_lastBreakCode = code;
      BufEvent[i] = code;
      bool show = (code == 1) ? InpShowBos : InpShowChoch;
      if(show)
        {
         string n = PFX + "B_" + IntegerToString((long)g_lastHighTime) + "_U";
         DrawSegment(n, g_lastHighTime, time[i], g_lastHigh,
                     code == 1 ? InpBullColor : InpChochColor, code == 1 ? STYLE_SOLID : STYLE_DASH);
         datetime mid = g_lastHighTime + (time[i] - g_lastHighTime) / 2;
         DrawText(n + "T", mid, g_lastHigh, code == 1 ? "BOS" : "CHoCH",
                  code == 1 ? InpBullColor : InpChochColor, ANCHOR_LOWER, MathMax(6, InpLabelFontSize - 1));
        }
      FireAlert(code, g_lastHigh, time[i]);
     }
   if(!g_lowBroken && g_lastLowBar >= 0 && close[i] < g_lastLow)
     {
      g_lowBroken = true;
      int code = (g_state == 1) ? -2 : -1;         // against a bullish trend = CHoCH
      g_state = -1;
      g_lastBreakBar = i; g_lastBreakCode = code;
      BufEvent[i] = code;
      bool show = (code == -1) ? InpShowBos : InpShowChoch;
      if(show)
        {
         string n = PFX + "B_" + IntegerToString((long)g_lastLowTime) + "_D";
         DrawSegment(n, g_lastLowTime, time[i], g_lastLow,
                     code == -1 ? InpBearColor : InpChochColor, code == -1 ? STYLE_SOLID : STYLE_DASH);
         datetime mid = g_lastLowTime + (time[i] - g_lastLowTime) / 2;
         DrawText(n + "T", mid, g_lastLow, code == -1 ? "BOS" : "CHoCH",
                  code == -1 ? InpBearColor : InpChochColor, ANCHOR_UPPER, MathMax(6, InpLabelFontSize - 1));
        }
      FireAlert(code, g_lastLow, time[i]);
     }
   BufState[i] = g_state;

   //--- 2) the bar R bars back is now confirmed (or not) as a pivot
   int p = i - g_right;
   if(p - g_left < 0) return;
   double minLeg = InpUseAtrFilter ? InpMinSwingAtr * BufAtr[p] : 0.0;
   int    from   = (g_lastSwingBar >= 0) ? g_lastSwingBar : MathMax(0, p - g_left);

   bool ph = IsPivotHigh(p, high);
   bool pl = IsPivotLow(p, low);

   if(ph)
     {
      // leg size = pivot high minus the lowest low since the previous swing
      double lo = low[p];
      for(int k = from; k < p; k++) lo = MathMin(lo, low[k]);
      if(g_lastSwingBar < 0 || high[p] - lo >= minLeg)
        {
         bool   first = (g_lastHighBar < 0);
         bool   hh    = !first && high[p] > g_lastHigh;
         BufHigh[p]   = high[p];
         if(InpShowLabels && !first)
            DrawText(PFX + "S_H" + IntegerToString((long)time[p]), time[p], high[p],
                     hh ? "HH" : "LH", hh ? InpBullColor : InpBearColor, ANCHOR_LOWER, InpLabelFontSize);
         g_lastHigh = high[p]; g_lastHighBar = p; g_lastHighTime = time[p];
         g_highBroken = false;
         g_lastSwingBar = p;
        }
     }
   if(pl)
     {
      double hi = high[p];
      for(int k = from; k < p; k++) hi = MathMax(hi, high[k]);
      if(g_lastSwingBar < 0 || g_lastSwingBar == p || hi - low[p] >= minLeg)
        {
         bool   first = (g_lastLowBar < 0);
         bool   ll    = !first && low[p] < g_lastLow;
         BufLow[p]    = low[p];
         if(InpShowLabels && !first)
            DrawText(PFX + "S_L" + IntegerToString((long)time[p]), time[p], low[p],
                     ll ? "LL" : "HL", ll ? InpBearColor : InpBullColor, ANCHOR_UPPER, InpLabelFontSize);
         g_lastLow = low[p]; g_lastLowBar = p; g_lastLowTime = time[p];
         g_lowBroken = false;
         g_lastSwingBar = p;
        }
     }
  }

//+------------------------------------------------------------------+
//| Info panel                                                       |
//+------------------------------------------------------------------+
void PanelRow(const int row, const string txt, color clr)
  {
   string n = PFX + "P_row" + IntegerToString(row);
   int lineH = (int)MathRound(InpFontSize * 1.9);
   bool right = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER);
   bool lower = (InpCorner == CORNER_LEFT_LOWER  || InpCorner == CORNER_RIGHT_LOWER);
   if(ObjectFind(0, n) < 0)
     {
      ObjectCreate(0, n, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
     }
   int y = lower ? InpY + 8 + (PANEL_ROWS - 1 - row) * lineH : InpY + 8 + row * lineH;
   ObjectSetInteger(0, n, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, n, OBJPROP_ANCHOR, right ? (lower ? ANCHOR_RIGHT_LOWER : ANCHOR_RIGHT_UPPER)
                                                : (lower ? ANCHOR_LEFT_LOWER  : ANCHOR_LEFT_UPPER));
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, InpX + 10);
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, y);
   ObjectSetString(0, n, OBJPROP_FONT, row == 0 ? "Arial Bold" : "Consolas");
   ObjectSetInteger(0, n, OBJPROP_FONTSIZE, InpFontSize);
   ObjectSetInteger(0, n, OBJPROP_COLOR, clr);
   ObjectSetString(0, n, OBJPROP_TEXT, txt);
  }

string DistText(const double level, const double price, const double atr)
  {
   double pts = (level - price) / _Point;
   string s = StringFormat("%+.0f pts", pts);
   if(atr > 0.0) s += StringFormat(" / %+.2f ATR", (level - price) / atr);
   return s;
  }

void UpdatePanel(const int rates_total, const double price)
  {
   if(!InpShowPanel) return;
   string bg = PFX + "P_bg";
   int lineH = (int)MathRound(InpFontSize * 1.9);
   int w = (int)MathRound(InpFontSize * 43), h = PANEL_ROWS * lineH + 14;
   if(ObjectFind(0, bg) < 0)
     {
      ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, bg, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, bg, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, bg, OBJPROP_BORDER_TYPE, BORDER_FLAT);
     }
   ObjectSetInteger(0, bg, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, bg, OBJPROP_XDISTANCE, InpX + ((InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER) ? w : 0));
   ObjectSetInteger(0, bg, OBJPROP_YDISTANCE, InpY + ((InpCorner == CORNER_LEFT_LOWER || InpCorner == CORNER_RIGHT_LOWER) ? h : 0));
   ObjectSetInteger(0, bg, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, bg, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, bg, OBJPROP_BGCOLOR, InpPanelBg);
   ObjectSetInteger(0, bg, OBJPROP_COLOR, InpPanelBorder);

   int last = rates_total - 2;                       // last closed bar
   double atr = (last >= 0) ? BufAtr[last] : 0.0;

   PanelRow(0, StringFormat("Market Structure  %s %s  (L%d / R%d)", _Symbol,
                            StringSubstr(EnumToString(_Period), 7), g_left, g_right), InpPanelText);
   string st = (g_state > 0) ? "BULLISH" : (g_state < 0 ? "BEARISH" : "NEUTRAL");
   PanelRow(1, "State      : " + st, g_state > 0 ? InpBullColor : (g_state < 0 ? InpBearColor : InpPanelText));
   PanelRow(2, g_lastHighBar >= 0
               ? StringFormat("Swing high : %s  %s%s", DoubleToString(g_lastHigh, _Digits), DistText(g_lastHigh, price, atr),
                              g_highBroken ? "  (broken)" : "")
               : "Swing high : -", InpPanelText);
   PanelRow(3, g_lastLowBar >= 0
               ? StringFormat("Swing low  : %s  %s%s", DoubleToString(g_lastLow, _Digits), DistText(g_lastLow, price, atr),
                              g_lowBroken ? "  (broken)" : "")
               : "Swing low  : -", InpPanelText);
   string ev = "Last break : none yet";
   if(g_lastBreakBar >= 0)
     {
      string nm = (MathAbs(g_lastBreakCode) == 2) ? "CHoCH" : "BOS";
      ev = StringFormat("Last break : %s %s, %d bars ago", nm, g_lastBreakCode > 0 ? "up" : "down",
                        (rates_total - 1) - g_lastBreakBar);
     }
   PanelRow(4, ev, g_lastBreakCode > 0 ? InpBullColor : (g_lastBreakCode < 0 ? InpBearColor : InpPanelText));
   PanelRow(5, StringFormat("ATR(%d)     : %s", g_atrPer, DoubleToString(atr, _Digits)), InpPanelText);
  }

//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[],
                const double &high[], const double &low[],
                const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   ArraySetAsSeries(time, false);  ArraySetAsSeries(high, false);
   ArraySetAsSeries(low, false);   ArraySetAsSeries(close, false);
   if(rates_total < g_left + g_right + 3) return(0);

   //--- full recalculation (first run, history change, parameters reload)
   if(prev_calculated <= 0)
     {
      ResetState();
      ArrayInitialize(BufHigh, EMPTY_VALUE);
      ArrayInitialize(BufLow, EMPTY_VALUE);
      ArrayInitialize(BufState, EMPTY_VALUE);
      ArrayInitialize(BufEvent, EMPTY_VALUE);
      CalcAtr(0, rates_total, high, low, close);
      int start = (InpBarsToCalc > 0) ? rates_total - InpBarsToCalc : 0;
      g_nextBar = MathMax(start, g_left + g_right);
     }
   else
     {
      //--- new bars: clear their buffer slots, update ATR from the last known bar
      for(int i = prev_calculated; i < rates_total; i++)
        { BufHigh[i] = EMPTY_VALUE; BufLow[i] = EMPTY_VALUE; BufState[i] = EMPTY_VALUE; BufEvent[i] = EMPTY_VALUE; }
      CalcAtr(prev_calculated - 1, rates_total, high, low, close);
     }

   //--- process every bar that has closed and not been processed yet
   int lastClosed = rates_total - 2;
   for(int i = g_nextBar; i <= lastClosed; i++)
      ProcessBar(i, time, high, low, close);
   if(lastClosed + 1 > g_nextBar) g_nextBar = lastClosed + 1;

   BufState[rates_total-1] = g_state;                // forming bar shows the current state
   g_live = true;                                    // from now on, new closed bars may alert

   UpdatePanel(rates_total, close[rates_total-1]);
   return(rates_total);
  }
//+------------------------------------------------------------------+

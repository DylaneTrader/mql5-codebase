//+------------------------------------------------------------------+
//|                                Volatility_Regime_Percentile.mq5  |
//|  Ranks the current ATR against its own recent history and        |
//|  classifies the market as LOW / NORMAL / HIGH volatility.        |
//+------------------------------------------------------------------+
#property copyright   "Teddy Meyn"
#property version     "1.00"
#property description "ATR percentile rank over a lookback window, coloured by volatility regime (low / normal / high),"
#property description "with a panel showing ATR in price and points, ATR vs its median, and how long the regime has held."
#property description "Information only: it does not trade."

#property indicator_separate_window
#property indicator_buffers 3
#property indicator_plots   1
#property indicator_minimum 0
#property indicator_maximum 100

//--- plot: colour histogram of the ATR percentile (0 = low, 1 = normal, 2 = high)
#property indicator_label1  "ATR percentile"
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_color1  clrDodgerBlue,clrSlateGray,clrOrange
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//--- inputs
input int    InpAtrPeriod     = 14;     // ATR period
input int    InpLookback      = 250;    // Lookback bars for the percentile rank
input double InpLowPct        = 25.0;   // Low-volatility threshold (percentile)
input double InpHighPct       = 75.0;   // High-volatility threshold (percentile)
input bool   InpShowPanel     = true;   // Show info panel
input bool   InpPanelRight    = true;   // Panel on the right side (false = left)
input color  InpTextColor     = clrSilver; // Panel text colour
input int    InpFontSize      = 9;      // Panel font size
input bool   InpAlertOnChange = false;  // Alert when a closed bar changes regime

//--- buffers
double PctBuf[];   // percentile rank 0..100
double ClrBuf[];   // colour index
double AtrBuf[];   // ATR values (calculation buffer)

int      g_atr = INVALID_HANDLE;
string   g_prefix = "VRP_";
datetime g_lastAlertBar = 0;

//+------------------------------------------------------------------+
//| Regime index for a percentile value                              |
//+------------------------------------------------------------------+
int Regime(const double p)
  {
   if(p <= InpLowPct)  return 0;
   if(p >= InpHighPct) return 2;
   return 1;
  }

string RegimeName(const int r)
  {
   if(r == 0) return "LOW";
   if(r == 2) return "HIGH";
   return "NORMAL";
  }

color RegimeColor(const int r)
  {
   if(r == 0) return clrDodgerBlue;
   if(r == 2) return clrOrange;
   return clrSilver;
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpAtrPeriod < 1 || InpLookback < 20 || InpLowPct < 0.0 || InpHighPct > 100.0 || InpLowPct >= InpHighPct)
     {
      Print("Volatility Regime: invalid inputs (ATR period >= 1, lookback >= 20, 0 <= low < high <= 100)");
      return(INIT_PARAMETERS_INCORRECT);
     }
   SetIndexBuffer(0, PctBuf, INDICATOR_DATA);
   SetIndexBuffer(1, ClrBuf, INDICATOR_COLOR_INDEX);
   SetIndexBuffer(2, AtrBuf, INDICATOR_CALCULATIONS);
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetInteger(0, PLOT_DRAW_BEGIN, InpAtrPeriod + InpLookback);

   IndicatorSetInteger(INDICATOR_DIGITS, 1);
   IndicatorSetInteger(INDICATOR_LEVELS, 2);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 0, InpLowPct);
   IndicatorSetDouble(INDICATOR_LEVELVALUE, 1, InpHighPct);
   IndicatorSetInteger(INDICATOR_LEVELCOLOR, 0, clrDimGray);
   IndicatorSetInteger(INDICATOR_LEVELCOLOR, 1, clrDimGray);
   IndicatorSetInteger(INDICATOR_LEVELSTYLE, 0, STYLE_DOT);
   IndicatorSetInteger(INDICATOR_LEVELSTYLE, 1, STYLE_DOT);
   IndicatorSetString(INDICATOR_SHORTNAME, StringFormat("Volatility Regime (ATR %d, %d bars)", InpAtrPeriod, InpLookback));

   g_atr = iATR(_Symbol, _Period, InpAtrPeriod);
   if(g_atr == INVALID_HANDLE)
     {
      Print("Volatility Regime: cannot create ATR handle, error ", GetLastError());
      return(INIT_FAILED);
     }
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, g_prefix);
   if(g_atr != INVALID_HANDLE)
      IndicatorRelease(g_atr);
  }

//+------------------------------------------------------------------+
//| Create or update one panel line                                  |
//+------------------------------------------------------------------+
void SetLine(const int win, const int idx, const string text, const color clr)
  {
   string name = g_prefix + "l" + IntegerToString(idx);
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_LABEL, win, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
     }
   ObjectSetInteger(0, name, OBJPROP_CORNER, InpPanelRight ? CORNER_RIGHT_UPPER : CORNER_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, InpPanelRight ? ANCHOR_RIGHT_UPPER : ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, InpPanelRight ? 60 : 10);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, 4 + idx * (InpFontSize + 6));
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpFontSize);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
  }

//+------------------------------------------------------------------+
//| Value at a given percentile (0..1) of a sorted array             |
//+------------------------------------------------------------------+
double SortedQuantile(const double &arr[], const int n, const double q)
  {
   if(n <= 0) return 0.0;
   int k = (int)MathRound(q * (n - 1));
   return arr[k];
  }

//+------------------------------------------------------------------+
//| Panel for the latest bar                                         |
//+------------------------------------------------------------------+
void UpdatePanel(const int last)
  {
   int win = ChartWindowFind();
   if(win < 0) return;
   if(PctBuf[last] == EMPTY_VALUE) return;

   //--- sorted copy of the ATR window for median / quartiles
   double tmp[];
   int n = 0;
   ArrayResize(tmp, InpLookback);
   for(int k = last - InpLookback + 1; k <= last; k++)
     {
      if(k < 0) continue;
      double v = AtrBuf[k];
      if(v > 0.0 && v != EMPTY_VALUE) tmp[n++] = v;
     }
   if(n == 0) return;
   ArrayResize(tmp, n);
   ArraySort(tmp);
   double median = SortedQuantile(tmp, n, 0.50);
   double q25    = SortedQuantile(tmp, n, 0.25);
   double q75    = SortedQuantile(tmp, n, 0.75);

   double atr = AtrBuf[last];
   int    reg = (int)ClrBuf[last];
   double pts = (_Point > 0.0) ? atr / _Point : 0.0;
   double ratio = (median > 0.0) ? atr / median : 0.0;

   //--- how many bars the current regime has held
   int held = 0;
   for(int k = last; k >= 0 && PctBuf[k] != EMPTY_VALUE && (int)ClrBuf[k] == reg; k--)
      held++;

   //--- background box so the text stays readable over the histogram
   string bg = g_prefix + "bg";
   int lineH = InpFontSize + 6;
   int boxW  = 34 * (InpFontSize - 1) + 20;
   int boxH  = 4 * lineH + 8;
   if(ObjectFind(0, bg) < 0)
     {
      ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, win, 0, 0);
      ObjectSetInteger(0, bg, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, bg, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, bg, OBJPROP_BORDER_TYPE, BORDER_FLAT);
     }
   ObjectSetInteger(0, bg, OBJPROP_CORNER, InpPanelRight ? CORNER_RIGHT_UPPER : CORNER_LEFT_UPPER);
   ObjectSetInteger(0, bg, OBJPROP_XDISTANCE, InpPanelRight ? 60 + boxW - 8 : 2);
   ObjectSetInteger(0, bg, OBJPROP_YDISTANCE, 1);
   ObjectSetInteger(0, bg, OBJPROP_XSIZE, boxW);
   ObjectSetInteger(0, bg, OBJPROP_YSIZE, boxH);
   ObjectSetInteger(0, bg, OBJPROP_BGCOLOR, (color)ChartGetInteger(0, CHART_COLOR_BACKGROUND));
   ObjectSetInteger(0, bg, OBJPROP_COLOR, clrDimGray);

   SetLine(win, 0, "Regime: " + RegimeName(reg), RegimeColor(reg));
   SetLine(win, 1, StringFormat("ATR(%d): %s  (%.0f pts)", InpAtrPeriod, DoubleToString(atr, _Digits), pts), InpTextColor);
   SetLine(win, 2, StringFormat("Percentile: %.1f%%   x median: %.2f", PctBuf[last], ratio), InpTextColor);
   SetLine(win, 3, StringFormat("Typical: %s - %s   held: %d bars", DoubleToString(q25, _Digits), DoubleToString(q75, _Digits), held), InpTextColor);
  }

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
   if(rates_total < InpAtrPeriod + InpLookback + 1)
      return(0);
   if(BarsCalculated(g_atr) < rates_total)
      return(prev_calculated);

   //--- copy only what changed (the whole history on the first call)
   int toCopy = (prev_calculated > 0 && prev_calculated <= rates_total) ? rates_total - prev_calculated + 1 : rates_total;
   if(CopyBuffer(g_atr, 0, 0, toCopy, AtrBuf) <= 0)
      return(prev_calculated);

   int first = InpAtrPeriod + InpLookback - 1;
   int start = (prev_calculated > 0) ? prev_calculated - 1 : 0;

   for(int i = start; i < rates_total; i++)
     {
      double a = AtrBuf[i];
      if(i < first || a <= 0.0 || a == EMPTY_VALUE)
        {
         PctBuf[i] = EMPTY_VALUE;
         ClrBuf[i] = 1;
         continue;
        }
      //--- percentile rank: share of the lookback window with ATR <= current ATR
      int below = 0, cnt = 0;
      for(int k = i - InpLookback + 1; k <= i; k++)
        {
         double v = AtrBuf[k];
         if(v <= 0.0 || v == EMPTY_VALUE) continue;
         cnt++;
         if(v <= a) below++;
        }
      if(cnt == 0)
        {
         PctBuf[i] = EMPTY_VALUE;
         ClrBuf[i] = 1;
         continue;
        }
      double p = 100.0 * below / cnt;
      PctBuf[i] = p;
      ClrBuf[i] = Regime(p);
     }

   int last = rates_total - 1;
   if(InpShowPanel)
      UpdatePanel(last);

   //--- optional alert when the last closed bar entered a new regime
   if(InpAlertOnChange && rates_total > first + 2 && time[last] != g_lastAlertBar && prev_calculated > 0)
     {
      int c1 = last - 1, c2 = last - 2;
      if(PctBuf[c1] != EMPTY_VALUE && PctBuf[c2] != EMPTY_VALUE && (int)ClrBuf[c1] != (int)ClrBuf[c2])
         Alert(StringFormat("%s %s: volatility regime changed to %s (ATR percentile %.1f%%)",
                            _Symbol, EnumToString(_Period), RegimeName((int)ClrBuf[c1]), PctBuf[c1]));
      g_lastAlertBar = time[last];
     }
   return(rates_total);
  }
//+------------------------------------------------------------------+

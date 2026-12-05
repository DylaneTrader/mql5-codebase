//+------------------------------------------------------------------+
//|                                         Periodic_VWAP_Bands.mq5  |
//|                                                       Teddy Meyn |
//|  Volume-weighted average price that resets every day, week or    |
//|  month, with two pairs of standard-deviation bands, the previous |
//|  period's final VWAP and a small information panel.              |
//+------------------------------------------------------------------+
#property copyright   "Teddy Meyn"
#property version     "1.00"
#property description "Periodic VWAP: volume-weighted average of the typical price (H+L+C)/3 that resets each Day, Week or Month,"
#property description "with two pairs of standard-deviation bands, the previous period's final VWAP and a panel showing"
#property description "distance from VWAP in price, points and sigma units. Information only: it does not trade."

#property indicator_chart_window
#property indicator_buffers 12
#property indicator_plots   6

//--- plot 1: VWAP
#property indicator_label1  "VWAP"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrOrange
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2
//--- plot 2/3: inner bands
#property indicator_label2  "Upper band 1"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrDodgerBlue
#property indicator_style2  STYLE_SOLID
#property indicator_width2  1
#property indicator_label3  "Lower band 1"
#property indicator_type3   DRAW_LINE
#property indicator_color3  clrDodgerBlue
#property indicator_style3  STYLE_SOLID
#property indicator_width3  1
//--- plot 4/5: outer bands
#property indicator_label4  "Upper band 2"
#property indicator_type4   DRAW_LINE
#property indicator_color4  clrMediumOrchid
#property indicator_style4  STYLE_SOLID
#property indicator_width4  1
#property indicator_label5  "Lower band 2"
#property indicator_type5   DRAW_LINE
#property indicator_color5  clrMediumOrchid
#property indicator_style5  STYLE_SOLID
#property indicator_width5  1
//--- plot 6: previous period's final VWAP
#property indicator_label6  "Previous VWAP"
#property indicator_type6   DRAW_LINE
#property indicator_color6  clrDarkGray
#property indicator_style6  STYLE_DOT
#property indicator_width6  1

//--- reset period
enum ENUM_PVB_PERIOD
  {
   PVB_DAY   = 0,   // Day
   PVB_WEEK  = 1,   // Week (starts Sunday, server time)
   PVB_MONTH = 2    // Month
  };

//--- volume source
enum ENUM_PVB_VOLUME
  {
   PVB_TICK = 0,    // Tick volume
   PVB_REAL = 1     // Real volume (falls back to tick if the symbol has none)
  };

//--- inputs
input ENUM_PVB_PERIOD  InpPeriod       = PVB_DAY;          // Reset period
input int              InpSessionHour  = 0;                // Session start hour offset (server time, 0-23)
input ENUM_PVB_VOLUME  InpVolume       = PVB_TICK;         // Volume used as weight
input double           InpBand1        = 1.0;              // Inner band multiplier (standard deviations)
input double           InpBand2        = 2.0;              // Outer band multiplier (standard deviations)
input bool             InpShowPrev     = true;             // Show previous period's final VWAP (dotted)
input bool             InpShowPanel    = true;             // Show info panel
input ENUM_BASE_CORNER InpCorner       = CORNER_LEFT_UPPER;// Panel corner
input color            InpTextColor    = clrWhiteSmoke;    // Panel text colour
input color            InpPanelBg      = C'22,26,34';      // Panel background colour
input int              InpFontSize     = 9;                // Panel font size
input bool             InpAlertVWAP    = false;            // Alert when a closed bar crosses VWAP
input bool             InpAlertOuter   = false;            // Alert when a closed bar crosses an outer band

//--- plotted buffers
double VwapBuf[], Up1Buf[], Dn1Buf[], Up2Buf[], Dn2Buf[], PrevBuf[];
//--- calculation buffers (kept unmasked so the panel/alerts never read a gap)
double VwCalc[], SdCalc[], SumPV[], SumV[], SumPV2[], StartIdx[];

string   g_prefix   = "PVB_";
bool     g_useReal  = false;     // real volume actually available and requested
datetime g_lastAlert = 0;        // open time of the last bar that raised an alert
double   g_b1, g_b2;             // validated band multipliers (inner < outer)

//+------------------------------------------------------------------+
//| Period key: bars with the same key belong to the same period     |
//+------------------------------------------------------------------+
long PeriodKey(const datetime t)
  {
   //--- shift time so the period starts at the session hour instead of midnight
   long s = (long)t - (long)InpSessionHour * 3600;
   if(InpPeriod == PVB_DAY)
      return s / 86400;
   if(InpPeriod == PVB_WEEK)
      return (s / 86400 + 4) / 7;          // 01.01.1970 was a Thursday, +4 days -> weeks start on Sunday
   MqlDateTime dt;
   TimeToStruct((datetime)s, dt);
   return (long)dt.year * 12 + dt.mon;
  }

//+------------------------------------------------------------------+
//| Human-readable period name                                       |
//+------------------------------------------------------------------+
string PeriodName()
  {
   string p = (InpPeriod == PVB_DAY) ? "Daily" : (InpPeriod == PVB_WEEK ? "Weekly" : "Monthly");
   if(InpSessionHour != 0)
      p += StringFormat(" (from %02d:00)", InpSessionHour);
   return p;
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization                                  |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpSessionHour < 0 || InpSessionHour > 23 || InpBand1 <= 0.0 || InpBand2 <= 0.0 || InpFontSize < 6)
     {
      Print("Periodic VWAP Bands: invalid inputs (session hour 0-23, band multipliers > 0, font size >= 6)");
      return INIT_PARAMETERS_INCORRECT;
     }
   g_b1 = MathMin(InpBand1, InpBand2);
   g_b2 = MathMax(InpBand1, InpBand2);

   SetIndexBuffer(0,  VwapBuf,  INDICATOR_DATA);
   SetIndexBuffer(1,  Up1Buf,   INDICATOR_DATA);
   SetIndexBuffer(2,  Dn1Buf,   INDICATOR_DATA);
   SetIndexBuffer(3,  Up2Buf,   INDICATOR_DATA);
   SetIndexBuffer(4,  Dn2Buf,   INDICATOR_DATA);
   SetIndexBuffer(5,  PrevBuf,  INDICATOR_DATA);
   SetIndexBuffer(6,  VwCalc,   INDICATOR_CALCULATIONS);
   SetIndexBuffer(7,  SdCalc,   INDICATOR_CALCULATIONS);
   SetIndexBuffer(8,  SumPV,    INDICATOR_CALCULATIONS);
   SetIndexBuffer(9,  SumV,     INDICATOR_CALCULATIONS);
   SetIndexBuffer(10, SumPV2,   INDICATOR_CALCULATIONS);
   SetIndexBuffer(11, StartIdx, INDICATOR_CALCULATIONS);

   for(int p = 0; p < 6; p++)
      PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetString(1, PLOT_LABEL, StringFormat("Upper %.1f sd", g_b1));
   PlotIndexSetString(2, PLOT_LABEL, StringFormat("Lower %.1f sd", g_b1));
   PlotIndexSetString(3, PLOT_LABEL, StringFormat("Upper %.1f sd", g_b2));
   PlotIndexSetString(4, PLOT_LABEL, StringFormat("Lower %.1f sd", g_b2));
   PlotIndexSetInteger(5, PLOT_DRAW_TYPE, InpShowPrev ? DRAW_LINE : DRAW_NONE);

   IndicatorSetString(INDICATOR_SHORTNAME, "Periodic VWAP (" + PeriodName() + ")");
   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);

   //--- warn when the chart timeframe is too large for the reset period
   int periodSec = (InpPeriod == PVB_DAY) ? 86400 : (InpPeriod == PVB_WEEK ? 7 * 86400 : 28 * 86400);
   if(PeriodSeconds(_Period) >= periodSec)
      Print("Periodic VWAP Bands: chart timeframe is not smaller than the reset period; use a lower timeframe");
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
//| Remove all panel objects                                         |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, g_prefix);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Calculate one bar from the cumulative sums of the previous bar   |
//+------------------------------------------------------------------+
void CalcBar(const int i, const datetime &time[], const double &high[], const double &low[],
             const double &close[], const long &tick_volume[], const long &volume[])
  {
   double tp = (high[i] + low[i] + close[i]) / 3.0;
   double v  = (double)(g_useReal ? volume[i] : tick_volume[i]);
   if(v <= 0.0)
      v = 0.0;                                  // a zero-volume bar adds nothing

   bool reset = (i == 0) || (PeriodKey(time[i]) != PeriodKey(time[i - 1]));
   if(reset)
     {
      SumPV[i]    = tp * v;
      SumV[i]     = v;
      SumPV2[i]   = tp * tp * v;
      StartIdx[i] = i;
     }
   else
     {
      SumPV[i]    = SumPV[i - 1] + tp * v;
      SumV[i]     = SumV[i - 1] + v;
      SumPV2[i]   = SumPV2[i - 1] + tp * tp * v;
      StartIdx[i] = StartIdx[i - 1];
     }

   //--- VWAP and volume-weighted standard deviation of the typical price
   double vw = (SumV[i] > 0.0) ? SumPV[i] / SumV[i] : (reset ? tp : VwCalc[i - 1]);
   double var = (SumV[i] > 0.0) ? SumPV2[i] / SumV[i] - vw * vw : 0.0;
   double sd = (var > 0.0) ? MathSqrt(var) : 0.0;
   VwCalc[i] = vw;
   SdCalc[i] = sd;

   //--- previous period's final VWAP (the bar just before this period started)
   int start = (int)StartIdx[i];
   double prev = (start > 0) ? VwCalc[start - 1] : EMPTY_VALUE;

   //--- the first bar of every period is left empty so periods do not connect
   if(reset)
     {
      VwapBuf[i] = Up1Buf[i] = Dn1Buf[i] = Up2Buf[i] = Dn2Buf[i] = PrevBuf[i] = EMPTY_VALUE;
      return;
     }
   VwapBuf[i] = vw;
   Up1Buf[i]  = vw + g_b1 * sd;
   Dn1Buf[i]  = vw - g_b1 * sd;
   Up2Buf[i]  = vw + g_b2 * sd;
   Dn2Buf[i]  = vw - g_b2 * sd;
   PrevBuf[i] = (InpShowPrev && start > 0) ? prev : EMPTY_VALUE;
  }

//+------------------------------------------------------------------+
//| Zone of a price relative to VWAP and bands                       |
//+------------------------------------------------------------------+
string ZoneName(const double price, const double vw, const double sd)
  {
   if(sd <= 0.0)
      return (price >= vw) ? "Above VWAP" : "Below VWAP";
   if(price >= vw + g_b2 * sd) return StringFormat("Above +%.1f band", g_b2);
   if(price >= vw + g_b1 * sd) return StringFormat("Between +%.1f and +%.1f", g_b1, g_b2);
   if(price >= vw)             return StringFormat("VWAP to +%.1f band", g_b1);
   if(price >  vw - g_b1 * sd) return StringFormat("-%.1f band to VWAP", g_b1);
   if(price >  vw - g_b2 * sd) return StringFormat("Between -%.1f and -%.1f", g_b2, g_b1);
   return StringFormat("Below -%.1f band", g_b2);
  }

//+------------------------------------------------------------------+
//| Create or update one panel line                                  |
//+------------------------------------------------------------------+
void SetLine(const int idx, const string text, const color clr)
  {
   string name = g_prefix + "l" + IntegerToString(idx);
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
     }
   bool right  = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER);
   bool lower  = (InpCorner == CORNER_LEFT_LOWER  || InpCorner == CORNER_RIGHT_LOWER);
   int  lineH  = InpFontSize + 7;
   int  lines  = 7;
   int  y      = lower ? 18 + (lines - 1 - idx) * lineH : 26 + idx * lineH;
   ENUM_ANCHOR_POINT anc = right ? (lower ? ANCHOR_RIGHT_LOWER : ANCHOR_RIGHT_UPPER)
                                 : (lower ? ANCHOR_LEFT_LOWER  : ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, anc);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, right ? 70 : 12);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpFontSize);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
  }

//+------------------------------------------------------------------+
//| Panel background                                                 |
//+------------------------------------------------------------------+
void SetBackground()
  {
   string bg = g_prefix + "bg";
   bool right = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER);
   bool lower = (InpCorner == CORNER_LEFT_LOWER  || InpCorner == CORNER_RIGHT_LOWER);
   int lineH = InpFontSize + 7;
   int boxW  = 34 * (InpFontSize - 1) + 20;
   int boxH  = 7 * lineH + 10;
   if(ObjectFind(0, bg) < 0)
     {
      ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, bg, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, bg, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, bg, OBJPROP_BORDER_TYPE, BORDER_FLAT);
     }
   //--- a rectangle label is always positioned by its top-left point, so shift it for other corners
   ObjectSetInteger(0, bg, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, bg, OBJPROP_XDISTANCE, right ? 70 + boxW - 8 : 4);
   ObjectSetInteger(0, bg, OBJPROP_YDISTANCE, lower ? 14 + boxH - 4 : 22);
   ObjectSetInteger(0, bg, OBJPROP_XSIZE, boxW);
   ObjectSetInteger(0, bg, OBJPROP_YSIZE, boxH);
   ObjectSetInteger(0, bg, OBJPROP_BGCOLOR, InpPanelBg);
   ObjectSetInteger(0, bg, OBJPROP_COLOR, clrDimGray);
  }

//+------------------------------------------------------------------+
//| Panel for the latest bar                                         |
//+------------------------------------------------------------------+
void UpdatePanel(const int last, const double price)
  {
   double vw = VwCalc[last];
   double sd = SdCalc[last];
   int start = (int)StartIdx[last];
   double prev = (start > 0) ? VwCalc[start - 1] : EMPTY_VALUE;

   double diff  = price - vw;
   double pts   = (_Point > 0.0) ? diff / _Point : 0.0;
   string sigma = (sd > 0.0) ? StringFormat("%+.2f sigma", diff / sd) : "n/a";
   color  zc    = (diff >= 0.0) ? clrMediumSeaGreen : clrTomato;

   SetBackground();
   SetLine(0, "Periodic VWAP - " + PeriodName(), clrOrange);
   SetLine(1, "VWAP      " + DoubleToString(vw, _Digits), InpTextColor);
   SetLine(2, StringFormat("Distance  %s%s (%+.0f pts)", diff >= 0.0 ? "+" : "", DoubleToString(diff, _Digits), pts), zc);
   SetLine(3, StringFormat("Sigma     %s (1sd %s)", sigma, DoubleToString(sd, _Digits)), zc);
   SetLine(4, "Zone      " + ZoneName(price, vw, sd), zc);
   SetLine(5, "Prev VWAP " + (prev == EMPTY_VALUE ? "n/a" : DoubleToString(prev, _Digits)), InpTextColor);
   SetLine(6, StringFormat("Bars in period: %d", last - start + 1), clrDarkGray);
  }

//+------------------------------------------------------------------+
//| Alerts on the last closed bar (one per bar)                      |
//+------------------------------------------------------------------+
void CheckAlerts(const int rates_total, const datetime &time[], const double &close[])
  {
   int c = rates_total - 2;                       // last closed bar
   if(c < 1 || time[c] == g_lastAlert)
      return;
   if((int)StartIdx[c] != (int)StartIdx[c - 1])   // no crosses across a reset
      return;

   string msg = "";
   double v0 = VwCalc[c - 1], v1 = VwCalc[c];
   if(InpAlertVWAP)
     {
      if(close[c - 1] < v0 && close[c] > v1) msg = "closed above VWAP";
      else if(close[c - 1] > v0 && close[c] < v1) msg = "closed below VWAP";
     }
   if(msg == "" && InpAlertOuter)
     {
      double u0 = v0 + g_b2 * SdCalc[c - 1], u1 = v1 + g_b2 * SdCalc[c];
      double d0 = v0 - g_b2 * SdCalc[c - 1], d1 = v1 - g_b2 * SdCalc[c];
      if(close[c - 1] <= u0 && close[c] > u1) msg = StringFormat("closed above the +%.1f band", g_b2);
      else if(close[c - 1] >= d0 && close[c] < d1) msg = StringFormat("closed below the -%.1f band", g_b2);
     }
   g_lastAlert = time[c];
   if(msg != "")
      Alert(StringFormat("Periodic VWAP %s %s: %s at %s", _Symbol, EnumToString(_Period), msg,
                         DoubleToString(close[c], _Digits)));
  }

//+------------------------------------------------------------------+
//| Custom indicator iteration                                       |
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

   int first;
   if(prev_calculated <= 0 || prev_calculated > rates_total)
     {
      //--- full recalculation: decide once whether real volume can be used
      g_useReal = false;
      if(InpVolume == PVB_REAL)
        {
         for(int k = rates_total - 1; k >= MathMax(0, rates_total - 200); k--)
            if(volume[k] > 0) { g_useReal = true; break; }
         if(!g_useReal)
            Print("Periodic VWAP Bands: no real volume for ", _Symbol, ", using tick volume");
        }
      first = 0;
     }
   else
      first = prev_calculated - 1;                  // only the forming bar (and any new bars)

   //--- each bar only needs the running sums of the bar before it
   for(int i = first; i < rates_total; i++)
      CalcBar(i, time, high, low, close, tick_volume, volume);

   int last = rates_total - 1;
   if(InpShowPanel)
      UpdatePanel(last, close[last]);
   if(InpAlertVWAP || InpAlertOuter)
      CheckAlerts(rates_total, time, close);

   return rates_total;
  }
//+------------------------------------------------------------------+

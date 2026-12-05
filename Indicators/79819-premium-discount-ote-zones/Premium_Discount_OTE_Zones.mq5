//+------------------------------------------------------------------+
//| Premium Discount OTE Zones                       XPro by Xander  |
//| Version 1.0  |  2026-11-20  |  MetaTrader 5                      |
//| Developer: Cristhian Gaibor (Xander)                             |
//| Profile:   https://www.mql5.com/en/users/09151993a               |
//+------------------------------------------------------------------+
// XPro by Xander. Tested code, compiles clean and runs on demo and
// live accounts as it is. Built from more than 10 years of trading
// and coding experience, so you can use it today or take it as the
// base for your own EA or indicator. You will find more tools like
// this one on my profile. If something is not clear, ask in the
// comments and I will answer. Results depend on your settings, your
// broker and your risk management, so test your configuration first.
// Provided as is, use at your own risk.
// Updates and new tools first on my MQL5 channel:
// https://www.mql5.com/en/channels/xander
//+------------------------------------------------------------------+
// CHANGELOG
// v1.0 - 2026-11-20 - Initial release
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Cristhian Gaibor (Xander)"
#property link        "https://www.mql5.com/en/users/09151993a"
#property version     "1.00"
#property description "XPro by Xander. Tested code, compiles clean, ready for demo and live accounts."
#property description "Use it as it is or as the base for your own EA or indicator. 10+ years of experience behind it."
#property description "More tools on my profile. Updates first on my MQL5 channel: mql5.com/en/channels/xander"

#property indicator_chart_window
#property indicator_buffers 6
#property indicator_plots   6

#property indicator_label1  "Range high"
#property indicator_type1   DRAW_NONE

#property indicator_label2  "Range low"
#property indicator_type2   DRAW_NONE

#property indicator_label3  "Equilibrium"
#property indicator_type3   DRAW_NONE

#property indicator_label4  "Zone (1 premium, -1 discount)"
#property indicator_type4   DRAW_NONE

#property indicator_label5  "OTE high"
#property indicator_type5   DRAW_NONE

#property indicator_label6  "OTE low"
#property indicator_type6   DRAW_NONE

//--- enums
enum ENUM_XP_RANGE_MODE
  {
   XP_RANGE_SWINGS   = 0, // Last confirmed swing high and swing low
   XP_RANGE_LOOKBACK = 1  // Highest high and lowest low of the last N closed bars
  };

//--- inputs
input string InpBrand        = "★ Premium Discount OTE Zones";            // ══ XPro by Xander ══
input string InpSecRange     = "══════ DEALING RANGE ══════";         // ------------------------------
input ENUM_XP_RANGE_MODE InpRangeMode = XP_RANGE_SWINGS;              // How the range is found
input int    InpSwingStrength= 5;                                     // Swing strength (bars on each side)
input int    InpLookback     = 100;                                   // Closed bars for the lookback mode
input int    InpExtendBars   = 15;                                    // Bars the zones extend to the right
input string InpSecLevels    = "══════ LEVELS ══════";                // ------------------------------
input bool   InpShowQuarters = true;                                  // Show the 25 and 75 percent lines
input bool   InpShowOTE      = true;                                  // Show the OTE band (62 to 79 percent retracement)
input double InpOteFrom      = 62.0;                                  // OTE band start (percent of the leg)
input double InpOteTo        = 79.0;                                  // OTE band end (percent of the leg)
input color  InpOteColor     = C'40,60,110';                          // OTE band colour
input bool   InpShowLabels   = true;                                  // Show text labels
input bool   InpFillZones    = true;                                  // Fill the premium and discount boxes
input color  InpPremiumColor = C'90,40,40';                           // Premium zone colour
input color  InpDiscountColor= C'30,80,50';                           // Discount zone colour
input color  InpEqColor      = clrGold;                               // Equilibrium line colour
input string InpSecAlerts    = "══════ ALERTS ══════";                // ------------------------------
input bool   InpAlertPopup   = false;                                 // Popup when a closed candle changes zone
input bool   InpAlertPush    = false;                                 // Push notification to the phone
input bool   InpAlertSound   = false;                                 // Play a sound
input string InpSoundFile    = "alert.wav";                           // Sound file

#define XP_NAME   "Premium Discount OTE Zones"
#define XP_PREFIX "XPPDZ_"

//--- buffers
double XP_High[];
double XP_Low[];
double XP_Eq[];
double XP_Zone[];
double XP_OteHi[];
double XP_OteLo[];

//--- globals
datetime XP_lastAlertBar = 0;
datetime XP_rangeStart   = 0;
double   XP_sh = 0.0, XP_sl = 0.0;   // active swing high and swing low
datetime XP_shT = 0, XP_slT = 0;    // their times
int      XP_done = -1;             // last closed bar already processed
bool     XP_legUp        = true;   // true when the swing low came first (leg up)

//+------------------------------------------------------------------+
//| Init                                                             |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpSwingStrength < 1 || InpSwingStrength > 50)
     {
      Print("[", XP_NAME, "] Swing strength must be between 1 and 50.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpLookback < 10)
     {
      Print("[", XP_NAME, "] The lookback must be 10 bars or more.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpOteFrom <= 0.0 || InpOteTo >= 100.0 || InpOteFrom >= InpOteTo)
     {
      Print("[", XP_NAME, "] The OTE band must be between 0 and 100 and the start below the end.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpExtendBars < 0)
     {
      Print("[", XP_NAME, "] The extension cannot be negative.");
      return(INIT_PARAMETERS_INCORRECT);
     }

   SetIndexBuffer(0, XP_High, INDICATOR_DATA);
   SetIndexBuffer(1, XP_Low,  INDICATOR_DATA);
   SetIndexBuffer(2, XP_Eq,   INDICATOR_DATA);
   SetIndexBuffer(3, XP_Zone, INDICATOR_DATA);
   SetIndexBuffer(4, XP_OteHi, INDICATOR_DATA);
   SetIndexBuffer(5, XP_OteLo, INDICATOR_DATA);
   for(int b = 0; b < 6; b++)
      PlotIndexSetDouble(b, PLOT_EMPTY_VALUE, EMPTY_VALUE);

   IndicatorSetString(INDICATOR_SHORTNAME, XP_NAME);
   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Deinit: remove only our own objects                              |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, XP_PREFIX);
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| True when bar j is a swing high confirmed by s bars on each side |
//+------------------------------------------------------------------+
bool XP_IsSwingHigh(const double &high[], const int j, const int s, const int total)
  {
   if(j - s < 0 || j + s >= total)
      return(false);
   for(int k = 1; k <= s; k++)
     {
      if(high[j - k] > high[j])  return(false);
      if(high[j + k] >= high[j]) return(false);
     }
   return(true);
  }

//+------------------------------------------------------------------+
//| True when bar j is a swing low confirmed by s bars on each side  |
//+------------------------------------------------------------------+
bool XP_IsSwingLow(const double &low[], const int j, const int s, const int total)
  {
   if(j - s < 0 || j + s >= total)
      return(false);
   for(int k = 1; k <= s; k++)
     {
      if(low[j - k] < low[j])  return(false);
      if(low[j + k] <= low[j]) return(false);
     }
   return(true);
  }

//+------------------------------------------------------------------+
//| Main calculation. Only closed bars decide the range, so nothing  |
//| changes on the forming candle except the zone it is in.          |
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
   int s = InpSwingStrength;
   int need = (InpRangeMode == XP_RANGE_SWINGS ? 2 * s + 2 : InpLookback + 2);
   if(rates_total < need)
      return(0);

   //--- first run: clear the state. After that only new bars are processed
   if(prev_calculated == 0)
     {
      XP_sh = 0.0; XP_sl = 0.0; XP_shT = 0; XP_slT = 0; XP_done = -1;
     }
   bool newBar = (prev_calculated == 0 || rates_total != prev_calculated);
   int from = XP_done + 1;
   if(from < 0) from = 0;

   for(int i = from; i < rates_total; i++)
     {
      bool closed = (i <= rates_total - 2);   // the last bar is still forming
      double hi = 0.0, lo = 0.0;
      datetime start = 0;
      bool legUp = true;

      if(InpRangeMode == XP_RANGE_SWINGS)
        {
         //--- a closed bar i confirms the swing at i-s (needs s closed bars after it)
         int j = i - s;
         if(closed && j >= s)
           {
            if(XP_IsSwingHigh(high, j, s, i + 1)) { XP_sh = high[j]; XP_shT = time[j]; }
            if(XP_IsSwingLow(low, j, s, i + 1))   { XP_sl = low[j];  XP_slT = time[j]; }
           }
         if(XP_sh > 0.0 && XP_sl > 0.0 && XP_sh > XP_sl)
           {
            hi = XP_sh;
            lo = XP_sl;
            start = MathMin(XP_shT, XP_slT);
            legUp = (XP_slT < XP_shT);
           }
        }
      else
        {
         //--- highest and lowest of the closed bars before bar i
         if(i >= InpLookback)
           {
            int k0 = i - InpLookback;
            int hiIdx = k0, loIdx = k0;
            for(int k = k0; k < i; k++)
              {
               if(high[k] > high[hiIdx]) hiIdx = k;
               if(low[k]  < low[loIdx])  loIdx = k;
              }
            hi = high[hiIdx];
            lo = low[loIdx];
            start = MathMin(time[hiIdx], time[loIdx]);
            legUp = (loIdx < hiIdx);
           }
        }

      if(hi > lo && lo > 0.0)
        {
         double eq = (hi + lo) / 2.0;
         XP_High[i] = hi;
         XP_Low[i]  = lo;
         XP_Eq[i]   = eq;
         XP_Zone[i] = (close[i] > eq ? 1.0 : (close[i] < eq ? -1.0 : 0.0));
         //--- OTE: retracement of the leg. Leg up, buys in discount. Leg down, sells in premium
         double a = (hi - lo) * InpOteFrom / 100.0;
         double b = (hi - lo) * InpOteTo / 100.0;
         XP_OteHi[i] = (legUp ? hi - a : lo + b);
         XP_OteLo[i] = (legUp ? hi - b : lo + a);
         if(i == rates_total - 1)
           {
            XP_rangeStart = start;
            XP_legUp = legUp;
           }
        }
      else
        {
         XP_High[i] = EMPTY_VALUE;
         XP_Low[i]  = EMPTY_VALUE;
         XP_Eq[i]   = EMPTY_VALUE;
         XP_Zone[i] = EMPTY_VALUE;
         XP_OteHi[i] = EMPTY_VALUE;
         XP_OteLo[i] = EMPTY_VALUE;
         if(i == rates_total - 1)
            XP_rangeStart = 0;
        }
      if(closed)
         XP_done = i;
     }

   if(!newBar)
      return(rates_total);

   //--- alert when the last closed candle moved into the other half of the range
   int c = rates_total - 2;
   if(c > 0 && prev_calculated > 0 && XP_Zone[c] != EMPTY_VALUE && XP_Zone[c - 1] != EMPTY_VALUE)
     {
      if(XP_Zone[c] != XP_Zone[c - 1] && XP_Zone[c] != 0.0 && XP_lastAlertBar != time[c])
        {
         XP_lastAlertBar = time[c];
         XP_Notify(XP_Zone[c] > 0 ? "premium" : "discount", close[c], XP_Eq[c]);
        }
     }

   XP_Draw(rates_total, time);
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Draws the active range: two boxes, equilibrium and quarters      |
//+------------------------------------------------------------------+
void XP_Draw(const int total, const datetime &time[])
  {
   ObjectsDeleteAll(0, XP_PREFIX);
   int i = total - 1;
   if(XP_Eq[i] == EMPTY_VALUE || XP_rangeStart == 0)
     {
      ChartRedraw(0);
      return;
     }

   double hi = XP_High[i], lo = XP_Low[i], eq = XP_Eq[i];
   datetime t1 = XP_rangeStart;
   datetime t2 = time[i] + (datetime)(PeriodSeconds() * InpExtendBars);

   XP_Box(XP_PREFIX + "premium",  t1, hi, t2, eq, InpPremiumColor);
   XP_Box(XP_PREFIX + "discount", t1, eq, t2, lo, InpDiscountColor);
   XP_Line(XP_PREFIX + "eq", t1, t2, eq, InpEqColor, STYLE_SOLID, 2);

   if(InpShowQuarters)
     {
      double q75 = lo + (hi - lo) * 0.75;
      double q25 = lo + (hi - lo) * 0.25;
      XP_Line(XP_PREFIX + "q75", t1, t2, q75, InpEqColor, STYLE_DOT, 1);
      XP_Line(XP_PREFIX + "q25", t1, t2, q25, InpEqColor, STYLE_DOT, 1);
     }

   if(InpShowOTE)
     {
      XP_Box(XP_PREFIX + "ote", t1, XP_OteHi[i], t2, XP_OteLo[i], InpOteColor);
      if(InpShowLabels)
         XP_Label(XP_PREFIX + "lo", t2, XP_OteLo[i],
                  StringFormat("OTE %s %.0f-%.0f%%", (XP_legUp ? "buy" : "sell"), InpOteFrom, InpOteTo),
                  clrCornflowerBlue, ANCHOR_RIGHT_LOWER);
     }

   if(InpShowLabels)
     {
      XP_Label(XP_PREFIX + "lp", t2, hi, "Premium  " + DoubleToString(hi, _Digits), clrSalmon, ANCHOR_RIGHT_UPPER);
      XP_Label(XP_PREFIX + "le", t2, eq, "Equilibrium 50%  " + DoubleToString(eq, _Digits), InpEqColor, ANCHOR_RIGHT_LOWER);
      XP_Label(XP_PREFIX + "ld", t2, lo, "Discount  " + DoubleToString(lo, _Digits), clrMediumSeaGreen, ANCHOR_RIGHT_LOWER);
     }
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Small drawing helpers (standard objects, no canvas)              |
//+------------------------------------------------------------------+
void XP_Box(const string name, const datetime t1, const double p1,
            const datetime t2, const double p2, const color clr)
  {
   if(!ObjectCreate(0, name, OBJ_RECTANGLE, 0, t1, p1, t2, p2))
      return;
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_FILL, InpFillZones);
   ObjectSetInteger(0, name, OBJPROP_BACK, true);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
  }

void XP_Line(const string name, const datetime t1, const datetime t2, const double price,
             const color clr, const ENUM_LINE_STYLE style, const int width)
  {
   if(!ObjectCreate(0, name, OBJ_TREND, 0, t1, price, t2, price))
      return;
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_STYLE, style);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, width);
   ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
   ObjectSetInteger(0, name, OBJPROP_BACK, true);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
  }

void XP_Label(const string name, const datetime t, const double price, const string text,
              const color clr, const ENUM_ANCHOR_POINT anchor)
  {
   if(!ObjectCreate(0, name, OBJ_TEXT, 0, t, price))
      return;
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetString(0, name, OBJPROP_FONT, "Arial");
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 8);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
  }

//+------------------------------------------------------------------+
//| Alerts                                                           |
//+------------------------------------------------------------------+
void XP_Notify(const string zone, const double price, const double eq)
  {
   if(!InpAlertPopup && !InpAlertPush && !InpAlertSound)
      return;
   string tf = EnumToString(_Period);
   StringReplace(tf, "PERIOD_", "");
   string msg = StringFormat("[%s] %s %s closed in the %s zone at %s (equilibrium %s)",
                             XP_NAME, _Symbol, tf, zone,
                             DoubleToString(price, _Digits), DoubleToString(eq, _Digits));
   if(InpAlertPopup) Alert(msg);
   if(InpAlertPush)  SendNotification(msg);
   if(InpAlertSound) PlaySound(InpSoundFile);
  }
//+------------------------------------------------------------------+

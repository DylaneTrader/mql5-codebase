//+------------------------------------------------------------------------+
//|                                            VolumeProfile_POC_Zones.mq5 |
//|                                  Copyright © 2009-2026, Andrii Sydoruk |
//|                                        e-mail: andriisydoruk@gmail.com |
//|                                                             24.11.2026 |
//|                                                                        |
//| Official Projects & Resources:                                         |
//| - Forex Stars (MT4/MT5 EAs & Indicators): https://forex-stars.com      |
//| - LcRyp Network (PoW Blockchain): https://lcryp.com                    |
//| - Bitcoin Network & Block Explorer: https://blockchain-wallet.site     |
//| - TerminalCoin (Free Online & Crypto Tools): https://terminalcoin.com  |
//| - LcRypCore (OBD-II & Appliance Error Codes): https://lcrypcore.org    |
//+------------------------------------------------------------------------+
#define COMMONDATA_PATH   TerminalInfoString(TERMINAL_COMMONDATA_PATH)
#define DATA_PATH         TerminalInfoString(TERMINAL_DATA_PATH)
#property copyright       "Copyright © 2009-2026, Andrii Sydoruk"
#property link            "https://forex-stars.com"
#property version         "1.00"
#property description     "Author: Andrii Sydoruk | https://forex-stars.com"
#property description     "Blockchain & Crypto: https://lcryp.com | https://blockchain-wallet.site"
#property description     "Online Tools & Guides: https://terminalcoin.com | https://lcrypcore.org"

#property indicator_chart_window
#property indicator_plots   0

//--- Histogram placement mode enumeration
enum ENUM_PROFILE_POSITION
  {
   POS_RIGHT_SIDE = 0, // Right Side (Near Current Price, Left-aligned bars)
   POS_LEFT_SIDE  = 1  // Left Side (Overlay on Lookback Range, Right-aligned bars)
  };

//--- Volume source enumeration
enum ENUM_VOLUME_SOURCE
  {
   VOL_AUTO = 0, // Auto (Real Volume if available, else Tick Volume)
   VOL_TICK = 1, // Force Tick Volume
   VOL_REAL = 2  // Force Real Volume
  };

//--- Input parameters
input group                 "=== Volume Profile Settings ==="
input int                   InpLookbackBars     = 150;            // Lookback Period (Bars)
input int                   InpPriceBins        = 40;             // Number of Price Levels (Bins)
input double                InpValueAreaPercent = 70.0;           // Value Area Volume (%)
input ENUM_VOLUME_SOURCE    InpVolumeSource     = VOL_AUTO;       // Volume Data Source

input group                 "=== Layout & Display Mode ==="
input ENUM_PROFILE_POSITION InpProfilePosition  = POS_RIGHT_SIDE; // Histogram Alignment Mode
input double                InpMaxBarWidthRatio = 0.35;           // Max Histogram Width (Ratio of Lookback)
input bool                  InpShowPocLine      = true;           // Show Point of Control (POC) Line
input bool                  InpShowVaLines      = true;           // Show Value Area (VAH / VAL) Lines
input bool                  InpShowLabels       = true;           // Show Price Level Labels

input group                 "=== Color Scheme ==="
input color                 InpColorPoc         = clrCrimson;     // POC Bar & Line Color
input color                 InpColorVa          = clrDodgerBlue;  // Value Area (70%) Bars Color
input color                 InpColorOutVa       = clrSilver;      // Outside Value Area Bars Color
input color                 InpColorVaLine      = clrMediumSeaGreen; // VAH / VAL Boundary Line Color

//--- Global variables
string g_prefix = "AK_VP_";

//+------------------------------------------------------------------+
//| Helper: Delete all graphical objects created by this indicator   |
//+------------------------------------------------------------------+
void CleanupObjects()
  {
   ObjectsDeleteAll(0, g_prefix);
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpLookbackBars < 10 || InpPriceBins < 5 || InpPriceBins > 200)
     {
      Print("Error: Invalid LookbackBars or PriceBins parameter.");
      return(INIT_PARAMETERS_INCORRECT);
     }

   if(InpValueAreaPercent <= 0.0 || InpValueAreaPercent > 100.0)
     {
      Print("Error: ValueAreaPercent must be between 1 and 100.");
      return(INIT_PARAMETERS_INCORRECT);
     }

   g_prefix = StringFormat("VP_%s_%d_", _Symbol, _Period);
   CleanupObjects();

   IndicatorSetString(INDICATOR_SHORTNAME, StringFormat("VolumeProfile (%d, %d)", InpLookbackBars, InpPriceBins));
   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);

   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   CleanupObjects();
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Helper: Draw or update a horizontal rectangle bin                |
//+------------------------------------------------------------------+
void DrawBinRectangle(const string name,
                      const datetime t1,
                      const double p1,
                      const datetime t2,
                      const double p2,
                      const color clr)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_RECTANGLE, 0, t1, p1, t2, p2);
      ObjectSetInteger(0, name, OBJPROP_FILL, true);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   else
     {
      ObjectMove(0, name, 0, t1, p1);
      ObjectMove(0, name, 1, t2, p2);
     }

   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, clr);
  }

//+------------------------------------------------------------------+
//| Helper: Draw or update a trendline level                         |
//+------------------------------------------------------------------+
void DrawLevelLine(const string name,
                   const datetime t1,
                   const datetime t2,
                   const double price,
                   const color clr,
                   const ENUM_LINE_STYLE style,
                   const int width)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_TREND, 0, t1, price, t2, price);
      ObjectSetInteger(0, name, OBJPROP_RAY_LEFT, false);
      ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   else
     {
      ObjectMove(0, name, 0, t1, price);
      ObjectMove(0, name, 1, t2, price);
     }

   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_STYLE, style);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, width);
  }

//+------------------------------------------------------------------+
//| Helper: Draw or update text label for key levels                 |
//+------------------------------------------------------------------+
void DrawLevelText(const string name,
                   const datetime t,
                   const double price,
                   const string text,
                   const color clr)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_TEXT, 0, t, price);
      ObjectSetString(0, name, OBJPROP_FONT, "Arial");
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 8);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_LOWER);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   else
     {
      ObjectMove(0, name, 0, t, price);
     }

   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
  }

//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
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
   if(rates_total < InpLookbackBars + 2)
      return(0);

   int start_idx = rates_total - InpLookbackBars;
   int end_idx   = rates_total - 1;

//--- Find Highest High and Lowest Low across the lookback range
   double range_high = high[start_idx];
   double range_low  = low[start_idx];

   for(int i = start_idx + 1; i <= end_idx; i++)
     {
      if(high[i] > range_high)
         range_high = high[i];
      if(low[i] < range_low)
         range_low = low[i];
     }

   double total_range = range_high - range_low;
   if(total_range <= _Point)
      return(rates_total);

   double bin_size = total_range / InpPriceBins;

//--- Accumulate volume into price bins
   double bin_volumes[];
   ArrayResize(bin_volumes, InpPriceBins);
   ArrayInitialize(bin_volumes, 0.0);

   double total_volume = 0.0;

   for(int i = start_idx; i <= end_idx; i++)
     {
      double bar_vol = 0.0;
      if(InpVolumeSource == VOL_TICK)
         bar_vol = (double)tick_volume[i];
      else if(InpVolumeSource == VOL_REAL)
         bar_vol = (double)volume[i];
      else
         bar_vol = (volume[i] > 0) ? (double)volume[i] : (double)tick_volume[i];

      if(bar_vol <= 0.0)
         bar_vol = 1.0;

      int low_bin  = (int)MathFloor((low[i] - range_low) / bin_size);
      int high_bin = (int)MathFloor((high[i] - range_low) / bin_size);

      low_bin  = MathMax(0, MathMin(InpPriceBins - 1, low_bin));
      high_bin = MathMax(0, MathMin(InpPriceBins - 1, high_bin));

      int spanned_bins = high_bin - low_bin + 1;
      double vol_per_bin = bar_vol / spanned_bins;

      for(int b = low_bin; b <= high_bin; b++)
        {
         bin_volumes[b] += vol_per_bin;
         total_volume   += vol_per_bin;
        }
     }

   if(total_volume <= 0.0)
      return(rates_total);

//--- Find Point of Control (POC) bin
   int poc_bin = 0;
   double max_bin_vol = bin_volumes[0];

   for(int b = 1; b < InpPriceBins; b++)
     {
      if(bin_volumes[b] > max_bin_vol)
        {
         max_bin_vol = bin_volumes[b];
         poc_bin     = b;
        }
     }

   if(max_bin_vol <= 0.0)
      return(rates_total);

//--- Calculate Value Area (VAH & VAL) expanding outward from POC
   double target_va_vol = total_volume * (InpValueAreaPercent / 100.0);
   double current_va_vol = bin_volumes[poc_bin];
   int va_upper_bin = poc_bin;
   int va_lower_bin = poc_bin;

   while(current_va_vol < target_va_vol && (va_upper_bin < InpPriceBins - 1 || va_lower_bin > 0))
     {
      double upper_vol = (va_upper_bin < InpPriceBins - 1) ? bin_volumes[va_upper_bin + 1] : -1.0;
      double lower_vol = (va_lower_bin > 0) ? bin_volumes[va_lower_bin - 1] : -1.0;

      if(upper_vol >= lower_vol && upper_vol >= 0.0)
        {
         va_upper_bin++;
         current_va_vol += upper_vol;
        }
      else if(lower_vol >= 0.0)
        {
         va_lower_bin--;
         current_va_vol += lower_vol;
        }
      else
        {
         break;
        }
     }

//--- Calculate bar time coordinates for rendering
   int period_sec = PeriodSeconds(_Period);
   if(period_sec <= 0)
      period_sec = 60;

   int max_width_bars = MathMax(5, (int)MathRound(InpLookbackBars * InpMaxBarWidthRatio));
   datetime t_start = time[start_idx];
   datetime t_end   = time[end_idx];

//--- Draw Volume Profile histogram bins
   double bin_padding = bin_size * 0.08;

   for(int b = 0; b < InpPriceBins; b++)
     {
      string bin_name = g_prefix + "Bin_" + IntegerToString(b);
      double p_low  = range_low + b * bin_size + bin_padding;
      double p_high = range_low + (b + 1) * bin_size - bin_padding;

      double ratio = bin_volumes[b] / max_bin_vol;
      int bar_span = MathMax(1, (int)MathRound(ratio * max_width_bars));

      datetime rect_t1, rect_t2;
      if(InpProfilePosition == POS_RIGHT_SIDE)
        {
         // Anchored at right edge of current price, extending leftwards
         rect_t2 = t_end;
         rect_t1 = t_end - (datetime)(bar_span * period_sec);
        }
      else
        {
         // Anchored at start of lookback range, extending rightwards
         rect_t1 = t_start;
         rect_t2 = t_start + (datetime)(bar_span * period_sec);
        }

      color bin_color = InpColorOutVa;
      if(b == poc_bin)
         bin_color = InpColorPoc;
      else if(b >= va_lower_bin && b <= va_upper_bin)
         bin_color = InpColorVa;

      DrawBinRectangle(bin_name, rect_t1, p_low, rect_t2, p_high, bin_color);
     }

//--- Calculate key price levels
   double poc_price = range_low + (poc_bin + 0.5) * bin_size;
   double vah_price = range_low + (va_upper_bin + 1) * bin_size;
   double val_price = range_low + va_lower_bin * bin_size;

   datetime line_t1 = t_start;
   datetime line_t2 = t_end + (datetime)(3 * period_sec);

//--- Draw POC line and label
   string poc_line_name = g_prefix + "POC_Line";
   string poc_text_name = g_prefix + "POC_Text";
   if(InpShowPocLine)
     {
      DrawLevelLine(poc_line_name, line_t1, line_t2, poc_price, InpColorPoc, STYLE_SOLID, 2);
      if(InpShowLabels)
         DrawLevelText(poc_text_name, line_t2, poc_price, StringFormat(" POC: %.*f", _Digits, poc_price), InpColorPoc);
      else
         ObjectDelete(0, poc_text_name);
     }
   else
     {
      ObjectDelete(0, poc_line_name);
      ObjectDelete(0, poc_text_name);
     }

//--- Draw VAH & VAL lines and labels
   string vah_line_name = g_prefix + "VAH_Line";
   string val_line_name = g_prefix + "VAL_Line";
   string vah_text_name = g_prefix + "VAH_Text";
   string val_text_name = g_prefix + "VAL_Text";

   if(InpShowVaLines)
     {
      DrawLevelLine(vah_line_name, line_t1, line_t2, vah_price, InpColorVaLine, STYLE_DASH, 1);
      DrawLevelLine(val_line_name, line_t1, line_t2, val_price, InpColorVaLine, STYLE_DASH, 1);

      if(InpShowLabels)
        {
         DrawLevelText(vah_text_name, line_t2, vah_price, StringFormat(" VAH: %.*f", _Digits, vah_price), InpColorVaLine);
         DrawLevelText(val_text_name, line_t2, val_price, StringFormat(" VAL: %.*f", _Digits, val_price), InpColorVaLine);
        }
      else
        {
         ObjectDelete(0, vah_text_name);
         ObjectDelete(0, val_text_name);
        }
     }
   else
     {
      ObjectDelete(0, vah_line_name);
      ObjectDelete(0, val_line_name);
      ObjectDelete(0, vah_text_name);
      ObjectDelete(0, val_text_name);
     }

   ChartRedraw(0);
   return(rates_total);
  }
//+------------------------------------------------------------------+
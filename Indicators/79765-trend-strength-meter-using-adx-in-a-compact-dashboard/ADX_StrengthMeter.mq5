//+------------------------------------------------------------------+
//|                                              ADX_StrengthMeter.mq5 |
//|                                         Copyright 2026, Author   |
//|                                         https://www.mql5.com     |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Author"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Trend Strength Meter using ADX in a compact dashboard."
#property description "Shows ADX, a strength bar, a strength class and the +DI/-DI direction"
#property description "for up to four timeframes, plus a summary row."

#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//--- inputs
input group "ADX"
input int             InpADXPeriod       = 14;           // ADX period (2 or more)
input bool            InpUseClosedBar    = true;         // Use the last closed bar (false = forming bar)

input group "Timeframes (one dashboard row each)"
input ENUM_TIMEFRAMES InpTF1             = PERIOD_M15;   // Timeframe of row 1
input ENUM_TIMEFRAMES InpTF2             = PERIOD_H1;    // Timeframe of row 2
input ENUM_TIMEFRAMES InpTF3             = PERIOD_H4;    // Timeframe of row 3
input ENUM_TIMEFRAMES InpTF4             = PERIOD_D1;    // Timeframe of row 4

input group "Strength levels (ADX)"
input double          InpLevelWeak       = 20.0;         // ADX from this level: weak trend
input double          InpLevelStrong     = 25.0;         // ADX from this level: strong trend
input double          InpLevelVeryStrong = 40.0;         // ADX from this level: very strong trend

input group "Dashboard"
input bool            InpShowTitle       = true;         // Show the title row
input bool            InpShowSummary     = true;         // Show the summary row (average ADX, alignment)
input int             InpX               = 10;           // Distance from the left chart edge, pixels
input int             InpY               = 20;           // Distance from the top chart edge, pixels
input int             InpFontSize        = 9;            // Font size (7-14); the dashboard scales with it

input group "Colors"
input color           InpBackColor       = C'20,24,32';  // Panel background
input color           InpTextColor       = clrWhiteSmoke; // Text color
input color           InpBullColor       = clrLimeGreen; // Bullish direction (+DI above -DI)
input color           InpBearColor       = clrTomato;    // Bearish direction (-DI above +DI)
input color           InpColorNoTrend    = clrGray;      // Strength color: no trend
input color           InpColorWeak       = clrGoldenrod; // Strength color: weak
input color           InpColorStrong     = clrDodgerBlue; // Strength color: strong
input color           InpColorVeryStrong = clrOrange;    // Strength color: very strong

//--- constants
const int    ROWS      = 4;     // number of timeframe rows
const double ADX_SCALE = 50.0;  // ADX value that fills the strength bar completely

//--- data of one timeframe row
struct SRowData
  {
   double            adx;       // ADX main line
   double            plusDI;    // +DI line
   double            minusDI;   // -DI line
   bool              valid;     // true when the values have been read successfully
   datetime          barTime;   // open time of the current bar of that timeframe (change detector)
  };

SRowData        g_row[4];       // data of the timeframe rows
ENUM_TIMEFRAMES g_tf[4];        // timeframes actually used
int             g_handle[4];    // iADX handles
color           g_clr[4];       // strength colors: 0 no trend, 1 weak, 2 strong, 3 very strong
string          g_className[4]; // strength names
string          g_prefix = "";  // prefix of all chart objects created by this instance
string          g_up     = "";  // up-pointing triangle character
string          g_down   = "";  // down-pointing triangle character
ulong           g_lastRefresh = 0; // last refresh time (forming bar mode), ms

//--- dashboard geometry, pixels
int g_pad, g_rowH, g_titleH, g_barW, g_barH;
int g_colTF, g_colADX, g_colBar, g_colStr, g_colDir;
int g_width, g_height;

//+------------------------------------------------------------------+
//| Returns the strength class of an ADX value (0..3)                |
//+------------------------------------------------------------------+
int StrengthClass(const double adx)
  {
   if(adx >= InpLevelVeryStrong)
      return(3);
   if(adx >= InpLevelStrong)
      return(2);
   if(adx >= InpLevelWeak)
      return(1);
   return(0);
  }
//+------------------------------------------------------------------+
//| Creates a text label                                             |
//+------------------------------------------------------------------+
void MakeLabel(const string name, const int x, const int y, const string text, const color clr)
  {
   if(!ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0))
      return;
   ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpFontSize);
   ObjectSetString(0, name, OBJPROP_FONT, "Arial");
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
  }
//+------------------------------------------------------------------+
//| Creates a filled rectangle                                       |
//+------------------------------------------------------------------+
void MakeRect(const string name, const int x, const int y, const int w, const int h, const color clr)
  {
   if(!ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0))
      return;
   ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_BACK, false);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
  }
//+------------------------------------------------------------------+
//| Changes text and color of a label                                |
//+------------------------------------------------------------------+
void SetText(const string name, const string text, const color clr)
  {
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
  }
//+------------------------------------------------------------------+
//| Changes width and color of a strength bar                        |
//+------------------------------------------------------------------+
void SetBar(const string name, const int width, const color clr)
  {
   ObjectSetInteger(0, name, OBJPROP_XSIZE, MathMax(1, width));
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
  }
//+------------------------------------------------------------------+
//| Object name prefix of a row (rows 0..3 = timeframes, 4 = summary)|
//+------------------------------------------------------------------+
string RowPrefix(const int r)
  {
   return(g_prefix + "R" + IntegerToString(r) + "_");
  }
//+------------------------------------------------------------------+
//| Shows the values of one row. dir: 1 bull, -1 bear, 0 mixed       |
//+------------------------------------------------------------------+
void ShowRow(const int r, const bool valid, const double adx, const int dir)
  {
   string pre = RowPrefix(r);

   if(!valid)
     {
      SetText(pre + "adx", "--", InpTextColor);
      SetBar(pre + "bar", 1, InpColorNoTrend);
      SetText(pre + "str", "n/a", InpColorNoTrend);
      SetText(pre + "dir", "-", InpColorNoTrend);
      return;
     }

   int cls = StrengthClass(adx);
   SetText(pre + "adx", DoubleToString(adx, 1), InpTextColor);
   SetBar(pre + "bar", (int)MathRound(MathMin(adx, ADX_SCALE) / ADX_SCALE * g_barW), g_clr[cls]);
   SetText(pre + "str", g_className[cls], g_clr[cls]);

   if(dir > 0)
      SetText(pre + "dir", g_up + " Bull", InpBullColor);
   else
      if(dir < 0)
         SetText(pre + "dir", g_down + " Bear", InpBearColor);
      else
         SetText(pre + "dir", "Mixed", InpTextColor);
  }
//+------------------------------------------------------------------+
//| Shows all rows and the summary row                               |
//+------------------------------------------------------------------+
void ShowAll()
  {
   double sum   = 0.0;
   int    count = 0, bulls = 0, bears = 0;

   for(int r = 0; r < ROWS; r++)
     {
      int dir = 0;
      if(g_row[r].valid)
        {
         dir = (g_row[r].plusDI > g_row[r].minusDI) ? 1 : -1;
         sum += g_row[r].adx;
         count++;
         if(dir > 0)
            bulls++;
         else
            bears++;
        }
      ShowRow(r, g_row[r].valid, g_row[r].adx, dir);
     }

//--- summary: average ADX and agreement of the directions
   if(InpShowSummary)
     {
      int dirAll = 0;
      if(count > 0 && bulls == count)
         dirAll = 1;
      if(count > 0 && bears == count)
         dirAll = -1;
      ShowRow(ROWS, count > 0, (count > 0) ? sum / (double)count : 0.0, dirAll);
     }
  }
//+------------------------------------------------------------------+
//| Reads ADX, +DI and -DI of row r; returns true if values changed  |
//+------------------------------------------------------------------+
bool ReadRow(const int r, const datetime barTime)
  {
   int    shift = InpUseClosedBar ? 1 : 0;
   double a[1], p[1], m[1];

   if(CopyBuffer(g_handle[r], 0, shift, 1, a) != 1 ||
      CopyBuffer(g_handle[r], 1, shift, 1, p) != 1 ||
      CopyBuffer(g_handle[r], 2, shift, 1, m) != 1)
      return(false);

//--- the indicator may still be calculating (empty values)
   if(a[0] < 0.0 || a[0] > 100.0)
      return(false);

   bool changed = (!g_row[r].valid || a[0] != g_row[r].adx ||
                   p[0] != g_row[r].plusDI || m[0] != g_row[r].minusDI);

   g_row[r].adx     = a[0];
   g_row[r].plusDI  = p[0];
   g_row[r].minusDI = m[0];
   g_row[r].valid   = true;
   g_row[r].barTime = barTime;
   return(changed);
  }
//+------------------------------------------------------------------+
//| Creates all dashboard objects                                    |
//+------------------------------------------------------------------+
void BuildDashboard()
  {
//--- geometry scales with the font size (9 = base size)
   double k = (double)InpFontSize / 9.0;
   g_pad    = (int)MathRound(6.0 * k);
   g_rowH   = (int)MathRound(18.0 * k);
   g_barW   = (int)MathRound(70.0 * k);
   g_barH   = (int)MathRound(8.0 * k);
   g_colTF  = g_pad;
   g_colADX = g_pad + (int)MathRound(40.0 * k);
   g_colBar = g_pad + (int)MathRound(86.0 * k);
   g_colStr = g_colBar + g_barW + (int)MathRound(8.0 * k);
   g_colDir = g_colStr + (int)MathRound(78.0 * k);
   g_width  = g_colDir + (int)MathRound(52.0 * k) + g_pad;
   g_titleH = InpShowTitle ? g_rowH : 0;

   int rowCount = InpShowSummary ? ROWS + 1 : ROWS;
   g_height = g_pad + g_titleH + rowCount * g_rowH + g_pad;

//--- panel background (created first so that it stays below the other objects)
   MakeRect(g_prefix + "bg", InpX, InpY, g_width, g_height, InpBackColor);

   if(InpShowTitle)
      MakeLabel(g_prefix + "title", InpX + g_pad, InpY + g_pad - 1,
                "ADX Trend Strength (" + IntegerToString(InpADXPeriod) + ")", InpTextColor);

//--- rows: timeframe, ADX value, strength bar (track + fill), strength class, direction
   for(int r = 0; r < rowCount; r++)
     {
      string pre  = RowPrefix(r);
      int    rowY = InpY + g_pad + g_titleH + r * g_rowH;
      string tfName = "ALL";
      if(r < ROWS)
         tfName = StringSubstr(EnumToString(g_tf[r]), 7);

      MakeLabel(pre + "tf", InpX + g_colTF, rowY + 1, tfName, InpTextColor);
      MakeLabel(pre + "adx", InpX + g_colADX, rowY + 1, "--", InpTextColor);
      MakeRect(pre + "trk", InpX + g_colBar, rowY + (g_rowH - g_barH) / 2, g_barW, g_barH, C'48,54,66');
      MakeRect(pre + "bar", InpX + g_colBar, rowY + (g_rowH - g_barH) / 2, 1, g_barH, InpColorNoTrend);
      MakeLabel(pre + "str", InpX + g_colStr, rowY + 1, "n/a", InpColorNoTrend);
      MakeLabel(pre + "dir", InpX + g_colDir, rowY + 1, "-", InpColorNoTrend);
     }

   ShowAll();
  }
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- validate inputs
   if(InpADXPeriod < 2)
     {
      Print("InpADXPeriod must be 2 or more.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpFontSize < 7 || InpFontSize > 14)
     {
      Print("InpFontSize must be between 7 and 14.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpLevelWeak <= 0.0 || InpLevelStrong <= InpLevelWeak ||
      InpLevelVeryStrong <= InpLevelStrong || InpLevelVeryStrong >= 100.0)
     {
      Print("Levels must satisfy: 0 < InpLevelWeak < InpLevelStrong < InpLevelVeryStrong < 100.");
      return(INIT_PARAMETERS_INCORRECT);
     }

//--- timeframes (PERIOD_CURRENT means the chart timeframe)
   g_tf[0] = (InpTF1 == PERIOD_CURRENT) ? (ENUM_TIMEFRAMES)_Period : InpTF1;
   g_tf[1] = (InpTF2 == PERIOD_CURRENT) ? (ENUM_TIMEFRAMES)_Period : InpTF2;
   g_tf[2] = (InpTF3 == PERIOD_CURRENT) ? (ENUM_TIMEFRAMES)_Period : InpTF3;
   g_tf[3] = (InpTF4 == PERIOD_CURRENT) ? (ENUM_TIMEFRAMES)_Period : InpTF4;

//--- one iADX handle per row
   for(int r = 0; r < ROWS; r++)
     {
      g_handle[r] = iADX(_Symbol, g_tf[r], InpADXPeriod);
      if(g_handle[r] == INVALID_HANDLE)
        {
         Print("Cannot create the ADX handle for ", EnumToString(g_tf[r]), ", error ", GetLastError());
         return(INIT_FAILED);
        }
      g_row[r].valid   = false;
      g_row[r].barTime = 0;
     }

//--- strength colors and names, direction symbols
   g_clr[0] = InpColorNoTrend;
   g_clr[1] = InpColorWeak;
   g_clr[2] = InpColorStrong;
   g_clr[3] = InpColorVeryStrong;
   g_className[0] = "No trend";
   g_className[1] = "Weak";
   g_className[2] = "Strong";
   g_className[3] = "Very strong";
   g_up   = ShortToString(0x25B2);
   g_down = ShortToString(0x25BC);

   g_prefix = "ADXM_" + IntegerToString((long)GetMicrosecondCount()) + "_";
   IndicatorSetString(INDICATOR_SHORTNAME, "ADX Strength Meter (" + IntegerToString(InpADXPeriod) + ")");

   BuildDashboard();
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//--- release the indicator handles
   for(int r = 0; r < ROWS; r++)
      if(g_handle[r] != INVALID_HANDLE)
         IndicatorRelease(g_handle[r]);

//--- remove every object created by this instance
   ObjectsDeleteAll(0, g_prefix);
   ChartRedraw(0);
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
//--- the dashboard has no history to calculate: prev_calculated == 0 only forces a first refresh
   bool force   = (prev_calculated == 0);
   bool changed = force;

//--- forming bar mode: refresh at most four times per second
   bool refreshForming = false;
   ulong now = GetTickCount64();
   if(!InpUseClosedBar && now - g_lastRefresh >= 250)
     {
      refreshForming = true;
      g_lastRefresh  = now;
     }

   for(int r = 0; r < ROWS; r++)
     {
      //--- closed bar mode: values change only when a new bar of that timeframe appears
      datetime barTime = iTime(_Symbol, g_tf[r], 0);
      bool need = force || !g_row[r].valid || refreshForming ||
                  (barTime != 0 && barTime != g_row[r].barTime);

      if(need && ReadRow(r, barTime))
         changed = true;
     }

   if(changed)
     {
      ShowAll();
      ChartRedraw(0);
     }

   return(rates_total);
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//|                                               BosChochLabels.mq5 |
//|                                     Copyright 2026, Your Name    |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Your Name"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Break of Structure (BOS) and Change of Character (CHoCH) labels."
#property description "Swings are detected with fractals; every break of the last swing"
#property description "is labeled BOS (trend continues) or CHoCH (trend reverses)."

#property indicator_chart_window
#property indicator_plots   0

//--- Types ----------------------------------------------------------
enum ENUM_BREAK_MODE
  {
   BREAK_CLOSE,                         // A bar must close beyond the swing
   BREAK_WICK                           // A High/Low beyond the swing is enough
  };

struct BreakObj
  {
   string            line;              // name of the level line
   string            text;              // name of the text label
  };

//--- Inputs ---------------------------------------------------------
input group "Structure"
input int             InpSwingBars    = 3;             // Bars on each side that define a swing (1-20)
input ENUM_BREAK_MODE InpBreakMode    = BREAK_CLOSE;   // How a swing is broken
input int             InpLookbackBars = 500;           // Bars scanned at start (30-5000)
input int             InpMaxLabels    = 40;            // Maximum number of breaks kept on the chart (1-300)

input group "Display"
input bool            InpShowBos      = true;          // Show BOS (continuation) labels
input bool            InpShowChoch    = true;          // Show CHoCH (reversal) labels
input color           InpBosColor     = clrWhite;      // BOS color
input color           InpChochColor   = clrSilver;     // CHoCH color
input ENUM_LINE_STYLE InpBosStyle     = STYLE_DASH;    // BOS line style
input ENUM_LINE_STYLE InpChochStyle   = STYLE_DOT;     // CHoCH line style
input int             InpLineWidth    = 1;             // Line width (1-5; dash/dot styles need 1)
input int             InpFontSize     = 9;             // Label font size (6-20)

input group "Alerts"
input bool            InpAlertNew     = false;         // Alert when a BOS/CHoCH is confirmed on a closed bar

//--- Constants and globals -------------------------------------------
#define PREFIX "Bos_"                   // prefix of all chart objects created

//--- market structure state
double   g_highPrice = 0.0;             // price of the last confirmed swing high
int      g_highBar   = 0;               // bar index of that swing high
bool     g_highValid = false;           // true while that swing high is not broken yet
double   g_lowPrice  = 0.0;             // price of the last confirmed swing low
int      g_lowBar    = 0;               // bar index of that swing low
bool     g_lowValid  = false;           // true while that swing low is not broken yet
int      g_trend     = 0;               // +1 bullish, -1 bearish, 0 not defined yet

//--- objects and processing state
BreakObj g_objs[];                      // breaks kept on the chart, oldest first
int      g_nObjs     = 0;               // number of entries in g_objs
int      g_nextBar   = 0;               // index of the next closed bar to process
bool     g_dirty     = false;           // true when the chart needs a redraw

//+------------------------------------------------------------------+
//| Clears objects and market structure state                        |
//+------------------------------------------------------------------+
void ResetState()
  {
   ObjectsDeleteAll(0, PREFIX);
   ArrayResize(g_objs, 0);
   g_nObjs     = 0;
   g_highValid = false;
   g_lowValid  = false;
   g_trend     = 0;
   g_dirty     = true;
  }

//+------------------------------------------------------------------+
//| Draws one break: a level line and a text label                   |
//+------------------------------------------------------------------+
void DrawBreak(const bool up, const bool isBos, const double level, const int levelBar,
               const int breakBar, const datetime &time[])
  {
   color           clr   = isBos ? InpBosColor : InpChochColor;
   ENUM_LINE_STYLE style = isBos ? InpBosStyle : InpChochStyle;
   string          key   = IntegerToString((long)time[breakBar]) + (up ? "_U" : "_D");
   string          line  = PREFIX + "L_" + key;
   string          text  = PREFIX + "T_" + key;

//--- the line starts at the swing bar and ends at the bar that broke it
   if(ObjectCreate(0, line, OBJ_TREND, 0, time[levelBar], level, time[breakBar], level))
     {
      ObjectSetInteger(0, line, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, line, OBJPROP_STYLE, style);
      ObjectSetInteger(0, line, OBJPROP_WIDTH, InpLineWidth);
      ObjectSetInteger(0, line, OBJPROP_RAY_RIGHT, false);
      ObjectSetInteger(0, line, OBJPROP_BACK, true);
      ObjectSetInteger(0, line, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, line, OBJPROP_HIDDEN, true);
     }

//--- the label sits in the middle of the line: above it for an up-break, below for a down-break
   int midBar = (levelBar + breakBar) / 2;
   if(ObjectCreate(0, text, OBJ_TEXT, 0, time[midBar], level))
     {
      ObjectSetString(0, text, OBJPROP_TEXT, isBos ? "BOS" : "CHoCH");
      ObjectSetInteger(0, text, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, text, OBJPROP_FONTSIZE, InpFontSize);
      ObjectSetInteger(0, text, OBJPROP_ANCHOR, up ? ANCHOR_LOWER : ANCHOR_UPPER);
      ObjectSetInteger(0, text, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, text, OBJPROP_HIDDEN, true);
     }

//--- remember the names; drop the oldest break if the limit is exceeded
   ArrayResize(g_objs, g_nObjs + 1);
   g_objs[g_nObjs].line = line;
   g_objs[g_nObjs].text = text;
   g_nObjs++;
   if(g_nObjs > InpMaxLabels)
     {
      ObjectDelete(0, g_objs[0].line);
      ObjectDelete(0, g_objs[0].text);
      for(int k = 0; k < g_nObjs - 1; k++)
         g_objs[k] = g_objs[k + 1];
      g_nObjs--;
      ArrayResize(g_objs, g_nObjs);
     }
   g_dirty = true;
  }

//+------------------------------------------------------------------+
//| Handles a confirmed break of the last swing high (up) or low     |
//+------------------------------------------------------------------+
void RegisterBreak(const bool up, const int breakBar, const datetime &time[], const bool notify)
  {
   double level    = up ? g_highPrice : g_lowPrice;
   int    levelBar = up ? g_highBar : g_lowBar;

//--- same direction as the current trend = BOS, opposite = CHoCH
//--- the very first break only defines the trend and gets no label
   bool hasLabel = (g_trend != 0);
   bool isBos    = (up && g_trend > 0) || (!up && g_trend < 0);
   g_trend = up ? 1 : -1;
   if(!hasLabel)
      return;

   if((isBos && !InpShowBos) || (!isBos && !InpShowChoch))
      return;                                               // this kind of label is switched off

   DrawBreak(up, isBos, level, levelBar, breakBar, time);

   if(notify && InpAlertNew)
      Alert(StringFormat("%s %s: %s %s at %s", _Symbol,
                         StringSubstr(EnumToString(_Period), 7),
                         up ? "Bullish" : "Bearish", isBos ? "BOS" : "CHoCH",
                         DoubleToString(level, _Digits)));
  }

//+------------------------------------------------------------------+
//| Processes the closed bar j: breaks first, then new swings        |
//+------------------------------------------------------------------+
void ProcessBar(const int j, const datetime &time[], const double &open[],
                const double &high[], const double &low[], const double &close[],
                const bool notify)
  {
//--- 1) did bar j break the last swing high and/or the last swing low?
   bool brokeUp = false, brokeDn = false;
   if(g_highValid)
      brokeUp = ((InpBreakMode == BREAK_CLOSE) ? close[j] : high[j]) > g_highPrice;
   if(g_lowValid)
      brokeDn = ((InpBreakMode == BREAK_CLOSE) ? close[j] : low[j]) < g_lowPrice;

//--- a wide bar can break both sides in wick mode: keep only the side of its direction
   bool both = (brokeUp && brokeDn);
   if(both)
     {
      if(close[j] >= open[j])
         brokeDn = false;
      else
         brokeUp = false;
     }

   if(brokeUp)
     {
      RegisterBreak(true, j, time, notify);
      g_highValid = false;                                  // a swing can be broken only once
     }
   if(brokeDn)
     {
      RegisterBreak(false, j, time, notify);
      g_lowValid = false;
     }
   if(both)
     {
      g_highValid = false;
      g_lowValid  = false;
     }

//--- 2) swing candidate s = j - N is confirmed now that N bars followed it
   int s = j - InpSwingBars;
   if(s < InpSwingBars)
      return;
   bool isHigh = true, isLow = true;
   for(int t = s - InpSwingBars; t <= s + InpSwingBars; t++)
     {
      if(t == s)
         continue;
      if(high[t] >= high[s])
         isHigh = false;                                    // not a strict maximum
      if(low[t] <= low[s])
         isLow = false;                                     // not a strict minimum
     }
   if(isHigh)
     {
      g_highPrice = high[s];
      g_highBar   = s;
      g_highValid = true;
     }
   if(isLow)
     {
      g_lowPrice = low[s];
      g_lowBar   = s;
      g_lowValid = true;
     }
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpSwingBars < 1 || InpSwingBars > 20 || InpLookbackBars < 30 || InpLookbackBars > 5000 ||
      InpMaxLabels < 1 || InpMaxLabels > 300 || InpLineWidth < 1 || InpLineWidth > 5 ||
      InpFontSize < 6 || InpFontSize > 20)
     {
      Print("BosChochLabels: please check the input ranges shown in the input comments");
      return INIT_PARAMETERS_INCORRECT;
     }
   g_nObjs   = 0;
   g_nextBar = 0;
   IndicatorSetString(INDICATOR_SHORTNAME, "BosChochLabels");
   return INIT_SUCCEEDED;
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
   if(rates_total < 4 * InpSwingBars + 2)
      return 0;

   int last = rates_total - 1;                              // index of the forming bar

//--- first call (or history reload): start from scratch, scan a limited history
   bool full = (prev_calculated == 0 || last < g_nextBar);
   if(full)
     {
      ResetState();
      g_nextBar = MathMax(0, last - InpLookbackBars);
     }

//--- structure is evaluated on closed bars only, so labels never repaint
   for(int j = g_nextBar; j <= last - 1; j++)
      ProcessBar(j, time, open, high, low, close, !full);
   g_nextBar = MathMax(g_nextBar, last);

   if(g_dirty)
     {
      ChartRedraw();
      g_dirty = false;
     }
   return rates_total;
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, PREFIX);         // remove all lines and labels
   ChartRedraw();
  }
//+------------------------------------------------------------------+

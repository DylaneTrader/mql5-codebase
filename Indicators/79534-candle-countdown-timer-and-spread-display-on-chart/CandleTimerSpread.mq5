//+------------------------------------------------------------------+
//|                                             CandleTimerSpread.mq5|
//|                                     Copyright 2026, Your Name    |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Your Name"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Candle Countdown Timer and Spread Display."
#property description "Shows the time left until the current candle closes and the"
#property description "current spread in a chart corner. Updates every second."

#property indicator_chart_window
#property indicator_plots   0

//--- Types ----------------------------------------------------------
enum ENUM_SPREAD_UNIT
  {
   SPREAD_POINTS,                       // Points
   SPREAD_PIPS                          // Pips (1 pip = 10 points on 3/5-digit symbols)
  };

//--- Inputs ---------------------------------------------------------
input group "Display"
input bool             InpShowCountdown   = true;             // Show candle countdown timer
input bool             InpShowSpread      = true;             // Show current spread
input ENUM_SPREAD_UNIT InpSpreadUnit      = SPREAD_POINTS;    // Spread unit
input int              InpSpreadWarnLevel = 0;                // Warning level in points (0 = no warning)

input group "Position"
input ENUM_BASE_CORNER InpCorner          = CORNER_RIGHT_UPPER; // Chart corner
input int              InpXDistance       = 10;               // Horizontal distance from the corner, pixels
input int              InpYDistance       = 20;               // Vertical distance from the corner, pixels

input group "Font and colors"
input string           InpFontName        = "Consolas";       // Font name
input int              InpFontSize        = 12;               // Font size (6-40)
input color            InpTextColor       = clrWhite;         // Text color
input color            InpWarnColor       = clrTomato;        // Spread color when above the warning level

//--- Constants and globals -------------------------------------------
#define PREFIX "CdSp_"                  // prefix of all chart objects created

const string NAME_TIMER  = PREFIX + "Timer";    // countdown label name
const string NAME_SPREAD = PREFIX + "Spread";   // spread label name

datetime g_barTime     = 0;             // open time of the current bar (set in OnCalculate)
string   g_cacheTimer  = "";            // last text shown in the countdown label
string   g_cacheSpread = "";            // last text shown in the spread label
color    g_cacheClrT   = clrNONE;       // last color of the countdown label
color    g_cacheClrS   = clrNONE;       // last color of the spread label

//+------------------------------------------------------------------+
//| Creates one corner label (re-uses it if it already exists)       |
//+------------------------------------------------------------------+
void CreateLabel(const string name, const int row)
  {
//--- anchor must match the corner so that text grows away from the edge
   ENUM_ANCHOR_POINT anchor = ANCHOR_LEFT_UPPER;
   switch(InpCorner)
     {
      case CORNER_RIGHT_UPPER:
         anchor = ANCHOR_RIGHT_UPPER;
         break;
      case CORNER_LEFT_LOWER:
         anchor = ANCHOR_LEFT_LOWER;
         break;
      case CORNER_RIGHT_LOWER:
         anchor = ANCHOR_RIGHT_LOWER;
         break;
      default:
         anchor = ANCHOR_LEFT_UPPER;
     }

   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);

   int step = (int)(InpFontSize * 2.0);                     // line spacing in pixels
   ObjectSetInteger(0, name, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, InpXDistance);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, InpYDistance + row * step);
   ObjectSetString(0, name, OBJPROP_FONT, InpFontName);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpFontSize);
   ObjectSetInteger(0, name, OBJPROP_COLOR, InpTextColor);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
  }

//+------------------------------------------------------------------+
//| Writes text/color to a label only if they changed.               |
//| Returns true when the label was modified.                        |
//+------------------------------------------------------------------+
bool SetLabel(const string name, const string text, const color clr,
              string &cacheText, color &cacheClr)
  {
   if(text == cacheText && clr == cacheClr)
      return false;
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   cacheText = text;
   cacheClr  = clr;
   return true;
  }

//+------------------------------------------------------------------+
//| Time left until the current candle closes, as text               |
//+------------------------------------------------------------------+
string CountdownText()
  {
   datetime barTime = (g_barTime > 0) ? g_barTime : iTime(_Symbol, _Period, 0);
   if(barTime == 0)
      return "--:--";                                       // no data yet

//--- TimeTradeServer() keeps running between ticks, TimeCurrent() does not
   long rem = (long)(barTime + PeriodSeconds() - TimeTradeServer());
   if(rem < 0)
      rem = 0;                                              // bar overdue (e.g. market closed)

   int d = (int)(rem / 86400);
   int h = (int)((rem % 86400) / 3600);
   int m = (int)((rem % 3600) / 60);
   int s = (int)(rem % 60);

   if(d > 0)
      return StringFormat("%dd %02d:%02d:%02d", d, h, m, s);
   if(h > 0)
      return StringFormat("%02d:%02d:%02d", h, m, s);
   return StringFormat("%02d:%02d", m, s);
  }

//+------------------------------------------------------------------+
//| Current spread as text; sets 'clr' to the normal or warn color   |
//+------------------------------------------------------------------+
string SpreadText(color &clr)
  {
   clr = InpTextColor;
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   if(ask <= 0.0 || bid <= 0.0)
      return "n/a";

   double points = (ask - bid) / _Point;                    // spread in points
   if(InpSpreadWarnLevel > 0 && points > InpSpreadWarnLevel)
      clr = InpWarnColor;

   if(InpSpreadUnit == SPREAD_PIPS)
     {
      int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
      double factor = (digits == 3 || digits == 5) ? 10.0 : 1.0;
      return DoubleToString(points / factor, 1) + " pips";
     }
   return DoubleToString(points, 0) + " pts";
  }

//+------------------------------------------------------------------+
//| Refreshes both labels; redraws the chart only if something changed|
//+------------------------------------------------------------------+
void Refresh()
  {
   bool changed = false;

   if(InpShowCountdown)
      changed |= SetLabel(NAME_TIMER, "Candle " + CountdownText(), InpTextColor,
                          g_cacheTimer, g_cacheClrT);

   if(InpShowSpread)
     {
      color clr;
      string text = "Spread " + SpreadText(clr);
      changed |= SetLabel(NAME_SPREAD, text, clr, g_cacheSpread, g_cacheClrS);
     }

   if(changed)
      ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpFontSize < 6 || InpFontSize > 40 || InpXDistance < 0 || InpYDistance < 0 ||
      InpSpreadWarnLevel < 0)
     {
      Print("CandleTimerSpread: check InpFontSize (6-40), distances (>= 0) and InpSpreadWarnLevel (>= 0)");
      return INIT_PARAMETERS_INCORRECT;
     }

//--- stack the visible labels from the chosen corner
   int row = 0;
   if(InpShowCountdown)
      CreateLabel(NAME_TIMER, row++);
   if(InpShowSpread)
      CreateLabel(NAME_SPREAD, row++);

//--- a one-second timer keeps the countdown alive even without new ticks
   if(!EventSetTimer(1))
     {
      Print("CandleTimerSpread: cannot set the timer");
      return INIT_FAILED;
     }

   IndicatorSetString(INDICATOR_SHORTNAME, "CandleTimerSpread");
   Refresh();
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
   if(rates_total < 1)
      return 0;

//--- only the open time of the last bar is needed; no history is scanned
   g_barTime = time[rates_total - 1];

//--- tick-by-tick refresh of the spread (the timer handles the countdown)
   Refresh();
   return rates_total;
  }

//+------------------------------------------------------------------+
//| Timer function: called every second                              |
//+------------------------------------------------------------------+
void OnTimer()
  {
   Refresh();
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();                    // stop the timer
   ObjectsDeleteAll(0, PREFIX);         // remove both labels
   ChartRedraw();
  }
//+------------------------------------------------------------------+

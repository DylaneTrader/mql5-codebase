//+------------------------------------------------------------------+
//|                                            CandleTimerSpread.mq5 |
//|                                  Copyright 2026, Rishabh Trivedi |
//|                           https://www.mql5.com/en/users/rish9295 |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Rishabh Trivedi"
#property link        "https://www.mql5.com/en/users/rish9295"
#property version     "1.00"
#property description "Shows the time left until the current candle closes and the live spread."
#property description "Works on every symbol and timeframe. Updates every second, even without ticks."
#property indicator_chart_window
#property indicator_plots 0

//--- inputs
input ENUM_BASE_CORNER InpCorner     = CORNER_RIGHT_LOWER; // Corner
input int              InpX          = 10;                 // X offset (pixels)
input int              InpY          = 20;                 // Y offset (pixels)
input color            InpColor      = clrSilver;          // Text colour
input color            InpWarnColor  = clrOrange;          // Colour in the last 10% of the candle
input int              InpFontSize   = 10;                 // Font size
input string           InpFont       = "Consolas";         // Font
input bool             InpShowSpread = true;               // Show spread

#define LABEL_NAME "CandleTimerSpread_label"

//+------------------------------------------------------------------+
int OnInit()
  {
   EventSetTimer(1);
   DrawLabel();
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectDelete(0, LABEL_NAME);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const int begin,
                const double &price[])
  {
   DrawLabel();
   return(rates_total);
  }

//+------------------------------------------------------------------+
void OnTimer()
  {
   DrawLabel();
  }

//+------------------------------------------------------------------+
//| Format seconds as d hh:mm:ss / hh:mm:ss / mm:ss                  |
//+------------------------------------------------------------------+
string FormatSeconds(long secs)
  {
   if(secs < 0)
      secs = 0;
   int d = (int)(secs / 86400);
   secs %= 86400;
   int h = (int)(secs / 3600);
   secs %= 3600;
   int m = (int)(secs / 60);
   int s = (int)(secs % 60);
   if(d > 0)
      return(StringFormat("%dd %02d:%02d:%02d", d, h, m, s));
   if(h > 0)
      return(StringFormat("%02d:%02d:%02d", h, m, s));
   return(StringFormat("%02d:%02d", m, s));
  }

//+------------------------------------------------------------------+
ENUM_ANCHOR_POINT AnchorForCorner(ENUM_BASE_CORNER corner)
  {
   switch(corner)
     {
      case CORNER_LEFT_UPPER:
         return(ANCHOR_LEFT_UPPER);
      case CORNER_RIGHT_UPPER:
         return(ANCHOR_RIGHT_UPPER);
      case CORNER_LEFT_LOWER:
         return(ANCHOR_LEFT_LOWER);
      default:
         return(ANCHOR_RIGHT_LOWER);
     }
  }

//+------------------------------------------------------------------+
//| Build the text and update the label                              |
//+------------------------------------------------------------------+
void DrawLabel()
  {
   datetime bar_open = iTime(_Symbol, _Period, 0);
   if(bar_open == 0)
      return;

   long period_secs = PeriodSeconds(_Period);
   // TimeTradeServer() keeps running between ticks, unlike TimeCurrent()
   long left = (long)bar_open + period_secs - (long)TimeTradeServer();

   string text;
   color  clr = InpColor;
   if(left <= 0)
      text = "Bar closes: waiting for tick";
   else
     {
      text = "Bar closes in " + FormatSeconds(left);
      if(period_secs > 0 && left * 10 <= period_secs)
         clr = InpWarnColor;
     }

   if(InpShowSpread)
     {
      long spread = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
      text += StringFormat("  |  Spread %d pts", (int)spread);
     }

   if(ObjectFind(0, LABEL_NAME) < 0)
     {
      ObjectCreate(0, LABEL_NAME, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, LABEL_NAME, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, LABEL_NAME, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, LABEL_NAME, OBJPROP_BACK, false);
     }
   ObjectSetInteger(0, LABEL_NAME, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, LABEL_NAME, OBJPROP_ANCHOR, AnchorForCorner(InpCorner));
   ObjectSetInteger(0, LABEL_NAME, OBJPROP_XDISTANCE, InpX);
   ObjectSetInteger(0, LABEL_NAME, OBJPROP_YDISTANCE, InpY);
   ObjectSetInteger(0, LABEL_NAME, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, LABEL_NAME, OBJPROP_FONTSIZE, InpFontSize);
   ObjectSetString(0, LABEL_NAME, OBJPROP_FONT, InpFont);
   ObjectSetString(0, LABEL_NAME, OBJPROP_TEXT, text);
   ChartRedraw();
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//|                                          EzoO_News_Countdown.mq5 |
//|                                Copyright 2026, EzoO Bots |
//|  Countdown to the next important economic news from the built-in |
//|  MetaTrader 5 economic calendar, with vertical lines on the chart|
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, EzoO Bots"
#property version   "1.00"
#property description "Countdown to the next economic news from the built-in MetaTrader 5 calendar."
#property description "Marks every event with a vertical line and a before/after zone. No web requests needed."
#property indicator_chart_window
#property indicator_plots 0

enum ENUM_MIN_IMPORTANCE
  {
   IMP_LOW    = 1,   // Low and above
   IMP_MEDIUM = 2,   // Medium and above
   IMP_HIGH   = 3    // High only
  };

input ENUM_MIN_IMPORTANCE InpImportance = IMP_HIGH;   // Minimum importance
input string  InpCurrencies = "";                     // Currencies (empty = symbol currencies, e.g. USD,EUR)
input int     InpAheadHours = 48;                     // Look ahead (hours)
input int     InpBackHours  = 12;                     // Keep past events on the chart (hours)
input int     InpBeforeMin  = 15;                     // Zone before the news (minutes, 0 = off)
input int     InpAfterMin   = 15;                     // Zone after the news (minutes, 0 = off)
input int     InpListCount  = 3;                      // Upcoming events in the panel
input ENUM_BASE_CORNER InpCorner = CORNER_LEFT_LOWER; // Panel corner
input color   InpCHigh      = clrRed;                 // High importance colour
input color   InpCMed       = clrOrange;              // Medium importance colour
input color   InpColLow       = clrNONE;                // Low importance colour (None = auto)
input color   InpTextColor       = clrNONE;                // Panel text colour (None = auto)

struct NewsItem
  {
   datetime t;
   string   name;
   string   cur;
   int      imp;
  };

string   PFX = "EzNC_";
NewsItem g_news[];
datetime g_loaded = 0;

//--- helpers: light / dark chart background and screen DPI scale
bool IsLightBg()
  {
   color bg = (color)ChartGetInteger(0, CHART_COLOR_BACKGROUND);
   uint u = (uint)bg;
   int r = (int)(u & 0xFF), g = (int)((u >> 8) & 0xFF), b = (int)((u >> 16) & 0xFF);
   return((r * 299 + g * 587 + b * 114) / 1000 > 128);
  }
color Pick(const color user, const color onLight, const color onDark)
  {
   if(user != clrNONE) return(user);
   return(IsLightBg() ? onLight : onDark);
  }
int S(const int v)
  {
   double k = TerminalInfoInteger(TERMINAL_SCREEN_DPI) / 96.0;
   if(k < 1.0) k = 1.0;
   return((int)MathRound(v * k));
  }


//+------------------------------------------------------------------+
int OnInit()
  {
   if(MQLInfoInteger(MQL_TESTER))
      Print("EzoO News Countdown: the economic calendar is not available in the Strategy Tester");
   EventSetTimer(1);
   Load();
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0, PFX);
   ChartRedraw();
  }

int OnCalculate(const int rates_total, const int prev_calculated, const int begin, const double &price[])
  {
   return(rates_total);
  }

void OnTimer()
  {
   if(TimeLocal() - g_loaded >= 300) Load();
   Panel();
  }

//+------------------------------------------------------------------+
void Currencies(string &out[])
  {
   ArrayResize(out, 0);
   string s = InpCurrencies;
   StringReplace(s, " ", "");
   if(s == "")
     {
      string b = SymbolInfoString(_Symbol, SYMBOL_CURRENCY_BASE);
      string p = SymbolInfoString(_Symbol, SYMBOL_CURRENCY_PROFIT);
      s = p;
      if(b != p && StringLen(b) == 3 && b != "XAU" && b != "XAG") s = b + "," + p;
     }
   StringToUpper(s);
   StringSplit(s, ',', out);
  }

color ImpColor(const int imp)
  {
   if(imp >= 3) return(InpCHigh);
   if(imp == 2) return(InpCMed);
   return(Pick(InpColLow, clrDimGray, clrSilver));
  }

//+------------------------------------------------------------------+
void Load()
  {
   g_loaded = TimeLocal();
   ArrayResize(g_news, 0);
   datetime now = TimeTradeServer();
   string cur[];
   Currencies(cur);
   for(int c = 0; c < ArraySize(cur); c++)
     {
      if(StringLen(cur[c]) != 3) continue;
      MqlCalendarValue v[];
      if(CalendarValueHistory(v, now - InpBackHours * 3600, now + InpAheadHours * 3600, NULL, cur[c]) <= 0) continue;
      for(int i = 0; i < ArraySize(v); i++)
        {
         MqlCalendarEvent e;
         if(!CalendarEventById(v[i].event_id, e)) continue;
         int imp = (int)e.importance;
         if(imp < (int)InpImportance) continue;
         int k = ArraySize(g_news);
         ArrayResize(g_news, k + 1);
         g_news[k].t    = v[i].time;
         g_news[k].name = e.name;
         g_news[k].cur  = cur[c];
         g_news[k].imp  = imp;
        }
     }
   // sort by time
   int n = ArraySize(g_news);
   for(int i = 1; i < n; i++)
     {
      NewsItem x = g_news[i];
      int j = i - 1;
      while(j >= 0 && g_news[j].t > x.t) { g_news[j + 1] = g_news[j]; j--; }
      g_news[j + 1] = x;
     }
   Lines();
  }

//+------------------------------------------------------------------+
void VLine(const string n, const datetime t, const color c, const ENUM_LINE_STYLE st, const string tip)
  {
   if(ObjectFind(0, n) < 0) ObjectCreate(0, n, OBJ_VLINE, 0, t, 0);
   ObjectSetInteger(0, n, OBJPROP_TIME, 0, t);
   ObjectSetInteger(0, n, OBJPROP_COLOR, c);
   ObjectSetInteger(0, n, OBJPROP_STYLE, st);
   ObjectSetInteger(0, n, OBJPROP_BACK, true);
   ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
   ObjectSetString(0, n, OBJPROP_TOOLTIP, tip);
  }

void Lines()
  {
   ObjectsDeleteAll(0, PFX + "L");
   for(int i = 0; i < ArraySize(g_news); i++)
     {
      string tip = g_news[i].cur + " " + g_news[i].name + "  " + TimeToString(g_news[i].t, TIME_DATE | TIME_MINUTES);
      color  c   = ImpColor(g_news[i].imp);
      string id  = PFX + "L" + IntegerToString(i);
      VLine(id, g_news[i].t, c, STYLE_SOLID, tip);
      if(InpBeforeMin > 0) VLine(id + "b", g_news[i].t - InpBeforeMin * 60, c, STYLE_DOT, tip);
      if(InpAfterMin  > 0) VLine(id + "a", g_news[i].t + InpAfterMin * 60,  c, STYLE_DOT, tip);
     }
   ChartRedraw();
  }

//+------------------------------------------------------------------+
string Fmt(long s)
  {
   if(s < 0) s = 0;
   int d = (int)(s / 86400), h = (int)((s % 86400) / 3600), m = (int)((s % 3600) / 60), x = (int)(s % 60);
   if(d > 0) return(StringFormat("%dd %02d:%02d", d, h, m));
   return(StringFormat("%02d:%02d:%02d", h, m, x));
  }

void Row(const int i, const string txt, const color c)
  {
   string n = PFX + "P" + IntegerToString(i);
   if(ObjectFind(0, n) < 0) ObjectCreate(0, n, OBJ_LABEL, 0, 0, 0);
   bool lower = (InpCorner == CORNER_LEFT_LOWER || InpCorner == CORNER_RIGHT_LOWER);
   bool right = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER);
   ObjectSetInteger(0, n, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, n, OBJPROP_ANCHOR, right ? (lower ? ANCHOR_RIGHT_LOWER : ANCHOR_RIGHT_UPPER)
                                                : (lower ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER));
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, S(10));
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, S(12 + (lower ? (InpListCount - i) : i) * 16));
   ObjectSetString(0, n, OBJPROP_TEXT, txt);
   ObjectSetString(0, n, OBJPROP_FONT, "Consolas");
   ObjectSetInteger(0, n, OBJPROP_FONTSIZE, 9);
   ObjectSetInteger(0, n, OBJPROP_COLOR, c);
   ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
  }

void Panel()
  {
   datetime now = TimeTradeServer();
   int shown = 0;
   Row(0, "Next news (" + (InpImportance == IMP_HIGH ? "high" : InpImportance == IMP_MEDIUM ? "medium+" : "all") + ")", Pick(InpTextColor, clrBlack, clrSilver));
   for(int i = 0; i < ArraySize(g_news) && shown < InpListCount; i++)
     {
      long left = (long)(g_news[i].t - now);
      if(left < -(long)InpAfterMin * 60) continue;
      string when = left > 0 ? "in " + Fmt(left) : "NOW";
      string nm   = g_news[i].name;
      if(StringLen(nm) > 34) nm = StringSubstr(nm, 0, 33) + ".";
      shown++;
      Row(shown, g_news[i].cur + " " + nm + "  " + when, ImpColor(g_news[i].imp));
     }
   if(shown == 0) { shown = 1; Row(1, "no events in the next " + IntegerToString(InpAheadHours) + "h", Pick(InpTextColor, clrBlack, clrSilver)); }
   for(int k = shown + 1; k <= InpListCount; k++) ObjectDelete(0, PFX + "P" + IntegerToString(k));
   ChartRedraw();
  }
//+------------------------------------------------------------------+

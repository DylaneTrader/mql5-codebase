//+------------------------------------------------------------------+
//|                                                RSI_MiniScanner.mq5 |
//|                                         Copyright 2026, Author   |
//|                                         https://www.mql5.com     |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Author"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Market Watch Mini Scanner: RSI overbought / oversold across symbols."
#property description "Shows the RSI of the Market Watch symbols (or of a custom list) in a compact"
#property description "dashboard, sorted and color-coded, with optional alerts."

#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//+------------------------------------------------------------------+
//| Where the symbols come from                                      |
//+------------------------------------------------------------------+
enum ENUM_SCAN_SOURCE
  {
   SCAN_MARKET_WATCH = 0, // Symbols shown in the Market Watch
   SCAN_CUSTOM_LIST  = 1  // Custom list (InpSymbols)
  };
//+------------------------------------------------------------------+
//| Order of the rows                                                |
//+------------------------------------------------------------------+
enum ENUM_SCAN_SORT
  {
   SORT_NONE      = 0, // As in the source list
   SORT_RSI_DESC  = 1, // Highest RSI first
   SORT_RSI_ASC   = 2, // Lowest RSI first
   SORT_EXTREME   = 3  // Most extreme first (largest distance from 50)
  };

//--- inputs
input group "Symbols"
input ENUM_SCAN_SOURCE InpSource         = SCAN_MARKET_WATCH; // Symbol source
input string           InpSymbols        = "EURUSD,GBPUSD,USDJPY,AUDUSD,XAUUSD"; // Custom list, comma separated
input int              InpMaxSymbols     = 20;               // Maximum number of symbols (1-50)

input group "RSI"
input ENUM_TIMEFRAMES  InpTimeframe      = PERIOD_H1;        // Timeframe of the RSI (PERIOD_CURRENT = chart timeframe)
input int              InpRSIPeriod      = 14;               // RSI period (2 or more)
input double           InpOverbought     = 70.0;             // Overbought level (above the oversold level, up to 100)
input double           InpOversold       = 30.0;             // Oversold level (above 0)
input bool             InpUseClosedBar   = true;             // Use the last closed bar (false = forming bar)

input group "Scanner"
input ENUM_SCAN_SORT   InpSort           = SORT_EXTREME;     // Order of the rows
input bool             InpOnlyExtremes   = false;            // Show only overbought and oversold symbols
input int              InpRefreshSeconds = 5;                // Refresh interval in seconds (1-3600)

input group "Alerts"
input bool             InpEnableAlerts   = false;            // Alert when a symbol becomes overbought or oversold
input bool             InpAlertPush      = false;            // Also send a push notification
input bool             InpAlertEmail     = false;            // Also send an e-mail

input group "Dashboard"
input bool             InpShowTitle      = true;             // Show the title row
input int              InpX              = 10;               // Distance from the left chart edge, pixels
input int              InpY              = 20;               // Distance from the top chart edge, pixels
input int              InpFontSize       = 9;                // Font size (7-14); the dashboard scales with it
input color            InpBackColor      = C'20,24,32';      // Panel background
input color            InpTextColor      = clrWhiteSmoke;    // Text color
input color            InpColorOB        = clrTomato;        // Overbought color
input color            InpColorOS        = clrLimeGreen;     // Oversold color
input color            InpColorNeutral   = clrGray;          // Neutral color

//--- status codes
const int STATUS_UNKNOWN = -1;
const int STATUS_NEUTRAL = 0;
const int STATUS_OB      = 1;
const int STATUS_OS      = 2;

//--- scanned symbols
string          g_sym[];       // symbol names
int             g_handle[];    // iRSI handles
double          g_rsi[];       // last RSI values (EMPTY_VALUE = not available)
int             g_status[];    // current status of every symbol
int             g_count = 0;   // number of symbols scanned
ENUM_TIMEFRAMES g_tf    = PERIOD_H1;

//--- dashboard geometry, pixels
int g_pad, g_rowH, g_titleH, g_barW, g_barH;
int g_colSym, g_colRSI, g_colBar, g_colStat;
int g_width, g_height;

string g_prefix = "";   // prefix of all chart objects created by this instance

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
//| Changes width and color of a bar                                 |
//+------------------------------------------------------------------+
void SetBar(const string name, const int width, const color clr)
  {
   ObjectSetInteger(0, name, OBJPROP_XSIZE, MathMax(1, width));
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
  }
//+------------------------------------------------------------------+
//| Object name of a row element                                     |
//+------------------------------------------------------------------+
string RowName(const int r, const string part)
  {
   return(g_prefix + "R" + IntegerToString(r) + "_" + part);
  }
//+------------------------------------------------------------------+
//| Color of a status                                                |
//+------------------------------------------------------------------+
color StatusColor(const int status)
  {
   if(status == STATUS_OB)
      return(InpColorOB);
   if(status == STATUS_OS)
      return(InpColorOS);
   return(InpColorNeutral);
  }
//+------------------------------------------------------------------+
//| Shows one dashboard row (visible = false hides it)               |
//+------------------------------------------------------------------+
void ShowRow(const int r, const bool visible, const int idx)
  {
   if(!visible)
     {
      SetText(RowName(r, "sym"), "", InpTextColor);
      SetText(RowName(r, "rsi"), "", InpTextColor);
      SetText(RowName(r, "st"), "", InpTextColor);
      SetBar(RowName(r, "trk"), g_barW, InpBackColor);
      SetBar(RowName(r, "bar"), 1, InpBackColor);
      return;
     }

   SetText(RowName(r, "sym"), g_sym[idx], InpTextColor);
   SetBar(RowName(r, "trk"), g_barW, C'48,54,66');

   if(g_rsi[idx] == EMPTY_VALUE)
     {
      SetText(RowName(r, "rsi"), "--", InpTextColor);
      SetBar(RowName(r, "bar"), 1, InpColorNeutral);
      SetText(RowName(r, "st"), "n/a", InpColorNeutral);
      return;
     }

   color clr = StatusColor(g_status[idx]);
   string st = "Neutral";
   if(g_status[idx] == STATUS_OB)
      st = "Overbought";
   if(g_status[idx] == STATUS_OS)
      st = "Oversold";

   SetText(RowName(r, "rsi"), DoubleToString(g_rsi[idx], 1), InpTextColor);
   SetBar(RowName(r, "bar"), (int)MathRound(g_rsi[idx] / 100.0 * g_barW), clr);
   SetText(RowName(r, "st"), st, clr);
  }
//+------------------------------------------------------------------+
//| Sort key of a symbol (smaller = higher in the list)              |
//+------------------------------------------------------------------+
double SortKey(const int idx)
  {
   if(g_rsi[idx] == EMPTY_VALUE)
      return(1.0e9);   // symbols without data go to the end
   switch(InpSort)
     {
      case SORT_RSI_DESC:
         return(-g_rsi[idx]);
      case SORT_RSI_ASC:
         return(g_rsi[idx]);
      case SORT_EXTREME:
         return(-MathAbs(g_rsi[idx] - 50.0));
      default:
         return((double)idx);
     }
  }
//+------------------------------------------------------------------+
//| Sends an alert about a symbol                                    |
//+------------------------------------------------------------------+
void SendScannerAlert(const int idx)
  {
   string msg = StringFormat("%s %s: RSI(%d) %.1f - %s",
                             g_sym[idx],
                             StringSubstr(EnumToString(g_tf), 7),
                             InpRSIPeriod,
                             g_rsi[idx],
                             (g_status[idx] == STATUS_OB) ? "overbought" : "oversold");
   Alert(msg);
   if(InpAlertPush)
      SendNotification(msg);
   if(InpAlertEmail)
      SendMail("RSI scanner " + g_sym[idx], msg);
  }
//+------------------------------------------------------------------+
//| Reads the RSI of all symbols, updates the status and the rows    |
//+------------------------------------------------------------------+
void Scan()
  {
   int    shift = InpUseClosedBar ? 1 : 0;
   double buf[1];

//--- 1) read the RSI and detect status changes
   for(int s = 0; s < g_count; s++)
     {
      g_rsi[s] = EMPTY_VALUE;
      if(CopyBuffer(g_handle[s], 0, shift, 1, buf) == 1 && buf[0] >= 0.0 && buf[0] <= 100.0)
         g_rsi[s] = buf[0];

      int status = STATUS_UNKNOWN;
      if(g_rsi[s] != EMPTY_VALUE)
        {
         status = STATUS_NEUTRAL;
         if(g_rsi[s] >= InpOverbought)
            status = STATUS_OB;
         else
            if(g_rsi[s] <= InpOversold)
               status = STATUS_OS;
        }

      //--- alert when a symbol becomes overbought or oversold (never for the very first reading)
      if(InpEnableAlerts && g_status[s] != STATUS_UNKNOWN && status != g_status[s] &&
         (status == STATUS_OB || status == STATUS_OS))
        {
         g_status[s] = status;
         SendScannerAlert(s);
        }
      if(status != STATUS_UNKNOWN)
         g_status[s] = status;
     }

//--- 2) filter and sort: insertion sort of the symbol indices by their key
   int order[];
   ArrayResize(order, g_count);
   int n = 0;
   for(int s = 0; s < g_count; s++)
     {
      if(InpOnlyExtremes && g_status[s] != STATUS_OB && g_status[s] != STATUS_OS)
         continue;
      int pos = n;
      while(pos > 0 && SortKey(order[pos - 1]) > SortKey(s))
        {
         order[pos] = order[pos - 1];
         pos--;
        }
      order[pos] = s;
      n++;
     }

//--- 3) show the rows
   for(int r = 0; r < g_count; r++)
      ShowRow(r, r < n, (r < n) ? order[r] : 0);

   ChartRedraw(0);
  }
//+------------------------------------------------------------------+
//| Creates all dashboard objects                                    |
//+------------------------------------------------------------------+
void BuildDashboard()
  {
//--- geometry scales with the font size (9 = base size)
   double k = (double)InpFontSize / 9.0;
   g_pad     = (int)MathRound(6.0 * k);
   g_rowH    = (int)MathRound(18.0 * k);
   g_barW    = (int)MathRound(80.0 * k);
   g_barH    = (int)MathRound(8.0 * k);
   g_colSym  = g_pad;
   g_colRSI  = g_pad + (int)MathRound(92.0 * k);
   g_colBar  = g_pad + (int)MathRound(132.0 * k);
   g_colStat = g_colBar + g_barW + (int)MathRound(8.0 * k);
   g_width   = g_colStat + (int)MathRound(78.0 * k) + g_pad;
   g_titleH  = InpShowTitle ? g_rowH : 0;
   g_height  = g_pad + g_titleH + g_rowH + g_count * g_rowH + g_pad;   // title + header + rows

   MakeRect(g_prefix + "bg", InpX, InpY, g_width, g_height, InpBackColor);

   int y = InpY + g_pad;
   if(InpShowTitle)
     {
      MakeLabel(g_prefix + "title", InpX + g_pad, y - 1,
                "RSI Scanner (" + StringSubstr(EnumToString(g_tf), 7) + ", " +
                IntegerToString(InpRSIPeriod) + ")", InpTextColor);
      y += g_rowH;
     }

//--- header row
   MakeLabel(g_prefix + "h_sym", InpX + g_colSym, y + 1, "Symbol", InpColorNeutral);
   MakeLabel(g_prefix + "h_rsi", InpX + g_colRSI, y + 1, "RSI", InpColorNeutral);
   MakeLabel(g_prefix + "h_st", InpX + g_colStat, y + 1, "Status", InpColorNeutral);
   y += g_rowH;

//--- rows: symbol, RSI value, gauge (track + fill), status
   for(int r = 0; r < g_count; r++)
     {
      int rowY = y + r * g_rowH;
      MakeLabel(RowName(r, "sym"), InpX + g_colSym, rowY + 1, "", InpTextColor);
      MakeLabel(RowName(r, "rsi"), InpX + g_colRSI, rowY + 1, "", InpTextColor);
      MakeRect(RowName(r, "trk"), InpX + g_colBar, rowY + (g_rowH - g_barH) / 2, g_barW, g_barH, InpBackColor);
      MakeRect(RowName(r, "bar"), InpX + g_colBar, rowY + (g_rowH - g_barH) / 2, 1, g_barH, InpBackColor);
      MakeLabel(RowName(r, "st"), InpX + g_colStat, rowY + 1, "", InpTextColor);
     }
  }
//+------------------------------------------------------------------+
//| Collects the symbols and creates one iRSI handle for each        |
//+------------------------------------------------------------------+
bool CollectSymbols()
  {
   string names[];
   int total = 0;

   if(InpSource == SCAN_MARKET_WATCH)
     {
      total = SymbolsTotal(true);
      ArrayResize(names, total);
      for(int i = 0; i < total; i++)
         names[i] = SymbolName(i, true);
     }
   else
     {
      total = StringSplit(InpSymbols, ',', names);
      for(int i = 0; i < total; i++)
        {
         StringTrimLeft(names[i]);
         StringTrimRight(names[i]);
        }
     }

   ArrayResize(g_sym, 0);
   ArrayResize(g_handle, 0);
   g_count = 0;

   for(int i = 0; i < total && g_count < InpMaxSymbols; i++)
     {
      if(StringLen(names[i]) == 0)
         continue;
      if(InpSource == SCAN_CUSTOM_LIST && !SymbolSelect(names[i], true))
        {
         Print("Symbol not found and skipped: ", names[i]);
         continue;
        }
      int handle = iRSI(names[i], g_tf, InpRSIPeriod, PRICE_CLOSE);
      if(handle == INVALID_HANDLE)
        {
         Print("Cannot create the RSI handle for ", names[i], ", error ", GetLastError());
         continue;
        }
      ArrayResize(g_sym, g_count + 1);
      ArrayResize(g_handle, g_count + 1);
      g_sym[g_count]    = names[i];
      g_handle[g_count] = handle;
      g_count++;
     }

   ArrayResize(g_rsi, g_count);
   ArrayResize(g_status, g_count);
   ArrayInitialize(g_rsi, EMPTY_VALUE);
   ArrayInitialize(g_status, STATUS_UNKNOWN);
   return(g_count > 0);
  }
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- validate inputs
   if(InpMaxSymbols < 1 || InpMaxSymbols > 50 || InpRSIPeriod < 2 ||
      InpRefreshSeconds < 1 || InpRefreshSeconds > 3600 || InpFontSize < 7 || InpFontSize > 14)
     {
      Print("Check InpMaxSymbols (1-50), InpRSIPeriod (2+), InpRefreshSeconds (1-3600) and InpFontSize (7-14).");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpOversold <= 0.0 || InpOverbought > 100.0 || InpOversold >= InpOverbought)
     {
      Print("Levels must satisfy: 0 < InpOversold < InpOverbought <= 100.");
      return(INIT_PARAMETERS_INCORRECT);
     }

   g_tf = (InpTimeframe == PERIOD_CURRENT) ? (ENUM_TIMEFRAMES)_Period : InpTimeframe;

   if(!CollectSymbols())
     {
      Print("No symbols to scan. Check the Market Watch or InpSymbols.");
      return(INIT_FAILED);
     }

   g_prefix = "RSISC_" + IntegerToString((long)GetMicrosecondCount()) + "_";
   IndicatorSetString(INDICATOR_SHORTNAME, "RSI Scanner (" + IntegerToString(InpRSIPeriod) + ")");

   BuildDashboard();
   EventSetTimer(InpRefreshSeconds);
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();

//--- release the indicator handles
   for(int s = 0; s < ArraySize(g_handle); s++)
      if(g_handle[s] != INVALID_HANDLE)
         IndicatorRelease(g_handle[s]);

//--- remove every object created by this instance
   ObjectsDeleteAll(0, g_prefix);
   ChartRedraw(0);
  }
//+------------------------------------------------------------------+
//| Timer: refreshes the scan at the selected interval               |
//+------------------------------------------------------------------+
void OnTimer()
  {
   Scan();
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
//--- the scanner has no price history to calculate: it refreshes on the first call
//--- and when a new bar of the chart appears; the timer does the regular updates
   if(prev_calculated == 0 || rates_total > prev_calculated)
      Scan();

   return(rates_total);
  }
//+------------------------------------------------------------------+

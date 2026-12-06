//+------------------------------------------------------------------+
//|                                                 JONY ISLAM.mq5    |
//|                              JONY ISLAM - EMA Cluster Signal Suite|
//|                              https://www.mql5.com                 |
//+------------------------------------------------------------------+
#property copyright   "JONY ISLAM"
#property link        "https://www.mql5.com/en/users/mk10my/"
#property version     "1.10"

#property description "JONY ISLAM -  Cloud Pro plots an EMA cluster"
#property description "cloud (fast / mid / slow / trend) on the chart and marks"
#property description "BUY/SELL signals together with Entry, Stop Loss and"
#property description "TP1 / TP2 / TP3 levels. A multi-timeframe trend panel"
#property description "(M1 to W1) is displayed in the top-right corner."
#property description "Recommended products by JONY ISLAM:"
#property description "  - Algonix Ultra Scalper EA"
#property description "  - Swing Breakout PRO"

//+------------------------------------------------------------------+
//| INDICATOR PROPERTIES - CHART WINDOW                              |
//+------------------------------------------------------------------+
#property indicator_chart_window
#property indicator_buffers 6
#property indicator_plots   6

//--- Plot 1 : Fast EMA (part of the cluster)
#property indicator_label1  "EMA Fast"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrAqua
#property indicator_width1  1

//--- Plot 2 : Mid EMA (part of the cluster)
#property indicator_label2  "EMA Mid"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrDodgerBlue
#property indicator_width2  1

//--- Plot 3 : Slow EMA (part of the cluster)
#property indicator_label3  "EMA Slow"
#property indicator_type3   DRAW_LINE
#property indicator_color3  clrOrange
#property indicator_width3  2

//--- Plot 4 : Trend EMA (bias filter)
#property indicator_label4  "EMA Trend"
#property indicator_type4   DRAW_LINE
#property indicator_color4  clrTomato
#property indicator_width4  2

//--- Plot 5 : BUY arrow
#property indicator_label5  "Buy"
#property indicator_type5   DRAW_ARROW
#property indicator_color5  clrLime
#property indicator_width5  2

//--- Plot 6 : SELL arrow
#property indicator_label6  "Sell"
#property indicator_type6   DRAW_ARROW
#property indicator_color6  clrRed
#property indicator_width6  2

//+------------------------------------------------------------------+
//| INPUT PARAMETERS                                                 |
//+------------------------------------------------------------------+
input group           "=== EMA Cluster Settings ==="
input int    EMA_Fast        = 5;      // Cluster EMA 1 (fast)
input int    EMA_Mid         = 10;     // Cluster EMA 2 (mid)
input int    EMA_Slow        = 21;     // Cluster EMA 3 (slow)
input int    EMA_Trend       = 55;     // Trend EMA (bias filter)

input group           "=== Risk / Signal Filters ==="
input int    ATR_Period      = 14;     // ATR period
input double SL_ATR_Mult     = 1.5;    // Stop Loss = ATR x this multiplier
input double TP1_RR          = 1.0;    // Take Profit 1 (R multiple)
input double TP2_RR          = 2.0;    // Take Profit 2 (R multiple)
input double TP3_RR          = 3.0;    // Take Profit 3 (R multiple)
input double MaxExtensionATR = 3.0;    // Skip signal if price is too extended

input group           "=== Display Options ==="
input bool   ShowLevels      = true;   // Show Entry / SL / TP price lines
input bool   ShowPanel       = true;   // Show multi-timeframe trend panel
input bool   AlertsOn        = true;   // Fire alert on a new signal

input group           "=== Products by JONY ISLAM ==="
input string Product_1_Name  = "Algonix Ultra Scalper EA";  // Product 1 name
input string Product_1_URL   = "https://www.mql5.com/en/market/product/169204"; // Product 1 URL
input string Product_2_Name  = "Swing Breakout PRO";        // Product 2 name
input string Product_2_URL   = "https://www.mql5.com/en/market/product/194637"; // Product 2 URL
input bool   ShowProducts    = true;   // Show product links in the panel

//+------------------------------------------------------------------+
//| GLOBAL VARIABLES                                                 |
//+------------------------------------------------------------------+
//--- Indicator buffers
double bFast[];   // fast EMA
double bMid[];    // mid EMA
double bSlow[];   // slow EMA
double bTrend[];  // trend EMA
double bBuy[];    // BUY arrow buffer
double bSell[];   // SELL arrow buffer

//--- ATR buffer
double atrArr[];

//--- Indicator handles (main timeframe)
int hF, hM, hS, hT, hATR;

//--- Multi-timeframe handles
ENUM_TIMEFRAMES tfs[8] = { PERIOD_M1, PERIOD_M5, PERIOD_M15, PERIOD_M30,
                           PERIOD_H1, PERIOD_H4, PERIOD_D1,  PERIOD_W1
                         };
string tfNames[8]      = { "1Min", "5Min", "15Min", "30Min",
                           "1Hour", "4Hour", "1Day", "1Week"
                         };
int hTfFast[8], hTfSlow[8];

//--- Bookkeeping
datetime lastAlert = 0;
string   P = "JONY_";   // object prefix (JONY ISLAM indicator)

//+------------------------------------------------------------------+
//| OnInit - initialise buffers, plots and indicator handles         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- Bind indicator buffers (0..5)
   SetIndexBuffer(0, bFast,  INDICATOR_DATA);
   SetIndexBuffer(1, bMid,   INDICATOR_DATA);
   SetIndexBuffer(2, bSlow,  INDICATOR_DATA);
   SetIndexBuffer(3, bTrend, INDICATOR_DATA);
   SetIndexBuffer(4, bBuy,   INDICATOR_DATA);
   SetIndexBuffer(5, bSell,  INDICATOR_DATA);

//--- Arrow codes for the signal plots
   PlotIndexSetInteger(4, PLOT_ARROW, 233);   // up arrow
   PlotIndexSetInteger(5, PLOT_ARROW, 234);   // down arrow

//--- EMPTY_VALUE used for bars that have no arrow
   PlotIndexSetDouble(4, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(5, PLOT_EMPTY_VALUE, EMPTY_VALUE);

//--- Keep buffers in non-series order (bar 0 = oldest)
   ArraySetAsSeries(bFast,  false);
   ArraySetAsSeries(bMid,   false);
   ArraySetAsSeries(bSlow,  false);
   ArraySetAsSeries(bTrend, false);
   ArraySetAsSeries(bBuy,   false);
   ArraySetAsSeries(bSell,  false);
   ArraySetAsSeries(atrArr, false);

//--- Create indicator handles for the main timeframe
   hF   = iMA(_Symbol, _Period, EMA_Fast,  0, MODE_EMA, PRICE_CLOSE);
   hM   = iMA(_Symbol, _Period, EMA_Mid,   0, MODE_EMA, PRICE_CLOSE);
   hS   = iMA(_Symbol, _Period, EMA_Slow,  0, MODE_EMA, PRICE_CLOSE);
   hT   = iMA(_Symbol, _Period, EMA_Trend, 0, MODE_EMA, PRICE_CLOSE);
   hATR = iATR(_Symbol, _Period, ATR_Period);

   if(hF == INVALID_HANDLE || hM == INVALID_HANDLE || hS == INVALID_HANDLE ||
      hT == INVALID_HANDLE || hATR == INVALID_HANDLE)
     {
      Print("JONY ISLAM: failed to create a main-timeframe handle");
      return INIT_FAILED;
     }

//--- Create MTF handles for the trend panel
   for(int i = 0; i < 8; i++)
     {
      hTfFast[i] = iMA(_Symbol, tfs[i], EMA_Mid,   0, MODE_EMA, PRICE_CLOSE);
      hTfSlow[i] = iMA(_Symbol, tfs[i], EMA_Trend, 0, MODE_EMA, PRICE_CLOSE);

      if(hTfFast[i] == INVALID_HANDLE || hTfSlow[i] == INVALID_HANDLE)
        {
         Print("JONY ISLAM: failed MTF handle for ", tfNames[i]);
         return INIT_FAILED;
        }
     }

//--- Short name shown in the data window
   IndicatorSetString(INDICATOR_SHORTNAME, "JONY ISLAM - Clustering Cloud Pro");

   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
//| OnDeinit - release handles and delete all drawing objects        |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//--- Release main-timeframe handles
   IndicatorRelease(hF);
   IndicatorRelease(hM);
   IndicatorRelease(hS);
   IndicatorRelease(hT);
   IndicatorRelease(hATR);

//--- Release MTF handles
   for(int i = 0; i < 8; i++)
     {
      IndicatorRelease(hTfFast[i]);
      IndicatorRelease(hTfSlow[i]);
     }

//--- Remove all chart objects created by this indicator
   ObjectsDeleteAll(0, P);
  }

//+------------------------------------------------------------------+
//| Lbl - create or update a text label in the top-right corner      |
//+------------------------------------------------------------------+
void Lbl(string name, string text, int x, int y, color c, int size = 8)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER,     CORNER_RIGHT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR,     ANCHOR_RIGHT_UPPER);
      ObjectSetString(0, name, OBJPROP_FONT,       "Arial");
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
     }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetString(0, name, OBJPROP_TEXT,      text);
   ObjectSetInteger(0, name, OBJPROP_COLOR,     c);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE,  size);
  }

//+------------------------------------------------------------------+
//| Level - draw (or update) a horizontal Entry / SL / TP line       |
//+------------------------------------------------------------------+
void Level(string tag, double price, datetime t1, datetime t2,
           color c, string text)
  {
   string ln = P + "L_" + tag;   // line object name
   string tx = P + "T_" + tag;   // text object name

//--- Trend line
   if(ObjectFind(0, ln) < 0)
     {
      ObjectCreate(0, ln, OBJ_TREND, 0, t1, price, t2, price);
      ObjectSetInteger(0, ln, OBJPROP_RAY_RIGHT,  false);
      ObjectSetInteger(0, ln, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, ln, OBJPROP_STYLE,      STYLE_DASH);
     }
   ObjectSetInteger(0, ln, OBJPROP_COLOR, c);
   ObjectMove(0, ln, 0, t1, price);
   ObjectMove(0, ln, 1, t2, price);

//--- Price text on the right end of the line
   if(ObjectFind(0, tx) < 0)
     {
      ObjectCreate(0, tx, OBJ_TEXT, 0, t2, price);
      ObjectSetString(0, tx, OBJPROP_FONT,       "Arial");
      ObjectSetInteger(0, tx, OBJPROP_FONTSIZE,   8);
      ObjectSetInteger(0, tx, OBJPROP_ANCHOR,     ANCHOR_LEFT);
      ObjectSetInteger(0, tx, OBJPROP_SELECTABLE, false);
     }
   ObjectMove(0, tx, 0, t2, price);
   ObjectSetString(0, tx, OBJPROP_TEXT,  text + " : " + DoubleToString(price, _Digits));
   ObjectSetInteger(0, tx, OBJPROP_COLOR, c);
  }

//+------------------------------------------------------------------+
//| DrawPanel - render the multi-timeframe trend + product panel     |
//+------------------------------------------------------------------+
void DrawPanel(int dir)
  {
   int x = 10;
   int y = 20;

//--- Panel title
   Lbl(P + "P_title", "JONY ISLAM - Clustering Cloud Pro", x, y, clrWhite, 9);

//--- Current direction of the main-timeframe signal
   string d  = (dir == 1) ? "Bullish" : (dir == -1 ? "Bearish" : "Neutral");
   color  dc = (dir == 1) ? clrLime   : (dir == -1 ? clrRed    : clrGray);
   Lbl(P + "P_dir", "Direction: " + d, x, y + 16, dc, 8);

//--- Symbol and current Bid
   Lbl(P + "P_sym", _Symbol + "  " +
       DoubleToString(SymbolInfoDouble(_Symbol, SYMBOL_BID), _Digits),
       x, y + 30, clrSilver, 8);

//--- Header for the MTF block
   Lbl(P + "P_hdr", "Auto Timeframe Market Direction",
       x, y + 46, clrAqua, 8);

//--- One row per timeframe
   for(int i = 0; i < 8; i++)
     {
      double f[1], s[1];
      string txt = "n/a";
      color  c   = clrGray;

      if(CopyBuffer(hTfFast[i], 0, 0, 1, f) == 1 &&
         CopyBuffer(hTfSlow[i], 0, 0, 1, s) == 1)
        {
         if(f[0] > s[0])
           {
            txt = "Bullish";
            c = clrLime;
           }
         else
           {
            txt = "Bearish";
            c = clrRed;
           }
        }

      int yy = y + 62 + i * 14;
      Lbl(P + "P_n" + (string)i, tfNames[i], x + 70, yy, clrSilver, 8);
      Lbl(P + "P_v" + (string)i, txt,        x,      yy, c,         8);
     }

//--- Product links block (Algonix Ultra Scalper EA & Swing Breakout PRO)
   if(ShowProducts)
     {
      int py = y + 62 + 8 * 14 + 12;
      Lbl(P + "P_prod_hdr", "Recommended Products by JONY ISLAM",
          x, py, clrGold, 8);

      Lbl(P + "P_prod1", Product_1_Name + "  ->  " + Product_1_URL,
          x, py + 14, clrDeepSkyBlue, 7);

      Lbl(P + "P_prod2", Product_2_Name + "  ->  " + Product_2_URL,
          x, py + 28, clrDeepSkyBlue, 7);
     }
  }

//+------------------------------------------------------------------+
//| OnCalculate - main calculation loop                              |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double   &open[],
                const double   &high[],
                const double   &low[],
                const double   &close[],
                const long     &tick_volume[],
                const long     &volume[],
                const int      &spread[])
  {
//--- Minimum number of bars required before the indicator can run
   int minBars = EMA_Trend + 5;
   if(rates_total < minBars)
      return 0;

//--- Use non-series indexing (bar 0 = oldest, last bar = newest)
   ArraySetAsSeries(time,  false);
   ArraySetAsSeries(high,  false);
   ArraySetAsSeries(low,   false);
   ArraySetAsSeries(close, false);

//--- Copy EMA values into the plotting buffers
   if(CopyBuffer(hF, 0, 0, rates_total, bFast)  <= 0)
      return 0;
   if(CopyBuffer(hM, 0, 0, rates_total, bMid)   <= 0)
      return 0;
   if(CopyBuffer(hS, 0, 0, rates_total, bSlow)  <= 0)
      return 0;
   if(CopyBuffer(hT, 0, 0, rates_total, bTrend) <= 0)
      return 0;

//--- Copy ATR values into a helper array
   ArrayResize(atrArr, rates_total);
   if(CopyBuffer(hATR, 0, 0, rates_total, atrArr) <= 0)
      return 0;

//--- Decide which bar to start from
   int start = (prev_calculated > minBars) ? prev_calculated - 1 : minBars;

   int lastSig = -1;   // index of the most recent signal bar
   int lastDir =  0;   // +1 buy, -1 sell, 0 none

//--- Signal detection loop
   for(int i = start; i < rates_total; i++)
     {
      bBuy[i]  = EMPTY_VALUE;
      bSell[i] = EMPTY_VALUE;

      //--- Skip the currently forming bar (only completed bars allowed)
      if(i >= rates_total - 1)
         continue;

      //--- EMA alignment checks (current bar i and previous bar i-1)
      bool bull1 = (bFast[i]   > bMid[i]   && bMid[i]   > bSlow[i]   && bSlow[i]   > bTrend[i]);
      bool bull0 = (bFast[i-1] > bMid[i-1] && bMid[i-1] > bSlow[i-1] && bSlow[i-1] > bTrend[i-1]);
      bool bear1 = (bFast[i]   < bMid[i]   && bMid[i]   < bSlow[i]   && bSlow[i]   < bTrend[i]);
      bool bear0 = (bFast[i-1] < bMid[i-1] && bMid[i-1] < bSlow[i-1] && bSlow[i-1] < bTrend[i-1]);

      double atr = atrArr[i];
      if(atr <= 0)
         continue;

      //--- BUY : bull cluster + close above mid + fresh cross + not over-extended
      bool buy = bull1
                 && close[i] > bMid[i]
                 && (!bull0 || (close[i-1] <= bMid[i-1]))
                 && (close[i] - bSlow[i]) <= atr * MaxExtensionATR;

      //--- SELL : bear cluster + close below mid + fresh cross + not over-extended
      bool sell = bear1
                  && close[i] < bMid[i]
                  && (!bear0 || (close[i-1] >= bMid[i-1]))
                  && (bSlow[i] - close[i]) <= atr * MaxExtensionATR;

      if(buy)
         bBuy[i]  = low[i]  - atr * 0.4;
      if(sell)
         bSell[i] = high[i] + atr * 0.4;
     }

//--- Locate the most recent signal (scan backwards over history)
   for(int i = rates_total - 2; i >= minBars; i--)
     {
      if(bBuy[i]  != EMPTY_VALUE)
        {
         lastSig = i;
         lastDir =  1;
         break;
        }
      if(bSell[i] != EMPTY_VALUE)
        {
         lastSig = i;
         lastDir = -1;
         break;
        }
     }

//--- Draw Entry / SL / TP1 / TP2 / TP3 levels for the latest signal
   if(ShowLevels && lastSig > 0)
     {
      double entry = close[lastSig];
      double risk  = atrArr[lastSig] * SL_ATR_Mult;

      double sl  = (lastDir == 1) ? entry - risk : entry + risk;
      double t1p = (lastDir == 1) ? entry + risk * TP1_RR : entry - risk * TP1_RR;
      double t2p = (lastDir == 1) ? entry + risk * TP2_RR : entry - risk * TP2_RR;
      double t3p = (lastDir == 1) ? entry + risk * TP3_RR : entry - risk * TP3_RR;

      datetime ta = time[lastSig];
      datetime tb = time[rates_total - 1] + PeriodSeconds() * 12;

      Level("sl",    sl,    ta, tb, clrRed,         "Stop Loss");
      Level("entry", entry, ta, tb, clrOrange,      "Entry");
      Level("tp1",   t1p,   ta, tb, clrSpringGreen, "TP 1");
      Level("tp2",   t2p,   ta, tb, clrSpringGreen, "TP 2");
      Level("tp3",   t3p,   ta, tb, clrSpringGreen, "TP 3");
     }

//--- Draw the MTF panel (also shows product links if enabled)
   if(ShowPanel)
      DrawPanel(lastDir);

//--- Fire an alert only once for each newly completed signal bar
   if(AlertsOn
      && lastSig == rates_total - 2
      && time[lastSig] != lastAlert
      && prev_calculated > 0)
     {
      lastAlert = time[lastSig];
      Alert("JONY ISLAM - Clustering Cloud: ",
            (lastDir == 1 ? "BUY" : "SELL"),
            " signal on ", _Symbol, " ",
            EnumToString(_Period));
     }

   return rates_total;
  }
//+------------------------------------------------------------------+
//+------------------------------------------------------------------+

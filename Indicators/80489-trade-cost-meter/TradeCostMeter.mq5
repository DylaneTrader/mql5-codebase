//+------------------------------------------------------------------+
//|                                               TradeCostMeter.mq5 |
//|  How much of your risk the trading costs eat on each timeframe:  |
//|  spread, commission and swap of the current symbol, in money and |
//|  as a share of R for a stop of N x ATR.                          |
//+------------------------------------------------------------------+
#property copyright   "Andrii Lysenko"
#property link        "https://www.mql5.com/en/users/lap1108"
#property version     "1.00"
#property description "Shows the real cost of a trade on the current symbol: spread (now, average and maximum"
#property description "over the last ticks), commission, swap per night, the cost of a round trip for 1 lot,"
#property description "and which share of the risk (R) the costs take for a stop of N x ATR on M1...D1."
#property description "Read only: the indicator does not trade."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//--- input parameters
input double InpCommission = 0.0;     // Commission per 1 lot per side, account currency
input double InpStopATR    = 1.5;     // Stop distance for the R estimate, x ATR
input int    InpATRPeriod  = 14;      // ATR period
input int    InpTicks      = 5000;    // Ticks for the average and maximum spread
input double InpWarnPct    = 10.0;    // Red if costs take more than this % of R
input double InpGoodPct    = 3.0;     // Green if costs take less than this % of R
input ENUM_BASE_CORNER InpCorner = CORNER_LEFT_UPPER; // Panel corner

#define PFX   "TCM_"
#define NTF   7

ENUM_TIMEFRAMES g_tf[NTF] = {PERIOD_M1, PERIOD_M5, PERIOD_M15, PERIOD_M30, PERIOD_H1, PERIOD_H4, PERIOD_D1};
string          g_tfName[NTF] = {"M1", "M5", "M15", "M30", "H1", "H4", "D1"};
int             g_atr[NTF];

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpCommission < 0.0 || InpStopATR <= 0.0 || InpATRPeriod < 1 || InpTicks < 10 || InpGoodPct < 0.0 || InpWarnPct < InpGoodPct)
      return(INIT_PARAMETERS_INCORRECT);
   for(int i = 0; i < NTF; i++)
     {
      g_atr[i] = iATR(_Symbol, g_tf[i], InpATRPeriod);
      if(g_atr[i] == INVALID_HANDLE)
         return(INIT_FAILED);
     }
   IndicatorSetString(INDICATOR_SHORTNAME, "Trade Cost Meter");
   EventSetTimer(5);
   Draw();
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   for(int i = 0; i < NTF; i++)
      if(g_atr[i] != INVALID_HANDLE)
         IndicatorRelease(g_atr[i]);
   ObjectsDeleteAll(0, PFX);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Money for a price move of 'dist' with 1.0 lot                    |
//+------------------------------------------------------------------+
double MoneyPerLot(const double dist)
  {
   double tv = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE_LOSS);
   double ts = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   if(tv <= 0.0)
      tv = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   if(tv <= 0.0 || ts <= 0.0)
      return(0.0);
   return(dist / ts * tv);
  }

//+------------------------------------------------------------------+
//| Swap for one night with 1.0 lot, in account currency.            |
//| Returns false when the swap mode cannot be converted to money.   |
//+------------------------------------------------------------------+
bool SwapMoney(const bool buy, double &money)
  {
   double v = SymbolInfoDouble(_Symbol, buy ? SYMBOL_SWAP_LONG : SYMBOL_SWAP_SHORT);
   ENUM_SYMBOL_SWAP_MODE mode = (ENUM_SYMBOL_SWAP_MODE)SymbolInfoInteger(_Symbol, SYMBOL_SWAP_MODE);
   switch(mode)
     {
      case SYMBOL_SWAP_MODE_DISABLED:
         money = 0.0;
         return(true);
      case SYMBOL_SWAP_MODE_POINTS:
         money = MoneyPerLot(MathAbs(v) * _Point) * (v < 0.0 ? -1.0 : 1.0);
         return(true);
      case SYMBOL_SWAP_MODE_CURRENCY_DEPOSIT:
         money = v;
         return(true);
      case SYMBOL_SWAP_MODE_CURRENCY_SYMBOL:
      case SYMBOL_SWAP_MODE_CURRENCY_MARGIN:
         //--- same currency as the account in most cases; otherwise shown as is
         money = v;
         return(SymbolInfoString(_Symbol, mode == SYMBOL_SWAP_MODE_CURRENCY_SYMBOL ? SYMBOL_CURRENCY_BASE : SYMBOL_CURRENCY_MARGIN)
                == AccountInfoString(ACCOUNT_CURRENCY));
      default:
         //--- interest modes: annual percent of the price, one day
        {
         double price = SymbolInfoDouble(_Symbol, SYMBOL_BID);
         money = MoneyPerLot(price * MathAbs(v) / 100.0 / 360.0) * (v < 0.0 ? -1.0 : 1.0);
         return(true);
        }
     }
  }

//+------------------------------------------------------------------+
//| Spread statistics over the last ticks (price units)              |
//+------------------------------------------------------------------+
bool SpreadStats(double &now, double &avg, double &mx, int &n)
  {
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID), ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   now = (bid > 0.0 && ask > 0.0) ? ask - bid : 0.0;
   MqlTick ticks[];
   n = CopyTicks(_Symbol, ticks, COPY_TICKS_INFO, 0, InpTicks);
   if(n <= 0)
     {
      avg = now;
      mx  = now;
      n   = 0;
      return(now > 0.0);
     }
   double sum = 0.0;
   int    k   = 0;
   mx = 0.0;
   for(int i = 0; i < n; i++)
     {
      if(ticks[i].bid <= 0.0 || ticks[i].ask <= 0.0)
         continue;
      double s = ticks[i].ask - ticks[i].bid;
      sum += s;
      mx = MathMax(mx, s);
      k++;
     }
   avg = (k > 0) ? sum / k : now;
   n   = k;
   return(true);
  }

//+------------------------------------------------------------------+
//| Panel helpers                                                    |
//+------------------------------------------------------------------+
void Label(const int row, const int col, const string text, const color clr)
  {
   string name = PFX + IntegerToString(row) + "_" + IntegerToString(col);
   bool   right = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER);
   bool   lower = (InpCorner == CORNER_LEFT_LOWER || InpCorner == CORNER_RIGHT_LOWER);
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, InpCorner);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, right ? (lower ? ANCHOR_RIGHT_LOWER : ANCHOR_RIGHT_UPPER)
                                                       : (lower ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER));
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 9);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   int x = 12 + col;
   int y = 22 + row * 16;
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, right ? 16 : x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, lower ? 24 + (16 - row) * 16 : y);
//--- an empty label shows the word "Label" in MetaTrader 5
   ObjectSetString(0, name, OBJPROP_TEXT, text == "" ? " " : text);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
  }

//+------------------------------------------------------------------+
void Background(const int rows)
  {
   string name = PFX + "Bg";
   bool   right = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER);
   bool   lower = (InpCorner == CORNER_LEFT_LOWER || InpCorner == CORNER_RIGHT_LOWER);
   int    w = 400, h = 12 + rows * 16;
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, InpCorner);
      ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
//--- a rectangle label is anchored by its top-left point in every corner
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, right ? 4 + w : 4);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, lower ? 18 + h : 18);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, (color)ChartGetInteger(0, CHART_COLOR_BACKGROUND));
   ObjectSetInteger(0, name, OBJPROP_COLOR, clrGray);
  }

//+------------------------------------------------------------------+
//| Build the panel                                                  |
//+------------------------------------------------------------------+
void Draw()
  {
   color  fg  = (color)ChartGetInteger(0, CHART_COLOR_FOREGROUND);
   string ccy = AccountInfoString(ACCOUNT_CURRENCY);
   int    dg  = _Digits;
   double now, avg, mx;
   int    n;
   SpreadStats(now, avg, mx, n);
   double spreadMoney = MoneyPerLot(avg);
   double comm  = 2.0 * InpCommission;
   double trip  = spreadMoney + comm;
   double swB = 0.0, swS = 0.0;
   bool   okB = SwapMoney(true, swB), okS = SwapMoney(false, swS);
   string days[] = {"Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"};
   int    d3 = (int)SymbolInfoInteger(_Symbol, SYMBOL_SWAP_ROLLOVER3DAYS);

   Background(17);
   Label(0, 0, "TRADE COST METER   " + _Symbol, clrDimGray);
   Label(1, 0, StringFormat("Spread now %s  avg %s  max %s", DoubleToString(now, dg), DoubleToString(avg, dg),
                            DoubleToString(mx, dg)), fg);
   Label(2, 0, StringFormat("(last %d ticks)", n), clrGray);
   Label(3, 0, StringFormat("Commission %.2f %s per lot per side", InpCommission, ccy), fg);
   Label(4, 0, StringFormat("Round trip, 1 lot: %.2f %s", trip, ccy), fg);
   Label(5, 0, StringFormat("  spread %.2f + commission %.2f", spreadMoney, comm), clrGray);
   Label(6, 0, StringFormat("Swap per night, 1 lot: buy %s / sell %s", okB ? DoubleToString(swB, 2) : "n/a",
                            okS ? DoubleToString(swS, 2) : "n/a"), fg);
   Label(7, 0, StringFormat("  triple swap on %s", (d3 >= 0 && d3 <= 6) ? days[d3] : "?"), clrGray);
   Label(8, 0, StringFormat("Costs vs risk, stop = %.1f x ATR(%d):", InpStopATR, InpATRPeriod), fg);
   Label(9, 0, "TF      ATR        Stop, 1 lot     Cost", clrGray);
   for(int i = 0; i < NTF; i++)
     {
      double a[1];
      string row;
      color  clr = fg;
      if(CopyBuffer(g_atr[i], 0, 1, 1, a) == 1 && a[0] > 0.0)
        {
         double risk = MoneyPerLot(InpStopATR * a[0]);
         double pct  = (risk > 0.0) ? 100.0 * trip / risk : 0.0;
         row = StringFormat("%-6s  %-9s  %10.2f   %6.1f%% R", g_tfName[i], DoubleToString(a[0], dg), risk, pct);
         clr = (pct > InpWarnPct) ? clrRed : (pct < InpGoodPct ? clrSeaGreen : clrDarkOrange);
        }
      else
         row = StringFormat("%-6s  loading...", g_tfName[i]);
      Label(10 + i, 0, row, clr);
     }
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const int begin, const double &price[])
  {
   if(prev_calculated == 0)
      Draw();
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Timer: refresh the numbers (also when there are no ticks)        |
//+------------------------------------------------------------------+
void OnTimer()
  {
   Draw();
  }
//+------------------------------------------------------------------+

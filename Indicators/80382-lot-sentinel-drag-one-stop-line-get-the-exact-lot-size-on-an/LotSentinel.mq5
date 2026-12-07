//+------------------------------------------------------------------+
//| Lot Sentinel                                                     |
//| Shows the lot size for the stop loss you drag on the chart.      |
//| 1. Attach to any chart: a stop line appears below the price.     |
//| 2. Drag it: below the price = BUY, above the price = SELL.       |
//| 3. Read lot, real risk and take profit on the panel.             |
//| Works on forex, gold, indices, stocks (tick size / tick value).  |
//| The indicator never opens or modifies trades.                    |
//+------------------------------------------------------------------+
#property copyright "yuyanakamura"
#property link      "https://www.mql5.com/en/users/yuyanakamura"
#property version   "1.00"
#property indicator_chart_window
#property indicator_plots 0

enum ENUM_RISK_MODE
  {
   RISK_PERCENT_BALANCE = 0, // % of balance
   RISK_PERCENT_EQUITY  = 1, // % of equity
   RISK_FIXED_MONEY     = 2  // Fixed amount (account currency)
  };

input ENUM_RISK_MODE   InpRiskMode        = RISK_PERCENT_BALANCE; // Risk mode
input double           InpRiskPercent     = 1.0;                  // Risk % (percent modes)
input double           InpRiskMoney       = 100.0;                // Risk amount (fixed mode)
input int              InpDefaultSLPoints = 300;                  // Initial stop distance (points)
input double           InpRewardRatio     = 2.0;                  // Take profit = stop x ratio (0 = off)
input ENUM_BASE_CORNER InpCorner          = CORNER_LEFT_UPPER;    // Panel corner
input int              InpFontSize        = 10;                   // Font size
input color            InpAccentColor     = C'0,229,255';         // Accent color
input color            InpBuyColor        = C'0,255,163';         // BUY / take profit color
input color            InpSellColor       = C'255,46,136';        // SELL color
input color            InpSLColor         = C'255,59,92';         // Stop line color

#define SL_LINE   "RLC_SL"
#define TP_LINE   "RLC_TP"
#define P         "RLC_P_"          // prefix of every panel object
#define C_PANEL   C'9,13,26'
#define C_CARD    C'16,23,42'
#define C_DIM     C'98,118,150'
#define C_TEXT    C'230,240,255'
#define C_WARN    C'255,184,0'

//+------------------------------------------------------------------+
//| Indicator initialization                                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   EnsureLine();
   EventSetTimer(1);
   Update();
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Indicator deinitialization                                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   //--- keep the stop line when only the timeframe or symbol changes.
   if(reason != REASON_CHARTCHANGE)
      ObjectDelete(0, SL_LINE);
   ObjectDelete(0, TP_LINE);
   ObjectsDeleteAll(0, P);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Recalculate on every tick                                        |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const int begin, const double &price[])
  {
   Update();
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Refresh once a second (also when no ticks arrive)                |
//+------------------------------------------------------------------+
void OnTimer()
  {
   Update();
  }

//+------------------------------------------------------------------+
//| Recalculate when the stop line is dragged or the chart changes   |
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(((id == CHARTEVENT_OBJECT_DRAG || id == CHARTEVENT_OBJECT_CHANGE) && sparam == SL_LINE)
      || id == CHARTEVENT_CHART_CHANGE)
      Update();
  }

//+------------------------------------------------------------------+
//| Create the stop line once; keep it if it already exists          |
//+------------------------------------------------------------------+
void EnsureLine()
  {
   if(ObjectFind(0, SL_LINE) >= 0)
      return;
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   ObjectCreate(0, SL_LINE, OBJ_HLINE, 0, 0, bid - InpDefaultSLPoints * _Point);
   ObjectSetInteger(0, SL_LINE, OBJPROP_COLOR, InpSLColor);
   ObjectSetInteger(0, SL_LINE, OBJPROP_WIDTH, 2);
   ObjectSetInteger(0, SL_LINE, OBJPROP_SELECTABLE, true);
   ObjectSetInteger(0, SL_LINE, OBJPROP_SELECTED, true);
   ObjectSetString(0, SL_LINE, OBJPROP_TOOLTIP, "Stop loss - drag me");
  }

//+------------------------------------------------------------------+
//| Money at risk for the selected mode                              |
//+------------------------------------------------------------------+
double RiskMoney()
  {
   if(InpRiskMode == RISK_FIXED_MONEY)
      return(InpRiskMoney);
   double base = (InpRiskMode == RISK_PERCENT_EQUITY) ? AccountInfoDouble(ACCOUNT_EQUITY)
                                                      : AccountInfoDouble(ACCOUNT_BALANCE);
   return(base * InpRiskPercent / 100.0);
  }

//+------------------------------------------------------------------+
//| Loss of 1.0 lot over the given price distance (account currency) |
//+------------------------------------------------------------------+
double LossPerLot(const double distance)
  {
   double tick_size  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double tick_value = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE_LOSS);
   if(tick_value <= 0.0)
      tick_value = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   if(tick_size <= 0.0 || tick_value <= 0.0)
      return(0.0);
   return(distance / tick_size * tick_value);
  }

//+------------------------------------------------------------------+
//| Round down to the volume step and cap at the maximum             |
//+------------------------------------------------------------------+
double NormalizeLot(const double lot)
  {
   double step = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   double vmax = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   if(step <= 0.0)
      return(0.0);
   double rounded = MathFloor(lot / step + 1e-9) * step;
   return(MathMin(rounded, vmax));
  }

//+------------------------------------------------------------------+
//| Round a price to the symbol's tick size                          |
//+------------------------------------------------------------------+
double NormalizePrice(const double price)
  {
   double tick_size = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   if(tick_size <= 0.0)
      return(NormalizeDouble(price, _Digits));
   return(NormalizeDouble(MathRound(price / tick_size) * tick_size, _Digits));
  }

//+------------------------------------------------------------------+
//| Number of decimals of the volume step                            |
//+------------------------------------------------------------------+
int LotDigits()
  {
   double step = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   int digits = 0;
   while(step > 0.0 && step < 1.0 - 1e-9 && digits < 8)
     {
      step *= 10.0;
      digits++;
     }
   return(digits);
  }

//+------------------------------------------------------------------+
//| Result of one calculation, handed to the panel                   |
//+------------------------------------------------------------------+
struct RLCResult
  {
   bool              valid;
   bool              is_buy;
   double            entry, sl, tp, points, risk, lot, actual, balance;
   string            warning;
  };

//+------------------------------------------------------------------+
//| Main calculation and lines                                       |
//+------------------------------------------------------------------+
void Update()
  {
   EnsureLine();
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   if(bid <= 0.0 || ask <= 0.0)
      return;

   RLCResult r;
   ZeroMemory(r);
   r.warning = "";
   r.sl      = ObjectGetDouble(0, SL_LINE, OBJPROP_PRICE);
   r.is_buy  = (r.sl < bid);
   r.entry   = r.is_buy ? ask : bid;
   r.risk    = RiskMoney();
   r.balance = AccountInfoDouble(ACCOUNT_BALANCE);
   double distance = MathAbs(r.entry - r.sl);
   double per_lot  = LossPerLot(distance);

   if(distance <= 0.0 || per_lot <= 0.0)
     {
      r.warning = "Move the stop line away from the price";
      ObjectDelete(0, TP_LINE);
      DrawPanel(r);
      return;
     }

   r.valid  = true;
   r.points = distance / _Point;
   r.lot    = NormalizeLot(r.risk / per_lot);
   double vmin = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   if(r.lot < vmin)
     {
      r.lot = vmin;
      r.warning = "Minimum lot exceeds your risk";
     }
   r.actual = r.lot * per_lot;

   if(InpRewardRatio > 0.0)
     {
      r.tp = NormalizePrice(r.is_buy ? r.entry + distance * InpRewardRatio : r.entry - distance * InpRewardRatio);
      DrawTPLine(r.tp);
     }
   else
      ObjectDelete(0, TP_LINE);

   DrawPanel(r);
  }

//+------------------------------------------------------------------+
//| Create or move the take profit line                              |
//+------------------------------------------------------------------+
void DrawTPLine(const double price)
  {
   if(ObjectFind(0, TP_LINE) < 0)
     {
      ObjectCreate(0, TP_LINE, OBJ_HLINE, 0, 0, price);
      ObjectSetInteger(0, TP_LINE, OBJPROP_COLOR, InpBuyColor);
      ObjectSetInteger(0, TP_LINE, OBJPROP_STYLE, STYLE_DOT);
      ObjectSetInteger(0, TP_LINE, OBJPROP_SELECTABLE, false);
      ObjectSetString(0, TP_LINE, OBJPROP_TOOLTIP, "Take profit");
     }
   ObjectSetDouble(0, TP_LINE, OBJPROP_PRICE, price);
  }

//+------------------------------------------------------------------+
//| Panel origin; drawing positions are relative to its top-left     |
//+------------------------------------------------------------------+
int g_x0 = 0, g_y0 = 0;

//+------------------------------------------------------------------+
//| Create or update a rectangle                                     |
//+------------------------------------------------------------------+
void Box(const string name, const double x, const double y, const double w, const double h,
         const color bg, const color border)
  {
   string n = P + name;
   if(ObjectFind(0, n) < 0)
      ObjectCreate(0, n, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   ObjectSetInteger(0, n, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, g_x0 + (int)x);
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, g_y0 + (int)y);
   ObjectSetInteger(0, n, OBJPROP_XSIZE, (int)MathMax(w, 1));
   ObjectSetInteger(0, n, OBJPROP_YSIZE, (int)MathMax(h, 1));
   ObjectSetInteger(0, n, OBJPROP_BGCOLOR, bg);
   ObjectSetInteger(0, n, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, n, OBJPROP_COLOR, border);
   ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
  }

//+------------------------------------------------------------------+
//| Create or update a text label                                    |
//+------------------------------------------------------------------+
void Text(const string name, const double x, const double y, const string text, const string font,
          const int size, const color clr, const ENUM_ANCHOR_POINT anchor = ANCHOR_LEFT_UPPER)
  {
   string n = P + name;
   if(ObjectFind(0, n) < 0)
      ObjectCreate(0, n, OBJ_LABEL, 0, 0, 0);
   ObjectSetInteger(0, n, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(0, n, OBJPROP_ANCHOR, anchor);
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, g_x0 + (int)x);
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, g_y0 + (int)y);
   ObjectSetString(0, n, OBJPROP_TEXT, text == "" ? " " : text);
   ObjectSetString(0, n, OBJPROP_FONT, font);
   ObjectSetInteger(0, n, OBJPROP_FONTSIZE, size);
   ObjectSetInteger(0, n, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
  }

//+------------------------------------------------------------------+
//| Futuristic panel: header, big lot, data rows, risk meter         |
//+------------------------------------------------------------------+
void DrawPanel(const RLCResult &r)
  {
   int s   = InpFontSize;
   int u   = (int)MathRound(s * 1.6);       // base unit (pixels)
   int w   = s * 30;
   int h   = (int)(u * 14.6);
   int pad = u;

   //--- place the panel in the chosen corner (always drawn from the top-left).
   int cw = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
   int ch = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);
   bool right  = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER);
   bool bottom = (InpCorner == CORNER_LEFT_LOWER || InpCorner == CORNER_RIGHT_LOWER);
   g_x0 = right  ? cw - w - 70 : 12;
   g_y0 = bottom ? ch - h - 12 : 22;

   color dir = r.is_buy ? InpBuyColor : InpSellColor;
   string ccy = AccountInfoString(ACCOUNT_CURRENCY);

   //--- frame with an accent top bar and a side bar in the trade direction color.
   Box("Frame", 0, 0, w, h, C_PANEL, InpAccentColor);
   Box("TopBar", 0, 0, w, 3, InpAccentColor, InpAccentColor);
   Box("Side", 0, 3, 3, h - 3, dir, dir);

   //--- header: title, symbol and a direction tag.
   Text("Title", pad, u * 0.6, "LOT  SENTINEL", "Bahnschrift SemiBold", s - 1, InpAccentColor);
   Text("Sym", pad, u * 1.6, _Symbol + "  //  " + StringSubstr(EnumToString((ENUM_TIMEFRAMES)_Period), 7),
        "Bahnschrift", s - 2, C_DIM);
   Box("Tag", w - pad - s * 6, (int)(u * 0.7), s * 6, (int)(u * 1.4), dir, dir);
   Text("TagTxt", w - pad - s * 3, (int)(u * 1.4), r.is_buy ? "BUY" : "SELL", "Bahnschrift Bold", s, C_PANEL, ANCHOR_CENTER);

   //--- big lot card
   Box("Card", pad, (int)(u * 3.0), w - pad * 2, (int)(u * 3.4), C_CARD, C_CARD);
   Text("LotLbl", pad + u / 2, (int)(u * 3.3), "POSITION SIZE", "Bahnschrift", s - 2, C_DIM);
   Text("LotVal", pad + u / 2, (int)(u * 4.0), r.valid ? DoubleToString(r.lot, LotDigits()) : "--",
        "Bahnschrift Bold", s + 12, C_TEXT);
   Text("LotUnit", w - pad - u / 2, (int)(u * 5.3), "LOTS", "Bahnschrift", s - 1, InpAccentColor, ANCHOR_RIGHT_UPPER);

   //--- data rows: label on the left, value on the right.
   string lbl[5] = {"ENTRY", "STOP", "TAKE PROFIT", "RISK", "ACTUAL RISK"};
   string val[5];
   val[0] = DoubleToString(r.entry, _Digits);
   val[1] = r.valid ? StringFormat("%s  (%.0f pt)", DoubleToString(r.sl, _Digits), r.points) : "--";
   val[2] = (r.valid && InpRewardRatio > 0.0) ? StringFormat("%s  (%.1fR)", DoubleToString(r.tp, _Digits), InpRewardRatio) : "--";
   val[3] = StringFormat("%.2f %s", r.risk, ccy);
   val[4] = r.valid ? StringFormat("%.2f %s  (%.2f%%)", r.actual, ccy, r.balance > 0.0 ? r.actual / r.balance * 100.0 : 0.0) : "--";
   for(int i = 0; i < 5; i++)
     {
      int y = (int)(u * (6.9 + i * 1.15));
      Text("L" + IntegerToString(i), pad, y, lbl[i], "Bahnschrift", s - 1, C_DIM);
      Text("V" + IntegerToString(i), w - pad, y, val[i], "Consolas", s - 1,
           i == 2 ? InpBuyColor : C_TEXT, ANCHOR_RIGHT_UPPER);
     }

   //--- risk meter: share of the allowed risk actually used after rounding.
   int mx = pad, my = (int)(u * 12.8), mw = w - pad * 2;
   double used = (r.valid && r.risk > 0.0) ? MathMin(r.actual / r.risk, 1.0) : 0.0;
   Box("MeterBg", mx, my, mw, 4, C_CARD, C_CARD);
   Box("MeterFg", mx, my, (int)(mw * used), 4, r.warning != "" ? C_WARN : InpAccentColor,
       r.warning != "" ? C_WARN : InpAccentColor);
   Text("Warn", pad, (int)(u * 13.1), r.warning != "" ? "! " + r.warning
        : StringFormat("RISK USED  %.0f%%", used * 100.0), "Bahnschrift", s - 2,
        r.warning != "" ? C_WARN : C_DIM);

   ChartRedraw();
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//|                                                 PositionTool.mq5 |
//|      TradingView-style Long / Short position calculator for MT5  |
//+------------------------------------------------------------------+
#property copyright   "Oleksandr Duiko"
#property link        "https://www.mql5.com/en/users/sanya0202"
#property version     "1.03"
#property description "Position Tool - TradingView-style Long/Short position calculator."
#property description "Drag the Entry, Stop and Target lines: lot size, risk, reward,"
#property description "R:R and margin are recalculated instantly from your risk setting."
#property indicator_chart_window
#property indicator_plots 0

enum ENUM_RISK_MODE
  {
   RISK_PERCENT = 0, // % of account
   RISK_MONEY   = 1  // Fixed amount
  };

enum ENUM_RISK_BASE
  {
   BASE_BALANCE = 0, // Balance
   BASE_EQUITY  = 1  // Equity
  };

input ENUM_RISK_MODE InpRiskMode       = RISK_PERCENT;     // Risk mode
input double         InpRiskPercent    = 1.0;              // Risk, % of account
input double         InpRiskMoney      = 100.0;            // Risk, account currency
input ENUM_RISK_BASE InpRiskBase       = BASE_BALANCE;     // % is calculated from
input bool           InpStartLong      = true;             // Start as Long
input double         InpDefaultRR      = 2.0;              // Default reward:risk on reset
input double         InpDefaultStopATR = 1.0;              // Default stop on reset, x ATR(14)
input int            InpWidthBars      = 30;               // Tool width, bars
input color          InpProfitColor    = C'0,105,92';      // Target zone color
input color          InpLossColor      = C'136,32,44';     // Stop zone color
input color          InpEntryColor     = clrSilver;        // Entry line color
input color          InpTextColor      = clrNONE;          // Text color (None = auto by chart background)
input int            InpFontSize       = 9;                // Font size

#define PFX "PT_"

string   N_ENTRY = PFX + "ENTRY";
string   N_SL    = PFX + "SL";
string   N_TP    = PFX + "TP";
string   N_RPROF = PFX + "RECT_PROFIT";
string   N_RLOSS = PFX + "RECT_LOSS";
string   N_TXTTP = PFX + "TXT_TP";
string   N_TXTSL = PFX + "TXT_SL";
string   N_TXTEN = PFX + "TXT_ENTRY";
string   N_BFLIP = PFX + "BTN_FLIP";
string   N_BRST  = PFX + "BTN_RESET";

double   gEntry, gSL, gTP;
datetime gT1, gT2;
bool     gLong = true;
int      gAtr  = INVALID_HANDLE;

//+------------------------------------------------------------------+
int OnInit()
  {
   gAtr = iATR(_Symbol, _Period, 14);
   ChartSetInteger(0, CHART_EVENT_OBJECT_DELETE, true);

   if(ObjectFind(0, N_ENTRY) >= 0 && ObjectFind(0, N_SL) >= 0 && ObjectFind(0, N_TP) >= 0)
     {
      // restore the tool after timeframe change / recompile / new inputs
      gEntry = ObjectGetDouble(0, N_ENTRY, OBJPROP_PRICE, 0);
      gSL    = ObjectGetDouble(0, N_SL, OBJPROP_PRICE, 0);
      gTP    = ObjectGetDouble(0, N_TP, OBJPROP_PRICE, 0);
      gT1    = (datetime)ObjectGetInteger(0, N_ENTRY, OBJPROP_TIME, 0);
      gT2    = (datetime)ObjectGetInteger(0, N_ENTRY, OBJPROP_TIME, 1);
      if(gT2 <= gT1)
         gT2 = gT1 + InpWidthBars * PeriodSeconds();
      gLong  = (gTP > gEntry);
     }
   else
     {
      gLong = InpStartLong;
      ResetTool();
     }

   CreateButton(N_BFLIP, "Long/Short", 190);
   CreateButton(N_BRST,  "Reset",      95);
   Redraw();
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   if(reason == REASON_REMOVE || reason == REASON_CHARTCLOSE)
      ObjectsDeleteAll(0, PFX);
   if(gAtr != INVALID_HANDLE)
      IndicatorRelease(gAtr);
   ChartRedraw();
  }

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
   return(rates_total);
  }

//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id == CHARTEVENT_OBJECT_DRAG || id == CHARTEVENT_OBJECT_CHANGE)
     {
      if(sparam == N_ENTRY || sparam == N_SL || sparam == N_TP)
         OnLineMoved(sparam);
      return;
     }

   if(id == CHARTEVENT_OBJECT_CLICK)
     {
      if(sparam == N_BFLIP)
        {
         gLong = !gLong;
         gSL   = 2.0 * gEntry - gSL;
         gTP   = 2.0 * gEntry - gTP;
         ObjectSetInteger(0, N_BFLIP, OBJPROP_STATE, false);
         Redraw();
        }
      else if(sparam == N_BRST)
        {
         ResetTool();
         ObjectSetInteger(0, N_BRST, OBJPROP_STATE, false);
         Redraw();
        }
      return;
     }

   if(id == CHARTEVENT_CHART_CHANGE)
     {
      Redraw();   // background color or scale changed
      return;
     }

   if(id == CHARTEVENT_OBJECT_DELETE)
     {
      if(StringFind(sparam, PFX) == 0)
         Redraw();   // recreate anything the user deleted by accident
     }
  }

//+------------------------------------------------------------------+
//| Place the tool at the current price                              |
//+------------------------------------------------------------------+
void ResetTool()
  {
   double price = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   if(price <= 0)
      price = iClose(_Symbol, _Period, 0);

   double atr  = GetAtr();
   double dist = atr * InpDefaultStopATR;
   if(dist <= 0)
      dist = 100 * _Point;

   gEntry = NormalizeDouble(price, _Digits);
   gSL    = NormalizeDouble(gLong ? gEntry - dist : gEntry + dist, _Digits);
   gTP    = NormalizeDouble(gLong ? gEntry + dist * InpDefaultRR : gEntry - dist * InpDefaultRR, _Digits);

   gT1 = iTime(_Symbol, _Period, 0) - 5 * PeriodSeconds();
   gT2 = gT1 + MathMax(InpWidthBars, 5) * PeriodSeconds();
  }

//+------------------------------------------------------------------+
double GetAtr()
  {
   double buf[];
   if(gAtr != INVALID_HANDLE && CopyBuffer(gAtr, 0, 1, 1, buf) == 1 && buf[0] > 0)
      return(buf[0]);

   // fallback: average bar range of the last 14 bars
   double sum = 0;
   int    n   = 0;
   for(int i = 1; i <= 14; i++)
     {
      double h = iHigh(_Symbol, _Period, i);
      double l = iLow(_Symbol, _Period, i);
      if(h > 0 && l > 0)
        {
         sum += h - l;
         n++;
        }
     }
   return(n > 0 ? sum / n : 0);
  }

//+------------------------------------------------------------------+
//| New price of a horizontal segment after the user dragged it       |
//+------------------------------------------------------------------+
double DraggedPrice(const string name, const double oldPrice)
  {
   double p0 = ObjectGetDouble(0, name, OBJPROP_PRICE, 0);
   double p1 = ObjectGetDouble(0, name, OBJPROP_PRICE, 1);
   if(MathAbs(p0 - oldPrice) > _Point * 0.5)
      return(NormalizeDouble(p0, _Digits));
   return(NormalizeDouble(p1, _Digits));
  }

//+------------------------------------------------------------------+
void OnLineMoved(const string name)
  {
   if(name == N_ENTRY)
     {
      // dragging the entry line moves the whole tool (price and time)
      double newPrice = DraggedPrice(N_ENTRY, gEntry);
      double delta    = newPrice - gEntry;
      gEntry += delta;
      gSL    += delta;
      gTP    += delta;

      datetime ta = (datetime)ObjectGetInteger(0, N_ENTRY, OBJPROP_TIME, 0);
      datetime tb = (datetime)ObjectGetInteger(0, N_ENTRY, OBJPROP_TIME, 1);
      gT1 = (ta < tb) ? ta : tb;
      gT2 = (ta < tb) ? tb : ta;
      if(gT2 - gT1 < 3 * PeriodSeconds())
         gT2 = gT1 + 3 * PeriodSeconds();
     }
   else if(name == N_SL)
     {
      double p = DraggedPrice(N_SL, gSL);
      // the stop must stay on the opposite side of the target
      if(gLong && p >= gEntry)
         p = gEntry - _Point;
      if(!gLong && p <= gEntry)
         p = gEntry + _Point;
      gSL = p;
     }
   else if(name == N_TP)
     {
      double p = DraggedPrice(N_TP, gTP);
      bool nowLong = (p > gEntry);
      if(nowLong != gLong)
        {
         // target crossed the entry: flip direction and mirror the stop
         gLong = nowLong;
         gSL   = 2.0 * gEntry - gSL;
        }
      gTP = p;
     }

   gEntry = NormalizeDouble(gEntry, _Digits);
   gSL    = NormalizeDouble(gSL, _Digits);
   gTP    = NormalizeDouble(gTP, _Digits);
   Redraw();
  }

//+------------------------------------------------------------------+
//| Object helpers                                                    |
//+------------------------------------------------------------------+
void EnsureLine(const string name, const double price, const color clr, const int width)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_TREND, 0, gT1, price, gT2, price);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, true);
      ObjectSetInteger(0, name, OBJPROP_SELECTED, true);
      ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
      ObjectSetInteger(0, name, OBJPROP_RAY_LEFT, false);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
     }
   ObjectMove(0, name, 0, gT1, price);
   ObjectMove(0, name, 1, gT2, price);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, width);
  }

void EnsureRect(const string name, const double p1, const double p2, const color clr)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_RECTANGLE, 0, gT1, p1, gT2, p2);
      ObjectSetInteger(0, name, OBJPROP_FILL, true);
      ObjectSetInteger(0, name, OBJPROP_BACK, true);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
     }
   ObjectMove(0, name, 0, gT1, p1);
   ObjectMove(0, name, 1, gT2, p2);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
  }

void EnsureText(const string name, const datetime t, const double price,
                const string text, const ENUM_ANCHOR_POINT anchor, const color clr)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_TEXT, 0, t, price);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetString(0, name, OBJPROP_FONT, "Arial");
     }
   ObjectMove(0, name, 0, t, price);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpFontSize);
  }

void CreateButton(const string name, const string text, const int xFromRight)
  {
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_BUTTON, 0, 0, 0);
   ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_RIGHT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, xFromRight);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, 22);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, 90);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, 22);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetString(0, name, OBJPROP_FONT, "Arial");
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpFontSize);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clrWhite);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, C'45,45,55');
   ObjectSetInteger(0, name, OBJPROP_BORDER_COLOR, clrDimGray);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_STATE, false);
  }

//+------------------------------------------------------------------+
//| Text color: user setting, or black/white by chart background      |
//+------------------------------------------------------------------+
color AutoTextColor()
  {
   if(InpTextColor != clrNONE)
      return(InpTextColor);
   color bg = (color)ChartGetInteger(0, CHART_COLOR_BACKGROUND);
   int r = (int)(bg & 0xFF);
   int g = (int)((bg >> 8) & 0xFF);
   int b = (int)((bg >> 16) & 0xFF);
   double lum = 0.299 * r + 0.587 * g + 0.114 * b;
   return(lum > 140 ? clrBlack : clrWhite);
  }

//+------------------------------------------------------------------+
//| Fallback margin: notional value in account currency / leverage    |
//+------------------------------------------------------------------+
double EstimateMargin(const ENUM_ORDER_TYPE type, const double lot, const double price)
  {
   double tickSize  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   long   leverage  = AccountInfoInteger(ACCOUNT_LEVERAGE);
   if(tickSize <= 0 || tickValue <= 0 || leverage <= 0)
      return(0);
   double initRate = 1.0, maintRate = 1.0;
   if(!SymbolInfoMarginRate(_Symbol, type, initRate, maintRate) || initRate <= 0)
      initRate = 1.0;
   double notional = lot * price / tickSize * tickValue;
   return(notional * initRate / (double)leverage);
  }

//+------------------------------------------------------------------+
//| Formatting helpers                                                |
//+------------------------------------------------------------------+
string Money(const double v)
  {
   return(DoubleToString(v, 2) + " " + AccountInfoString(ACCOUNT_CURRENCY));
  }

int VolumeDigits(const double step)
  {
   int d = 0;
   double s = step;
   while(d < 8 && MathAbs(s - MathRound(s)) > 1e-9)
     {
      s *= 10.0;
      d++;
     }
   return(d);
  }

//+------------------------------------------------------------------+
//| Entry label: right of the tool if it fits on screen, otherwise    |
//| inside the zone if the zone is wide enough, otherwise to the left |
//+------------------------------------------------------------------+
void PlaceEntryLabel(const string text, const color outer, const color inner)
  {
   int x1 = 0, x2 = 0, y = 0;
   int chartW = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
   int textW  = (int)(StringLen(text) * InpFontSize * 0.75);
   bool ok1 = ChartTimePriceToXY(0, 0, gT1, gEntry, x1, y);
   bool ok2 = ChartTimePriceToXY(0, 0, gT2, gEntry, x2, y);

   if(!ok1 || !ok2 || x2 + textW < chartW)
      EnsureText(N_TXTEN, gT2, gEntry, text, ANCHOR_LEFT, outer);
   else if(x2 - x1 > textW)
      EnsureText(N_TXTEN, gT1, gEntry, text, gLong ? ANCHOR_LEFT_UPPER : ANCHOR_LEFT_LOWER, inner);
   else
      EnsureText(N_TXTEN, gT1, gEntry, text, ANCHOR_RIGHT, outer);
  }

//+------------------------------------------------------------------+
//| Recalculate everything and redraw                                 |
//+------------------------------------------------------------------+
void Redraw()
  {
   // ---- risk amount
   double base = (InpRiskBase == BASE_EQUITY) ? AccountInfoDouble(ACCOUNT_EQUITY)
                                              : AccountInfoDouble(ACCOUNT_BALANCE);
   double riskMoney = (InpRiskMode == RISK_PERCENT) ? base * InpRiskPercent / 100.0
                                                    : InpRiskMoney;

   // ---- money per 1 lot
   ENUM_ORDER_TYPE ot = gLong ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
   double lossPerLot = 0, profitPerLot = 0;
   bool okLoss   = OrderCalcProfit(ot, _Symbol, 1.0, gEntry, gSL, lossPerLot);
   bool okProfit = OrderCalcProfit(ot, _Symbol, 1.0, gEntry, gTP, profitPerLot);
   if(!okLoss || !okProfit)
     {
      double tickSize  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
      double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
      if(tickSize > 0)
        {
         lossPerLot   = -MathAbs(gEntry - gSL) / tickSize * tickValue;
         profitPerLot =  MathAbs(gTP - gEntry) / tickSize * tickValue;
        }
     }
   lossPerLot   = MathAbs(lossPerLot);
   profitPerLot = MathAbs(profitPerLot);

   // ---- lot size
   double step = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   double vmin = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double vmax = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   if(step <= 0)
      step = 0.01;

   double lot = 0;
   bool   minLotWarning = false;
   if(lossPerLot > 0)
     {
      lot = MathFloor(riskMoney / lossPerLot / step + 1e-9) * step;
      if(lot < vmin)
        {
         lot = vmin;
         minLotWarning = true;
        }
      if(vmax > 0 && lot > vmax)
         lot = vmax;
     }
   int vdig = VolumeDigits(step);
   lot = NormalizeDouble(lot, vdig);

   double riskReal   = lot * lossPerLot;
   double rewardReal = lot * profitPerLot;
   double stopDist   = MathAbs(gEntry - gSL);
   double tpDist     = MathAbs(gTP - gEntry);
   double rr         = (stopDist > 0) ? tpDist / stopDist : 0;
   double stopPts    = stopDist / _Point;
   double tpPts      = tpDist / _Point;

   double margin = 0;
   if(lot > 0 && (!OrderCalcMargin(ot, _Symbol, lot, gEntry, margin) || margin <= 0))
      margin = EstimateMargin(ot, lot, gEntry);

   double riskPct   = (base > 0) ? riskReal / base * 100.0 : 0;
   double rewardPct = (base > 0) ? rewardReal / base * 100.0 : 0;

   // ---- zones and lines
   EnsureRect(N_RPROF, gEntry, gTP, InpProfitColor);
   EnsureRect(N_RLOSS, gEntry, gSL, InpLossColor);
   EnsureLine(N_TP,    gTP,    InpProfitColor, 2);
   EnsureLine(N_SL,    gSL,    InpLossColor,   2);
   EnsureLine(N_ENTRY, gEntry, InpEntryColor,  2);

   // ---- labels
   string tpText = StringFormat("Target %s   |   %.0f pts   |   +%s (%.2f%%)",
                                DoubleToString(gTP, _Digits), tpPts, Money(rewardReal), rewardPct);
   string slText = StringFormat("Stop %s   |   %.0f pts   |   -%s (%.2f%%)",
                                DoubleToString(gSL, _Digits), stopPts, Money(riskReal), riskPct);
   string enText = StringFormat("%s  %s lot   |   R:R %.2f",
                                gLong ? "LONG" : "SHORT",
                                DoubleToString(lot, vdig), rr);
   if(margin > 0)
      enText += "   |   Margin " + Money(margin);
   if(minLotWarning)
      enText += "   |   MIN LOT > RISK";

   // Stop/Target labels sit on the chart background, the entry label sits inside a colored zone
   color outer = AutoTextColor();
   color inner = (InpTextColor != clrNONE) ? InpTextColor : clrWhite;
   EnsureText(N_TXTTP, gT1, gTP, tpText, gLong ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER, outer);
   EnsureText(N_TXTSL, gT1, gSL, slText, gLong ? ANCHOR_LEFT_UPPER : ANCHOR_LEFT_LOWER, outer);
   PlaceEntryLabel("  " + enText + "  ", outer, inner);

   ChartRedraw();
  }
//+------------------------------------------------------------------+

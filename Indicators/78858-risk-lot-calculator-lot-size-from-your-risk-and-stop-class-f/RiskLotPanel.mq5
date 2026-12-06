//+------------------------------------------------------------------+
//|                                                 RiskLotPanel.mq5 |
//|                                         Muhammad Muqeem Korejo   |
//|                                                                  |
//| Drag the stop-loss line on the chart: the panel shows the lot    |
//| size that risks exactly the money (or the percent) you chose,    |
//| the real risk after rounding, the profit at the take-profit      |
//| line, the margin and every limit of the symbol that cuts the     |
//| lot. It works for forex, metals, indices, crypto and stocks, in  |
//| any account currency. The lot size comes from RiskSizer.mqh      |
//| (same folder).                                                   |
//+------------------------------------------------------------------+
#property copyright "Muhammad Muqeem Korejo"
#property version   "1.00"
#property description "Position size calculator: drag the stop-loss line, read the lot size."
#property description "The loss of one lot is asked from the platform (OrderCalcProfit), so contract size, tick value and the account currency are always right."
#property description "The lot is rounded down to the volume step; minimum lot, maximum lot, volume limit, stop level and free margin are checked."
#property indicator_chart_window
#property indicator_buffers 1
#property indicator_plots   0

#include "RiskSizer.mqh"

enum ENUM_RISK_MODE
  {
   RISK_PERCENT = 0, // Percent of the account
   RISK_MONEY   = 1  // Fixed money (account currency)
  };
enum ENUM_ENTRY_MODE
  {
   ENTRY_MARKET = 0, // Market price (ask for a buy, bid for a sell)
   ENTRY_LINE   = 1  // An entry line that you drag (pending order)
  };
enum ENUM_START_SIDE
  {
   START_BUY  = 0, // Buy (stop below the price)
   START_SELL = 1  // Sell (stop above the price)
  };

input group "Risk"
input ENUM_RISK_MODE InpRiskMode    = RISK_PERCENT;   // Risk is
input double         InpRiskPercent = 1.0;            // Risk percent
input double         InpRiskMoney   = 100.0;          // Risk money (account currency)
input ENUM_RS_BASE   InpBase        = RS_BASE_BALANCE; // Percent of
input double         InpCommission  = 0.0;            // Commission per 1.00 lot, round turn (account currency)
input bool           InpUseMinLot   = false;          // Use the minimum lot when the risk is too small for it

input group "Lines"
input ENUM_ENTRY_MODE  InpEntry     = ENTRY_MARKET;   // Entry
input ENUM_START_SIDE  InpStartSide = START_BUY;      // First position of the stop line
input double           InpStartAtr  = 1.0;           // First distance of the stop: x average bar range (14 bars)
input double           InpTpRatio   = 2.0;            // Take-profit line: reward / risk (0 = no line)
input color            InpSlColor   = clrTomato;      // Stop-loss line colour
input color            InpTpColor   = clrLimeGreen;   // Take-profit line colour
input color            InpEntryColor = clrGold;       // Entry line colour

input group "Panel"
input bool             InpPanel     = true;           // Show the panel
input ENUM_BASE_CORNER InpCorner    = CORNER_LEFT_UPPER; // Corner
input int              InpX         = 12;             // Horizontal offset
input int              InpY         = 24;             // Vertical offset
input int              InpFont      = 9;              // Font size
input bool             InpGlobals   = true;           // Publish the result as global variables for an EA or a script

#define RLP_PREFIX "RLP_"
#define RLP_SL     "RLP_SL"
#define RLP_TP     "RLP_TP"
#define RLP_ENTRY  "RLP_ENTRY"

double      g_dummy[];
CRiskSizer  g_rs;
bool        g_ready = false;
bool        g_draw = true;
string      g_currency;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpRiskPercent <= 0.0 || InpRiskPercent > 100.0 || InpRiskMoney <= 0.0 || InpCommission < 0.0 || InpStartAtr <= 0.0 || InpTpRatio < 0.0 || InpFont < 6)
     {
      Print("Risk Lot Panel: please check the inputs (risk above 0, percent up to 100, commission 0 or more).");
      return INIT_PARAMETERS_INCORRECT;
     }
   SetIndexBuffer(0, g_dummy, INDICATOR_CALCULATIONS);
   g_draw = !MQLInfoInteger(MQL_TESTER) || MQLInfoInteger(MQL_VISUAL_MODE);
   //--- the panel is drawn from the start (a chart template can bring old, wrongly ordered objects)
   ObjectsDeleteAll(0, RLP_PREFIX + "P");
   //--- lines left by an earlier run on another symbol have no meaning here
   if(ObjectFind(0, RLP_SL) >= 0 && StringFind(ObjectGetString(0, RLP_SL, OBJPROP_TOOLTIP), "[" + _Symbol + "]") != 0)
     {
      ObjectDelete(0, RLP_SL);
      ObjectDelete(0, RLP_TP);
      ObjectDelete(0, RLP_ENTRY);
     }
   g_currency = AccountInfoString(ACCOUNT_CURRENCY);
   g_ready = g_rs.Init(_Symbol);
   g_rs.SetCommissionPerLot(InpCommission);
   g_rs.SetUseMinLot(InpUseMinLot);
   IndicatorSetString(INDICATOR_SHORTNAME, "Risk Lot Panel");
   EventSetTimer(1);
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0, RLP_PREFIX + "P");
   //--- the lines stay when only the timeframe or an input changes, so the stop keeps its place
   if(reason == REASON_REMOVE || reason == REASON_CLOSE || reason == REASON_PROGRAM)
     {
      ObjectDelete(0, RLP_SL);
      ObjectDelete(0, RLP_TP);
      ObjectDelete(0, RLP_ENTRY);
     }
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Average bar range of the last 14 closed bars (for the first      |
//| position of the stop line)                                       |
//+------------------------------------------------------------------+
double AverageRange()
  {
   double hi[], lo[];
   if(CopyHigh(_Symbol, _Period, 1, 14, hi) != 14 || CopyLow(_Symbol, _Period, 1, 14, lo) != 14)
      return 0.0;
   double sum = 0.0;
   for(int i = 0; i < 14; i++)
      sum += hi[i] - lo[i];
   return sum / 14.0;
  }

void MakeLine(const string name, const double price, const color clr, const bool movable, const ENUM_LINE_STYLE style)
  {
   if(ObjectFind(0, name) >= 0)
      return;
   ObjectCreate(0, name, OBJ_HLINE, 0, 0, price);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_STYLE, style);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, movable);
   ObjectSetInteger(0, name, OBJPROP_SELECTED, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, !movable);
   ObjectSetInteger(0, name, OBJPROP_BACK, false);
  }

//--- creates the lines that are missing: the stop at a first distance from the price, the entry at the price
void EnsureLines()
  {
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   if(bid <= 0.0)
      return;
   int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   if(InpEntry == ENTRY_LINE)
      MakeLine(RLP_ENTRY, NormalizeDouble(bid, digits), InpEntryColor, true, STYLE_DASH);
   else
      ObjectDelete(0, RLP_ENTRY);
   if(ObjectFind(0, RLP_SL) < 0)
     {
      double dist = AverageRange() * InpStartAtr;
      if(dist <= 0.0)
         dist = bid * 0.005;
      double base = InpEntry == ENTRY_LINE ? ObjectGetDouble(0, RLP_ENTRY, OBJPROP_PRICE) : bid;
      double stop = InpStartSide == START_BUY ? base - dist : base + dist;
      MakeLine(RLP_SL, NormalizeDouble(MathMax(stop, SymbolInfoDouble(_Symbol, SYMBOL_POINT)), digits), InpSlColor, true, STYLE_SOLID);
     }
  }

//+------------------------------------------------------------------+
//| Panel drawing                                                    |
//+------------------------------------------------------------------+
void Label(const string name, const int x, const int y, const string text, const color clr, const int size, const bool bold)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
     }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetString(0, name, OBJPROP_TEXT, StringLen(text) > 63 ? StringSubstr(text, 0, 63) : text);   // an object label shows 63 characters
   ObjectSetString(0, name, OBJPROP_FONT, bold ? "Arial Bold" : "Arial");
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, size);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
  }

//--- a long text in lines of at most 'width' characters, cut at spaces
int Wrap(const string text, const int width, string &out[], const int maxRows)
  {
   int n = 0;
   string rest = text;
   StringTrimLeft(rest);
   StringTrimRight(rest);
   while(StringLen(rest) > 0 && n < maxRows)
     {
      if(StringLen(rest) <= width)
        {
         out[n++] = rest;
         break;
        }
      int cut = width;
      while(cut > 0 && StringGetCharacter(rest, cut) != ' ')
         cut--;
      if(cut <= 0)
         cut = width;
      out[n++] = StringSubstr(rest, 0, cut);
      rest = StringSubstr(rest, cut);
      StringTrimLeft(rest);
     }
   return n;
  }

string Money(const double v)
  {
   return DoubleToString(v, 2) + " " + g_currency;
  }

void Show(const string &rows[], const color &cols[], const int &sizes[], const int count)
  {
   int lineH = InpFont * 2;
   int width = InpFont * 44;
   int height = 10;
   for(int i = 0; i < count; i++)
      height += (sizes[i] > InpFont ? lineH + (sizes[i] - InpFont) * 2 : lineH);
   int cw = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS), ch = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);
   int x = InpX, y = InpY;
   if(InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER)
      x = MathMax(6, cw - width - InpX + 6);
   if(InpCorner == CORNER_LEFT_LOWER || InpCorner == CORNER_RIGHT_LOWER)
      y = MathMax(6, ch - height - InpY + 6);
   string bg = RLP_PREFIX + "Pbg";
   if(ObjectFind(0, bg) < 0)
      ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   ObjectSetInteger(0, bg, OBJPROP_BGCOLOR, C'24,28,38');
   ObjectSetInteger(0, bg, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, bg, OBJPROP_COLOR, C'60,66,80');
   ObjectSetInteger(0, bg, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, bg, OBJPROP_HIDDEN, true);
   ObjectSetInteger(0, bg, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(0, bg, OBJPROP_XDISTANCE, x - 6);
   ObjectSetInteger(0, bg, OBJPROP_YDISTANCE, y - 6);
   ObjectSetInteger(0, bg, OBJPROP_XSIZE, width);
   ObjectSetInteger(0, bg, OBJPROP_YSIZE, height);
   int yy = y;
   for(int i = 0; i < count; i++)
     {
      Label(RLP_PREFIX + "Pr" + IntegerToString(i), x, yy, rows[i], cols[i], sizes[i], i == 0 || sizes[i] > InpFont);
      yy += (sizes[i] > InpFont ? lineH + (sizes[i] - InpFont) * 2 : lineH);
     }
   //--- rows of an earlier, longer panel
   for(int i = count; i < 24; i++)
      ObjectDelete(0, RLP_PREFIX + "Pr" + IntegerToString(i));
  }

//+------------------------------------------------------------------+
//| One calculation and the drawing of its result                    |
//+------------------------------------------------------------------+
void Update()
  {
   if(!g_draw)
      return;
   if(!g_ready)
     {
      g_ready = g_rs.Init(_Symbol);
      g_rs.SetCommissionPerLot(InpCommission);
      g_rs.SetUseMinLot(InpUseMinLot);
     }
   string rows[24];
   color cols[24];
   int sizes[24];
   int n = 0;
   rows[n] = "Risk Lot Calculator"; cols[n] = clrWhite; sizes[n++] = InpFont;
   if(!g_ready)
     {
      rows[n] = "Waiting for the symbol data ..."; cols[n] = clrOrange; sizes[n++] = InpFont;
      if(InpPanel)
         Show(rows, cols, sizes, n);
      return;
     }
   EnsureLines();
   if(ObjectFind(0, RLP_SL) < 0)
     {
      rows[n] = "Waiting for the price ..."; cols[n] = clrOrange; sizes[n++] = InpFont;
      if(InpPanel)
         Show(rows, cols, sizes, n);
      return;
     }
   int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID), ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double stop = NormalizeDouble(ObjectGetDouble(0, RLP_SL, OBJPROP_PRICE), digits);
   //--- direction from the stop line, and the entry price
   bool pending = InpEntry == ENTRY_LINE;
   double entry;
   bool buy;
   if(pending)
     {
      entry = NormalizeDouble(ObjectGetDouble(0, RLP_ENTRY, OBJPROP_PRICE), digits);
      buy = stop < entry;
     }
   else
     {
      buy = stop < bid;
      entry = buy ? ask : bid;
     }
   ENUM_ORDER_TYPE type = buy ? (pending ? ORDER_TYPE_BUY_LIMIT : ORDER_TYPE_BUY) : (pending ? ORDER_TYPE_SELL_LIMIT : ORDER_TYPE_SELL);
   double base = g_rs.Base(InpBase);
   double risk = InpRiskMode == RISK_PERCENT ? base * InpRiskPercent / 100.0 : InpRiskMoney;
   SRsResult r;
   bool ok = g_rs.Calc(type, entry, stop, risk, r);
   //--- take profit
   double tp = 0.0;
   if(InpTpRatio > 0.0 && r.stopDistance > 0.0)
     {
      tp = NormalizeDouble(buy ? entry + InpTpRatio * r.stopDistance : entry - InpTpRatio * r.stopDistance, digits);
      MakeLine(RLP_TP, tp, InpTpColor, false, STYLE_DOT);
      ObjectSetDouble(0, RLP_TP, OBJPROP_PRICE, tp);
     }
   else
      ObjectDelete(0, RLP_TP);
   //--- rows
   string side = buy ? "BUY" : "SELL";
   rows[n] = StringFormat("%s  %s  %s %s", _Symbol, side, pending ? "pending at" : "market", DoubleToString(entry, digits));
   cols[n] = buy ? clrDodgerBlue : clrOrangeRed;
   sizes[n++] = InpFont;
   if(InpRiskMode == RISK_PERCENT)
      rows[n] = StringFormat("Risk wanted: %s (%.2f %% of %s)", Money(risk), InpRiskPercent, InpBase == RS_BASE_BALANCE ? "balance" : (InpBase == RS_BASE_EQUITY ? "equity" : "free margin"));
   else
      rows[n] = "Risk wanted: " + Money(risk);
   cols[n] = clrSilver; sizes[n++] = InpFont;
   if(r.stopDistance > 0.0)
     {
      double pts = r.stopDistance / point;
      ENUM_SYMBOL_CALC_MODE mode = (ENUM_SYMBOL_CALC_MODE)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_CALC_MODE);
      //--- pips only for a currency pair (some brokers quote gold, crypto or indices in the forex calculation mode)
      string baseCur = SymbolInfoString(_Symbol, SYMBOL_CURRENCY_BASE);
      bool fiat = StringFind("USD EUR GBP JPY AUD NZD CAD CHF SEK NOK DKK PLN CZK HUF TRY ZAR MXN SGD HKD CNH", baseCur) >= 0 && StringLen(baseCur) == 3;
      bool fx = fiat && (mode == SYMBOL_CALC_MODE_FOREX || mode == SYMBOL_CALC_MODE_FOREX_NO_LEVERAGE) && (digits == 3 || digits == 5);
      string dist = fx ? StringFormat("%.1f pips (%.0f points)", pts / 10.0, pts) : StringFormat("%s (%.0f points)", DoubleToString(r.stopDistance, digits), pts);
      rows[n] = "Stop distance: " + dist; cols[n] = clrSilver; sizes[n++] = InpFont;
      rows[n] = "Loss of 1.00 lot at the stop: " + Money(r.lossPerLot); cols[n] = clrSilver; sizes[n++] = InpFont;
     }
   if(ok)
     {
      rows[n] = "LOTS  " + DoubleToString(r.lots, 2 + (g_rs.LotStep() < 0.01 ? 2 : 0)); cols[n] = (r.flags & (RS_F_ABOVE_MAX | RS_F_VOLUME_LIMIT | RS_F_MARGIN | RS_F_MIN_USED | RS_F_STOPS_LEVEL)) != 0 ? clrOrange : clrLimeGreen;
      sizes[n++] = InpFont + 5;
      rows[n] = StringFormat("Real risk: %s (%.2f %% of %s)", Money(r.riskActual), base > 0.0 ? 100.0 * r.riskActual / base : 0.0, InpBase == RS_BASE_BALANCE ? "balance" : (InpBase == RS_BASE_EQUITY ? "equity" : "free margin"));
      cols[n] = clrSilver; sizes[n++] = InpFont;
      if(tp > 0.0)
        {
         double reward = g_rs.MoneyAt(type, r.lots, entry, tp) - InpCommission * r.lots;
         rows[n] = StringFormat("Take profit 1:%.1f at %s = %s", InpTpRatio, DoubleToString(tp, digits), Money(reward));
         cols[n] = clrSilver; sizes[n++] = InpFont;
        }
      if(r.marginNeeded > 0.0)
        {
         rows[n] = StringFormat("Margin %s, free margin after %s", Money(r.marginNeeded), Money(r.freeMarginAfter));
         cols[n] = clrSilver; sizes[n++] = InpFont;
        }
     }
   else
     {
      rows[n] = "LOTS  0.00"; cols[n] = clrTomato; sizes[n++] = InpFont + 5;
     }
   //--- the warnings, in lines that fit the panel
   string warn = g_rs.Describe(r);
   if(warn != "")
     {
      string w[8];
      int k = Wrap(warn, 58, w, 8);
      for(int i = 0; i < k && n < 22; i++)
        {
         rows[n] = w[i]; cols[n] = clrOrange; sizes[n++] = InpFont;
        }
     }
   rows[n] = StringFormat("Lot min %s  step %s  max %s", DoubleToString(g_rs.MinLot(), 2 + (g_rs.LotStep() < 0.01 ? 2 : 0)), DoubleToString(g_rs.LotStep(), 2 + (g_rs.LotStep() < 0.01 ? 2 : 0)), DoubleToString(g_rs.MaxLot(), 2));
   cols[n] = clrGray; sizes[n++] = InpFont;
   if(InpPanel)
      Show(rows, cols, sizes, n);
   //--- text on the lines
   ObjectSetString(0, RLP_SL, OBJPROP_TEXT, ok ? StringFormat("SL  %s lots  risk %s", DoubleToString(r.lots, 2), Money(r.riskActual)) : "SL");
   ObjectSetString(0, RLP_SL, OBJPROP_TOOLTIP, "[" + _Symbol + "] Drag me. The panel shows the lot size.");
   if(tp > 0.0)
      ObjectSetString(0, RLP_TP, OBJPROP_TEXT, StringFormat("TP  1:%.1f", InpTpRatio));
   //--- for an EA or a script
   if(InpGlobals)
     {
      GlobalVariableSet("RLP_" + _Symbol + "_LOTS", ok ? r.lots : 0.0);
      GlobalVariableSet("RLP_" + _Symbol + "_SL", stop);
      GlobalVariableSet("RLP_" + _Symbol + "_TP", tp);
      GlobalVariableSet("RLP_" + _Symbol + "_BUY", buy ? 1.0 : 0.0);
     }
   ChartRedraw();
  }

//+------------------------------------------------------------------+
void OnTimer()
  {
   Update();
  }

void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id == CHARTEVENT_OBJECT_DRAG || id == CHARTEVENT_OBJECT_CHANGE || id == CHARTEVENT_CHART_CHANGE)
      Update();
  }

int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[], const double &open[],
                const double &high[], const double &low[], const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   if(prev_calculated == 0)
     {
      ArrayInitialize(g_dummy, EMPTY_VALUE);
      Update();
     }
   return rates_total;
  }

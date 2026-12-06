//+------------------------------------------------------------------+
//|                                             ATR_Risk_Planner.mq5 |
//|                                                       Teddy Meyn |
//|  Plans ATR-based stop loss / take profit levels for a buy and a  |
//|  sell from the current price and sizes the position for a chosen |
//|  account risk. Read-only: it never opens, modifies or closes     |
//|  any trade.                                                      |
//+------------------------------------------------------------------+
#property copyright "Teddy Meyn"
#property version   "1.00"
#property description "ATR Risk Planner: ATR-based stop loss and take profit levels for a buy and a sell,"
#property description "with position size for a chosen account risk, spread check and R-multiple targets."
#property description "Planning aid only. It never places, modifies or closes trades."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//--- how the money at risk is defined
enum ENUM_RISK_MODE
  {
   RISK_PERCENT_BALANCE = 0, // Percent of balance
   RISK_PERCENT_EQUITY  = 1, // Percent of equity
   RISK_FIXED_MONEY     = 2  // Fixed amount in account currency
  };

//--- which sides to plan
enum ENUM_PLAN_SIDE
  {
   SIDE_BOTH = 0, // Buy and sell
   SIDE_BUY  = 1, // Buy only
   SIDE_SELL = 2  // Sell only
  };

//--- inputs
input group "ATR"
input ENUM_TIMEFRAMES InpAtrTf        = PERIOD_CURRENT; // ATR timeframe
input int             InpAtrPeriod    = 14;             // ATR period
input bool            InpClosedBar    = true;           // Use ATR of last closed bar
input double          InpSlAtrMult    = 1.5;            // Stop loss distance (x ATR)
input group "Targets"
input double          InpTp1R         = 1.0;            // Target 1 (R multiple, 0 = off)
input double          InpTp2R         = 2.0;            // Target 2 (R multiple, 0 = off)
input double          InpTp3R         = 3.0;            // Target 3 (R multiple, 0 = off)
input group "Risk"
input ENUM_RISK_MODE  InpRiskMode     = RISK_PERCENT_BALANCE; // Risk mode
input double          InpRiskPercent  = 1.0;            // Risk percent (percent modes)
input double          InpRiskMoney    = 50.0;           // Risk amount (fixed mode)
input double          InpMaxSpreadPct = 10.0;           // Warn if spread exceeds this % of SL
input group "Display"
input ENUM_PLAN_SIDE  InpSide         = SIDE_BOTH;      // Sides to draw
input bool            InpDrawLines    = true;           // Draw level lines on chart
input int             InpLineBars     = 10;             // Line length per side (bars)
input ENUM_BASE_CORNER InpCorner      = CORNER_LEFT_UPPER; // Panel corner
input int             InpX            = 10;             // Panel X offset
input int             InpY            = 25;             // Panel Y offset
input int             InpFontSize     = 9;              // Font size
input color           InpPanelBg      = C'22,27,34';    // Panel background
input color           InpPanelBorder  = C'60,68,80';    // Panel border
input color           InpTextColor    = C'201,209,217'; // Text colour
input color           InpHeadColor    = C'240,185,11';  // Heading colour
input color           InpBuyColor     = C'38,166,154';  // Buy side colour
input color           InpSellColor    = C'239,83,80';   // Sell side colour
input color           InpStopColor    = C'255,152,0';   // Stop loss line colour
input color           InpWarnColor    = C'255,82,82';   // Warning colour

//--- globals
#define PFX "ATRRP_"
int    g_atrHandle = INVALID_HANDLE;
int    g_rowH      = 16;
int    g_colW      = 120;
int    g_rows      = 0;

//+------------------------------------------------------------------+
//| Initialisation                                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpAtrPeriod < 1 || InpSlAtrMult <= 0.0)
     {
      Print("ATR Risk Planner: ATR period must be >= 1 and the stop multiplier > 0");
      return(INIT_PARAMETERS_INCORRECT);
     }
   g_atrHandle = iATR(_Symbol, InpAtrTf, InpAtrPeriod);
   if(g_atrHandle == INVALID_HANDLE)
     {
      Print("ATR Risk Planner: cannot create ATR handle, error ", GetLastError());
      return(INIT_FAILED);
     }
   g_rowH = (int)MathRound(InpFontSize * 1.85);
   g_colW = (int)MathRound(InpFontSize * 13.5);
   IndicatorSetString(INDICATOR_SHORTNAME, "ATR Risk Planner");
   EventSetTimer(1);
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Clean-up                                                         |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   if(g_atrHandle != INVALID_HANDLE)
      IndicatorRelease(g_atrHandle);
   ObjectsDeleteAll(0, PFX);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Every tick                                                       |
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
   Refresh();
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Timer keeps the panel current when ticks are slow                |
//+------------------------------------------------------------------+
void OnTimer()
  {
   Refresh();
  }

//+------------------------------------------------------------------+
//| Money at risk according to the chosen mode                       |
//+------------------------------------------------------------------+
double RiskMoney()
  {
   switch(InpRiskMode)
     {
      case RISK_PERCENT_EQUITY:
         return(AccountInfoDouble(ACCOUNT_EQUITY) * InpRiskPercent / 100.0);
      case RISK_FIXED_MONEY:
         return(InpRiskMoney);
      default:
         return(AccountInfoDouble(ACCOUNT_BALANCE) * InpRiskPercent / 100.0);
     }
  }

//+------------------------------------------------------------------+
//| Loss in account currency for 1.0 lot over a price distance       |
//+------------------------------------------------------------------+
double LossPerLot(const double distance)
  {
   double tickSize  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE_LOSS);
   if(tickValue <= 0.0)
      tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   if(tickSize <= 0.0 || tickValue <= 0.0)
      return(0.0);
   return(distance / tickSize * tickValue);
  }

//+------------------------------------------------------------------+
//| Round a volume down to the broker's step, inside min/max         |
//+------------------------------------------------------------------+
double NormalizeLots(const double lots)
  {
   double vMin  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double vMax  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   double vStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   if(vStep <= 0.0)
      vStep = 0.01;
   double v = MathFloor(lots / vStep + 1e-9) * vStep;
   if(v < vMin)
      return(0.0);                    // risk too small for the minimum lot
   if(vMax > 0.0 && v > vMax)
      v = vMax;
   return(v);
  }

//+------------------------------------------------------------------+
//| Number of decimals of the volume step                            |
//+------------------------------------------------------------------+
int LotDigits()
  {
   double vStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   int d = 0;
   while(d < 8 && MathAbs(vStep - MathRound(vStep)) > 1e-9)
     {
      vStep *= 10.0;
      d++;
     }
   return(d);
  }

//+------------------------------------------------------------------+
//| Panel helpers                                                    |
//+------------------------------------------------------------------+
void Label(const string name, const int x, const int y, const string text,
           const color clr, const bool bold = false)
  {
   string n = PFX + name;
   if(ObjectFind(0, n) < 0)
     {
      ObjectCreate(0, n, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, n, OBJPROP_BACK, false);
      ObjectSetInteger(0, n, OBJPROP_ZORDER, 10);
     }
   bool right = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER);
   bool lower = (InpCorner == CORNER_LEFT_LOWER  || InpCorner == CORNER_RIGHT_LOWER);
   ENUM_ANCHOR_POINT anchor = right ? (lower ? ANCHOR_RIGHT_LOWER : ANCHOR_RIGHT_UPPER)
                                    : (lower ? ANCHOR_LEFT_LOWER  : ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0, n, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, n, OBJPROP_ANCHOR, anchor);
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, y);
   ObjectSetString(0, n, OBJPROP_TEXT, text);
   ObjectSetString(0, n, OBJPROP_FONT, bold ? "Arial Bold" : "Arial");
   ObjectSetInteger(0, n, OBJPROP_FONTSIZE, InpFontSize);
   ObjectSetInteger(0, n, OBJPROP_COLOR, clr);
  }

//--- one row with a caption on the left and a value on the right
void Row(const string caption, const string value, const color valueClr, const bool head = false)
  {
   bool right = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER);
   int pad = 8;
   int y   = InpY + pad + g_rows * g_rowH;
   int xCap = right ? InpX + pad + g_colW : InpX + pad;
   int xVal = right ? InpX + pad          : InpX + pad + g_colW;
   string id = IntegerToString(g_rows);
   Label("c" + id, xCap, y, caption, head ? InpHeadColor : InpTextColor, head);
   Label("v" + id, xVal, y, value, valueClr, head);
   g_rows++;
  }

//--- background box sized to the rows that were drawn
void Background()
  {
   string n = PFX + "bg";
   if(ObjectFind(0, n) < 0)
     {
      ObjectCreate(0, n, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, n, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, n, OBJPROP_BACK, false);
      ObjectSetInteger(0, n, OBJPROP_ZORDER, 0);
     }
   int w = 2 * g_colW + 16;
   int h = g_rows * g_rowH + 14;
   bool right = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER);
   bool lower = (InpCorner == CORNER_LEFT_LOWER  || InpCorner == CORNER_RIGHT_LOWER);
   ObjectSetInteger(0, n, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, right ? InpX + w : InpX);
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, lower ? InpY + h : InpY);
   ObjectSetInteger(0, n, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, n, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, n, OBJPROP_BGCOLOR, InpPanelBg);
   ObjectSetInteger(0, n, OBJPROP_COLOR, InpPanelBorder);
  }

//--- remove rows left over from a previous, longer refresh
void TrimRows()
  {
   for(int i = g_rows; i < 40; i++)
     {
      string id = IntegerToString(i);
      ObjectDelete(0, PFX + "c" + id);
      ObjectDelete(0, PFX + "v" + id);
     }
  }

//+------------------------------------------------------------------+
//| Short level line with a text tag to the right of current price   |
//+------------------------------------------------------------------+
void Level(const string name, const double price, const color clr,
           const ENUM_LINE_STYLE style, const string tag, const int startBar)
  {
   string n = PFX + "L_" + name;
   string t = PFX + "T_" + name;
   int    ps = PeriodSeconds(PERIOD_CURRENT);
   datetime t1 = iTime(_Symbol, PERIOD_CURRENT, 0) + (datetime)(ps * startBar);
   datetime t2 = t1 + (datetime)(ps * InpLineBars);
   if(ObjectFind(0, n) < 0)
     {
      ObjectCreate(0, n, OBJ_TREND, 0, t1, price, t2, price);
      ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, n, OBJPROP_RAY_RIGHT, false);
      ObjectSetInteger(0, n, OBJPROP_WIDTH, 1);
     }
   ObjectMove(0, n, 0, t1, price);
   ObjectMove(0, n, 1, t2, price);
   ObjectSetInteger(0, n, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, n, OBJPROP_STYLE, style);

   if(ObjectFind(0, t) < 0)
     {
      ObjectCreate(0, t, OBJ_TEXT, 0, t1, price);
      ObjectSetInteger(0, t, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, t, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, t, OBJPROP_ANCHOR, ANCHOR_LEFT_LOWER);
      ObjectSetString(0, t, OBJPROP_FONT, "Arial");
     }
   ObjectMove(0, t, 0, t1, price);
   ObjectSetInteger(0, t, OBJPROP_FONTSIZE, InpFontSize - 1);
   ObjectSetInteger(0, t, OBJPROP_COLOR, clr);
   ObjectSetString(0, t, OBJPROP_TEXT, tag);
  }

//--- draw stop and targets for one side
void DrawSide(const string side, const double entry, const double slDist, const int dir,
              const color sideClr, const int startBar)
  {
   double r[3];
   r[0] = InpTp1R;
   r[1] = InpTp2R;
   r[2] = InpTp3R;
   Level(side + "E",  entry, sideClr, STYLE_SOLID, side, startBar);
   Level(side + "SL", NormalizeDouble(entry - dir * slDist, _Digits), InpStopColor, STYLE_DASH, side + " SL", startBar);
   for(int i = 0; i < 3; i++)
     {
      string nm = side + "TP" + IntegerToString(i + 1);
      if(r[i] > 0.0)
         Level(nm, NormalizeDouble(entry + dir * slDist * r[i], _Digits), sideClr, STYLE_DOT,
               side + " " + DoubleToString(r[i], 1) + "R", startBar);
      else
        {
         ObjectDelete(0, PFX + "L_" + nm);
         ObjectDelete(0, PFX + "T_" + nm);
        }
     }
  }

//--- remove all objects of one side
void ClearSide(const string side)
  {
   ObjectsDeleteAll(0, PFX + "L_" + side);
   ObjectsDeleteAll(0, PFX + "T_" + side);
  }

//+------------------------------------------------------------------+
//| Main refresh: read ATR, compute plan, draw panel and lines       |
//+------------------------------------------------------------------+
void Refresh()
  {
   g_rows = 0;
   Background();                       // created first so it is drawn behind the text
   double atrBuf[1];
   int shift = InpClosedBar ? 1 : 0;
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   string ccy = AccountInfoString(ACCOUNT_CURRENCY);

   string tfName = StringSubstr(EnumToString(InpAtrTf == PERIOD_CURRENT ? (ENUM_TIMEFRAMES)_Period : InpAtrTf), 7);
   Row("ATR Risk Planner", _Symbol + "  " + tfName, InpHeadColor, true);

   if(CopyBuffer(g_atrHandle, 0, shift, 1, atrBuf) != 1 || atrBuf[0] <= 0.0 || bid <= 0.0 || ask <= 0.0)
     {
      Row("Status", "waiting for data...", InpTextColor);
      TrimRows();
      Background();
      ChartRedraw();
      return;
     }

   double atr     = atrBuf[0];
   double slDist  = atr * InpSlAtrMult;
   double spreadP = ask - bid;
   double pt      = _Point > 0.0 ? _Point : 1.0;
   double spreadPct = slDist > 0.0 ? spreadP / slDist * 100.0 : 0.0;

   Row("ATR(" + IntegerToString(InpAtrPeriod) + ")",
       DoubleToString(atr, _Digits) + "  (" + DoubleToString(atr / pt, 0) + " pts)", InpTextColor);
   Row("Stop distance", DoubleToString(slDist, _Digits) + "  (" + DoubleToString(InpSlAtrMult, 2) + " x ATR)", InpStopColor);
   Row("Spread", DoubleToString(spreadP / pt, 0) + " pts  (" + DoubleToString(spreadPct, 1) + "% of SL)",
       spreadPct > InpMaxSpreadPct ? InpWarnColor : InpTextColor);

   //--- position size
   double risk    = RiskMoney();
   double perLot  = LossPerLot(slDist);
   double rawLots = perLot > 0.0 ? risk / perLot : 0.0;
   double lots    = NormalizeLots(rawLots);
   int    ld      = LotDigits();
   string riskTxt = DoubleToString(risk, 2) + " " + ccy;
   if(InpRiskMode != RISK_FIXED_MONEY)
      riskTxt += "  (" + DoubleToString(InpRiskPercent, 2) + "%)";
   Row("Risk", riskTxt, InpTextColor);
   if(perLot <= 0.0)
      Row("Lot size", "no tick value from broker", InpWarnColor);
   else
      if(lots <= 0.0)
         Row("Lot size", "below min lot " + DoubleToString(SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN), ld), InpWarnColor);
      else
        {
         Row("Lot size", DoubleToString(lots, ld) + " lots", InpHeadColor, true);
         Row("Loss at SL", DoubleToString(lots * perLot, 2) + " " + ccy, InpStopColor);
        }

   //--- levels per side
   bool doBuy  = (InpSide != SIDE_SELL);
   bool doSell = (InpSide != SIDE_BUY);
   double r[3];
   r[0] = InpTp1R;
   r[1] = InpTp2R;
   r[2] = InpTp3R;

   if(doBuy)
     {
      Row("BUY  @ ask", DoubleToString(ask, _Digits), InpBuyColor, true);
      Row("   Stop loss", DoubleToString(ask - slDist, _Digits), InpStopColor);
      for(int i = 0; i < 3; i++)
         if(r[i] > 0.0)
            Row("   TP" + IntegerToString(i + 1) + " (" + DoubleToString(r[i], 1) + "R)",
                DoubleToString(ask + slDist * r[i], _Digits), InpBuyColor);
     }
   if(doSell)
     {
      Row("SELL @ bid", DoubleToString(bid, _Digits), InpSellColor, true);
      Row("   Stop loss", DoubleToString(bid + slDist, _Digits), InpStopColor);
      for(int i = 0; i < 3; i++)
         if(r[i] > 0.0)
            Row("   TP" + IntegerToString(i + 1) + " (" + DoubleToString(r[i], 1) + "R)",
                DoubleToString(bid - slDist * r[i], _Digits), InpSellColor);
     }
   TrimRows();
   Background();

   //--- chart lines
   if(InpDrawLines && doBuy)
      DrawSide("Buy", ask, slDist, 1, InpBuyColor, 1);
   else
      ClearSide("Buy");
   if(InpDrawLines && doSell)
      DrawSide("Sell", bid, slDist, -1, InpSellColor, doBuy ? InpLineBars + 2 : 1);
   else
      ClearSide("Sell");

   ChartRedraw();
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| RiskLotLine.mq5 (utility Expert Advisor, places no orders)        |
//| Drag a stop-loss line on the chart and read the lot size for a    |
//| fixed risk. Loss per lot comes from OrderCalcProfit, so the size  |
//| is right on metals, indices and cross pairs, where tick value     |
//| shortcuts often go wrong.                                         |
//+------------------------------------------------------------------+
#property copyright   "Bayram Erhan Partal"
#property link        "https://www.mql5.com/en/users/eropar"
#property version     "1.00"
#property description "Drag the red SL line: the panel shows the lot size for your risk,"
#property description "the real money at risk after rounding to the volume step, the margin"
#property description "and an optional take-profit at a chosen R multiple."
#property description "A utility Expert Advisor: it never opens, changes or closes a trade."

enum ENUM_RISK_BASE
  {
   RISK_BALANCE = 0, // % of balance
   RISK_EQUITY  = 1, // % of equity
   RISK_MONEY   = 2  // fixed amount in account currency
  };

input ENUM_RISK_BASE InpBase      = RISK_BALANCE; // Risk is measured as
input double         InpRisk      = 1.0;          // Risk (% or money)
input double         InpTargetR   = 2.0;          // Take-profit at R multiple (0 = off)
input double         InpStartPct  = 0.5;          // First SL distance, % of price
input color          InpSlColor   = clrTomato;    // SL line colour
input color          InpTpColor   = clrMediumSeaGreen; // TP line colour
input color          InpText      = clrWhiteSmoke;     // Panel text colour
input color          InpBack      = C'30,30,36';       // Panel background
input ENUM_BASE_CORNER InpCorner  = CORNER_LEFT_UPPER; // Panel corner
input int            InpFontSize  = 9;            // Panel font size

const string PFX  = "RLL_";
const string SL   = "RLL_SL";
const string TP   = "RLL_TP";
const string BG   = "RLL_BG";
const int    ROWS = 8;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpRisk <= 0.0)
      return INIT_PARAMETERS_INCORRECT;
   CreatePanel();
   EventSetTimer(1);
   Refresh();
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   if(reason == REASON_REMOVE || reason == REASON_CHARTCLOSE)
      ObjectsDeleteAll(0, PFX);
   else
      for(int i = ObjectsTotal(0) - 1; i >= 0; i--)
        {
         string n = ObjectName(0, i);
         if(StringFind(n, PFX) == 0 && n != SL)
            ObjectDelete(0, n);
        }
   ChartRedraw();
  }

//+------------------------------------------------------------------+
void OnTick()
  {
   Refresh();
  }

//+------------------------------------------------------------------+
void OnTimer()
  {
   Refresh();
  }

//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if((id == CHARTEVENT_OBJECT_DRAG || id == CHARTEVENT_OBJECT_CHANGE) && sparam == SL)
      Refresh();
  }

//+------------------------------------------------------------------+
void CreateLine(const string name, const double price, const color clr, const bool movable, const ENUM_LINE_STYLE style)
  {
   ObjectCreate(0, name, OBJ_HLINE, 0, 0, price);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_STYLE, style);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, movable ? 2 : 1);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, movable);
   ObjectSetInteger(0, name, OBJPROP_SELECTED, movable);
   ObjectSetInteger(0, name, OBJPROP_BACK, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, !movable);
   ObjectSetString(0, name, OBJPROP_TOOLTIP, movable ? "Drag me: stop loss" : "Take profit");
  }

//+------------------------------------------------------------------+
void CreatePanel()
  {
   int h = (InpFontSize + 8);
   ObjectCreate(0, BG, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   ObjectSetInteger(0, BG, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, BG, OBJPROP_XDISTANCE, 10);
   ObjectSetInteger(0, BG, OBJPROP_YDISTANCE, 20);
   ObjectSetInteger(0, BG, OBJPROP_XSIZE, 31 * InpFontSize);
   ObjectSetInteger(0, BG, OBJPROP_YSIZE, ROWS * h + 10);
   ObjectSetInteger(0, BG, OBJPROP_BGCOLOR, InpBack);
   ObjectSetInteger(0, BG, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, BG, OBJPROP_COLOR, InpSlColor);
   ObjectSetInteger(0, BG, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, BG, OBJPROP_HIDDEN, true);
   for(int i = 0; i < ROWS; i++)
     {
      string n = PFX + "T" + IntegerToString(i);
      ObjectCreate(0, n, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, n, OBJPROP_CORNER, InpCorner);
      ObjectSetInteger(0, n, OBJPROP_ANCHOR, Anchor());
      ObjectSetInteger(0, n, OBJPROP_XDISTANCE, 18);
      ObjectSetInteger(0, n, OBJPROP_YDISTANCE, 25 + i * h);
      ObjectSetInteger(0, n, OBJPROP_FONTSIZE, InpFontSize);
      ObjectSetInteger(0, n, OBJPROP_COLOR, InpText);
      ObjectSetString(0, n, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
     }
  }

//+------------------------------------------------------------------+
ENUM_ANCHOR_POINT Anchor()
  {
   switch(InpCorner)
     {
      case CORNER_RIGHT_UPPER: return ANCHOR_RIGHT_UPPER;
      case CORNER_LEFT_LOWER:  return ANCHOR_LEFT_LOWER;
      case CORNER_RIGHT_LOWER: return ANCHOR_RIGHT_LOWER;
      default:                 return ANCHOR_LEFT_UPPER;
     }
  }

//+------------------------------------------------------------------+
void Row(const int i, const string text, const color clr = clrNONE)
  {
   string n = PFX + "T" + IntegerToString(i);
   ObjectSetString(0, n, OBJPROP_TEXT, text == "" ? " " : text);
   ObjectSetInteger(0, n, OBJPROP_COLOR, clr == clrNONE ? InpText : clr);
  }

//+------------------------------------------------------------------+
double RiskMoney()
  {
   if(InpBase == RISK_MONEY)
      return InpRisk;
   double base = InpBase == RISK_EQUITY ? AccountInfoDouble(ACCOUNT_EQUITY) : AccountInfoDouble(ACCOUNT_BALANCE);
   return base * InpRisk / 100.0;
  }

//+------------------------------------------------------------------+
double FloorToStep(const double lots, const double step)
  {
   if(step <= 0.0)
      return lots;
   return MathFloor(lots / step + 1e-9) * step;
  }

//+------------------------------------------------------------------+
void Refresh()
  {
   int    digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   double point  = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   double sl     = NormalizeDouble(ObjectGetDouble(0, SL, OBJPROP_PRICE), digits);
   double bid    = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double ask    = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   if(bid <= 0.0 || ask <= 0.0)
      return;
   if(ObjectFind(0, SL) < 0)
     {
      CreateLine(SL, NormalizeDouble(bid * (1.0 - InpStartPct / 100.0), digits), InpSlColor, true, STYLE_SOLID);
      return;
     }

   bool   is_buy = sl < bid;
   double entry  = is_buy ? ask : bid;
   ENUM_ORDER_TYPE type = is_buy ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
   string ccy    = AccountInfoString(ACCOUNT_CURRENCY);

   double loss1 = 0.0;
   bool   close = MathAbs(entry - sl) < 2 * point;
   bool   calc  = !close && OrderCalcProfit(type, _Symbol, 1.0, entry, sl, loss1);
   if(close || !calc || loss1 >= 0.0)
     {
      for(int i = 0; i < ROWS; i++)
         Row(i, i == 0 ? (close ? "Move the SL line away from price" : "Waiting for prices from the server") : "");
      ObjectDelete(0, TP);
      ChartRedraw();
      return;
     }

   double vmin  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double vmax  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   double vstep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   int    vdig  = (int)MathMax(0, MathCeil(-MathLog10(vstep)));

   double money = RiskMoney();
   double raw   = money / -loss1;
   double lots  = MathMin(FloorToStep(raw, vstep), vmax);
   bool   small = lots < vmin;
   if(small)
      lots = vmin;
   double real   = -loss1 * lots;
   double margin = 0.0;
   if(!OrderCalcMargin(type, _Symbol, lots, entry, margin))
      margin = 0.0;
   double dist = MathAbs(entry - sl) / point;

   Row(0, StringFormat("%s  %s  risk %s", _Symbol, is_buy ? "BUY" : "SELL", RiskLabel()), is_buy ? clrDeepSkyBlue : clrTomato);
   Row(1, StringFormat("Entry %s   SL %s", DoubleToString(entry, digits), DoubleToString(sl, digits)));
   Row(2, StringFormat("Distance %.0f points", dist));
   Row(3, StringFormat("Lots %s", DoubleToString(lots, vdig)), small ? clrOrange : clrGold);
   string pct = InpBase == RISK_MONEY ? "" : StringFormat(" (%.2f%%)", 100.0 * real / AccountInfoDouble(InpBase == RISK_EQUITY ? ACCOUNT_EQUITY : ACCOUNT_BALANCE));
   Row(4, StringFormat("At risk %.2f %s%s", real, ccy, pct), small ? clrOrange : InpText);
   Row(5, small ? StringFormat("Min lot %s risks more than asked", DoubleToString(vmin, vdig)) : StringFormat("Loss per 1 lot %.2f %s", -loss1, ccy), small ? clrOrange : InpText);
   Row(6, StringFormat("Margin %.2f %s", margin, ccy));

   if(InpTargetR > 0.0)
     {
      double tp = NormalizeDouble(entry + (entry - sl) * InpTargetR, digits);
      double win = 0.0;
      if(!OrderCalcProfit(type, _Symbol, lots, entry, tp, win))
         win = 0.0;
      if(ObjectFind(0, TP) < 0)
         CreateLine(TP, tp, InpTpColor, false, STYLE_DASH);
      ObjectSetDouble(0, TP, OBJPROP_PRICE, tp);
      Row(7, StringFormat("TP %.1fR %s  +%.2f %s", InpTargetR, DoubleToString(tp, digits), win, ccy), InpTpColor);
     }
   else
     {
      ObjectDelete(0, TP);
      Row(7, "");
     }
   ChartRedraw();
  }

//+------------------------------------------------------------------+
string RiskLabel()
  {
   if(InpBase == RISK_MONEY)
      return StringFormat("%.2f %s", InpRisk, AccountInfoString(ACCOUNT_CURRENCY));
   return StringFormat("%.2f%% of %s", InpRisk, InpBase == RISK_EQUITY ? "equity" : "balance");
  }
//+------------------------------------------------------------------+

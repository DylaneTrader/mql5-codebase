//+------------------------------------------------------------------+
//|                                                 RiskLotPanel.mq5 |
//|  Calculates the position size for a given risk and stop distance |
//|  using the broker's own contract data (tick size and value), so  |
//|  works on forex, metals, indices and crypto alike.               |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Connect Funded - Jefry Rodriguez"
#property version   "1.00"
#property description "Position size calculator panel: lot for a given risk (% of balance, % of equity or fixed money) and stop-loss distance."
#property description "Uses the broker's tick size and tick value (loss side), so the result follows each symbol's contract specification and the account currency."
#property indicator_chart_window
#property indicator_plots 0

enum ENUM_RISK_MODE
  {
   RISK_PERCENT_BALANCE = 0, // % of balance
   RISK_PERCENT_EQUITY  = 1, // % of equity
   RISK_FIXED_MONEY     = 2  // fixed amount in account currency
  };

input ENUM_RISK_MODE InpRiskMode     = RISK_PERCENT_BALANCE; // Risk mode
input double         InpRiskValue    = 1.0;                  // Risk value (% or money)
input int            InpStopPoints   = 300;                  // Stop-loss distance (points)
input int            InpCorner       = CORNER_LEFT_UPPER;    // Panel corner (0-3)
input int            InpX            = 10;                   // X offset (pixels)
input int            InpY            = 20;                   // Y offset (pixels)
input color          InpTextColor    = clrWhite;             // Text colour
input color          InpBackColor    = C'25,30,40';          // Background colour

const string PFX = "RLP_";
const int    LINES = 7;

//+------------------------------------------------------------------+
//| Money lost by 1.0 lot if price moves 'points' against a BUY      |
//+------------------------------------------------------------------+
bool LossPerLot(const int points, double &loss)
  {
   double tickSize  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE_LOSS);
   if(tickValue <= 0.0)
      tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   if(tickSize <= 0.0 || tickValue <= 0.0 || points <= 0)
      return(false);
   loss = (points * _Point / tickSize) * tickValue;   // money lost by 1.0 lot
   return(loss > 0.0);
  }

//+------------------------------------------------------------------+
//| Round volume down to the broker step and clamp to min/max        |
//+------------------------------------------------------------------+
double NormalizeVolume(const double raw, bool &belowMin)
  {
   double vmin  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double vmax  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   double vstep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   belowMin = false;
   if(vstep <= 0.0)
      vstep = vmin;
   double v = MathFloor(raw / vstep) * vstep;
   if(v < vmin)
     {
      belowMin = true;
      v = vmin;
     }
   if(v > vmax)
      v = vmax;
   int digits = (int)MathMax(0, MathCeil(-MathLog10(vstep)));
   return(NormalizeDouble(v, digits));
  }

//+------------------------------------------------------------------+
void SetLine(const int i, const string text)
  {
   string name = PFX + "L" + IntegerToString(i);
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, InpCorner);
      ObjectSetInteger(0, name, OBJPROP_XDISTANCE, InpX + 8);
      ObjectSetInteger(0, name, OBJPROP_YDISTANCE, InpY + 6 + i * 16);
      ObjectSetInteger(0, name, OBJPROP_COLOR, InpTextColor);
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 9);
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   ObjectSetString(0, name, OBJPROP_TEXT, text == "" ? " " : text);
  }

//+------------------------------------------------------------------+
void CreateBackground()
  {
   string name = PFX + "BG";
   if(ObjectFind(0, name) >= 0)
      return;
   ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   ObjectSetInteger(0, name, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, InpX);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, InpY);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, 260);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, LINES * 16 + 12);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, InpBackColor);
   ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
  }

//+------------------------------------------------------------------+
void UpdatePanel()
  {
   string ccy = AccountInfoString(ACCOUNT_CURRENCY);
   double base = 0.0, riskMoney = 0.0;
   switch(InpRiskMode)
     {
      case RISK_PERCENT_BALANCE:
         base = AccountInfoDouble(ACCOUNT_BALANCE);
         riskMoney = base * InpRiskValue / 100.0;
         break;
      case RISK_PERCENT_EQUITY:
         base = AccountInfoDouble(ACCOUNT_EQUITY);
         riskMoney = base * InpRiskValue / 100.0;
         break;
      default:
         riskMoney = InpRiskValue;
     }

   double lossPerLot = 0.0;
   if(!LossPerLot(InpStopPoints, lossPerLot))
     {
      SetLine(0, "Risk Lot Panel - " + _Symbol);
      SetLine(1, "Waiting for prices / invalid SL...");
      for(int i = 2; i < LINES; i++)
         SetLine(i, "");
      return;
     }

   bool belowMin = false;
   double lot = NormalizeVolume(riskMoney / lossPerLot, belowMin);
   double realRisk = lot * lossPerLot;
   double spread = (double)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);

   SetLine(0, "Risk Lot Panel - " + _Symbol);
   SetLine(1, StringFormat("Risk target : %.2f %s", riskMoney, ccy));
   SetLine(2, StringFormat("Stop loss   : %d pts (%.*f)", InpStopPoints, _Digits, InpStopPoints * _Point));
   SetLine(3, StringFormat("Loss / lot  : %.2f %s", lossPerLot, ccy));
   SetLine(4, StringFormat("LOT         : %s", DoubleToString(lot, 2)));
   SetLine(5, StringFormat("Real risk   : %.2f %s", realRisk, ccy));
   SetLine(6, belowMin ? "WARNING: min lot exceeds risk" : StringFormat("Spread      : %.0f pts", spread));
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpStopPoints <= 0 || InpRiskValue <= 0.0)
     {
      Print("RiskLotPanel: stop distance and risk value must be positive.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   CreateBackground();
   UpdatePanel();
   EventSetTimer(1);
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0, PFX);
  }

//+------------------------------------------------------------------+
void OnTimer()
  {
   UpdatePanel();
   ChartRedraw();
  }

//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[], const double &high[],
                const double &low[], const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   return(rates_total);
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//|                                   ApexDesk_ATR_Risk_Lot_Sizer.mq5|
//|                               Copyright 2026, ApexDesk Quant     |
//|                             https://www.mql5.com/en/users/cmc233 |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, ApexDesk Quant"
#property link        "https://www.mql5.com/en/users/cmc233"
#property version     "1.00"
#property description "Zero-DLL ATR Volatility Stop-Loss & Exact Risk% Position Size Calculator HUD."
#property description "Computes broker-normalized lot sizes for 0.5%, 1.0%, and 2.0% equity risk across FX, Gold, Indices, and Crypto."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

enum ENUM_HUD_CORNER
{
   HUD_TOP_LEFT     = CORNER_LEFT_UPPER,
   HUD_TOP_RIGHT    = CORNER_RIGHT_UPPER,
   HUD_BOTTOM_LEFT  = CORNER_LEFT_LOWER,
   HUD_BOTTOM_RIGHT = CORNER_RIGHT_LOWER
};

enum ENUM_RISK_BASE
{
   RISK_BASE_EQUITY  = 0, // Account Equity
   RISK_BASE_BALANCE = 1  // Account Balance
};

//--- Inputs
input int             InpAtrPeriod     = 14;              // ATR Period
input double          InpSlAtrMult     = 1.5;             // Stop-Loss Distance (x ATR)
input double          InpTpAtrMult     = 3.0;             // Take-Profit Distance (x ATR)
input ENUM_RISK_BASE  InpRiskBase      = RISK_BASE_EQUITY;// Risk Calculation Base
input double          InpRiskTier1     = 0.5;             // Risk Tier 1 (%)
input double          InpRiskTier2     = 1.0;             // Risk Tier 2 (%)
input double          InpRiskTier3     = 2.0;             // Risk Tier 3 (%)
input ENUM_HUD_CORNER InpCorner        = HUD_TOP_LEFT;    // HUD Corner
input int             InpOffsetX       = 16;              // Horizontal Offset (px)
input int             InpOffsetY       = 28;              // Vertical Offset (px)
input color           InpBgColor       = C'14,18,28';     // Panel Background Color
input color           InpBorderColor   = C'212,175,55';   // Panel Border Color
input color           InpTextColor     = C'238,242,248';  // Primary Text Color
input color           InpAccentColor   = C'52,211,153';   // Highlight Accent Color

//--- Globals
int      g_atrHandle = INVALID_HANDLE;
string   g_prefix    = "ADQ_ATRSIZER_";
double   g_dpiScale  = 1.0;

//+------------------------------------------------------------------+
//| Helper: Normalize lot size to broker step / min / max            |
//+------------------------------------------------------------------+
double NormalizeLotSize(const string sym, double rawLots)
{
   double minLot  = SymbolInfoDouble(sym, SYMBOL_VOLUME_MIN);
   double maxLot  = SymbolInfoDouble(sym, SYMBOL_VOLUME_MAX);
   double lotStep = SymbolInfoDouble(sym, SYMBOL_VOLUME_STEP);
   if(lotStep <= 0.0) lotStep = 0.01;
   if(rawLots < minLot) return 0.0;
   double steps = MathFloor(rawLots / lotStep + 1e-9);
   double norm  = steps * lotStep;
   if(norm > maxLot) norm = maxLot;
   return NormalizeDouble(norm, 3);
}

//+------------------------------------------------------------------+
//| Helper: Calculate exact risk-normalized lot size for SL distance |
//+------------------------------------------------------------------+
double CalcRiskLots(const string sym, const double riskPct, const double slPriceDist, double &riskMoneyOut)
{
   double baseCapital = (InpRiskBase == RISK_BASE_EQUITY)
                        ? AccountInfoDouble(ACCOUNT_EQUITY)
                        : AccountInfoDouble(ACCOUNT_BALANCE);
   riskMoneyOut = baseCapital * (riskPct / 100.0);
   if(riskMoneyOut <= 0.0 || slPriceDist <= 0.0)
      return 0.0;

   double tickSize  = SymbolInfoDouble(sym, SYMBOL_TRADE_TICK_SIZE);
   double tickValue = SymbolInfoDouble(sym, SYMBOL_TRADE_TICK_VALUE_LOSS);
   if(tickValue <= 0.0)
      tickValue = SymbolInfoDouble(sym, SYMBOL_TRADE_TICK_VALUE);
   if(tickSize <= 0.0 || tickValue <= 0.0)
      return 0.0;

   double lossPerLot = (slPriceDist / tickSize) * tickValue;
   if(lossPerLot <= 0.0)
      return 0.0;

   return NormalizeLotSize(sym, riskMoneyOut / lossPerLot);
}

//+------------------------------------------------------------------+
//| Helper: Create or update rectangle label                         |
//+------------------------------------------------------------------+
void SetRect(const string name, const int x, const int y, const int w, const int h,
             const color bg, const color border)
{
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   }
   ObjectSetInteger(0, name, OBJPROP_CORNER, (ENUM_BASE_CORNER)InpCorner);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, bg);
   ObjectSetInteger(0, name, OBJPROP_COLOR, border);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
}

//+------------------------------------------------------------------+
//| Helper: Create or update text label                              |
//+------------------------------------------------------------------+
void SetLabel(const string name, const int x, const int y, const string text,
              const int fontSize, const color col, const string fontName = "Consolas")
{
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   }
   ENUM_ANCHOR_POINT anchor = ANCHOR_LEFT_UPPER;
   if(InpCorner == HUD_TOP_RIGHT)    anchor = ANCHOR_RIGHT_UPPER;
   if(InpCorner == HUD_BOTTOM_LEFT)  anchor = ANCHOR_LEFT_LOWER;
   if(InpCorner == HUD_BOTTOM_RIGHT) anchor = ANCHOR_RIGHT_LOWER;

   ObjectSetInteger(0, name, OBJPROP_CORNER, (ENUM_BASE_CORNER)InpCorner);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetString(0, name, OBJPROP_FONT, fontName);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, fontSize);
   ObjectSetInteger(0, name, OBJPROP_COLOR, col);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
}

//+------------------------------------------------------------------+
//| Draw / Refresh HUD                                               |
//+------------------------------------------------------------------+
void UpdateHUD()
{
   double atrBuf[1];
   if(g_atrHandle == INVALID_HANDLE || CopyBuffer(g_atrHandle, 0, 0, 1, atrBuf) <= 0)
      return;

   double atrVal = atrBuf[0];
   double pt     = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   int    digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   if(pt <= 0.0 || atrVal <= 0.0)
      return;

   double slDist   = atrVal * InpSlAtrMult;
   double tpDist   = atrVal * InpTpAtrMult;
   double slPts    = slDist / pt;
   double tpPts    = tpDist / pt;
   long   spread   = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   double spAtrPct = (spread * pt / atrVal) * 100.0;
   double rrRatio  = (InpSlAtrMult > 0.0) ? (InpTpAtrMult / InpSlAtrMult) : 0.0;
   string acctCcy  = AccountInfoString(ACCOUNT_CURRENCY);

   double r1Money = 0.0, r2Money = 0.0, r3Money = 0.0;
   double lot1 = CalcRiskLots(_Symbol, InpRiskTier1, slDist, r1Money);
   double lot2 = CalcRiskLots(_Symbol, InpRiskTier2, slDist, r2Money);
   double lot3 = CalcRiskLots(_Symbol, InpRiskTier3, slDist, r3Money);

   int panelW = (int)MathRound(332 * g_dpiScale);
   int panelH = (int)MathRound(206 * g_dpiScale);
   int padX   = (int)MathRound(12 * g_dpiScale);
   int rowH   = (int)MathRound(21 * g_dpiScale);
   int x0     = InpOffsetX;
   int y0     = InpOffsetY;

   bool rightAligned  = (InpCorner == HUD_TOP_RIGHT || InpCorner == HUD_BOTTOM_RIGHT);
   bool bottomAligned = (InpCorner == HUD_BOTTOM_LEFT || InpCorner == HUD_BOTTOM_RIGHT);

   int rectX = rightAligned  ? (x0 + panelW) : x0;
   int rectY = bottomAligned ? (y0 + panelH) : y0;
   SetRect(g_prefix + "BG", rectX, rectY, panelW, panelH, InpBgColor, InpBorderColor);

   string lines[8];
   color  cols[8];

   lines[0] = StringFormat("ATR RISK LOT SIZER | %s", _Symbol);
   cols[0]  = InpBorderColor;

   lines[1] = StringFormat("ATR(%d): %s  |  Spread: %d pts (%.1f%%)",
                           InpAtrPeriod, DoubleToString(atrVal, digits), (int)spread, spAtrPct);
   cols[1]  = InpTextColor;

   lines[2] = StringFormat("SL %.2fx: %.0f pts  |  TP %.2fx: %.0f pts (1:%.1f)",
                           InpSlAtrMult, slPts, InpTpAtrMult, tpPts, rrRatio);
   cols[2]  = C'156,168,188';

   lines[3] = "-------------------------------------------";
   cols[3]  = C'60,72,96';

   lines[4] = StringFormat("Risk %4.1f%% (%7.1f %s) -> %6.2f lots", InpRiskTier1, r1Money, acctCcy, lot1);
   cols[4]  = InpAccentColor;

   lines[5] = StringFormat("Risk %4.1f%% (%7.1f %s) -> %6.2f lots", InpRiskTier2, r2Money, acctCcy, lot2);
   cols[5]  = InpAccentColor;

   lines[6] = StringFormat("Risk %4.1f%% (%7.1f %s) -> %6.2f lots", InpRiskTier3, r3Money, acctCcy, lot3);
   cols[6]  = C'242,217,150';

   lines[7] = StringFormat("Base: %s %.2f %s | Zero-DLL",
                           (InpRiskBase == RISK_BASE_EQUITY ? "Equity" : "Balance"),
                           (InpRiskBase == RISK_BASE_EQUITY ? AccountInfoDouble(ACCOUNT_EQUITY)
                                                            : AccountInfoDouble(ACCOUNT_BALANCE)),
                           acctCcy);
   cols[7]  = C'130,145,170';

   int tx = rightAligned ? (x0 + padX) : (x0 + padX);
   for(int i = 0; i < 8; i++)
   {
      int ly = bottomAligned
               ? (y0 + panelH - (int)MathRound(14 * g_dpiScale) - i * rowH)
               : (y0 + (int)MathRound(12 * g_dpiScale) + i * rowH);
      int fSize = (i == 0) ? 9 : 8;
      SetLabel(g_prefix + "L" + IntegerToString(i), tx, ly, lines[i], fSize, cols[i]);
   }
   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
   if(InpAtrPeriod < 1 || InpSlAtrMult <= 0.0)
      return INIT_PARAMETERS_INCORRECT;

   int dpi = (int)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   if(dpi > 0) g_dpiScale = MathMax(1.0, MathMin(2.0, (double)dpi / 96.0));

   g_atrHandle = iATR(_Symbol, _Period, InpAtrPeriod);
   if(g_atrHandle == INVALID_HANDLE)
      return INIT_FAILED;

   EventSetTimer(1);
   UpdateHUD();
   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   EventKillTimer();
   if(g_atrHandle != INVALID_HANDLE)
      IndicatorRelease(g_atrHandle);
   ObjectsDeleteAll(0, g_prefix);
   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| Timer update (handles weekend / quiet sessions cleanly)          |
//+------------------------------------------------------------------+
void OnTimer()
{
   UpdateHUD();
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
   UpdateHUD();
   return rates_total;
}
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//|                                            RiskLotCalculator.mq5 |
//|                                         Alfredo Sebastián Robles |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
//| Calculadora de lote por riesgo.                                  |
//| Arrastra la línea roja (SL) en el gráfico y el panel te dice     |
//| cuántos lotes abrir para arriesgar exactamente el % elegido.     |
//| SL debajo del precio = COMPRA. SL encima del precio = VENTA.     |
//| No abre ni cierra operaciones: solo calcula.                     |
//+------------------------------------------------------------------+
#property copyright   "Alfredo Sebastián Robles"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Risk-based lot size calculator / Calculadora de lote por riesgo."
#property description "Drag the red SL line: the panel shows the lot size that risks exactly"
#property description "the % of your balance you choose. Works on forex, gold and indices."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//--- idioma del panel
enum ENUM_PANEL_LANG
  {
   PANEL_LANG_ES = 0, // Español
   PANEL_LANG_EN = 1  // English
  };

//--- parámetros de entrada
input ENUM_PANEL_LANG InpLang            = PANEL_LANG_ES; // Idioma / Language
input double          InpRiskPercent     = 1.0;           // Riesgo por operación % / Risk per trade %
input bool            InpUseEquity       = false;         // Calcular con Equity / Use equity instead of balance
input int             InpDefaultSLPoints = 300;           // Distancia inicial del SL (puntos) / Initial SL distance (points)
input int             InpPanelX          = 10;            // Panel: posición X / Panel X
input int             InpPanelY          = 30;            // Panel: posición Y / Panel Y
input int             InpFontSize        = 10;            // Tamaño de letra / Font size
input color           InpTextColor       = clrWhite;      // Color del texto / Text color
input color           InpLotColor        = clrGold;       // Color del lote / Lot color
input color           InpBgColor         = C'25,25,25';   // Fondo del panel / Panel background
input color           InpLineColor       = clrRed;        // Color de la línea SL / SL line color

//--- nombres de los objetos del gráfico
#define PANEL_PREFIX "RLC_P_"
#define SL_LINE      "RLC_SL"
#define PANEL_LINES  7

//--- tamaño del panel en píxeles (se calcula en OnInit)
int g_lineHeight = 20;
int g_panelWidth = 300;

//+------------------------------------------------------------------+
//| Inicio del indicador                                             |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpRiskPercent <= 0.0 || InpRiskPercent > 100.0)
     {
      Print(Tr("El riesgo debe estar entre 0 y 100 %.", "Risk must be between 0 and 100 %."));
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpDefaultSLPoints <= 0 || InpFontSize < 6)
     {
      Print(Tr("Revisa la distancia del SL y el tamaño de letra.", "Check the SL distance and the font size."));
      return(INIT_PARAMETERS_INCORRECT);
     }
   IndicatorSetString(INDICATOR_SHORTNAME, "RiskLotCalculator");
   CalcPanelSize();
   CreatePanel();
   CheckSLLine();
   UpdatePanel();
   ChartRedraw();
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Al quitar el indicador                                           |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, PANEL_PREFIX);
//--- la línea SL se conserva si solo cambias de temporalidad o de parámetros
   if(reason != REASON_CHARTCHANGE && reason != REASON_PARAMETERS && reason != REASON_RECOMPILE)
      ObjectDelete(0, SL_LINE);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Se ejecuta con cada tick: actualiza el panel                     |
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
   if(ObjectFind(0, SL_LINE) < 0)
      CheckSLLine();
   UpdatePanel();
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Cuando el usuario mueve la línea SL, recalculamos al instante    |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
  {
   if((id == CHARTEVENT_OBJECT_DRAG || id == CHARTEVENT_OBJECT_CHANGE) && sparam == SL_LINE)
     {
      UpdatePanel();
      ChartRedraw();
     }
  }

//+------------------------------------------------------------------+
//| Devuelve el texto en el idioma elegido                           |
//+------------------------------------------------------------------+
string Tr(const string es, const string en)
  {
   return(InpLang == PANEL_LANG_ES ? es : en);
  }

//+------------------------------------------------------------------+
//| Lee Bid y Ask actuales                                           |
//+------------------------------------------------------------------+
bool GetPrices(double &bid, double &ask)
  {
   MqlTick tick;
   if(!SymbolInfoTick(_Symbol, tick))
      return(false);
   bid = tick.bid;
   ask = tick.ask;
   return(bid > 0.0 && ask > 0.0);
  }

//+------------------------------------------------------------------+
//| Cantidad de decimales del lote según el paso del bróker          |
//+------------------------------------------------------------------+
int LotDigits()
  {
   double step = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   if(step <= 0.0)
      step = 0.01;
   int digits = 0;
   while(digits < 8 && MathAbs(step - MathRound(step)) > 1e-8)
     {
      step *= 10.0;
      digits++;
     }
   return(digits);
  }

//+------------------------------------------------------------------+
//| Crea la línea SL o la reubica si quedó muy lejos del precio      |
//+------------------------------------------------------------------+
void CheckSLLine()
  {
   double bid = 0.0, ask = 0.0;
   if(!GetPrices(bid, ask))
      return;
   double defaultSL = NormalizeDouble(bid - InpDefaultSLPoints * _Point, _Digits);
   if(ObjectFind(0, SL_LINE) >= 0)
     {
      //--- por ejemplo, si cambiaste de símbolo y la línea quedó en otro precio
      double price = ObjectGetDouble(0, SL_LINE, OBJPROP_PRICE);
      if(price <= 0.0 || MathAbs(price - bid) > bid * 0.2)
         ObjectSetDouble(0, SL_LINE, OBJPROP_PRICE, defaultSL);
     }
   else
     {
      if(!ObjectCreate(0, SL_LINE, OBJ_HLINE, 0, 0, defaultSL))
         return;
      ObjectSetInteger(0, SL_LINE, OBJPROP_SELECTED, true);
     }
   ObjectSetInteger(0, SL_LINE, OBJPROP_COLOR, InpLineColor);
   ObjectSetInteger(0, SL_LINE, OBJPROP_STYLE, STYLE_DASH);
   ObjectSetInteger(0, SL_LINE, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, SL_LINE, OBJPROP_SELECTABLE, true);
   ObjectSetString(0, SL_LINE, OBJPROP_TOOLTIP, Tr("Arrastra esta línea a tu Stop Loss", "Drag this line to your Stop Loss"));
  }

//+------------------------------------------------------------------+
//| Cálculo principal del lote                                       |
//+------------------------------------------------------------------+
bool CalculateLot(bool &isBuy, double &slPoints, double &riskMoney,
                  double &lot, double &realRisk, bool &belowMin)
  {
   belowMin = false;
   if(ObjectFind(0, SL_LINE) < 0)
      return(false);
   double bid = 0.0, ask = 0.0;
   if(!GetPrices(bid, ask))
      return(false);
   double slPrice = ObjectGetDouble(0, SL_LINE, OBJPROP_PRICE);
//--- SL debajo del precio = compra (entra al Ask), SL encima = venta (entra al Bid)
   isBuy = (slPrice < bid);
   double entry    = isBuy ? ask : bid;
   double distance = MathAbs(entry - slPrice);
   if(distance < _Point)
      return(false);
   slPoints = distance / _Point;
//--- dinero que estás dispuesto a perder en esta operación
   double capital = InpUseEquity ? AccountInfoDouble(ACCOUNT_EQUITY) : AccountInfoDouble(ACCOUNT_BALANCE);
   riskMoney = capital * InpRiskPercent / 100.0;
//--- cuánto se pierde con 1 lote si el precio toca el SL
   double tickSize  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE_LOSS);
   if(tickValue <= 0.0)
      tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   if(tickSize <= 0.0 || tickValue <= 0.0)
      return(false);
   double lossPerLot = distance / tickSize * tickValue;
   if(lossPerLot <= 0.0)
      return(false);
//--- lote redondeado hacia abajo (nunca arriesga más de lo elegido)
   double step   = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   double minLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double maxLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   if(step <= 0.0)
      step = 0.01;
   lot = MathFloor(riskMoney / lossPerLot / step + 1e-9) * step;
   if(lot < minLot)
     {
      lot      = minLot;
      belowMin = true;
     }
   if(maxLot > 0.0 && lot > maxLot)
      lot = maxLot;
   lot      = NormalizeDouble(lot, LotDigits());
   realRisk = lossPerLot * lot;
   return(true);
  }

//+------------------------------------------------------------------+
//| Tamaño del panel según la letra y la resolución de la pantalla   |
//+------------------------------------------------------------------+
void CalcPanelSize()
  {
   double dpi = (double)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   if(dpi <= 0.0)
      dpi = 96.0;
   double em = InpFontSize * dpi / 72.0;   // alto de la letra en píxeles
   g_lineHeight = (int)MathRound(em * 1.5);
   g_panelWidth = (int)MathRound(em * 0.6 * 40.0) + 16;
  }

//+------------------------------------------------------------------+
//| Crea el fondo y las líneas de texto del panel                    |
//+------------------------------------------------------------------+
void CreatePanel()
  {
   string bg = PANEL_PREFIX + "BG";
   if(ObjectFind(0, bg) < 0)
      ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   ObjectSetInteger(0, bg, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(0, bg, OBJPROP_XDISTANCE, InpPanelX);
   ObjectSetInteger(0, bg, OBJPROP_YDISTANCE, InpPanelY);
   ObjectSetInteger(0, bg, OBJPROP_XSIZE, g_panelWidth);
   ObjectSetInteger(0, bg, OBJPROP_YSIZE, g_lineHeight * PANEL_LINES + g_lineHeight / 2);
   ObjectSetInteger(0, bg, OBJPROP_BGCOLOR, InpBgColor);
   ObjectSetInteger(0, bg, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, bg, OBJPROP_COLOR, clrDimGray);
   ObjectSetInteger(0, bg, OBJPROP_BACK, false);
   ObjectSetInteger(0, bg, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, bg, OBJPROP_HIDDEN, true);
   for(int i = 0; i < PANEL_LINES; i++)
     {
      string name = PANEL_PREFIX + IntegerToString(i);
      if(ObjectFind(0, name) < 0)
         ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_XDISTANCE, InpPanelX + 8);
      ObjectSetInteger(0, name, OBJPROP_YDISTANCE, InpPanelY + g_lineHeight / 4 + i * g_lineHeight);
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpFontSize);
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, name, OBJPROP_COLOR, InpTextColor);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetString(0, name, OBJPROP_TEXT, " ");
     }
  }

//+------------------------------------------------------------------+
//| Cambia el texto y el color de una línea del panel                |
//+------------------------------------------------------------------+
void SetLine(const int index, const string text, const color clr)
  {
   string name = PANEL_PREFIX + IntegerToString(index);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
  }

//+------------------------------------------------------------------+
//| Actualiza todo lo que muestra el panel                           |
//+------------------------------------------------------------------+
void UpdatePanel()
  {
   string cur      = AccountInfoString(ACCOUNT_CURRENCY);
   bool   isBuy    = false;
   bool   belowMin = false;
   double slPoints = 0.0, riskMoney = 0.0, lot = 0.0, realRisk = 0.0;

   SetLine(0, Tr("CALCULADORA DE LOTE  ", "LOT SIZE CALCULATOR  ") + _Symbol, InpTextColor);
   if(!CalculateLot(isBuy, slPoints, riskMoney, lot, realRisk, belowMin))
     {
      SetLine(1, Tr("Esperando precio o mueve la línea SL", "Waiting for price or move the SL line"), clrOrange);
      for(int i = 2; i < PANEL_LINES; i++)
         SetLine(i, " ", InpTextColor);
      return;
     }
   string capitalName = InpUseEquity ? "Equity" : "Balance";
   double capital     = InpUseEquity ? AccountInfoDouble(ACCOUNT_EQUITY) : AccountInfoDouble(ACCOUNT_BALANCE);
   string lotText     = DoubleToString(lot, LotDigits());

   SetLine(1, Tr("Dirección: ", "Direction: ") + (isBuy ? Tr("COMPRA", "BUY") : Tr("VENTA", "SELL")),
           isBuy ? clrDodgerBlue : clrTomato);
   SetLine(2, capitalName + ": " + DoubleToString(capital, 2) + " " + cur, InpTextColor);
   SetLine(3, Tr("Riesgo: ", "Risk: ") + DoubleToString(InpRiskPercent, 2) + "% = "
           + DoubleToString(riskMoney, 2) + " " + cur, InpTextColor);
   SetLine(4, "SL: " + DoubleToString(slPoints, 0) + Tr(" puntos", " points"), InpTextColor);
   SetLine(5, Tr("LOTE: ", "LOT: ") + lotText, InpLotColor);
   if(belowMin)
      SetLine(6, Tr("Lote mínimo! Riesgo real: ", "Min lot! Real risk: ")
              + DoubleToString(realRisk, 2) + " " + cur, clrOrange);
   else
      SetLine(6, Tr("Riesgo real: ", "Real risk: ") + DoubleToString(realRisk, 2) + " " + cur, InpTextColor);

//--- el lote también aparece junto a la línea (si tienes activadas las descripciones de objetos)
   ObjectSetString(0, SL_LINE, OBJPROP_TEXT, "SL  " + Tr("lote ", "lot ") + lotText);
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//|                                                  WolfeWaves.mq5  |
//|                                Copyright 2026, Sebastián Robles  |
//+------------------------------------------------------------------+
//| Indicador de Ondas de Wolfe (Bill Wolfe) para MetaTrader 5.      |
//|                                                                  |
//| Reglas (alcista; la bajista es el espejo):                       |
//|  1. Puntos 1-3-5 son pisos y 2-4 son techos, en ese orden.       |
//|  2. El punto 3 queda por debajo del punto 1.                     |
//|  3. El punto 4 queda por debajo del punto 2.                     |
//|  4. (Clásica) El punto 4 sube por encima del punto 1.            |
//|  5. El punto 5 rompe la línea 1-3 (sobreextensión).              |
//|  6. Las líneas 1-3 y 2-4 convergen (forman una cuña).            |
//|  7. El punto 5 cae en la "zona dulce": entre la línea 1-3 y una  |
//|     paralela a la línea 2-4 trazada desde el punto 3.            |
//|  8. (Bulkowski) Ningún techo supera al punto 4 entre los puntos  |
//|     3 y 5, y ningún piso queda bajo el punto 3 entre 2 y 4.      |
//|  9. (Opcional) Simetría de tiempo entre las ondas.               |
//|                                                                  |
//| Objetivo (EPA): línea 1-4 proyectada.                            |
//| Tiempo estimado (ETA): cruce de las líneas 1-3 y 2-4.            |
//| Stop: más allá del extremo del punto 5.                          |
//|                                                                  |
//| No repinta: un giro solo se confirma cuando cierran InpDepth     |
//| velas a su derecha, y la señal se marca en esa vela.             |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Sebastián Robles"
#property version     "1.00"
#property description "Detecta y dibuja Ondas de Wolfe alcistas y bajistas con todas sus reglas."
#property description "No repinta: cada patrón se confirma solo con velas cerradas."
#property description "Incluye línea objetivo 1-4 (EPA), tiempo estimado (ETA), stop, resultados y alertas."

#property indicator_chart_window
#property indicator_buffers 4
#property indicator_plots   4

#property indicator_label1  "Wolfe Compra"
#property indicator_type1   DRAW_ARROW
#property indicator_color1  clrDodgerBlue
#property indicator_width1  2

#property indicator_label2  "Wolfe Venta"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  clrTomato
#property indicator_width2  2

#property indicator_label3  "Wolfe Objetivo EPA"
#property indicator_type3   DRAW_NONE

#property indicator_label4  "Wolfe Stop"
#property indicator_type4   DRAW_NONE

#define WW_PREFIX "WWAVE_"

enum ENUM_WW_DIRECTION
{
   WW_BOTH = 0,   // Alcistas y bajistas
   WW_BULL = 1,   // Solo alcistas
   WW_BEAR = 2    // Solo bajistas
};

//--- Entradas
input group "=== Detección de giros ==="
input int               InpDepth               = 5;             // Velas a cada lado para confirmar un giro
input double            InpMinSwingATR         = 0.0;           // Tamaño mínimo de onda en ATR (0 = sin filtro)
input int               InpATRPeriod           = 14;            // Período del ATR del filtro
input int               InpHistoryBars         = 3000;          // Velas de historial a analizar

input group "=== Reglas de la Onda de Wolfe ==="
input ENUM_WW_DIRECTION InpDirection           = WW_BOTH;       // Patrones a buscar
input bool              InpRequire4Over1       = true;          // Punto 4 entra en el rango de la onda 1 (clásica)
input bool              InpRequireConvergence  = true;          // Las líneas 1-3 y 2-4 deben converger
input bool              InpRequireSweetZone    = true;          // Punto 5 dentro de la zona dulce
input bool              InpRequireClean        = true;          // Patrón limpio (reglas de Bulkowski)
input bool              InpRequireTimeSymmetry = false;         // Exigir simetría de tiempo
input double            InpSymmetryTolerance   = 1.0;           // Tolerancia de simetría (1.0 = una onda puede durar hasta el doble)
input int               InpMaxPatternBars      = 300;           // Máximo de velas entre el punto 1 y el punto 5

input group "=== Dibujo ==="
input bool              InpShowForming         = true;          // Mostrar patrón en formación (zona del punto 5)
input bool              InpShowResults         = true;          // Marcar resultado (objetivo o stop)
input bool              InpShowStats           = true;          // Mostrar estadísticas
input int               InpMaxPatternsDrawn    = 30;            // Máximo de patrones dibujados
input color             InpBullColor           = clrDodgerBlue; // Color alcista
input color             InpBearColor           = clrTomato;     // Color bajista
input color             InpTargetColor         = clrGold;       // Color de la línea objetivo 1-4
input color             InpStopColor           = clrGray;       // Color del stop
input color             InpTextColor           = clrGray;       // Color del panel de estadísticas
input int               InpLineWidth           = 2;             // Grosor de las ondas
input int               InpFontSize            = 9;             // Tamaño de letra

input group "=== Alertas ==="
input bool              InpAlertPopup          = true;          // Ventana emergente
input bool              InpAlertSound          = false;         // Sonido
input string            InpSoundFile           = "alert.wav";   // Archivo de sonido
input bool              InpAlertPush           = false;         // Notificación al celular
input bool              InpAlertEmail          = false;         // Correo electrónico
input bool              InpAlertForming        = true;          // Avisar cuando el precio llega a la zona del punto 5

//--- Buffers (los puede leer un EA con iCustom)
double BuyBuffer[];
double SellBuffer[];
double TargetBuffer[];
double StopBuffer[];

//--- Estructuras
struct WWPivot
{
   int    x;       // índice de la vela (0 = la más antigua)
   double price;
   int    type;    // 1 = techo, -1 = piso
};

struct WWPattern
{
   int    id;
   int    dir;        // 1 = alcista, -1 = bajista
   int    x[5];
   double p[5];
   int    xConf;      // vela de confirmación (entrada)
   int    xETA;       // -1 si las líneas no convergen
   int    xEnd;       // hasta dónde se proyecta la línea objetivo
   int    xExpire;    // vela en la que vence el patrón
   double epa;        // precio objetivo en xEnd
   double stop;
   int    status;     // 0 activo, 1 objetivo, -1 stop, 2 vencido, 3 sin entrada
   int    xResult;
};

//--- Estado
WWPivot   g_zz[];
int       g_zzCount           = 0;
WWPattern g_pat[];
int       g_patCount          = 0;
int       g_nextId            = 0;
int       g_lastProcessed     = -1;
datetime  g_lastProcessedTime = 0;
bool      g_historyDone       = false;

//--- Patrón en formación (puntos 1-4 listos, esperando el 5)
bool      g_fValid     = false;
int       g_fDir       = 0;
int       g_fX[4];
double    g_fP[4];
int       g_fZoneEnd   = 0;
bool      g_fConverge  = false;
int       g_fAlertedX4 = -1;

//+------------------------------------------------------------------+
int OnInit()
{
   if(InpDepth < 1 || InpHistoryBars < 100 || InpMaxPatternBars < 10 ||
      InpSymmetryTolerance < 0.0 || InpATRPeriod < 1 || InpMinSwingATR < 0.0)
   {
      Print("Ondas de Wolfe: parámetros inválidos.");
      return INIT_PARAMETERS_INCORRECT;
   }

   SetIndexBuffer(0, BuyBuffer,    INDICATOR_DATA);
   SetIndexBuffer(1, SellBuffer,   INDICATOR_DATA);
   SetIndexBuffer(2, TargetBuffer, INDICATOR_DATA);
   SetIndexBuffer(3, StopBuffer,   INDICATOR_DATA);

   ArraySetAsSeries(BuyBuffer,    false);
   ArraySetAsSeries(SellBuffer,   false);
   ArraySetAsSeries(TargetBuffer, false);
   ArraySetAsSeries(StopBuffer,   false);

   PlotIndexSetInteger(0, PLOT_ARROW, 233);
   PlotIndexSetInteger(1, PLOT_ARROW, 234);
   PlotIndexSetInteger(0, PLOT_ARROW_SHIFT, 12);
   PlotIndexSetInteger(1, PLOT_ARROW_SHIFT, -12);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, InpBullColor);
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, InpBearColor);
   for(int k = 0; k < 4; k++)
      PlotIndexSetDouble(k, PLOT_EMPTY_VALUE, EMPTY_VALUE);

   IndicatorSetString(INDICATOR_SHORTNAME, "Ondas de Wolfe");
   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);

   ResetState();
   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   ObjectsDeleteAll(0, WW_PREFIX);
   ChartRedraw(0);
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
   if(rates_total < 2 * InpDepth + 10)
      return 0;

   //--- ¿cambió el historial? (nuevas velas antiguas, recorte del gráfico, etc.)
   bool reset = (prev_calculated == 0);
   if(!reset && g_lastProcessed >= 0)
   {
      if(g_lastProcessed >= rates_total || time[g_lastProcessed] != g_lastProcessedTime)
         reset = true;
   }

   if(reset)
   {
      ResetState();
      ArrayInitialize(BuyBuffer,    EMPTY_VALUE);
      ArrayInitialize(SellBuffer,   EMPTY_VALUE);
      ArrayInitialize(TargetBuffer, EMPTY_VALUE);
      ArrayInitialize(StopBuffer,   EMPTY_VALUE);
   }
   else
   {
      for(int k = prev_calculated; k < rates_total; k++)
      {
         BuyBuffer[k]    = EMPTY_VALUE;
         SellBuffer[k]   = EMPTY_VALUE;
         TargetBuffer[k] = EMPTY_VALUE;
         StopBuffer[k]   = EMPTY_VALUE;
      }
   }

   //--- se procesan solo velas cerradas: así no hay repintado
   int lastClosed = rates_total - 2;
   int startC;
   if(g_lastProcessed < 0)
      startC = (int)MathMax(2 * InpDepth, rates_total - 1 - InpHistoryBars);
   else
      startC = g_lastProcessed + 1;

   bool changed = false;
   for(int c = startC; c <= lastClosed; c++)
   {
      ProcessBar(c, high, low, close);
      changed = true;
   }

   if(changed)
   {
      g_lastProcessed     = lastClosed;
      g_lastProcessedTime = time[lastClosed];
      UpdateForming(rates_total, high, low);
      RedrawAll(time, rates_total);
   }

   g_historyDone = true;
   CheckFormingAlert(rates_total, high, low);

   return rates_total;
}

//+------------------------------------------------------------------+
//| Lógica principal                                                 |
//+------------------------------------------------------------------+
void ResetState()
{
   ArrayFree(g_zz);
   ArrayFree(g_pat);
   g_zzCount           = 0;
   g_patCount          = 0;
   g_nextId            = 0;
   g_lastProcessed     = -1;
   g_lastProcessedTime = 0;
   g_historyDone       = false;
   g_fValid            = false;
   g_fAlertedX4        = -1;
}

//--- Procesa una vela cerrada c
void ProcessBar(const int c, const double &high[], const double &low[], const double &close[])
{
   //--- 1) resultados de los patrones activos con esta vela
   UpdateOutcomes(c, high, low);

   //--- 2) ¿se confirma un giro en la vela c - Depth?
   int i = c - InpDepth;
   if(i - InpDepth < 0)
      return;

   bool ph = IsPivotHigh(high, i, InpDepth);
   bool pl = IsPivotLow(low, i, InpDepth);
   if(!ph && !pl)
      return;

   //--- vela externa (techo y piso a la vez): se queda el que corresponde
   if(ph && pl)
   {
      if(g_zzCount > 0 && g_zz[g_zzCount - 1].type == 1)
      {
         if(high[i] > g_zz[g_zzCount - 1].price) pl = false;
         else                                    ph = false;
      }
      else if(g_zzCount > 0)
      {
         if(low[i] < g_zz[g_zzCount - 1].price) ph = false;
         else                                   pl = false;
      }
      else
         pl = false;
   }

   double minSize = 0.0;
   if(InpMinSwingATR > 0.0)
      minSize = InpMinSwingATR * AverageRange(i, high, low, close);

   int res = ph ? AddPivot(i, high[i], 1, minSize) : AddPivot(i, low[i], -1, minSize);
   if(res > 0)
      CheckNewPattern(c, high, low, close);
}

//--- Agrega un giro al zigzag. Devuelve 0 = nada, 1 = agregado, 2 = reemplazó al último
int AddPivot(const int x, const double price, const int type, const double minSize)
{
   if(g_zzCount > 0)
   {
      int last = g_zzCount - 1;
      if(g_zz[last].type == type)
      {
         bool moreExtreme = (type == 1) ? (price > g_zz[last].price) : (price < g_zz[last].price);
         if(!moreExtreme)
            return 0;
         g_zz[last].x     = x;
         g_zz[last].price = price;
         return 2;
      }
      //--- un piso debe estar debajo del último techo y viceversa
      if(type == -1 && price >= g_zz[last].price) return 0;
      if(type ==  1 && price <= g_zz[last].price) return 0;
      if(minSize > 0.0 && MathAbs(price - g_zz[last].price) < minSize) return 0;
   }

   ArrayResize(g_zz, g_zzCount + 1, 512);
   g_zz[g_zzCount].x     = x;
   g_zz[g_zzCount].price = price;
   g_zz[g_zzCount].type  = type;
   g_zzCount++;
   return 1;
}

//--- Revisa si los últimos 5 giros forman una Onda de Wolfe válida
void CheckNewPattern(const int c, const double &high[], const double &low[], const double &close[])
{
   if(g_zzCount < 5)
      return;

   int    x[5];
   double pr[5];
   for(int k = 0; k < 5; k++)
   {
      x[k]  = g_zz[g_zzCount - 5 + k].x;
      pr[k] = g_zz[g_zzCount - 5 + k].price;
   }

   //--- si el punto 5 es un piso, la onda es alcista
   int dir = (g_zz[g_zzCount - 1].type == -1) ? 1 : -1;
   if(InpDirection == WW_BULL && dir != 1)  return;
   if(InpDirection == WW_BEAR && dir != -1) return;
   if(PatternExists(dir, x[3]))             return;

   double xCross   = 0.0;
   bool   converge = false;
   if(!ValidateWolfe(x, pr, dir, high, low, xCross, converge))
      return;

   WWPattern w;
   ZeroMemory(w);
   w.id  = g_nextId++;
   w.dir = dir;
   for(int k = 0; k < 5; k++)
   {
      w.x[k] = x[k];
      w.p[k] = pr[k];
   }
   w.xConf = c;

   int len = x[4] - x[0];
   int cap = x[4] + 3 * len;
   if(converge)
   {
      double xc = MathMin(xCross, (double)cap);
      w.xETA = (int)MathRound(xc);
      w.xEnd = w.xETA;
   }
   else
   {
      w.xETA = -1;
      w.xEnd = x[4] + len;
   }
   if(w.xEnd <= x[4])
      w.xEnd = x[4] + 1;

   w.xExpire = (int)MathMax(w.xEnd, x[4] + len);
   w.epa     = LineAt(x[0], pr[0], x[3], pr[3], w.xEnd);
   w.stop    = pr[4];
   w.status  = 0;
   w.xResult = -1;

   //--- si al confirmarse el precio ya llegó al objetivo, no hay entrada
   double tlNow = LineAt(x[0], pr[0], x[3], pr[3], c);
   if((dir == 1 && close[c] >= tlNow) || (dir == -1 && close[c] <= tlNow))
      w.status = 3;

   if(w.status == 0)
   {
      if(dir == 1) BuyBuffer[c]  = low[c];
      else         SellBuffer[c] = high[c];
      TargetBuffer[c] = w.epa;
      StopBuffer[c]   = w.stop;
   }

   ArrayResize(g_pat, g_patCount + 1, 256);
   g_pat[g_patCount] = w;
   g_patCount++;

   if(g_historyDone && w.status == 0)
   {
      FireAlert(StringFormat("Onda de Wolfe %s confirmada. Entrada: %s | Objetivo EPA: %s | Stop: %s",
                             (dir == 1) ? "ALCISTA" : "BAJISTA",
                             DoubleToString(close[c], _Digits),
                             DoubleToString(w.epa, _Digits),
                             DoubleToString(w.stop, _Digits)));
   }
}

//--- Reglas de la Onda de Wolfe. Los precios se "espejan" para usar las mismas reglas en ambos sentidos
bool ValidateWolfe(const int &x[], const double &pr[], const int dir,
                   const double &high[], const double &low[],
                   double &xCross, bool &converge)
{
   double q[5];
   for(int k = 0; k < 5; k++)
      q[k] = (dir == 1) ? pr[k] : -pr[k];

   //--- Regla: el punto 3 va más allá del punto 1
   if(q[2] >= q[0]) return false;

   //--- Regla: el punto 4 no supera al punto 2
   if(q[3] >= q[1]) return false;

   //--- Regla clásica: el punto 4 entra en el rango de la onda 1
   if(InpRequire4Over1 && q[3] <= q[0]) return false;

   //--- Duración máxima del patrón
   if(x[4] - x[0] > InpMaxPatternBars) return false;

   //--- Regla: el punto 5 rompe la línea 1-3
   double l13 = LineAt(x[0], q[0], x[2], q[2], x[4]);
   if(q[4] >= l13) return false;

   //--- Regla: convergencia de 1-3 y 2-4 (el cruce debe estar después del punto 5)
   converge = false;
   xCross   = 0.0;
   if(LinesCross(x[0], q[0], x[2], q[2], x[1], q[1], x[3], q[3], xCross))
      converge = (xCross > (double)x[4]);
   if(InpRequireConvergence && !converge) return false;

   //--- Regla: zona dulce (entre la línea 1-3 y la paralela a 2-4 desde el punto 3)
   if(InpRequireSweetZone)
   {
      double m24    = (q[3] - q[1]) / (double)(x[3] - x[1]);
      double border = q[2] + m24 * (double)(x[4] - x[2]);
      if(q[4] < border) return false;
   }

   //--- Reglas de limpieza (Bulkowski)
   if(InpRequireClean)
   {
      for(int k = x[2] + 1; k < x[4]; k++)
         if(QHigh(dir, k, high, low) > q[3]) return false;
      for(int k = x[1] + 1; k < x[3]; k++)
         if(QLow(dir, k, high, low) < q[2]) return false;
   }

   //--- Simetría de tiempo (opcional)
   if(InpRequireTimeSymmetry)
   {
      if(!WithinRatio(x[1] - x[0], x[3] - x[2])) return false;
      if(!WithinRatio(x[2] - x[1], x[4] - x[3])) return false;
   }

   return true;
}

//--- Seguimiento: ¿llegó al objetivo, tocó el stop o venció?
void UpdateOutcomes(const int c, const double &high[], const double &low[])
{
   for(int k = g_patCount - 1; k >= 0; k--)
   {
      if(g_pat[k].status != 0)    continue;
      if(c <= g_pat[k].xConf)     continue;

      double tl = LineAt(g_pat[k].x[0], g_pat[k].p[0], g_pat[k].x[3], g_pat[k].p[3], c);
      int newStatus = 0;

      //--- si en la misma vela toca stop y objetivo, se cuenta como stop (criterio conservador)
      if(g_pat[k].dir == 1)
      {
         if(low[c] < g_pat[k].stop)  newStatus = -1;
         else if(high[c] >= tl)      newStatus = 1;
      }
      else
      {
         if(high[c] > g_pat[k].stop) newStatus = -1;
         else if(low[c] <= tl)       newStatus = 1;
      }

      if(newStatus == 0 && c >= g_pat[k].xExpire)
         newStatus = 2;

      if(newStatus != 0)
      {
         g_pat[k].status  = newStatus;
         g_pat[k].xResult = c;
      }
   }
}

//--- Busca puntos 1-4 válidos para mostrar dónde podría formarse el punto 5
void UpdateForming(const int total, const double &high[], const double &low[])
{
   g_fValid = false;
   if(!InpShowForming && !InpAlertForming) return;
   if(g_zzCount < 4) return;

   int    x[4];
   double pr[4];
   for(int k = 0; k < 4; k++)
   {
      x[k]  = g_zz[g_zzCount - 4 + k].x;
      pr[k] = g_zz[g_zzCount - 4 + k].price;
   }

   //--- si el último giro es un techo, el punto 5 esperado es un piso: alcista
   int dir = (g_zz[g_zzCount - 1].type == 1) ? 1 : -1;
   if(InpDirection == WW_BULL && dir != 1)  return;
   if(InpDirection == WW_BEAR && dir != -1) return;
   if(PatternExists(dir, x[3]))             return;
   if(x[3] - x[0] >= InpMaxPatternBars)     return;

   double q[4];
   for(int k = 0; k < 4; k++)
      q[k] = (dir == 1) ? pr[k] : -pr[k];

   if(q[2] >= q[0]) return;
   if(q[3] >= q[1]) return;
   if(InpRequire4Over1 && q[3] <= q[0]) return;

   //--- el punto 4 no debe haber sido superado
   int from = InpRequireClean ? x[2] + 1 : x[3] + 1;
   for(int k = from; k < total; k++)
      if(QHigh(dir, k, high, low) > q[3]) return;
   if(InpRequireClean)
   {
      for(int k = x[1] + 1; k < x[3]; k++)
         if(QLow(dir, k, high, low) < q[2]) return;
   }

   double xc = 0.0;
   bool converge = LinesCross(x[0], q[0], x[2], q[2], x[1], q[1], x[3], q[3], xc) && (xc > (double)x[3]);
   if(InpRequireConvergence && !converge) return;

   int span    = (int)MathMax(x[2] - x[1], x[3] - x[2]);
   int zoneEnd = x[3] + 2 * span;
   zoneEnd = (int)MathMin(zoneEnd, x[0] + InpMaxPatternBars);
   if(converge && xc < (double)zoneEnd)
      zoneEnd = (int)MathFloor(xc);
   if(zoneEnd < x[3] + 3)
      zoneEnd = x[3] + 3;
   if(total - 1 > zoneEnd)
      return;   // ya pasó la ventana de tiempo para el punto 5

   g_fValid    = true;
   g_fDir      = dir;
   g_fConverge = converge;
   g_fZoneEnd  = zoneEnd;
   for(int k = 0; k < 4; k++)
   {
      g_fX[k] = x[k];
      g_fP[k] = pr[k];
   }

   //--- si el precio ya había tocado la zona, no se vuelve a avisar
   int lastK = g_historyDone ? total - 2 : total - 1;
   for(int k = x[3] + 1; k <= lastK; k++)
   {
      double l13 = LineAt(x[0], q[0], x[2], q[2], k);
      if(QLow(dir, k, high, low) <= l13)
      {
         g_fAlertedX4 = x[3];
         break;
      }
   }
}

//--- Alerta en tiempo real cuando el precio cruza la línea 1-3 del patrón en formación
void CheckFormingAlert(const int total, const double &high[], const double &low[])
{
   if(!g_fValid || !InpAlertForming || !g_historyDone) return;
   if(g_fAlertedX4 == g_fX[3]) return;

   int    x   = total - 1;
   double l13 = LineAt(g_fX[0], g_fP[0], g_fX[2], g_fP[2], x);
   bool touched = (g_fDir == 1) ? (low[x] <= l13) : (high[x] >= l13);
   if(!touched) return;

   g_fAlertedX4 = g_fX[3];
   FireAlert(StringFormat("El precio llegó a la zona del punto 5 de una posible Onda de Wolfe %s (aún sin confirmar).",
                          (g_fDir == 1) ? "ALCISTA" : "BAJISTA"));
}

//+------------------------------------------------------------------+
//| Dibujo                                                           |
//+------------------------------------------------------------------+
void RedrawAll(const datetime &time[], const int total)
{
   ObjectsDeleteAll(0, WW_PREFIX);

   int drawn = 0;
   for(int k = g_patCount - 1; k >= 0 && drawn < InpMaxPatternsDrawn; k--)
   {
      if(g_pat[k].status == 3) continue;
      DrawPattern(g_pat[k], time, total);
      drawn++;
   }

   if(g_fValid && InpShowForming)
      DrawForming(time, total);

   if(InpShowStats)
      DrawStats();

   ChartRedraw(0);
}

void DrawPattern(const WWPattern &w, const datetime &time[], const int total)
{
   string id  = WW_PREFIX + IntegerToString(w.id) + "_";
   color  clr = (w.dir == 1) ? InpBullColor : InpBearColor;

   datetime t[5];
   for(int k = 0; k < 5; k++)
      t[k] = BarTime(time, total, w.x[k]);

   //--- ondas 1-2-3-4-5
   for(int k = 0; k < 4; k++)
      WW_Trend(id + "W" + IntegerToString(k), t[k], w.p[k], t[k + 1], w.p[k + 1], clr, InpLineWidth, STYLE_SOLID);

   //--- números de los puntos
   for(int k = 0; k < 5; k++)
   {
      bool isLow = ((w.dir == 1) == (k % 2 == 0));
      WW_Text(id + "N" + IntegerToString(k), t[k], w.p[k], IntegerToString(k + 1), clr,
              isLow ? ANCHOR_UPPER : ANCHOR_LOWER);
   }

   //--- línea 1-3 extendida un poco después del punto 5
   int x13 = w.x[4] + (int)MathMax(3, (w.x[4] - w.x[3]) / 2);
   WW_Trend(id + "L13", t[0], w.p[0], BarTime(time, total, x13),
            LineAt(w.x[0], w.p[0], w.x[2], w.p[2], x13), clr, 1, STYLE_DOT);

   //--- línea 2-4 hasta el ETA
   datetime tEnd = BarTime(time, total, w.xEnd);
   WW_Trend(id + "L24", t[1], w.p[1], tEnd,
            LineAt(w.x[1], w.p[1], w.x[3], w.p[3], w.xEnd), clr, 1, STYLE_DOT);

   //--- línea objetivo 1-4 (EPA)
   WW_Trend(id + "T14", t[0], w.p[0], tEnd, w.epa, InpTargetColor, 1, STYLE_DASH);
   WW_Mark(id + "EPM", tEnd, w.epa, 159, InpTargetColor);
   WW_Text(id + "EPA", tEnd, w.epa, (w.xETA >= 0) ? "EPA / ETA" : "EPA", InpTargetColor,
           (w.dir == 1) ? ANCHOR_LOWER : ANCHOR_UPPER);

   //--- stop
   int xs = (w.xResult >= 0) ? w.xResult : w.xExpire;
   WW_Trend(id + "SL", t[4], w.stop, BarTime(time, total, xs), w.stop, InpStopColor, 1, STYLE_DOT);

   //--- resultado
   if(InpShowResults && w.xResult >= 0 && (w.status == 1 || w.status == -1))
   {
      bool   win = (w.status == 1);
      double pr  = win ? LineAt(w.x[0], w.p[0], w.x[3], w.p[3], w.xResult) : w.stop;
      WW_Mark(id + "R", BarTime(time, total, w.xResult), pr, win ? 252 : 251, win ? clrLimeGreen : clrRed);
   }
}

void DrawForming(const datetime &time[], const int total)
{
   string id  = WW_PREFIX + "F_";
   color  clr = (g_fDir == 1) ? InpBullColor : InpBearColor;

   datetime t[4];
   for(int k = 0; k < 4; k++)
      t[k] = BarTime(time, total, g_fX[k]);

   for(int k = 0; k < 3; k++)
      WW_Trend(id + "W" + IntegerToString(k), t[k], g_fP[k], t[k + 1], g_fP[k + 1], clr, 1, STYLE_DOT);

   for(int k = 0; k < 4; k++)
   {
      bool isLow = ((g_fDir == 1) == (k % 2 == 0));
      WW_Text(id + "N" + IntegerToString(k), t[k], g_fP[k], IntegerToString(k + 1), clr,
              isLow ? ANCHOR_UPPER : ANCHOR_LOWER);
   }

   //--- línea 1-3 proyectada: el punto 5 se espera al romperla
   datetime tz   = BarTime(time, total, g_fZoneEnd);
   double   l13z = LineAt(g_fX[0], g_fP[0], g_fX[2], g_fP[2], g_fZoneEnd);
   WW_Trend(id + "L13", t[0], g_fP[0], tz, l13z, clr, 1, STYLE_DASH);

   //--- borde exterior de la zona dulce (paralela a 2-4 desde el punto 3)
   if(g_fConverge)
   {
      double m24 = (g_fP[3] - g_fP[1]) / (double)(g_fX[3] - g_fX[1]);
      double sz  = g_fP[2] + m24 * (double)(g_fZoneEnd - g_fX[2]);
      WW_Trend(id + "SZ", t[2], g_fP[2], tz, sz, clr, 1, STYLE_DOT);
   }

   WW_Text(id + "TXT", tz, l13z, (g_fDir == 1) ? "Zona punto 5 (compra)" : "Zona punto 5 (venta)", clr,
           (g_fDir == 1) ? ANCHOR_LEFT_UPPER : ANCHOR_LEFT_LOWER);
}

void DrawStats()
{
   int count = 0, hits = 0, stops = 0, active = 0, expired = 0;
   for(int k = 0; k < g_patCount; k++)
   {
      if(g_pat[k].status == 3) continue;
      count++;
      if(g_pat[k].status == 1)       hits++;
      else if(g_pat[k].status == -1) stops++;
      else if(g_pat[k].status == 2)  expired++;
      else                           active++;
   }
   double rate = (hits + stops > 0) ? 100.0 * hits / (hits + stops) : 0.0;

   string txt = StringFormat("Ondas de Wolfe  |  Patrones: %d  |  Objetivo: %d  |  Stop: %d  |  Vencidos: %d  |  Activos: %d  |  Acierto: %.1f%%",
                             count, hits, stops, expired, active, rate);

   string name = WW_PREFIX + "STATS";
   if(ObjectFind(0, name) < 0 && !ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0))
      return;
   ObjectSetInteger(0, name, OBJPROP_CORNER,     CORNER_LEFT_LOWER);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR,     ANCHOR_LEFT_LOWER);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE,  10);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE,  20);
   ObjectSetString(0,  name, OBJPROP_TEXT,       txt);
   ObjectSetString(0,  name, OBJPROP_FONT,       "Arial");
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE,   InpFontSize);
   ObjectSetInteger(0, name, OBJPROP_COLOR,      InpTextColor);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN,     true);
}

//--- Helpers de objetos
void WW_Trend(const string name, const datetime t1, const double p1, const datetime t2, const double p2,
              const color clr, const int width, const ENUM_LINE_STYLE style)
{
   if(ObjectFind(0, name) < 0)
   {
      if(!ObjectCreate(0, name, OBJ_TREND, 0, t1, p1, t2, p2))
         return;
   }
   else
   {
      ObjectMove(0, name, 0, t1, p1);
      ObjectMove(0, name, 1, t2, p2);
   }
   ObjectSetInteger(0, name, OBJPROP_COLOR,      clr);
   ObjectSetInteger(0, name, OBJPROP_WIDTH,      width);
   ObjectSetInteger(0, name, OBJPROP_STYLE,      style);
   ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT,  false);
   ObjectSetInteger(0, name, OBJPROP_RAY_LEFT,   false);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN,     true);
   ObjectSetInteger(0, name, OBJPROP_BACK,       false);
}

void WW_Text(const string name, const datetime t, const double price, const string text,
             const color clr, const ENUM_ANCHOR_POINT anchor)
{
   if(ObjectFind(0, name) < 0)
   {
      if(!ObjectCreate(0, name, OBJ_TEXT, 0, t, price))
         return;
   }
   else
      ObjectMove(0, name, 0, t, price);

   ObjectSetString(0,  name, OBJPROP_TEXT,       text);
   ObjectSetString(0,  name, OBJPROP_FONT,       "Arial Bold");
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE,   InpFontSize);
   ObjectSetInteger(0, name, OBJPROP_COLOR,      clr);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR,     anchor);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN,     true);
}

void WW_Mark(const string name, const datetime t, const double price, const int code, const color clr)
{
   if(ObjectFind(0, name) < 0)
   {
      if(!ObjectCreate(0, name, OBJ_ARROW, 0, t, price))
         return;
   }
   else
      ObjectMove(0, name, 0, t, price);

   ObjectSetInteger(0, name, OBJPROP_ARROWCODE,  code);
   ObjectSetInteger(0, name, OBJPROP_COLOR,      clr);
   ObjectSetInteger(0, name, OBJPROP_WIDTH,      2);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR,     ANCHOR_BOTTOM);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN,     true);
}

//+------------------------------------------------------------------+
//| Utilidades                                                       |
//+------------------------------------------------------------------+
//--- Techo: ninguna vela a la izquierda más alta y todas las de la derecha más bajas
bool IsPivotHigh(const double &high[], const int i, const int d)
{
   double h = high[i];
   for(int k = 1; k <= d; k++)
   {
      if(high[i - k] > h)  return false;
      if(high[i + k] >= h) return false;
   }
   return true;
}

bool IsPivotLow(const double &low[], const int i, const int d)
{
   double l = low[i];
   for(int k = 1; k <= d; k++)
   {
      if(low[i - k] < l)  return false;
      if(low[i + k] <= l) return false;
   }
   return true;
}

//--- ATR simple calculado a mano (sin handles externos)
double AverageRange(const int x, const double &high[], const double &low[], const double &close[])
{
   int    n   = 0;
   double sum = 0.0;
   for(int k = x; k > x - InpATRPeriod && k >= 1; k--)
   {
      double tr = MathMax(high[k], close[k - 1]) - MathMin(low[k], close[k - 1]);
      sum += tr;
      n++;
   }
   return (n > 0) ? sum / n : 0.0;
}

//--- Precio de una recta en la vela x
double LineAt(const int xa, const double ya, const int xb, const double yb, const int x)
{
   if(xb == xa) return ya;
   return ya + (yb - ya) * (double)(x - xa) / (double)(xb - xa);
}

//--- Cruce de dos rectas (devuelve la vela del cruce en xc)
bool LinesCross(const int xa1, const double ya1, const int xa2, const double ya2,
                const int xb1, const double yb1, const int xb2, const double yb2,
                double &xc)
{
   if(xa2 == xa1 || xb2 == xb1) return false;
   double ma = (ya2 - ya1) / (double)(xa2 - xa1);
   double mb = (yb2 - yb1) / (double)(xb2 - xb1);
   double dm = ma - mb;
   if(dm == 0.0) return false;
   xc = (yb1 - ya1 + ma * xa1 - mb * xb1) / dm;
   return true;
}

//--- Precios "espejados" para que las reglas sirvan igual en alcista y bajista
double QHigh(const int dir, const int k, const double &high[], const double &low[])
{
   return (dir == 1) ? high[k] : -low[k];
}

double QLow(const int dir, const int k, const double &high[], const double &low[])
{
   return (dir == 1) ? low[k] : -high[k];
}

bool WithinRatio(const int a, const int b)
{
   if(a <= 0 || b <= 0) return false;
   double r = (double)MathMax(a, b) / (double)MathMin(a, b);
   return (r <= 1.0 + InpSymmetryTolerance);
}

bool PatternExists(const int dir, const int x4)
{
   for(int k = g_patCount - 1; k >= 0; k--)
   {
      if(g_pat[k].xConf < x4) break;
      if(g_pat[k].dir == dir && g_pat[k].x[3] == x4) return true;
   }
   return false;
}

//--- Tiempo de una vela, incluso en el futuro (para proyectar líneas)
datetime BarTime(const datetime &time[], const int total, const int x)
{
   if(x <= 0)    return time[0];
   if(x < total) return time[x];
   return (datetime)((long)time[total - 1] + (long)(x - (total - 1)) * (long)PeriodSeconds());
}

string TfName()
{
   string s = EnumToString((ENUM_TIMEFRAMES)_Period);
   StringReplace(s, "PERIOD_", "");
   return s;
}

void FireAlert(const string msg)
{
   string full   = _Symbol + " " + TfName() + ": " + msg;
   bool   tester = (bool)MQLInfoInteger(MQL_TESTER);

   if(InpAlertPopup)
      Alert(full);
   if(InpAlertSound && !PlaySound(InpSoundFile))
      Print("Ondas de Wolfe: no se pudo reproducir el sonido ", InpSoundFile);
   if(InpAlertPush && !tester && !SendNotification(full))
      Print("Ondas de Wolfe: no se pudo enviar la notificación. Error ", GetLastError());
   if(InpAlertEmail && !tester && !SendMail("Onda de Wolfe - " + _Symbol, full))
      Print("Ondas de Wolfe: no se pudo enviar el correo. Error ", GetLastError());
}
//+------------------------------------------------------------------+

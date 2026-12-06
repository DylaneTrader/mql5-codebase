//+------------------------------------------------------------------+
//|                                CorrelationMatrixDashboard.mq5   |
//|                                  Copyright 2026, Olamide Adebayo |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Olamide Adebayo"
#property link      "https://www.mql5.com"
#property version   "1.00"
#property description "Rolling-correlation heatmap panel across a symbol basket"
#property indicator_chart_window
#property indicator_plots 0

//--- input group: basket
input group "Basket";
input string InpSymbolList    = "EURUSD,GBPUSD,USDJPY,XAUUSD"; // Comma-separated symbols to correlate
input ENUM_TIMEFRAMES InpTimeframe = PERIOD_CURRENT;            // Timeframe used for the return series

//--- input group: calculation
input group "Calculation";
input int    InpLookbackBars  = 100;    // Rolling window length (closed bars)
input int    InpRecalcEveryN  = 1;      // Recalculate every N new bars (1 = every bar)

//--- input group: alerts
input group "Alerts";
input bool   InpAlertOnThreshold = false; // Fire an alert when |r| crosses the threshold
input double InpAlertThreshold   = 0.80;  // |r| level that triggers the alert
input double InpAlertHysteresis  = 0.05;  // Must drop this far below threshold before re-arming

//--- input group: panel
input group "Panel";
input int    InpCornerX  = 20; // Panel X offset, pixels from the chart's top-left corner
input int    InpCornerY  = 20; // Panel Y offset, pixels from the chart's top-left corner
input int    InpCellSize = 55; // Cell width/height, pixels
input int    InpLabelCol = 90; // Row-label column width, pixels

//--- globals
string   g_prefix;             // object-name prefix, unique per chart/indicator instance
string   g_symbols[];          // validated basket, in display order
int      g_count = 0;          // number of valid symbols
double   g_corr[];             // flattened n*n correlation matrix, g_corr[i*g_count+j]
bool     g_armed[];             // alert latch per unordered pair, flattened same way
datetime g_lastCalc = 0;       // bar time of the last recompute, new-bar gate
int      g_barCounter = 0;     // counts new bars for InpRecalcEveryN

//+------------------------------------------------------------------+
//| Split a comma list into a trimmed, de-duplicated symbol array    |
//+------------------------------------------------------------------+
void ParseSymbolList(const string list, string &out[])
  {
   string raw[];
   int n = StringSplit(list, ',', raw);
   ArrayResize(out, 0);
   for(int i = 0; i < n; i++)
     {
      string s = raw[i];
      StringTrimLeft(s);
      StringTrimRight(s);
      if(s == "")
         continue;
      bool dup = false;
      for(int j = 0; j < ArraySize(out); j++)
         if(out[j] == s)
           {
            dup = true;
            break;
           }
      if(!dup)
        {
         ArrayResize(out, ArraySize(out) + 1);
         out[ArraySize(out) - 1] = s;
        }
     }
  }

//+------------------------------------------------------------------+
//| Keep only symbols the terminal actually knows about               |
//+------------------------------------------------------------------+
void ValidateSymbols(string &list[])
  {
   string kept[];
   for(int i = 0; i < ArraySize(list); i++)
     {
      if(SymbolSelect(list[i], true) && SymbolInfoInteger(list[i], SYMBOL_EXIST))
        {
         ArrayResize(kept, ArraySize(kept) + 1);
         kept[ArraySize(kept) - 1] = list[i];
        }
      else
         PrintFormat("CorrelationMatrixDashboard: symbol '%s' not found, skipped", list[i]);
     }
   ArrayResize(list, ArraySize(kept));
   for(int i = 0; i < ArraySize(kept); i++)
      list[i] = kept[i];
  }

//+------------------------------------------------------------------+
//| Create the panel skeleton once; later calls only edit it in place |
//+------------------------------------------------------------------+
void BuildPanel()
  {
   long chart = ChartID();
   int originX = InpCornerX + InpLabelCol;
   int originY = InpCornerY + InpLabelCol;

   for(int i = 0; i < g_count; i++)
     {
      //--- column header (rotated not needed, short tickers fit horizontally)
      string colName = g_prefix + "col_" + IntegerToString(i);
      ObjectCreate(chart, colName, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(chart, colName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(chart, colName, OBJPROP_XDISTANCE, originX + i * InpCellSize);
      ObjectSetInteger(chart, colName, OBJPROP_YDISTANCE, InpCornerY);
      ObjectSetString(chart, colName, OBJPROP_TEXT, g_symbols[i]);
      ObjectSetString(chart, colName, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(chart, colName, OBJPROP_FONTSIZE, 8);
      ObjectSetInteger(chart, colName, OBJPROP_COLOR, clrSilver);

      //--- row header
      string rowName = g_prefix + "row_" + IntegerToString(i);
      ObjectCreate(chart, rowName, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(chart, rowName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(chart, rowName, OBJPROP_XDISTANCE, InpCornerX);
      ObjectSetInteger(chart, rowName, OBJPROP_YDISTANCE, originY + i * InpCellSize);
      ObjectSetString(chart, rowName, OBJPROP_TEXT, g_symbols[i]);
      ObjectSetString(chart, rowName, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(chart, rowName, OBJPROP_FONTSIZE, 8);
      ObjectSetInteger(chart, rowName, OBJPROP_COLOR, clrSilver);

      for(int j = 0; j < g_count; j++)
        {
         string cellName = g_prefix + "cell_" + IntegerToString(i) + "_" + IntegerToString(j);
         ObjectCreate(chart, cellName, OBJ_RECTANGLE_LABEL, 0, 0, 0);
         ObjectSetInteger(chart, cellName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
         ObjectSetInteger(chart, cellName, OBJPROP_XDISTANCE, originX + j * InpCellSize);
         ObjectSetInteger(chart, cellName, OBJPROP_YDISTANCE, originY + i * InpCellSize);
         ObjectSetInteger(chart, cellName, OBJPROP_XSIZE, InpCellSize - 1);
         ObjectSetInteger(chart, cellName, OBJPROP_YSIZE, InpCellSize - 1);
         ObjectSetInteger(chart, cellName, OBJPROP_BGCOLOR, clrDimGray);
         ObjectSetInteger(chart, cellName, OBJPROP_BORDER_TYPE, BORDER_FLAT);
         ObjectSetInteger(chart, cellName, OBJPROP_BACK, false);

         string txtName = g_prefix + "txt_" + IntegerToString(i) + "_" + IntegerToString(j);
         ObjectCreate(chart, txtName, OBJ_LABEL, 0, 0, 0);
         ObjectSetInteger(chart, txtName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
         ObjectSetInteger(chart, txtName, OBJPROP_XDISTANCE, originX + j * InpCellSize + 6);
         ObjectSetInteger(chart, txtName, OBJPROP_YDISTANCE, originY + i * InpCellSize + (InpCellSize / 2) - 7);
         ObjectSetString(chart, txtName, OBJPROP_FONT, "Consolas");
         ObjectSetInteger(chart, txtName, OBJPROP_FONTSIZE, 8);
         ObjectSetInteger(chart, txtName, OBJPROP_COLOR, clrWhite);
        }
     }
  }

//+------------------------------------------------------------------+
//| Pearson correlation of two equal-length slices inside one flat   |
//| buffer (offA/offB are the slice starts, n is the shared length)  |
//+------------------------------------------------------------------+
double PearsonCorrelationFlat(const double &flat[], const int offA, const int offB, const int n)
  {
   if(n < 2)
      return 0.0;

   double sumA = 0.0, sumB = 0.0;
   for(int i = 0; i < n; i++)
     {
      sumA += flat[offA + i];
      sumB += flat[offB + i];
     }
   double meanA = sumA / n, meanB = sumB / n;

   double cov = 0.0, varA = 0.0, varB = 0.0;
   for(int i = 0; i < n; i++)
     {
      double da = flat[offA + i] - meanA, db = flat[offB + i] - meanB;
      cov  += da * db;
      varA += da * da;
      varB += db * db;
     }
   if(varA <= 0.0 || varB <= 0.0)
      return 0.0;

   return cov / MathSqrt(varA * varB);
  }

//+------------------------------------------------------------------+
//| Rebuild returns for one symbol over the lookback window           |
//+------------------------------------------------------------------+
bool BuildReturns(const string symbol, double &rets[])
  {
   double closes[];
   int need = InpLookbackBars + 1;
   if(CopyClose(symbol, InpTimeframe, 1, need, closes) < need)
      return false;
   ArraySetAsSeries(closes, false); // oldest-first for a plain forward return loop

   ArrayResize(rets, need - 1);
   for(int i = 0; i < need - 1; i++)
     {
      if(closes[i] == 0.0)
         rets[i] = 0.0;
      else
         rets[i] = (closes[i + 1] - closes[i]) / closes[i];
     }
   return true;
  }

//+------------------------------------------------------------------+
//| Recompute every pairwise correlation into the flattened matrix.  |
//| Per-symbol returns are packed into one flat buffer (g_count rows |
//| of InpLookbackBars each) instead of a 2D array - MQL5 has no     |
//| ragged-array type, and a fixed-both-dims 2D array can't be       |
//| passed by reference, so flat+offset is the clean way out here.  |
//+------------------------------------------------------------------+
void ComputeMatrix()
  {
   int win = InpLookbackBars;
   double flat[];
   ArrayResize(flat, g_count * win);
   bool ok[];
   ArrayResize(ok, g_count);

   for(int i = 0; i < g_count; i++)
     {
      double r[];
      ok[i] = BuildReturns(g_symbols[i], r);
      if(ok[i])
         for(int k = 0; k < win; k++)
            flat[i * win + k] = r[k];
     }

   for(int i = 0; i < g_count; i++)
      for(int j = 0; j < g_count; j++)
        {
         int idx = i * g_count + j;
         if(i == j)
           {
            g_corr[idx] = 1.0;
            continue;
           }
         if(!ok[i] || !ok[j])
           {
            g_corr[idx] = 0.0;
            continue;
           }
         g_corr[idx] = PearsonCorrelationFlat(flat, i * win, j * win, win);
        }
  }

//+------------------------------------------------------------------+
//| Grade a correlation value: red (negative) -> gray -> green (pos).|
//| color is stored 0x00BBGGRR (same layout as Windows COLORREF), so |
//| the packed int is R + G*256 + B*65536 - R and B are NOT          |
//| interchangeable despite looking symmetric in a bit-shift build.  |
//+------------------------------------------------------------------+
color GetCorrColor(const double r)
  {
   double v = MathMax(-1.0, MathMin(1.0, r));
   double t = MathAbs(v);
   int gray = 90;
   int targetR = (v < 0.0) ? 210 : 60;
   int targetG = (v < 0.0) ? 60  : 190;
   int targetB = 60;

   int R = (int)(gray + (targetR - gray) * t);
   int G = (int)(gray + (targetG - gray) * t);
   int B = (int)(gray + (targetB - gray) * t);

   return (color)(R + G * 256 + B * 65536);
  }

//+------------------------------------------------------------------+
//| Push the current matrix values onto the already-built panel      |
//+------------------------------------------------------------------+
void DrawMatrix()
  {
   long chart = ChartID();
   for(int i = 0; i < g_count; i++)
      for(int j = 0; j < g_count; j++)
        {
         int idx = i * g_count + j;
         string cellName = g_prefix + "cell_" + IntegerToString(i) + "_" + IntegerToString(j);
         string txtName  = g_prefix + "txt_"  + IntegerToString(i) + "_" + IntegerToString(j);

         if(i == j)
           {
            ObjectSetInteger(chart, cellName, OBJPROP_BGCOLOR, clrBlack);
            ObjectSetString(chart, txtName, OBJPROP_TEXT, "--");
            ObjectSetInteger(chart, txtName, OBJPROP_COLOR, clrSilver);
            continue;
           }

         ObjectSetInteger(chart, cellName, OBJPROP_BGCOLOR, GetCorrColor(g_corr[idx]));
         ObjectSetString(chart, txtName, OBJPROP_TEXT, DoubleToString(g_corr[idx], 2));
         ObjectSetInteger(chart, txtName, OBJPROP_COLOR, clrWhite);
        }
   ChartRedraw(chart);
  }

//+------------------------------------------------------------------+
//| One-shot alert per pair, latched past threshold, re-armed on the |
//| hysteresis band so it doesn't spam on every bar near the edge    |
//+------------------------------------------------------------------+
void CheckAlerts()
  {
   if(!InpAlertOnThreshold)
      return;

   for(int i = 0; i < g_count; i++)
      for(int j = i + 1; j < g_count; j++)
        {
         int idx = i * g_count + j;
         double r = g_corr[idx];

         if(!g_armed[idx] && MathAbs(r) >= InpAlertThreshold)
           {
            g_armed[idx] = true;
            PrintFormat("CorrelationMatrixDashboard: %s/%s crossed |r|>=%.2f (r=%.2f)",
                        g_symbols[i], g_symbols[j], InpAlertThreshold, r);
            Alert(StringFormat("%s/%s correlation %.2f crossed the %.2f threshold",
                                g_symbols[i], g_symbols[j], r, InpAlertThreshold));
           }
         else if(g_armed[idx] && MathAbs(r) < InpAlertThreshold - InpAlertHysteresis)
            g_armed[idx] = false;
        }
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                        |
//+------------------------------------------------------------------+
int OnInit()
  {
   g_prefix = "CorrMtx_" + IntegerToString((int)ChartID()) + "_";

   string basket[];
   ParseSymbolList(InpSymbolList, basket);
   ValidateSymbols(basket);

   g_count = ArraySize(basket);
   if(g_count < 2)
     {
      Print("CorrelationMatrixDashboard: need at least 2 valid symbols, got ", g_count);
      return INIT_PARAMETERS_INCORRECT;
     }

   ArrayResize(g_symbols, g_count);
   for(int i = 0; i < g_count; i++)
      g_symbols[i] = basket[i];

   ArrayResize(g_corr, g_count * g_count);
   ArrayResize(g_armed, g_count * g_count);
   ArrayInitialize(g_armed, false);

   BuildPanel();
   IndicatorSetString(INDICATOR_SHORTNAME, "CorrMatrix(" + IntegerToString(g_count) + ")");

   return INIT_SUCCEEDED;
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
   //--- new-bar gate: never rescan/rebuild the panel on every tick
   if(rates_total < 2)
      return rates_total;

   datetime barTime = time[rates_total - 1];
   if(barTime == g_lastCalc)
      return rates_total;
   g_lastCalc = barTime;

   g_barCounter++;
   if(InpRecalcEveryN > 1 && (g_barCounter % InpRecalcEveryN) != 0)
      return rates_total;

   ComputeMatrix();
   DrawMatrix();
   CheckAlerts();

   return rates_total;
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                      |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(ChartID(), g_prefix);
   ChartRedraw(ChartID());
  }
//+------------------------------------------------------------------+

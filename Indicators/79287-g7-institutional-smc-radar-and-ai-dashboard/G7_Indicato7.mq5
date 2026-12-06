//+------------------------------------------------------------------+
//|                                                  G7_AI_Radar.mq5 |
//|          G7 Quantitative Systems - SMC Radar & Dashboard         |
//+------------------------------------------------------------------+
#property copyright "G7 Quantitative Systems & Capital Tech"
#property link      "https://golden7scalp.engine"
#property version   "8.51"
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots   2

// --- Buffer 0: Bullish POI Price ---
#property indicator_label1  "Bullish POI"
#property indicator_type1   DRAW_NONE
#property indicator_color1  clrDodgerBlue

// --- Buffer 1: Bearish POI Price ---
#property indicator_label2  "Bearish POI"
#property indicator_type2   DRAW_NONE
#property indicator_color2  clrCrimson

#define PREFIX "G7_AI_RADAR_"

// --- Premium UI Colors ---
color C_BG_CARD     = C'12,16,24';       // Deep Obsidian
color C_BORDER      = C'42,55,75';       // Slate Blue Border
color C_CYAN        = C'0,229,255';      // Neon Cyan
color C_GREEN       = C'0,230,118';      // Matrix Green
color C_RED         = C'255,45,85';      // Neon Crimson
color C_YELLOW      = C'255,193,7';      // Gold
color C_TEXT_DIM    = C'120,135,160';    // Ash Gray
color C_WATERMARK   = C'18,24,36';       // Ghost watermark

// ==================================================================
// ⚙️ INPUT PARAMETERS
// ==================================================================
input group "=== RADAR LOGIC & DASHBOARD ==="
input string   InpDXYSymbol         = "DXY";        // DXY Symbol Name
input bool     InpShowDashboard     = true;         // Show AI Radar HUD
input bool     InpShowWatermark     = true;         // Show G7 Background Watermark

input group "=== CHART VISUALS (CURRENT TF) ==="
input bool     InpDrawFVG           = true;         // Draw FVG Boxes on Chart
input bool     InpDrawOB            = true;         // Draw OB Boxes on Chart
input int      InpOBLookback        = 50;           // OB Lookback Bars
input double   InpImpulseFactor     = 1.5;          // OB Impulse Multiplier
input bool     InpMitigateZones     = true;         // Auto-Delete Mitigated Zones

// --- Buffers ---
double ExtBullPOIBuffer[];
double ExtBearPOIBuffer[];

double g_dpiScale = 1.0;
string g_resolvedDXYSymbol = "DXY";
bool   g_dxyAvailable = false;

//+------------------------------------------------------------------+
//| Initialization & Screen Scaling                                  |
//+------------------------------------------------------------------+
void CalculateScreenScaling()
{
   int dpi = (int)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   if(dpi <= 0) dpi = 96;
   g_dpiScale = (double)dpi / 96.0;
   if(g_dpiScale < 1.0) g_dpiScale = 1.0;
}
int Scale(int px) { return (int)MathRound((double)px * g_dpiScale); }

//+------------------------------------------------------------------+
//| Safe Symbol Checker (Bypasses MQL5 Validator Errors)             |
//+------------------------------------------------------------------+
bool IsSymbolSafe(string sym_name)
{
   int total = SymbolsTotal(false);
   for(int i = 0; i < total; i++)
   {
      if(SymbolName(i, false) == sym_name) return true;
   }
   return false;
}

int OnInit()
{
   CalculateScreenScaling();

   // Apply Premium Dark Mode Theme
   ChartSetInteger(0, CHART_COLOR_BACKGROUND, C'8,11,18'); // Absolute dark
   ChartSetInteger(0, CHART_COLOR_FOREGROUND, C'160,170,185');
   ChartSetInteger(0, CHART_COLOR_GRID, C'8,11,18'); 
   ChartSetInteger(0, CHART_COLOR_CHART_UP, C_CYAN);
   ChartSetInteger(0, CHART_COLOR_CHART_DOWN, C_RED);
   ChartSetInteger(0, CHART_COLOR_CANDLE_BULL, C_CYAN);
   ChartSetInteger(0, CHART_COLOR_CANDLE_BEAR, C_RED);
   ChartSetInteger(0, CHART_MODE, CHART_CANDLES);
   ChartSetInteger(0, CHART_SHOW_GRID, false);
   ChartSetInteger(0, CHART_FOREGROUND, true); // Force Candles over objects

   // Draw Watermark
   if(InpShowWatermark) DrawWatermark();

   // --- VALIDATOR SAFE DXY CHECK ---
   g_resolvedDXYSymbol = InpDXYSymbol;
   g_dxyAvailable = false;
   
   if(IsSymbolSafe(g_resolvedDXYSymbol))
   {
      SymbolSelect(g_resolvedDXYSymbol, true);
      g_dxyAvailable = true;
   }
   else
   {
      string altSymbols[] = {"USDX", "DX", "DXY.m", "USDOLLAR", "IDX/USD"};
      for(int s = 0; s < ArraySize(altSymbols); s++)
      {
         if(IsSymbolSafe(altSymbols[s]))
         {
            g_resolvedDXYSymbol = altSymbols[s];
            SymbolSelect(g_resolvedDXYSymbol, true);
            g_dxyAvailable = true;
            break;
         }
      }
   }
   // ---------------------------------

   // Map Buffers & Force Hidden Arrows
   SetIndexBuffer(0, ExtBullPOIBuffer, INDICATOR_DATA);
   SetIndexBuffer(1, ExtBearPOIBuffer, INDICATOR_DATA);
   ArraySetAsSeries(ExtBullPOIBuffer, true);
   ArraySetAsSeries(ExtBearPOIBuffer, true);
   
   PlotIndexSetInteger(0, PLOT_DRAW_TYPE, DRAW_NONE);
   PlotIndexSetInteger(1, PLOT_DRAW_TYPE, DRAW_NONE);
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, 0.0);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, 0.0);

   EventSetMillisecondTimer(500);
   return(INIT_SUCCEEDED);
}

void OnDeinit(const int reason)
{
   EventKillTimer();
   ObjectsDeleteAll(0, PREFIX);
   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| Watermark Renderer                                               |
//+------------------------------------------------------------------+
void DrawWatermark()
{
   string wmName = PREFIX + "WATERMARK";
   if(ObjectFind(0, wmName) < 0) ObjectCreate(0, wmName, OBJ_LABEL, 0, 0, 0);
   ObjectSetInteger(0, wmName, OBJPROP_CORNER, CORNER_RIGHT_LOWER);
   ObjectSetInteger(0, wmName, OBJPROP_XDISTANCE, Scale(40));
   ObjectSetInteger(0, wmName, OBJPROP_YDISTANCE, Scale(40));
   ObjectSetString(0, wmName, OBJPROP_TEXT, "G7 QUANTUM ENGINE");
   ObjectSetString(0, wmName, OBJPROP_FONT, "Impact");
   ObjectSetInteger(0, wmName, OBJPROP_FONTSIZE, Scale(50));
   ObjectSetInteger(0, wmName, OBJPROP_COLOR, C_WATERMARK);
   ObjectSetInteger(0, wmName, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, wmName, OBJPROP_HIDDEN, true);
   ObjectSetInteger(0, wmName, OBJPROP_BACK, true);
}

//+------------------------------------------------------------------+
//| UI Helper Functions                                              |
//+------------------------------------------------------------------+
void MakeBox(string n, int x, int y, int w, int h, color bg, color bd)
{
   string id = PREFIX + n;
   if(ObjectFind(0, id) < 0) {
      ObjectCreate(0, id, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, id, OBJPROP_CORNER, (long)CORNER_RIGHT_UPPER);
      ObjectSetInteger(0, id, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, id, OBJPROP_HIDDEN, true);
   }
   ObjectSetInteger(0, id, OBJPROP_XDISTANCE, (long)x);
   ObjectSetInteger(0, id, OBJPROP_YDISTANCE, (long)y);
   ObjectSetInteger(0, id, OBJPROP_XSIZE, (long)w);
   ObjectSetInteger(0, id, OBJPROP_YSIZE, (long)h);
   ObjectSetInteger(0, id, OBJPROP_BGCOLOR, bg);
   ObjectSetInteger(0, id, OBJPROP_BORDER_COLOR, bd);
   ObjectSetInteger(0, id, OBJPROP_BORDER_TYPE, BORDER_FLAT);
}

void MakeLbl(string n, string txt, int x, int y, color c, int s=8, bool b=false)
{
   string id = PREFIX + n;
   if(ObjectFind(0, id) < 0) {
      ObjectCreate(0, id, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, id, OBJPROP_CORNER, (long)CORNER_RIGHT_UPPER);
      ObjectSetInteger(0, id, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, id, OBJPROP_HIDDEN, true);
   }
   ObjectSetInteger(0, id, OBJPROP_XDISTANCE, (long)x);
   ObjectSetInteger(0, id, OBJPROP_YDISTANCE, (long)y);
   ObjectSetString(0, id, OBJPROP_FONT, b ? "Segoe UI Bold" : "Segoe UI");
   ObjectSetInteger(0, id, OBJPROP_FONTSIZE, (long)s);
   ObjectSetString(0, id, OBJPROP_TEXT, txt);
   ObjectSetInteger(0, id, OBJPROP_COLOR, c);
}

//+------------------------------------------------------------------+
//| Pearson Correlation Math Engine                                  |
//+------------------------------------------------------------------+
double CalculateCorrelation(int periods)
{
   if(!g_dxyAvailable) return 0.0;
   double gold[], dxy[];
   ArraySetAsSeries(gold, true);
   ArraySetAsSeries(dxy, true);
   
   if(CopyClose(_Symbol, PERIOD_H1, 0, periods, gold) < periods) return 0.0;
   if(CopyClose(g_resolvedDXYSymbol, PERIOD_H1, 0, periods, dxy) < periods) return 0.0;

   double sumX = 0, sumY = 0, sumXY = 0, sumX2 = 0, sumY2 = 0;
   for(int i = 0; i < periods; i++) {
      sumX += gold[i];
      sumY += dxy[i];
      sumXY += gold[i] * dxy[i];
      sumX2 += gold[i] * gold[i];
      sumY2 += dxy[i] * dxy[i];
   }
   
   double numerator = (periods * sumXY) - (sumX * sumY);
   double denominator = MathSqrt(((periods * sumX2) - (sumX * sumX)) * ((periods * sumY2) - (sumY * sumY)));
   
   if(denominator == 0) return 0.0;
   return (numerator / denominator) * 100.0;
}

//+------------------------------------------------------------------+
//| Analytical Logic Engines (For Dashboard)                         |
//+------------------------------------------------------------------+
int CheckFVG(ENUM_TIMEFRAMES tf)
{
   MqlRates r[];
   ArraySetAsSeries(r, true);
   if(CopyRates(_Symbol, tf, 0, 5, r) < 5) return 0;
   if(r[1].low > r[3].high) return 1;  
   if(r[1].high < r[3].low) return -1; 
   return 0;
}

int CheckOB(ENUM_TIMEFRAMES tf)
{
   MqlRates r[];
   ArraySetAsSeries(r, true);
   if(CopyRates(_Symbol, tf, 0, InpOBLookback, r) < InpOBLookback) return 0;
   for(int i = 2; i < 15; i++) 
   {
      if(r[i].close < r[i].open && r[i-1].close > r[i-1].open && (r[i-1].close - r[i-1].open) > (r[i].open - r[i].close) * InpImpulseFactor) return 1;
      if(r[i].close > r[i].open && r[i-1].close < r[i-1].open && (r[i-1].open - r[i-1].close) > (r[i].close - r[i].open) * InpImpulseFactor) return -1;
   }
   return 0;
}

//+------------------------------------------------------------------+
//| Dashboard Renderer (Floating Cards)                              |
//+------------------------------------------------------------------+
void DrawRadar()
{
   if(!InpShowDashboard) return;

   int cardW = Scale(230);
   int cardH = Scale(75);
   int gap = Scale(10);
   
   int col1_X = cardW * 2 + gap + Scale(20);
   int col2_X = cardW + Scale(20);
   int row1_Y = Scale(20);
   int row2_Y = row1_Y + cardH + gap;

   int fvgM5 = CheckFVG(PERIOD_M5);
   int fvgM15 = CheckFVG(PERIOD_M15);
   int obH1 = CheckOB(PERIOD_H1);
   
   // Advanced Pearson Correlation (-100 to 100)
   double corrScore = CalculateCorrelation(24); // 24-hour H1 correlation
   
   int netFVG = fvgM5 + fvgM15; 
   int score = 0;
   string conflictMsg = "✅ ALL SYSTEMS ALIGNED";
   color conflictClr = C_TEXT_DIM;

   if(netFVG > 0) score += 30; else if(netFVG < 0) score -= 30;
   if(obH1 > 0) score += 40;   else if(obH1 < 0) score -= 40;
   if(corrScore < -30) score += 30; // Standard inverse is good for trends

   if((netFVG > 0 && obH1 < 0) || (netFVG < 0 && obH1 > 0)) {
      conflictMsg = "⚠️ CONFLUENCE CONFLICT DETECTED";
      conflictClr = C_YELLOW;
      score = (int)(score * 0.5); 
   }

   int absScore = (int)MathAbs(score);
   color scoreClr = (score > 0) ? C_GREEN : ((score < 0) ? C_RED : clrWhite);

   // ---------------------------------------------------------
   // Card 1: DXY Correlation (Top Left)
   // ---------------------------------------------------------
   MakeBox("CARD_DXY", col1_X, row1_Y, cardW, cardH, C_BG_CARD, C_BORDER);
   MakeLbl("TXT_DXY_T", "🌍 USD CORRELATION (DXY)", col1_X - Scale(15), row1_Y + Scale(10), C_CYAN, 8, true);
   
   MakeLbl("TXT_DXY_SUB1", "DXY vs Asset:", col1_X - Scale(15), row1_Y + Scale(28), C_TEXT_DIM, 7);
   string dxyBiasStr = (corrScore < -10) ? "DXY BULLISH | XAU BEARISH" : ((corrScore > 10) ? "DXY BEARISH | XAU BULLISH" : "NEUTRAL");
   color dxyBiasClr = (corrScore < -10) ? C_RED : ((corrScore > 10) ? C_GREEN : clrGray);
   MakeLbl("TXT_DXY_BIAS", dxyBiasStr, col1_X - Scale(75), row1_Y + Scale(28), dxyBiasClr, 7, true);

   MakeLbl("TXT_DXY_SUB2", "ALIGNMENT:", col1_X - Scale(15), row1_Y + Scale(48), C_TEXT_DIM, 7);
   
   string corrStr = "";
   color corrClr = clrWhite;
   string icon = "";
   
   if(corrScore < -70) { corrStr = "STRONG INVERSE"; corrClr = C_GREEN; icon = "✅"; }
   else if(corrScore < -30) { corrStr = "WEAK CORR"; corrClr = C_YELLOW; icon = "⚠️"; }
   else if(corrScore > 30) { corrStr = "POSITIVE ANOMALY"; corrClr = C_RED; icon = "🚨"; }
   else { corrStr = "NO CORRELATION"; corrClr = clrGray; icon = "⚪"; }
   
   string finalCorrTxt = StringFormat("%s %s (%.1f%%) [+0%%]", icon, corrStr, corrScore);
   if(!g_dxyAvailable) finalCorrTxt = "❌ DXY FEED UNAVAILABLE";
   
   MakeBox("BADGE_CORR_BG", col1_X - Scale(68), row1_Y + Scale(46), Scale(145), Scale(15), C'10,14,23', corrClr);
   MakeLbl("TXT_DXY_CORR", finalCorrTxt, col1_X - Scale(72), row1_Y + Scale(46), corrClr, 7, true);

   // ---------------------------------------------------------
   // Card 2: FVG M5 & M15 (Top Right)
   // ---------------------------------------------------------
   MakeBox("CARD_FVG", col2_X, row1_Y, cardW, cardH, C_BG_CARD, C_BORDER);
   MakeLbl("TXT_FVG_T", "📉 FVG / IMBALANCE", col2_X - Scale(15), row1_Y + Scale(10), C_CYAN, 8, true);
   MakeLbl("TXT_FVG_TF", "Timeframe Scanned:", col2_X - Scale(15), row1_Y + Scale(28), C_TEXT_DIM, 7);
   MakeLbl("TXT_FVG_TFD", "M5 & M15", col2_X - Scale(150), row1_Y + Scale(28), clrLightGray, 7, true);
   
   MakeLbl("TXT_FVG_SUB", "STATUS:", col2_X - Scale(15), row1_Y + Scale(48), C_TEXT_DIM, 7);
   string fvgStr = (netFVG > 0) ? "✅ BULLISH FVG (BUY) [+30%]" : ((netFVG < 0) ? "🔻 BEARISH FVG (SELL) [-30%]" : "⚪ NO IMBALANCE DETECTED");
   color fvgClr = (netFVG > 0) ? C_GREEN : ((netFVG < 0) ? C_RED : clrGray);
   MakeBox("FVG_BADGE", col2_X - Scale(50), row1_Y + Scale(46), Scale(160), Scale(15), C'10,14,23', fvgClr);
   MakeLbl("TXT_FVG_S", fvgStr, col2_X - Scale(54), row1_Y + Scale(46), fvgClr, 7, true);

   // ---------------------------------------------------------
   // Card 3: ICT ORDER BLOCK (Bottom Left)
   // ---------------------------------------------------------
   MakeBox("CARD_OB", col1_X, row2_Y, cardW, cardH, C_BG_CARD, C_BORDER);
   MakeLbl("TXT_OB_T", "🏛️ ICT ORDER BLOCK (OB)", col1_X - Scale(15), row2_Y + Scale(10), C_CYAN, 8, true);
   MakeLbl("TXT_OB_TF", "H1 Institutional Zones:", col1_X - Scale(15), row2_Y + Scale(28), C_TEXT_DIM, 7);
   MakeLbl("TXT_OB_TFD", "Monitoring...", col1_X - Scale(140), row2_Y + Scale(28), clrLightGray, 7, true);

   MakeLbl("TXT_OB_SUB", "STATUS:", col1_X - Scale(15), row2_Y + Scale(48), C_TEXT_DIM, 7);
   string obStr = (obH1 > 0) ? "✅ BULLISH OB (BUY) [+40%]" : ((obH1 < 0) ? "🔻 BEARISH OB (SELL) [-40%]" : "⚪ NO ACTIVE OB");
   color obClr = (obH1 > 0) ? C_GREEN : ((obH1 < 0) ? C_RED : clrGray);
   MakeBox("OB_BADGE", col1_X - Scale(50), row2_Y + Scale(46), Scale(160), Scale(15), C'10,14,23', obClr);
   MakeLbl("TXT_OB_S", obStr, col1_X - Scale(54), row2_Y + Scale(46), obClr, 7, true);

   // ---------------------------------------------------------
   // Card 4: OVERALL AI CONFIDENCE (Bottom Right)
   // ---------------------------------------------------------
   MakeBox("CARD_CONF", col2_X, row2_Y, cardW, cardH, C_BG_CARD, C_CYAN);
   MakeLbl("TXT_CONF_T", "OVERALL AI CONFIDENCE", col2_X - Scale(45), row2_Y + Scale(10), C_CYAN, 8, true);
   MakeLbl("TXT_CONF_P", StringFormat("%d%%", absScore), col2_X - Scale(80), row2_Y + Scale(28), scoreClr, 20, true);
   MakeLbl("TXT_CONF_W", conflictMsg, col2_X - Scale(15), row2_Y + Scale(55), conflictClr, 7);
}

//+------------------------------------------------------------------+
//| Core Loop: Draws Chart Zones & Updates Dashboard                 |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[],
                const double &open[], const double &high[], const double &low[], const double &close[],
                const long &tick_volume[], const long &volume[], const int &spread[])
{
   if(rates_total < 100) return(0);

   MqlRates rates[];
   ArraySetAsSeries(rates, true);
   if(CopyRates(_Symbol, _Period, 0, rates_total, rates) < rates_total) return(0);

   ExtBullPOIBuffer[0] = 0.0;
   ExtBearPOIBuffer[0] = 0.0;

   // ==========================================
   // 1. Current Chart FVG Drawing
   // ==========================================
   if(InpDrawFVG && rates_total > 4)
   {
      if(rates[1].low > rates[3].high) 
      {
         ExtBullPOIBuffer[1] = rates[1].low;
         string fvgName = PREFIX + "BullFVG_" + TimeToString(rates[1].time, TIME_DATE|TIME_MINUTES);
         if(ObjectFind(0, fvgName) < 0)
         {
            ObjectCreate(0, fvgName, OBJ_RECTANGLE, 0, rates[3].time, rates[1].low, rates[3].time, rates[3].high);
            ObjectSetInteger(0, fvgName, OBJPROP_COLOR, C'0,120,215');
            ObjectSetInteger(0, fvgName, OBJPROP_BGCOLOR, C'0,40,75'); // Darker transparent fill
            ObjectSetInteger(0, fvgName, OBJPROP_FILL, true);
            ObjectSetInteger(0, fvgName, OBJPROP_BACK, true); 
            ObjectSetInteger(0, fvgName, OBJPROP_RAY_RIGHT, true);
         }
      }
      else if(rates[1].high < rates[3].low) 
      {
         ExtBearPOIBuffer[1] = rates[1].high;
         string fvgName = PREFIX + "BearFVG_" + TimeToString(rates[1].time, TIME_DATE|TIME_MINUTES);
         if(ObjectFind(0, fvgName) < 0)
         {
            ObjectCreate(0, fvgName, OBJ_RECTANGLE, 0, rates[3].time, rates[1].high, rates[3].time, rates[3].low);
            ObjectSetInteger(0, fvgName, OBJPROP_COLOR, C_RED);
            ObjectSetInteger(0, fvgName, OBJPROP_BGCOLOR, C'80,15,30'); // Darker transparent fill
            ObjectSetInteger(0, fvgName, OBJPROP_FILL, true);
            ObjectSetInteger(0, fvgName, OBJPROP_BACK, true);
            ObjectSetInteger(0, fvgName, OBJPROP_RAY_RIGHT, true);
         }
      }
   }

   // ==========================================
   // 2. Current Chart OB Drawing
   // ==========================================
   if(InpDrawOB && rates_total > InpOBLookback)
   {
      for(int i = 2; i < MathMin(InpOBLookback, rates_total - 2); i++)
      {
         if(rates[i].close < rates[i].open && rates[i-1].close > rates[i-1].open && 
            (rates[i-1].close - rates[i-1].open) > (rates[i].open - rates[i].close) * InpImpulseFactor)
         {
            ExtBullPOIBuffer[i] = rates[i].low;
            string obName = PREFIX + "BullOB_" + TimeToString(rates[i].time, TIME_DATE|TIME_MINUTES);
            if(ObjectFind(0, obName) < 0)
            {
               ObjectCreate(0, obName, OBJ_RECTANGLE, 0, rates[i].time, rates[i].high, rates[i].time, rates[i].low);
               ObjectSetInteger(0, obName, OBJPROP_COLOR, C'0,120,215');
               ObjectSetInteger(0, obName, OBJPROP_BGCOLOR, C'0,40,75');
               ObjectSetInteger(0, obName, OBJPROP_FILL, true);
               ObjectSetInteger(0, obName, OBJPROP_BACK, true);
               ObjectSetInteger(0, obName, OBJPROP_RAY_RIGHT, true);
            }
            break;
         }

         if(rates[i].close > rates[i].open && rates[i-1].close < rates[i-1].open && 
            (rates[i-1].open - rates[i-1].close) > (rates[i].close - rates[i].open) * InpImpulseFactor)
         {
            ExtBearPOIBuffer[i] = rates[i].high;
            string obName = PREFIX + "BearOB_" + TimeToString(rates[i].time, TIME_DATE|TIME_MINUTES);
            if(ObjectFind(0, obName) < 0)
            {
               ObjectCreate(0, obName, OBJ_RECTANGLE, 0, rates[i].time, rates[i].high, rates[i].time, rates[i].low);
               ObjectSetInteger(0, obName, OBJPROP_COLOR, C_RED);
               ObjectSetInteger(0, obName, OBJPROP_BGCOLOR, C'80,15,30');
               ObjectSetInteger(0, obName, OBJPROP_FILL, true);
               ObjectSetInteger(0, obName, OBJPROP_BACK, true);
               ObjectSetInteger(0, obName, OBJPROP_RAY_RIGHT, true);
            }
            break;
         }
      }
   }

   // ==========================================
   // 3. Dynamic Mitigation Deletion
   // ==========================================
   if(InpMitigateZones)
   {
      double currentBid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
      double currentAsk = SymbolInfoDouble(_Symbol, SYMBOL_ASK);

      int totalObjects = ObjectsTotal(0, 0, -1);
      for(int objIdx = totalObjects - 1; objIdx >= 0; objIdx--)
      {
         string objName = ObjectName(0, objIdx, 0, -1);
         if(StringFind(objName, PREFIX) == 0 && StringFind(objName, "CARD") < 0 && StringFind(objName, "TXT") < 0 && StringFind(objName, "BG") < 0 && StringFind(objName, "BADGE") < 0 && StringFind(objName, "WATERMARK") < 0)
         {
            double priceTop = ObjectGetDouble(0, objName, OBJPROP_PRICE, 0);
            double priceBot = ObjectGetDouble(0, objName, OBJPROP_PRICE, 1);
            
            if(StringFind(objName, "Bull") >= 0 && currentBid <= MathMax(priceTop, priceBot))
            {
               ObjectDelete(0, objName);
            }
            else if(StringFind(objName, "Bear") >= 0 && currentAsk >= MathMin(priceTop, priceBot))
            {
               ObjectDelete(0, objName);
            }
         }
      }
   }

   return(rates_total);
}

void OnTimer()
{
   CalculateScreenScaling();
   if(InpShowWatermark) DrawWatermark();
   DrawRadar();
   ChartRedraw(0);
}

void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
{
   if(id == CHARTEVENT_CHART_CHANGE) { DrawRadar(); ChartRedraw(0); }
}
//+------------------------------------------------------------------+
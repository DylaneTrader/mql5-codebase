//+------------------------------------------------------------------+
//|                                    PropFirm_Live_Breach_Line.mq5 |
//|                                    Copyright 2026, Nazim Yurtcan |
//|                             https://www.mql5.com/en/users/nzmyrtcn |
//+------------------------------------------------------------------+
// Note: Real-time single-chart daily floor projection. Historical M1 replay and static code auditing require an offline report parser.
#property copyright   "Copyright 2026, Nazim Yurtcan"
#property link        "https://www.mql5.com/en/users/nzmyrtcn"
#property version     "1.00"
#property description "Real-time daily drawdown floor and exact breach price projection on the active symbol."
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots   2
#property indicator_type1   DRAW_NONE
#property indicator_label1  "Breach Price"
#property indicator_type2   DRAW_NONE
#property indicator_label2  "Remaining Buffer ($)"

//--- Enumerations
enum ENUM_BASE_MODE
  {
   BASE_BALANCE_ONLY,              // Balance Only (00:00 Server Time)
   BASE_HIGHEST_OF_BALANCE_EQUITY  // Higher of Balance or Equity (00:00 HWM)
  };

//--- Input parameters
input ENUM_BASE_MODE  InpBaseMode        = BASE_HIGHEST_OF_BALANCE_EQUITY; // Daily Reset Reference Rule (00:00 Server Time)
input double          InpDailyLossPct    = 5.0;                            // Max Daily Loss Limit (%)
input double          InpManualStartBase = 0.0;                            // Manual 00:00 Reference Override (0 = Auto)
input color           InpBreachLineColor = clrCrimson;                     // Breach Line Color
input ENUM_LINE_STYLE InpBreachLineStyle = STYLE_SOLID;                    // Breach Line Style
input int             InpBreachLineWidth = 2;                              // Breach Line Width
input int             InpPanelX          = 20;                             // HUD Panel X Offset (Top-Right)
input int             InpPanelY          = 20;                             // HUD Panel Y Offset (Top-Right)

//--- Constants
const string PREFIX         = "PFLBL_";
const string OBJ_BG         = PREFIX + "BG";
const string OBJ_SEP        = PREFIX + "SEP";
const string OBJ_HLINE_NAME = PREFIX + "BREACH_HLINE";

const color  CLR_PANEL_BG   = C'22,26,35';
const color  CLR_PANEL_BDR  = C'58,68,88';
const color  CLR_HDR_TEXT   = C'230,236,245';
const color  CLR_BODY_TEXT  = C'195,205,220';
const color  CLR_SAFE_GREEN = C'46,204,113';
const color  CLR_WARN_AMBER = C'243,156,18';
const color  CLR_DANGER_RED = C'255,75,75';

//--- Indicator buffers
double ExtBreachPriceBuf[];
double ExtRemBufferBuf[];

//--- Global variables
datetime g_lastObservedDay   = 0;
ulong    g_lastExecTickMs    = 0;
datetime g_cachedDay         = 0;
double   g_cachedBalance     = -1.0;
double   g_cachedMidnightBal = 0.0;
ulong    g_lastHistorySyncMs = 0;
bool     g_origShowDescr     = false;
double   g_lastBreachPrice   = 0.0;
double   g_lastRemBuffer     = 0.0;

//+------------------------------------------------------------------+
//| Format currency value                                            |
//+------------------------------------------------------------------+
string FmtCurrency(const double val)
  {
   return((val < 0.0 ? "-$" : "$") + DoubleToString(MathAbs(val), 2));
  }

//+------------------------------------------------------------------+
//| Reconstruct 00:00 server balance with 5s TTL cache               |
//+------------------------------------------------------------------+
double GetMidnightBalance(const datetime startOfDay)
  {
   double curBal = AccountInfoDouble(ACCOUNT_BALANCE);
   if(startOfDay <= 0)
      return(curBal);

   ulong nowMs = GetTickCount64();
   if(startOfDay == g_cachedDay && MathAbs(curBal - g_cachedBalance) < 0.005 && (nowMs - g_lastHistorySyncMs) < 5000)
      return(g_cachedMidnightBal);

   if(!HistorySelect(startOfDay, TimeCurrent() + 86400))
      return((g_cachedDay == startOfDay && g_cachedBalance >= 0.0) ? g_cachedMidnightBal : curBal);

   double realizedToday = 0.0;
   int totalDeals = HistoryDealsTotal();

   for(int i = 0; i < totalDeals; i++)
     {
      ulong ticket = HistoryDealGetTicket(i);
      if(ticket == 0)
         continue;

      ENUM_DEAL_TYPE dealType = (ENUM_DEAL_TYPE)HistoryDealGetInteger(ticket, DEAL_TYPE);
      if(dealType != DEAL_TYPE_BUY && dealType != DEAL_TYPE_SELL)
         continue;

      ENUM_DEAL_ENTRY entry = (ENUM_DEAL_ENTRY)HistoryDealGetInteger(ticket, DEAL_ENTRY);
      if(entry == DEAL_ENTRY_IN || entry == DEAL_ENTRY_OUT || entry == DEAL_ENTRY_INOUT || entry == DEAL_ENTRY_OUT_BY)
        {
         realizedToday += HistoryDealGetDouble(ticket, DEAL_PROFIT)
                        + HistoryDealGetDouble(ticket, DEAL_SWAP)
                        + HistoryDealGetDouble(ticket, DEAL_COMMISSION)
                        + HistoryDealGetDouble(ticket, DEAL_FEE);
        }
     }

   double midnightBal = curBal - realizedToday;
   g_cachedDay         = startOfDay;
   g_cachedBalance     = curBal;
   g_cachedMidnightBal = midnightBal;
   g_lastHistorySyncMs = nowMs;

   return(midnightBal);
  }

//+------------------------------------------------------------------+
//| Resolve daily reference base and status tag                      |
//+------------------------------------------------------------------+
double GetStartReference(const datetime startOfDay, string &srcTag)
  {
   if(InpManualStartBase > 0.0)
     {
      srcTag = "MANUAL OVERRIDE";
      return(InpManualStartBase);
     }

   double midnightBal = GetMidnightBalance(startOfDay);
   double curEquity   = AccountInfoDouble(ACCOUNT_EQUITY);
   long   loginId     = AccountInfoInteger(ACCOUNT_LOGIN);

   string gvKey    = PREFIX + "HWM_" + IntegerToString(loginId);
   string gvDayKey = PREFIX + "DAY_" + IntegerToString(loginId);

   datetime now             = TimeCurrent();
   bool     inResetWindow   = (startOfDay > 0 && now >= startOfDay && (now - startOfDay) <= 300);
   bool     liveDayChanged  = (g_lastObservedDay != 0 && startOfDay > g_lastObservedDay);

   if(startOfDay > 0)
      g_lastObservedDay = startOfDay;

   bool hasTodaySnapshot = (GlobalVariableCheck(gvKey) &&
                            GlobalVariableCheck(gvDayKey) &&
                            (datetime)GlobalVariableGet(gvDayKey) == startOfDay);

   if((inResetWindow || liveDayChanged) && !hasTodaySnapshot)
     {
      GlobalVariableSet(gvKey, MathMax(midnightBal, curEquity));
      GlobalVariableSet(gvDayKey, (double)startOfDay);
      hasTodaySnapshot = true;
     }

   if(InpBaseMode == BASE_BALANCE_ONLY || !hasTodaySnapshot)
     {
      srcTag = "AUTO (00:00 Balance)";
      return(midnightBal);
     }

   srcTag = "AUTO (00:00 HWM)";
   return(MathMax(midnightBal, GlobalVariableGet(gvKey)));
  }

//+------------------------------------------------------------------+
//| Calculate net open volume on active symbol                       |
//+------------------------------------------------------------------+
double GetSymbolNetLots(double &buyLots, double &sellLots)
  {
   buyLots  = 0.0;
   sellLots = 0.0;

   int totalPos = PositionsTotal();
   for(int i = 0; i < totalPos; i++)
     {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0 || PositionGetString(POSITION_SYMBOL) != _Symbol)
         continue;

      double vol = PositionGetDouble(POSITION_VOLUME);
      ENUM_POSITION_TYPE posType = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);

      if(posType == POSITION_TYPE_BUY)
         buyLots += vol;
      else if(posType == POSITION_TYPE_SELL)
         sellLots += vol;
     }

   return(buyLots - sellLots);
  }

//+------------------------------------------------------------------+
//| Solve exact breach price with OrderCalcProfit calibration        |
//+------------------------------------------------------------------+
bool SolveBreachPrice(const double netLots,
                      const double remBuffer,
                      double &breachPrice,
                      double &pipsAway)
  {
   breachPrice = 0.0;
   pipsAway    = 0.0;

   double absLots = MathAbs(netLots);
   if(absLots < 1e-5 || remBuffer <= 0.0)
      return(false);

   double tickVal  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double bid      = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double ask      = SymbolInfoDouble(_Symbol, SYMBOL_ASK);

   if(tickVal <= 0.0 || tickSize <= 0.0 || bid <= 0.0 || ask <= 0.0)
      return(false);

   bool            isLong      = (netLots > 0.0);
   double          refPrice    = isLong ? bid : ask;
   ENUM_ORDER_TYPE ordType     = isLong ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
   double          lossPerUnit = (tickVal / tickSize) * absLots;

   if(lossPerUnit <= 0.0)
      return(false);

   double linearDelta = remBuffer / lossPerUnit;
   double estPrice    = isLong ? (refPrice - linearDelta) : (refPrice + linearDelta);

   if(estPrice <= 0.0)
      return(false);

   double calcProfit = 0.0;
   double finalPrice = estPrice;

   if(OrderCalcProfit(ordType, _Symbol, absLots, refPrice, estPrice, calcProfit))
     {
      double modeledLoss = MathAbs(calcProfit);
      if(modeledLoss > 1e-5)
        {
         double adjDelta = linearDelta * (remBuffer / modeledLoss);
         finalPrice = isLong ? (refPrice - adjDelta) : (refPrice + adjDelta);
        }
     }

   if(finalPrice <= 0.0)
      return(false);

   breachPrice = NormalizeDouble(finalPrice, _Digits);

   double pipSize = (_Digits == 3 || _Digits == 5) ? (_Point * 10.0) : _Point;
   if(pipSize <= 0.0)
      pipSize = 0.0001;

   pipsAway = MathAbs(refPrice - breachPrice) / pipSize;
   return(true);
  }

//+------------------------------------------------------------------+
//| Create or update rectangle label                                 |
//+------------------------------------------------------------------+
void SetRectLabel(const string name,
                  const int xDist,
                  const int yDist,
                  const int xSize,
                  const int ySize,
                  const color bgClr,
                  const color bdrClr)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_RIGHT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_SELECTED, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }

   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, xDist);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, yDist);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, xSize);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, ySize);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, bgClr);
   ObjectSetInteger(0, name, OBJPROP_COLOR, bdrClr);
  }

//+------------------------------------------------------------------+
//| Create or update text label                                      |
//+------------------------------------------------------------------+
void SetTextLabel(const string name,
                  const int xDist,
                  const int yDist,
                  const string text,
                  const color clr,
                  const int fontSize)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_RIGHT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_SELECTED, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }

   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, xDist);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, yDist);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, fontSize);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
  }

//+------------------------------------------------------------------+
//| Update or delete horizontal breach line                          |
//+------------------------------------------------------------------+
void UpdateBreachLine(const bool visible,
                      const double breachPrice,
                      const double netLots,
                      const double remBuffer)
  {
   if(!visible || breachPrice <= 0.0)
     {
      if(ObjectFind(0, OBJ_HLINE_NAME) >= 0)
         ObjectDelete(0, OBJ_HLINE_NAME);
      return;
     }

   if(ObjectFind(0, OBJ_HLINE_NAME) < 0)
     {
      ObjectCreate(0, OBJ_HLINE_NAME, OBJ_HLINE, 0, 0, breachPrice);
      ObjectSetInteger(0, OBJ_HLINE_NAME, OBJPROP_BACK, false);
      ObjectSetInteger(0, OBJ_HLINE_NAME, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, OBJ_HLINE_NAME, OBJPROP_SELECTED, false);
      ObjectSetInteger(0, OBJ_HLINE_NAME, OBJPROP_HIDDEN, false);
     }

   string desc = "DAILY BREACH LEVEL [" + DoubleToString(netLots, 2) +
                 " Lots] | Buffer: $" + DoubleToString(remBuffer, 2);

   ObjectSetDouble(0, OBJ_HLINE_NAME, OBJPROP_PRICE, breachPrice);
   ObjectSetInteger(0, OBJ_HLINE_NAME, OBJPROP_COLOR, InpBreachLineColor);
   ObjectSetInteger(0, OBJ_HLINE_NAME, OBJPROP_STYLE, InpBreachLineStyle);
   ObjectSetInteger(0, OBJ_HLINE_NAME, OBJPROP_WIDTH, InpBreachLineWidth);
   ObjectSetString(0, OBJ_HLINE_NAME, OBJPROP_TEXT, desc);
   ObjectSetString(0, OBJ_HLINE_NAME, OBJPROP_TOOLTIP, desc);
  }

//+------------------------------------------------------------------+
//| Main calculation and HUD refresh routine                         |
//+------------------------------------------------------------------+
void RefreshMonitor(const bool isTimerCall = false)
  {
   ulong nowTickMs = GetTickCount64();
   if(!isTimerCall && g_lastExecTickMs > 0 && (nowTickMs - g_lastExecTickMs) < 250)
      return;

   g_lastExecTickMs = nowTickMs;

   datetime startOfDay = iTime(_Symbol, PERIOD_D1, 0);
   if(startOfDay <= 0)
     {
      datetime srvNow = TimeCurrent();
      startOfDay = srvNow - (srvNow % 86400);
     }

   string srcTag        = "";
   double startRef      = GetStartReference(startOfDay, srcTag);
   double dailyLimit    = startRef * (InpDailyLossPct / 100.0);
   double breachEq      = startRef - dailyLimit;
   double remBuffer     = AccountInfoDouble(ACCOUNT_EQUITY) - breachEq;
   double bufferLeftPct = (dailyLimit > 0.0) ? (remBuffer / dailyLimit) * 100.0 : 0.0;

   double buyLots  = 0.0;
   double sellLots = 0.0;
   double netLots  = GetSymbolNetLots(buyLots, sellLots);

   bool isBreached = (remBuffer <= 0.0);
   bool isFlat     = (MathAbs(netLots) < 1e-5);

   double breachPrice = 0.0;
   double pipsAway    = 0.0;
   bool   lineValid   = (!isBreached && !isFlat) ? SolveBreachPrice(netLots, remBuffer, breachPrice, pipsAway) : false;

   g_lastBreachPrice = lineValid ? breachPrice : 0.0;
   g_lastRemBuffer   = remBuffer;

   UpdateBreachLine(lineValid, breachPrice, netLots, remBuffer);

   string row0      = "PROP FIRM DAILY BREACH MONITOR";
   string row1      = "00:00 BaseMode : " + FmtCurrency(startRef) + " [" + srcTag + "]";
   string row2      = "Hard Breach Eq : " + FmtCurrency(breachEq) + " (-" + DoubleToString(InpDailyLossPct, 2) + "%)";
   string row3      = "";
   color  clrBuffer = CLR_SAFE_GREEN;

   if(isBreached)
     {
      row3      = "Rem. Buffer    : STATUS: BREACHED (" + FmtCurrency(remBuffer) + ")";
      clrBuffer = CLR_DANGER_RED;
     }
   else
     {
      row3 = "Rem. Buffer    : " + FmtCurrency(remBuffer) + " (" + DoubleToString(bufferLeftPct, 1) + "% left)";
      if(bufferLeftPct > 50.0)
         clrBuffer = CLR_SAFE_GREEN;
      else if(bufferLeftPct >= 25.0)
         clrBuffer = CLR_WARN_AMBER;
      else
         clrBuffer = CLR_DANGER_RED;
     }

   string row4 = "";
   if(isFlat)
      row4 = "Symbol Net Vol : INACTIVE (0.00 Net Lots)";
   else
      row4 = "Symbol Net Vol : " + (netLots > 0.0 ? "+" : "") + DoubleToString(netLots, 2) +
             " Lots (" + (netLots > 0.0 ? "Long" : "Short") + ")";

   string row5      = "";
   color  clrBreach = CLR_BODY_TEXT;

   if(isBreached)
     {
      row5      = "Breach Price   : STATUS: BREACHED";
      clrBreach = CLR_DANGER_RED;
     }
   else if(isFlat)
     {
      row5 = "Breach Price   : INACTIVE (0.00 Net Lots)";
     }
   else if(!lineValid)
     {
      row5 = "Breach Price   : UNREACHABLE (Safe < 0)";
     }
   else
     {
      row5      = "Breach Price   : " + DoubleToString(breachPrice, _Digits) +
                  " (" + DoubleToString(pipsAway, 1) + " pips away)";
      clrBreach = clrBuffer;
     }

   int    dpi         = (int)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   double dpiScale    = (dpi > 96) ? ((double)dpi / 96.0) : 1.0;
   int    panelWidth  = (int)MathRound(436.0 * dpiScale);
   int    panelHeight = (int)MathRound(152.0 * dpiScale);
   int    padX        = (int)MathRound(14.0 * dpiScale);
   int    padY        = (int)MathRound(10.0 * dpiScale);
   int    rowHeight   = (int)MathRound(21.0 * dpiScale);
   int    hdrHeight   = (int)MathRound(26.0 * dpiScale);
   int    boxXDist    = InpPanelX + panelWidth;
   int    textXDist   = boxXDist - padX;

   SetRectLabel(OBJ_BG, boxXDist, InpPanelY, panelWidth, panelHeight, CLR_PANEL_BG, CLR_PANEL_BDR);
   SetRectLabel(OBJ_SEP, textXDist, InpPanelY + padY + (int)MathRound(20.0 * dpiScale), panelWidth - (2 * padX), 1, CLR_PANEL_BDR, CLR_PANEL_BDR);

   int yCursor = InpPanelY + padY;
   SetTextLabel(PREFIX + "ROW_0", textXDist, yCursor, row0, CLR_HDR_TEXT, 9);
   yCursor += hdrHeight;
   SetTextLabel(PREFIX + "ROW_1", textXDist, yCursor, row1, CLR_BODY_TEXT, 9);
   yCursor += rowHeight;
   SetTextLabel(PREFIX + "ROW_2", textXDist, yCursor, row2, CLR_BODY_TEXT, 9);
   yCursor += rowHeight;
   SetTextLabel(PREFIX + "ROW_3", textXDist, yCursor, row3, clrBuffer, 9);
   yCursor += rowHeight;
   SetTextLabel(PREFIX + "ROW_4", textXDist, yCursor, row4, CLR_BODY_TEXT, 9);
   yCursor += rowHeight;
   SetTextLabel(PREFIX + "ROW_5", textXDist, yCursor, row5, clrBreach, 9);

   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpDailyLossPct <= 0.0 || InpDailyLossPct >= 100.0)
     {
      Print("PropFirm_Live_Breach_Line: Invalid InpDailyLossPct (must be between 0 and 100).");
      return(INIT_PARAMETERS_INCORRECT);
     }

   SetIndexBuffer(0, ExtBreachPriceBuf, INDICATOR_DATA);
   SetIndexBuffer(1, ExtRemBufferBuf, INDICATOR_DATA);
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, 0.0);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, 0.0);

   g_origShowDescr = (bool)ChartGetInteger(0, CHART_SHOW_OBJECT_DESCR, 0);
   ChartSetInteger(0, CHART_SHOW_OBJECT_DESCR, true);

   EventSetMillisecondTimer(500);
   RefreshMonitor(true);
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ChartSetInteger(0, CHART_SHOW_OBJECT_DESCR, g_origShowDescr);
   ObjectsDeleteAll(0, PREFIX);
   ChartRedraw(0);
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
   if(prev_calculated == 0)
     {
      ArrayInitialize(ExtBreachPriceBuf, 0.0);
      ArrayInitialize(ExtRemBufferBuf, 0.0);
     }

   RefreshMonitor(false);

   if(rates_total > 0)
     {
      ExtBreachPriceBuf[rates_total - 1] = g_lastBreachPrice;
      ExtRemBufferBuf[rates_total - 1]   = g_lastRemBuffer;
     }

   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Timer event handler                                              |
//+------------------------------------------------------------------+
void OnTimer()
  {
   RefreshMonitor(true);
  }
//+------------------------------------------------------------------+

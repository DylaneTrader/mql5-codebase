//+------------------------------------------------------------------+
//|                                Broker_Rollover_Spread_Logger.mq5 |
//|                                    Copyright 2026, Nazim Yurtcan |
//|                             https://www.mql5.com/en/users/nzmyrtcn |
//+------------------------------------------------------------------+
// Note: Real-time single-symbol rollover spread logger and EA guard. Multi-pair M1 replay and offline HTML report auditing require a dedicated report parser.
#property copyright   "Copyright 2026, Nazim Yurtcan"
#property link        "https://www.mql5.com/en/users/nzmyrtcn"
#property version     "1.00"
#property description "Logs midnight rollover bid-ask spread spikes and exposes iCustom guard buffers for Expert Advisors."
#property indicator_chart_window
#property indicator_buffers 3
#property indicator_plots   3
#property indicator_type1   DRAW_NONE
#property indicator_label1  "Rollover Guard Flag (1=Block, 0=Safe)"
#property indicator_type2   DRAW_NONE
#property indicator_label2  "Current Spread (Points)"
#property indicator_type3   DRAW_NONE
#property indicator_label3  "Session Peak Spread (Points)"

//--- Input parameters
input int    InpRolloverStartHour = 23;          // Rollover Window Start Hour (Server Time)
input int    InpRolloverStartMin  = 55;          // Rollover Window Start Minute
input int    InpRolloverEndHour   = 0;           // Rollover Window End Hour (Server Time)
input int    InpRolloverEndMin    = 10;          // Rollover Window End Minute
input double InpSpikeMultiplier   = 3.0;         // Spike Alert Multiplier vs Baseline (e.g. 3.0x)
input int    InpMinSpikePts       = 25;          // Minimum Spread Points Required for Spike Alert
input int    InpMaxSafeSpreadPts  = 0;           // Hard Spread Cap Points (0 = Disabled, Use Multiplier)
input bool   InpLogToExperts      = true;        // Print Rollover Spike Summary to Experts Log
input bool   InpWriteCsvLog       = false;       // Append Session Summary to MQL5/Files CSV
input bool   InpSaveGlobalVar     = true;        // Persist Session Peak in Terminal GlobalVariable
input int    InpPanelX            = 20;          // HUD Panel X Offset (Top-Right)
input int    InpPanelY            = 20;          // HUD Panel Y Offset (Top-Right)

//--- Constants
const string PREFIX           = "BRSL_";
const string OBJ_BG           = PREFIX + "BG";
const string OBJ_SEP          = PREFIX + "SEP";
const int    MIN_BASE_BARS    = 15;

const color  CLR_PANEL_BG     = C'22,26,35';
const color  CLR_PANEL_BDR    = C'58,68,88';
const color  CLR_HDR_TEXT     = C'230,236,245';
const color  CLR_BODY_TEXT    = C'195,205,220';
const color  CLR_SAFE_GREEN   = C'46,204,113';
const color  CLR_WARN_AMBER   = C'243,156,18';
const color  CLR_DANGER_RED   = C'255,75,75';

//--- Indicator buffers
double ExtGuardFlagBuf[];
double ExtCurSpreadBuf[];
double ExtPeakSpreadBuf[];

//--- Global state variables
ulong    g_lastHudRenderMs   = 0;
double   g_baselineSpreadPts = 0.0;
int      g_baselineBarCount  = 0;
datetime g_lastBaseBarTime   = 0;
double   g_barSpreadSum      = 0.0;
int      g_barSpreadTicks    = 0;
double   g_peakSpreadPts     = 0.0;
datetime g_peakSpreadTime    = 0;
double   g_curSpreadPts      = 0.0;
double   g_guardFlagVal      = 0.0;
bool     g_inRolloverWindow  = false;
bool     g_wasInRolloverWin  = false;
bool     g_breachLoggedInWin = false;
datetime g_activeSessionId   = 0;
bool     g_isTesterMode      = false;
bool     g_isVisualMode      = false;
bool     g_seedAttempted     = false;
string   g_gvPeakKey         = "";
string   g_gvPeakTimeKey     = "";
string   g_gvBaseKey         = "";
string   g_gvSessionKey      = "";

//+------------------------------------------------------------------+
//| Check if server time falls within rollover window and get ID     |
//+------------------------------------------------------------------+
bool EvaluateRolloverWindow(const datetime srvTime, datetime &sessionId)
  {
   MqlDateTime dt;
   if(srvTime <= 86400 || !TimeToStruct(srvTime, dt))
     {
      sessionId = 0;
      return(false);
     }

   int curMins       = dt.hour * 60 + dt.min;
   int startMins     = InpRolloverStartHour * 60 + InpRolloverStartMin;
   int endMins       = InpRolloverEndHour * 60 + InpRolloverEndMin;
   datetime dayStart = srvTime - (srvTime % 86400);

   if(startMins > endMins)
     {
      if(curMins >= startMins)
        {
         sessionId = dayStart + 86400;
         return(true);
        }
      if(curMins < endMins)
        {
         sessionId = dayStart;
         return(true);
        }
      sessionId = dayStart;
      return(false);
     }
   else if(startMins < endMins)
     {
      sessionId = dayStart;
      return(curMins >= startMins && curMins < endMins);
     }

   sessionId = dayStart;
   return(false);
  }

//+------------------------------------------------------------------+
//| Seed daytime baseline spread from historical bar spreads         |
//+------------------------------------------------------------------+
void SeedBaselineFromBars(const int rates_total,
                          const datetime &time[],
                          const int &spread[])
  {
   if(g_seedAttempted || g_baselineBarCount >= MIN_BASE_BARS || rates_total <= 2)
      return;
   g_seedAttempted = true;

   int    lookback = MathMin(rates_total - 1, 240);
   double sumPts   = 0.0;
   int    cnt      = 0;

   for(int i = rates_total - 2; i >= rates_total - 1 - lookback && i >= 0; i--)
     {
      datetime dummyId = 0;
      if(EvaluateRolloverWindow(time[i], dummyId))
         continue;

      if(spread[i] > 0)
        {
         sumPts += (double)spread[i];
         cnt++;
        }
     }

   if(cnt > 0)
     {
      g_baselineSpreadPts = sumPts / (double)cnt;
      g_baselineBarCount  = cnt;
      g_lastBaseBarTime   = time[rates_total - 1];
      if(cnt >= MIN_BASE_BARS && InpSaveGlobalVar && !g_isTesterMode)
         GlobalVariableSet(g_gvBaseKey, g_baselineSpreadPts);
     }
  }

//+------------------------------------------------------------------+
//| Read live bid-ask spread in points                               |
//+------------------------------------------------------------------+
double GetLiveSpreadPoints()
  {
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);

   if(ask > 0.0 && bid > 0.0 && _Point > 0.0)
     {
      double diff = (ask - bid) / _Point;
      if(diff >= 0.0)
         return(MathRound(diff));
     }

   long spr = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   if(spr > 0)
      return((double)spr);

   return(0.0);
  }

//+------------------------------------------------------------------+
//| Append completed rollover session summary to CSV file            |
//+------------------------------------------------------------------+
void WriteSessionCsvRow(const datetime sessionDateRef,
                        const double peakPts,
                        const datetime peakTime,
                        const double basePts)
  {
   if(!InpWriteCsvLog || g_isTesterMode)
      return;

   string fileName = "Rollover_Spread_Log_" + _Symbol + ".csv";
   bool   exists   = FileIsExist(fileName);
   int    handle   = FileOpen(fileName, FILE_READ | FILE_WRITE | FILE_CSV | FILE_ANSI | FILE_SHARE_READ, ',');

   if(handle == INVALID_HANDLE)
      return;

   if(!exists || FileSize(handle) == 0)
     {
      FileWrite(handle, "Date", "Symbol", "Window", "Baseline_Pts", "Peak_Pts", "Peak_Time", "Spike_Ratio");
     }

   FileSeek(handle, 0, SEEK_END);

   string winStr   = StringFormat("%02d:%02d-%02d:%02d",
                                  InpRolloverStartHour, InpRolloverStartMin,
                                  InpRolloverEndHour, InpRolloverEndMin);
   string dateStr  = TimeToString(sessionDateRef, TIME_DATE);
   string pkTmStr  = (peakTime > 0) ? TimeToString(peakTime, TIME_SECONDS) : "N/A";
   double ratioVal = (basePts > 0.0) ? (peakPts / basePts) : 1.0;

   FileWrite(handle,
             dateStr,
             _Symbol,
             winStr,
             DoubleToString(basePts, 1),
             DoubleToString(peakPts, 0),
             pkTmStr,
             DoubleToString(ratioVal, 2));
   FileClose(handle);
  }

//+------------------------------------------------------------------+
//| Create or update rectangle label for HUD panel                   |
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
//| Create or update text label for HUD panel                        |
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
//| Render DPI-scaled HUD panel on chart                             |
//+------------------------------------------------------------------+
void RenderHudPanel()
  {
   if(g_isTesterMode && !g_isVisualMode)
      return;

   bool   baseReady = (g_baselineBarCount >= MIN_BASE_BARS && g_baselineSpreadPts > 0.0);
   double safeBase  = baseReady ? g_baselineSpreadPts : 0.0;

   double pipFactor = (_Digits == 3 || _Digits == 5) ? 10.0 : 1.0;
   double curPips   = (pipFactor > 0.0) ? (g_curSpreadPts / pipFactor) : g_curSpreadPts;
   double peakPips  = (pipFactor > 0.0) ? (g_peakSpreadPts / pipFactor) : g_peakSpreadPts;
   double curRatio  = (safeBase > 0.0) ? (g_curSpreadPts / safeBase) : 1.0;
   double peakRatio = (safeBase > 0.0) ? (g_peakSpreadPts / safeBase) : 1.0;

   string winTag = StringFormat("%02d:%02d-%02d:%02d",
                                InpRolloverStartHour, InpRolloverStartMin,
                                InpRolloverEndHour, InpRolloverEndMin);
   string pkTimeTag = (g_peakSpreadTime > 0) ? TimeToString(g_peakSpreadTime, TIME_SECONDS) : "--:--:--";

   string row0 = "BROKER ROLLOVER SPREAD LOGGER v1.00";
   string row1 = "Rollover Win   : " + winTag + (g_inRolloverWindow ? " [ACTIVE WINDOW]" : " [DAYTIME STANDBY]");
   string row2 = StringFormat("Current Spread : %.0f pts (%.1f pips | %.1fx Base)", g_curSpreadPts, curPips, curRatio);
   string row3 = StringFormat("Session Peak   : %.0f pts (%.1f pips @ %s)", g_peakSpreadPts, peakPips, pkTimeTag);
   string row4 = baseReady
                 ? StringFormat("Rolling Base   : %.1f pts | Mult: %.1fx (Peak: %.1fx)", safeBase, InpSpikeMultiplier, peakRatio)
                 : StringFormat("Rolling Base   : CALIBRATING (%d/%d bars)", g_baselineBarCount, MIN_BASE_BARS);

   string row5      = "";
   color  clrStatus = CLR_SAFE_GREEN;

   if(g_guardFlagVal >= 1.0)
     {
      row5      = "EA Guard Buffer: BLOCK (1.0) [SPREAD SPIKE]";
      clrStatus = CLR_DANGER_RED;
     }
   else if(g_inRolloverWindow)
     {
      row5      = "EA Guard Buffer: CLEAR (0.0) [Window Monitored]";
      clrStatus = CLR_WARN_AMBER;
     }
   else
     {
      row5      = "EA Guard Buffer: SAFE (0.0) [Normal Session]";
      clrStatus = CLR_SAFE_GREEN;
     }

   double effSpikeFloor = MathMax((double)InpMinSpikePts, safeBase * InpSpikeMultiplier);

   color clrCur = CLR_BODY_TEXT;
   if(InpMaxSafeSpreadPts > 0 && g_curSpreadPts >= InpMaxSafeSpreadPts)
      clrCur = CLR_DANGER_RED;
   else if(baseReady && g_curSpreadPts >= effSpikeFloor)
      clrCur = CLR_DANGER_RED;
   else if(g_inRolloverWindow)
      clrCur = CLR_WARN_AMBER;

   color clrPeak = CLR_BODY_TEXT;
   if(InpMaxSafeSpreadPts > 0 && g_peakSpreadPts >= InpMaxSafeSpreadPts)
      clrPeak = CLR_DANGER_RED;
   else if(baseReady && g_peakSpreadPts >= effSpikeFloor)
      clrPeak = CLR_DANGER_RED;
   else if(g_peakSpreadPts > 0.0)
      clrPeak = CLR_WARN_AMBER;

   int    dpi         = (int)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   double dpiScale    = (dpi > 96) ? ((double)dpi / 96.0) : 1.0;
   int    panelWidth  = (int)MathRound(442.0 * dpiScale);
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
   SetTextLabel(PREFIX + "ROW_1", textXDist, yCursor, row1, g_inRolloverWindow ? CLR_WARN_AMBER : CLR_BODY_TEXT, 9);
   yCursor += rowHeight;
   SetTextLabel(PREFIX + "ROW_2", textXDist, yCursor, row2, clrCur, 9);
   yCursor += rowHeight;
   SetTextLabel(PREFIX + "ROW_3", textXDist, yCursor, row3, clrPeak, 9);
   yCursor += rowHeight;
   SetTextLabel(PREFIX + "ROW_4", textXDist, yCursor, row4, CLR_BODY_TEXT, 9);
   yCursor += rowHeight;
   SetTextLabel(PREFIX + "ROW_5", textXDist, yCursor, row5, clrStatus, 9);

   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Main calculation, logging, and HUD refresh routine               |
//+------------------------------------------------------------------+
void RefreshMonitor(const bool isTimerCall = false)
  {
   datetime srvNow    = TimeCurrent();
   if(srvNow <= 86400)
      srvNow = TimeTradeServer();
   datetime sessionId = 0;
   g_inRolloverWindow = EvaluateRolloverWindow(srvNow, sessionId);
   g_curSpreadPts     = GetLiveSpreadPoints();

   if(g_inRolloverWindow && (!g_wasInRolloverWin || sessionId != g_activeSessionId))
     {
      if(g_activeSessionId != sessionId)
        {
         g_peakSpreadPts     = g_curSpreadPts;
         g_peakSpreadTime    = srvNow;
         g_breachLoggedInWin = false;
         g_activeSessionId   = sessionId;

         if(InpSaveGlobalVar && !g_isTesterMode)
           {
            GlobalVariableSet(g_gvPeakKey, g_peakSpreadPts);
            GlobalVariableSet(g_gvPeakTimeKey, (double)g_peakSpreadTime);
            GlobalVariableSet(g_gvSessionKey, (double)g_activeSessionId);
           }
        }
     }

   if(!g_inRolloverWindow && g_wasInRolloverWin)
     {
      bool     baseReady  = (g_baselineBarCount >= MIN_BASE_BARS && g_baselineSpreadPts > 0.0);
      double   baseRef    = baseReady ? g_baselineSpreadPts : g_peakSpreadPts;
      double   pkRatio    = (baseRef > 0.0) ? (g_peakSpreadPts / baseRef) : 1.0;
      datetime sessRefDay = (g_activeSessionId > 0) ? g_activeSessionId : srvNow;

      if(InpLogToExperts && g_peakSpreadPts > 0.0)
        {
         PrintFormat("BRSL [%s] Rollover Window Closed (%s) | Peak Spread: %.0f pts at %s | Baseline: %.1f pts (%.1fx)",
                     _Symbol,
                     TimeToString(sessRefDay, TIME_DATE),
                     g_peakSpreadPts,
                     TimeToString(g_peakSpreadTime, TIME_SECONDS),
                     baseRef,
                     pkRatio);
        }

      WriteSessionCsvRow(sessRefDay, g_peakSpreadPts, g_peakSpreadTime, baseRef);
     }

   g_wasInRolloverWin = g_inRolloverWindow;

   if(!g_inRolloverWindow)
     {
      datetime curMinBar = srvNow - (srvNow % 60);
      if(g_lastBaseBarTime == 0)
         g_lastBaseBarTime = curMinBar;

      if(curMinBar > g_lastBaseBarTime && g_barSpreadTicks > 0)
        {
         double barAvg = g_barSpreadSum / (double)g_barSpreadTicks;
         if(g_baselineSpreadPts <= 0.0 || g_baselineBarCount == 0)
           {
            g_baselineSpreadPts = barAvg;
            g_baselineBarCount  = 1;
           }
         else if(g_baselineBarCount < MIN_BASE_BARS)
           {
            g_baselineSpreadPts = ((g_baselineSpreadPts * g_baselineBarCount) + barAvg) / (double)(g_baselineBarCount + 1);
            g_baselineBarCount++;
           }
         else
           {
            double cappedBar = MathMin(barAvg, g_baselineSpreadPts * InpSpikeMultiplier);
            g_baselineSpreadPts = (g_baselineSpreadPts * 0.98) + (cappedBar * 0.02);
           }

         g_barSpreadSum    = 0.0;
         g_barSpreadTicks  = 0;
         g_lastBaseBarTime = curMinBar;

         if(InpSaveGlobalVar && !g_isTesterMode)
            GlobalVariableSet(g_gvBaseKey, g_baselineSpreadPts);
        }

      if(g_curSpreadPts > 0.0)
        {
         g_barSpreadSum += g_curSpreadPts;
         g_barSpreadTicks++;
        }
     }
   else
     {
      if(g_curSpreadPts >= g_peakSpreadPts)
        {
         g_peakSpreadPts  = g_curSpreadPts;
         g_peakSpreadTime = srvNow;

         if(InpSaveGlobalVar && !g_isTesterMode)
           {
            GlobalVariableSet(g_gvPeakKey, g_peakSpreadPts);
            GlobalVariableSet(g_gvPeakTimeKey, (double)g_peakSpreadTime);
            GlobalVariableSet(g_gvSessionKey, (double)g_activeSessionId);
           }
        }
     }

   bool   baseReady     = (g_baselineBarCount >= MIN_BASE_BARS && g_baselineSpreadPts > 0.0);
   double safeBase      = baseReady ? g_baselineSpreadPts : 0.0;
   double effSpikeFloor = MathMax((double)InpMinSpikePts, safeBase * InpSpikeMultiplier);
   bool   isSpike       = ((InpMaxSafeSpreadPts > 0 && g_curSpreadPts >= InpMaxSafeSpreadPts) ||
                           (baseReady && g_curSpreadPts >= effSpikeFloor));

   if(g_inRolloverWindow && isSpike)
     {
      g_guardFlagVal = 1.0;
      if(InpLogToExperts && !g_breachLoggedInWin)
        {
         PrintFormat("BRSL [%s] ROLLOVER SPIKE ALERT | Spread: %.0f pts (Baseline: %.1f pts, Threshold: %.1f pts)",
                     _Symbol, g_curSpreadPts, safeBase, effSpikeFloor);
         g_breachLoggedInWin = true;
        }
     }
   else
     {
      g_guardFlagVal = 0.0;
     }

   if(!g_isTesterMode || g_isVisualMode)
     {
      ulong nowMs = GetTickCount64();
      if(isTimerCall || g_lastHudRenderMs == 0 || (nowMs - g_lastHudRenderMs) >= 200)
        {
         g_lastHudRenderMs = nowMs;
         RenderHudPanel();
        }
     }
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpRolloverStartHour < 0 || InpRolloverStartHour > 23 ||
      InpRolloverStartMin  < 0 || InpRolloverStartMin  > 59 ||
      InpRolloverEndHour   < 0 || InpRolloverEndHour   > 23 ||
      InpRolloverEndMin    < 0 || InpRolloverEndMin    > 59)
     {
      Print("Broker_Rollover_Spread_Logger: Invalid rollover window time parameters.");
      return(INIT_PARAMETERS_INCORRECT);
     }

   if(InpMaxSafeSpreadPts < 0 || InpMinSpikePts < 0 || InpSpikeMultiplier <= 1.0)
     {
      Print("Broker_Rollover_Spread_Logger: Invalid threshold parameters.");
      return(INIT_PARAMETERS_INCORRECT);
     }

   SetIndexBuffer(0, ExtGuardFlagBuf, INDICATOR_DATA);
   SetIndexBuffer(1, ExtCurSpreadBuf, INDICATOR_DATA);
   SetIndexBuffer(2, ExtPeakSpreadBuf, INDICATOR_DATA);

   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, 0.0);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, 0.0);
   PlotIndexSetDouble(2, PLOT_EMPTY_VALUE, 0.0);

   g_isTesterMode  = (bool)MQLInfoInteger(MQL_TESTER);
   g_isVisualMode  = (bool)MQLInfoInteger(MQL_VISUAL_MODE);
   g_gvPeakKey     = PREFIX + "PEAK_" + _Symbol;
   g_gvPeakTimeKey = PREFIX + "PKTM_" + _Symbol;
   g_gvBaseKey     = PREFIX + "BASE_" + _Symbol;
   g_gvSessionKey  = PREFIX + "SESS_" + _Symbol;

   if(InpSaveGlobalVar && !g_isTesterMode)
     {
      if(GlobalVariableCheck(g_gvBaseKey) && (TimeCurrent() - GlobalVariableTime(g_gvBaseKey)) <= 172800)
        {
         g_baselineSpreadPts = GlobalVariableGet(g_gvBaseKey);
         if(g_baselineSpreadPts > 0.0)
            g_baselineBarCount = MIN_BASE_BARS;
        }

      if(GlobalVariableCheck(g_gvPeakKey) && GlobalVariableCheck(g_gvSessionKey))
        {
         g_peakSpreadPts   = GlobalVariableGet(g_gvPeakKey);
         g_activeSessionId = (datetime)GlobalVariableGet(g_gvSessionKey);
         if(GlobalVariableCheck(g_gvPeakTimeKey))
            g_peakSpreadTime = (datetime)GlobalVariableGet(g_gvPeakTimeKey);
        }
     }

   if(!g_isTesterMode)
      EventSetMillisecondTimer(500);

   RefreshMonitor(true);
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   if(!g_isTesterMode)
      EventKillTimer();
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
      g_seedAttempted = false;
      ArrayInitialize(ExtGuardFlagBuf, 0.0);
      ArrayInitialize(ExtCurSpreadBuf, 0.0);
      ArrayInitialize(ExtPeakSpreadBuf, 0.0);
     }
   else if(rates_total > prev_calculated + 1)
     {
      for(int i = prev_calculated; i < rates_total - 1; i++)
        {
         ExtGuardFlagBuf[i]  = 0.0;
         ExtCurSpreadBuf[i]  = 0.0;
         ExtPeakSpreadBuf[i] = 0.0;
        }
     }

   if(g_baselineBarCount < MIN_BASE_BARS)
      SeedBaselineFromBars(rates_total, time, spread);

   RefreshMonitor(false);

   if(rates_total > 0)
     {
      ExtGuardFlagBuf[rates_total - 1]  = g_guardFlagVal;
      ExtCurSpreadBuf[rates_total - 1]  = g_curSpreadPts;
      ExtPeakSpreadBuf[rates_total - 1] = g_peakSpreadPts;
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

//+------------------------------------------------------------------+
//|                                 PropFirm_News_Spread_Monitor.mq5 |
//|                                    Copyright 2026, Nazim Yurtcan |
//|                             https://www.mql5.com/en/users/nzmyrtcn |
//+------------------------------------------------------------------+
// Note: Real-time single-chart news window and spread monitor with iCustom buffers.
#property copyright   "Copyright 2026, Nazim Yurtcan"
#property link        "https://www.mql5.com/en/users/nzmyrtcn"
#property version     "1.00"
#property description "Real-time MQL5 economic calendar countdown, manual UTC fallback, and live spread state monitor."
#property indicator_chart_window
#property indicator_buffers 3
#property indicator_plots   3
#property indicator_type1   DRAW_NONE
#property indicator_label1  "Monitor State (0=Init,1=Normal,2=PreNews,3=Locked,4=SpreadAlert)"
#property indicator_type2   DRAW_NONE
#property indicator_label2  "Current Spread (Points)"
#property indicator_type3   DRAW_NONE
#property indicator_label3  "Seconds To News"

//--- Enumerations
enum ENUM_MONITOR_STATE
  {
   STATE_INIT          = 0,
   STATE_NORMAL        = 1,
   STATE_PRE_NEWS      = 2,
   STATE_LOCKED_WINDOW = 3,
   STATE_SPREAD_ALERT  = 4
  };
#define EnumMonitorState ENUM_MONITOR_STATE

//--- Input parameters
input int    InpPreNewsMinutes          = 15;                 // Pre-News Warning Window (Minutes, >= 1)
input int    InpPostNewsMinutes         = 15;                 // Post-News Lockout Window (Minutes, >= 1)
input double InpMaxSpreadPoints         = 25.0;               // Max Allowed Spread (Points, >= 1.0)
input bool   InpHighImpactOnly          = true;               // Calendar Filter: High Impact Events Only
input bool   InpFilterChartCurrencies   = true;               // Calendar Filter: Chart Base/Quote Currencies Only
input bool   InpEnableManualUtcFallback = true;               // Fallback to Manual UTC Window if Calendar Empty
input int    InpManualNewsUtcHour       = 13;                 // Manual Fallback News Hour (UTC 0-23)
input int    InpManualNewsUtcMinute     = 30;                 // Manual Fallback News Minute (UTC 0-59)
input string InpManualNewsLabel         = "Manual UTC Event"; // Manual Fallback Event Label
input int    InpPanelX                  = 20;                 // HUD Panel X Offset (Top-Right)
input int    InpPanelY                  = 20;                 // HUD Panel Y Offset (Top-Right)

//--- Constants
const string NFSM_PREFIX    = "NFSM_";
const string NFSM_OBJ_BG    = "NFSM_BG";
const string NFSM_OBJ_SEP   = "NFSM_SEP";
const long   NO_NEWS_SEC    = 999999999;

const color  CLR_PANEL_BG   = C'22,26,35';
const color  CLR_PANEL_BDR  = C'58,68,88';
const color  CLR_HDR_TEXT   = C'230,236,245';
const color  CLR_BODY_TEXT  = C'195,205,220';
const color  CLR_SAFE_GREEN = C'46,204,113';
const color  CLR_WARN_AMBER = C'243,156,18';
const color  CLR_DANGER_RED = C'255,75,75';

//--- Indicator buffers
double ExtStateBuf[];
double ExtSpreadBuf[];
double ExtSecondsToNewsBuf[];

//--- Global state variables
ENUM_MONITOR_STATE g_currentState        = STATE_INIT;
double             g_currentSpreadPts    = 0.0;
long               g_secondsToNews       = NO_NEWS_SEC;
bool               g_hasActiveEvent      = false;
bool               g_usingManualFallback = false;
bool               g_activeEventIsUtc    = false;
datetime           g_activeEventTime     = 0;
datetime           g_lockedNewsWinEnd    = 0;
string             g_activeEventTitle    = "None";
string             g_activeEventCcy      = "ALL";
ulong              g_lastCalSyncMs       = 0;
ulong              g_lastHudRenderMs     = 0;
bool               g_isTesterMode        = false;
bool               g_isVisualMode        = false;
string             g_baseCurrency        = "";
string             g_profitCurrency      = "";

//+------------------------------------------------------------------+
//| Deterministic news and spread state machine evaluation           |
//+------------------------------------------------------------------+
ENUM_MONITOR_STATE EvaluateMonitorState(const long seconds_to_news,
                                        const double current_spread_pts,
                                        const int pre_news_sec,
                                        const int post_news_sec,
                                        const double max_spread_pts)
  {
   if(pre_news_sec <= 0 || post_news_sec <= 0 || max_spread_pts < 1.0 || current_spread_pts < 0.0)
     {
      Print("INIT_PARAMETERS_INCORRECT: Invalid monitor state evaluation inputs.");
      return(STATE_INIT);
     }

   if(seconds_to_news <= 0 && seconds_to_news >= -(long)post_news_sec)
      return(STATE_LOCKED_WINDOW);

   if(current_spread_pts >= max_spread_pts)
      return(STATE_SPREAD_ALERT);

   if(seconds_to_news > 0 && seconds_to_news <= (long)pre_news_sec)
      return(STATE_PRE_NEWS);

   return(STATE_NORMAL);
  }

//+------------------------------------------------------------------+
//| Read current bid-ask spread in points with _Point zero guard     |
//+------------------------------------------------------------------+
double ReadSpreadPoints()
  {
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);

   if(_Point > 0.0 && ask > 0.0 && bid > 0.0)
     {
      double spread_points = (ask - bid) / _Point;
      if(spread_points < 0.0)
         spread_points = 0.0;
      return(spread_points);
     }

   long fallbackSpread = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   if(fallbackSpread > 0)
      return((double)fallbackSpread);

   return(0.0);
  }

//+------------------------------------------------------------------+
//| Check if calendar currency matches active symbol currencies      |
//+------------------------------------------------------------------+
bool IsSymbolCurrencyMatch(const string evCurrency)
  {
   if(!InpFilterChartCurrencies || evCurrency == "")
      return(true);

   if(g_baseCurrency == "" && g_profitCurrency == "")
      return(true);

   return(evCurrency == g_baseCurrency || evCurrency == g_profitCurrency);
  }

//+------------------------------------------------------------------+
//| Resolve nearest manual UTC fallback event timestamp              |
//+------------------------------------------------------------------+
datetime ResolveManualUtcEventTime(const datetime utcNow,
                                   const int preSec,
                                   const int postSec)
  {
   datetime utcDayStart = utcNow - (utcNow % 86400);
   int      offsetSec   = (InpManualNewsUtcHour * 3600) + (InpManualNewsUtcMinute * 60);
   datetime candidates[3];
   candidates[0] = utcDayStart - 86400 + offsetSec;
   candidates[1] = utcDayStart + offsetSec;
   candidates[2] = utcDayStart + 86400 + offsetSec;

   for(int i = 0; i < 3; i++)
     {
      long delta = (long)(candidates[i] - utcNow);
      if(delta >= -(long)postSec && delta <= (long)preSec)
         return(candidates[i]);
     }

   for(int i = 0; i < 3; i++)
     {
      if(candidates[i] >= utcNow)
         return(candidates[i]);
     }

   return(candidates[2]);
  }

//+------------------------------------------------------------------+
//| Sync MQL5 calendar events or fall back to manual UTC window      |
//+------------------------------------------------------------------+
void SyncNewsSchedule(const datetime serverNow, const datetime utcNow)
  {
   ulong nowMs = GetTickCount64();
   if(g_lastCalSyncMs > 0 && (nowMs - g_lastCalSyncMs) < 5000)
      return;
   g_lastCalSyncMs = nowMs;

   int preSec  = InpPreNewsMinutes * 60;
   int postSec = InpPostNewsMinutes * 60;

   datetime fromTime = serverNow - postSec - 60;
   datetime toTime   = serverNow + 86400;

   MqlCalendarValue events[];
   CalendarValueHistory(events, fromTime, toTime);
   int totalEvents = ArraySize(events);

   if(totalEvents <= 0)
     {
      g_usingManualFallback = true;
      if(InpEnableManualUtcFallback)
        {
         g_activeEventTime  = ResolveManualUtcEventTime(utcNow, preSec, postSec);
         g_activeEventIsUtc = true;
         g_activeEventTitle = (InpManualNewsLabel != "") ? InpManualNewsLabel : "Manual UTC Event";
         g_activeEventCcy   = "UTC";
         g_hasActiveEvent   = true;
        }
      else
        {
         g_hasActiveEvent   = false;
         g_activeEventTime  = 0;
         g_activeEventIsUtc = true;
         g_activeEventTitle = "No Calendar Data";
         g_activeEventCcy   = "N/A";
        }
      return;
     }

   g_usingManualFallback = false;
   g_activeEventIsUtc    = false;

   bool     foundLocked   = false;
   datetime bestTime      = 0;
   string   bestTitle     = "No Upcoming Event";
   string   bestCcy       = "---";
   bool     hasCandidate  = false;

   for(int i = 0; i < totalEvents; i++)
     {
      MqlCalendarEvent ev;
      if(!CalendarEventById(events[i].event_id, ev))
         continue;

      if(InpHighImpactOnly && ev.importance != CALENDAR_IMPORTANCE_HIGH)
         continue;
      if(!InpHighImpactOnly && ev.importance < CALENDAR_IMPORTANCE_MODERATE)
         continue;

      MqlCalendarCountry country;
      if(!CalendarCountryById(ev.country_id, country))
         continue;
      if(!IsSymbolCurrencyMatch(country.currency))
         continue;

      datetime evTime = events[i].time;
      long     delta  = (long)(evTime - serverNow);

      if(delta <= 0 && delta >= -(long)postSec)
        {
         if(!foundLocked || evTime > bestTime)
           {
            foundLocked  = true;
            hasCandidate = true;
            bestTime     = evTime;
            bestTitle    = ev.name;
            bestCcy      = country.currency;
           }
        }
      else if(!foundLocked && delta > 0)
        {
         if(!hasCandidate || evTime < bestTime)
           {
            hasCandidate = true;
            bestTime     = evTime;
            bestTitle    = ev.name;
            bestCcy      = country.currency;
           }
        }
     }

   if(hasCandidate)
     {
      g_activeEventTime  = bestTime;
      g_activeEventTitle = bestTitle;
      g_activeEventCcy   = bestCcy;
      g_hasActiveEvent   = true;
      if(bestTime <= serverNow && (bestTime + postSec) > g_lockedNewsWinEnd)
         g_lockedNewsWinEnd = bestTime + postSec;
     }
   else if(g_lockedNewsWinEnd > 0 && serverNow <= g_lockedNewsWinEnd)
     {
      g_hasActiveEvent = true;
     }
   else
     {
      g_lockedNewsWinEnd = 0;
      g_hasActiveEvent   = false;
      g_activeEventTime  = 0;
      g_activeEventTitle = "Clear (24h)";
      g_activeEventCcy   = "---";
     }
  }

//+------------------------------------------------------------------+
//| Format signed countdown seconds as T-HH:MM:SS or T+HH:MM:SS      |
//+------------------------------------------------------------------+
string FormatCountdown(const long secondsToNews)
  {
   if(secondsToNews >= NO_NEWS_SEC)
      return("T--:--:--");

   string sign = (secondsToNews >= 0) ? "T-" : "T+";
   long   absS = (secondsToNews >= 0) ? secondsToNews : -secondsToNews;
   int    hrs  = (int)(absS / 3600);
   int    mins = (int)((absS % 3600) / 60);
   int    secs = (int)(absS % 60);

   return(StringFormat("%s%02d:%02d:%02d", sign, hrs, mins, secs));
  }

//+------------------------------------------------------------------+
//| Convert monitor state enum to human-readable status label        |
//+------------------------------------------------------------------+
string StateToText(const ENUM_MONITOR_STATE state)
  {
   switch(state)
     {
      case STATE_NORMAL:        return("NORMAL");
      case STATE_PRE_NEWS:      return("PRE-NEWS");
      case STATE_LOCKED_WINDOW: return("LOCKED WINDOW");
      case STATE_SPREAD_ALERT:  return("SPREAD ALERT");
      default:                  return("INIT");
     }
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
//| Render DPI-scaled HUD panel using <= 12 NFSM_ chart objects      |
//+------------------------------------------------------------------+
void RenderHudPanel(const datetime serverNow, const datetime utcNow)
  {
   if(g_isTesterMode && !g_isVisualMode)
      return;

   double pipFactor = (_Digits == 3 || _Digits == 5) ? 10.0 : 1.0;
   double curPips   = (pipFactor > 0.0) ? (g_currentSpreadPts / pipFactor) : g_currentSpreadPts;
   string stateStr  = StateToText(g_currentState);
   string srcStr    = g_usingManualFallback ? "MANUAL UTC FALLBACK" : "MQL5 CALENDAR";
   string shortEv   = g_activeEventTitle;
   if(StringLen(shortEv) > 26)
      shortEv = StringSubstr(shortEv, 0, 23) + "...";

   color clrState = CLR_SAFE_GREEN;
   if(g_currentState == STATE_PRE_NEWS)
      clrState = CLR_WARN_AMBER;
   else if(g_currentState == STATE_LOCKED_WINDOW || g_currentState == STATE_SPREAD_ALERT)
      clrState = CLR_DANGER_RED;
   else if(g_currentState == STATE_INIT)
      clrState = CLR_BODY_TEXT;

   color clrSpread = (g_currentSpreadPts >= InpMaxSpreadPoints) ? CLR_DANGER_RED : CLR_BODY_TEXT;

   string row0 = "NEWS WINDOW & SPREAD MONITOR v1.00";
   string row1 = StringFormat("State  : %s (%d)", stateStr, (int)g_currentState);
   string row2 = StringFormat("Spread : %.1f pts (%.1f pips) | Max: %.1f", g_currentSpreadPts, curPips, InpMaxSpreadPoints);
   string row3 = "Source : " + srcStr;
   string row4 = StringFormat("Event  : [%s] %s", g_activeEventCcy, shortEv);
   string row5 = StringFormat("Window : %s (Pre %dm / Post %dm)", FormatCountdown(g_secondsToNews), InpPreNewsMinutes, InpPostNewsMinutes);
   string row6 = StringFormat("Clock  : Srv %s | UTC %s", TimeToString(serverNow, TIME_SECONDS), TimeToString(utcNow, TIME_SECONDS));

   int    dpi         = (int)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   double dpiScale    = (dpi > 96) ? ((double)dpi / 96.0) : 1.0;
   int    panelWidth  = (int)MathRound(440.0 * dpiScale);
   int    panelHeight = (int)MathRound(172.0 * dpiScale);
   int    padX        = (int)MathRound(14.0 * dpiScale);
   int    padY        = (int)MathRound(10.0 * dpiScale);
   int    rowHeight   = (int)MathRound(21.0 * dpiScale);
   int    hdrHeight   = (int)MathRound(26.0 * dpiScale);
   int    boxXDist    = InpPanelX + panelWidth;
   int    textXDist   = boxXDist - padX;

   SetRectLabel(NFSM_OBJ_BG, boxXDist, InpPanelY, panelWidth, panelHeight, CLR_PANEL_BG, CLR_PANEL_BDR);
   SetRectLabel(NFSM_OBJ_SEP, textXDist, InpPanelY + padY + (int)MathRound(20.0 * dpiScale), panelWidth - (2 * padX), 1, CLR_PANEL_BDR, CLR_PANEL_BDR);

   int yCursor = InpPanelY + padY;
   SetTextLabel(NFSM_PREFIX + "ROW_0", textXDist, yCursor, row0, CLR_HDR_TEXT, 9);
   yCursor += hdrHeight;
   SetTextLabel(NFSM_PREFIX + "ROW_1", textXDist, yCursor, row1, clrState, 9);
   yCursor += rowHeight;
   SetTextLabel(NFSM_PREFIX + "ROW_2", textXDist, yCursor, row2, clrSpread, 9);
   yCursor += rowHeight;
   SetTextLabel(NFSM_PREFIX + "ROW_3", textXDist, yCursor, row3, g_usingManualFallback ? CLR_WARN_AMBER : CLR_BODY_TEXT, 9);
   yCursor += rowHeight;
   SetTextLabel(NFSM_PREFIX + "ROW_4", textXDist, yCursor, row4, CLR_BODY_TEXT, 9);
   yCursor += rowHeight;
   SetTextLabel(NFSM_PREFIX + "ROW_5", textXDist, yCursor, row5, clrState, 9);
   yCursor += rowHeight;
   SetTextLabel(NFSM_PREFIX + "ROW_6", textXDist, yCursor, row6, CLR_BODY_TEXT, 9);

   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Update server clock, spread, news countdown, state, and HUD      |
//+------------------------------------------------------------------+
void RefreshMonitor(const bool isTimerCall)
  {
   datetime serverNow = TimeTradeServer();
   if(serverNow <= 0)
      serverNow = TimeCurrent();

   datetime utcNow = TimeGMT();
   if(utcNow <= 0)
      utcNow = serverNow;

   g_currentSpreadPts = ReadSpreadPoints();
   SyncNewsSchedule(serverNow, utcNow);

   if(g_hasActiveEvent && g_activeEventTime > 0)
     {
      datetime refClock = g_activeEventIsUtc ? utcNow : serverNow;
      g_secondsToNews   = (long)(g_activeEventTime - refClock);
     }
   else
     {
      g_secondsToNews = NO_NEWS_SEC;
     }

   g_currentState = EvaluateMonitorState(g_secondsToNews,
                                         g_currentSpreadPts,
                                         InpPreNewsMinutes * 60,
                                         InpPostNewsMinutes * 60,
                                         InpMaxSpreadPoints);

   if(!g_isTesterMode || g_isVisualMode)
     {
      ulong nowMs = GetTickCount64();
      if(isTimerCall || g_lastHudRenderMs == 0 || (nowMs - g_lastHudRenderMs) >= 200)
        {
         g_lastHudRenderMs = nowMs;
         RenderHudPanel(serverNow, utcNow);
        }
     }
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpPreNewsMinutes < 1 || InpPostNewsMinutes < 1 || InpMaxSpreadPoints < 1.0)
     {
      Print("PropFirm_News_Spread_Monitor: InpPreNewsMinutes >= 1, InpPostNewsMinutes >= 1, and InpMaxSpreadPoints >= 1.0 required.");
      return(INIT_PARAMETERS_INCORRECT);
     }

   if(InpManualNewsUtcHour < 0 || InpManualNewsUtcHour > 23 ||
      InpManualNewsUtcMinute < 0 || InpManualNewsUtcMinute > 59)
     {
      Print("PropFirm_News_Spread_Monitor: Manual UTC hour (0-23) or minute (0-59) out of range.");
      return(INIT_PARAMETERS_INCORRECT);
     }

   SetIndexBuffer(0, ExtStateBuf, INDICATOR_DATA);
   SetIndexBuffer(1, ExtSpreadBuf, INDICATOR_DATA);
   SetIndexBuffer(2, ExtSecondsToNewsBuf, INDICATOR_DATA);

   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, 0.0);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, 0.0);
   PlotIndexSetDouble(2, PLOT_EMPTY_VALUE, EMPTY_VALUE);

   g_isTesterMode   = (bool)MQLInfoInteger(MQL_TESTER);
   g_isVisualMode   = (bool)MQLInfoInteger(MQL_VISUAL_MODE);
   g_baseCurrency   = SymbolInfoString(_Symbol, SYMBOL_CURRENCY_BASE);
   g_profitCurrency = SymbolInfoString(_Symbol, SYMBOL_CURRENCY_PROFIT);

   if(!EventSetMillisecondTimer(250))
     {
      Print("PropFirm_News_Spread_Monitor: Failed to initialize 250ms timer.");
      return(INIT_FAILED);
     }

   RefreshMonitor(true);
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0, "NFSM_");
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
      ArrayInitialize(ExtStateBuf, 0.0);
      ArrayInitialize(ExtSpreadBuf, 0.0);
      ArrayInitialize(ExtSecondsToNewsBuf, EMPTY_VALUE);
     }
   else if(rates_total > prev_calculated + 1)
     {
      for(int i = prev_calculated; i < rates_total - 1; i++)
        {
         ExtStateBuf[i]         = 0.0;
         ExtSpreadBuf[i]        = 0.0;
         ExtSecondsToNewsBuf[i] = EMPTY_VALUE;
        }
     }

   RefreshMonitor(false);

   if(rates_total > 0)
     {
      ExtStateBuf[rates_total - 1]         = (double)g_currentState;
      ExtSpreadBuf[rates_total - 1]        = g_currentSpreadPts;
      ExtSecondsToNewsBuf[rates_total - 1] = g_hasActiveEvent ? (double)g_secondsToNews : EMPTY_VALUE;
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

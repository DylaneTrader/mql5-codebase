//+------------------------------------------------------------------+
//| AlgoFX Session Liquidity Sweeps                                   |
//| EAs must read buffers 2 and 3 at shift 1 via CopyBuffer.           |
//| Buffers 0/1 are visual only and depend on display settings.        |
//| Signals contain swept LEVEL prices; shift 0 is always EMPTY_VALUE.|
//| Muted color-arrow plots use 4/5 and 6/7; 8/9 cache arrow prices.   |
//| Server-time sessions are half-open: [start,end). Chart bars whose |
//| open lies inside the session supply its entire OHLC range. Use    |
//| session boundaries aligned with the chart period for exact ranges.|
//| If the end cuts a candle, activation waits for that candle's close.|
//| Initial partial dates/sessions are deliberately not published.     |
//| Default lifetime: activation day AND next date containing bars.    |
//| Penetration and arrow offset use ATR of the closed signal bar.     |
//+------------------------------------------------------------------+
#property copyright "AlgoFX"
#property version   "1.10"
#property description "Previous trading day, Asian and London liquidity levels from chart bars."
#property description "Closed-bar ATR-filtered sweeps with EA-readable buy/sell buffers."
#property description "Broker server time; completed sessions only; no forming-bar signals."
#ifndef AFX_SLS_TESTING
#property indicator_chart_window
#property indicator_buffers 10
#property indicator_plots   6
#property indicator_type1   DRAW_ARROW
#property indicator_type2   DRAW_ARROW
#property indicator_type3   DRAW_NONE
#property indicator_type4   DRAW_NONE
#property indicator_type5   DRAW_COLOR_ARROW
#property indicator_type6   DRAW_COLOR_ARROW
#property indicator_label1 "BuyArrowDisplay"
#property indicator_label2 "SellArrowDisplay"
#property indicator_label3 "BuySignal"
#property indicator_label4 "SellSignal"
#property indicator_label5 "BuyArrowMuted"
#property indicator_label6 "SellArrowMuted"
#endif

enum ENUM_AFX_DISPLAY_MODE
  {
   AFX_MODE_TODAY=0, // Today only
   AFX_MODE_LAST_N,  // Today plus last N days
   AFX_MODE_ALL,     // All retained days
   AFX_MODE_OFF      // Calculation and alerts only
  };
enum ENUM_AFX_PAST_STYLE
  {
   AFX_PAST_HIDDEN=0, // Hide earlier dates
   AFX_PAST_MUTED    // Muted earlier dates
  };

input group "Display"
input ENUM_AFX_DISPLAY_MODE InpDisplayMode=AFX_MODE_TODAY;
input int InpLastNDays=3;
input ENUM_AFX_PAST_STYLE InpPastStyle=AFX_PAST_MUTED;
input bool InpShowLevels=true;
input bool InpShowArrows=true;
input bool InpShowLabels=true;
input bool InpHideConsumedLevels=false;
input bool InpShowPanel=true;
input ENUM_BASE_CORNER InpPanelCorner=CORNER_RIGHT_UPPER;

input group "Levels (broker server time)"
input bool   InpShowPrevDay=true;
input bool   InpShowAsia=true;
input string InpAsiaStart="00:00";
input string InpAsiaEnd="08:00";
input bool   InpShowLondon=true;
input string InpLondonStart="08:00";
input string InpLondonEnd="12:00";
input int    InpMaxDaysBack=20;

input group "Sweep rule"
input double InpMinPenetrationATR=0.10;
input int    InpATRPeriod=14;
input int    InpMaxLevelAgeBars=0;

input group "Visuals"
input color  InpPrevDayColor=C'200,202,212';
input int    InpPrevDayWidth=1;
input ENUM_LINE_STYLE InpPrevDayStyle=STYLE_SOLID;
input color  InpAsiaColor=C'131,133,144';
input int    InpAsiaWidth=1;
input ENUM_LINE_STYLE InpAsiaStyle=STYLE_DASH;
input color  InpLondonColor=C'150,160,200';
input int    InpLondonWidth=1;
input ENUM_LINE_STYLE InpLondonStyle=STYLE_DASH;
input color  InpBuyArrowColor=C'200,202,212';
input color  InpSellArrowColor=C'185,54,51';
input int    InpBuyArrowCode=233;
input int    InpSellArrowCode=234;
input int    InpArrowWidth=1;
input double InpArrowOffsetATR=0.25;
input bool   InpApplyChartTheme=true;

input group "Panel palette"
input color InpPanelBackground=C'34,37,54';
input color InpPanelBorder=C'60,63,82';
input color InpPanelText=C'200,202,212';
input color InpPanelMutedText=C'131,133,144';
input color InpButtonActiveBackground=C'131,133,144';
input color InpButtonActiveText=C'26,28,41';
input color InpButtonInactiveBackground=C'44,47,66';
input color InpButtonInactiveText=C'200,202,212';
input color InpOffActiveBackground=C'185,54,51';
input color InpOffActiveText=C'200,202,212';
input color InpPastColor=C'70,73,92';

input group "Alerts"
input bool   InpAlertPopup=true;
input bool   InpAlertSound=false;
input bool   InpAlertPush=false;

enum ImplementationConstants
  {
   SECONDS_PER_DAY=86400, SECONDS_PER_MINUTE=60, MAX_DRAW_DAYS=200,
   ERROR_THROTTLE_SECONDS=30, LABEL_FONT_SIZE=8, THEME_PROPERTY_COUNT=11,
   PANEL_WIDTH=296, PANEL_HEIGHT=94, PANEL_HEADER_HEIGHT=30,
   PANEL_MARGIN=10, PANEL_ZORDER=1000
  };
const string ALERT_SOUND="alert.wav";

enum LevelType { LEVEL_PDH,LEVEL_PDL,LEVEL_ASIA_HIGH,LEVEL_ASIA_LOW,
                 LEVEL_LONDON_HIGH,LEVEL_LONDON_LOW };
enum LevelStatus { ACTIVE,SWEPT,BROKEN,EXPIRED };

struct LiquidityLevel
  {
   LevelType type;
   double price;
   datetime formedTime;
   LevelStatus status;
   datetime eventTime;
   string objectName;
   bool lineCreated;
   bool labelCreated;
   bool dirty;
  };
struct RangeState
  {
   datetime start;
   datetime end;
   datetime availableTime;
   double high;
   double low;
   bool hasBars;
   bool complete;
  };
struct ErrorStamp
  {
   string source;
   int code;
   ulong tick;
  };

double BuySweep[];
double SellSweep[];
double BuyArrowDisplay[],SellArrowDisplay[],BuySignal[],SellSignal[];
double BuyArrowMuted[],SellArrowMuted[];
double BuyMutedColor[],SellMutedColor[];
datetime g_times[];
int g_rates=0,g_visibleFirst=0,g_visibleEnd=0,g_lastNDays=3;
datetime g_today=0;
ENUM_AFX_DISPLAY_MODE g_mode=AFX_MODE_TODAY;
bool g_showLevels=true,g_showArrows=true,g_showLabels=true,g_collapsed=false;
string g_statePrefix="",g_panelPrefix="";
bool g_stateLoaded=false;
int g_atrHandle=INVALID_HANDLE;
int g_periodSeconds=0;
int g_maxDays=20;
int g_asiaStart=0,g_asiaEnd=0,g_londonStart=0,g_londonEnd=0;
bool g_sessionsEnabled=false,g_disabled=false,g_ready=false;
bool g_buffersEmpty=false,g_notice=false;
int g_bufferSize=0;
datetime g_bufferFirst=0;
datetime g_historyStart=0,g_lastClosed=0,g_lastOpen=0,g_drawCutoff=0;
datetime g_previousTradingDay=0,g_lastDayClose=0,g_alertWatermark=0;
RangeState g_day,g_asia,g_london;
LiquidityLevel g_levels[];
int g_active[];
int g_levelCount=0,g_activeCount=0;
double g_atr[];
string g_prefix="";
ErrorStamp g_errors[];
ENUM_CHART_PROPERTY_INTEGER g_themeProps[THEME_PROPERTY_COUNT]=
  {CHART_COLOR_BACKGROUND,CHART_COLOR_CANDLE_BULL,CHART_COLOR_CHART_UP,
   CHART_COLOR_ASK,CHART_COLOR_CANDLE_BEAR,CHART_COLOR_CHART_DOWN,
   CHART_COLOR_BID,CHART_COLOR_FOREGROUND,CHART_COLOR_CHART_LINE,
   CHART_SHOW_GRID,CHART_SHOW_ONE_CLICK};

#ifndef AFX_SLS_TESTING
int OnInit()
  {
   g_statePrefix="AFX_SLS_"+IntegerToString(ChartID())+"_";
   g_panelPrefix="AFX_SLS_PNL_"+IntegerToString(ChartID())+"_";
   if(!ParseHHMM(InpAsiaStart,g_asiaStart) || !ParseHHMM(InpAsiaEnd,g_asiaEnd) ||
      !ParseHHMM(InpLondonStart,g_londonStart) || !ParseHHMM(InpLondonEnd,g_londonEnd))
     {
      Print("OnInit: invalid session time. Use exactly HH:MM (00:00..23:59).");
      return INIT_PARAMETERS_INCORRECT;
     }
   if(g_asiaStart==g_asiaEnd || g_londonStart==g_londonEnd)
     {
      Print("OnInit: session start and end must differ; overnight sessions are supported.");
      return INIT_PARAMETERS_INCORRECT;
     }
   if(InpATRPeriod<1 || InpMaxLevelAgeBars<0 ||
      !MathIsValidNumber(InpMinPenetrationATR) || InpMinPenetrationATR<0 ||
      !MathIsValidNumber(InpArrowOffsetATR) || InpArrowOffsetATR<0 ||
      InpPrevDayWidth<1 || InpPrevDayWidth>5 || InpAsiaWidth<1 || InpAsiaWidth>5 ||
      InpLondonWidth<1 || InpLondonWidth>5 || InpArrowWidth<1 || InpArrowWidth>5 ||
      InpBuyArrowCode<0 || InpBuyArrowCode>255 || InpSellArrowCode<0 || InpSellArrowCode>255)
     {
      Print("OnInit: require ATR period >=1, age/ATR fractions >=0, widths 1..5, arrow codes 0..255.");
      return INIT_PARAMETERS_INCORRECT;
     }
   g_maxDays=MathMax(1,MathMin(MAX_DRAW_DAYS,InpMaxDaysBack));
   g_lastNDays=MathMax(1,MathMin(g_maxDays,InpLastNDays));
   g_periodSeconds=PeriodSeconds(_Period);
   g_sessionsEnabled=(g_periodSeconds<=PeriodSeconds(PERIOD_H1));
   g_disabled=(g_periodSeconds>=SECONDS_PER_DAY || g_periodSeconds<=0);
   g_prefix="AFX_SLS_"+IntegerToString(ChartID())+"_"+
            IntegerToString((long)GetMicrosecondCount())+"_";
   if(!SetIndexBuffer(0,BuyArrowDisplay,INDICATOR_DATA) ||
      !SetIndexBuffer(1,SellArrowDisplay,INDICATOR_DATA) ||
      !SetIndexBuffer(2,BuySignal,INDICATOR_CALCULATIONS) ||
      !SetIndexBuffer(3,SellSignal,INDICATOR_CALCULATIONS) ||
      !SetIndexBuffer(4,BuyArrowMuted,INDICATOR_DATA) ||
      !SetIndexBuffer(5,BuyMutedColor,INDICATOR_COLOR_INDEX) ||
      !SetIndexBuffer(6,SellArrowMuted,INDICATOR_DATA) ||
      !SetIndexBuffer(7,SellMutedColor,INDICATOR_COLOR_INDEX) ||
      !SetIndexBuffer(8,BuySweep,INDICATOR_CALCULATIONS) ||
      !SetIndexBuffer(9,SellSweep,INDICATOR_CALCULATIONS))
     {
      LogError("OnInit/SetIndexBuffer",GetLastError());
      return INIT_FAILED;
     }
   ArraySetAsSeries(BuyArrowDisplay,false);
   ArraySetAsSeries(SellArrowDisplay,false);
   ArraySetAsSeries(BuySignal,false);
   ArraySetAsSeries(SellSignal,false);
   ArraySetAsSeries(BuyArrowMuted,false);
   ArraySetAsSeries(SellArrowMuted,false);
   ArraySetAsSeries(BuyMutedColor,false);
   ArraySetAsSeries(SellMutedColor,false);
   ArraySetAsSeries(BuySweep,false);
   ArraySetAsSeries(SellSweep,false);
   for(int plot=0;plot<6;plot++)
     {
      if(!PlotIndexSetDouble(plot,PLOT_EMPTY_VALUE,EMPTY_VALUE) ||
         !PlotIndexSetInteger(plot,PLOT_SHOW_DATA,plot<2))
        { LogError("OnInit/PlotSetup",GetLastError()); return INIT_FAILED; }
      if(plot==2 || plot==3) continue;
      bool buy=(plot==0 || plot==4);
      if(!PlotIndexSetInteger(plot,PLOT_ARROW,buy ? InpBuyArrowCode : InpSellArrowCode) ||
         !PlotIndexSetInteger(plot,PLOT_LINE_COLOR,buy ? InpBuyArrowColor : InpSellArrowColor) ||
         !PlotIndexSetInteger(plot,PLOT_LINE_WIDTH,plot>=4 ? 1 : InpArrowWidth))
        { LogError("OnInit/ArrowSetup",GetLastError()); return INIT_FAILED; }
      if(plot>=4 && (!PlotIndexSetInteger(plot,PLOT_COLOR_INDEXES,2) ||
                    !PlotIndexSetInteger(plot,PLOT_LINE_COLOR,0,buy ? InpBuyArrowColor : InpSellArrowColor) ||
                    !PlotIndexSetInteger(plot,PLOT_LINE_COLOR,1,InpPastColor)))
        { LogError("OnInit/ArrowPalette",GetLastError()); return INIT_FAILED; }
     }
   if(!IndicatorSetInteger(INDICATOR_DIGITS,_Digits) ||
      !IndicatorSetString(INDICATOR_SHORTNAME,"AlgoFX Session Liquidity Sweeps 1.10"))
     { LogError("OnInit/IndicatorSetup",GetLastError()); return INIT_FAILED; }
   g_atrHandle=iATR(_Symbol,_Period,InpATRPeriod);
   if(g_atrHandle==INVALID_HANDLE)
     {
      LogError("OnInit/iATR",GetLastError());
      return INIT_FAILED;
     }
   LoadPanelState();
   if(InpApplyChartTheme) { SaveOriginalTheme(); ApplyTheme(); }
   else RestoreTheme();
   if(InpShowPanel) BuildPanel();
   if(g_disabled)
     {
      Comment("AlgoFX: D1 and higher are unsupported. Use an intraday chart.");
      g_notice=true;
     }
   else if(!g_sessionsEnabled)
      Print("OnInit: sessions need H1 or lower; only previous-day levels are enabled on this timeframe.");
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   if(g_atrHandle!=INVALID_HANDLE)
     {
      if(!IndicatorRelease(g_atrHandle)) LogError("OnDeinit/IndicatorRelease",GetLastError());
      g_atrHandle=INVALID_HANDLE;
     }
   if(g_stateLoaded) SavePanelState();
   if(ObjectsDeleteAll(0,"AFX_SLS_")<0)
      LogError("OnDeinit/ObjectsDeleteAll",GetLastError());
   if(ShouldRestoreTheme(reason)) RestoreTheme();
   if(reason==REASON_REMOVE || reason==REASON_CHARTCLOSE) DeletePanelState();
   if(g_notice) Comment("");
   ChartRedraw();
  }

int OnCalculate(const int rates_total,const int prev_calculated,
                const datetime &time[],const double &open[],const double &high[],
                const double &low[],const double &close[],const long &tick_volume[],
                const long &volume[],const int &spread[])
  {
   ArraySetAsSeries(time,false);
   ArraySetAsSeries(open,false);
   ArraySetAsSeries(high,false);
   ArraySetAsSeries(low,false);
   ArraySetAsSeries(close,false);
   ArraySetAsSeries(tick_volume,false);
   ArraySetAsSeries(volume,false);
   ArraySetAsSeries(spread,false);
   if(rates_total<1) return prev_calculated;
   bool rebuild=(!g_ready || prev_calculated==0 || prev_calculated>rates_total ||
                 time[0]!=g_historyStart);
   if(rebuild && (!g_buffersEmpty || g_bufferFirst!=time[0] || rates_total<g_bufferSize))
     {
      EmptyAllBuffers();
      g_buffersEmpty=true;
     }
   else if(rates_total>g_bufferSize)
      for(int i=MathMax(0,g_bufferSize-1);i<rates_total;i++) EmptyBar(i);
   g_bufferSize=rates_total;
   g_bufferFirst=time[0];
   EmptyBar(rates_total-1);
   if(g_disabled) return rates_total;
   if(rates_total<2) return prev_calculated;
   if(!rebuild && time[rates_total-1]==g_lastOpen && prev_calculated==rates_total)
      return rates_total;

   int first=0;
   if(!rebuild)
     {
      int previous=LowerBound(time,rates_total,g_lastClosed);
      if(previous>=rates_total-1 || time[previous]!=g_lastClosed) rebuild=true;
      else first=previous+1;
     }
   if(rebuild) first=0;
   if(BarsCalculated(g_atrHandle)<rates_total) return prev_calculated;
   int count=rates_total-1-first;
   if(count>0)
     {
      ResetLastError();
      int copied=CopyBuffer(g_atrHandle,0,1,count,g_atr);
      if(copied!=count)
        { LogError("OnCalculate/CopyBuffer",GetLastError()); return prev_calculated; }
     }
   // Cache times for UI events; a click must never read history or call the engine.
   if(ArrayResize(g_times,rates_total,4096)<0)
     { LogError("OnCalculate/ArrayResize",GetLastError()); return prev_calculated; }
   if(rebuild)
     {
      EmptyAllBuffers();
      g_visibleFirst=0;
      g_visibleEnd=0;
      ResetEngine(time[0]);
     }
   for(int i=first;i<rates_total;i++) g_times[i]=time[i];
   g_rates=rates_total;
   g_today=DayStart(time[rates_total-1]);
   g_drawCutoff=g_today-(g_maxDays-1)*SECONDS_PER_DAY;
   bool allowAlert=(!rebuild && g_ready);
   for(int i=first;i<rates_total-1;i++)
     {
      EmptyBar(i);
      BuildLevels(time[i]);
      EvaluateSweeps(i,time,high[i],low[i],close[i],g_atr[i-first],
                     allowAlert && i==rates_total-2 && time[i]>g_alertWatermark);
      ObserveBar(time[i],high[i],low[i]);
     }
   BuildLevels(time[rates_total-1]);
   PruneLevels();
   ApplyVisibility();
   g_historyStart=time[0];
   g_lastClosed=time[rates_total-2];
   g_lastOpen=time[rates_total-1];
   if(g_lastClosed>g_alertWatermark) g_alertWatermark=g_lastClosed;
   g_ready=true;
   g_buffersEmpty=false;
   ChartRedraw();
   return rates_total;
  }

void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(id==CHARTEVENT_OBJECT_CLICK) OnPanelClick(sparam);
   else if(id==CHARTEVENT_CHART_CHANGE && InpShowPanel)
     {
      BuildPanel();
      ChartRedraw();
     }
  }

#endif

bool ParseHHMM(const string value,int &minutes)
  {
   if(StringLen(value)!=5 || StringGetCharacter(value,2)!=58) return false;
   int digits[4];
   digits[0]=(int)StringGetCharacter(value,0)-48;
   digits[1]=(int)StringGetCharacter(value,1)-48;
   digits[2]=(int)StringGetCharacter(value,3)-48;
   digits[3]=(int)StringGetCharacter(value,4)-48;
   for(int i=0;i<4;i++) if(digits[i]<0 || digits[i]>9) return false;
   int hour=digits[0]*10+digits[1];
   int minute=digits[2]*10+digits[3];
   if(hour>23 || minute>59) return false;
   minutes=hour*60+minute;
   return true;
  }

datetime DayStart(const datetime value)
  {
   return (datetime)((long)value-(long)value%SECONDS_PER_DAY);
  }

bool InSession(const datetime value,const int startMinute,const int endMinute,datetime &anchor)
  {
   datetime day=DayStart(value);
   int second=(int)(value-day);
   int start=startMinute*SECONDS_PER_MINUTE,end=endMinute*SECONDS_PER_MINUTE;
   anchor=day+start;
   if(start<end) return second>=start && second<end;
   if(second<end) { anchor-=SECONDS_PER_DAY; return true; }
   return second>=start;
  }

int LowerBound(const datetime &time[],const int count,const datetime value)
  {
   int left=0,right=count;
   while(left<right)
     {
      int middle=left+(right-left)/2;
      if(time[middle]<value) left=middle+1;
      else right=middle;
     }
   return left;
  }

void LogError(const string source,const int code)
  {
   ulong now=GetTickCount64();
   int size=ArraySize(g_errors);
   for(int i=0;i<size;i++)
      if(g_errors[i].source==source && g_errors[i].code==code)
        {
         if(now-g_errors[i].tick<(ulong)ERROR_THROTTLE_SECONDS*1000) return;
         g_errors[i].tick=now;
         Print(source,": error ",code);
         return;
        }
   if(ArrayResize(g_errors,size+1,32)<0) return;
   g_errors[size].source=source;
   g_errors[size].code=code;
   g_errors[size].tick=now;
   Print(source,": error ",code);
  }

void ResetEngine(const datetime historyStart)
  {
   if(StringLen(g_prefix)>0 && ObjectsDeleteAll(0,g_prefix)<0)
      LogError("ResetEngine/ObjectsDeleteAll",GetLastError());
   g_levelCount=0;
   g_activeCount=0;
   ZeroMemory(g_day);
   ZeroMemory(g_asia);
   ZeroMemory(g_london);
   g_previousTradingDay=0;
   g_lastDayClose=0;
   g_historyStart=historyStart;
   // Do not reset the alert watermark when deeper history is downloaded.
  }

bool AddLevel(const LevelType type,const double price,const datetime formedTime)
  {
   if(ArrayResize(g_levels,g_levelCount+1,256)<0 ||
      ArrayResize(g_active,g_activeCount+1,256)<0)
     {
      LogError("AddLevel/ArrayResize",GetLastError());
      return false;
     }
   LiquidityLevel level;
   ZeroMemory(level);
   level.objectName="";
   level.type=type;
   level.price=price;
   level.formedTime=formedTime;
   level.status=ACTIVE;
   level.dirty=true;
   g_levels[g_levelCount]=level;
   g_active[g_activeCount++]=g_levelCount++;
   return true;
  }

void CompleteSession(RangeState &session,const datetime now,const LevelType highType,
                     const LevelType lowType)
  {
   if(!session.hasBars || now<session.availableTime) return;
   if(session.complete)
     {
      AddLevel(highType,session.high,session.availableTime);
      AddLevel(lowType,session.low,session.availableTime);
     }
   session.hasBars=false;
  }

void BuildLevels(const datetime now)
  {
   datetime day=DayStart(now);
   if(g_day.start!=day)
     {
      if(g_day.hasBars)
        {
         g_previousTradingDay=g_day.start;
         if(InpShowPrevDay && g_day.complete)
           {
            AddLevel(LEVEL_PDH,g_day.high,now);
            AddLevel(LEVEL_PDL,g_day.low,now);
           }
        }
      // Expiry is tied to observed trading dates, so weekends do not age a level.
      if(InpMaxLevelAgeBars==0 && g_previousTradingDay>0)
         for(int a=g_activeCount-1;a>=0;a--)
           {
            int n=g_active[a];
            if(DayStart(g_levels[n].formedTime)<g_previousTradingDay)
              {
               g_levels[n].status=EXPIRED;
               g_levels[n].eventTime=g_lastDayClose;
               g_levels[n].dirty=true;
               g_active[a]=g_active[--g_activeCount];
              }
           }
      bool complete=(g_day.start!=0 || g_historyStart==day);
      ZeroMemory(g_day);
      g_day.start=day;
      g_day.complete=complete;
      PruneLevels();
     }
   if(g_sessionsEnabled)
     {
      if(InpShowAsia) CompleteSession(g_asia,now,LEVEL_ASIA_HIGH,LEVEL_ASIA_LOW);
      if(InpShowLondon) CompleteSession(g_london,now,LEVEL_LONDON_HIGH,LEVEL_LONDON_LOW);
     }
  }

void AccumulateSession(RangeState &session,const datetime barTime,const double high,
                       const double low,const int startMinute,const int endMinute)
  {
   datetime anchor=0;
   if(!InSession(barTime,startMinute,endMinute,anchor)) return;
   datetime end=anchor+(endMinute-startMinute)*SECONDS_PER_MINUTE;
   if(end<=anchor) end+=SECONDS_PER_DAY;
   if(session.start!=anchor)
     {
      ZeroMemory(session);
      session.start=anchor;
      session.end=end;
      session.availableTime=end;
      session.complete=(g_historyStart<=anchor);
     }
   // The full chart candle belongs to the range by its opening time. Delay a
   // non-aligned session's activation until every included candle has closed.
   if(barTime+g_periodSeconds>session.availableTime)
      session.availableTime=barTime+g_periodSeconds;
   if(!session.hasBars) { session.high=high; session.low=low; }
   else { session.high=MathMax(session.high,high); session.low=MathMin(session.low,low); }
   session.hasBars=true;
  }

void ObserveBar(const datetime barTime,const double high,const double low)
  {
   if(!g_day.hasBars) { g_day.high=high; g_day.low=low; }
   else { g_day.high=MathMax(g_day.high,high); g_day.low=MathMin(g_day.low,low); }
   g_day.hasBars=true;
   g_lastDayClose=barTime+g_periodSeconds;
   if(!g_sessionsEnabled) return;
   if(InpShowAsia) AccumulateSession(g_asia,barTime,high,low,g_asiaStart,g_asiaEnd);
   if(InpShowLondon) AccumulateSession(g_london,barTime,high,low,g_londonStart,g_londonEnd);
  }

bool IsHighLevel(const LevelType type)
  {
   return type==LEVEL_PDH || type==LEVEL_ASIA_HIGH || type==LEVEL_LONDON_HIGH;
  }

void EvaluateSweeps(const int bar,const datetime &time[],const double high,const double low,
                    const double close,const double atr,const bool alertAllowed)
  {
   bool validATR=(MathIsValidNumber(atr) && atr!=EMPTY_VALUE && atr>0 && bar>=InpATRPeriod);
   for(int a=g_activeCount-1;a>=0;a--)
     {
      int n=g_active[a];
      if(time[bar]<g_levels[n].formedTime) continue;
      if(InpMaxLevelAgeBars>0)
        {
         int first=LowerBound(time,bar+1,g_levels[n].formedTime);
         if(bar-first>=InpMaxLevelAgeBars)
           {
            g_levels[n].status=EXPIRED;
            g_levels[n].eventTime=time[bar];
           }
        }
      if(g_levels[n].status==ACTIVE)
        {
         bool upper=IsHighLevel(g_levels[n].type);
         double price=g_levels[n].price;
         // Breaks consume a level even while ATR is warming up or zero.
         if((upper && close>price) || (!upper && close<price))
            g_levels[n].status=BROKEN;
         else if(validATR && ((upper && high>price+InpMinPenetrationATR*atr && close<price) ||
                             (!upper && low<price-InpMinPenetrationATR*atr && close>price)))
           {
            g_levels[n].status=SWEPT;
            // Multiple same-direction levels use the last evaluated level, as in
            // v1.00's arrow selection. Each level still has its own event/alert.
            if(upper)
              { SellSignal[bar]=price; SellSweep[bar]=high+InpArrowOffsetATR*atr; }
            else
              { BuySignal[bar]=price; BuySweep[bar]=low-InpArrowOffsetATR*atr; }
            if(alertAllowed) FireAlert(g_levels[n],time[bar]);
           }
         if(g_levels[n].status!=ACTIVE) g_levels[n].eventTime=time[bar]+g_periodSeconds;
        }
      if(g_levels[n].status!=ACTIVE)
        {
         g_levels[n].dirty=true;
         g_active[a]=g_active[--g_activeCount];
        }
     }
  }

string LevelLabel(const LevelType type)
  {
   switch(type)
     {
      case LEVEL_PDH: return "PDH";
      case LEVEL_PDL: return "PDL";
      case LEVEL_ASIA_HIGH: return "AS H";
      case LEVEL_ASIA_LOW: return "AS L";
      case LEVEL_LONDON_HIGH: return "LDN H";
      case LEVEL_LONDON_LOW: return "LDN L";
     }
   return "";
  }

color LevelColor(const LevelType type)
  {
   if(type==LEVEL_PDH || type==LEVEL_PDL) return InpPrevDayColor;
   if(type==LEVEL_ASIA_HIGH || type==LEVEL_ASIA_LOW) return InpAsiaColor;
   return InpLondonColor;
  }

int LevelWidth(const LevelType type)
  {
   if(type==LEVEL_PDH || type==LEVEL_PDL) return InpPrevDayWidth;
   if(type==LEVEL_ASIA_HIGH || type==LEVEL_ASIA_LOW) return InpAsiaWidth;
   return InpLondonWidth;
  }

bool SetObjectInteger(const string name,const ENUM_OBJECT_PROPERTY_INTEGER property,const long value)
  {
   if(ObjectSetInteger(0,name,property,value)) return true;
   LogError("SetObjectInteger",GetLastError());
   return false;
  }

bool MoveObject(const string name,const int anchor,const datetime time,const double price)
  {
   if(ObjectMove(0,name,anchor,time,price)) return true;
   LogError("MoveObject",GetLastError());
   return false;
  }

bool ConfigureObject(const string name,const color clr)
  {
   bool ok=true;
   if(!SetObjectInteger(name,OBJPROP_SELECTABLE,false)) ok=false;
   if(!SetObjectInteger(name,OBJPROP_HIDDEN,true)) ok=false;
   if(!SetObjectInteger(name,OBJPROP_BACK,true)) ok=false;
   if(!SetObjectInteger(name,OBJPROP_COLOR,clr)) ok=false;
   return ok;
  }

void DrawLevel(LiquidityLevel &level,const datetime now)
  {
   if(StringLen(level.objectName)==0)
      level.objectName=g_prefix+IntegerToString((int)level.type)+"_"+IntegerToString((long)level.formedTime);
   datetime end=(level.status==ACTIVE ? now : level.eventTime);
   if(end<=level.formedTime) end=level.formedTime+1;
   bool ok=true;
   if(!level.lineCreated)
     {
      if(!ObjectCreate(0,level.objectName,OBJ_TREND,0,level.formedTime,level.price,end,level.price))
        {
         LogError("DrawLevel/ObjectCreate(OBJ_TREND)",GetLastError());
         return;
        }
      level.lineCreated=true;
      level.dirty=true;
     }
   if(level.dirty)
     {
      color clr; ENUM_LINE_STYLE style; int width; bool labels;
      StyleForDay(level,clr,style,width,labels);
      if(!ConfigureObject(level.objectName,clr)) ok=false;
      if(!SetObjectInteger(level.objectName,OBJPROP_RAY_LEFT,false)) ok=false;
      if(!SetObjectInteger(level.objectName,OBJPROP_RAY_RIGHT,false)) ok=false;
      if(!SetObjectInteger(level.objectName,OBJPROP_WIDTH,width)) ok=false;
      if(!SetObjectInteger(level.objectName,OBJPROP_STYLE,style)) ok=false;
     }
   if(!UpdateLevelObject(level,end)) ok=false;
   level.dirty=!ok;
  }

bool UpdateLevelObject(LiquidityLevel &level,const datetime end)
  {
   bool ok=MoveObject(level.objectName,1,end,level.price);
   color clr; ENUM_LINE_STYLE style; int width; bool labels;
   StyleForDay(level,clr,style,width,labels);
   string label=level.objectName+"_T";
   if(!labels)
     {
      if(level.labelCreated)
        {
         if(ObjectDelete(0,label)) level.labelCreated=false;
         else { LogError("UpdateLevelObject/ObjectDelete",GetLastError()); return false; }
        }
      return ok;
     }
   if(!level.labelCreated)
     {
      if(!ObjectCreate(0,label,OBJ_TEXT,0,end,level.price))
        {
         LogError("UpdateLevelObject/ObjectCreate(OBJ_TEXT)",GetLastError());
         return false;
        }
      level.labelCreated=true;
      level.dirty=true;
     }
   if(level.dirty)
     {
      if(!ConfigureObject(label,clr)) ok=false;
      if(!SetObjectInteger(label,OBJPROP_FONTSIZE,LABEL_FONT_SIZE)) ok=false;
      if(!SetObjectInteger(label,OBJPROP_ANCHOR,IsHighLevel(level.type) ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER)) ok=false;
      if(!SetObjectString(label,OBJPROP_FONT,"Segoe UI")) ok=false;
      if(!ObjectSetString(0,label,OBJPROP_TEXT,LevelLabel(level.type)))
        {
         LogError("UpdateLevelObject/ObjectSetString",GetLastError());
         ok=false;
        }
     }
   if(!MoveObject(label,0,end,level.price)) ok=false;
   return ok;
  }

bool DeleteLevelObjects(LiquidityLevel &level)
  {
   bool ok=true;
   if(level.lineCreated)
     {
      if(ObjectDelete(0,level.objectName)) level.lineCreated=false;
      else { LogError("DeleteLevelObjects/line",GetLastError()); ok=false; }
     }
   if(level.labelCreated)
     {
      if(ObjectDelete(0,level.objectName+"_T")) level.labelCreated=false;
      else { LogError("DeleteLevelObjects/label",GetLastError()); ok=false; }
     }
   return ok;
  }

void PruneLevels()
  {
   int keep=0;
   g_activeCount=0;
   for(int i=0;i<g_levelCount;i++)
     {
      bool deleted=true;
      if(g_levels[i].formedTime<g_drawCutoff) deleted=DeleteLevelObjects(g_levels[i]);
      if(g_levels[i].formedTime<g_drawCutoff && g_levels[i].status!=ACTIVE && deleted) continue;
      if(keep!=i) g_levels[keep]=g_levels[i];
      if(g_levels[keep].status==ACTIVE)
        {
         if(ArrayResize(g_active,g_activeCount+1,256)<0)
           { LogError("PruneLevels/ArrayResize",GetLastError()); return; }
         g_active[g_activeCount++]=keep;
        }
      keep++;
     }
   g_levelCount=keep;
   // Keep allocation capacity: shrinking/growing arrays for every event is costly.
  }

void FireAlert(const LiquidityLevel &level,const datetime barTime)
  {
   string text=StringFormat("%s %s %s sweep %s at %s (level %s)",_Symbol,
                           EnumToString(_Period),IsHighLevel(level.type) ? "SELL" : "BUY",
                           LevelLabel(level.type),TimeToString(barTime,TIME_DATE|TIME_MINUTES),
                           DoubleToString(level.price,_Digits));
   if(InpAlertPopup) Alert(text);
   if(InpAlertSound && !PlaySound(ALERT_SOUND)) LogError("FireAlert/PlaySound",GetLastError());
   if(InpAlertPush && !SendNotification(text)) LogError("FireAlert/SendNotification",GetLastError());
  }

void EmptyAllBuffers()
  {
   ArrayInitialize(BuyArrowDisplay,EMPTY_VALUE);
   ArrayInitialize(SellArrowDisplay,EMPTY_VALUE);
   ArrayInitialize(BuySignal,EMPTY_VALUE);
   ArrayInitialize(SellSignal,EMPTY_VALUE);
   ArrayInitialize(BuyArrowMuted,EMPTY_VALUE);
   ArrayInitialize(SellArrowMuted,EMPTY_VALUE);
   ArrayInitialize(BuyMutedColor,0);
   ArrayInitialize(SellMutedColor,0);
   ArrayInitialize(BuySweep,EMPTY_VALUE);
   ArrayInitialize(SellSweep,EMPTY_VALUE);
  }

void EmptyBar(const int bar)
  {
   BuyArrowDisplay[bar]=EMPTY_VALUE; SellArrowDisplay[bar]=EMPTY_VALUE;
   BuySignal[bar]=EMPTY_VALUE; SellSignal[bar]=EMPTY_VALUE;
   BuyArrowMuted[bar]=EMPTY_VALUE; SellArrowMuted[bar]=EMPTY_VALUE;
   BuyMutedColor[bar]=0; SellMutedColor[bar]=0;
   BuySweep[bar]=EMPTY_VALUE; SellSweep[bar]=EMPTY_VALUE;
  }

datetime VisibleCutoff()
  {
   if(g_mode==AFX_MODE_TODAY || InpPastStyle==AFX_PAST_HIDDEN) return g_today;
   if(g_mode==AFX_MODE_LAST_N)
      return g_today-MathMin(g_lastNDays,g_maxDays-1)*SECONDS_PER_DAY;
   return g_drawCutoff;
  }

bool IsDayVisible(const datetime value)
  {
   if(g_mode==AFX_MODE_OFF || g_disabled || value<g_drawCutoff) return false;
   datetime day=DayStart(value);
   return day>=VisibleCutoff() && day<=g_today;
  }

void StyleForDay(const LiquidityLevel &level,color &clr,ENUM_LINE_STYLE &style,
                 int &width,bool &labels)
  {
   bool past=(DayStart(level.formedTime)<g_today);
   clr=past ? InpPastColor : LevelColor(level.type);
   width=past ? 1 : LevelWidth(level.type);
   labels=(!past && g_showLabels);
   if(past) style=STYLE_DOT;
   else if(level.status==BROKEN) style=STYLE_DASH;
   else if(level.type==LEVEL_PDH || level.type==LEVEL_PDL) style=InpPrevDayStyle;
   else if(level.type==LEVEL_ASIA_HIGH || level.type==LEVEL_ASIA_LOW) style=InpAsiaStyle;
   else style=InpLondonStyle;
   if(style!=STYLE_SOLID) width=1;
  }

void ApplyVisibility()
  {
   // Clear only the previously displayed slice; hidden history is never scanned.
   int end=MathMin(g_rates-1,g_visibleEnd);
   for(int i=g_visibleFirst;i<end;i++)
     {
      BuyArrowDisplay[i]=EMPTY_VALUE; SellArrowDisplay[i]=EMPTY_VALUE;
      BuyArrowMuted[i]=EMPTY_VALUE; SellArrowMuted[i]=EMPTY_VALUE;
     }
   g_visibleFirst=0;
   g_visibleEnd=0;
   if(g_rates>1 && !g_disabled && g_showArrows && g_mode!=AFX_MODE_OFF)
     {
      int first=LowerBound(g_times,g_rates,VisibleCutoff());
      g_visibleFirst=first;
      g_visibleEnd=g_rates-1;
      for(int i=first;i<g_rates-1;i++)
        {
         if(!IsDayVisible(g_times[i])) continue;
         if(DayStart(g_times[i])==g_today)
           { BuyArrowDisplay[i]=BuySweep[i]; SellArrowDisplay[i]=SellSweep[i]; }
         else
           {
            BuyArrowMuted[i]=BuySweep[i]; SellArrowMuted[i]=SellSweep[i];
            BuyMutedColor[i]=1; SellMutedColor[i]=1;
           }
        }
     }
   for(int n=0;n<g_levelCount;n++)
     {
      bool consumed=(g_levels[n].status==SWEPT || g_levels[n].status==BROKEN);
      if(!g_showLevels || !IsDayVisible(g_levels[n].formedTime) ||
         (InpHideConsumedLevels && consumed))
         DeleteLevelObjects(g_levels[n]);
      else
        {
         g_levels[n].dirty=true;
         DrawLevel(g_levels[n],g_times[g_rates-1]);
        }
     }
  }

bool GVExists(const string name)
  {
   // Absence is the normal first-attachment path, not a failed read.
   if(GlobalVariableCheck(name)) return true;
   return false;
  }

bool ReadGV(const string name,double &value)
  {
   if(!GVExists(name)) return false;
   if(GlobalVariableGet(name,value)) return true;
   LogError("ReadGV/GlobalVariableGet",GetLastError());
   return false;
  }

bool WriteGV(const string name,const double value)
  {
   if(GlobalVariableSet(name,value)!=0) return true;
   LogError("WriteGV/GlobalVariableSet",GetLastError());
   return false;
  }

bool DeleteGV(const string name)
  {
   if(!GVExists(name)) return true;
   if(GlobalVariableDel(name)) return true;
   LogError("DeleteGV/GlobalVariableDel",GetLastError());
   return false;
  }

void FlushGVs()
  {
   ResetLastError();
   GlobalVariablesFlush();
   int code=GetLastError();
   if(code!=0 && code!=ERR_GLOBALVARIABLE_NOT_MODIFIED)
      LogError("FlushGVs/GlobalVariablesFlush",code);
  }

void LoadPanelState()
  {
   g_mode=InpDisplayMode;
   g_showLevels=InpShowLevels;
   g_showArrows=InpShowArrows;
   g_showLabels=InpShowLabels;
   g_collapsed=false;
   double value=0;
   if(ReadGV(g_statePrefix+"mode",value) && value>=AFX_MODE_TODAY && value<=AFX_MODE_OFF && value==MathFloor(value))
      g_mode=(ENUM_AFX_DISPLAY_MODE)(int)value;
   if(ReadGV(g_statePrefix+"lines",value) && (value==0 || value==1)) g_showLevels=(value==1);
   if(ReadGV(g_statePrefix+"arrows",value) && (value==0 || value==1)) g_showArrows=(value==1);
   if(ReadGV(g_statePrefix+"labels",value) && (value==0 || value==1)) g_showLabels=(value==1);
   if(ReadGV(g_statePrefix+"collapsed",value) && (value==0 || value==1)) g_collapsed=(value==1);
   g_stateLoaded=true;
   SavePanelState();
  }

void SavePanelState()
  {
   WriteGV(g_statePrefix+"mode",(double)g_mode);
   WriteGV(g_statePrefix+"lines",g_showLevels ? 1 : 0);
   WriteGV(g_statePrefix+"arrows",g_showArrows ? 1 : 0);
   WriteGV(g_statePrefix+"labels",g_showLabels ? 1 : 0);
   WriteGV(g_statePrefix+"collapsed",g_collapsed ? 1 : 0);
   FlushGVs();
  }

void DeletePanelState()
  {
   DeleteGV(g_statePrefix+"mode");
   DeleteGV(g_statePrefix+"lines");
   DeleteGV(g_statePrefix+"arrows");
   DeleteGV(g_statePrefix+"labels");
   DeleteGV(g_statePrefix+"collapsed");
   FlushGVs();
  }

string OriginalKey(const int i)
  {
   return g_statePrefix+"orig_"+IntegerToString((int)g_themeProps[i]);
  }

void SaveOriginalTheme()
  {
   // Existing originals survive reloads; never snapshot the already themed chart.
   for(int i=0;i<THEME_PROPERTY_COUNT;i++)
     {
      string key=OriginalKey(i);
      if(GVExists(key)) continue;
      long value=0;
      if(!ChartGetInteger(0,g_themeProps[i],0,value))
        { LogError("SaveOriginalTheme/ChartGetInteger",GetLastError()); continue; }
      WriteGV(key,(double)value);
     }
   FlushGVs();
  }

void ApplyTheme()
  {
   long values[THEME_PROPERTY_COUNT]=
     {C'26,28,41',C'131,133,144',C'131,133,144',C'131,133,144',
      C'185,54,51',C'185,54,51',C'185,54,51',C'200,202,212',C'200,202,212',false,false};
   for(int i=0;i<THEME_PROPERTY_COUNT;i++)
      if(GVExists(OriginalKey(i)) && !ChartSetInteger(0,g_themeProps[i],values[i]))
         LogError("ApplyTheme/ChartSetInteger",GetLastError());
  }

void RestoreTheme()
  {
   if(StringLen(g_statePrefix)==0) return;
   for(int i=0;i<THEME_PROPERTY_COUNT;i++)
     {
      string key=OriginalKey(i);
      double value=0;
      if(!ReadGV(key,value)) continue;
      if(!ChartSetInteger(0,g_themeProps[i],(long)value))
        { LogError("RestoreTheme/ChartSetInteger",GetLastError()); continue; }
      DeleteGV(key);
     }
   FlushGVs();
  }

bool ShouldRestoreTheme(const int reason)
  {
   return reason==REASON_REMOVE || reason==REASON_CHARTCLOSE || reason==REASON_CLOSE ||
          reason==REASON_TEMPLATE || reason==REASON_INITFAILED;
  }

bool SetObjectString(const string name,const ENUM_OBJECT_PROPERTY_STRING property,const string value)
  {
   if(ObjectSetString(0,name,property,value)) return true;
   LogError("SetObjectString",GetLastError());
   return false;
  }

int Pixel(const int value)
  {
   long dpi=TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   if(dpi<=0) dpi=96;
   return (int)MathRound((double)value*(double)dpi/96.0);
  }

bool PanelObject(const string suffix,const ENUM_OBJECT type,const int x,const int y,
                  const int width,const int height)
  {
   string name=g_panelPrefix+suffix;
   if(ObjectFind(0,name)<0 && !ObjectCreate(0,name,type,0,0,0))
     { LogError("PanelObject/ObjectCreate",GetLastError()); return false; }
   bool ok=true;
   if(!SetObjectInteger(name,OBJPROP_CORNER,CORNER_LEFT_UPPER)) ok=false;
   if(!SetObjectInteger(name,OBJPROP_XDISTANCE,x)) ok=false;
   if(!SetObjectInteger(name,OBJPROP_YDISTANCE,y)) ok=false;
   if(type!=OBJ_LABEL)
     {
      if(!SetObjectInteger(name,OBJPROP_XSIZE,width)) ok=false;
      if(!SetObjectInteger(name,OBJPROP_YSIZE,height)) ok=false;
     }
   if(!SetObjectInteger(name,OBJPROP_SELECTABLE,false)) ok=false;
   if(!SetObjectInteger(name,OBJPROP_HIDDEN,true)) ok=false;
   if(!SetObjectInteger(name,OBJPROP_BACK,false)) ok=false;
   if(!SetObjectInteger(name,OBJPROP_ZORDER,PANEL_ZORDER+(type==OBJ_BUTTON ? 1 : 0))) ok=false;
   return ok;
  }

void RemovePanelRows()
  {
   string names[]={"today","last","all","off","lines","arrows","labels"};
   for(int i=0;i<ArraySize(names);i++)
     {
      string name=g_panelPrefix+names[i];
      if(ObjectFind(0,name)>=0 && !ObjectDelete(0,name)) LogError("RemovePanelRows/ObjectDelete",GetLastError());
     }
  }

void BuildPanel()
  {
   if(!InpShowPanel || StringLen(g_panelPrefix)==0) return;
   long chartWidth=0,chartHeight=0;
   if(!ChartGetInteger(0,CHART_WIDTH_IN_PIXELS,0,chartWidth) ||
      !ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0,chartHeight))
     { LogError("BuildPanel/ChartGetInteger",GetLastError()); return; }
   int width=Pixel(PANEL_WIDTH),height=Pixel(g_collapsed ? PANEL_HEADER_HEIGHT : PANEL_HEIGHT);
   bool right=(InpPanelCorner==CORNER_RIGHT_UPPER || InpPanelCorner==CORNER_RIGHT_LOWER);
   bool lower=(InpPanelCorner==CORNER_LEFT_LOWER || InpPanelCorner==CORNER_RIGHT_LOWER);
   int x=right ? MathMax(0,(int)chartWidth-width-Pixel(PANEL_MARGIN)) : Pixel(PANEL_MARGIN);
   int y=lower ? MathMax(0,(int)chartHeight-height-Pixel(PANEL_MARGIN)) : Pixel(PANEL_MARGIN);
   if(PanelObject("bg",OBJ_RECTANGLE_LABEL,x,y,width,height))
     {
      SetObjectInteger(g_panelPrefix+"bg",OBJPROP_BGCOLOR,InpPanelBackground);
      SetObjectInteger(g_panelPrefix+"bg",OBJPROP_BORDER_TYPE,BORDER_FLAT);
      SetObjectInteger(g_panelPrefix+"bg",OBJPROP_COLOR,InpPanelBorder);
     }
   if(PanelObject("title",OBJ_LABEL,x+Pixel(9),y+Pixel(8),0,0))
     {
      SetObjectInteger(g_panelPrefix+"title",OBJPROP_ANCHOR,ANCHOR_LEFT_UPPER);
      SetObjectInteger(g_panelPrefix+"title",OBJPROP_FONTSIZE,LABEL_FONT_SIZE);
      SetObjectInteger(g_panelPrefix+"title",OBJPROP_COLOR,InpPanelText);
      SetObjectString(g_panelPrefix+"title",OBJPROP_FONT,"Segoe UI");
      SetObjectString(g_panelPrefix+"title",OBJPROP_TEXT,"AlgoFX Liquidity Sweeps");
     }
   PanelObject("collapse",OBJ_BUTTON,x+width-Pixel(29),y+Pixel(5),Pixel(22),Pixel(20));
   if(g_collapsed) RemovePanelRows();
   else
     {
      string modes[]={"today","last","all","off"};
      for(int i=0;i<4;i++)
         PanelObject(modes[i],OBJ_BUTTON,x+Pixel(9+i*71),y+Pixel(32),Pixel(65),Pixel(23));
      string toggles[]={"lines","arrows","labels"};
      for(int i=0;i<3;i++)
         PanelObject(toggles[i],OBJ_BUTTON,x+Pixel(9+i*95),y+Pixel(62),Pixel(89),Pixel(23));
     }
   UpdatePanelStates();
  }

void UpdatePanelStates()
  {
   string names[]={"today","last","all","off","lines","arrows","labels","collapse"};
   string text[]={"Today",IntegerToString(g_lastNDays)+"D","All","Off","Lines","Arrows","Labels",
                  g_collapsed ? "+" : "\x2013"};
   for(int i=0;i<8;i++)
     {
      if(g_collapsed && i<7) continue;
      bool active=(i<4 ? (int)g_mode==i :
                   (i==4 ? g_showLevels : (i==5 ? g_showArrows : (i==6 ? g_showLabels : false))));
      string name=g_panelPrefix+names[i];
      color bg=active ? InpButtonActiveBackground : InpButtonInactiveBackground;
      color fg=active ? InpButtonActiveText : InpButtonInactiveText;
      if(i==3 && active) { bg=InpOffActiveBackground; fg=InpOffActiveText; }
      if(i==7) fg=InpPanelMutedText;
      SetObjectInteger(name,OBJPROP_BGCOLOR,bg);
      SetObjectInteger(name,OBJPROP_COLOR,fg);
      SetObjectInteger(name,OBJPROP_BORDER_COLOR,InpPanelBorder);
      SetObjectInteger(name,OBJPROP_FONTSIZE,LABEL_FONT_SIZE);
      SetObjectInteger(name,OBJPROP_STATE,false);
      SetObjectString(name,OBJPROP_FONT,"Segoe UI");
      SetObjectString(name,OBJPROP_TEXT,text[i]);
     }
  }

void OnPanelClick(const string name)
  {
   if(!InpShowPanel || StringLen(g_panelPrefix)==0 || StringFind(name,g_panelPrefix)!=0) return;
   string key=StringSubstr(name,StringLen(g_panelPrefix));
   bool visibility=true;
   if(key=="today") g_mode=AFX_MODE_TODAY;
   else if(key=="last") g_mode=AFX_MODE_LAST_N;
   else if(key=="all") g_mode=AFX_MODE_ALL;
   else if(key=="off") g_mode=AFX_MODE_OFF;
   else if(key=="lines") g_showLevels=!g_showLevels;
   else if(key=="arrows") g_showArrows=!g_showArrows;
   else if(key=="labels") g_showLabels=!g_showLabels;
   else if(key=="collapse") { g_collapsed=!g_collapsed; visibility=false; }
   else return;
   SetObjectInteger(name,OBJPROP_STATE,false);
   SavePanelState();
   BuildPanel();
   if(visibility) ApplyVisibility();
   ChartRedraw();
  }

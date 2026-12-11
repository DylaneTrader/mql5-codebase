#property copyright "MQLXpert"
#property link      "https://mqlxpert.com/"
#property version   "1.01"
#property description "Historical key-level breakout, sweep and retest statistics analyser for MetaTrader 5."
#property description "Analyses previous day/week and session highs/lows with forward performance statistics."
#property indicator_chart_window
#property indicator_plots 0

enum ENUM_LEVEL_SOURCE
{
   LEVEL_SOURCE_PREVIOUS_DAY = 0,
   LEVEL_SOURCE_PREVIOUS_WEEK = 1,
   LEVEL_SOURCE_ASIA_SESSION = 2,
   LEVEL_SOURCE_LONDON_SESSION = 3,
   LEVEL_SOURCE_NEWYORK_SESSION = 4,
   LEVEL_SOURCE_ALL = 5
};

enum ENUM_INTERACTION_TYPE
{
   INTERACTION_BREAKOUT = 0,
   INTERACTION_SWEEP_REJECTION = 1,
   INTERACTION_RETEST_SUCCESS = 2,
   INTERACTION_RETEST_FAILURE = 3,
   INTERACTION_ALL = 4
};

enum ENUM_DIRECTION_FILTER
{
   DIRECTION_BOTH = 0,
   DIRECTION_BULLISH_ONLY = 1,
   DIRECTION_BEARISH_ONLY = 2
};

enum ENUM_SAME_BAR_RULE
{
   SAME_BAR_STOP_FIRST = 0,
   SAME_BAR_TARGET_FIRST = 1,
   SAME_BAR_EXCLUDE = 2
};

enum ENUM_LEVEL_TYPE
{
   LEVEL_PDH = 0,
   LEVEL_PDL = 1,
   LEVEL_PWH = 2,
   LEVEL_PWL = 3,
   LEVEL_ASIA_HIGH = 4,
   LEVEL_ASIA_LOW = 5,
   LEVEL_LONDON_HIGH = 6,
   LEVEL_LONDON_LOW = 7,
   LEVEL_NEWYORK_HIGH = 8,
   LEVEL_NEWYORK_LOW = 9
};

input group "Key Level Settings"
input ENUM_TIMEFRAMES AnalysisTimeframe = PERIOD_CURRENT;
input ENUM_LEVEL_SOURCE LevelSource = LEVEL_SOURCE_PREVIOUS_DAY;
input ENUM_INTERACTION_TYPE InteractionType = INTERACTION_BREAKOUT;
input ENUM_DIRECTION_FILTER DirectionFilter = DIRECTION_BOTH;
input int MaxBarsToScan = 20000;
input double MinimumBreakoutPoints = 50.0;
input double MinimumSweepPoints = 50.0;

input group "Retest Settings"
input double RetestTolerancePoints = 100.0;
input int RetestLookaheadBars = 10;

input group "Forward Analysis"
input int MFEMAEForwardBars = 10;
input double TargetPoints = 500.0;
input double StopPoints = 500.0;
input int TargetStopLookaheadBars = 10;
input ENUM_SAME_BAR_RULE SameBarRule = SAME_BAR_STOP_FIRST;

input group "Session Hours - Broker Time"
input int AsiaStartHour = 0;
input int AsiaEndHour = 7;
input int LondonStartHour = 7;
input int LondonEndHour = 13;
input int NewYorkStartHour = 13;
input int NewYorkEndHour = 21;

input group "Dashboard"
input bool ShowDashboard = true;
input int DashboardX = 20;
input int DashboardY = 30;
input int CellWidth = 44;
input int CellHeight = 25;
input int MinimumResolvedForRanking = 5;
input int RefreshSeconds = 15;

input group "CSV Export"
input string CSVFileName = "MQLXpert_Key_Level_Breakout_Retest_Statistics.csv";

struct BarLevels
{
   double pdh;
   double pdl;
   double pwh;
   double pwl;
   double asia_high;
   double asia_low;
   double london_high;
   double london_low;
   double newyork_high;
   double newyork_low;
   bool previous_day_ready;
   bool previous_week_ready;
   bool asia_ready;
   bool london_ready;
   bool newyork_ready;
};

struct LevelEvent
{
   datetime time;
   int direction;
   int hour;
   int weekday;
   int session;
   int level_type;
   int interaction_type;
   double level_price;
   double entry;
   double mfe;
   double mae;
   double ft1;
   double ft3;
   double ft5;
   double ft10;
   bool resolved;
   bool target_win;
};

struct Stats
{
   int signals;
   int bullish;
   int bearish;
   int resolved;
   int wins;
   int losses;
   int unresolved;
   double sum_mfe;
   double sum_mae;
   double sum_ft1;
   double sum_ft3;
   double sum_ft5;
   double sum_ft10;
};

string PREFIX = "MQLXpert_KLBRA_";
string dayNames[7] = {"Sun","Mon","Tue","Wed","Thu","Fri","Sat"};
string sessionNames[4] = {"Asia","London","New York","Other"};
string interactionNames[4] = {"Breakout","Sweep / Rejection","Retest Success","Retest Failure"};
string levelGroupNames[5] = {"Previous Day","Previous Week","Asia H/L","London H/L","New York H/L"};

LevelEvent events[];
BarLevels levels[];
MqlRates rates[];

Stats totalStats;
Stats bullishStats;
Stats bearishStats;
Stats hourly[24];
Stats weekday[7];
Stats sessionStats[4];
Stats heatmap[7][24];
Stats interactionStats[4];
Stats levelGroupStats[5];
Stats levelTypeStats[10];

int OnInit()
{
   IndicatorSetString(INDICATOR_SHORTNAME,"Key Level Breakout & Retest Statistics Analyzer");

   int seconds = RefreshSeconds;
   if(seconds < 1)
      seconds = 1;

   EventSetTimer(seconds);
   RefreshAnalysis();

   return(INIT_SUCCEEDED);
}

void OnDeinit(const int reason)
{
   EventKillTimer();
   DeleteObjects();
}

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
   return(rates_total);
}

void OnTimer()
{
   RefreshAnalysis();
}

void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
{
   if(id != CHARTEVENT_OBJECT_CLICK)
      return;

   if(sparam == PREFIX+"BTN_REFRESH")
   {
      RefreshAnalysis();
      ObjectSetInteger(0,sparam,OBJPROP_STATE,false);
      ChartRedraw();
   }
   else if(sparam == PREFIX+"BTN_EXPORT")
   {
      ExportCSV();
      ObjectSetInteger(0,sparam,OBJPROP_STATE,false);
      ChartRedraw();
   }
}

void RefreshAnalysis()
{
   ResetStats();

   int requested = MaxBarsToScan;
   if(requested < 100)
      requested = 100;

   int extra = MaxRequiredForwardBars()+AdjustedRetestLookahead()+10;
   int copied = CopyRates(_Symbol,AnalysisTimeframe,0,requested+extra,rates);

   if(copied <= extra+5)
   {
      if(ShowDashboard)
         DrawDashboard("Not enough historical bars available.");
      return;
   }

   ArraySetAsSeries(rates,false);

   PrecomputeLevels(copied);
   ScanInteractions(copied);

   if(ShowDashboard)
      DrawDashboard("");
   else
      DeleteObjects();

   ChartRedraw();
}

void ResetStats()
{
   ArrayResize(events,0);
   ArrayResize(rates,0);
   ArrayResize(levels,0);

   ClearStats(totalStats);
   ClearStats(bullishStats);
   ClearStats(bearishStats);

   for(int h=0; h<24; h++)
      ClearStats(hourly[h]);

   for(int d=0; d<7; d++)
   {
      ClearStats(weekday[d]);

      for(int h=0; h<24; h++)
         ClearStats(heatmap[d][h]);
   }

   for(int s=0; s<4; s++)
      ClearStats(sessionStats[s]);

   for(int i=0; i<4; i++)
      ClearStats(interactionStats[i]);

   for(int g=0; g<5; g++)
      ClearStats(levelGroupStats[g]);

   for(int l=0; l<10; l++)
      ClearStats(levelTypeStats[l]);
}

void ClearStats(Stats &s)
{
   s.signals = 0;
   s.bullish = 0;
   s.bearish = 0;
   s.resolved = 0;
   s.wins = 0;
   s.losses = 0;
   s.unresolved = 0;
   s.sum_mfe = 0.0;
   s.sum_mae = 0.0;
   s.sum_ft1 = 0.0;
   s.sum_ft3 = 0.0;
   s.sum_ft5 = 0.0;
   s.sum_ft10 = 0.0;
}

int MaxRequiredForwardBars()
{
   int value = MFEMAEForwardBars;

   if(TargetStopLookaheadBars > value)
      value = TargetStopLookaheadBars;

   if(value < 10)
      value = 10;

   return(value);
}

int AdjustedRetestLookahead()
{
   int value = RetestLookaheadBars;

   if(value < 1)
      value = 1;

   return(value);
}

void PrecomputeLevels(const int copied)
{
   ArrayResize(levels,copied);

   int currentDayKey = -1;
   bool currentDayReady = false;
   bool previousDayReady = false;
   double currentDayHigh = 0.0;
   double currentDayLow = 0.0;
   double previousDayHigh = 0.0;
   double previousDayLow = 0.0;

   datetime currentWeekKey = 0;
   bool currentWeekReady = false;
   bool previousWeekReady = false;
   double currentWeekHigh = 0.0;
   double currentWeekLow = 0.0;
   double previousWeekHigh = 0.0;
   double previousWeekLow = 0.0;

   bool sessionActive[3];
   bool sessionReady[3];
   datetime currentSessionKey[3];
   double currentSessionHigh[3];
   double currentSessionLow[3];
   double previousSessionHigh[3];
   double previousSessionLow[3];

   for(int s=0; s<3; s++)
   {
      sessionActive[s] = false;
      sessionReady[s] = false;
      currentSessionKey[s] = 0;
      currentSessionHigh[s] = 0.0;
      currentSessionLow[s] = 0.0;
      previousSessionHigh[s] = 0.0;
      previousSessionLow[s] = 0.0;
   }

   for(int i=0; i<copied; i++)
   {
      int dayKey = DateKey(rates[i].time);

      if(dayKey != currentDayKey)
      {
         if(currentDayReady)
         {
            previousDayHigh = currentDayHigh;
            previousDayLow = currentDayLow;
            previousDayReady = true;
         }

         currentDayKey = dayKey;
         currentDayHigh = rates[i].high;
         currentDayLow = rates[i].low;
         currentDayReady = true;
      }
      else
      {
         if(rates[i].high > currentDayHigh)
            currentDayHigh = rates[i].high;

         if(rates[i].low < currentDayLow)
            currentDayLow = rates[i].low;
      }

      datetime weekKey = WeekStart(rates[i].time);

      if(weekKey != currentWeekKey)
      {
         if(currentWeekReady)
         {
            previousWeekHigh = currentWeekHigh;
            previousWeekLow = currentWeekLow;
            previousWeekReady = true;
         }

         currentWeekKey = weekKey;
         currentWeekHigh = rates[i].high;
         currentWeekLow = rates[i].low;
         currentWeekReady = true;
      }
      else
      {
         if(rates[i].high > currentWeekHigh)
            currentWeekHigh = rates[i].high;

         if(rates[i].low < currentWeekLow)
            currentWeekLow = rates[i].low;
      }

      for(int s=0; s<3; s++)
      {
         int startHour = SessionStartHour(s);
         int endHour = SessionEndHour(s);
         datetime sessionKey = SessionInstanceStart(rates[i].time,startHour,endHour);

         if(sessionKey > 0)
         {
            if(!sessionActive[s] || currentSessionKey[s] != sessionKey)
            {
               if(sessionActive[s])
               {
                  previousSessionHigh[s] = currentSessionHigh[s];
                  previousSessionLow[s] = currentSessionLow[s];
                  sessionReady[s] = true;
               }

               currentSessionKey[s] = sessionKey;
               currentSessionHigh[s] = rates[i].high;
               currentSessionLow[s] = rates[i].low;
               sessionActive[s] = true;
            }
            else
            {
               if(rates[i].high > currentSessionHigh[s])
                  currentSessionHigh[s] = rates[i].high;

               if(rates[i].low < currentSessionLow[s])
                  currentSessionLow[s] = rates[i].low;
            }
         }
         else if(sessionActive[s])
         {
            previousSessionHigh[s] = currentSessionHigh[s];
            previousSessionLow[s] = currentSessionLow[s];
            sessionReady[s] = true;
            sessionActive[s] = false;
         }
      }

      levels[i].pdh = previousDayHigh;
      levels[i].pdl = previousDayLow;
      levels[i].pwh = previousWeekHigh;
      levels[i].pwl = previousWeekLow;
      levels[i].asia_high = previousSessionHigh[0];
      levels[i].asia_low = previousSessionLow[0];
      levels[i].london_high = previousSessionHigh[1];
      levels[i].london_low = previousSessionLow[1];
      levels[i].newyork_high = previousSessionHigh[2];
      levels[i].newyork_low = previousSessionLow[2];
      levels[i].previous_day_ready = previousDayReady;
      levels[i].previous_week_ready = previousWeekReady;
      levels[i].asia_ready = sessionReady[0];
      levels[i].london_ready = sessionReady[1];
      levels[i].newyork_ready = sessionReady[2];
   }
}

void ScanInteractions(const int copied)
{
   int maxForward = MaxRequiredForwardBars();
   int retestBars = AdjustedRetestLookahead();
   int lastIndex = copied-maxForward-retestBars-1;

   if(lastIndex <= 1)
      return;

   for(int i=1; i<=lastIndex; i++)
      ProcessSelectedLevels(i);
}

void ProcessSelectedLevels(const int i)
{
   if(LevelSource == LEVEL_SOURCE_PREVIOUS_DAY || LevelSource == LEVEL_SOURCE_ALL)
   {
      if(levels[i].previous_day_ready)
      {
         ProcessLevel(i,LEVEL_PDH,levels[i].pdh,true);
         ProcessLevel(i,LEVEL_PDL,levels[i].pdl,false);
      }
   }

   if(LevelSource == LEVEL_SOURCE_PREVIOUS_WEEK || LevelSource == LEVEL_SOURCE_ALL)
   {
      if(levels[i].previous_week_ready)
      {
         ProcessLevel(i,LEVEL_PWH,levels[i].pwh,true);
         ProcessLevel(i,LEVEL_PWL,levels[i].pwl,false);
      }
   }

   if(LevelSource == LEVEL_SOURCE_ASIA_SESSION || LevelSource == LEVEL_SOURCE_ALL)
   {
      if(levels[i].asia_ready)
      {
         ProcessLevel(i,LEVEL_ASIA_HIGH,levels[i].asia_high,true);
         ProcessLevel(i,LEVEL_ASIA_LOW,levels[i].asia_low,false);
      }
   }

   if(LevelSource == LEVEL_SOURCE_LONDON_SESSION || LevelSource == LEVEL_SOURCE_ALL)
   {
      if(levels[i].london_ready)
      {
         ProcessLevel(i,LEVEL_LONDON_HIGH,levels[i].london_high,true);
         ProcessLevel(i,LEVEL_LONDON_LOW,levels[i].london_low,false);
      }
   }

   if(LevelSource == LEVEL_SOURCE_NEWYORK_SESSION || LevelSource == LEVEL_SOURCE_ALL)
   {
      if(levels[i].newyork_ready)
      {
         ProcessLevel(i,LEVEL_NEWYORK_HIGH,levels[i].newyork_high,true);
         ProcessLevel(i,LEVEL_NEWYORK_LOW,levels[i].newyork_low,false);
      }
   }
}

void ProcessLevel(const int i,
                  const int levelType,
                  const double level,
                  const bool highLevel)
{
   if(level <= 0.0)
      return;

   double breakoutDistance = MinimumBreakoutPoints;
   double sweepDistance = MinimumSweepPoints;

   if(breakoutDistance < 0.0)
      breakoutDistance = 0.0;

   if(sweepDistance < 0.0)
      sweepDistance = 0.0;

   MqlRates current = rates[i];
   MqlRates previous = rates[i-1];

   bool breakout = false;
   bool sweep = false;
   int breakoutDirection = 0;
   int sweepDirection = 0;

   if(highLevel)
   {
      double confirmPrice = level+breakoutDistance*_Point;
      double sweepPrice = level+sweepDistance*_Point;

      breakout = previous.close <= level && current.close >= confirmPrice;
      sweep = previous.close <= level && current.high >= sweepPrice && current.close <= level;
      breakoutDirection = 1;
      sweepDirection = -1;
   }
   else
   {
      double confirmPrice = level-breakoutDistance*_Point;
      double sweepPrice = level-sweepDistance*_Point;

      breakout = previous.close >= level && current.close <= confirmPrice;
      sweep = previous.close >= level && current.low <= sweepPrice && current.close >= level;
      breakoutDirection = -1;
      sweepDirection = 1;
   }

   if(breakout)
   {
      AddEventIfAllowed(i,breakoutDirection,levelType,INTERACTION_BREAKOUT,level);

      int retestIndex = -1;
      bool retestSuccess = false;

      if(FindRetest(i,breakoutDirection,level,retestIndex,retestSuccess))
      {
         if(retestSuccess)
         {
            AddEventIfAllowed(retestIndex,
                              breakoutDirection,
                              levelType,
                              INTERACTION_RETEST_SUCCESS,
                              level);
         }
         else
         {
            AddEventIfAllowed(retestIndex,
                              -breakoutDirection,
                              levelType,
                              INTERACTION_RETEST_FAILURE,
                              level);
         }
      }
   }

   if(sweep)
      AddEventIfAllowed(i,sweepDirection,levelType,INTERACTION_SWEEP_REJECTION,level);
}

bool FindRetest(const int breakoutIndex,
                const int breakoutDirection,
                const double level,
                int &retestIndex,
                bool &success)
{
   retestIndex = -1;
   success = false;

   int bars = AdjustedRetestLookahead();
   double tolerance = RetestTolerancePoints;

   if(tolerance < 0.0)
      tolerance = 0.0;

   double zone = tolerance*_Point;
   int last = breakoutIndex+bars;

   if(last >= ArraySize(rates))
      last = ArraySize(rates)-1;

   for(int j=breakoutIndex+1; j<=last; j++)
   {
      bool touched = rates[j].low <= level+zone && rates[j].high >= level-zone;

      if(!touched)
         continue;

      retestIndex = j;

      if(breakoutDirection > 0)
         success = rates[j].close >= level;
      else
         success = rates[j].close <= level;

      return(true);
   }

   return(false);
}

void AddEventIfAllowed(const int i,
                       const int direction,
                       const int levelType,
                       const int interactionType,
                       const double level)
{
   if(!InteractionAllowed(interactionType))
      return;

   if(DirectionFilter == DIRECTION_BULLISH_ONLY && direction < 0)
      return;

   if(DirectionFilter == DIRECTION_BEARISH_ONLY && direction > 0)
      return;

   if(i < 0 || i >= ArraySize(rates))
      return;

   LevelEvent e;
   BuildEvent(i,direction,levelType,interactionType,level,e);

   int index = ArraySize(events);
   ArrayResize(events,index+1);
   events[index] = e;

   AddEventToStats(totalStats,e);

   if(direction > 0)
      AddEventToStats(bullishStats,e);
   else
      AddEventToStats(bearishStats,e);

   AddEventToStats(hourly[e.hour],e);
   AddEventToStats(weekday[e.weekday],e);
   AddEventToStats(sessionStats[e.session],e);
   AddEventToStats(heatmap[e.weekday][e.hour],e);
   AddEventToStats(interactionStats[interactionType],e);
   AddEventToStats(levelTypeStats[levelType],e);

   int group = LevelGroupIndex(levelType);
   if(group >= 0 && group < 5)
      AddEventToStats(levelGroupStats[group],e);
}

bool InteractionAllowed(const int interactionType)
{
   if(InteractionType == INTERACTION_ALL)
      return(true);

   return((int)InteractionType == interactionType);
}

void BuildEvent(const int i,
                const int direction,
                const int levelType,
                const int interactionType,
                const double level,
                LevelEvent &e)
{
   e.time = rates[i].time;
   e.direction = direction;
   e.level_type = levelType;
   e.interaction_type = interactionType;
   e.level_price = level;
   e.entry = rates[i].close;

   MqlDateTime dt;
   TimeToStruct(e.time,dt);

   e.hour = dt.hour;
   e.weekday = dt.day_of_week;
   e.session = SessionIndex(e.hour);

   e.ft1 = DirectionalCloseMove(i,1,direction);
   e.ft3 = DirectionalCloseMove(i,3,direction);
   e.ft5 = DirectionalCloseMove(i,5,direction);
   e.ft10 = DirectionalCloseMove(i,10,direction);

   CalculateMFEMAE(i,direction,e.mfe,e.mae);
   CalculateTargetStopResult(i,direction,e.resolved,e.target_win);
}

double DirectionalCloseMove(const int i,const int forward,const int direction)
{
   int future = i+forward;

   if(future >= ArraySize(rates))
      return(0.0);

   if(direction > 0)
      return((rates[future].close-rates[i].close)/_Point);

   return((rates[i].close-rates[future].close)/_Point);
}

void CalculateMFEMAE(const int i,const int direction,double &mfe,double &mae)
{
   mfe = 0.0;
   mae = 0.0;

   int bars = MFEMAEForwardBars;
   if(bars < 1)
      bars = 1;

   double entry = rates[i].close;
   int last = i+bars;

   if(last >= ArraySize(rates))
      last = ArraySize(rates)-1;

   for(int j=i+1; j<=last; j++)
   {
      double favourable = 0.0;
      double adverse = 0.0;

      if(direction > 0)
      {
         favourable = (rates[j].high-entry)/_Point;
         adverse = (entry-rates[j].low)/_Point;
      }
      else
      {
         favourable = (entry-rates[j].low)/_Point;
         adverse = (rates[j].high-entry)/_Point;
      }

      if(favourable > mfe)
         mfe = favourable;

      if(adverse > mae)
         mae = adverse;
   }
}

void CalculateTargetStopResult(const int i,
                               const int direction,
                               bool &resolved,
                               bool &targetWin)
{
   resolved = false;
   targetWin = false;

   if(TargetPoints <= 0.0 || StopPoints <= 0.0)
      return;

   int bars = TargetStopLookaheadBars;
   if(bars < 1)
      bars = 1;

   double entry = rates[i].close;
   double target = entry;
   double stop = entry;

   if(direction > 0)
   {
      target = entry+TargetPoints*_Point;
      stop = entry-StopPoints*_Point;
   }
   else
   {
      target = entry-TargetPoints*_Point;
      stop = entry+StopPoints*_Point;
   }

   int last = i+bars;

   if(last >= ArraySize(rates))
      last = ArraySize(rates)-1;

   for(int j=i+1; j<=last; j++)
   {
      bool targetHit = false;
      bool stopHit = false;

      if(direction > 0)
      {
         targetHit = rates[j].high >= target;
         stopHit = rates[j].low <= stop;
      }
      else
      {
         targetHit = rates[j].low <= target;
         stopHit = rates[j].high >= stop;
      }

      if(targetHit && stopHit)
      {
         if(SameBarRule == SAME_BAR_EXCLUDE)
         {
            resolved = false;
            targetWin = false;
            return;
         }

         resolved = true;
         targetWin = (SameBarRule == SAME_BAR_TARGET_FIRST);
         return;
      }

      if(targetHit)
      {
         resolved = true;
         targetWin = true;
         return;
      }

      if(stopHit)
      {
         resolved = true;
         targetWin = false;
         return;
      }
   }
}

void AddEventToStats(Stats &s,const LevelEvent &e)
{
   s.signals++;

   if(e.direction > 0)
      s.bullish++;
   else
      s.bearish++;

   if(e.resolved)
   {
      s.resolved++;

      if(e.target_win)
         s.wins++;
      else
         s.losses++;
   }
   else
   {
      s.unresolved++;
   }

   s.sum_mfe += e.mfe;
   s.sum_mae += e.mae;
   s.sum_ft1 += e.ft1;
   s.sum_ft3 += e.ft3;
   s.sum_ft5 += e.ft5;
   s.sum_ft10 += e.ft10;
}

double WinRate(const Stats &s)
{
   if(s.resolved <= 0)
      return(0.0);

   return((double)s.wins/(double)s.resolved*100.0);
}

double AverageMFE(const Stats &s)
{
   if(s.signals <= 0)
      return(0.0);

   return(s.sum_mfe/(double)s.signals);
}

double AverageMAE(const Stats &s)
{
   if(s.signals <= 0)
      return(0.0);

   return(s.sum_mae/(double)s.signals);
}

double AverageFT(const Stats &s,const int bars)
{
   if(s.signals <= 0)
      return(0.0);

   if(bars == 1)
      return(s.sum_ft1/(double)s.signals);

   if(bars == 3)
      return(s.sum_ft3/(double)s.signals);

   if(bars == 5)
      return(s.sum_ft5/(double)s.signals);

   return(s.sum_ft10/(double)s.signals);
}

int SessionIndex(const int hour)
{
   if(HourInside(hour,AsiaStartHour,AsiaEndHour))
      return(0);

   if(HourInside(hour,LondonStartHour,LondonEndHour))
      return(1);

   if(HourInside(hour,NewYorkStartHour,NewYorkEndHour))
      return(2);

   return(3);
}

bool HourInside(const int hour,const int startHour,const int endHour)
{
   int start = startHour;
   int end = endHour;

   if(start < 0)
      start = 0;
   if(start > 23)
      start = 23;
   if(end < 0)
      end = 0;
   if(end > 24)
      end = 24;

   if(start == end)
      return(false);

   if(start < end)
      return(hour >= start && hour < end);

   return(hour >= start || hour < end);
}

int SessionStartHour(const int session)
{
   if(session == 0)
      return(AsiaStartHour);

   if(session == 1)
      return(LondonStartHour);

   return(NewYorkStartHour);
}

int SessionEndHour(const int session)
{
   if(session == 0)
      return(AsiaEndHour);

   if(session == 1)
      return(LondonEndHour);

   return(NewYorkEndHour);
}

int DateKey(const datetime time)
{
   MqlDateTime dt;
   TimeToStruct(time,dt);
   return(dt.year*10000+dt.mon*100+dt.day);
}

datetime DayStart(const datetime time)
{
   MqlDateTime dt;
   TimeToStruct(time,dt);
   dt.hour = 0;
   dt.min = 0;
   dt.sec = 0;
   return(StructToTime(dt));
}

datetime WeekStart(const datetime time)
{
   MqlDateTime dt;
   TimeToStruct(time,dt);

   datetime day = DayStart(time);
   int offset = dt.day_of_week == 0 ? 6 : dt.day_of_week-1;

   return(day-offset*86400);
}

datetime SessionInstanceStart(const datetime time,
                              const int startHour,
                              const int endHour)
{
   MqlDateTime dt;
   TimeToStruct(time,dt);

   if(!HourInside(dt.hour,startHour,endHour))
      return(0);

   int start = startHour;
   int end = endHour;

   if(start < 0)
      start = 0;
   if(start > 23)
      start = 23;
   if(end < 0)
      end = 0;
   if(end > 24)
      end = 24;

   datetime day = DayStart(time);

   if(start < end)
      return(day+start*3600);

   if(start > end)
   {
      if(dt.hour >= start)
         return(day+start*3600);

      return(day-86400+start*3600);
   }

   return(0);
}

int LevelGroupIndex(const int levelType)
{
   if(levelType == LEVEL_PDH || levelType == LEVEL_PDL)
      return(0);

   if(levelType == LEVEL_PWH || levelType == LEVEL_PWL)
      return(1);

   if(levelType == LEVEL_ASIA_HIGH || levelType == LEVEL_ASIA_LOW)
      return(2);

   if(levelType == LEVEL_LONDON_HIGH || levelType == LEVEL_LONDON_LOW)
      return(3);

   if(levelType == LEVEL_NEWYORK_HIGH || levelType == LEVEL_NEWYORK_LOW)
      return(4);

   return(-1);
}

void DeleteObjects()
{
   ObjectsDeleteAll(0,PREFIX);
}

void DrawDashboard(const string message)
{
   DeleteObjects();

   int x = DashboardX;
   int y = DashboardY;
   int heatmapOffsetX = 435;
   int heatmapWidth = 24*CellWidth;
   int width = heatmapOffsetX+heatmapWidth+55;
   int height = 575;

   if(width < 1285)
      width = 1285;

   CreateRectangle(PREFIX+"BG",x,y,width,height,C'6,14,25',C'0,180,220');

   CreateLabel(PREFIX+"TITLE","MQLXpert Key Level Breakout & Retest Statistics Analyzer",
               x+18,y+12,13,clrWhite,true);

   string filter = _Symbol+" | "+TimeframeText()+" | "+LevelSourceText()+" | "+InteractionText();
   CreateLabel(PREFIX+"FILTER",filter,x+18,y+37,9,C'145,195,215',false);
   CreateLabel(PREFIX+"FILTER_DIRECTION","Direction: "+DirectionText(),x+18,y+55,9,C'145,195,215',false);

   if(message != "")
      CreateLabel(PREFIX+"MESSAGE",message,x+18,y+62,10,C'255,190,80',true);

   DrawSummary(x+18,y+70);
   DrawDirectionStats(x+18,y+265);
   DrawHeatmap(x+heatmapOffsetX,y+70);

   DrawInteractionStats(x+18,y+365);
   DrawLevelStats(x+500,y+365);
   DrawSessionStats(x+900,y+365);

   CreateButton(PREFIX+"BTN_REFRESH","REFRESH",x+18,y+520,105,30,C'16,45,65',C'0,200,240');
   CreateButton(PREFIX+"BTN_EXPORT","EXPORT CSV",x+133,y+520,120,30,C'16,45,65',C'0,200,240');

}

void DrawSummary(const int x,const int y)
{
   CreateLabel(PREFIX+"SUM_H","SUMMARY",x,y,10,C'0,220,255',true);

   CreateLabel(PREFIX+"SUM_1","Signals: "+IntegerToString(totalStats.signals),
               x,y+24,10,clrWhite,false);

   CreateLabel(PREFIX+"SUM_2",
               "Target-before-stop: "+DoubleToString(WinRate(totalStats),2)+"%  ("+
               IntegerToString(totalStats.wins)+"/"+IntegerToString(totalStats.resolved)+")",
               x,y+46,10,ResultColor(WinRate(totalStats)-50.0),false);

   CreateLabel(PREFIX+"SUM_3","Avg MFE: "+DoubleToString(AverageMFE(totalStats),1)+" pts",
               x,y+68,10,C'95,225,155',false);

   CreateLabel(PREFIX+"SUM_4","Avg MAE: "+DoubleToString(AverageMAE(totalStats),1)+" pts",
               x,y+90,10,C'255,150,110',false);

   CreateLabel(PREFIX+"SUM_5",
               "Follow-through: 1="+DoubleToString(AverageFT(totalStats,1),1)+
               " | 3="+DoubleToString(AverageFT(totalStats,3),1)+
               " | 5="+DoubleToString(AverageFT(totalStats,5),1)+
               " | 10="+DoubleToString(AverageFT(totalStats,10),1)+" pts",
               x,y+112,9,clrWhite,false);

   int bestHour = FindBestHour();
   int worstHour = FindWorstHour();
   int bestDay = FindBestDay();
   int worstDay = FindWorstDay();

   string bestHourText = bestHour >= 0 ? HourText(bestHour)+" ("+DoubleToString(WinRate(hourly[bestHour]),1)+"%)" : "n/a";
   string worstHourText = worstHour >= 0 ? HourText(worstHour)+" ("+DoubleToString(WinRate(hourly[worstHour]),1)+"%)" : "n/a";
   string bestDayText = bestDay >= 0 ? dayNames[bestDay]+" ("+DoubleToString(WinRate(weekday[bestDay]),1)+"%)" : "n/a";
   string worstDayText = worstDay >= 0 ? dayNames[worstDay]+" ("+DoubleToString(WinRate(weekday[worstDay]),1)+"%)" : "n/a";

   CreateLabel(PREFIX+"SUM_6","Best hour: "+bestHourText,x,y+138,9,C'95,225,155',false);
   CreateLabel(PREFIX+"SUM_7","Worst hour: "+worstHourText,x+190,y+138,9,C'255,115,115',false);
   CreateLabel(PREFIX+"SUM_8","Best day: "+bestDayText,x,y+160,9,C'95,225,155',false);
   CreateLabel(PREFIX+"SUM_9","Worst day: "+worstDayText,x+190,y+160,9,C'255,115,115',false);
}

void DrawDirectionStats(const int x,const int y)
{
   CreateLabel(PREFIX+"DIR_H","BUY / SELL STATISTICS",x,y,10,C'0,220,255',true);

   CreateLabel(PREFIX+"DIR_B",
               "Bullish: "+IntegerToString(bullishStats.signals)+
               " signals | Win "+DoubleToString(WinRate(bullishStats),1)+"% | MFE "+
               DoubleToString(AverageMFE(bullishStats),1)+" | MAE "+
               DoubleToString(AverageMAE(bullishStats),1),
               x,y+26,9,C'95,225,155',false);

   CreateLabel(PREFIX+"DIR_S",
               "Bearish: "+IntegerToString(bearishStats.signals)+
               " signals | Win "+DoubleToString(WinRate(bearishStats),1)+"% | MFE "+
               DoubleToString(AverageMFE(bearishStats),1)+" | MAE "+
               DoubleToString(AverageMAE(bearishStats),1),
               x,y+50,9,C'255,130,130',false);

   CreateLabel(PREFIX+"DIR_T",
               "Target "+DoubleToString(TargetPoints,0)+" pts before Stop "+DoubleToString(StopPoints,0)+
               " pts | Lookahead "+IntegerToString(TargetStopLookaheadBars)+" bars",
               x,y+76,8,C'160,180,195',false);
}

void DrawInteractionStats(const int x,const int y)
{
   CreateLabel(PREFIX+"INT_H","INTERACTION PERFORMANCE",x,y,10,C'0,220,255',true);

   for(int i=0; i<4; i++)
   {
      string text = interactionNames[i]+": "+IntegerToString(interactionStats[i].signals)+
                    " | Win "+DoubleToString(WinRate(interactionStats[i]),1)+"% | MFE "+
                    DoubleToString(AverageMFE(interactionStats[i]),1)+" | MAE "+
                    DoubleToString(AverageMAE(interactionStats[i]),1);

      CreateLabel(PREFIX+"INT_"+IntegerToString(i),
                  text,
                  x,
                  y+25+i*22,
                  8,
                  clrWhite,
                  false);
   }
}

void DrawLevelStats(const int x,const int y)
{
   CreateLabel(PREFIX+"LVL_H","LEVEL PERFORMANCE",x,y,10,C'0,220,255',true);

   for(int g=0; g<5; g++)
   {
      string text = levelGroupNames[g]+": "+IntegerToString(levelGroupStats[g].signals)+
                    " | Win "+DoubleToString(WinRate(levelGroupStats[g]),1)+"% | MFE "+
                    DoubleToString(AverageMFE(levelGroupStats[g]),1)+" | MAE "+
                    DoubleToString(AverageMAE(levelGroupStats[g]),1);

      CreateLabel(PREFIX+"LVL_"+IntegerToString(g),
                  text,
                  x,
                  y+25+g*22,
                  8,
                  clrWhite,
                  false);
   }
}

void DrawSessionStats(const int x,const int y)
{
   CreateLabel(PREFIX+"SES_H","SIGNAL SESSION PERFORMANCE",x,y,10,C'0,220,255',true);

   for(int s=0; s<4; s++)
   {
      string text = sessionNames[s]+": "+IntegerToString(sessionStats[s].signals)+
                    " | Win "+DoubleToString(WinRate(sessionStats[s]),1)+"% | MFE "+
                    DoubleToString(AverageMFE(sessionStats[s]),1)+" | MAE "+
                    DoubleToString(AverageMAE(sessionStats[s]),1);

      CreateLabel(PREFIX+"SES_"+IntegerToString(s),
                  text,
                  x,
                  y+25+s*22,
                  8,
                  s == 3 ? C'160,170,180' : clrWhite,
                  false);
   }
}

void DrawHeatmap(const int x,const int y)
{
   CreateLabel(PREFIX+"HM_TITLE",
               "TARGET-BEFORE-STOP WIN RATE HEATMAP",
               x,y-15,10,C'0,220,255',true);

   for(int h=0; h<24; h++)
   {
      CreateLabel(PREFIX+"HH_"+IntegerToString(h),
                  IntegerToString(h),
                  x+h*CellWidth+12,
                  y,
                  8,
                  C'180,195,205',
                  false);
   }

   for(int d=0; d<7; d++)
   {
      int rowY = y+25+d*CellHeight;

      CreateLabel(PREFIX+"DAY_"+IntegerToString(d),
                  dayNames[d],
                  x-36,
                  rowY+5,
                  8,
                  C'205,215,225',
                  true);

      for(int h=0; h<24; h++)
      {
         int cellX = x+h*CellWidth;
         string name = PREFIX+"CELL_"+IntegerToString(d)+"_"+IntegerToString(h);

         CreateRectangle(name,cellX,rowY,CellWidth-2,CellHeight-2,HeatColor(heatmap[d][h]),C'24,34,46');

         string text = "-";

         if(heatmap[d][h].resolved > 0)
            text = DoubleToString(WinRate(heatmap[d][h]),0)+"%";

         CreateLabel(name+"_TXT",text,cellX+4,rowY+5,7,clrWhite,false);
      }
   }

   int legendY = y+25+7*CellHeight+12;

   CreateLabel(PREFIX+"LEG_1","Green = higher target-hit rate",x,legendY,8,C'95,225,155',false);
   CreateLabel(PREFIX+"LEG_2","Red = lower target-hit rate",x+220,legendY,8,C'255,115,115',false);
   CreateLabel(PREFIX+"LEG_3","Grey = no resolved samples",x+430,legendY,8,C'150,160,170',false);
}

color HeatColor(const Stats &s)
{
   if(s.resolved <= 0)
      return(C'35,43,52');

   double wr = WinRate(s);

   if(wr >= 75.0)
      return(C'18,145,105');

   if(wr >= 60.0)
      return(C'24,110,90');

   if(wr >= 50.0)
      return(C'36,85,75');

   if(wr >= 40.0)
      return(C'105,62,62');

   if(wr >= 25.0)
      return(C'135,52,60');

   return(C'165,42,52');
}

int FindBestHour()
{
   int index = -1;
   double value = -1.0;

   for(int h=0; h<24; h++)
   {
      if(hourly[h].resolved < MinimumResolvedForRanking)
         continue;

      double wr = WinRate(hourly[h]);

      if(wr > value)
      {
         value = wr;
         index = h;
      }
   }

   return(index);
}

int FindWorstHour()
{
   int index = -1;
   double value = 101.0;

   for(int h=0; h<24; h++)
   {
      if(hourly[h].resolved < MinimumResolvedForRanking)
         continue;

      double wr = WinRate(hourly[h]);

      if(wr < value)
      {
         value = wr;
         index = h;
      }
   }

   return(index);
}

int FindBestDay()
{
   int index = -1;
   double value = -1.0;

   for(int d=0; d<7; d++)
   {
      if(weekday[d].resolved < MinimumResolvedForRanking)
         continue;

      double wr = WinRate(weekday[d]);

      if(wr > value)
      {
         value = wr;
         index = d;
      }
   }

   return(index);
}

int FindWorstDay()
{
   int index = -1;
   double value = 101.0;

   for(int d=0; d<7; d++)
   {
      if(weekday[d].resolved < MinimumResolvedForRanking)
         continue;

      double wr = WinRate(weekday[d]);

      if(wr < value)
      {
         value = wr;
         index = d;
      }
   }

   return(index);
}

string LevelSourceText()
{
   if(LevelSource == LEVEL_SOURCE_PREVIOUS_DAY)
      return("Previous Day H/L");

   if(LevelSource == LEVEL_SOURCE_PREVIOUS_WEEK)
      return("Previous Week H/L");

   if(LevelSource == LEVEL_SOURCE_ASIA_SESSION)
      return("Asia H/L");

   if(LevelSource == LEVEL_SOURCE_LONDON_SESSION)
      return("London H/L");

   if(LevelSource == LEVEL_SOURCE_NEWYORK_SESSION)
      return("New York H/L");

   return("All Levels");
}

string InteractionText()
{
   if(InteractionType == INTERACTION_BREAKOUT)
      return("Breakout");

   if(InteractionType == INTERACTION_SWEEP_REJECTION)
      return("Sweep / Rejection");

   if(InteractionType == INTERACTION_RETEST_SUCCESS)
      return("Retest Success");

   if(InteractionType == INTERACTION_RETEST_FAILURE)
      return("Retest Failure");

   return("All Interactions");
}

string DirectionText()
{
   if(DirectionFilter == DIRECTION_BULLISH_ONLY)
      return("Bullish only");

   if(DirectionFilter == DIRECTION_BEARISH_ONLY)
      return("Bearish only");

   return("Bullish + Bearish");
}

string LevelTypeText(const int levelType)
{
   if(levelType == LEVEL_PDH)
      return("PDH");

   if(levelType == LEVEL_PDL)
      return("PDL");

   if(levelType == LEVEL_PWH)
      return("PWH");

   if(levelType == LEVEL_PWL)
      return("PWL");

   if(levelType == LEVEL_ASIA_HIGH)
      return("Asia High");

   if(levelType == LEVEL_ASIA_LOW)
      return("Asia Low");

   if(levelType == LEVEL_LONDON_HIGH)
      return("London High");

   if(levelType == LEVEL_LONDON_LOW)
      return("London Low");

   if(levelType == LEVEL_NEWYORK_HIGH)
      return("New York High");

   return("New York Low");
}

string InteractionEventText(const int interactionType)
{
   if(interactionType >= 0 && interactionType < 4)
      return(interactionNames[interactionType]);

   return("Unknown");
}

string TimeframeText()
{
   ENUM_TIMEFRAMES tf = AnalysisTimeframe;

   if(tf == PERIOD_CURRENT)
      tf = (ENUM_TIMEFRAMES)_Period;

   return(EnumToString(tf));
}

string HourText(const int hour)
{
   string h1 = IntegerToString(hour);
   string h2 = IntegerToString((hour+1)%24);

   if(hour < 10)
      h1 = "0"+h1;

   if(((hour+1)%24) < 10)
      h2 = "0"+h2;

   return(h1+":00-"+h2+":00");
}

color ResultColor(const double value)
{
   if(value > 0.0)
      return(C'95,225,155');

   if(value < 0.0)
      return(C'255,115,115');

   return(clrWhite);
}

void CreateRectangle(const string name,
                     const int x,
                     const int y,
                     const int width,
                     const int height,
                     const color bg,
                     const color border)
{
   if(ObjectFind(0,name) < 0)
      ObjectCreate(0,name,OBJ_RECTANGLE_LABEL,0,0,0);

   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,width);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,height);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,bg);
   ObjectSetInteger(0,name,OBJPROP_COLOR,border);
   ObjectSetInteger(0,name,OBJPROP_BORDER_TYPE,BORDER_FLAT);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
}

void CreateLabel(const string name,
                 const string text,
                 const int x,
                 const int y,
                 const int size,
                 const color clr,
                 const bool bold)
{
   if(ObjectFind(0,name) < 0)
      ObjectCreate(0,name,OBJ_LABEL,0,0,0);

   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,size);
   ObjectSetString(0,name,OBJPROP_FONT,bold ? "Arial Bold" : "Arial");
   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
}

void CreateButton(const string name,
                  const string text,
                  const int x,
                  const int y,
                  const int width,
                  const int height,
                  const color bg,
                  const color border)
{
   if(ObjectFind(0,name) < 0)
      ObjectCreate(0,name,OBJ_BUTTON,0,0,0);

   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,width);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,height);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,bg);
   ObjectSetInteger(0,name,OBJPROP_COLOR,border);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,9);
   ObjectSetString(0,name,OBJPROP_FONT,"Arial Bold");
   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
}

bool ExportCSV()
{
   int handle = FileOpen(CSVFileName,FILE_WRITE|FILE_CSV|FILE_ANSI,',');

   if(handle == INVALID_HANDLE)
   {
      Print("Key Level Breakout & Retest Statistics Analyzer: Unable to open CSV file. Error ",GetLastError());
      return(false);
   }

   FileWrite(handle,"MQLXpert Key Level Breakout & Retest Statistics Analyzer");
   FileWrite(handle,"Generated",TimeToString(TimeCurrent(),TIME_DATE|TIME_SECONDS));
   FileWrite(handle,"Symbol",_Symbol);
   FileWrite(handle,"Timeframe",TimeframeText());
   FileWrite(handle,"Level Source",LevelSourceText());
   FileWrite(handle,"Interaction",InteractionText());
   FileWrite(handle,"Direction",DirectionText());
   FileWrite(handle,"Minimum Breakout Points",DoubleToString(MinimumBreakoutPoints,1));
   FileWrite(handle,"Minimum Sweep Points",DoubleToString(MinimumSweepPoints,1));
   FileWrite(handle,"Retest Tolerance Points",DoubleToString(RetestTolerancePoints,1));
   FileWrite(handle,"Retest Lookahead Bars",RetestLookaheadBars);
   FileWrite(handle,"Target Points",DoubleToString(TargetPoints,1));
   FileWrite(handle,"Stop Points",DoubleToString(StopPoints,1));
   FileWrite(handle,"Target/Stop Lookahead Bars",TargetStopLookaheadBars);
   FileWrite(handle,"");

   FileWrite(handle,
             "Time",
             "Direction",
             "Level Type",
             "Interaction",
             "Level Price",
             "Entry",
             "Hour",
             "Weekday",
             "Session",
             "Resolved",
             "Target Win",
             "MFE Points",
             "MAE Points",
             "Follow 1",
             "Follow 3",
             "Follow 5",
             "Follow 10");

   int total = ArraySize(events);

   for(int i=0; i<total; i++)
   {
      string direction = events[i].direction > 0 ? "Bullish" : "Bearish";
      string resolved = events[i].resolved ? "Yes" : "No";
      string win = events[i].resolved ? (events[i].target_win ? "Yes" : "No") : "";

      FileWrite(handle,
                TimeToString(events[i].time,TIME_DATE|TIME_MINUTES),
                direction,
                LevelTypeText(events[i].level_type),
                InteractionEventText(events[i].interaction_type),
                DoubleToString(events[i].level_price,_Digits),
                DoubleToString(events[i].entry,_Digits),
                events[i].hour,
                dayNames[events[i].weekday],
                sessionNames[events[i].session],
                resolved,
                win,
                DoubleToString(events[i].mfe,1),
                DoubleToString(events[i].mae,1),
                DoubleToString(events[i].ft1,1),
                DoubleToString(events[i].ft3,1),
                DoubleToString(events[i].ft5,1),
                DoubleToString(events[i].ft10,1));
   }

   FileWrite(handle,"");
   FileWrite(handle,"SUMMARY");
   FileWrite(handle,"Signals",totalStats.signals);
   FileWrite(handle,"Resolved",totalStats.resolved);
   FileWrite(handle,"Target Wins",totalStats.wins);
   FileWrite(handle,"Stop Losses",totalStats.losses);
   FileWrite(handle,"Target-Before-Stop Win Rate",DoubleToString(WinRate(totalStats),2));
   FileWrite(handle,"Average MFE Points",DoubleToString(AverageMFE(totalStats),2));
   FileWrite(handle,"Average MAE Points",DoubleToString(AverageMAE(totalStats),2));
   FileWrite(handle,"Average Follow 1",DoubleToString(AverageFT(totalStats,1),2));
   FileWrite(handle,"Average Follow 3",DoubleToString(AverageFT(totalStats,3),2));
   FileWrite(handle,"Average Follow 5",DoubleToString(AverageFT(totalStats,5),2));
   FileWrite(handle,"Average Follow 10",DoubleToString(AverageFT(totalStats,10),2));

   FileWrite(handle,"");
   FileWrite(handle,"INTERACTION SUMMARY");

   for(int j=0; j<4; j++)
   {
      FileWrite(handle,
                interactionNames[j],
                interactionStats[j].signals,
                DoubleToString(WinRate(interactionStats[j]),2),
                DoubleToString(AverageMFE(interactionStats[j]),2),
                DoubleToString(AverageMAE(interactionStats[j]),2));
   }

   FileWrite(handle,"");
   FileWrite(handle,"LEVEL SUMMARY");

   for(int g=0; g<5; g++)
   {
      FileWrite(handle,
                levelGroupNames[g],
                levelGroupStats[g].signals,
                DoubleToString(WinRate(levelGroupStats[g]),2),
                DoubleToString(AverageMFE(levelGroupStats[g]),2),
                DoubleToString(AverageMAE(levelGroupStats[g]),2));
   }

   FileClose(handle);

   string path = TerminalInfoString(TERMINAL_DATA_PATH)+"\\MQL5\\Files\\"+CSVFileName;
   Print("Key Level Breakout & Retest Statistics Analyzer: CSV exported to ",path);

   return(true);
}

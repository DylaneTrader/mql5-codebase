#property copyright "MQLXpert"
#property link      "https://mqlxpert.com/"
#property version   "1.01"
#property description "Historical reversal candle statistics analyser for MetaTrader 5."
#property description "Analyses Engulfing, Rejection/Pin Bar and Outside Bar patterns."
#property indicator_chart_window
#property indicator_plots 0

enum ENUM_REVERSAL_PATTERN
{
   REVERSAL_ENGULFING = 0,
   REVERSAL_PIN_BAR = 1,
   REVERSAL_OUTSIDE_BAR = 2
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

input group "Pattern Settings"
input ENUM_TIMEFRAMES AnalysisTimeframe = PERIOD_CURRENT;
input ENUM_REVERSAL_PATTERN Pattern = REVERSAL_ENGULFING;
input ENUM_DIRECTION_FILTER DirectionFilter = DIRECTION_BOTH;
input int MaxBarsToScan = 20000;
input double MinimumBodyPoints = 10.0;

input group "Rejection / Pin Bar Settings"
input double MinimumWickBodyRatio = 2.0;
input double MinimumCloseLocationPercent = 60.0;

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
input string CSVFileName = "MQLXpert_Reversal_Candle_Statistics.csv";

struct PatternEvent
{
   datetime time;
   int direction;
   int hour;
   int weekday;
   int session;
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

string PREFIX = "MQLXpert_RCSA_";
string dayNames[7] = {"Sun","Mon","Tue","Wed","Thu","Fri","Sat"};
string sessionNames[4] = {"Asia","London","New York","Other"};

PatternEvent events[];
Stats totalStats;
Stats bullishStats;
Stats bearishStats;
Stats hourly[24];
Stats weekday[7];
Stats sessionStats[4];
Stats heatmap[7][24];

MqlRates rates[];

int OnInit()
{
   IndicatorSetString(INDICATOR_SHORTNAME,"Reversal Candle Statistics Analyzer");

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

   int extra = MaxRequiredForwardBars() + 5;
   int copied = CopyRates(_Symbol,AnalysisTimeframe,0,requested+extra,rates);

   if(copied <= extra+2)
   {
      if(ShowDashboard)
         DrawDashboard("Not enough historical bars available.");
      return;
   }

   ArraySetAsSeries(rates,false);

   ScanPatterns(copied);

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

void ScanPatterns(const int copied)
{
   int maxForward = MaxRequiredForwardBars();
   int lastIndex = copied - maxForward - 1;

   if(lastIndex <= 1)
      return;

   for(int i=1; i<=lastIndex; i++)
   {
      int direction = DetectPattern(i);

      if(direction == 0)
         continue;

      if(DirectionFilter == DIRECTION_BULLISH_ONLY && direction < 0)
         continue;

      if(DirectionFilter == DIRECTION_BEARISH_ONLY && direction > 0)
         continue;

      PatternEvent e;
      BuildEvent(i,direction,e);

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
   }
}

int DetectPattern(const int i)
{
   if(i <= 0 || i >= ArraySize(rates))
      return(0);

   if(Pattern == REVERSAL_ENGULFING)
      return(DetectEngulfing(i));

   if(Pattern == REVERSAL_PIN_BAR)
      return(DetectPinBar(i));

   if(Pattern == REVERSAL_OUTSIDE_BAR)
      return(DetectOutsideBar(i));

   return(0);
}

bool BodyLargeEnough(const MqlRates &bar)
{
   double body = MathAbs(bar.close-bar.open) / _Point;
   return(body >= MinimumBodyPoints);
}

int DetectEngulfing(const int i)
{
   MqlRates current = rates[i];
   MqlRates previous = rates[i-1];

   if(!BodyLargeEnough(current))
      return(0);

   bool previousBearish = previous.close < previous.open;
   bool previousBullish = previous.close > previous.open;
   bool currentBullish = current.close > current.open;
   bool currentBearish = current.close < current.open;

   bool bullish = previousBearish
               && currentBullish
               && current.open <= previous.close
               && current.close >= previous.open;

   bool bearish = previousBullish
               && currentBearish
               && current.open >= previous.close
               && current.close <= previous.open;

   if(bullish)
      return(1);

   if(bearish)
      return(-1);

   return(0);
}

int DetectPinBar(const int i)
{
   MqlRates bar = rates[i];

   if(!BodyLargeEnough(bar))
      return(0);

   double body = MathAbs(bar.close-bar.open);
   double range = bar.high-bar.low;

   if(body <= 0.0 || range <= 0.0)
      return(0);

   double upperWick = bar.high-MathMax(bar.open,bar.close);
   double lowerWick = MathMin(bar.open,bar.close)-bar.low;

   double closeLocation = (bar.close-bar.low) / range * 100.0;

   bool bullish = lowerWick/body >= MinimumWickBodyRatio
               && lowerWick > upperWick
               && closeLocation >= MinimumCloseLocationPercent;

   bool bearish = upperWick/body >= MinimumWickBodyRatio
               && upperWick > lowerWick
               && closeLocation <= (100.0-MinimumCloseLocationPercent);

   if(bullish)
      return(1);

   if(bearish)
      return(-1);

   return(0);
}

int DetectOutsideBar(const int i)
{
   MqlRates current = rates[i];
   MqlRates previous = rates[i-1];

   if(!BodyLargeEnough(current))
      return(0);

   bool outside = current.high > previous.high && current.low < previous.low;

   if(!outside)
      return(0);

   if(current.close > current.open)
      return(1);

   if(current.close < current.open)
      return(-1);

   return(0);
}

void BuildEvent(const int i,const int direction,PatternEvent &e)
{
   e.time = rates[i].time;
   e.direction = direction;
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
      target = entry + TargetPoints*_Point;
      stop = entry - StopPoints*_Point;
   }
   else
   {
      target = entry - TargetPoints*_Point;
      stop = entry + StopPoints*_Point;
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

void AddEventToStats(Stats &s,const PatternEvent &e)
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
   int height = 610;

   if(width < 1285)
      width = 1285;

   CreateRectangle(PREFIX+"BG",x,y,width,height,C'6,14,25',C'0,180,220');

   CreateLabel(PREFIX+"TITLE","MQLXpert Reversal Candle Statistics Analyzer",
               x+18,y+12,13,clrWhite,true);

   string filter = _Symbol+" | "+TimeframeText()+" | "+PatternText()+" | "+DirectionText();
   CreateLabel(PREFIX+"FILTER",filter,x+18,y+37,9,C'145,195,215',false);

   if(message != "")
      CreateLabel(PREFIX+"MESSAGE",message,x+18,y+62,10,C'255,190,80',true);

   DrawSummary(x+18,y+70);
   DrawDirectionStats(x+18,y+265);
   DrawSessionStats(x+18,y+385);
   DrawHeatmap(x+heatmapOffsetX,y+70);

   CreateButton(PREFIX+"BTN_REFRESH","REFRESH",x+18,y+557,105,30,C'16,45,65',C'0,200,240');
   CreateButton(PREFIX+"BTN_EXPORT","EXPORT CSV",x+133,y+557,120,30,C'16,45,65',C'0,200,240');

   CreateLabel(PREFIX+"NOTE",
               "Times use broker history timestamps. Target/stop results use completed historical candles.",
               x+275,y+566,8,C'130,155,175',false);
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

void DrawSessionStats(const int x,const int y)
{
   CreateLabel(PREFIX+"SES_H","SESSION PERFORMANCE",x,y,10,C'0,220,255',true);

   for(int s=0; s<4; s++)
   {
      string text = sessionNames[s]+": "+IntegerToString(sessionStats[s].signals)+
                    " signals | Win "+DoubleToString(WinRate(sessionStats[s]),1)+"% | MFE "+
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
               x,y-27,10,C'0,220,255',true);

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

string PatternText()
{
   if(Pattern == REVERSAL_ENGULFING)
      return("Engulfing");

   if(Pattern == REVERSAL_PIN_BAR)
      return("Rejection / Pin Bar");

   return("Outside Bar");
}

string DirectionText()
{
   if(DirectionFilter == DIRECTION_BULLISH_ONLY)
      return("Bullish only");

   if(DirectionFilter == DIRECTION_BEARISH_ONLY)
      return("Bearish only");

   return("Bullish + Bearish");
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
      Print("Reversal Candle Statistics Analyzer: Unable to open CSV file. Error ",GetLastError());
      return(false);
   }

   FileWrite(handle,"MQLXpert Reversal Candle Statistics Analyzer");
   FileWrite(handle,"Generated",TimeToString(TimeCurrent(),TIME_DATE|TIME_SECONDS));
   FileWrite(handle,"Symbol",_Symbol);
   FileWrite(handle,"Timeframe",TimeframeText());
   FileWrite(handle,"Pattern",PatternText());
   FileWrite(handle,"Direction",DirectionText());
   FileWrite(handle,"Target Points",DoubleToString(TargetPoints,1));
   FileWrite(handle,"Stop Points",DoubleToString(StopPoints,1));
   FileWrite(handle,"Target/Stop Lookahead Bars",TargetStopLookaheadBars);
   FileWrite(handle,"");

   FileWrite(handle,
             "Time",
             "Direction",
             "Hour",
             "Weekday",
             "Session",
             "Entry",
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
                events[i].hour,
                dayNames[events[i].weekday],
                sessionNames[events[i].session],
                DoubleToString(events[i].entry,_Digits),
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

   FileClose(handle);

   string path = TerminalInfoString(TERMINAL_DATA_PATH)+"\\MQL5\\Files\\"+CSVFileName;
   Print("Reversal Candle Statistics Analyzer: CSV exported to ",path);

   return(true);
}

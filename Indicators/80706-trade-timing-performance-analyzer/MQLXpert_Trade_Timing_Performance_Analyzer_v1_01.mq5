#property copyright "MQLXpert"
#property link      "https://mqlxpert.com/"
#property version   "1.01"
#property description "Analyses completed MT5 trades by hour and weekday."
#property description "Displays a performance heatmap, summary statistics and best/worst trading periods."
#property indicator_chart_window
#property indicator_plots 0

enum ENUM_ANALYSIS_TIME
{
   ANALYSE_BY_ENTRY_TIME = 0,
   ANALYSE_BY_CLOSE_TIME = 1
};

enum ENUM_HISTORY_RANGE
{
   HISTORY_ALL = 0,
   HISTORY_LAST_N_DAYS = 1,
   HISTORY_CUSTOM = 2
};

enum ENUM_SYMBOL_FILTER
{
   FILTER_SYMBOL_ALL = 0,
   FILTER_SYMBOL_CURRENT = 1,
   FILTER_SYMBOL_CUSTOM = 2
};

input group "History Filters"
input ENUM_HISTORY_RANGE HistoryRange = HISTORY_LAST_N_DAYS;
input int LastNDays = 180;
input datetime CustomFrom = D'2026.01.01 00:00';
input datetime CustomTo = 0;
input ENUM_ANALYSIS_TIME AnalyseTime = ANALYSE_BY_ENTRY_TIME;

input group "Trade Filters"
input ENUM_SYMBOL_FILTER SymbolFilter = FILTER_SYMBOL_ALL;
input string CustomSymbol = "";
input long MagicNumber = -1;
input int MinimumTradesForRanking = 3;

input group "Dashboard"
input bool ShowDashboard = true;
input int DashboardX = 20;
input int DashboardY = 30;
input int CellWidth = 42;
input int CellHeight = 28;
input int RefreshSeconds = 10;

input group "CSV Export"
input string CSVFileName = "MQLXpert_Trade_Timing_Performance.csv";

struct PositionTrade
{
   ulong position_id;
   datetime open_time;
   datetime close_time;
   string symbol;
   long magic;
   double net_profit;
   bool has_entry;
   bool has_exit;
};

struct Stats
{
   int trades;
   int wins;
   int losses;
   int breakeven;
   double net_profit;
   double gross_profit;
   double gross_loss;
};

string PREFIX = "MQLXpert_TTPA_";
PositionTrade positions[];
Stats hourly[24];
Stats weekday[7];
Stats heatmap[7][24];

int totalTrades = 0;
int totalWins = 0;
int totalLosses = 0;
int totalBreakeven = 0;
double totalNet = 0.0;
double totalGrossProfit = 0.0;
double totalGrossLoss = 0.0;
datetime analysisFrom = 0;
datetime analysisTo = 0;

string dayNames[7] = {"Sun","Mon","Tue","Wed","Thu","Fri","Sat"};

int OnInit()
{
   IndicatorSetString(INDICATOR_SHORTNAME,"Trade Timing Performance Analyzer");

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

   if(sparam == PREFIX + "BTN_REFRESH")
   {
      RefreshAnalysis();
      ObjectSetInteger(0,sparam,OBJPROP_STATE,false);
      ChartRedraw();
   }
   else if(sparam == PREFIX + "BTN_EXPORT")
   {
      ExportCSV();
      ObjectSetInteger(0,sparam,OBJPROP_STATE,false);
      ChartRedraw();
   }
}

void RefreshAnalysis()
{
   ResetStats();

   bool historyFound = BuildCompletedTrades();

   CalculateStats();

   if(ShowDashboard)
   {
      if(!historyFound || totalTrades <= 0)
         DrawDashboard("No completed trades found for the selected filters.");
      else
         DrawDashboard("");
   }
   else
   {
      DeleteObjects();
   }

   ChartRedraw();
}

void ResetStats()
{
   ArrayResize(positions,0);

   totalTrades = 0;
   totalWins = 0;
   totalLosses = 0;
   totalBreakeven = 0;
   totalNet = 0.0;
   totalGrossProfit = 0.0;
   totalGrossLoss = 0.0;

   for(int h=0; h<24; h++)
      ClearStats(hourly[h]);

   for(int d=0; d<7; d++)
   {
      ClearStats(weekday[d]);

      for(int h=0; h<24; h++)
         ClearStats(heatmap[d][h]);
   }
}

void ClearStats(Stats &s)
{
   s.trades = 0;
   s.wins = 0;
   s.losses = 0;
   s.breakeven = 0;
   s.net_profit = 0.0;
   s.gross_profit = 0.0;
   s.gross_loss = 0.0;
}

void GetAnalysisRange(datetime &fromTime,datetime &toTime)
{
   toTime = TimeCurrent();

   if(HistoryRange == HISTORY_ALL)
   {
      fromTime = 0;
      return;
   }

   if(HistoryRange == HISTORY_LAST_N_DAYS)
   {
      int days = LastNDays;

      if(days < 1)
         days = 1;

      fromTime = toTime - (datetime)(days * 86400);
      return;
   }

   fromTime = CustomFrom;

   if(CustomTo > 0)
      toTime = CustomTo;

   if(fromTime > toTime)
   {
      datetime tmp = fromTime;
      fromTime = toTime;
      toTime = tmp;
   }
}

bool BuildCompletedTrades()
{
   GetAnalysisRange(analysisFrom,analysisTo);

   datetime fetchFrom = 0;

   if(HistoryRange != HISTORY_ALL)
   {
      fetchFrom = analysisFrom - (datetime)(366 * 86400);

      if(fetchFrom < 0)
         fetchFrom = 0;
   }

   if(!HistorySelect(fetchFrom,analysisTo))
   {
      Print("Trade Timing Performance Analyzer: HistorySelect failed. Error ",GetLastError());
      return(false);
   }

   int total = HistoryDealsTotal();

   for(int i=0; i<total; i++)
   {
      ulong ticket = HistoryDealGetTicket(i);

      if(ticket == 0)
         continue;

      long dealType = HistoryDealGetInteger(ticket,DEAL_TYPE);

      if(dealType != DEAL_TYPE_BUY && dealType != DEAL_TYPE_SELL)
         continue;

      ulong positionID = (ulong)HistoryDealGetInteger(ticket,DEAL_POSITION_ID);

      if(positionID == 0)
         continue;

      long entryType = HistoryDealGetInteger(ticket,DEAL_ENTRY);
      datetime dealTime = (datetime)HistoryDealGetInteger(ticket,DEAL_TIME);
      string symbol = HistoryDealGetString(ticket,DEAL_SYMBOL);
      long magic = HistoryDealGetInteger(ticket,DEAL_MAGIC);

      double net = HistoryDealGetDouble(ticket,DEAL_PROFIT)
                 + HistoryDealGetDouble(ticket,DEAL_COMMISSION)
                 + HistoryDealGetDouble(ticket,DEAL_SWAP)
                 + HistoryDealGetDouble(ticket,DEAL_FEE);

      int index = FindPosition(positionID);

      if(index < 0)
      {
         index = ArraySize(positions);
         ArrayResize(positions,index + 1);

         positions[index].position_id = positionID;
         positions[index].open_time = 0;
         positions[index].close_time = 0;
         positions[index].symbol = symbol;
         positions[index].magic = magic;
         positions[index].net_profit = 0.0;
         positions[index].has_entry = false;
         positions[index].has_exit = false;
      }

      positions[index].net_profit += net;

      if(entryType == DEAL_ENTRY_IN || entryType == DEAL_ENTRY_INOUT)
      {
         if(!positions[index].has_entry || dealTime < positions[index].open_time)
            positions[index].open_time = dealTime;

         positions[index].has_entry = true;

         if(magic != 0 || positions[index].magic == 0)
            positions[index].magic = magic;
      }

      if(entryType == DEAL_ENTRY_OUT || entryType == DEAL_ENTRY_OUT_BY || entryType == DEAL_ENTRY_INOUT)
      {
         if(!positions[index].has_exit || dealTime > positions[index].close_time)
            positions[index].close_time = dealTime;

         positions[index].has_exit = true;
      }
   }

   return(ArraySize(positions) > 0);
}

int FindPosition(const ulong positionID)
{
   int total = ArraySize(positions);

   for(int i=0; i<total; i++)
   {
      if(positions[i].position_id == positionID)
         return(i);
   }

   return(-1);
}

bool PositionPassesFilters(const PositionTrade &p)
{
   if(!p.has_entry || !p.has_exit)
      return(false);

   if(SymbolFilter == FILTER_SYMBOL_CURRENT && p.symbol != _Symbol)
      return(false);

   if(SymbolFilter == FILTER_SYMBOL_CUSTOM && CustomSymbol != "" && p.symbol != CustomSymbol)
      return(false);

   if(MagicNumber >= 0 && p.magic != MagicNumber)
      return(false);

   datetime bucketTime = p.open_time;

   if(AnalyseTime == ANALYSE_BY_CLOSE_TIME)
      bucketTime = p.close_time;

   if(bucketTime < analysisFrom || bucketTime > analysisTo)
      return(false);

   return(true);
}

void CalculateStats()
{
   int total = ArraySize(positions);

   for(int i=0; i<total; i++)
   {
      if(!PositionPassesFilters(positions[i]))
         continue;

      datetime bucketTime = positions[i].open_time;

      if(AnalyseTime == ANALYSE_BY_CLOSE_TIME)
         bucketTime = positions[i].close_time;

      MqlDateTime dt;

      if(!TimeToStruct(bucketTime,dt))
         continue;

      int hour = dt.hour;
      int day = dt.day_of_week;
      double result = positions[i].net_profit;

      AddResult(hourly[hour],result);
      AddResult(weekday[day],result);
      AddResult(heatmap[day][hour],result);

      totalTrades++;

      if(result > 0.0000001)
      {
         totalWins++;
         totalGrossProfit += result;
      }
      else if(result < -0.0000001)
      {
         totalLosses++;
         totalGrossLoss += MathAbs(result);
      }
      else
      {
         totalBreakeven++;
      }

      totalNet += result;
   }
}

void AddResult(Stats &s,const double result)
{
   s.trades++;
   s.net_profit += result;

   if(result > 0.0000001)
   {
      s.wins++;
      s.gross_profit += result;
   }
   else if(result < -0.0000001)
   {
      s.losses++;
      s.gross_loss += MathAbs(result);
   }
   else
   {
      s.breakeven++;
   }
}

double WinRate(const Stats &s)
{
   if(s.trades <= 0)
      return(0.0);

   return((double)s.wins / (double)s.trades * 100.0);
}

double ProfitFactor(const Stats &s)
{
   if(s.gross_loss <= 0.0)
   {
      if(s.gross_profit > 0.0)
         return(999.0);

      return(0.0);
   }

   return(s.gross_profit / s.gross_loss);
}

double AverageTrade(const Stats &s)
{
   if(s.trades <= 0)
      return(0.0);

   return(s.net_profit / (double)s.trades);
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
   int panelWidth = 1450;
   int panelHeight = 485;

   CreateRectangle(PREFIX+"BG",x,y,panelWidth,panelHeight,C'7,14,25',C'0,180,220');

   CreateLabel(PREFIX+"TITLE","MQLXpert Trade Timing Performance Analyzer",
               x+18,y+12,13,clrWhite,true);

   CreateLabel(PREFIX+"FILTER",GetFilterText(),x+18,y+36,9,C'145,195,215',false);

   if(message != "")
      CreateLabel(PREFIX+"MESSAGE",message,x+18,y+60,10,C'255,190,80',true);

   DrawSummary(x+18,y+86);
   DrawRanking(x+18,y+230);
   DrawHeatmap(x+370,y+86);

   CreateButton(PREFIX+"BTN_REFRESH","REFRESH",x+18,y+435,105,30,C'16,45,65',C'0,200,240');
   CreateButton(PREFIX+"BTN_EXPORT","EXPORT CSV",x+133,y+435,120,30,C'16,45,65',C'0,200,240');

   CreateLabel(PREFIX+"TIME_NOTE","Times are based on MT5 broker history timestamps.",
               x+270,y+443,9,C'130,155,175',false);
}

string GetFilterText()
{
   string rangeText = "All history";

   if(HistoryRange == HISTORY_LAST_N_DAYS)
      rangeText = IntegerToString(LastNDays) + " days";
   else if(HistoryRange == HISTORY_CUSTOM)
      rangeText = TimeToString(analysisFrom,TIME_DATE) + " to " + TimeToString(analysisTo,TIME_DATE);

   string symbolText = "All symbols";

   if(SymbolFilter == FILTER_SYMBOL_CURRENT)
      symbolText = _Symbol;
   else if(SymbolFilter == FILTER_SYMBOL_CUSTOM)
      symbolText = CustomSymbol;

   string magicText = "All magic numbers";

   if(MagicNumber >= 0)
      magicText = "Magic " + StringFormat("%I64d",MagicNumber);

   string timeText = "Entry time";

   if(AnalyseTime == ANALYSE_BY_CLOSE_TIME)
      timeText = "Close time";

   return(rangeText + "  |  " + symbolText + "  |  " + magicText + "  |  " + timeText);
}

void DrawSummary(const int x,const int y)
{
   string currency = AccountInfoString(ACCOUNT_CURRENCY);
   double winRate = 0.0;

   if(totalTrades > 0)
      winRate = (double)totalWins / (double)totalTrades * 100.0;

   double pf = 0.0;

   if(totalGrossLoss > 0.0)
      pf = totalGrossProfit / totalGrossLoss;
   else if(totalGrossProfit > 0.0)
      pf = 999.0;

   double avg = 0.0;

   if(totalTrades > 0)
      avg = totalNet / (double)totalTrades;

   CreateLabel(PREFIX+"SUM_H","SUMMARY",x,y,10,C'0,220,255',true);
   CreateLabel(PREFIX+"SUM_1","Completed trades: " + IntegerToString(totalTrades),x,y+24,10,clrWhite,false);
   CreateLabel(PREFIX+"SUM_2","Win rate: " + DoubleToString(winRate,2) + "%",x,y+46,10,clrWhite,false);
   CreateLabel(PREFIX+"SUM_3","Net P/L: " + DoubleToString(totalNet,2) + " " + currency,x,y+68,10,ResultColor(totalNet),false);
   CreateLabel(PREFIX+"SUM_4","Profit factor: " + FormatPF(pf),x,y+90,10,clrWhite,false);
   CreateLabel(PREFIX+"SUM_5","Average trade: " + DoubleToString(avg,2) + " " + currency,x,y+112,10,ResultColor(avg),false);
}

void DrawRanking(const int x,const int y)
{
   int bestHour = FindBestHour();
   int worstHour = FindWorstHour();
   int bestDay = FindBestDay();
   int worstDay = FindWorstDay();

   CreateLabel(PREFIX+"RANK_H","BEST / WORST PERIODS",x,y,10,C'0,220,255',true);

   string bestHourText = "Best hour: n/a";
   string worstHourText = "Worst hour: n/a";
   string bestDayText = "Best day: n/a";
   string worstDayText = "Worst day: n/a";

   if(bestHour >= 0)
      bestHourText = "Best hour: " + HourText(bestHour) + "  (" + DoubleToString(hourly[bestHour].net_profit,2) + ")";

   if(worstHour >= 0)
      worstHourText = "Worst hour: " + HourText(worstHour) + "  (" + DoubleToString(hourly[worstHour].net_profit,2) + ")";

   if(bestDay >= 0)
      bestDayText = "Best day: " + dayNames[bestDay] + "  (" + DoubleToString(weekday[bestDay].net_profit,2) + ")";

   if(worstDay >= 0)
      worstDayText = "Worst day: " + dayNames[worstDay] + "  (" + DoubleToString(weekday[worstDay].net_profit,2) + ")";

   CreateLabel(PREFIX+"RANK_1",bestHourText,x,y+25,10,C'95,225,155',false);
   CreateLabel(PREFIX+"RANK_2",worstHourText,x,y+47,10,C'255,115,115',false);
   CreateLabel(PREFIX+"RANK_3",bestDayText,x,y+69,10,C'95,225,155',false);
   CreateLabel(PREFIX+"RANK_4",worstDayText,x,y+91,10,C'255,115,115',false);

   CreateLabel(PREFIX+"RANK_NOTE",
               "Ranking requires at least " + IntegerToString(MinimumTradesForRanking) + " trades in the period.",
               x,y+119,8,C'130,155,175',false);
}

int FindBestHour()
{
   int index = -1;
   double value = -1.0e308;

   for(int h=0; h<24; h++)
   {
      if(hourly[h].trades < MinimumTradesForRanking)
         continue;

      if(hourly[h].net_profit > value)
      {
         value = hourly[h].net_profit;
         index = h;
      }
   }

   return(index);
}

int FindWorstHour()
{
   int index = -1;
   double value = 1.0e308;

   for(int h=0; h<24; h++)
   {
      if(hourly[h].trades < MinimumTradesForRanking)
         continue;

      if(hourly[h].net_profit < value)
      {
         value = hourly[h].net_profit;
         index = h;
      }
   }

   return(index);
}

int FindBestDay()
{
   int index = -1;
   double value = -1.0e308;

   for(int d=0; d<7; d++)
   {
      if(weekday[d].trades < MinimumTradesForRanking)
         continue;

      if(weekday[d].net_profit > value)
      {
         value = weekday[d].net_profit;
         index = d;
      }
   }

   return(index);
}

int FindWorstDay()
{
   int index = -1;
   double value = 1.0e308;

   for(int d=0; d<7; d++)
   {
      if(weekday[d].trades < MinimumTradesForRanking)
         continue;

      if(weekday[d].net_profit < value)
      {
         value = weekday[d].net_profit;
         index = d;
      }
   }

   return(index);
}

void DrawHeatmap(const int x,const int y)
{
   int cellW = CellWidth;
   int cellH = CellHeight;

   if(cellW < 30)
      cellW = 30;

   if(cellH < 22)
      cellH = 22;

   CreateLabel(PREFIX+"HM_TITLE","HOURLY / WEEKDAY HEATMAP  |  Cell = Net P/L",
               x,y-27,10,C'0,220,255',true);

   for(int h=0; h<24; h++)
   {
      CreateLabel(PREFIX+"HH_"+IntegerToString(h),
                  IntegerToString(h),
                  x + h*cellW + 11,
                  y,
                  8,
                  C'180,195,205',
                  false);
   }

   for(int d=0; d<7; d++)
   {
      int rowY = y + 25 + d*cellH;

      CreateLabel(PREFIX+"DAY_"+IntegerToString(d),
                  dayNames[d],
                  x-36,
                  rowY+5,
                  8,
                  C'205,215,225',
                  true);

      for(int h=0; h<24; h++)
      {
         int cellX = x + h*cellW;
         string name = PREFIX+"CELL_"+IntegerToString(d)+"_"+IntegerToString(h);

         color fill = HeatColor(heatmap[d][h]);
         CreateRectangle(name,cellX,rowY,cellW-2,cellH-2,fill,C'24,34,46');

         string text = "-";

         if(heatmap[d][h].trades > 0)
            text = CompactNumber(heatmap[d][h].net_profit);

         CreateLabel(name+"_TXT",text,cellX+3,rowY+5,7,clrWhite,false);
      }
   }

   int baseY = y + 25 + 7*cellH + 12;

   CreateLabel(PREFIX+"HM_LEGEND_1","Green = positive net result",x,baseY,8,C'95,225,155',false);
   CreateLabel(PREFIX+"HM_LEGEND_2","Red = negative net result",x+190,baseY,8,C'255,115,115',false);
   CreateLabel(PREFIX+"HM_LEGEND_3","Grey = no completed trades",x+380,baseY,8,C'150,160,170',false);
}

color HeatColor(const Stats &s)
{
   if(s.trades <= 0)
      return(C'35,43,52');

   double scale = MathAbs(s.net_profit);
   double reference = MathAbs(totalNet) / 20.0;

   if(reference < 1.0)
      reference = 1.0;

   double intensity = scale / reference;

   if(intensity > 1.0)
      intensity = 1.0;

   int extra = (int)(75.0 * intensity);

   if(s.net_profit > 0.0)
      return((color)RGBColor(20,75+extra,65+extra/2));

   if(s.net_profit < 0.0)
      return((color)RGBColor(95+extra,35,45));

   return(C'55,55,55');
}

uint RGBColor(const int r,const int g,const int b)
{
   return((uint)(r | (g << 8) | (b << 16)));
}

string CompactNumber(const double value)
{
   double absValue = MathAbs(value);

   if(absValue >= 1000000.0)
      return(DoubleToString(value/1000000.0,1)+"M");

   if(absValue >= 1000.0)
      return(DoubleToString(value/1000.0,1)+"K");

   if(absValue >= 100.0)
      return(DoubleToString(value,0));

   return(DoubleToString(value,1));
}

string HourText(const int hour)
{
   string h1 = IntegerToString(hour);
   string h2 = IntegerToString((hour+1)%24);

   if(hour < 10)
      h1 = "0" + h1;

   if(((hour+1)%24) < 10)
      h2 = "0" + h2;

   return(h1 + ":00-" + h2 + ":00");
}

string FormatPF(const double value)
{
   if(value >= 999.0)
      return("INF");

   return(DoubleToString(value,2));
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
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,true);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
}

bool ExportCSV()
{
   int handle = FileOpen(CSVFileName,FILE_WRITE|FILE_CSV|FILE_ANSI,',');

   if(handle == INVALID_HANDLE)
   {
      Print("Trade Timing Performance Analyzer: Unable to open CSV file. Error ",GetLastError());
      return(false);
   }

   string currency = AccountInfoString(ACCOUNT_CURRENCY);

   FileWrite(handle,"MQLXpert Trade Timing Performance Analyzer");
   FileWrite(handle,"Generated",TimeToString(TimeCurrent(),TIME_DATE|TIME_SECONDS));
   FileWrite(handle,"Currency",currency);
   FileWrite(handle,"Analysis",AnalyseTime == ANALYSE_BY_ENTRY_TIME ? "Entry Time" : "Close Time");
   FileWrite(handle,"Total Trades",totalTrades);
   FileWrite(handle,"Net P/L",DoubleToString(totalNet,2));
   FileWrite(handle,"");

   FileWrite(handle,"HOURLY PERFORMANCE");
   FileWrite(handle,"Hour","Trades","Wins","Losses","Win Rate %","Net P/L","Profit Factor","Average Trade");

   for(int h=0; h<24; h++)
   {
      FileWrite(handle,
                HourText(h),
                hourly[h].trades,
                hourly[h].wins,
                hourly[h].losses,
                DoubleToString(WinRate(hourly[h]),2),
                DoubleToString(hourly[h].net_profit,2),
                FormatPF(ProfitFactor(hourly[h])),
                DoubleToString(AverageTrade(hourly[h]),2));
   }

   FileWrite(handle,"");
   FileWrite(handle,"WEEKDAY PERFORMANCE");
   FileWrite(handle,"Day","Trades","Wins","Losses","Win Rate %","Net P/L","Profit Factor","Average Trade");

   for(int d=0; d<7; d++)
   {
      FileWrite(handle,
                dayNames[d],
                weekday[d].trades,
                weekday[d].wins,
                weekday[d].losses,
                DoubleToString(WinRate(weekday[d]),2),
                DoubleToString(weekday[d].net_profit,2),
                FormatPF(ProfitFactor(weekday[d])),
                DoubleToString(AverageTrade(weekday[d]),2));
   }

   FileWrite(handle,"");
   FileWrite(handle,"HEATMAP NET P/L");

   string header = "Day";

   for(int h=0; h<24; h++)
      header += "," + IntegerToString(h);

   FileWriteString(handle,header+"\r\n");

   for(int d=0; d<7; d++)
   {
      string row = dayNames[d];

      for(int h=0; h<24; h++)
         row += "," + DoubleToString(heatmap[d][h].net_profit,2);

      FileWriteString(handle,row+"\r\n");
   }

   FileClose(handle);

   string path = TerminalInfoString(TERMINAL_DATA_PATH) + "\\MQL5\\Files\\" + CSVFileName;

   Print("Trade Timing Performance Analyzer: CSV exported to ",path);

   return(true);
}

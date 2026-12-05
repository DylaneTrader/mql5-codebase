//+------------------------------------------------------------------+
//| HistoryGaps.mq5                                                   |
//| Finds missing bars in the chart's history before you trust a     |
//| backtest. A bar is expected when the symbol's trading sessions    |
//| say the market was open; weekends and the daily break are not    |
//| counted as gaps.                                                  |
//+------------------------------------------------------------------+
#property copyright   "Bayram Erhan Partal"
#property link        "https://www.mql5.com/en/users/eropar"
#property version     "1.00"
#property description "Checks the chart's history against the symbol's trading sessions."
#property description "Separates real holes inside a session from short sessions (holidays,"
#property description "early closes) and whole days without bars, marks them on the chart,"
#property description "and tells you when the history stops short of now."
#property indicator_chart_window
#property indicator_plots 0

input int    InpDays       = 365;               // Days to check
input bool   InpMark       = true;              // Mark gaps on the chart
input bool   InpMarkShort  = false;             // Also mark short sessions and empty days
input bool   InpCsv        = false;             // Write a CSV report to MQL5\Files
input color  InpHoleColor  = clrTomato;         // Hole colour
input color  InpShortColor = clrSilver;         // Short session / empty day colour
input color  InpText       = clrWhiteSmoke;     // Panel text colour
input color  InpBack       = C'30,30,36';       // Panel background
input int    InpFontSize   = 9;                 // Panel font size

enum GAP_KIND
  {
   GAP_HOLE  = 0,   // bars missing with the session open on both sides
   GAP_SHORT = 1,   // session opened late or closed early: holiday hours
   GAP_DAY   = 2    // a trading day with no bars at all
  };

struct Gap
  {
   datetime          from;
   datetime          to;
   int               bars;
   GAP_KIND          kind;
  };

const string PFX  = "HGP_";
const int    ROWS = 8;
const string KIND_NAME[3] = {"hole", "short session", "no bars all day"};

Gap      gaps[];
datetime last_scan_day = 0;
int      sess_from[7][8], sess_to[7][8], sess_n[7];

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpDays < 1)
      return INIT_PARAMETERS_INCORRECT;
   if(PeriodSeconds() > 86400)
     {
      Print("HistoryGaps: use a timeframe of D1 or lower");
      return INIT_PARAMETERS_INCORRECT;
     }
   LoadSessions();
   CreatePanel();
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, PFX);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[],
                const double &open[], const double &high[], const double &low[], const double &close[],
                const long &tick_volume[], const long &volume[], const int &spread[])
  {
   ArraySetAsSeries(time, false);
   datetime today = time[rates_total - 1] - time[rates_total - 1] % 86400;
   if(prev_calculated == 0 || today != last_scan_day)
     {
      last_scan_day = today;
      Scan(time, rates_total);
     }
   ShowStale(time[rates_total - 1]);
   return rates_total;
  }

//+------------------------------------------------------------------+
//| Trading sessions per weekday, from the symbol specification.      |
//+------------------------------------------------------------------+
void LoadSessions()
  {
   for(int d = 0; d < 7; d++)
     {
      sess_n[d] = 0;
      datetime from, to;
      for(uint i = 0; i < 8 && SymbolInfoSessionTrade(_Symbol, (ENUM_DAY_OF_WEEK)d, i, from, to); i++)
        {
         int f = (int)(from % 86400);
         int e = to >= 86400 ? 86400 : (int)to;
         if(e <= f)
            e += 86400;
         sess_from[d][sess_n[d]] = f;
         sess_to[d][sess_n[d]]   = e;
         sess_n[d]++;
        }
     }
  }

//+------------------------------------------------------------------+
//| True when the bar [t, t + len) overlaps a trading session.        |
//+------------------------------------------------------------------+
bool Expected(const datetime t, const int len)
  {
   int dow = (int)((t / 86400 + 4) % 7);
   int tod = (int)(t % 86400);
   for(int i = 0; i < sess_n[dow]; i++)
      if(tod < sess_to[dow][i] && tod + len > sess_from[dow][i])
         return true;
   return false;
  }

//+------------------------------------------------------------------+
void Push(Gap &list[], const datetime from, const datetime to, const int bars, const GAP_KIND kind)
  {
   int n = ArraySize(list);
   ArrayResize(list, n + 1);
   list[n].from = from;
   list[n].to   = to;
   list[n].bars = bars;
   list[n].kind = kind;
  }

//+------------------------------------------------------------------+
//| A run of missing bars that touches a session edge is a short     |
//| session (late open / early close), otherwise it is a hole. On a   |
//| day with a short session, thin-trading holes count as short too.  |
//+------------------------------------------------------------------+
GAP_KIND RunKind(const datetime first, const datetime last, const int step)
  {
   return (!Expected(first - step, step) || !Expected(last + step, step)) ? GAP_SHORT : GAP_HOLE;
  }

//+------------------------------------------------------------------+
void Scan(const datetime &time[], const int total)
  {
   ArrayResize(gaps, 0);
   ObjectsDeleteAll(0, PFX + "L");
   int      step  = PeriodSeconds();
   datetime start = time[total - 1] - (datetime)InpDays * 86400;
   int      k     = 0;
   while(k < total && time[k] < start)
      k++;
   if(k >= total - 1)
      return;
   datetime first = time[k];

   Gap      day_runs[];
   datetime day = time[k] - time[k] % 86400;
   int      day_exp = 0, day_have = 0;
   datetime run_first = 0, run_last = 0;
   int      run_bars = 0;
   long     expected = 0;

   for(datetime t = time[k]; t <= time[total - 1] + step; t += step)
     {
      datetime d = t - t % 86400;
      bool end = t > time[total - 1];
      if(d != day || end)
        {
         if(run_bars > 0)
            Push(day_runs, run_first, run_last + step, run_bars, RunKind(run_first, run_last, step));
         run_bars = 0;
         if(day_exp > 0 && day_have == 0)
            Push(gaps, day, day + 86400, day_exp, GAP_DAY);
         else
           {
            bool holiday = false;
            for(int j = 0; j < ArraySize(day_runs); j++)
               holiday = holiday || day_runs[j].kind == GAP_SHORT;
            for(int j = 0; j < ArraySize(day_runs); j++)
               Push(gaps, day_runs[j].from, day_runs[j].to, day_runs[j].bars, holiday ? GAP_SHORT : day_runs[j].kind);
           }
         ArrayResize(day_runs, 0);
         day = d;
         day_exp = 0;
         day_have = 0;
         if(end)
            break;
        }
      while(k < total && time[k] < t)
         k++;
      bool have = k < total && time[k] == t;
      if(!Expected(t, step))
         continue;
      expected++;
      day_exp++;
      if(have)
        {
         day_have++;
         if(run_bars > 0)
            Push(day_runs, run_first, t, run_bars, RunKind(run_first, run_last, step));
         run_bars = 0;
         continue;
        }
      if(run_bars == 0)
         run_first = t;
      run_last = t;
      run_bars++;
     }

   long bars[3] = {0, 0, 0};
   int  count[3] = {0, 0, 0}, biggest = 0;
   datetime big_at = 0;
   for(int i = 0; i < ArraySize(gaps); i++)
     {
      int kd = (int)gaps[i].kind;
      bars[kd] += gaps[i].bars;
      count[kd]++;
      if(gaps[i].kind == GAP_HOLE && gaps[i].bars > biggest)
        {
         biggest = gaps[i].bars;
         big_at  = gaps[i].from;
        }
      if(InpMark && (gaps[i].kind == GAP_HOLE || InpMarkShort))
         Mark(gaps[i], i);
     }
   if(InpCsv)
      WriteCsv();

   long traded = expected - bars[GAP_SHORT] - bars[GAP_DAY];
   double cov = traded > 0 ? 100.0 * (traded - bars[GAP_HOLE]) / traded : 100.0;
   Row(0, StringFormat("%s %s since %s", _Symbol, StringSubstr(EnumToString((ENUM_TIMEFRAMES)_Period), 7), TimeToString(first, TIME_DATE)), clrGold);
   Row(1, StringFormat("Coverage %.2f%% of %I64d session bars", cov, traded));
   Row(2, StringFormat("Holes %d, %I64d bars missing", count[GAP_HOLE], bars[GAP_HOLE]), count[GAP_HOLE] > 0 ? InpHoleColor : InpText);
   Row(3, count[GAP_HOLE] > 0 ? StringFormat("Largest %d bars at %s", biggest, TimeToString(big_at, TIME_DATE | TIME_MINUTES)) : "Largest -");
   Row(4, StringFormat("Short sessions %d (holiday hours?)", count[GAP_SHORT]), count[GAP_SHORT] > 0 ? InpShortColor : InpText);
   Row(5, StringFormat("Days with no bars %d", count[GAP_DAY]), count[GAP_DAY] > 0 ? InpShortColor : InpText);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Expected bars between the last bar and the server clock.         |
//+------------------------------------------------------------------+
void ShowStale(const datetime last)
  {
   int step = PeriodSeconds();
   datetime now = TimeTradeServer();
   int behind = 0;
   for(datetime t = last + step; t + step <= now && behind < 100000; t += step)
      if(Expected(t, step))
         behind++;
   if(behind > 0)
      Row(6, StringFormat("History stops %d bars short of now", behind), InpHoleColor);
   else
      Row(6, "History is up to date");
   Row(7, StringFormat("Last bar %s", TimeToString(last, TIME_DATE | TIME_MINUTES)));
  }

//+------------------------------------------------------------------+
void Mark(const Gap &g, const int i)
  {
   string n = PFX + "L" + IntegerToString(i);
   ObjectCreate(0, n, OBJ_VLINE, 0, g.to, 0);
   ObjectSetInteger(0, n, OBJPROP_COLOR, g.kind == GAP_HOLE ? InpHoleColor : InpShortColor);
   ObjectSetInteger(0, n, OBJPROP_STYLE, g.kind == GAP_HOLE ? STYLE_SOLID : STYLE_DOT);
   ObjectSetInteger(0, n, OBJPROP_BACK, true);
   ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
   ObjectSetString(0, n, OBJPROP_TOOLTIP, StringFormat("%s %s - %s, %d bars", KIND_NAME[g.kind],
                   TimeToString(g.from, TIME_DATE | TIME_MINUTES), TimeToString(g.to, TIME_DATE | TIME_MINUTES), g.bars));
  }

//+------------------------------------------------------------------+
void WriteCsv()
  {
   string name = StringFormat("HistoryGaps_%s_%s.csv", _Symbol, StringSubstr(EnumToString((ENUM_TIMEFRAMES)_Period), 7));
   int h = FileOpen(name, FILE_WRITE | FILE_CSV | FILE_ANSI, ',');
   if(h == INVALID_HANDLE)
     {
      PrintFormat("HistoryGaps: cannot write %s, error %d", name, GetLastError());
      return;
     }
   FileWrite(h, "kind", "from", "to", "bars");
   for(int i = 0; i < ArraySize(gaps); i++)
      FileWrite(h, KIND_NAME[gaps[i].kind], TimeToString(gaps[i].from, TIME_DATE | TIME_MINUTES),
                TimeToString(gaps[i].to, TIME_DATE | TIME_MINUTES), gaps[i].bars);
   FileClose(h);
   PrintFormat("HistoryGaps: %d gaps written to MQL5\\Files\\%s", ArraySize(gaps), name);
  }

//+------------------------------------------------------------------+
void CreatePanel()
  {
   int h = InpFontSize + 8;
   string bg = PFX + "BG";
   ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   ObjectSetInteger(0, bg, OBJPROP_XDISTANCE, 10);
   ObjectSetInteger(0, bg, OBJPROP_YDISTANCE, 20);
   ObjectSetInteger(0, bg, OBJPROP_XSIZE, 35 * InpFontSize);
   ObjectSetInteger(0, bg, OBJPROP_YSIZE, ROWS * h + 10);
   ObjectSetInteger(0, bg, OBJPROP_BGCOLOR, InpBack);
   ObjectSetInteger(0, bg, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, bg, OBJPROP_COLOR, InpHoleColor);
   ObjectSetInteger(0, bg, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, bg, OBJPROP_HIDDEN, true);
   for(int i = 0; i < ROWS; i++)
     {
      string n = PFX + "T" + IntegerToString(i);
      ObjectCreate(0, n, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, n, OBJPROP_XDISTANCE, 18);
      ObjectSetInteger(0, n, OBJPROP_YDISTANCE, 25 + i * h);
      ObjectSetInteger(0, n, OBJPROP_FONTSIZE, InpFontSize);
      ObjectSetInteger(0, n, OBJPROP_COLOR, InpText);
      ObjectSetString(0, n, OBJPROP_FONT, "Consolas");
      ObjectSetString(0, n, OBJPROP_TEXT, i == 0 ? "Checking history..." : " ");
      ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
     }
  }

//+------------------------------------------------------------------+
void Row(const int i, const string text, const color clr = clrNONE)
  {
   string n = PFX + "T" + IntegerToString(i);
   ObjectSetString(0, n, OBJPROP_TEXT, text == "" ? " " : text);
   ObjectSetInteger(0, n, OBJPROP_COLOR, clr == clrNONE ? InpText : clr);
  }
//+------------------------------------------------------------------+

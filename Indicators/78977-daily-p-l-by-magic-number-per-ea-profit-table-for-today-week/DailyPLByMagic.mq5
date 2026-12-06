//+------------------------------------------------------------------+
//|                                              DailyPLByMagic.mq5  |
//|  On-chart table with the profit / loss of every Expert Advisor   |
//|  (magic number) for today, this week and this month, closed +    |
//|  floating, with number of trades and the daily drawdown, plus    |
//|  account totals. Manual trades (magic 0) get their own row.      |
//|  Read-only: it never opens, modifies or closes anything.         |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Connect Funded - Jefry Rodriguez"
#property version   "1.00"
#property description "Daily P/L by strategy: one row per magic number (and manual trades) with today / week / month result, floating P/L, closed trades today and intraday drawdown."
#property description "Read-only panel built from the account history and open positions. Optional names for magic numbers. Totals row for the whole account."
#property indicator_chart_window
#property indicator_plots 0

// --- Content
input string InpNames        = "";             // Names: "1001=Breakout;1002=Grid" (optional)
input bool   InpShowManual   = true;           // Show manual trades (magic 0)
input bool   InpIncludeFloat = true;           // Add floating P/L to Today / Week / Month
input int    InpMaxRows      = 12;             // Max strategy rows
input int    InpRefreshSec   = 2;              // Refresh every N seconds
// --- Look
input ENUM_BASE_CORNER InpCorner = CORNER_LEFT_UPPER; // Panel corner
input int    InpX            = 10;             // X offset (pixels)
input int    InpY            = 30;             // Y offset (pixels)
input int    InpFontSize     = 9;              // Font size
input bool   InpDark         = false;          // Dark theme (off = light panel)

const string PFX = "DPM_";

struct Row
  {
   ulong  magic;
   double closedToday, closedWeek, closedMonth;
   double floating;
   int    tradesToday;
   double ddClosed;      // intraday drawdown of the closed curve
   double cum, peak;     // helpers for the closed curve
  };

struct Live            // drawdown sampled while the indicator runs
  {
   ulong  magic;
   double peak, dd;
  };

Row     g_rows[];
Live    g_live[];
datetime g_liveDay = 0;
datetime g_lastRefresh = 0;
int     g_shownRows = 0;
ulong   g_nameMagic[];
string  g_nameText[];
const ulong TOTAL_ID = 0xFFFFFFFFFFFFFFFF;

//+------------------------------------------------------------------+
void ParseNames()
  {
   ArrayResize(g_nameMagic, 0);
   ArrayResize(g_nameText, 0);
   string parts[];
   int n = StringSplit(InpNames, ';', parts);
   for(int i = 0; i < n; i++)
     {
      string kv[];
      if(StringSplit(parts[i], '=', kv) != 2)
         continue;
      StringTrimLeft(kv[0]); StringTrimRight(kv[0]);
      StringTrimLeft(kv[1]); StringTrimRight(kv[1]);
      int k = ArraySize(g_nameMagic);
      ArrayResize(g_nameMagic, k + 1);
      ArrayResize(g_nameText, k + 1);
      g_nameMagic[k] = (ulong)StringToInteger(kv[0]);
      g_nameText[k]  = kv[1];
     }
  }

string NameOf(const ulong magic)
  {
   if(magic == TOTAL_ID)
      return("TOTAL");
   for(int i = 0; i < ArraySize(g_nameMagic); i++)
      if(g_nameMagic[i] == magic)
         return(g_nameText[i]);
   if(magic == 0)
      return("manual");
   return("#" + (string)magic);
  }

//+------------------------------------------------------------------+
int FindRow(const ulong magic)
  {
   for(int i = 0; i < ArraySize(g_rows); i++)
      if(g_rows[i].magic == magic)
         return(i);
   int k = ArraySize(g_rows);
   ArrayResize(g_rows, k + 1);
   ZeroMemory(g_rows[k]);
   g_rows[k].magic = magic;
   return(k);
  }

int FindLive(const ulong magic)
  {
   for(int i = 0; i < ArraySize(g_live); i++)
      if(g_live[i].magic == magic)
         return(i);
   int k = ArraySize(g_live);
   ArrayResize(g_live, k + 1);
   g_live[k].magic = magic;
   g_live[k].peak = 0.0;
   g_live[k].dd = 0.0;
   return(k);
  }


//+------------------------------------------------------------------+
//| Data layer: closed deals and open positions                      |
//+------------------------------------------------------------------+
datetime g_dTime[];  ulong g_dMagic[];  bool g_dOut[];  double g_dNet[];
ulong    g_pMagic[]; double g_pFloat[];

datetime NowT()
  {
   return(TimeCurrent());
  }

void AddDeal(const datetime t, const ulong magic, const bool isOut, const double net)
  {
   int k = ArraySize(g_dTime);
   ArrayResize(g_dTime, k + 1);  ArrayResize(g_dMagic, k + 1);
   ArrayResize(g_dOut, k + 1);   ArrayResize(g_dNet, k + 1);
   g_dTime[k] = t;  g_dMagic[k] = magic;  g_dOut[k] = isOut;  g_dNet[k] = net;
  }

void AddPos(const ulong magic, const double fl)
  {
   int k = ArraySize(g_pMagic);
   ArrayResize(g_pMagic, k + 1);  ArrayResize(g_pFloat, k + 1);
   g_pMagic[k] = magic;  g_pFloat[k] = fl;
  }

void LoadData()
  {
   ArrayResize(g_dTime, 0);  ArrayResize(g_dMagic, 0);
   ArrayResize(g_dOut, 0);   ArrayResize(g_dNet, 0);
   ArrayResize(g_pMagic, 0); ArrayResize(g_pFloat, 0);
   datetime now = TimeCurrent();
   datetime dayStart = now - now % 86400;
   MqlDateTime dt;
   TimeToStruct(now, dt);
   datetime weekStart = dayStart - (datetime)(((dt.day_of_week + 6) % 7) * 86400);
   datetime monthStart = StringToTime(StringFormat("%04d.%02d.01", dt.year, dt.mon));
   if(HistorySelect(MathMin(weekStart, monthStart), now + 86400))
     {
      int n = HistoryDealsTotal();
      for(int i = 0; i < n; i++)
        {
         ulong tk = HistoryDealGetTicket(i);
         if(tk == 0)
            continue;
         long type = HistoryDealGetInteger(tk, DEAL_TYPE);
         if(type != DEAL_TYPE_BUY && type != DEAL_TYPE_SELL)
            continue;                       // skip balance, credit, etc.
         long entry = HistoryDealGetInteger(tk, DEAL_ENTRY);
         bool isOut = (entry == DEAL_ENTRY_OUT || entry == DEAL_ENTRY_INOUT || entry == DEAL_ENTRY_OUT_BY);
         double net = HistoryDealGetDouble(tk, DEAL_COMMISSION) + HistoryDealGetDouble(tk, DEAL_FEE);
         if(isOut)
            net += HistoryDealGetDouble(tk, DEAL_PROFIT) + HistoryDealGetDouble(tk, DEAL_SWAP);
         AddDeal((datetime)HistoryDealGetInteger(tk, DEAL_TIME), (ulong)HistoryDealGetInteger(tk, DEAL_MAGIC), isOut, net);
        }
     }
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      if(PositionGetTicket(i) == 0)
         continue;
      AddPos((ulong)PositionGetInteger(POSITION_MAGIC), PositionGetDouble(POSITION_PROFIT) + PositionGetDouble(POSITION_SWAP));
     }
  }

//+------------------------------------------------------------------+
//| Rebuild every figure from history + open positions               |
//+------------------------------------------------------------------+
void Rebuild()
  {
   LoadData();
   datetime now = NowT();
   datetime dayStart = now - now % 86400;
   MqlDateTime dt;
   TimeToStruct(now, dt);
   datetime weekStart = dayStart - (datetime)(((dt.day_of_week + 6) % 7) * 86400);
   datetime monthStart = StringToTime(StringFormat("%04d.%02d.01", dt.year, dt.mon));

   if(g_liveDay != dayStart)               // new trading day: reset sampled drawdown
     {
      ArrayResize(g_live, 0);
      g_liveDay = dayStart;
     }

   ArrayResize(g_rows, 0);
   int tot = FindRow(TOTAL_ID);            // index 0 is always the total

   for(int i = 0; i < ArraySize(g_dTime); i++)
     {
      datetime t = g_dTime[i];
      ulong magic = g_dMagic[i];
      bool isOut = g_dOut[i];
      double net = g_dNet[i];
      if(magic == 0 && !InpShowManual)
         continue;
      int idx[2];
      idx[0] = FindRow(magic);
      idx[1] = tot;
      for(int j = 0; j < 2; j++)
        {
         int r = idx[j];
         if(t >= monthStart) g_rows[r].closedMonth += net;
         if(t >= weekStart)  g_rows[r].closedWeek  += net;
         if(t >= dayStart)
           {
            g_rows[r].closedToday += net;
            if(isOut && j == 0) g_rows[r].tradesToday++;
            g_rows[r].cum += net;
            if(g_rows[r].cum > g_rows[r].peak) g_rows[r].peak = g_rows[r].cum;
            double d = g_rows[r].peak - g_rows[r].cum;
            if(d > g_rows[r].ddClosed) g_rows[r].ddClosed = d;
           }
        }
     }
   for(int i = 1; i < ArraySize(g_rows); i++)
      g_rows[tot].tradesToday += g_rows[i].tradesToday;

   //--- floating P/L of open positions
   for(int i = 0; i < ArraySize(g_pMagic); i++)
     {
      if(g_pMagic[i] == 0 && !InpShowManual)
         continue;
      g_rows[FindRow(g_pMagic[i])].floating += g_pFloat[i];
      g_rows[tot].floating += g_pFloat[i];
     }
  }

//+------------------------------------------------------------------+
double DrawdownOf(const int r)
  {
   double v = g_rows[r].closedToday + g_rows[r].floating;
   int l = FindLive(g_rows[r].magic);
   if(v > g_live[l].peak) g_live[l].peak = v;
   double d = g_live[l].peak - v;
   if(d > g_live[l].dd) g_live[l].dd = d;
   return(MathMax(g_live[l].dd, g_rows[r].ddClosed));
  }

//+------------------------------------------------------------------+
void Cell(const string id, const string text, const color clr, const int cx, const int ry,
          const int panelW, const int panelH, const bool bold = false)
  {
   string name = PFX + id;
   bool right = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER);
   bool lower = (InpCorner == CORNER_LEFT_LOWER || InpCorner == CORNER_RIGHT_LOWER);
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, name, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpFontSize);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, right ? InpX + panelW - cx : InpX + cx);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, lower ? InpY + panelH - ry : InpY + ry);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
  }

string Money(const double v)
  {
   double a = MathAbs(v);
   if(a < 0.005) return("0.00");
   return(StringFormat("%s%.2f", v > 0 ? "+" : "-", a));
  }

string Pad(const string s, const int w)       // right-align
  {
   string r = s;
   while(StringLen(r) < w) r = " " + r;
   return(r);
  }

string PadL(string s, const int w)            // left-align / cut
  {
   if(StringLen(s) > w) s = StringSubstr(s, 0, w);
   while(StringLen(s) < w) s += " ";
   return(s);
  }

//+------------------------------------------------------------------+
void Draw()
  {
   color cBack   = InpDark ? C'28,30,36'    : C'246,247,249';
   color cBorder = InpDark ? C'90,94,104'   : C'160,165,175';
   color cText   = InpDark ? C'225,228,235' : C'30,32,38';
   color cMute   = InpDark ? C'150,155,165' : C'105,110,120';
   color cPos    = InpDark ? C'80,220,120'  : C'0,130,50';
   color cNeg    = InpDark ? C'255,95,95'   : C'200,30,30';

   //--- visible rows: total + manual first + magics ascending
   int total = ArraySize(g_rows);
   int order[];
   ArrayResize(order, 0);
   for(int i = 1; i < total; i++)
     {
      int k = ArraySize(order);
      ArrayResize(order, k + 1);
      order[k] = i;
     }
   for(int a = 0; a < ArraySize(order); a++)       // small insertion sort by magic
      for(int b = a + 1; b < ArraySize(order); b++)
         if(g_rows[order[b]].magic < g_rows[order[a]].magic)
           { int t = order[a]; order[a] = order[b]; order[b] = t; }
   int shown = MathMin(ArraySize(order), MathMax(1, InpMaxRows));
   int hidden = ArraySize(order) - shown;

   int cw = (int)MathCeil(InpFontSize * 0.80);          // approx glyph width of Consolas (px)
   int lh = InpFontSize + 7;
   // columns (in characters): name 12, today 10, week 10, month 10, float 9, trades 4, dd 9
   int wName = 12, wToday = 10, wWeek = 10, wMonth = 10, wFloat = 9, wTr = 4, wDD = 9;
   int cName = 8;
   int cToday = cName + (wName + 1) * cw;
   int cWeek  = cToday + (wToday + 1) * cw;
   int cMonth = cWeek + (wWeek + 1) * cw;
   int cFloat = cMonth + (wMonth + 1) * cw;
   int cTr    = cFloat + (wFloat + 1) * cw;
   int cDD    = cTr + (wTr + 1) * cw;
   int panelW = cDD + (wDD + 1) * cw + 4;
   int lines = 2 + shown + 1 + (hidden > 0 ? 1 : 0);   // title, header, rows, total, note
   int panelH = lines * lh + 12;

   //--- background
   string bg = PFX + "BG";
   bool right = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER);
   bool lower = (InpCorner == CORNER_LEFT_LOWER || InpCorner == CORNER_RIGHT_LOWER);
   if(ObjectFind(0, bg) < 0)
     {
      ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, bg, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, bg, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, bg, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, bg, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, bg, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, bg, OBJPROP_XDISTANCE, right ? InpX + panelW : InpX);
   ObjectSetInteger(0, bg, OBJPROP_YDISTANCE, lower ? InpY + panelH : InpY);
   ObjectSetInteger(0, bg, OBJPROP_XSIZE, panelW);
   ObjectSetInteger(0, bg, OBJPROP_YSIZE, panelH);
   ObjectSetInteger(0, bg, OBJPROP_BGCOLOR, cBack);
   ObjectSetInteger(0, bg, OBJPROP_COLOR, cBorder);

   int y = 5;
   Cell("T", "Daily P/L by strategy  (" + AccountInfoString(ACCOUNT_CURRENCY) + ")", cText, cName, y, panelW, panelH);
   y += lh;
   Cell("H0", PadL("Strategy", wName), cMute, cName, y, panelW, panelH);
   Cell("H1", Pad("Today", wToday), cMute, cToday, y, panelW, panelH);
   Cell("H2", Pad("Week", wWeek), cMute, cWeek, y, panelW, panelH);
   Cell("H3", Pad("Month", wMonth), cMute, cMonth, y, panelW, panelH);
   Cell("H4", Pad("Float", wFloat), cMute, cFloat, y, panelW, panelH);
   Cell("H5", Pad("Trd", wTr), cMute, cTr, y, panelW, panelH);
   Cell("H6", Pad("DayDD", wDD), cMute, cDD, y, panelW, panelH);
   y += lh;

   for(int n = 0; n < shown + 1; n++)
     {
      int r = (n < shown) ? order[n] : 0;           // last line = total
      string id = "R" + (string)n;
      double fl = InpIncludeFloat ? g_rows[r].floating : 0.0;
      double vT = g_rows[r].closedToday + fl;
      double vW = g_rows[r].closedWeek + fl;
      double vM = g_rows[r].closedMonth + fl;
      double dd = DrawdownOf(r);
      color nameClr = (n == shown) ? cText : cText;
      Cell(id + "a", PadL(NameOf(g_rows[r].magic), wName), nameClr, cName, y, panelW, panelH);
      Cell(id + "b", Pad(Money(vT), wToday), vT > 0.004 ? cPos : (vT < -0.004 ? cNeg : cMute), cToday, y, panelW, panelH);
      Cell(id + "c", Pad(Money(vW), wWeek), vW > 0.004 ? cPos : (vW < -0.004 ? cNeg : cMute), cWeek, y, panelW, panelH);
      Cell(id + "d", Pad(Money(vM), wMonth), vM > 0.004 ? cPos : (vM < -0.004 ? cNeg : cMute), cMonth, y, panelW, panelH);
      Cell(id + "e", Pad(Money(g_rows[r].floating), wFloat), cMute, cFloat, y, panelW, panelH);
      Cell(id + "f", Pad((string)g_rows[r].tradesToday, wTr), cText, cTr, y, panelW, panelH);
      Cell(id + "g", Pad(dd < 0.005 ? "0.00" : "-" + StringFormat("%.2f", dd), wDD), dd >= 0.005 ? cNeg : cMute, cDD, y, panelW, panelH);
      y += lh;
     }
   if(hidden > 0)
     {
      Cell("M", StringFormat("+ %d more strategies (raise Max rows)", hidden), cMute, cName, y, panelW, panelH);
      y += lh;
     }
   else
      ObjectDelete(0, PFX + "M");

   //--- remove rows left over from an earlier, longer table
   for(int n = shown + 1; n < g_shownRows + 1; n++)
     {
      string id = PFX + "R" + (string)n;
      string suf[] = {"a", "b", "c", "d", "e", "f", "g"};
      for(int s = 0; s < 7; s++)
         ObjectDelete(0, id + suf[s]);
     }
   g_shownRows = shown;
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
void Refresh()
  {
   Rebuild();
   Draw();
   g_lastRefresh = TimeCurrent();
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpMaxRows < 1 || InpFontSize < 6 || InpRefreshSec < 1)
      return(INIT_PARAMETERS_INCORRECT);
   ParseNames();
   if(!MQLInfoInteger(MQL_TESTER))
      EventSetTimer(MathMax(1, InpRefreshSec));
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0, PFX);
  }

void OnTimer()
  {
   Refresh();
  }

int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[], const double &high[],
                const double &low[], const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   // OnTimer covers live charts; this keeps the panel alive in the tester too
   if(g_lastRefresh == 0 || TimeCurrent() - g_lastRefresh >= InpRefreshSec)
      Refresh();
   return(rates_total);
  }
//+------------------------------------------------------------------+

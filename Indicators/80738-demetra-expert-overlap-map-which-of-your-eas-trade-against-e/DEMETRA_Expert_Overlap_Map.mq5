//+------------------------------------------------------------------+
//|                                    DEMETRA_Expert_Overlap_Map.mq5 |
//|                                          Copyright 2026, DEMETRA |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, DEMETRA"
#property version     "1.00"
#property description "Which of your Expert Advisors held positions on the same symbol at the same time,"
#property description "on opposite sides or stacked on the same side, read from the account history."
#property description "Read only: it does not open, change or close trades."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

#include <Canvas\Canvas.mqh>
#include <Generic\HashMap.mqh>

//--- which kind of overlap the matrix shows
enum ENUM_OV_VIEW
  {
   OV_OPPOSITE = 0, // Opposite sides of the same symbol (trading against each other)
   OV_SAME     = 1  // Same side of the same symbol (stacked risk)
  };

//--- inputs
input int          InpDays       = 365;          // Days of history the map covers (0 = all)
input ENUM_OV_VIEW InpView       = OV_OPPOSITE;  // What the matrix shows
input int          InpMaxExperts = 8;            // Most Experts (magic numbers) in the matrix (2 to 12)
input string       InpNames      = "";           // Names, e.g. 1001=Breakout;1002=Grid (optional)
input bool         InpSaveCsv    = false;        // Also save the matrix as a CSV file in MQL5\Files
input int          InpX          = 10;           // Distance from the left edge of the chart (pixels)
input int          InpY          = 26;           // Distance from the top edge of the chart (pixels)

#define MR_OBJ        "DEMETRA_OV_PANEL"
#define MR_FONT       "Segoe UI"
#define ONE_CLICK_H   70                         // height of the one-click trading panel at 96 DPI
#define OV_MAX        12

//--- palette
#define CLR_BG        C'17,20,27'
#define CLR_BORDER    C'56,64,80'
#define CLR_HEAD      C'23,27,36'
#define CLR_TITLE     C'226,190,110'
#define CLR_TEXT      C'232,236,242'
#define CLR_MUTED     C'138,148,166'
#define CLR_FAINT     C'92,100,116'
#define CLR_EMPTY     C'30,34,44'
#define CLR_NEUTRAL   C'44,49,61'
#define CLR_OPP       C'239,83,80'
#define CLR_SAME      C'226,190,110'
#define CLR_UP        C'38,166,154'
#define CLR_DOWN      C'239,83,80'

//--- one position rebuilt from the deals
struct PosRec
  {
   long              id;         // position identifier
   long              magic;      // magic number of the opening deal
   string            symbol;
   int               dir;        // +1 long, -1 short
   datetime          open;
   datetime          close;      // 0 while unknown
   double            vol_in;     // volume opened
   double            vol_out;    // volume closed
   double            net;        // profit, swap, commission and fees of its deals
   string            comment;    // comment of the opening deal
  };

//--- one trading deal, as read from the account history
struct DealRec
  {
   long              msc;        // execution time in milliseconds
   ulong             ticket;
   int               dir;        // +1 buy, -1 sell
   long              entry;      // DEAL_ENTRY_*
   long              id;         // position identifier
   long              magic;
   string            symbol;
   string            comment;
   double            vol;
   double            money;      // profit + swap + commission + fee
  };

//--- one Expert (magic number) in the matrix
struct ExpertRec
  {
   long              magic;
   string            name;
   int               positions;
   double            hours;      // time with at least one position open (union)
   double            net;        // net result in the account currency
  };

PosRec    g_pos[];
int       g_npos       = 0;
ExpertRec g_exp[];
int       g_nexp       = 0;      // Experts in the matrix
int       g_shown      = 0;      // Experts that fit on the chart (g_nexp or fewer)
int       g_nall       = 0;      // magic numbers found in the period
double    g_cell[OV_MAX][OV_MAX];   // overlap hours, row Expert with column Expert
int       g_pairs[OV_MAX][OV_MAX];  // overlapping position pairs
double    g_cell_max   = 0.0;
int       g_closed     = 0;      // positions rebuilt
int       g_still_open = 0;      // positions still open, counted up to now
bool      g_netting    = false;
datetime  g_from       = 0;
string    g_acc_cur    = "";
string    g_status     = "";

//--- drawing state
CCanvas  g_cv;
bool     g_minimized = false;
bool     g_ready     = false;
int      g_btn_x1 = 0, g_btn_y1 = 0, g_btn_x2 = 0, g_btn_y2 = 0; // minimize button, chart pixels
int      g_tries     = 0;

//+------------------------------------------------------------------+
//| Pixels scaled to the screen DPI                                  |
//+------------------------------------------------------------------+
int Px(const double v)
  {
   int dpi = (int)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   if(dpi <= 0)
      dpi = 96;
   return((int)MathRound(v * dpi / 96.0));
  }

//+------------------------------------------------------------------+
//| Opaque ARGB value of a color                                     |
//+------------------------------------------------------------------+
uint Argb(const color c)
  {
   return(ColorToARGB(c, 255));
  }

//+------------------------------------------------------------------+
//| Blend of two colors, t = 0 gives a, t = 1 gives b                |
//+------------------------------------------------------------------+
color Mix(const color a, const color b, double t)
  {
   t = MathMax(0.0, MathMin(1.0, t));
   int r = (int)MathRound((a & 0xFF) + (((int)(b & 0xFF)) - (int)(a & 0xFF)) * t);
   int g = (int)MathRound(((a >> 8) & 0xFF) + (((int)((b >> 8) & 0xFF)) - (int)((a >> 8) & 0xFF)) * t);
   int bl = (int)MathRound(((a >> 16) & 0xFF) + (((int)((b >> 16) & 0xFF)) - (int)((a >> 16) & 0xFF)) * t);
   return((color)(r | (g << 8) | (bl << 16)));
  }

//+------------------------------------------------------------------+
//| Dark or light text, whichever reads better on the given fill     |
//+------------------------------------------------------------------+
color TextOn(const color fill)
  {
   double lum = 0.299 * (fill & 0xFF) + 0.587 * ((fill >> 8) & 0xFF) + 0.114 * ((fill >> 16) & 0xFF);
   return(lum > 150.0 ? C'16,18,24' : CLR_TEXT);
  }

//+------------------------------------------------------------------+
//| Filled rectangle with rounded corners (inclusive coordinates)    |
//+------------------------------------------------------------------+
void FillRound(const int x1, const int y1, const int x2, const int y2, int r, const color clr)
  {
   uint c = Argb(clr);
   r = MathMax(0, MathMin(r, MathMin((x2 - x1) / 2, (y2 - y1) / 2)));
   if(r == 0)
     {
      g_cv.FillRectangle(x1, y1, x2, y2, c);
      return;
     }
   g_cv.FillRectangle(x1 + r, y1, x2 - r, y2, c);
   g_cv.FillRectangle(x1, y1 + r, x2, y2 - r, c);
   g_cv.FillCircle(x1 + r, y1 + r, r, c);
   g_cv.FillCircle(x2 - r, y1 + r, r, c);
   g_cv.FillCircle(x1 + r, y2 - r, r, c);
   g_cv.FillCircle(x2 - r, y2 - r, r, c);
  }

//+------------------------------------------------------------------+
//| Font of the given size in points                                 |
//+------------------------------------------------------------------+
void Font(const double size, const bool bold = false)
  {
   g_cv.FontSet(MR_FONT, -(int)MathRound(size * 10.0), bold ? FW_SEMIBOLD : FW_NORMAL);
  }

//+------------------------------------------------------------------+
//| Text shortened with "..." so it is not wider than max_w          |
//+------------------------------------------------------------------+
string FitText(const string text, const int max_w)
  {
   if(g_cv.TextWidth(text) <= max_w)
      return(text);
   string s = text;
   while(StringLen(s) > 1 && g_cv.TextWidth(s + "...") > max_w)
      s = StringSubstr(s, 0, StringLen(s) - 1);
   return(s + "...");
  }

//+------------------------------------------------------------------+
//| Splits text into lines not wider than max_w (current font)       |
//+------------------------------------------------------------------+
int WrapText(const string text, const int max_w, string &lines[])
  {
   ArrayResize(lines, 0);
   string words[];
   int n = StringSplit(text, ' ', words);
   string line = "";
   for(int i = 0; i < n; i++)
     {
      string test = (line == "") ? words[i] : line + " " + words[i];
      if(line != "" && g_cv.TextWidth(test) > max_w)
        {
         int k = ArraySize(lines);
         ArrayResize(lines, k + 1);
         lines[k] = FitText(line, max_w);
         line = words[i];
        }
      else
         line = test;
     }
   if(line != "")
     {
      int k = ArraySize(lines);
      ArrayResize(lines, k + 1);
      lines[k] = FitText(line, max_w);
     }
   return(ArraySize(lines));
  }

//+------------------------------------------------------------------+
//| Usable chart area in pixels                                      |
//+------------------------------------------------------------------+
int ChartAreaWidth()
  {
   return((int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS));
  }

int ChartAreaHeight()
  {
   int h = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS, 0);
   if(ChartGetInteger(0, CHART_SHOW_DATE_SCALE))
      h -= Px(18);                         // keep the panel above the time scale
   return(h);
  }

//+------------------------------------------------------------------+
//| Percent with a sign, e.g. "+1.2%" or "-14.0%"                    |
//+------------------------------------------------------------------+
string Pct(const double v, const bool sign)
  {
   int    d = (MathAbs(v) >= 99.95) ? 0 : 1;
   string s = DoubleToString(v, d);
   if(s == "-0.0" || s == "-0")
      s = (d == 0) ? "0" : "0.0";
   if(sign && v > 0.0 && s != "0.0" && s != "0")
      s = "+" + s;
   return(s + "%");
  }

//+------------------------------------------------------------------+
//| Value at the given share of a sorted copy of the data            |
//+------------------------------------------------------------------+
double Percentile(double &data[], const double share)
  {
   int n = ArraySize(data);
   if(n == 0)
      return(0.0);
   ArraySort(data);
   int k = (int)MathFloor(share * (n - 1));
   return(data[MathMax(0, MathMin(n - 1, k))]);
  }

//+------------------------------------------------------------------+
//| Minimize / expand button in the header                           |
//+------------------------------------------------------------------+
void DrawButton(const int x, const int y, const int s, const int px0, const int py0)
  {
   FillRound(x, y, x + s - 1, y + s - 1, Px(3), C'40,46,58');
   int cx = x + s / 2, cy = y + s / 2, a = s / 4;
   uint c = Argb(CLR_TEXT);
   g_cv.FillRectangle(cx - a, cy, cx + a, cy + MathMax(0, Px(1.4) - 1), c);
   if(g_minimized)
      g_cv.FillRectangle(cx, cy - a, cx + MathMax(0, Px(1.4) - 1), cy + a, c);
   g_btn_x1 = px0 + x;
   g_btn_y1 = py0 + y;
   g_btn_x2 = px0 + x + s - 1;
   g_btn_y2 = py0 + y + s - 1;
  }

//+------------------------------------------------------------------+
//| Creates or resizes the canvas object                             |
//+------------------------------------------------------------------+
bool PrepareCanvas(const int x, const int y, const int w, const int h)
  {
   if(ObjectFind(0, MR_OBJ) < 0)
     {
      if(!g_cv.CreateBitmapLabel(0, 0, MR_OBJ, x, y, w, h, COLOR_FORMAT_ARGB_NORMALIZE))
         return(false);
      ObjectSetInteger(0, MR_OBJ, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, MR_OBJ, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, MR_OBJ, OBJPROP_BACK, false);
     }
   else
     {
      if(!g_cv.Resize(w, h))
         return(false);
      ObjectSetInteger(0, MR_OBJ, OBJPROP_XDISTANCE, x);
      ObjectSetInteger(0, MR_OBJ, OBJPROP_YDISTANCE, y);
     }
   g_cv.Erase(0);
   return(true);
  }

//+------------------------------------------------------------------+
//| Panel background with border and header band                     |
//+------------------------------------------------------------------+
void DrawFrame(const int w, const int h, const int head_h)
  {
   int rad = Px(8);
   FillRound(0, 0, w - 1, h - 1, rad, CLR_BORDER);
   FillRound(1, 1, w - 2, h - 2, rad - 1, CLR_BG);
   FillRound(1, 1, w - 2, MathMin(h - 2, head_h), rad - 1, CLR_HEAD);
   if(head_h < h - 2)
     {
      g_cv.FillRectangle(1, head_h - rad, w - 2, head_h, Argb(CLR_HEAD));
      g_cv.LineHorizontal(1, w - 2, head_h + 1, Argb(CLR_BORDER));
     }
  }

//+------------------------------------------------------------------+
//| True for a whole number such as 1001 or -5, nothing else          |
//+------------------------------------------------------------------+
bool IsWholeNumber(const string s)
  {
   int n = StringLen(s);
   if(n == 0 || n > 19)
      return(false);
   for(int i = 0; i < n; i++)
     {
      ushort ch = StringGetCharacter(s, i);
      if(ch == '-' && i == 0 && n > 1)
         continue;
      if(ch < '0' || ch > '9')
         return(false);
     }
   return(true);
  }

//+------------------------------------------------------------------+
//| Name of a magic number, from the input or a default label        |
//+------------------------------------------------------------------+
string MagicName(const long magic)
  {
   //--- 1) a name given in the inputs
   string pairs[];
   int n = StringSplit(InpNames, ';', pairs);
   for(int i = 0; i < n; i++)
     {
      string kv[];
      if(StringSplit(pairs[i], '=', kv) != 2)
         continue;
      string k = kv[0], v = kv[1];
      StringTrimLeft(k);
      StringTrimRight(k);
      StringTrimLeft(v);
      StringTrimRight(v);
      if(k != "" && v != "" && IsWholeNumber(k) && StringToInteger(k) == magic)
         return(v);
     }
   if(magic == 0)
      return("Manual");
   //--- 2) the comment most Experts write on their orders, when at least half
   //---    of this magic number's positions carry the same one
   string best = "";
   int best_n = 0, all_n = 0;
   for(int i = 0; i < g_npos; i++)
     {
      if(g_pos[i].magic != magic)
         continue;
      all_n++;
      string c = g_pos[i].comment;
      //--- candidates come from the first 50 positions only, so this stays fast on long histories
      if(c == "" || c == best || all_n > 50)
         continue;
      int k = 0;
      for(int j = i; j < g_npos; j++)
         if(g_pos[j].magic == magic && g_pos[j].comment == c)
            k++;
      if(k > best_n)
        {
         best_n = k;
         best = c;
        }
     }
   if(best != "" && best_n * 2 >= all_n && all_n > 0)
      return(best + " (" + IntegerToString(magic) + ")");
   //--- 3) the number itself
   return("Magic " + IntegerToString(magic));
  }

//+------------------------------------------------------------------+
//| Duration as text: minutes, hours or days                         |
//+------------------------------------------------------------------+
string Dur(const double hours)
  {
   if(hours <= 0.0)
      return("-");
   if(hours < 1.0)
      return(IntegerToString((int)MathMax(1, MathRound(hours * 60.0))) + "m");
   if(hours < 48.0)
      return(DoubleToString(hours, hours < 10.0 ? 1 : 0) + "h");
   double d = hours / 24.0;
   return(DoubleToString(d, d < 10.0 ? 1 : 0) + "d");
  }

//+------------------------------------------------------------------+
//| Money with thousands kept short, e.g. "+1 250" or "-35.40"       |
//+------------------------------------------------------------------+
string Money(const double v)
  {
   string s = DoubleToString(v, MathAbs(v) >= 1000.0 ? 0 : 2);
   if(v > 0.0)
      s = "+" + s;
   return(s);
  }

//+------------------------------------------------------------------+
//| Execution order of two deals: time in ms, then ticket            |
//+------------------------------------------------------------------+
bool DealBefore(const DealRec &x, const DealRec &y)
  {
   return(x.msc < y.msc || (x.msc == y.msc && x.ticket < y.ticket));
  }

//+------------------------------------------------------------------+
//| Quick sort of the deals into execution order                     |
//+------------------------------------------------------------------+
void SortDeals(DealRec &d[], const int lo, const int hi)
  {
   if(lo >= hi)
      return;
   DealRec pv = d[(lo + hi) / 2];
   int i = lo, j = hi;
   while(i <= j)
     {
      while(DealBefore(d[i], pv))
         i++;
      while(DealBefore(pv, d[j]))
         j--;
      if(i <= j)
        {
         DealRec tmp = d[i];
         d[i] = d[j];
         d[j] = tmp;
         i++;
         j--;
        }
     }
   SortDeals(d, lo, j);
   SortDeals(d, i, hi);
  }

//+------------------------------------------------------------------+
//| Adds a new position to g_pos and returns its index               |
//+------------------------------------------------------------------+
int NewPos(const long id, const long magic, const string symbol, const int dir, const datetime when, const string comment)
  {
   int i = g_npos++;
   ArrayResize(g_pos, g_npos, 4096);
   g_pos[i].id      = id;
   g_pos[i].magic   = magic;
   g_pos[i].symbol  = symbol;
   g_pos[i].dir     = dir;
   g_pos[i].open    = when;
   g_pos[i].close   = 0;
   g_pos[i].vol_in  = 0.0;
   g_pos[i].vol_out = 0.0;
   g_pos[i].net     = 0.0;
   g_pos[i].comment = comment;
   return(i);
  }

//+------------------------------------------------------------------+
//| Reads the trading deals of the whole account history, sorted     |
//+------------------------------------------------------------------+
int ReadDeals(DealRec &d[])
  {
   int total = HistoryDealsTotal();
   ArrayResize(d, total);
   int nd = 0;
   bool sorted = true;
   for(int k = 0; k < total; k++)
     {
      ulong t = HistoryDealGetTicket(k);
      if(t == 0)
         continue;
      long type = HistoryDealGetInteger(t, DEAL_TYPE);
      if(type != DEAL_TYPE_BUY && type != DEAL_TYPE_SELL)
         continue;                         // balance, credit and other non-trading deals
      d[nd].msc     = HistoryDealGetInteger(t, DEAL_TIME_MSC);
      d[nd].ticket  = t;
      d[nd].dir     = (type == DEAL_TYPE_BUY) ? 1 : -1;
      d[nd].entry   = HistoryDealGetInteger(t, DEAL_ENTRY);
      d[nd].id      = HistoryDealGetInteger(t, DEAL_POSITION_ID);
      d[nd].magic   = HistoryDealGetInteger(t, DEAL_MAGIC);
      d[nd].symbol  = HistoryDealGetString(t, DEAL_SYMBOL);
      d[nd].comment = HistoryDealGetString(t, DEAL_COMMENT);
      d[nd].vol     = HistoryDealGetDouble(t, DEAL_VOLUME);
      d[nd].money   = HistoryDealGetDouble(t, DEAL_PROFIT) + HistoryDealGetDouble(t, DEAL_SWAP) +
                      HistoryDealGetDouble(t, DEAL_COMMISSION) + HistoryDealGetDouble(t, DEAL_FEE);
      if(nd > 0 && DealBefore(d[nd], d[nd - 1]))
         sorted = false;
      nd++;
     }
   ArrayResize(d, nd);
   //--- the terminal normally lists deals in time order; sort only if it did not
   if(!sorted)
      SortDeals(d, 0, nd - 1);
   return(nd);
  }

//+------------------------------------------------------------------+
//| Reads the history and the open positions, then builds the map    |
//+------------------------------------------------------------------+
bool LoadMap()
  {
   datetime now = TimeCurrent();
   //--- the whole history is read, so a position opened long before the period is still complete
   if(!HistorySelect(0, now + 86400))
     {
      g_status = "Reading the account history ...";
      return(false);
     }
   g_netting = (AccountInfoInteger(ACCOUNT_MARGIN_MODE) != ACCOUNT_MARGIN_MODE_RETAIL_HEDGING);
   g_acc_cur = AccountInfoString(ACCOUNT_CURRENCY);
   DealRec d[];
   int nd = ReadDeals(d);
   //--- open positions are matched by identifier: a broker can change a ticket, never the identifier
   long live[];
   ArrayResize(live, PositionsTotal());
   int nl = 0;
   for(int p = PositionsTotal() - 1; p >= 0; p--)
      if(PositionGetTicket(p) > 0)
         live[nl++] = PositionGetInteger(POSITION_IDENTIFIER);
   ArrayResize(live, nl);
   BuildMap(d, nd, now, live);
   return(true);
  }

//+------------------------------------------------------------------+
//| Rebuilds the positions from the deals and fills the matrix.      |
//| d: trading deals in execution order; live: ids of open positions |
//+------------------------------------------------------------------+
void BuildMap(DealRec &d[], const int nd, const datetime now, const long &live[])
  {
   g_from = (InpDays > 0) ? now - (datetime)InpDays * 86400 : 0;
   g_npos = 0;
   ArrayResize(g_pos, 0, 4096);
   CHashMap<long, int> open_idx;            // position id -> index of its open record in g_pos
   for(int k = 0; k < nd; k++)
     {
      datetime when = (datetime)(d[k].msc / 1000);
      long     id   = d[k].id;
      int      i    = -1;
      if(!open_idx.TryGetValue(id, i))
         i = -1;
      if(d[k].entry == DEAL_ENTRY_IN)
        {
         if(i < 0)
           {
            i = NewPos(id, d[k].magic, d[k].symbol, d[k].dir, when, d[k].comment);
            open_idx.TrySetValue(id, i);
           }
         g_pos[i].vol_in += d[k].vol;      // on a netting account a later deal can add to the position
         g_pos[i].net    += d[k].money;
        }
      else
         if(d[k].entry == DEAL_ENTRY_OUT || d[k].entry == DEAL_ENTRY_OUT_BY || d[k].entry == DEAL_ENTRY_INOUT)
           {
            if(i < 0)
               continue;                   // its opening deal is not in the account history
            g_pos[i].net += d[k].money;
            if(d[k].entry == DEAL_ENTRY_INOUT)
              {
               //--- netting reversal: the old position ends, a new one starts on the other side
               double rest = d[k].vol - (g_pos[i].vol_in - g_pos[i].vol_out);
               g_pos[i].vol_out = g_pos[i].vol_in;
               g_pos[i].close   = when;
               open_idx.Remove(id);
               if(rest > 1e-8)
                 {
                  int j = NewPos(id, d[k].magic, g_pos[i].symbol, d[k].dir, when, "");
                  g_pos[j].vol_in = rest;
                  open_idx.TrySetValue(id, j);
                 }
              }
            else
              {
               g_pos[i].vol_out += d[k].vol;
               if(g_pos[i].vol_out >= g_pos[i].vol_in - 1e-8)
                 {
                  g_pos[i].close = when;
                  open_idx.Remove(id);
                 }
              }
           }
     }

   //--- positions without a close are either still open (counted up to now) or incomplete
   CHashMap<long, int> alive;
   for(int p = 0; p < ArraySize(live); p++)
      alive.TrySetValue(live[p], 1);
   g_still_open = 0;
   for(int i = 0; i < g_npos; i++)
      if(g_pos[i].close == 0)
        {
         if(alive.ContainsKey(g_pos[i].id))
           {
            g_pos[i].close = now;
            g_still_open++;
           }
         else
            g_pos[i].close = g_pos[i].open;  // no time in the market can be measured
        }
   //--- clip every position to the period
   for(int i = 0; i < g_npos; i++)
     {
      if(g_pos[i].open < g_from)
         g_pos[i].open = (g_from < g_pos[i].close) ? g_from : g_pos[i].close;
     }

   //--- Experts: magic numbers ranked by positions in the period
   long mags[];
   int  cnt[];
   g_nall = 0;
   for(int i = 0; i < g_npos; i++)
     {
      if(g_pos[i].close <= g_from)
         continue;
      int j = -1;
      for(int q = 0; q < g_nall && j < 0; q++)
         if(mags[q] == g_pos[i].magic)
            j = q;
      if(j < 0)
        {
         j = g_nall++;
         ArrayResize(mags, g_nall);
         ArrayResize(cnt, g_nall);
         mags[j] = g_pos[i].magic;
         cnt[j]  = 0;
        }
      cnt[j]++;
     }
   int lim = MathMax(2, MathMin(OV_MAX, InpMaxExperts));
   g_nexp = MathMin(lim, g_nall);
   ArrayResize(g_exp, g_nexp);
   bool used[];
   ArrayResize(used, g_nall);
   for(int q = 0; q < g_nall; q++)
      used[q] = false;
   for(int e = 0; e < g_nexp; e++)
     {
      int best = -1;
      for(int q = 0; q < g_nall; q++)
         if(!used[q] && (best < 0 || cnt[q] > cnt[best] || (cnt[q] == cnt[best] && mags[q] < mags[best])))
            best = q;
      used[best] = true;
      g_exp[e].magic     = mags[best];
      g_exp[e].name      = MagicName(mags[best]);
      g_exp[e].positions = 0;
      g_exp[e].hours     = 0.0;
      g_exp[e].net       = 0.0;
     }

   //--- per Expert: positions, net result and time in the market (union of its positions)
   for(int e = 0; e < g_nexp; e++)
     {
      datetime a[], b[];
      int n = 0;
      for(int i = 0; i < g_npos; i++)
         if(g_pos[i].magic == g_exp[e].magic && g_pos[i].close > g_from)
           {
            g_exp[e].positions++;
            g_exp[e].net += g_pos[i].net;
            ArrayResize(a, n + 1);
            ArrayResize(b, n + 1);
            a[n] = g_pos[i].open;
            b[n] = g_pos[i].close;
            n++;
           }
      //--- sort by open time (insertion sort, the lists are short) and merge
      for(int x = 1; x < n; x++)
        {
         datetime ka = a[x], kb = b[x];
         int y = x - 1;
         while(y >= 0 && a[y] > ka)
           {
            a[y + 1] = a[y];
            b[y + 1] = b[y];
            y--;
           }
         a[y + 1] = ka;
         b[y + 1] = kb;
        }
      double secs = 0.0;
      datetime s0 = 0, s1 = 0;
      for(int x = 0; x < n; x++)
        {
         if(x == 0 || a[x] > s1)
           {
            if(x > 0)
               secs += (double)(s1 - s0);
            s0 = a[x];
            s1 = b[x];
           }
         else
            if(b[x] > s1)
               s1 = b[x];
        }
      if(n > 0)
         secs += (double)(s1 - s0);
      g_exp[e].hours = secs / 3600.0;
     }

   //--- the matrix: every pair of positions on the same symbol that were open at the same time
   for(int r = 0; r < OV_MAX; r++)
      for(int c = 0; c < OV_MAX; c++)
        {
         g_cell[r][c]  = 0.0;
         g_pairs[r][c] = 0;
        }
   int ex[];
   ArrayResize(ex, g_npos);
   for(int i = 0; i < g_npos; i++)
     {
      ex[i] = -1;
      for(int e = 0; e < g_nexp; e++)
         if(g_exp[e].magic == g_pos[i].magic)
            ex[i] = e;
     }
   int want_same = (InpView == OV_SAME) ? 1 : 0;
   for(int i = 0; i < g_npos; i++)
     {
      if(ex[i] < 0 || g_pos[i].close <= g_pos[i].open)
         continue;
      for(int j = i + 1; j < g_npos; j++)
        {
         if(ex[j] < 0 || g_pos[j].close <= g_pos[j].open)
            continue;
         //--- positions are stored in opening order: nothing later can overlap position i
         if(g_pos[j].open >= g_pos[i].close)
            break;
         if(g_pos[j].symbol != g_pos[i].symbol)
            continue;
         if((g_pos[i].dir == g_pos[j].dir ? 1 : 0) != want_same)
            continue;
         datetime o = (g_pos[i].open > g_pos[j].open) ? g_pos[i].open : g_pos[j].open;
         datetime c = (g_pos[i].close < g_pos[j].close) ? g_pos[i].close : g_pos[j].close;
         if(c <= o)
            continue;
         double h = (double)(c - o) / 3600.0;
         int r = ex[i], q = ex[j];
         g_cell[r][q] += h;
         g_pairs[r][q]++;
         if(r != q)
           {
            g_cell[q][r] += h;
            g_pairs[q][r]++;
           }
        }
     }
   g_cell_max = 0.0;
   for(int r = 0; r < g_nexp; r++)
      for(int c = 0; c < g_nexp; c++)
         g_cell_max = MathMax(g_cell_max, g_cell[r][c]);
   g_closed = 0;
   for(int i = 0; i < g_npos; i++)
      if(g_pos[i].close > g_from)
         g_closed++;
   g_status = (g_nexp == 0) ? "No positions in the account history for this period" : "";
  }

//+------------------------------------------------------------------+
//| Fill color of a cell: neutral for nothing, stronger for more     |
//+------------------------------------------------------------------+
color CellColor(const double hours)
  {
   if(hours <= 0.0 || g_cell_max <= 0.0)
      return(CLR_EMPTY);
   //--- log scale, so short overlaps still show next to long ones
   double t = MathLog(1.0 + hours) / MathLog(1.0 + g_cell_max);
   return(Mix(CLR_NEUTRAL, InpView == OV_OPPOSITE ? CLR_OPP : CLR_SAME, 0.25 + 0.75 * t));
  }

//+------------------------------------------------------------------+
//| Header text                                                      |
//+------------------------------------------------------------------+
string Subtitle()
  {
   string what = (InpView == OV_OPPOSITE) ? "opposite sides, same symbol, same time" : "same side, same symbol, same time";
   string span = (InpDays > 0) ? "last " + IntegerToString(InpDays) + " days" : "all history";
   return(what + "  |  " + span);
  }

//+------------------------------------------------------------------+
//| Footer text under the matrix                                     |
//+------------------------------------------------------------------+
string OvNotes()
  {
   string notes = (InpView == OV_OPPOSITE) ?
                  "Each cell: total time two positions of these Experts were open together on the same symbol, on opposite sides. While that happens the two cancel each other out and both pay spread, commission and swap. " :
                  "Each cell: total time two positions of these Experts were open together on the same symbol, on the same side, so their risk added up. ";
   if(g_cell_max <= 0.0)
      notes += (InpView == OV_OPPOSITE) ? "None found: no two positions were open on opposite sides of the same symbol at the same time. " :
               "None found: no two positions were open on the same side of the same symbol at the same time. ";
   notes += "The diagonal counts pairs of positions of the same Expert. Time adds up over every pair of positions. " +
            IntegerToString(g_closed) + " positions read";
   if(g_still_open > 0)
      notes += ", " + IntegerToString(g_still_open) + " still open (counted up to now)";
   notes += ". Net = profit, swap, commission and fees in " + g_acc_cur + ".";
   int shown = (g_shown > 0) ? g_shown : g_nexp;
   if(g_nall > shown)
      notes += " Showing the " + IntegerToString(shown) + " Experts with most positions out of " + IntegerToString(g_nall) +
               (shown < g_nexp ? " (a larger chart shows more)." : ".");
   if(g_netting)
      notes += " Netting account: one position per symbol. Experts on the same symbol share it, and it carries the magic number of the deal that opened or reversed it.";
   return(notes);
  }

//+------------------------------------------------------------------+
//| Row label cut to a width; a "(magic)" ending is always kept, so  |
//| two Experts with similar comments stay apart                     |
//+------------------------------------------------------------------+
string RowLabel(const int r, const int max_w)
  {
   string full = IntegerToString(r + 1) + "  " + g_exp[r].name;
   if(g_cv.TextWidth(full) <= max_w)
      return(full);
   int k = StringFind(g_exp[r].name, " (");
   int len = StringLen(g_exp[r].name);
   if(k > 0 && StringGetCharacter(g_exp[r].name, len - 1) == ')')
     {
      string head = IntegerToString(r + 1) + "  ";
      string tail = StringSubstr(g_exp[r].name, k);
      int room = max_w - g_cv.TextWidth(head) - g_cv.TextWidth(tail);
      if(room >= g_cv.TextWidth("Abc..."))
         return(head + FitText(StringSubstr(g_exp[r].name, 0, k), room) + tail);
      return(FitText(head + "Magic " + IntegerToString(g_exp[r].magic), max_w));
     }
   return(FitText(full, max_w));
  }

//+------------------------------------------------------------------+
//| Draws the whole panel, fitted to the chart                       |
//+------------------------------------------------------------------+
void Render()
  {
   int x0 = Px(InpX), y0 = Px(InpY);
   if(ChartGetInteger(0, CHART_SHOW_ONE_CLICK))
      y0 += Px(ONE_CLICK_H);               // stay below the one-click trading panel
   int avail_w = ChartAreaWidth() - x0 - Px(8);
   int avail_h = ChartAreaHeight() - y0 - Px(6);
   if(avail_w < Px(120) || avail_h < Px(40))
     {
      //--- no room at all: remove the panel rather than draw over the edges
      if(ObjectFind(0, MR_OBJ) >= 0)
         g_cv.Destroy();
      ChartRedraw(0);
      return;
     }
   int pad    = Px(12);
   int head_h = Px(46);
   int btn    = Px(18);
   string title = "Demetra Expert Overlap Map";

   //--- minimized, loading, or nothing to show: header only
   if(g_minimized || !g_ready || g_nexp == 0)
     {
      Font(11, true);
      int tw = g_cv.TextWidth(title);
      string sub = g_minimized ? (InpView == OV_OPPOSITE ? "opposite sides" : "same side") : g_status;
      if(sub == "")
         sub = "Reading the account history ...";
      Font(8.5);
      int sw = g_cv.TextWidth(sub);
      int w = MathMin(avail_w, MathMax(tw, sw) + 3 * pad + btn);
      int h = MathMin(avail_h, head_h);
      if(!PrepareCanvas(x0, y0, w, h))
         return;
      DrawFrame(w, h, h);
      Font(11, true);
      g_cv.TextOut(pad, Px(8), FitText(title, w - 3 * pad - btn), Argb(CLR_TITLE));
      Font(8.5);
      g_cv.TextOut(pad, Px(27), FitText(sub, w - 3 * pad - btn), Argb(CLR_MUTED));
      DrawButton(w - pad - btn, Px(8), btn, x0, y0);
      g_cv.Update(true);
      return;
     }

   //--- pick the largest font that fits: label column, N matrix columns, three stat columns.
   //--- If no font fits all Experts, drop the Experts with fewest positions, down to two.
   int n = g_nexp;
   double fs = 9.0;
   int lab_w = 0, cw = 0, ch = 0, gap = 0, sw1 = 0, sw2 = 0, sw3 = 0, sgap = 0;
   bool fit = false, wide = false;          // wide: some font fits the width
   double sizes[] = {10.0, 9.5, 9.0, 8.5, 8.0, 7.5, 7.0};
   for(n = g_nexp; n >= MathMin(2, g_nexp) && !fit; n--)
   for(int s = 0; s < ArraySize(sizes) && !fit; s++)
     {
      g_shown = n;
      fs = sizes[s];
      Font(fs, true);
      lab_w = 0;
      for(int e = 0; e < n; e++)
         lab_w = MathMax(lab_w, g_cv.TextWidth(IntegerToString(e + 1) + "  " + g_exp[e].name));
      lab_w = MathMin(lab_w, g_cv.TextWidth("8  Breakout Expert (123456789)")) + Px(12);
      int vw = g_cv.TextWidth("888d");
      for(int r = 0; r < n; r++)
         for(int c = 0; c < n; c++)
            vw = MathMax(vw, g_cv.TextWidth(Dur(g_cell[r][c])));
      cw  = vw + Px(10);
      ch  = (int)MathRound(g_cv.TextHeight("0") * 1.75);
      gap = Px(fs >= 9.0 ? 3 : 2);
      Font(fs);
      sw1 = g_cv.TextWidth("Positions") + Px(10);
      sw2 = g_cv.TextWidth("In market") + Px(10);
      int mw = g_cv.TextWidth("Net " + g_acc_cur);
      for(int e = 0; e < n; e++)
         mw = MathMax(mw, g_cv.TextWidth(Money(g_exp[e].net)));
      sw3  = mw + Px(10);
      sgap = Px(14);
      int grid_w = lab_w + n * (cw + gap) + sgap + sw1 + sw2 + sw3;
      if(grid_w + 2 * pad > avail_w)
         continue;
      wide = true;
      //--- the height must fit too: header, column heads, every row and the footer
      int pw = MathMax(grid_w + 2 * pad, Px(300));
      Font(MathMax(7.0, fs - 1.0));
      string probe[];
      int nlp = WrapText(OvNotes(), MathMin(pw, avail_w) - 2 * pad, probe);
      int lh  = (int)MathRound(g_cv.TextHeight("Ag") * 1.25);
      fit = (head_h + Px(8) + ch + n * (ch + gap) + Px(8) + nlp * lh + pad <= avail_h);
     }
   if(fit)
      n = g_shown;                          // the loop has already stepped past the size that fits
   else
      n = g_shown = g_nexp;
   if(!fit && wide)
     {
      g_status = "Make the chart taller to show the map";
      bool keep = g_ready;
      g_ready = false;
      Render();
      g_ready = keep;
      g_status = "";
      return;
     }
   int grid_w = lab_w + n * (cw + gap) + sgap + sw1 + sw2 + sw3;
   int w = MathMax(grid_w + 2 * pad, Px(300));
   if(grid_w + 2 * pad > avail_w)
     {
      g_status = "Widen the chart to show the map";
      bool keep = g_ready;
      g_ready = false;
      Render();
      g_ready = keep;
      g_status = "";
      return;
     }
   w = MathMin(w, avail_w);

   //--- footer notes, wrapped to the panel width
   Font(MathMax(7.0, fs - 1.0));
   string notes = OvNotes();
   string lines[];
   int line_h = (int)MathRound(g_cv.TextHeight("Ag") * 1.25);
   int nl = WrapText(notes, w - 2 * pad, lines);
   int col_head = ch;
   int need_h = head_h + Px(8) + col_head + n * (ch + gap) + Px(8) + nl * line_h + pad;
   if(need_h > avail_h)
     {
      g_status = "Make the chart taller to show the map";
      bool keep = g_ready;
      g_ready = false;
      Render();
      g_ready = keep;
      g_status = "";
      return;
     }
   int h = need_h;
   if(!PrepareCanvas(x0, y0, w, h))
      return;
   DrawFrame(w, h, head_h);
   Font(11, true);
   g_cv.TextOut(pad, Px(8), FitText(title, w - 3 * pad - btn), Argb(CLR_TITLE));
   Font(8.5);
   g_cv.TextOut(pad, Px(27), FitText(Subtitle(), w - 3 * pad - btn), Argb(CLR_MUTED));
   DrawButton(w - pad - btn, Px(8), btn, x0, y0);

   //--- column heads: Expert numbers, then the stats
   int gx = pad, gy = head_h + Px(8);
   Font(fs);
   for(int c = 0; c < n; c++)
      g_cv.TextOut(gx + lab_w + c * (cw + gap) + cw / 2, gy + col_head / 2, IntegerToString(c + 1), Argb(CLR_MUTED), TA_CENTER | TA_VCENTER);
   int sx = gx + lab_w + n * (cw + gap) + sgap;
   g_cv.TextOut(sx + sw1 - Px(4), gy + col_head / 2, "Positions", Argb(CLR_MUTED), TA_RIGHT | TA_VCENTER);
   g_cv.TextOut(sx + sw1 + sw2 - Px(4), gy + col_head / 2, "In market", Argb(CLR_MUTED), TA_RIGHT | TA_VCENTER);
   g_cv.TextOut(sx + sw1 + sw2 + sw3 - Px(4), gy + col_head / 2, "Net " + g_acc_cur, Argb(CLR_MUTED), TA_RIGHT | TA_VCENTER);
   gy += col_head;

   //--- one row per Expert
   for(int r = 0; r < n; r++)
     {
      int y = gy + r * (ch + gap);
      Font(fs, true);
      g_cv.TextOut(gx, y + ch / 2, RowLabel(r, lab_w - Px(8)), Argb(CLR_TEXT), TA_LEFT | TA_VCENTER);
      for(int c = 0; c < n; c++)
        {
         int x = gx + lab_w + c * (cw + gap);
         color fill = CellColor(g_cell[r][c]);
         FillRound(x, y, x + cw - 1, y + ch - 1, Px(3), fill);
         if(r == c)
            g_cv.Rectangle(x, y, x + cw - 1, y + ch - 1, Argb(CLR_BORDER));   // the diagonal is the Expert with itself
         string v = Dur(g_cell[r][c]);
         Font(fs, g_cell[r][c] > 0.0);
         g_cv.TextOut(x + cw / 2, y + ch / 2, v, Argb(g_cell[r][c] > 0.0 ? TextOn(fill) : CLR_FAINT), TA_CENTER | TA_VCENTER);
        }
      Font(fs);
      g_cv.TextOut(sx + sw1 - Px(4), y + ch / 2, IntegerToString(g_exp[r].positions), Argb(CLR_TEXT), TA_RIGHT | TA_VCENTER);
      g_cv.TextOut(sx + sw1 + sw2 - Px(4), y + ch / 2, Dur(g_exp[r].hours), Argb(CLR_TEXT), TA_RIGHT | TA_VCENTER);
      g_cv.TextOut(sx + sw1 + sw2 + sw3 - Px(4), y + ch / 2, Money(g_exp[r].net),
                   Argb(g_exp[r].net > 0.0 ? CLR_UP : (g_exp[r].net < 0.0 ? CLR_DOWN : CLR_TEXT)), TA_RIGHT | TA_VCENTER);
     }

   //--- footer
   Font(MathMax(7.0, fs - 1.0));
   int fy = gy + n * (ch + gap) + Px(8);
   for(int i = 0; i < nl && fy + line_h <= h - Px(4); i++)
     {
      g_cv.TextOut(pad, fy, lines[i], Argb(CLR_FAINT));
      fy += line_h;
     }
   g_cv.Update(true);
  }

//+------------------------------------------------------------------+
//| Writes the matrix to MQL5\Files                                  |
//+------------------------------------------------------------------+
void SaveCsv()
  {
   string file = "DEMETRA_ExpertOverlap_" + (InpView == OV_OPPOSITE ? "opposite" : "same") + ".csv";
   int h = FileOpen(file, FILE_WRITE | FILE_CSV | FILE_ANSI, ';');
   if(h == INVALID_HANDLE)
     {
      Print("Expert Overlap Map: the CSV file could not be created, error ", GetLastError());
      return;
     }
   FileWrite(h, "Row magic", "Row name", "Column magic", "Overlap hours", "Position pairs");
   for(int r = 0; r < g_nexp; r++)
      for(int c = 0; c < g_nexp; c++)
         FileWrite(h, g_exp[r].magic, g_exp[r].name, g_exp[c].magic, DoubleToString(g_cell[r][c], 4), g_pairs[r][c]);
   FileWrite(h, "");
   FileWrite(h, "Magic", "Name", "Positions", "Hours in market", "Net " + g_acc_cur);
   for(int e = 0; e < g_nexp; e++)
      FileWrite(h, g_exp[e].magic, g_exp[e].name, g_exp[e].positions, DoubleToString(g_exp[e].hours, 4), DoubleToString(g_exp[e].net, 2));
   FileClose(h);
   Print("Expert Overlap Map: saved MQL5\\Files\\", file);
  }

//+------------------------------------------------------------------+
//| Loads the data, draws, and saves the CSV once if asked           |
//+------------------------------------------------------------------+
bool g_csv_done = false;

void Refresh()
  {
   if(LoadMap())
     {
      g_ready = true;
      if(InpSaveCsv && !g_csv_done)
        {
         SaveCsv();
         g_csv_done = true;
        }
     }
   else
      g_tries++;
   Render();
  }

//+------------------------------------------------------------------+
//| Toggles the panel when the button is clicked                     |
//+------------------------------------------------------------------+
void HandleClick(const int x, const int y)
  {
   if(x >= g_btn_x1 && x <= g_btn_x2 && y >= g_btn_y1 && y <= g_btn_y2)
     {
      g_minimized = !g_minimized;
      Render();
     }
  }

//--- [EVENTS] event handlers of the indicator
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpMaxExperts < 2 || InpMaxExperts > OV_MAX)
      Print("Expert Overlap Map: Experts must be 2 to ", OV_MAX, ", using ", MathMax(2, MathMin(OV_MAX, InpMaxExperts)));
   if(InpDays < 0)
      Print("Expert Overlap Map: days must be 0 or more, showing the whole history");
   EventSetTimer(1);
   Refresh();
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   g_cv.Destroy();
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
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Timer: retries while loading, then refreshes once a minute       |
//+------------------------------------------------------------------+
void OnTimer()
  {
   static int seconds = 0;
   seconds++;
   if(!g_ready)
     {
      if(g_tries < 60 || seconds % 10 == 0)
         Refresh();
      return;
     }
   if(seconds % 60 == 0)
      Refresh();                           // new closed trades show up within a minute
  }

//+------------------------------------------------------------------+
//| Chart events: resize and the minimize button                     |
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id == CHARTEVENT_CHART_CHANGE)
      Render();
   else
      if(id == CHARTEVENT_CLICK)
         HandleClick((int)lparam, (int)dparam);
  }
//+------------------------------------------------------------------+

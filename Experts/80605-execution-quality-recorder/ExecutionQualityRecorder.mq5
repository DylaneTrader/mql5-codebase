//+------------------------------------------------------------------+
//|                                     ExecutionQualityRecorder.mq5 |
//|  Records every fill on the account and measures how it was       |
//|  executed: slippage against the requested price, spread at the   |
//|  fill and the execution delay. Panel, hourly heatmap, CSV log    |
//|  and a side-by-side comparison of brokers. It does not trade.    |
//+------------------------------------------------------------------+
#property copyright   "Webline Technologies (PVT) LTD"
#property link        "https://www.mql5.com/en/users/deamonshell99"
#property version     "1.00"
#property description "Records every fill on the account: requested vs filled price, slippage on entries and on stop-loss and take-profit exits, spread at the fill and execution delay."
#property description "Panel with an hour-by-hour slippage heatmap, a CSV log and a comparison of every broker that writes to the same common folder."
#property description "It does not trade. Attach it to any one chart of the account."

#include <Canvas\Canvas.mqh>
#include <Generic\HashSet.mqh>

//--- inputs
input group "Recording"
input int    InpHistoryDays  = 90;     // History to read at start, days (0 = all)
input long   InpMagic        = -1;     // Only this magic number (-1 = every trade)
input bool   InpCommonFolder = true;   // CSV in the common folder (lets brokers be compared)
input double InpAlertPoints  = 0;      // Alert when a new fill slips more than this, points (0 = off)
input group "Panel"
input bool   InpPanel        = true;   // Show the panel
input int    InpPanelX       = 12;     // Panel distance from the left edge, pixels
input int    InpPanelY       = 28;     // Panel distance from the top edge, pixels
input int    InpScale        = 100;    // Panel size, %

//--- fill types
#define K_MKT_IN   0
#define K_PEND_IN  1
#define K_SL       2
#define K_TP       3
#define K_OTHER    4
#define K_COUNT    5

const string KIND_NAME[K_COUNT] = {"Market entries", "Pending entries", "Stop-loss exits", "Take-profit exits", "Other exits"};
const string KIND_CODE[K_COUNT] = {"MKT_IN", "PEND_IN", "SL", "TP", "OTHER"};

//--- one recorded fill
struct SFill
  {
   long     msc;       // fill time, server time in milliseconds
   string   symbol;
   int      kind;      // K_*
   int      dir;       // +1 buy deal, -1 sell deal
   double   volume;
   double   req;       // requested price (0 = unknown)
   double   fill;      // filled price
   double   slip;      // points; positive = against the trader; EMPTY_VALUE = unknown
   double   money;     // account currency per 1.00 lot; positive = against the trader
   int      delay;     // milliseconds from request to fill, -1 = not measured
   double   spread;    // points at the moment of the fill, -1 = unknown
   ulong    deal;
   ulong    order;
   ulong    position;
   long     magic;
  };

//--- a light row from any broker's CSV, for the comparison table
struct SRow
  {
   int      broker;
   long     msc;
   string   nsym;
   int      kind;
   double   slip;
   double   spread;
  };

//--- totals for one table row
struct SAgg
  {
   int      n;
   int      nslip;
   double   sumSlip;
   int      against;
   double   worst;
   double   sumMoney;  // per 1.00 lot
   double   sumCost;   // per fill at its real volume, account currency
   int      nspread;
   double   sumSpread;
   int      ndelay;
   double   sumDelay;
  };

//--- clickable areas of the panel
struct SBtn
  {
   int      x1, y1, x2, y2;
   int      action;    // 0..3 period, 10 previous symbol, 11 next symbol, 100+i symbol i
  };

SFill          g_fills[];
CHashSet<ulong> g_seen;
SRow           g_rows[];
string         g_brokers[];
string         g_server = "";
string         g_folder = "ExecutionQuality";
int            g_fileFlag = 0;
datetime       g_lastBrokerLoad = 0;
bool           g_initialScanDone = false;
bool           g_accountReady = false;
bool           g_scanNow = false;
datetime       g_scanFrom = 0;
ulong          g_lastScanMs = 0;

int            g_period = 2;          // 0 today, 1 7 days, 2 30 days, 3 all
int            g_symIdx = -1;         // -1 = all symbols
string         g_syms[];
SAgg           g_agg[K_COUNT + 1];
double         g_hourSum[24];         // one symbol: slippage points by server hour
int            g_hourN[24];
int            g_hourAgainst[24];     // all symbols: fills against the trader by server hour
SAgg           g_symAgg[];            // all symbols: one row per symbol, same order as g_syms
bool           g_autoSelected = false;
SBtn           g_btns[];

CCanvas        g_cv;
bool           g_panelOk = false;
double         g_s = 1.0;
double         g_dpi = 1.0;
const string   PANEL = "EQR_panel";
const int      PW = 640;             // panel width before scaling
int            g_ph = 0;              // panel height before scaling

//--- palette
const color C_BG     = C'15,19,28';
const color C_CARD   = C'24,30,44';
const color C_LINE   = C'44,52,72';
const color C_INK    = C'232,236,243';
const color C_MUTED  = C'139,150,170';
const color C_GOLD   = C'245,184,46';
const color C_GOOD   = C'60,194,154';
const color C_BAD    = C'226,86,110';
const color C_AMBER  = C'240,150,60';
const color C_EMPTY  = C'34,41,58';

//+------------------------------------------------------------------+
//| File name from a server name: letters, digits, '-', '_' and '.'  |
//+------------------------------------------------------------------+
string Sanitize(const string s)
  {
   string out = "";
   for(int i = 0; i < StringLen(s); i++)
     {
      ushort ch = StringGetCharacter(s, i);
      bool ok = (ch >= '0' && ch <= '9') || (ch >= 'A' && ch <= 'Z') || (ch >= 'a' && ch <= 'z') || ch == '-' || ch == '_' || ch == '.';
      out += ok ? ShortToString(ch) : "_";
     }
   return out == "" ? "unknown" : out;
  }

//+------------------------------------------------------------------+
//| Symbol name without the broker's suffix, so the same market can  |
//| be compared across brokers                                       |
//+------------------------------------------------------------------+
string NormSym(const string s)
  {
   string up = s;
   StringToUpper(up);
   string core = "";
   for(int i = 0; i < StringLen(up); i++)
     {
      ushort ch = StringGetCharacter(up, i);
      if((ch >= '0' && ch <= '9') || (ch >= 'A' && ch <= 'Z'))
         core += ShortToString(ch);
      else
         break;
     }
   if(StringLen(core) >= 6)
     {
      bool letters = true;
      for(int i = 0; i < 6; i++)
        {
         ushort ch = StringGetCharacter(core, i);
         if(ch < 'A' || ch > 'Z')
            letters = false;
        }
      if(letters)
         return StringSubstr(core, 0, 6);
     }
   return core;
  }

//+------------------------------------------------------------------+
//| Fill type from its code in the CSV                               |
//+------------------------------------------------------------------+
int KindFromCode(const string code)
  {
   for(int k = 0; k < K_COUNT; k++)
      if(KIND_CODE[k] == code)
         return k;
   return K_OTHER;
  }

//+------------------------------------------------------------------+
//| Add one fill to the list in memory                               |
//+------------------------------------------------------------------+
void PushFill(const SFill &f)
  {
   int n = ArraySize(g_fills);
   ArrayResize(g_fills, n + 1, 512);
   g_fills[n] = f;
  }

//+------------------------------------------------------------------+
//| Last quote at or before a moment in milliseconds; false when no  |
//| tick is found                                                    |
//+------------------------------------------------------------------+
bool QuoteAt(const string symbol, const long msc, double &bid, double &ask)
  {
   MqlTick ticks[];
   int n = CopyTicksRange(symbol, ticks, COPY_TICKS_INFO, (ulong)MathMax(0, msc - 10000), (ulong)msc);
   for(int i = n - 1; i >= 0; i--)
      if(ticks[i].bid > 0 && ticks[i].ask > 0)
        {
         bid = ticks[i].bid;
         ask = ticks[i].ask;
         return true;
        }
   return false;
  }

//+------------------------------------------------------------------+
//| Turn one deal of the history into a fill record                  |
//+------------------------------------------------------------------+
bool BuildFill(const ulong ticket, SFill &f)
  {
   ENUM_DEAL_TYPE type = (ENUM_DEAL_TYPE)HistoryDealGetInteger(ticket, DEAL_TYPE);
   if(type != DEAL_TYPE_BUY && type != DEAL_TYPE_SELL)
      return false;
   ENUM_DEAL_ENTRY entry = (ENUM_DEAL_ENTRY)HistoryDealGetInteger(ticket, DEAL_ENTRY);
   if(entry == DEAL_ENTRY_OUT_BY)
      return false;
   long magic = HistoryDealGetInteger(ticket, DEAL_MAGIC);
   if(InpMagic >= 0 && magic != InpMagic)
      return false;

   f.symbol   = HistoryDealGetString(ticket, DEAL_SYMBOL);
   f.msc      = HistoryDealGetInteger(ticket, DEAL_TIME_MSC);
   f.dir      = type == DEAL_TYPE_BUY ? 1 : -1;
   f.volume   = HistoryDealGetDouble(ticket, DEAL_VOLUME);
   f.fill     = HistoryDealGetDouble(ticket, DEAL_PRICE);
   f.deal     = ticket;
   f.order    = (ulong)HistoryDealGetInteger(ticket, DEAL_ORDER);
   f.position = (ulong)HistoryDealGetInteger(ticket, DEAL_POSITION_ID);
   f.magic    = magic;
   f.req      = 0;
   f.delay    = -1;
   f.spread   = -1;
   ENUM_DEAL_REASON reason = (ENUM_DEAL_REASON)HistoryDealGetInteger(ticket, DEAL_REASON);

//--- the order behind the deal: its type, its price and when it was sent
   bool haveOrder = f.order > 0 && (ulong)HistoryOrderGetInteger(f.order, ORDER_TICKET) == f.order;
   if(!haveOrder && f.order > 0)
      haveOrder = HistoryOrderSelect(f.order);
   ENUM_ORDER_TYPE otype = ORDER_TYPE_BUY;
   double oprice = 0, ostoplimit = 0;
   long   osetup = 0;
   if(haveOrder)
     {
      otype      = (ENUM_ORDER_TYPE)HistoryOrderGetInteger(f.order, ORDER_TYPE);
      oprice     = HistoryOrderGetDouble(f.order, ORDER_PRICE_OPEN);
      ostoplimit = HistoryOrderGetDouble(f.order, ORDER_PRICE_STOPLIMIT);
      osetup     = HistoryOrderGetInteger(f.order, ORDER_TIME_SETUP_MSC);
     }
   bool pending = haveOrder && otype >= ORDER_TYPE_BUY_LIMIT && otype <= ORDER_TYPE_SELL_STOP_LIMIT;
   bool sentByTrader = reason == DEAL_REASON_CLIENT || reason == DEAL_REASON_EXPERT ||
                       reason == DEAL_REASON_MOBILE || reason == DEAL_REASON_WEB;
   double bid = 0, ask = 0;

   if(entry == DEAL_ENTRY_IN)
     {
      if(pending)
        {
         f.kind = K_PEND_IN;
         bool stopLimit = otype == ORDER_TYPE_BUY_STOP_LIMIT || otype == ORDER_TYPE_SELL_STOP_LIMIT;
         f.req = stopLimit && ostoplimit > 0 ? ostoplimit : oprice;
        }
      else
        {
         f.kind = K_MKT_IN;
         f.req = oprice;
         if(f.req <= 0 && osetup > 0 && QuoteAt(f.symbol, osetup, bid, ask))
            f.req = f.dir > 0 ? ask : bid;
         if(sentByTrader && osetup > 0)
            f.delay = (int)(f.msc - osetup);
        }
     }
   else
     {
      if(reason == DEAL_REASON_SL)
        {
         f.kind = K_SL;
         f.req = HistoryDealGetDouble(ticket, DEAL_SL);
         if(f.req <= 0)
            f.req = oprice;
        }
      else
         if(reason == DEAL_REASON_TP)
           {
            f.kind = K_TP;
            f.req = HistoryDealGetDouble(ticket, DEAL_TP);
            if(f.req <= 0)
               f.req = oprice;
           }
         else
           {
            f.kind = K_OTHER;
            f.req = oprice;
            if(f.req <= 0 && osetup > 0 && QuoteAt(f.symbol, osetup, bid, ask))
               f.req = f.dir > 0 ? ask : bid;
            if(sentByTrader && !pending && osetup > 0)
               f.delay = (int)(f.msc - osetup);
           }
     }
   if(f.delay < 0 || f.delay > 120000)
      f.delay = -1;

//--- slippage: positive when the fill is worse for the trader than the price asked for
   double point = SymbolInfoDouble(f.symbol, SYMBOL_POINT);
   if(f.req > 0 && point > 0)
     {
      double against = f.dir > 0 ? f.fill - f.req : f.req - f.fill;
      f.slip = MathRound(against / point * 10.0) / 10.0;
      double tickSize  = SymbolInfoDouble(f.symbol, SYMBOL_TRADE_TICK_SIZE);
      double tickValue = SymbolInfoDouble(f.symbol, SYMBOL_TRADE_TICK_VALUE);
      f.money = tickSize > 0 ? against / tickSize * tickValue : 0;
     }
   else
     {
      f.slip = EMPTY_VALUE;
      f.money = 0;
     }
//--- spread at the moment of the fill
   if(point > 0 && QuoteAt(f.symbol, f.msc, bid, ask))
      f.spread = MathRound((ask - bid) / point * 10.0) / 10.0;
   return true;
  }

//+------------------------------------------------------------------+
//| Path of a server's CSV log                                       |
//+------------------------------------------------------------------+
string CsvPath(const string server)
  {
   return g_folder + "\\" + Sanitize(server) + ".csv";
  }

//+------------------------------------------------------------------+
//| One fill as a line of the CSV log                                |
//+------------------------------------------------------------------+
string CsvLine(const SFill &f)
  {
   long sd = 0;
   int digits = SymbolInfoInteger(f.symbol, SYMBOL_DIGITS, sd) ? (int)sd : 5;
   string t = TimeToString((datetime)(f.msc / 1000), TIME_DATE | TIME_SECONDS) + StringFormat(".%03d", (int)(f.msc % 1000));
   return StringFormat("%s,%I64d,%s,%s,%s,%s,%s,%s,%s,%s,%s,%d,%s,%I64u,%I64u,%I64u,%I64d",
                       t, f.msc, g_server, f.symbol, KIND_CODE[f.kind], f.dir > 0 ? "BUY" : "SELL",
                       DoubleToString(f.volume, 2), DoubleToString(f.req, digits), DoubleToString(f.fill, digits),
                       f.slip == EMPTY_VALUE ? "" : DoubleToString(f.slip, 1), DoubleToString(f.money, 2), f.delay,
                       f.spread < 0 ? "" : DoubleToString(f.spread, 1), f.deal, f.order, f.position, f.magic);
  }

//+------------------------------------------------------------------+
//| Append new fills to this server's CSV log                        |
//+------------------------------------------------------------------+
void AppendCsv(const SFill &batch[])
  {
   int n = ArraySize(batch);
   if(n == 0)
      return;
   int h = FileOpen(CsvPath(g_server), FILE_READ | FILE_WRITE | FILE_TXT | FILE_ANSI | FILE_SHARE_READ | FILE_SHARE_WRITE | g_fileFlag);
   if(h == INVALID_HANDLE)
     {
      Print("Execution Quality Recorder: cannot write ", CsvPath(g_server), ", error ", GetLastError());
      return;
     }
   if(FileSize(h) == 0)
      FileWriteString(h, "time,time_msc,server,symbol,type,side,volume,requested,filled,slippage_points,slippage_per_lot,delay_ms,spread_points,deal,order,position,magic\r\n");
   FileSeek(h, 0, SEEK_END);
   for(int i = 0; i < n; i++)
      FileWriteString(h, CsvLine(batch[i]) + "\r\n");
   FileClose(h);
  }

//+------------------------------------------------------------------+
//| Read this server's own CSV back, so earlier fills count after a  |
//| restart                                                          |
//+------------------------------------------------------------------+
void LoadOwnCsv()
  {
   int h = FileOpen(CsvPath(g_server), FILE_READ | FILE_TXT | FILE_ANSI | FILE_SHARE_READ | FILE_SHARE_WRITE | g_fileFlag);
   if(h == INVALID_HANDLE)
      return;
   while(!FileIsEnding(h))
     {
      string line = FileReadString(h);
      string p[];
      if(StringSplit(line, ',', p) != 17 || p[0] == "time")
         continue;
      SFill f;
      f.msc      = StringToInteger(p[1]);
      f.symbol   = p[3];
      f.kind     = KindFromCode(p[4]);
      f.dir      = p[5] == "BUY" ? 1 : -1;
      f.volume   = StringToDouble(p[6]);
      f.req      = StringToDouble(p[7]);
      f.fill     = StringToDouble(p[8]);
      f.slip     = p[9] == "" ? EMPTY_VALUE : StringToDouble(p[9]);
      f.money    = StringToDouble(p[10]);
      f.delay    = (int)StringToInteger(p[11]);
      f.spread   = p[12] == "" ? -1 : StringToDouble(p[12]);
      f.deal     = (ulong)StringToInteger(p[13]);
      f.order    = (ulong)StringToInteger(p[14]);
      f.position = (ulong)StringToInteger(p[15]);
      f.magic    = StringToInteger(p[16]);
      if(g_seen.Contains(f.deal))
         continue;
      g_seen.Add(f.deal);
      PushFill(f);
     }
   FileClose(h);
  }

//+------------------------------------------------------------------+
//| Read every broker's CSV in the folder for the comparison table   |
//+------------------------------------------------------------------+
void LoadBrokers()
  {
   ArrayResize(g_rows, 0);
   ArrayResize(g_brokers, 0);
   string name;
   long find = FileFindFirst(g_folder + "\\*.csv", name, g_fileFlag);
   if(find == INVALID_HANDLE)
      return;
   do
     {
      int h = FileOpen(g_folder + "\\" + name, FILE_READ | FILE_TXT | FILE_ANSI | FILE_SHARE_READ | FILE_SHARE_WRITE | g_fileFlag);
      if(h == INVALID_HANDLE)
         continue;
      int b = ArraySize(g_brokers);
      ArrayResize(g_brokers, b + 1);
      g_brokers[b] = StringSubstr(name, 0, StringLen(name) - 4);
      while(!FileIsEnding(h))
        {
         string line = FileReadString(h);
         string p[];
         if(StringSplit(line, ',', p) != 17 || p[0] == "time")
            continue;
         if(p[2] != "")
            g_brokers[b] = p[2];
         SRow r;
         r.broker = b;
         r.msc    = StringToInteger(p[1]);
         r.nsym   = NormSym(p[3]);
         r.kind   = KindFromCode(p[4]);
         r.slip   = p[9] == "" ? EMPTY_VALUE : StringToDouble(p[9]);
         r.spread = p[12] == "" ? -1 : StringToDouble(p[12]);
         int n = ArraySize(g_rows);
         ArrayResize(g_rows, n + 1, 1024);
         g_rows[n] = r;
        }
      FileClose(h);
     }
   while(FileFindNext(find, name));
   FileFindClose(find);
   g_lastBrokerLoad = TimeCurrent();
  }

//+------------------------------------------------------------------+
//| Record the deals of the account history from a date on; returns  |
//| the number of new fills                                          |
//+------------------------------------------------------------------+
int ScanHistory(const datetime from, const bool live)
  {
   datetime selectFrom = from > 30 * 86400 ? from - 30 * 86400 : 0;   // pending orders may be older than their fills
   if(!HistorySelect(selectFrom, TimeCurrent() + 86400))
      return 0;
   SFill batch[];
   int total = HistoryDealsTotal();
   for(int i = 0; i < total; i++)
     {
      ulong ticket = HistoryDealGetTicket(i);
      if(ticket == 0 || g_seen.Contains(ticket))
         continue;
      if((datetime)HistoryDealGetInteger(ticket, DEAL_TIME) < from)
         continue;
      SFill f;
      bool ok = BuildFill(ticket, f);
      g_seen.Add(ticket);
      if(!ok)
         continue;
      PushFill(f);
      int n = ArraySize(batch);
      ArrayResize(batch, n + 1, 64);
      batch[n] = f;
      if(live && InpAlertPoints > 0 && f.slip != EMPTY_VALUE && f.slip > InpAlertPoints)
         Alert(StringFormat("Execution Quality Recorder: %s %s %s slipped %.1f points (asked %s, filled %s)",
                            f.symbol, KIND_NAME[f.kind], f.dir > 0 ? "buy" : "sell", f.slip,
                            DoubleToString(f.req, (int)SymbolInfoInteger(f.symbol, SYMBOL_DIGITS)),
                            DoubleToString(f.fill, (int)SymbolInfoInteger(f.symbol, SYMBOL_DIGITS))));
     }
   AppendCsv(batch);
   return ArraySize(batch);
  }

//+------------------------------------------------------------------+
//| Sorted list of the symbols with fills, keeping the selected one  |
//+------------------------------------------------------------------+
void SyncSymbols()
  {
   string selected = g_symIdx >= 0 && g_symIdx < ArraySize(g_syms) ? g_syms[g_symIdx] : "";
   ArrayResize(g_syms, 0);
   for(int i = 0; i < ArraySize(g_fills); i++)
     {
      bool found = false;
      for(int j = 0; j < ArraySize(g_syms); j++)
         if(g_syms[j] == g_fills[i].symbol)
           {
            found = true;
            break;
           }
      if(!found)
        {
         int n = ArraySize(g_syms);
         ArrayResize(g_syms, n + 1);
         g_syms[n] = g_fills[i].symbol;
        }
     }
   for(int i = 1; i < ArraySize(g_syms); i++)          // alphabetical
      for(int j = i; j > 0 && StringCompare(g_syms[j - 1], g_syms[j]) > 0; j--)
        {
         string t = g_syms[j];
         g_syms[j] = g_syms[j - 1];
         g_syms[j - 1] = t;
        }
   g_symIdx = -1;                                     // keep the symbol that was selected
   for(int i = 0; i < ArraySize(g_syms) && selected != ""; i++)
      if(g_syms[i] == selected)
         g_symIdx = i;
  }

//+------------------------------------------------------------------+
//| Start of the selected period                                     |
//+------------------------------------------------------------------+
datetime PeriodStart()
  {
   datetime now = TimeCurrent();
   if(g_period == 0)
      return now - now % 86400;
   if(g_period == 1)
      return now - 7 * 86400;
   if(g_period == 2)
      return now - 30 * 86400;
   return 0;
  }

//+------------------------------------------------------------------+
//| Name of the selected period                                      |
//+------------------------------------------------------------------+
string PeriodName()
  {
   string names[4] = {"today", "last 7 days", "last 30 days", "all recorded"};
   return names[g_period];
  }

//+------------------------------------------------------------------+
//| Selected symbol, empty for all symbols                           |
//+------------------------------------------------------------------+
string SelectedSymbol()
  {
   return g_symIdx < 0 ? "" : g_syms[g_symIdx];
  }

//+------------------------------------------------------------------+
//| Add one fill to the totals of a table row                        |
//+------------------------------------------------------------------+
void AddTo(SAgg &a, const SFill &f)
  {
   a.n++;
   if(f.slip != EMPTY_VALUE)
     {
      if(a.nslip == 0 || f.slip > a.worst)
         a.worst = f.slip;
      a.nslip++;
      a.sumSlip += f.slip;
      a.sumMoney += f.money;
      a.sumCost += f.money * f.volume;
      if(f.slip > 0)
         a.against++;
     }
   if(f.spread >= 0)
     {
      a.nspread++;
      a.sumSpread += f.spread;
     }
   if(f.delay >= 0)
     {
      a.ndelay++;
      a.sumDelay += f.delay;
     }
  }

//+------------------------------------------------------------------+
//| Position of a symbol in the symbol list, -1 when it is not there |
//+------------------------------------------------------------------+
int SymIndex(const string symbol)
  {
   for(int j = 0; j < ArraySize(g_syms); j++)
      if(g_syms[j] == symbol)
         return j;
   return -1;
  }

//+------------------------------------------------------------------+
//| Totals for the selected period and symbol                        |
//+------------------------------------------------------------------+
void Compute()
  {
   for(int k = 0; k <= K_COUNT; k++)
      ZeroMemory(g_agg[k]);
   ArrayInitialize(g_hourSum, 0);
   ArrayInitialize(g_hourN, 0);
   ArrayInitialize(g_hourAgainst, 0);
   ArrayResize(g_symAgg, ArraySize(g_syms));
   for(int j = 0; j < ArraySize(g_symAgg); j++)
      ZeroMemory(g_symAgg[j]);
   long fromMsc = (long)PeriodStart() * 1000;
   string sym = SelectedSymbol();
   for(int i = 0; i < ArraySize(g_fills); i++)
     {
      if(g_fills[i].msc < fromMsc)
         continue;
      if(sym != "" && g_fills[i].symbol != sym)
         continue;
      AddTo(g_agg[g_fills[i].kind], g_fills[i]);
      AddTo(g_agg[K_COUNT], g_fills[i]);
      if(sym == "")
        {
         int j = SymIndex(g_fills[i].symbol);
         if(j >= 0)
            AddTo(g_symAgg[j], g_fills[i]);
        }
      if(g_fills[i].slip != EMPTY_VALUE)
        {
         int hour = (int)((g_fills[i].msc / 1000) % 86400 / 3600);
         g_hourSum[hour] += g_fills[i].slip;
         g_hourN[hour]++;
         if(g_fills[i].slip > 0)
            g_hourAgainst[hour]++;
        }
     }
  }

//+------------------------------------------------------------------+
//| Symbols with fills in the period, most fills first               |
//+------------------------------------------------------------------+
int SymbolsByFills(int &order[])
  {
   ArrayResize(order, 0);
   for(int j = 0; j < ArraySize(g_symAgg); j++)
     {
      if(g_symAgg[j].n == 0)
         continue;
      int n = ArraySize(order);
      ArrayResize(order, n + 1);
      order[n] = j;
      for(int p = n; p > 0 && g_symAgg[order[p - 1]].n < g_symAgg[order[p]].n; p--)
        {
         int t = order[p];
         order[p] = order[p - 1];
         order[p - 1] = t;
        }
     }
   return ArraySize(order);
  }

//+------------------------------------------------------------------+
//| The one market the broker table compares: the selected symbol,   |
//| else the chart's symbol when it has fills in the period, else    |
//| the symbol with the most fills                                   |
//+------------------------------------------------------------------+
string CompareMarket()
  {
   if(g_symIdx >= 0)
      return NormSym(g_syms[g_symIdx]);
   int j = SymIndex(_Symbol);
   if(j >= 0 && j < ArraySize(g_symAgg) && g_symAgg[j].n > 0)
      return NormSym(_Symbol);
   int order[];
   if(SymbolsByFills(order) > 0)
      return NormSym(g_syms[order[0]]);
   return NormSym(_Symbol);
  }

//+------------------------------------------------------------------+
//| Pixels at the chosen panel size                                  |
//+------------------------------------------------------------------+
int Sx(const double v)
  {
   return (int)MathRound(v * g_s);
  }

//+------------------------------------------------------------------+
//| Colour with transparency for the canvas                          |
//+------------------------------------------------------------------+
uint Ac(const color c, const uchar alpha = 255)
  {
   return ColorToARGB(c, alpha);
  }

//+------------------------------------------------------------------+
//| Blend of two colours, t from 0 to 1                              |
//+------------------------------------------------------------------+
color Mix(const color a, const color b, const double t)
  {
   double k = MathMax(0.0, MathMin(1.0, t));
   int r  = (int)MathRound((a & 255) * (1 - k) + (b & 255) * k);
   int g  = (int)MathRound(((a >> 8) & 255) * (1 - k) + ((b >> 8) & 255) * k);
   int bl = (int)MathRound(((a >> 16) & 255) * (1 - k) + ((b >> 16) & 255) * k);
   return (color)(r | (g << 8) | (bl << 16));
  }

//+------------------------------------------------------------------+
//| Filled rectangle with rounded corners                            |
//+------------------------------------------------------------------+
void Box(CCanvas &c, const int x, const int y, const int w, const int h, const int radius, const color col)
  {
   if(w <= 0 || h <= 0)
      return;
   int r = MathMin(radius, MathMin(w, h) / 2);
   uint fill = Ac(col);
   if(r < 2)
     {
      c.FillRectangle(x, y, x + w - 1, y + h - 1, fill);
      return;
     }
   c.FillRectangle(x + r, y, x + w - 1 - r, y + h - 1, fill);
   c.FillRectangle(x, y + r, x + w - 1, y + h - 1 - r, fill);
   c.FillCircle(x + r, y + r, r, fill);
   c.FillCircle(x + w - 1 - r, y + r, r, fill);
   c.FillCircle(x + r, y + h - 1 - r, r, fill);
   c.FillCircle(x + w - 1 - r, y + h - 1 - r, r, fill);
  }

//+------------------------------------------------------------------+
//| Text in Segoe UI, size in tenths of a point                      |
//+------------------------------------------------------------------+
void Txt(CCanvas &c, const int x, const int y, const string text, const color col, const int size10,
         const bool bold = false, const uint align = TA_LEFT | TA_TOP)
  {
   c.FontSet("Segoe UI", -MathMax(60, (int)MathRound(size10 * g_s / g_dpi)), bold ? FW_SEMIBOLD : FW_NORMAL);
   c.TextOut(x, y, text, Ac(col), align);
  }

//+------------------------------------------------------------------+
//| Register a clickable area of the panel                           |
//+------------------------------------------------------------------+
void AddBtn(const int x1, const int y1, const int x2, const int y2, const int action)
  {
   int n = ArraySize(g_btns);
   ArrayResize(g_btns, n + 1);
   g_btns[n].x1 = x1;
   g_btns[n].y1 = y1;
   g_btns[n].x2 = x2;
   g_btns[n].y2 = y2;
   g_btns[n].action = action;
  }

//+------------------------------------------------------------------+
//| Green for a fill at or better than asked, amber for one against  |
//| the trader                                                       |
//+------------------------------------------------------------------+
color SlipColor(const double v)
  {
   if(v <= 0.05)
      return C_GOOD;
   return C_AMBER;
  }

//+------------------------------------------------------------------+
//| Points with their sign and one decimal                           |
//+------------------------------------------------------------------+
string Pts(const double v)
  {
   if(MathAbs(v) < 0.05)
      return "0.0";
   return (v > 0 ? "+" : "") + DoubleToString(v, 1);
  }

//+------------------------------------------------------------------+
//| Money with its sign in words                                     |
//+------------------------------------------------------------------+
string Money(const double v, const string ccy)
  {
   if(MathAbs(v) < 0.005)
      return "0.00 " + ccy;
   return DoubleToString(MathAbs(v), 2) + " " + ccy + (v > 0 ? " against you" : " in your favour");
  }

//+------------------------------------------------------------------+
//| One row of the table. Points only when the row is one symbol     |
//| (points of different symbols are not added up); fills, share     |
//| against you and delay can always be combined                     |
//+------------------------------------------------------------------+
void AggRow(CCanvas &c, const int &col[], const int y, const SAgg &a, const string label, const bool total, const bool points)
  {
   color ink = C_INK;
   Txt(c, col[0], y, label, total ? C_GOLD : ink, 90, total);
   Txt(c, col[1], y, IntegerToString(a.n), ink, 90, total, TA_RIGHT | TA_TOP);
   if(a.nslip > 0)
     {
      if(points)
        {
         double avg = a.sumSlip / a.nslip;
         Txt(c, col[2], y, Pts(avg), SlipColor(avg), 90, true, TA_RIGHT | TA_TOP);
         Txt(c, col[4], y, Pts(a.worst), SlipColor(a.worst), 90, total, TA_RIGHT | TA_TOP);
        }
      Txt(c, col[3], y, DoubleToString(100.0 * a.against / a.nslip, 0) + "%", ink, 90, total, TA_RIGHT | TA_TOP);
     }
   else
      for(int i = 2; i <= 4; i++)
         if(points || i == 3)
            Txt(c, col[i], y, "-", C_MUTED, 90, false, TA_RIGHT | TA_TOP);
   if(points)
      Txt(c, col[5], y, a.nspread > 0 ? DoubleToString(a.sumSpread / a.nspread, 1) : "-", a.nspread > 0 ? ink : C_MUTED, 90, total, TA_RIGHT | TA_TOP);
   Txt(c, col[6], y, a.ndelay > 0 ? DoubleToString(a.sumDelay / a.ndelay, 0) + " ms" : "-", a.ndelay > 0 ? ink : C_MUTED, 90, total, TA_RIGHT | TA_TOP);
  }

//+------------------------------------------------------------------+
//| The whole panel, drawn into any canvas of width Sx(PW) and       |
//| height Sx(g_ph)                                                  |
//+------------------------------------------------------------------+
void DrawPanel(CCanvas &c)
  {
   ArrayResize(g_btns, 0);
   int W = Sx(PW), H = Sx(g_ph);
   c.Erase(Ac(C_BG, 0));
   Box(c, 0, 0, W, H, Sx(12), C_BG);
   int pad = Sx(16);
   int y = Sx(14);

//--- header
   c.FillRectangle(pad, y + Sx(4), pad + Sx(3), y + Sx(21), Ac(C_GOLD));
   Txt(c, pad + Sx(12), y, "EXECUTION QUALITY", C_INK, 135, true);
   Txt(c, W - pad, y + Sx(3), g_server == "" ? "waiting for the account" : g_server, C_MUTED, 88, false, TA_RIGHT | TA_TOP);
   y += Sx(34);

//--- period chips and symbol selector
   string chips[4] = {"TODAY", "7 DAYS", "30 DAYS", "ALL"};
   int cx = pad;
   for(int i = 0; i < 4; i++)
     {
      c.FontSet("Segoe UI", -MathMax(60, (int)MathRound(82 * g_s / g_dpi)), FW_SEMIBOLD);
      int cw = c.TextWidth(chips[i]) + Sx(20);
      bool on = i == g_period;
      Box(c, cx, y, cw, Sx(24), Sx(12), on ? C_GOLD : C_CARD);
      Txt(c, cx + cw / 2, y + Sx(12), chips[i], on ? C_BG : C_MUTED, 82, true, TA_CENTER | TA_VCENTER);
      AddBtn(cx, y, cx + cw, y + Sx(24), i);
      cx += cw + Sx(6);
     }
   string sym = g_symIdx < 0 ? "ALL SYMBOLS" : g_syms[g_symIdx];
   int selW = Sx(190), selX = W - pad - selW;
   Box(c, selX, y, selW, Sx(24), Sx(12), C_CARD);
   Txt(c, selX + Sx(14), y + Sx(12), "<", C_GOLD, 100, true, TA_CENTER | TA_VCENTER);
   Txt(c, selX + selW - Sx(14), y + Sx(12), ">", C_GOLD, 100, true, TA_CENTER | TA_VCENTER);
   Txt(c, selX + selW / 2, y + Sx(12), sym, C_INK, 88, true, TA_CENTER | TA_VCENTER);
   AddBtn(selX, y, selX + Sx(40), y + Sx(24), 10);
   AddBtn(selX + selW - Sx(40), y, selX + selW, y + Sx(24), 11);
   y += Sx(38);

//--- table
   int col[7];
   col[0] = pad + Sx(8);
   col[1] = pad + Sx(206);
   col[2] = pad + Sx(282);
   col[3] = pad + Sx(352);
   col[4] = pad + Sx(422);
   col[5] = pad + Sx(500);
   col[6] = W - pad - Sx(8);
   bool allMode = g_symIdx < 0;
   string heads[7] = {"FILL TYPE", "FILLS", "AVG SLIP", "AGAINST", "WORST", "SPREAD", "DELAY"};
   if(allMode)
      heads[0] = "SYMBOL";
   Box(c, pad, y, W - 2 * pad, Sx(26 + 26 * (K_COUNT + 1) + 8), Sx(8), C_CARD);
   y += Sx(7);
   for(int i = 0; i < 7; i++)
      Txt(c, col[i], y, heads[i], C_MUTED, 76, true, i == 0 ? TA_LEFT | TA_TOP : TA_RIGHT | TA_TOP);
   y += Sx(22);
   if(allMode)
     {
      //--- one row per symbol (each in its own points), the busiest first; a click opens the symbol
      int order[];
      int ns = SymbolsByFills(order);
      int direct = ns > K_COUNT ? K_COUNT - 1 : ns;
      for(int r = 0; r < K_COUNT; r++)
        {
         if(r < direct)
           {
            int j = order[r];
            AggRow(c, col, y, g_symAgg[j], g_syms[j], false, true);
            c.FontSet("Segoe UI", -MathMax(60, (int)MathRound(90 * g_s / g_dpi)), FW_NORMAL);
            Txt(c, col[0] + c.TextWidth(g_syms[j]) + Sx(6), y, ">", C_GOLD, 90, true);
            AddBtn(pad, y - Sx(4), W - pad, y + Sx(22), 100 + j);
           }
         else
            if(r == direct && ns > direct)
              {
               //--- the rest, folded into one row with the numbers that can be added up
               SAgg rest;
               ZeroMemory(rest);
               for(int q = direct; q < ns; q++)
                 {
                  SAgg s = g_symAgg[order[q]];
                  rest.n += s.n;
                  rest.nslip += s.nslip;
                  rest.against += s.against;
                  rest.ndelay += s.ndelay;
                  rest.sumDelay += s.sumDelay;
                 }
               AggRow(c, col, y, rest, IntegerToString(ns - direct) + " more symbols (use < >)", false, false);
              }
            else
               if(r == 0 && ns == 0)
                  Txt(c, col[0], y, g_initialScanDone ? "No fills in this period." : "Reading the account history...", C_MUTED, 90);
         y += Sx(26);
        }
     }
   else
      for(int k = 0; k < K_COUNT; k++)
        {
         AggRow(c, col, y, g_agg[k], KIND_NAME[k], false, true);
         y += Sx(26);
        }
   c.FillRectangle(pad + Sx(8), y - Sx(2), W - pad - Sx(8), y - Sx(2), Ac(C_LINE));
   y += Sx(3);
   AggRow(c, col, y, g_agg[K_COUNT], allMode ? "All symbols" : "All fills", true, !allMode);
   y += Sx(26);
   y += Sx(10);

//--- what slippage cost in money, at the real volume of every fill
   SAgg all = g_agg[K_COUNT];
   string ccy = AccountInfoString(ACCOUNT_CURRENCY);
   string line1, line2;
   if(all.nslip > 0)
     {
      line1 = "Slippage cost, " + PeriodName() + ": " + Money(all.sumCost, ccy) + " at your volumes";
      if(allMode)
         line1 += ", all symbols.";
      else
         line1 += " (average " + DoubleToString(all.sumMoney / all.nslip, 2) + " " + ccy + " per 1.00 lot per fill).";
      line2 = allMode ? "Each symbol in its own points, positive = against you. Click a symbol for its fill types and hours."
                      : "Slippage, worst fill and spread in points of " + g_syms[g_symIdx] + ", positive = against you.";
     }
   else
     {
      line1 = g_initialScanDone ? "No fills recorded for " + PeriodName() + " yet." : "Reading the account history...";
      line2 = "Fills from any EA or manual trade are recorded as they happen.";
     }
   Txt(c, pad + Sx(2), y, line1, C_INK, 82);
   Txt(c, pad + Sx(2), y + Sx(17), line2, C_MUTED, 76);
   y += Sx(40);

//--- hourly heatmap: one symbol shows its average slippage in points, all symbols the share of fills against you
   Txt(c, pad + Sx(2), y, allMode ? "SHARE OF FILLS AGAINST YOU, BY SERVER HOUR" : "AVERAGE SLIPPAGE BY SERVER HOUR, POINTS", C_MUTED, 76, true);
   string legend[3];
   color legendC[3];
   legendC[0] = Mix(C_CARD, C_GOOD, 0.8);
   legendC[1] = C_AMBER;
   legendC[2] = C_BAD;
   legend[0] = allMode ? "none against" : "better";
   legend[1] = allMode ? "lower share" : "against you";
   legend[2] = allMode ? "highest share" : "worst hour";
   int lx = W - pad;
   for(int i = 2; i >= 0; i--)
     {
      c.FontSet("Segoe UI", -MathMax(60, (int)MathRound(74 * g_s / g_dpi)), FW_NORMAL);
      lx -= c.TextWidth(legend[i]);
      Txt(c, lx, y, legend[i], C_MUTED, 74);
      lx -= Sx(14);
      Box(c, lx, y + Sx(2), Sx(10), Sx(10), Sx(2), legendC[i]);
      lx -= Sx(14);
     }
   y += Sx(20);
   double hv[24];
   double maxPos = 0, minPos = DBL_MAX, maxNeg = 0;
   for(int hr = 0; hr < 24; hr++)
     {
      hv[hr] = 0;
      if(g_hourN[hr] == 0)
         continue;
      hv[hr] = allMode ? (double)g_hourAgainst[hr] / g_hourN[hr] : g_hourSum[hr] / g_hourN[hr];
      bool bad = allMode ? hv[hr] > 0 : hv[hr] > 0.05;
      if(bad)
        {
         maxPos = MathMax(maxPos, hv[hr]);
         minPos = MathMin(minPos, hv[hr]);
        }
      else
         maxNeg = MathMax(maxNeg, MathAbs(hv[hr]));
     }
//--- hours against the trader run from amber (the mildest of them) to red (the worst)
   double spanPos = maxPos > minPos ? maxPos - minPos : 0;
   int gap = Sx(3);
   int cellW = (W - 2 * pad - 23 * gap) / 24;
   for(int hr = 0; hr < 24; hr++)
     {
      int x = pad + hr * (cellW + gap);
      color fillC = C_EMPTY;
      if(g_hourN[hr] > 0)
        {
         double v = hv[hr];
         bool bad = allMode ? v > 0 : v > 0.05;
         if(bad)
            fillC = Mix(C_AMBER, C_BAD, spanPos > 0 ? (v - minPos) / spanPos : 1);
         else
            fillC = Mix(C_CARD, C_GOOD, allMode ? 0.8 : 0.35 + 0.65 * (maxNeg > 0 ? MathAbs(v) / maxNeg : 0));
        }
      Box(c, x, y, cellW, Sx(30), Sx(4), fillC);
      if(hr % 3 == 0)
         Txt(c, x + cellW / 2, y + Sx(36), IntegerToString(hr), C_MUTED, 74, false, TA_CENTER | TA_TOP);
     }
   y += Sx(58);

//--- brokers in the folder, compared on one market
   string market = CompareMarket();
   Txt(c, pad + Sx(2), y, "BROKERS IN THE FOLDER  (" + market + ", " + PeriodName() + ")", C_MUTED, 76, true);
   y += Sx(20);
   int bcol[5];
   bcol[0] = pad + Sx(8);
   bcol[1] = pad + Sx(330);
   bcol[2] = pad + Sx(420);
   bcol[3] = pad + Sx(510);
   bcol[4] = W - pad - Sx(8);
   string bheads[5] = {"SERVER", "FILLS", "ENTRY SLIP", "SL EXIT SLIP", "SPREAD"};
   int rows = BrokerRows();
   Box(c, pad, y, W - 2 * pad, Sx(24 + 24 * rows + 6), Sx(8), C_CARD);
   y += Sx(6);
   for(int i = 0; i < 5; i++)
      Txt(c, bcol[i], y, bheads[i], C_MUTED, 76, true, i == 0 ? TA_LEFT | TA_TOP : TA_RIGHT | TA_TOP);
   y += Sx(22);
   long fromMsc = (long)PeriodStart() * 1000;
   string nsel = market;
   int shown = 0;
   for(int b = 0; b < ArraySize(g_brokers) && shown < rows; b++)
     {
      int n = 0, ne = 0, ns = 0, nsp = 0;
      double se = 0, ss = 0, ssp = 0;
      for(int i = 0; i < ArraySize(g_rows); i++)
        {
         if(g_rows[i].broker != b || g_rows[i].msc < fromMsc)
            continue;
         if(nsel != "" && g_rows[i].nsym != nsel)
            continue;
         n++;
         if(g_rows[i].slip != EMPTY_VALUE)
           {
            if(g_rows[i].kind == K_MKT_IN || g_rows[i].kind == K_PEND_IN)
              {
               se += g_rows[i].slip;
               ne++;
              }
            if(g_rows[i].kind == K_SL)
              {
               ss += g_rows[i].slip;
               ns++;
              }
           }
         if(g_rows[i].spread >= 0)
           {
            ssp += g_rows[i].spread;
            nsp++;
           }
        }
      if(n == 0)
         continue;
      bool own = g_brokers[b] == g_server;
      Txt(c, bcol[0], y, g_brokers[b] + (own ? "  (this terminal)" : ""), own ? C_GOLD : C_INK, 88, own);
      Txt(c, bcol[1], y, IntegerToString(n), C_INK, 88, false, TA_RIGHT | TA_TOP);
      Txt(c, bcol[2], y, ne > 0 ? Pts(se / ne) : "-", ne > 0 ? SlipColor(se / ne) : C_MUTED, 88, ne > 0, TA_RIGHT | TA_TOP);
      Txt(c, bcol[3], y, ns > 0 ? Pts(ss / ns) : "-", ns > 0 ? SlipColor(ss / ns) : C_MUTED, 88, ns > 0, TA_RIGHT | TA_TOP);
      Txt(c, bcol[4], y, nsp > 0 ? DoubleToString(ssp / nsp, 1) : "-", nsp > 0 ? C_INK : C_MUTED, 88, false, TA_RIGHT | TA_TOP);
      y += Sx(24);
      shown++;
     }
   if(shown <= 1 && shown < rows)
      Txt(c, bcol[0], y, "Run this tool in terminals of other brokers to compare them here.", C_MUTED, 82);
  }

//+------------------------------------------------------------------+
//| Rows of the broker table: one per CSV in the folder, at least    |
//| two (room for the hint), at most five                            |
//+------------------------------------------------------------------+
int BrokerRows()
  {
   return MathMax(2, MathMin(5, ArraySize(g_brokers)));
  }

//+------------------------------------------------------------------+
//| Scale and height of the panel                                    |
//+------------------------------------------------------------------+
void PanelLayout()
  {
   g_s = MathMax(0.6, MathMin(2.0, InpScale / 100.0));
   g_dpi = MathMax(1.0, TerminalInfoInteger(TERMINAL_SCREEN_DPI) / 96.0);
   g_ph = 14 + 34 + 38 + 7 + 22 + 26 * (K_COUNT + 1) + 3 + 10 + 40 + 20 + 58 + 20 + 6 + 22 + 24 * BrokerRows() + 14;
  }

//+------------------------------------------------------------------+
//| Recompute the totals and redraw the panel                        |
//+------------------------------------------------------------------+
void Redraw()
  {
   Compute();
   if(!InpPanel)
      return;
   if(!g_panelOk)
     {
      PanelLayout();
      g_panelOk = g_cv.CreateBitmapLabel(0, 0, PANEL, InpPanelX, InpPanelY, Sx(PW), Sx(g_ph), COLOR_FORMAT_ARGB_NORMALIZE);
      if(!g_panelOk)
         return;
      ObjectSetInteger(0, PANEL, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, PANEL, OBJPROP_HIDDEN, true);
     }
   else
     {
      //--- the broker table grows when another broker's CSV appears in the folder
      int oldH = g_ph;
      PanelLayout();
      if(g_ph != oldH && g_cv.Resize(Sx(PW), Sx(g_ph)))
        {
         ObjectSetInteger(0, PANEL, OBJPROP_XSIZE, Sx(PW));
         ObjectSetInteger(0, PANEL, OBJPROP_YSIZE, Sx(g_ph));
        }
     }
   DrawPanel(g_cv);
   g_cv.Update(true);
  }

//+------------------------------------------------------------------+
//| The account is known once the terminal has logged in; until then |
//| nothing is read or written                                       |
//+------------------------------------------------------------------+
bool EnsureAccount()
  {
   if(g_accountReady)
      return true;
   string server = AccountInfoString(ACCOUNT_SERVER);
   if(server == "" || AccountInfoInteger(ACCOUNT_LOGIN) == 0)
      return false;
   g_server = server;
   g_scanFrom = InpHistoryDays > 0 ? TimeCurrent() - InpHistoryDays * 86400 : 0;
   LoadOwnCsv();
   SyncSymbols();
   g_accountReady = true;
   return true;
  }

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
   g_fileFlag = InpCommonFolder ? FILE_COMMON : 0;
   EnsureAccount();
   EventSetTimer(2);
   Redraw();
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   if(g_panelOk)
      g_cv.Destroy();
  }

//+------------------------------------------------------------------+
//| Read new deals of the history, then redraw                       |
//+------------------------------------------------------------------+
void Refresh()
  {
   g_lastScanMs = GetTickCount64();
   if(!EnsureAccount())
      return;
   bool first = !g_initialScanDone;
   int added = ScanHistory(first ? g_scanFrom : TimeCurrent() - 3 * 86400, !first);
   g_initialScanDone = true;
   g_scanNow = false;
   if(added > 0 || first)
     {
      SyncSymbols();
      LoadBrokers();
     }
   if(!g_autoSelected)
     {
      //--- open on the chart's own symbol when it has fills; otherwise stay on all symbols
      g_autoSelected = true;
      int j = SymIndex(_Symbol);
      if(j >= 0)
         g_symIdx = j;
     }
   else
      if(TimeCurrent() - g_lastBrokerLoad >= 300)
         LoadBrokers();
   Redraw();
  }

//+------------------------------------------------------------------+
//| Timer function                                                   |
//+------------------------------------------------------------------+
void OnTimer()
  {
//--- read the history on start, on every new deal, and every 30 seconds as a safety net
   if(!g_initialScanDone || g_scanNow || GetTickCount64() - g_lastScanMs >= 30000)
      Refresh();
  }

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
   if(g_scanNow)
      Refresh();
  }

//+------------------------------------------------------------------+
//| A new deal on the account starts a scan                          |
//+------------------------------------------------------------------+
void OnTradeTransaction(const MqlTradeTransaction &trans, const MqlTradeRequest &request, const MqlTradeResult &result)
  {
   if(trans.type == TRADE_TRANSACTION_DEAL_ADD)
      g_scanNow = true;
  }

//+------------------------------------------------------------------+
//| Clicks on the panel: period, symbol arrows and symbol rows       |
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id != CHARTEVENT_CLICK || !g_panelOk)
      return;
   int x = (int)lparam - InpPanelX;
   int y = (int)dparam - InpPanelY;
   for(int i = 0; i < ArraySize(g_btns); i++)
     {
      if(x < g_btns[i].x1 || x > g_btns[i].x2 || y < g_btns[i].y1 || y > g_btns[i].y2)
         continue;
      int a = g_btns[i].action;
      if(a >= 0 && a <= 3)
         g_period = a;
      if(a == 10)
         g_symIdx = g_symIdx < 0 ? ArraySize(g_syms) - 1 : g_symIdx - 1;
      if(a == 11)
         g_symIdx = g_symIdx + 1 >= ArraySize(g_syms) ? -1 : g_symIdx + 1;
      if(a >= 100 && a - 100 < ArraySize(g_syms))
         g_symIdx = a - 100;
      Redraw();
      ChartRedraw();
      break;
     }
  }
//+------------------------------------------------------------------+

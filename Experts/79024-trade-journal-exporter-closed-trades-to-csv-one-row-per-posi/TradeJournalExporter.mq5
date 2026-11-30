//+------------------------------------------------------------------+
//|                                          TradeJournalExporter.mq5 |
//|  Exports the closed trade history to a CSV file, ONE ROW PER      |
//|  POSITION (not per deal): entry/exit, duration, initial SL/TP,    |
//|  gross/commission/swap/net, R multiple, MFE/MAE (M1 bars),        |
//|  entry session and weekday. Filters by magic number and symbol.   |
//|  Works on hedging and netting accounts and in the Strategy Tester.|
//|  Read-only: it never opens, modifies or closes a trade.           |
//|                                                                   |
//|  Use inside your own EA (e.g. to export at the end of a test):    |
//|     #define TJE_LIBRARY                                            |
//|     #include "TradeJournalExporter.mq5"                            |
//|     ... in OnDeinit():  TJE_Config c; c.Defaults();               |
//|                         string path; TJE_Export(c, path);         |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Connect Funded - Jefry Rodriguez"
#property version   "1.00"
#property description "Trade Journal Exporter: closed trades to CSV, one row per position, with MFE/MAE from M1 bars, R multiple, session and weekday."
#property description "Filters by magic number and symbol. Hedging and netting accounts, Strategy Tester supported. Read-only: no orders are sent."

#include <Generic\HashMap.mqh>

//--- Types ---------------------------------------------------------
enum ENUM_TJE_RANGE
  {
   TJE_RANGE_ALL  = 0,   // All available history
   TJE_RANGE_DATES = 1,  // Custom dates (From / To)
   TJE_RANGE_DAYS = 2    // Last N days
  };

enum ENUM_TJE_SEP
  {
   TJE_SEP_SEMICOLON = 0, // Semicolon ;
   TJE_SEP_COMMA     = 1  // Comma ,
  };

enum ENUM_TJE_DEC
  {
   TJE_DEC_POINT = 0,    // Decimal point .
   TJE_DEC_COMMA = 1     // Decimal comma ,
  };

enum ENUM_TJE_FOLDER
  {
   TJE_FOLDER_TERMINAL = 0, // This terminal: MQL5\Files
   TJE_FOLDER_COMMON   = 1  // Common folder: Terminal\Common\Files
  };

struct TJE_Config
  {
   ENUM_TJE_RANGE  range;
   datetime        from;
   datetime        to;
   int             lastDays;
   string          magics;        // "" = all; "1001,2000-2999"
   string          symbols;       // "" = all; "EURUSD,XAU*"
   ENUM_TJE_SEP    separator;
   ENUM_TJE_DEC    decimal;
   string          fileName;
   ENUM_TJE_FOLDER folder;
   bool            utf8Bom;
   bool            withExcursions; // MFE / MAE from M1 bars
   int             serverUtcOffset; // server time = UTC + N hours
   int             londonStart;     // UTC hour
   int             newYorkStart;    // UTC hour
   int             newYorkEnd;      // UTC hour
   void Defaults()
     {
      range = TJE_RANGE_ALL;
      from = 0;
      to = 0;
      lastDays = 30;
      magics = "";
      symbols = "";
      separator = TJE_SEP_SEMICOLON;
      decimal = TJE_DEC_POINT;
      fileName = "TradeJournal.csv";
      folder = TJE_FOLDER_TERMINAL;
      utf8Bom = true;
      withExcursions = true;
      serverUtcOffset = 2;
      londonStart = 7;
      newYorkStart = 12;
      newYorkEnd = 21;
     }
  };

//--- One position being rebuilt from its deals
struct TJE_Pos
  {
   ulong    id;
   string   symbol;
   long     magic;
   string   comment;
   bool     isBuy;
   double   volOpen;       // volume still open
   double   volIn;         // total volume opened
   double   volOut;        // total volume closed
   datetime tIn;
   double   pIn;           // volume-weighted entry price
   datetime tOut;
   double   pOutSum;       // sum(price * volume) of closing deals
   double   sl;
   double   tp;
   double   profit;
   double   commission;    // commission + fee
   double   swap;
   long     reason;
  };

//--- Helpers: lists and filters -------------------------------------
struct TJE_Filter
  {
   ulong  lo[];
   ulong  hi[];
   string syms[];
  };

void TJE_ParseMagics(const string text, TJE_Filter &f)
  {
   ArrayResize(f.lo, 0);
   ArrayResize(f.hi, 0);
   string parts[];
   string t = text;
   StringReplace(t, ";", ",");
   int n = StringSplit(t, ',', parts);
   for(int i = 0; i < n; i++)
     {
      string p = parts[i];
      StringTrimLeft(p);
      StringTrimRight(p);
      if(p == "")
         continue;
      int dash = StringFind(p, "-", 1);
      ulong a, b;
      if(dash > 0)
        {
         a = (ulong)StringToInteger(StringSubstr(p, 0, dash));
         b = (ulong)StringToInteger(StringSubstr(p, dash + 1));
        }
      else
        {
         a = (ulong)StringToInteger(p);
         b = a;
        }
      int k = ArraySize(f.lo);
      ArrayResize(f.lo, k + 1);
      ArrayResize(f.hi, k + 1);
      f.lo[k] = MathMin(a, b);
      f.hi[k] = MathMax(a, b);
     }
  }

void TJE_ParseSymbols(const string text, TJE_Filter &f)
  {
   ArrayResize(f.syms, 0);
   string parts[];
   string t = text;
   StringReplace(t, ";", ",");
   int n = StringSplit(t, ',', parts);
   for(int i = 0; i < n; i++)
     {
      string p = parts[i];
      StringTrimLeft(p);
      StringTrimRight(p);
      if(p == "")
         continue;
      StringToUpper(p);
      int k = ArraySize(f.syms);
      ArrayResize(f.syms, k + 1);
      f.syms[k] = p;
     }
  }

bool TJE_MagicOk(const TJE_Filter &f, const long magic)
  {
   if(ArraySize(f.lo) == 0)
      return(true);
   for(int i = 0; i < ArraySize(f.lo); i++)
      if((ulong)magic >= f.lo[i] && (ulong)magic <= f.hi[i])
         return(true);
   return(false);
  }

// Exact match, or '*' at the start and/or end of the pattern.
bool TJE_SymbolOk(const TJE_Filter &f, const string symbol)
  {
   if(ArraySize(f.syms) == 0)
      return(true);
   string s = symbol;
   StringToUpper(s);
   for(int i = 0; i < ArraySize(f.syms); i++)
     {
      string p = f.syms[i];
      bool pre = (StringLen(p) > 0 && StringGetCharacter(p, 0) == '*');
      bool post = (StringLen(p) > 0 && StringGetCharacter(p, StringLen(p) - 1) == '*');
      if(pre)
         p = StringSubstr(p, 1);
      if(post)
         p = StringSubstr(p, 0, StringLen(p) - 1);
      if(p == "")
         return(true);
      int at = StringFind(s, p);
      if(!pre && !post && s == p)
         return(true);
      if(pre && post && at >= 0)
         return(true);
      if(pre && !post && at >= 0 && at + StringLen(p) == StringLen(s))
         return(true);
      if(!pre && post && at == 0)
         return(true);
     }
   return(false);
  }

//--- Helpers: formatting --------------------------------------------
string TJE_Num(const double v, const int digits, const ENUM_TJE_DEC dec)
  {
   string s = DoubleToString(v, digits);
   if(dec == TJE_DEC_COMMA)
      StringReplace(s, ".", ",");
   return(s);
  }

string TJE_Time(const datetime t)
  {
   MqlDateTime d;
   TimeToStruct(t, d);
   return(StringFormat("%04d-%02d-%02d %02d:%02d:%02d", d.year, d.mon, d.day, d.hour, d.min, d.sec));
  }

string TJE_Duration(const long sec)
  {
   long s = sec;
   long days = s / 86400;
   s -= days * 86400;
   return(StringFormat("%dd %02d:%02d:%02d", (int)days, (int)(s / 3600), (int)((s % 3600) / 60), (int)(s % 60)));
  }

string TJE_Text(const string text, const string sep)
  {
   string s = text;
   bool quote = (StringFind(s, sep) >= 0 || StringFind(s, "\"") >= 0 || StringFind(s, "\n") >= 0 || StringFind(s, "\r") >= 0);
   if(!quote)
      return(s);
   StringReplace(s, "\"", "\"\"");
   StringReplace(s, "\r", " ");
   StringReplace(s, "\n", " ");
   return("\"" + s + "\"");
  }

string TJE_Reason(const long reason)
  {
   switch((int)reason)
     {
      case DEAL_REASON_CLIENT:   return("Manual (desktop)");
      case DEAL_REASON_MOBILE:   return("Manual (mobile)");
      case DEAL_REASON_WEB:      return("Manual (web)");
      case DEAL_REASON_EXPERT:   return("Expert");
      case DEAL_REASON_SL:       return("SL");
      case DEAL_REASON_TP:       return("TP");
      case DEAL_REASON_SO:       return("Stop out");
      case DEAL_REASON_ROLLOVER: return("Rollover");
      case DEAL_REASON_VMARGIN:  return("Variation margin");
      case DEAL_REASON_SPLIT:    return("Split");
     }
   return("Other");
  }

string TJE_Session(const datetime entryServer, const TJE_Config &c)
  {
   MqlDateTime d;
   TimeToStruct(entryServer, d);
   int h = ((d.hour - c.serverUtcOffset) % 24 + 24) % 24;     // UTC hour of the entry
   if(h >= c.londonStart && h < c.newYorkStart)
      return("London");
   if(h >= c.newYorkStart && h < c.newYorkEnd)
      return("NY");
   return("Asia");
  }

string TJE_Weekday(const datetime t)
  {
   MqlDateTime d;
   TimeToStruct(t, d);
   string names[7] = {"Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"};
   return(names[d.day_of_week]);
  }

//--- Helpers: money and excursions ----------------------------------
// Money result of moving a position of 'vol' lots from p0 to p1.
double TJE_Money(const string sym, const bool isBuy, const double vol, const double p0, const double p1)
  {
   double pr = 0.0;
   if(OrderCalcProfit(isBuy ? ORDER_TYPE_BUY : ORDER_TYPE_SELL, sym, vol, p0, p1, pr))
      return(pr);
   double ts = SymbolInfoDouble(sym, SYMBOL_TRADE_TICK_SIZE);
   double tv = SymbolInfoDouble(sym, SYMBOL_TRADE_TICK_VALUE);
   if(ts <= 0.0 || tv <= 0.0)
      return(0.0);
   return((isBuy ? 1.0 : -1.0) * (p1 - p0) / ts * tv * vol);
  }

// Highest high / lowest low of the M1 bars between entry and exit.
bool TJE_Range(const string sym, const datetime t0, const datetime t1, double &hi, double &lo, int &bars)
  {
   MqlRates r[];
   datetime from = t0 - t0 % 60;
   int got = -1;
   for(int attempt = 0; attempt < 3 && got <= 0; attempt++)
     {
      ResetLastError();
      got = CopyRates(sym, PERIOD_M1, from, t1, r);
      if(got <= 0 && !MQLInfoInteger(MQL_TESTER))
         Sleep(200);
     }
   if(got <= 0)
      return(false);
   if(r[0].time > t0 + 300)                  // history does not reach the entry (bar limit or missing data)
      return(false);
   hi = r[0].high;
   lo = r[0].low;
   for(int i = 1; i < got; i++)
     {
      if(r[i].high > hi) hi = r[i].high;
      if(r[i].low < lo)  lo = r[i].low;
     }
   bars = got;
   return(true);
  }

//--- Row builder -----------------------------------------------------
string TJE_Header(const string s)
  {
   string cols[] = {"ticket", "symbol", "magic", "comment", "side", "volume",
                    "entry_time", "entry_price", "exit_time", "exit_price", "duration_min", "duration",
                    "sl", "tp", "gross_profit", "commission", "swap", "net_profit",
                    "risk_money", "r_multiple",
                    "mfe_points", "mae_points", "mfe_money", "mae_money", "m1_bars",
                    "session", "weekday", "close_reason"};
   string h = "";
   for(int i = 0; i < ArraySize(cols); i++)
      h += (i > 0 ? s : "") + cols[i];
   return(h);
  }

string TJE_Row(const TJE_Pos &p, const TJE_Config &c, const string s)
  {
   int digits = (int)SymbolInfoInteger(p.symbol, SYMBOL_DIGITS);
   if(digits <= 0 && !SymbolInfoInteger(p.symbol, SYMBOL_EXIST))
      digits = 5;
   double point = SymbolInfoDouble(p.symbol, SYMBOL_POINT);
   double pOut = (p.volOut > 0.0 ? p.pOutSum / p.volOut : p.pIn);
   double net = p.profit + p.commission + p.swap;
   long durSec = (long)(p.tOut - p.tIn);
   ENUM_TJE_DEC d = c.decimal;

   string risk = "", rmul = "";
   if(p.sl > 0.0)
     {
      double rk = MathAbs(TJE_Money(p.symbol, p.isBuy, p.volIn, p.pIn, p.sl));
      if(rk > 0.0)
        {
         risk = TJE_Num(rk, 2, d);
         rmul = TJE_Num(net / rk, 2, d);
        }
     }

   string mfeP = "", maeP = "", mfeM = "", maeM = "", nb = "";
   double hi, lo;
   int bars = 0;
   if(c.withExcursions && point > 0.0 && TJE_Range(p.symbol, p.tIn, p.tOut, hi, lo, bars))
     {
      hi = MathMax(hi, MathMax(p.pIn, pOut));
      lo = MathMin(lo, MathMin(p.pIn, pOut));
      double mfe = p.isBuy ? hi - p.pIn : p.pIn - lo;      // best price reached after entry
      double mae = p.isBuy ? p.pIn - lo : hi - p.pIn;      // worst price reached after entry
      double pMfe = p.isBuy ? p.pIn + mfe : p.pIn - mfe;
      double pMae = p.isBuy ? p.pIn - mae : p.pIn + mae;
      mfeP = TJE_Num(mfe / point, 1, d);
      maeP = TJE_Num(mae / point, 1, d);
      mfeM = TJE_Num(MathAbs(TJE_Money(p.symbol, p.isBuy, p.volIn, p.pIn, pMfe)), 2, d);
      maeM = TJE_Num(MathAbs(TJE_Money(p.symbol, p.isBuy, p.volIn, p.pIn, pMae)), 2, d);
      nb = (string)bars;
     }

   string line = "";
   line += (string)p.id + s;
   line += TJE_Text(p.symbol, s) + s;
   line += (string)p.magic + s;
   line += TJE_Text(p.comment, s) + s;
   line += (p.isBuy ? "buy" : "sell") + s;
   line += TJE_Num(p.volIn, 2, d) + s;
   line += TJE_Time(p.tIn) + s;
   line += TJE_Num(p.pIn, digits, d) + s;
   line += TJE_Time(p.tOut) + s;
   line += TJE_Num(pOut, digits, d) + s;
   line += TJE_Num((double)durSec / 60.0, 2, d) + s;
   line += TJE_Duration(durSec) + s;
   line += (p.sl > 0.0 ? TJE_Num(p.sl, digits, d) : "") + s;
   line += (p.tp > 0.0 ? TJE_Num(p.tp, digits, d) : "") + s;
   line += TJE_Num(p.profit, 2, d) + s;
   line += TJE_Num(p.commission, 2, d) + s;
   line += TJE_Num(p.swap, 2, d) + s;
   line += TJE_Num(net, 2, d) + s;
   line += risk + s + rmul + s;
   line += mfeP + s + maeP + s + mfeM + s + maeM + s + nb + s;
   line += TJE_Session(p.tIn, c) + s;
   line += TJE_Weekday(p.tIn) + s;
   line += TJE_Reason(p.reason);
   return(line);
  }

//--- File output -----------------------------------------------------
bool TJE_Write(const int h, const string text)
  {
   uchar buf[];
   int n = StringToCharArray(text, buf, 0, WHOLE_ARRAY, CP_UTF8);
   if(n <= 1)
      return(true);
   return(FileWriteArray(h, buf, 0, n - 1) == n - 1);
  }

//+------------------------------------------------------------------+
//| Export the closed positions. Returns the number of rows written, |
//| or -1 on error. 'outPath' receives the full path of the file.    |
//+------------------------------------------------------------------+
int TJE_Export(const TJE_Config &cfg, string &outPath)
  {
   outPath = "";
   TJE_Config c = cfg;
   if(c.separator == TJE_SEP_COMMA && c.decimal == TJE_DEC_COMMA)
     {
      Print("TradeJournalExporter: comma separator with decimal comma is ambiguous; decimal point used.");
      c.decimal = TJE_DEC_POINT;
     }
   string sep = (c.separator == TJE_SEP_COMMA ? "," : ";");

   //--- period of exit times to export
   datetime now = TimeCurrent();
   datetime tFrom = 0, tTo = D'2100.01.01';
   if(c.range == TJE_RANGE_DATES)
     {
      tFrom = c.from;
      tTo = (c.to > 0 ? c.to + 86400 - 1 : D'2100.01.01');      // 'To' day is included
     }
   else
      if(c.range == TJE_RANGE_DAYS)
         tFrom = now - (datetime)MathMax(c.lastDays, 1) * 86400;

   TJE_Filter flt;
   TJE_ParseMagics(c.magics, flt);
   TJE_ParseSymbols(c.symbols, flt);

   //--- the whole history is read so that positions opened before the period are complete
   if(!HistorySelect(0, D'2100.01.01'))
     {
      Print("TradeJournalExporter: HistorySelect failed, error ", GetLastError());
      return(-1);
     }

   //--- open the file
   int flags = FILE_WRITE | FILE_BIN | (c.folder == TJE_FOLDER_COMMON ? FILE_COMMON : 0);
   int slash = StringFind(c.fileName, "\\");
   if(slash > 0)                                                   // create a sub-folder if requested
     {
      string dir = c.fileName;
      int last = -1;
      for(int i = 0; i < StringLen(dir); i++)
         if(StringGetCharacter(dir, i) == '\\')
            last = i;
      if(last > 0)
         FolderCreate(StringSubstr(dir, 0, last), (c.folder == TJE_FOLDER_COMMON ? FILE_COMMON : 0));
     }
   ResetLastError();
   int fh = FileOpen(c.fileName, flags);
   if(fh == INVALID_HANDLE)
     {
      Print("TradeJournalExporter: cannot open '", c.fileName, "' (error ", GetLastError(),
            "). Close the file if it is open in Excel.");
      return(-1);
     }
   string root = (c.folder == TJE_FOLDER_COMMON ? TerminalInfoString(TERMINAL_COMMONDATA_PATH) + "\\Files\\"
                  : TerminalInfoString(TERMINAL_DATA_PATH) + "\\MQL5\\Files\\");
   outPath = root + c.fileName;
   if(c.utf8Bom)
     {
      uchar bom[3] = {0xEF, 0xBB, 0xBF};
      FileWriteArray(fh, bom, 0, 3);
     }
   TJE_Write(fh, TJE_Header(sep) + "\r\n");

   //--- rebuild the positions from the deals (chronological order)
   CHashMap<ulong, int> map;
   TJE_Pos st[];
   int nst = 0;
   int rows = 0, skippedOpen = 0, orphans = 0;
   int total = HistoryDealsTotal();
   for(int i = 0; i < total; i++)
     {
      ulong dt = HistoryDealGetTicket(i);
      if(dt == 0)
         continue;
      long type = HistoryDealGetInteger(dt, DEAL_TYPE);
      if(type != DEAL_TYPE_BUY && type != DEAL_TYPE_SELL)
         continue;                                                 // balance, credit, etc.
      long entry = HistoryDealGetInteger(dt, DEAL_ENTRY);
      ulong pid = (ulong)HistoryDealGetInteger(dt, DEAL_POSITION_ID);
      double vol = HistoryDealGetDouble(dt, DEAL_VOLUME);
      double price = HistoryDealGetDouble(dt, DEAL_PRICE);
      datetime tm = (datetime)HistoryDealGetInteger(dt, DEAL_TIME);
      double comm = HistoryDealGetDouble(dt, DEAL_COMMISSION) + HistoryDealGetDouble(dt, DEAL_FEE);
      double prof = HistoryDealGetDouble(dt, DEAL_PROFIT);
      double swp = HistoryDealGetDouble(dt, DEAL_SWAP);

      int ix = -1;
      bool known = map.TryGetValue(pid, ix);
      bool opens = (entry == DEAL_ENTRY_IN || entry == DEAL_ENTRY_INOUT);
      bool closes = (entry == DEAL_ENTRY_OUT || entry == DEAL_ENTRY_OUT_BY || entry == DEAL_ENTRY_INOUT);

      double closeVol = vol;                    // part of this deal that closes the position
      double openVol = 0.0;                     // part of this deal that opens (or adds to) a position
      if(entry == DEAL_ENTRY_IN)
        {
         closeVol = 0.0;
         openVol = vol;
        }
      else
         if(entry == DEAL_ENTRY_INOUT)           // netting reversal
           {
            closeVol = (known ? MathMin(st[ix].volOpen, vol) : 0.0);
            openVol = vol - closeVol;
           }
      double commClose = (vol > 0.0 ? comm * closeVol / vol : 0.0);
      double commOpen = comm - commClose;

      //--- closing part
      if(closes)
        {
         if(!known)
            orphans++;
         else
           {
            st[ix].volOut += closeVol;
            st[ix].volOpen -= closeVol;
            st[ix].pOutSum += price * closeVol;
            st[ix].profit += prof;
            st[ix].swap += swp;
            st[ix].commission += commClose;
            st[ix].tOut = tm;
            st[ix].reason = HistoryDealGetInteger(dt, DEAL_REASON);
            if(st[ix].volOpen < 1e-8)           // position fully closed: emit the row
              {
               if(st[ix].tOut >= tFrom && st[ix].tOut <= tTo
                  && TJE_MagicOk(flt, st[ix].magic) && TJE_SymbolOk(flt, st[ix].symbol))
                 {
                  TJE_Write(fh, TJE_Row(st[ix], c, sep) + "\r\n");
                  rows++;
                 }
               map.Remove(pid);
               known = false;
              }
           }
        }
      //--- opening part
      if(opens && openVol > 1e-8)
        {
         if(known && entry == DEAL_ENTRY_IN)     // scale-in: weighted entry price
           {
            st[ix].pIn = (st[ix].pIn * st[ix].volIn + price * openVol) / (st[ix].volIn + openVol);
            st[ix].volIn += openVol;
            st[ix].volOpen += openVol;
            st[ix].commission += commOpen;
           }
         else
           {
            if(nst >= ArraySize(st))
               ArrayResize(st, nst + 256);
            ix = nst++;
            ZeroMemory(st[ix]);
            st[ix].id = pid;
            st[ix].symbol = HistoryDealGetString(dt, DEAL_SYMBOL);
            st[ix].magic = HistoryDealGetInteger(dt, DEAL_MAGIC);
            st[ix].comment = HistoryDealGetString(dt, DEAL_COMMENT);
            st[ix].isBuy = (type == DEAL_TYPE_BUY);
            st[ix].volOpen = openVol;
            st[ix].volIn = openVol;
            st[ix].tIn = tm;
            st[ix].pIn = price;
            st[ix].commission = commOpen;
            ulong ord = (ulong)HistoryDealGetInteger(dt, DEAL_ORDER);   // initial SL / TP come from the opening order
            if(ord > 0 && HistoryOrderSelect(ord))
              {
               st[ix].sl = HistoryOrderGetDouble(ord, ORDER_SL);
               st[ix].tp = HistoryOrderGetDouble(ord, ORDER_TP);
              }
            map.Add(pid, ix);
           }
        }
     }
   skippedOpen = map.Count();
   FileClose(fh);
   PrintFormat("TradeJournalExporter: %d positions written to %s (%d still open and skipped, %d deals without an opening deal).",
               rows, outPath, skippedOpen, orphans);
   return(rows);
  }

//+------------------------------------------------------------------+
//| Expert Advisor wrapper (not compiled when used as a library)     |
//+------------------------------------------------------------------+
#ifndef TJE_LIBRARY

input group "Period"
input ENUM_TJE_RANGE  InpRange     = TJE_RANGE_ALL;       // Period
input datetime        InpFrom      = D'2026.01.01';       // From (custom dates)
input datetime        InpTo        = D'2026.12.31';       // To (custom dates, 0 = no limit)
input int             InpLastDays  = 30;                  // Last N days
input group "Filters"
input string          InpMagics    = "";                  // Magic numbers: "1001,2000-2999" (empty = all)
input string          InpSymbols   = "";                  // Symbols: "EURUSD,XAU*" (empty = all)
input group "File"
input string          InpFileName  = "TradeJournal.csv";  // File name
input ENUM_TJE_FOLDER InpFolder    = TJE_FOLDER_TERMINAL; // Save in
input ENUM_TJE_SEP    InpSeparator = TJE_SEP_SEMICOLON;   // Column separator
input ENUM_TJE_DEC    InpDecimal   = TJE_DEC_POINT;       // Decimal mark
input bool            InpUtf8Bom   = true;                // UTF-8 signature (Excel)
input group "Analysis"
input bool            InpExcursions = true;               // Calculate MFE / MAE (M1 bars)
input int             InpServerUtc = 2;                   // Server time = UTC + N hours
input int             InpLondonStart = 7;                 // London session starts (UTC hour)
input int             InpNewYorkStart = 12;               // New York session starts (UTC hour)
input int             InpNewYorkEnd = 21;                 // New York session ends (UTC hour)
input group "Live charts"
input int             InpAutoMinutes = 0;                 // Re-export every N minutes (0 = only at start)

datetime g_lastExport = 0;

void BuildConfig(TJE_Config &c)
  {
   c.Defaults();
   c.range = InpRange;
   c.from = InpFrom;
   c.to = InpTo;
   c.lastDays = InpLastDays;
   c.magics = InpMagics;
   c.symbols = InpSymbols;
   c.separator = InpSeparator;
   c.decimal = InpDecimal;
   c.fileName = InpFileName;
   c.folder = InpFolder;
   c.utf8Bom = InpUtf8Bom;
   c.withExcursions = InpExcursions;
   c.serverUtcOffset = InpServerUtc;
   c.londonStart = InpLondonStart;
   c.newYorkStart = InpNewYorkStart;
   c.newYorkEnd = InpNewYorkEnd;
  }

void DoExport()
  {
   TJE_Config c;
   BuildConfig(c);
   string path;
   int n = TJE_Export(c, path);
   g_lastExport = TimeLocal();
   if(!MQLInfoInteger(MQL_TESTER))
      Comment(n >= 0 ? StringFormat("Trade Journal Exporter\n%d positions exported\n%s\nat %s", n, path, TimeToString(g_lastExport, TIME_DATE | TIME_SECONDS))
              : "Trade Journal Exporter\nExport failed - see the Experts tab");
  }

int OnInit()
  {
   if(MQLInfoInteger(MQL_OPTIMIZATION))
      return(INIT_SUCCEEDED);
   if(!MQLInfoInteger(MQL_TESTER))                     // live chart: export now, optionally repeat
     {
      DoExport();
      if(InpAutoMinutes > 0)
         EventSetTimer(60);
     }
   return(INIT_SUCCEEDED);                             // tester: the export happens when the test ends
  }

void OnTimer()
  {
   if(InpAutoMinutes > 0 && TimeLocal() - g_lastExport >= InpAutoMinutes * 60)
      DoExport();
  }

void OnTick()
  {
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   if(MQLInfoInteger(MQL_OPTIMIZATION))
      return;
   if(MQLInfoInteger(MQL_TESTER))
      DoExport();
   else
      Comment("");
  }
#endif
//+------------------------------------------------------------------+

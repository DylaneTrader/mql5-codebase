//+------------------------------------------------------------------+
//|                                               DailyLossGuard.mqh |
//|  Daily loss limit for the whole account or a filtered part of it.|
//|  When today's result reaches the limit it closes positions,      |
//|  deletes pending orders and keeps closing anything new until the |
//|  next trading day starts.                                        |
//|  Today's result = today's closed trades + the change in floating |
//|  result since the day started, so a loss already open at the day |
//|  change belongs to yesterday and does not count again today.     |
//+------------------------------------------------------------------+
#include <Trade\Trade.mqh>

#define DLG_RETRY_SECONDS 30   // a failed close or delete is retried at most this often

enum ENUM_DLG_LIMIT
  {
   DLG_LIMIT_PERCENT = 0,   // Percent of day-start balance
   DLG_LIMIT_MONEY   = 1    // Fixed amount in account currency
  };

struct SDLGSettings
  {
   ENUM_DLG_LIMIT    limit_type;
   double            limit_percent;
   double            limit_money;
   int               reset_hour;        // server hour when a new trading day starts (0-23)
   bool              close_positions;   // close matching positions when the limit is hit
   bool              delete_pending;    // delete matching pending orders when the limit is hit
   bool              block_new;         // close anything opened after the hit until the next day
   string            symbol_filter;     // empty = all symbols, else comma-separated list
   long              magic_filter;      // -1 = all magic numbers (manual trades have magic 0)
   ulong             deviation_points;
   bool              alert;
   bool              push;
   bool              panel;
   int               panel_x;
   int               panel_y;
  };

//+------------------------------------------------------------------+
class CDailyLossGuard
  {
private:
   SDLGSettings      m_cfg;
   CTrade            m_trade;
   string            m_gv;              // global variable prefix, per account AND per filter
   string            m_obj;             // chart object prefix
   datetime          m_day_start;
   double            m_base;            // balance at day start
   double            m_open_start;      // floating result of matching positions at day start
   bool              m_tripped;
   datetime          m_trip_time;
   double            m_trip_pl;
   double            m_closed_pl;
   double            m_open_pl;
   bool              m_just_tripped;
   ulong             m_fail_pos[];      // positions whose close failed, and when to try again
   datetime          m_retry_pos[];
   ulong             m_fail_ord[];      // orders whose delete failed, and when to try again
   datetime          m_retry_ord[];

   datetime          DayStart(const datetime now) const;
   string            FilterKey() const;
   bool              Matches(const string symbol,const long magic) const;
   double            ClosedResult(const bool filtered) const;
   double            OpenResult() const;
   double            StartFloating(const datetime day_start) const;
   double            FloatingAt(const ulong ticket,const string symbol,const datetime day_start) const;
   void              LoadOrStartDay(const datetime day_start);
   void              Save() const;
   void              Trip(const double pl);
   int               ClosePositions(const datetime opened_after);
   int               DeleteOrders(const datetime placed_after);
   bool              MayTry(const ulong &tickets[],const datetime &retry[],const ulong ticket) const;
   bool              Failed(ulong &tickets[],datetime &retry[],const ulong ticket);
   void              Succeeded(ulong &tickets[],datetime &retry[],const ulong ticket);
   void              Notify(const string text) const;
   void              DrawPanel();
   void              Label(const string name,const int row,const string text,const color clr);

public:
                     CDailyLossGuard() : m_day_start(0),m_base(0),m_open_start(0),m_tripped(false),m_trip_time(0),
                                         m_trip_pl(0),m_closed_pl(0),m_open_pl(0),m_just_tripped(false) {}
                    ~CDailyLossGuard() {}
   bool              Init(const SDLGSettings &cfg);
   void              Deinit(const int reason);
   void              Check();

   double            LimitAmount() const;
   double            DailyResult() const { return m_closed_pl + m_open_pl - m_open_start; }
   double            Base() const { return m_base; }
   double            OpenAtDayStart() const { return m_open_start; }
   bool              Tripped() const { return m_tripped; }
   bool              JustTripped() const { return m_just_tripped; }
   double            TripResult() const { return m_trip_pl; }
   datetime          TripTime() const { return m_trip_time; }
   datetime          CurrentDayStart() const { return m_day_start; }
  };

//+------------------------------------------------------------------+
bool CDailyLossGuard::Init(const SDLGSettings &cfg)
  {
   m_cfg = cfg;
   if(m_cfg.reset_hour < 0 || m_cfg.reset_hour > 23)
     {
      Print("DailyLossGuard: reset hour must be 0-23");
      return false;
     }
   if((m_cfg.limit_type == DLG_LIMIT_PERCENT && m_cfg.limit_percent <= 0) ||
      (m_cfg.limit_type == DLG_LIMIT_MONEY && m_cfg.limit_money <= 0))
     {
      Print("DailyLossGuard: the loss limit must be greater than zero");
      return false;
     }
   StringReplace(m_cfg.symbol_filter," ","");
   m_trade.SetDeviationInPoints(m_cfg.deviation_points);
   m_trade.SetAsyncMode(false);

// One state per account AND per filter, so two copies watching different symbols or magic
// numbers on the same account never share a day-start value or a "limit hit" flag.
   m_gv  = "DLG_" + IntegerToString(AccountInfoInteger(ACCOUNT_LOGIN)) + "_" + FilterKey() + "_";
   m_obj = "DLG_P_";
   LoadOrStartDay(DayStart(TimeTradeServer()));
   Check();
   return true;
  }

//+------------------------------------------------------------------+
void CDailyLossGuard::Deinit(const int reason)
  {
   ObjectsDeleteAll(0,m_obj);
   Comment("");
  }

//+------------------------------------------------------------------+
//| The trading day starts at reset_hour server time.                |
//+------------------------------------------------------------------+
datetime CDailyLossGuard::DayStart(const datetime now) const
  {
   MqlDateTime t;
   TimeToStruct(now - m_cfg.reset_hour * 3600,t);
   t.hour = 0;
   t.min  = 0;
   t.sec  = 0;
   return StructToTime(t) + m_cfg.reset_hour * 3600;
  }

//+------------------------------------------------------------------+
//| Short stable id of the symbol + magic filter (FNV-1a, 32 bit).   |
//+------------------------------------------------------------------+
string CDailyLossGuard::FilterKey() const
  {
   string text = m_cfg.symbol_filter + "|" + IntegerToString(m_cfg.magic_filter);
   uint   hash = 2166136261;
   for(int i = 0; i < StringLen(text); i++)
     {
      hash ^= (uint)StringGetCharacter(text,i);
      hash *= 16777619;
     }
   return StringFormat("%08X",hash);
  }

//+------------------------------------------------------------------+
bool CDailyLossGuard::Matches(const string symbol,const long magic) const
  {
   if(m_cfg.magic_filter >= 0 && magic != m_cfg.magic_filter)
      return false;
   if(m_cfg.symbol_filter == "")
      return true;
   return StringFind("," + m_cfg.symbol_filter + ",","," + symbol + ",") >= 0;
  }

//+------------------------------------------------------------------+
//| Result of today's trade deals: profit, swap, commission and fee. |
//| Deposits and withdrawals are not trades, so they never count.    |
//+------------------------------------------------------------------+
double CDailyLossGuard::ClosedResult(const bool filtered) const
  {
   double sum = 0;
   if(!HistorySelect(m_day_start,TimeTradeServer() + 86400))
      return 0;
   int total = HistoryDealsTotal();
   for(int i = 0; i < total; i++)
     {
      ulong ticket = HistoryDealGetTicket(i);
      if(ticket == 0)
         continue;
      long type = HistoryDealGetInteger(ticket,DEAL_TYPE);
      if(type != DEAL_TYPE_BUY && type != DEAL_TYPE_SELL)
         continue;
      if(filtered && !Matches(HistoryDealGetString(ticket,DEAL_SYMBOL),HistoryDealGetInteger(ticket,DEAL_MAGIC)))
         continue;
      sum += HistoryDealGetDouble(ticket,DEAL_PROFIT) + HistoryDealGetDouble(ticket,DEAL_SWAP) +
             HistoryDealGetDouble(ticket,DEAL_COMMISSION) + HistoryDealGetDouble(ticket,DEAL_FEE);
     }
   return sum;
  }

//+------------------------------------------------------------------+
double CDailyLossGuard::OpenResult() const
  {
   double sum = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0)
         continue;
      if(!Matches(PositionGetString(POSITION_SYMBOL),PositionGetInteger(POSITION_MAGIC)))
         continue;
      sum += PositionGetDouble(POSITION_PROFIT) + PositionGetDouble(POSITION_SWAP);
     }
   return sum;
  }

//+------------------------------------------------------------------+
//| Floating result, at the moment the day started, of the matching  |
//| positions that were already open then. Positions opened later    |
//| add nothing. Each one is priced at the last price before the day |
//| start (the close of that 1-minute bar), so a gap at today's open |
//| still counts as today's.                                         |
//+------------------------------------------------------------------+
double CDailyLossGuard::StartFloating(const datetime day_start) const
  {
   double sum = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0)
         continue;
      string symbol = PositionGetString(POSITION_SYMBOL);
      if(!Matches(symbol,PositionGetInteger(POSITION_MAGIC)))
         continue;
      if((datetime)PositionGetInteger(POSITION_TIME) >= day_start)
         continue;
      sum += FloatingAt(ticket,symbol,day_start);
     }
   return sum;
  }

//+------------------------------------------------------------------+
//| The selected position's result at the day start. Swap already    |
//| charged is part of the day-start value. If that price cannot be  |
//| read, the position's result now is used and the log says so.    |
//+------------------------------------------------------------------+
double CDailyLossGuard::FloatingAt(const ulong ticket,const string symbol,const datetime day_start) const
  {
   double now_result = PositionGetDouble(POSITION_PROFIT) + PositionGetDouble(POSITION_SWAP);
   MqlRates bar[];
   double   profit = 0;
   bool     buy    = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY);
   if(CopyRates(symbol,PERIOD_M1,day_start - 1,1,bar) == 1)
     {
      // Bars are bid prices; a sell closes at the ask, so add that bar's spread.
      double price = buy ? bar[0].close : bar[0].close + bar[0].spread * SymbolInfoDouble(symbol,SYMBOL_POINT);
      if(OrderCalcProfit(buy ? ORDER_TYPE_BUY : ORDER_TYPE_SELL,symbol,PositionGetDouble(POSITION_VOLUME),
                         PositionGetDouble(POSITION_PRICE_OPEN),price,profit))
         return profit + PositionGetDouble(POSITION_SWAP);
     }
   PrintFormat("DailyLossGuard: no %s price at the day start for #%I64u - its result now is used as the day-start value",
               symbol,ticket);
   return now_result;
  }

//+------------------------------------------------------------------+
//| Restart-safe: today's base, day-start floating result and the    |
//| "limit hit" state live in global variables, so a terminal        |
//| restart or a re-attach keeps them.                               |
//+------------------------------------------------------------------+
void CDailyLossGuard::LoadOrStartDay(const datetime day_start)
  {
   m_day_start = day_start;
   ArrayResize(m_fail_pos,0);
   ArrayResize(m_retry_pos,0);
   ArrayResize(m_fail_ord,0);
   ArrayResize(m_retry_ord,0);
   if(GlobalVariableCheck(m_gv + "day") && (datetime)GlobalVariableGet(m_gv + "day") == day_start &&
      GlobalVariableCheck(m_gv + "open0"))
     {
      m_base       = GlobalVariableGet(m_gv + "base");
      m_open_start = GlobalVariableGet(m_gv + "open0");
      m_tripped    = GlobalVariableGet(m_gv + "tripped") > 0.5;
      m_trip_time  = (datetime)GlobalVariableGet(m_gv + "trip_time");
      m_trip_pl    = GlobalVariableGet(m_gv + "trip_pl");
      return;
     }
// New day, or first start today: today's trades are taken out of the balance
   m_base       = AccountInfoDouble(ACCOUNT_BALANCE) - ClosedResult(false);
   m_open_start = StartFloating(day_start);
   m_tripped    = false;
   m_trip_time  = 0;
   m_trip_pl    = 0;
   Save();
  }

//+------------------------------------------------------------------+
void CDailyLossGuard::Save() const
  {
   GlobalVariableSet(m_gv + "day",(double)m_day_start);
   GlobalVariableSet(m_gv + "base",m_base);
   GlobalVariableSet(m_gv + "open0",m_open_start);
   GlobalVariableSet(m_gv + "tripped",m_tripped ? 1.0 : 0.0);
   GlobalVariableSet(m_gv + "trip_time",(double)m_trip_time);
   GlobalVariableSet(m_gv + "trip_pl",m_trip_pl);
  }

//+------------------------------------------------------------------+
double CDailyLossGuard::LimitAmount() const
  {
   if(m_cfg.limit_type == DLG_LIMIT_PERCENT)
      return m_base * m_cfg.limit_percent / 100.0;
   return m_cfg.limit_money;
  }

//+------------------------------------------------------------------+
void CDailyLossGuard::Check()
  {
   m_just_tripped = false;
   datetime day = DayStart(TimeTradeServer());
   if(day != m_day_start)
      LoadOrStartDay(day);

   m_closed_pl = ClosedResult(true);
   m_open_pl   = OpenResult();
   double pl   = DailyResult();

   if(!m_tripped && pl <= -LimitAmount())
      Trip(pl);

   if(m_tripped)
     {
      // Retry on later checks: covers failed closes and trades opened after the hit
      if(m_cfg.close_positions)
         ClosePositions(0);
      else
         if(m_cfg.block_new)
            ClosePositions(m_trip_time);
      if(m_cfg.delete_pending)
         DeleteOrders(0);
      else
         if(m_cfg.block_new)
            DeleteOrders(m_trip_time);
     }

   if(m_cfg.panel)
      DrawPanel();
  }

//+------------------------------------------------------------------+
void CDailyLossGuard::Trip(const double pl)
  {
   m_tripped      = true;
   m_just_tripped = true;
   m_trip_time    = TimeTradeServer();
   m_trip_pl      = pl;
   Save();
   string cur = AccountInfoString(ACCOUNT_CURRENCY);
   Notify(StringFormat("Daily loss limit hit: %.2f %s (limit %.2f %s). Trading blocked until %s.",
                       pl,cur,LimitAmount(),cur,TimeToString(m_day_start + 86400,TIME_DATE | TIME_MINUTES)));
  }

//+------------------------------------------------------------------+
//| Retry bookkeeping. A ticket that failed waits DLG_RETRY_SECONDS  |
//| before the next try, and its failure is logged only the first    |
//| time. Failed() returns true when that first log line is due.     |
//+------------------------------------------------------------------+
bool CDailyLossGuard::MayTry(const ulong &tickets[],const datetime &retry[],const ulong ticket) const
  {
   for(int i = 0; i < ArraySize(tickets); i++)
      if(tickets[i] == ticket)
         return TimeTradeServer() >= retry[i];
   return true;
  }

bool CDailyLossGuard::Failed(ulong &tickets[],datetime &retry[],const ulong ticket)
  {
   for(int i = 0; i < ArraySize(tickets); i++)
      if(tickets[i] == ticket)
        {
         retry[i] = TimeTradeServer() + DLG_RETRY_SECONDS;
         return false;
        }
   int n = ArraySize(tickets);
   ArrayResize(tickets,n + 1);
   ArrayResize(retry,n + 1);
   tickets[n] = ticket;
   retry[n]   = TimeTradeServer() + DLG_RETRY_SECONDS;
   return true;
  }

void CDailyLossGuard::Succeeded(ulong &tickets[],datetime &retry[],const ulong ticket)
  {
   for(int i = 0; i < ArraySize(tickets); i++)
      if(tickets[i] == ticket)
        {
         ArrayRemove(tickets,i,1);
         ArrayRemove(retry,i,1);
         return;
        }
  }

//+------------------------------------------------------------------+
//| opened_after = 0 closes every matching position.                 |
//+------------------------------------------------------------------+
int CDailyLossGuard::ClosePositions(const datetime opened_after)
  {
   int closed = 0;
   if(!m_cfg.close_positions && !m_cfg.block_new)
      return 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0)
         continue;
      string symbol = PositionGetString(POSITION_SYMBOL);
      if(!Matches(symbol,PositionGetInteger(POSITION_MAGIC)))
         continue;
      if(opened_after > 0 && (datetime)PositionGetInteger(POSITION_TIME) < opened_after)
         continue;
      if(!MayTry(m_fail_pos,m_retry_pos,ticket))
         continue;
      m_trade.SetTypeFillingBySymbol(symbol);
      if(m_trade.PositionClose(ticket))
        {
         closed++;
         Succeeded(m_fail_pos,m_retry_pos,ticket);
        }
      else
         if(Failed(m_fail_pos,m_retry_pos,ticket))
            PrintFormat("DailyLossGuard: close #%I64u failed, retcode %u (%s); retrying every %d s, logged once",
                        ticket,m_trade.ResultRetcode(),m_trade.ResultRetcodeDescription(),DLG_RETRY_SECONDS);
     }
   return closed;
  }

//+------------------------------------------------------------------+
int CDailyLossGuard::DeleteOrders(const datetime placed_after)
  {
   int deleted = 0;
   for(int i = OrdersTotal() - 1; i >= 0; i--)
     {
      ulong ticket = OrderGetTicket(i);
      if(ticket == 0)
         continue;
      if(!Matches(OrderGetString(ORDER_SYMBOL),OrderGetInteger(ORDER_MAGIC)))
         continue;
      if(placed_after > 0 && (datetime)OrderGetInteger(ORDER_TIME_SETUP) < placed_after)
         continue;
      if(!MayTry(m_fail_ord,m_retry_ord,ticket))
         continue;
      if(m_trade.OrderDelete(ticket))
        {
         deleted++;
         Succeeded(m_fail_ord,m_retry_ord,ticket);
        }
      else
         if(Failed(m_fail_ord,m_retry_ord,ticket))
            PrintFormat("DailyLossGuard: delete order #%I64u failed, retcode %u; retrying every %d s, logged once",
                        ticket,m_trade.ResultRetcode(),DLG_RETRY_SECONDS);
     }
   return deleted;
  }

//+------------------------------------------------------------------+
void CDailyLossGuard::Notify(const string text) const
  {
   Print("DailyLossGuard: ",text);
   if(MQLInfoInteger(MQL_TESTER))
      return;
   if(m_cfg.alert)
      Alert("DailyLossGuard: ",text);
   if(m_cfg.push)
      SendNotification("DailyLossGuard: " + text);
  }

//+------------------------------------------------------------------+
void CDailyLossGuard::Label(const string name,const int row,const string text,const color clr)
  {
   string id = m_obj + name;
   if(ObjectFind(0,id) < 0)
     {
      ObjectCreate(0,id,OBJ_LABEL,0,0,0);
      ObjectSetInteger(0,id,OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,id,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,id,OBJPROP_HIDDEN,true);
      ObjectSetString(0,id,OBJPROP_FONT,"Consolas");
      ObjectSetInteger(0,id,OBJPROP_FONTSIZE,9);
     }
   ObjectSetInteger(0,id,OBJPROP_XDISTANCE,m_cfg.panel_x + 10);
   ObjectSetInteger(0,id,OBJPROP_YDISTANCE,m_cfg.panel_y + 8 + row * 17);
   ObjectSetInteger(0,id,OBJPROP_COLOR,clr);
   ObjectSetString(0,id,OBJPROP_TEXT,text);
  }

//+------------------------------------------------------------------+
void CDailyLossGuard::DrawPanel()
  {
   string bg = m_obj + "bg";
   if(ObjectFind(0,bg) < 0)
     {
      ObjectCreate(0,bg,OBJ_RECTANGLE_LABEL,0,0,0);
      ObjectSetInteger(0,bg,OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,bg,OBJPROP_XDISTANCE,m_cfg.panel_x);
      ObjectSetInteger(0,bg,OBJPROP_YDISTANCE,m_cfg.panel_y);
      ObjectSetInteger(0,bg,OBJPROP_XSIZE,470);
      ObjectSetInteger(0,bg,OBJPROP_YSIZE,8 + 7 * 17 + 6);
      ObjectSetInteger(0,bg,OBJPROP_BGCOLOR,C'24,28,36');
      ObjectSetInteger(0,bg,OBJPROP_BORDER_TYPE,BORDER_FLAT);
      ObjectSetInteger(0,bg,OBJPROP_COLOR,C'70,78,92');
      ObjectSetInteger(0,bg,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,bg,OBJPROP_HIDDEN,true);
     }

   string cur   = AccountInfoString(ACCOUNT_CURRENCY);
   double limit = LimitAmount();
   double pl    = DailyResult();
   double used  = (limit > 0 && pl < 0) ? -pl / limit * 100.0 : 0.0;
   bool   algo  = TerminalInfoInteger(TERMINAL_TRADE_ALLOWED) && MQLInfoInteger(MQL_TRADE_ALLOWED);

   color  text = C'210,214,222';
   color  st_clr = C'80,200,120';
   string status = "ACTIVE";
   if(m_tripped)
     {
      st_clr = C'235,87,87';
      status = "LIMIT HIT " + TimeToString(m_trip_time,TIME_MINUTES) + " - blocked";
     }
   else
      if(used >= 75.0)
        {
         st_clr = C'242,163,60';
         status = "WARNING - close to the limit";
        }

   string limit_txt = (m_cfg.limit_type == DLG_LIMIT_PERCENT)
                      ? StringFormat("%.2f%% = %.2f %s",m_cfg.limit_percent,limit,cur)
                      : StringFormat("%.2f %s",limit,cur);

   Label("t0",0,"DAILY LOSS GUARD",C'140,170,255');
   Label("t1",1,"Day start   " + TimeToString(m_day_start,TIME_DATE | TIME_MINUTES),text);
   Label("t2",2,StringFormat("Base        %.2f %s",m_base,cur),text);
   Label("t3",3,"Limit       " + limit_txt,text);
   Label("t4",4,StringFormat("Today       %+.2f (closed %+.2f, open %+.2f)",pl,m_closed_pl,m_open_pl - m_open_start),
         pl < 0 ? C'235,140,140' : C'140,220,160');
   Label("t5",5,StringFormat("Used        %.1f%% of limit",used),text);
   Label("t6",6,algo ? "Status      " + status : "Status      ALGO TRADING OFF - cannot close!",
         algo ? st_clr : C'235,87,87');
  }
//+------------------------------------------------------------------+

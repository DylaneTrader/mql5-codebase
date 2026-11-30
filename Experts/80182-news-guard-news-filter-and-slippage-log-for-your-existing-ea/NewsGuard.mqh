//+------------------------------------------------------------------+
//|                                                    NewsGuard.mqh |
//|                                                                  |
//|  A bolt-on safety module for existing MT5 Expert Advisors:       |
//|                                                                  |
//|  1) News filter - tells your EA "do not open NEW trades right    |
//|     now" around economic news releases, using only the built-in  |
//|     MT5 economic calendar (CalendarValueHistory). No DLL, no     |
//|     WebRequest, no external feed.                                |
//|  2) Slippage log - records the difference between the price your |
//|     EA asked for and the price the deal actually filled at, in   |
//|     points, into a CSV file, with running statistics.            |
//|                                                                  |
//|  The module never decides entries by itself and never sends,     |
//|  modifies or closes orders. It only answers questions ("is a     |
//|  news window active?") and keeps records. Your EA keeps full     |
//|  control of every trading decision.                              |
//|                                                                  |
//|  Note about the calendar: the built-in calendar needs a          |
//|  connection to a trade server that provides it. In the Strategy  |
//|  Tester the calendar database can be empty - the module then     |
//|  reports NG_STATUS_CALENDAR_UNAVAILABLE and your EA decides      |
//|  what to do (the example EA has a "fail closed" switch).         |
//+------------------------------------------------------------------+
#property copyright   "Hoshi no Takarabako"
#property version     "1.00"
#property description "News filter (built-in MT5 calendar only) and slippage recorder for existing EAs."
#property description "Guard and measurement only. No trading decisions, no orders."
#property strict

#ifndef NEWSGUARD_MQH
#define NEWSGUARD_MQH

// Which releases count as "news" for the filter.
enum NG_MIN_IMPORTANCE
  {
   NG_IMP_HIGH_ONLY      = 0, // Only high-importance releases
   NG_IMP_HIGH_AND_MEDIUM = 1  // High and medium importance releases
  };

// Health of the calendar data behind the filter.
enum NG_GUARD_STATUS
  {
   NG_STATUS_OK                    = 0, // Calendar data loaded
   NG_STATUS_CALENDAR_UNAVAILABLE  = 1  // Calendar returned nothing (offline / tester)
  };

//+------------------------------------------------------------------+
//| News filter                                                      |
//+------------------------------------------------------------------+
class CNewsGuard
  {
private:
   string            m_symbol;
   string            m_curr1;
   string            m_curr2;
   int               m_beforeMin;
   int               m_afterMin;
   ENUM_CALENDAR_EVENT_IMPORTANCE m_minImportance;
   NG_GUARD_STATUS   m_status;
   datetime          m_loadedUntil;      // events are loaded up to this time
   // Loaded events (parallel arrays)
   datetime          m_times[];
   string            m_names[];
   string            m_currencies[];
   ENUM_CALENDAR_EVENT_IMPORTANCE m_importances[];

   // Two currency codes out of a symbol name: "EURUSD" -> EUR, USD.
   // For names like "XAUUSD" the first code (XAU) simply has no
   // calendar events; use SetCurrencies() to override when needed.
   void DeriveCurrencies(const string symbol)
     {
      string s = symbol;
      StringToUpper(s);
      m_curr1 = (StringLen(s) >= 3) ? StringSubstr(s, 0, 3) : "";
      m_curr2 = (StringLen(s) >= 6) ? StringSubstr(s, 3, 3) : "";
     }

   bool LoadCurrency(const string currency, const datetime from, const datetime to)
     {
      if(StringLen(currency) == 0)
         return true;
      MqlCalendarValue values[];
      int count = CalendarValueHistory(values, from, to, NULL, currency);
      if(count < 0)
         return false;
      for(int i = 0; i < count; i++)
        {
         MqlCalendarEvent ev;
         if(!CalendarEventById(values[i].event_id, ev))
            continue;
         if(ev.importance < m_minImportance)
            continue;
         int n = ArraySize(m_times);
         ArrayResize(m_times, n + 1);
         ArrayResize(m_names, n + 1);
         ArrayResize(m_currencies, n + 1);
         ArrayResize(m_importances, n + 1);
         m_times[n] = values[i].time; // note: the value's time field is named "time" in current MT5 builds
         m_names[n] = ev.name;
         m_currencies[n] = currency;
         m_importances[n] = ev.importance;
        }
      return true;
     }

public:
                     CNewsGuard()
                       : m_symbol(""), m_curr1(""), m_curr2(""),
                         m_beforeMin(30), m_afterMin(15),
                         m_minImportance(CALENDAR_IMPORTANCE_HIGH),
                         m_status(NG_STATUS_CALENDAR_UNAVAILABLE),
                         m_loadedUntil(0)
     {
     }

   // symbol: the chart symbol whose two currencies are watched.
   // blockBeforeMinutes / blockAfterMinutes: the quiet window around
   // each release during which IsBlocked() returns true.
   bool Init(const string symbol, const int blockBeforeMinutes, const int blockAfterMinutes,
             const NG_MIN_IMPORTANCE minImportance)
     {
      m_symbol = symbol;
      m_beforeMin = MathMax(0, blockBeforeMinutes);
      m_afterMin = MathMax(0, blockAfterMinutes);
      m_minImportance = (minImportance == NG_IMP_HIGH_ONLY)
                        ? CALENDAR_IMPORTANCE_HIGH : CALENDAR_IMPORTANCE_MODERATE;
      DeriveCurrencies(symbol);
      m_loadedUntil = 0;
      return true;
     }

   // Override the two watched currencies (empty string = watch only
   // the other one). Useful for metals and indices, e.g. a gold EA
   // usually only cares about USD releases.
   void SetCurrencies(const string curr1, const string curr2)
     {
      m_curr1 = curr1;
      m_curr2 = curr2;
      m_loadedUntil = 0; // force a reload with the new pair
     }

   // (Re)load the events around 'now'. Call this on a timer or on a
   // new bar - not on every tick. It keeps a horizon of one day
   // ahead so NextEvent() can answer as well.
   bool Refresh(const datetime now)
     {
      if(m_loadedUntil > now && m_status == NG_STATUS_OK)
         return true; // still covered by the previous load
      ArrayResize(m_times, 0);
      ArrayResize(m_names, 0);
      ArrayResize(m_currencies, 0);
      ArrayResize(m_importances, 0);
      datetime from = now - m_afterMin * 60 - 3600;
      datetime to = now + 86400; // one day ahead
      bool ok1 = LoadCurrency(m_curr1, from, to);
      bool ok2 = LoadCurrency(m_curr2, from, to);
      m_status = (ok1 && ok2) ? NG_STATUS_OK : NG_STATUS_CALENDAR_UNAVAILABLE;
      m_loadedUntil = now + 3600; // reload at least once an hour
      return (m_status == NG_STATUS_OK);
     }

   NG_GUARD_STATUS Status() const { return m_status; }

   // True while 'now' is inside the quiet window of any loaded
   // release. When true, 'reason' says which release and when, in
   // plain words, so you can log it or show it on the chart.
   bool IsBlocked(const datetime now, string &reason)
     {
      reason = "";
      for(int i = 0; i < ArraySize(m_times); i++)
        {
         datetime start = m_times[i] - m_beforeMin * 60;
         datetime end = m_times[i] + m_afterMin * 60;
         if(now >= start && now <= end)
           {
            reason = StringFormat("%s (%s) at %s - within the %d min before / %d min after window",
                                  m_names[i], m_currencies[i],
                                  TimeToString(m_times[i], TIME_DATE | TIME_MINUTES),
                                  m_beforeMin, m_afterMin);
            return true;
           }
        }
      return false;
     }

   // The next upcoming release at or after 'now'. Returns false when
   // none is inside the loaded horizon.
   bool NextEvent(const datetime now, datetime &when, string &name, string &currency)
     {
      when = 0;
      name = "";
      currency = "";
      for(int i = 0; i < ArraySize(m_times); i++)
        {
         if(m_times[i] >= now && (when == 0 || m_times[i] < when))
           {
            when = m_times[i];
            name = m_names[i];
            currency = m_currencies[i];
           }
        }
      return (when != 0);
     }

   int EventCount() const { return ArraySize(m_times); }
   string Currency1() const { return m_curr1; }
   string Currency2() const { return m_curr2; }
  };

//+------------------------------------------------------------------+
//| Slippage recorder                                                |
//|                                                                  |
//| Workflow: when your EA sends an order, it calls NoteRequest()    |
//| with the order ticket and the price it asked for. When the deal  |
//| arrives (OnTradeTransaction, TRADE_TRANSACTION_DEAL_ADD), call   |
//| OnDeal() with the deal ticket. The recorder looks the requested  |
//| price up, computes slippage in points (positive = the fill was   |
//| worse than requested, for both buys and sells), appends one CSV  |
//| line and updates the running statistics.                         |
//+------------------------------------------------------------------+
class CSlippageLog
  {
private:
   string   m_fileName;
   bool     m_useCommon;
   bool     m_ready;
   // Noted requests (parallel arrays): order ticket -> asked price
   ulong    m_tickets[];
   double   m_prices[];
   // Running statistics (slippage in points, positive = adverse)
   int      m_count;
   double   m_sum;
   double   m_maxAdverse;
   int      m_unnoted;   // deals whose request price was never noted

   int Flags(const int extra) const
     {
      int f = extra | FILE_TXT | FILE_ANSI;
      if(m_useCommon)
         f |= FILE_COMMON;
      return f;
     }

public:
                     CSlippageLog()
                       : m_fileName("SlippageLog.csv"), m_useCommon(false), m_ready(false),
                         m_count(0), m_sum(0.0), m_maxAdverse(0.0), m_unnoted(0)
     {
     }

   bool Init(const string fileName, const bool useCommonFiles)
     {
      m_fileName = fileName;
      m_useCommon = useCommonFiles;
      // Create the file with a header when it does not exist yet.
      if(!FileIsExist(m_fileName, m_useCommon ? FILE_COMMON : 0))
        {
         int h = FileOpen(m_fileName, Flags(FILE_WRITE));
         if(h == INVALID_HANDLE)
           {
            Print("NewsGuard slippage: cannot create '", m_fileName, "'. Error ", GetLastError());
            m_ready = false;
            return false;
           }
         FileWriteString(h, "time;symbol;deal;order;type;volume;requested;executed;slippage_points\r\n");
         FileClose(h);
        }
      m_ready = true;
      return true;
     }

   // Remember the price your EA asked for, keyed by the order
   // ticket returned by OrderSend / CTrade.
   void NoteRequest(const ulong orderTicket, const double requestedPrice)
     {
      for(int i = 0; i < ArraySize(m_tickets); i++)
        {
         if(m_tickets[i] == orderTicket)
           {
            m_prices[i] = requestedPrice;
            return;
           }
        }
      int n = ArraySize(m_tickets);
      ArrayResize(m_tickets, n + 1);
      ArrayResize(m_prices, n + 1);
      m_tickets[n] = orderTicket;
      m_prices[n] = requestedPrice;
     }

   // Record one executed deal. Returns the slippage in points, or
   // 0 when the deal could not be read. Deals whose request price
   // was never noted are written with requested = executed and are
   // counted separately (see UnnotedCount()).
   double OnDeal(const ulong dealTicket)
     {
      if(!m_ready)
         return 0.0;
      if(!HistoryDealSelect(dealTicket))
         return 0.0;
      long entry = HistoryDealGetInteger(dealTicket, DEAL_ENTRY);
      if(entry != DEAL_ENTRY_IN && entry != DEAL_ENTRY_INOUT)
         return 0.0; // only entries carry an entry slippage

      ulong orderTicket = (ulong)HistoryDealGetInteger(dealTicket, DEAL_ORDER);
      string symbol = HistoryDealGetString(dealTicket, DEAL_SYMBOL);
      long type = HistoryDealGetInteger(dealTicket, DEAL_TYPE);
      double volume = HistoryDealGetDouble(dealTicket, DEAL_VOLUME);
      double executed = HistoryDealGetDouble(dealTicket, DEAL_PRICE);
      datetime when = (datetime)HistoryDealGetInteger(dealTicket, DEAL_TIME);

      double requested = 0.0;
      bool noted = false;
      for(int i = 0; i < ArraySize(m_tickets); i++)
        {
         if(m_tickets[i] == orderTicket)
           {
            requested = m_prices[i];
            noted = true;
            // forget the note so the arrays stay small
            for(int j = i; j < ArraySize(m_tickets) - 1; j++)
              {
               m_tickets[j] = m_tickets[j + 1];
               m_prices[j] = m_prices[j + 1];
              }
            ArrayResize(m_tickets, ArraySize(m_tickets) - 1);
            ArrayResize(m_prices, ArraySize(m_prices) - 1);
            break;
           }
        }
      if(!noted)
        {
         requested = executed;
         m_unnoted++;
        }

      double point = SymbolInfoDouble(symbol, SYMBOL_POINT);
      if(point <= 0)
         point = _Point;
      double slippage = 0.0;
      if(type == DEAL_TYPE_BUY)
         slippage = (executed - requested) / point;   // paid more = adverse
      else if(type == DEAL_TYPE_SELL)
         slippage = (requested - executed) / point;   // received less = adverse

      m_count++;
      m_sum += slippage;
      if(slippage > m_maxAdverse)
         m_maxAdverse = slippage;

      int h = FileOpen(m_fileName, Flags(FILE_READ | FILE_WRITE));
      if(h != INVALID_HANDLE)
        {
         FileSeek(h, 0, SEEK_END);
         string line = StringFormat("%s;%s;%I64u;%I64u;%s;%.2f;%.5f;%.5f;%.1f\r\n",
                                    TimeToString(when, TIME_DATE | TIME_SECONDS),
                                    symbol, dealTicket, orderTicket,
                                    (type == DEAL_TYPE_BUY ? "buy" : "sell"),
                                    volume, requested, executed, slippage);
         FileWriteString(h, line);
         FileClose(h);
        }
      return slippage;
     }

   int Count() const { return m_count; }
   int UnnotedCount() const { return m_unnoted; }
   double AveragePoints() const { return (m_count > 0) ? m_sum / m_count : 0.0; }
   double MaxAdversePoints() const { return m_maxAdverse; }

   string Summary() const
     {
      return StringFormat("fills recorded: %d, average slippage %.1f points, worst %.1f points, unnoted %d",
                          m_count, AveragePoints(), m_maxAdverse, m_unnoted);
     }
  };

#endif // NEWSGUARD_MQH
//+------------------------------------------------------------------+

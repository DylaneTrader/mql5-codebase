//+------------------------------------------------------------------+
//|                                                   BrokerTime.mqh |
//|                                         Muhammad Muqeem Korejo   |
//|                                                                  |
//| Broker (server) time <-> UTC <-> New York, London, Frankfurt,    |
//| Sydney, Tokyo or any fixed offset, with the summer time rules    |
//| written out, so it works the same in live trading and in the     |
//| Strategy Tester and for any date in the past.                    |
//|                                                                  |
//| - The rules: USA (since 2007: 2nd Sunday of March to 1st Sunday  |
//|   of November; 1987 - 2006: 1st Sunday of April to the last      |
//|   Sunday of October), Europe and UK (since 1996: last Sunday of  |
//|   March to last Sunday of October, 01:00 UTC), Sydney (since     |
//|   2008: 1st Sunday of October to 1st Sunday of April; before     |
//|   2008 approximated), Tokyo (none).                              |
//| - The broker's clock: GMT+2 / GMT+3 changing on the US dates     |
//|   (New York + 7 h), GMT+2 / GMT+3 changing on the European dates |
//|   or a fixed GMT offset. It can be set by hand or found from the |
//|   Friday closes of a currency symbol (the forex market closes at |
//|   17:00 New York), which works in the Strategy Tester as well.   |
//| - A local time that does not exist (the hour that is skipped in  |
//|   spring) is read with the winter offset; a local time that      |
//|   exists twice (the hour that is repeated in autumn) is read as  |
//|   the first one (summer time). These are the same choices that   |
//|   Python's zoneinfo makes (fold = 0).                            |
//+------------------------------------------------------------------+
#ifndef BROKER_TIME_MQH
#define BROKER_TIME_MQH

#define BT_HOUR 3600
#define BT_DAY  86400

enum ENUM_BT_ZONE
  {
   BT_UTC       = 0, // UTC
   BT_NEW_YORK  = 1, // New York (EST / EDT)
   BT_LONDON    = 2, // London (GMT / BST)
   BT_FRANKFURT = 3, // Frankfurt, Central Europe (CET / CEST)
   BT_SYDNEY    = 4, // Sydney (AEST / AEDT)
   BT_TOKYO     = 5, // Tokyo (JST, no summer time)
   BT_SERVER    = 6, // Broker server time
   BT_FIXED     = 7  // Fixed UTC offset (SetFixedZone)
  };

enum ENUM_BT_SERVER
  {
   BT_SERVER_US    = 0, // GMT+2 / GMT+3, summer time on the US dates (New York + 7 hours)
   BT_SERVER_EU    = 1, // GMT+2 / GMT+3, summer time on the European dates
   BT_SERVER_FIXED = 2  // Fixed GMT offset, no summer time
  };

class CBrokerTime
  {
private:
   ENUM_BT_SERVER    m_serverMode;
   long              m_serverOffset;      // seconds, used by BT_SERVER_FIXED
   long              m_fixedZone;         // seconds, used by the zone BT_FIXED
   double            m_confidence;        // share of the Friday closes that agreed with the detected clock

   //--- calendar helpers (UTC seconds since 1970)
   long              MakeDate(const int y, const int m, const int d)
     {
      MqlDateTime s;
      ZeroMemory(s);
      s.year = y;
      s.mon = m;
      s.day = d;
      return (long)StructToTime(s);
     }
   int               WeekDay(const long t) { return (int)((t / BT_DAY + 4) % 7); }   // 0 = Sunday
   long              NthSunday(const int y, const int m, const int n)
     {
      long first = MakeDate(y, m, 1);
      return first + (long)((7 - WeekDay(first)) % 7 + 7 * (n - 1)) * BT_DAY;
     }
   long              LastSunday(const int y, const int m)
     {
      long last = (m == 12 ? MakeDate(y + 1, 1, 1) : MakeDate(y, m + 1, 1)) - BT_DAY;
      return last - (long)WeekDay(last) * BT_DAY;
     }
   int               YearOf(const long utc)
     {
      MqlDateTime d;
      TimeToStruct((datetime)utc, d);
      return d.year;
     }

   //--- the moments (UTC) at which summer time starts and ends in the year y
   long              UsOn(const int y)  { return y >= 2007 ? NthSunday(y, 3, 2) + 7 * BT_HOUR : NthSunday(y, 4, 1) + 7 * BT_HOUR; }
   long              UsOff(const int y) { return y >= 2007 ? NthSunday(y, 11, 1) + 6 * BT_HOUR : LastSunday(y, 10) + 6 * BT_HOUR; }
   long              EuOn(const int y)  { return LastSunday(y, 3) + BT_HOUR; }
   long              EuOff(const int y) { return LastSunday(y, 10) + BT_HOUR; }
   //--- Sydney: summer time covers the turn of the year, so it ends in April and starts in October
   long              AuEnd(const int y)   { return (y >= 2008 ? NthSunday(y, 4, 1) : LastSunday(y, 3)) - 8 * BT_HOUR; }     // 03:00 AEDT
   long              AuStart(const int y) { return (y >= 2008 ? NthSunday(y, 10, 1) : LastSunday(y, 10)) - 8 * BT_HOUR; }   // 02:00 AEST

   bool              UsSummer(const long utc) { int y = YearOf(utc); return utc >= UsOn(y) && utc < UsOff(y); }
   bool              EuSummer(const long utc) { int y = YearOf(utc); return utc >= EuOn(y) && utc < EuOff(y); }
   bool              AuSummer(const long utc) { int y = YearOf(utc); return utc < AuEnd(y) || utc >= AuStart(y); }

   //--- does the zone use summer time at this UTC moment (the server zone follows the broker's rule)
   bool              InSummer(const ENUM_BT_ZONE zone, const long utc)
     {
      switch(zone)
        {
         case BT_NEW_YORK:  return UsSummer(utc);
         case BT_LONDON:
         case BT_FRANKFURT: return EuSummer(utc);
         case BT_SYDNEY:    return AuSummer(utc);
         case BT_SERVER:    return m_serverMode == BT_SERVER_US ? UsSummer(utc) : (m_serverMode == BT_SERVER_EU ? EuSummer(utc) : false);
        }
      return false;
     }
   //--- winter (standard) and summer offsets of a zone, in seconds
   void              Offsets(const ENUM_BT_ZONE zone, long &winter, long &summer)
     {
      switch(zone)
        {
         case BT_NEW_YORK:  winter = -5 * BT_HOUR; summer = -4 * BT_HOUR; return;
         case BT_LONDON:    winter = 0;            summer = BT_HOUR;      return;
         case BT_FRANKFURT: winter = BT_HOUR;      summer = 2 * BT_HOUR;  return;
         case BT_SYDNEY:    winter = 10 * BT_HOUR; summer = 11 * BT_HOUR; return;
         case BT_TOKYO:     winter = summer = 9 * BT_HOUR;                return;
         case BT_FIXED:     winter = summer = m_fixedZone;                return;
         case BT_SERVER:
            if(m_serverMode == BT_SERVER_FIXED)
               winter = summer = m_serverOffset;
            else
              {
               winter = 2 * BT_HOUR;
               summer = 3 * BT_HOUR;
              }
            return;
        }
      winter = summer = 0;
     }

public:
                     CBrokerTime() : m_serverMode(BT_SERVER_US), m_serverOffset(0), m_fixedZone(0), m_confidence(0.0) {}

   //--- the broker's clock, by hand
   void              SetServer(const ENUM_BT_SERVER mode, const double fixedGmtOffsetHours = 0.0)
     {
      m_serverMode = mode;
      m_serverOffset = (long)MathRound(fixedGmtOffsetHours * 3600.0);
     }
   void              SetFixedZone(const double utcOffsetHours) { m_fixedZone = (long)MathRound(utcOffsetHours * 3600.0); }
   ENUM_BT_SERVER    ServerMode()   { return m_serverMode; }
   double            ServerFixedOffsetHours() { return m_serverOffset / 3600.0; }
   double            Confidence()   { return m_confidence; }

   //--- offset of a zone from UTC at the UTC moment utc, in seconds
   long              OffsetAt(const ENUM_BT_ZONE zone, const long utc)
     {
      long w, s;
      Offsets(zone, w, s);
      return InSummer(zone, utc) ? s : w;
     }
   bool              IsSummerTime(const ENUM_BT_ZONE zone, const long utc) { return InSummer(zone, utc); }

   //--- UTC -> the wall clock of the zone (as a datetime without a zone)
   datetime          UtcToZone(const ENUM_BT_ZONE zone, const long utc) { return (datetime)(utc + OffsetAt(zone, utc)); }
   //--- the wall clock of the zone -> UTC (see the notes at the top for the skipped and the repeated hour)
   long              ZoneToUtc(const ENUM_BT_ZONE zone, const long local)
     {
      long w, s;
      Offsets(zone, w, s);
      if(w == s)
         return local - w;
      long uSummer = local - s, uWinter = local - w;
      bool okSummer = InSummer(zone, uSummer);
      bool okWinter = !InSummer(zone, uWinter);
      if(okSummer)                          // also when the hour exists twice: the first one
         return uSummer;
      if(okWinter)
         return uWinter;
      return uWinter;                       // the skipped hour: the winter offset
     }
   //--- server time <-> UTC
   long              ServerToUtc(const long server) { return ZoneToUtc(BT_SERVER, server); }
   long              UtcToServer(const long utc)    { return utc + OffsetAt(BT_SERVER, utc); }
   //--- the same moment in another zone: from a time of one zone to a time of another
   datetime          Convert(const ENUM_BT_ZONE from, const ENUM_BT_ZONE to, const long t)
     {
      return UtcToZone(to, ZoneToUtc(from, t));
     }
   //--- a wall-clock time of a zone on a given calendar day -> broker server time (for drawing lines on a chart)
   datetime          ZoneTimeToServer(const ENUM_BT_ZONE zone, const int year, const int month, const int day, const int hour, const int minute)
     {
      long local = MakeDate(year, month, day) + hour * BT_HOUR + minute * 60;
      return (datetime)UtcToServer(ZoneToUtc(zone, local));
     }
   //--- the first moment (UTC) after utc at which the zone changes its offset, 0 when it never does
   long              NextChange(const ENUM_BT_ZONE zone, const long utc)
     {
      if(zone == BT_UTC || zone == BT_TOKYO || zone == BT_FIXED || (zone == BT_SERVER && m_serverMode == BT_SERVER_FIXED))
         return 0;
      int y = YearOf(utc);
      long best = 0;
      for(int yy = y; yy <= y + 1; yy++)
        {
         long a, b;
         if(zone == BT_NEW_YORK || (zone == BT_SERVER && m_serverMode == BT_SERVER_US))
           {
            a = UsOn(yy);
            b = UsOff(yy);
           }
         else
            if(zone == BT_SYDNEY)
              {
               a = AuEnd(yy);
               b = AuStart(yy);
              }
            else
              {
               a = EuOn(yy);
               b = EuOff(yy);
              }
         if(a > utc && (best == 0 || a < best))
            best = a;
         if(b > utc && (best == 0 || b < best))
            best = b;
        }
      return best;
     }
   //--- the difference in hours between two zones at a UTC moment (New York to London: 5, or 4 in the weeks
   //--- in which only one of them has changed its clock)
   double            DifferenceHours(const ENUM_BT_ZONE a, const ENUM_BT_ZONE b, const long utc)
     {
      return (OffsetAt(a, utc) - OffsetAt(b, utc)) / 3600.0;
     }
   string            Abbreviation(const ENUM_BT_ZONE zone, const long utc)
     {
      bool s = InSummer(zone, utc);
      switch(zone)
        {
         case BT_UTC:       return "UTC";
         case BT_NEW_YORK:  return s ? "EDT" : "EST";
         case BT_LONDON:    return s ? "BST" : "GMT";
         case BT_FRANKFURT: return s ? "CEST" : "CET";
         case BT_SYDNEY:    return s ? "AEDT" : "AEST";
         case BT_TOKYO:     return "JST";
        }
      return OffsetText(OffsetAt(zone, utc));
     }
   string            ZoneName(const ENUM_BT_ZONE zone)
     {
      switch(zone)
        {
         case BT_UTC:       return "UTC";
         case BT_NEW_YORK:  return "New York";
         case BT_LONDON:    return "London";
         case BT_FRANKFURT: return "Frankfurt";
         case BT_SYDNEY:    return "Sydney";
         case BT_TOKYO:     return "Tokyo";
         case BT_SERVER:    return "Server";
        }
      return "Fixed";
     }
   //--- "GMT+3", "GMT-4", "GMT+5:30"
   string            OffsetText(const long seconds)
     {
      long a = seconds < 0 ? -seconds : seconds;
      string s = StringFormat("GMT%s%d", seconds < 0 ? "-" : "+", (int)(a / BT_HOUR));
      if(a % BT_HOUR != 0)
         s += StringFormat(":%02d", (int)(a % BT_HOUR / 60));
      return s;
     }

   //--- Detect the broker's clock from the Friday closes of a currency symbol (H1 history, up to 40 weekends).
   //--- The forex market closes at 17:00 New York time, so the right clock turns every close into 17:00 New York.
   //--- Returns false when there is not enough history; Confidence() tells how many closes agreed.
   bool              DetectFromHistory(const string symbol)
     {
      datetime t[];
      int n = CopyTime(symbol, PERIOD_H1, 0, 4000, t);
      if(n < 300)
         return false;
      long closes[40];
      int weekends = 0;
      for(int i = n - 1; i > 0 && weekends < 40; i--)
        {
         long last = (long)t[i - 1];
         int wd = WeekDay(last);
         if((long)t[i] - last < 40 * BT_HOUR || (wd != 5 && wd != 6))
            continue;
         closes[weekends++] = last + BT_HOUR;   // the first moment without a quote, in server time
        }
      if(weekends < 4)
         return false;
      //--- candidates: US dates, EU dates, then fixed offsets GMT-12 .. GMT+14
      int bestMatches = -1, bestKind = 0;
      for(int cand = 0; cand < 29; cand++)
        {
         ENUM_BT_SERVER mode = cand == 0 ? BT_SERVER_US : (cand == 1 ? BT_SERVER_EU : BT_SERVER_FIXED);
         double off = cand >= 2 ? (cand - 2) - 12 : 0.0;
         SetServer(mode, off);
         int matches = 0;
         for(int w = 0; w < weekends; w++)
           {
            long utc = ServerToUtc(closes[w]);
            long ny = (long)UtcToZone(BT_NEW_YORK, utc);
            if(ny % BT_DAY == 17 * BT_HOUR)
               matches++;
           }
         if(matches > bestMatches)
           {
            bestMatches = matches;
            bestKind = cand;
           }
        }
      if(bestKind == 0)
         SetServer(BT_SERVER_US);
      else
         if(bestKind == 1)
            SetServer(BT_SERVER_EU);
         else
            SetServer(BT_SERVER_FIXED, (bestKind - 2) - 12);
      m_confidence = (double)bestMatches / weekends;
      return bestMatches > 0;
     }
   //--- live only: the server's GMT offset from the terminal clocks (TimeGMT comes from the PC clock), rounded to 15 minutes.
   //--- Returns false when the clocks are not usable (not connected, strange result).
   bool              LiveOffsetSeconds(long &offset)
     {
      if(MQLInfoInteger(MQL_TESTER) || !TerminalInfoInteger(TERMINAL_CONNECTED))
         return false;
      long diff = (long)TimeTradeServer() - (long)TimeGMT();
      long off = (long)MathRound(diff / 900.0) * 900;
      if(off < -12 * BT_HOUR || off > 14 * BT_HOUR)
         return false;
      offset = off;
      return true;
     }
  };

#endif

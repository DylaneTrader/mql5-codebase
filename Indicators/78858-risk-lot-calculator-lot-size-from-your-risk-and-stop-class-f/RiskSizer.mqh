//+------------------------------------------------------------------+
//|                                                    RiskSizer.mqh |
//|                                         Muhammad Muqeem Korejo   |
//|                                                                  |
//| Lot size from the money you accept to lose and the stop         |
//| distance, for every kind of symbol (forex, metals, indices,      |
//| crypto, stocks) and every account currency, including cent       |
//| accounts.                                                        |
//|                                                                  |
//| - In an Expert Advisor or a script the loss of one lot at the    |
//|   stop is asked from the platform itself (OrderCalcProfit), and  |
//|   the margin from OrderCalcMargin. The MetaTrader 5 platform does|
//|   not allow these two functions in an indicator (error 4014), so |
//|   there the tick formula is used: distance / tick size x tick    |
//|   value (loss); the margin is then not known and not checked.    |
//| - The lot is rounded DOWN to the volume step, never up.          |
//| - A lot below the minimum is NOT silently raised: the result     |
//|   says so and shows the real risk of the minimum lot.            |
//| - The maximum volume, the total volume limit of the symbol, the  |
//|   stop level and the free margin are checked.                    |
//| - Commission per lot (round turn) can be added to the risk.      |
//+------------------------------------------------------------------+
#ifndef RISK_SIZER_MQH
#define RISK_SIZER_MQH

enum ENUM_RS_BASE
  {
   RS_BASE_BALANCE     = 0, // Balance
   RS_BASE_EQUITY      = 1, // Equity
   RS_BASE_FREE_MARGIN = 2  // Free margin
  };

//--- flags of a result (combine with |)
#define RS_F_BELOW_MIN     1     // the lot for this risk is below the minimum lot
#define RS_F_ABOVE_MAX     2     // the lot was cut to the maximum lot
#define RS_F_VOLUME_LIMIT  4     // the lot was cut to the volume the symbol still allows
#define RS_F_STOPS_LEVEL   8     // the stop is closer than the broker's stop level
#define RS_F_MARGIN        16    // the lot was cut to what the free margin allows
#define RS_F_WRONG_SIDE    32    // the stop is on the wrong side of the entry (or zero distance)
#define RS_F_NO_DATA       64    // no price / tick data for the symbol
#define RS_F_BAD_INPUT     128   // zero or negative risk
#define RS_F_MIN_USED      256   // the minimum lot was used on request, the real risk is higher
#define RS_F_TICK_FORMULA  512   // information: the loss came from the tick formula (indicator), not from OrderCalcProfit

struct SRsResult
  {
   int               flags;
   double            lots;             // the lot to trade (0 = none)
   double            lotsExact;        // before rounding
   double            riskWanted;       // money
   double            riskActual;       // money lost at the stop with these lots (commission included)
   double            lossPerLot;       // money lost at the stop by 1.00 lot (without commission)
   double            stopDistance;     // price
   double            marginNeeded;     // money
   double            freeMarginAfter;  // money
   double            riskOfMinLot;     // money lost at the stop with the minimum lot (commission included)
  };

class CRiskSizer
  {
private:
   string            m_symbol;
   bool              m_ok;
   bool              m_useMinLot;
   bool              m_checkMargin;
   bool              m_platform;       // OrderCalcProfit / OrderCalcMargin may be used (not in an indicator)
   double            m_commission;   // money per 1.00 lot, round turn
   double            m_vMin, m_vMax, m_vStep, m_vLimit;
   int               m_stepDigits;
   double            m_tickSize, m_tickValue, m_tickValueLoss, m_tickValueProfit, m_point;
   long              m_stopsLevel;

   int               StepDigits(const double step)
     {
      int d = 0;
      double s = step;
      while(d < 8 && MathAbs(s - MathRound(s)) > 1e-9)
        {
         s *= 10.0;
         d++;
        }
      return d;
     }
   bool              IsBuy(const ENUM_ORDER_TYPE t)
     {
      return t == ORDER_TYPE_BUY || t == ORDER_TYPE_BUY_LIMIT || t == ORDER_TYPE_BUY_STOP || t == ORDER_TYPE_BUY_STOP_LIMIT;
     }
   ENUM_ORDER_TYPE   Market(const ENUM_ORDER_TYPE t) { return IsBuy(t) ? ORDER_TYPE_BUY : ORDER_TYPE_SELL; }
   //--- volume already used on the symbol (positions and pending orders), for the volume limit
   double            UsedVolume()
     {
      double v = 0.0;
      for(int i = PositionsTotal() - 1; i >= 0; i--)
        {
         ulong tk = PositionGetTicket(i);
         if(tk > 0 && PositionGetString(POSITION_SYMBOL) == m_symbol)
            v += PositionGetDouble(POSITION_VOLUME);
        }
      for(int i = OrdersTotal() - 1; i >= 0; i--)
        {
         ulong tk = OrderGetTicket(i);
         if(tk > 0 && OrderGetString(ORDER_SYMBOL) == m_symbol)
            v += OrderGetDouble(ORDER_VOLUME_CURRENT);
        }
      return v;
     }

public:
                     CRiskSizer() : m_ok(false), m_useMinLot(false), m_checkMargin(true), m_platform(MQLInfoInteger(MQL_PROGRAM_TYPE) != PROGRAM_INDICATOR), m_commission(0.0), m_vMin(0), m_vMax(0), m_vStep(0), m_vLimit(0),
                     m_stepDigits(2), m_tickSize(0), m_tickValue(0), m_tickValueLoss(0), m_tickValueProfit(0), m_point(0), m_stopsLevel(0) {}

   //--- read the specification of the symbol (selects it in the Market Watch if needed)
   bool              Init(const string symbol)
     {
      m_symbol = symbol;
      m_ok = false;
      if(!SymbolSelect(symbol, true))
         return false;
      m_vMin   = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MIN);
      m_vMax   = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MAX);
      m_vStep  = SymbolInfoDouble(symbol, SYMBOL_VOLUME_STEP);
      m_vLimit = SymbolInfoDouble(symbol, SYMBOL_VOLUME_LIMIT);
      m_tickSize      = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_SIZE);
      m_tickValue     = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_VALUE);
      m_tickValueLoss = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_VALUE_LOSS);
      m_tickValueProfit = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_VALUE_PROFIT);
      m_point         = SymbolInfoDouble(symbol, SYMBOL_POINT);
      m_stopsLevel    = SymbolInfoInteger(symbol, SYMBOL_TRADE_STOPS_LEVEL);
      //--- right after a terminal start the tick data can still be empty: the caller tries again later
      if(m_vStep <= 0.0 || m_vMin <= 0.0 || m_vMax <= 0.0 || m_tickSize <= 0.0 || (m_tickValueLoss <= 0.0 && m_tickValue <= 0.0) || m_point <= 0.0)
         return false;
      m_stepDigits = StepDigits(m_vStep);
      m_ok = true;
      return true;
     }
   void              SetCommissionPerLot(const double money) { m_commission = MathMax(0.0, money); }
   void              SetUseMinLot(const bool use) { m_useMinLot = use; }
   void              SetCheckMargin(const bool check) { m_checkMargin = check; }
   //--- true = ask the platform (default outside indicators); false = tick formula only (for tests)
   void              SetUsePlatform(const bool use) { m_platform = use && MQLInfoInteger(MQL_PROGRAM_TYPE) != PROGRAM_INDICATOR; }
   bool              UsesPlatform() { return m_platform; }
   string            Symbol() { return m_symbol; }
   double            MinLot() { return m_vMin; }
   double            MaxLot() { return m_vMax; }
   double            LotStep() { return m_vStep; }

   //--- the money the risk is a share of
   double            Base(const ENUM_RS_BASE base)
     {
      switch(base)
        {
         case RS_BASE_EQUITY:      return AccountInfoDouble(ACCOUNT_EQUITY);
         case RS_BASE_FREE_MARGIN: return AccountInfoDouble(ACCOUNT_MARGIN_FREE);
        }
      return AccountInfoDouble(ACCOUNT_BALANCE);
     }
   //--- a lot rounded DOWN to the volume step
   double            RoundDown(const double lots)
     {
      if(m_vStep <= 0.0)
         return 0.0;
      return NormalizeDouble(MathFloor(lots / m_vStep + 1e-9) * m_vStep, m_stepDigits);
     }
   //--- the price at which a new market order is opened (ask for a buy, bid for a sell)
   double            MarketPrice(const ENUM_ORDER_TYPE type)
     {
      return SymbolInfoDouble(m_symbol, IsBuy(type) ? SYMBOL_ASK : SYMBOL_BID);
     }
   //--- money lost by 1.00 lot between entry and stop (positive); fromPlatform tells where the number came from
   double            LossPerLot(const ENUM_ORDER_TYPE type, const double entry, const double stop, bool &fromPlatform)
     {
      //--- the platform rounds the money of OrderCalcProfit to cents, so a small loss of one lot would be
      //--- imprecise: ask for a big volume (the loss grows with it) and divide
      double volumes[3] = {100.0, 10000.0, 1000000.0};
      double perLot = 0.0;
      fromPlatform = false;
      for(int i = 0; i < 3 && m_platform; i++)
        {
         double profit = 0.0;
         if(!OrderCalcProfit(Market(type), m_symbol, volumes[i], entry, stop, profit) || profit >= 0.0)
           {
            if(i == 0 && OrderCalcProfit(Market(type), m_symbol, 1.0, entry, stop, profit) && profit < 0.0)
              {
               perLot = -profit;
               fromPlatform = true;
              }
            break;
           }
         perLot = -profit / volumes[i];
         fromPlatform = true;
         if(-profit >= 1000.0)
            break;
        }
      if(fromPlatform)
         return perLot;
      double tv = m_tickValueLoss > 0.0 ? m_tickValueLoss : m_tickValue;
      if(m_tickSize <= 0.0 || tv <= 0.0)
         return 0.0;
      return MathAbs(entry - stop) / m_tickSize * tv;
     }
   //--- profit (or loss, negative) of a position with these lots from entry to price, from the platform
   double            MoneyAt(const ENUM_ORDER_TYPE type, const double lots, const double entry, const double price)
     {
      double profit = 0.0;
      if(m_platform && OrderCalcProfit(Market(type), m_symbol, lots, entry, price, profit))
         return profit;
      //--- tick formula: the tick value of a gain and of a loss can differ (conversion of the profit currency)
      double move = IsBuy(type) ? price - entry : entry - price;
      double tvp = m_tickValueProfit > 0.0 ? m_tickValueProfit : m_tickValue;
      double tvl = m_tickValueLoss > 0.0 ? m_tickValueLoss : m_tickValue;
      if(m_tickSize <= 0.0)
         return 0.0;
      return move / m_tickSize * (move >= 0.0 ? tvp : tvl) * lots;
     }

   //--- the lot for a risk in money
   bool              Calc(const ENUM_ORDER_TYPE type, const double entry, const double stop, const double riskMoney, SRsResult &r)
     {
      ZeroMemory(r);
      r.riskWanted = riskMoney;
      if(!m_ok && m_symbol != "")
         Init(m_symbol);      // the data may have arrived since the first try
      if(!m_ok)
        {
         r.flags |= RS_F_NO_DATA;
         return false;
        }
      if(riskMoney <= 0.0 || entry <= 0.0 || stop <= 0.0)
        {
         r.flags |= RS_F_BAD_INPUT;
         return false;
        }
      bool buy = IsBuy(type);
      if(buy ? stop >= entry : stop <= entry)
        {
         r.flags |= RS_F_WRONG_SIDE;
         return false;
        }
      r.stopDistance = MathAbs(entry - stop);
      bool platform;
      r.lossPerLot = LossPerLot(type, entry, stop, platform);
      if(r.lossPerLot <= 0.0)
        {
         r.flags |= RS_F_NO_DATA;
         return false;
        }
      if(!platform)
         r.flags |= RS_F_TICK_FORMULA;
      double cost = r.lossPerLot + m_commission;
      r.riskOfMinLot = m_vMin * cost;
      //--- the stop level (a market order: from the price at which it would be closed)
      double level = (double)m_stopsLevel * m_point;
      if(level > 0.0)
        {
         double ref = (type == ORDER_TYPE_BUY || type == ORDER_TYPE_SELL) ? SymbolInfoDouble(m_symbol, buy ? SYMBOL_BID : SYMBOL_ASK) : entry;
         if(ref > 0.0 && MathAbs(ref - stop) < level - 1e-12)
            r.flags |= RS_F_STOPS_LEVEL;
        }
      r.lotsExact = riskMoney / cost;
      double lots = RoundDown(r.lotsExact);
      if(lots < m_vMin - 1e-12)
        {
         r.flags |= RS_F_BELOW_MIN;
         if(m_useMinLot)
           {
            lots = m_vMin;
            r.flags |= RS_F_MIN_USED;
           }
         else
            lots = 0.0;
        }
      if(lots > m_vMax)
        {
         lots = RoundDown(m_vMax);
         r.flags |= RS_F_ABOVE_MAX;
        }
      if(m_vLimit > 0.0 && lots > 0.0)
        {
         double left = RoundDown(MathMax(0.0, m_vLimit - UsedVolume()));
         if(lots > left)
           {
            lots = left;
            r.flags |= RS_F_VOLUME_LIMIT;
           }
        }
      //--- the margin
      if(lots > 0.0)
        {
         double marginPerLot = 0.0;
         if(m_platform && OrderCalcMargin(Market(type), m_symbol, 1.0, entry, marginPerLot) && marginPerLot > 0.0)
           {
            double free = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
            if(m_checkMargin && lots * marginPerLot > free)
              {
               lots = RoundDown(free / marginPerLot);
               r.flags |= RS_F_MARGIN;
               if(lots < m_vMin - 1e-12)
                  lots = 0.0;
              }
            r.marginNeeded = lots * marginPerLot;
            r.freeMarginAfter = free - r.marginNeeded;
           }
        }
      r.lots = lots;
      r.riskActual = lots * cost;
      return lots > 0.0;
     }

   //--- the flags of a result as one line of plain text
   string            Describe(const SRsResult &r)
     {
      string s = "";
      if((r.flags & RS_F_BAD_INPUT) != 0)    s += "No valid risk or price. ";
      if((r.flags & RS_F_NO_DATA) != 0)      s += "No price / tick data for the symbol. ";
      if((r.flags & RS_F_WRONG_SIDE) != 0)   s += "The stop is on the wrong side of the entry. ";
      if((r.flags & RS_F_STOPS_LEVEL) != 0)  s += "The stop is closer than the broker's stop level. ";
      if((r.flags & RS_F_BELOW_MIN) != 0)
         s += StringFormat("The lot for this risk is below the minimum lot %s (the minimum lot would risk %s). ", DoubleToString(m_vMin, m_stepDigits), DoubleToString(r.riskOfMinLot, 2));
      if((r.flags & RS_F_ABOVE_MAX) != 0)    s += "Cut to the maximum lot. ";
      if((r.flags & RS_F_VOLUME_LIMIT) != 0) s += "Cut to the volume the symbol still allows. ";
      if((r.flags & RS_F_MARGIN) != 0)       s += "Cut to what the free margin allows. ";
      if((r.flags & RS_F_MIN_USED) != 0)     s += "The minimum lot was used: the real risk is higher than wanted. ";
      return s;
     }
  };

#endif

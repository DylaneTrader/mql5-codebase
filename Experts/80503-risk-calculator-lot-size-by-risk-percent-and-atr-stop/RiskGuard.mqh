//+------------------------------------------------------------------+
//| RiskGuard.mqh                                                    |
//| Position sizing for MetaTrader 5: lot size from a risk % and a   |
//| stop distance, with symbol, spread and margin checks.            |
//| Calculation only: this library never sends, modifies or closes   |
//| orders.                                                          |
//|                                                                  |
//| Copyright 2026, Langjue                                          |
//+------------------------------------------------------------------+
#ifndef RISK_GUARD_MQH
#define RISK_GUARD_MQH

#define RG_VERSION "1.10"

//--- Overall result of a calculation
enum ENUM_RG_STATUS
  {
   RG_OK      = 0,   // can trade
   RG_WARNING = 1,   // can trade, but a note needs attention
   RG_BLOCKED = 2    // no lot size is given
  };

//--- How the stop distance is set
enum ENUM_RG_STOP_MODE
  {
   RG_STOP_POINTS = 0, // Fixed points
   RG_STOP_ATR    = 1  // ATR x multiplier
  };

//--- Base for the risk percentage
enum ENUM_RG_RISK_BASE
  {
   RG_BASE_EQUITY  = 0, // Equity
   RG_BASE_BALANCE = 1  // Balance
  };

//--- Message codes. The values are fixed because they appear in logs and
//--- CSV files, and they are grouped by severity (see RG_Severity).
//--- The library returns codes only; the caller turns them into text.
enum ENUM_RG_MSG
  {
   //--- blocked: no lot size
   RG_MSG_NO_QUOTE            = 0,  // no valid bid/ask
   RG_MSG_ATR_NOT_READY       = 1,  // ATR data not ready
   RG_MSG_TRADE_DISABLED      = 2,  // symbol trading disabled or close-only
   RG_MSG_DIRECTION_DISABLED  = 3,  // long-only or short-only symbol
   RG_MSG_ACCOUNT_NO_TRADE    = 4,  // account cannot trade (e.g. investor login)
   RG_MSG_CALC_FAILED         = 5,  // symbol data or account figures unusable
   RG_MSG_MIN_LOT_TOO_RISKY   = 6,  // minimum lot exceeds the risk setting
   RG_MSG_MARGIN_INSUFFICIENT = 7,  // not enough free margin
   //--- warning: lot size given, read the note
   RG_MSG_STOP_WIDENED        = 8,  // stop moved out past the spread / broker minimum
   RG_MSG_LOTS_CAPPED         = 9,  // lot size capped at the symbol maximum
   RG_MSG_SPREAD_HIGH         = 10, // spread too large compared with the stop
   RG_MSG_MARGIN_UNKNOWN      = 11, // margin could not be calculated
   //--- info: status unchanged
   RG_MSG_TICKVALUE_FALLBACK  = 12, // tick value used because OrderCalcProfit failed
   RG_MSG_TICKVALUE_MISMATCH  = 13  // OrderCalcProfit and tick value differ by more than 1%
  };

//+------------------------------------------------------------------+
//| Settings                                                         |
//+------------------------------------------------------------------+
struct SRiskSettings
  {
   double            riskPercent;      // 0.1 - 2.0
   ENUM_RG_RISK_BASE riskBase;
   ENUM_RG_STOP_MODE stopMode;
   double            fixedStopPoints;  // 1 - 1,000,000 (fixed points mode)
   int               atrPeriod;        // 2 - 100 (ATR mode)
   ENUM_TIMEFRAMES   atrTimeframe;     // ATR mode
   double            atrMultiplier;    // 0.5 - 5.0 (ATR mode)
   double            maxSpreadPctOfSL; // 1 - 50
  };

//+------------------------------------------------------------------+
//| Result of one calculation                                        |
//+------------------------------------------------------------------+
struct STradeCalc
  {
   bool              isBuy;
   ENUM_RG_STATUS    status;
   int               codes[];          // ENUM_RG_MSG values
   //--- prices (symbol price units)
   double            entry;            // Ask for buy, Bid for sell
   double            stop;             // stop-loss price
   double            stopDistance;     // from entry
   double            spread;           // Ask - Bid
   double            atr;              // ATR of the last closed bar (ATR mode)
   //--- in points
   double            stopPoints;
   double            spreadPoints;
   double            spreadPctOfSL;
   //--- money (account currency)
   double            riskBase;         // equity or balance
   double            riskMoney;        // target risk
   double            lossPerLot;       // loss of 1.0 lot at the stop
   bool              usedTickValue;    // fallback method used for lossPerLot
   double            lots;             // 0 when blocked
   double            actualRisk;       // lots x lossPerLot
   double            actualRiskPct;
   double            minLotRiskPct;    // risk % of the minimum lot
   double            margin;           // margin required for lots
   double            freeMargin;

   void              Reset()
     {
      isBuy=true; status=RG_OK; ArrayResize(codes, 0);
      entry=0; stop=0; stopDistance=0; spread=0; atr=0;
      stopPoints=0; spreadPoints=0; spreadPctOfSL=0;
      riskBase=0; riskMoney=0; lossPerLot=0; usedTickValue=false; lots=0;
      actualRisk=0; actualRiskPct=0; minLotRiskPct=0; margin=0; freeMargin=0;
     }
  };

//+------------------------------------------------------------------+
//| Helpers shared by the library and its callers                    |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Severity of a code: the enum is ordered blocked, warning, info   |
//+------------------------------------------------------------------+
ENUM_RG_STATUS RG_Severity(const int code)
  {
   if(code<=RG_MSG_MARGIN_INSUFFICIENT)
      return RG_BLOCKED;
   if(code<=RG_MSG_MARGIN_UNKNOWN)
      return RG_WARNING;
   return RG_OK;
  }

//+------------------------------------------------------------------+
//| True when the result already lists this code                     |
//+------------------------------------------------------------------+
bool RG_HasCode(const STradeCalc &r, const int code)
  {
   for(int i=0; i<ArraySize(r.codes); i++)
      if(r.codes[i]==code)
         return true;
   return false;
  }

//+------------------------------------------------------------------+
//| Codes joined with "|", e.g. "8|10"                               |
//+------------------------------------------------------------------+
string RG_CodesToString(const STradeCalc &r)
  {
   string s="";
   for(int i=0; i<ArraySize(r.codes); i++)
      s+=(i>0 ? "|" : "")+IntegerToString(r.codes[i]);
   return s;
  }

//+------------------------------------------------------------------+
//| Decimals of a volume step, e.g. 0.01 -> 2                        |
//+------------------------------------------------------------------+
int RG_VolumeDigits(const double step)
  {
   int d=0;
   while(d<8 && step>0 && MathAbs(step*MathPow(10.0, d)-MathRound(step*MathPow(10.0, d)))>=1e-8)
      d++;
   return d;
  }

//+------------------------------------------------------------------+
//| Symbol specification, read once per calculation (internal)       |
//+------------------------------------------------------------------+
struct SRgSymbolSpec
  {
   int               digits;
   double            point;
   double            tickSize;
   double            tickValueLoss;
   double            volMin;
   double            volMax;
   double            volStep;
   double            stopsLevel;       // price units
  };

//+------------------------------------------------------------------+
//| Main class: one instance per symbol                              |
//+------------------------------------------------------------------+
class CRiskGuard
  {
private:
   string            m_symbol;
   SRiskSettings     m_set;
   int               m_atrHandle;

   static void       AddCode(STradeCalc &r, const int code);
   //--- steps of CalcTrade, in order; a step returns false when the result is blocked
   void              CheckPermissions(STradeCalc &r) const;
   bool              ReadQuote(STradeCalc &r) const;
   bool              ReadSpec(SRgSymbolSpec &s, STradeCalc &r) const;
   bool              SetStop(const SRgSymbolSpec &s, STradeCalc &r) const;
   bool              SetLossPerLot(const SRgSymbolSpec &s, STradeCalc &r) const;
   bool              SetLots(const SRgSymbolSpec &s, STradeCalc &r) const;
   void              CheckMargin(STradeCalc &r) const;

public:
                     CRiskGuard(void) : m_symbol(""), m_atrHandle(INVALID_HANDLE) {}
                    ~CRiskGuard(void) { Deinit(); }

   static bool       ValidateSettings(const SRiskSettings &s, string &error);
   bool              Init(const string symbol, const SRiskSettings &s);
   void              Deinit(void);
   void              CalcTrade(const bool isBuy, STradeCalc &r) const;
  };

//+------------------------------------------------------------------+
//| Out-of-range settings are rejected, never silently corrected.    |
//+------------------------------------------------------------------+
bool CRiskGuard::ValidateSettings(const SRiskSettings &s, string &error)
  {
   error="";
   if(s.riskPercent<0.1 || s.riskPercent>2.0)
      error="RiskPercent must be 0.1 to 2.0";
   else if(s.stopMode==RG_STOP_POINTS && (s.fixedStopPoints<1 || s.fixedStopPoints>1000000))
      error="StopPoints must be 1 to 1000000";
   else if(s.stopMode==RG_STOP_ATR && (s.atrPeriod<2 || s.atrPeriod>100))
      error="ATRPeriod must be 2 to 100";
   else if(s.stopMode==RG_STOP_ATR && (s.atrMultiplier<0.5 || s.atrMultiplier>5.0))
      error="ATRMultiplier must be 0.5 to 5.0";
   else if(s.maxSpreadPctOfSL<1 || s.maxSpreadPctOfSL>50)
      error="MaxSpreadPctOfSL must be 1 to 50";
   return(error=="");
  }

//+------------------------------------------------------------------+
//| Store the symbol and settings; in ATR mode, create the ATR       |
//| handle                                                           |
//+------------------------------------------------------------------+
bool CRiskGuard::Init(const string symbol, const SRiskSettings &s)
  {
   Deinit();
   m_symbol=symbol;
   m_set=s;
   if(m_set.stopMode!=RG_STOP_ATR)
      return true;
   m_atrHandle=iATR(m_symbol, m_set.atrTimeframe, m_set.atrPeriod);
   return(m_atrHandle!=INVALID_HANDLE);
  }

//+------------------------------------------------------------------+
//| Release the ATR handle                                           |
//+------------------------------------------------------------------+
void CRiskGuard::Deinit(void)
  {
   if(m_atrHandle!=INVALID_HANDLE)
     {
      IndicatorRelease(m_atrHandle);
      m_atrHandle=INVALID_HANDLE;
     }
  }

//+------------------------------------------------------------------+
//| Add a code once and raise the status to its severity             |
//+------------------------------------------------------------------+
void CRiskGuard::AddCode(STradeCalc &r, const int code)
  {
   if(RG_HasCode(r, code))
      return;
   int n=ArraySize(r.codes);
   ArrayResize(r.codes, n+1);
   r.codes[n]=code;
   ENUM_RG_STATUS sev=RG_Severity(code);
   if(sev>r.status)
      r.status=sev;
  }

//+------------------------------------------------------------------+
//| Lot size and checks for one proposed trade.                      |
//| Every result that is blocked, whatever the reason, has lots = 0. |
//+------------------------------------------------------------------+
void CRiskGuard::CalcTrade(const bool isBuy, STradeCalc &r) const
  {
   r.Reset();
   r.isBuy=isBuy;
   r.riskBase =(m_set.riskBase==RG_BASE_BALANCE ? AccountInfoDouble(ACCOUNT_BALANCE)
                                                 : AccountInfoDouble(ACCOUNT_EQUITY));
   r.riskMoney=r.riskBase*m_set.riskPercent/100.0;

   CheckPermissions(r);   // adds codes but does not stop: the other figures are still shown
   SRgSymbolSpec spec={};
   if(ReadQuote(r) && ReadSpec(spec, r) && SetStop(spec, r) && SetLossPerLot(spec, r) && SetLots(spec, r))
      CheckMargin(r);

   if(r.status==RG_BLOCKED)
     {
      r.lots=0;
      r.actualRisk=0;
      r.actualRiskPct=0;
     }
  }

//+------------------------------------------------------------------+
//| Step 1. Account and symbol permissions                           |
//+------------------------------------------------------------------+
void CRiskGuard::CheckPermissions(STradeCalc &r) const
  {
   if(!AccountInfoInteger(ACCOUNT_TRADE_ALLOWED))
      AddCode(r, RG_MSG_ACCOUNT_NO_TRADE);
   ENUM_SYMBOL_TRADE_MODE tm=(ENUM_SYMBOL_TRADE_MODE)SymbolInfoInteger(m_symbol, SYMBOL_TRADE_MODE);
   if(tm==SYMBOL_TRADE_MODE_DISABLED || tm==SYMBOL_TRADE_MODE_CLOSEONLY)
      AddCode(r, RG_MSG_TRADE_DISABLED);
   else if((r.isBuy && tm==SYMBOL_TRADE_MODE_SHORTONLY) || (!r.isBuy && tm==SYMBOL_TRADE_MODE_LONGONLY))
      AddCode(r, RG_MSG_DIRECTION_DISABLED);
  }

//+------------------------------------------------------------------+
//| Step 2. Quote: entry is Ask for a buy, Bid for a sell            |
//+------------------------------------------------------------------+
bool CRiskGuard::ReadQuote(STradeCalc &r) const
  {
   MqlTick tick;
   if(!SymbolInfoTick(m_symbol, tick) || tick.ask<=0 || tick.bid<=0)
     {
      AddCode(r, RG_MSG_NO_QUOTE);
      return false;
     }
   r.entry =(r.isBuy ? tick.ask : tick.bid);
   r.spread=tick.ask-tick.bid;
   return true;
  }

//+------------------------------------------------------------------+
//| Step 3. Symbol specification from the broker; nothing is hard-   |
//| coded                                                            |
//+------------------------------------------------------------------+
bool CRiskGuard::ReadSpec(SRgSymbolSpec &s, STradeCalc &r) const
  {
   s.digits       =(int)SymbolInfoInteger(m_symbol, SYMBOL_DIGITS);
   s.point        =SymbolInfoDouble(m_symbol, SYMBOL_POINT);
   s.tickSize     =SymbolInfoDouble(m_symbol, SYMBOL_TRADE_TICK_SIZE);
   s.tickValueLoss=SymbolInfoDouble(m_symbol, SYMBOL_TRADE_TICK_VALUE_LOSS);
   s.volMin       =SymbolInfoDouble(m_symbol, SYMBOL_VOLUME_MIN);
   s.volMax       =SymbolInfoDouble(m_symbol, SYMBOL_VOLUME_MAX);
   s.volStep      =SymbolInfoDouble(m_symbol, SYMBOL_VOLUME_STEP);
   s.stopsLevel   =(double)SymbolInfoInteger(m_symbol, SYMBOL_TRADE_STOPS_LEVEL)*s.point;
   r.spreadPoints =(s.point>0 ? r.spread/s.point : 0);
   if(s.point<=0 || s.tickSize<=0 || s.volMin<=0 || s.volStep<=0 || r.riskBase<=0)
     {
      AddCode(r, RG_MSG_CALC_FAILED);
      return false;
     }
   return true;
  }

//+------------------------------------------------------------------+
//| Step 4. Stop distance and stop price                             |
//+------------------------------------------------------------------+
bool CRiskGuard::SetStop(const SRgSymbolSpec &s, STradeCalc &r) const
  {
   double dist=0;
   if(m_set.stopMode==RG_STOP_POINTS)
      dist=m_set.fixedStopPoints*s.point;
   else
     {
      double buf[];
      if(m_atrHandle==INVALID_HANDLE || CopyBuffer(m_atrHandle, 0, 1, 1, buf)!=1 ||
         buf[0]<=0 || buf[0]==EMPTY_VALUE)
        {
         AddCode(r, RG_MSG_ATR_NOT_READY);
         return false;
        }
      r.atr=buf[0];              // last closed bar, so the value does not move within a bar
      dist=r.atr*m_set.atrMultiplier;
     }
   //--- align up to the tick size: a slightly wider stop is the safe side
   dist=MathCeil(dist/s.tickSize-1e-9)*s.tickSize;

   //--- the stop is triggered by the closing price (Bid for a buy, Ask for a sell),
   //--- so its real distance is dist - spread. Keep it one tick beyond the broker minimum.
   double minDist=s.stopsLevel+r.spread+s.tickSize;
   if(dist<minDist-s.tickSize*1e-6)
     {
      dist=MathCeil(minDist/s.tickSize-1e-9)*s.tickSize;
      AddCode(r, RG_MSG_STOP_WIDENED);
     }

   r.stopDistance=dist;
   r.stopPoints  =dist/s.point;
   r.stop        =NormalizeDouble(r.isBuy ? r.entry-dist : r.entry+dist, s.digits);
   if(r.stop<=0)
     {
      AddCode(r, RG_MSG_CALC_FAILED);   // stop below zero: the distance is larger than the price
      return false;
     }
   r.spreadPctOfSL=r.spread/dist*100.0;
   if(r.spreadPctOfSL>m_set.maxSpreadPctOfSL)
      AddCode(r, RG_MSG_SPREAD_HIGH);
   return true;
  }

//+------------------------------------------------------------------+
//| Step 5. Money lost by 1.0 lot at the stop, in account currency.  |
//| OrderCalcProfit converts currencies; tick value is the fallback  |
//| and the cross-check.                                             |
//+------------------------------------------------------------------+
bool CRiskGuard::SetLossPerLot(const SRgSymbolSpec &s, STradeCalc &r) const
  {
   double byTickValue=(s.tickValueLoss>0 ? r.stopDistance/s.tickSize*s.tickValueLoss : 0);
   double profit=0;
   ENUM_ORDER_TYPE type=(r.isBuy ? ORDER_TYPE_BUY : ORDER_TYPE_SELL);
   if(OrderCalcProfit(type, m_symbol, 1.0, r.entry, r.stop, profit) && profit<0)
     {
      r.lossPerLot=-profit;
      if(byTickValue>0 && MathAbs(byTickValue-r.lossPerLot)/r.lossPerLot>0.01)
         AddCode(r, RG_MSG_TICKVALUE_MISMATCH);
      return true;
     }
   if(byTickValue>0)
     {
      r.lossPerLot=byTickValue;
      r.usedTickValue=true;
      AddCode(r, RG_MSG_TICKVALUE_FALLBACK);
      return true;
     }
   AddCode(r, RG_MSG_CALC_FAILED);
   return false;
  }

//+------------------------------------------------------------------+
//| Step 6. Lots: round down to the volume step, cap at the maximum, |
//| block below the minimum                                          |
//+------------------------------------------------------------------+
bool CRiskGuard::SetLots(const SRgSymbolSpec &s, STradeCalc &r) const
  {
   int    vDigits=RG_VolumeDigits(s.volStep);
   double lots=MathFloor(r.riskMoney/r.lossPerLot/s.volStep+1e-8)*s.volStep;
   lots=NormalizeDouble(lots, vDigits);
   if(s.volMax>0 && lots>s.volMax)
     {
      lots=NormalizeDouble(s.volMax, vDigits);
      AddCode(r, RG_MSG_LOTS_CAPPED);
     }
   r.minLotRiskPct=s.volMin*r.lossPerLot/r.riskBase*100.0;
   if(lots<s.volMin-1e-10)
     {
      AddCode(r, RG_MSG_MIN_LOT_TOO_RISKY);
      return false;
     }
   r.lots         =lots;
   r.actualRisk   =lots*r.lossPerLot;
   r.actualRiskPct=r.actualRisk/r.riskBase*100.0;
   return true;
  }

//+------------------------------------------------------------------+
//| Step 7. Margin for the lot size, compared with free margin       |
//+------------------------------------------------------------------+
void CRiskGuard::CheckMargin(STradeCalc &r) const
  {
   r.freeMargin=AccountInfoDouble(ACCOUNT_MARGIN_FREE);
   ENUM_ORDER_TYPE type=(r.isBuy ? ORDER_TYPE_BUY : ORDER_TYPE_SELL);
   if(!OrderCalcMargin(type, m_symbol, r.lots, r.entry, r.margin))
     {
      r.margin=0;
      AddCode(r, RG_MSG_MARGIN_UNKNOWN);
      return;
     }
   if(r.margin>r.freeMargin)
      AddCode(r, RG_MSG_MARGIN_INSUFFICIENT);
  }

#endif // RISK_GUARD_MQH
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| RiskCalculatorSelfTest.mq5                                       |
//| Script: runs the RiskGuard lot calculation on every symbol in    |
//| Market Watch, buy and sell, at several stop sizes, checks each   |
//| result against rules that must always hold (R1 - R8), and writes |
//| every result with the symbol specification to a CSV file, so the |
//| figures can be re-checked by hand.                               |
//| It never sends, modifies or closes orders.                       |
//|                                                                  |
//| Copyright 2026, Langjue                                          |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Langjue"
#property version   "1.10"
#property script_show_inputs

#include <RiskGuard/RiskGuard.mqh>

input double RiskPercent = 0.5;                  // Risk per trade, % (0.1 - 2.0)
input string StopList    = "100,500,2000,10000"; // Stop sizes to test, points

#define CSV_FILE "RiskCalculatorSelfTest.csv"

//+------------------------------------------------------------------+
//| Test settings: fixed stop in points, risk on equity, spread      |
//| limit at its maximum                                             |
//+------------------------------------------------------------------+
void MakeSettings(const double stopPoints, SRiskSettings &set)
  {
   set.riskPercent     =RiskPercent;
   set.riskBase        =RG_BASE_EQUITY;
   set.stopMode        =RG_STOP_POINTS;
   set.fixedStopPoints =stopPoints;
   set.atrPeriod       =14;
   set.atrTimeframe    =PERIOD_CURRENT;
   set.atrMultiplier   =1.5;
   set.maxSpreadPctOfSL=50;
  }

//+------------------------------------------------------------------+
//| Rules that must hold for every result; "" when all hold          |
//+------------------------------------------------------------------+
string CheckResult(const string sym, const STradeCalc &r)
  {
   string err="";
   double vMin =SymbolInfoDouble(sym, SYMBOL_VOLUME_MIN);
   double vMax =SymbolInfoDouble(sym, SYMBOL_VOLUME_MAX);
   double vStep=SymbolInfoDouble(sym, SYMBOL_VOLUME_STEP);
   double stopsLevel=(double)SymbolInfoInteger(sym, SYMBOL_TRADE_STOPS_LEVEL)*SymbolInfoDouble(sym, SYMBOL_POINT);
   double eps=1e-9;

   if(r.lots>0)
     {
      double steps=r.lots/vStep;
      if(MathAbs(steps-MathRound(steps))>1e-6)
         err+="R1 lots not a multiple of the step; ";
      if(r.lots<vMin-eps || r.lots>vMax+eps)
         err+="R2 lots outside min/max; ";
      if(r.actualRisk>r.riskMoney*(1+1e-6)+eps)
         err+="R3 actual risk above target; ";
      if(r.lots<vMax-eps && (r.lots+vStep)*r.lossPerLot<=r.riskMoney*(1-1e-6))
         err+="R4 rounded down by more than one step; ";
      if(r.stopDistance-r.spread<stopsLevel-eps)
         err+="R5 stop inside broker minimum; ";
     }
   if(RG_HasCode(r, RG_MSG_MIN_LOT_TOO_RISKY) && vMin*r.lossPerLot<=r.riskMoney*(1-1e-6))
      err+="R6 min lot would fit the risk but was blocked; ";
   if(r.stop>0 && ((r.isBuy && r.stop>=r.entry) || (!r.isBuy && r.stop<=r.entry)))
      err+="R7 stop on the wrong side; ";
   if(r.status==RG_BLOCKED && r.lots!=0)
      err+="R8 blocked but lots given; ";
   return err;
  }

//+------------------------------------------------------------------+
//| CSV header: the result, then the symbol specification            |
//+------------------------------------------------------------------+
void WriteHeader(const int h)
  {
   FileWrite(h, "symbol", "side", "stop_input_pts", "status", "lots", "loss_per_lot", "risk_money",
             "actual_risk", "stop_pts", "spread_pts", "codes",
             "entry", "stop", "stop_distance", "digits", "point", "tick_size", "tick_value_loss", "contract_size",
             "volume_min", "volume_step", "volume_max", "profit_currency", "account_currency", "result", "detail");
  }

//+------------------------------------------------------------------+
//| One CSV row: the result, then the symbol specification as read   |
//| from the broker                                                  |
//+------------------------------------------------------------------+
void WriteRow(const int h, const string sym, const double pts, const STradeCalc &r, const string err)
  {
   int digits=(int)SymbolInfoInteger(sym, SYMBOL_DIGITS);
   FileWrite(h, sym, (r.isBuy ? "BUY" : "SELL"), DoubleToString(pts, 0), (int)r.status, DoubleToString(r.lots, 8),
             DoubleToString(r.lossPerLot, 4), DoubleToString(r.riskMoney, 2), DoubleToString(r.actualRisk, 2),
             DoubleToString(r.stopPoints, 1), DoubleToString(r.spreadPoints, 1), RG_CodesToString(r),
             DoubleToString(r.entry, digits), DoubleToString(r.stop, digits), DoubleToString(r.stopDistance, digits),
             digits, DoubleToString(SymbolInfoDouble(sym, SYMBOL_POINT), digits),
             DoubleToString(SymbolInfoDouble(sym, SYMBOL_TRADE_TICK_SIZE), digits),
             DoubleToString(SymbolInfoDouble(sym, SYMBOL_TRADE_TICK_VALUE_LOSS), 8),
             DoubleToString(SymbolInfoDouble(sym, SYMBOL_TRADE_CONTRACT_SIZE), 4),
             DoubleToString(SymbolInfoDouble(sym, SYMBOL_VOLUME_MIN), 8),
             DoubleToString(SymbolInfoDouble(sym, SYMBOL_VOLUME_STEP), 8),
             DoubleToString(SymbolInfoDouble(sym, SYMBOL_VOLUME_MAX), 8),
             SymbolInfoString(sym, SYMBOL_CURRENCY_PROFIT), AccountInfoString(ACCOUNT_CURRENCY),
             (err=="" ? "PASS" : "FAIL"), err);
  }

//+------------------------------------------------------------------+
//| Script start: every symbol in Market Watch, buy and sell, every  |
//| stop size                                                        |
//+------------------------------------------------------------------+
void OnStart(void)
  {
   //--- stop sizes, checked once before any symbol is tested
   string parts[];
   int nStops=StringSplit(StopList, ',', parts);
   if(nStops<=0)
     {
      Print("StopList is empty");
      return;
     }
   double stops[];
   ArrayResize(stops, nStops);
   for(int k=0; k<nStops; k++)
     {
      stops[k]=StringToDouble(parts[k]);
      SRiskSettings set;
      MakeSettings(stops[k], set);
      string verr="";
      if(!CRiskGuard::ValidateSettings(set, verr))
        {
         Print("Invalid test settings: ", verr);
         return;
        }
     }

   int h=FileOpen(CSV_FILE, FILE_WRITE|FILE_CSV|FILE_ANSI, ',');
   if(h==INVALID_HANDLE)
     {
      Print("Cannot open ", CSV_FILE, ", error ", GetLastError());
      return;
     }
   WriteHeader(h);

   int tested=0, skipped=0, cases=0, pass=0, fail=0, blocked=0, tvDiff=0;
   for(int s=0; s<SymbolsTotal(true) && !IsStopped(); s++)
     {
      string sym=SymbolName(s, true);
      MqlTick tick;
      if(!SymbolInfoTick(sym, tick) || tick.bid<=0 || tick.ask<=0)
        {
         skipped++;
         continue;
        }
      tested++;
      for(int k=0; k<nStops; k++)
        {
         SRiskSettings set;
         MakeSettings(stops[k], set);
         CRiskGuard guard;
         if(!guard.Init(sym, set))
            continue;
         for(int d=0; d<2; d++)
           {
            STradeCalc r;
            guard.CalcTrade(d==0, r);
            string err=CheckResult(sym, r);
            cases++;
            if(err=="")
               pass++;
            else
              {
               fail++;
               Print("FAIL ", sym, " ", (r.isBuy ? "BUY" : "SELL"), " ", stops[k], " pts: ", err);
              }
            if(r.status==RG_BLOCKED)
               blocked++;
            if(RG_HasCode(r, RG_MSG_TICKVALUE_MISMATCH))
               tvDiff++;
            WriteRow(h, sym, stops[k], r, err);
           }
        }
     }
   FileClose(h);
   PrintFormat("Self-test %s done: %d symbols tested, %d skipped (no quote), %d cases, %d pass, %d FAIL, %d blocked by design, %d tick-value differences >1%%",
               RG_VERSION, tested, skipped, cases, pass, fail, blocked, tvDiff);
   Print("Details: MQL5/Files/", CSV_FILE);
  }
//+------------------------------------------------------------------+

#property copyright "gepabene"
#property version   "1.00"
#property description "Manages existing positions; never opens a position."

#include <Trade/Trade.mqh>
#include <Trade/SymbolInfo.mqh>
#include <Trade/PositionInfo.mqh>

enum DistanceMode { DISTANCE_POINTS=0, DISTANCE_ATR=1 };
enum DayBase { DAY_EQUITY=0, DAY_BALANCE=1 };

input group "Position selection"
input long InpMagic=-1;                   // -1: all, 0: manual
input bool InpAllSymbols=false;
input int InpTimerSeconds=2;
input group "Initial protection (missing levels only)"
input bool InpInitialSL=true;
input bool InpInitialTP=false;
input DistanceMode InpInitialMode=DISTANCE_POINTS;
input double InpInitialSLPoints=500;
input double InpInitialTPPoints=1000;
input double InpInitialSLATR=2.0;
input double InpInitialTPATR=4.0;
input group "Break even"
input bool InpBreakEven=false;
input double InpBETriggerPoints=500;
input double InpBELockPoints=10;
input group "Trailing stop"
input bool InpTrailing=false;
input DistanceMode InpTrailingMode=DISTANCE_POINTS;
input double InpTrailStartPoints=600;
input double InpTrailDistancePoints=400;
input double InpTrailStepPoints=50;
input double InpTrailStartATR=3.0;
input double InpTrailDistanceATR=2.0;
input double InpTrailStepATR=0.25;
input group "ATR and execution"
input int InpATRPeriod=14;
input ENUM_TIMEFRAMES InpATRTimeframe=PERIOD_CURRENT;
input double InpMaxSpreadPoints=0;       // 0 disables filter
input ulong InpDeviationPoints=20;
input int InpMaxQuoteAgeSeconds=300;      // Maximum quote age in broker-time seconds
input group "Position count"
input int InpMaxTrades=0;                // 0 disables limit
input bool InpAlertMaxTrades=false;
input bool InpCloseExcess=false;
input group "Daily account protection"
input DayBase InpDayBase=DAY_EQUITY;
input double InpDailyLossPercent=0;       // 0 disables threshold
input double InpDailyProfitPercent=0;
input group "Informational risk calculation"
input bool InpShowRiskLot=false;
input ENUM_ORDER_TYPE InpRiskSide=ORDER_TYPE_BUY;
input double InpRiskPercent=1.0;
input double InpRiskStopPoints=500;

CTrade trade;
CPositionInfo pos;
struct AtrCache { string symbol; int handle; };
AtrCache atrs[];
struct ManagedPosition { ulong ticket; ulong time_msc; };
ManagedPosition positions[];
struct FrozenTicket { ulong ticket; datetime retry_after; bool logged; };
FrozenTicket frozen_tickets[];
int day_key=0;
double day_baseline=0;
bool day_paused=false;
bool limit_alerted=false;
bool busy=false;
datetime last_cycle=0;
string last_status="Ready";

bool FinitePositive(const double v) { return MathIsValidNumber(v) && v>0; }
bool NonNegative(const double v) { return MathIsValidNumber(v) && v>=0; }
int BrokerDay(datetime t) { MqlDateTime d; if(!TimeToStruct(t,d)) return 0; return d.year*10000+d.mon*100+d.day; }
string GlobalPrefix()
{
   // Reserve seven characters for the longest suffix, keeping every key below 63.
   string fixed=StringFormat("TMU_%I64d_%I64d_%d_%d_",(long)AccountInfoInteger(ACCOUNT_LOGIN),(long)InpMagic,(int)InpAllSymbols,(int)InpDayBase);
   int symbol_length=62-StringLen("_paused")-StringLen(fixed);
   if(symbol_length<0) symbol_length=0;
   // Do not split a UTF-16 surrogate pair at the truncation boundary.
   if(symbol_length>0 && symbol_length<StringLen(_Symbol))
   {
      ushort last=StringGetCharacter(_Symbol,symbol_length-1);
      ushort next=StringGetCharacter(_Symbol,symbol_length);
      if(last>=0xD800 && last<=0xDBFF && next>=0xDC00 && next<=0xDFFF) symbol_length--;
   }
   return fixed+(symbol_length>0?StringSubstr(_Symbol,0,symbol_length):"");
}
void SaveDay()
{
   if(MQLInfoInteger(MQL_TESTER)) return;
   string p=GlobalPrefix();
   // Invalidate the marker before writing the baseline and pause state.
   bool clear=(GlobalVariableSet(p+"_day",0.0)!=0);
   bool base=clear && (GlobalVariableSet(p+"_base",day_baseline)!=0);
   bool pause=base && (GlobalVariableSet(p+"_paused",day_paused?1.0:0.0)!=0);
   bool commit=pause && GlobalVariableSet(p+"_day",(double)day_key)!=0;
   if(!commit) Print("Could not persist daily protection state: ",GetLastError());
   else GlobalVariablesFlush();
}
void RefreshDay()
{
   datetime now=TimeTradeServer();
   if(now<=0) return;
   int today=BrokerDay(now);
   if(today<=0 || today==day_key) return;
   string p=GlobalPrefix();
   double saved_day=0, saved_base=0, saved_pause=0;
   if(!MQLInfoInteger(MQL_TESTER) && GlobalVariableGet(p+"_day",saved_day) && GlobalVariableGet(p+"_base",saved_base) && GlobalVariableGet(p+"_paused",saved_pause) && MathIsValidNumber(saved_day) && saved_day==(double)today && FinitePositive(saved_base) && (saved_pause==0.0 || saved_pause==1.0))
   { day_key=today; day_baseline=saved_base; day_paused=(saved_pause>0.5); }
   else
   {
      double baseline=AccountInfoDouble(InpDayBase==DAY_EQUITY ? ACCOUNT_EQUITY : ACCOUNT_BALANCE);
      if(!FinitePositive(baseline)) { last_status="Daily baseline unavailable"; return; }
      day_key=today; day_baseline=baseline;
      if(!MQLInfoInteger(MQL_TESTER) && GlobalVariableGet(p+"_day",saved_day) && saved_day==0)
         Print("Warning: invalid daily marker; starting a fresh baseline without a pause.");
      day_paused=false;
      SaveDay();
   }
}
bool Selected()
{
   if(!InpAllSymbols && pos.Symbol()!=_Symbol) return false;
   return InpMagic==-1 || pos.Magic()==InpMagic;
}
bool Snapshot()
{
   if(ArrayResize(positions,0)!=0) return false;
   int total=PositionsTotal();
   for(int i=0;i<total;i++)
   {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0 || !pos.SelectByTicket(ticket)) { Print("Position snapshot selection failed"); return false; }
      if(!Selected()) continue;
      int n=ArraySize(positions);
      if(ArrayResize(positions,n+1)!=n+1) { Print("Snapshot allocation failed"); return false; }
      positions[n].ticket=ticket;
      positions[n].time_msc=(ulong)pos.TimeMsc();
   }
   // Remove retry records only for tickets that are no longer open positions.
   for(int i=ArraySize(frozen_tickets)-1;i>=0;i--)
   {
      if(PositionSelectByTicket(frozen_tickets[i].ticket)) continue;
      int last=ArraySize(frozen_tickets)-1;
      if(i!=last) frozen_tickets[i]=frozen_tickets[last];
      ArrayResize(frozen_tickets,last);
   }
   // Oldest first; ticket resolves equal timestamps deterministically.
   int n=ArraySize(positions);
   for(int i=1;i<n;i++)
   {
      ManagedPosition v=positions[i]; int j=i-1;
      while(j>=0 && (positions[j].time_msc>v.time_msc || (positions[j].time_msc==v.time_msc && positions[j].ticket>v.ticket)))
      { positions[j+1]=positions[j]; j--; }
      positions[j+1]=v;
   }
   return true;
}
bool TradeResult(const string operation,const ulong ticket,const bool sent)
{
   uint rc=trade.ResultRetcode();
   bool ok=sent && (rc==TRADE_RETCODE_DONE || rc==TRADE_RETCODE_DONE_PARTIAL || rc==TRADE_RETCODE_NO_CHANGES);
   if(!ok) PrintFormat("%s ticket %I64u failed: retcode %u %s, error %d",operation,ticket,rc,trade.ResultRetcodeDescription(),GetLastError());
   return ok;
}
bool TradingAvailable(const string symbol)
{
   if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED) || !MQLInfoInteger(MQL_TRADE_ALLOWED) || !AccountInfoInteger(ACCOUNT_TRADE_ALLOWED) || !AccountInfoInteger(ACCOUNT_TRADE_EXPERT)) return false;
   long mode=SymbolInfoInteger(symbol,SYMBOL_TRADE_MODE);
   if(mode==SYMBOL_TRADE_MODE_DISABLED) return false;
   MqlTick tick;
   if(!SymbolInfoTick(symbol,tick) || tick.bid<=0 || tick.ask<=0 || tick.ask<tick.bid || tick.time<=0) return false;
   datetime now=TimeTradeServer();
   if(now<=0 || now-tick.time>InpMaxQuoteAgeSeconds || tick.time>now+5) return false;
   MqlDateTime dt; if(!TimeToStruct(now,dt)) return false;
   int sec=dt.hour*3600+dt.min*60+dt.sec;
   for(int prior=0;prior<=1;prior++)
   {
      ENUM_DAY_OF_WEEK weekday=(ENUM_DAY_OF_WEEK)((dt.day_of_week+7-prior)%7);
      long at=(long)sec+(long)prior*86400;
      for(uint i=0;i<32;i++)
      {
         datetime from,to;
         if(!SymbolInfoSessionTrade(symbol,weekday,i,from,to)) break;
         long start=(long)from%86400;
         long end=(long)to;
         // Preserve end values at or beyond 24:00; normalize date if supplied.
         if(end>172800) end%=86400;
         if(end<=start) end+=86400;
         if(at>=start && at<end) return true;
      }
   }
   return false;
}
int FrozenIndex(const ulong ticket)
{
   for(int i=0;i<ArraySize(frozen_tickets);i++) if(frozen_tickets[i].ticket==ticket) return i;
   return -1;
}
void DeferFrozen(const ulong ticket,const datetime now)
{
   int index=FrozenIndex(ticket);
   if(index<0)
   {
      index=ArraySize(frozen_tickets);
      if(ArrayResize(frozen_tickets,index+1)!=index+1)
      { last_status="Cannot track close retry"; return; }
      frozen_tickets[index].ticket=ticket;
      frozen_tickets[index].logged=false;
   }
   frozen_tickets[index].retry_after=now+60;
   if(!frozen_tickets[index].logged)
   {
      PrintFormat("Close ticket %I64u is frozen; retrying after 60 seconds",ticket);
      frozen_tickets[index].logged=true;
   }
}
bool CloseTicket(const ulong ticket)
{
   if(!pos.SelectByTicket(ticket) || !Selected()) return false;
   string symbol=pos.Symbol();
   if(!TradingAvailable(symbol)) { last_status="Waiting for trading availability: "+symbol; return false; }
   datetime now=TimeTradeServer();
   int index=FrozenIndex(ticket);
   if(index>=0 && now<frozen_tickets[index].retry_after) return false;
   MqlTick tick;
   double point=SymbolInfoDouble(symbol,SYMBOL_POINT);
   long freeze=SymbolInfoInteger(symbol,SYMBOL_TRADE_FREEZE_LEVEL);
   if(!SymbolInfoTick(symbol,tick) || !FinitePositive(point) || freeze<0) return false;
   double market=pos.PositionType()==POSITION_TYPE_BUY?tick.bid:tick.ask;
   double distance=(double)freeze*point;
   if(distance>0 && ((pos.StopLoss()>0 && MathAbs(market-pos.StopLoss())<=distance) ||
                     (pos.TakeProfit()>0 && MathAbs(market-pos.TakeProfit())<=distance)))
   { DeferFrozen(ticket,now); return false; }
   if(!trade.SetTypeFillingBySymbol(symbol)) { Print("Cannot set filling mode for ",symbol); return false; }
   ResetLastError();
   bool sent=trade.PositionClose(ticket,InpDeviationPoints);
   if(trade.ResultRetcode()==TRADE_RETCODE_FROZEN)
   { DeferFrozen(ticket,now); return false; }
   return TradeResult("Close",ticket,sent);
}
int AtrHandle(const string symbol)
{
   for(int i=0;i<ArraySize(atrs);i++) if(atrs[i].symbol==symbol) return atrs[i].handle;
   int h=iATR(symbol,InpATRTimeframe,InpATRPeriod);
   if(h==INVALID_HANDLE) { Print("ATR creation failed for ",symbol,": ",GetLastError()); return INVALID_HANDLE; }
   int n=ArraySize(atrs);
   if(ArrayResize(atrs,n+1)!=n+1) { if(!IndicatorRelease(h)) Print("ATR release failed: ",GetLastError()); return INVALID_HANDLE; }
   atrs[n].symbol=symbol; atrs[n].handle=h; return h;
}
double AtrValue(const string symbol)
{
   int h=AtrHandle(symbol); if(h==INVALID_HANDLE) return 0;
   double a[1];
   // Use last completed bar for stable values.
   if(CopyBuffer(h,0,1,1,a)!=1 || !FinitePositive(a[0])) return 0;
   return a[0];
}
double RoundStop(double price,double tick,const bool down,int digits)
{
   double units=price/tick;
   return NormalizeDouble((down?MathFloor(units+1e-9):MathCeil(units-1e-9))*tick,digits);
}
void ManageTicket(const ulong ticket)
{
   if(!pos.SelectByTicket(ticket) || !Selected()) return;
   string symbol=pos.Symbol();
   if(!TradingAvailable(symbol)) return;
   CSymbolInfo info;
   if(!info.Name(symbol) || !info.RefreshRates()) return;
   MqlTick tick; if(!SymbolInfoTick(symbol,tick)) return;
   double point=info.Point(), ts=info.TickSize();
   if(!FinitePositive(point) || !FinitePositive(ts)) return;
   if(InpMaxSpreadPoints>0 && (tick.ask-tick.bid)/point>InpMaxSpreadPoints) return;
   bool buy=(pos.PositionType()==POSITION_TYPE_BUY);
   double open=pos.PriceOpen(), oldsl=pos.StopLoss(), oldtp=pos.TakeProfit();
   double sl=oldsl,tp=oldtp;
   int digits=(int)info.Digits();
   double atr=0;
   if((InpInitialMode==DISTANCE_ATR && ((InpInitialSL && oldsl==0) || (InpInitialTP && oldtp==0))) || (InpTrailing && InpTrailingMode==DISTANCE_ATR)) atr=AtrValue(symbol);
   double minDistance=(double)MathMax((double)SymbolInfoInteger(symbol,SYMBOL_TRADE_STOPS_LEVEL),(double)SymbolInfoInteger(symbol,SYMBOL_TRADE_FREEZE_LEVEL))*point;
   minDistance+=ts;
   if(!FinitePositive(minDistance) || !FinitePositive(open) || !MathIsValidNumber(oldsl) || !MathIsValidNumber(oldtp)) return;
   double market=buy?tick.bid:tick.ask;
   if(InpInitialSL && oldsl==0)
   {
      double d=InpInitialMode==DISTANCE_POINTS?InpInitialSLPoints*point:InpInitialSLATR*atr;
      if(FinitePositive(d))
      {
         double candidate=RoundStop(open+(buy?-d:d),ts,buy,digits);
         if(FinitePositive(candidate) && (buy?candidate<=market-minDistance:candidate>=market+minDistance)) sl=candidate;
      }
   }
   if(InpInitialTP && oldtp==0)
   {
      double d=InpInitialMode==DISTANCE_POINTS?InpInitialTPPoints*point:InpInitialTPATR*atr;
      if(FinitePositive(d))
      {
         double candidate=RoundStop(open+(buy?d:-d),ts,!buy,digits);
         if(FinitePositive(candidate) && (buy?candidate>=market+minDistance:candidate<=market-minDistance)) tp=candidate;
      }
   }
   double gain=buy?market-open:open-market;
   if(InpBreakEven && gain>=InpBETriggerPoints*point)
   {
      double candidate=RoundStop(open+(buy?InpBELockPoints*point:-InpBELockPoints*point),ts,buy,digits);
      if(FinitePositive(candidate) && (buy?candidate<=market-minDistance:candidate>=market+minDistance) && (sl==0 || (buy?candidate>sl:candidate<sl))) sl=candidate;
   }
   if(InpTrailing)
   {
      double start=InpTrailingMode==DISTANCE_POINTS?InpTrailStartPoints*point:InpTrailStartATR*atr;
      double distance=InpTrailingMode==DISTANCE_POINTS?InpTrailDistancePoints*point:InpTrailDistanceATR*atr;
      double step=InpTrailingMode==DISTANCE_POINTS?InpTrailStepPoints*point:InpTrailStepATR*atr;
      if(FinitePositive(start) && FinitePositive(distance) && FinitePositive(step) && gain>=start)
      {
         double candidate=RoundStop(market+(buy?-distance:distance),ts,buy,digits);
         if(FinitePositive(candidate) && (buy?candidate<=market-minDistance:candidate>=market+minDistance) && (sl==0 || (buy?candidate-sl>=step:sl-candidate>=step))) sl=candidate;
      }
   }
   if(MathAbs(sl-oldsl)<ts*0.5 && MathAbs(tp-oldtp)<ts*0.5) return;
   if(!MathIsValidNumber(sl) || !MathIsValidNumber(tp) || sl<0 || tp<0) return;
   if(sl>0 && !(buy?sl<=market-minDistance:sl>=market+minDistance)) return;
   if(tp>0 && !(buy?tp>=market+minDistance:tp<=market-minDistance)) return;
   // A pre-existing level inside freeze distance may prevent any modification.
   if((oldsl>0 && MathAbs(market-oldsl)<minDistance) || (oldtp>0 && MathAbs(market-oldtp)<minDistance)) return;
   ResetLastError();
   bool sent=trade.PositionModify(ticket,sl,tp);
   if(!TradeResult("Modify",ticket,sent)) last_status="Modification failed: "+symbol;
}
string RiskLot()
{
   if(!InpShowRiskLot) return "off";
   MqlTick tick; if(!SymbolInfoTick(_Symbol,tick) || tick.ask<=0 || tick.bid<=0) return "unavailable: quote";
   double point=SymbolInfoDouble(_Symbol,SYMBOL_POINT), minvol=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN), maxvol=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MAX), step=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   double ticksize=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_SIZE);
   int digits=(int)SymbolInfoInteger(_Symbol,SYMBOL_DIGITS);
   if(!FinitePositive(point) || !FinitePositive(ticksize) || !FinitePositive(minvol) || !FinitePositive(maxvol) || minvol>maxvol || !FinitePositive(step)) return "unavailable: symbol data";
   bool buy=InpRiskSide==ORDER_TYPE_BUY;
   double price=buy?tick.ask:tick.bid;
   double stop=RoundStop(price+(buy?-InpRiskStopPoints*point:InpRiskStopPoints*point),ticksize,buy,digits), loss=0;
   if(stop<=0 || !OrderCalcProfit(InpRiskSide,_Symbol,minvol,price,stop,loss) || loss>=0) return "unavailable: profit calculation";
   double budget=AccountInfoDouble(ACCOUNT_EQUITY)*InpRiskPercent/100.0;
   if(!FinitePositive(budget) || !MathIsValidNumber(loss)) return "unavailable: risk data";
   double raw=minvol*budget/(-loss);
   if(!FinitePositive(raw)) return "unavailable: risk data";
   double vol=MathFloor(MathMin(raw,maxvol)/step)*step;
   int volume_digits=(int)MathRound(-MathLog10(step));
   volume_digits=(int)MathMax(0,MathMin(8,volume_digits));
   while(volume_digits<8 && MathAbs(NormalizeDouble(step,volume_digits)-step)>step*1e-8) volume_digits++;
   vol=NormalizeDouble(vol,volume_digits);
   vol=MathMin(maxvol,vol);
   if(vol<minvol) return "below minimum volume";
   double actualLoss=0;
   if(!OrderCalcProfit(InpRiskSide,_Symbol,vol,price,stop,actualLoss) || !MathIsValidNumber(actualLoss) || actualLoss>=0 || -actualLoss>budget) return "unavailable: risk exceeds budget";
   double margin=0;
   if(!OrderCalcMargin(InpRiskSide,_Symbol,vol,price,margin) || !NonNegative(margin)) return "unavailable: margin calculation";
   double freeMargin=AccountInfoDouble(ACCOUNT_MARGIN_FREE);
   if(!NonNegative(freeMargin)) return "unavailable: free margin";
   if(margin>freeMargin) return "insufficient free margin";
   return DoubleToString(vol,volume_digits)+" lots ("+(buy?"buy":"sell")+" estimate)";
}
void Cycle()
{
   if(busy) return;
   datetime cycle_time=TimeTradeServer();
   if(cycle_time<=0) { last_status="Waiting for broker time"; return; }
   if(last_cycle>0 && cycle_time>=last_cycle && cycle_time-last_cycle<InpTimerSeconds) return;
   last_cycle=cycle_time;
   busy=true;
   bool daily_enabled=InpDailyLossPercent>0 || InpDailyProfitPercent>0;
   if(daily_enabled) RefreshDay();
   if(!Snapshot())
   {
      last_status="Position snapshot failed; no actions";
      Comment("Trade Manager Utility\nStatus: ",last_status);
      busy=false;
      return;
   }
   bool dailyReadingValid=true;
   if(daily_enabled && day_key>0 && day_key==BrokerDay(cycle_time) && FinitePositive(day_baseline) && !day_paused)
   {
      double current=AccountInfoDouble(InpDayBase==DAY_EQUITY?ACCOUNT_EQUITY:ACCOUNT_BALANCE);
      dailyReadingValid=MathIsValidNumber(current);
      double change=(current-day_baseline)/day_baseline*100.0;
      dailyReadingValid=dailyReadingValid && MathIsValidNumber(change);
      if(dailyReadingValid && ((InpDailyLossPercent>0 && change<=-InpDailyLossPercent) || (InpDailyProfitPercent>0 && change>=InpDailyProfitPercent)))
      { day_paused=true; SaveDay(); PrintFormat("Daily protection triggered: %.2f%%",change); }
   }
   int count=ArraySize(positions);
   if(daily_enabled && day_paused)
   {
      last_status="Paused until next server day; closing matching positions, including new ones";
      for(int i=count-1;i>=0;i--) CloseTicket(positions[i].ticket);
   }
   else if((day_key==0 || day_key!=BrokerDay(TimeTradeServer()) || !dailyReadingValid) && (InpDailyLossPercent>0 || InpDailyProfitPercent>0)) last_status="Waiting for daily account data";
   else
   {
      last_status="Managing positions";
      bool exceeded=InpMaxTrades>0 && count>InpMaxTrades;
      if(exceeded && InpAlertMaxTrades && !limit_alerted) { Alert("TradeManager: managed position limit exceeded"); limit_alerted=true; }
      if(!exceeded) limit_alerted=false;
      if(exceeded && InpCloseExcess)
      {
         // Fixed snapshot: failure never substitutes an older ticket.
         for(int i=count-1;i>=InpMaxTrades;i--) CloseTicket(positions[i].ticket);
      }
      for(int i=0;i<count;i++) ManageTicket(positions[i].ticket);
   }
   Comment("Trade Manager Utility\nStatus: ",last_status,"\nManaged positions: ",count,
           "\nDaily baseline: ",DoubleToString(day_baseline,2)," (",InpDayBase==DAY_EQUITY?"equity":"balance", ")",
           "\nDaily paused: ",day_paused?"yes; closing matching positions until next server day":"no","\nRisk lot: ",RiskLot());
   busy=false;
}
int OnInit()
{
   bool initial_enabled=InpInitialSL || InpInitialTP;
   bool use_atr=(initial_enabled && InpInitialMode==DISTANCE_ATR) || (InpTrailing && InpTrailingMode==DISTANCE_ATR);
   bool daily_enabled=InpDailyLossPercent>0 || InpDailyProfitPercent>0;
   bool invalid=InpMagic< -1 || InpTimerSeconds<1 || InpTimerSeconds>3600 || InpMaxTrades<0 ||
                InpMaxQuoteAgeSeconds<1 ||
                !NonNegative(InpDailyLossPercent) || InpDailyLossPercent>100 || !NonNegative(InpDailyProfitPercent);
   if(initial_enabled || InpBreakEven || InpTrailing) invalid=invalid || !NonNegative(InpMaxSpreadPoints);
   if(daily_enabled)
      invalid=invalid || (InpDayBase!=DAY_EQUITY && InpDayBase!=DAY_BALANCE);
   if(initial_enabled)
   {
      invalid=invalid || (InpInitialMode!=DISTANCE_POINTS && InpInitialMode!=DISTANCE_ATR);
      if(InpInitialMode==DISTANCE_POINTS)
         invalid=invalid || (InpInitialSL && !FinitePositive(InpInitialSLPoints)) || (InpInitialTP && !FinitePositive(InpInitialTPPoints));
      else if(InpInitialMode==DISTANCE_ATR)
         invalid=invalid || (InpInitialSL && !FinitePositive(InpInitialSLATR)) || (InpInitialTP && !FinitePositive(InpInitialTPATR));
   }
   if(InpBreakEven)
      invalid=invalid || !FinitePositive(InpBETriggerPoints) || !NonNegative(InpBELockPoints) || InpBELockPoints>=InpBETriggerPoints;
   if(InpTrailing)
   {
      invalid=invalid || (InpTrailingMode!=DISTANCE_POINTS && InpTrailingMode!=DISTANCE_ATR);
      if(InpTrailingMode==DISTANCE_POINTS)
         invalid=invalid || !FinitePositive(InpTrailStartPoints) || !FinitePositive(InpTrailDistancePoints) || !FinitePositive(InpTrailStepPoints);
      else if(InpTrailingMode==DISTANCE_ATR)
         invalid=invalid || !FinitePositive(InpTrailStartATR) || !FinitePositive(InpTrailDistanceATR) || !FinitePositive(InpTrailStepATR);
   }
   if(use_atr) invalid=invalid || InpATRPeriod<1 || InpATRPeriod>10000 || PeriodSeconds(InpATRTimeframe)<=0;
   if(InpShowRiskLot)
      invalid=invalid || (InpRiskSide!=ORDER_TYPE_BUY && InpRiskSide!=ORDER_TYPE_SELL) || !FinitePositive(InpRiskPercent) || InpRiskPercent>100 || !FinitePositive(InpRiskStopPoints);
   if(daily_enabled && StringLen(GlobalPrefix()+"_paused")>=63)
   { Print("Daily state key is too long for terminal global variables"); return INIT_PARAMETERS_INCORRECT; }
   if(invalid) { Print("Invalid input parameters"); return INIT_PARAMETERS_INCORRECT; }
   ENUM_ACCOUNT_MARGIN_MODE margin_mode=(ENUM_ACCOUNT_MARGIN_MODE)AccountInfoInteger(ACCOUNT_MARGIN_MODE);
   if(margin_mode!=ACCOUNT_MARGIN_MODE_RETAIL_HEDGING)
      Print("Netting or exchange account: position limit counts aggregate positions per symbol.");
   trade.SetMarginMode();
   trade.SetAsyncMode(false);
   trade.SetDeviationInPoints(InpDeviationPoints);
   if(!EventSetTimer(InpTimerSeconds)) { Print("Could not start timer: ",GetLastError()); return INIT_FAILED; }
   return INIT_SUCCEEDED;
}
void OnTick() { Cycle(); }
void OnTimer() { Cycle(); }
void OnDeinit(const int reason)
{
   EventKillTimer();
   for(int i=0;i<ArraySize(atrs);i++) if(atrs[i].handle!=INVALID_HANDLE && !IndicatorRelease(atrs[i].handle)) Print("ATR release failed: ",GetLastError());
   Comment("");
}

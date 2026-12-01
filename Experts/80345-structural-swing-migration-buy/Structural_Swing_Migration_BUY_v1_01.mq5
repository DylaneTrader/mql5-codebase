//+------------------------------------------------------------------+
//| Structural Swing Migration BUY - educational Expert Advisor      |
//| Research reference: HS163 / FTMO / D-BUY-01112                    |
//+------------------------------------------------------------------+
#property version   "1.01"
#property description "BUY-only confirmed swing migration on closed M15 bars."
#property description "Designed for XAUUSD. Research prototype; not commercially qualified. Test on demo first."

// Signal defaults match the research reference; execution risk gates were
// removed at the user's request in v1.01. Results can differ from research.
// Prices are in quote-price units, NOT broker points or pips.
// The research was based on Bid OHLC bars and an Ask entry proxy.
// Real ticks, broker constraints, gaps and actual fees can change results.
// This EA never creates a special validation/tester-only trade.

input group "Signal (M15, closed bars only)"
input int    InpPivotRadius      = 5;       // Bars on EACH side of a strict pivot
input int    InpMaxPivotAge      = 16;      // Latest pivot age; previous age <= 2x
input int    InpMigrationPct     = 35;      // Minimum migration as % of SMA(TR,24)
input int    InpCloseLocationPct = 70;      // Close position in signal candle (%)

input group "Trade execution"
input double InpLots             = 0.01;    // Fixed lot; never rounded UP
input double InpStopOffset       = 22.0;    // Signal close minus this price distance
input double InpRewardRisk       = 2.0;     // TP distance / actual fill-to-SL distance
input int    InpHoldingBars      = 8;       // Completed M15 bars, including entry bar

input group "Broker execution"
input ulong  InpMagic            = 163401112; // Use a unique magic on this symbol
input uint   InpDeviationPoints  = 10;        // Maximum deviation where supported
input bool   InpLogSkips         = true;      // Report reasons for skipped signals

const ENUM_TIMEFRAMES SIGNAL_TF=PERIOD_M15;
const int ATR_PERIOD=24;

datetime g_bar=0;
datetime g_last_manage_attempt=0;
double   g_tick_size=0.0;
double   g_point=0.0;
int      g_digits=0;

struct GridBar
  {
   long o;
   long h;
   long l;
   long c;
  };

//+------------------------------------------------------------------+
//| Signal core: chronological array, last element is a CLOSED bar.   |
//| Integer grid comparisons preserve the FTMO 0.01 tick arithmetic.  |
//+------------------------------------------------------------------+
long AbsL(const long x) { return(x<0 ? -x : x); }
long MaxL(const long a,const long b) { return(a>b ? a : b); }

bool SwingSignal(const GridBar &b[],const int n)
  {
   const int r=InpPivotRadius;
   const int a=InpMaxPivotAge;
   if(n<2*r+1 || n<ATR_PERIOD+1)
      return false;
   const int i=n-1;
   int hp=-1,hn=-1,lp=-1,ln=-1;
   bool final_event=false;
   // The earliest retained bar includes the entire pivot window for
   // every pivot that can satisfy the age gates on the signal bar.
   for(int j=2*r;j<=i;j++)
     {
      const int k=j-r;
      bool ph=true,pl=true;
      for(int q=k-r;q<=k+r;q++)
        {
         if(q==k) continue;
         if(b[k].h<=b[q].h) ph=false; // Equal highs are NOT pivots
         if(b[k].l>=b[q].l) pl=false; // Equal lows are NOT pivots
         if(!ph && !pl) break;
        }
      // Both updates are independent, including simultaneous events.
      if(ph) { hp=hn; hn=k; }
      if(pl) { lp=ln; ln=k; }
      if(j==i) final_event=(ph || pl);
     }
   if(!final_event || hp<0 || hn<0 || lp<0 || ln<0)
      return false;
   if(i-hn>a || i-ln>a || i-hp>2*a || i-lp>2*a)
      return false;

   long tr_sum=0;
   for(int j=i-ATR_PERIOD+1;j<=i;j++)
     {
      const long tr=MaxL(b[j].h-b[j].l,
                         MaxL(AbsL(b[j].h-b[j-1].c),
                              AbsL(b[j].l-b[j-1].c)));
      tr_sum+=tr;
     }
   if(tr_sum<=0) return false;
   // ATR24 is SMA of True Range, NOT the Wilder iATR smoothing.
   // delta >= migration% * (tr_sum/24), without floating rounding.
   if((b[hn].h-b[hp].h)*2400 < (long)InpMigrationPct*tr_sum)
      return false;
   if((b[ln].l-b[lp].l)*2400 < (long)InpMigrationPct*tr_sum)
      return false;
   const long range=b[i].h-b[i].l;
   if(range<=0 || b[i].c<=b[i].o)
      return false;
   return((b[i].c-b[i].l)*100 >= (long)InpCloseLocationPct*range);
  }

//+------------------------------------------------------------------+
//| Market data and symbol specification                             |
//+------------------------------------------------------------------+
void Skip(const string why)
  {
   if(InpLogSkips) Print("SSM: ",why);
  }

bool RefreshGrid()
  {
   g_tick_size=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_SIZE);
   g_point=SymbolInfoDouble(_Symbol,SYMBOL_POINT);
   g_digits=(int)SymbolInfoInteger(_Symbol,SYMBOL_DIGITS);
   return(MathIsValidNumber(g_tick_size) && g_tick_size>0.0 &&
          MathIsValidNumber(g_point) && g_point>0.0 &&
          g_digits>=0 && g_digits<=8);
  }

bool ValidPrice(const double p)
  {
   return(MathIsValidNumber(p) && p>0.0 && g_tick_size>0.0 &&
          p/g_tick_size<1.0e11);
  }

long ToTicks(const double p)
  {
   return (long)MathRound(p/g_tick_size);
  }

double GridPrice(const double p)
  {
   if(!ValidPrice(p)) return 0.0;
   return NormalizeDouble(MathRound(p/g_tick_size)*g_tick_size,g_digits);
  }

bool ReadQuote(MqlTick &q)
  {
   if(!SymbolInfoTick(_Symbol,q)) return false;
   return(ValidPrice(q.bid) && ValidPrice(q.ask) && q.ask>=q.bid && q.time>0);
  }

bool GetClosedSignal(double &signal_close,datetime &signal_time)
  {
   // Enough history for the entire previous-pivot age gate + its
   // left/right confirmation window and the ATR previous close.
   const int n=2*InpMaxPivotAge+2*InpPivotRadius+ATR_PERIOD+1;
   MqlRates rates[];
   ArraySetAsSeries(rates,false);
   if(CopyRates(_Symbol,SIGNAL_TF,1,n,rates)!=n)
     { Skip("Closed M15 history not ready; no late entry."); return false; }
   GridBar bars[];
   if(ArrayResize(bars,n)!=n) return false;
   for(int i=0;i<n;i++)
     {
      if(!ValidPrice(rates[i].open) || !ValidPrice(rates[i].high) ||
         !ValidPrice(rates[i].low)  || !ValidPrice(rates[i].close)) return false;
      if(i>0 && rates[i].time<=rates[i-1].time) return false;
      bars[i].o=ToTicks(rates[i].open);
      bars[i].h=ToTicks(rates[i].high);
      bars[i].l=ToTicks(rates[i].low);
      bars[i].c=ToTicks(rates[i].close);
      if(bars[i].l>bars[i].o || bars[i].l>bars[i].c ||
         bars[i].h<bars[i].o || bars[i].h<bars[i].c) return false;
     }
   signal_time=rates[n-1].time;
   signal_close=GridPrice(rates[n-1].close);
   return(SwingSignal(bars,n));
  }

//+------------------------------------------------------------------+
//| Broker-safe order preflight                                      |
//+------------------------------------------------------------------+
bool TradingAllowed(const bool entry)
  {
   if(!MQLInfoInteger(MQL_TRADE_ALLOWED) ||
      !TerminalInfoInteger(TERMINAL_TRADE_ALLOWED) ||
      !AccountInfoInteger(ACCOUNT_TRADE_ALLOWED) ||
      !AccountInfoInteger(ACCOUNT_TRADE_EXPERT)) return false;
   const long mode=SymbolInfoInteger(_Symbol,SYMBOL_TRADE_MODE);
   if(entry)
      return(mode==SYMBOL_TRADE_MODE_FULL || mode==SYMBOL_TRADE_MODE_LONGONLY);
   return(mode!=SYMBOL_TRADE_MODE_DISABLED);
  }

// Use broker-native session information, not a new strategy hours filter.
// If no session schedule is supplied at all, leave the decision to OrderCheck.
bool SessionOpen(const datetime now)
  {
   MqlDateTime dt={};
   if(!TimeToStruct(now,dt)) return false;
   const long seconds=(long)dt.hour*3600+(long)dt.min*60+dt.sec;
   bool has_schedule=false;
   for(int back=0;back<=1;back++)
     {
      const ENUM_DAY_OF_WEEK day=(ENUM_DAY_OF_WEEK)((dt.day_of_week+7-back)%7);
      for(uint index=0;index<24;index++)
        {
         datetime from=0,to=0;
         if(!SymbolInfoSessionTrade(_Symbol,day,index,from,to)) break;
         has_schedule=true;
         const long start=(long)from%86400;
         long end=(long)to%86400;
         if((long)to-(long)from>=86400 || (start==0 && end==0)) end=start+86400;
         else if(end<=start) end+=86400;
         const long relative=seconds+(long)back*86400;
         if(relative>=start && relative<end) return true;
        }
     }
   if(has_schedule) return false;
   for(int day=0;day<7;day++)
     {
      datetime from=0,to=0;
      if(SymbolInfoSessionTrade(_Symbol,(ENUM_DAY_OF_WEEK)day,0,from,to)) return false;
     }
   return true;
  }

// Volume is rejected, not increased or silently adjusted, if the
// broker cannot execute the research lot. Same check for closing.
bool ValidVolume(const double volume)
  {
   const double vmin=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN);
   const double vmax=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MAX);
   const double step=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   if(!MathIsValidNumber(volume) || !MathIsValidNumber(vmin) ||
      !MathIsValidNumber(vmax) || !MathIsValidNumber(step) ||
      vmin<=0 || vmax<vmin || step<=0 || volume<=0) return false;
   const double tol=MathMax(1e-10,step*1e-7);
   if(volume<vmin-tol || volume>vmax+tol) return false;
   return(MathAbs(volume-MathRound(volume/step)*step)<=tol);
  }

bool Filling(ENUM_ORDER_TYPE_FILLING &fill)
  {
   const long mode=SymbolInfoInteger(_Symbol,SYMBOL_TRADE_EXEMODE);
   const long flags=SymbolInfoInteger(_Symbol,SYMBOL_FILLING_MODE);
   // Prefer full fill, as a smaller fill is not the research volume.
   if(mode==SYMBOL_TRADE_EXECUTION_INSTANT || mode==SYMBOL_TRADE_EXECUTION_REQUEST ||
      (flags & SYMBOL_FILLING_FOK)!=0)
     { fill=ORDER_FILLING_FOK; return true; }
   if((flags & SYMBOL_FILLING_IOC)!=0)
     { fill=ORDER_FILLING_IOC; return true; }
   if(mode!=SYMBOL_TRADE_EXECUTION_MARKET)
     { fill=ORDER_FILLING_RETURN; return true; }
   return false;
  }

// This EA does not share a symbol position with other strategies, on
// either netting or hedging accounts. No pending orders are created.
bool HasSymbolExposure()
  {
   for(int i=PositionsTotal()-1;i>=0;i--)
     {
      const ulong ticket=PositionGetTicket(i);
      if(ticket!=0 && PositionGetString(POSITION_SYMBOL)==_Symbol) return true;
     }
   for(int i=OrdersTotal()-1;i>=0;i--)
     {
      const ulong ticket=OrderGetTicket(i);
      if(ticket!=0 && OrderGetString(ORDER_SYMBOL)==_Symbol) return true;
     }
   return false;
  }

bool OwnBuy(const ulong ticket)
  {
   return(ticket!=0 && PositionSelectByTicket(ticket) &&
          PositionGetString(POSITION_SYMBOL)==_Symbol &&
          (ulong)PositionGetInteger(POSITION_MAGIC)==InpMagic &&
          PositionGetInteger(POSITION_TYPE)==POSITION_TYPE_BUY);
  }

// The original strategy forbids a new signal on its prior exit bar.
// Check deal history before each new entry, also after EA reattachment.
bool ExitSince(const datetime from,const datetime to)
  {
   if(from<=0 || to<from || !HistorySelect(from,to)) return true;
   for(int i=HistoryDealsTotal()-1;i>=0;i--)
     {
      const ulong d=HistoryDealGetTicket(i);
      if(d==0) continue;
      if(HistoryDealGetString(d,DEAL_SYMBOL)!=_Symbol ||
         (ulong)HistoryDealGetInteger(d,DEAL_MAGIC)!=InpMagic) continue;
      const long e=HistoryDealGetInteger(d,DEAL_ENTRY);
      if(e==DEAL_ENTRY_OUT || e==DEAL_ENTRY_OUT_BY || e==DEAL_ENTRY_INOUT)
         return true;
     }
   return false;
  }

// Basic protective-stop geometry only: no fixed cash cap or custom
// minimum/maximum entry-to-SL distance. Broker stop rules still apply.
bool ProtectiveStopValid(const double entry,const double sl,const double volume)
  {
   return(ValidPrice(entry) && ValidPrice(sl) && ValidVolume(volume) && sl<entry);
  }

bool StopsAllowed(const MqlTick &q,const double sl,const double tp,const bool modify)
  {
   if(!ValidPrice(sl) || !ValidPrice(tp) || sl>=q.bid || tp<=q.bid) return false;
   long points=SymbolInfoInteger(_Symbol,SYMBOL_TRADE_STOPS_LEVEL);
   if(points<0) return false;
   const long freeze=SymbolInfoInteger(_Symbol,SYMBOL_TRADE_FREEZE_LEVEL);
   if(modify && freeze>points) points=freeze;
   const double min_distance=(double)points*g_point;
   const double eps=g_tick_size*1e-7;
   if(q.bid-sl+eps<min_distance || tp-q.bid+eps<min_distance) return false;
   // Freeze level is a strict boundary when modifying an open trade.
   if(modify && freeze>0 &&
      (q.bid-sl<=(double)freeze*g_point+eps || tp-q.bid<=(double)freeze*g_point+eps))
      return false;
   return true;
  }

bool Accepted(const uint retcode)
  {
   return(retcode==TRADE_RETCODE_DONE || retcode==TRADE_RETCODE_DONE_PARTIAL ||
          retcode==TRADE_RETCODE_PLACED);
  }

bool CheckedSend(MqlTradeRequest &request,const string context)
  {
   MqlTradeCheckResult check={};
   ResetLastError();
   if(!OrderCheck(request,check) || (check.retcode!=0 && check.retcode!=TRADE_RETCODE_DONE))
     {
      PrintFormat("SSM %s skipped by OrderCheck: retcode=%u, %s, error=%d",
                  context,check.retcode,check.comment,GetLastError());
      return false;
     }
   MqlTradeResult result={};
   ResetLastError();
   const bool sent=OrderSend(request,result);
   if(!sent || !Accepted(result.retcode))
     {
      PrintFormat("SSM %s not accepted: retcode=%u, %s, error=%d",
                  context,result.retcode,result.comment,GetLastError());
      return false;
     }
   return true;
  }

//+------------------------------------------------------------------+
//| Entry: absolute signal SL, current Ask, target from fill risk.     |
//+------------------------------------------------------------------+
void EnterBuy(const double signal_close)
  {
   if(!TradingAllowed(true)) { Skip("Trading not permitted."); return; }
   if(HasSymbolExposure()) return;
   if(!ValidVolume(InpLots)) { Skip("Fixed volume is not supported by broker."); return; }
   const long allowed=SymbolInfoInteger(_Symbol,SYMBOL_ORDER_MODE);
   if((allowed & SYMBOL_ORDER_MARKET)==0 || (allowed & SYMBOL_ORDER_SL)==0 ||
      (allowed & SYMBOL_ORDER_TP)==0)
     { Skip("Market orders with attached SL/TP not supported."); return; }
   const double limit=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_LIMIT);
   if(limit>0.0 && InpLots>limit+1e-9) { Skip("Symbol volume limit."); return; }
   MqlTick q={};
   if(!ReadQuote(q)) return;
   if(!SessionOpen(q.time)) { Skip("Broker trade session is closed."); return; }
   const double sl=GridPrice(signal_close-InpStopOffset);
   if(!ProtectiveStopValid(q.ask,sl,InpLots) || q.ask-sl<=q.ask-q.bid)
     { Skip("Invalid protective SL or SL not below Bid."); return; }
   const double tp=GridPrice(q.ask+InpRewardRisk*(q.ask-sl));
   if(tp<=q.ask || !StopsAllowed(q,sl,tp,false))
     { Skip("Broker stop-distance or price-grid constraint."); return; }
   double margin=0.0;
   if(!OrderCalcMargin(ORDER_TYPE_BUY,_Symbol,InpLots,q.ask,margin) ||
      !MathIsValidNumber(margin) || margin<0 || margin>AccountInfoDouble(ACCOUNT_MARGIN_FREE))
     { Skip("Insufficient or unavailable margin."); return; }
   ENUM_ORDER_TYPE_FILLING fill=ORDER_FILLING_FOK;
   if(!Filling(fill)) { Skip("No supported filling policy."); return; }
   MqlTradeRequest request={};
   request.action=TRADE_ACTION_DEAL;
   request.symbol=_Symbol;
   request.magic=InpMagic;
   request.volume=InpLots;
   request.type=ORDER_TYPE_BUY;
   request.price=GridPrice(q.ask);
   request.sl=sl;
   request.tp=tp;
   request.deviation=InpDeviationPoints;
   request.type_filling=fill;
   request.comment="SSM Buy";
   // The attached SL/TP protect the position from its first fill.
   // ManagePositions subsequently reconciles TP to the actual fill.
   CheckedSend(request,"entry");
  }

//+------------------------------------------------------------------+
//| Position lifecycle, including time exit and actual fill TP        |
//+------------------------------------------------------------------+
bool CloseBuy(const ulong ticket,const MqlTick &q,const string why)
  {
   if(!OwnBuy(ticket) || !TradingAllowed(false) || !SessionOpen(q.time)) return false;
   const double volume=PositionGetDouble(POSITION_VOLUME);
   if(!ValidVolume(volume)) { Skip("Cannot close: invalid position volume."); return false; }
   ENUM_ORDER_TYPE_FILLING fill=ORDER_FILLING_FOK;
   if(!Filling(fill)) return false;
   MqlTradeRequest request={};
   request.action=TRADE_ACTION_DEAL;
   request.position=ticket; // Ticket-specific, also for hedging
   request.symbol=_Symbol;
   request.magic=InpMagic;
   request.volume=volume;
   request.type=ORDER_TYPE_SELL; // ONLY closes an owned BUY, never a SELL entry
   request.price=GridPrice(q.bid);
   request.deviation=InpDeviationPoints;
   request.type_filling=fill;
   request.comment="SSM close";
   return CheckedSend(request,why);
  }

bool ModifyTarget(const ulong ticket,const MqlTick &q,const double sl,const double tp)
  {
   if(!OwnBuy(ticket) || !TradingAllowed(false) || !SessionOpen(q.time) ||
      !StopsAllowed(q,sl,tp,true)) return false;
   const double freeze=(double)SymbolInfoInteger(_Symbol,SYMBOL_TRADE_FREEZE_LEVEL)*g_point;
   const double old_tp=PositionGetDouble(POSITION_TP);
   if(freeze>0.0 && old_tp>0.0 && MathAbs(old_tp-q.bid)<=freeze+g_tick_size*1e-7)
      return false;
   MqlTradeRequest request={};
   request.action=TRADE_ACTION_SLTP;
   request.position=ticket;
   request.symbol=_Symbol;
   request.magic=InpMagic;
   request.sl=sl; // Never widen or trail the frozen absolute SL
   request.tp=tp;
   return CheckedSend(request,"actual-fill target alignment");
  }

// Return true if an owned position existed, even if just closed.
// A rejected close is retried on a later tick; never send in a loop.
bool ManagePositions(const MqlTick &q)
  {
   bool found=false;
   for(int i=PositionsTotal()-1;i>=0;i--)
     {
      const ulong ticket=PositionGetTicket(i);
      if(!OwnBuy(ticket)) continue;
      found=true;
      const datetime opened=(datetime)PositionGetInteger(POSITION_TIME);
      const int shift=iBarShift(_Symbol,SIGNAL_TF,opened,false);
      const double entry=PositionGetDouble(POSITION_PRICE_OPEN);
      const double sl=PositionGetDouble(POSITION_SL);
      const double old_tp=PositionGetDouble(POSITION_TP);
      const double volume=PositionGetDouble(POSITION_VOLUME);
      const bool invalid=(MathAbs(volume-InpLots)>1e-8 || !ProtectiveStopValid(entry,sl,volume));
      const double tp=(!invalid ? GridPrice(entry+InpRewardRisk*(entry-sl)) : 0.0);
      const bool timed=(shift>=InpHoldingBars);
      // A live scheduled close can only be sent at the first available
      // tick after eight completed bars; not at a known historical close.
      // Existing server SL/TP remain active, with real tick chronology.
      const bool must_close=(invalid || tp<=entry || timed || q.bid>=tp || q.bid<=sl);
      const bool align=(old_tp<=0.0 || MathAbs(old_tp-tp)>g_tick_size*0.25);
      if(!must_close && !align) continue;
      if(g_last_manage_attempt>0 && q.time-g_last_manage_attempt<5) continue;
      g_last_manage_attempt=q.time;
      if(must_close)
        {
         CloseBuy(ticket,q,(timed ? "time exit" : "price protection exit"));
         continue;
        }
      if(!ModifyTarget(ticket,q,sl,tp) && old_tp<=0.0)
        {
         // A position without a server TP is not a valid completed entry.
         // Keep its server SL and try to close rather than leave it unmanaged.
         CloseBuy(ticket,q,"missing target protection");
        }
     }
   return found;
  }

//+------------------------------------------------------------------+
//| Standard Expert Advisor events                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpPivotRadius<1 || InpPivotRadius>100 ||
      InpMaxPivotAge<InpPivotRadius || InpMaxPivotAge>2000 ||
      InpMigrationPct<1 || InpMigrationPct>10000 ||
      InpCloseLocationPct<1 || InpCloseLocationPct>100 ||
      InpHoldingBars<1 || InpHoldingBars>10000 || InpMagic==0 ||
      !MathIsValidNumber(InpLots) || InpLots<=0.0 ||
      !MathIsValidNumber(InpStopOffset) || InpStopOffset<=0.0 ||
      !MathIsValidNumber(InpRewardRisk) || InpRewardRisk<=0.0)
      return INIT_PARAMETERS_INCORRECT;
   if(!RefreshGrid()) { Print("SSM: symbol price grid unavailable."); return INIT_FAILED; }
   // No broker name, account number, chart timeframe or tester-mode lock.
   // The signal timeframe itself remains M15 on all chart timeframes.
   g_bar=iTime(_Symbol,SIGNAL_TF,0);
   g_last_manage_attempt=0;
   Print("SSM BUY: intended for XAUUSD M15; fixed-volume, closed-bar research defaults.");
   if(!ValidVolume(InpLots)) Print("SSM: this broker does not support the configured fixed lot; entries will be skipped.");
   return INIT_SUCCEEDED;
  }

void OnTick()
  {
   if(!RefreshGrid()) return;
   MqlTick q={};
   if(!ReadQuote(q)) return;
   const datetime current=iTime(_Symbol,SIGNAL_TF,0);
   // Always manage positions, regardless of signal readiness.
   const bool was_open=ManagePositions(q);
   if(current<=0) return;
   if(g_bar==0) { g_bar=current; return; } // No stale signal on attachment
   if(current<=g_bar) return;
   g_bar=current; // One entry opportunity per newly opened M15 bar
   if(was_open || HasSymbolExposure()) return;
   // Research uses Bid candles. Last-price chart symbols are not equivalent.
   if(SymbolInfoInteger(_Symbol,SYMBOL_CHART_MODE)!=SYMBOL_CHART_MODE_BID) return;
   double signal_close=0.0;
   datetime signal_time=0;
   if(!GetClosedSignal(signal_close,signal_time)) return;
   // Refuse a delayed/misaligned history snapshot.
   if(signal_time!=iTime(_Symbol,SIGNAL_TF,1) || signal_time>=current ||
      current!=iTime(_Symbol,SIGNAL_TF,0)) return;
   if(ExitSince(signal_time,q.time)) { Skip("Serial overlap/exit-bar guard."); return; }
   EnterBuy(signal_close);
  }
//+------------------------------------------------------------------+

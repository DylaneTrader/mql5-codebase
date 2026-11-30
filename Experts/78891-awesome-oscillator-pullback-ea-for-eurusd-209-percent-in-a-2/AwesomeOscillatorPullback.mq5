//+------------------------------------------------------------------+
//|                                    AwesomeOscillatorPullback.mq5 |
//|                                                     Bruno Myrrha |
//+------------------------------------------------------------------+
//| Purpose:      Places a buy stop at the daily low of three days   |
//|               ago when the open of two bars ago is below a       |
//|               weighted moving average and the Awesome Oscillator |
//|               falls; a sell stop at the daily high of three days |
//|               ago in the mirror case. Stop in ATRs, target in    |
//|               percent of the entry, break-even and trailing stop |
//|               in pips. The volume risks a fixed amount of money  |
//|               between entry and stop.                            |
//| Failure mode: Signals are evaluated once per bar, on the first   |
//|               tick of the new bar. The ATR (Wilder smoothing) is |
//|               computed inside the EA; all indicator values are   |
//|               rounded to 6 decimals before they are compared or  |
//|               used in a price. When the money at risk buys less  |
//|               than the minimum volume, the minimum volume is     |
//|               used and the loss can exceed that amount.          |
//| Dependencies: none (built-in iMA and iAO only)                   |
//| Part of:      AwesomeOscillatorPullback Expert Advisor           |
//+------------------------------------------------------------------+

#property copyright "Bruno Nunes Myrrha Ribeiro"
#property link      "https://www.mql5.com/en/users/bruno_myrrha"
#property version   "1.03"

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input double InpRiskMoney     = 20.0;   // money at risk per trade, account currency
input double InpMaxLots       = 100.0;  // maximum volume per trade
input int    InpMagic         = 260945; // magic number
input int    InpMaPeriod      = 14;     // weighted moving average period (close)
input int    InpAtrPeriod     = 24;     // ATR period of the stop
input double InpStopAtr       = 1.5;    // stop distance, in ATRs
input double InpTargetPct     = 0.7;    // target distance, percent of entry
input double InpBreakEvenPips = 245;    // profit in pips that moves the stop to entry
input double InpTrailPips     = 145;    // trailing stop distance, pips
input double InpTrailStart    = 15;     // profit in pips that starts the trailing stop
input int    InpExpiryBars    = 12;     // bars a pending order stays alive

//+------------------------------------------------------------------+
//| Constants and state                                              |
//+------------------------------------------------------------------+
#define ATR_WINDOW 2000                 // bars used to seed the ATR
#define MIN_BARS   30                   // bars required before trading
#define VALUE_EPS  1e-10                // rounding guard for indicator values

int      g_ma       = INVALID_HANDLE;   // weighted moving average handle
int      g_ao       = INVALID_HANDLE;   // Awesome Oscillator handle
double   g_pip      = 0;                // pip size of the chart symbol
datetime g_last_bar = 0;                // open time of the last processed bar

//+------------------------------------------------------------------+
//| Rounds a price to the symbol tick size                           |
//+------------------------------------------------------------------+
double FixPrice(const double price)
  {
   double tick=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_SIZE);
   if(tick==0)
      return(NormalizeDouble(price,_Digits));
   return(NormalizeDouble(tick*MathRound(NormalizeDouble(price,_Digits)/tick),_Digits));
  }

//+------------------------------------------------------------------+
//| Indicator value rounded to 6 decimals                            |
//+------------------------------------------------------------------+
double Value6(const double value)
  {
   return(NormalizeDouble(value+VALUE_EPS,6));
  }

//+------------------------------------------------------------------+
//| True when two prices are equal at the symbol digits              |
//+------------------------------------------------------------------+
bool SamePrice(const double a,const double b)
  {
   return(NormalizeDouble(a-b,_Digits)==0);
  }

//+------------------------------------------------------------------+
//| ATR with Wilder smoothing on closed bar 1. The first bars of the |
//| window average all the ranges seen so far                        |
//+------------------------------------------------------------------+
bool Atr(double &atr)
  {
   MqlRates rates[];
   int      count=MathMin(Bars(_Symbol,_Period),ATR_WINDOW);
   if(CopyRates(_Symbol,_Period,0,count,rates)<count)
      return(false);
   atr=rates[0].high-rates[0].low;
   for(int i=1; i<=count-2; i++)
     {
      double prev=rates[i-1].close;
      double tr=MathMax(rates[i].high,prev)-MathMin(rates[i].low,prev);
      int    n=MathMin(i+1,InpAtrPeriod);
      atr=((n-1)*atr+tr)/n;
     }
   atr=Value6(atr);
   return(true);
  }

//+------------------------------------------------------------------+
//| True inside a trading session of the chart symbol, server time   |
//+------------------------------------------------------------------+
bool IsMarketOpen(void)
  {
   datetime now=TimeTradeServer();
   MqlDateTime dt;
   TimeToStruct(now,dt);
   int      tod=(int)(now%86400);
   datetime from,to;
   for(int s=0; SymbolInfoSessionTrade(_Symbol,(ENUM_DAY_OF_WEEK)dt.day_of_week,s,from,to); s++)
     {
      int f=(int)(from%86400),t=(int)(to%86400);
      if(f<t ? (tod>=f && tod<=t) : (tod>=f || tod<=t))
         return(true);
     }
   return(false);
  }

//+------------------------------------------------------------------+
//| Rounds a volume down to a number of decimals                     |
//+------------------------------------------------------------------+
double RoundDown(const double value,const int decimals)
  {
   double p=MathPow(10,decimals);
   return(NormalizeDouble(MathFloor(value*p+0.00000001)/p,decimals));
  }

//+------------------------------------------------------------------+
//| Volume that loses the money at risk when the stop is hit, kept   |
//| between the minimum volume and the maximum allowed               |
//+------------------------------------------------------------------+
double Volume(const double price,const double sl)
  {
   double value=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_VALUE)/
                SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_SIZE);
   double loss=NormalizeDouble(value*MathAbs(price-sl),7);
   if(loss<=0)
      return(0);
   double step=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   int    decimals=0;
   while(decimals<2 && NormalizeDouble(step,decimals)!=NormalizeDouble(step,8))
      decimals++;
   double min_lot=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN);
   double cap=MathMin(InpMaxLots,SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MAX));
   double lots=MathMin(RoundDown(InpRiskMoney/loss,decimals),cap);
   return(RoundDown(MathMax(lots,min_lot),decimals));
  }

//+------------------------------------------------------------------+
//| Sends a request and reports whether the server accepted it       |
//+------------------------------------------------------------------+
bool Send(MqlTradeRequest &request)
  {
   MqlTradeResult result;
   ZeroMemory(result);
   return(OrderSend(request,result) &&
          (result.retcode==TRADE_RETCODE_DONE || result.retcode==TRADE_RETCODE_PLACED));
  }

//+------------------------------------------------------------------+
//| Deletes a pending order                                          |
//+------------------------------------------------------------------+
bool DeleteOrder(const ulong ticket)
  {
   MqlTradeRequest request;
   ZeroMemory(request);
   request.action=TRADE_ACTION_REMOVE;
   request.order=ticket;
   return(Send(request));
  }

//+------------------------------------------------------------------+
//| Moves the stop of a position, if the broker's stop level allows  |
//+------------------------------------------------------------------+
void MoveStop(const ulong ticket,const bool buy,const double sl)
  {
   double tp=PositionGetDouble(POSITION_TP);
   double gap=(double)SymbolInfoInteger(_Symbol,SYMBOL_TRADE_STOPS_LEVEL)*_Point;
   double bid=SymbolInfoDouble(_Symbol,SYMBOL_BID);
   double ask=SymbolInfoDouble(_Symbol,SYMBOL_ASK);
   if(buy ? (bid-sl<=gap || (tp>0 && tp-bid<=gap)) : (sl-ask<=gap || (tp>0 && ask-tp<=gap)))
      return;
   MqlTradeRequest request;
   ZeroMemory(request);
   request.action=TRADE_ACTION_SLTP;
   request.symbol=_Symbol;
   request.magic=InpMagic;
   request.position=ticket;
   request.sl=FixPrice(sl);
   request.tp=(tp!=0) ? FixPrice(tp) : 0;
   Send(request);
  }

//+------------------------------------------------------------------+
//| Break-even, then trailing stop, for each open position           |
//+------------------------------------------------------------------+
void ManagePositions(void)
  {
   double be_dist=NormalizeDouble(InpBreakEvenPips*g_pip,_Digits);
   double trail=NormalizeDouble(InpTrailPips*g_pip,_Digits);
   double start=NormalizeDouble(InpTrailStart*g_pip,_Digits);
   for(int i=PositionsTotal()-1; i>=0; i--)
     {
      ulong ticket=PositionGetTicket(i);
      if(!PositionSelectByTicket(ticket) || PositionGetInteger(POSITION_MAGIC)!=InpMagic ||
         PositionGetString(POSITION_SYMBOL)!=_Symbol)
         continue;
      bool   buy=(PositionGetInteger(POSITION_TYPE)==POSITION_TYPE_BUY);
      double dir=buy ? 1.0 : -1.0;
      double bid=NormalizeDouble(SymbolInfoDouble(_Symbol,SYMBOL_BID),_Digits);
      double ask=NormalizeDouble(SymbolInfoDouble(_Symbol,SYMBOL_ASK),_Digits);
      double price=buy ? bid : ask;
      double open=PositionGetDouble(POSITION_PRICE_OPEN);
      double profit=NormalizeDouble(dir*(price-open),_Digits);
      double entry=FixPrice(open);
      double sl=NormalizeDouble(PositionGetDouble(POSITION_SL),_Digits);
      //--- break-even
      if(be_dist>0 && profit>=be_dist && dir*(price-entry)>=0 && (sl==0 || dir*(entry-sl)>0))
        {
         MoveStop(ticket,buy,entry);
         if(!PositionSelectByTicket(ticket))
            continue;
         sl=NormalizeDouble(PositionGetDouble(POSITION_SL),_Digits);
        }
      //--- trailing stop
      double level=FixPrice(price-dir*trail);
      if(trail>0 && profit>=start && (sl==0 || dir*(level-sl)>0))
         MoveStop(ticket,buy,level);
     }
  }

//+------------------------------------------------------------------+
//| Cancels pending orders that have lived the expiry, in bars       |
//+------------------------------------------------------------------+
void ManageExpiry(void)
  {
   for(int i=OrdersTotal()-1; i>=0; i--)
     {
      ulong ticket=OrderGetTicket(i);
      if(!OrderSelect(ticket) || OrderGetInteger(ORDER_MAGIC)!=InpMagic ||
         OrderGetString(ORDER_SYMBOL)!=_Symbol)
         continue;
      datetime setup=(datetime)OrderGetInteger(ORDER_TIME_SETUP);
      if(iBarShift(_Symbol,_Period,setup)>=InpExpiryBars)
         DeleteOrder(ticket);
     }
  }

//+------------------------------------------------------------------+
//| Places a stop order, replacing a previous one of the same side.  |
//| Skipped while a position is open or when the prices break the    |
//| broker's stop level                                              |
//+------------------------------------------------------------------+
void PlaceStop(const bool buy,const double atr)
  {
   double dir=buy ? 1.0 : -1.0;
   double price=FixPrice(buy ? iLow(_Symbol,PERIOD_D1,3) : iHigh(_Symbol,PERIOD_D1,3));
   double sl=FixPrice(price-dir*InpStopAtr*atr);
   double tp=FixPrice(price+dir*price*InpTargetPct/100.0);
   double lots=Volume(price,sl);
   if(lots<=0 || lots<SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN))
      return;
//--- one position at a time
   for(int i=PositionsTotal()-1; i>=0; i--)
      if(PositionSelectByTicket(PositionGetTicket(i)) &&
         PositionGetInteger(POSITION_MAGIC)==InpMagic && PositionGetString(POSITION_SYMBOL)==_Symbol)
         return;
   ENUM_ORDER_TYPE type=buy ? ORDER_TYPE_BUY_STOP : ORDER_TYPE_SELL_STOP;
//--- replace the previous stop order of the same side
   for(int i=OrdersTotal()-1; i>=0; i--)
     {
      ulong ticket=OrderGetTicket(i);
      if(OrderSelect(ticket) && OrderGetInteger(ORDER_MAGIC)==InpMagic &&
         OrderGetString(ORDER_SYMBOL)==_Symbol && OrderGetInteger(ORDER_TYPE)==type && !DeleteOrder(ticket))
         return;
     }
//--- prices must respect the broker's minimum distance
   double market=buy ? SymbolInfoDouble(_Symbol,SYMBOL_ASK) : SymbolInfoDouble(_Symbol,SYMBOL_BID);
   double gap=(double)SymbolInfoInteger(_Symbol,SYMBOL_TRADE_STOPS_LEVEL)*_Point;
   double entry=market+dir*gap;
   if((dir*(price-entry)<0 && !SamePrice(price,entry)) ||
      (dir*(price-dir*gap-sl)<0 && !SamePrice(sl,price-dir*gap)) ||
      (dir*(tp-price-dir*gap)<0 && !SamePrice(tp,price+dir*gap)))
      return;
   double margin=0;
   if(!OrderCalcMargin(buy ? ORDER_TYPE_BUY : ORDER_TYPE_SELL,_Symbol,lots,price,margin) ||
      AccountInfoDouble(ACCOUNT_MARGIN_FREE)<=margin)
      return;
   MqlTradeRequest request;
   ZeroMemory(request);
   request.action=TRADE_ACTION_PENDING;
   request.symbol=_Symbol;
   request.type=type;
   request.volume=MathMin(lots,SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MAX));
   request.price=price;
   request.sl=sl;
   request.tp=tp;
   request.magic=InpMagic;
   request.type_filling=((SymbolInfoInteger(_Symbol,SYMBOL_FILLING_MODE)&SYMBOL_FILLING_FOK)!=0) ?
                        ORDER_FILLING_FOK : ORDER_FILLING_IOC;
   if((SymbolInfoInteger(_Symbol,SYMBOL_EXPIRATION_MODE)&SYMBOL_EXPIRATION_GTC)==0)
      request.type_time=ORDER_TIME_DAY;
   Send(request);
  }

//+------------------------------------------------------------------+
//| Expert initialization: creates the indicator handles             |
//+------------------------------------------------------------------+
int OnInit(void)
  {
   g_pip=(_Digits==3 || _Digits==5) ? 10*_Point : _Point;
   g_ma=iMA(_Symbol,_Period,InpMaPeriod,0,MODE_LWMA,PRICE_CLOSE);
   g_ao=iAO(_Symbol,_Period);
   return((g_ma==INVALID_HANDLE || g_ao==INVALID_HANDLE) ? INIT_FAILED : INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Expert deinitialization: releases the indicator handles          |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   IndicatorRelease(g_ma);
   IndicatorRelease(g_ao);
  }

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick(void)
  {
   datetime bar=iTime(_Symbol,_Period,0);
   if(bar==g_last_bar || Bars(_Symbol,_Period)<MIN_BARS)
      return;
   g_last_bar=bar;
   if(!IsMarketOpen())
      return;
//--- exits first, then entries
   ManagePositions();
   ManageExpiry();
//--- weighted average on bar 3, oscillator on bars 2 and 1
   double ma[],ao[];
   if(CopyBuffer(g_ma,0,3,1,ma)<1 || CopyBuffer(g_ao,0,1,2,ao)<2)
      return;
   double open2=iOpen(_Symbol,_Period,2);
   double ma3=Value6(ma[0]),ao2=Value6(ao[0]),ao1=Value6(ao[1]);
   bool   buy=(open2<ma3 && ao1<ao2);
   bool   sell=(open2>ma3 && ao1>ao2);
   double atr=0;
   if((buy || sell) && Atr(atr))
      PlaceStop(buy,atr);
  }
//+------------------------------------------------------------------+

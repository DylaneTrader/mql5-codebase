//+------------------------------------------------------------------+
//|                                     BreakEvenTrailingManager.mq5 |
//|                                                   app.develop.sk |
//+------------------------------------------------------------------+
#property copyright "app.develop.sk"
#property version   "1.00"
#property description "Moves the stop loss of open positions to break-even and then trails it."
#property description "It never opens trades. Works with manual trades and with other Expert Advisors."
#include <Trade/Trade.mqh>

//--- trailing distance mode
enum ENUM_TRAIL_MODE
  {
   TRAIL_FIXED_PIPS = 0, // Fixed distance in pips
   TRAIL_ATR        = 1  // ATR multiple
  };

//--- input parameters
input bool            InpAllSymbols    = false;            // Manage all symbols (false = chart symbol only)
input long            InpMagic         = 0;                // Manage only this magic number (0 = all)
input bool            InpUseBreakEven  = true;             // Enable break-even
input double          InpBETriggerPips = 15.0;             // Profit in pips that triggers break-even
input double          InpBELockPips    = 2.0;              // Pips locked in at break-even
input bool            InpUseTrailing   = true;             // Enable trailing stop
input ENUM_TRAIL_MODE InpTrailMode     = TRAIL_FIXED_PIPS; // Trailing distance mode
input double          InpTrailPips     = 25.0;             // Fixed trailing distance (pips)
input int             InpATRPeriod     = 14;               // ATR period (ATR mode)
input double          InpATRMultiplier = 2.0;              // ATR multiplier (ATR mode)
input double          InpStepPips      = 5.0;              // Minimum stop loss improvement (pips)

CTrade  ExtTrade;
int     ExtATRHandle = INVALID_HANDLE;
string  ExtATRSymbol = "";
//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- check the input parameters
   if(InpBETriggerPips<=InpBELockPips || InpTrailPips<=0.0 || InpATRPeriod<1 || InpATRMultiplier<=0.0 || InpStepPips<0.0)
     {
      Print("Invalid input parameters");
      return(INIT_PARAMETERS_INCORRECT);
     }
//--- a timer keeps managing positions when the chart symbol has no ticks
   EventSetTimer(1);
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   if(ExtATRHandle!=INVALID_HANDLE)
      IndicatorRelease(ExtATRHandle);
   Comment("");
  }
//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
   ManagePositions();
  }
//+------------------------------------------------------------------+
//| Timer function                                                   |
//+------------------------------------------------------------------+
void OnTimer()
  {
   ManagePositions();
  }
//+------------------------------------------------------------------+
//| Pip size of a symbol (10 points on 3 and 5 digit quotes)         |
//+------------------------------------------------------------------+
double PipSize(const string symbol)
  {
   int    digits=(int)SymbolInfoInteger(symbol,SYMBOL_DIGITS);
   double point=SymbolInfoDouble(symbol,SYMBOL_POINT);
   return((digits==3 || digits==5) ? point*10.0 : point);
  }
//+------------------------------------------------------------------+
//| Trailing distance in price units                                 |
//+------------------------------------------------------------------+
double TrailDistance(const string symbol)
  {
   if(InpTrailMode==TRAIL_FIXED_PIPS)
      return(InpTrailPips*PipSize(symbol));
//--- recreate the ATR handle when the symbol changes
   if(symbol!=ExtATRSymbol || ExtATRHandle==INVALID_HANDLE)
     {
      if(ExtATRHandle!=INVALID_HANDLE)
         IndicatorRelease(ExtATRHandle);
      ExtATRHandle=iATR(symbol,_Period,InpATRPeriod);
      ExtATRSymbol=symbol;
     }
   double atr[];
   if(ExtATRHandle==INVALID_HANDLE || CopyBuffer(ExtATRHandle,0,0,1,atr)<1)
      return(0.0);
   return(atr[0]*InpATRMultiplier);
  }
//+------------------------------------------------------------------+
//| Check the broker stops level for a new stop loss                 |
//+------------------------------------------------------------------+
bool StopAllowed(const string symbol,const long type,const double sl)
  {
   double min_dist=(double)SymbolInfoInteger(symbol,SYMBOL_TRADE_STOPS_LEVEL)*SymbolInfoDouble(symbol,SYMBOL_POINT);
   if(type==POSITION_TYPE_BUY)
      return(SymbolInfoDouble(symbol,SYMBOL_BID)-sl>min_dist);
   return(sl-SymbolInfoDouble(symbol,SYMBOL_ASK)>min_dist);
  }
//+------------------------------------------------------------------+
//| Break-even and trailing for every position in scope              |
//+------------------------------------------------------------------+
void ManagePositions()
  {
   int managed=0;
   for(int i=PositionsTotal()-1; i>=0; i--)
     {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0)
         continue;
      string symbol=PositionGetString(POSITION_SYMBOL);
      //--- skip positions outside the selected scope
      if(!InpAllSymbols && symbol!=_Symbol)
         continue;
      if(InpMagic!=0 && PositionGetInteger(POSITION_MAGIC)!=InpMagic)
         continue;
      managed++;
      long   type=PositionGetInteger(POSITION_TYPE);
      double open=PositionGetDouble(POSITION_PRICE_OPEN);
      double sl=PositionGetDouble(POSITION_SL);
      double tp=PositionGetDouble(POSITION_TP);
      double pip=PipSize(symbol);
      bool   is_buy=(type==POSITION_TYPE_BUY);
      double price=is_buy ? SymbolInfoDouble(symbol,SYMBOL_BID) : SymbolInfoDouble(symbol,SYMBOL_ASK);
      double profit_pips=is_buy ? (price-open)/pip : (open-price)/pip;
      double new_sl=sl;
      //--- break-even
      if(InpUseBreakEven && profit_pips>=InpBETriggerPips)
        {
         double be=is_buy ? open+InpBELockPips*pip : open-InpBELockPips*pip;
         if(is_buy && new_sl<be)
            new_sl=be;
         if(!is_buy && (new_sl==0.0 || new_sl>be))
            new_sl=be;
        }
      //--- trailing stop, only once the position is in profit
      if(InpUseTrailing)
        {
         double dist=TrailDistance(symbol);
         double step=InpStepPips*pip;
         if(dist>0.0)
           {
            double target=is_buy ? price-dist : price+dist;
            if(is_buy && target>open && (new_sl==0.0 || target>=new_sl+step))
               new_sl=target;
            if(!is_buy && target<open && (new_sl==0.0 || target<=new_sl-step))
               new_sl=target;
           }
        }
      //--- send the modification only when the stop loss really changes
      new_sl=NormalizeDouble(new_sl,(int)SymbolInfoInteger(symbol,SYMBOL_DIGITS));
      if(new_sl!=sl && new_sl>0.0 && StopAllowed(symbol,type,new_sl))
         ExtTrade.PositionModify(ticket,new_sl,tp);
     }
   Comment("Break-even / trailing manager\nPositions managed: ",managed);
  }
//+------------------------------------------------------------------+

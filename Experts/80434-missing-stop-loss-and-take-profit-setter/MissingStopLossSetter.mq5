//+------------------------------------------------------------------+
//|                                        MissingStopLossSetter.mq5 |
//|                                                   app.develop.sk |
//+------------------------------------------------------------------+
#property copyright "app.develop.sk"
#property version   "1.00"
#property description "Finds open positions without a stop loss or take profit and adds them at a"
#property description "fixed distance in pips from the open price. It never opens or closes trades."
#include <Trade/Trade.mqh>

//--- input parameters
input double InpSLPips     = 40.0;  // Stop loss distance from the open price (pips, 0 = do not add)
input double InpTPPips     = 80.0;  // Take profit distance from the open price (pips, 0 = do not add)
input bool   InpAllSymbols = false; // Check positions of all symbols (false = chart symbol only)
input long   InpMagic      = -1;    // Magic number filter (-1 = all, 0 = manual trades)

CTrade ExtTrade;
int    ExtModified=0;   // number of positions changed since the start
//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- check the input parameters
   if(InpSLPips<0.0 || InpTPPips<0.0 || (InpSLPips==0.0 && InpTPPips==0.0) || InpMagic<-1)
     {
      Print("Invalid input parameters");
      return(INIT_PARAMETERS_INCORRECT);
     }
   EventSetTimer(5);
   CheckPositions();
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   Comment("");
  }
//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
   CheckPositions();
  }
//+------------------------------------------------------------------+
//| Timer function                                                   |
//+------------------------------------------------------------------+
void OnTimer()
  {
   CheckPositions();
  }
//+------------------------------------------------------------------+
//| Size of one pip in price units for the symbol                    |
//+------------------------------------------------------------------+
double PipSize(const string symbol)
  {
   int    digits=(int)SymbolInfoInteger(symbol,SYMBOL_DIGITS);
   double point=SymbolInfoDouble(symbol,SYMBOL_POINT);
   return((digits==3 || digits==5) ? point*10.0 : point);
  }
//+------------------------------------------------------------------+
//| Add the missing stop levels to the positions in scope            |
//+------------------------------------------------------------------+
void CheckPositions()
  {
   int in_scope=0,unprotected=0;
   for(int i=PositionsTotal()-1; i>=0; i--)
     {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0)
         continue;
      string symbol=PositionGetString(POSITION_SYMBOL);
      if(!InpAllSymbols && symbol!=_Symbol)
         continue;
      if(InpMagic>=0 && PositionGetInteger(POSITION_MAGIC)!=InpMagic)
         continue;
      in_scope++;
      double sl=PositionGetDouble(POSITION_SL);
      double tp=PositionGetDouble(POSITION_TP);
      bool need_sl=(sl==0.0 && InpSLPips>0.0);
      bool need_tp=(tp==0.0 && InpTPPips>0.0);
      if(!need_sl && !need_tp)
         continue;
      unprotected++;
      if(SetStops(ticket,symbol,need_sl,need_tp,sl,tp))
         ExtModified++;
     }
   Comment(StringFormat("Missing stop loss setter: SL %.1f pips, TP %.1f pips\n"
                        "Positions in scope: %d, without stops now: %d\n"
                        "Positions changed since start: %d",
                        InpSLPips,InpTPPips,in_scope,unprotected,ExtModified));
  }
//+------------------------------------------------------------------+
//| Calculate and send the new stop levels for one position          |
//+------------------------------------------------------------------+
bool SetStops(const ulong ticket,const string symbol,const bool need_sl,const bool need_tp,
              double sl,double tp)
  {
   double pip=PipSize(symbol);
   int    digits=(int)SymbolInfoInteger(symbol,SYMBOL_DIGITS);
   double point=SymbolInfoDouble(symbol,SYMBOL_POINT);
   double open=PositionGetDouble(POSITION_PRICE_OPEN);
   bool   is_buy=(PositionGetInteger(POSITION_TYPE)==POSITION_TYPE_BUY);
//--- the stop distance from the current price must respect the broker limit
   double price=is_buy ? SymbolInfoDouble(symbol,SYMBOL_BID) : SymbolInfoDouble(symbol,SYMBOL_ASK);
   double min_dist=(double)(SymbolInfoInteger(symbol,SYMBOL_TRADE_STOPS_LEVEL)+1)*point;
   if(need_sl)
     {
      sl=NormalizeDouble(is_buy ? open-InpSLPips*pip : open+InpSLPips*pip,digits);
      //--- skip the stop loss if the price has already passed it
      if((is_buy && sl>price-min_dist) || (!is_buy && sl<price+min_dist))
         sl=0.0;
     }
   if(need_tp)
     {
      tp=NormalizeDouble(is_buy ? open+InpTPPips*pip : open-InpTPPips*pip,digits);
      if((is_buy && tp<price+min_dist) || (!is_buy && tp>price-min_dist))
         tp=0.0;
     }
   if(sl==PositionGetDouble(POSITION_SL) && tp==PositionGetDouble(POSITION_TP))
      return(false);
   if(!ExtTrade.PositionModify(ticket,sl,tp))
     {
      Print("Modify failed for #",ticket,": ",ExtTrade.ResultRetcodeDescription());
      return(false);
     }
   Print("Stops added to #",ticket," ",symbol,": SL ",DoubleToString(sl,digits),
         " TP ",DoubleToString(tp,digits));
   return(true);
  }
//+------------------------------------------------------------------+

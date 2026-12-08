//+------------------------------------------------------------------+
//| Bitcoin Falling Knife Grid EA                     XPro by Xander |
//| Version 1.0  |  2026-12-08  |  MetaTrader 5                      |
//| Developer: Cristhian Gaibor (Xander)                             |
//| Profile:   https://www.mql5.com/en/users/09151993a               |
//+------------------------------------------------------------------+
// XPro by Xander. Tested code, compiles clean and runs on demo and
// live accounts as it is. Built from more than 10 years of trading
// and coding experience, so you can use it today or take it as the
// base for your own EA or indicator. You will find more tools like
// this one on my profile. If something is not clear, ask in the
// comments and I will answer. Results depend on your settings, your
// broker and your risk management, so test your configuration first.
// Provided as is, use at your own risk.
// Updates and new tools first on my MQL5 channel:
// https://www.mql5.com/en/channels/xander
//+------------------------------------------------------------------+
// CHANGELOG
// v1.0 - 2026-12-08 - Initial release
//                     First buy after a drop of N x ATR from the recent
//                     high, more buys every N x ATR lower, same lot on
//                     every rung, basket closed at average + N x ATR
//                     or at a loss limit in percent of the balance
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Cristhian Gaibor (Xander)"
#property link        "https://www.mql5.com/en/users/09151993a"
#property version     "1.00"
#property description "XPro by Xander. Tested code, compiles clean, ready for demo and live accounts."
#property description "Buy-only grid for Bitcoin crashes: rungs spaced by ATR, same lot on every rung, basket target and loss limit."
#property description "More tools on my profile. Updates first on my MQL5 channel: mql5.com/en/channels/xander"

#include <Trade/Trade.mqh>

//+------------------------------------------------------------------+
//| INPUTS                                                           |
//+------------------------------------------------------------------+
input string sep0               = "★ Bitcoin Falling Knife Grid EA";   // ══ XPro by Xander ══
input string sep1               = "══════ STRATEGY ══════";            // ─────────────────────
input int    InpATRPeriod       = 14;        // ATR period (chart timeframe)
input int    InpLookback        = 24;        // Bars used to find the recent high
input double InpDipATR          = 3.0;       // First buy when price falls this many ATR below that high
input double InpStepATR         = 1.5;       // Next rung this many ATR below the last buy
input int    InpMaxRungs        = 5;         // Maximum rungs (buys) in one basket

input string sep2               = "══════ LOTS ══════";                // ─────────────────────
input double InpLot             = 0.01;      // Lot of every rung (same lot, no multiplier)

input string sep3               = "══════ CLOSE ══════";               // ─────────────────────
input double InpTargetATR       = 1.0;       // Close the basket at average price + this many ATR

input string sep4               = "══════ RISK PROTECTION ══════";     // ─────────────────────
input double InpMaxLossPct      = 10.0;      // Close the basket at this loss in % of balance (0 = off)
input int    InpMaxSpread       = 0;         // Skip new buys above this spread in points (0 = off)

input string sep5               = "══════ EXPERT SETTINGS ══════";     // ─────────────────────
input long   InpMagic           = 261208;    // Magic number
input string InpComment         = "BTC Falling Knife";  // Order comment

//+------------------------------------------------------------------+
//| GLOBALS                                                          |
//+------------------------------------------------------------------+
#define XP_NAME "Bitcoin Falling Knife Grid EA"

CTrade   XP_trade;
int      XP_atrHandle   = INVALID_HANDLE;
double   XP_lot         = 0.0;       // InpLot fitted to the symbol
double   XP_lastEntry   = 0.0;       // price of the last rung
datetime XP_lastRungBar = 0;         // one new rung per bar at most
datetime XP_lastWarn    = 0;         // one margin warning per bar

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpATRPeriod<1 || InpLookback<2 || InpDipATR<=0.0 || InpStepATR<=0.0 ||
      InpMaxRungs<1 || InpLot<=0.0 || InpTargetATR<=0.0 || InpMaxLossPct<0.0 || InpMaxSpread<0)
     {
      Print("[",XP_NAME,"] Check the inputs: periods 1 or more, ATR distances and lot above 0, loss limit 0 or more.");
      return(INIT_PARAMETERS_INCORRECT);
     }

   XP_atrHandle=iATR(_Symbol,_Period,InpATRPeriod);
   if(XP_atrHandle==INVALID_HANDLE)
     {
      Print("[",XP_NAME,"] Could not create the ATR handle, error ",GetLastError());
      return(INIT_FAILED);
     }

   XP_lot=XP_FitLot(InpLot);
   if(XP_lot<=0.0)
     {
      Print("[",XP_NAME,"] The lot does not fit the volume settings of ",_Symbol);
      return(INIT_FAILED);
     }
   if(MathAbs(XP_lot-InpLot)>0.0000001)
      Print("[",XP_NAME,"] Lot adjusted to the symbol: ",DoubleToString(XP_lot,2));

   XP_trade.SetExpertMagicNumber((ulong)InpMagic);
   XP_trade.SetDeviationInPoints(50);
   XP_trade.SetTypeFillingBySymbol(_Symbol);

   XP_RecoverLastEntry();
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   if(XP_atrHandle!=INVALID_HANDLE)
      IndicatorRelease(XP_atrHandle);
   Comment("");
  }

//+------------------------------------------------------------------+
void OnTick()
  {
   double atr=XP_ATR();
   if(atr<=0.0)
      return;

   double ask=SymbolInfoDouble(_Symbol,SYMBOL_ASK);
   double bid=SymbolInfoDouble(_Symbol,SYMBOL_BID);
   if(ask<=0.0 || bid<=0.0)
      return;

   int    rungs=0;
   double volume=0.0,average=0.0,profit=0.0;
   XP_Basket(rungs,volume,average,profit);
   datetime bar=iTime(_Symbol,_Period,0);

//--- exits first
   if(rungs>0)
     {
      double target=average+atr*InpTargetATR;
      if(bid>=target)
        {
         XP_CloseAll("target reached");
         XP_lastRungBar=bar;
         return;
        }
      double balance=AccountInfoDouble(ACCOUNT_BALANCE);
      if(InpMaxLossPct>0.0 && profit<=-balance*InpMaxLossPct/100.0)
        {
         XP_CloseAll("loss limit reached");
         XP_lastRungBar=bar;
         return;
        }
     }
   else
      XP_lastEntry=0.0;

//--- entries: one new rung per bar
   if(bar!=XP_lastRungBar && XP_SpreadOk() && XP_CanBuy())
     {
      if(rungs==0)
        {
         if(Bars(_Symbol,_Period)>InpLookback+1)
           {
            int idx=iHighest(_Symbol,_Period,MODE_HIGH,InpLookback,1);
            if(idx>=0)
              {
               double top=iHigh(_Symbol,_Period,idx);
               if(top-ask>=atr*InpDipATR && XP_Buy(volume,1))
                  XP_lastRungBar=bar;
              }
           }
        }
      else
         if(rungs<InpMaxRungs && XP_lastEntry>0.0 && ask<=XP_lastEntry-atr*InpStepATR)
           {
            if(XP_Buy(volume,rungs+1))
               XP_lastRungBar=bar;
           }
     }

   XP_Status(rungs,average,atr,profit);
  }

//+------------------------------------------------------------------+
//| ATR of the last closed bar                                       |
//+------------------------------------------------------------------+
double XP_ATR()
  {
   double buf[];
   if(CopyBuffer(XP_atrHandle,0,1,1,buf)!=1)
      return(0.0);
   return(buf[0]);
  }

//+------------------------------------------------------------------+
//| Rungs, volume, average price and floating profit of the basket   |
//+------------------------------------------------------------------+
void XP_Basket(int &rungs,double &volume,double &average,double &profit)
  {
   int    count=0;
   double sumPV=0.0;
   rungs=0;
   volume=0.0;
   average=0.0;
   profit=0.0;
   for(int i=PositionsTotal()-1;i>=0;i--)
     {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0)
         continue;
      if(PositionGetString(POSITION_SYMBOL)!=_Symbol || PositionGetInteger(POSITION_MAGIC)!=InpMagic)
         continue;
      if(PositionGetInteger(POSITION_TYPE)!=POSITION_TYPE_BUY)
         continue;
      double v=PositionGetDouble(POSITION_VOLUME);
      volume+=v;
      sumPV +=v*PositionGetDouble(POSITION_PRICE_OPEN);
      profit+=PositionGetDouble(POSITION_PROFIT)+PositionGetDouble(POSITION_SWAP);
      count++;
     }
   if(volume<=0.0)
      return;
   average=sumPV/volume;
//--- hedging keeps one position per rung, netting merges them
   if(AccountInfoInteger(ACCOUNT_MARGIN_MODE)==ACCOUNT_MARGIN_MODE_RETAIL_HEDGING)
      rungs=count;
   else
      rungs=(int)MathMax(1.0,MathRound(volume/XP_lot));
  }

//+------------------------------------------------------------------+
//| One market buy with volume and margin checks                     |
//+------------------------------------------------------------------+
bool XP_Buy(const double basketVolume,const int rung)
  {
   double ask=SymbolInfoDouble(_Symbol,SYMBOL_ASK);
   double limit=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_LIMIT);
   if(limit>0.0 && basketVolume+XP_lot>limit)
      return(false);

   double margin=0.0;
   if(!OrderCalcMargin(ORDER_TYPE_BUY,_Symbol,XP_lot,ask,margin))
      return(false);
   if(margin>=AccountInfoDouble(ACCOUNT_MARGIN_FREE))
     {
      datetime bar=iTime(_Symbol,_Period,0);
      if(XP_lastWarn!=bar)
        {
         XP_lastWarn=bar;
         Print("[",XP_NAME,"] Not enough free margin for rung ",rung,", buy skipped.");
        }
      return(false);
     }

   if(!XP_trade.Buy(XP_lot,_Symbol,0.0,0.0,0.0,InpComment+" "+IntegerToString(rung)))
     {
      Print("[",XP_NAME,"] Buy failed, retcode ",XP_trade.ResultRetcode()," ",XP_trade.ResultRetcodeDescription());
      return(false);
     }
   uint code=XP_trade.ResultRetcode();
   if(code!=TRADE_RETCODE_DONE && code!=TRADE_RETCODE_PLACED)
     {
      Print("[",XP_NAME,"] Buy not done, retcode ",code," ",XP_trade.ResultRetcodeDescription());
      return(false);
     }
   double price=XP_trade.ResultPrice();
   XP_lastEntry=(price>0.0) ? price : ask;
   Print("[",XP_NAME,"] Rung ",rung," bought at ",DoubleToString(XP_lastEntry,_Digits));
   return(true);
  }

//+------------------------------------------------------------------+
//| Close every position of this EA on this symbol                   |
//+------------------------------------------------------------------+
void XP_CloseAll(const string why)
  {
   for(int i=PositionsTotal()-1;i>=0;i--)
     {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0)
         continue;
      if(PositionGetString(POSITION_SYMBOL)!=_Symbol || PositionGetInteger(POSITION_MAGIC)!=InpMagic)
         continue;
      if(!XP_trade.PositionClose(ticket))
         Print("[",XP_NAME,"] Close failed, ticket ",ticket,", retcode ",XP_trade.ResultRetcode());
     }
   XP_lastEntry=0.0;
   Print("[",XP_NAME,"] Basket closed: ",why);
  }

//+------------------------------------------------------------------+
//| Lowest open price of the basket after a restart                  |
//+------------------------------------------------------------------+
void XP_RecoverLastEntry()
  {
   XP_lastEntry=0.0;
   for(int i=PositionsTotal()-1;i>=0;i--)
     {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0)
         continue;
      if(PositionGetString(POSITION_SYMBOL)!=_Symbol || PositionGetInteger(POSITION_MAGIC)!=InpMagic)
         continue;
      double p=PositionGetDouble(POSITION_PRICE_OPEN);
      if(XP_lastEntry==0.0 || p<XP_lastEntry)
         XP_lastEntry=p;
     }
  }

//+------------------------------------------------------------------+
//| Lot rounded down to the volume step, inside min and max          |
//+------------------------------------------------------------------+
double XP_FitLot(const double lot)
  {
   double minLot=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN);
   double maxLot=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MAX);
   double step  =SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   if(minLot<=0.0 || maxLot<=0.0 || step<=0.0)
      return(0.0);
   double v=MathFloor(lot/step+0.0000001)*step;
   if(v<minLot)
      v=minLot;
   if(v>maxLot)
      v=maxLot;
   return(NormalizeDouble(v,8));
  }

//+------------------------------------------------------------------+
bool XP_SpreadOk()
  {
   if(InpMaxSpread<=0)
      return(true);
   return(SymbolInfoInteger(_Symbol,SYMBOL_SPREAD)<=InpMaxSpread);
  }

//+------------------------------------------------------------------+
//| Trading allowed and buys allowed on the symbol                   |
//+------------------------------------------------------------------+
bool XP_CanBuy()
  {
   if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED) || !MQLInfoInteger(MQL_TRADE_ALLOWED))
      return(false);
   long mode=SymbolInfoInteger(_Symbol,SYMBOL_TRADE_MODE);
   return(mode==SYMBOL_TRADE_MODE_FULL || mode==SYMBOL_TRADE_MODE_LONGONLY);
  }

//+------------------------------------------------------------------+
//| One plain line in the chart corner                               |
//+------------------------------------------------------------------+
void XP_Status(const int rungs,const double average,const double atr,const double profit)
  {
   if(MQLInfoInteger(MQL_TESTER) && !MQLInfoInteger(MQL_VISUAL_MODE))
      return;
   string s=XP_NAME+"  |  rungs "+IntegerToString(rungs)+"/"+IntegerToString(InpMaxRungs)+
            "  |  lot "+DoubleToString(XP_lot,2)+"  |  ATR "+DoubleToString(atr,_Digits);
   if(rungs>0)
      s+="  |  average "+DoubleToString(average,_Digits)+
         "  |  target "+DoubleToString(average+atr*InpTargetATR,_Digits)+
         "  |  next rung "+DoubleToString(XP_lastEntry-atr*InpStepATR,_Digits)+
         "  |  profit "+DoubleToString(profit,2);
   Comment(s);
  }
//+------------------------------------------------------------------+

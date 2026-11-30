//+------------------------------------------------------------------+
//| Xander Grid RSI Gold                             XPro by Xander  |
//| Version 1.0  |  2026-10-25  |  MetaTrader 5                      |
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
// v1.0 - 2026-10-25 - Initial release
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Cristhian Gaibor (Xander)"
#property link        "https://www.mql5.com/en/users/09151993a"
#property version     "1.00"
#property description "XPro by Xander. Tested code, compiles clean, ready for demo and live accounts."
#property description "Use it as it is or as the base for your own EA or indicator. 10+ years of experience behind it."
#property description "More tools on my profile. Updates first on my MQL5 channel: mql5.com/en/channels/xander"

#include <Trade\Trade.mqh>

//--- enums
enum ENUM_XP_LOT_MODE
  {
   XP_LOT_FIXED   = 0,  // Fixed lot
   XP_LOT_BALANCE = 1,  // Percent of balance
   XP_LOT_EQUITY  = 2   // Percent of equity
  };

enum ENUM_XP_TARGET
  {
   XP_TARGET_MONEY  = 0, // Money
   XP_TARGET_POINTS = 1  // Points from the average price
  };

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input string sep0              = "★ Xander Grid RSI Gold";           // ══ XPro by Xander ══
input string sep1              = "══════ STRATEGY ══════";           // ─────────────────────
input int    InpRSIPeriod      = 14;     // RSI period
input ENUM_APPLIED_PRICE InpRSIPrice = PRICE_CLOSE; // RSI applied price
input double InpRSIOversold    = 30.0;   // Oversold level (buy when RSI comes back above it)
input double InpRSIOverbought  = 70.0;   // Overbought level (sell when RSI comes back below it)
input bool   InpReverse        = false;  // Reverse signals (buy at overbought, sell at oversold)
input bool   InpOnlyOneBasket  = true;   // Only one direction open at a time

input string sep2              = "══════ LOT SETTINGS ══════";       // ─────────────────────
input ENUM_XP_LOT_MODE InpLotMode = XP_LOT_FIXED; // Lot mode
input double InpFixedLot        = 0.01;  // Fixed lot (when lot mode is fixed)
input double InpLotPercent      = 0.5;   // Percent used to size the first lot (balance or equity)
input double InpLotMultiplier   = 1.5;   // Lot multiplier per grid level (1.0 = same lot)
input int    InpMaxLevels       = 8;     // Maximum grid levels per direction
input int    InpGridStep        = 400;   // Distance between levels (points)

input string sep3              = "══════ CLOSE / EXIT ══════";       // ─────────────────────
input ENUM_XP_TARGET InpTargetMode = XP_TARGET_MONEY; // Basket take profit mode
input double InpTakeProfit      = 5.0;   // Basket take profit (money, or points from average)
input bool   InpCloseOnOpposite = false; // Close the basket on the opposite signal

input string sep4              = "══════ RISK PROTECTION ══════";    // ─────────────────────
input bool   InpUseBasketSL     = false; // Use a basket stop loss
input double InpBasketSL        = 50.0;  // Basket stop loss (money, always positive)
input int    InpMaxPositions    = 16;    // Maximum positions of this EA at the same time

input string sep5              = "══════ FILTERS ══════";            // ─────────────────────
input bool   InpUseTimeFilter   = false; // Use the time filter
input int    InpStartHour       = 8;     // Start hour (server time, 0 to 23)
input int    InpEndHour         = 20;    // End hour (server time, 0 to 23)

input string sep6              = "══════ EXPERT SETTINGS ══════";    // ─────────────────────
input long   InpMagic           = 2610251; // Magic number
input string InpComment         = "XanderGridRSI"; // Order comment
input int    InpSlippage        = 30;    // Max slippage (points)
input bool   InpShowInfo        = true;  // Show status on chart

//+------------------------------------------------------------------+
//| Globals                                                          |
//+------------------------------------------------------------------+
#define XP_NAME "Xander Grid RSI Gold"

CTrade   XP_trade;
int      XP_rsiHandle = INVALID_HANDLE;
datetime XP_lastBar   = 0;

//+------------------------------------------------------------------+
//| Init                                                             |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpRSIPeriod<2 || InpGridStep<=0 || InpMaxLevels<1)
     {
      Print("[", XP_NAME, "] RSI period, grid step and maximum levels must be above zero.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(InpRSIOversold>=InpRSIOverbought)
     {
      Print("[", XP_NAME, "] The oversold level must be below the overbought level.");
      return(INIT_PARAMETERS_INCORRECT);
     }

   XP_rsiHandle=iRSI(_Symbol,_Period,InpRSIPeriod,InpRSIPrice);
   if(XP_rsiHandle==INVALID_HANDLE)
     {
      Print("[", XP_NAME, "] RSI handle could not be created.");
      return(INIT_FAILED);
     }

   XP_trade.SetExpertMagicNumber((ulong)InpMagic);
   XP_trade.SetDeviationInPoints(InpSlippage);
   XP_trade.SetAsyncMode(false);

   Print("[", XP_NAME, "] Started on ", _Symbol, " ", EnumToString(_Period),
         ". Step ", InpGridStep, " points, up to ", InpMaxLevels, " levels, multiplier ",
         DoubleToString(InpLotMultiplier,2), ", magic ", InpMagic);
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Deinit                                                           |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   if(XP_rsiHandle!=INVALID_HANDLE) IndicatorRelease(XP_rsiHandle);
   Comment("");
  }

//+------------------------------------------------------------------+
//| Main cycle                                                       |
//+------------------------------------------------------------------+
void OnTick()
  {
   XP_ManageBasket(POSITION_TYPE_BUY);
   XP_ManageBasket(POSITION_TYPE_SELL);

   if(XP_IsNewBar())
     {
      int signal=XP_Signal();
      if(signal!=0) XP_HandleSignal(signal);
     }

   XP_AddLevels();
   if(InpShowInfo) XP_ShowInfo();
  }

//+------------------------------------------------------------------+
//| New bar detector                                                 |
//+------------------------------------------------------------------+
bool XP_IsNewBar()
  {
   datetime t=iTime(_Symbol,_Period,0);
   if(t==0 || t==XP_lastBar) return(false);
   XP_lastBar=t;
   return(true);
  }

//+------------------------------------------------------------------+
//| Signal on the bar that just closed: 1 buy, -1 sell, 0 nothing    |
//| RSI leaves the zone, so bar 2 is inside and bar 1 is outside     |
//+------------------------------------------------------------------+
int XP_Signal()
  {
   double rsi[];
   ArraySetAsSeries(rsi,true);
   if(CopyBuffer(XP_rsiHandle,0,1,2,rsi)!=2) return(0);

   int signal=0;
   if(rsi[1]<=InpRSIOversold   && rsi[0]>InpRSIOversold)   signal=1;
   if(rsi[1]>=InpRSIOverbought && rsi[0]<InpRSIOverbought) signal=-1;
   if(signal!=0 && InpReverse) signal=-signal;
   return(signal);
  }

//+------------------------------------------------------------------+
//| A signal opens the first level of its direction                  |
//+------------------------------------------------------------------+
void XP_HandleSignal(const int signal)
  {
   ENUM_POSITION_TYPE want=(signal>0 ? POSITION_TYPE_BUY : POSITION_TYPE_SELL);
   ENUM_POSITION_TYPE other=(signal>0 ? POSITION_TYPE_SELL : POSITION_TYPE_BUY);

   if(InpCloseOnOpposite && XP_CountPositions(other)>0)
      XP_CloseBasket(other,"opposite signal");

   if(XP_CountPositions(want)>0) return;                 // the basket is already running
   if(InpOnlyOneBasket && XP_CountPositions(other)>0) return;
   if(!XP_TimeAllowed()) return;
   if(XP_CountPositions(POSITION_TYPE_BUY)+XP_CountPositions(POSITION_TYPE_SELL)>=InpMaxPositions) return;

   XP_OpenLevel(want,0);
  }

//+------------------------------------------------------------------+
//| While the basket is open, price moving against it adds levels    |
//+------------------------------------------------------------------+
void XP_AddLevels()
  {
   if(!XP_TimeAllowed()) return;
   for(int d=0;d<2;d++)
     {
      ENUM_POSITION_TYPE type=(d==0 ? POSITION_TYPE_BUY : POSITION_TYPE_SELL);
      int count=XP_CountPositions(type);
      if(count==0 || count>=InpMaxLevels) continue;
      if(XP_CountPositions(POSITION_TYPE_BUY)+XP_CountPositions(POSITION_TYPE_SELL)>=InpMaxPositions) continue;

      double last=XP_LastPrice(type);
      if(last<=0.0) continue;
      double point=SymbolInfoDouble(_Symbol,SYMBOL_POINT);
      double step=InpGridStep*point;
      double price=(type==POSITION_TYPE_BUY) ? SymbolInfoDouble(_Symbol,SYMBOL_ASK)
                                             : SymbolInfoDouble(_Symbol,SYMBOL_BID);

      bool due=(type==POSITION_TYPE_BUY) ? (last-price>=step) : (price-last>=step);
      if(due) XP_OpenLevel(type,count);
     }
  }

//+------------------------------------------------------------------+
//| Open one level. Level 0 is the first position of the basket.     |
//+------------------------------------------------------------------+
void XP_OpenLevel(const ENUM_POSITION_TYPE type,const int level)
  {
   double lot=XP_LotForLevel(level);
   if(lot<=0.0) return;
   if(!XP_MarginOk(type,lot)) return;

   bool ok;
   if(type==POSITION_TYPE_BUY) ok=XP_trade.Buy(lot,_Symbol,0.0,0.0,0.0,InpComment);
   else                        ok=XP_trade.Sell(lot,_Symbol,0.0,0.0,0.0,InpComment);

   if(ok)
      Print("[", XP_NAME, "] ", (type==POSITION_TYPE_BUY ? "buy" : "sell"), " level ", level+1,
            " of ", InpMaxLevels, ", ", DoubleToString(lot,2), " lots");
   else
      Print("[", XP_NAME, "] open failed. Retcode ", XP_trade.ResultRetcode(), " ",
            XP_trade.ResultRetcodeDescription());
  }

//+------------------------------------------------------------------+
//| Free margin check before sending, one message per bar at most    |
//+------------------------------------------------------------------+
bool XP_MarginOk(const ENUM_POSITION_TYPE type,const double lot)
  {
   static datetime warned=0;
   ENUM_ORDER_TYPE ot=(type==POSITION_TYPE_BUY) ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
   double price=(type==POSITION_TYPE_BUY) ? SymbolInfoDouble(_Symbol,SYMBOL_ASK)
                                          : SymbolInfoDouble(_Symbol,SYMBOL_BID);
   double margin=0.0;
   if(OrderCalcMargin(ot,_Symbol,lot,price,margin) && margin<AccountInfoDouble(ACCOUNT_MARGIN_FREE))
      return(true);
   datetime bar=iTime(_Symbol,_Period,0);
   if(bar!=warned)
     {
      warned=bar;
      Print("[", XP_NAME, "] not enough free margin for ", DoubleToString(lot,2), " lots, level skipped.");
     }
   return(false);
  }

//+------------------------------------------------------------------+
//| Lot of a level, normalized against min, max and step             |
//+------------------------------------------------------------------+
double XP_LotForLevel(const int level)
  {
   double base=InpFixedLot;
   if(InpLotMode!=XP_LOT_FIXED)
     {
      double money=(InpLotMode==XP_LOT_BALANCE) ? AccountInfoDouble(ACCOUNT_BALANCE)
                                                : AccountInfoDouble(ACCOUNT_EQUITY);
      double margin=0.0;
      double price=SymbolInfoDouble(_Symbol,SYMBOL_ASK);
      if(!OrderCalcMargin(ORDER_TYPE_BUY,_Symbol,1.0,price,margin) || margin<=0.0)
         base=InpFixedLot;
      else
         base=money*InpLotPercent/100.0/margin;
     }

   double lot=base;
   for(int i=0;i<level;i++) lot*=InpLotMultiplier;

   double minLot=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN);
   double maxLot=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MAX);
   double stepLot=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   if(stepLot<=0.0) stepLot=minLot;
   if(stepLot<=0.0) return(0.0);

   lot=MathFloor(lot/stepLot+0.0000001)*stepLot;
   if(lot<minLot) lot=minLot;
   if(lot>maxLot) lot=maxLot;
   return(NormalizeDouble(lot,8));
  }

//+------------------------------------------------------------------+
//| Basket management: take profit and optional stop loss            |
//+------------------------------------------------------------------+
void XP_ManageBasket(const ENUM_POSITION_TYPE type)
  {
   int count=XP_CountPositions(type);
   if(count==0) return;

   double money=XP_BasketProfit(type);

   if(InpTargetMode==XP_TARGET_MONEY)
     {
      if(money>=InpTakeProfit) { XP_CloseBasket(type,"take profit in money"); return; }
     }
   else
     {
      double avg=XP_AveragePrice(type);
      double point=SymbolInfoDouble(_Symbol,SYMBOL_POINT);
      if(avg>0.0 && point>0.0)
        {
         double now=(type==POSITION_TYPE_BUY) ? SymbolInfoDouble(_Symbol,SYMBOL_BID)
                                              : SymbolInfoDouble(_Symbol,SYMBOL_ASK);
         double points=(type==POSITION_TYPE_BUY) ? (now-avg)/point : (avg-now)/point;
         if(points>=InpTakeProfit) { XP_CloseBasket(type,"take profit in points"); return; }
        }
     }

   if(InpUseBasketSL && money<=-MathAbs(InpBasketSL))
      XP_CloseBasket(type,"basket stop loss");
  }

//+------------------------------------------------------------------+
//| Close every position of one direction                            |
//+------------------------------------------------------------------+
void XP_CloseBasket(const ENUM_POSITION_TYPE type,const string reason)
  {
   double money=XP_BasketProfit(type);
   int closed=0;
   for(int i=PositionsTotal()-1;i>=0;i--)
     {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0 || !PositionSelectByTicket(ticket)) continue;
      if(!XP_Mine()) continue;
      if((ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE)!=type) continue;
      if(XP_trade.PositionClose(ticket,InpSlippage)) closed++;
      else Print("[", XP_NAME, "] close failed #", ticket, ". Retcode ", XP_trade.ResultRetcode(),
                 " ", XP_trade.ResultRetcodeDescription());
     }
   if(closed>0)
      Print("[", XP_NAME, "] ", (type==POSITION_TYPE_BUY ? "buy" : "sell"), " basket closed by ",
            reason, ": ", closed, " positions, ", DoubleToString(money,2), " ",
            AccountInfoString(ACCOUNT_CURRENCY));
  }

//+------------------------------------------------------------------+
//| Helpers over the EA own positions                                |
//+------------------------------------------------------------------+
bool XP_Mine()
  {
   return(PositionGetString(POSITION_SYMBOL)==_Symbol &&
          PositionGetInteger(POSITION_MAGIC)==InpMagic);
  }

int XP_CountPositions(const ENUM_POSITION_TYPE type)
  {
   int count=0;
   for(int i=PositionsTotal()-1;i>=0;i--)
     {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0 || !PositionSelectByTicket(ticket)) continue;
      if(!XP_Mine()) continue;
      if((ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE)==type) count++;
     }
   return(count);
  }

double XP_BasketProfit(const ENUM_POSITION_TYPE type)
  {
   double money=0.0;
   for(int i=PositionsTotal()-1;i>=0;i--)
     {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0 || !PositionSelectByTicket(ticket)) continue;
      if(!XP_Mine()) continue;
      if((ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE)!=type) continue;
      money+=PositionGetDouble(POSITION_PROFIT)+PositionGetDouble(POSITION_SWAP);
     }
   return(money);
  }

double XP_AveragePrice(const ENUM_POSITION_TYPE type)
  {
   double sum=0.0,vol=0.0;
   for(int i=PositionsTotal()-1;i>=0;i--)
     {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0 || !PositionSelectByTicket(ticket)) continue;
      if(!XP_Mine()) continue;
      if((ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE)!=type) continue;
      double v=PositionGetDouble(POSITION_VOLUME);
      sum+=PositionGetDouble(POSITION_PRICE_OPEN)*v;
      vol+=v;
     }
   return(vol>0.0 ? sum/vol : 0.0);
  }

//--- price of the last level opened, the worst one of the basket
double XP_LastPrice(const ENUM_POSITION_TYPE type)
  {
   double worst=0.0;
   for(int i=PositionsTotal()-1;i>=0;i--)
     {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0 || !PositionSelectByTicket(ticket)) continue;
      if(!XP_Mine()) continue;
      if((ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE)!=type) continue;
      double open=PositionGetDouble(POSITION_PRICE_OPEN);
      if(worst==0.0) worst=open;
      else if(type==POSITION_TYPE_BUY  && open<worst) worst=open;
      else if(type==POSITION_TYPE_SELL && open>worst) worst=open;
     }
   return(worst);
  }

//+------------------------------------------------------------------+
//| Time filter. End below start means the window crosses midnight.  |
//+------------------------------------------------------------------+
bool XP_TimeAllowed()
  {
   if(!InpUseTimeFilter) return(true);
   MqlDateTime t;
   TimeToStruct(TimeCurrent(),t);
   if(InpStartHour==InpEndHour) return(true);
   if(InpStartHour<InpEndHour)  return(t.hour>=InpStartHour && t.hour<InpEndHour);
   return(t.hour>=InpStartHour || t.hour<InpEndHour);
  }

//+------------------------------------------------------------------+
//| Plain text status on the chart                                   |
//+------------------------------------------------------------------+
void XP_ShowInfo()
  {
   int buys=XP_CountPositions(POSITION_TYPE_BUY);
   int sells=XP_CountPositions(POSITION_TYPE_SELL);
   string txt=XP_NAME+"  |  XPro by Xander\n";
   txt+=_Symbol+" "+EnumToString(_Period)+"   step "+IntegerToString(InpGridStep)+" pts   max "+
        IntegerToString(InpMaxLevels)+" levels   x"+DoubleToString(InpLotMultiplier,2)+"\n";
   txt+=StringFormat("Buy basket:  %d positions   %.2f %s\n",buys,XP_BasketProfit(POSITION_TYPE_BUY),
                     AccountInfoString(ACCOUNT_CURRENCY));
   txt+=StringFormat("Sell basket: %d positions   %.2f %s\n",sells,XP_BasketProfit(POSITION_TYPE_SELL),
                     AccountInfoString(ACCOUNT_CURRENCY));
   txt+="Trading window: "+(InpUseTimeFilter ? IntegerToString(InpStartHour)+"h to "+
        IntegerToString(InpEndHour)+"h "+(XP_TimeAllowed() ? "(open)" : "(closed)") : "always open");
   Comment(txt);
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Trailing Stop Breakeven Manager                  XPro by Xander  |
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
enum ENUM_XP_TRAIL_MODE
  {
   XP_TRAIL_POINTS = 0, // Fixed distance in points
   XP_TRAIL_ATR    = 1  // ATR multiple
  };

enum ENUM_XP_SCOPE
  {
   XP_SCOPE_CHART = 0, // Chart symbol only
   XP_SCOPE_ALL   = 1  // All symbols
  };

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input string sep0              = "★ Trailing Stop Breakeven Manager"; // ══ XPro by Xander ══
input string sep1              = "══════ STRATEGY ══════";           // ─────────────────────
input ENUM_XP_TRAIL_MODE InpTrailMode = XP_TRAIL_POINTS; // Trailing distance mode
input int    InpTrailStart     = 300;    // Trailing starts at this profit (points)
input int    InpTrailDistance  = 200;    // Trailing distance from price (points)
input int    InpTrailStep      = 50;     // Minimum stop improvement to modify (points)
input int    InpATRPeriod      = 14;     // ATR period (when the mode is ATR)
input double InpATRMultiplier  = 2.0;    // ATR multiple for the distance (when the mode is ATR)

input string sep2              = "══════ CLOSE / EXIT ══════";       // ─────────────────────
input bool   InpUseBreakeven   = true;   // Move the stop to breakeven first
input int    InpBreakevenStart = 150;    // Breakeven starts at this profit (points)
input int    InpBreakevenOffset= 20;     // Breakeven offset above or below the entry (points)
input bool   InpTrailAfterBE   = true;   // Start trailing only after breakeven is done

input string sep3              = "══════ RISK PROTECTION ══════";    // ─────────────────────
input int    InpAutoStopLoss   = 0;      // Add a stop loss when the position has none (points, 0 = off)

input string sep4              = "══════ FILTERS ══════";            // ─────────────────────
input ENUM_XP_SCOPE InpScope   = XP_SCOPE_ALL; // Positions to manage
input long   InpMagicFilter    = 0;      // Magic number (0 = all, manual trades included)
input bool   InpManageBuy      = true;   // Manage buy positions
input bool   InpManageSell     = true;   // Manage sell positions

input string sep5              = "══════ EXPERT SETTINGS ══════";    // ─────────────────────
input bool   InpShowInfo       = true;   // Show status on chart
input bool   InpLogActions     = true;   // Print every change to the Experts log

//+------------------------------------------------------------------+
//| Globals                                                          |
//+------------------------------------------------------------------+
#define XP_NAME "Trailing Stop Breakeven Manager"

CTrade XP_trade;
string XP_atrSymbol[];
int    XP_atrHandle[];

//+------------------------------------------------------------------+
//| Init                                                             |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpTrailDistance<=0 && InpTrailMode==XP_TRAIL_POINTS && !InpUseBreakeven)
     {
      Print("[", XP_NAME, "] Nothing to do: trailing distance is zero and breakeven is off.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   XP_trade.SetAsyncMode(false);
   ArrayResize(XP_atrSymbol,0);
   ArrayResize(XP_atrHandle,0);
   EventSetTimer(1);
   Print("[", XP_NAME, "] Started. Mode: ", (InpTrailMode==XP_TRAIL_POINTS ? "points" : "ATR"),
         ", scope: ", (InpScope==XP_SCOPE_CHART ? _Symbol : "all symbols"), ", magic: ", InpMagicFilter);
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Deinit                                                           |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   for(int i=0;i<ArraySize(XP_atrHandle);i++)
      if(XP_atrHandle[i]!=INVALID_HANDLE) IndicatorRelease(XP_atrHandle[i]);
   Comment("");
  }

void OnTick()  { XP_Manage(); }
void OnTimer() { XP_Manage(); }

//+------------------------------------------------------------------+
//| One pass over every position that passes the filters             |
//+------------------------------------------------------------------+
void XP_Manage()
  {
   int managed=0;
   for(int i=PositionsTotal()-1;i>=0;i--)
     {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0 || !PositionSelectByTicket(ticket)) continue;
      if(!XP_Passes()) continue;
      managed++;

      XP_AutoStopLoss(ticket);
      bool beDone=XP_Breakeven(ticket);
      if(!InpTrailAfterBE || !InpUseBreakeven || beDone) XP_Trail(ticket);
     }
   if(InpShowInfo) XP_ShowInfo(managed);
  }

//+------------------------------------------------------------------+
//| Filters on the SELECTED position                                 |
//+------------------------------------------------------------------+
bool XP_Passes()
  {
   if(InpScope==XP_SCOPE_CHART && PositionGetString(POSITION_SYMBOL)!=_Symbol) return(false);
   if(InpMagicFilter!=0 && PositionGetInteger(POSITION_MAGIC)!=InpMagicFilter) return(false);
   ENUM_POSITION_TYPE type=(ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
   if(type==POSITION_TYPE_BUY  && !InpManageBuy)  return(false);
   if(type==POSITION_TYPE_SELL && !InpManageSell) return(false);
   return(true);
  }

//+------------------------------------------------------------------+
//| Profit of the selected position in points                        |
//+------------------------------------------------------------------+
double XP_ProfitPoints()
  {
   string symbol=PositionGetString(POSITION_SYMBOL);
   double point=SymbolInfoDouble(symbol,SYMBOL_POINT);
   if(point<=0.0) return(0.0);
   double open=PositionGetDouble(POSITION_PRICE_OPEN);
   if((ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE)==POSITION_TYPE_BUY)
      return((SymbolInfoDouble(symbol,SYMBOL_BID)-open)/point);
   return((open-SymbolInfoDouble(symbol,SYMBOL_ASK))/point);
  }

//+------------------------------------------------------------------+
//| Breakeven. Returns true when the stop is already at or past it.  |
//+------------------------------------------------------------------+
bool XP_Breakeven(const ulong ticket)
  {
   if(!InpUseBreakeven) return(true);
   string symbol=PositionGetString(POSITION_SYMBOL);
   double point=SymbolInfoDouble(symbol,SYMBOL_POINT);
   int    digits=(int)SymbolInfoInteger(symbol,SYMBOL_DIGITS);
   double open=PositionGetDouble(POSITION_PRICE_OPEN);
   double sl=PositionGetDouble(POSITION_SL);
   double tp=PositionGetDouble(POSITION_TP);
   ENUM_POSITION_TYPE type=(ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);

   double target=NormalizeDouble((type==POSITION_TYPE_BUY) ? open+InpBreakevenOffset*point
                                                           : open-InpBreakevenOffset*point,digits);

   if(type==POSITION_TYPE_BUY  && sl>0.0 && sl>=target) return(true);
   if(type==POSITION_TYPE_SELL && sl>0.0 && sl<=target) return(true);
   if(XP_ProfitPoints()<InpBreakevenStart) return(false);
   if(!XP_StopAllowed(symbol,type,target)) return(false);

   if(XP_trade.PositionModify(ticket,target,tp))
     {
      if(InpLogActions)
         Print("[", XP_NAME, "] #", ticket, " ", symbol, " stop at breakeven ",
               DoubleToString(target,digits));
      return(true);
     }
   Print("[", XP_NAME, "] breakeven failed #", ticket, ". Retcode ", XP_trade.ResultRetcode(),
         " ", XP_trade.ResultRetcodeDescription());
   return(false);
  }

//+------------------------------------------------------------------+
//| Trailing stop                                                    |
//+------------------------------------------------------------------+
void XP_Trail(const ulong ticket)
  {
   string symbol=PositionGetString(POSITION_SYMBOL);
   double point=SymbolInfoDouble(symbol,SYMBOL_POINT);
   int    digits=(int)SymbolInfoInteger(symbol,SYMBOL_DIGITS);
   double sl=PositionGetDouble(POSITION_SL);
   double tp=PositionGetDouble(POSITION_TP);
   ENUM_POSITION_TYPE type=(ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);

   double distance=XP_Distance(symbol,point);
   if(distance<=0.0) return;
   if(XP_ProfitPoints()<InpTrailStart) return;

   double newSL;
   if(type==POSITION_TYPE_BUY)
     {
      newSL=NormalizeDouble(SymbolInfoDouble(symbol,SYMBOL_BID)-distance,digits);
      if(sl>0.0 && newSL-sl<InpTrailStep*point) return;
     }
   else
     {
      newSL=NormalizeDouble(SymbolInfoDouble(symbol,SYMBOL_ASK)+distance,digits);
      if(sl>0.0 && sl-newSL<InpTrailStep*point) return;
     }
   if(!XP_StopAllowed(symbol,type,newSL)) return;

   if(XP_trade.PositionModify(ticket,newSL,tp))
     {
      if(InpLogActions)
         Print("[", XP_NAME, "] #", ticket, " ", symbol, " trailing stop ",
               DoubleToString(newSL,digits));
     }
   else
      Print("[", XP_NAME, "] trailing failed #", ticket, ". Retcode ", XP_trade.ResultRetcode(),
            " ", XP_trade.ResultRetcodeDescription());
  }

//+------------------------------------------------------------------+
//| Distance in price: fixed points or ATR multiple                  |
//+------------------------------------------------------------------+
double XP_Distance(const string symbol,const double point)
  {
   if(InpTrailMode==XP_TRAIL_POINTS) return(InpTrailDistance*point);

   int handle=XP_ATRHandle(symbol);
   if(handle==INVALID_HANDLE) return(0.0);
   double atr[];
   if(CopyBuffer(handle,0,1,1,atr)!=1) return(0.0);
   if(atr[0]<=0.0) return(0.0);
   return(atr[0]*InpATRMultiplier);
  }

//+------------------------------------------------------------------+
//| One ATR handle per symbol, created once and reused               |
//+------------------------------------------------------------------+
int XP_ATRHandle(const string symbol)
  {
   for(int i=0;i<ArraySize(XP_atrSymbol);i++)
      if(XP_atrSymbol[i]==symbol) return(XP_atrHandle[i]);

   int handle=iATR(symbol,_Period,InpATRPeriod);
   if(handle==INVALID_HANDLE) return(INVALID_HANDLE);
   int n=ArraySize(XP_atrSymbol);
   ArrayResize(XP_atrSymbol,n+1);
   ArrayResize(XP_atrHandle,n+1);
   XP_atrSymbol[n]=symbol;
   XP_atrHandle[n]=handle;
   return(handle);
  }

//+------------------------------------------------------------------+
//| Add a stop loss when the position has none                       |
//+------------------------------------------------------------------+
void XP_AutoStopLoss(const ulong ticket)
  {
   if(InpAutoStopLoss<=0) return;
   if(PositionGetDouble(POSITION_SL)>0.0) return;

   string symbol=PositionGetString(POSITION_SYMBOL);
   double point=SymbolInfoDouble(symbol,SYMBOL_POINT);
   int    digits=(int)SymbolInfoInteger(symbol,SYMBOL_DIGITS);
   double open=PositionGetDouble(POSITION_PRICE_OPEN);
   double tp=PositionGetDouble(POSITION_TP);
   ENUM_POSITION_TYPE type=(ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);

   double newSL=NormalizeDouble((type==POSITION_TYPE_BUY) ? open-InpAutoStopLoss*point
                                                          : open+InpAutoStopLoss*point,digits);
   if(!XP_StopAllowed(symbol,type,newSL)) return;

   if(XP_trade.PositionModify(ticket,newSL,tp))
      Print("[", XP_NAME, "] #", ticket, " ", symbol, " had no stop loss. Stop set at ",
            DoubleToString(newSL,digits));
  }

//+------------------------------------------------------------------+
//| Broker stops level check                                         |
//+------------------------------------------------------------------+
bool XP_StopAllowed(const string symbol,const ENUM_POSITION_TYPE type,const double sl)
  {
   double point=SymbolInfoDouble(symbol,SYMBOL_POINT);
   double stops=(double)SymbolInfoInteger(symbol,SYMBOL_TRADE_STOPS_LEVEL)*point;
   if(type==POSITION_TYPE_BUY)
      return(SymbolInfoDouble(symbol,SYMBOL_BID)-sl>=stops);
   return(sl-SymbolInfoDouble(symbol,SYMBOL_ASK)>=stops);
  }

//+------------------------------------------------------------------+
//| Plain text status on the chart                                   |
//+------------------------------------------------------------------+
void XP_ShowInfo(const int managed)
  {
   string txt=XP_NAME+"  |  XPro by Xander\n";
   txt+="Mode: "+(InpTrailMode==XP_TRAIL_POINTS ? IntegerToString(InpTrailDistance)+" points"
                                                : "ATR x "+DoubleToString(InpATRMultiplier,1));
   txt+="   Start: "+IntegerToString(InpTrailStart)+" pts   Step: "+IntegerToString(InpTrailStep)+" pts\n";
   txt+="Breakeven: "+(InpUseBreakeven ? IntegerToString(InpBreakevenStart)+" pts, offset "+
        IntegerToString(InpBreakevenOffset) : "off")+"\n";
   txt+="Scope: "+(InpScope==XP_SCOPE_CHART ? _Symbol : "all symbols")+
        "   Magic: "+IntegerToString(InpMagicFilter)+"   Managed: "+IntegerToString(managed);
   Comment(txt);
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Partial Close Multi TP Manager                   XPro by Xander  |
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
enum ENUM_XP_TP_MODE
  {
   XP_TP_POINTS = 0,   // Points from entry
   XP_TP_RISK   = 1    // Multiples of stop loss distance (R)
  };

enum ENUM_XP_SCOPE
  {
   XP_SCOPE_CHART = 0, // Chart symbol only
   XP_SCOPE_ALL   = 1  // All symbols
  };

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input string sep0              = "★ Partial Close Multi TP Manager";  // ══ XPro by Xander ══
input string sep1              = "══════ STRATEGY ══════";            // ─────────────────────
input ENUM_XP_TP_MODE InpTPMode = XP_TP_POINTS;  // TP distance mode
input double InpTP1Dist        = 200;    // TP1 distance (points, or R when mode is R)
input double InpTP1Percent     = 20;     // TP1 close percent of initial volume
input double InpTP2Dist        = 400;    // TP2 distance (points, or R when mode is R)
input double InpTP2Percent     = 20;     // TP2 close percent of initial volume
input double InpTP3Dist        = 600;    // TP3 distance (points, or R when mode is R)
input double InpTP3Percent     = 20;     // TP3 close percent of initial volume
input double InpTP4Dist        = 800;    // TP4 distance (points, or R when mode is R)
input double InpTP4Percent     = 20;     // TP4 close percent of initial volume
input double InpTP5Dist        = 1000;   // TP5 distance (points, or R when mode is R)
input double InpTP5Percent     = 20;     // TP5 close percent of initial volume
input bool   InpCloseAllAtLast = true;   // Close the whole remainder at the last active level

input string sep2              = "══════ CLOSE / EXIT ══════";        // ─────────────────────
input int    InpBreakEvenAfter = 1;      // Move SL to breakeven after this TP level (0 = off)
input int    InpBreakEvenOffset= 10;     // Breakeven offset above/below entry (points)
input bool   InpTrailEnabled   = false;  // Trailing stop after breakeven
input int    InpTrailStart     = 300;    // Trailing starts at this profit (points)
input int    InpTrailDistance  = 200;    // Trailing distance from price (points)
input int    InpTrailStep      = 50;     // Minimum SL improvement to modify (points)

input string sep3              = "══════ RISK PROTECTION ══════";     // ─────────────────────
input int    InpAutoStopLoss   = 0;      // Add stop loss when the position has none (points, 0 = off)

input string sep4              = "══════ FILTERS ══════";             // ─────────────────────
input ENUM_XP_SCOPE InpScope   = XP_SCOPE_CHART; // Positions to manage
input long   InpMagicFilter    = 0;      // Magic number to manage (0 = all, manual trades included)
input bool   InpManageBuy      = true;   // Manage buy positions
input bool   InpManageSell     = true;   // Manage sell positions

input string sep5              = "══════ EXPERT SETTINGS ══════";     // ─────────────────────
input int    InpSlippage       = 30;     // Max slippage for closes (points)
input bool   InpShowInfo       = true;   // Show status on chart
input bool   InpLogActions     = true;   // Print every action to the Experts log
input bool   InpAlertOnClose   = false;  // Pop-up alert on every partial close

//+------------------------------------------------------------------+
//| Globals                                                          |
//+------------------------------------------------------------------+
#define XP_NAME      "Partial Close Multi TP Manager"
#define XP_LEVELS    5
#define XP_GV_PREFIX "XP_PCM_"

struct SXP_Track
  {
   ulong  ticket;      // position ticket
   double initVolume;  // volume when the manager first saw the position
   int    level;       // last TP level already executed (0..5)
   bool   seen;        // still open on this pass
  };

CTrade    XP_trade;
SXP_Track XP_tracks[];
double    XP_dist[XP_LEVELS];
double    XP_pct[XP_LEVELS];
int       XP_lastLevel = 0;   // highest level with percent > 0

//+------------------------------------------------------------------+
//| Init                                                             |
//+------------------------------------------------------------------+
int OnInit()
  {
   XP_dist[0]=InpTP1Dist; XP_pct[0]=InpTP1Percent;
   XP_dist[1]=InpTP2Dist; XP_pct[1]=InpTP2Percent;
   XP_dist[2]=InpTP3Dist; XP_pct[2]=InpTP3Percent;
   XP_dist[3]=InpTP4Dist; XP_pct[3]=InpTP4Percent;
   XP_dist[4]=InpTP5Dist; XP_pct[4]=InpTP5Percent;

   double total=0.0;
   XP_lastLevel=0;
   for(int i=0;i<XP_LEVELS;i++)
     {
      if(XP_pct[i]<0.0) XP_pct[i]=0.0;
      if(XP_pct[i]>0.0 && XP_dist[i]>0.0)
        {
         XP_lastLevel=i+1;
         total+=XP_pct[i];
        }
     }
   if(XP_lastLevel==0)
     {
      Print("[", XP_NAME, "] No active TP level. Set at least one level with distance and percent above zero.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(total>100.0)
      Print("[", XP_NAME, "] Percent sum is ", DoubleToString(total,1), "%. Levels above 100% of the initial volume will close whatever is left.");

   XP_trade.SetDeviationInPoints(InpSlippage);
   XP_trade.SetAsyncMode(false);

   ArrayResize(XP_tracks,0);
   EventSetTimer(1);

   Print("[", XP_NAME, "] Started. Mode: ", (InpTPMode==XP_TP_POINTS ? "points" : "R multiples"),
         ", active levels: ", XP_lastLevel, ", scope: ", (InpScope==XP_SCOPE_CHART ? _Symbol : "all symbols"),
         ", magic filter: ", InpMagicFilter);
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Deinit                                                           |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   Comment("");
  }

//+------------------------------------------------------------------+
//| Events                                                           |
//+------------------------------------------------------------------+
void OnTick()  { XP_Manage(); }
void OnTimer() { XP_Manage(); }

//+------------------------------------------------------------------+
//| Main loop: one pass over every position that matches the filters |
//+------------------------------------------------------------------+
void XP_Manage()
  {
   int n=ArraySize(XP_tracks);
   for(int i=0;i<n;i++) XP_tracks[i].seen=false;

   int total=PositionsTotal();
   for(int p=total-1;p>=0;p--)
     {
      ulong ticket=PositionGetTicket(p);
      if(ticket==0) continue;
      if(!PositionSelectByTicket(ticket)) continue;
      if(!XP_PassesFilters()) continue;

      int idx=XP_GetTrack(ticket);
      if(idx<0) continue;
      XP_tracks[idx].seen=true;

      XP_AutoStopLoss(idx);
      XP_CheckLevels(idx);
      if(!PositionSelectByTicket(ticket)) continue;   // fully closed on this pass
      XP_Trailing(idx);
     }

   XP_Cleanup();
   if(InpShowInfo) XP_ShowInfo();
  }

//+------------------------------------------------------------------+
//| Filters: symbol, magic, direction                                |
//+------------------------------------------------------------------+
bool XP_PassesFilters()
  {
   if(InpScope==XP_SCOPE_CHART && PositionGetString(POSITION_SYMBOL)!=_Symbol) return(false);
   if(InpMagicFilter!=0 && PositionGetInteger(POSITION_MAGIC)!=InpMagicFilter) return(false);
   ENUM_POSITION_TYPE type=(ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
   if(type==POSITION_TYPE_BUY  && !InpManageBuy)  return(false);
   if(type==POSITION_TYPE_SELL && !InpManageSell) return(false);
   return(true);
  }

//+------------------------------------------------------------------+
//| Tracking: memory first, terminal global variables as backup so a |
//| restart does not reset the levels already taken                  |
//+------------------------------------------------------------------+
int XP_GetTrack(ulong ticket)
  {
   int n=ArraySize(XP_tracks);
   for(int i=0;i<n;i++)
      if(XP_tracks[i].ticket==ticket) return(i);

   SXP_Track t;
   t.ticket=ticket;
   t.seen=true;
   string gvVol=XP_GV_PREFIX+IntegerToString((long)ticket)+"_VOL";
   string gvLvl=XP_GV_PREFIX+IntegerToString((long)ticket)+"_LVL";
   if(GlobalVariableCheck(gvVol) && GlobalVariableCheck(gvLvl))
     {
      t.initVolume=GlobalVariableGet(gvVol);
      t.level=(int)GlobalVariableGet(gvLvl);
      if(t.level<0) t.level=0;
      if(t.level>XP_LEVELS) t.level=XP_LEVELS;
     }
   else
     {
      t.initVolume=PositionGetDouble(POSITION_VOLUME);
      t.level=0;
      GlobalVariableSet(gvVol,t.initVolume);
      GlobalVariableSet(gvLvl,0);
      if(InpLogActions)
         Print("[", XP_NAME, "] Tracking #", ticket, " ", PositionGetString(POSITION_SYMBOL),
               " ", (PositionGetInteger(POSITION_TYPE)==POSITION_TYPE_BUY ? "buy" : "sell"),
               " ", DoubleToString(t.initVolume,2), " lots");
     }
   if(ArrayResize(XP_tracks,n+1)!=n+1) return(-1);
   XP_tracks[n]=t;
   return(n);
  }

//+------------------------------------------------------------------+
//| Save the level reached                                           |
//+------------------------------------------------------------------+
void XP_SaveLevel(int idx)
  {
   string gvLvl=XP_GV_PREFIX+IntegerToString((long)XP_tracks[idx].ticket)+"_LVL";
   GlobalVariableSet(gvLvl,XP_tracks[idx].level);
  }

//+------------------------------------------------------------------+
//| Drop closed positions from memory and from the global variables  |
//+------------------------------------------------------------------+
void XP_Cleanup()
  {
   for(int i=ArraySize(XP_tracks)-1;i>=0;i--)
     {
      if(XP_tracks[i].seen) continue;
      if(PositionSelectByTicket(XP_tracks[i].ticket)) continue;  // still open, just filtered out
      string base=XP_GV_PREFIX+IntegerToString((long)XP_tracks[i].ticket);
      GlobalVariableDel(base+"_VOL");
      GlobalVariableDel(base+"_LVL");
      if(InpLogActions)
         Print("[", XP_NAME, "] Position #", XP_tracks[i].ticket, " is closed. Tracking removed.");
      ArrayRemove(XP_tracks,i,1);
     }
  }

//+------------------------------------------------------------------+
//| Profit in points for the selected position                       |
//+------------------------------------------------------------------+
double XP_ProfitPoints()
  {
   string symbol=PositionGetString(POSITION_SYMBOL);
   double point=SymbolInfoDouble(symbol,SYMBOL_POINT);
   if(point<=0.0) return(0.0);
   double open=PositionGetDouble(POSITION_PRICE_OPEN);
   ENUM_POSITION_TYPE type=(ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
   if(type==POSITION_TYPE_BUY)
      return((SymbolInfoDouble(symbol,SYMBOL_BID)-open)/point);
   return((open-SymbolInfoDouble(symbol,SYMBOL_ASK))/point);
  }

//+------------------------------------------------------------------+
//| Target in points for a level, -1 when it cannot be computed      |
//+------------------------------------------------------------------+
double XP_TargetPoints(int levelIdx)
  {
   if(InpTPMode==XP_TP_POINTS) return(XP_dist[levelIdx]);

   double sl=PositionGetDouble(POSITION_SL);
   if(sl<=0.0) return(-1.0);
   string symbol=PositionGetString(POSITION_SYMBOL);
   double point=SymbolInfoDouble(symbol,SYMBOL_POINT);
   if(point<=0.0) return(-1.0);
   double riskPoints=MathAbs(PositionGetDouble(POSITION_PRICE_OPEN)-sl)/point;
   if(riskPoints<=0.0) return(-1.0);
   return(XP_dist[levelIdx]*riskPoints);
  }

//+------------------------------------------------------------------+
//| Check and execute the pending TP levels                          |
//+------------------------------------------------------------------+
void XP_CheckLevels(int idx)
  {
   ulong ticket=XP_tracks[idx].ticket;

   while(XP_tracks[idx].level<XP_lastLevel)
     {
      if(!PositionSelectByTicket(ticket)) return;
      int li=XP_tracks[idx].level;          // index of the next level to check
      if(XP_pct[li]<=0.0 || XP_dist[li]<=0.0)
        {
         XP_tracks[idx].level++;            // inactive level, skip it
         XP_SaveLevel(idx);
         continue;
        }

      double target=XP_TargetPoints(li);
      if(target<0.0) return;                // R mode without stop loss: nothing to do
      if(XP_ProfitPoints()<target) return;  // not there yet

      string symbol=PositionGetString(POSITION_SYMBOL);
      double curVol=PositionGetDouble(POSITION_VOLUME);
      double closeVol=XP_tracks[idx].initVolume*XP_pct[li]/100.0;
      bool   lastLevel=(li+1==XP_lastLevel);
      if(lastLevel && InpCloseAllAtLast) closeVol=curVol;
      closeVol=XP_CloseVolume(symbol,curVol,closeVol);
      if(closeVol<=0.0) return;

      XP_trade.SetExpertMagicNumber((ulong)PositionGetInteger(POSITION_MAGIC));
      bool ok;
      if(closeVol>=curVol) ok=XP_trade.PositionClose(ticket,InpSlippage);
      else                 ok=XP_trade.PositionClosePartial(ticket,closeVol,InpSlippage);

      if(!ok)
        {
         Print("[", XP_NAME, "] Close failed #", ticket, " TP", li+1, " ", DoubleToString(closeVol,2),
               " lots. Retcode ", XP_trade.ResultRetcode(), " ", XP_trade.ResultRetcodeDescription());
         return;
        }

      XP_tracks[idx].level=li+1;
      XP_SaveLevel(idx);
      string msg=StringFormat("[%s] #%I64u %s TP%d hit at %.0f points. Closed %.2f of %.2f lots.",
                              XP_NAME,ticket,symbol,li+1,target,closeVol,curVol);
      Print(msg);
      if(InpAlertOnClose) Alert(msg);

      if(closeVol>=curVol) return;          // nothing left to manage
      if(InpBreakEvenAfter>0 && XP_tracks[idx].level>=InpBreakEvenAfter)
         XP_BreakEven(idx);
     }
  }

//+------------------------------------------------------------------+
//| Normalize the volume to close against min, max and step          |
//+------------------------------------------------------------------+
double XP_CloseVolume(string symbol,double curVol,double wanted)
  {
   double minVol=SymbolInfoDouble(symbol,SYMBOL_VOLUME_MIN);
   double maxVol=SymbolInfoDouble(symbol,SYMBOL_VOLUME_MAX);
   double step=SymbolInfoDouble(symbol,SYMBOL_VOLUME_STEP);
   if(step<=0.0) step=minVol;
   if(step<=0.0) return(0.0);

   double vol=MathFloor(wanted/step+0.0000001)*step;
   if(vol<minVol) vol=minVol;
   if(vol>maxVol) vol=maxVol;
   if(vol>curVol) vol=curVol;

   double remaining=curVol-vol;
   if(remaining<minVol-0.0000001) vol=curVol;   // leftover would be untradeable, close it all
   return(NormalizeDouble(vol,8));
  }

//+------------------------------------------------------------------+
//| Breakeven: entry plus offset, only if it improves the current SL |
//+------------------------------------------------------------------+
void XP_BreakEven(int idx)
  {
   ulong ticket=XP_tracks[idx].ticket;
   if(!PositionSelectByTicket(ticket)) return;
   string symbol=PositionGetString(POSITION_SYMBOL);
   double point=SymbolInfoDouble(symbol,SYMBOL_POINT);
   int    digits=(int)SymbolInfoInteger(symbol,SYMBOL_DIGITS);
   double open=PositionGetDouble(POSITION_PRICE_OPEN);
   double sl=PositionGetDouble(POSITION_SL);
   double tp=PositionGetDouble(POSITION_TP);
   ENUM_POSITION_TYPE type=(ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);

   double newSL=(type==POSITION_TYPE_BUY) ? open+InpBreakEvenOffset*point : open-InpBreakEvenOffset*point;
   newSL=NormalizeDouble(newSL,digits);

   if(type==POSITION_TYPE_BUY  && sl>0.0 && sl>=newSL) return;
   if(type==POSITION_TYPE_SELL && sl>0.0 && sl<=newSL) return;
   if(!XP_StopAllowed(symbol,type,newSL)) return;

   if(XP_trade.PositionModify(ticket,newSL,tp))
      Print("[", XP_NAME, "] #", ticket, " ", symbol, " SL moved to breakeven ", DoubleToString(newSL,digits));
   else
      Print("[", XP_NAME, "] Breakeven failed #", ticket, ". Retcode ", XP_trade.ResultRetcode(), " ", XP_trade.ResultRetcodeDescription());
  }

//+------------------------------------------------------------------+
//| Trailing stop, active only after the breakeven level is reached  |
//+------------------------------------------------------------------+
void XP_Trailing(int idx)
  {
   if(!InpTrailEnabled) return;
   if(InpBreakEvenAfter>0 && XP_tracks[idx].level<InpBreakEvenAfter) return;
   if(InpTrailDistance<=0) return;

   ulong ticket=XP_tracks[idx].ticket;
   string symbol=PositionGetString(POSITION_SYMBOL);
   double point=SymbolInfoDouble(symbol,SYMBOL_POINT);
   int    digits=(int)SymbolInfoInteger(symbol,SYMBOL_DIGITS);
   double sl=PositionGetDouble(POSITION_SL);
   double tp=PositionGetDouble(POSITION_TP);
   ENUM_POSITION_TYPE type=(ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);

   if(XP_ProfitPoints()<InpTrailStart) return;

   double newSL;
   if(type==POSITION_TYPE_BUY)
     {
      newSL=NormalizeDouble(SymbolInfoDouble(symbol,SYMBOL_BID)-InpTrailDistance*point,digits);
      if(sl>0.0 && newSL-sl<InpTrailStep*point) return;
     }
   else
     {
      newSL=NormalizeDouble(SymbolInfoDouble(symbol,SYMBOL_ASK)+InpTrailDistance*point,digits);
      if(sl>0.0 && sl-newSL<InpTrailStep*point) return;
     }
   if(!XP_StopAllowed(symbol,type,newSL)) return;

   if(XP_trade.PositionModify(ticket,newSL,tp))
     {
      if(InpLogActions)
         Print("[", XP_NAME, "] #", ticket, " ", symbol, " trailing SL ", DoubleToString(newSL,digits));
     }
   else
      Print("[", XP_NAME, "] Trailing failed #", ticket, ". Retcode ", XP_trade.ResultRetcode(), " ", XP_trade.ResultRetcodeDescription());
  }

//+------------------------------------------------------------------+
//| Add a stop loss when the position has none                       |
//+------------------------------------------------------------------+
void XP_AutoStopLoss(int idx)
  {
   if(InpAutoStopLoss<=0) return;
   if(PositionGetDouble(POSITION_SL)>0.0) return;

   ulong ticket=XP_tracks[idx].ticket;
   string symbol=PositionGetString(POSITION_SYMBOL);
   double point=SymbolInfoDouble(symbol,SYMBOL_POINT);
   int    digits=(int)SymbolInfoInteger(symbol,SYMBOL_DIGITS);
   double open=PositionGetDouble(POSITION_PRICE_OPEN);
   double tp=PositionGetDouble(POSITION_TP);
   ENUM_POSITION_TYPE type=(ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);

   double newSL=(type==POSITION_TYPE_BUY) ? open-InpAutoStopLoss*point : open+InpAutoStopLoss*point;
   newSL=NormalizeDouble(newSL,digits);
   if(!XP_StopAllowed(symbol,type,newSL)) return;

   if(XP_trade.PositionModify(ticket,newSL,tp))
      Print("[", XP_NAME, "] #", ticket, " ", symbol, " had no stop loss. SL set at ", DoubleToString(newSL,digits));
   else
      Print("[", XP_NAME, "] Auto SL failed #", ticket, ". Retcode ", XP_trade.ResultRetcode(), " ", XP_trade.ResultRetcodeDescription());
  }

//+------------------------------------------------------------------+
//| Broker stops level check                                         |
//+------------------------------------------------------------------+
bool XP_StopAllowed(string symbol,ENUM_POSITION_TYPE type,double sl)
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
void XP_ShowInfo()
  {
   string txt=XP_NAME+"  |  XPro by Xander\n";
   txt+="Mode: "+(InpTPMode==XP_TP_POINTS ? "points" : "R multiples")+"   Levels: "+IntegerToString(XP_lastLevel);
   txt+="   Scope: "+(InpScope==XP_SCOPE_CHART ? _Symbol : "all symbols")+"   Magic: "+IntegerToString(InpMagicFilter)+"\n";
   int n=ArraySize(XP_tracks);
   txt+="Managed positions: "+IntegerToString(n)+"\n";
   int shown=0;
   for(int i=0;i<n && shown<8;i++)
     {
      if(!PositionSelectByTicket(XP_tracks[i].ticket)) continue;
      shown++;
      string symbol=PositionGetString(POSITION_SYMBOL);
      ENUM_POSITION_TYPE type=(ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
      double next=-1.0;
      if(XP_tracks[i].level<XP_lastLevel) next=XP_TargetPoints(XP_tracks[i].level);
      txt+=StringFormat("#%I64u %s %s  %.2f/%.2f lots  TP %d/%d  profit %.0f pts  next %s\n",
                        XP_tracks[i].ticket,symbol,(type==POSITION_TYPE_BUY ? "buy" : "sell"),
                        PositionGetDouble(POSITION_VOLUME),XP_tracks[i].initVolume,
                        XP_tracks[i].level,XP_lastLevel,XP_ProfitPoints(),
                        (next<0.0 ? "-" : DoubleToString(next,0)));
     }
   Comment(txt);
  }
//+------------------------------------------------------------------+

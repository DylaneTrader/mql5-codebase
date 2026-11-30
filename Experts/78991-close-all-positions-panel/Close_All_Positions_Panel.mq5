//+------------------------------------------------------------------+
//| Close All Positions Panel                        XPro by Xander  |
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
enum ENUM_XP_SCOPE
  {
   XP_SCOPE_CHART = 0, // Chart symbol only
   XP_SCOPE_ALL   = 1  // All symbols
  };

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input string sep0              = "★ Close All Positions Panel";      // ══ XPro by Xander ══
input string sep1              = "══════ CLOSE / EXIT ══════";       // ─────────────────────
input bool   InpClosePending   = true;   // Delete pending orders with Close All
input bool   InpAskConfirm     = true;   // Ask for confirmation before closing

input string sep2              = "══════ FILTERS ══════";            // ─────────────────────
input ENUM_XP_SCOPE InpScope   = XP_SCOPE_ALL;  // Positions the panel works on
input long   InpMagicFilter    = 0;      // Magic number (0 = all, manual trades included)

input string sep3              = "══════ PANEL ══════";              // ─────────────────────
input ENUM_BASE_CORNER InpCorner = CORNER_LEFT_UPPER; // Panel corner
input int    InpX              = 12;     // Horizontal offset (pixels)
input int    InpY              = 28;     // Vertical offset (pixels)
input int    InpButtonWidth    = 134;    // Button width (pixels)
input int    InpButtonHeight   = 24;     // Button height (pixels)
input int    InpFontSize       = 9;      // Font size
input color  InpTextColor      = clrWhite;        // Button text color
input color  InpNeutralColor   = C'45,52,62';     // Neutral button background
input color  InpBuyColor       = C'24,70,54';     // Buy button background
input color  InpSellColor      = C'82,34,36';     // Sell button background
input color  InpDangerColor    = C'120,38,40';    // Close All button background
input color  InpInfoColor      = clrSilver;       // Info text color

input string sep4              = "══════ EXPERT SETTINGS ══════";    // ─────────────────────
input int    InpSlippage       = 30;     // Max slippage (points)
input bool   InpLogActions     = true;   // Print every action to the Experts log
input string InpPrefix         = "XP_CAP_"; // Object prefix

//+------------------------------------------------------------------+
//| Globals                                                          |
//+------------------------------------------------------------------+
#define XP_NAME "Close All Positions Panel"

CTrade XP_trade;
string XP_btn[];     // button names in creation order
int    XP_rows = 0;

//+------------------------------------------------------------------+
//| Init                                                             |
//+------------------------------------------------------------------+
int OnInit()
  {
   XP_trade.SetDeviationInPoints(InpSlippage);
   XP_trade.SetAsyncMode(false);
   XP_BuildPanel();
   EventSetTimer(1);
   Print("[", XP_NAME, "] Started. Scope: ", (InpScope==XP_SCOPE_CHART ? _Symbol : "all symbols"),
         ", magic filter: ", InpMagicFilter);
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Deinit: remove only our objects                                  |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0,InpPrefix);
   ChartRedraw();
  }

void OnTick()  { XP_UpdateInfo(); }
void OnTimer() { XP_UpdateInfo(); }

//+------------------------------------------------------------------+
//| Panel: plain buttons and labels, no canvas                       |
//+------------------------------------------------------------------+
void XP_BuildPanel()
  {
   ObjectsDeleteAll(0,InpPrefix);
   ArrayResize(XP_btn,0);
   XP_rows=0;

   XP_AddLabel("title",XP_NAME,InpFontSize,InpInfoColor);
   XP_AddButton("all",   "CLOSE ALL",      InpDangerColor);
   XP_AddButton("buys",  "CLOSE BUYS",     InpBuyColor);
   XP_AddButton("sells", "CLOSE SELLS",    InpSellColor);
   XP_AddButton("profit","CLOSE WINNERS",  InpNeutralColor);
   XP_AddButton("loss",  "CLOSE LOSERS",   InpNeutralColor);
   XP_AddButton("symbol","CLOSE "+_Symbol, InpNeutralColor);
   XP_AddButton("pend",  "DELETE PENDING", InpNeutralColor);
   XP_AddLabel("info","",InpFontSize-1,InpInfoColor);
   XP_UpdateInfo();
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| One button per row                                               |
//+------------------------------------------------------------------+
void XP_AddButton(const string key,const string text,const color bg)
  {
   string name=InpPrefix+key;
   int y=InpY+XP_rows*(InpButtonHeight+3);
   ObjectCreate(0,name,OBJ_BUTTON,0,0,0);
   ObjectSetInteger(0,name,OBJPROP_CORNER,InpCorner);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,InpX);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,InpButtonWidth);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,InpButtonHeight);
   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetString(0,name,OBJPROP_FONT,"Arial");
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,InpFontSize);
   ObjectSetInteger(0,name,OBJPROP_COLOR,InpTextColor);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,bg);
   ObjectSetInteger(0,name,OBJPROP_BORDER_COLOR,C'70,80,92');
   ObjectSetInteger(0,name,OBJPROP_STATE,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   int n=ArraySize(XP_btn);
   ArrayResize(XP_btn,n+1);
   XP_btn[n]=name;
   XP_rows++;
  }

//+------------------------------------------------------------------+
//| One label per row                                                |
//+------------------------------------------------------------------+
void XP_AddLabel(const string key,const string text,const int size,const color clr)
  {
   string name=InpPrefix+key;
   int y=InpY+XP_rows*(InpButtonHeight+3);
   ObjectCreate(0,name,OBJ_LABEL,0,0,0);
   ObjectSetInteger(0,name,OBJPROP_CORNER,InpCorner);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,InpX+2);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y+4);
   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetString(0,name,OBJPROP_FONT,"Arial");
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,size);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   XP_rows++;
  }

//+------------------------------------------------------------------+
//| Count and floating result of what the panel can close            |
//+------------------------------------------------------------------+
void XP_UpdateInfo()
  {
   int    count=0;
   double money=0.0;
   for(int i=PositionsTotal()-1;i>=0;i--)
     {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0 || !PositionSelectByTicket(ticket)) continue;
      if(!XP_Match(_Symbol,true)) continue;
      count++;
      money+=PositionGetDouble(POSITION_PROFIT)+PositionGetDouble(POSITION_SWAP);
     }
   string txt=StringFormat("%d positions   %s%.2f %s",count,(money>=0.0 ? "+" : ""),money,
                           AccountInfoString(ACCOUNT_CURRENCY));
   ObjectSetString(0,InpPrefix+"info",OBJPROP_TEXT,txt);
   ObjectSetInteger(0,InpPrefix+"info",OBJPROP_COLOR,(money>=0.0 ? clrMediumSeaGreen : clrIndianRed));
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Does the SELECTED position pass scope and magic filters          |
//+------------------------------------------------------------------+
bool XP_Match(const string symbol,const bool useScope)
  {
   if(useScope && InpScope==XP_SCOPE_CHART && PositionGetString(POSITION_SYMBOL)!=_Symbol) return(false);
   if(InpMagicFilter!=0 && PositionGetInteger(POSITION_MAGIC)!=InpMagicFilter) return(false);
   return(true);
  }

//+------------------------------------------------------------------+
//| Button clicks                                                    |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(id!=CHARTEVENT_OBJECT_CLICK) return;
   if(StringFind(sparam,InpPrefix)!=0) return;

   ObjectSetInteger(0,sparam,OBJPROP_STATE,false);
   string key=StringSubstr(sparam,StringLen(InpPrefix));

   if(key=="pend")   { XP_DeletePending(); ChartRedraw(); return; }
   if(key!="all" && key!="buys" && key!="sells" && key!="profit" && key!="loss" && key!="symbol") return;

   string what="";
   if(key=="all")    what="all positions";
   if(key=="buys")   what="buy positions";
   if(key=="sells")  what="sell positions";
   if(key=="profit") what="positions in profit";
   if(key=="loss")   what="positions in loss";
   if(key=="symbol") what="positions on "+_Symbol;

   if(InpAskConfirm)
     {
      int answer=MessageBox("Close "+what+"?","["+XP_NAME+"]",MB_YESNO|MB_ICONQUESTION);
      if(answer!=IDYES) return;
     }

   int closed=XP_CloseBy(key);
   if(key=="all" && InpClosePending) XP_DeletePending();
   Print("[", XP_NAME, "] ", what, ": ", closed, " closed.");
   XP_UpdateInfo();
  }

//+------------------------------------------------------------------+
//| Close loop. Always from the end, the list shrinks as we close.   |
//+------------------------------------------------------------------+
int XP_CloseBy(const string key)
  {
   int closed=0;
   for(int i=PositionsTotal()-1;i>=0;i--)
     {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0 || !PositionSelectByTicket(ticket)) continue;

      bool useScope=(key!="symbol");            // the symbol button forces the chart symbol
      if(!XP_Match(_Symbol,useScope)) continue;
      if(key=="symbol" && PositionGetString(POSITION_SYMBOL)!=_Symbol) continue;

      ENUM_POSITION_TYPE type=(ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
      double result=PositionGetDouble(POSITION_PROFIT)+PositionGetDouble(POSITION_SWAP);

      if(key=="buys"   && type!=POSITION_TYPE_BUY)  continue;
      if(key=="sells"  && type!=POSITION_TYPE_SELL) continue;
      if(key=="profit" && result<=0.0) continue;
      if(key=="loss"   && result>=0.0) continue;

      XP_trade.SetExpertMagicNumber((ulong)PositionGetInteger(POSITION_MAGIC));
      if(XP_trade.PositionClose(ticket,InpSlippage))
        {
         closed++;
         if(InpLogActions)
            Print("[", XP_NAME, "] closed #", ticket, " ", PositionGetString(POSITION_SYMBOL),
                  " ", DoubleToString(result,2));
        }
      else
         Print("[", XP_NAME, "] close failed #", ticket, ". Retcode ", XP_trade.ResultRetcode(),
               " ", XP_trade.ResultRetcodeDescription());
     }
   return(closed);
  }

//+------------------------------------------------------------------+
//| Delete pending orders under the same filters                     |
//+------------------------------------------------------------------+
int XP_DeletePending()
  {
   int deleted=0;
   for(int i=OrdersTotal()-1;i>=0;i--)
     {
      ulong ticket=OrderGetTicket(i);
      if(ticket==0 || !OrderSelect(ticket)) continue;
      if(InpScope==XP_SCOPE_CHART && OrderGetString(ORDER_SYMBOL)!=_Symbol) continue;
      if(InpMagicFilter!=0 && OrderGetInteger(ORDER_MAGIC)!=InpMagicFilter) continue;
      if(XP_trade.OrderDelete(ticket))
        {
         deleted++;
         if(InpLogActions) Print("[", XP_NAME, "] deleted pending #", ticket);
        }
     }
   if(deleted>0) Print("[", XP_NAME, "] pending orders deleted: ", deleted);
   return(deleted);
  }
//+------------------------------------------------------------------+

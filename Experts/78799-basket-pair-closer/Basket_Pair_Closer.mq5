//+------------------------------------------------------------------+
//| Basket Pair Closer                               XPro by Xander  |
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
// Based on the overlap idea found in Grid EA Pro by Nguyen Nghiem Duy
// (MQL5 Code Base, 2020). Rewritten from scratch for MT5 as a
// standalone position manager.
//+------------------------------------------------------------------+
// CHANGELOG
// v1.0 - 2026-10-25 - Initial release
//                     Pair close: best winner + worst loser when their
//                     combined result reaches the minimum you set
//                     Basket take profit and basket stop loss in money
//                     Magic filter (0 = every position, manual included)
//                     Simple panel with Close pair, Close all and Pause
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Cristhian Gaibor (Xander)"
#property link        "https://www.mql5.com/en/users/09151993a"
#property version     "1.00"
#property description "XPro by Xander. Tested code, compiles clean, ready for demo and live accounts."
#property description "Closes the best winner together with the worst loser when the pair is in profit. Basket TP and SL in money."
#property description "More tools on my profile. Updates first on my MQL5 channel: mql5.com/en/channels/xander"

#include <Trade\Trade.mqh>
#include <Trade\PositionInfo.mqh>

//+------------------------------------------------------------------+
//| INPUTS                                                           |
//+------------------------------------------------------------------+
input string sep0                 = "★ Basket Pair Closer";          // ══ XPro by Xander ══
input string sep1                 = "══════ PAIR CLOSE ══════";      // ─────────────────────
input bool   InpUsePairClose      = true;    // Enable pair close (best winner + worst loser)
input double InpMinPairProfit     = 0.50;    // Minimum combined profit of the pair (money)
input int    InpMinPositions      = 2;       // Minimum open positions before acting

input string sep2                 = "══════ BASKET CLOSE ══════";    // ─────────────────────
input bool   InpUseBasketTP       = false;   // Enable basket take profit
input double InpBasketTP          = 10.0;    // Basket take profit (money)
input bool   InpUseBasketSL       = false;   // Enable basket stop loss
input double InpBasketSL          = 50.0;    // Basket stop loss (money, positive number)

input string sep3                 = "══════ FILTERS ══════";         // ─────────────────────
input long   InpMagic             = 0;       // Magic number to manage (0 = all positions)
input bool   InpCurrentSymbolOnly = true;    // Manage the chart symbol only

input string sep4                 = "══════ EXECUTION ══════";       // ─────────────────────
input int    InpPauseSeconds      = 3;       // Pause between close actions (seconds)
input int    InpSlippage          = 30;      // Max deviation (points)

input string sep5                 = "══════ PANEL ══════";           // ─────────────────────
input bool   InpShowPanel         = true;    // Show panel
input int    InpPanelX            = 10;      // Panel X offset (pixels)
input int    InpPanelY            = 30;      // Panel Y offset (pixels)
input int    InpFontSize          = 9;       // Panel font size

//+------------------------------------------------------------------+
//| GLOBAL VARIABLES                                                 |
//+------------------------------------------------------------------+
struct SXPPosition
  {
   ulong             ticket;
   string            symbol;
   double            profit;     // profit + swap + commission
   double            volume;
   long              magic;
  };

CTrade        XP_Trade;
CPositionInfo XP_Pos;

const string  XP_PREFIX     = "XP_BPC_";
datetime      XP_LastAction = 0;
bool          XP_Paused     = false;
string        XP_Status     = "Waiting";
bool          XP_PanelOn    = false;

const int     XP_PanelWidth = 240;
const int     XP_RowHeight  = 18;
const int     XP_Rows       = 7;

//+------------------------------------------------------------------+
//| OnInit                                                           |
//+------------------------------------------------------------------+
int OnInit()
  {
   XP_Trade.SetDeviationInPoints((ulong)InpSlippage);
   XP_Trade.SetAsyncMode(false);
   XP_Trade.LogLevel(LOG_LEVEL_ERRORS);

   XP_LastAction = 0;
   XP_Paused     = false;
   XP_Status     = "Waiting";

   bool testerNoVisual = (MQLInfoInteger(MQL_TESTER) && !MQLInfoInteger(MQL_VISUAL_MODE));
   XP_PanelOn = (InpShowPanel && !testerNoVisual);

   if(XP_PanelOn)
      XP_PanelCreate();

   EventSetTimer(1);
   Print("[Basket Pair Closer] started. Magic filter: ", InpMagic, " (0 = all). Symbol only: ", InpCurrentSymbolOnly);
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| OnDeinit                                                         |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   XP_PanelDelete();
   Comment("");
  }

//+------------------------------------------------------------------+
//| OnTick / OnTimer                                                 |
//+------------------------------------------------------------------+
void OnTick()
  {
   XP_Manage();
  }

void OnTimer()
  {
   XP_Manage();
  }

//+------------------------------------------------------------------+
//| OnChartEvent: panel buttons                                      |
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id != CHARTEVENT_OBJECT_CLICK)
      return;

   if(sparam == XP_PREFIX + "BtnPair")
     {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      XP_ManualPair();
     }
   else if(sparam == XP_PREFIX + "BtnAll")
     {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      XP_Status = "Manual close all";
      XP_CloseAll();
     }
   else if(sparam == XP_PREFIX + "BtnPause")
     {
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      XP_Paused = !XP_Paused;
      ObjectSetString(0, sparam, OBJPROP_TEXT, XP_Paused ? "Resume" : "Pause");
      XP_Status = XP_Paused ? "Paused" : "Waiting";
     }
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Collect managed positions                                        |
//+------------------------------------------------------------------+
int XP_Collect(SXPPosition &list[])
  {
   ArrayResize(list, 0);
   int total = PositionsTotal();
   for(int i = total - 1; i >= 0; i--)
     {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0)
         continue;
      if(!XP_Pos.SelectByTicket(ticket))
         continue;
      if(InpCurrentSymbolOnly && XP_Pos.Symbol() != _Symbol)
         continue;
      if(InpMagic != 0 && XP_Pos.Magic() != InpMagic)
         continue;

      int n = ArraySize(list);
      ArrayResize(list, n + 1);
      list[n].ticket = ticket;
      list[n].symbol = XP_Pos.Symbol();
      list[n].profit = XP_Pos.Profit() + XP_Pos.Swap() + XP_Pos.Commission();
      list[n].volume = XP_Pos.Volume();
      list[n].magic  = XP_Pos.Magic();
     }
   return(ArraySize(list));
  }

//+------------------------------------------------------------------+
//| Find best winner and worst loser                                 |
//+------------------------------------------------------------------+
bool XP_FindPair(const SXPPosition &list[], int &iBest, int &iWorst)
  {
   iBest  = -1;
   iWorst = -1;
   double best  = 0.0;
   double worst = 0.0;
   int n = ArraySize(list);
   for(int i = 0; i < n; i++)
     {
      if(list[i].profit > 0.0 && (iBest < 0 || list[i].profit > best))
        {
         best  = list[i].profit;
         iBest = i;
        }
      if(list[i].profit < 0.0 && (iWorst < 0 || list[i].profit < worst))
        {
         worst  = list[i].profit;
         iWorst = i;
        }
     }
   return(iBest >= 0 && iWorst >= 0);
  }

//+------------------------------------------------------------------+
//| Total floating result                                            |
//+------------------------------------------------------------------+
double XP_Total(const SXPPosition &list[])
  {
   double total = 0.0;
   int n = ArraySize(list);
   for(int i = 0; i < n; i++)
      total += list[i].profit;
   return(total);
  }

//+------------------------------------------------------------------+
//| Close one position                                               |
//+------------------------------------------------------------------+
bool XP_ClosePosition(const ulong ticket)
  {
   if(!XP_Trade.PositionClose(ticket, (ulong)InpSlippage))
     {
      Print("[Basket Pair Closer] Close failed #", ticket, " retcode=", XP_Trade.ResultRetcode(), " ", XP_Trade.ResultRetcodeDescription());
      return(false);
     }
   uint rc = XP_Trade.ResultRetcode();
   if(rc == TRADE_RETCODE_DONE || rc == TRADE_RETCODE_DONE_PARTIAL || rc == TRADE_RETCODE_PLACED)
      return(true);

   Print("[Basket Pair Closer] Close rejected #", ticket, " retcode=", rc, " ", XP_Trade.ResultRetcodeDescription());
   return(false);
  }

//+------------------------------------------------------------------+
//| Close every managed position                                     |
//+------------------------------------------------------------------+
void XP_CloseAll()
  {
   SXPPosition list[];
   int n = XP_Collect(list);
   for(int i = 0; i < n; i++)
      XP_ClosePosition(list[i].ticket);
   XP_LastAction = TimeCurrent();
  }

//+------------------------------------------------------------------+
//| Manual pair close from the panel (ignores the minimum)           |
//+------------------------------------------------------------------+
void XP_ManualPair()
  {
   SXPPosition list[];
   XP_Collect(list);
   int iBest, iWorst;
   if(!XP_FindPair(list, iBest, iWorst))
     {
      XP_Status = "No pair available";
      return;
     }
   XP_Status = "Manual pair close";
   XP_ClosePair(list[iBest].ticket, list[iWorst].ticket, list[iBest].profit + list[iWorst].profit);
  }

//+------------------------------------------------------------------+
//| Close the pair: winner first (locks the profit), then the loser  |
//+------------------------------------------------------------------+
void XP_ClosePair(const ulong winner, const ulong loser, const double pairSum)
  {
   Print("[Basket Pair Closer] Closing pair #", winner, " + #", loser, " combined=", DoubleToString(pairSum, 2));
   bool okWin = XP_ClosePosition(winner);
   bool okLos = false;
   if(okWin)
      okLos = XP_ClosePosition(loser);
   XP_LastAction = TimeCurrent();
   if(okWin && okLos)
      XP_Status = "Pair closed " + DoubleToString(pairSum, 2);
   else
      XP_Status = "Close error, retrying";
  }

//+------------------------------------------------------------------+
//| Main logic                                                       |
//+------------------------------------------------------------------+
void XP_Manage()
  {
   SXPPosition list[];
   int count = XP_Collect(list);
   double total = XP_Total(list);

   int iBest, iWorst;
   bool hasPair = XP_FindPair(list, iBest, iWorst);
   double pairSum = hasPair ? (list[iBest].profit + list[iWorst].profit) : 0.0;

   bool canAct = (!XP_Paused && count > 0 && (TimeCurrent() - XP_LastAction) >= InpPauseSeconds);

   if(canAct && InpUseBasketSL && total <= -MathAbs(InpBasketSL))
     {
      XP_Status = "Basket SL hit " + DoubleToString(total, 2);
      Print("[Basket Pair Closer] Basket stop loss reached: ", DoubleToString(total, 2));
      XP_CloseAll();
     }
   else if(canAct && InpUseBasketTP && total >= InpBasketTP)
     {
      XP_Status = "Basket TP hit " + DoubleToString(total, 2);
      Print("[Basket Pair Closer] Basket take profit reached: ", DoubleToString(total, 2));
      XP_CloseAll();
     }
   else if(canAct && InpUsePairClose && count >= InpMinPositions && hasPair && pairSum >= InpMinPairProfit)
     {
      XP_ClosePair(list[iBest].ticket, list[iWorst].ticket, pairSum);
     }
   else if(!XP_Paused)
     {
      if(count == 0)
         XP_Status = "No positions";
      else if(!hasPair)
         XP_Status = "Waiting for a winner and a loser";
      else if(count < InpMinPositions)
         XP_Status = "Below minimum positions";
      else
         XP_Status = "Pair below minimum";
     }

   if(XP_PanelOn)
      XP_PanelUpdate(count, total, list, iBest, iWorst, pairSum, hasPair);
  }

//+------------------------------------------------------------------+
//| PANEL (simple: flat background, labels, color strip, buttons)    |
//+------------------------------------------------------------------+
void XP_Label(const string name, const int x, const int y, const string text, const color clr)
  {
   string full = XP_PREFIX + name;
   if(ObjectFind(0, full) < 0)
     {
      ObjectCreate(0, full, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, full, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, full, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetString(0, full, OBJPROP_FONT, "Arial");
      ObjectSetInteger(0, full, OBJPROP_FONTSIZE, InpFontSize);
      ObjectSetInteger(0, full, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, full, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, full, OBJPROP_BACK, false);
     }
   ObjectSetInteger(0, full, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, full, OBJPROP_YDISTANCE, y);
   ObjectSetString(0, full, OBJPROP_TEXT, text);
   ObjectSetInteger(0, full, OBJPROP_COLOR, clr);
  }

void XP_Rect(const string name, const int x, const int y, const int w, const int h, const color bg)
  {
   string full = XP_PREFIX + name;
   if(ObjectFind(0, full) < 0)
     {
      ObjectCreate(0, full, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, full, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, full, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, full, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, full, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, full, OBJPROP_BACK, false);
     }
   ObjectSetInteger(0, full, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, full, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, full, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, full, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, full, OBJPROP_BGCOLOR, bg);
   ObjectSetInteger(0, full, OBJPROP_COLOR, bg);
  }

void XP_Button(const string name, const int x, const int y, const int w, const int h, const string text, const color bg)
  {
   string full = XP_PREFIX + name;
   if(ObjectFind(0, full) < 0)
     {
      ObjectCreate(0, full, OBJ_BUTTON, 0, 0, 0);
      ObjectSetInteger(0, full, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetString(0, full, OBJPROP_FONT, "Arial");
      ObjectSetInteger(0, full, OBJPROP_FONTSIZE, InpFontSize);
      ObjectSetInteger(0, full, OBJPROP_COLOR, clrWhite);
      ObjectSetInteger(0, full, OBJPROP_BORDER_COLOR, clrBlack);
      ObjectSetInteger(0, full, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, full, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, full, OBJPROP_STATE, false);
     }
   ObjectSetInteger(0, full, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, full, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, full, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, full, OBJPROP_YSIZE, h);
   ObjectSetString(0, full, OBJPROP_TEXT, text);
   ObjectSetInteger(0, full, OBJPROP_BGCOLOR, bg);
  }

void XP_PanelCreate()
  {
   int x = InpPanelX;
   int y = InpPanelY;
   int h = XP_RowHeight * XP_Rows + 34;

   XP_Rect("Bg", x, y, XP_PanelWidth, h, C'24,28,36');
   XP_Rect("Strip", x, y, 6, h, clrDimGray);

   XP_Label("Title", x + 12, y + 4, "Basket Pair Closer", clrWhite);
   XP_Label("Brand", x + 150, y + 4, "XPro by Xander", clrSilver);
   XP_Label("Count",  x + 12, y + 4 + XP_RowHeight * 1, "Positions: 0", clrSilver);
   XP_Label("Total",  x + 12, y + 4 + XP_RowHeight * 2, "Floating: 0.00", clrSilver);
   XP_Label("Best",   x + 12, y + 4 + XP_RowHeight * 3, "Best: -", clrSilver);
   XP_Label("Worst",  x + 12, y + 4 + XP_RowHeight * 4, "Worst: -", clrSilver);
   XP_Label("Pair",   x + 12, y + 4 + XP_RowHeight * 5, "Pair: -", clrSilver);
   XP_Label("Status", x + 12, y + 4 + XP_RowHeight * 6, "Status: Waiting", clrSilver);

   int by = y + 4 + XP_RowHeight * 7 + 4;
   XP_Button("BtnPair",  x + 12,  by, 70, 22, "Close pair", C'0,110,70');
   XP_Button("BtnAll",   x + 87,  by, 70, 22, "Close all",  C'150,40,40');
   XP_Button("BtnPause", x + 162, by, 66, 22, "Pause",      C'70,70,90');
   ChartRedraw();
  }

void XP_PanelUpdate(const int count, const double total, const SXPPosition &list[],
                    const int iBest, const int iWorst, const double pairSum, const bool hasPair)
  {
   string acc = AccountInfoString(ACCOUNT_CURRENCY);

   XP_Label("Count", InpPanelX + 12, InpPanelY + 4 + XP_RowHeight * 1,
            "Positions: " + IntegerToString(count) + "  (min " + IntegerToString(InpMinPositions) + ")", clrSilver);

   color totalClr = (total > 0.0) ? clrLimeGreen : ((total < 0.0) ? clrTomato : clrSilver);
   XP_Label("Total", InpPanelX + 12, InpPanelY + 4 + XP_RowHeight * 2,
            "Floating: " + DoubleToString(total, 2) + " " + acc, totalClr);

   if(iBest >= 0)
      XP_Label("Best", InpPanelX + 12, InpPanelY + 4 + XP_RowHeight * 3,
               "Best:  #" + IntegerToString((long)list[iBest].ticket) + "  " + DoubleToString(list[iBest].profit, 2), clrLimeGreen);
   else
      XP_Label("Best", InpPanelX + 12, InpPanelY + 4 + XP_RowHeight * 3, "Best:  -", clrSilver);

   if(iWorst >= 0)
      XP_Label("Worst", InpPanelX + 12, InpPanelY + 4 + XP_RowHeight * 4,
               "Worst: #" + IntegerToString((long)list[iWorst].ticket) + "  " + DoubleToString(list[iWorst].profit, 2), clrTomato);
   else
      XP_Label("Worst", InpPanelX + 12, InpPanelY + 4 + XP_RowHeight * 4, "Worst: -", clrSilver);

   bool ready = (hasPair && pairSum >= InpMinPairProfit && count >= InpMinPositions);
   if(hasPair)
      XP_Label("Pair", InpPanelX + 12, InpPanelY + 4 + XP_RowHeight * 5,
               "Pair: " + DoubleToString(pairSum, 2) + "  /  min " + DoubleToString(InpMinPairProfit, 2), ready ? clrLimeGreen : clrGold);
   else
      XP_Label("Pair", InpPanelX + 12, InpPanelY + 4 + XP_RowHeight * 5, "Pair: -", clrSilver);

   XP_Label("Status", InpPanelX + 12, InpPanelY + 4 + XP_RowHeight * 6, "Status: " + XP_Status, XP_Paused ? clrTomato : clrSilver);

   color strip = clrDimGray;
   if(XP_Paused)
      strip = clrTomato;
   else if(ready)
      strip = clrLimeGreen;
   else if(count > 0)
      strip = clrGold;
   ObjectSetInteger(0, XP_PREFIX + "Strip", OBJPROP_BGCOLOR, strip);
   ObjectSetInteger(0, XP_PREFIX + "Strip", OBJPROP_COLOR, strip);

   ChartRedraw();
  }

void XP_PanelDelete()
  {
   ObjectsDeleteAll(0, XP_PREFIX);
   ChartRedraw();
  }
//+------------------------------------------------------------------+

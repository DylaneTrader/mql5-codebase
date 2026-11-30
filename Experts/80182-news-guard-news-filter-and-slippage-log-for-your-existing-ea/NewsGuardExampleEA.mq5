//+------------------------------------------------------------------+
//|                                            NewsGuardExampleEA.mq5 |
//|                                                                  |
//|  Integration example for NewsGuard.mqh:                          |
//|                                                                  |
//|  - shows a small chart panel: is a news window active now,       |
//|    what is the next release, and what the slippage log has       |
//|    recorded so far;                                              |
//|  - wires OnTradeTransaction so every fill of YOUR EA is          |
//|    recorded by the slippage log;                                 |
//|  - marks the exact places where your own entry logic plugs in.   |
//|                                                                  |
//|  This example never sends orders by itself. The entry signal     |
//|  function below is a placeholder that always returns false.      |
//|  Replace it with your own logic - the news filter and the        |
//|  slippage log stay exactly as shown.                             |
//|                                                                  |
//|  Setup: keep NewsGuard.mqh in the same folder as this EA, or     |
//|  copy it into MQL5\Include. Attach the EA to the chart whose     |
//|  symbol you trade - the filter watches that symbol's two         |
//|  currencies.                                                     |
//+------------------------------------------------------------------+
#property copyright   "Hoshi no Takarabako"
#property version     "1.00"
#property description "Example integration of the NewsGuard news filter and slippage log."
#property description "Guard and measurement only. This example never sends orders."
#property strict

#include "NewsGuard.mqh"

//================================================================
// Inputs (plain words: what each one changes)
//================================================================
// Minutes before a release during which new entries are blocked.
input int InpBlockBeforeMinutes = 30; // Block new entries this many minutes BEFORE a release
// Minutes after a release during which new entries stay blocked.
input int InpBlockAfterMinutes = 15; // Block new entries this many minutes AFTER a release
// Which releases count. "High only" blocks fewer times but can miss
// medium releases that still move the market.
input NG_MIN_IMPORTANCE InpMinImportance = NG_IMP_HIGH_ONLY; // Which releases count as news
// Optional currency overrides. Leave empty to use the two currencies
// of the chart symbol (EURUSD -> EUR and USD). For gold you would
// typically set the first to USD and leave the second empty.
input string InpCurrencyOverride1 = ""; // Currency override 1 (empty = from symbol)
input string InpCurrencyOverride2 = ""; // Currency override 2 (empty = from symbol)
// What to do when the built-in calendar returns no data (offline,
// or in the Strategy Tester where the calendar can be empty).
// Off = entries stay allowed and the panel shows the warning.
// On  = entries are blocked while the calendar is unavailable.
input bool InpFailClosed = false; // Block entries when the calendar is unavailable
// How often the panel and the calendar are refreshed, in seconds.
input int InpTimerSeconds = 15; // Refresh interval (seconds)
// File that receives one line per fill (in the Files folder, or the
// common Files folder when the next switch is on).
input string InpSlippageFile = "SlippageLog.csv"; // Slippage log file name
input bool InpUseCommonFiles = false; // Write the log into the common Files folder
// Show the status panel as a chart comment.
input bool InpShowPanel = true; // Show the status panel

CNewsGuard   g_guard;
CSlippageLog g_slip;

//+------------------------------------------------------------------+
//| The one question your entry logic asks before opening a trade.   |
//| Returns true when a new entry is allowed right now. When it      |
//| returns false, 'reason' explains why, in plain words - log it,   |
//| so you can later see how often the filter kept you out.          |
//+------------------------------------------------------------------+
bool NewEntryAllowed(string &reason)
  {
   if(g_guard.Status() == NG_STATUS_CALENDAR_UNAVAILABLE)
     {
      reason = "economic calendar unavailable";
      return !InpFailClosed;
     }
   return !g_guard.IsBlocked(TimeCurrent(), reason);
  }

//+------------------------------------------------------------------+
//| YOUR entry signal goes here.                                     |
//| This placeholder always returns false, so the example never      |
//| trades. Replace the body with your own signal logic.             |
//+------------------------------------------------------------------+
bool ExampleEntrySignal()
  {
   return false;
  }

//+------------------------------------------------------------------+
//| Panel                                                            |
//+------------------------------------------------------------------+
void UpdatePanel()
  {
   if(!InpShowPanel)
      return;
   string reason = "";
   bool allowed = NewEntryAllowed(reason);
   string text = "NewsGuard example - " + _Symbol + "\n";
   if(g_guard.Status() == NG_STATUS_CALENDAR_UNAVAILABLE)
      text += "Calendar: UNAVAILABLE (fail closed is " + (InpFailClosed ? "ON" : "OFF") + ")\n";
   else
      text += "Calendar: OK, releases loaded: " + IntegerToString(g_guard.EventCount()) + "\n";
   text += "New entries: " + (allowed ? "ALLOWED" : "BLOCKED - " + reason) + "\n";
   datetime when = 0;
   string name = "", curr = "";
   if(g_guard.NextEvent(TimeCurrent(), when, name, curr))
      text += "Next release: " + name + " (" + curr + ") at " +
              TimeToString(when, TIME_DATE | TIME_MINUTES) + "\n";
   else
      text += "Next release: none inside the loaded horizon\n";
   text += "Slippage log: " + g_slip.Summary();
   Comment(text);
  }

//+------------------------------------------------------------------+
//| EA lifecycle                                                     |
//+------------------------------------------------------------------+
int OnInit()
  {
   g_guard.Init(_Symbol, InpBlockBeforeMinutes, InpBlockAfterMinutes, InpMinImportance);
   if(StringLen(InpCurrencyOverride1) > 0 || StringLen(InpCurrencyOverride2) > 0)
      g_guard.SetCurrencies(InpCurrencyOverride1, InpCurrencyOverride2);
   g_guard.Refresh(TimeCurrent());
   g_slip.Init(InpSlippageFile, InpUseCommonFiles);
   EventSetTimer(MathMax(1, InpTimerSeconds));
   UpdatePanel();
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   Comment("");
  }

void OnTimer()
  {
   g_guard.Refresh(TimeCurrent());
   UpdatePanel();
  }

void OnTick()
  {
   // --- Integration point -----------------------------------------
   // This is where your EA would act. The pattern is always:
   //   1. your signal says "enter",
   //   2. the guard says "allowed",
   //   3. only then you send the order - and you note the price you
   //      asked for, so the fill can be measured later.
   //
   // if(ExampleEntrySignal())
   //   {
   //    string why = "";
   //    if(NewEntryAllowed(why))
   //      {
   //       double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   //       ulong ticket = 0;
   //       // ticket = your order send code here, asking 'ask'
   //       if(ticket > 0)
   //          g_slip.NoteRequest(ticket, ask);
   //      }
   //    else
   //       Print("NewsGuard kept us out: ", why);
   //   }
   // ---------------------------------------------------------------
   UpdatePanel();
  }

// Every fill that arrives is handed to the slippage log. This works
// for the orders of THIS EA - and, in a hedging account, it will
// also see deals of other EAs on the same account; the log only
// measures deals whose request price was noted, the rest are
// counted as "unnoted" and written with zero slippage.
void OnTradeTransaction(const MqlTradeTransaction &trans,
                        const MqlTradeRequest &request,
                        const MqlTradeResult &result)
  {
   if(trans.type == TRADE_TRANSACTION_DEAL_ADD && trans.deal > 0)
      g_slip.OnDeal(trans.deal);
  }
//+------------------------------------------------------------------+

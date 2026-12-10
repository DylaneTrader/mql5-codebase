//+------------------------------------------------------------------+
//|                                          DrawdownGuardDemo.mq5   |
//|                        Copyright 2026, Dhashan Naidoo            |
//|                     https://www.mql5.com/en/users/dhashan        |
//+------------------------------------------------------------------+
//  Minimal EA that shows how to use CDrawdownGuard.
//
//  It does not trade by itself. Put your own entry logic where the
//  comment says "your entry code". The guard is checked first, so the
//  EA stops opening new trades when a limit is reached.
//
//  The guard state is stored per account and magic number, so several
//  EAs can use it independently, and a restart does not reset it.
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Dhashan Naidoo"
#property link      "https://www.mql5.com/en/users/dhashan"
#property version   "1.00"
#property strict

#include "DrawdownGuard.mqh"

input group           "Drawdown limits (%)"
input double InpDailyLimitPct  = 3.0;      // Daily loss limit, 0 = off
input double InpWeeklyLimitPct = 6.0;      // Weekly loss limit, 0 = off
input double InpTotalLimitPct  = 10.0;     // Total drawdown limit, 0 = off
input bool   InpCloseOnBreach  = true;     // Close this EA's positions on breach
input group           "Identity"
input ulong  InpMagic          = 20260001; // Magic number
input int    InpSlippage       = 10;       // Slippage, points

CDrawdownGuard guard;
bool           g_ready=false;

int OnInit()
  {
   g_ready=guard.Init("DDG",InpDailyLimitPct,InpWeeklyLimitPct,InpTotalLimitPct,
                      InpCloseOnBreach,InpMagic,InpSlippage);
   if(!g_ready)
     {
      Print("DrawdownGuard: init failed");
      return(INIT_FAILED);
     }

   //--- print the stored state once, so the journal shows the baseline
   guard.Refresh();
   Print("DrawdownGuard ready. ",guard.Status());
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   Comment("");
  }

void OnTick()
  {
   if(!g_ready)
      return;

   //--- update the three drawdowns and test the limits
   bool allowed=guard.Refresh();

   Comment("DrawdownGuard\n",guard.Status());

   if(!allowed)
     {
      //--- a limit is reached: no new entries, nothing else to do
      return;
     }

   //--- your entry code goes here
   //    if(entry_signal) { ... open a position with InpMagic ... }
   //    The guard has already confirmed that trading is allowed.
  }
//+------------------------------------------------------------------+

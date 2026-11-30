//+------------------------------------------------------------------+
//|                                               DailyLossGuard.mq5 |
//|  Attach to any one chart. It watches the whole account (or the   |
//|  symbols / magic number you filter) and stops the day at your    |
//|  daily loss limit. It does not open trades.                      |
//+------------------------------------------------------------------+
#property version   "1.00"
#property description "Daily loss limit: closes positions, deletes pending orders and blocks new trades"
#property description "for the rest of the trading day once today's closed + open result reaches the limit."
#property description "Default (Magic -1, Symbols empty): it watches and closes EVERY position on the account."

#include <DailyLossGuard\DailyLossGuard.mqh>

input group "Limit"
input ENUM_DLG_LIMIT InpLimitType      = DLG_LIMIT_PERCENT; // Limit type
input double         InpLimitPercent   = 2.0;               // Limit, % of day-start balance
input double         InpLimitMoney     = 100.0;             // Limit, account currency
input int            InpResetHour      = 0;                 // New day starts at (server hour, 0-23)

input group "Action when the limit is hit"
input bool           InpClosePositions = true;              // Close positions
input bool           InpDeletePending  = true;              // Delete pending orders
input bool           InpBlockNewTrades = true;              // Close new trades until the next day
input ulong          InpDeviation      = 20;                // Max slippage, points

input group "Which trades count"
input string         InpSymbols        = "";                // Symbols (empty = ALL symbols, or EURUSD,XAUUSD)
input long           InpMagic          = -1;                // Magic (-1 = ALL: every EA and manual trade; 0 = manual only)

input group "Alerts and panel"
input bool           InpAlert          = true;              // Pop-up alert
input bool           InpPush           = false;             // Push notification
input bool           InpPanel          = true;              // Show panel
input int            InpPanelX         = 12;                // Panel X
input int            InpPanelY         = 24;                // Panel Y

CDailyLossGuard Guard;

//+------------------------------------------------------------------+
int OnInit()
  {
   SDLGSettings cfg;
   cfg.limit_type       = InpLimitType;
   cfg.limit_percent    = InpLimitPercent;
   cfg.limit_money      = InpLimitMoney;
   cfg.reset_hour       = InpResetHour;
   cfg.close_positions  = InpClosePositions;
   cfg.delete_pending   = InpDeletePending;
   cfg.block_new        = InpBlockNewTrades;
   cfg.symbol_filter    = InpSymbols;
   cfg.magic_filter     = InpMagic;
   cfg.deviation_points = InpDeviation;
   cfg.alert            = InpAlert;
   cfg.push             = InpPush;
   cfg.panel            = InpPanel;
   cfg.panel_x          = InpPanelX;
   cfg.panel_y          = InpPanelY;

   if(!Guard.Init(cfg))
      return INIT_PARAMETERS_INCORRECT;
   EventSetTimer(1);   // also works on a quiet chart with no ticks
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   Guard.Deinit(reason);
  }

//+------------------------------------------------------------------+
void OnTick()  { Guard.Check(); }
void OnTimer() { Guard.Check(); }
void OnTrade() { Guard.Check(); }
//+------------------------------------------------------------------+

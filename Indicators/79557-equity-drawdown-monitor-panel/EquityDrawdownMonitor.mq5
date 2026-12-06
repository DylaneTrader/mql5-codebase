//+------------------------------------------------------------------+
//|                                   EquityDrawdownMonitor.mq5      |
//|                            Copyright 2026, Omowumi Deborah Adebayo|
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Omowumi Deborah Adebayo"
#property link      "https://www.mql5.com"
#property version   "1.00"
#property description "Live account equity/balance/peak/drawdown% readout panel"
#property indicator_chart_window
#property indicator_plots 0

//--- NOTE: account-level data (equity, balance) has no per-bar history
//--- to scan - AccountInfoDouble() always returns the current snapshot.
//--- The efficiency concern here isn't rescanning bars, it's redundant
//--- object/text updates on ticks where nothing actually changed, so
//--- that's the gate this indicator uses instead.

//--- input group: tracking
input group "Tracking";
input bool InpResetPeakDaily = false; // Reset the tracked equity peak at the start of each new trading day

//--- input group: alerts
input group "Alerts";
input bool   InpAlertOnDrawdown     = false; // Fire a one-shot alert when drawdown-from-peak crosses the threshold
input double InpDrawdownAlertPercent = 10.0; // Drawdown %, from peak equity, that counts as alert-worthy (also used to flag the panel red)
input double InpRearmPercent         = 5.0;  // Drawdown must recover back below this % before it can alert again

//--- input group: panel
input group "Panel";
input ENUM_BASE_CORNER InpCorner = CORNER_LEFT_UPPER; // Readout panel corner
input int InpCornerX = 20; // Panel X offset, pixels
input int InpCornerY = 20; // Panel Y offset, pixels

//--- globals
string   g_prefix;
double   g_peakEquity  = 0.0;   // highest equity observed in the current tracking window
double   g_lastEquity  = -1.0;  // sentinel so the first call always draws
double   g_lastBalance = -1.0;
bool     g_armed       = false; // drawdown-alert latch
datetime g_statsDay    = 0;

//+------------------------------------------------------------------+
//| Create or refresh the on-chart readout - cheap text update only  |
//+------------------------------------------------------------------+
void UpdatePanel(const double equity, const double balance, const double peak, const double ddPct)
  {
   string txt = StringFormat("Equity: %.2f\nBalance: %.2f\nPeak: %.2f\nDrawdown: %.2f%%",
                              equity, balance, peak, ddPct);

   string name = g_prefix + "Panel";
   if(ObjectFind(ChartID(), name) < 0)
     {
      ObjectCreate(ChartID(), name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(ChartID(), name, OBJPROP_CORNER, InpCorner);
      ObjectSetInteger(ChartID(), name, OBJPROP_XDISTANCE, InpCornerX);
      ObjectSetInteger(ChartID(), name, OBJPROP_YDISTANCE, InpCornerY);
      ObjectSetString(ChartID(), name, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(ChartID(), name, OBJPROP_FONTSIZE, 9);
     }
   ObjectSetString(ChartID(), name, OBJPROP_TEXT, txt);
   ObjectSetInteger(ChartID(), name, OBJPROP_COLOR, (ddPct >= InpDrawdownAlertPercent) ? clrTomato : clrSilver);
  }

//+------------------------------------------------------------------+
//| One-shot alert past the drawdown threshold, re-armed only once   |
//| equity recovers back inside the re-arm band                      |
//+------------------------------------------------------------------+
void CheckDrawdownAlert(const double ddPct, const double equity, const double peak)
  {
   if(!InpAlertOnDrawdown)
      return;

   if(!g_armed && ddPct >= InpDrawdownAlertPercent)
     {
      g_armed = true;
      string msg = StringFormat("Drawdown %.2f%% from peak equity %.2f (current equity %.2f)",
                                 ddPct, peak, equity);
      Print("EquityDrawdownMonitor: ", msg);
      Alert(msg);
     }
   else if(g_armed && ddPct <= InpRearmPercent)
      g_armed = false;
  }

//+------------------------------------------------------------------+
//| Custom indicator initialization function                        |
//+------------------------------------------------------------------+
int OnInit()
  {
   g_prefix     = "EDM_" + IntegerToString((int)ChartID()) + "_";
   g_peakEquity = 0.0;
   g_lastEquity = -1.0;
   g_lastBalance = -1.0;
   g_armed      = false;
   g_statsDay   = iTime(_Symbol, PERIOD_D1, 0);

   IndicatorSetString(INDICATOR_SHORTNAME, "EquityDrawdownMonitor");
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
  {
   if(rates_total < 1)
      return rates_total;

   if(InpResetPeakDaily)
     {
      datetime today = iTime(_Symbol, PERIOD_D1, 0);
      if(today != g_statsDay)
        {
         g_statsDay   = today;
         g_peakEquity = 0.0;
        }
     }

   double equity  = AccountInfoDouble(ACCOUNT_EQUITY);
   double balance = AccountInfoDouble(ACCOUNT_BALANCE);

   if(g_peakEquity <= 0.0 || equity > g_peakEquity)
      g_peakEquity = equity;

   double ddPct = (g_peakEquity > 0.0) ? (g_peakEquity - equity) / g_peakEquity * 100.0 : 0.0;

   if(equity == g_lastEquity && balance == g_lastBalance)
      return rates_total; // nothing changed since last tick, skip the redraw

   g_lastEquity  = equity;
   g_lastBalance = balance;

   UpdatePanel(equity, balance, g_peakEquity, ddPct);
   CheckDrawdownAlert(ddPct, equity, g_peakEquity);

   return rates_total;
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                      |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(ChartID(), g_prefix);
   ChartRedraw(ChartID());
  }
//+------------------------------------------------------------------+

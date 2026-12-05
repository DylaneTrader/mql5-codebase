//+------------------------------------------------------------------+
//|                                          MarginExposurePanel.mq5 |
//|                                  Copyright 2026, MetaQuotes Ltd. |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, MetaQuotes Ltd."
#property link      "https://www.mql5.com"
#property version   "1.00"
#property indicator_chart_window
#property indicator_plots 0

#include <Canvas\Canvas.mqh>
#include "MarginExposureAnalyzer.mqh"

//--- Input parameters
input double InpSimLots         = 0.50;    // Simulated Order Volume (Lots)
input int    InpPanelX          = 20;      // Initial Panel X Offset (Pixels)
input int    InpPanelY          = 30;      // Initial Panel Y Offset (Pixels)
input bool   InpLogToExperts    = true;    // Print Verification Log to Experts Tab

//--- Global objects
CCanvas                 g_canvas;
CMarginExposureAnalyzer g_analyzer;
string                  g_obj_name    = "MarginExposureCanvasObj";
int                     g_panel_x     = 20;
int                     g_panel_y     = 30;
int                     g_width       = 430;
int                     g_height      = 340;
datetime                g_last_log    = 0;

//--- Mouse drag state variables
bool                    g_is_dragging = false;
int                     g_drag_off_x  = 0;
int                     g_drag_off_y  = 0;
bool                    g_prev_scroll = true;

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   g_panel_x = InpPanelX;
   g_panel_y = InpPanelY;

   if(!g_canvas.CreateBitmapLabel(0, 0, g_obj_name, g_panel_x, g_panel_y, g_width, g_height, COLOR_FORMAT_ARGB_NORMALIZE))
     {
      Print("Failed to create CCanvas object.");
      return(INIT_FAILED);
     }

   ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, true);
   g_prev_scroll = (bool)ChartGetInteger(0, CHART_MOUSE_SCROLL);

   EventSetTimer(1);
   RefreshDashboard(true);
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ChartSetInteger(0, CHART_MOUSE_SCROLL, g_prev_scroll);
   g_canvas.Destroy();
   ObjectDelete(0, g_obj_name);
   ChartRedraw(0);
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
   RefreshDashboard(false);
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Timer event handler                                              |
//+------------------------------------------------------------------+
void OnTimer()
  {
   if(!g_is_dragging)
      RefreshDashboard(false);
  }

//+------------------------------------------------------------------+
//| Chart event handler for smooth header dragging                   |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
  {
   if(id != CHARTEVENT_MOUSE_MOVE)
      return;

   int  mouse_x  = (int)lparam;
   int  mouse_y  = (int)dparam;
   uint state    = (uint)StringToInteger(sparam);
   bool left_btn = ((state & 1) == 1);

   if(left_btn)
     {
      if(!g_is_dragging)
        {
         if(mouse_x >= g_panel_x && mouse_x <= (g_panel_x + g_width) &&
            mouse_y >= g_panel_y && mouse_y <= (g_panel_y + 32))
           {
            g_is_dragging = true;
            g_drag_off_x  = mouse_x - g_panel_x;
            g_drag_off_y  = mouse_y - g_panel_y;
            g_prev_scroll = (bool)ChartGetInteger(0, CHART_MOUSE_SCROLL);
            ChartSetInteger(0, CHART_MOUSE_SCROLL, false);
           }
        }
      else
        {
         int chart_w = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
         int chart_h = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);

         int new_x = mouse_x - g_drag_off_x;
         int new_y = mouse_y - g_drag_off_y;

         new_x = MathMax(0, MathMin(new_x, MathMax(0, chart_w - g_width)));
         new_y = MathMax(0, MathMin(new_y, MathMax(0, chart_h - g_height)));

         if(new_x != g_panel_x || new_y != g_panel_y)
           {
            g_panel_x = new_x;
            g_panel_y = new_y;
            ObjectSetInteger(0, g_obj_name, OBJPROP_XDISTANCE, g_panel_x);
            ObjectSetInteger(0, g_obj_name, OBJPROP_YDISTANCE, g_panel_y);
            ChartRedraw(0);
           }
        }
     }
   else
     {
      if(g_is_dragging)
        {
         g_is_dragging = false;
         ChartSetInteger(0, CHART_MOUSE_SCROLL, g_prev_scroll);
         ChartRedraw(0);
        }
     }
  }

//+------------------------------------------------------------------+
//| Render CCanvas Exposure & Hedged Margin Panel                    |
//+------------------------------------------------------------------+
void RefreshDashboard(const bool force_log)
  {
   int curr_count = g_analyzer.AnalyzeOpenPositions();

   SHedgeSimResult sim_buy, sim_sell;
   bool ok_buy  = g_analyzer.SimulateOrderMargin(_Symbol, ORDER_TYPE_BUY,  InpSimLots, sim_buy);
   bool ok_sell = g_analyzer.SimulateOrderMargin(_Symbol, ORDER_TYPE_SELL, InpSimLots, sim_sell);

   if(InpLogToExperts && (force_log || (TimeLocal() - g_last_log >= 30)))
     {
      if(ok_buy && ok_sell)
        {
         g_analyzer.PrintDiagnosticReport(sim_buy, sim_sell);
         g_last_log = TimeLocal();
        }
     }

   //--- Auto-expand height dynamically as more currencies are traded
   int dynamic_h = 215 + MathMax(1, curr_count) * 24;
   if(dynamic_h != g_height)
     {
      g_height = dynamic_h;
      g_canvas.Resize(g_width, g_height);
     }

   g_canvas.Erase(ColorToARGB(C'20,24,32', 240));
   g_canvas.Rectangle(0, 0, g_width - 1, g_height - 1, ColorToARGB(C'70,85,110', 255));

   g_canvas.FillRectangle(1, 1, g_width - 2, 30, ColorToARGB(C'35,52,82', 255));
   g_canvas.FontSet("Consolas", 13, FW_BOLD);
   g_canvas.TextOut(12, 8, "NET CURRENCY EXPOSURE & HEDGED MARGIN", ColorToARGB(clrWhite, 255));

   string acc_curr   = AccountInfoString(ACCOUNT_CURRENCY);
   double equity     = AccountInfoDouble(ACCOUNT_EQUITY);
   double used_m     = AccountInfoDouble(ACCOUNT_MARGIN);
   double free_m     = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
   double m_level    = AccountInfoDouble(ACCOUNT_MARGIN_LEVEL);

   g_canvas.FontSet("Consolas", 11, FW_NORMAL);
   string line_acc = StringFormat("Equity: %.2f %s | Used Margin: %.2f", equity, acc_curr, used_m);
   string line_lvl = StringFormat("Free Margin: %.2f | Margin Level: %.1f%%", free_m, m_level);
   g_canvas.TextOut(12, 38, line_acc, ColorToARGB(C'210,220,235', 255));
   g_canvas.TextOut(12, 54, line_lvl, ColorToARGB(C'140,220,170', 255));

   g_canvas.LineHorizontal(10, g_width - 10, 74, ColorToARGB(C'65,75,95', 255));

   g_canvas.FontSet("Consolas", 11, FW_BOLD);
   g_canvas.TextOut(12, 80, "1. NET CURRENCY EXPOSURE (OPEN POSITIONS)", ColorToARGB(C'130,180,255', 255));

   int y = 100;
   if(curr_count == 0)
     {
      g_canvas.FontSet("Consolas", 11, FW_NORMAL);
      g_canvas.TextOut(16, y, "No open positions detected on account.", ColorToARGB(C'160,170,185', 255));
      y += 24;
     }
   else
     {
      double max_abs = 0.01;
      for(int i = 0; i < curr_count; i++)
        {
         SCurrencyExposure item;
         if(g_analyzer.GetCurrencyExposure(i, item))
            max_abs = MathMax(max_abs, MathAbs(item.net_lots));
        }

      int bar_center_x = 270;
      int max_bar_w    = 130;

      for(int i = 0; i < curr_count; i++)
        {
         SCurrencyExposure item;
         if(!g_analyzer.GetCurrencyExposure(i, item))
            continue;

         g_canvas.FontSet("Consolas", 11, FW_BOLD);
         string row_txt = StringFormat("%-5s  Net: %+6.2f lots", item.currency, item.net_lots);
         uint   txt_col = (item.net_lots > 0.0001) ? ColorToARGB(C'90,230,140', 255) :
                          (item.net_lots < -0.0001) ? ColorToARGB(C'255,110,110', 255) :
                          ColorToARGB(clrSilver, 255);
         g_canvas.TextOut(14, y, row_txt, txt_col);

         g_canvas.LineVertical(bar_center_x, y, y + 14, ColorToARGB(clrGray, 255));
         int bar_w = (int)MathRound((MathAbs(item.net_lots) / max_abs) * max_bar_w);
         if(item.net_lots > 0.0)
            g_canvas.FillRectangle(bar_center_x + 1, y + 2, bar_center_x + 1 + bar_w, y + 12, ColorToARGB(C'60,200,120', 220));
         else if(item.net_lots < 0.0)
            g_canvas.FillRectangle(bar_center_x - bar_w, y + 2, bar_center_x - 1, y + 12, ColorToARGB(C'235,85,85', 220));

         y += 24;
        }
     }

   g_canvas.LineHorizontal(10, g_width - 10, y + 4, ColorToARGB(C'65,75,95', 255));
   y += 12;

   g_canvas.FontSet("Consolas", 11, FW_BOLD);
   string sim_title = StringFormat("2. WHAT-IF MARGIN SIMULATOR (%s %.2f LOTS)", _Symbol, InpSimLots);
   g_canvas.TextOut(12, y, sim_title, ColorToARGB(C'255,205,110', 255));
   y += 20;

   g_canvas.FontSet("Consolas", 11, FW_NORMAL);
   if(ok_buy && ok_sell)
     {
      string hedge_rule = sim_buy.use_larger_leg ? "Larger-Leg Rule" :
                          StringFormat("Hedged Spec: %.1f", SymbolInfoDouble(_Symbol, SYMBOL_MARGIN_HEDGED));
      g_canvas.TextOut(14, y, "Broker Hedge Rule : " + hedge_rule, ColorToARGB(C'190,205,225', 255));
      y += 18;

      string buy_txt = StringFormat("If BUY  %.2f -> Delta: %+7.2f | Lvl: %6.1f%% | SO Buf: %.1f",
                                    InpSimLots, sim_buy.margin_delta, sim_buy.projected_margin_level, sim_buy.stop_out_buffer_money);
      string sell_txt = StringFormat("If SELL %.2f -> Delta: %+7.2f | Lvl: %6.1f%% | SO Buf: %.1f",
                                     InpSimLots, sim_sell.margin_delta, sim_sell.projected_margin_level, sim_sell.stop_out_buffer_money);

      uint buy_col  = sim_buy.is_hedged_pair  ? ColorToARGB(C'110,220,255', 255) : ColorToARGB(clrWhite, 255);
      uint sell_col = sim_sell.is_hedged_pair ? ColorToARGB(C'110,220,255', 255) : ColorToARGB(clrWhite, 255);

      g_canvas.TextOut(14, y, buy_txt, buy_col);
      y += 18;
      g_canvas.TextOut(14, y, sell_txt, sell_col);
     }

   g_canvas.Update(true);
  }
//+------------------------------------------------------------------+
//+------------------------------------------------------------------+
//| SpreadPercentileMonitor.mq5                                      |
//| Displays the current spread percentile in real time              |
//| Educational CodeBase project                                     |
//+------------------------------------------------------------------+
#property strict
#property indicator_chart_window
//+------------------------------------------------------------------+
//| Input parameters                                                 |
//+------------------------------------------------------------------+
input int InpSpreadWindow = 100;
//+------------------------------------------------------------------+
//| Global data                                                      |
//+------------------------------------------------------------------+
double m_spread_history[];
int    m_spread_samples = 0;
//+------------------------------------------------------------------+
//| Update spread history                                            |
//+------------------------------------------------------------------+
void UpdateSpreadHistory()
  {
   double current_spread =
      (double)SymbolInfoInteger(
         _Symbol,
         SYMBOL_SPREAD
      );

   if(m_spread_samples < InpSpreadWindow)
     {
      m_spread_history[m_spread_samples] =
         current_spread;

      m_spread_samples++;
     }
   else
     {
      for(int i=0;
          i<InpSpreadWindow-1;
          i++)
        {
         m_spread_history[i] =
            m_spread_history[i+1];
        }

      m_spread_history[
      InpSpreadWindow-1
      ] = current_spread;
     }
  }
//+------------------------------------------------------------------+
//| Calculate spread percentile                                      |
//+------------------------------------------------------------------+
double CalculateSpreadPercentile()
  {
   if(
      m_spread_samples
      <
      (
         InpSpreadWindow / 2
      )
   )
     {
      return(50.0);
     }


   double current_spread =
      m_spread_history[
       m_spread_samples - 1
    ];

   int count = 0;

   for(int i = 0;
       i < m_spread_samples;
       i++)
     {
      if(
         m_spread_history[i]
         <= current_spread
      )
        {
         count++;
        }
     }

   return(
            (
               (double)count /
               (double)m_spread_samples
            ) * 100.0
         );
  }
//+------------------------------------------------------------------+
//| Spread status text                                               |
//+------------------------------------------------------------------+
string GetSpreadStatus(
   double percentile
)
  {
   if(percentile < 40.0)
      return("LOW COST");

   if(percentile < 70.0)
      return("NORMAL");

   return("EXPENSIVE");
  }
//+------------------------------------------------------------------+
//| Create chart label                                               |
//+------------------------------------------------------------------+
void CreateLabel(
   string name,
   int y_distance
)
  {
   ObjectCreate(
      0,
      name,
      OBJ_LABEL,
      0,
      0,
      0
   );

   ObjectSetInteger(
      0,
      name,
      OBJPROP_CORNER,
      CORNER_LEFT_UPPER
   );

   ObjectSetInteger(
      0,
      name,
      OBJPROP_XDISTANCE,
      10
   );

   ObjectSetInteger(
      0,
      name,
      OBJPROP_YDISTANCE,
      y_distance
   );

   ObjectSetInteger(
      0,
      name,
      OBJPROP_COLOR,
      clrWhite
   );

   ObjectSetInteger(
      0,
      name,
      OBJPROP_FONTSIZE,
      12
   );
  }
// Number of spread observations stored
//+------------------------------------------------------------------+
//| Indicator initialization                                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   ArrayResize(
      m_spread_history,
      InpSpreadWindow
   );

   ArrayInitialize(
      m_spread_history,
      0.0
   );

   EventSetTimer(1);

//--- Title
   CreateLabel(
      "SPREAD_HEADER",
      20
   );

   ObjectSetString(
      0,
      "SPREAD_HEADER",
      OBJPROP_TEXT,
      "Spread Percentile Monitor"
   );

//--- Version
   CreateLabel(
      "VERSION_LABEL",
      40
   );

   ObjectSetString(
      0,
      "VERSION_LABEL",
      OBJPROP_TEXT,
      "Version 1.0"
   );

//--- Data fields
   CreateLabel(
      "SPREAD_VALUE",
      75
   );

   CreateLabel(
      "PERCENTILE_VALUE",
      95
   );

   CreateLabel(
      "STATUS_VALUE",
      115
   );


   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Deinitialization                                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
  }
//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(const int32_t rates_total,
                const int32_t prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int32_t &spread[])

  {
//+------------------------------------------------------------------+
//| Deinitialization                                                 |
//+------------------------------------------------------------------+

//---

//--- return value of prev_calculated for next call
   return(rates_total);
  }
//+------------------------------------------------------------------+
//| Timer function                                                   |
//+------------------------------------------------------------------+
void OnTimer()
  {
   UpdateSpreadHistory();

   UpdatePanel();
  }
//+------------------------------------------------------------------+
//| Update panel                                                     |
//+------------------------------------------------------------------+
void UpdatePanel()
  {
   double percentile =
      CalculateSpreadPercentile();

   string status =
      GetSpreadStatus(
         percentile
      );

   double current_spread =
      (double)SymbolInfoInteger(
         _Symbol,
         SYMBOL_SPREAD
      );

   color status_color =
      clrLime;

   if(percentile >= 40.0)
      status_color = clrGold;

   if(percentile >= 70.0)
      status_color = clrRed;

   ObjectSetString(
      0,
      "SPREAD_VALUE",
      OBJPROP_TEXT,
      "Spread : " +
      DoubleToString(
         current_spread,
         0
      )
   );

   ObjectSetString(
      0,
      "PERCENTILE_VALUE",
      OBJPROP_TEXT,
      "Percentile : " +
      DoubleToString(
         percentile,
         1
      ) +
      "%"
   );

   ObjectSetString(
      0,
      "STATUS_VALUE",
      OBJPROP_TEXT,
      "Status : " +
      status
   );

   ObjectSetInteger(
      0,
      "STATUS_VALUE",
      OBJPROP_COLOR,
      status_color
   );
   ObjectSetString(
      0,
      "SPREAD_HEADER",
      OBJPROP_TEXT,
      "Spread Percentile Monitor"
   );
  }
//+------------------------------------------------------------------+

#property indicator_chart_window
#property indicator_plots 0

int OnInit()
{
   ChartSetInteger(0, CHART_EVENT_MOUSE_WHEEL, true);
   return INIT_SUCCEEDED;
}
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
  return(rates_total);
}
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
{
if(id == CHARTEVENT_MOUSE_WHEEL)
   {
      int zoom = (int)ChartGetInteger(0, CHART_SCALE);

      if(dparam > 0)
         zoom = MathMin(zoom + 1, 5);
      else
         zoom = MathMax(zoom - 1, 0);

      ChartSetInteger(0, CHART_SCALE, zoom);
      ChartRedraw();
   }
}
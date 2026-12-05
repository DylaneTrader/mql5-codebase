#property version "1.00"
#property indicator_chart_window
#property indicator_plots 0
#property indicator_buffers 0

#ifndef CLOSED_BAR_GATE_MQH
#define CLOSED_BAR_GATE_MQH

// One instance per symbol, timeframe and signal family.
// Call only after the signal's inputs are ready, using a CLOSED candle's time.
class CClosedBarGate
  {
private:
   datetime          m_last;
public:
   void              Reset() { m_last = 0; }

   bool              Accept(const datetime bar_time, const bool signal, const bool enabled)
     {
      if(bar_time <= 0)
         return false;
      if(m_last == 0)
        {
         m_last = bar_time; // Seed on attachment; do not replay history.
         return false;
        }
      if(bar_time <= m_last)
         return false;
      m_last = bar_time; // Consume even if disabled or there is no signal.
      return signal && enabled;
     }
  };

#endif

input bool InpWriteJournal = true;
input bool InpPopup = false;
CClosedBarGate UpGate;
CClosedBarGate DownGate;

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
int OnInit()
  {
   UpGate.Reset();
   DownGate.Reset();
   IndicatorSetString(INDICATOR_SHORTNAME, "Closed-bar alert example");
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
//|                                                                  |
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
   if(rates_total < 3)
      return 0;
   ArraySetAsSeries(time, true);
   ArraySetAsSeries(open, true);
   ArraySetAsSeries(close, true);

   const bool up = close[1] > open[1] && close[2] <= open[2];
   const bool down = close[1] < open[1] && close[2] >= open[2];
   const bool enabled = InpWriteJournal || InpPopup;
// Always observe both families, even when their signal is false.
   if(UpGate.Accept(time[1], up, enabled))
      Emit("UP", time[1]);
   if(DownGate.Accept(time[1], down, enabled))
      Emit("DOWN", time[1]);
   return rates_total;
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void Emit(const string side, const datetime bar_time)
  {
   const string message = StringFormat("%s %s %s closed bar %s", _Symbol,
                                       EnumToString(_Period), side, TimeToString(bar_time, TIME_DATE|TIME_MINUTES));
   if(InpWriteJournal)
      Print(message);
   if(InpPopup)
      Alert(message);
  }
//+------------------------------------------------------------------+

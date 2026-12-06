//+------------------------------------------------------------------+
//| LondonBreakout.mq5                                               |
//| Asian session range, breakout arrows, SL/TP levels, alerts.      |
//| Session hours are set in server time offset from UTC.           |
//| Educational tool, not a profit guarantee.                        |
//+------------------------------------------------------------------+
#property copyright "London Breakout indicator"
#property version   "1.00"
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots   2
#property indicator_label1  "Buy"
#property indicator_type1   DRAW_ARROW
#property indicator_color1  clrLime
#property indicator_width1  2
#property indicator_label2  "Sell"
#property indicator_type2   DRAW_ARROW
#property indicator_color2  clrRed
#property indicator_width2  2

input int    InpServerUtcOffset = 3;     // Broker server time minus UTC, hours
input int    InpRangeStartUtc   = 0;     // Asian range start, UTC hour
input int    InpRangeEndUtc     = 7;     // Asian range end (exclusive), UTC hour
input int    InpTradeEndUtc     = 11;    // Breakout window end (exclusive), UTC hour
input double InpBufferPct       = 10.0;  // Breakout buffer, % of range
input double InpTpMult          = 1.5;   // Target = range x
input bool   InpStopOpposite    = false; // Stop at opposite side (else range middle)
input bool   InpOneSignal       = true;  // Only one signal per day
input bool   InpAlerts          = true;  // Popup + push alerts
input color  InpBoxColor        = clrSteelBlue;

//--- indicator buffers and globals
double BuyBuf[], SellBuf[];
string Prefix = "LBO_";
datetime LastAlertBar = 0;

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   SetIndexBuffer(0, BuyBuf, INDICATOR_DATA);
   SetIndexBuffer(1, SellBuf, INDICATOR_DATA);
   PlotIndexSetInteger(0, PLOT_ARROW, 233);
   PlotIndexSetInteger(1, PLOT_ARROW, 234);
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   if(_Period > PERIOD_H1)
      Print("LondonBreakout: use M1-H1 timeframes");
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization: remove drawn objects          |
//+------------------------------------------------------------------+
void OnDeinit(const int reason) { ObjectsDeleteAll(0, Prefix); }

//+------------------------------------------------------------------+
//| Hour of the bar in UTC                                           |
//+------------------------------------------------------------------+
int UtcHour(datetime t)
  {
   MqlDateTime d;
   TimeToStruct(t - InpServerUtcOffset * 3600, d);
   return d.hour;
  }

//+------------------------------------------------------------------+
//| Start of the bar's UTC day                                       |
//+------------------------------------------------------------------+
datetime UtcDay(datetime t)
  {
   datetime u = t - InpServerUtcOffset * 3600;
   return u - (u % 86400);
  }

//+------------------------------------------------------------------+
//| Draw or move a horizontal level segment                          |
//+------------------------------------------------------------------+
void DrawLine(string name, datetime t1, datetime t2, double p, color c)
  {
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_TREND, 0, t1, p, t2, p);
   ObjectSetInteger(0, name, OBJPROP_TIME, 0, t1);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 0, p);
   ObjectSetInteger(0, name, OBJPROP_TIME, 1, t2);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 1, p);
   ObjectSetInteger(0, name, OBJPROP_COLOR, c);
   ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_DASH);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
  }

//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[],
                const double &open[], const double &high[], const double &low[], const double &close[],
                const long &tick_volume[], const long &volume[], const int &spread[])
  {
   ArraySetAsSeries(time, false);
   ArraySetAsSeries(high, false);
   ArraySetAsSeries(low, false);
   ArraySetAsSeries(close, false);
   ArraySetAsSeries(BuyBuf, false);
   ArraySetAsSeries(SellBuf, false);

   if(prev_calculated == 0)
     {
      BuyBuf[0] = EMPTY_VALUE;
      SellBuf[0] = EMPTY_VALUE;
     }
   int start = prev_calculated > 1 ? prev_calculated - 1 : 1;
// Recalculate from the start of the current UTC day so day state is consistent.
   while(start > 1 && UtcDay(time[start - 1]) == UtcDay(time[start]))
      start--;

   double hi = 0, lo = 0;
   bool done = false;
   datetime day = 0, rangeT1 = 0;
   for(int i = start; i < rates_total; i++)
     {
      BuyBuf[i] = EMPTY_VALUE;
      SellBuf[i] = EMPTY_VALUE;
      datetime d = UtcDay(time[i]);
      int h = UtcHour(time[i]);
      if(d != day)
        {
         day = d;
         hi = 0;
         lo = 0;
         done = false;
         rangeT1 = 0;
        }

      //--- Asian session: extend the range and its box
      if(h >= InpRangeStartUtc && h < InpRangeEndUtc)
        {
         if(hi == 0)
           {
            hi = high[i];
            lo = low[i];
            rangeT1 = time[i];
           }
         hi = MathMax(hi, high[i]);
         lo = MathMin(lo, low[i]);
         string bn = Prefix + "box_" + TimeToString(d, TIME_DATE);
         if(ObjectFind(0, bn) < 0)
            ObjectCreate(0, bn, OBJ_RECTANGLE, 0, rangeT1, hi, time[i], lo);
         ObjectSetInteger(0, bn, OBJPROP_TIME, 1, time[i]);
         ObjectSetDouble(0, bn, OBJPROP_PRICE, 0, hi);
         ObjectSetDouble(0, bn, OBJPROP_PRICE, 1, lo);
         ObjectSetInteger(0, bn, OBJPROP_COLOR, InpBoxColor);
         ObjectSetInteger(0, bn, OBJPROP_FILL, true);
         ObjectSetInteger(0, bn, OBJPROP_BACK, true);
         continue;
        }
      if(hi == 0 || h < InpRangeEndUtc || h >= InpTradeEndUtc || (InpOneSignal && done))
         continue;
      if(i == rates_total - 1)
         continue;  // signals only on closed bars

      //--- breakout window: check the close against the buffered range
      double rng = hi - lo;
      if(rng <= 0)
         continue;
      double up = hi + rng * InpBufferPct / 100.0, dn = lo - rng * InpBufferPct / 100.0;
      bool buy = close[i] > up, sell = close[i] < dn;
      if(!buy && !sell)
         continue;

      //--- signal: arrow, stop and target levels, alert
      done = true;
      double sl = InpStopOpposite ? (buy ? lo : hi) : (hi + lo) / 2.0;
      double tp = buy ? close[i] + InpTpMult * rng : close[i] - InpTpMult * rng;
      if(buy)
         BuyBuf[i] = low[i];
      else
         SellBuf[i] = high[i];
      datetime t2 = time[i] + 60 * 60 * 4;
      string tag = TimeToString(d, TIME_DATE);
      DrawLine(Prefix + "sl_" + tag, time[i], t2, sl, clrRed);
      DrawLine(Prefix + "tp_" + tag, time[i], t2, tp, clrLime);

      if(InpAlerts && i == rates_total - 2 && time[i] != LastAlertBar)
        {
         LastAlertBar = time[i];
         string msg = StringFormat("London Breakout %s %s at %s, SL %s, TP %s", buy ? "BUY" : "SELL", _Symbol,
                                   DoubleToString(close[i], _Digits), DoubleToString(sl, _Digits), DoubleToString(tp, _Digits));
         Alert(msg);
         SendNotification(msg);
        }
     }
   return rates_total;
  }
//+------------------------------------------------------------------+

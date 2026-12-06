// Candle Timer
// Time left on the current bar, the live spread and the time to the next
// server midnight (when brokers roll positions over and charge swap).

#property copyright   "Copyright 2026, DuoFX"
#property link        "https://www.mql5.com/en/users/dragos27"
#property version     "1.00"
#property description "Countdown to the bar close, live spread and time to the next server midnight (swap)."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input ENUM_BASE_CORNER Corner      = CORNER_RIGHT_LOWER; // Corner
input int              FontSize    = 10;                 // Font size
input color            TextColor   = clrSilver;          // Text colour
input color            UrgentColor = clrOrange;          // Countdown colour near the bar close
input bool             ShowSpread  = true;               // Show spread

#define PREFIX "CandleTimer_"

int OnInit()
{
   EventSetTimer(1);
   Update();
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   EventKillTimer();
   ObjectsDeleteAll(0, PREFIX);
   ChartRedraw();
}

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
   Update();
   return rates_total;
}

void OnTimer()
{
   Update();
}

string Clock(int secs)
{
   if(secs < 0)
      secs = 0;
   int d = secs / 86400, h = secs % 86400 / 3600, m = secs % 3600 / 60, s = secs % 60;
   if(d > 0)
      return StringFormat("%dd %02d:%02d:%02d", d, h, m, s);
   if(h > 0)
      return StringFormat("%d:%02d:%02d", h, m, s);
   return StringFormat("%02d:%02d", m, s);
}

datetime BarClose(datetime now)
{
   int period = PeriodSeconds();
   // m1 up to d1 bars all start on a server midnight boundary so the clock is enough
   if(period <= 86400)
      return now - now % period + period;

   datetime barOpen = iTime(_Symbol, _Period, 0);
   if(_Period != PERIOD_MN1)
      return barOpen + period;
   // months arent all 30 days
   MqlDateTime t;
   TimeToStruct(barOpen, t);
   t.mon++;
   if(t.mon > 12)
     {
      t.mon = 1;
      t.year++;
     }
   return StructToTime(t);
}

void SetLine(int row, int rows, string text, color clr)
{
   string name = PREFIX + IntegerToString(row);
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
     }

   bool right = (Corner == CORNER_RIGHT_UPPER || Corner == CORNER_RIGHT_LOWER);
   bool lower = (Corner == CORNER_LEFT_LOWER || Corner == CORNER_RIGHT_LOWER);
   ENUM_ANCHOR_POINT anchor = right ? (lower ? ANCHOR_RIGHT_LOWER : ANCHOR_RIGHT_UPPER)
                                    : (lower ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER);
   int step = (int)MathRound(FontSize * 1.8);
   // bottom corners stack upwards, keep the same reading order
   int y = 10 + (lower ? rows - 1 - row : row) * step;

   ObjectSetInteger(0, name, OBJPROP_CORNER, Corner);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, 10);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, FontSize);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
}

void Update()
{
   // TimeTradeServer keeps ticking when no quotes come in, TimeCurrent doesnt
   datetime now = TimeTradeServer();
   datetime lastTick = TimeCurrent();
   int left = (int)(BarClose(now) - now);
   int rows = ShowSpread ? 3 : 2;
   int row = 0;

   // weekend or a dead feed, a countdown would just loop
   if(now - lastTick > 300)
      SetLine(row++, rows, "No ticks since " + TimeToString(lastTick, TIME_DATE | TIME_MINUTES), TextColor);
   else
      SetLine(row++, rows, "Bar closes in " + Clock(left),
              left <= PeriodSeconds() / 10 ? UrgentColor : TextColor);

   if(ShowSpread)
     {
      double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
      double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
      int pts = (int)MathRound((ask - bid) / _Point);
      SetLine(row++, rows, "Spread " + IntegerToString(pts) + " pts", TextColor);
     }

   MqlDateTime t;
   TimeToStruct(now, t);
   string swap = "Swap in " + Clock(86400 - (int)(now % 86400));
   if(t.day_of_week == (int)SymbolInfoInteger(_Symbol, SYMBOL_SWAP_ROLLOVER3DAYS))
      swap += " (x3)";
   SetLine(row++, rows, swap, TextColor);

   ChartRedraw();
}

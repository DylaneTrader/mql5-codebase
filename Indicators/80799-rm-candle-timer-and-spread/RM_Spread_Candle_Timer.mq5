//+------------------------------------------------------------------+
//|                                     RM Spread Candle Timer.mq5    |
//|                                     © 2026 RM Trading Lab         |
//|                https://www.mql5.com/en/users/rmtradinglab/seller  |
//+------------------------------------------------------------------+
//| Shows the current spread and the time left until the bar closes   |
//| in a corner of the chart.                                         |
//| - Spread in points or pips, with a warning color above a limit.   |
//| - Countdown works on every timeframe, M1 to MN1, and keeps        |
//|   running between ticks (timer based, server time).               |
//| - No buffers, no plots: two text labels only.                     |
//+------------------------------------------------------------------+
#property copyright   "© 2026 RM Trading Lab"
#property link        "https://www.mql5.com/en/users/rmtradinglab/seller"
#property version     "1.01"
#property description "Current spread and time left until the bar closes, in a corner of the chart."
#property description "Warning color when the spread is above a chosen limit."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//--- Unit of the spread text
enum ENUM_SPREAD_UNIT
  {
   SPREAD_UNIT_AUTO   = 0, // Auto (pips on 3 / 5 digit symbols)
   SPREAD_UNIT_POINTS = 1, // Points
   SPREAD_UNIT_PIPS   = 2  // Pips (points / 10 on 3 / 5 digit symbols)
  };

//--- Inputs
input group "Display"
input bool             InpShowSpread  = true;              // Show the spread
input bool             InpShowTimer   = true;              // Show the time left of the bar
input ENUM_SPREAD_UNIT InpSpreadUnit  = SPREAD_UNIT_AUTO;  // Spread unit

input group "Spread warning"
input int              InpMaxSpread   = 0;                 // Warning above this spread, in points (0 = off)
input color            InpWarnColor   = clrOrangeRed;      // Warning color

input group "Position and style"
input ENUM_BASE_CORNER InpCorner      = CORNER_RIGHT_LOWER; // Chart corner
input int              InpOffsetX     = 10;                // Horizontal offset, pixels
input int              InpOffsetY     = 20;                // Vertical offset, pixels
input string           InpFont        = "Consolas";        // Font
input int              InpFontSize    = 10;                // Font size
input color            InpTextColor   = clrNONE;           // Text color (None = chart foreground)

//+------------------------------------------------------------------+
//| CSpreadTimer: creates, updates and removes the two labels.        |
//+------------------------------------------------------------------+
class CSpreadTimer
  {
private:
   string            m_prefix;        // object name prefix
   string            m_names[];       // label names, top line first
   string            m_lastText[];    // cache: text shown now
   color             m_lastColor[];   // cache: color shown now
   int               m_spreadLine;    // line index of the spread, -1 = hidden
   int               m_timerLine;     // line index of the timer, -1 = hidden
   color             m_textColor;     // resolved text color
   long              m_offset;        // server time - local PC time, seconds
   bool              m_hasOffset;     // m_offset measured from a tick
   datetime          m_lastServer;    // last TimeCurrent() seen

   void              CreateLabel(const int line, const int count);
   bool              SetLine(const int line, const string text, const color clr);
   string            SpreadText(color &clr) const;
   string            TimerText(void);
   datetime          ServerNow(void);
   datetime          BarCloseTime(const datetime barOpen) const;
   static string     FormatDuration(long seconds);

public:
                     CSpreadTimer(void) : m_prefix("RMCB_ST_"), m_spreadLine(-1), m_timerLine(-1), m_textColor(clrSilver),
                     m_offset(0), m_hasOffset(false), m_lastServer(0) {}
   bool              Init(void);
   void              Deinit(void);
   void              Update(void);
  };

//+------------------------------------------------------------------+
//| Creates the labels and starts the one-second timer.               |
//+------------------------------------------------------------------+
bool CSpreadTimer::Init(void)
  {
   if(InpFontSize < 6 || InpFontSize > 40)
     {
      Print("RM Spread Candle Timer: font size must be 6 to 40.");
      return(false);
     }
   if(InpMaxSpread < 0)
     {
      Print("RM Spread Candle Timer: the spread limit must be 0 or more.");
      return(false);
     }

   m_textColor = (InpTextColor == clrNONE)
                 ? (color)ChartGetInteger(0, CHART_COLOR_FOREGROUND)
                 : InpTextColor;

   int count = 0;
   if(InpShowSpread)
      m_spreadLine = count++;
   if(InpShowTimer)
      m_timerLine = count++;

   ArrayResize(m_names, count);
   ArrayResize(m_lastText, count);
   ArrayResize(m_lastColor, count);
   for(int i = 0; i < count; i++)
     {
      m_names[i]     = m_prefix + IntegerToString(i);
      m_lastText[i]  = "";
      m_lastColor[i] = clrNONE;
      CreateLabel(i, count);
     }

//--- the server time known at start can be old (no ticks for a while):
//--- measure the clock offset only from the next new tick
   m_lastServer = TimeCurrent();

   if(!EventSetTimer(1))
      Print("RM Spread Candle Timer: timer not started, the countdown updates on ticks only.");

   Update();
   return(true);
  }

//+------------------------------------------------------------------+
//| Stops the timer and deletes the labels.                           |
//+------------------------------------------------------------------+
void CSpreadTimer::Deinit(void)
  {
   EventKillTimer();
   ObjectsDeleteAll(0, m_prefix);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Refreshes both lines; redraws the chart only if something changed.|
//+------------------------------------------------------------------+
void CSpreadTimer::Update(void)
  {
   bool changed = false;

   if(m_spreadLine >= 0)
     {
      color clr = m_textColor;
      string text = SpreadText(clr);
      if(SetLine(m_spreadLine, text, clr))
         changed = true;
     }
   if(m_timerLine >= 0 && SetLine(m_timerLine, TimerText(), m_textColor))
      changed = true;

   if(changed)
      ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Creates one label. Lines are stacked from the chosen corner so    |
//| that the spread line is always on top.                            |
//+------------------------------------------------------------------+
void CSpreadTimer::CreateLabel(const int line, const int count)
  {
   const string name = m_names[line];
   const bool lower  = (InpCorner == CORNER_LEFT_LOWER || InpCorner == CORNER_RIGHT_LOWER);
   const bool right  = (InpCorner == CORNER_RIGHT_UPPER || InpCorner == CORNER_RIGHT_LOWER);

//--- line height in pixels from the font size and the screen DPI
   const int dpi        = (int)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   const int lineHeight = (int)MathRound(InpFontSize * dpi / 72.0 * 1.5);
   const int row        = lower ? (count - 1 - line) : line;

   ENUM_ANCHOR_POINT anchor;
   if(lower)
      anchor = right ? ANCHOR_RIGHT_LOWER : ANCHOR_LEFT_LOWER;
   else
      anchor = right ? ANCHOR_RIGHT_UPPER : ANCHOR_LEFT_UPPER;

   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
   ObjectSetInteger(0, name, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, InpOffsetX);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, InpOffsetY + row * lineHeight);
   ObjectSetString(0, name, OBJPROP_FONT, InpFont);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpFontSize);
   ObjectSetInteger(0, name, OBJPROP_COLOR, m_textColor);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   ObjectSetInteger(0, name, OBJPROP_BACK, false);
   ObjectSetString(0, name, OBJPROP_TEXT, " ");
   ObjectSetString(0, name, OBJPROP_TOOLTIP, "\n");
  }

//+------------------------------------------------------------------+
//| Sets the text and color of a line. Returns true if it changed.    |
//+------------------------------------------------------------------+
bool CSpreadTimer::SetLine(const int line, const string text, const color clr)
  {
   const string name = m_names[line];
//--- the label may have been deleted by the user (Ctrl+B, Delete)
   if(ObjectFind(0, name) < 0)
     {
      CreateLabel(line, ArraySize(m_names));
      m_lastText[line]  = "";
      m_lastColor[line] = clrNONE;
     }
   if(text == m_lastText[line] && clr == m_lastColor[line])
      return(false);

   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   m_lastText[line]  = text;
   m_lastColor[line] = clr;
   return(true);
  }

//+------------------------------------------------------------------+
//| Spread text from the current Bid / Ask. Sets the warning color.   |
//+------------------------------------------------------------------+
string CSpreadTimer::SpreadText(color &clr) const
  {
   MqlTick tick;
   if(!SymbolInfoTick(_Symbol, tick) || tick.bid <= 0.0 || tick.ask <= 0.0)
      return("Spread: --");

   const long points = (long)MathRound((tick.ask - tick.bid) / _Point);
   clr = (InpMaxSpread > 0 && points > InpMaxSpread) ? InpWarnColor : m_textColor;

   const bool fiveDigits = (_Digits == 3 || _Digits == 5);
   bool usePips = false;
   if(InpSpreadUnit == SPREAD_UNIT_PIPS)
      usePips = true;
   else
      if(InpSpreadUnit == SPREAD_UNIT_AUTO)
         usePips = fiveDigits;

   if(usePips)
     {
      const double pips = fiveDigits ? points / 10.0 : (double)points;
      return(StringFormat("Spread: %.1f pips", pips));
     }
   return(StringFormat("Spread: %I64d pts", points));
  }

//+------------------------------------------------------------------+
//| Time left until the current bar of the chart timeframe closes.    |
//+------------------------------------------------------------------+
string CSpreadTimer::TimerText(void)
  {
   if(!(bool)TerminalInfoInteger(TERMINAL_CONNECTED) && !MQLInfoInteger(MQL_TESTER))
      return("Bar closes in: no connection");

   const datetime barOpen = iTime(_Symbol, _Period, 0);
   if(barOpen == 0)
      return("Bar closes in: --");

   const long left = (long)(BarCloseTime(barOpen) - ServerNow());
   if(left < 0)
      return("Bar closes in: waiting for ticks");
   return("Bar closes in: " + FormatDuration(left));
  }

//+------------------------------------------------------------------+
//| Current server time that keeps running between ticks.             |
//| TimeCurrent() stops between ticks, and TimeTradeServer() follows  |
//| the PC clock, which can be off by seconds. So the offset between  |
//| the server and the PC clock is measured on every new server time  |
//| and added to TimeLocal().                                         |
//+------------------------------------------------------------------+
datetime CSpreadTimer::ServerNow(void)
  {
   const datetime server = TimeCurrent();
   if(server != m_lastServer)
     {
      m_lastServer = server;
      const long seen = (long)(server - TimeLocal());
      //--- a tick time is never later than the real server time, so keep
      //--- the largest offset seen; accept a smaller one only if the PC
      //--- clock really moved (more than 2 seconds)
      if(!m_hasOffset || seen > m_offset || seen < m_offset - 2)
         m_offset = seen;
      m_hasOffset = true;
     }
   if(!m_hasOffset)
      return(TimeTradeServer());
   return((datetime)(TimeLocal() + m_offset));
  }

//+------------------------------------------------------------------+
//| Close time of a bar. MN1 bars have no fixed length.               |
//+------------------------------------------------------------------+
datetime CSpreadTimer::BarCloseTime(const datetime barOpen) const
  {
   if(_Period != PERIOD_MN1)
      return(barOpen + PeriodSeconds(_Period));

   MqlDateTime t;
   TimeToStruct(barOpen, t);
   t.day  = 1;
   t.hour = 0;
   t.min  = 0;
   t.sec  = 0;
   t.mon++;
   if(t.mon > 12)
     {
      t.mon = 1;
      t.year++;
     }
   return(StructToTime(t));
  }

//+------------------------------------------------------------------+
//| 125 -> "02:05", 3725 -> "01:02:05", 90125 -> "1d 01:02:05".       |
//+------------------------------------------------------------------+
string CSpreadTimer::FormatDuration(long seconds)
  {
   const long days = seconds / 86400;
   seconds %= 86400;
   const long hours = seconds / 3600;
   seconds %= 3600;
   const long minutes = seconds / 60;
   seconds %= 60;

   if(days > 0)
      return(StringFormat("%I64dd %02I64d:%02I64d:%02I64d", days, hours, minutes, seconds));
   if(hours > 0)
      return(StringFormat("%02I64d:%02I64d:%02I64d", hours, minutes, seconds));
   return(StringFormat("%02I64d:%02I64d", minutes, seconds));
  }

//--- the only instance (static, no new / delete needed)
CSpreadTimer g_app;

//+------------------------------------------------------------------+
//| Indicator initialization: the work is done by CSpreadTimer        |
//+------------------------------------------------------------------+
int OnInit(void)
  {
   IndicatorSetString(INDICATOR_SHORTNAME, "RM Spread Candle Timer");
   return(g_app.Init() ? INIT_SUCCEEDED : INIT_PARAMETERS_INCORRECT);
  }

//+------------------------------------------------------------------+
//| Indicator deinitialization: labels and timer removed              |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   g_app.Deinit();
  }

//+------------------------------------------------------------------+
//| Timer: keeps the countdown running between ticks                  |
//+------------------------------------------------------------------+
void OnTimer(void)
  {
   g_app.Update();
  }

//+------------------------------------------------------------------+
//| New tick: refresh the spread and the countdown                    |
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
   g_app.Update();
   return(rates_total);
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//|                                          CandlePatternStats.mq5  |
//|  Candle Pattern Stats: marks bullish / bearish engulfing, bullish|
//|  / bearish pin bar and inside bar on CLOSED bars only (no        |
//|  repainting) and keeps a rolling hit rate for each pattern: the  |
//|  share of the last N resolved cases where price moved X*ATR in   |
//|  the pattern direction before moving Y*ATR against it.          |
//|  The statistics are historical and do not predict anything.      |
//|  Read-only: it never trades.                                     |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Connect Funded - Jefry Rodriguez"
#property version   "1.00"
#property description "Marks engulfing, pin bar and inside bar patterns on closed bars (no repainting) with configurable definitions and an optional EMA trend filter."
#property description "For each pattern it shows, in a small panel, the rolling share of the last N cases where price moved X*ATR in favour before Y*ATR against. Historical statistics only - not a forecast."
#property description "20 buffers (signals, rolling hit rate, sample size) readable with iCustom(). Optional alerts on closed bars. Objects are removed when the indicator is removed."
#property indicator_chart_window
#property indicator_buffers 22
#property indicator_plots   20

//--- Buffer indexes (also the iCustom buffer numbers)
//  0 Bullish engulfing arrow   1 Bearish engulfing arrow
//  2 Bullish pin bar arrow     3 Bearish pin bar arrow
//  4 Inside bar arrow
//  5 Signal bullish engulfing  (1 = pattern on this bar, 0 = none)
//  6 Signal bearish engulfing  (-1 = pattern on this bar, 0 = none)
//  7 Signal bullish pin bar    (1 / 0)
//  8 Signal bearish pin bar    (-1 / 0)
//  9 Signal inside bar         (1 = mother bar bullish, -1 = mother bar bearish, 0 = none)
// 10-14 Rolling hit rate in % (0..100) of the five patterns, same order as 5-9;
//       EMPTY_VALUE while the pattern has no resolved case yet
// 15-19 Number of resolved cases in the rolling sample (0..N), same order
// 20 ATR (calculation), 21 EMA (calculation) - not for external use
#property indicator_label1  "Bullish engulfing"
#property indicator_label2  "Bearish engulfing"
#property indicator_label3  "Bullish pin bar"
#property indicator_label4  "Bearish pin bar"
#property indicator_label5  "Inside bar"
#property indicator_label6  "Signal bull engulfing"
#property indicator_label7  "Signal bear engulfing"
#property indicator_label8  "Signal bull pin bar"
#property indicator_label9  "Signal bear pin bar"
#property indicator_label10 "Signal inside bar"
#property indicator_label11 "Rate bull engulfing %"
#property indicator_label12 "Rate bear engulfing %"
#property indicator_label13 "Rate bull pin bar %"
#property indicator_label14 "Rate bear pin bar %"
#property indicator_label15 "Rate inside bar %"
#property indicator_label16 "N bull engulfing"
#property indicator_label17 "N bear engulfing"
#property indicator_label18 "N bull pin bar"
#property indicator_label19 "N bear pin bar"
#property indicator_label20 "N inside bar"
#property indicator_type1   DRAW_ARROW
#property indicator_type2   DRAW_ARROW
#property indicator_type3   DRAW_ARROW
#property indicator_type4   DRAW_ARROW
#property indicator_type5   DRAW_ARROW
#property indicator_type6   DRAW_NONE
#property indicator_type7   DRAW_NONE
#property indicator_type8   DRAW_NONE
#property indicator_type9   DRAW_NONE
#property indicator_type10  DRAW_NONE
#property indicator_type11  DRAW_NONE
#property indicator_type12  DRAW_NONE
#property indicator_type13  DRAW_NONE
#property indicator_type14  DRAW_NONE
#property indicator_type15  DRAW_NONE
#property indicator_type16  DRAW_NONE
#property indicator_type17  DRAW_NONE
#property indicator_type18  DRAW_NONE
#property indicator_type19  DRAW_NONE
#property indicator_type20  DRAW_NONE
#property indicator_color1  clrGreen
#property indicator_color2  clrRed
#property indicator_color3  clrDodgerBlue
#property indicator_color4  clrOrangeRed
#property indicator_color5  clrDimGray
#property indicator_width1  1
#property indicator_width2  1
#property indicator_width3  1
#property indicator_width4  1
#property indicator_width5  1

//--- Inputs: pattern definitions
input int    InpATRPeriod      = 14;        // ATR period (Wilder)
input double InpMinRangeATR    = 0.5;       // Minimum bar range of the signal bar, in ATR
input int    InpPinWickPct     = 60;        // Pin bar: dominant wick, minimum % of the bar range (50-95)
input int    InpPinBodyPct     = 30;        // Pin bar: body, maximum % of the bar range (1-50)
input bool   InpUseInside      = true;      // Inside bar: enable
input bool   InpUseEngulfing   = true;      // Engulfing: enable
input bool   InpUsePin         = true;      // Pin bar: enable
//--- Inputs: trend filter
input bool   InpTrendFilter    = false;     // EMA trend filter (long only above EMA, short only below)
input int    InpEMAPeriod      = 50;        // EMA period for the trend filter
//--- Inputs: statistics
input double InpTargetATR      = 1.0;       // X: favourable move, in ATR of the signal bar
input double InpStopATR        = 1.0;       // Y: adverse move, in ATR of the signal bar
input int    InpSampleN        = 50;        // N: rolling sample (last N resolved cases per pattern)
input int    InpMaxBars        = 48;        // Bars to wait for X or Y before a case is discarded
//--- Inputs: look
input bool   InpShowPanel      = true;      // Show the statistics panel
input bool   InpPanelBottom    = false;     // Panel at the bottom-left corner (default top-left)
input int    InpOffsetX        = 10;        // Panel X offset (pixels)
input int    InpOffsetY        = 20;        // Panel Y offset (pixels)
input color  InpPanelBg        = clrWhiteSmoke; // Panel background
input color  InpPanelText      = clrBlack;  // Panel text colour
input double InpArrowOffsetATR = 0.25;      // Arrow distance from the bar, in ATR
//--- Inputs: alerts (closed bars only)
input bool   InpAlertPopup     = false;     // Alert: popup window
input bool   InpAlertPush      = false;     // Alert: push notification
input bool   InpAlertSound     = false;     // Alert: sound
input string InpSoundFile      = "alert.wav"; // Alert: sound file

#define NPAT 5
const string PFX = "CPS_";

//--- Buffers
double A0[], A1[], A2[], A3[], A4[];       // arrows
double S0[], S1[], S2[], S3[], S4[];       // signals
double R0[], R1[], R2[], R3[], R4[];       // rolling hit rate
double C0[], C1[], C2[], C3[], C4[];       // sample size
double ATRBuf[], EMABuf[];

const string PAT_NAME[NPAT] = {"Bullish engulfing", "Bearish engulfing", "Bullish pin bar", "Bearish pin bar", "Inside bar"};

//--- Open (unresolved) cases
struct CPSCase
  {
   int    bar;      // bar index of the signal bar
   int    pat;      // pattern 0..4
   int    dir;      // +1 long, -1 short
   double tp;       // favourable level
   double sl;       // adverse level
  };

CPSCase g_open[];
int     g_openN = 0;

//--- Rolling samples per pattern (ring buffer of outcomes)
int     g_ring[];          // NPAT * g_N entries, 1 = hit, 0 = miss
int     g_cnt[NPAT];
int     g_head[NPAT];
int     g_wins[NPAT];
int     g_expired[NPAT];

int      g_N = 50;
int      g_done = 0;        // bars [0, g_done) are fully processed (closed bars only)
datetime g_lastAlertBar = 0;
int      g_rows = 0;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpATRPeriod < 2 || InpEMAPeriod < 2 || InpSampleN < 1 || InpMaxBars < 1 ||
      InpTargetATR <= 0.0 || InpStopATR <= 0.0 || InpMinRangeATR < 0.0 ||
      InpPinWickPct < 50 || InpPinWickPct > 95 || InpPinBodyPct < 1 || InpPinBodyPct > 50)
     {
      Print("CandlePatternStats: invalid input (check ATR/EMA periods, X, Y, N, bars, wick 50-95 %, body 1-50 %).");
      return(INIT_PARAMETERS_INCORRECT);
     }
   g_N = MathMin(InpSampleN, 1000);

   SetIndexBuffer(0,  A0, INDICATOR_DATA);
   SetIndexBuffer(1,  A1, INDICATOR_DATA);
   SetIndexBuffer(2,  A2, INDICATOR_DATA);
   SetIndexBuffer(3,  A3, INDICATOR_DATA);
   SetIndexBuffer(4,  A4, INDICATOR_DATA);
   SetIndexBuffer(5,  S0, INDICATOR_DATA);
   SetIndexBuffer(6,  S1, INDICATOR_DATA);
   SetIndexBuffer(7,  S2, INDICATOR_DATA);
   SetIndexBuffer(8,  S3, INDICATOR_DATA);
   SetIndexBuffer(9,  S4, INDICATOR_DATA);
   SetIndexBuffer(10, R0, INDICATOR_DATA);
   SetIndexBuffer(11, R1, INDICATOR_DATA);
   SetIndexBuffer(12, R2, INDICATOR_DATA);
   SetIndexBuffer(13, R3, INDICATOR_DATA);
   SetIndexBuffer(14, R4, INDICATOR_DATA);
   SetIndexBuffer(15, C0, INDICATOR_DATA);
   SetIndexBuffer(16, C1, INDICATOR_DATA);
   SetIndexBuffer(17, C2, INDICATOR_DATA);
   SetIndexBuffer(18, C3, INDICATOR_DATA);
   SetIndexBuffer(19, C4, INDICATOR_DATA);
   SetIndexBuffer(20, ATRBuf, INDICATOR_CALCULATIONS);
   SetIndexBuffer(21, EMABuf, INDICATOR_CALCULATIONS);

   const int codes[5] = {233, 234, 233, 234, 159};   // Wingdings arrows / dot
   for(int p = 0; p < 20; p++)
      PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, (p < 5 || (p >= 10 && p < 15)) ? EMPTY_VALUE : 0.0);
   for(int p = 0; p < 5; p++)
     {
      PlotIndexSetInteger(p, PLOT_ARROW, codes[p]);
      PlotIndexSetInteger(p, PLOT_DRAW_BEGIN, InpATRPeriod + 1);
     }
   IndicatorSetInteger(INDICATOR_DIGITS, 1);
   IndicatorSetString(INDICATOR_SHORTNAME, "Candle Pattern Stats");

   ObjectsDeleteAll(0, PFX);
   ResetState();
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, PFX);
   ChartRedraw(0);
  }

void ResetState()
  {
   ArrayResize(g_ring, NPAT * g_N);
   ArrayInitialize(g_ring, 0);
   ArrayResize(g_open, 0);
   g_openN = 0;
   for(int p = 0; p < NPAT; p++)
     {
      g_cnt[p] = 0; g_head[p] = 0; g_wins[p] = 0; g_expired[p] = 0;
     }
   g_done = 0;
   g_lastAlertBar = 0;
  }

//+------------------------------------------------------------------+
//| Buffer access by pattern                                         |
//+------------------------------------------------------------------+
void SetSignal(const int p, const int i, const double v)
  {
   switch(p)
     {
      case 0: S0[i] = v; break;
      case 1: S1[i] = v; break;
      case 2: S2[i] = v; break;
      case 3: S3[i] = v; break;
      default: S4[i] = v; break;
     }
  }

double GetSignal(const int p, const int i)
  {
   switch(p)
     {
      case 0: return(S0[i]);
      case 1: return(S1[i]);
      case 2: return(S2[i]);
      case 3: return(S3[i]);
     }
   return(S4[i]);
  }

void SetArrow(const int p, const int i, const double v)
  {
   switch(p)
     {
      case 0: A0[i] = v; break;
      case 1: A1[i] = v; break;
      case 2: A2[i] = v; break;
      case 3: A3[i] = v; break;
      default: A4[i] = v; break;
     }
  }

void SetStats(const int p, const int i)
  {
   const double rate = (g_cnt[p] > 0) ? 100.0 * g_wins[p] / g_cnt[p] : EMPTY_VALUE;
   const double n = g_cnt[p];
   switch(p)
     {
      case 0: R0[i] = rate; C0[i] = n; break;
      case 1: R1[i] = rate; C1[i] = n; break;
      case 2: R2[i] = rate; C2[i] = n; break;
      case 3: R3[i] = rate; C3[i] = n; break;
      default: R4[i] = rate; C4[i] = n; break;
     }
  }

//+------------------------------------------------------------------+
//| Rolling sample                                                   |
//+------------------------------------------------------------------+
void PushOutcome(const int p, const int hit)
  {
   const int idx = p * g_N + g_head[p];
   if(g_cnt[p] == g_N)
      g_wins[p] -= g_ring[idx];
   else
      g_cnt[p]++;
   g_ring[idx] = hit;
   g_wins[p] += hit;
   g_head[p] = (g_head[p] + 1) % g_N;
  }

//--- Resolve the open cases with bar i (cases created on earlier bars only).
//--- If TP and SL are both reached inside the same bar the case is a miss
//--- (conservative: the order inside the bar is unknown).
void ResolveOpen(const int i, const double hi, const double lo)
  {
   int w = 0;                                  // stable compaction: cases resolve in signal order
   for(int k = 0; k < g_openN; k++)
     {
      const CPSCase c = g_open[k];
      bool hitTP, hitSL;
      if(c.dir > 0)
        { hitTP = (hi >= c.tp); hitSL = (lo <= c.sl); }
      else
        { hitTP = (lo <= c.tp); hitSL = (hi >= c.sl); }
      if(hitSL)
         PushOutcome(c.pat, 0);
      else
         if(hitTP)
            PushOutcome(c.pat, 1);
         else
            if(i - c.bar >= InpMaxBars)
               g_expired[c.pat]++;
            else
               g_open[w++] = c;                // still open
     }
   g_openN = w;
  }
void AddCase(const int bar, const int p, const int dir, const double entry, const double atr)
  {
   if(ArraySize(g_open) <= g_openN)
      ArrayResize(g_open, g_openN + 64);
   g_open[g_openN].bar = bar;
   g_open[g_openN].pat = p;
   g_open[g_openN].dir = dir;
   g_open[g_openN].tp = entry + dir * InpTargetATR * atr;
   g_open[g_openN].sl = entry - dir * InpStopATR * atr;
   g_openN++;
  }

//+------------------------------------------------------------------+
//| Process one CLOSED bar                                           |
//+------------------------------------------------------------------+
void ProcessBar(const int i, const datetime &time[], const double &open[], const double &high[],
                const double &low[], const double &close[])
  {
   //--- defaults for this bar
   A0[i] = A1[i] = A2[i] = A3[i] = A4[i] = EMPTY_VALUE;
   for(int p = 0; p < NPAT; p++)
      SetSignal(p, i, 0.0);

   //--- indicators (Wilder ATR, EMA)
   if(i == 0)
     {
      EMABuf[0] = close[0];
      ATRBuf[0] = EMPTY_VALUE;
     }
   else
     {
      const double a = 2.0 / (InpEMAPeriod + 1.0);
      EMABuf[i] = a * close[i] + (1.0 - a) * EMABuf[i - 1];
      const double tr = MathMax(high[i] - low[i], MathMax(MathAbs(high[i] - close[i - 1]), MathAbs(low[i] - close[i - 1])));
      if(i < InpATRPeriod)
         ATRBuf[i] = EMPTY_VALUE;
      else
         if(i == InpATRPeriod)
           {
            double s = 0.0;
            for(int k = 1; k <= InpATRPeriod; k++)
               s += MathMax(high[k] - low[k], MathMax(MathAbs(high[k] - close[k - 1]), MathAbs(low[k] - close[k - 1])));
            ATRBuf[i] = s / InpATRPeriod;
           }
         else
            ATRBuf[i] = (ATRBuf[i - 1] * (InpATRPeriod - 1) + tr) / InpATRPeriod;
     }

   //--- outcomes of earlier cases
   ResolveOpen(i, high[i], low[i]);

   //--- detection
   const double atr = ATRBuf[i];
   const bool   ready = (i >= 1 && atr != EMPTY_VALUE && atr > 0.0 && (!InpTrendFilter || i >= InpEMAPeriod));
   if(ready)
     {
      const double o = open[i], h = high[i], l = low[i], c = close[i];
      const double po = open[i - 1], ph = high[i - 1], pl = low[i - 1], pc = close[i - 1];
      const double minRange = InpMinRangeATR * atr;
      const bool upOK = !InpTrendFilter || c > EMABuf[i];
      const bool dnOK = !InpTrendFilter || c < EMABuf[i];
      const double off = InpArrowOffsetATR * atr;

      //--- engulfing
      if(InpUseEngulfing && (h - l) >= minRange)
        {
         const double body = MathAbs(c - o), pbody = MathAbs(pc - po);
         if(upOK && pc < po && c > o && o <= pc && c >= po && body > pbody)
           {
            A0[i] = l - off;
            S0[i] = 1.0;
            AddCase(i, 0, +1, c, atr);
           }
         if(dnOK && pc > po && c < o && o >= pc && c <= po && body > pbody)
           {
            A1[i] = h + off;
            S1[i] = -1.0;
            AddCase(i, 1, -1, c, atr);
           }
        }

      //--- pin bar
      const double range = h - l;
      if(InpUsePin && range >= minRange && range > 0.0)
        {
         const double body = MathAbs(c - o);
         const double upperW = h - MathMax(o, c);
         const double lowerW = MathMin(o, c) - l;
         // eps: a wick or body exactly on the % limit always counts as inside the limit
         // (without it, rounding noise in the stored prices decides those cases at random)
         const double eps = _Point * 0.001;
         const bool bodyOK = (body <= range * InpPinBodyPct / 100.0 + eps);
         const bool bull = bodyOK && (lowerW >= range * InpPinWickPct / 100.0 - eps);
         const bool bear = bodyOK && (upperW >= range * InpPinWickPct / 100.0 - eps);
         if(bull && !bear && upOK)
           {
            A2[i] = l - off * 2.0;
            S2[i] = 1.0;
            AddCase(i, 2, +1, c, atr);
           }
         if(bear && !bull && dnOK)
           {
            A3[i] = h + off * 2.0;
            S3[i] = -1.0;
            AddCase(i, 3, -1, c, atr);
           }
        }

      //--- inside bar (direction = direction of the mother bar)
      if(InpUseInside && h < ph && l > pl && (ph - pl) >= minRange && pc != po)
        {
         const int dir = (pc > po) ? +1 : -1;
         if((dir > 0 && upOK) || (dir < 0 && dnOK))
           {
            A4[i] = (dir > 0) ? l - off * 3.0 : h + off * 3.0;
            S4[i] = dir;
            AddCase(i, 4, dir, c, atr);
           }
        }
     }

   //--- rolling statistics as known at the close of this bar
   for(int p = 0; p < NPAT; p++)
      SetStats(p, i);
  }

//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[],
                const double &open[], const double &high[], const double &low[],
                const double &close[], const long &tick_volume[], const long &volume[],
                const int &spread[])
  {
   if(rates_total < InpATRPeriod + 3)
      return(0);
   const int lastClosed = rates_total - 2;

   if(prev_calculated == 0 || g_done > lastClosed + 1)
     {
      ResetState();
      ObjectsDeleteAll(0, PFX);
     }

   const int firstNew = g_done;
   for(int i = g_done; i <= lastClosed; i++)
      ProcessBar(i, time, open, high, low, close);
   g_done = lastClosed + 1;

   //--- forming bar: no pattern, statistics repeated from the last closed bar
   const int f = rates_total - 1;
   A0[f] = A1[f] = A2[f] = A3[f] = A4[f] = EMPTY_VALUE;
   for(int p = 0; p < NPAT; p++)
      SetSignal(p, f, 0.0);
   ATRBuf[f] = ATRBuf[lastClosed];
   EMABuf[f] = EMABuf[lastClosed];
   for(int p = 0; p < NPAT; p++)
      SetStats(p, f);

   CheckAlerts(rates_total, time, close);
   if(InpShowPanel && (firstNew <= lastClosed || ObjectFind(0, PFX + "bg") < 0))
      DrawPanel();
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Alerts: closed bars only, each bar once, none for history        |
//+------------------------------------------------------------------+
void CheckAlerts(const int rates_total, const datetime &time[], const double &close[])
  {
   const int last = rates_total - 2;
   if(g_lastAlertBar == 0)
     {
      g_lastAlertBar = time[last];            // no alerts for history
      return;
     }
   int first = last;
   while(first > 0 && time[first - 1] > g_lastAlertBar)
      first--;
   if(time[first] <= g_lastAlertBar)
      first++;
   for(int i = first; i <= last; i++)
      for(int p = 0; p < NPAT; p++)
        {
         if(GetSignal(p, i) == 0.0)
            continue;
         if(InpAlertPopup || InpAlertPush || InpAlertSound)
            SendAlert(p, i, time[i]);
        }
   g_lastAlertBar = time[last];
  }

void SendAlert(const int p, const int i, const datetime barTime)
  {
   string st = "no resolved cases yet";
   if(g_cnt[p] > 0)
      st = StringFormat("rolling hit rate %.1f%% over %d cases (historical)", 100.0 * g_wins[p] / g_cnt[p], g_cnt[p]);
   string name = PAT_NAME[p];
   if(p == 4)
      name += (GetSignal(p, i) > 0.0) ? " (bullish mother bar)" : " (bearish mother bar)";
   const string msg = StringFormat("%s %s: %s on bar %s - %s", _Symbol, StringSubstr(EnumToString(_Period), 7),
                                   name, TimeToString(barTime, TIME_DATE | TIME_MINUTES), st);
   if(InpAlertPopup)
      Alert(msg);
   else
      Print(msg);
   if(InpAlertPush && !MQLInfoInteger(MQL_TESTER))
      SendNotification(msg);
   if(InpAlertSound && !MQLInfoInteger(MQL_TESTER))
      PlaySound(InpSoundFile);
  }

//+------------------------------------------------------------------+
//| Panel                                                            |
//+------------------------------------------------------------------+
void PutLabel(const string name, const int row, const string text, const bool bold)
  {
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 9);
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
     }
   ObjectSetInteger(0, name, OBJPROP_CORNER, InpPanelBottom ? CORNER_LEFT_LOWER : CORNER_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, InpPanelBottom ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER);
   const bool lower = InpPanelBottom;
   const int y = lower ? InpOffsetY + (g_rows - 1 - row) * 15 + 6 : InpOffsetY + row * 15 + 6;
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, InpOffsetX + 8);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_COLOR, InpPanelText);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
  }

void DrawPanel()
  {
   string lines[8];
   int n = 0;
   lines[n++] = "Candle Pattern Stats";
   lines[n++] = StringFormat("hit = +%.1f ATR before -%.1f ATR, last %d", InpTargetATR, InpStopATR, g_N);
   const bool use[NPAT] = {InpUseEngulfing, InpUseEngulfing, InpUsePin, InpUsePin, InpUseInside};
   for(int p = 0; p < NPAT; p++)
     {
      if(!use[p])
         continue;
      string rate = (g_cnt[p] > 0) ? StringFormat("%5.1f%%", 100.0 * g_wins[p] / g_cnt[p]) : "   n/a";
      lines[n++] = StringFormat("%-18s %s  n=%d", PAT_NAME[p], rate, g_cnt[p]);
     }
   lines[n++] = "Historical only, not a forecast";
   g_rows = n;

   const string bg = PFX + "bg";
   if(ObjectFind(0, bg) < 0)
     {
      ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, bg, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, bg, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, bg, OBJPROP_BORDER_TYPE, BORDER_FLAT);
     }
   ObjectSetInteger(0, bg, OBJPROP_CORNER, InpPanelBottom ? CORNER_LEFT_LOWER : CORNER_LEFT_UPPER);
   ObjectSetInteger(0, bg, OBJPROP_ANCHOR, InpPanelBottom ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0, bg, OBJPROP_XDISTANCE, InpOffsetX);
   ObjectSetInteger(0, bg, OBJPROP_YDISTANCE, InpOffsetY);
   ObjectSetInteger(0, bg, OBJPROP_XSIZE, 262);
   ObjectSetInteger(0, bg, OBJPROP_YSIZE, n * 15 + 12);
   ObjectSetInteger(0, bg, OBJPROP_BGCOLOR, InpPanelBg);
   ObjectSetInteger(0, bg, OBJPROP_COLOR, clrSilver);
   ObjectSetString(0, bg, OBJPROP_TOOLTIP, "Rolling statistics of the last resolved cases. Historical only.");

   for(int r = 0; r < n; r++)
      PutLabel(PFX + "row" + (string)r, r, lines[r], r == 0);
   for(int r = n; r < 8; r++)
      ObjectDelete(0, PFX + "row" + (string)r);
   ChartRedraw(0);
  }
//+------------------------------------------------------------------+

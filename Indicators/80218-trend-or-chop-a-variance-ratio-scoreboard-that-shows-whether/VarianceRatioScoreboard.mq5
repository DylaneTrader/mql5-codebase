//+------------------------------------------------------------------+
//|                                       VarianceRatioScoreboard.mq5 |
//|                                   Copyright 2026, OLUWASOMIDOTUN |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, OLUWASOMIDOTUN"
#property link        "https://www.mql5.com"
#property version     "1.00"
#property description "Does your symbol trend or mean-revert? The variance ratio compares the variance of"
#property description "multi-bar price changes with the variance of one-bar changes, for five horizons."
#property description "Above 1 the moves tend to continue, below 1 they tend to reverse."
#property description "The lines show the ratio over a rolling window, the panel adds the whole history."

//--- indicator window and plots
#property indicator_separate_window
#property indicator_buffers 5
#property indicator_plots   5

//--- plots 1-5: variance ratio of the five horizons over the rolling window
#property indicator_label1  "Variance ratio, horizon 1"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrDimGray
#property indicator_style1  STYLE_SOLID
#property indicator_width1  1
#property indicator_label2  "Variance ratio, horizon 2"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrGray
#property indicator_style2  STYLE_SOLID
#property indicator_width2  1
#property indicator_label3  "Variance ratio, horizon 3"
#property indicator_type3   DRAW_LINE
#property indicator_color3  clrSilver
#property indicator_style3  STYLE_SOLID
#property indicator_width3  1
#property indicator_label4  "Variance ratio, horizon 4"
#property indicator_type4   DRAW_LINE
#property indicator_color4  clrGainsboro
#property indicator_style4  STYLE_SOLID
#property indicator_width4  1
#property indicator_label5  "Variance ratio, horizon 5"
#property indicator_type5   DRAW_LINE
#property indicator_color5  clrWhite
#property indicator_style5  STYLE_SOLID
#property indicator_width5  2

//--- the line at 1: a random walk, where moves neither continue nor reverse
#property indicator_level1     1.0
#property indicator_levelcolor clrGray
#property indicator_levelstyle STYLE_DOT

//--- object name prefix, every chart object of this program starts with it
#define PREFIX          "VR_"
//--- number of horizons
#define HORIZONS        5
//--- number of text lines in the panel
#define PANEL_LINES     10
//--- statistics sets: 0 = every analysed bar, 1 = the rolling window
#define SET_ALL         0
#define SET_WIN         1

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Horizons (bars, each one longer than the one before)"
input int    InpHorizon1       = 2;            // Horizon 1 in bars (2-500)
input int    InpHorizon2       = 4;            // Horizon 2 in bars (raised to be longer than horizon 1)
input int    InpHorizon3       = 8;            // Horizon 3 in bars (raised to be longer than horizon 2)
input int    InpHorizon4       = 16;           // Horizon 4 in bars (raised to be longer than horizon 3)
input int    InpHorizon5       = 32;           // Horizon 5 in bars (raised to be longer than horizon 4)

input group "Statistics"
input int    InpWindowBars     = 1000;         // Rolling window in bars (100-20000, at least 4 x the longest horizon)
input int    InpMinReturns     = 200;          // Fewest bars before the whole-history figures are shown (50-5000)
input double InpZLimit         = 2.5;          // Verdict TREND or CHOP when the z-score is beyond this (1-6)
input int    InpHistoryBars    = 50000;        // Newest bars analysed when the indicator loads (0 = all)

input group "Display"
input bool   InpShowPanel      = true;         // Show the statistics panel
input color  InpColorShort     = clrDimGray;   // Line color of horizon 1, the others are mixed up to the long color
input color  InpColorLong      = clrWhite;     // Line color of horizon 5
input color  InpTextColor      = clrSilver;    // Panel text color
input int    InpFontSize       = 8;            // Panel font size
input int    InpPanelX         = 8;            // Panel X offset in pixels
input int    InpPanelY         = 14;           // Panel Y offset in pixels

//+------------------------------------------------------------------+
//| Buffers and globals                                              |
//+------------------------------------------------------------------+
double   Vr0Buf[];                  // plot 1: variance ratio of horizon 1
double   Vr1Buf[];                  // plot 2: variance ratio of horizon 2
double   Vr2Buf[];                  // plot 3: variance ratio of horizon 3
double   Vr3Buf[];                  // plot 4: variance ratio of horizon 4
double   Vr4Buf[];                  // plot 5: variance ratio of horizon 5

//--- validated copies of the inputs
int      g_h[HORIZONS];             // horizons in bars, strictly rising
int      g_window = 1000;
int      g_minRet = 200;
double   g_zLimit = 2.5;
int      g_history = 50000;

//--- running sums, set 0 = every analysed bar, set 1 = the last g_window bars
//--- a one-bar return is r(t) = ln(close[t] / close[t-1]),
//--- a q-bar return is R(t) = ln(close[t] / close[t-q]); the q-bar returns overlap
int      g_n1[2];                   // number of one-bar returns
double   g_s1[2];                   // sum of the one-bar returns
double   g_s2[2];                   // sum of their squares
int      g_mq[2 * HORIZONS];        // number of q-bar returns, index set * HORIZONS + horizon
double   g_sq[2 * HORIZONS];        // sum of the q-bar returns
double   g_sq2[2 * HORIZONS];       // sum of their squares

//--- state of the bar sequence
int      g_added = 0;               // bars before this index are closed and processed
int      g_firstBar = 0;            // first bar that is analysed
string   g_panelText[PANEL_LINES];  // text of every panel line

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- validated copies of the inputs, the horizons must rise from one to the next
   g_h[0] = MathMax(2, MathMin(500, InpHorizon1));
   g_h[1] = MathMax(MathMax(2, MathMin(500, InpHorizon2)), g_h[0] + 1);
   g_h[2] = MathMax(MathMax(2, MathMin(500, InpHorizon3)), g_h[1] + 1);
   g_h[3] = MathMax(MathMax(2, MathMin(500, InpHorizon4)), g_h[2] + 1);
   g_h[4] = MathMax(MathMax(2, MathMin(500, InpHorizon5)), g_h[3] + 1);
   g_window = MathMax(MathMax(100, MathMin(20000, InpWindowBars)), 4 * g_h[HORIZONS - 1]);
   g_minRet = MathMax(50, MathMin(5000, InpMinReturns));
   g_zLimit = MathMax(1.0, MathMin(6.0, InpZLimit));
   g_history = MathMax(0, InpHistoryBars);

//--- indicator buffers
   if(!SetIndexBuffer(0, Vr0Buf, INDICATOR_DATA) ||
      !SetIndexBuffer(1, Vr1Buf, INDICATOR_DATA) ||
      !SetIndexBuffer(2, Vr2Buf, INDICATOR_DATA) ||
      !SetIndexBuffer(3, Vr3Buf, INDICATOR_DATA) ||
      !SetIndexBuffer(4, Vr4Buf, INDICATOR_DATA))
     {
      Print("VarianceRatioScoreboard: SetIndexBuffer failed, error ", GetLastError());
      return(INIT_FAILED);
     }

//--- no value means EMPTY_VALUE, and every line is named after its horizon and has its own shade
   for(int k = 0; k < HORIZONS; k++)
     {
      PlotIndexSetDouble(k, PLOT_EMPTY_VALUE, EMPTY_VALUE);
      PlotIndexSetString(k, PLOT_LABEL, StringFormat("Variance ratio, %d bars", g_h[k]));
      PlotIndexSetInteger(k, PLOT_LINE_COLOR, MixColor(InpColorShort, InpColorLong, (double)k / (HORIZONS - 1)));
     }

   IndicatorSetString(INDICATOR_SHORTNAME, StringFormat("Variance Ratio(%d..%d, %d)", g_h[0], g_h[HORIZONS - 1], g_window));
   IndicatorSetInteger(INDICATOR_DIGITS, 3);
   ResetState();
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//--- remove the panel lines
   ObjectsDeleteAll(0, PREFIX);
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
   if(rates_total < 2)
      return(0);

//--- full recalculation: forget everything and decide where the analysis starts
//--- (also when the call goes back further than the bars that are already processed)
   int start = prev_calculated - 1;
   const bool full = (prev_calculated <= 0 || prev_calculated > rates_total || start < g_added);
   if(full)
     {
      start = 0;
      ResetState();
      g_firstBar = (g_history > 0) ? MathMax(0, rates_total - g_history) : 0;
      g_added = g_firstBar;
     }

//--- only new bars and the bar that was still forming are processed
   for(int i = start; i < rates_total; i++)
     {
      ClearBar(i);
      if(i < g_firstBar)
         continue;
      //--- the newest bar is still forming: it has no value and never changes the statistics
      if(i <= rates_total - 2 && i >= g_added)
        {
         ProcessClosedBar(i, close);
         g_added = i + 1;
        }
     }

   if(InpShowPanel)
      UpdatePanel();
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Forget the analysis and remove the chart objects                 |
//+------------------------------------------------------------------+
void ResetState()
  {
   ObjectsDeleteAll(0, PREFIX);
   for(int s = 0; s < 2; s++)
     {
      g_n1[s] = 0;
      g_s1[s] = 0.0;
      g_s2[s] = 0.0;
     }
   for(int k = 0; k < 2 * HORIZONS; k++)
     {
      g_mq[k] = 0;
      g_sq[k] = 0.0;
      g_sq2[k] = 0.0;
     }
   g_added = 0;
   g_firstBar = 0;
   for(int k = 0; k < PANEL_LINES; k++)
      g_panelText[k] = "";
  }

//+------------------------------------------------------------------+
//| Empty all plots of one bar                                       |
//+------------------------------------------------------------------+
void ClearBar(const int i)
  {
   Vr0Buf[i] = EMPTY_VALUE;
   Vr1Buf[i] = EMPTY_VALUE;
   Vr2Buf[i] = EMPTY_VALUE;
   Vr3Buf[i] = EMPTY_VALUE;
   Vr4Buf[i] = EMPTY_VALUE;
  }

//+------------------------------------------------------------------+
//| Color between two colors, t = 0 gives the first, t = 1 the second|
//+------------------------------------------------------------------+
color MixColor(const color from, const color to, const double t)
  {
   const uint c1 = (uint)from;
   const uint c2 = (uint)to;
   int rgb[3];
   for(int p = 0; p < 3; p++)
     {
      const int a = (int)((c1 >> (8 * p)) & 0xFF);
      const int b = (int)((c2 >> (8 * p)) & 0xFF);
      rgb[p] = (int)(a + (b - a) * t + 0.5);
     }
   return((color)(rgb[0] | (rgb[1] << 8) | (rgb[2] << 16)));
  }

//+------------------------------------------------------------------+
//| Natural logarithm of the close, 0 for a close that is not usable |
//+------------------------------------------------------------------+
double LogClose(const double &close[], const int i)
  {
   return((close[i] > 0.0) ? MathLog(close[i]) : 0.0);
  }

//+------------------------------------------------------------------+
//| Add (sign = 1) or remove (sign = -1) a one-bar return            |
//+------------------------------------------------------------------+
void ChangeReturn(const int set, const double r, const int sign)
  {
   g_n1[set] += sign;
   g_s1[set] += sign * r;
   g_s2[set] += sign * r * r;
  }

//+------------------------------------------------------------------+
//| Add (sign = 1) or remove (sign = -1) a q-bar return              |
//+------------------------------------------------------------------+
void ChangeLong(const int set, const int k, const double r, const int sign)
  {
   const int idx = set * HORIZONS + k;
   g_mq[idx] += sign;
   g_sq[idx] += sign * r;
   g_sq2[idx] += sign * r * r;
  }

//+------------------------------------------------------------------+
//| A closed bar: add its returns, drop the ones that leave the      |
//| window and write the lines                                       |
//+------------------------------------------------------------------+
void ProcessClosedBar(const int i, const double &close[])
  {
   const double lc = LogClose(close, i);

//--- the returns that end in this bar join both sets
   if(i - 1 >= g_firstBar)
     {
      const double r = lc - LogClose(close, i - 1);
      ChangeReturn(SET_ALL, r, 1);
      ChangeReturn(SET_WIN, r, 1);
     }
   for(int k = 0; k < HORIZONS; k++)
      if(i - g_h[k] >= g_firstBar)
        {
         const double rq = lc - LogClose(close, i - g_h[k]);
         ChangeLong(SET_ALL, k, rq, 1);
         ChangeLong(SET_WIN, k, rq, 1);
        }

//--- the returns that ended in bar j = i - window leave the window (they were added when bar j was processed)
   const int j = i - g_window;
   const double lj = (j >= g_firstBar) ? LogClose(close, j) : 0.0;
   if(j - 1 >= g_firstBar)
      ChangeReturn(SET_WIN, lj - LogClose(close, j - 1), -1);
   for(int k = 0; k < HORIZONS; k++)
      if(j - g_h[k] >= g_firstBar)
         ChangeLong(SET_WIN, k, lj - LogClose(close, j - g_h[k]), -1);

//--- the lines show the ratio of the full window only
   if(g_n1[SET_WIN] != g_window)
      return;
   for(int k = 0; k < HORIZONS; k++)
     {
      double vr, z;
      if(g_mq[SET_WIN * HORIZONS + k] == g_window && VarianceRatio(SET_WIN, k, vr, z))
         SetLine(k, i, vr);
     }
  }

//+------------------------------------------------------------------+
//| Write the value of one line                                      |
//+------------------------------------------------------------------+
void SetLine(const int k, const int i, const double value)
  {
   switch(k)
     {
      case 0:
         Vr0Buf[i] = value;
         break;
      case 1:
         Vr1Buf[i] = value;
         break;
      case 2:
         Vr2Buf[i] = value;
         break;
      case 3:
         Vr3Buf[i] = value;
         break;
      default:
         Vr4Buf[i] = value;
         break;
     }
  }

//+------------------------------------------------------------------+
//| Variance ratio and z-score of horizon k from the running sums    |
//| VR(q) = var(q-bar returns) / (q * var(one-bar returns))          |
//| z = (VR - 1) / sqrt(2 (2q - 1) (q - 1) / (3 q n)), valid for     |
//| independent returns with the same variance                       |
//+------------------------------------------------------------------+
bool VarianceRatio(const int set, const int k, double &vr, double &z)
  {
   const int n = g_n1[set];
   const int idx = set * HORIZONS + k;
   const int m = g_mq[idx];
   if(n < 2 || m < 2)
      return(false);
   const double mean1 = g_s1[set] / n;
   const double var1 = g_s2[set] / n - mean1 * mean1;
   if(var1 <= 1.0e-30)
      return(false);
   const double meanq = g_sq[idx] / m;
   const double varq = g_sq2[idx] / m - meanq * meanq;
   const double q = (double)g_h[k];
   vr = varq / (q * var1);
   const double sd = MathSqrt(2.0 * (2.0 * q - 1.0) * (q - 1.0) / (3.0 * q * n));
   z = (vr - 1.0) / sd;
   return(true);
  }

//+------------------------------------------------------------------+
//| Verdict letter of a z-score: T trend, C chop, N noise            |
//+------------------------------------------------------------------+
string VerdictLetter(const double z)
  {
   if(z >= g_zLimit)
      return("T");
   if(z <= -g_zLimit)
      return("C");
   return("N");
  }

//+------------------------------------------------------------------+
//| Verdict word of a verdict letter                                 |
//+------------------------------------------------------------------+
string VerdictWord(const string letter)
  {
   if(letter == "T")
      return("TREND");
   if(letter == "C")
      return("CHOP");
   return("NOISE");
  }

//+------------------------------------------------------------------+
//| Name of the chart period                                         |
//+------------------------------------------------------------------+
string PeriodText()
  {
   const int sec = PeriodSeconds();
   if(sec >= 2592000)
      return("MN1");
   if(sec >= 604800)
      return("W1");
   if(sec >= 86400)
      return(StringFormat("D%d", sec / 86400));
   if(sec >= 3600)
      return(StringFormat("H%d", sec / 3600));
   return(StringFormat("M%d", MathMax(1, sec / 60)));
  }

//+------------------------------------------------------------------+
//| Is the set ready to be shown?                                    |
//+------------------------------------------------------------------+
bool SetReady(const int set, const int k)
  {
   const int need = (set == SET_WIN) ? g_window : g_minRet;
   if(set == SET_WIN)
      return(g_n1[set] == need && g_mq[set * HORIZONS + k] == need);
   return(g_n1[set] >= need && g_mq[set * HORIZONS + k] >= need);
  }

//+------------------------------------------------------------------+
//| Statistics panel                                                 |
//+------------------------------------------------------------------+
void UpdatePanel()
  {
//--- ratio, z-score and verdict letter of every horizon for both sets
   double vr[2][HORIZONS];
   double zs[2][HORIZONS];
   string letter[2][HORIZONS];
   int cnt[2][3];
   bool ready[2];
   for(int s = 0; s < 2; s++)
     {
      ready[s] = true;
      for(int v = 0; v < 3; v++)
         cnt[s][v] = 0;
      for(int k = 0; k < HORIZONS; k++)
        {
         vr[s][k] = EMPTY_VALUE;
         zs[s][k] = 0.0;
         letter[s][k] = "-";
         if(SetReady(s, k) && VarianceRatio(s, k, vr[s][k], zs[s][k]))
           {
            letter[s][k] = VerdictLetter(zs[s][k]);
            cnt[s][(letter[s][k] == "T") ? 0 : ((letter[s][k] == "C") ? 1 : 2)]++;
           }
         else
           {
            vr[s][k] = EMPTY_VALUE;
            ready[s] = false;
           }
        }
     }

   PanelLine(0, StringFormat("Variance Ratio Scoreboard | %s %s | %d returns | window %d | verdict at |z| >= %.1f",
                             _Symbol, PeriodText(), g_n1[SET_ALL], g_window, g_zLimit));
   PanelLine(1, StringFormat("%-5s|%7s |%6s |%-5s |%7s |%6s |%-5s", "bars", "all VR", "z", "all", "now VR", "z", "now"));
   for(int k = 0; k < HORIZONS; k++)
     {
      string cell[2][3];
      for(int s = 0; s < 2; s++)
        {
         if(vr[s][k] == EMPTY_VALUE)
           {
            cell[s][0] = "--";
            cell[s][1] = "--";
            cell[s][2] = "--";
           }
         else
           {
            cell[s][0] = StringFormat("%.3f", vr[s][k]);
            cell[s][1] = StringFormat("%+.1f", zs[s][k]);
            cell[s][2] = VerdictWord(letter[s][k]);
           }
        }
      PanelLine(2 + k, StringFormat("%-5d|%7s |%6s |%-5s |%7s |%6s |%-5s", g_h[k],
                                    cell[SET_ALL][0], cell[SET_ALL][1], cell[SET_ALL][2],
                                    cell[SET_WIN][0], cell[SET_WIN][1], cell[SET_WIN][2]));
     }

//--- how many horizons trend, chop or are noise, for the window and for the whole history
   string text[2];
   for(int s = 0; s < 2; s++)
      text[s] = ready[s] ? StringFormat("trend %d chop %d noise %d", cnt[s][0], cnt[s][1], cnt[s][2]) : "not enough bars yet";
   PanelLine(7, StringFormat("last %d bars: %s | all history: %s", g_window, text[SET_WIN], text[SET_ALL]));
   PanelLine(8, "ratio above 1: moves tend to continue | below 1: moves tend to reverse | the z-score assumes independent returns");

//--- one line that can be copied into a comment
   string line = StringFormat("Compare symbols, post this line: %s %s | %d bars | VR(all)", _Symbol, PeriodText(), g_n1[SET_ALL]);
   string profileAll = "";
   string profileWin = "";
   for(int k = 0; k < HORIZONS; k++)
     {
      line += StringFormat(" %d:%s", g_h[k], (vr[SET_ALL][k] == EMPTY_VALUE) ? "--" : StringFormat("%.2f", vr[SET_ALL][k]));
      profileAll += letter[SET_ALL][k];
      profileWin += letter[SET_WIN][k];
     }
   line += StringFormat(" | profile all %s now %s", profileAll, profileWin);
   PanelLine(9, line);
  }

//+------------------------------------------------------------------+
//| Write one panel line, only when its text has changed             |
//+------------------------------------------------------------------+
void PanelLine(const int index, const string text)
  {
   if(g_panelText[index] == text)
      return;
   g_panelText[index] = text;
   const string name = PREFIX + "P" + IntegerToString(index);
   if(ObjectFind(0, name) < 0)
     {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
     }
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpFontSize);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, InpPanelX);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, InpPanelY + index * (InpFontSize + 5));
   ObjectSetInteger(0, name, OBJPROP_COLOR, InpTextColor);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
  }
//+------------------------------------------------------------------+

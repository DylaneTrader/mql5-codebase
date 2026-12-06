//+------------------------------------------------------------------+
//| IndexGapMarker.mq5 - daily opening gaps and their fill status    |
//+------------------------------------------------------------------+
#property copyright   "Free indicator"
#property version     "1.00"
#property description "Marks the daily opening gaps of stock indices and shows whether each gap has been filled."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input int    InpDays      = 40;            // Number of past days to scan
input double InpMinGapPct = 0.15;          // Minimum gap size in percent of the previous close
input color  InpUpColor   = clrLimeGreen;  // Gap up color
input color  InpDownColor = clrTomato;     // Gap down color
input color  InpFilledClr = clrGray;       // Filled gaps color
input bool   InpShowFilled = true;         // Keep filled gaps on the chart
input bool   InpLabels    = true;          // Show text labels

const string PFX = "IGM_";
datetime g_lastBar = 0;

//+------------------------------------------------------------------+
//| Indicator initialization function                                |
//+------------------------------------------------------------------+
int OnInit()
  {
   IndicatorSetString(INDICATOR_SHORTNAME, "IndexGapMarker");
   EventSetTimer(10);
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
//| Indicator deinitialization function: removes the objects         |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0, PFX);
  }

//+------------------------------------------------------------------+
//| Draws one gap rectangle and its label                            |
//+------------------------------------------------------------------+
void DrawGap(const int id, datetime t0, datetime t1, double p0, double p1, color clr, string text)
  {
   string name = PFX + IntegerToString(id);
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_RECTANGLE, 0, t0, p0, t1, p1);
   ObjectSetInteger(0, name, OBJPROP_TIME, 0, t0);
   ObjectSetInteger(0, name, OBJPROP_TIME, 1, t1);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 0, p0);
   ObjectSetDouble(0, name, OBJPROP_PRICE, 1, p1);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_FILL, true);
   ObjectSetInteger(0, name, OBJPROP_BACK, true);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   if(InpLabels)
     {
      string tn = name + "_t";
      if(ObjectFind(0, tn) < 0)
         ObjectCreate(0, tn, OBJ_TEXT, 0, t0, MathMax(p0, p1));
      ObjectSetInteger(0, tn, OBJPROP_TIME, 0, t0);
      ObjectSetDouble(0, tn, OBJPROP_PRICE, 0, MathMax(p0, p1));
      ObjectSetString(0, tn, OBJPROP_TEXT, text);
      ObjectSetInteger(0, tn, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, tn, OBJPROP_FONTSIZE, 8);
      ObjectSetInteger(0, tn, OBJPROP_ANCHOR, ANCHOR_LEFT_LOWER);
      ObjectSetInteger(0, tn, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, tn, OBJPROP_HIDDEN, true);
     }
  }

//+------------------------------------------------------------------+
//| Scans the daily bars, finds the gaps and redraws them            |
//+------------------------------------------------------------------+
void Update()
  {
   // nothing is drawn in a non-visual tester run, skip the work
   if(MQLInfoInteger(MQL_TESTER) && !MQLInfoInteger(MQL_VISUAL_MODE)) return;
   MqlRates d[];
   ArraySetAsSeries(d, true);
   int n = CopyRates(_Symbol, PERIOD_D1, 0, InpDays + 2, d);
   if(n < 3) return;
   ObjectsDeleteAll(0, PFX);
   int id = 0;
   for(int k = n - 2; k >= 0; k--)        // k = 0 is the current day, older days have larger k
     {
      double prevClose = d[k + 1].close;
      double open = d[k].open;
      if(prevClose <= 0) continue;
      double pct = (open - prevClose) / prevClose * 100.0;
      if(MathAbs(pct) < InpMinGapPct) continue;
      bool up = (pct > 0);
      int fillBar = -1;                    // first day (going forward) that traded back to the previous close
      for(int j = k; j >= 0; j--)
        {
         if(up && d[j].low <= prevClose)  { fillBar = j; break; }
         if(!up && d[j].high >= prevClose) { fillBar = j; break; }
        }
      bool filled = (fillBar >= 0);
      if(filled && !InpShowFilled) continue;
      datetime t0 = d[k].time;
      datetime t1 = filled ? d[fillBar].time + 86400 : TimeCurrent() + (datetime)PeriodSeconds() * 5;
      color clr = filled ? InpFilledClr : (up ? InpUpColor : InpDownColor);
      string txt = StringFormat("%s%.2f%% %s", up ? "+" : "", pct, filled ? "filled" : "open");
      DrawGap(id++, t0, t1, prevClose, open, clr, txt);
     }
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Timer function: refreshes the fill status                        |
//+------------------------------------------------------------------+
void OnTimer()
  {
   Update();
  }

//+------------------------------------------------------------------+
//| Indicator iteration function                                     |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[],
                const double &open[], const double &high[], const double &low[],
                const double &close[], const long &tick_volume[], const long &volume[],
                const int &spread[])
  {
   // gaps only change when a new day starts, the timer refreshes the fill status during the day
   datetime day = time[rates_total - 1] - time[rates_total - 1] % 86400;
   if(prev_calculated == 0 || day != g_lastBar)
     {
      g_lastBar = day;
      Update();
     }
   return rates_total;
  }

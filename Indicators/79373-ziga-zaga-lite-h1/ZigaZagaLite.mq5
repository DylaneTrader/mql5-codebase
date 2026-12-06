//+------------------------------------------------------------------+
//|                                           ZigaZagaLite-006.mq5   |
//| Market structure drawn by the rules of manual marking.           |
//| Reversals come from H1 fractals, swing points are pinned on the  |
//| real extremes of M5 candles.                                     |
//| Source code for the article                                      |
//| "Market structure by the rules of manual marking".               |
//| 003: buffers show every point exactly as it was known at that    |
//|      moment; optional export of points to CSV.                   |
//| 004: pullback threshold of the missing-point rule is an input.   |
//| 005: readable names and comments, logic unchanged.               |
//| 006: MetaEditor code style, logic unchanged.                     |
//+------------------------------------------------------------------+
#property copyright   "Ziga-Zaga"
#property version     "1.04"
#property description "Market structure drawn like by hand. Reversals are taken from fractals of a higher timeframe (M5 chart <- H1 fractals), points are pinned on the real extremes of the chart's candles."
#property description "A wave never passes an extreme; the candidate point follows price. A confirmed point can only be refined once, when the next point is confirmed."
#property description "M5 chart only (H1 fractals, points on M5 candles). Structure lines, HH/HL/LH/LL labels, unconfirmed last wave."
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots   2
#property indicator_type1   DRAW_NONE
#property indicator_type2   DRAW_NONE
#property indicator_label1  "Last swing high"
#property indicator_label2  "Last swing low"

input int    InpMaxBars          = 3000;           // Bars of history to draw
input color  InpLineColor        = clrGold;        // Structure color
input int    InpLineWidth        = 2;              // Structure line width
input bool   InpShowLabels       = true;           // Show HH / HL / LH / LL
input color  InpColorUp          = clrForestGreen; // Label color: HH, HL
input color  InpColorDown        = clrCrimson;     // Label color: LH, LL
input bool   InpShowCandidate    = true;           // Show unconfirmed last wave (dotted)
input double InpMissingPointAtr  = 0.5;            // Missing point: pullback in ATR(14) of H1, 0 = off
input bool   InpExportCsv        = false;          // Write confirmed points to MQL5/Files/ZigaZagaLite_<symbol>.csv

#define FRACTAL_SIDE 1            // fractal 1/1: one candle on each side (three candles)
#define OBJ_PREFIX   "ZZL_"       // prefix of all chart objects of the indicator
#define FRACTAL_TF   PERIOD_H1    // timeframe of the fractals (reversals)
#define LEVEL_TF     PERIOD_M5    // timeframe of the candles that carry the points

double BufLastHigh[], BufLastLow[];

//--- a reversal found on the fractal timeframe
struct SwingEvent
  {
   int    type;       // 1 = high, -1 = low
   double price;      // price of the extreme on the fractal timeframe
   int    bar;        // fractal-timeframe bar of the extreme
   int    knownBar;   // fractal-timeframe bar after which the event is known
  };

//--- a final swing point on the level (M5) candles
struct SwingPoint
  {
   int    candle;     // index of the level candle with the extreme
   int    type;       // 1 = high, -1 = low
   double price;      // high or low of that candle
   int    knownBar;   // fractal-timeframe bar after which the point is known
  };

//--- what the buffers learn: after bar knownBar the last high (or low) is price
struct BufferUpdate
  {
   int    knownBar;
   int    type;
   double price;
  };

//+------------------------------------------------------------------+
//| Swing engine                                                     |
//| Pass 1 (FindSwings): fractals 1/1 of the fractal timeframe;      |
//|   the candidate point follows price; a missing point is added on |
//|   a pullback of at least missPullbackAtr ATR; a wave never passes|
//|   an extreme.                                                    |
//| Pass 2 (BuildPoints): every point is moved to the level candle   |
//|   with the real extreme, wave ends are adjusted to the extremes  |
//|   of level candles.                                              |
//+------------------------------------------------------------------+
class CSwingEngine
  {
public:
   //--- settings
   ENUM_TIMEFRAMES fractalTf;        // timeframe of the fractals
   ENUM_TIMEFRAMES levelTf;          // timeframe of the candles that carry the points
   double          minSwingAtr;      // minimum swing in ATR for a counter fractal (0 = any)
   double          missPullbackAtr;  // pullback in ATR that adds a missing pair of points (0 = off)
   int             fractalSide;      // candles on each side of a fractal

   //--- fractal-timeframe bars
   datetime barTime[];
   double   barOpen[], barHigh[], barLow[], barClose[], barAtr[];
   int      barCount;

   //--- level-timeframe candles
   datetime lvlTime[];
   double   lvlHigh[], lvlLow[];
   int      lvlCount;

   //--- pass 1: reversals and the current candidate
   SwingEvent events[];
   int        eventCount;
   double     candPrice;             // price of the candidate (last, not yet confirmed point)
   int        candBar;               // its fractal-timeframe bar, -1 = none
   int        candType;              // 1 = high, -1 = low, 0 = none

   //--- pass 2: final structure and buffer updates
   SwingPoint   points[];
   int          pointCount;
   BufferUpdate updates[];           // in the order they became known
   int          updateCount;

   CSwingEngine()
     {
      fractalTf = PERIOD_CURRENT; levelTf = PERIOD_CURRENT;
      minSwingAtr = 0; missPullbackAtr = 0; fractalSide = FRACTAL_SIDE;
      barCount = 0; lvlCount = 0; eventCount = 0; pointCount = 0; updateCount = 0;
      candPrice = 0; candBar = -1; candType = 0;
     }

   //--- load closed fractal-timeframe bars from 'from' minus warmBars, compute ATR(14)
   bool LoadHistory(datetime from, int warmBars)
     {
      MqlRates rates[];
      int got = CopyRates(_Symbol, fractalTf, from - (datetime)(warmBars * PeriodSeconds(fractalTf)), TimeCurrent(), rates);
      if(got < 2 * fractalSide + 10) return false;
      if(rates[got - 1].time + PeriodSeconds(fractalTf) > TimeCurrent()) got--;   // only closed bars
      barCount = got;
      ArrayResize(barTime, barCount); ArrayResize(barOpen, barCount); ArrayResize(barHigh, barCount);
      ArrayResize(barLow, barCount);  ArrayResize(barClose, barCount); ArrayResize(barAtr, barCount);
      double atr = 0;
      for(int i = 0; i < barCount; i++)
        {
         barTime[i] = rates[i].time; barOpen[i] = rates[i].open; barHigh[i] = rates[i].high;
         barLow[i] = rates[i].low;   barClose[i] = rates[i].close;
         double trueRange = (i == 0) ? barHigh[i] - barLow[i]
                                     : MathMax(barHigh[i], barClose[i - 1]) - MathMin(barLow[i], barClose[i - 1]);
         atr = (i == 0) ? trueRange : atr + (trueRange - atr) / 14.0;            // ATR(14), Wilder smoothing
         barAtr[i] = atr;
        }
      LoadLevelCandles();
      return true;
     }

   //--- load closed level candles over the same period; without them the fractal bars are used
   void LoadLevelCandles()
     {
      lvlCount = 0;
      if(levelTf != PERIOD_CURRENT && levelTf != fractalTf)
        {
         MqlRates rates[];
         int got = CopyRates(_Symbol, levelTf, barTime[0], barTime[barCount - 1] + (datetime)PeriodSeconds(fractalTf), rates);
         if(got > 0 && rates[got - 1].time + PeriodSeconds(levelTf) > TimeCurrent()) got--;
         if(got > 10)
           {
            ArrayResize(lvlTime, got); ArrayResize(lvlHigh, got); ArrayResize(lvlLow, got);
            for(int i = 0; i < got; i++) { lvlTime[i] = rates[i].time; lvlHigh[i] = rates[i].high; lvlLow[i] = rates[i].low; }
            lvlCount = got;
            return;
           }
        }
      ArrayResize(lvlTime, barCount); ArrayResize(lvlHigh, barCount); ArrayResize(lvlLow, barCount);
      for(int i = 0; i < barCount; i++) { lvlTime[i] = barTime[i]; lvlHigh[i] = barHigh[i]; lvlLow[i] = barLow[i]; }
      lvlCount = barCount;
     }

   //--- moment when fractal-timeframe bar 'bar' is closed and its information is known
   datetime KnownTime(int bar) { return (bar + 1 < barCount) ? barTime[bar + 1] : barTime[bar] + (datetime)PeriodSeconds(fractalTf); }

   void PushEvent(int bar, int type, double price, int knownBar)
     {
      ArrayResize(events, eventCount + 1, 512);
      events[eventCount].type = type; events[eventCount].price = price;
      events[eventCount].bar = bar;   events[eventCount].knownBar = knownBar;
      eventCount++;
     }

   //--- first level candle with time >= t (binary search)
   int FirstLevelCandleAt(datetime t)
     {
      int lo = 0, hi = lvlCount - 1, found = lvlCount;
      while(lo <= hi)
        {
         int mid = (lo + hi) / 2;
         if(lvlTime[mid] >= t) { found = mid; hi = mid - 1; } else lo = mid + 1;
        }
      return found;
     }

   double LevelPrice(int candle, int type) { return type == 1 ? lvlHigh[candle] : lvlLow[candle]; }

   //--- level candle with the real extreme inside fractal-timeframe bar 'bar'
   int PinToLevelCandle(int bar, int type)
     {
      int first = FirstLevelCandleAt(barTime[bar]);
      int end   = FirstLevelCandleAt(barTime[bar] + (datetime)PeriodSeconds(fractalTf));
      if(first >= lvlCount) return lvlCount - 1;
      int best = first;
      for(int k = first + 1; k < end; k++)
         if((type == 1 && lvlHigh[k] > lvlHigh[best]) || (type == -1 && lvlLow[k] < lvlLow[best])) best = k;
      return best;
     }

   //--- level candle with the highest high (type 1) or lowest low (type -1) in [from, to]
   int ExtremeCandle(int from, int to, int type)
     {
      int best = -1;
      for(int k = from; k <= to; k++)
         if(best < 0 || (type == 1 ? lvlHigh[k] > lvlHigh[best] : lvlLow[k] < lvlLow[best])) best = k;
      return best;
     }

   void AddBufferUpdate(int knownBar, int type, double price)
     {
      ArrayResize(updates, updateCount + 1, 512);
      updates[updateCount].knownBar = knownBar; updates[updateCount].type = type; updates[updateCount].price = price;
      updateCount++;
     }

   void AddPoint(int candle, int type, int knownBar)
     {
      ArrayResize(points, pointCount + 1, 512);
      points[pointCount].candle = candle; points[pointCount].type = type;
      points[pointCount].price = LevelPrice(candle, type); points[pointCount].knownBar = knownBar;
      pointCount++;
      AddBufferUpdate(knownBar, type, points[pointCount - 1].price);
     }

   //--- move the last point to another level candle; the new position is known only at knownBar
   void MoveLastPoint(int candle, int type, int knownBar)
     {
      points[pointCount - 1].candle = candle;
      points[pointCount - 1].price = LevelPrice(candle, type);
      points[pointCount - 1].knownBar = knownBar;
      AddBufferUpdate(knownBar, type, points[pointCount - 1].price);
     }

   //--- pass 2: events of the fractal timeframe -> points on level candles
   void BuildPoints()
     {
      pointCount = 0; updateCount = 0;
      if(lvlCount < 2) return;
      for(int e = 0; e < eventCount; e++)
        {
         int type = events[e].type, knownBar = events[e].knownBar, bar = events[e].bar;
         if(barTime[bar] + (datetime)PeriodSeconds(fractalTf) <= lvlTime[0]) continue;   // before the loaded candles
         int candle = PinToLevelCandle(bar, type);
         if(pointCount == 0) { AddPoint(candle, type, knownBar); continue; }

         int prevCandle = points[pointCount - 1].candle, prevType = points[pointCount - 1].type;
         if(type == prevType)
           {  // same type as the last point: keep the more extreme one
            if((type == 1 && lvlHigh[candle] > lvlHigh[prevCandle]) || (type == -1 && lvlLow[candle] < lvlLow[prevCandle]))
               MoveLastPoint(candle, type, knownBar);
            continue;
           }
         if(candle <= prevCandle)
           {  // the extreme of this bar is not later than the previous point: take the extreme after it inside this bar
            int barEnd = FirstLevelCandleAt(barTime[bar] + (datetime)PeriodSeconds(fractalTf));
            if(barEnd - prevCandle < 2) continue;
            candle = ExtremeCandle(prevCandle + 1, barEnd - 1, type);
           }
         // rule 1: a wave never passes a higher high or a lower low,
         // both ends of the wave move to the real extremes between them
         for(int pass = 0; pass < 4; pass++)
           {
            bool moved = false;
            if(candle - prevCandle >= 2)
              {
               int startExt = ExtremeCandle(prevCandle + 1, candle - 1, prevType);
               if(startExt >= 0 && (prevType == -1 ? lvlLow[startExt] < lvlLow[prevCandle] : lvlHigh[startExt] > lvlHigh[prevCandle]))
                 {
                  prevCandle = startExt;
                  MoveLastPoint(startExt, prevType, knownBar);
                  moved = true;
                 }
               int endExt = ExtremeCandle(prevCandle + 1, candle - 1, type);
               if(endExt >= 0 && (type == 1 ? lvlHigh[endExt] > lvlHigh[candle] : lvlLow[endExt] < lvlLow[candle]))
                 {
                  candle = endExt;
                  moved = true;
                 }
              }
            if(!moved) break;
           }
         AddPoint(candle, type, knownBar);
        }
     }

   //--- a fractal beyond the start of the current wave is always accepted
   bool IsBeyondWaveStart(int type, double price)
     {
      if(eventCount < 1 || events[eventCount - 1].type != type) return false;
      return type == 1 ? price > events[eventCount - 1].price : price < events[eventCount - 1].price;
     }

   //--- recompute the price range after the candidate up to bar 'bar'
   void RescanRange(int bar, double &rangeLow, int &rangeLowBar, bool &hasRangeLow,
                    double &rangeHigh, int &rangeHighBar, bool &hasRangeHigh)
     {
      for(int k = candBar + 1; k <= bar; k++)
        {
         if(!hasRangeLow  || barLow[k]  < rangeLow)  { rangeLow  = barLow[k];  rangeLowBar  = k; hasRangeLow  = true; }
         if(!hasRangeHigh || barHigh[k] > rangeHigh) { rangeHigh = barHigh[k]; rangeHighBar = k; hasRangeHigh = true; }
        }
     }

   bool IsFractalHigh(int bar)
     {
      for(int k = 1; k <= fractalSide; k++)
         if(!(barHigh[bar] > barHigh[bar - k] && barHigh[bar] > barHigh[bar + k])) return false;
      return true;
     }

   bool IsFractalLow(int bar)
     {
      for(int k = 1; k <= fractalSide; k++)
         if(!(barLow[bar] < barLow[bar - k] && barLow[bar] < barLow[bar + k])) return false;
      return true;
     }

   //--- pass 1: walk the fractal-timeframe bars and record reversals
   void FindSwings()
     {
      eventCount = 0; candPrice = 0; candBar = -1; candType = 0;
      // price range after the candidate: lowest low and highest high since candBar
      double rangeLow = 0, rangeHigh = 0;
      int    rangeLowBar = -1, rangeHighBar = -1;
      bool   hasRangeLow = false, hasRangeHigh = false;

      for(int i = 2 * fractalSide; i < barCount; i++)
        {
         int    bar = i - fractalSide;            // the bar whose fractal is confirmed at bar i
         bool   isFrHigh = IsFractalHigh(bar), isFrLow = IsFractalLow(bar);
         double frHigh = barHigh[bar], frLow = barLow[bar], atr = barAtr[i];

         // rule 2: the candidate follows price
         if(candBar >= 0 && bar > candBar)
           {
            bool bullish   = barClose[bar] > barOpen[bar];
            bool noFractal = !isFrHigh && !isFrLow;
            bool moveLow   = candType == -1 && barLow[bar]  < candPrice && (noFractal || (!isFrLow  && bullish));
            bool moveHigh  = candType == 1  && barHigh[bar] > candPrice && (noFractal || (!isFrHigh && !bullish));
            if(moveLow)
              {  // rule 3: a deep pullback before the new low adds the missing pair of points
               if(missPullbackAtr > 0 && hasRangeHigh && rangeHigh - candPrice >= missPullbackAtr * atr)
                 { PushEvent(candBar, -1, candPrice, i); PushEvent(rangeHighBar, 1, rangeHigh, i); }
               candPrice = barLow[bar]; candBar = bar; hasRangeLow = false; hasRangeHigh = false;
              }
            if(moveHigh)
              {
               if(missPullbackAtr > 0 && hasRangeLow && candPrice - rangeLow >= missPullbackAtr * atr)
                 { PushEvent(candBar, 1, candPrice, i); PushEvent(rangeLowBar, -1, rangeLow, i); }
               candPrice = barHigh[bar]; candBar = bar; hasRangeLow = false; hasRangeHigh = false;
              }
           }

         // a bar can be both a fractal high and a fractal low: a bullish bar made its low first
         bool lowFirst = isFrHigh && isFrLow && barClose[bar] > barOpen[bar];
         for(int step = 0; step < 2; step++)
           {
            bool highStep = lowFirst ? (step == 1) : (step == 0);

            if(highStep && isFrHigh &&
               (candType != -1 || IsBeyondWaveStart(1, frHigh) || minSwingAtr <= 0 || frHigh - candPrice >= minSwingAtr * atr))
              {
               if(candType == 1)
                 {  // a higher fractal high: the candidate moves up
                  if(frHigh > candPrice)
                    {
                     if(missPullbackAtr > 0 && hasRangeLow && candPrice - rangeLow >= missPullbackAtr * atr)
                       { PushEvent(candBar, 1, candPrice, i); PushEvent(rangeLowBar, -1, rangeLow, i); }
                     candPrice = frHigh; candBar = bar; hasRangeLow = false; hasRangeHigh = false;
                    }
                 }
               else
                 {  // reversal up: the low candidate becomes a point, the new candidate is a high
                  if(candType == -1) PushEvent(candBar, -1, candPrice, i);
                  candPrice = frHigh; candBar = bar;
                  if(candType == -1 && hasRangeHigh && rangeHigh > frHigh) { candPrice = rangeHigh; candBar = rangeHighBar; }   // top = highest high after the low
                  candType = 1; hasRangeLow = false; hasRangeHigh = false;
                  RescanRange(bar, rangeLow, rangeLowBar, hasRangeLow, rangeHigh, rangeHighBar, hasRangeHigh);
                 }
              }

            if(!highStep && isFrLow &&
               (candType != 1 || IsBeyondWaveStart(-1, frLow) || minSwingAtr <= 0 || candPrice - frLow >= minSwingAtr * atr))
              {
               if(candType == -1)
                 {  // a lower fractal low: the candidate moves down
                  if(frLow < candPrice)
                    {
                     if(missPullbackAtr > 0 && hasRangeHigh && rangeHigh - candPrice >= missPullbackAtr * atr)
                       { PushEvent(candBar, -1, candPrice, i); PushEvent(rangeHighBar, 1, rangeHigh, i); }
                     candPrice = frLow; candBar = bar; hasRangeLow = false; hasRangeHigh = false;
                    }
                 }
               else
                 {  // reversal down: the high candidate becomes a point, the new candidate is a low
                  if(candType == 1) PushEvent(candBar, 1, candPrice, i);
                  candPrice = frLow; candBar = bar;
                  if(candType == 1 && hasRangeLow && rangeLow < frLow) { candPrice = rangeLow; candBar = rangeLowBar; }       // bottom = lowest low after the high
                  candType = -1; hasRangeLow = false; hasRangeHigh = false;
                  RescanRange(bar, rangeLow, rangeLowBar, hasRangeLow, rangeHigh, rangeHighBar, hasRangeHigh);
                 }
              }
           }

         // extend the price range after the candidate
         if(candBar >= 0 && bar > candBar)
           {
            if(!hasRangeLow  || barLow[bar]  < rangeLow)  { rangeLow  = barLow[bar];  rangeLowBar  = bar; hasRangeLow  = true; }
            if(!hasRangeHigh || barHigh[bar] > rangeHigh) { rangeHigh = barHigh[bar]; rangeHighBar = bar; hasRangeHigh = true; }
           }

         // rule 1: price went beyond the start of the current wave without a fractal,
         // the candidate becomes a point, the wave does not pass the extreme
         if(candBar >= 0 && eventCount > 0)
           {
            if(candType == 1 && events[eventCount - 1].type == -1 && hasRangeLow && rangeLow < events[eventCount - 1].price)
              {
               PushEvent(candBar, 1, candPrice, i);
               candPrice = rangeLow; candBar = rangeLowBar; candType = -1; hasRangeLow = false; hasRangeHigh = false;
               RescanRange(bar, rangeLow, rangeLowBar, hasRangeLow, rangeHigh, rangeHighBar, hasRangeHigh);
              }
            else if(candType == -1 && events[eventCount - 1].type == 1 && hasRangeHigh && rangeHigh > events[eventCount - 1].price)
              {
               PushEvent(candBar, -1, candPrice, i);
               candPrice = rangeHigh; candBar = rangeHighBar; candType = 1; hasRangeLow = false; hasRangeHigh = false;
               RescanRange(bar, rangeLow, rangeLowBar, hasRangeLow, rangeHigh, rangeHighBar, hasRangeHigh);
              }
           }
        }
     }
  };

//+------------------------------------------------------------------+
CSwingEngine g_engine;
bool         g_ok          = true;   // false on a chart other than M5
int          g_waits       = 0;      // attempts to wait for the history
int          g_maxBars     = 3000;
datetime     g_lastBarTime = 0;

void DrawLine(string name, datetime t1, double p1, datetime t2, double p2, color clr, int width, ENUM_LINE_STYLE style)
  {
   ObjectCreate(0, name, OBJ_TREND, 0, t1, p1, t2, p2);
   ObjectMove(0, name, 0, t1, p1); ObjectMove(0, name, 1, t2, p2);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, width);
   ObjectSetInteger(0, name, OBJPROP_STYLE, style);
   ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
   ObjectSetInteger(0, name, OBJPROP_RAY_LEFT, false);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   ObjectSetInteger(0, name, OBJPROP_BACK, true);
  }

void DrawLabel(string name, datetime t, double price, string text, color clr, ENUM_ANCHOR_POINT anchor)
  {
   ObjectCreate(0, name, OBJ_TEXT, 0, t, price);
   ObjectMove(0, name, 0, t, price);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetString(0, name, OBJPROP_FONT, "Arial");
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 8);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
  }

//--- time of the chart bar that contains time t (binary search)
datetime ChartBarTime(const datetime &time[], int total, datetime t)
  {
   int lo = 0, hi = total - 1, found = 0;
   while(lo <= hi)
     {
      int mid = (lo + hi) / 2;
      if(time[mid] <= t) { found = mid; lo = mid + 1; } else hi = mid - 1;
     }
   return time[found];
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   SetIndexBuffer(0, BufLastHigh, INDICATOR_DATA);
   SetIndexBuffer(1, BufLastLow, INDICATOR_DATA);
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   g_maxBars = MathMax(200, MathMin(100000, InpMaxBars));
   IndicatorSetString(INDICATOR_SHORTNAME, "Ziga-Zaga Lite");

   if(_Period != PERIOD_M5)
     {  // this version supports the M5 chart only
      g_ok = false;
      Comment("ZigaZagaLite: M5 chart only");
      return INIT_SUCCEEDED;
     }
   g_engine.fractalTf       = FRACTAL_TF;
   g_engine.levelTf         = LEVEL_TF;
   g_engine.minSwingAtr     = 0.0;
   g_engine.missPullbackAtr = MathMax(0.0, InpMissingPointAtr);
   g_engine.fractalSide     = FRACTAL_SIDE;
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, OBJ_PREFIX);
   if(!g_ok) Comment("");
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Confirmed points to CSV: candle time; H or L; price; time known  |
//+------------------------------------------------------------------+
void ExportPoints()
  {
   int handle = FileOpen("ZigaZagaLite_" + _Symbol + ".csv", FILE_WRITE | FILE_TXT | FILE_ANSI);
   if(handle == INVALID_HANDLE) return;
   FileWriteString(handle, "time;type;price;known\r\n");
   for(int k = 0; k < g_engine.pointCount; k++)
     {
      SwingPoint pt = g_engine.points[k];
      FileWriteString(handle, TimeToString(g_engine.lvlTime[pt.candle], TIME_DATE | TIME_MINUTES) + ";" +
                              (pt.type == 1 ? "H" : "L") + ";" +
                              DoubleToString(pt.price, _Digits) + ";" +
                              TimeToString(g_engine.KnownTime(pt.knownBar), TIME_DATE | TIME_MINUTES) + "\r\n");
     }
   FileClose(handle);
  }

//+------------------------------------------------------------------+
//| Full recalculation: swings, chart objects, buffers               |
//+------------------------------------------------------------------+
bool Rebuild(const int total, const datetime &time[])
  {
   int start = MathMax(2, total - g_maxBars);
   // wait until the fractal-timeframe history is loaded and covers the chart window (at most ~100 attempts)
   bool wait = g_waits < 100;
   if(wait && (!SeriesInfoInteger(_Symbol, FRACTAL_TF, SERIES_SYNCHRONIZED) ||
               !SeriesInfoInteger(_Symbol, LEVEL_TF, SERIES_SYNCHRONIZED))) { g_waits++; return false; }
   if(!g_engine.LoadHistory(time[start], 300)) { g_waits++; return false; }
   if(wait && g_engine.barTime[0] > time[start] &&
      g_engine.barTime[0] > (datetime)SeriesInfoInteger(_Symbol, FRACTAL_TF, SERIES_TERMINAL_FIRSTDATE) + PeriodSeconds(FRACTAL_TF))
     { g_waits++; return false; }

   g_engine.FindSwings();
   g_engine.BuildPoints();

   ObjectsDeleteAll(0, OBJ_PREFIX);
   datetime firstTime = time[start];

   // structure lines
   for(int k = 1; k < g_engine.pointCount; k++)
     {
      datetime ta = ChartBarTime(time, total, g_engine.lvlTime[g_engine.points[k - 1].candle]);
      datetime tb = ChartBarTime(time, total, g_engine.lvlTime[g_engine.points[k].candle]);
      if(ta < firstTime) continue;
      DrawLine(OBJ_PREFIX + "L" + IntegerToString(k), ta, g_engine.points[k - 1].price, tb, g_engine.points[k].price,
               InpLineColor, MathMax(1, MathMin(5, InpLineWidth)), STYLE_SOLID);
     }

   // HH / HL / LH / LL: each point is compared with the previous point of the same type
   if(InpShowLabels)
      for(int k = 2; k < g_engine.pointCount; k++)
        {
         datetime tb = ChartBarTime(time, total, g_engine.lvlTime[g_engine.points[k].candle]);
         if(tb < firstTime) continue;
         int    type   = g_engine.points[k].type;
         bool   higher = g_engine.points[k].price > g_engine.points[k - 2].price;
         string text   = type == 1 ? (higher ? "HH" : "LH") : (higher ? "HL" : "LL");
         color  clr    = higher ? InpColorUp : InpColorDown;
         DrawLabel(OBJ_PREFIX + "T" + IntegerToString(k), tb, g_engine.points[k].price, text, clr, type == 1 ? ANCHOR_LOWER : ANCHOR_UPPER);
        }

   // unconfirmed last wave: from the last point to the current candidate
   if(InpShowCandidate && g_engine.pointCount > 0 && g_engine.candBar >= 0 && g_engine.candType != 0 &&
      g_engine.candType != g_engine.points[g_engine.pointCount - 1].type)
     {
      int candCandle = g_engine.PinToLevelCandle(g_engine.candBar, g_engine.candType);
      int lastCandle = g_engine.points[g_engine.pointCount - 1].candle;
      if(candCandle > lastCandle)
        {
         datetime ta = ChartBarTime(time, total, g_engine.lvlTime[lastCandle]);
         datetime tb = ChartBarTime(time, total, g_engine.lvlTime[candCandle]);
         if(ta >= firstTime)
            DrawLine(OBJ_PREFIX + "C", ta, g_engine.points[g_engine.pointCount - 1].price, tb,
                     g_engine.LevelPrice(candCandle, g_engine.candType), InpLineColor, 1, STYLE_DOT);
        }
     }

   // buffers: last confirmed swing high / low as it was known at the open of each chart bar.
   // updates[] lists the changes in the order they became known, including later refinements of a point,
   // so the history shows the same values the indicator showed in real time
   double lastHigh = EMPTY_VALUE, lastLow = EMPTY_VALUE;
   int    next = 0;
   for(int b = 0; b < total; b++)
     {
      while(next < g_engine.updateCount && g_engine.KnownTime(g_engine.updates[next].knownBar) <= time[b])
        {
         if(g_engine.updates[next].type == 1) lastHigh = g_engine.updates[next].price;
         else                                 lastLow  = g_engine.updates[next].price;
         next++;
        }
      BufLastHigh[b] = b >= start ? lastHigh : EMPTY_VALUE;
      BufLastLow[b]  = b >= start ? lastLow  : EMPTY_VALUE;
     }
   if(InpExportCsv) ExportPoints();
   return true;
  }

//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[], const double &open[],
                const double &high[], const double &low[], const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   if(!g_ok || rates_total < 50) return 0;
   if(time[rates_total - 1] != g_lastBarTime || prev_calculated == 0)
     {
      if(!Rebuild(rates_total, time)) return 0;   // higher-timeframe history not loaded yet
      g_lastBarTime = time[rates_total - 1];
      ChartRedraw();
     }
   return rates_total;
  }
//+------------------------------------------------------------------+

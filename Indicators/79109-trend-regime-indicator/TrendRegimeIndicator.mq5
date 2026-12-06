//+------------------------------------------------------------------+
//|                                         TrendRegimeIndicator.mq5 |
//|                                                     Bruno Myrrha |
//+------------------------------------------------------------------+
//| Purpose:      Sorts every bar into one of three regimes: trend   |
//|               up, trend down or sideways. A bar is sideways when |
//|               the ADX sits at or below a level (optionally also  |
//|               when the ATR sits at or below its own average);    |
//|               otherwise the stronger directional index gives the |
//|               side. Each bar is drawn as an ADX column: up for a |
//|               trend up or a sideways bar, down for a trend down, |
//|               in the color of its smoothed regime. Every stretch |
//|               of one regime gets a box on the price chart, from  |
//|               its first to its last bar and from its low to its  |
//|               high, and a one-line panel gives the regime, its   |
//|               age and the ADX.                                   |
//| Failure mode: The regime of a bar is drawn on that bar, never    |
//|               earlier. The bar in progress is recalculated on    |
//|               every tick from the confirmed state, so its        |
//|               column, the box it belongs to and the panel can    |
//|               change until the bar closes. Boxes of closed       |
//|               stretches never change.                            |
//| Dependencies: none (indicator buffers and chart objects)         |
//| Part of:      TrendRegimeIndicator indicator                     |
//+------------------------------------------------------------------+

#property copyright "Bruno Nunes Myrrha Ribeiro"
#property link      "https://www.mql5.com/en/users/bruno_myrrha"
#property version   "1.07"
#property description "Trend up, trend down or sideways for every bar, drawn as ADX columns in"
#property description "the color of the regime, with a box on the price chart around each stretch"
#property description "of one regime and a one-line panel for the regime, its age and the ADX."
#property indicator_separate_window
#property indicator_buffers 5
#property indicator_plots   4
#property indicator_type1   DRAW_COLOR_HISTOGRAM
#property indicator_label1  "Regime column"
#property indicator_type2   DRAW_NONE
#property indicator_label2  "Regime (1 up, 0 sideways, -1 down)"
#property indicator_type3   DRAW_NONE
#property indicator_label3  "Bars in regime"
#property indicator_type4   DRAW_NONE
#property indicator_label4  "ADX"

//+------------------------------------------------------------------+
//| Average applied to the ATR                                       |
//+------------------------------------------------------------------+
enum ENUM_ATR_AVERAGE
  {
   ATR_AVERAGE_SIMPLE=0,            // simple
   ATR_AVERAGE_EXPONENTIAL=1        // exponential
  };

//+------------------------------------------------------------------+
//| Regimes boxed on the price chart                                 |
//+------------------------------------------------------------------+
enum ENUM_PRICE_BOXES
  {
   PRICE_BOXES_OFF=0,               // none
   PRICE_BOXES_TRENDS=1,            // trends only
   PRICE_BOXES_ALL=2                // trends and sideways
  };

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Trend"
input int              InpDirPeriod    = 14;                   // ADX and DI period
input double           InpAdxLevel     = 25;                   // ADX level for a trend, 0 = off
input group "Volatility"
input int              InpAtrPeriod    = 14;                   // ATR period
input int              InpAtrAvgPeriod = 0;                    // ATR average period, 0 = off
input ENUM_ATR_AVERAGE InpAtrAvgType   = ATR_AVERAGE_SIMPLE;   // ATR average type
input group "Display"
input int              InpBlend        = 1;                    // regime smoothing, 1 to 5
input ENUM_PRICE_BOXES InpBoxes        = PRICE_BOXES_ALL;      // boxes on the price chart
input int              InpBoxBars      = 300;                  // bars back with boxes
input int              InpBoxMin       = 3;                    // shortest stretch with a box, bars
input int              InpWindow       = 0;                    // regime shares over N bars, 0 = hidden
input color            InpUpColor      = C'30,110,230';        // trend up
input color            InpSideColor    = C'150,150,150';       // sideways
input color            InpDownColor    = C'220,40,50';         // trend down
input group "Alerts"
input bool             InpAlert        = false;                // alert when the regime changes

//+------------------------------------------------------------------+
//| Engine constants                                                 |
//+------------------------------------------------------------------+
#define NO_VALUE     EMPTY_VALUE    // value not available yet
#define REGIME_UP    2.0            // trend up
#define REGIME_SIDE  0.0            // sideways
#define REGIME_DOWN  -2.0           // trend down

//+------------------------------------------------------------------+
//| Settings the engine runs with                                    |
//+------------------------------------------------------------------+
struct RegimeRules
  {
   bool              quietGate;     // quiet ATR marks sideways bars
   int               atrSpan;       // ATR period
   bool              atrAvgExp;     // exponential ATR average
   int               atrAvgSpan;    // ATR average period
   bool              weakGate;      // weak ADX marks sideways bars
   int               adxSpan;       // ADX smoothing period
   int               dirSpan;       // directional index period
   double            adxFloor;      // ADX at or below it is sideways
   int               blend;         // bars in the regime smoothing
   int               window;        // bars in the regime shares, 0 = none
  };

//+------------------------------------------------------------------+
//| What one bar produced                                            |
//+------------------------------------------------------------------+
struct RegimeBar
  {
   double            avgRange;      // average true range
   double            atrAvg;        // average of the ATR
   double            plusDi;        // plus directional index
   double            minusDi;       // minus directional index
   double            strength;      // average directional index
   bool              quiet;         // ATR at or below its average
   bool              weak;          // ADX at or below the level
   double            raw;           // regime of the bar
   double            settled;       // smoothed regime
   double            column;        // ADX, negative in a trend down; NO_VALUE if no regime
   int               reason;        // sideways cause: 1 quiet ATR, 2 weak ADX, 3 both
   int               age;           // bars in the current smoothed regime
   double            prior;         // smoothed regime of the bar before
   int               priorAge;      // bars the regime of the bar before had lasted
   int               seen;          // bars with a regime in the window
   int               upBars;        // of those, trend up
   int               sideBars;      // of those, sideways
   int               downBars;      // of those, trend down
  };

//+------------------------------------------------------------------+
//| Recursive average seeded with a simple average of its first      |
//| span values; a missing value empties it until it is seeded again |
//+------------------------------------------------------------------+
struct SeededAverage
  {
   int               span;          // values in the seed
   double            alpha;         // weight of each new value
   int               run;           // values received since the last gap
   double            seedSum;       // sum of those values before the seed
   double            value;         // current average, NO_VALUE if not ready
  };

//+------------------------------------------------------------------+
//| Resets an average to a span and a weight                         |
//+------------------------------------------------------------------+
void SeedReset(SeededAverage &avg,const int span,const double alpha)
  {
   avg.span=span;
   avg.alpha=alpha;
   avg.run=0;
   avg.seedSum=0.0;
   avg.value=NO_VALUE;
  }

//+------------------------------------------------------------------+
//| Feeds one value (NO_VALUE for a gap) to an average               |
//+------------------------------------------------------------------+
void SeedFeed(SeededAverage &avg,const double v)
  {
   if(v==NO_VALUE)
     {
      avg.run=0;
      avg.seedSum=0.0;
      avg.value=NO_VALUE;
      return;
     }
   if(avg.value!=NO_VALUE)
     {
      avg.value=avg.alpha*v+(1.0-avg.alpha)*avg.value;
      return;
     }
   avg.run++;
   avg.seedSum+=v;
   if(avg.run==avg.span)
      avg.value=avg.seedSum/avg.span;
  }

//+------------------------------------------------------------------+
//| Mean of the last span values; a gap restarts the count           |
//+------------------------------------------------------------------+
class CRollingMean
  {
public:
   int               span;          // values in the mean
   int               run;           // values received since the last gap
   int               head;          // slot of the next value
   double            ring[];        // the last span values
   //--- empties the mean and sets its span
   void              Reset(const int n);
   //--- takes a full copy of another mean
   void              CopyFrom(const CRollingMean &src);
   //--- adds a value (NO_VALUE for a gap); returns the mean or NO_VALUE
   double            Feed(const double v);
  };

//+------------------------------------------------------------------+
//| Sets the span and forgets every value                            |
//+------------------------------------------------------------------+
void CRollingMean::Reset(const int n)
  {
   span=n;
   run=0;
   head=0;
   ArrayResize(ring,n);
   ArrayInitialize(ring,0.0);
  }

//+------------------------------------------------------------------+
//| Copies the span, the counters and the stored values              |
//+------------------------------------------------------------------+
void CRollingMean::CopyFrom(const CRollingMean &src)
  {
   span=src.span;
   run=src.run;
   head=src.head;
   ArrayCopy(ring,src.ring);
  }

//+------------------------------------------------------------------+
//| Stores a value and sums the window from the oldest value         |
//+------------------------------------------------------------------+
double CRollingMean::Feed(const double v)
  {
   if(v==NO_VALUE)
     {
      run=0;
      return(NO_VALUE);
     }
   ring[head]=v;
   head=(head+1)%span;
   run++;
   if(run<span)
      return(NO_VALUE);
   double s=0.0;
   for(int k=0; k<span; k++)
      s+=ring[(head+k)%span];
   return(s/span);
  }

//+------------------------------------------------------------------+
//| Age of the current regime and its share in a window of bars      |
//+------------------------------------------------------------------+
class CRegimeLog
  {
public:
   int               window;        // bars in the window, 0 = none
   int               age;           // bars in the current regime
   double            last;          // regime of the last bar added
   int               head;          // slot of the next bar
   int               filled;        // slots in use
   int               seen;          // bars with a regime in the window
   int               upBars;        // trend up bars in the window
   int               sideBars;      // sideways bars in the window
   int               downBars;      // trend down bars in the window
   double            ring[];        // regimes of the bars in the window
   //--- empties the log and sets its window
   void              Reset(const int n);
   //--- takes a full copy of another log
   void              CopyFrom(const CRegimeLog &src);
   //--- adds the smoothed regime of the next bar and reports
   void              Add(const double state,RegimeBar &out);

private:
   //--- adds or removes one bar from the counts
   void              Count(const double state,const int delta);
  };

//+------------------------------------------------------------------+
//| Sets the window and forgets every bar                            |
//+------------------------------------------------------------------+
void CRegimeLog::Reset(const int n)
  {
   window=MathMax(n,0);
   age=0;
   last=NO_VALUE;
   head=0;
   filled=0;
   seen=0;
   upBars=0;
   sideBars=0;
   downBars=0;
   ArrayResize(ring,MathMax(window,1));
   ArrayInitialize(ring,NO_VALUE);
  }

//+------------------------------------------------------------------+
//| Copies the counters and the stored regimes                       |
//+------------------------------------------------------------------+
void CRegimeLog::CopyFrom(const CRegimeLog &src)
  {
   window=src.window;
   age=src.age;
   last=src.last;
   head=src.head;
   filled=src.filled;
   seen=src.seen;
   upBars=src.upBars;
   sideBars=src.sideBars;
   downBars=src.downBars;
   ArrayCopy(ring,src.ring);
  }

//+------------------------------------------------------------------+
//| Adds or removes one bar from the counts                          |
//+------------------------------------------------------------------+
void CRegimeLog::Count(const double state,const int delta)
  {
   if(state==NO_VALUE)
      return;
   seen+=delta;
   if(state==REGIME_UP)
      upBars+=delta;
   if(state==REGIME_SIDE)
      sideBars+=delta;
   if(state==REGIME_DOWN)
      downBars+=delta;
  }

//+------------------------------------------------------------------+
//| Ages the regime (1 on the bar it starts) and slides the window   |
//+------------------------------------------------------------------+
void CRegimeLog::Add(const double state,RegimeBar &out)
  {
   out.prior=last;
   out.priorAge=age;
   if(state==NO_VALUE)
      age=0;
   else
      age=(last!=NO_VALUE && last==state) ? age+1 : 1;
   last=state;
   out.age=age;
   if(window>0)
     {
      if(filled==window)
         Count(ring[head],-1);
      else
         filled++;
      ring[head]=state;
      Count(state,1);
      head=(head+1)%window;
     }
   out.seen=seen;
   out.upBars=upBars;
   out.sideBars=sideBars;
   out.downBars=downBars;
  }

//+------------------------------------------------------------------+
//| Running state: the averages behind ATR, DI and ADX               |
//+------------------------------------------------------------------+
class CRegimeTape
  {
public:
   SeededAverage     atrAvg;        // Wilder average of the true range
   SeededAverage     atrExp;        // exponential average of the ATR
   CRollingMean      atrMean;       // simple average of the ATR
   SeededAverage     rangeAvg;      // Wilder average of the true range for DI
   SeededAverage     plusAvg;       // Wilder average of the upward move
   SeededAverage     minusAvg;      // Wilder average of the downward move
   SeededAverage     spreadAvg;     // Wilder average of the DI spread
   CRollingMean      blendMean;     // mean of the last regimes
   CRegimeLog        log;           // age and shares of the regimes
   double            plusDi;        // last valid plus directional index
   double            minusDi;       // last valid minus directional index
   //--- empties the state for a set of rules
   void              Clear(const RegimeRules &r);
   //--- takes a full copy of another state
   void              CopyFrom(const CRegimeTape &src);
   //--- applies bar i (bars must come in order from 0)
   void              Step(const RegimeRules &r,const double &high[],const double &low[],
                          const double &close[],const int i,RegimeBar &out);
  };

//+------------------------------------------------------------------+
//| Resets every average to the spans of the rules                   |
//+------------------------------------------------------------------+
void CRegimeTape::Clear(const RegimeRules &r)
  {
   SeedReset(atrAvg,r.atrSpan,1.0/r.atrSpan);
   SeedReset(atrExp,r.atrAvgSpan,2.0/(r.atrAvgSpan+1));
   atrMean.Reset(r.atrAvgSpan);
   SeedReset(rangeAvg,r.dirSpan,1.0/r.dirSpan);
   SeedReset(plusAvg,r.dirSpan,1.0/r.dirSpan);
   SeedReset(minusAvg,r.dirSpan,1.0/r.dirSpan);
   SeedReset(spreadAvg,r.adxSpan,1.0/r.adxSpan);
   blendMean.Reset(r.blend);
   log.Reset(r.window);
   plusDi=NO_VALUE;
   minusDi=NO_VALUE;
  }

//+------------------------------------------------------------------+
//| Copies every field of another state                              |
//+------------------------------------------------------------------+
void CRegimeTape::CopyFrom(const CRegimeTape &src)
  {
   atrAvg=src.atrAvg;
   atrExp=src.atrExp;
   atrMean.CopyFrom(src.atrMean);
   rangeAvg=src.rangeAvg;
   plusAvg=src.plusAvg;
   minusAvg=src.minusAvg;
   spreadAvg=src.spreadAvg;
   blendMean.CopyFrom(src.blendMean);
   log.CopyFrom(src.log);
   plusDi=src.plusDi;
   minusDi=src.minusDi;
  }

//+------------------------------------------------------------------+
//| Applies one bar: ATR and its average, DI and ADX, the regime,    |
//| its smoothed value, the signed column and the regime log         |
//+------------------------------------------------------------------+
void CRegimeTape::Step(const RegimeRules &r,const double &high[],const double &low[],
                       const double &close[],const int i,RegimeBar &out)
  {
   double span=high[i]-low[i];
   double trueRange=span;
   double dirRange=NO_VALUE;
   double upMove=NO_VALUE;
   double downMove=NO_VALUE;
   if(i>0)
     {
      trueRange=MathMax(span,MathMax(MathAbs(high[i]-close[i-1]),MathAbs(low[i]-close[i-1])));
      dirRange=trueRange;
      double rise=high[i]-high[i-1];
      double fall=low[i-1]-low[i];
      upMove=(rise>fall && rise>0.0) ? rise : 0.0;
      downMove=(fall>rise && fall>0.0) ? fall : 0.0;
     }
//--- volatility: ATR against its own average
   SeedFeed(atrAvg,trueRange);
   out.avgRange=atrAvg.value;
   if(r.atrAvgExp)
     {
      SeedFeed(atrExp,out.avgRange);
      out.atrAvg=atrExp.value;
     }
   else
      out.atrAvg=atrMean.Feed(out.avgRange);
//--- direction: DI keeps its last valid value when the range average is zero
   SeedFeed(rangeAvg,dirRange);
   SeedFeed(plusAvg,upMove);
   SeedFeed(minusAvg,downMove);
   if(rangeAvg.value!=NO_VALUE && rangeAvg.value!=0.0)
     {
      if(plusAvg.value!=NO_VALUE)
         plusDi=100.0*plusAvg.value/rangeAvg.value;
      if(minusAvg.value!=NO_VALUE)
         minusDi=100.0*minusAvg.value/rangeAvg.value;
     }
   out.plusDi=plusDi;
   out.minusDi=minusDi;
   double spread=NO_VALUE;
   if(plusDi!=NO_VALUE && minusDi!=NO_VALUE)
     {
      double total=plusDi+minusDi;
      spread=MathAbs(plusDi-minusDi)/(total==0.0 ? 1.0 : total);
     }
   SeedFeed(spreadAvg,spread);
   out.strength=(spreadAvg.value==NO_VALUE) ? NO_VALUE : 100.0*spreadAvg.value;
//--- regime: with the ATR filter on, no regime until the ATR average exists
   bool missing=(out.avgRange==NO_VALUE || out.strength==NO_VALUE || plusDi==NO_VALUE || minusDi==NO_VALUE ||
                 (r.quietGate && out.atrAvg==NO_VALUE));
   out.quiet=(r.quietGate && out.avgRange!=NO_VALUE && out.atrAvg!=NO_VALUE && out.avgRange<=out.atrAvg);
   out.weak=(r.weakGate && out.strength!=NO_VALUE && out.strength<=r.adxFloor);
   if(missing)
      out.raw=NO_VALUE;
   else
      if(out.quiet || out.weak)
         out.raw=REGIME_SIDE;
      else
         out.raw=(plusDi>minusDi) ? REGIME_UP : REGIME_DOWN;
   double mean=blendMean.Feed(out.raw);
   out.settled=(out.raw==NO_VALUE || mean==NO_VALUE) ? NO_VALUE : MathFloor(mean/2.0+0.5)*2.0;
//--- column: ADX downward in a trend down, upward otherwise
   out.column=NO_VALUE;
   out.reason=0;
   if(out.settled!=NO_VALUE)
     {
      out.column=(out.settled==REGIME_DOWN) ? -out.strength : out.strength;
      if(out.settled==REGIME_SIDE)
         out.reason=(out.quiet ? 1 : 0)+(out.weak ? 2 : 0);
     }
   log.Add(out.settled,out);
  }

//+------------------------------------------------------------------+
//| Drawing constants                                                |
//+------------------------------------------------------------------+
#define COLUMN_WIDTH 3              // width of the regime columns
#define PANEL_X      6              // panel distance from the left edge
#define PANEL_Y      18             // panel distance from the window top
#define PANEL_PAD    5              // inner margin of the panel
#define LINE_STEP    15             // pixels between panel lines
#define TEXT_FONT    "Arial"        // font of the shares line
#define TITLE_FONT   "Arial Bold"   // font of the regime line
#define TEXT_SIZE    8              // font size of the panel
#define PANEL_GAP    4              // pixels between the panel and the columns
#define ROOM_MAX     0.6            // largest share of the window kept for the panel
#define EDGE_SHARE   0.5            // regime color share in the panel frame
#define TREND_FILL   0.14           // regime color share in a trend box
#define SIDE_FILL    0.10           // regime color share in a sideways box
#define BOX_EDGE     2              // width of the box outline

RegimeRules g_rules;                // engine settings
CRegimeTape g_done;                 // state after the last closed bar
CRegimeTape g_view;                 // state including the bar in progress
RegimeBar   g_bar;                  // result of the bar in progress
int         g_doneBar=-1;           // last closed bar applied
datetime    g_doneTime=0;           // time of that bar
datetime    g_alerted=0;            // bar of the last alert
string      g_short="";             // short name of the indicator
string      g_tag="";               // object prefix, unique per settings
string      g_drawn[];              // objects drawn on the last render
int         g_total=0;              // bars on the chart
int         g_panelBottom=0;        // lowest pixel the panel uses, 0 = no panel
double      g_scaleLow=0.0;         // bottom of the vertical scale last set
double      g_scaleHigh=0.0;        // top of the vertical scale last set
//--- indicator buffers
double      g_column[];             // signed ADX column
double      g_tone[];               // color index of the column
double      g_regime[];             // 1 up, 0 sideways, -1 down
double      g_age[];                // bars in the regime
double      g_adx[];                // ADX

//+------------------------------------------------------------------+
//| Mixes a share of a color over another                            |
//+------------------------------------------------------------------+
color Mix(const color top,const color base,const double share)
  {
   int r=(int)MathRound(share*(top&0xFF)+(1.0-share)*(base&0xFF));
   int g=(int)MathRound(share*((top>>8)&0xFF)+(1.0-share)*((base>>8)&0xFF));
   int b=(int)MathRound(share*((top>>16)&0xFF)+(1.0-share)*((base>>16)&0xFF));
   return((color)(r|(g<<8)|(b<<16)));
  }

//+------------------------------------------------------------------+
//| Color of a regime                                                |
//+------------------------------------------------------------------+
color Tint(const double state)
  {
   if(state==REGIME_UP)
      return(InpUpColor);
   if(state==REGIME_DOWN)
      return(InpDownColor);
   return(InpSideColor);
  }

//+------------------------------------------------------------------+
//| Name of a regime                                                 |
//+------------------------------------------------------------------+
string RegimeName(const double state)
  {
   if(state==REGIME_UP)
      return("TRENDING UP");
   if(state==REGIME_DOWN)
      return("TRENDING DOWN");
   return("RANGING");
  }

//+------------------------------------------------------------------+
//| Records an object name as drawn on this render                   |
//+------------------------------------------------------------------+
void Keep(const string name)
  {
   int n=ArraySize(g_drawn);
   ArrayResize(g_drawn,n+1,16);
   g_drawn[n]=name;
  }

//+------------------------------------------------------------------+
//| Creates or updates a text line of the panel                      |
//+------------------------------------------------------------------+
void PutLine(const string name,const int win,const int xPix,const int yPix,const string caption,
             const string font,const color tint)
  {
   if(ObjectFind(0,name)<0)
     {
      ObjectCreate(0,name,OBJ_LABEL,win,0,0);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,name,OBJPROP_ANCHOR,ANCHOR_LEFT_UPPER);
     }
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,xPix);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,yPix);
   ObjectSetString(0,name,OBJPROP_TEXT,caption);
   ObjectSetString(0,name,OBJPROP_FONT,font);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,TEXT_SIZE);
   ObjectSetInteger(0,name,OBJPROP_COLOR,tint);
   Keep(name);
  }

//+------------------------------------------------------------------+
//| Creates or updates a filled box of the panel                     |
//+------------------------------------------------------------------+
void PutBox(const string name,const int win,const int xPix,const int yPix,const int w,const int h,
            const color paint,const color edge)
  {
   if(ObjectFind(0,name)<0)
     {
      ObjectCreate(0,name,OBJ_RECTANGLE_LABEL,win,0,0);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,name,OBJPROP_BORDER_TYPE,BORDER_FLAT);
     }
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,xPix);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,yPix);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,MathMax(w,1));
   ObjectSetInteger(0,name,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,paint);
   ObjectSetInteger(0,name,OBJPROP_COLOR,edge);
   Keep(name);
  }

//+------------------------------------------------------------------+
//| Pixel width of a text in a font                                  |
//+------------------------------------------------------------------+
int TextWidth(const string caption,const string font)
  {
   uint w=0,h=0;
   TextSetFont(font,-TEXT_SIZE*10);
   TextGetSize(caption,w,h);
   return((int)w);
  }

//+------------------------------------------------------------------+
//| Whole percents of the three regimes, adding up to 100            |
//+------------------------------------------------------------------+
void Percents(const RegimeBar &b,int &pctUp,int &pctSide,int &pctDown)
  {
   pctUp=(int)MathRound(100.0*b.upBars/b.seen);
   pctDown=(int)MathMin(100-pctUp,MathRound(100.0*b.downBars/b.seen));
   pctSide=100-pctUp-pctDown;
  }

//+------------------------------------------------------------------+
//| Creates or updates a rectangle behind the candles, filled or     |
//| drawn as an outline                                              |
//+------------------------------------------------------------------+
void PutRect(const string name,const datetime t1,const double p1,const datetime t2,const double p2,
             const color tint,const bool paint,const int width)
  {
   if(ObjectFind(0,name)<0)
     {
      ObjectCreate(0,name,OBJ_RECTANGLE,0,t1,p1,t2,p2);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,name,OBJPROP_BACK,true);
     }
   ObjectSetInteger(0,name,OBJPROP_FILL,paint);
   ObjectSetInteger(0,name,OBJPROP_WIDTH,width);
   ObjectSetInteger(0,name,OBJPROP_STYLE,STYLE_SOLID);
   ObjectSetInteger(0,name,OBJPROP_TIME,0,t1);
   ObjectSetDouble(0,name,OBJPROP_PRICE,0,p1);
   ObjectSetInteger(0,name,OBJPROP_TIME,1,t2);
   ObjectSetDouble(0,name,OBJPROP_PRICE,1,p2);
   ObjectSetInteger(0,name,OBJPROP_COLOR,tint);
   Keep(name);
  }

//+------------------------------------------------------------------+
//| Boxes every stretch of one regime that ends in the last bars and |
//| lasts at least the shortest length: from its first bar to the    |
//| first bar of the next stretch and from its lowest low to its     |
//| highest high, with a light fill and an outline in its color      |
//+------------------------------------------------------------------+
void DrawBoxes(const datetime &time[],const double &high[],const double &low[],const color back)
  {
   if(InpBoxes==PRICE_BOXES_OFF)
      return;
   int last=g_total-1;
   int oldest=MathMax(last-InpBoxBars+1,0);
   int end=last;
   while(end>=oldest)
     {
      double state=g_regime[end];
      if(state==EMPTY_VALUE)
        {
         end--;
         continue;
        }
      int start=end;
      double top=high[end],bottom=low[end];
      while(start>0 && g_regime[start-1]==state)
        {
         start--;
         top=MathMax(top,high[start]);
         bottom=MathMin(bottom,low[start]);
        }
      bool trend=(state!=0.0);
      if((trend || InpBoxes==PRICE_BOXES_ALL) && end-start+1>=InpBoxMin)
        {
         datetime stop=(end<last) ? time[end+1] : time[last]+PeriodSeconds();
         string id=IntegerToString((long)time[start]);
         color tint=Tint(state*2.0);
         PutRect(g_tag+"zone"+id,time[start],top,stop,bottom,Mix(tint,back,trend ? TREND_FILL : SIDE_FILL),
                 true,1);
         PutRect(g_tag+"edge"+id,time[start],top,stop,bottom,tint,false,BOX_EDGE);
        }
      end=start-1;
     }
  }

//+------------------------------------------------------------------+
//| Draws the zones and the panel of the bar in progress; removes    |
//| the objects that were not drawn again                            |
//+------------------------------------------------------------------+
void Render(const datetime &time[],const double &high[],const double &low[])
  {
   string before[];
   ArrayCopy(before,g_drawn);
   ArrayResize(g_drawn,0,16);
   g_panelBottom=0;
   color ink=(color)ChartGetInteger(0,CHART_COLOR_FOREGROUND);
   color back=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
   DrawBoxes(time,high,low,back);
   int win=ChartWindowFind(0,g_short);
   if(win>0 && g_bar.settled!=NO_VALUE)
     {
      string dot=" "+ShortToString(0x00B7)+" ";
      //--- line 1: regime, age, ADX and the cause of a sideways reading
      string head=RegimeName(g_bar.settled)+dot+IntegerToString(g_bar.age)+
                  (g_bar.age==1 ? " bar" : " bars")+dot+"ADX "+DoubleToString(g_bar.strength,1);
      if(g_bar.reason==1)
         head+=dot+"quiet ATR";
      if(g_bar.reason==2)
         head+=dot+"weak ADX";
      if(g_bar.reason==3)
         head+=dot+"quiet ATR, weak ADX";
      //--- optional line 2: share of each regime over the window
      bool shares=(g_rules.window>0 && g_bar.seen>0);
      string split="";
      if(shares)
        {
         int pUp=0,pSide=0,pDown=0;
         Percents(g_bar,pUp,pSide,pDown);
         split="last "+IntegerToString(g_rules.window)+" bars: up "+IntegerToString(pUp)+"%"+dot+
               "ranging "+IntegerToString(pSide)+"%"+dot+"down "+IntegerToString(pDown)+"%";
        }
      int xPix=PANEL_X+PANEL_PAD;
      int yPix=PANEL_Y+PANEL_PAD;
      int width=TextWidth(head,TITLE_FONT);
      if(shares)
         width=MathMax(width,TextWidth(split,TEXT_FONT));
      int height=(shares ? 2 : 1)*LINE_STEP+PANEL_PAD;
      color tint=Tint(g_bar.settled);
      PutBox(g_tag+"box",win,PANEL_X,PANEL_Y,width+2*PANEL_PAD,height,back,Mix(tint,back,EDGE_SHARE));
      g_panelBottom=PANEL_Y+height+PANEL_GAP;
      PutLine(g_tag+"head",win,xPix,yPix,head,TITLE_FONT,tint);
      if(shares)
         PutLine(g_tag+"split",win,xPix,yPix+LINE_STEP,split,TEXT_FONT,ink);
     }
   for(int k=0; k<ArraySize(before); k++)
     {
      bool still=false;
      for(int j=0; j<ArraySize(g_drawn) && !still; j++)
         still=(g_drawn[j]==before[k]);
      if(!still)
         ObjectDelete(0,before[k]);
     }
   FitScale();
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Fits the vertical scale to the visible columns and keeps the top |
//| of the window, where the panel sits, free of columns; returns    |
//| true when the scale changed                                      |
//+------------------------------------------------------------------+
bool FitScale(void)
  {
   int win=ChartWindowFind(0,g_short);
   if(win<1 || g_total<1)
      return(false);
   int height=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,win);
   int left=g_total-1-(int)ChartGetInteger(0,CHART_FIRST_VISIBLE_BAR);
   int right=MathMin(g_total-1,left+(int)ChartGetInteger(0,CHART_WIDTH_IN_BARS)-1);
   left=MathMax(left,0);
   double top=0.0,bottom=0.0;
   bool any=false;
   for(int i=left; i<=right; i++)
      if(g_column[i]!=EMPTY_VALUE)
        {
         top=MathMax(top,g_column[i]);
         bottom=MathMin(bottom,g_column[i]);
         any=true;
        }
   if(!any || height<=0 || top-bottom<=0.0)
      return(false);
//--- the share of the window above the highest column equals the panel share
   double room=MathMin((double)g_panelBottom/height,ROOM_MAX);
   double low=bottom-0.03*(top-bottom);
   double high=(top-room*low)/(1.0-room);
   if(MathAbs(high-g_scaleHigh)<1e-9 && MathAbs(low-g_scaleLow)<1e-9)
      return(false);
   g_scaleLow=low;
   g_scaleHigh=high;
   IndicatorSetDouble(INDICATOR_MINIMUM,low);
   IndicatorSetDouble(INDICATOR_MAXIMUM,high);
   return(true);
  }

//+------------------------------------------------------------------+
//| Deletes every object of the indicator                            |
//+------------------------------------------------------------------+
void Wipe(void)
  {
   ObjectsDeleteAll(0,g_tag);
   ArrayResize(g_drawn,0);
  }

//+------------------------------------------------------------------+
//| Writes the column and the data values of bar i                   |
//+------------------------------------------------------------------+
void WriteBar(const RegimeBar &b,const int i)
  {
   if(b.settled==NO_VALUE)
     {
      g_column[i]=EMPTY_VALUE;
      g_tone[i]=0;
      g_regime[i]=EMPTY_VALUE;
      g_age[i]=EMPTY_VALUE;
      g_adx[i]=(b.strength==NO_VALUE) ? EMPTY_VALUE : b.strength;
      return;
     }
   g_column[i]=b.column;
   g_tone[i]=(b.settled==REGIME_UP) ? 0 : (b.settled==REGIME_SIDE ? 1 : 2);
   g_regime[i]=b.settled/2.0;
   g_age[i]=b.age;
   g_adx[i]=b.strength;
  }

//+------------------------------------------------------------------+
//| Sends one alert when a closed bar starts a new regime            |
//+------------------------------------------------------------------+
void Announce(const RegimeBar &b,const datetime bar)
  {
   if(!InpAlert || bar<=g_alerted || b.age!=1 || b.prior==NO_VALUE)
      return;
   g_alerted=bar;
   string tf=StringSubstr(EnumToString(_Period),7);
   Alert(_Symbol+" "+tf+" | "+RegimeName(b.settled)+" after "+IntegerToString(b.priorAge)+
         " bars "+RegimeName(b.prior)+" | ADX "+DoubleToString(b.strength,1));
  }

//+------------------------------------------------------------------+
//| Indicator initialization: settings and buffers                   |
//+------------------------------------------------------------------+
int OnInit(void)
  {
   if(InpDirPeriod<1 || InpDirPeriod>50 || InpAdxLevel<0 || InpAtrPeriod<1 || InpAtrAvgPeriod<0 ||
      InpBlend<1 || InpBlend>5 || InpWindow<0 || InpBoxBars<1 || InpBoxMin<1)
     {
      Print("ADX and DI period 1 to 50, ATR period, boxed bars and box length 1 or more, levels, ",
            "averages and shares 0 or more, smoothing 1 to 5");
      return(INIT_PARAMETERS_INCORRECT);
     }
//--- a zero level or a zero average period switches that sideways filter off
   g_rules.quietGate=(InpAtrAvgPeriod>0);
   g_rules.atrSpan=InpAtrPeriod;
   g_rules.atrAvgExp=(InpAtrAvgType==ATR_AVERAGE_EXPONENTIAL);
   g_rules.atrAvgSpan=MathMax(InpAtrAvgPeriod,1);
   g_rules.weakGate=(InpAdxLevel>0);
   g_rules.adxSpan=InpDirPeriod;
   g_rules.dirSpan=InpDirPeriod;
   g_rules.adxFloor=InpAdxLevel;
   g_rules.blend=InpBlend;
   g_rules.window=InpWindow;
   SetIndexBuffer(0,g_column,INDICATOR_DATA);
   SetIndexBuffer(1,g_tone,INDICATOR_COLOR_INDEX);
   SetIndexBuffer(2,g_regime,INDICATOR_DATA);
   SetIndexBuffer(3,g_age,INDICATOR_DATA);
   SetIndexBuffer(4,g_adx,INDICATOR_DATA);
   for(int p=0; p<4; p++)
      PlotIndexSetDouble(p,PLOT_EMPTY_VALUE,EMPTY_VALUE);
   PlotIndexSetInteger(0,PLOT_LINE_WIDTH,COLUMN_WIDTH);
   PlotIndexSetInteger(0,PLOT_COLOR_INDEXES,3);
   PlotIndexSetInteger(0,PLOT_LINE_COLOR,0,InpUpColor);
   PlotIndexSetInteger(0,PLOT_LINE_COLOR,1,InpSideColor);
   PlotIndexSetInteger(0,PLOT_LINE_COLOR,2,InpDownColor);
//--- zero line, and the ADX level on both sides when that filter is on
   color ink=(color)ChartGetInteger(0,CHART_COLOR_FOREGROUND);
   color back=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
   int levels=(g_rules.weakGate ? 3 : 1);
   IndicatorSetInteger(INDICATOR_LEVELS,levels);
   IndicatorSetDouble(INDICATOR_LEVELVALUE,0,0.0);
   IndicatorSetInteger(INDICATOR_LEVELCOLOR,0,Mix(ink,back,0.5));
   IndicatorSetInteger(INDICATOR_LEVELSTYLE,0,STYLE_SOLID);
   if(g_rules.weakGate)
      for(int k=1; k<3; k++)
        {
         IndicatorSetDouble(INDICATOR_LEVELVALUE,k,k==1 ? InpAdxLevel : -InpAdxLevel);
         IndicatorSetInteger(INDICATOR_LEVELCOLOR,k,Mix(ink,back,0.5));
         IndicatorSetInteger(INDICATOR_LEVELSTYLE,k,STYLE_DOT);
        }
//--- name and object prefix carry the settings, so two copies on one chart keep apart;
//--- with the default settings the name stays the plain one
   string key=StringFormat("%d,%g,%d,%d",InpDirPeriod,InpAdxLevel,InpAtrPeriod,InpAtrAvgPeriod);
   bool   plain=(InpDirPeriod==14 && InpAdxLevel==25 && InpAtrPeriod==14 && InpAtrAvgPeriod==0);
   g_short=(plain ? "Trend Regime Indicator" : "Trend Regime Indicator ("+key+")");
   g_tag="TRM_"+key+"_";
   IndicatorSetString(INDICATOR_SHORTNAME,g_short);
   IndicatorSetInteger(INDICATOR_DIGITS,1);
   g_doneBar=-1;
   g_done.Clear(g_rules);
   Wipe();
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Indicator deinitialization: removes the drawings                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   Wipe();
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Indicator iteration: confirms closed bars, previews the open one |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
                const double &open[],const double &high[],const double &low[],
                const double &close[],const long &tick_volume[],const long &volume[],
                const int &spread[])
  {
   if(rates_total<2)
      return(0);
   g_total=rates_total;
//--- history changed or first run: replay from the first bar
   if(prev_calculated==0 || g_doneBar>rates_total-2 ||
      (g_doneBar>=0 && time[g_doneBar]!=g_doneTime))
     {
      g_done.Clear(g_rules);
      g_doneBar=-1;
      g_alerted=time[rates_total-2];
     }
   RegimeBar b;
   for(int i=g_doneBar+1; i<=rates_total-2; i++)
     {
      g_done.Step(g_rules,high,low,close,i,b);
      WriteBar(b,i);
      if(i==rates_total-2)
         Announce(b,time[i]);
     }
   g_doneBar=rates_total-2;
   g_doneTime=time[g_doneBar];
//--- the bar in progress is applied to a copy, never to the confirmed state
   int last=rates_total-1;
   g_view.CopyFrom(g_done);
   g_view.Step(g_rules,high,low,close,last,g_bar);
   WriteBar(g_bar,last);
   Render(time,high,low);
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Chart event: refits the scale when the chart scrolls or resizes  |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(id==CHARTEVENT_CHART_CHANGE && FitScale())
      ChartRedraw(0);
  }
//+------------------------------------------------------------------+

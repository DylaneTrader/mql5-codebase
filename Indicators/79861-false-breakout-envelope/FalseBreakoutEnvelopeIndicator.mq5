//+------------------------------------------------------------------+
//|                               FalseBreakoutEnvelopeIndicator.mq5 |
//|                                                     Bruno Myrrha |
//+------------------------------------------------------------------+
//| Purpose:      Draws a volatility envelope, an exponential        |
//|               average of the close plus and minus a multiple of  |
//|               the average true range. It flags false breakouts,  |
//|               bars that poke through a band or close back inside |
//|               after a short stay outside. Each flag opens a      |
//|               setup drawn as a filled zone from the entry to     |
//|               the moving midline, with a thick stop line beyond  |
//|               the recent extreme; the zone turns dark on a hit   |
//|               and pale on a stop, and a tag on its target edge   |
//|               names the outcome. A label starting at the flag    |
//|               candle names the false break with the hit rate of  |
//|               earlier setups of the same side and RSI zone. A    |
//|               card in a free left corner holds a legend of the   |
//|               marks and the hit rate of each RSI zone; the       |
//|               column of each flag on screen is outlined and      |
//|               shows the rate of its label.                       |
//| Failure mode: The bar in progress is recalculated on every tick  |
//|               from the confirmed state, so a flag on it can      |
//|               disappear until the bar closes. The hit rate is    |
//|               shown only once a zone has the minimum sample.     |
//| Dependencies: none (chart objects and indicator buffers)         |
//| Part of:      FalseBreakoutEnvelopeIndicator                     |
//+------------------------------------------------------------------+

#property copyright "Bruno Nunes Myrrha Ribeiro"
#property link      "https://www.mql5.com/en/users/bruno_myrrha"
#property version   "1.08"
#property description "Volatility envelope that marks false breakouts back inside the bands,"
#property description "tracks each setup as a zone to the moving midline or the stop, and"
#property description "charts the hit rate of earlier setups for every RSI zone."
#property indicator_chart_window
#property indicator_buffers 7
#property indicator_plots   5
#property indicator_type1   DRAW_FILLING
#property indicator_type2   DRAW_FILLING
#property indicator_type3   DRAW_LINE
#property indicator_width3  2
#property indicator_label3  "Upper band"
#property indicator_type4   DRAW_LINE
#property indicator_width4  2
#property indicator_label4  "Lower band"
#property indicator_type5   DRAW_LINE
#property indicator_style5  STYLE_DASH
#property indicator_label5  "Midline"

//+------------------------------------------------------------------+
//| Option list: label text size                                     |
//+------------------------------------------------------------------+
enum ENUM_FBE_TEXT
  {
   FBE_TEXT_TINY=9,                 // tiny
   FBE_TEXT_SMALL=10,               // small
   FBE_TEXT_NORMAL=11,              // normal
   FBE_TEXT_LARGE=12,               // large
   FBE_TEXT_HUGE=16                 // huge
  };

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Envelope"
input int           InpLength    = 55;              // average and range length, bars
input double        InpWidth     = 4.0;             // band distance, x average true range
input group "Setups"
input int           InpOutside   = 10;              // max bars outside before a return is not a false break
input int           InpSpacing   = 10;              // min bars between two signals
input double        InpStopPad   = 0.5;             // stop padding, x ATR(100)
input int           InpMinCases  = 5;               // cases an RSI zone needs before showing a rate
input group "History"
input int           InpHistory   = 5000;            // track setups in the last N bars
input int           InpMaxSetups = 500;             // setups kept on the chart, oldest go first
input group "Look"
input bool          InpPanel     = true;            // hit rate panel by RSI zone
input color         InpBullColor = C'35,120,200';   // long side: lower band, zones, labels
input color         InpBearColor = C'225,105,30';   // short side: upper band, zones, labels
input color         InpMidColor  = C'140,140,150';  // midline and panel text
input ENUM_FBE_TEXT InpTextSize  = FBE_TEXT_SMALL;  // label text size

//+------------------------------------------------------------------+
//| Engine constants                                                 |
//+------------------------------------------------------------------+
#define RSI_BARS     20             // RSI length used to file each setup
#define STOP_BARS    100            // average true range length of the stop padding
#define RSI_ZONES    11             // RSI zones, round(RSI / 10) from 0 to 10
#define LONG_SIDE    0              // setup that expects a rise to the midline
#define SHORT_SIDE   1              // setup that expects a drop to the midline
#define NEVER        -1000000       // bar index of a flag that never happened
#define NO_RATE      -1             // rate of a zone below the minimum sample
#define REACH_BARS   10             // bars an open setup reaches past the last bar

//+------------------------------------------------------------------+
//| Settings the engine runs with                                    |
//+------------------------------------------------------------------+
struct TrapRules
  {
   int               length;        // average and range length
   double            width;         // band distance in average true ranges
   int               outside;       // max bars outside before a return is no trap
   int               spacing;       // min bars between two flags
   double            stopPad;       // stop padding in ATR(STOP_BARS)
   int               minCases;      // resolved setups a zone needs for a rate
   int               firstBar;      // first bar index that may open a setup
   int               maxSetups;     // setups kept in the book
  };

//+------------------------------------------------------------------+
//| Average seeded with the plain mean of its first values           |
//+------------------------------------------------------------------+
struct SeededMean
  {
   int               period;        // values in the seed
   double            weight;        // weight of the newest value once seeded
   int               count;         // values received so far
   double            sum;           // running sum while seeding
   double            value;         // current average
  };

//+------------------------------------------------------------------+
//| Prepares an average for a new series                             |
//+------------------------------------------------------------------+
void MeanStart(SeededMean &m,const int period,const double weight)
  {
   m.period=period;
   m.weight=weight;
   m.count=0;
   m.sum=0.0;
   m.value=0.0;
  }

//+------------------------------------------------------------------+
//| Adds one value: mean of the first period values, then recursive  |
//+------------------------------------------------------------------+
void MeanAdd(SeededMean &m,const double x)
  {
   m.count++;
   if(m.count<m.period)
     {
      m.sum+=x;
      return;
     }
   if(m.count==m.period)
     {
      m.sum+=x;
      m.value=m.sum/m.period;
      return;
     }
   m.value=m.weight*x+(1.0-m.weight)*m.value;
  }

//+------------------------------------------------------------------+
//| True once the average has its seed                               |
//+------------------------------------------------------------------+
bool MeanReady(const SeededMean &m)
  {
   return(m.count>=m.period);
  }

//+------------------------------------------------------------------+
//| Hit rate in percent, NO_RATE below the minimum sample            |
//+------------------------------------------------------------------+
int HitRate(const int hitCount,const int total,const int minCases)
  {
   if(total<=0 || total<minCases)
      return(NO_RATE);
   return((int)MathRound(((double)hitCount/total)*100.0));
  }

//+------------------------------------------------------------------+
//| One tracked setup, from its flag to the target or the stop       |
//+------------------------------------------------------------------+
struct TrapSetup
  {
   int               side;          // LONG_SIDE or SHORT_SIDE
   int               flagBar;       // bar index of the flag
   datetime          flagTime;      // open time of the flag bar
   double            entry;         // close of the flag bar
   double            extreme;       // lowest low (long) or highest high (short) of two bars
   double            target;        // midline the setup is checked against, moves with it
   double            stop;          // stop price, beyond the extreme
   int               rsi;           // rounded RSI at the flag
   int               zone;          // RSI zone at the flag
   int               pastHits;      // earlier setups of the zone that hit the target
   int               pastTotal;     // earlier setups of the zone that were resolved
   int               rate;          // hit rate in percent, NO_RATE below the sample
   int               endBar;        // bar index of the outcome, -1 while open
   datetime          endTime;       // open time of the outcome bar
   bool              hit;           // the target was reached first
  };

//+------------------------------------------------------------------+
//| Envelope, flags and setup book, advanced one bar at a time       |
//+------------------------------------------------------------------+
class CTrapEngine
  {
public:
   TrapRules         rules;         // settings
   SeededMean        mid;           // exponential average of the close
   SeededMean        span;          // average true range of the envelope
   SeededMean        pad;           // average true range of the stop padding
   SeededMean        gain;          // average rise, RSI
   SeededMean        loss;          // average fall, RSI
   int               bars;          // bars applied so far
   double            lastClose;     // close of the previous bar
   double            lastHigh;      // high of the previous bar
   double            lastLow;       // low of the previous bar
   int               runAbove;      // bars in a row with the high above the upper band
   int               runBelow;      // bars in a row with the low below the lower band
   int               lastFlag;      // bar index of the latest flag, either side
   int               opened;        // setups opened so far
   int               resolved[2][RSI_ZONES]; // resolved setups per side and RSI zone
   int               hits[2][RSI_ZONES];     // setups that hit the target
   int               live[2];       // index in book of the open setup per side, -1 if none
   TrapSetup         book[];        // kept setups, oldest first
   //--- outputs of the latest bar
   bool              bandsReady;    // envelope has its seed
   double            upper;         // upper band
   double            lower;         // lower band
   double            middle;        // midline
   double            edge;          // depth of the shaded edge outside each band
   bool              rsiReady;      // RSI has its seed
   double            rsiValue;      // RSI
   bool              trapLong;      // false break of the lower band
   bool              trapShort;     // false break of the upper band
   bool              flagLong;      // long flag after the spacing rule
   bool              flagShort;     // short flag after the spacing rule
   //--- starts over with new settings
   void              Reset(const TrapRules &r);
   //--- takes a full copy of another engine
   void              CopyFrom(const CTrapEngine &src);
   //--- applies bar i; bars must arrive in order from index 0
   void              Step(const int i,const datetime t,const double o,const double h,
                          const double l,const double c);
   //--- setups in the book
   int               Setups(void) const { return(ArraySize(book)); }
private:
   //--- removes the oldest resolved setup when the book is full
   void              MakeRoom(void);
   //--- opens a setup on the flag bar
   void              Open(const int side,const int i,const datetime t,const double h,
                          const double l,const double c,const double padding);
   //--- checks the open setup of one side against bar i and the moving target
   void              Settle(const int side,const int i,const datetime t,const double h,
                            const double l,const double target);
  };

//+------------------------------------------------------------------+
//| Clears the state and the book                                    |
//+------------------------------------------------------------------+
void CTrapEngine::Reset(const TrapRules &r)
  {
   rules=r;
   MeanStart(mid,r.length,2.0/(r.length+1));
   MeanStart(span,r.length,1.0/r.length);
   MeanStart(pad,STOP_BARS,1.0/STOP_BARS);
   MeanStart(gain,RSI_BARS,1.0/RSI_BARS);
   MeanStart(loss,RSI_BARS,1.0/RSI_BARS);
   bars=0;
   lastClose=0.0;
   lastHigh=0.0;
   lastLow=0.0;
   runAbove=0;
   runBelow=0;
   lastFlag=NEVER;
   opened=0;
   for(int s=0; s<2; s++)
     {
      live[s]=-1;
      for(int z=0; z<RSI_ZONES; z++)
        {
         resolved[s][z]=0;
         hits[s][z]=0;
        }
     }
   ArrayResize(book,0,256);
   bandsReady=false;
   upper=0.0;
   lower=0.0;
   middle=0.0;
   edge=0.0;
   rsiReady=false;
   rsiValue=0.0;
   trapLong=false;
   trapShort=false;
   flagLong=false;
   flagShort=false;
  }

//+------------------------------------------------------------------+
//| Copies every field of another engine                             |
//+------------------------------------------------------------------+
void CTrapEngine::CopyFrom(const CTrapEngine &src)
  {
   rules=src.rules;
   mid=src.mid;
   span=src.span;
   pad=src.pad;
   gain=src.gain;
   loss=src.loss;
   bars=src.bars;
   lastClose=src.lastClose;
   lastHigh=src.lastHigh;
   lastLow=src.lastLow;
   runAbove=src.runAbove;
   runBelow=src.runBelow;
   lastFlag=src.lastFlag;
   opened=src.opened;
   for(int s=0; s<2; s++)
     {
      live[s]=src.live[s];
      for(int z=0; z<RSI_ZONES; z++)
        {
         resolved[s][z]=src.resolved[s][z];
         hits[s][z]=src.hits[s][z];
        }
     }
   ArrayResize(book,0,256);
   if(ArraySize(src.book)>0)
      ArrayCopy(book,src.book);
   bandsReady=src.bandsReady;
   upper=src.upper;
   lower=src.lower;
   middle=src.middle;
   edge=src.edge;
   rsiReady=src.rsiReady;
   rsiValue=src.rsiValue;
   trapLong=src.trapLong;
   trapShort=src.trapShort;
   flagLong=src.flagLong;
   flagShort=src.flagShort;
  }

//+------------------------------------------------------------------+
//| Applies one bar: averages, envelope, false breaks, spacing, then |
//| opens and settles the setups of each side                        |
//+------------------------------------------------------------------+
void CTrapEngine::Step(const int i,const datetime t,const double o,const double h,
                       const double l,const double c)
  {
   bool   first=(bars==0);
   double before=middle;
   double range=first ? h-l : MathMax(h,lastClose)-MathMin(l,lastClose);
   MeanAdd(mid,c);
   MeanAdd(span,range);
   MeanAdd(pad,range);
   if(!first)
     {
      double move=c-lastClose;
      MeanAdd(gain,MathMax(move,0.0));
      MeanAdd(loss,MathMax(-move,0.0));
     }
//--- envelope
   bandsReady=(MeanReady(mid) && MeanReady(span));
   middle=mid.value;
   upper=middle+rules.width*span.value;
   lower=middle-rules.width*span.value;
   edge=0.5*span.value;
   rsiReady=(MeanReady(gain) && MeanReady(loss));
   if(loss.value>0.0)
      rsiValue=100.0-100.0/(1.0+gain.value/loss.value);
   else
      rsiValue=(gain.value>0.0) ? 100.0 : 50.0;
//--- a false break returns inside the band within the allowed stay outside
   trapShort=false;
   trapLong=false;
   if(bandsReady && !first)
     {
      bool pokedUp=(h>upper && lastClose<upper);
      bool cameDown=(lastClose>upper);
      trapShort=(c<upper && runAbove<=rules.outside && (pokedUp || cameDown));
      bool pokedDown=(l<lower && lastClose>lower);
      bool cameUp=(lastClose<lower);
      trapLong=(c>lower && runBelow<=rules.outside && (pokedDown || cameUp));
     }
   runAbove=(bandsReady && h>upper) ? runAbove+1 : 0;
   runBelow=(bandsReady && l<lower) ? runBelow+1 : 0;
//--- one flag per spacing window, shared by both sides
   bool spaced=(i-lastFlag>=rules.spacing);
   flagLong=(trapLong && spaced);
   flagShort=(trapShort && spaced);
   if(flagLong || flagShort)
      lastFlag=i;
//--- setups; the target of an open setup is the midline known when the bar opened
   double padding=MeanReady(pad) ? pad.value*rules.stopPad : 0.0;
   bool   canOpen=(!first && rsiReady && MeanReady(pad) && i>=rules.firstBar);
   if(flagLong && live[LONG_SIDE]<0 && canOpen)
      Open(LONG_SIDE,i,t,h,l,c,padding);
   Settle(LONG_SIDE,i,t,h,l,before);
   if(flagShort && live[SHORT_SIDE]<0 && canOpen)
      Open(SHORT_SIDE,i,t,h,l,c,padding);
   Settle(SHORT_SIDE,i,t,h,l,before);
   lastClose=c;
   lastHigh=h;
   lastLow=l;
   bars++;
  }

//+------------------------------------------------------------------+
//| Drops the oldest resolved setup once the book is full; open      |
//| setups are never dropped                                         |
//+------------------------------------------------------------------+
void CTrapEngine::MakeRoom(void)
  {
   int n=ArraySize(book);
   if(n<rules.maxSetups)
      return;
   for(int k=0; k<n; k++)
     {
      if(book[k].endBar<0)
         continue;
      ArrayRemove(book,k,1);
      for(int s=0; s<2; s++)
         if(live[s]>k)
            live[s]--;
      return;
     }
  }

//+------------------------------------------------------------------+
//| Opens a setup and files it under the side and RSI zone           |
//+------------------------------------------------------------------+
void CTrapEngine::Open(const int side,const int i,const datetime t,const double h,
                       const double l,const double c,const double padding)
  {
   MakeRoom();
   int n=ArraySize(book);
   ArrayResize(book,n+1,256);
   int zone=(int)MathRound(rsiValue/10.0);
   zone=MathMax(0,MathMin(RSI_ZONES-1,zone));
   book[n].side=side;
   book[n].flagBar=i;
   book[n].flagTime=t;
   book[n].entry=c;
   book[n].extreme=(side==LONG_SIDE) ? MathMin(l,lastLow) : MathMax(h,lastHigh);
   book[n].target=middle;
   book[n].stop=(side==LONG_SIDE) ? book[n].extreme-padding : book[n].extreme+padding;
   book[n].rsi=(int)MathRound(rsiValue);
   book[n].zone=zone;
   book[n].pastHits=hits[side][zone];
   book[n].pastTotal=resolved[side][zone];
   book[n].rate=HitRate(hits[side][zone],resolved[side][zone],rules.minCases);
   book[n].endBar=-1;
   book[n].endTime=0;
   book[n].hit=false;
   live[side]=n;
   opened++;
  }

//+------------------------------------------------------------------+
//| From the bar after the flag: target first, then stop; the target |
//| is the midline of the previous bar                               |
//+------------------------------------------------------------------+
void CTrapEngine::Settle(const int side,const int i,const datetime t,const double h,
                         const double l,const double target)
  {
   int k=live[side];
   if(k<0 || i<=book[k].flagBar)
      return;
   book[k].target=target;
   bool reached=(side==LONG_SIDE) ? (h>=target) : (l<=target);
   bool stopped=(side==LONG_SIDE) ? (l<book[k].stop) : (h>book[k].stop);
   if(!reached && !stopped)
      return;
   int zone=book[k].zone;
   resolved[side][zone]++;
   if(reached)
      hits[side][zone]++;
   book[k].endBar=i;
   book[k].endTime=t;
   book[k].hit=reached;
   live[side]=-1;
  }

//+------------------------------------------------------------------+
//| Last bar a setup zone covers before the overlap rule             |
//+------------------------------------------------------------------+
int ZoneEnd(const TrapSetup &s,const int last)
  {
   return(s.endBar>=0 ? s.endBar : last+REACH_BARS);
  }

//+------------------------------------------------------------------+
//| True when two zones share bars and a price range                 |
//+------------------------------------------------------------------+
bool ZonesOverlap(const TrapSetup &a,const int endA,const TrapSetup &b,const int endB)
  {
   if(a.flagBar>endB || b.flagBar>endA)
      return(false);
   double aLow=MathMin(a.entry,a.target),aHigh=MathMax(a.entry,a.target);
   double bLow=MathMin(b.entry,b.target),bHigh=MathMax(b.entry,b.target);
   return(aLow<bHigh && bLow<aHigh);
  }

//+------------------------------------------------------------------+
//| Drawn end of every zone: an older zone that shares bars and      |
//| prices with a newer one stops the bar before the newer flag, so  |
//| no two zones are ever stacked                                    |
//+------------------------------------------------------------------+
void ZoneEnds(const CTrapEngine &e,const int last,int &ends[])
  {
   int n=e.Setups();
   ArrayResize(ends,n);
   for(int k=0; k<n; k++)
      ends[k]=ZoneEnd(e.book[k],last);
   for(int k=0; k<n; k++)
      for(int j=k+1; j<n; j++)
        {
         if(e.book[j].flagBar>ends[k])
            break;
         if(ZonesOverlap(e.book[k],ends[k],e.book[j],ends[j]))
            ends[k]=e.book[j].flagBar-1;
        }
  }

//+------------------------------------------------------------------+
//| Drawing constants                                                |
//+------------------------------------------------------------------+
#define TAG          "FBE_"         // prefix of every chart object
#define TEXT_FONT    "Arial"        // label and panel font
#define SHADE_OPEN   0.22           // zone tint while the setup is open
#define SHADE_HIT    0.42           // zone tint after a hit
#define SHADE_MISS   0.09           // zone tint after a stop
#define SHADE_STOP   0.45           // stop line: share of black mixed into the side color
#define STRIP_WIDTH  4              // stop line width, pixels
#define PANEL_W      330            // panel width, pixels
#define PANEL_H      218            // panel height, pixels
#define PANEL_GAP    10             // panel distance from the chart corner
#define PANEL_LIFT   40             // extra lift, keeps the panel clear of the terminal logo
#define PANEL_FONT   10             // panel text size, points
#define BAR_LEFT     84             // x of the first zone column
#define BAR_STEP     22             // distance between two zone columns
#define BAR_WIDTH    14             // zone column width
#define BAR_TALL     22             // column height of a 100 percent rate

//+------------------------------------------------------------------+
//| Globals: engine copies, buffers and drawing state                |
//+------------------------------------------------------------------+
CTrapEngine g_base;                 // state confirmed up to the last closed bar
CTrapEngine g_view;                 // copy with the bar in progress applied
int         g_closed=0;             // closed bars already applied to g_base
double      g_edgeUp[];             // outer edge of the upper shade
double      g_bandUp[];             // upper band, inner edge of the upper shade
double      g_bandDown[];           // lower band, inner edge of the lower shade
double      g_edgeDown[];           // outer edge of the lower shade
double      g_upper[];              // upper band line
double      g_lower[];              // lower band line
double      g_middle[];             // midline
color       g_back=clrNONE;         // chart background the tints were made for
string      g_drawn[];              // fingerprint of each setup as drawn
string      g_panelPrint="";        // fingerprint of the panel as drawn
int         g_last=-1;              // index of the bar in progress
bool        g_cardLow=true;         // card in the lower left corner, else the upper left

//+------------------------------------------------------------------+
//| Mixes a color into the background; with keepBlock each channel   |
//| stays in the 64-level block of the background so a filled plot   |
//| keeps the candles readable                                       |
//+------------------------------------------------------------------+
color Blend(const color ink,const color back,const double share,const bool keepBlock)
  {
   int out[3];
   for(int c=0; c<3; c++)
     {
      int b=(int)((back>>(8*c))&0xFF);
      int f=(int)((ink>>(8*c))&0xFF);
      int v=(int)MathRound(b+(f-b)*share);
      if(keepBlock)
        {
         int lo=(b/64)*64;
         v=MathMax(lo,MathMin(lo+63,v));
        }
      out[c]=MathMax(0,MathMin(255,v));
     }
   return((color)(out[0]|(out[1]<<8)|(out[2]<<16)));
  }

//+------------------------------------------------------------------+
//| Sets line and shade colors for the current chart background      |
//+------------------------------------------------------------------+
void PaintPlots(void)
  {
   color back=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
   g_back=back;
//--- the edge buffers stay for the card placement, not drawn
   PlotIndexSetInteger(0,PLOT_LINE_COLOR,0,clrNONE);
   PlotIndexSetInteger(0,PLOT_LINE_COLOR,1,clrNONE);
   PlotIndexSetInteger(1,PLOT_LINE_COLOR,0,clrNONE);
   PlotIndexSetInteger(1,PLOT_LINE_COLOR,1,clrNONE);
   PlotIndexSetInteger(2,PLOT_LINE_COLOR,InpBearColor);
   PlotIndexSetInteger(3,PLOT_LINE_COLOR,InpBullColor);
   PlotIndexSetInteger(4,PLOT_LINE_COLOR,Blend(InpMidColor,back,0.7,false));
  }

//+------------------------------------------------------------------+
//| Writes the envelope of bar i from an engine                      |
//+------------------------------------------------------------------+
void WriteBar(const int i,const CTrapEngine &e)
  {
   if(!e.bandsReady)
     {
      g_edgeUp[i]=EMPTY_VALUE;
      g_bandUp[i]=EMPTY_VALUE;
      g_bandDown[i]=EMPTY_VALUE;
      g_edgeDown[i]=EMPTY_VALUE;
      g_upper[i]=EMPTY_VALUE;
      g_lower[i]=EMPTY_VALUE;
      g_middle[i]=EMPTY_VALUE;
      return;
     }
   g_edgeUp[i]=e.upper+e.edge;
   g_bandUp[i]=e.upper;
   g_bandDown[i]=e.lower;
   g_edgeDown[i]=e.lower-e.edge;
   g_upper[i]=e.upper;
   g_lower[i]=e.lower;
   g_middle[i]=e.middle;
  }

//+------------------------------------------------------------------+
//| Open time of a bar index, past the last bar by whole periods     |
//+------------------------------------------------------------------+
datetime BarTime(const datetime &time[],const int last,const int index)
  {
   if(index<=last)
      return(time[index]);
   return(time[last]+(datetime)((index-last)*PeriodSeconds()));
  }

//+------------------------------------------------------------------+
//| One-line label: arrow, hit rate when the sample allows, sample   |
//+------------------------------------------------------------------+
string LabelText(const TrapSetup &s)
  {
   string arrow=ShortToString((ushort)(s.side==LONG_SIDE ? 0x25B2 : 0x25BC));
   string name=arrow+(s.side==LONG_SIDE ? " BUY false break" : " SELL false break");
   if(s.rate==NO_RATE)
      return(StringFormat("%s, %d/%d won so far, RSI %d",name,s.pastHits,s.pastTotal,s.rsi));
   string dot=" "+ShortToString(0x00B7)+" ";
   return(StringFormat("%s%s%d%% win%sRSI %d",name,dot,s.rate,dot,s.rsi));
  }

//+------------------------------------------------------------------+
//| Outcome tag on the target edge of a zone                         |
//+------------------------------------------------------------------+
string OutcomeText(const TrapSetup &s)
  {
   if(s.endBar<0)
      return("target");
   return(s.hit ? "target hit" : "stopped out");
  }

//+------------------------------------------------------------------+
//| Creates a hidden, unselectable object when it is missing         |
//+------------------------------------------------------------------+
void Ensure(const string name,const ENUM_OBJECT kind,const bool behind)
  {
   if(ObjectFind(0,name)>=0)
      return;
   ObjectCreate(0,name,kind,0,0,0);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_BACK,behind);
  }

//+------------------------------------------------------------------+
//| Places a filled rectangle behind the candles                     |
//+------------------------------------------------------------------+
void PutBox(const string name,const datetime t1,const double p1,const datetime t2,
            const double p2,const color fill,const string tip)
  {
   Ensure(name,OBJ_RECTANGLE,true);
   ObjectSetInteger(0,name,OBJPROP_TIME,0,t1);
   ObjectSetDouble(0,name,OBJPROP_PRICE,0,p1);
   ObjectSetInteger(0,name,OBJPROP_TIME,1,t2);
   ObjectSetDouble(0,name,OBJPROP_PRICE,1,p2);
   ObjectSetInteger(0,name,OBJPROP_COLOR,fill);
   ObjectSetInteger(0,name,OBJPROP_FILL,true);
   ObjectSetString(0,name,OBJPROP_TOOLTIP,tip);
  }

//+------------------------------------------------------------------+
//| Places the stop as a thick line; a filled rectangle would mix    |
//| its color with the band shade it crosses                         |
//+------------------------------------------------------------------+
void PutStrip(const string name,const datetime t1,const datetime t2,const double price,
              const color ink)
  {
   Ensure(name,OBJ_TREND,false);
   ObjectSetInteger(0,name,OBJPROP_TIME,0,t1);
   ObjectSetDouble(0,name,OBJPROP_PRICE,0,price);
   ObjectSetInteger(0,name,OBJPROP_TIME,1,t2);
   ObjectSetDouble(0,name,OBJPROP_PRICE,1,price);
   ObjectSetInteger(0,name,OBJPROP_COLOR,ink);
   ObjectSetInteger(0,name,OBJPROP_WIDTH,STRIP_WIDTH);
   ObjectSetInteger(0,name,OBJPROP_RAY_RIGHT,false);
   ObjectSetString(0,name,OBJPROP_TOOLTIP,"stop");
  }

//+------------------------------------------------------------------+
//| Deletes the objects of one book slot                             |
//+------------------------------------------------------------------+
void Erase(const int k)
  {
   string base=TAG+IntegerToString(k);
   ObjectDelete(0,base+"z");
   ObjectDelete(0,base+"s");
   ObjectDelete(0,base+"l");
   ObjectDelete(0,base+"t");
  }

//+------------------------------------------------------------------+
//| Draws one setup: zone to the target, stop band and label         |
//+------------------------------------------------------------------+
void DrawSetup(const int k,const TrapSetup &s,const datetime endAt,const bool hasZone)
  {
   string base=TAG+IntegerToString(k);
   color  ink=(s.side==LONG_SIDE) ? InpBullColor : InpBearColor;
   double share=(s.endBar<0) ? SHADE_OPEN : (s.hit ? SHADE_HIT : SHADE_MISS);
   string state=(s.endBar<0) ? "open" : (s.hit ? "reached the midline" : "stopped");
   if(hasZone)
     {
      PutBox(base+"z",s.flagTime,s.entry,endAt,s.target,Blend(ink,g_back,share,false),
             (s.side==LONG_SIDE ? "long setup, " : "short setup, ")+state);
      PutStrip(base+"s",s.flagTime,endAt,s.stop,Blend(clrBlack,ink,SHADE_STOP,false));
     }
   else
     {
      ObjectDelete(0,base+"z");
      ObjectDelete(0,base+"s");
      ObjectDelete(0,base+"t");
     }
//--- outcome tag on the target edge, outside the zone
   if(hasZone)
     {
      string tag=base+"t";
      Ensure(tag,OBJ_TEXT,false);
      ObjectSetInteger(0,tag,OBJPROP_TIME,0,s.flagTime);
      ObjectSetDouble(0,tag,OBJPROP_PRICE,0,s.target);
      ObjectSetString(0,tag,OBJPROP_TEXT,OutcomeText(s));
      ObjectSetString(0,tag,OBJPROP_FONT,TEXT_FONT);
      ObjectSetInteger(0,tag,OBJPROP_FONTSIZE,(int)InpTextSize);
      ObjectSetInteger(0,tag,OBJPROP_COLOR,ink);
      ObjectSetInteger(0,tag,OBJPROP_ANCHOR,(s.target>=s.entry) ? ANCHOR_LEFT_LOWER :
                       ANCHOR_LEFT_UPPER);
      ObjectSetString(0,tag,OBJPROP_TOOLTIP,"setup "+state);
     }
//--- label beyond the stop, clear of the flag candles
   string name=base+"l";
   Ensure(name,OBJ_TEXT,false);
   ObjectSetInteger(0,name,OBJPROP_TIME,0,s.flagTime);
   ObjectSetDouble(0,name,OBJPROP_PRICE,0,s.stop+(s.stop-s.extreme)*1.8);
   ObjectSetString(0,name,OBJPROP_TEXT,LabelText(s));
   ObjectSetString(0,name,OBJPROP_FONT,TEXT_FONT);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,(int)InpTextSize);
   ObjectSetInteger(0,name,OBJPROP_COLOR,ink);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,(s.side==LONG_SIDE) ? ANCHOR_LEFT_UPPER :
                    ANCHOR_LEFT_LOWER);
   string tip=StringFormat("RSI %d, zone %d: %d of %d earlier setups reached the midline",
                           s.rsi,s.zone,s.pastHits,s.pastTotal);
   ObjectSetString(0,name,OBJPROP_TOOLTIP,tip);
  }

//+------------------------------------------------------------------+
//| Places a panel rectangle; x and y are measured from the panel    |
//| top left, the panel sits in the lower or the upper left corner   |
//+------------------------------------------------------------------+
void PanelBox(const string name,const int x,const int y,const int w,const int h,
              const color fill,const color border)
  {
   Ensure(name,OBJ_RECTANGLE_LABEL,false);
   ObjectSetInteger(0,name,OBJPROP_CORNER,g_cardLow ? CORNER_LEFT_LOWER : CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,PANEL_GAP+x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,g_cardLow ? PANEL_LIFT+PANEL_GAP+PANEL_H-y :
                    PANEL_GAP+y);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,fill);
   ObjectSetInteger(0,name,OBJPROP_BORDER_TYPE,BORDER_FLAT);
   ObjectSetInteger(0,name,OBJPROP_COLOR,border);
  }

//+------------------------------------------------------------------+
//| Places a panel text, measured like PanelBox                      |
//+------------------------------------------------------------------+
void PanelText(const string name,const int x,const int y,const string text,const color ink,
               const int size,const ENUM_ANCHOR_POINT anchor)
  {
   Ensure(name,OBJ_LABEL,false);
   ObjectSetInteger(0,name,OBJPROP_CORNER,g_cardLow ? CORNER_LEFT_LOWER : CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,PANEL_GAP+x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,g_cardLow ? PANEL_LIFT+PANEL_GAP+PANEL_H-y :
                    PANEL_GAP+y);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,anchor);
   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetString(0,name,OBJPROP_FONT,TEXT_FONT);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,size);
   ObjectSetInteger(0,name,OBJPROP_COLOR,ink);
  }

//+------------------------------------------------------------------+
//| Card corner: the lower left corner when no candle or band of the |
//| visible bars crosses it, else the upper left corner when that    |
//| one is free, else the lower left corner                          |
//+------------------------------------------------------------------+
bool CardLow(const int last)
  {
   int height=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS);
   int low=height-PANEL_LIFT-PANEL_GAP-PANEL_H;
   int high=PANEL_GAP;
   int first=(int)ChartGetInteger(0,CHART_FIRST_VISIBLE_BAR);
   int count=(int)ChartGetInteger(0,CHART_VISIBLE_BARS);
   bool lowFree=true,highFree=true;
   for(int shift=first; shift>first-count && shift>=0; shift--)
     {
      int k=last-shift;
      if(k<0 || k>=ArraySize(g_edgeUp))
         continue;
      datetime t=iTime(_Symbol,_Period,shift);
      double   top=iHigh(_Symbol,_Period,shift);
      double   bottom=iLow(_Symbol,_Period,shift);
      if(g_edgeUp[k]!=EMPTY_VALUE)
        {
         top=MathMax(top,g_edgeUp[k]);
         bottom=MathMin(bottom,g_edgeDown[k]);
        }
      int x=0,yTop=0,yBottom=0;
      if(!ChartTimePriceToXY(0,0,t,top,x,yTop) || !ChartTimePriceToXY(0,0,t,bottom,x,yBottom))
         continue;
      if(x<0 || x>PANEL_GAP+PANEL_W+4)
         continue;
      if(yBottom>=low-4 && yTop<=low+PANEL_H+4)
         lowFree=false;
      if(yBottom>=high-4 && yTop<=high+PANEL_H+4)
         highFree=false;
     }
   return(lowFree || !highFree);
  }

//+------------------------------------------------------------------+
//| Corner card: a legend of the marks, then one column per RSI zone |
//| and side, as tall as the hit rate and topped by the rate; a zone |
//| below the minimum sample stays blank                             |
//+------------------------------------------------------------------+
void DrawPanel(const CTrapEngine &e,const int last)
  {
   int nowZone=e.rsiReady ? MathMax(0,MathMin(RSI_ZONES-1,(int)MathRound(e.rsiValue/10.0))) : -1;
//--- is a stopped setup on screen
   int  left=last-(int)ChartGetInteger(0,CHART_FIRST_VISIBLE_BAR);
   int  right=last;                 // the screenshot can be wider than the chart window
   bool pale=false;
   for(int k=0; k<e.Setups() && !pale; k++)
      pale=(e.book[k].endBar>=0 && !e.book[k].hit && e.book[k].flagBar<=right &&
            e.book[k].endBar>=left);
   bool   cardLow=CardLow(last);
//--- rate of the latest flag on screen in each side and zone, NO_RATE when none
   int seen[2][RSI_ZONES];
   for(int s=0; s<2; s++)
      for(int z=0; z<RSI_ZONES; z++)
         seen[s][z]=NO_RATE;
   for(int k=0; k<e.Setups(); k++)
      if(e.book[k].flagBar>=left && e.book[k].flagBar<=right && e.book[k].rate!=NO_RATE)
         seen[e.book[k].side][e.book[k].zone]=e.book[k].rate;
   string print=IntegerToString(nowZone)+"|"+IntegerToString(g_back)+(pale ? "|p|" : "|-|")+
                (cardLow ? "L" : "H");
   for(int s=0; s<2; s++)
      for(int z=0; z<RSI_ZONES; z++)
         print+=StringFormat("|%d",seen[s][z]);
   for(int s=0; s<2; s++)
      for(int z=0; z<RSI_ZONES; z++)
         print+=StringFormat("|%d/%d",e.hits[s][z],e.resolved[s][z]);
   if(print==g_panelPrint)
      return;
   g_panelPrint=print;
   g_cardLow=cardLow;
   color  dark=Blend(clrBlack,g_back,0.8,false);
   color  faint=Blend(InpMidColor,g_back,0.35,false);
   string up=ShortToString(0x25B2);
   string down=ShortToString(0x25BC);
   PanelBox(TAG+"p_bg",0,0,PANEL_W,PANEL_H,Blend(InpMidColor,g_back,0.06,false),faint);
//--- the current RSI zone: a light column behind both rows
   if(nowZone>=0)
     {
      PanelBox(TAG+"p_nowcol",BAR_LEFT+nowZone*BAR_STEP-3,95,BAR_WIDTH+6,101,
               Blend(InpMidColor,g_back,0.18,false),Blend(InpMidColor,g_back,0.18,false));
      PanelText(TAG+"p_now",BAR_LEFT+nowZone*BAR_STEP+BAR_WIDTH/2,93,"RSI now",dark,PANEL_FONT+1,
                ANCHOR_UPPER);
     }
   else
     {
      ObjectDelete(0,TAG+"p_nowcol");
      ObjectDelete(0,TAG+"p_now");
     }
   PanelText(TAG+"p_k1",8,6,up+" BUY / "+down+" SELL: closed back inside a band",dark,
             PANEL_FONT,ANCHOR_LEFT_UPPER);
   PanelText(TAG+"p_k2",8,23,"Box: entry to target, the dashed midline",dark,PANEL_FONT,
             ANCHOR_LEFT_UPPER);
   PanelText(TAG+"p_k3",8,40,pale ? "Thick line: stop. Pale box: stopped" : "Thick line: stop",
             dark,PANEL_FONT,ANCHOR_LEFT_UPPER);
   PanelText(TAG+"p_k4",8,57,"Outlined: zone of the signals on the chart",dark,PANEL_FONT,
             ANCHOR_LEFT_UPPER);
   PanelText(TAG+"p_head",8,76,"Win % by RSI zone (blank: under "+IntegerToString(InpMinCases)+
             " cases)",dark,PANEL_FONT,ANCHOR_LEFT_UPPER);
   for(int s=0; s<2; s++)
     {
      int    axis=(s==LONG_SIDE) ? 148 : 194;
      color  ink=(s==LONG_SIDE) ? InpBullColor : InpBearColor;
      int    allTotal=0;
      PanelBox(StringFormat("%sp_axis%d",TAG,s),BAR_LEFT-2,axis,10*BAR_STEP+BAR_WIDTH+4,1,faint,
               faint);
      for(int z=0; z<RSI_ZONES; z++)
        {
         allTotal+=e.resolved[s][z];
         int    rate=HitRate(e.hits[s][z],e.resolved[s][z],InpMinCases);
         string name=StringFormat("%sp_%d_%d",TAG,s,z);
         string num=StringFormat("%sp_n%d_%d",TAG,s,z);
         string ring=StringFormat("%sp_o%d_%d",TAG,s,z);
         ObjectDelete(0,ring);
         ObjectDelete(0,name);
         ObjectDelete(0,num);
         //--- a flag on screen shows the rate its label carries, outlined
         bool marked=(seen[s][z]!=NO_RATE);
         if(marked)
            rate=seen[s][z];
         if(rate==NO_RATE)
            continue;
         int tall=MathMax(2,rate*BAR_TALL/100);
         if(marked)
            PanelBox(ring,BAR_LEFT+z*BAR_STEP-3,axis-tall-3,BAR_WIDTH+6,tall+3,dark,dark);
         PanelBox(name,BAR_LEFT+z*BAR_STEP,axis-tall,BAR_WIDTH,tall,ink,ink);
         ObjectSetString(0,name,OBJPROP_TOOLTIP,marked ?
                         StringFormat("RSI zone %d: %d%% when the signal on the chart fired",z,rate) :
                         StringFormat("RSI zone %d: %d%%, %d of %d",z,rate,e.hits[s][z],
                                      e.resolved[s][z]));
         PanelText(num,BAR_LEFT+z*BAR_STEP+BAR_WIDTH/2,axis-tall-(marked ? 4 : 1),
                   IntegerToString(rate),marked ? dark : ink,PANEL_FONT+1,ANCHOR_LOWER);
        }
      PanelText(StringFormat("%sp_side%d",TAG,s),8,axis-34,s==LONG_SIDE ? "Buy" : "Sell",ink,
                PANEL_FONT,ANCHOR_LEFT_UPPER);
      PanelText(StringFormat("%sp_tally%d",TAG,s),8,axis-18,StringFormat("%d cases",allTotal),
                ink,PANEL_FONT+1,ANCHOR_LEFT_UPPER);
     }
   PanelText(TAG+"p_xr",8,198,"RSI",dark,PANEL_FONT,ANCHOR_LEFT_UPPER);
   PanelText(TAG+"p_x0",BAR_LEFT+BAR_WIDTH/2,198,"0",dark,PANEL_FONT,ANCHOR_UPPER);
   PanelText(TAG+"p_x5",BAR_LEFT+5*BAR_STEP+BAR_WIDTH/2,198,"50",dark,PANEL_FONT,ANCHOR_UPPER);
   PanelText(TAG+"p_x10",BAR_LEFT+10*BAR_STEP+BAR_WIDTH/2,198,"100",dark,PANEL_FONT,
             ANCHOR_UPPER);
  }

//+------------------------------------------------------------------+
//| Brings the chart in line with the book of an engine; only setups |
//| whose fingerprint changed are touched, extra slots are erased    |
//+------------------------------------------------------------------+
void Render(const CTrapEngine &e,const datetime &time[],const int last)
  {
   int total=e.Setups();
   int before=ArraySize(g_drawn);
   for(int k=total; k<before; k++)
      Erase(k);
   ArrayResize(g_drawn,total,256);
   for(int k=before; k<total; k++)
      g_drawn[k]="";
   int ends[];
   ZoneEnds(e,last,ends);
   for(int k=0; k<total; k++)
     {
      bool     hasZone=(ends[k]>=e.book[k].flagBar);
      datetime endAt=BarTime(time,last,MathMax(ends[k],e.book[k].flagBar));
      string   print=StringFormat("%I64d|%I64d|%d|%.10g|%.10g|%.10g|%.10g|%d|%d/%d|%d|%d|%d",
                                  (long)e.book[k].flagTime,(long)endAt,hasZone ? 1 : 0,
                                  e.book[k].entry,e.book[k].target,e.book[k].extreme,
                                  e.book[k].stop,e.book[k].rate,e.book[k].pastHits,
                                  e.book[k].pastTotal,e.book[k].side,e.book[k].endBar,
                                  e.book[k].hit ? 1 : 0);
      if(print==g_drawn[k])
         continue;
      DrawSetup(k,e.book[k],endAt,hasZone);
      g_drawn[k]=print;
     }
   if(InpPanel)
      DrawPanel(e,last);
  }

//+------------------------------------------------------------------+
//| Removes every object of this indicator                           |
//+------------------------------------------------------------------+
void ClearAll(void)
  {
   ObjectsDeleteAll(0,TAG);
   ArrayResize(g_drawn,0);
   g_panelPrint="";
  }

//+------------------------------------------------------------------+
//| Binds the buffers, checks the inputs and sets the colors         |
//+------------------------------------------------------------------+
int OnInit(void)
  {
   if(InpLength<1 || InpWidth<=0.0 || InpOutside<1 || InpSpacing<1 || InpStopPad<=0.0 ||
      InpMinCases<1 || InpHistory<1 || InpMaxSetups<1)
     {
      Print("inputs out of range: lengths, counts and multipliers must be positive");
      return(INIT_PARAMETERS_INCORRECT);
     }
   SetIndexBuffer(0,g_edgeUp,INDICATOR_DATA);
   SetIndexBuffer(1,g_bandUp,INDICATOR_DATA);
   SetIndexBuffer(2,g_bandDown,INDICATOR_DATA);
   SetIndexBuffer(3,g_edgeDown,INDICATOR_DATA);
   SetIndexBuffer(4,g_upper,INDICATOR_DATA);
   SetIndexBuffer(5,g_lower,INDICATOR_DATA);
   SetIndexBuffer(6,g_middle,INDICATOR_DATA);
   ArraySetAsSeries(g_edgeUp,false);
   ArraySetAsSeries(g_bandUp,false);
   ArraySetAsSeries(g_bandDown,false);
   ArraySetAsSeries(g_edgeDown,false);
   ArraySetAsSeries(g_upper,false);
   ArraySetAsSeries(g_lower,false);
   ArraySetAsSeries(g_middle,false);
   for(int p=0; p<5; p++)
     {
      PlotIndexSetDouble(p,PLOT_EMPTY_VALUE,EMPTY_VALUE);
      PlotIndexSetInteger(p,PLOT_SHOW_DATA,p>=2);
     }
   IndicatorSetString(INDICATOR_SHORTNAME,"False Breakout Envelope");
   IndicatorSetInteger(INDICATOR_DIGITS,_Digits);
   PaintPlots();
   g_closed=0;
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Removes the objects                                              |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ClearAll();
  }

//+------------------------------------------------------------------+
//| Applies the newly closed bars to the confirmed state, then the   |
//| bar in progress to a copy, and draws the copy                    |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
                const double &open[],const double &high[],const double &low[],
                const double &close[],const long &tick_volume[],const long &volume[],
                const int &spread[])
  {
   if(rates_total<2)
      return(0);
   ArraySetAsSeries(time,false);
   ArraySetAsSeries(open,false);
   ArraySetAsSeries(high,false);
   ArraySetAsSeries(low,false);
   ArraySetAsSeries(close,false);
   int last=rates_total-1;
   if(prev_calculated==0 || g_closed>last)
     {
      TrapRules r;
      r.length=InpLength;
      r.width=InpWidth;
      r.outside=InpOutside;
      r.spacing=InpSpacing;
      r.stopPad=InpStopPad;
      r.minCases=InpMinCases;
      r.firstBar=last-InpHistory;
      r.maxSetups=InpMaxSetups;
      g_base.Reset(r);
      g_closed=0;
      ClearAll();
     }
   for(int i=g_closed; i<last; i++)
     {
      g_base.Step(i,time[i],open[i],high[i],low[i],close[i]);
      WriteBar(i,g_base);
     }
   g_closed=last;
   g_view.CopyFrom(g_base);
   g_view.Step(last,time[last],open[last],high[last],low[last],close[last]);
   WriteBar(last,g_view);
   g_last=last;
   Render(g_view,time,last);
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Follows a change of the chart background; a scroll or zoom only  |
//| refreshes the card legend                                        |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(id!=CHARTEVENT_CHART_CHANGE)
      return;
   if((color)ChartGetInteger(0,CHART_COLOR_BACKGROUND)==g_back)
     {
      if(InpPanel && g_last>=0)
        {
         DrawPanel(g_view,g_last);
         ChartRedraw();
        }
      return;
     }
   PaintPlots();
   ArrayResize(g_drawn,0);
   g_panelPrint="";
   ChartRedraw();
  }
//+------------------------------------------------------------------+

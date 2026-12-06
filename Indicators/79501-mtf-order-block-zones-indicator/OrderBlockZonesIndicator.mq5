//+------------------------------------------------------------------+
//|                                     OrderBlockZonesIndicator.mq5 |
//|                                                     Bruno Myrrha |
//+------------------------------------------------------------------+
//| Purpose:      Finds order blocks on the chart timeframe or on a  |
//|               higher one and follows each zone bar by bar on the |
//|               chart: fresh until price comes back into it,       |
//|               tested after that, broken when a close goes        |
//|               through it. Block sizes are measured in average    |
//|               ranges of the block timeframe, so one setting      |
//|               fits any symbol and any timeframe. Zones never     |
//|               pile up: a new zone merges with live zones of its  |
//|               side that share its price, and retires those of    |
//|               the other side.                                    |
//| Failure mode: A block is known only after its run has closed;    |
//|               only closed bars of the block timeframe are read.  |
//|               The chart bar in progress is applied to a copy of  |
//|               the zone state on every tick, never to the state.  |
//| Dependencies: none (chart objects and indicator buffers)         |
//| Part of:      OrderBlockZonesIndicator indicator                 |
//+------------------------------------------------------------------+

#property copyright "Bruno Nunes Myrrha Ribeiro"
#property link      "https://www.mql5.com/en/users/bruno_myrrha"
#property version   "1.04"
#property description "Order blocks from the chart timeframe or a higher one, followed bar by bar as"
#property description "fresh, tested or broken zones that never pile up, sized in average ranges."
#property indicator_chart_window
#property indicator_buffers 4
#property indicator_plots   4
#property indicator_type1   DRAW_NONE
#property indicator_label1  "Demand top"
#property indicator_type2   DRAW_NONE
#property indicator_label2  "Demand bottom"
#property indicator_type3   DRAW_NONE
#property indicator_label3  "Supply top"
#property indicator_type4   DRAW_NONE
#property indicator_label4  "Supply bottom"

//+------------------------------------------------------------------+
//| Zone price choices                                               |
//+------------------------------------------------------------------+
enum ENUM_ZONE_PRICE
  {
   ZONE_PRICE_HIGH_LOW=0,  // high to low of the candle
   ZONE_PRICE_BODY=1,      // wick to the body of the candle
   ZONE_PRICE_DEEPEST=2    // deepest wick near the block candle
  };

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Blocks"
input ENUM_TIMEFRAMES InpTimeframe = PERIOD_CURRENT;     // block timeframe (lower than chart = chart)
input int             InpLength    = 5;                  // candles in the run, 1 to 20
input double          InpMove      = 0.85;               // least move of the run, average ranges
input double          InpFirst     = 0.15;               // least body of the block candle, average ranges
input double          InpOther     = 0.03;               // run candle under this body counts, average ranges
input group "Zones"
input int             InpZones     = 4;                  // live zones per side, 0 to 20
input ENUM_ZONE_PRICE InpPrice     = ZONE_PRICE_BODY;    // zone price
input int             InpShift     = 1;                  // candle that sets the price, 0 = block candle
input int             InpSearch    = 2;                  // candles searched for the deepest wick
input double          InpDistance  = 0;                  // hide zones farther, average ranges (0 = off)
input group "Colors"
input color           InpBullColor = C'0,137,180';       // demand zones
input color           InpBearColor = C'230,120,20';      // supply zones
input group "Alerts"
input bool            InpAlert     = false;              // alert on new blocks and first returns

//+------------------------------------------------------------------+
//| Engine constants                                                 |
//+------------------------------------------------------------------+
#define SIDE_NONE    0              // no block on this bar
#define SIDE_BULL    1              // demand: down candle before up candles
#define SIDE_BEAR    -1             // supply: up candle before down candles
#define RANGE_SPAN   14             // bars of the average range
#define ZONE_FRESH   0              // price has not come back into the zone
#define ZONE_TESTED  1              // price came back, no close through it
#define ZONE_BROKEN  2              // a close went through the far edge
#define DEAD_KEEP    5              // broken zones kept per side
#define EVENT_NEW    1              // a zone became live on the bar
#define EVENT_RETURN 2              // price came back into a fresh zone
#define EVENT_BREAK  4              // a close went through a zone

//+------------------------------------------------------------------+
//| Settings the engine runs with                                    |
//+------------------------------------------------------------------+
struct BlockRules
  {
   int               length;        // candles in the run after the block candle
   double            move;          // least move of the run, average ranges
   double            first;         // least body of the block candle, average ranges
   double            other;         // run candle under this body counts both ways
   int               price;         // ENUM_ZONE_PRICE
   int               shift;         // candle that gives the price, 0 = block candle
   int               search;        // candles searched for the deepest wick
  };

//+------------------------------------------------------------------+
//| A block found in front of one anchor bar                         |
//+------------------------------------------------------------------+
struct BlockFound
  {
   int               side;          // SIDE_BULL, SIDE_BEAR or SIDE_NONE
   double            top;           // upper price of the zone
   double            bottom;        // lower price of the zone
   double            mid;           // middle of the zone
   int               origin;        // series index of the candle that gave the price
  };

//+------------------------------------------------------------------+
//| A zone and where it stands                                       |
//+------------------------------------------------------------------+
struct ZoneRec
  {
   int               side;          // SIDE_BULL or SIDE_BEAR
   double            top;           // upper price
   double            bottom;        // lower price
   double            mid;           // middle price
   datetime          born;          // open time of the candle that gave the price
   datetime          start;         // open time of the bar after the run
   int               state;         // ZONE_FRESH, ZONE_TESTED or ZONE_BROKEN
   int               tests;         // times price came back into the zone
   bool              inside;        // the last bar touched the zone
   datetime          lastTest;      // bar of the latest return
   datetime          end;           // bar of the close through it
  };

//+------------------------------------------------------------------+
//| Clamps the rules the way the engine expects them                 |
//+------------------------------------------------------------------+
void RulesClamp(BlockRules &r)
  {
   if(r.search>=r.length)
      r.search=r.length;
   if(r.shift>=r.length)
      r.shift=r.length;
  }

//+------------------------------------------------------------------+
//| True when a candle did not move: open, high, low and close equal |
//+------------------------------------------------------------------+
bool IsFlatCandle(const MqlRates &bar)
  {
   return(bar.open==bar.close && bar.open==bar.high && bar.open==bar.low);
  }

//+------------------------------------------------------------------+
//| Upper body edge of a candle                                      |
//+------------------------------------------------------------------+
double BodyTop(const MqlRates &bar)
  {
   return(bar.close>bar.open ? bar.close : bar.open);
  }

//+------------------------------------------------------------------+
//| Lower body edge of a candle                                      |
//+------------------------------------------------------------------+
double BodyBottom(const MqlRates &bar)
  {
   return(bar.close>bar.open ? bar.open : bar.close);
  }

//+------------------------------------------------------------------+
//| True range of bar i against the close before it                  |
//+------------------------------------------------------------------+
double TrueRange(const MqlRates &s[],const int i)
  {
   return(MathMax(s[i].high,s[i-1].close)-MathMin(s[i].low,s[i-1].close));
  }

//+------------------------------------------------------------------+
//| Average range from index from to the end: a simple average of    |
//| the first RANGE_SPAN true ranges, then Wilder smoothing; 0 where |
//| there are not enough bars yet                                    |
//+------------------------------------------------------------------+
void RangeAverage(const MqlRates &s[],double &avg[],const int from)
  {
   int n=ArraySize(s);
   ArrayResize(avg,n,1024);
   for(int i=MathMax(from,0); i<n; i++)
     {
      if(i<RANGE_SPAN)
        {
         avg[i]=0.0;
         continue;
        }
      if(i==RANGE_SPAN)
        {
         double sum=0.0;
         for(int k=1; k<=RANGE_SPAN; k++)
            sum+=TrueRange(s,k);
         avg[i]=sum/RANGE_SPAN;
         continue;
        }
      avg[i]=(avg[i-1]*(RANGE_SPAN-1)+TrueRange(s,i))/RANGE_SPAN;
     }
  }

//+------------------------------------------------------------------+
//| Candle with the lowest low from index from up to count candles   |
//| later; a tie goes to the later candle. Returns the steps taken   |
//+------------------------------------------------------------------+
int DeepestLow(const MqlRates &s[],const int from,const int count)
  {
   int    best=0;
   double low=s[from].low;
   for(int i=1; i<=count; i++)
      if(s[from+i].low<=low)
        {
         low=s[from+i].low;
         best=i;
        }
   return(best);
  }

//+------------------------------------------------------------------+
//| Candle with the highest high from index from up to count candles |
//| later; a tie goes to the later candle. Returns the steps taken   |
//+------------------------------------------------------------------+
int DeepestHigh(const MqlRates &s[],const int from,const int count)
  {
   int    best=0;
   double high=s[from].high;
   for(int i=1; i<=count; i++)
      if(s[from+i].high>=high)
        {
         high=s[from+i].high;
         best=i;
        }
   return(best);
  }

//+------------------------------------------------------------------+
//| Looks for a block that ends right before anchor bar t. The block |
//| candle is t-length-1 and the run is t-length .. t-1; sizes are   |
//| compared with the average range at the block candle. Bar t is    |
//| not read, so t may be the bar in progress                        |
//+------------------------------------------------------------------+
bool FindBlock(const BlockRules &r,const MqlRates &s[],const double &avg[],const int t,BlockFound &f)
  {
   f.side=SIDE_NONE;
   int b=t-r.length-1;
   if(b<0 || avg[b]<=0.0)
      return(false);
   double unit=avg[b];
   double bo=s[b].open,bc=s[b].close;
//--- the whole run must move enough, and the block candle must have a body
   if(!(MathAbs(bc-s[t-1].close)>r.move*unit))
      return(false);
   if(!(MathAbs(bc-bo)>r.first*unit))
      return(false);
   int up=0,down=0;
   for(int k=t-1; k>b; k--)
     {
      if(IsFlatCandle(s[k]))
         continue;
      double o=s[k].open,c=s[k].close;
      if(MathAbs(c-o)<r.other*unit)
        {
         up++;
         down++;
         continue;
        }
      if(c>o)
         up++;
      else
         if(c<o)
            down++;
     }
   if(bc<bo && up==r.length)
      f.side=SIDE_BULL;
   if(bc>bo && down==r.length)
      f.side=SIDE_BEAR;
   if(f.side==SIDE_NONE)
      return(false);
//--- the candle that gives the zone price
   int step=r.shift;
   if(r.price==ZONE_PRICE_DEEPEST)
      step=(f.side==SIDE_BULL ? DeepestLow(s,b,r.search) : DeepestHigh(s,b,r.search));
   int k=b+step;
   f.origin=k;
   if(r.price==ZONE_PRICE_HIGH_LOW)
     {
      f.top=s[k].high;
      f.bottom=s[k].low;
     }
   else
      if(f.side==SIDE_BULL)
        {
         f.top=BodyTop(s[k]);
         f.bottom=s[k].low;
        }
      else
        {
         f.top=s[k].high;
         f.bottom=BodyBottom(s[k]);
        }
   f.mid=(f.top+f.bottom)/2;
   return(true);
  }

//+------------------------------------------------------------------+
//| Live and broken zones, moved forward one chart bar at a time     |
//+------------------------------------------------------------------+
class ZoneTracker
  {
public:
   ZoneRec           live[];        // zones still in force, oldest first
   ZoneRec           dead[];        // broken zones, oldest first
   int               admitted;      // blocks of the found list already taken
   int               newFrom;       // first block taken by the last step
   int               events;        // EVENT_ flags of the last step
   //--- forgets everything
   void              Clear(void)
     {
      ArrayResize(live,0);
      ArrayResize(dead,0);
      admitted=0;
      newFrom=0;
      events=0;
     }
   //--- takes the state of another tracker
   void              CopyFrom(const ZoneTracker &other)
     {
      int n=ArraySize(other.live);
      ArrayResize(live,n,32);
      for(int i=0; i<n; i++)
         live[i]=other.live[i];
      n=ArraySize(other.dead);
      ArrayResize(dead,n,32);
      for(int i=0; i<n; i++)
         dead[i]=other.dead[i];
      admitted=other.admitted;
      newFrom=other.newFrom;
      events=other.events;
     }
   //--- one chart bar: blocks that start by it become live, then each live zone meets it
   void              Step(const ZoneRec &found[],const int count,const int limit,const datetime t,
                          const double high,const double low,const double close)
     {
      events=0;
      newFrom=admitted;
      while(admitted<count && found[admitted].start<=t)
        {
         if(limit>0)
           {
            Admit(found[admitted],limit);
            events|=EVENT_NEW;
           }
         admitted++;
        }
      int i=0;
      while(i<ArraySize(live))
        {
         bool bull=(live[i].side==SIDE_BULL);
         if(bull ? close<live[i].bottom : close>live[i].top)
           {
            live[i].state=ZONE_BROKEN;
            live[i].end=t;
            Bury(live[i]);
            ArrayRemove(live,i,1);
            events|=EVENT_BREAK;
            continue;
           }
         bool touch=(bull ? low<=live[i].top : high>=live[i].bottom);
         if(touch && !live[i].inside)
           {
            live[i].tests++;
            live[i].lastTest=t;
            if(live[i].state==ZONE_FRESH)
              {
               live[i].state=ZONE_TESTED;
               events|=EVENT_RETURN;
              }
           }
         live[i].inside=touch;
         i++;
        }
     }
   //--- the live zone of one side nearest to price: highest demand, lowest supply
   bool              Nearest(const int side,double &top,double &bottom) const
     {
      int best=-1;
      for(int i=0; i<ArraySize(live); i++)
        {
         if(live[i].side!=side)
            continue;
         if(best<0 || (side==SIDE_BULL ? live[i].top>=live[best].top : live[i].bottom<=live[best].bottom))
            best=i;
        }
      if(best<0)
         return(false);
      top=live[best].top;
      bottom=live[best].bottom;
      return(true);
     }

private:
   //--- adds a live zone: overlaps are resolved first, then the oldest of a full side retires
   void              Admit(const ZoneRec &z,const int limit)
     {
      ZoneRec nz=z;
      nz.state=ZONE_FRESH;
      nz.tests=0;
      nz.inside=false;
      nz.lastTest=0;
      nz.end=0;
      Absorb(nz);
      int same=0,oldest=-1;
      for(int i=0; i<ArraySize(live); i++)
         if(live[i].side==nz.side)
           {
            same++;
            if(oldest<0)
               oldest=i;
           }
      if(same>=limit && oldest>=0)
         ArrayRemove(live,oldest,1);
      int n=ArraySize(live);
      ArrayResize(live,n+1,32);
      live[n]=nz;
     }
   //--- a new zone takes over the price it covers: live zones of its side that overlap it are
   //--- merged into it (widest edges, earliest origin), overlapping zones of the other side retire
   void              Absorb(ZoneRec &nz)
     {
      bool again=true;
      while(again)
        {
         again=false;
         for(int i=0; i<ArraySize(live); i++)
           {
            if(!(live[i].bottom<nz.top && live[i].top>nz.bottom))
               continue;
            if(live[i].side==nz.side)
              {
               nz.top=MathMax(nz.top,live[i].top);
               nz.bottom=MathMin(nz.bottom,live[i].bottom);
               nz.born=(datetime)MathMin((long)nz.born,(long)live[i].born);
               nz.mid=(nz.top+nz.bottom)/2;
              }
            ArrayRemove(live,i,1);
            again=true;
            break;
           }
        }
     }
   //--- keeps a broken zone, dropping the oldest of its side past DEAD_KEEP
   void              Bury(const ZoneRec &z)
     {
      int n=ArraySize(dead);
      ArrayResize(dead,n+1,32);
      dead[n]=z;
      int same=0,oldest=-1;
      for(int i=0; i<=n; i++)
         if(dead[i].side==z.side)
           {
            same++;
            if(oldest<0)
               oldest=i;
           }
      if(same>DEAD_KEEP)
         ArrayRemove(dead,oldest,1);
     }
  };

//+------------------------------------------------------------------+
//| Drawing constants                                                |
//+------------------------------------------------------------------+
#define REACH_BARS   2              // bars a live zone reaches past the last bar
#define SHADE_FRESH  0.35           // fill of a fresh zone over the background
#define SHADE_TESTED 0.20           // fill of a tested zone over the background
#define SHADE_DEAD   0.10           // fill of the last broken zone of a side
#define TAG_FONT     "Arial"        // font of the zone tags
#define TAG_SIZE     8              // font size of the zone tags
#define TAG_SPACING  13             // least distance between two tags, pixels

//+------------------------------------------------------------------+
//| Globals                                                          |
//+------------------------------------------------------------------+
BlockRules      g_rules;            // engine settings
ENUM_TIMEFRAMES g_tf;               // timeframe the blocks are read on
bool            g_chartTf;          // blocks come from the chart bars
string          g_tfName;           // timeframe name for the tags
string          g_tag;              // object prefix, unique per settings
MqlRates        g_src[];            // bars of the block timeframe, oldest first
double          g_avg[];            // average range of those bars
int             g_srcDone=-1;       // last anchor bar already looked at
datetime        g_srcDoneTime=0;    // its open time, to notice a history change
ZoneRec         g_found[];          // every block found, in anchor order
int             g_foundCount=0;     // blocks in g_found
ZoneTracker     g_done;             // zone state after the last closed chart bar
ZoneTracker     g_view;             // copy with the chart bar in progress applied
int             g_doneBar=-1;       // last chart bar applied to g_done
datetime        g_doneTime=0;       // its open time, to notice a history change
double          g_demTop[];         // buffer: top of the nearest demand zone
double          g_demBottom[];      // buffer: bottom of the nearest demand zone
double          g_supTop[];         // buffer: top of the nearest supply zone
double          g_supBottom[];      // buffer: bottom of the nearest supply zone
string          g_drawn[];          // objects drawn by the last render
string          g_painted="";       // what the last render showed
datetime        g_alerted=0;        // chart bar of the last alert
datetime        g_lastTime=0;       // open time of the chart bar in progress
double          g_lastOpen=0;       // its open price

//+------------------------------------------------------------------+
//| Mixes a color over the chart background                          |
//+------------------------------------------------------------------+
color Mix(const color c,const color back,const double share)
  {
   int r=(int)MathRound(((c)&0xFF)*share+((back)&0xFF)*(1-share));
   int g=(int)MathRound(((c>>8)&0xFF)*share+((back>>8)&0xFF)*(1-share));
   int b=(int)MathRound(((c>>16)&0xFF)*share+((back>>16)&0xFF)*(1-share));
   return((color)(r|(g<<8)|(b<<16)));
  }

//+------------------------------------------------------------------+
//| Base color of a side                                             |
//+------------------------------------------------------------------+
color SideColor(const int side)
  {
   return(side==SIDE_BULL ? InpBullColor : InpBearColor);
  }

//+------------------------------------------------------------------+
//| Keeps an object name as drawn by this render                     |
//+------------------------------------------------------------------+
void Keep(const string name)
  {
   int n=ArraySize(g_drawn);
   ArrayResize(g_drawn,n+1,128);
   g_drawn[n]=name;
  }

//+------------------------------------------------------------------+
//| Creates or updates a filled box behind the candles               |
//+------------------------------------------------------------------+
void PutBox(const string name,const datetime t1,const double p1,const datetime t2,
            const double p2,const color tint,const string tip)
  {
   if(ObjectFind(0,name)<0)
     {
      ObjectCreate(0,name,OBJ_RECTANGLE,0,t1,p1,t2,p2);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
     }
   ObjectSetInteger(0,name,OBJPROP_TIME,0,t1);
   ObjectSetDouble(0,name,OBJPROP_PRICE,0,p1);
   ObjectSetInteger(0,name,OBJPROP_TIME,1,t2);
   ObjectSetDouble(0,name,OBJPROP_PRICE,1,p2);
   ObjectSetInteger(0,name,OBJPROP_COLOR,tint);
   ObjectSetInteger(0,name,OBJPROP_FILL,true);
   ObjectSetInteger(0,name,OBJPROP_BACK,true);
   ObjectSetString(0,name,OBJPROP_TOOLTIP,tip);
   Keep(name);
  }

//+------------------------------------------------------------------+
//| Creates or updates a zone tag to the right of the last bar       |
//+------------------------------------------------------------------+
void PutTag(const string name,const datetime t,const double price,const string text,const color tint,
            const string tip)
  {
   if(ObjectFind(0,name)<0)
     {
      ObjectCreate(0,name,OBJ_TEXT,0,t,price);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
     }
   ObjectSetInteger(0,name,OBJPROP_TIME,0,t);
   ObjectSetDouble(0,name,OBJPROP_PRICE,0,price);
   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetString(0,name,OBJPROP_FONT,TAG_FONT);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,TAG_SIZE);
   ObjectSetInteger(0,name,OBJPROP_COLOR,tint);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,ANCHOR_LEFT);
   ObjectSetString(0,name,OBJPROP_TOOLTIP,tip);
   Keep(name);
  }

//+------------------------------------------------------------------+
//| Words for the state of a live zone                               |
//+------------------------------------------------------------------+
string StateText(const ZoneRec &z)
  {
   if(z.tests==0)
      return("fresh");
   return(z.tests==1 ? "1 test" : IntegerToString(z.tests)+" tests");
  }

//+------------------------------------------------------------------+
//| Hover text of a zone                                             |
//+------------------------------------------------------------------+
string ZoneTip(const ZoneRec &z)
  {
   string tip=StringFormat("%s %s %s - %s, from %s, ",g_tfName,z.side==SIDE_BULL ? "demand" : "supply",
                           DoubleToString(z.bottom,_Digits),DoubleToString(z.top,_Digits),TimeToString(z.born));
   return(tip+(z.state==ZONE_BROKEN ? "broken "+TimeToString(z.end) : StateText(z)));
  }

//+------------------------------------------------------------------+
//| True when two zones share a price band                           |
//+------------------------------------------------------------------+
bool Overlap(const ZoneRec &a,const ZoneRec &b)
  {
   return(a.bottom<b.top && a.top>b.bottom);
  }

//+------------------------------------------------------------------+
//| Draws the view: every live zone filled from its source candle to |
//| just past the last bar, with a tag to the right of the last bar; |
//| the last broken zone of each side faintly, up to the bar that    |
//| broke it, when it does not share price with a live zone. Skips   |
//| the work when nothing visible changed                            |
//+------------------------------------------------------------------+
void Render(void)
  {
   if(g_lastTime==0)
      return;
   color    back=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
   datetime reach=g_lastTime+(datetime)(REACH_BARS*PeriodSeconds(_Period));
   datetime spot=reach+(datetime)PeriodSeconds(_Period);
   int      last=ArraySize(g_src)-1;
   double   unit=(last>=1 ? g_avg[last-1] : 0.0);
   double   span=ChartGetDouble(0,CHART_PRICE_MAX)-ChartGetDouble(0,CHART_PRICE_MIN);
   long     tall=ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS);
   double   gap=(tall>0 && span>0 ? TAG_SPACING*span/tall : 0.0);
//--- the live zones on show, highest first, for the tags
   int      n=ArraySize(g_view.live),m=0;
   int      order[];
   ArrayResize(order,n);
   for(int i=0; i<n; i++)
     {
      ZoneRec z=g_view.live[i];
      if(InpDistance>0 && unit>0 && MathAbs(z.top-g_lastOpen)>InpDistance*unit &&
         MathAbs(z.bottom-g_lastOpen)>InpDistance*unit)
         continue;
      int k=m++;
      while(k>0 && g_view.live[order[k-1]].mid<z.mid)
        {
         order[k]=order[k-1];
         k--;
        }
      order[k]=i;
     }
//--- the last broken zone of each side, kept off the price of the live ones
   int ghost[2]= {-1,-1};
   for(int i=ArraySize(g_view.dead)-1; i>=0; i--)
     {
      int s=(g_view.dead[i].side==SIDE_BULL ? 0 : 1);
      if(ghost[s]<0)
         ghost[s]=i;
     }
   for(int s=0; s<2; s++)
     {
      if(ghost[s]<0)
         continue;
      for(int j=0; j<m && ghost[s]>=0; j++)
         if(Overlap(g_view.dead[ghost[s]],g_view.live[order[j]]))
            ghost[s]=-1;
     }
   if(ghost[0]>=0 && ghost[1]>=0 && Overlap(g_view.dead[ghost[0]],g_view.dead[ghost[1]]))
      ghost[g_view.dead[ghost[0]].end<g_view.dead[ghost[1]].end ? 0 : 1]=-1;
   string sign=StringFormat("%I64d|%d|%.3g|",(long)reach,(int)back,gap);
   for(int j=0; j<m; j++)
      sign+=StringFormat("L%I64d,%d,%d;",(long)g_view.live[order[j]].start,g_view.live[order[j]].side,
                         g_view.live[order[j]].tests);
   for(int s=0; s<2; s++)
      if(ghost[s]>=0)
         sign+=StringFormat("D%I64d;",(long)g_view.dead[ghost[s]].start);
   if(sign==g_painted)
      return;
   g_painted=sign;
   string before[];
   ArrayCopy(before,g_drawn);
   ArrayResize(g_drawn,0,64);
   double room=DBL_MAX;
   for(int j=0; j<m; j++)
     {
      ZoneRec z=g_view.live[order[j]];
      string  key=(z.side==SIDE_BULL ? "u" : "d")+IntegerToString((long)z.start);
      string  tip=ZoneTip(z);
      PutBox(g_tag+"z"+key,z.born,z.top,reach,z.bottom,
             Mix(SideColor(z.side),back,z.state==ZONE_FRESH ? SHADE_FRESH : SHADE_TESTED),tip);
      //--- tags step down when two zones sit closer than a tag height
      double at=MathMin(z.mid,room);
      room=at-gap;
      PutTag(g_tag+"t"+key,spot,at,StringFormat("%s %s | %s",g_tfName,z.side==SIDE_BULL ? "demand" : "supply",
             StateText(z)),SideColor(z.side),tip);
     }
   for(int s=0; s<2; s++)
     {
      if(ghost[s]<0)
         continue;
      ZoneRec z=g_view.dead[ghost[s]];
      PutBox(g_tag+"x"+(z.side==SIDE_BULL ? "u" : "d")+IntegerToString((long)z.start),z.born,z.top,z.end,z.bottom,
             Mix(SideColor(z.side),back,SHADE_DEAD),ZoneTip(z));
     }
   for(int k=0; k<ArraySize(before); k++)
     {
      bool still=false;
      for(int j=0; j<ArraySize(g_drawn) && !still; j++)
         still=(g_drawn[j]==before[k]);
      if(!still)
         ObjectDelete(0,before[k]);
     }
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Writes the nearest live zones of a tracker into chart bar i      |
//+------------------------------------------------------------------+
void WriteBar(const ZoneTracker &zt,const int i)
  {
   double top=0,bottom=0;
   bool   has=zt.Nearest(SIDE_BULL,top,bottom);
   g_demTop[i]=(has ? top : EMPTY_VALUE);
   g_demBottom[i]=(has ? bottom : EMPTY_VALUE);
   has=zt.Nearest(SIDE_BEAR,top,bottom);
   g_supTop[i]=(has ? top : EMPTY_VALUE);
   g_supBottom[i]=(has ? bottom : EMPTY_VALUE);
  }

//+------------------------------------------------------------------+
//| Sends the alerts of a closed chart bar: new zones, first returns |
//+------------------------------------------------------------------+
void Announce(const ZoneTracker &zt,const datetime bar)
  {
   if(!InpAlert || bar<=g_alerted || (zt.events&(EVENT_NEW|EVENT_RETURN))==0)
      return;
   g_alerted=bar;
   string head=_Symbol+" "+StringSubstr(EnumToString(_Period),7)+" | ";
   for(int k=zt.newFrom; k<zt.admitted && k<g_foundCount; k++)
      Alert(head+"new "+g_tfName+(g_found[k].side==SIDE_BULL ? " demand " : " supply ")+"zone "+
            DoubleToString(g_found[k].bottom,_Digits)+" - "+DoubleToString(g_found[k].top,_Digits));
   for(int i=0; i<ArraySize(zt.live); i++)
      if(zt.live[i].lastTest==bar && zt.live[i].tests==1)
         Alert(head+"price back in a fresh "+g_tfName+(zt.live[i].side==SIDE_BULL ? " demand " : " supply ")+
               "zone "+DoubleToString(zt.live[i].bottom,_Digits)+" - "+DoubleToString(zt.live[i].top,_Digits));
  }

//+------------------------------------------------------------------+
//| Brings the block timeframe bars up to the chart's last bar.      |
//| Returns false when the bars are not ready or history changed     |
//+------------------------------------------------------------------+
bool LoadSource(const int total,const datetime &time[],const double &open[],
                const double &high[],const double &low[],const double &close[])
  {
   if(g_chartTf)
     {
      int n=ArraySize(g_src);
      int from=MathMax(n-1,0);
      ArrayResize(g_src,total,1024);
      for(int i=from; i<total; i++)
        {
         g_src[i].time=time[i];
         g_src[i].open=open[i];
         g_src[i].high=high[i];
         g_src[i].low=low[i];
         g_src[i].close=close[i];
        }
      return(true);
     }
//--- higher timeframe: from the candle holding the first chart bar, then only the tail
   MqlRates fresh[];
   int n=ArraySize(g_src);
   datetime from=(n>0 ? g_src[n-1].time : time[0]-PeriodSeconds(g_tf)+1);
   int got=CopyRates(_Symbol,g_tf,from,time[total-1],fresh);
   if(got<=0)
      return(false);
   if(n>0)
     {
      if(fresh[0].time!=g_src[n-1].time)
         return(false);
      ArrayResize(g_src,n-1+got,1024);
      for(int i=0; i<got; i++)
         g_src[n-1+i]=fresh[i];
     }
   else
      ArrayCopy(g_src,fresh);
   return(true);
  }

//+------------------------------------------------------------------+
//| Forgets the zone state and the chart bars applied to it          |
//+------------------------------------------------------------------+
void ResetZones(void)
  {
   g_done.Clear();
   g_view.Clear();
   g_doneBar=-1;
   g_doneTime=0;
   g_painted="";
   ArrayInitialize(g_demTop,EMPTY_VALUE);
   ArrayInitialize(g_demBottom,EMPTY_VALUE);
   ArrayInitialize(g_supTop,EMPTY_VALUE);
   ArrayInitialize(g_supBottom,EMPTY_VALUE);
  }

//+------------------------------------------------------------------+
//| Deletes every object and forgets everything                      |
//+------------------------------------------------------------------+
void Wipe(void)
  {
   ObjectsDeleteAll(0,g_tag);
   ArrayResize(g_drawn,0);
   ArrayResize(g_src,0);
   ArrayResize(g_avg,0);
   ArrayResize(g_found,0);
   g_foundCount=0;
   g_srcDone=-1;
   g_srcDoneTime=0;
   ResetZones();
  }

//+------------------------------------------------------------------+
//| 32-bit hash of a text, for the object prefix                     |
//+------------------------------------------------------------------+
uint TextHash(const string text)
  {
   uint h=2166136261;
   for(int i=0; i<StringLen(text); i++)
      h=(h^(uint)StringGetCharacter(text,i))*16777619;
   return(h);
  }

//+------------------------------------------------------------------+
//| Sets up one buffer for the Data Window and expert advisors       |
//+------------------------------------------------------------------+
void SetupBuffer(const int index,double &buffer[])
  {
   SetIndexBuffer(index,buffer,INDICATOR_DATA);
   PlotIndexSetDouble(index,PLOT_EMPTY_VALUE,EMPTY_VALUE);
  }

//+------------------------------------------------------------------+
//| Indicator initialization: settings, buffers, name and prefix     |
//+------------------------------------------------------------------+
int OnInit(void)
  {
   if(InpLength<1 || InpLength>20 || InpShift<0 || InpSearch<0 || InpSearch>20 ||
      InpZones<0 || InpZones>20 || InpMove<0 || InpFirst<0 || InpOther<0 || InpDistance<0)
     {
      Print("run 1 to 20 candles; live zones 0 to 20; shift, search and sizes 0 or more (search up to 20)");
      return(INIT_PARAMETERS_INCORRECT);
     }
   g_rules.length=InpLength;
   g_rules.move=InpMove;
   g_rules.first=InpFirst;
   g_rules.other=InpOther;
   g_rules.price=InpPrice;
   g_rules.shift=InpShift;
   g_rules.search=InpSearch;
   RulesClamp(g_rules);
   g_tf=(ENUM_TIMEFRAMES)(InpTimeframe==PERIOD_CURRENT ? _Period : InpTimeframe);
   g_chartTf=(PeriodSeconds(g_tf)<=PeriodSeconds(_Period));
   if(g_chartTf)
      g_tf=(ENUM_TIMEFRAMES)_Period;
   g_tfName=StringSubstr(EnumToString(g_tf),7);
   SetupBuffer(0,g_demTop);
   SetupBuffer(1,g_demBottom);
   SetupBuffer(2,g_supTop);
   SetupBuffer(3,g_supBottom);
   IndicatorSetInteger(INDICATOR_DIGITS,_Digits);
//--- name and object prefix carry the settings, so copies on one chart keep apart
   string key=StringFormat("%s|%d|%g|%g|%g|%d|%d|%d|%d|%g|%d|%d",g_tfName,InpLength,InpMove,InpFirst,InpOther,
                           InpZones,InpPrice,InpShift,InpSearch,InpDistance,InpBullColor,InpBearColor);
   string code=StringFormat("%06X",TextHash(key)&0xFFFFFF);
   bool   plain=(InpLength==5 && InpMove==0.85 && InpFirst==0.15 && InpOther==0.03 && InpZones==4 &&
                 InpPrice==ZONE_PRICE_BODY && InpShift==1 && InpSearch==2 && InpDistance==0);
   string name="Order Block Zones Indicator";
   if(!g_chartTf)
      name+=" "+g_tfName;
   if(!plain)
      name+=" #"+code;
   IndicatorSetString(INDICATOR_SHORTNAME,name);
   g_tag="OBZ_"+g_tfName+"_"+code+"_";
   Wipe();
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Indicator deinitialization: removes the drawings                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0,g_tag);
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Timer: the block timeframe bars were not ready, ask again        |
//+------------------------------------------------------------------+
void OnTimer(void)
  {
   EventKillTimer();
   ChartSetSymbolPeriod(0,_Symbol,(ENUM_TIMEFRAMES)ChartPeriod(0));
  }

//+------------------------------------------------------------------+
//| Indicator iteration: new blocks, closed chart bars into the      |
//| state, the bar in progress into a copy, then the drawing         |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
                const double &open[],const double &high[],const double &low[],
                const double &close[],const long &tick_volume[],const long &volume[],
                const int &spread[])
  {
   if(rates_total<2)
      return(0);
   if(prev_calculated==0)
     {
      Wipe();
      g_alerted=time[rates_total-2];
     }
   if(!LoadSource(rates_total,time,open,high,low,close))
     {
      //--- block timeframe not ready or rewritten: start over on the next pass
      Wipe();
      EventSetTimer(1);
      return(0);
     }
   int last=ArraySize(g_src)-1;
//--- history changed under the block bars already read: find the blocks again
   if(g_srcDone>last || (g_srcDone>=0 && g_src[g_srcDone].time!=g_srcDoneTime))
     {
      ArrayResize(g_found,0);
      g_foundCount=0;
      g_srcDone=-1;
      ResetZones();
     }
//--- chart history changed under the bars already applied: replay them
   if(g_doneBar>rates_total-2 || (g_doneBar>=0 && time[g_doneBar]!=g_doneTime))
      ResetZones();
   RangeAverage(g_src,g_avg,g_srcDone);
   BlockFound f;
   for(int t=g_srcDone+1; t<=last; t++)
      if(FindBlock(g_rules,g_src,g_avg,t,f))
        {
         ZoneRec z;
         z.side=f.side;
         z.top=f.top;
         z.bottom=f.bottom;
         z.mid=f.mid;
         z.born=g_src[f.origin].time;
         z.start=g_src[t].time;
         z.state=ZONE_FRESH;
         z.tests=0;
         z.inside=false;
         z.lastTest=0;
         z.end=0;
         ArrayResize(g_found,g_foundCount+1,64);
         g_found[g_foundCount++]=z;
        }
   g_srcDone=last;
   g_srcDoneTime=g_src[last].time;
//--- closed chart bars; the newest wait while the block timeframe lags behind them
   datetime covered=g_src[last].time+(datetime)PeriodSeconds(g_tf);
   for(int i=g_doneBar+1; i<=rates_total-2; i++)
     {
      if(time[i]>=covered && i>=rates_total-3)
        {
         EventSetTimer(1);
         break;
        }
      g_done.Step(g_found,g_foundCount,InpZones,time[i],high[i],low[i],close[i]);
      WriteBar(g_done,i);
      if(i==rates_total-2)
         Announce(g_done,time[i]);
      g_doneBar=i;
      g_doneTime=time[i];
     }
//--- the bar in progress is applied to a copy, never to the confirmed state
   g_view.CopyFrom(g_done);
   for(int i=g_doneBar+1; i<rates_total; i++)
     {
      g_view.Step(g_found,g_foundCount,InpZones,time[i],high[i],low[i],close[i]);
      WriteBar(g_view,i);
     }
   g_lastTime=time[rates_total-1];
   g_lastOpen=open[rates_total-1];
   Render();
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Chart event: the tags keep their spacing when the scale changes  |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(id==CHARTEVENT_CHART_CHANGE)
      Render();
  }
//+------------------------------------------------------------------+

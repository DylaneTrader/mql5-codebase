//+------------------------------------------------------------------+
//|                                 ChartPatternScannerIndicator.mq5 |
//|                                                     Bruno Myrrha |
//+------------------------------------------------------------------+
//| Purpose:      Finds channels, wedges and triangles on zigzag     |
//|               swings and follows each one after its last swing:  |
//|               forming until a close leaves the two lines, then   |
//|               broken up or down with the measured move as the    |
//|               target, target reached, failed when price closes   |
//|               back past the middle of the pattern, or no         |
//|               breakout when the wait runs out. Each pattern is a |
//|               zone shaded by that state, with a quality score.   |
//|               A larger pattern around smaller ones is kept       |
//|               behind them with a lighter zone; patterns of the   |
//|               same size that share bars keep the better score.   |
//| Failure mode: Only closed bars are read. The newest swing of a   |
//|               zigzag may still move after a pattern was found;   |
//|               the pattern keeps the swing as it was then.        |
//| Dependencies: none (chart objects and indicator buffers)         |
//| Part of:      ChartPatternScannerIndicator indicator             |
//+------------------------------------------------------------------+

#property copyright "Bruno Nunes Myrrha Ribeiro"
#property link      "https://www.mql5.com/en/users/bruno_myrrha"
#property version   "1.05"
#property description "Channels, wedges and triangles found on zigzag swings, each one a zone shaded by"
#property description "what price did next: forming, broke up or down, target reached, failed or no"
#property description "breakout, with the measured move target and a quality score. Larger patterns"
#property description "stay behind the smaller ones inside them; same-size patterns never pile up."
#property indicator_chart_window
#property indicator_buffers 3
#property indicator_plots   3
#property indicator_type1   DRAW_NONE
#property indicator_label1  "Pattern top"
#property indicator_type2   DRAW_NONE
#property indicator_label2  "Pattern bottom"
#property indicator_type3   DRAW_NONE
#property indicator_label3  "Measured target"

//+------------------------------------------------------------------+
//| Swings per pattern                                               |
//+------------------------------------------------------------------+
enum ENUM_SWING_COUNT
  {
   SWING_COUNT_FIVE=5,     // five swings
   SWING_COUNT_SIX=6       // six swings
  };

//+------------------------------------------------------------------+
//| Direction of the last swing of a pattern                         |
//+------------------------------------------------------------------+
enum ENUM_LAST_SWING
  {
   LAST_SWING_ANY=0,       // any direction
   LAST_SWING_UP=1,        // last swing up
   LAST_SWING_DOWN=2,      // last swing down
   LAST_SWING_EACH=3       // as set for each pattern
  };

//+------------------------------------------------------------------+
//| One pattern on or off, with the filter used when the last swing  |
//| direction is set for each pattern                                |
//+------------------------------------------------------------------+
enum ENUM_PATTERN_USE
  {
   PATTERN_OFF=0,          // off
   PATTERN_ANY=1,          // on
   PATTERN_UP=2,           // on, last swing up when set per pattern
   PATTERN_DOWN=3          // on, last swing down when set per pattern
  };

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Zigzag"
input int               InpZz1Length    = 8;                  // zigzag 1 length (0 = off)
input int               InpZz1Depth     = 55;                 // zigzag 1 swings kept
input int               InpZz2Length    = 0;                  // zigzag 2 length (0 = off)
input int               InpZz2Depth     = 34;                 // zigzag 2 swings kept
input int               InpZz3Length    = 0;                  // zigzag 3 length (0 = off)
input int               InpZz3Depth     = 21;                 // zigzag 3 swings kept
input int               InpZz4Length    = 0;                  // zigzag 4 length (0 = off)
input int               InpZz4Depth     = 13;                 // zigzag 4 swings kept
input group "Scanning"
input ENUM_SWING_COUNT  InpSwings       = SWING_COUNT_FIVE;   // swings per pattern
input double            InpFlatPct      = 20.0;               // flat line band, %
input ENUM_LAST_SWING   InpLastSwing    = LAST_SWING_ANY;     // last swing direction
input double            InpBarLimit     = 0.382;              // least time ratio of swings (0 = off)
input bool              InpAvoidOverlap = true;               // skip patterns starting inside another
input group "Patterns"
input ENUM_PATTERN_USE  InpUpChannel    = PATTERN_ANY;        // ascending channel
input ENUM_PATTERN_USE  InpDnChannel    = PATTERN_ANY;        // descending channel
input ENUM_PATTERN_USE  InpRgChannel    = PATTERN_ANY;        // range channel
input ENUM_PATTERN_USE  InpRwWide       = PATTERN_DOWN;       // rising broadening wedge
input ENUM_PATTERN_USE  InpFwWide       = PATTERN_UP;         // falling broadening wedge
input ENUM_PATTERN_USE  InpRwNarrow     = PATTERN_DOWN;       // rising wedge
input ENUM_PATTERN_USE  InpFwNarrow     = PATTERN_UP;         // falling wedge
input ENUM_PATTERN_USE  InpAtWide       = PATTERN_UP;         // ascending broadening triangle
input ENUM_PATTERN_USE  InpDtWide       = PATTERN_DOWN;       // descending broadening triangle
input ENUM_PATTERN_USE  InpDiverging    = PATTERN_ANY;        // broadening triangle
input ENUM_PATTERN_USE  InpAtNarrow     = PATTERN_UP;         // ascending triangle
input ENUM_PATTERN_USE  InpDtNarrow     = PATTERN_DOWN;       // descending triangle
input ENUM_PATTERN_USE  InpConverging   = PATTERN_ANY;        // symmetrical triangle
input group "Display"
input int               InpKeep         = 20;                 // patterns kept on the chart
input bool              InpShowLabel    = true;               // pattern labels
input color             InpUpColor      = C'0,150,136';       // broke up
input color             InpDownColor    = C'224,86,58';       // broke down
input color             InpOpenColor    = C'66,110,200';      // still forming
input group "Alerts"
input bool              InpAlert        = false;              // alert on new patterns and breakouts

//+------------------------------------------------------------------+
//| Engine constants                                                 |
//+------------------------------------------------------------------+
#define MAX_SCHEMES       4         // zigzag settings scanned together
#define MAX_TIERS         500       // zigzag levels remembered per setting
#define SHAPE_KINDS       14        // shape codes 0 .. 13
#define LINE_HIT_CAP      0.2       // a line may cross under this share of bars
#define KIND_NONE         0         // lines do not make a known shape
#define KIND_UP_CHANNEL   1         // both lines rise, parallel
#define KIND_DN_CHANNEL   2         // both lines fall, parallel
#define KIND_RANGE        3         // flat parallel lines
#define KIND_RISE_WIDE    4         // both rise, moving apart
#define KIND_FALL_WIDE    5         // both fall, moving apart
#define KIND_BROADENING   6         // top rises, bottom falls
#define KIND_ASC_WIDE     7         // top rises, bottom flat
#define KIND_DESC_WIDE    8         // top flat, bottom falls
#define KIND_RISE_WEDGE   9         // both rise, closing in
#define KIND_FALL_WEDGE   10        // both fall, closing in
#define KIND_SYMMETRIC    11        // top falls, bottom rises
#define KIND_DESC_TRI     12        // top falls, bottom flat
#define KIND_ASC_TRI      13        // top flat, bottom rises
#define STATE_FORMING     0         // no close outside the lines yet
#define STATE_UP          1         // a close above the top line
#define STATE_DOWN        2         // a close below the bottom line
#define STATE_HIT_UP      3         // the target above was reached
#define STATE_HIT_DOWN    4         // the target below was reached
#define STATE_FAILED      5         // a close back past the middle
#define STATE_EXPIRED     6         // no breakout in the wait
#define NEST_SPAN         2.0       // a larger pattern spans at least this many times the smaller
#define NEST_TOL          0.1       // share of the larger height the smaller may poke out

//+------------------------------------------------------------------+
//| One zigzag swing                                                 |
//+------------------------------------------------------------------+
struct SwingPoint
  {
   int               bar;           // bar of the swing, 0 = first bar scanned
   double            price;         // high of a swing high, low of a swing low
   int               dir;           // 1 high, -1 low; 2 or -2 beyond the last swing of its kind
   int               tier;          // zigzag level, 0 = the base zigzag
  };

//+------------------------------------------------------------------+
//| Settings the engine runs with                                    |
//+------------------------------------------------------------------+
struct ScanRules
  {
   int               schemes;                  // zigzag settings in use
   int               length[MAX_SCHEMES];      // bars in the swing window
   int               depth[MAX_SCHEMES];       // swings kept by the zigzag
   int               swings;                   // swings per pattern, 5 or 6
   double            flat;                     // slope band read as flat
   bool              barCheck;                 // compare the time of the swings
   double            barLimit;                 // least time ratio of two swings
   bool              skipInside;             // skip a start inside a known shape
   bool              allowed[SHAPE_KINDS];     // shape codes that are shown
   int               lastSwing[SHAPE_KINDS];   // 0 any, 1 up, -1 down
   int               keep;                     // shapes remembered for the checks
  };

//+------------------------------------------------------------------+
//| A pattern: swings set on its two lines                           |
//+------------------------------------------------------------------+
struct ChartShape
  {
   int               count;         // swings in the pattern
   int               bar[6];        // bar of each swing, oldest first
   double            price[6];      // each swing moved onto its line
   int               first;         // bar of the first swing
   int               last;          // bar of the last swing
   double            a1;            // line of swings 1, 3, 5 at the first bar
   double            a2;            // the same line at the last bar
   double            b1;            // line of swings 2, 4, 6 at the first bar
   double            b2;            // the same line at the last bar
   int               kind;          // KIND_ code
   int               closeSide;       // 1 when the last swing went up
   int               found;         // bar on which the pattern was found
   int               scheme;        // zigzag setting that found it
   int               tier;          // zigzag level that found it
   double            raw[6];        // swing prices before they were set on the lines
  };

//+------------------------------------------------------------------+
//| Sign of a number as -1, 0 or 1                                   |
//+------------------------------------------------------------------+
int SignOf(const double v)
  {
   return((v>0) ? 1 : ((v<0) ? -1 : 0));
  }

//+------------------------------------------------------------------+
//| Price of the line through (b1,p1) and (b2,p2) at bar b; false    |
//| when both points sit on the same bar                             |
//+------------------------------------------------------------------+
bool LinePrice(const int b1,const double p1,const int b2,const double p2,const int b,double &v)
  {
   if(b2==b1)
      return(false);
   v=p1+(p2-p1)*(b-b1)/(double)(b2-b1);
   return(true);
  }

//+------------------------------------------------------------------+
//| Swings of one zigzag level, newest last; the oldest drops out    |
//| when the list is full                                            |
//+------------------------------------------------------------------+
class SwingChain
  {
private:
   SwingPoint        m_pts[];       // swings, oldest first
   int               m_count;       // swings held
   int               m_cap;         // swings kept at most

public:
   int               tier;          // zigzag level of the list
   //---
                     SwingChain(void) : m_count(0),m_cap(0),tier(0) {}
   //---
   void              Init(const int cap,const int level);
   //---
   int               Count(void) const { return(m_count); }
   //---
   int               Capacity(void) const { return(m_cap); }
   //--- k = 0 is the newest swing
   SwingPoint        Recent(const int k) const { return(m_pts[m_count-1-k]); }
   //---
   void              DropRecent(void) { if(m_count>0) m_count--; }
   //---
   void              Clear(void) { m_count=0; }
   //---
   bool              Append(SwingPoint &p);
  };

//+------------------------------------------------------------------+
//| Empties the list and sets its size and level                     |
//+------------------------------------------------------------------+
void SwingChain::Init(const int cap,const int level)
  {
   m_cap=MathMax(1,cap);
   if(ArraySize(m_pts)<m_cap)
      ArrayResize(m_pts,m_cap);
   m_count=0;
   tier=level;
  }

//+------------------------------------------------------------------+
//| Adds the newest swing. A swing beyond the last swing of its kind |
//| gets a doubled direction. Two swings of the same kind in a row   |
//| are refused                                                      |
//+------------------------------------------------------------------+
bool SwingChain::Append(SwingPoint &p)
  {
   int d=SignOf(p.dir);
   if(m_count>=1)
     {
      if(SignOf(m_pts[m_count-1].dir)==d)
         return(false);
      if(m_count>=2)
        {
         double ref=m_pts[m_count-2].price;
         p.dir=(d*p.price>d*ref) ? 2*d : d;
        }
     }
   if(m_count==m_cap)
     {
      for(int k=1; k<m_count; k++)
         m_pts[k-1]=m_pts[k];
      m_count--;
     }
   m_pts[m_count]=p;
   m_count++;
   return(true);
  }

//+------------------------------------------------------------------+
//| Base zigzag: a swing high when a bar makes the highest high of   |
//| the window, a swing low on the lowest low; a swing is forced     |
//| when the last one is a full window old                           |
//+------------------------------------------------------------------+
class SwingTracker
  {
private:
   int               m_length;      // bars in the window

public:
   SwingChain        chain;         // swings found so far
   //---
   void              Init(const int length,const int depth);
   //---
   bool              Step(const int i,const double &h[],const double &l[]);
  };

//+------------------------------------------------------------------+
//| Sets the window and the number of swings kept                    |
//+------------------------------------------------------------------+
void SwingTracker::Init(const int length,const int depth)
  {
   m_length=MathMax(1,length);
   chain.Init(depth,0);
  }

//+------------------------------------------------------------------+
//| Reads bar i; true when a swing was added or moved. A tie for the |
//| highest high or lowest low goes to the newest bar                |
//+------------------------------------------------------------------+
bool SwingTracker::Step(const int i,const double &h[],const double &l[])
  {
   int    n=m_length;
   double hi=0.0,lo=0.0;
   int    hiAt=1,loAt=1;
   if(i>=n-1)
     {
      hi=h[i];
      lo=l[i];
      hiAt=0;
      loAt=0;
      for(int k=1; k<n; k++)
        {
         if(h[i-k]>hi)
           {
            hi=h[i-k];
            hiAt=-k;
           }
         if(l[i-k]<lo)
           {
            lo=l[i-k];
            loAt=-k;
           }
        }
     }
   int        way=1;
   int        gap=0;
   bool       fresh=false;
   bool       twice=false;
   int        held=chain.Count();
   SwingPoint last;
   ZeroMemory(last);
   if(held>0)
     {
      last=chain.Recent(0);
      way=SignOf(last.dir);
      gap=i-last.bar;
     }
   if(held>1)
     {
      SwingPoint prev=chain.Recent(1);
      if(way==1 && loAt==0)
         twice=(lo<prev.price);
      else
         if(way==-1 && hiAt==0)
            twice=(hi>prev.price);
     }
   bool overflow=(gap>=n);
//--- the bar extends the last swing
   if(((way==1 && hiAt==0) || (way==-1 && loAt==0)) && held>=1)
     {
      double v=(way==1) ? hi : lo;
      if(v*last.dir>=last.price*last.dir)
        {
         fresh=true;
         chain.DropRecent();
         SwingPoint p;
         p.bar=i;
         p.price=v;
         p.dir=way;
         p.tier=0;
         chain.Append(p);
        }
     }
//--- the bar makes a swing the other way
   if((way==1 && loAt==0) || (way==-1 && hiAt==0 && (!fresh || twice)))
     {
      SwingPoint p;
      p.bar=i;
      p.price=(way==1) ? lo : hi;
      p.dir=-way;
      p.tier=0;
      chain.Append(p);
      fresh=true;
     }
//--- the last swing is a full window old
   if(overflow && !fresh)
     {
      SwingPoint p;
      p.bar=i+((way==1) ? loAt : hiAt);
      p.price=(way==1) ? lo : hi;
      p.dir=-way;
      p.tier=0;
      chain.Append(p);
      fresh=true;
     }
   return(fresh);
  }

//+------------------------------------------------------------------+
//| Builds the next zigzag level from the swings of a level: keeps   |
//| the swings that go beyond the last swing of their kind and the   |
//| deepest swing between them; empty when it would not be shorter   |
//+------------------------------------------------------------------+
void BuildTier(const SwingChain &src,SwingChain &dst)
  {
   dst.Init(src.Capacity(),src.tier+1);
   int        n=src.Count();
   bool       haveUp=false,haveDown=false;
   SwingPoint up,down;
   ZeroMemory(up);
   ZeroMemory(down);
   for(int i=n-1; i>=0; i--)
     {
      SwingPoint p=src.Recent(i);
      int        d=p.dir;
      int        nd=SignOf(d);
      double     v=p.price;
      p.tier++;
      if(dst.Count()>0)
        {
         SwingPoint top=dst.Recent(0);
         int        td=SignOf(top.dir);
         double     tv=top.price;
         if(MathAbs(d)==2)
           {
            if(td==nd)
              {
               if(d*tv<d*v)
                  dst.DropRecent();
               else
                 {
                  if(nd>0 ? haveDown : haveUp)
                    {
                     SwingPoint t=(nd>0) ? down : up;
                     dst.Append(t);
                    }
                  else
                     continue;
                 }
              }
            else
               if(haveUp && haveDown)
                 {
                  SwingPoint f=(nd>0) ? up : down;
                  SwingPoint s=(nd>0) ? down : up;
                  if(nd*f.price>nd*p.price)
                    {
                     dst.Append(f);
                     dst.Append(s);
                    }
                 }
            dst.Append(p);
            haveUp=false;
            haveDown=false;
           }
         else
           {
            bool have=(nd>0) ? haveUp : haveDown;
            if(have)
              {
               SwingPoint t=(nd>0) ? up : down;
               if(v*d>t.price*d)
                 {
                  if(nd>0)
                     up=p;
                  else
                     down=p;
                 }
              }
            else
              {
               if(nd>0)
                 {
                  up=p;
                  haveUp=true;
                 }
               else
                 {
                  down=p;
                  haveDown=true;
                 }
              }
           }
        }
      else
         if(MathAbs(d)==2)
            dst.Append(p);
     }
   if(dst.Count()>=n)
      dst.Clear();
  }

//+------------------------------------------------------------------+
//| Shape code from the two lines at the first and last bar. A line  |
//| counts as flat when its end stays within the flat band of the    |
//| height it would have from the far side of the other line         |
//+------------------------------------------------------------------+
int ShapeKind(const double a1,const double a2,const double b1,const double b2,
              const int span,const double flat)
  {
   double upNum,upDen,dnNum,dnDen;
   if(a1>b1)
     {
      upNum=a2-MathMin(b1,b2);
      upDen=a1-MathMin(b1,b2);
      dnNum=b2-MathMax(a1,a2);
      dnDen=b1-MathMax(a1,a2);
     }
   else
     {
      upNum=b2-MathMin(a1,a2);
      upDen=b1-MathMin(a1,a2);
      dnNum=a2-MathMax(b1,b2);
      dnDen=a1-MathMax(b1,b2);
     }
   int topWay=0,lowWay=0;
   if(upDen!=0.0)
     {
      double q=upNum/upDen;
      topWay=(q>1+flat) ? 1 : ((q<1-flat) ? -1 : 0);
     }
   if(dnDen!=0.0)
     {
      double q=dnNum/dnDen;
      lowWay=(q>1+flat) ? -1 : ((q<1-flat) ? 1 : 0);
     }
   double startGap=MathAbs(a1-b1);
   double endGap=MathAbs(a2-b2);
   double minGap=MathMin(startGap,endGap);
   double closing=MathAbs(startGap-endGap)/span;
   bool   wide=(MathAbs(a2-b2)>MathAbs(a1-b1));
   bool   narrow=(MathAbs(a2-b2)<MathAbs(a1-b1));
   bool   parallel=(closing!=0.0 && minGap/closing>2*span) || (!wide && !narrow) ||
                   (topWay==0 && lowWay==0);
   if(SignOf(a1-b1)!=SignOf(a2-b2))
      return(KIND_NONE);
   if(parallel)
     {
      if(topWay>0 && lowWay>0)
         return(KIND_UP_CHANNEL);
      if(topWay<0 && lowWay<0)
         return(KIND_DN_CHANNEL);
      return(KIND_RANGE);
     }
   if(wide)
     {
      if(topWay>0 && lowWay>0)
         return(KIND_RISE_WIDE);
      if(topWay<0 && lowWay<0)
         return(KIND_FALL_WIDE);
      if(topWay>0 && lowWay<0)
         return(KIND_BROADENING);
      if(topWay>0 && lowWay==0)
         return(KIND_ASC_WIDE);
      if(topWay==0 && lowWay<0)
         return(KIND_DESC_WIDE);
      return(KIND_NONE);
     }
   if(narrow)
     {
      if(topWay>0 && lowWay>0)
         return(KIND_RISE_WEDGE);
      if(topWay<0 && lowWay<0)
         return(KIND_FALL_WEDGE);
      if(topWay<0 && lowWay>0)
         return(KIND_SYMMETRIC);
      if(lowWay==0)
         return((topWay<0) ? KIND_DESC_TRI : KIND_UP_CHANNEL);
      if(topWay==0)
         return((lowWay>0) ? KIND_ASC_TRI : KIND_DN_CHANNEL);
     }
   return(KIND_NONE);
  }

//+------------------------------------------------------------------+
//| Scans the bars one at a time: steps every zigzag, builds the     |
//| levels above a zigzag that has a new swing and tests the last    |
//| swings of each level for a pattern                               |
//+------------------------------------------------------------------+
class ScanEngine
  {
private:
   ScanRules         m_rules;                  // settings
   double            m_o[];                    // opens of the scanned bars
   double            m_h[];                    // highs
   double            m_l[];                    // lows
   double            m_c[];                    // closes
   int               m_bars;                   // bars scanned
   SwingTracker      m_track[MAX_SCHEMES];     // one base zigzag per setting
   int               m_seen[MAX_SCHEMES][MAX_TIERS]; // newest swing tested per level
   ChartShape        m_store[];                // latest shapes, for the checks
   int               m_stored;                 // shapes in the store
   ChartShape        m_new[];                  // shapes found on the last bar
   int               m_newCount;               // shapes found on the last bar
   SwingChain        m_tierA;                  // scratch level
   SwingChain        m_tierB;                  // scratch level
   //---
   bool              BarsEven(const int a,const int b,const int c) const;
   bool              Probe(const int b1,const double p1,const int b2,const double p2,
                           const int from,const int to,const int other,const int dir,
                           double &score) const;
   bool              FitLine(const SwingPoint &pts[],const int i0,const int i1,const int i2,
                             const int from,const int to,const int dir,
                             int &lb1,double &lp1,int &lb2,double &lp2) const;
   bool              FitPair(const SwingPoint &pts[],const int i0,const int i1,
                             const int from,const int to,const int dir,
                             int &lb1,double &lp1,int &lb2,double &lp2) const;
   bool              ShapeFromSwings(SwingPoint &pts[],ChartShape &sh) const;
   bool              ShapeFromChain(const SwingChain &ch,ChartShape &sh) const;
   void              Remember(const ChartShape &sh);
   bool              ScanTier(const int s,const SwingChain &ch,const int i);

public:
   void              Setup(const ScanRules &rules);
   //---
   int               Feed(const double o,const double h,const double l,const double c);
   //---
   int               Bars(void) const { return(m_bars); }
   //---
   int               NewCount(void) const { return(m_newCount); }
   //---
   ChartShape        NewShape(const int k) const { return(m_new[k]); }
   //---
   double            High(const int b) const { return(m_h[b]); }
   //---
   double            Low(const int b) const { return(m_l[b]); }
   //---
   double            Close(const int b) const { return(m_c[b]); }
  };

//+------------------------------------------------------------------+
//| Starts over with new settings                                    |
//+------------------------------------------------------------------+
void ScanEngine::Setup(const ScanRules &rules)
  {
   m_rules=rules;
   m_bars=0;
   m_stored=0;
   m_newCount=0;
   ArrayResize(m_o,0,4096);
   ArrayResize(m_h,0,4096);
   ArrayResize(m_l,0,4096);
   ArrayResize(m_c,0,4096);
   ArrayResize(m_store,MathMax(1,m_rules.keep));
   for(int s=0; s<MAX_SCHEMES; s++)
     {
      if(s<m_rules.schemes)
         m_track[s].Init(m_rules.length[s],m_rules.depth[s]);
      for(int t=0; t<MAX_TIERS; t++)
         m_seen[s][t]=-1;
     }
  }

//+------------------------------------------------------------------+
//| True when the time between swings a, b and b, c is in balance    |
//+------------------------------------------------------------------+
bool ScanEngine::BarsEven(const int a,const int b,const int c) const
  {
   if(!m_rules.barCheck)
      return(true);
   int den=MathAbs(b-a);
   if(den==0)
      return(false);
   double q=MathAbs(c-b)/(double)den;
   return(q>=m_rules.barLimit && q<=1.0/m_rules.barLimit);
  }

//+------------------------------------------------------------------+
//| Walks a line over the bars from..to. It fails when it leaves a   |
//| whole candle body on its outer side, or misses the candle of the |
//| swing it did not go through; score = candles the line crosses    |
//+------------------------------------------------------------------+
bool ScanEngine::Probe(const int b1,const double p1,const int b2,const double p2,
                       const int from,const int to,const int other,const int dir,
                       double &score) const
  {
   bool   valid=true;
   double total=0.0;
   score=0.0;
   for(int b=from; b<=to; b++)
     {
      total+=1.0;
      double reach=(dir>0) ? m_h[b] : m_l[b];
      double back=(dir>0) ? m_l[b] : m_h[b];
      double lp=0.0;
      bool   has=LinePrice(b1,p1,b2,p2,b,lp);
      if(has && lp*dir<MathMin(m_o[b]*dir,m_c[b]*dir))
        {
         valid=false;
         break;
        }
      if(has && lp*dir>=back*dir && lp*dir<=reach*dir)
         score+=1.0;
      else
         if(b==other)
           {
            valid=false;
            break;
           }
     }
   return(valid && score/total<LINE_HIT_CAP);
  }

//+------------------------------------------------------------------+
//| Best of the three lines through two of three swings: the one     |
//| that holds and crosses the most candles; the line through the    |
//| last two swings when neither of the other two wins               |
//+------------------------------------------------------------------+
bool ScanEngine::FitLine(const SwingPoint &pts[],const int i0,const int i1,const int i2,
                         const int from,const int to,const int dir,
                         int &lb1,double &lp1,int &lb2,double &lp2) const
  {
   double s1,s2,s3;
   bool   v1=Probe(pts[i0].bar,pts[i0].price,pts[i2].bar,pts[i2].price,from,to,pts[i1].bar,dir,s1);
   bool   v2=Probe(pts[i0].bar,pts[i0].price,pts[i1].bar,pts[i1].price,from,to,pts[i2].bar,dir,s2);
   bool   v3=Probe(pts[i1].bar,pts[i1].price,pts[i2].bar,pts[i2].price,from,to,pts[i0].bar,dir,s3);
   if(v1 && s1>MathMax(s2,s3))
     {
      lb1=pts[i0].bar;
      lp1=pts[i0].price;
      lb2=pts[i2].bar;
      lp2=pts[i2].price;
      return(true);
     }
   if(v2 && s2>MathMax(s1,s3))
     {
      lb1=pts[i0].bar;
      lp1=pts[i0].price;
      lb2=pts[i1].bar;
      lp2=pts[i1].price;
      return(true);
     }
   lb1=pts[i1].bar;
   lp1=pts[i1].price;
   lb2=pts[i2].bar;
   lp2=pts[i2].price;
   return(v3);
  }

//+------------------------------------------------------------------+
//| Line through two swings, tested over the bars from..to           |
//+------------------------------------------------------------------+
bool ScanEngine::FitPair(const SwingPoint &pts[],const int i0,const int i1,
                         const int from,const int to,const int dir,
                         int &lb1,double &lp1,int &lb2,double &lp2) const
  {
   double s=0.0;
   lb1=pts[i0].bar;
   lp1=pts[i0].price;
   lb2=pts[i1].bar;
   lp2=pts[i1].price;
   return(Probe(lb1,lp1,lb2,lp2,from,to,pts[i0].bar,dir,s));
  }

//+------------------------------------------------------------------+
//| Pattern from five or six swings, oldest first: time balance,     |
//| one line for the odd swings and one for the even swings, shape   |
//| code and the filters of the settings                             |
//+------------------------------------------------------------------+
bool ScanEngine::ShapeFromSwings(SwingPoint &pts[],ChartShape &sh) const
  {
   int n=m_rules.swings;
   bool even=(n==6) ? (BarsEven(pts[1].bar,pts[3].bar,pts[5].bar) &&
                       BarsEven(pts[0].bar,pts[2].bar,pts[4].bar)) :
             BarsEven(pts[0].bar,pts[2].bar,pts[4].bar);
   if(!even)
      return(false);
   int from=pts[0].bar;
   int to=pts[n-1].bar;
   int way=(pts[0].price>pts[1].price) ? 1 : -1;
   int ab1,ab2,bb1,bb2;
   double ap1,ap2,bp1,bp2;
   bool okA=FitLine(pts,0,2,4,from,to,way,ab1,ap1,ab2,ap2);
   bool okB=(n==6) ? FitLine(pts,1,3,5,from,to,-way,bb1,bp1,bb2,bp2) :
            FitPair(pts,1,3,from,to,-way,bb1,bp1,bb2,bp2);
   if(!okA || !okB)
      return(false);
   ZeroMemory(sh);
   sh.count=n;
   sh.first=from;
   sh.last=to;
   sh.closeSide=SignOf(pts[n-1].price-pts[n-2].price);
   LinePrice(ab1,ap1,ab2,ap2,from,sh.a1);
   LinePrice(ab1,ap1,ab2,ap2,to,sh.a2);
   LinePrice(bb1,bp1,bb2,bp2,from,sh.b1);
   LinePrice(bb1,bp1,bb2,bp2,to,sh.b2);
   for(int k=0; k<n; k++)
     {
      sh.bar[k]=pts[k].bar;
      sh.raw[k]=pts[k].price;
      if(k%2==1)
         LinePrice(bb1,bp1,bb2,bp2,pts[k].bar,sh.price[k]);
      else
         LinePrice(ab1,ap1,ab2,ap2,pts[k].bar,sh.price[k]);
     }
   sh.kind=ShapeKind(sh.a1,sh.a2,sh.b1,sh.b2,to-from,m_rules.flat);
   int need=m_rules.lastSwing[sh.kind];
   return(m_rules.allowed[sh.kind] && (need==0 || need==sh.closeSide));
  }

//+------------------------------------------------------------------+
//| Pattern from the last swings of a level, unless it starts inside |
//| a remembered shape or repeats one                                |
//+------------------------------------------------------------------+
bool ScanEngine::ShapeFromChain(const SwingChain &ch,ChartShape &sh) const
  {
   int        n=m_rules.swings;
   SwingPoint pts[6];
   for(int j=0; j<n; j++)
      pts[j]=ch.Recent(n-1-j);
   for(int k=0; k<m_stored; k++)
     {
      if(m_rules.skipInside && pts[0].bar>m_store[k].first && pts[0].bar<m_store[k].last)
         return(false);
      bool same=true;
      for(int j=0; j<n-1; j++)
         if(pts[j].bar!=m_store[k].bar[j])
           {
            same=false;
            break;
           }
      if(same)
         return(false);
     }
   return(ShapeFromSwings(pts,sh));
  }

//+------------------------------------------------------------------+
//| Keeps a shape for the checks; the oldest drops out when full     |
//+------------------------------------------------------------------+
void ScanEngine::Remember(const ChartShape &sh)
  {
   int cap=ArraySize(m_store);
   if(m_stored==cap)
     {
      for(int k=1; k<m_stored; k++)
         m_store[k-1]=m_store[k];
      m_stored--;
     }
   m_store[m_stored]=sh;
   m_stored++;
  }

//+------------------------------------------------------------------+
//| Tests one level of setting s on bar i. False when the level has  |
//| too few swings or its newest swing was already tested, which     |
//| ends the walk up the levels                                      |
//+------------------------------------------------------------------+
bool ScanEngine::ScanTier(const int s,const SwingChain &ch,const int i)
  {
   if(ch.Count()<6 || ch.tier>=MAX_TIERS)
      return(false);
   int newest=ch.Recent(0).bar;
   if(m_seen[s][ch.tier]>=newest)
      return(false);
   m_seen[s][ch.tier]=newest;
   ChartShape sh;
   if(ShapeFromChain(ch,sh))
     {
      sh.found=i;
      sh.scheme=s;
      sh.tier=ch.tier;
      Remember(sh);
      ArrayResize(m_new,m_newCount+1,16);
      m_new[m_newCount]=sh;
      m_newCount++;
     }
   return(true);
  }

//+------------------------------------------------------------------+
//| Adds one closed bar and scans it. Returns the shapes found       |
//+------------------------------------------------------------------+
int ScanEngine::Feed(const double o,const double h,const double l,const double c)
  {
   int i=m_bars;
   ArrayResize(m_o,i+1,4096);
   ArrayResize(m_h,i+1,4096);
   ArrayResize(m_l,i+1,4096);
   ArrayResize(m_c,i+1,4096);
   m_o[i]=o;
   m_h[i]=h;
   m_l[i]=l;
   m_c[i]=c;
   m_bars++;
   m_newCount=0;
   for(int s=0; s<m_rules.schemes; s++)
     {
      if(!m_track[s].Step(i,m_h,m_l))
         continue;
      if(!ScanTier(s,m_track[s].chain,i))
         continue;
      BuildTier(m_track[s].chain,m_tierA);
      bool onA=true;
      while(true)
        {
         if(onA)
           {
            if(!ScanTier(s,m_tierA,i))
               break;
            BuildTier(m_tierA,m_tierB);
           }
         else
           {
            if(!ScanTier(s,m_tierB,i))
               break;
            BuildTier(m_tierB,m_tierA);
           }
         onA=!onA;
        }
     }
   return(m_newCount);
  }

//+------------------------------------------------------------------+
//| A pattern on the board and what price did after it               |
//+------------------------------------------------------------------+
struct ShapeTrack
  {
   ChartShape        shape;         // the pattern as found
   int               serial;        // number of the pattern among all found
   int               quality;       // score 0 .. 100
   double            height;        // widest gap between the lines
   int               window;        // bars watched after the last swing and after a break
   int               state;         // STATE_ code
   int               breakBar;      // bar of the breakout close, -1 before
   double            level;         // broken line at the breakout bar
   double            target;        // measured move from the broken line
   int               endBar;        // bar that settled the state, -1 while open
   bool              done;          // nothing left to watch
   int               clip;          // last bar the drawing may use, -1 = no limit
   int               watched;       // last bar read
  };

//+------------------------------------------------------------------+
//| Top and bottom line of a pattern carried to bar b                |
//+------------------------------------------------------------------+
void TrackLines(const ShapeTrack &t,const int b,double &top,double &bottom)
  {
   double a=0.0,c=0.0;
   LinePrice(t.shape.first,t.shape.a1,t.shape.last,t.shape.a2,b,a);
   LinePrice(t.shape.first,t.shape.b1,t.shape.last,t.shape.b2,b,c);
   if(t.shape.a1>t.shape.b1)
     {
      top=a;
      bottom=c;
     }
   else
     {
      top=c;
      bottom=a;
     }
  }

//+------------------------------------------------------------------+
//| True when pattern o holds pattern i: not on the same level of    |
//| the same zigzag, i between the first and last swing of o with o  |
//| at least NEST_SPAN times as long, and both lines of i inside the |
//| zone of o at the first and last swing of i, give or take         |
//| NEST_TOL of the height of o                                      |
//+------------------------------------------------------------------+
bool ShapeHolds(const ShapeTrack &o,const ShapeTrack &i)
  {
   if(o.shape.scheme==i.shape.scheme && o.shape.tier==i.shape.tier)
      return(false);
   if(i.shape.first<o.shape.first || i.shape.last>o.shape.last)
      return(false);
   if(o.shape.last-o.shape.first<NEST_SPAN*(i.shape.last-i.shape.first))
      return(false);
   double tol=NEST_TOL*o.height;
   int    ends[2];
   ends[0]=i.shape.first;
   ends[1]=i.shape.last;
   for(int k=0; k<2; k++)
     {
      double ot,ob,it,ib;
      TrackLines(o,ends[k],ot,ob);
      TrackLines(i,ends[k],it,ib);
      if(it>ot+tol || ib<ob-tol)
         return(false);
     }
   return(true);
  }

//+------------------------------------------------------------------+
//| Quality score 0 .. 100: how close the swings sit to their lines, |
//| how even the swings are in time and how many closes stay inside  |
//+------------------------------------------------------------------+
int TrackQuality(const ShapeTrack &t,const ScanEngine &eng)
  {
   int    n=t.shape.count;
   double dev=0.0;
   for(int k=0; k<n; k++)
      dev+=MathAbs(t.shape.raw[k]-t.shape.price[k]);
   double fit=(t.height>0.0) ? MathMax(0.0,1.0-4.0*(dev/n)/t.height) : 0.0;
   int    shortest=INT_MAX,longest=0;
   for(int k=0; k<n-1; k++)
     {
      int leg=t.shape.bar[k+1]-t.shape.bar[k];
      shortest=MathMin(shortest,leg);
      longest=MathMax(longest,leg);
     }
   double even=(longest>0) ? shortest/(double)longest : 0.0;
   int    inside=0;
   for(int b=t.shape.first; b<=t.shape.last; b++)
     {
      double top,bottom;
      TrackLines(t,b,top,bottom);
      double c=eng.Close(b);
      if(c>=bottom && c<=top)
         inside++;
     }
   double score=100.0*(0.4*fit+0.3*even+0.3*inside/(double)(t.shape.last-t.shape.first+1));
   return((int)MathFloor(score+0.5));
  }

//+------------------------------------------------------------------+
//| Patterns on the chart, each followed bar by bar after its last   |
//| swing. A larger pattern around smaller ones keeps them all. A    |
//| new pattern that shares bars with patterns it neither holds nor  |
//| sits in enters only with a score as good as theirs and replaces  |
//| them; each drawing stops two bars before the next such pattern   |
//| starts                                                           |
//+------------------------------------------------------------------+
class ShapeBoard
  {
private:
   ShapeTrack        m_items[];     // patterns kept, oldest first
   int               m_count;       // patterns kept
   int               m_keep;        // patterns kept at most
   //---
   void              Reclip(void);
   bool              StepTrack(ShapeTrack &t,const ScanEngine &eng,const int b) const;
   bool              Rival(const ShapeTrack &a,const ShapeTrack &b) const;

public:
   //---
                     ShapeBoard(void) : m_count(0),m_keep(1) {}
   //---
   void              Setup(const int keep);
   //---
   int               Advance(const ScanEngine &eng,const int b);
   //---
   bool              Offer(const ChartShape &sh,const int serial,const ScanEngine &eng,const int found);
   //---
   int               Count(void) const { return(m_count); }
   //---
   ShapeTrack        Item(const int k) const { return(m_items[k]); }
   //---
   int               DrawEnd(const int k,const int cur) const;
   //---
   bool              Nested(const int a,const int b) const;
   //---
   bool              Holds(const int k) const;
   //---
   int               Depth(const int k) const;
  };

//+------------------------------------------------------------------+
//| Empties the board                                                |
//+------------------------------------------------------------------+
void ShapeBoard::Setup(const int keep)
  {
   m_keep=MathMax(1,keep);
   m_count=0;
   ArrayResize(m_items,0,64);
  }

//+------------------------------------------------------------------+
//| Reads bar b for one pattern. True when the bar broke it          |
//+------------------------------------------------------------------+
bool ShapeBoard::StepTrack(ShapeTrack &t,const ScanEngine &eng,const int b) const
  {
   if(t.done || b<=t.watched)
      return(false);
   t.watched=b;
   if(t.state==STATE_FORMING)
     {
      if(b>t.shape.last+t.window)
        {
         t.state=STATE_EXPIRED;
         t.endBar=t.shape.last+t.window;
         t.done=true;
         return(false);
        }
      double top,bottom;
      TrackLines(t,b,top,bottom);
      if(top<=bottom)
        {
         t.state=STATE_EXPIRED;
         t.endBar=b-1;
         t.done=true;
         return(false);
        }
      if(eng.Close(b)>top)
        {
         t.state=STATE_UP;
         t.breakBar=b;
         t.level=top;
         t.target=top+t.height;
         if(eng.High(b)>=t.target)
           {
            t.state=STATE_HIT_UP;
            t.endBar=b;
            t.done=true;
           }
         return(true);
        }
      if(eng.Close(b)<bottom)
        {
         t.state=STATE_DOWN;
         t.breakBar=b;
         t.level=bottom;
         t.target=bottom-t.height;
         if(eng.Low(b)<=t.target)
           {
            t.state=STATE_HIT_DOWN;
            t.endBar=b;
            t.done=true;
           }
         return(true);
        }
      return(false);
     }
   if(b>t.breakBar+t.window)
     {
      t.endBar=t.breakBar+t.window;
      t.done=true;
      return(false);
     }
   if(t.state==STATE_UP)
     {
      if(eng.High(b)>=t.target)
        {
         t.state=STATE_HIT_UP;
         t.endBar=b;
         t.done=true;
        }
      else
         if(eng.Close(b)<t.level-t.height/2.0)
           {
            t.state=STATE_FAILED;
            t.endBar=b;
            t.done=true;
           }
     }
   else
      if(t.state==STATE_DOWN)
        {
         if(eng.Low(b)<=t.target)
           {
            t.state=STATE_HIT_DOWN;
            t.endBar=b;
            t.done=true;
           }
         else
            if(eng.Close(b)>t.level+t.height/2.0)
              {
               t.state=STATE_FAILED;
               t.endBar=b;
               t.done=true;
              }
        }
   return(false);
  }

//+------------------------------------------------------------------+
//| Closed bar b for every pattern; returns the patterns it broke    |
//+------------------------------------------------------------------+
int ShapeBoard::Advance(const ScanEngine &eng,const int b)
  {
   int broke=0;
   for(int k=0; k<m_count; k++)
      if(StepTrack(m_items[k],eng,b))
         broke++;
   return(broke);
  }

//+------------------------------------------------------------------+
//| True when a and b share bars and neither holds the other         |
//+------------------------------------------------------------------+
bool ShapeBoard::Rival(const ShapeTrack &a,const ShapeTrack &b) const
  {
   if(!(a.shape.first<=b.shape.last+1 && b.shape.first<=a.shape.last+1))
      return(false);
   return(!ShapeHolds(a,b) && !ShapeHolds(b,a));
  }

//+------------------------------------------------------------------+
//| Offers a pattern found on bar found. It enters when no rival     |
//| sharing its bars has a better score, replaces those, reads the   |
//| bars after its last swing and pushes out the oldest when full    |
//+------------------------------------------------------------------+
bool ShapeBoard::Offer(const ChartShape &sh,const int serial,const ScanEngine &eng,const int found)
  {
   ShapeTrack t;
   ZeroMemory(t);
   t.shape=sh;
   t.serial=serial;
   t.height=MathMax(MathAbs(sh.a1-sh.b1),MathAbs(sh.a2-sh.b2));
   t.window=sh.last-sh.first;
   t.state=STATE_FORMING;
   t.breakBar=-1;
   t.endBar=-1;
   t.clip=-1;
   t.watched=sh.last;
   t.quality=TrackQuality(t,eng);
   int best=-1;
   for(int k=0; k<m_count; k++)
      if(Rival(t,m_items[k]))
         best=MathMax(best,m_items[k].quality);
   if(best>t.quality)
      return(false);
   int kept=0;
   for(int k=0; k<m_count; k++)
      if(!Rival(t,m_items[k]))
         m_items[kept++]=m_items[k];
   m_count=kept;
   for(int b=sh.last+1; b<=found; b++)
      StepTrack(t,eng,b);
   ArrayResize(m_items,m_count+1,64);
   m_items[m_count]=t;
   m_count++;
   while(m_count>m_keep)
     {
      for(int k=1; k<m_count; k++)
         m_items[k-1]=m_items[k];
      m_count--;
     }
   Reclip();
   return(true);
  }

//+------------------------------------------------------------------+
//| Each drawing stops two bars before the next pattern starts that  |
//| it neither holds nor sits in                                     |
//+------------------------------------------------------------------+
void ShapeBoard::Reclip(void)
  {
   for(int k=0; k<m_count; k++)
     {
      int next=INT_MAX;
      for(int j=0; j<m_count; j++)
         if(m_items[j].shape.first>m_items[k].shape.first && !Nested(j,k))
            next=MathMin(next,m_items[j].shape.first);
      m_items[k].clip=(next==INT_MAX) ? -1 : next-2;
     }
  }

//+------------------------------------------------------------------+
//| Last bar of the zone of pattern k when bar cur is the newest:    |
//| the breakout bar, the end of the wait, or cur while forming      |
//+------------------------------------------------------------------+
int ShapeBoard::DrawEnd(const int k,const int cur) const
  {
   int e=0;
   if(m_items[k].state==STATE_FORMING)
     {
      e=MathMin(m_items[k].shape.last+m_items[k].window,cur);
      while(e>m_items[k].shape.last)
        {
         double top,bottom;
         TrackLines(m_items[k],e,top,bottom);
         if(top>bottom)
            break;
         e--;
        }
     }
   else
      if(m_items[k].state==STATE_EXPIRED)
         e=m_items[k].endBar;
      else
         e=m_items[k].breakBar;
   if(m_items[k].clip>=0)
      e=MathMin(e,m_items[k].clip);
   return(e);
  }

//+------------------------------------------------------------------+
//| True when pattern a holds pattern b or b holds a                 |
//+------------------------------------------------------------------+
bool ShapeBoard::Nested(const int a,const int b) const
  {
   return(ShapeHolds(m_items[a],m_items[b]) || ShapeHolds(m_items[b],m_items[a]));
  }

//+------------------------------------------------------------------+
//| True when pattern k holds another pattern of the board           |
//+------------------------------------------------------------------+
bool ShapeBoard::Holds(const int k) const
  {
   for(int j=0; j<m_count; j++)
      if(j!=k && ShapeHolds(m_items[k],m_items[j]))
         return(true);
   return(false);
  }

//+------------------------------------------------------------------+
//| Patterns of the board that hold pattern k                        |
//+------------------------------------------------------------------+
int ShapeBoard::Depth(const int k) const
  {
   int d=0;
   for(int j=0; j<m_count; j++)
      if(j!=k && ShapeHolds(m_items[j],m_items[k]))
         d++;
   return(d);
  }

//+------------------------------------------------------------------+
//| Drawing constants                                                |
//+------------------------------------------------------------------+
#define WINDOW_BARS       5000            // bars scanned, counted back from the last bar
#define TEXT_FONT         "Arial"         // font of the labels
#define TEXT_SIZE         8               // size of the labels
#define FILL_PCT          24              // zone color, percent mixed into the chart background
#define FADED_PCT         20              // the same for failed and expired zones
#define FADED_COLOR       C'140,140,140'  // failed patterns and no breakout
#define OUTER_SHARE       0.5             // zone strength of a pattern around smaller ones
#define LABEL_GAP_PX      4               // space between a label and the candles
#define VIEW_CHECK_MS     200             // how often the chart view is checked

//+------------------------------------------------------------------+
//| Globals                                                          |
//+------------------------------------------------------------------+
ScanEngine  g_engine;               // the scanner
ShapeBoard  g_board;                // patterns on the chart and their state
ScanRules   g_rules;                // settings of the scanner
int         g_serial=0;             // patterns found so far
int         g_base=0;               // chart index of the first scanned bar
datetime    g_times[];              // open time of each scanned bar
datetime    g_liveTime=0;           // open time of the bar in progress
double      g_liveHigh=0.0;         // high of the bar in progress
double      g_liveLow=0.0;          // low of the bar in progress
string      g_prefix="";            // object name prefix of this copy
string      g_drawn[];              // objects of the last drawing
int         g_drawnCount=0;         // objects of the last drawing
bool        g_live=false;           // history done, alerts allowed
color       g_back=clrNONE;         // chart background the zones were mixed with
double      g_top[];                // top line of the pattern on the bar
double      g_bottom[];             // bottom line of the pattern on the bar
double      g_target[];             // measured target on the bar
string      g_geometry="";          // chart view the labels were placed for
string      g_zoneOrder="";         // patterns in the order their zones were made

//+------------------------------------------------------------------+
//| Pattern names                                                    |
//+------------------------------------------------------------------+
string ShapeName(const int kind)
  {
   switch(kind)
     {
      case KIND_UP_CHANNEL:
         return("Ascending channel");
      case KIND_DN_CHANNEL:
         return("Descending channel");
      case KIND_RANGE:
         return("Range channel");
      case KIND_RISE_WIDE:
         return("Rising broadening wedge");
      case KIND_FALL_WIDE:
         return("Falling broadening wedge");
      case KIND_BROADENING:
         return("Broadening triangle");
      case KIND_ASC_WIDE:
         return("Ascending broadening triangle");
      case KIND_DESC_WIDE:
         return("Descending broadening triangle");
      case KIND_RISE_WEDGE:
         return("Rising wedge");
      case KIND_FALL_WEDGE:
         return("Falling wedge");
      case KIND_SYMMETRIC:
         return("Symmetrical triangle");
      case KIND_DESC_TRI:
         return("Descending triangle");
      case KIND_ASC_TRI:
         return("Ascending triangle");
     }
   return("");
  }

//+------------------------------------------------------------------+
//| Words for the state of a pattern                                 |
//+------------------------------------------------------------------+
string StateText(const ShapeTrack &t)
  {
   string target=DoubleToString(t.target,_Digits);
   switch(t.state)
     {
      case STATE_FORMING:
         return("forming");
      case STATE_UP:
         return("broke up, target "+target);
      case STATE_DOWN:
         return("broke down, target "+target);
      case STATE_HIT_UP:
         return("up target "+target+" hit");
      case STATE_HIT_DOWN:
         return("down target "+target+" hit");
      case STATE_FAILED:
         return((t.target>t.level) ? "failed break up" : "failed break down");
     }
   return("no breakout");
  }

//+------------------------------------------------------------------+
//| Line color of a pattern state                                    |
//+------------------------------------------------------------------+
color StateColor(const int state)
  {
   if(state==STATE_UP || state==STATE_HIT_UP)
      return(InpUpColor);
   if(state==STATE_DOWN || state==STATE_HIT_DOWN)
      return(InpDownColor);
   if(state==STATE_FORMING)
      return(InpOpenColor);
   return(FADED_COLOR);
  }

//+------------------------------------------------------------------+
//| Direction filter of a pattern switch as -1, 0 or 1               |
//+------------------------------------------------------------------+
int UseWay(const ENUM_PATTERN_USE u)
  {
   return((u==PATTERN_UP) ? 1 : ((u==PATTERN_DOWN) ? -1 : 0));
  }

//+------------------------------------------------------------------+
//| Settings of the scanner from the inputs                          |
//+------------------------------------------------------------------+
void RulesFromInputs(ScanRules &r)
  {
   ZeroMemory(r);
   int len[MAX_SCHEMES],dep[MAX_SCHEMES];
   len[0]=InpZz1Length;
   dep[0]=InpZz1Depth;
   len[1]=InpZz2Length;
   dep[1]=InpZz2Depth;
   len[2]=InpZz3Length;
   dep[2]=InpZz3Depth;
   len[3]=InpZz4Length;
   dep[3]=InpZz4Depth;
   for(int s=0; s<MAX_SCHEMES; s++)
      if(len[s]>0)
        {
         r.length[r.schemes]=len[s];
         r.depth[r.schemes]=MathMax(1,MathMin(500,dep[s]));
         r.schemes++;
        }
   r.swings=(int)InpSwings;
   r.flat=InpFlatPct/100.0;
   r.barCheck=(InpBarLimit>0.0);
   r.barLimit=r.barCheck ? InpBarLimit : 0.0;
   r.skipInside=InpAvoidOverlap;
   r.keep=MathMax(1,InpKeep);
   ENUM_PATTERN_USE use[SHAPE_KINDS];
   use[0]=PATTERN_OFF;
   use[KIND_UP_CHANNEL]=InpUpChannel;
   use[KIND_DN_CHANNEL]=InpDnChannel;
   use[KIND_RANGE]=InpRgChannel;
   use[KIND_RISE_WIDE]=InpRwWide;
   use[KIND_FALL_WIDE]=InpFwWide;
   use[KIND_BROADENING]=InpDiverging;
   use[KIND_ASC_WIDE]=InpAtWide;
   use[KIND_DESC_WIDE]=InpDtWide;
   use[KIND_RISE_WEDGE]=InpRwNarrow;
   use[KIND_FALL_WEDGE]=InpFwNarrow;
   use[KIND_SYMMETRIC]=InpConverging;
   use[KIND_DESC_TRI]=InpDtNarrow;
   use[KIND_ASC_TRI]=InpAtNarrow;
   int common=(InpLastSwing==LAST_SWING_UP) ? 1 : ((InpLastSwing==LAST_SWING_DOWN) ? -1 : 0);
   for(int k=0; k<SHAPE_KINDS; k++)
     {
      r.allowed[k]=(use[k]!=PATTERN_OFF);
      r.lastSwing[k]=(k==0) ? 0 : ((InpLastSwing==LAST_SWING_EACH) ? UseWay(use[k]) : common);
     }
  }

//+------------------------------------------------------------------+
//| Keeps an object name as drawn by this pass                       |
//+------------------------------------------------------------------+
void MarkDrawn(const string name)
  {
   ArrayResize(g_drawn,g_drawnCount+1,256);
   g_drawn[g_drawnCount]=name;
   g_drawnCount++;
  }

//+------------------------------------------------------------------+
//| Creates or updates a straight segment between two points         |
//+------------------------------------------------------------------+
void PutSegment(const string name,const datetime t1,const double p1,const datetime t2,
                const double p2,const color clr,const int width,const ENUM_LINE_STYLE style,
                const string tip)
  {
   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_TREND,0,t1,p1,t2,p2);
   ObjectSetInteger(0,name,OBJPROP_TIME,0,t1);
   ObjectSetDouble(0,name,OBJPROP_PRICE,0,p1);
   ObjectSetInteger(0,name,OBJPROP_TIME,1,t2);
   ObjectSetDouble(0,name,OBJPROP_PRICE,1,p2);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,name,OBJPROP_WIDTH,width);
   ObjectSetInteger(0,name,OBJPROP_STYLE,style);
   ObjectSetInteger(0,name,OBJPROP_RAY_LEFT,false);
   ObjectSetInteger(0,name,OBJPROP_RAY_RIGHT,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetString(0,name,OBJPROP_TOOLTIP,tip);
   MarkDrawn(name);
  }

//+------------------------------------------------------------------+
//| Open time of a scanned bar; the bar in progress comes last       |
//+------------------------------------------------------------------+
datetime BarTime(const int bar)
  {
   return((bar<ArraySize(g_times)) ? g_times[bar] : g_liveTime);
  }

//+------------------------------------------------------------------+
//| High and low of a scanned bar, the bar in progress included      |
//+------------------------------------------------------------------+
void BarRange(const int bar,double &hi,double &lo)
  {
   if(bar<g_engine.Bars())
     {
      hi=g_engine.High(bar);
      lo=g_engine.Low(bar);
      return;
     }
   hi=g_liveHigh;
   lo=g_liveLow;
  }

//+------------------------------------------------------------------+
//| Hover text of a pattern                                          |
//+------------------------------------------------------------------+
string ShapeTip(const ShapeTrack &t)
  {
   return(StringFormat("%s\n%s\nquality %d of 100\nheight %s\nfrom %s to %s",ShapeName(t.shape.kind),
                       StateText(t),t.quality,DoubleToString(t.height,_Digits),
                       TimeToString(BarTime(t.shape.first)),TimeToString(BarTime(t.shape.last))));
  }

//+------------------------------------------------------------------+
//| Last bar of the target line of a broken pattern, -1 when none    |
//+------------------------------------------------------------------+
int TargetEnd(const ShapeTrack &t,const int cur)
  {
   if(t.breakBar<0)
      return(-1);
   int e=(t.state==STATE_HIT_UP || t.state==STATE_HIT_DOWN || t.state==STATE_FAILED) ? t.endBar :
         MathMin(t.breakBar+t.window,cur);
   if(t.clip>=0)
      e=MathMin(e,t.clip);
   return((e>=t.breakBar) ? e : -1);
  }

//+------------------------------------------------------------------+
//| Clears the buffers over the scanned bars                         |
//+------------------------------------------------------------------+
void ClearBuffers(const int from,const int to)
  {
   for(int i=from; i<=to; i++)
     {
      g_top[i]=EMPTY_VALUE;
      g_bottom[i]=EMPTY_VALUE;
      g_target[i]=EMPTY_VALUE;
     }
  }

//+------------------------------------------------------------------+
//| Scale, price range, height and first visible bar of the chart    |
//+------------------------------------------------------------------+
string ViewKey(void)
  {
   return(StringFormat("%d|%.8f|%.8f|%d|%d",(int)ChartGetInteger(0,CHART_SCALE),
                       ChartGetDouble(0,CHART_PRICE_MAX),ChartGetDouble(0,CHART_PRICE_MIN),
                       (int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS),
                       (int)ChartGetInteger(0,CHART_FIRST_VISIBLE_BAR)));
  }

//+------------------------------------------------------------------+
//| Highest and lowest price of the candles and zones on bars b0..b1 |
//| for the label of pattern k; zones of the patterns that hold k    |
//| count only when outer is true                                    |
//+------------------------------------------------------------------+
void LabelRoom(const int k,const int b0,const int b1,const int &ends[],const bool outer,
               double &hiMax,double &loMin)
  {
   int        cur=g_engine.Bars();
   ShapeTrack t=g_board.Item(k);
   hiMax=-DBL_MAX;
   loMin=DBL_MAX;
   for(int b=b0; b<=MathMin(b1,cur); b++)
     {
      double hi,lo;
      BarRange(b,hi,lo);
      hiMax=MathMax(hiMax,hi);
      loMin=MathMin(loMin,lo);
     }
   for(int j=0; j<g_board.Count(); j++)
     {
      ShapeTrack o=g_board.Item(j);
      if(!outer && j!=k && ShapeHolds(o,t))
         continue;
      for(int b=MathMax(b0,o.shape.first); b<=MathMin(b1,ends[j]); b++)
        {
         double top,bottom;
         TrackLines(o,b,top,bottom);
         hiMax=MathMax(hiMax,top);
         loMin=MathMin(loMin,bottom);
        }
     }
  }

//+------------------------------------------------------------------+
//| True when a label from lo to hi on bars b0..b1 crosses a line of |
//| a pattern that holds pattern k                                   |
//+------------------------------------------------------------------+
bool LabelCrosses(const int k,const int b0,const int b1,const int &ends[],const double lo,
                  const double hi)
  {
   ShapeTrack t=g_board.Item(k);
   for(int j=0; j<g_board.Count(); j++)
     {
      ShapeTrack o=g_board.Item(j);
      if(j==k || !ShapeHolds(o,t))
         continue;
      for(int b=MathMax(b0,o.shape.first); b<=MathMin(b1,ends[j]); b++)
        {
         double top,bottom;
         TrackLines(o,b,top,bottom);
         if((top>=lo && top<=hi) || (bottom>=lo && bottom<=hi))
            return(true);
        }
     }
   return(false);
  }

//+------------------------------------------------------------------+
//| Places the labels: above the candles and zones under the text,   |
//| or below them when there is no room above in the visible prices, |
//| and never on top of another label. The label of a pattern inside |
//| a larger one sits inside the larger zone unless it would cross   |
//| one of its lines. A pattern that starts left of the chart gets   |
//| its label on the first visible bar                               |
//+------------------------------------------------------------------+
void PlaceLabels(void)
  {
   int    scale=(int)ChartGetInteger(0,CHART_SCALE);
   double pmax=ChartGetDouble(0,CHART_PRICE_MAX),pmin=ChartGetDouble(0,CHART_PRICE_MIN);
   int    height=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS);
   g_geometry=ViewKey();
   if(!InpShowLabel)
      return;
   double ppp=(height>0 && pmax>pmin) ? (pmax-pmin)/height : 0.0;
   int    barPx=1<<(int)MathMax(0,MathMin(5,scale));
   int    cur=g_engine.Bars();
   int    seen=cur-(int)ChartGetInteger(0,CHART_FIRST_VISIBLE_BAR)+1;
   int    n=g_board.Count();
   int    order[],ends[];
   ArrayResize(order,n);
   ArrayResize(ends,n);
   for(int k=0; k<n; k++)
     {
      order[k]=k;
      ends[k]=g_board.DrawEnd(k,cur);
     }
   for(int a=0; a<n; a++)
      for(int b=a+1; b<n; b++)
         if(g_board.Item(order[b]).shape.first<g_board.Item(order[a]).shape.first)
           {
            int x=order[a];
            order[a]=order[b];
            order[b]=x;
           }
   int    fromBar[],toBar[];
   double lowP[],highP[];
   int    placed=0;
   ArrayResize(fromBar,n);
   ArrayResize(toBar,n);
   ArrayResize(lowP,n);
   ArrayResize(highP,n);
   TextSetFont(TEXT_FONT,-TEXT_SIZE*10);
   for(int q=0; q<n; q++)
     {
      int        k=order[q];
      ShapeTrack t=g_board.Item(k);
      string     name=g_prefix+IntegerToString(t.serial)+"_L";
      string     text=ShapeName(t.shape.kind)+" | "+StateText(t)+" | Q "+IntegerToString(t.quality);
      uint       w=0,h=0;
      TextGetSize(text,w,h);
      int        span=(int)MathCeil((w+2.0)/barPx)+1;
      int        b0=t.shape.first;
      if(b0<seen && seen<=ends[k])
         b0=seen;
      int        b1=b0+span;
      double     gap=LABEL_GAP_PX*ppp,tall=h*ppp;
      double     hiMax,loMin;
      LabelRoom(k,b0,b1,ends,false,hiMax,loMin);
      bool   up=(hiMax+gap+tall<=pmax || loMin-gap-tall<pmin);
      double lo=up ? hiMax+gap : loMin-gap-tall;
      if(LabelCrosses(k,b0,b1,ends,lo-gap,lo+tall+gap))
        {
         LabelRoom(k,b0,b1,ends,true,hiMax,loMin);
         up=(hiMax+gap+tall<=pmax || loMin-gap-tall<pmin);
         lo=up ? hiMax+gap : loMin-gap-tall;
        }
      for(int pass=0; pass<=placed; pass++)
        {
         bool moved=false;
         for(int j=0; j<placed; j++)
            if(fromBar[j]<=b1 && b0<=toBar[j] && lowP[j]<lo+tall+gap && lo<highP[j]+gap)
              {
               lo=up ? highP[j]+gap : lowP[j]-gap-tall;
               moved=true;
              }
         if(!moved)
            break;
        }
      fromBar[placed]=b0;
      toBar[placed]=b1;
      lowP[placed]=lo;
      highP[placed]=lo+tall;
      placed++;
      if(ObjectFind(0,name)<0)
         ObjectCreate(0,name,OBJ_TEXT,0,BarTime(b0),lo);
      ObjectSetInteger(0,name,OBJPROP_TIME,0,BarTime(b0));
      ObjectSetDouble(0,name,OBJPROP_PRICE,0,lo);
      ObjectSetString(0,name,OBJPROP_TEXT,text);
      ObjectSetString(0,name,OBJPROP_FONT,TEXT_FONT);
      ObjectSetInteger(0,name,OBJPROP_FONTSIZE,TEXT_SIZE);
      ObjectSetInteger(0,name,OBJPROP_COLOR,StateColor(t.state));
      ObjectSetInteger(0,name,OBJPROP_ANCHOR,ANCHOR_LEFT_LOWER);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
      ObjectSetString(0,name,OBJPROP_TOOLTIP,ShapeTip(t));
     }
  }

//+------------------------------------------------------------------+
//| Mixes a color over the chart background                          |
//+------------------------------------------------------------------+
color Faded(const color tint,const int percent)
  {
   color  back=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
   double a=MathMax(0,MathMin(100,percent))/100.0;
   int    r=(int)MathRound((tint&0xFF)*a+(back&0xFF)*(1-a));
   int    g=(int)MathRound(((tint>>8)&0xFF)*a+((back>>8)&0xFF)*(1-a));
   int    b=(int)MathRound(((tint>>16)&0xFF)*a+((back>>16)&0xFF)*(1-a));
   return((color)(r|(g<<8)|(b<<16)));
  }

//+------------------------------------------------------------------+
//| Creates or updates a filled triangle behind the candles          |
//+------------------------------------------------------------------+
void PutTriangle(const string name,const datetime t1,const double p1,const datetime t2,
                 const double p2,const datetime t3,const double p3,const color clr,const string tip)
  {
   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_TRIANGLE,0,t1,p1,t2,p2,t3,p3);
   ObjectSetInteger(0,name,OBJPROP_TIME,0,t1);
   ObjectSetDouble(0,name,OBJPROP_PRICE,0,p1);
   ObjectSetInteger(0,name,OBJPROP_TIME,1,t2);
   ObjectSetDouble(0,name,OBJPROP_PRICE,1,p2);
   ObjectSetInteger(0,name,OBJPROP_TIME,2,t3);
   ObjectSetDouble(0,name,OBJPROP_PRICE,2,p3);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,name,OBJPROP_FILL,true);
   ObjectSetInteger(0,name,OBJPROP_BACK,true);
   ObjectSetInteger(0,name,OBJPROP_WIDTH,1);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetString(0,name,OBJPROP_TOOLTIP,tip);
   MarkDrawn(name);
  }

//+------------------------------------------------------------------+
//| Fills the area between an upper and a lower straight line from   |
//| bar a to bar b with two triangles named base+1, base+2 ...       |
//+------------------------------------------------------------------+
void PutQuad(const string base,int &n,const int a,const double ua,const double la,const int b,
             const double ub,const double lb,const color clr,const string tip)
  {
   if(b<=a)
      return;
   n++;
   PutTriangle(base+IntegerToString(n),BarTime(a),ua,BarTime(b),ub,BarTime(b),lb,clr,tip);
   n++;
   PutTriangle(base+IntegerToString(n),BarTime(a),ua,BarTime(b),lb,BarTime(a),la,clr,tip);
  }

//+------------------------------------------------------------------+
//| Fills the band where the upper line is above the lower one from  |
//| bar a to bar b; where the lines cross, only the open side is     |
//| filled, so the band never reaches into the zone it borders       |
//+------------------------------------------------------------------+
void PutBand(const string base,int &n,const int a,const double ua,const double la,const int b,
             const double ub,const double lb,const color clr,const string tip)
  {
   if(b<=a)
      return;
   double da=ua-la,db=ub-lb;
   if(da>=0.0 && db>=0.0)
     {
      if(da>0.0 || db>0.0)
         PutQuad(base,n,a,ua,la,b,ub,lb,clr,tip);
      return;
     }
   if(da<=0.0 && db<=0.0)
      return;
   int    c=(int)MathRound(a+(b-a)*da/(da-db));
   c=MathMax(a,MathMin(b,c));
   double uc=ua+(ub-ua)*(c-a)/(double)(b-a);
   if(da>0.0 && c>a)
     {
      n++;
      PutTriangle(base+IntegerToString(n),BarTime(a),ua,BarTime(c),uc,BarTime(a),la,clr,tip);
     }
   if(db>0.0 && c<b)
     {
      n++;
      PutTriangle(base+IntegerToString(n),BarTime(c),uc,BarTime(b),ub,BarTime(b),lb,clr,tip);
     }
  }

//+------------------------------------------------------------------+
//| Draws the zone of pattern k up to bar e. Filled triangles that   |
//| overlap mix their colors on the chart, so a pattern around       |
//| smaller ones is cut in slices that leave each inner zone out:    |
//| the outer zone before, between and after the inner ones, and     |
//| over each inner one only the bands above and below it            |
//+------------------------------------------------------------------+
void PutZone(const int k,const int e,const int cur,const string tag,const color fill,const string tip)
  {
   ShapeTrack t=g_board.Item(k);
   int        n=g_board.Count();
   int        from[],to[],who[];
   int        m=0;
   for(int j=0; j<n; j++)
     {
      if(j==k)
         continue;
      ShapeTrack in=g_board.Item(j);
      if(!ShapeHolds(t,in))
         continue;
      bool deeper=false;
      for(int x=0; x<n && !deeper; x++)
         if(x!=k && x!=j && ShapeHolds(t,g_board.Item(x)) && ShapeHolds(g_board.Item(x),in))
            deeper=true;
      int a=MathMax(in.shape.first,t.shape.first);
      int b=MathMin(g_board.DrawEnd(j,cur),e);
      if(deeper || b<=a)
         continue;
      ArrayResize(from,m+1,8);
      ArrayResize(to,m+1,8);
      ArrayResize(who,m+1,8);
      int p=m;
      while(p>0 && from[p-1]>a)
        {
         from[p]=from[p-1];
         to[p]=to[p-1];
         who[p]=who[p-1];
         p--;
        }
      from[p]=a;
      to[p]=b;
      who[p]=j;
      m++;
     }
   string base=tag+"Z";
   int    cnt=0,at=t.shape.first;
   double ua,la,ub,lb,ia,ja,ib,jb;
   for(int q=0; q<m; q++)
     {
      //--- inner zones of one container never share bars; one that would is left out of the cut
      if(from[q]<at)
         continue;
      ShapeTrack in=g_board.Item(who[q]);
      TrackLines(t,at,ua,la);
      TrackLines(t,from[q],ub,lb);
      PutQuad(base,cnt,at,ua,la,from[q],ub,lb,fill,tip);
      ua=ub;
      la=lb;
      TrackLines(t,to[q],ub,lb);
      TrackLines(in,from[q],ia,ja);
      TrackLines(in,to[q],ib,jb);
      PutBand(base,cnt,from[q],ua,ia,to[q],ub,ib,fill,tip);
      PutBand(base,cnt,from[q],ja,la,to[q],jb,lb,fill,tip);
      at=to[q];
     }
   TrackLines(t,at,ua,la);
   TrackLines(t,e,ub,lb);
   PutQuad(base,cnt,at,ua,la,e,ub,lb,fill,tip);
  }

//+------------------------------------------------------------------+
//| Draws the board: each pattern a zone shaded by its state from    |
//| the first swing to its breakout, the end of the wait or the bar  |
//| in progress; solid lines over the swings, dashed after them, the |
//| measured target after a breakout and the label. A pattern around |
//| smaller ones is drawn first, behind them, with a lighter zone.   |
//| Deletes the objects of this copy that were not drawn again       |
//+------------------------------------------------------------------+
void Render(const int rates_total)
  {
   g_drawnCount=0;
   int cur=g_engine.Bars();
   int n=g_board.Count();
   ClearBuffers(g_base,rates_total-1);
   int order[],depth[];
   ArrayResize(order,n);
   ArrayResize(depth,n);
   for(int k=0; k<n; k++)
     {
      order[k]=k;
      depth[k]=g_board.Depth(k);
     }
   for(int a=0; a<n; a++)
      for(int b=a+1; b<n; b++)
         if(depth[order[b]]<depth[order[a]] ||
            (depth[order[b]]==depth[order[a]] && g_board.Item(order[b]).serial<g_board.Item(order[a]).serial))
           {
            int x=order[a];
            order[a]=order[b];
            order[b]=x;
           }
//--- zones are drawn in the order they were made: remake them all when the order changes
   string zones="";
   for(int q=0; q<n; q++)
      zones+=IntegerToString(g_board.Item(order[q]).serial)+"|";
   if(zones!=g_zoneOrder)
     {
      for(int i=ObjectsTotal(0,-1,OBJ_TRIANGLE)-1; i>=0; i--)
        {
         string name=ObjectName(0,i,-1,OBJ_TRIANGLE);
         if(StringFind(name,g_prefix)==0)
            ObjectDelete(0,name);
        }
      g_zoneOrder=zones;
     }
   for(int q=0; q<n; q++)
     {
      int        k=order[q];
      ShapeTrack t=g_board.Item(k);
      int        e=g_board.DrawEnd(k,cur);
      for(int b=t.shape.first; b<=e; b++)
        {
         double top,bottom;
         TrackLines(t,b,top,bottom);
         int ci=g_base+b;
         if(ci>=rates_total)
            break;
         g_top[ci]=top;
         g_bottom[ci]=bottom;
        }
      string tag=g_prefix+IntegerToString(t.serial)+"_";
      string tip=ShapeTip(t);
      color  clr=StateColor(t.state);
      double top0,bottom0,top1,bottom1,top2,bottom2;
      TrackLines(t,t.shape.first,top0,bottom0);
      TrackLines(t,t.shape.last,top1,bottom1);
      PutSegment(tag+"T",BarTime(t.shape.first),top0,BarTime(t.shape.last),top1,clr,1,STYLE_SOLID,tip);
      PutSegment(tag+"B",BarTime(t.shape.first),bottom0,BarTime(t.shape.last),bottom1,clr,1,STYLE_SOLID,tip);
      TrackLines(t,e,top2,bottom2);
      int   pct=(t.state==STATE_FAILED || t.state==STATE_EXPIRED) ? FADED_PCT : FILL_PCT;
      if(g_board.Holds(k))
         pct=(int)MathRound(pct*OUTER_SHARE);
      color fill=Faded(clr,pct);
      if(e>t.shape.first)
         PutZone(k,e,cur,tag,fill,tip);
      if(e>t.shape.last)
        {
         PutSegment(tag+"TP",BarTime(t.shape.last),top1,BarTime(e),top2,clr,1,STYLE_DASH,tip);
         PutSegment(tag+"BP",BarTime(t.shape.last),bottom1,BarTime(e),bottom2,clr,1,STYLE_DASH,tip);
        }
      int te=TargetEnd(t,cur);
      if(te>=0)
        {
         PutSegment(tag+"G",BarTime(t.breakBar),t.target,BarTime(te),t.target,clr,1,STYLE_DOT,tip);
         for(int b=t.breakBar; b<=te && g_base+b<rates_total; b++)
            g_target[g_base+b]=t.target;
        }
      if(InpShowLabel)
         MarkDrawn(tag+"L");
     }
   for(int i=ObjectsTotal(0,-1,-1)-1; i>=0; i--)
     {
      string name=ObjectName(0,i,-1,-1);
      if(StringFind(name,g_prefix)!=0)
         continue;
      bool keep=false;
      for(int k=0; k<g_drawnCount; k++)
         if(g_drawn[k]==name)
           {
            keep=true;
            break;
           }
      if(!keep)
         ObjectDelete(0,name);
     }
   g_back=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
   PlaceLabels();
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Forgets everything scanned                                       |
//+------------------------------------------------------------------+
void ResetScan(void)
  {
   g_engine.Setup(g_rules);
   g_board.Setup(g_rules.keep);
   g_serial=0;
   g_zoneOrder="";
   ArrayResize(g_times,0,4096);
   g_live=false;
  }

//+------------------------------------------------------------------+
//| 32-bit hash of a text, for the object prefix                     |
//+------------------------------------------------------------------+
uint TextHash(const string text)
  {
   uint h=2166136261;
   int  n=StringLen(text);
   for(int i=0; i<n; i++)
      h=(h^(uint)StringGetCharacter(text,i))*16777619;
   return(h);
  }

//+------------------------------------------------------------------+
//| Text of the settings, for the object prefix and the name         |
//+------------------------------------------------------------------+
string RulesKey(const ScanRules &r)
  {
   string key=StringFormat("%d|%d|%.4f|%d|%.4f|%d|%d",r.schemes,r.swings,r.flat,r.barCheck,
                           r.barLimit,r.skipInside,r.keep);
   for(int s=0; s<r.schemes; s++)
      key+=StringFormat("|%d/%d",r.length[s],r.depth[s]);
   for(int k=0; k<SHAPE_KINDS; k++)
      key+=StringFormat("|%d%d",r.allowed[k],r.lastSwing[k]);
   return(key);
  }

//+------------------------------------------------------------------+
//| Text of the default settings                                     |
//+------------------------------------------------------------------+
string DefaultKey(void)
  {
   ScanRules r;
   ZeroMemory(r);
   r.schemes=1;
   r.length[0]=8;
   r.depth[0]=55;
   r.swings=5;
   r.flat=0.2;
   r.barCheck=true;
   r.barLimit=0.382;
   r.skipInside=true;
   r.keep=20;
   for(int k=1; k<SHAPE_KINDS; k++)
      r.allowed[k]=true;
   return(RulesKey(r));
  }

//+------------------------------------------------------------------+
//| Sets up one buffer of a plot                                     |
//+------------------------------------------------------------------+
void BindBuffer(const int index,double &buf[])
  {
   SetIndexBuffer(index,buf,INDICATOR_DATA);
   ArraySetAsSeries(buf,false);
   ArrayInitialize(buf,EMPTY_VALUE);
  }

//+------------------------------------------------------------------+
//| Indicator initialization: settings, buffers, name and prefix     |
//+------------------------------------------------------------------+
int OnInit(void)
  {
   RulesFromInputs(g_rules);
   BindBuffer(0,g_top);
   BindBuffer(1,g_bottom);
   BindBuffer(2,g_target);
   for(int p=0; p<3; p++)
      PlotIndexSetDouble(p,PLOT_EMPTY_VALUE,EMPTY_VALUE);
   uint code=TextHash(RulesKey(g_rules));
   g_prefix=StringFormat("CPS_%s_%06X_",StringSubstr(EnumToString((ENUM_TIMEFRAMES)_Period),7),
                         code&0xFFFFFF);
//--- the default settings keep the plain name; other settings add their code
   string name="Chart Pattern Scanner";
   if(code!=TextHash(DefaultKey()))
      name+=StringFormat(" #%06X",code&0xFFFFFF);
   IndicatorSetString(INDICATOR_SHORTNAME,name);
   IndicatorSetInteger(INDICATOR_DIGITS,_Digits);
   ResetScan();
   EventSetMillisecondTimer(VIEW_CHECK_MS);
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Indicator deinitialization: removes the drawings                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0,g_prefix);
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Indicator iteration: closed bars into the scanner and the board, |
//| then the drawing; the bar in progress only extends the drawing   |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
                const double &open[],const double &high[],const double &low[],
                const double &close[],const long &tick_volume[],const long &volume[],
                const int &spread[])
  {
   ArraySetAsSeries(time,false);
   ArraySetAsSeries(open,false);
   ArraySetAsSeries(high,false);
   ArraySetAsSeries(low,false);
   ArraySetAsSeries(close,false);
   bool fresh=false;
   if(prev_calculated==0 || g_engine.Bars()==0 ||
      (g_base+g_engine.Bars()-1<rates_total &&
       time[g_base+g_engine.Bars()-1]!=g_times[g_engine.Bars()-1]))
     {
      ResetScan();
      g_base=MathMax(0,rates_total-WINDOW_BARS);
      ClearBuffers(0,rates_total-1);
      fresh=true;
     }
   if(g_rules.schemes==0)
      return(rates_total);
   bool changed=fresh;
//--- closed bars only: the bar in progress never changes the state
   for(int i=g_base+g_engine.Bars(); i<rates_total-1; i++)
     {
      int bar=g_engine.Bars();
      ArrayResize(g_times,bar+1,4096);
      g_times[bar]=time[i];
      int found=g_engine.Feed(open[i],high[i],low[i],close[i]);
      int broke=g_board.Advance(g_engine,bar);
      if(broke>0 && InpAlert && g_live)
         for(int k=0; k<g_board.Count(); k++)
           {
            ShapeTrack t=g_board.Item(k);
            if(t.breakBar==bar)
               Alert(_Symbol," ",StringSubstr(EnumToString((ENUM_TIMEFRAMES)_Period),7)," ",
                     ShapeName(t.shape.kind)," ",StateText(t));
           }
      for(int k=0; k<found; k++)
        {
         ChartShape sh=g_engine.NewShape(k);
         if(g_board.Offer(sh,g_serial,g_engine,bar) && InpAlert && g_live)
            Alert(_Symbol," ",StringSubstr(EnumToString((ENUM_TIMEFRAMES)_Period),7),
                  " new pattern: ",ShapeName(sh.kind));
         g_serial++;
        }
      changed=true;
     }
   g_live=true;
   bool moved=(g_liveTime!=time[rates_total-1] || g_liveHigh!=high[rates_total-1] ||
               g_liveLow!=low[rates_total-1]);
   g_liveTime=time[rates_total-1];
   g_liveHigh=high[rates_total-1];
   g_liveLow=low[rates_total-1];
   if(changed || moved)
      Render(rates_total);
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Places the labels again when the scale, the price range or the   |
//| first visible bar changed, and mixes the zone colors again on a  |
//| new background. The chart lays itself out after scroll and zoom  |
//| events, so a timer looks too                                     |
//+------------------------------------------------------------------+
void RefreshView(void)
  {
   if(g_rules.schemes==0 || g_engine.Bars()==0)
      return;
   if((color)ChartGetInteger(0,CHART_COLOR_BACKGROUND)!=g_back)
     {
      Render(ArraySize(g_top));
      return;
     }
   if(ViewKey()==g_geometry)
      return;
   PlaceLabels();
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Timer: catches the chart layout settling after a change          |
//+------------------------------------------------------------------+
void OnTimer(void)
  {
   RefreshView();
  }

//+------------------------------------------------------------------+
//| Chart event: labels follow zoom, scroll, prices and background   |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(id==CHARTEVENT_CHART_CHANGE)
      RefreshView();
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//|                                     FivePointRetestIndicator.mq5 |
//|                                                     Bruno Myrrha |
//+------------------------------------------------------------------+
//| Purpose:      Finds a five point structure on the closed bars:   |
//|               a first swing range, a push through its edge that  |
//|               sets a new extreme twice, a return into the range  |
//|               (point 4) and a second touch at the same price     |
//|               (point 5). Each structure is drawn as a path with  |
//|               numbered points and a forward plan from the bar    |
//|               that confirmed it: the retest band between points  |
//|               4 and 5, the target at point 3 and a fail level    |
//|               past the band. The plan ends when price reaches    |
//|               the target or closes past the fail level, and a    |
//|               panel keeps the hit rate of every finished plan on |
//|               the chart. A newer structure that shares bars and  |
//|               prices with an older one replaces it.              |
//| Failure mode: The structure is known only when its last swing is |
//|               confirmed, a few bars after the price that formed  |
//|               it. A bar that reaches the target and closes past  |
//|               the fail level counts as failed.                   |
//| Dependencies: none (chart objects only)                          |
//| Part of:      FivePointRetestIndicator                           |
//+------------------------------------------------------------------+

#property copyright "Bruno Nunes Myrrha Ribeiro"
#property link      "https://www.mql5.com/en/users/bruno_myrrha"
#property version   "1.05"
#property description "Five point retest structures with a forward plan: retest band, target"
#property description "at point 3 and a fail level. Each plan ends at the target or at the"
#property description "first close past the fail level, a panel keeps the hit rate, and a"
#property description "newer structure on the same bars and prices replaces the older one."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//+------------------------------------------------------------------+
//| Point 5 rule                                                     |
//+------------------------------------------------------------------+
enum FifthRule
  {
   FIFTH_OFF=0,                     // off: the structure ends at point 4
   FIFTH_RANGE=1,                   // inside the first swing range
   FIFTH_EQUAL=2                    // equal to point 4 within the tolerance
  };

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Structure"
input int       InpSwing    = 5;            // bars that confirm a swing
input int       InpInner    = 2;            // bars that confirm an inner swing
input bool      InpDeep     = false;        // point 4 must pass point 2
input FifthRule InpFifth    = FIFTH_EQUAL;  // point 5 rule
input double    InpEqualAtr = 0.5;          // equal tolerance, x ATR(200)
input group "Look"
input bool      InpPlan     = true;         // band, target and fail level
input bool      InpPanel    = true;         // hit rate panel
input color     InpBullColor= C'25,110,200';// bullish structures
input color     InpBearColor= C'205,115,20';// bearish structures

//+------------------------------------------------------------------+
//| Engine constants                                                 |
//+------------------------------------------------------------------+
#define MAX_SWINGS   8              // swings kept for the search
#define MAX_INNER    50             // largest inner swing list
#define ATR_BARS     200            // average true range length
#define KIND_LOW     0              // swing low
#define KIND_HIGH    1              // swing high
#define SEQ_POINTS   7              // first range, points 1 to 5
#define TRACK_SWING  0              // tracker of the swings
#define TRACK_INNER  1              // tracker of the inner swings

//+------------------------------------------------------------------+
//| Settings the engine runs with                                    |
//+------------------------------------------------------------------+
struct StructureRules
  {
   int               swing;         // bars that confirm a swing
   int               inner;         // bars that confirm an inner swing
   bool              deep;          // point 4 must pass point 2
   int               fifth;         // FifthRule value
   double            equalAtr;      // equal tolerance in ATRs
  };

//+------------------------------------------------------------------+
//| One confirmed swing                                              |
//+------------------------------------------------------------------+
struct Pivot
  {
   int               bar;           // bar index of the extreme
   double            price;         // price of the extreme
   int               kind;          // KIND_HIGH or KIND_LOW
  };

//+------------------------------------------------------------------+
//| One structure: first range (0, 1) and points 1 to 5 (2 to 6)     |
//+------------------------------------------------------------------+
struct Structure
  {
   bool              bull;          // first point above the second
   int               found;         // bar that confirmed it
   int               count;         // 6 without point 5, 7 with it
   int               bar[SEQ_POINTS];    // bar index of each point
   double            price[SEQ_POINTS];  // price of each point
   double            tolerance;     // equal tolerance on that bar, -1 if unknown
  };

//+------------------------------------------------------------------+
//| Swing trackers, swing lists and structures, one closed bar at a  |
//| time                                                             |
//+------------------------------------------------------------------+
class CStructureEngine
  {
public:
   StructureRules    rules;                       // settings
   int               bars;                        // bars applied so far
   int               dir[2];                      // leg direction, 1 up, 0 down
   double            legHigh[2];                  // highest high of the leg
   double            legLow[2];                   // lowest low of the leg
   int               legBar[2];                   // bar of the leg extreme
   Pivot             swings[MAX_SWINGS];          // swings, oldest first
   int               swingCount;                  // swings held
   Pivot             inner[MAX_INNER];            // inner swings, oldest first
   int               innerCount;                  // inner swings held
   int               rangeCount;                  // true ranges received
   double            rangeSum;                    // sum of the first ranges
   double            atr;                         // average true range
   double            prevClose;                   // close of the previous bar
   Structure         found[];                     // structures, oldest first
   int               foundCount;                  // structures held

   void              Reset(const StructureRules &r);
   void              CopyFrom(const CStructureEngine &other);
   void              Step(const int i,const double &high[],const double &low[],
                          const double &close[]);
   bool              AtrReady(void) const;
   double            Tolerance(void) const;

private:
   int               Track(const int length,const int i,const double &high[],
                           const double &low[],const int previous) const;
   void              Push(Pivot &list[],int &count,const int cap,const Pivot &p);
   bool              Inside(const Pivot &p,const Pivot &top,const Pivot &bottom) const;
   bool              Equal(const Pivot &p,const Pivot &ref,const double tol) const;
   int               FindFifth(const Pivot &p4,const Pivot &top,const Pivot &bottom,
                               const double tol) const;
   void              SearchInner(const int i);
   void              SearchSwing(const int i);
   void              Add(const int i,const Pivot &pts[],const int count,const double tol);
  };

//+------------------------------------------------------------------+
//| Clears the state for a new series                                |
//+------------------------------------------------------------------+
void CStructureEngine::Reset(const StructureRules &r)
  {
   rules=r;
   bars=0;
   swingCount=0;
   innerCount=0;
   rangeCount=0;
   rangeSum=0.0;
   atr=0.0;
   prevClose=0.0;
   foundCount=0;
   ArrayResize(found,0,64);
   for(int t=0; t<2; t++)
     {
      dir[t]=0;
      legHigh[t]=0.0;
      legLow[t]=0.0;
      legBar[t]=0;
     }
  }

//+------------------------------------------------------------------+
//| Copies every field of another engine                             |
//+------------------------------------------------------------------+
void CStructureEngine::CopyFrom(const CStructureEngine &other)
  {
   rules=other.rules;
   bars=other.bars;
   swingCount=other.swingCount;
   innerCount=other.innerCount;
   rangeCount=other.rangeCount;
   rangeSum=other.rangeSum;
   atr=other.atr;
   prevClose=other.prevClose;
   for(int t=0; t<2; t++)
     {
      dir[t]=other.dir[t];
      legHigh[t]=other.legHigh[t];
      legLow[t]=other.legLow[t];
      legBar[t]=other.legBar[t];
     }
   for(int k=0; k<MAX_SWINGS; k++)
      swings[k]=other.swings[k];
   for(int k=0; k<MAX_INNER; k++)
      inner[k]=other.inner[k];
   foundCount=other.foundCount;
   ArrayResize(found,foundCount,64);
   for(int k=0; k<foundCount; k++)
      found[k]=other.found[k];
  }

//+------------------------------------------------------------------+
//| Leg direction after bar i: up when the bar holds the highest     |
//| high of the last length bars, down when it holds the lowest low, |
//| unchanged otherwise or before length bars exist                  |
//+------------------------------------------------------------------+
int CStructureEngine::Track(const int length,const int i,const double &high[],
                            const double &low[],const int previous) const
  {
   if(i<length-1)
      return(previous);
   double top=high[i],bottom=low[i];
   for(int b=i-length+1; b<i; b++)
     {
      top=MathMax(top,high[b]);
      bottom=MathMin(bottom,low[b]);
     }
   if(high[i]==top)
      return(1);
   if(low[i]==bottom)
      return(0);
   return(previous);
  }

//+------------------------------------------------------------------+
//| Appends a swing, dropping the oldest when the list is full       |
//+------------------------------------------------------------------+
void CStructureEngine::Push(Pivot &list[],int &count,const int cap,const Pivot &p)
  {
   if(count>=cap)
     {
      for(int k=1; k<count; k++)
         list[k-1]=list[k];
      count--;
     }
   list[count]=p;
   count++;
  }

//+------------------------------------------------------------------+
//| True when a swing price lies between two others, ends included   |
//+------------------------------------------------------------------+
bool CStructureEngine::Inside(const Pivot &p,const Pivot &top,const Pivot &bottom) const
  {
   return(p.price<=top.price && p.price>=bottom.price);
  }

//+------------------------------------------------------------------+
//| True when a swing sits within tol of a reference swing; never    |
//| while the tolerance is unknown                                   |
//+------------------------------------------------------------------+
bool CStructureEngine::Equal(const Pivot &p,const Pivot &ref,const double tol) const
  {
   if(tol<0.0)
      return(false);
   return(p.price<=ref.price+tol && p.price>=ref.price-tol);
  }

//+------------------------------------------------------------------+
//| Oldest inner swing after point 4, of its kind, that passes the   |
//| point 5 rule; -1 when none                                       |
//+------------------------------------------------------------------+
int CStructureEngine::FindFifth(const Pivot &p4,const Pivot &top,const Pivot &bottom,
                                const double tol) const
  {
   for(int k=0; k<innerCount; k++)
     {
      if(inner[k].bar<=p4.bar || inner[k].kind!=p4.kind)
         continue;
      bool ok=(rules.fifth==FIFTH_EQUAL) ? Equal(inner[k],p4,tol) :
              Inside(inner[k],top,bottom);
      if(ok)
         return(k);
     }
   return(-1);
  }

//+------------------------------------------------------------------+
//| Stores a structure unless its first point is not newer than the  |
//| first point of the last structure                                |
//+------------------------------------------------------------------+
void CStructureEngine::Add(const int i,const Pivot &pts[],const int count,const double tol)
  {
   if(foundCount>0 && found[foundCount-1].bar[0]>=pts[0].bar)
      return;
   Structure s;
   s.bull=(pts[0].price>pts[1].price);
   s.found=i;
   s.count=count;
   s.tolerance=tol;
   for(int k=0; k<SEQ_POINTS; k++)
     {
      s.bar[k]=(k<count) ? pts[k].bar : 0;
      s.price[k]=(k<count) ? pts[k].price : 0.0;
     }
   ArrayResize(found,foundCount+1,64);
   found[foundCount]=s;
   foundCount++;
  }

//+------------------------------------------------------------------+
//| Search run on a new inner swing: the last six swings form the    |
//| range and points 1 to 4, point 5 comes from the inner swings     |
//+------------------------------------------------------------------+
void CStructureEngine::SearchInner(const int i)
  {
   int c=swingCount;
   if(c<6)
      return;
   Pivot a=swings[c-6],b=swings[c-5],p1=swings[c-4];
   Pivot p2=swings[c-3],p3=swings[c-2],p4=swings[c-1];
   double tol=Tolerance();
   int top5=-1,bottom5=-1;
   if(rules.fifth!=FIFTH_OFF)
     {
      top5=FindFifth(p4,b,a,tol);
      bottom5=FindFifth(p4,a,b,tol);
     }
   bool bear=(p1.kind==KIND_LOW && Inside(p1,a,p3) && Inside(p2,b,a) &&
              (rules.deep ? Inside(p4,b,p2) : Inside(p4,b,a)) &&
              (rules.fifth==FIFTH_OFF || top5>=0));
   bool bull=(p1.kind==KIND_HIGH && Inside(p1,p3,a) && Inside(p2,a,b) &&
              (rules.deep ? Inside(p4,p2,b) : Inside(p4,a,b)) &&
              (rules.fifth==FIFTH_OFF || bottom5>=0));
   if(!bull && !bear)
      return;
   Pivot pts[SEQ_POINTS];
   pts[0]=a;
   pts[1]=b;
   pts[2]=p1;
   pts[3]=p2;
   pts[4]=p3;
   pts[5]=p4;
   int count=6;
   if(rules.fifth!=FIFTH_OFF)
     {
      pts[6]=inner[bull ? bottom5 : top5];
      count=7;
     }
   Add(i,pts,count,tol);
  }

//+------------------------------------------------------------------+
//| Search run on a new swing: the last eight swings, the newest one |
//| as point 5                                                       |
//+------------------------------------------------------------------+
void CStructureEngine::SearchSwing(const int i)
  {
   int c=swingCount;
   if(c<MAX_SWINGS)
      return;
   Pivot a=swings[c-8],b=swings[c-7],p1=swings[c-6],p2=swings[c-5];
   Pivot p3=swings[c-4],p4=swings[c-3],p5=swings[c-1];
   double tol=Tolerance();
   bool fifthBear=true,fifthBull=true;
   if(rules.fifth==FIFTH_EQUAL)
     {
      fifthBear=Equal(p5,p4,tol);
      fifthBull=fifthBear;
     }
   else
      if(rules.fifth==FIFTH_RANGE)
        {
         fifthBear=Inside(p5,b,a);
         fifthBull=Inside(p5,a,b);
        }
   bool bear=(p1.kind==KIND_LOW && Inside(p1,a,p3) && Inside(p2,b,a) &&
              (rules.deep ? Inside(p4,b,p2) : Inside(p4,b,a)) && fifthBear);
   bool bull=(p1.kind==KIND_HIGH && Inside(p1,p3,a) && Inside(p2,a,b) &&
              (rules.deep ? Inside(p4,p2,b) : Inside(p4,a,b)) && fifthBull);
   if(!bull && !bear)
      return;
   Pivot pts[SEQ_POINTS];
   pts[0]=a;
   pts[1]=b;
   pts[2]=p1;
   pts[3]=p2;
   pts[4]=p3;
   pts[5]=p4;
   int count=6;
   if(rules.fifth!=FIFTH_OFF)
     {
      pts[6]=p5;
      count=7;
     }
   Add(i,pts,count,tol);
  }

//+------------------------------------------------------------------+
//| Applies closed bar i: true range, then the inner tracker, then   |
//| the swing tracker; a leg that turns stores the extreme of the    |
//| leg that ended and runs the search                               |
//+------------------------------------------------------------------+
void CStructureEngine::Step(const int i,const double &high[],const double &low[],
                            const double &close[])
  {
   bars=i+1;
   double range=(i==0) ? high[i]-low[i] :
                MathMax(high[i],prevClose)-MathMin(low[i],prevClose);
   prevClose=close[i];
   rangeCount++;
   if(rangeCount<=ATR_BARS)
     {
      rangeSum+=range;
      if(rangeCount==ATR_BARS)
         atr=rangeSum/ATR_BARS;
     }
   else
      atr=(atr*(ATR_BARS-1)+range)/ATR_BARS;
   for(int pass=0; pass<2; pass++)
     {
      int t=(pass==0) ? TRACK_INNER : TRACK_SWING;
      int length=(t==TRACK_INNER) ? rules.inner : rules.swing;
      if(i==0)
        {
         legHigh[t]=high[0];
         legLow[t]=low[0];
         legBar[t]=0;
        }
      int was=dir[t];
      int now=Track(length,i,high,low,was);
      dir[t]=now;
      bool turn=(now!=was);
      if(turn)
        {
         Pivot p;
         p.bar=legBar[t];
         p.kind=(now==1) ? KIND_LOW : KIND_HIGH;
         p.price=(now==1) ? legLow[t] : legHigh[t];
         if(t==TRACK_INNER)
           {
            Push(inner,innerCount,rules.swing,p);
            SearchInner(i);
           }
         else
           {
            Push(swings,swingCount,MAX_SWINGS,p);
            SearchSwing(i);
           }
        }
      legHigh[t]=(turn && now==1) ? high[i] : MathMax(high[i],legHigh[t]);
      legLow[t]=(turn && now==0) ? low[i] : MathMin(low[i],legLow[t]);
      if((now==1 && legHigh[t]==high[i]) || (now==0 && legLow[t]==low[i]))
         legBar[t]=i;
     }
  }

//+------------------------------------------------------------------+
//| True once the average true range has its seed                    |
//+------------------------------------------------------------------+
bool CStructureEngine::AtrReady(void) const
  {
   return(rangeCount>=ATR_BARS);
  }

//+------------------------------------------------------------------+
//| Equal tolerance in price on the last bar, -1 before the average  |
//| true range is ready                                              |
//+------------------------------------------------------------------+
double CStructureEngine::Tolerance(void) const
  {
   return(AtrReady() ? rules.equalAtr*atr : -1.0);
  }

//+------------------------------------------------------------------+
//| Outcome constants                                                |
//+------------------------------------------------------------------+
#define PLAN_OPEN    0              // neither target nor fail level reached
#define PLAN_HIT     1              // price reached point 3 first
#define PLAN_FAILED  2              // a close went past the fail level first

//+------------------------------------------------------------------+
//| Forward plan of one structure, measured up to the last bar       |
//+------------------------------------------------------------------+
struct Plan
  {
   double            bandLow;       // lower edge of the retest band
   double            bandHigh;      // upper edge of the retest band
   double            target;        // point 3
   double            fail;          // band edge pushed out by the tolerance
   double            low;           // lowest price the structure uses
   double            high;          // highest price the structure uses
   int               state;         // PLAN_OPEN, PLAN_HIT or PLAN_FAILED
   int               endBar;        // bar that ended the plan, -1 while open
   bool              kept;          // false once a newer structure replaced it
   bool              counted;       // finished before any replacement
  };

//+------------------------------------------------------------------+
//| Band, target, fail level and outcome of one structure            |
//+------------------------------------------------------------------+
void MeasurePlan(const Structure &s,const double &high[],const double &low[],
                 const double &close[],const int last,Plan &p)
  {
   double p4=s.price[5];
   double p5=s.price[s.count-1];
   double tol=MathMax(s.tolerance,0.0);
   p.bandLow=MathMin(p4,p5);
   p.bandHigh=MathMax(p4,p5);
   p.target=s.price[4];
   p.fail=s.bull ? p.bandLow-tol : p.bandHigh+tol;
   p.low=MathMin(p.target,p.fail);
   p.high=MathMax(p.target,p.fail);
   for(int k=0; k<s.count; k++)
     {
      p.low=MathMin(p.low,s.price[k]);
      p.high=MathMax(p.high,s.price[k]);
     }
   p.state=PLAN_OPEN;
   p.endBar=-1;
   p.kept=true;
   p.counted=false;
   for(int b=s.found+1; b<=last; b++)
     {
      bool failed=s.bull ? close[b]<p.fail : close[b]>p.fail;
      bool hit=s.bull ? high[b]>=p.target : low[b]<=p.target;
      if(failed || hit)
        {
         p.state=failed ? PLAN_FAILED : PLAN_HIT;
         p.endBar=b;
         p.counted=true;
         break;
        }
     }
  }

//+------------------------------------------------------------------+
//| Plans of every structure, oldest first. A newer structure whose  |
//| first point comes before an older plan ends, with prices that    |
//| overlap, replaces it; a plan still open on the bar the newer one |
//| was confirmed leaves the hit rate                                |
//+------------------------------------------------------------------+
int BuildPlans(const CStructureEngine &e,const double &high[],const double &low[],
               const double &close[],const int last,Plan &out[])
  {
   int count=e.foundCount;
   ArrayResize(out,count);
   for(int j=0; j<count; j++)
     {
      MeasurePlan(e.found[j],high,low,close,last,out[j]);
      for(int k=0; k<j; k++)
        {
         if(!out[k].kept)
            continue;
         bool doneBefore=(out[k].endBar>=0 && out[k].endBar<=e.found[j].found);
         if(doneBefore && e.found[j].bar[0]>out[k].endBar)
            continue;
         if(out[j].low>out[k].high || out[k].low>out[j].high)
            continue;
         out[k].kept=false;
         if(!doneBefore)
            out[k].counted=false;
        }
     }
   return(count);
  }

//+------------------------------------------------------------------+
//| Pairs of plans that share bars and prices; zero for the kept     |
//| plans means nothing is stacked                                   |
//+------------------------------------------------------------------+
int StackedPlans(const CStructureEngine &e,const Plan &p[],const int count,
                 const bool keptOnly)
  {
   int pairs=0;
   for(int i=0; i<count; i++)
     {
      if(keptOnly && !p[i].kept)
         continue;
      for(int j=i+1; j<count; j++)
        {
         if(keptOnly && !p[j].kept)
            continue;
         bool timeI=(p[i].endBar<0 || e.found[j].bar[0]<=p[i].endBar);
         bool timeJ=(p[j].endBar<0 || e.found[i].bar[0]<=p[j].endBar);
         if(!timeI || !timeJ)
            continue;
         if(p[i].low>p[j].high || p[j].low>p[i].high)
            continue;
         pairs++;
        }
     }
   return(pairs);
  }

//+------------------------------------------------------------------+
//| Drawing constants                                                |
//+------------------------------------------------------------------+
#define TEXT_FONT    "Arial"        // label font
#define NUMBER_FONT  "Arial Black"  // point number font
#define NUMBER_SIZE  14             // point number size
#define MARK_SIZE    5              // outcome mark size
#define TEXT_SIZE    11             // label size
#define PANEL_SIZE   11             // panel size
#define REACH_BARS   10             // bars an open plan runs past the last bar
#define SHADE_BAND   0.40           // tint of the retest band
#define SHADE_OLD    0.85           // tint of a finished path and its plan
#define NUMBER_LIFT  0.2            // point numbers sit this many ATR beyond the point
#define MARK_LIFT    0.35           // outcome marks sit this many ATR beyond the bar
#define MARK_HIT     252            // Wingdings check mark
#define MARK_FAIL    251            // Wingdings cross
#define LOGO_ROOM    52             // pixels kept free above the terminal logo
#define CARD_PAD     8              // inner margin of the panel card
#define CARD_GAP     10             // distance of the card from the chart edge
#define CARD_LINES   2              // card lines: the two hit rates
#define LEGEND_LINES 3              // legend lines in the upper left corner
#define SWEEP_BUCKETS 4096          // buckets of the sweep table
#define REDRAW_MS    1000           // fastest redraw inside the same closed bar
#define DRAW_BARS    3000           // structures drawn when they end within these last bars
#define FAIL_COLOR   C'128,128,128' // fail level and failed marks

//+------------------------------------------------------------------+
//| Globals: engine copies and drawing state                         |
//+------------------------------------------------------------------+
CStructureEngine g_base;            // state confirmed up to the last closed bar
CStructureEngine g_view;            // copy used for drawing
int              g_closed=0;        // closed bars already applied to g_base
uint             g_drawnAt=0;       // tick count of the last drawing
int              g_shownBar=-1;     // last bar index of the last drawing
string           g_tag="";          // prefix of every chart object
string           g_drawn[];         // object names of the last pass
string           g_now[];           // object names of the current pass
string           g_rate[2];         // panel lines, bullish then bearish

//+------------------------------------------------------------------+
//| Mixes a color into the background                                |
//+------------------------------------------------------------------+
color Tint(const color ink,const color back,const double share)
  {
   int out[3];
   for(int c=0; c<3; c++)
     {
      int b=(int)((back>>(8*c))&0xFF);
      int f=(int)((ink>>(8*c))&0xFF);
      out[c]=MathMax(0,MathMin(255,(int)MathRound(b+(f-b)*share)));
     }
   return((color)(out[0]|(out[1]<<8)|(out[2]<<16)));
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
//| Creates a hidden, unselectable object when it is missing and     |
//| records the name as drawn in this pass                           |
//+------------------------------------------------------------------+
void Claim(const string name,const ENUM_OBJECT kind,const bool behind)
  {
   int n=ArraySize(g_now);
   ArrayResize(g_now,n+1,64);
   g_now[n]=name;
   if(ObjectFind(0,name)<0)
     {
      ObjectCreate(0,name,kind,0,0,0);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
     }
   ObjectSetInteger(0,name,OBJPROP_BACK,behind);
  }

//+------------------------------------------------------------------+
//| Places a straight segment between two chart points               |
//+------------------------------------------------------------------+
void PutSegment(const string name,const datetime t1,const double p1,const datetime t2,
                const double p2,const color ink,const int width,
                const ENUM_LINE_STYLE style,const string tip)
  {
   Claim(name,OBJ_TREND,false);
   ObjectSetInteger(0,name,OBJPROP_TIME,0,t1);
   ObjectSetDouble(0,name,OBJPROP_PRICE,0,p1);
   ObjectSetInteger(0,name,OBJPROP_TIME,1,t2);
   ObjectSetDouble(0,name,OBJPROP_PRICE,1,p2);
   ObjectSetInteger(0,name,OBJPROP_RAY_RIGHT,false);
   ObjectSetInteger(0,name,OBJPROP_RAY_LEFT,false);
   ObjectSetInteger(0,name,OBJPROP_COLOR,ink);
   ObjectSetInteger(0,name,OBJPROP_WIDTH,width);
   ObjectSetInteger(0,name,OBJPROP_STYLE,style);
   ObjectSetString(0,name,OBJPROP_TOOLTIP,tip);
  }

//+------------------------------------------------------------------+
//| Places a filled rectangle behind the candles                     |
//+------------------------------------------------------------------+
void PutBox(const string name,const datetime t1,const double p1,const datetime t2,
            const double p2,const color ink,const string tip)
  {
   Claim(name,OBJ_RECTANGLE,true);
   ObjectSetInteger(0,name,OBJPROP_TIME,0,t1);
   ObjectSetDouble(0,name,OBJPROP_PRICE,0,p1);
   ObjectSetInteger(0,name,OBJPROP_TIME,1,t2);
   ObjectSetDouble(0,name,OBJPROP_PRICE,1,p2);
   ObjectSetInteger(0,name,OBJPROP_FILL,true);
   ObjectSetInteger(0,name,OBJPROP_COLOR,ink);
   ObjectSetString(0,name,OBJPROP_TOOLTIP,tip);
  }

//+------------------------------------------------------------------+
//| Places a text at a chart point                                   |
//+------------------------------------------------------------------+
void PutText(const string name,const datetime t,const double price,const string text,
             const color ink,const ENUM_ANCHOR_POINT anchor,const string font=TEXT_FONT,
             const int size=TEXT_SIZE)
  {
   Claim(name,OBJ_TEXT,false);
   ObjectSetInteger(0,name,OBJPROP_TIME,0,t);
   ObjectSetDouble(0,name,OBJPROP_PRICE,0,price);
   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetString(0,name,OBJPROP_FONT,font);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,size);
   ObjectSetInteger(0,name,OBJPROP_COLOR,ink);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,anchor);
  }

//+------------------------------------------------------------------+
//| Places a Wingdings mark at a chart point                         |
//+------------------------------------------------------------------+
void PutMark(const string name,const datetime t,const double price,const int code,
             const color ink,const ENUM_ARROW_ANCHOR anchor,const string tip)
  {
   Claim(name,OBJ_ARROW,false);
   ObjectSetInteger(0,name,OBJPROP_TIME,0,t);
   ObjectSetDouble(0,name,OBJPROP_PRICE,0,price);
   ObjectSetInteger(0,name,OBJPROP_ARROWCODE,code);
   ObjectSetInteger(0,name,OBJPROP_COLOR,ink);
   ObjectSetInteger(0,name,OBJPROP_WIDTH,MARK_SIZE);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,anchor);
   ObjectSetString(0,name,OBJPROP_TOOLTIP,tip);
  }

//+------------------------------------------------------------------+
//| Path through the points with the numbers 1 to 5 outside the      |
//| candles                                                          |
//+------------------------------------------------------------------+
void DrawPath(const Structure &s,const Plan &p,const string base,const datetime &time[],
              const double atr,const color ink,const color back)
  {
   bool   open=(p.state==PLAN_OPEN);
   double lift=(atr>0.0) ? NUMBER_LIFT*atr : 0.0;
   color  line=open ? ink : Tint(ink,back,SHADE_OLD);
   string tip=(s.bull ? "bullish" : "bearish")+string(" five point structure");
   for(int k=0; k<s.count-1; k++)
      PutSegment(base+"P"+IntegerToString(k),time[s.bar[k]],s.price[k],time[s.bar[k+1]],
                 s.price[k+1],line,open ? 4 : 3,STYLE_SOLID,tip);
   for(int k=2; k<s.count; k++)
     {
      //--- points 4 and 5 are the same kind of swing
      int  kind=(k==6) ? 5 : k;
      bool top=((kind%2)==0)==s.bull;
      PutText(base+"N"+IntegerToString(k),time[s.bar[k]],top ? s.price[k]+lift : s.price[k]-lift,
              IntegerToString(k-1),
              line,top ? ANCHOR_LOWER : ANCHOR_UPPER,NUMBER_FONT,NUMBER_SIZE);
     }
  }

//+------------------------------------------------------------------+
//| Retest band between points 4 and 5, target line drawn from point |
//| 3 and fail line, up to the bar that ended the plan, where a      |
//| check mark or a cross tells the outcome; an open plan runs past  |
//| the last bar with its distances. The newest plan of each side    |
//| names its lines and its outcome in words                         |
//+------------------------------------------------------------------+
void DrawPlan(const Structure &s,const Plan &p,const string base,const datetime &time[],
              const double &high[],const double &low[],const int last,const double atr,
              const color ink,const color back,const bool named)
  {
   bool     open=(p.state==PLAN_OPEN);
   int      end=open ? last+REACH_BARS : p.endBar;
   datetime t2=BarTime(time,last,end);
   color    line=open ? ink : Tint(ink,back,SHADE_OLD);
   string   side=s.bull ? "bullish" : "bearish";
   string   how=open ? "open" : (p.state==PLAN_HIT ? "target reached" : "failed");
   if(!open)
      how+=StringFormat(" after %d bars",p.endBar-s.found);
   PutBox(base+"B",time[s.bar[5]],p.bandLow,t2,p.bandHigh,
          Tint(ink,back,open ? SHADE_BAND : SHADE_BAND*0.6),
          StringFormat("%s retest band (points 4 and 5), %s",side,how));
   PutSegment(base+"G",time[s.bar[4]],p.target,t2,p.target,line,2,STYLE_SOLID,
              StringFormat("%s target at point 3, %s",side,how));
   PutSegment(base+"F",time[s.found],p.fail,t2,p.fail,FAIL_COLOR,2,STYLE_SOLID,
              StringFormat("%s fail level, %s",side,how));
//--- until the plan ends no bar reaches the target, so the target name sits on the
//--- free side of its line from point 4; the fail name sits past the fail line, away
//--- from the band, and the band name right after the bar that ended the plan
   if(named)
     {
      PutText(base+"GN",time[s.bar[5]],p.target,"target = point 3",line,
              s.bull ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER);
      PutText(base+"FN",time[s.found],p.fail,"fail level",FAIL_COLOR,
              s.bull ? ANCHOR_LEFT_UPPER : ANCHOR_LEFT_LOWER);
      PutText(base+"BN",t2,(p.bandLow+p.bandHigh)/2.0," retest band 4-5",line,ANCHOR_LEFT);
     }
   double lift=(atr>0.0) ? MARK_LIFT*atr : 0.0;
   if(p.state==PLAN_HIT)
     {
      double at=s.bull ? MathMax(high[end],p.target)+lift : MathMin(low[end],p.target)-lift;
      PutMark(base+"M",time[end],at,MARK_HIT,ink,s.bull ? ANCHOR_BOTTOM : ANCHOR_TOP,
              StringFormat("%s plan: %s",side,how));
      if(named)
         PutText(base+"MN",BarTime(time,last,end-2),at,"target reached",ink,
                 s.bull ? ANCHOR_RIGHT_LOWER : ANCHOR_RIGHT_UPPER);
     }
   if(p.state==PLAN_FAILED)
     {
      double at=s.bull ? low[end]-lift : high[end]+lift;
      PutMark(base+"M",time[end],at,MARK_FAIL,FAIL_COLOR,s.bull ? ANCHOR_TOP : ANCHOR_BOTTOM,
              StringFormat("%s plan: %s",side,how));
      if(named)
         PutText(base+"MN",BarTime(time,last,end-2),at,"failed",FAIL_COLOR,
                 s.bull ? ANCHOR_RIGHT_UPPER : ANCHOR_RIGHT_LOWER);
     }
   if(!open)
      return;
   double price=SymbolInfoDouble(_Symbol,SYMBOL_BID);
   string text="open";
   if(atr>0.0 && price>0.0)
      text=StringFormat("open: %.1f ATR to target, %.1f to fail",
                        MathAbs(p.target-price)/atr,MathAbs(price-p.fail)/atr);
   PutText(base+"T",BarTime(time,last,end+1),p.target,text,ink,ANCHOR_LEFT);
  }

//+------------------------------------------------------------------+
//| Hit rate line of one side                                        |
//+------------------------------------------------------------------+
string RateText(const string side,const int hit,const int failed)
  {
   int done=hit+failed;
   if(done==0)
      return(side+": no finished plan yet");
   return(StringFormat("%s: %d of %d reached point 3 (%.0f%%)",side,hit,done,
                       100.0*hit/done));
  }

//+------------------------------------------------------------------+
//| Visible candles that a card of w x h pixels would cover in one   |
//| corner                                                           |
//+------------------------------------------------------------------+
int CardCover(const ENUM_BASE_CORNER corner,const int w,const int h)
  {
   int width=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS);
   int height=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0);
   bool right=(corner==CORNER_RIGHT_UPPER || corner==CORNER_RIGHT_LOWER);
   bool bottom=(corner==CORNER_LEFT_LOWER || corner==CORNER_RIGHT_LOWER);
   int x0=right ? width-CARD_GAP-w : CARD_GAP;
   int y0=bottom ? height-LOGO_ROOM-h : CARD_GAP;
   int first=(int)ChartGetInteger(0,CHART_FIRST_VISIBLE_BAR);
   int bars=(int)ChartGetInteger(0,CHART_WIDTH_IN_BARS);
   int hits=0;
   for(int sh=first; sh>=0 && sh>first-bars; sh--)
     {
      datetime t=iTime(_Symbol,_Period,sh);
      int x,yh,yl;
      if(t==0 || !ChartTimePriceToXY(0,0,t,iHigh(_Symbol,_Period,sh),x,yh) ||
         !ChartTimePriceToXY(0,0,t,iLow(_Symbol,_Period,sh),x,yl))
         continue;
      if(x<x0-3 || x>x0+w+3 || yl<y0-3 || yh>y0+h+3)
         continue;
      hits++;
     }
   return(hits);
  }

//+------------------------------------------------------------------+
//| Card with the two hit rate lines, in the corner that covers the  |
//| fewest candles (upper left first when tied)                      |
//+------------------------------------------------------------------+
void PlacePanel(const bool claim)
  {
   string box=g_tag+"RB";
   if(!claim && ObjectFind(0,box)<0)
      return;
   TextSetFont(TEXT_FONT,-10*PANEL_SIZE);
   string line[CARD_LINES];
   line[0]=g_rate[0];
   line[1]=g_rate[1];
   int  w=0,h=0;
   uint tw=0,th=0;
   for(int k=0; k<CARD_LINES; k++)
     {
      TextGetSize(line[k],tw,th);
      w=MathMax(w,(int)tw);
      h=MathMax(h,(int)th);
     }
   int cw=w+2*CARD_PAD;
   int ch=CARD_LINES*(h+4)-4+2*CARD_PAD;
   ENUM_BASE_CORNER order[4]= {CORNER_LEFT_UPPER,CORNER_LEFT_LOWER,CORNER_RIGHT_UPPER,
                               CORNER_RIGHT_LOWER
                              };
   ENUM_BASE_CORNER corner=order[0];
   int best=INT_MAX;
   for(int k=0; k<4; k++)
     {
      int c=CardCover(order[k],cw,ch);
      if(c<best)
        {
         best=c;
         corner=order[k];
        }
     }
   bool right=(corner==CORNER_RIGHT_UPPER || corner==CORNER_RIGHT_LOWER);
   bool bottom=(corner==CORNER_LEFT_LOWER || corner==CORNER_RIGHT_LOWER);
   int  ybase=bottom ? LOGO_ROOM : CARD_GAP;
   color back=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
   color ink=(color)ChartGetInteger(0,CHART_COLOR_FOREGROUND);
   if(claim)
      Claim(box,OBJ_RECTANGLE_LABEL,false);
   ObjectSetInteger(0,box,OBJPROP_CORNER,corner);
   ObjectSetInteger(0,box,OBJPROP_XDISTANCE,right ? CARD_GAP+cw : CARD_GAP);
   ObjectSetInteger(0,box,OBJPROP_YDISTANCE,bottom ? ybase+ch : ybase);
   ObjectSetInteger(0,box,OBJPROP_XSIZE,cw);
   ObjectSetInteger(0,box,OBJPROP_YSIZE,ch);
   ObjectSetInteger(0,box,OBJPROP_BGCOLOR,back);
   ObjectSetInteger(0,box,OBJPROP_BORDER_TYPE,BORDER_FLAT);
   ObjectSetInteger(0,box,OBJPROP_COLOR,Tint(ink,back,0.25));
   for(int k=0; k<CARD_LINES; k++)
     {
      string name=g_tag+"R"+IntegerToString(k);
      if(claim)
         Claim(name,OBJ_LABEL,false);
      int row=bottom ? CARD_LINES-1-k : k;
      ObjectSetInteger(0,name,OBJPROP_CORNER,corner);
      ObjectSetInteger(0,name,OBJPROP_ANCHOR,right ? (bottom ? ANCHOR_RIGHT_LOWER : ANCHOR_RIGHT_UPPER) :
                       (bottom ? ANCHOR_LEFT_LOWER : ANCHOR_LEFT_UPPER));
      ObjectSetInteger(0,name,OBJPROP_XDISTANCE,CARD_GAP+CARD_PAD);
      ObjectSetInteger(0,name,OBJPROP_YDISTANCE,ybase+CARD_PAD+row*(h+4));
      ObjectSetString(0,name,OBJPROP_TEXT,line[k]);
      ObjectSetString(0,name,OBJPROP_FONT,TEXT_FONT);
      ObjectSetInteger(0,name,OBJPROP_FONTSIZE,PANEL_SIZE);
      ObjectSetInteger(0,name,OBJPROP_COLOR,k==0 ? InpBullColor : InpBearColor);
     }
//--- legend in the upper left corner, below the card when the card is there
   string legend[LEGEND_LINES];
   legend[0]="1 to 5: swings of the pattern, 5 is the retest";
   legend[1]="fail level: a close past it cancels the plan";
   legend[2]="check: target reached; cross: failed";
   int ytop=(corner==CORNER_LEFT_UPPER) ? CARD_GAP+ch+CARD_GAP : CARD_GAP;
   for(int k=0; k<LEGEND_LINES; k++)
     {
      string name=g_tag+"G"+IntegerToString(k);
      if(claim)
         Claim(name,OBJ_LABEL,false);
      ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,name,OBJPROP_ANCHOR,ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0,name,OBJPROP_XDISTANCE,CARD_GAP);
      ObjectSetInteger(0,name,OBJPROP_YDISTANCE,ytop+k*(h+4));
      ObjectSetString(0,name,OBJPROP_TEXT,legend[k]);
      ObjectSetString(0,name,OBJPROP_FONT,TEXT_FONT);
      ObjectSetInteger(0,name,OBJPROP_FONTSIZE,PANEL_SIZE);
      ObjectSetInteger(0,name,OBJPROP_COLOR,ink);
     }
  }

//+------------------------------------------------------------------+
//| Bucket of an object name in the sweep table                      |
//+------------------------------------------------------------------+
int NameBucket(const string name)
  {
   uint h=2166136261;
   int  len=StringLen(name);
   for(int k=0; k<len; k++)
      h=(h^(uint)StringGetCharacter(name,k))*16777619;
   return((int)(h%SWEEP_BUCKETS));
  }

//+------------------------------------------------------------------+
//| Deletes the objects of the last pass that this pass did not draw |
//+------------------------------------------------------------------+
void Sweep(void)
  {
   int n=ArraySize(g_now);
   int head[],link[];
   ArrayResize(head,SWEEP_BUCKETS);
   ArrayInitialize(head,-1);
   ArrayResize(link,MathMax(n,1));
   for(int j=0; j<n; j++)
     {
      int b=NameBucket(g_now[j]);
      link[j]=head[b];
      head[b]=j;
     }
   for(int i=0; i<ArraySize(g_drawn); i++)
     {
      bool still=false;
      for(int j=head[NameBucket(g_drawn[i])]; j>=0 && !still; j=link[j])
         still=(g_now[j]==g_drawn[i]);
      if(!still)
         ObjectDelete(0,g_drawn[i]);
     }
   ArrayResize(g_drawn,ArraySize(g_now));
   for(int i=0; i<ArraySize(g_now); i++)
      g_drawn[i]=g_now[i];
  }

//+------------------------------------------------------------------+
//| Draws the kept structures, their plans and the panel             |
//+------------------------------------------------------------------+
void Render(const CStructureEngine &e,const datetime &time[],const double &high[],
            const double &low[],const double &close[],const int last)
  {
   ArrayResize(g_now,0,64);
   color back=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
   double atr=e.AtrReady() ? e.atr : 0.0;
   Plan  plans[];
   int   count=BuildPlans(e,high,low,close,last,plans);
   int   hit[2]= {0,0},failed[2]= {0,0};
   int   newest[2]= {-1,-1};
   for(int j=0; j<count; j++)
      if(plans[j].kept && (plans[j].endBar<0 || plans[j].endBar>=last-DRAW_BARS))
         newest[e.found[j].bull ? 0 : 1]=j;
   for(int j=0; j<count; j++)
     {
      int s=e.found[j].bull ? 0 : 1;
      if(plans[j].counted && plans[j].state==PLAN_HIT)
         hit[s]++;
      if(plans[j].counted && plans[j].state==PLAN_FAILED)
         failed[s]++;
      if(!plans[j].kept)
         continue;
      if(plans[j].endBar>=0 && plans[j].endBar<last-DRAW_BARS)
         continue;
      color  ink=e.found[j].bull ? InpBullColor : InpBearColor;
      string base=StringFormat("%s%d_",g_tag,e.found[j].bar[0]);
      DrawPath(e.found[j],plans[j],base,time,atr,ink,back);
      if(InpPlan)
         DrawPlan(e.found[j],plans[j],base,time,high,low,last,atr,ink,back,j==newest[s]);
     }
   if(InpPanel)
     {
      g_rate[0]=RateText("Bullish",hit[0],failed[0]);
      g_rate[1]=RateText("Bearish",hit[1],failed[1]);
      PlacePanel(true);
     }
   Sweep();
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Checks the inputs and builds the object prefix                   |
//+------------------------------------------------------------------+
int OnInit(void)
  {
   if(InpSwing<2 || InpSwing>MAX_INNER || InpInner<2 || InpInner>MAX_INNER ||
      InpEqualAtr<0.0)
     {
      PrintFormat("inputs out of range: swing and inner bars 2 to %d, tolerance >= 0",
                  MAX_INNER);
      return(INIT_PARAMETERS_INCORRECT);
     }
   g_tag=StringFormat("FPR%d_%d_%d_",InpSwing,InpInner,(int)InpFifth);
   IndicatorSetString(INDICATOR_SHORTNAME,"Five Point Retest");
   EventSetMillisecondTimer(500);
   g_closed=0;
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Removes the objects                                              |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0,g_tag);
   ArrayResize(g_drawn,0);
  }

//+------------------------------------------------------------------+
//| Applies the newly closed bars to the confirmed state; the copy   |
//| is drawn with the bar in progress, which can end a plan but      |
//| never forms a swing                                              |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
                const double &open[],const double &high[],const double &low[],
                const double &close[],const long &tick_volume[],const long &volume[],
                const int &spread[])
  {
   if(rates_total<2)
      return(0);
   ArraySetAsSeries(time,false);
   ArraySetAsSeries(high,false);
   ArraySetAsSeries(low,false);
   ArraySetAsSeries(close,false);
   int last=rates_total-1;
   if(prev_calculated==0 || g_closed>last)
     {
      StructureRules r;
      r.swing=InpSwing;
      r.inner=InpInner;
      r.deep=InpDeep;
      r.fifth=(int)InpFifth;
      r.equalAtr=InpEqualAtr;
      g_base.Reset(r);
      g_closed=0;
     }
   for(int i=g_closed; i<last; i++)
      g_base.Step(i,high,low,close);
   g_closed=last;
   g_view.CopyFrom(g_base);
   bool same=(prev_calculated>0 && g_drawnAt>0 && last==g_shownBar);
   if(same && GetTickCount()-g_drawnAt<REDRAW_MS)
      return(rates_total);
   g_shownBar=last;
   g_drawnAt=GetTickCount();
   Render(g_view,time,high,low,close,last);
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Moves the panel card when the chart scrolls or zooms             |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(id!=CHARTEVENT_CHART_CHANGE || !InpPanel)
      return;
   PlacePanel(false);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Timer: a scroll made by a program may send no chart event, so    |
//| the card is also placed again when the view changed              |
//+------------------------------------------------------------------+
void OnTimer(void)
  {
   static string seen="";
   string view=StringFormat("%d|%d|%d|%.8f|%.8f",ChartGetInteger(0,CHART_FIRST_VISIBLE_BAR),
                            ChartGetInteger(0,CHART_WIDTH_IN_BARS),ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS),
                            ChartGetDouble(0,CHART_PRICE_MAX),ChartGetDouble(0,CHART_PRICE_MIN));
   if(view==seen || !InpPanel)
      return;
   seen=view;
   PlacePanel(false);
   ChartRedraw();
  }
//+------------------------------------------------------------------+

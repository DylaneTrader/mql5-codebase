//+------------------------------------------------------------------+
//|                                             SwingLevelBreaks.mq5 |
//|                                                     Bruno Myrrha |
//+------------------------------------------------------------------+
//| Purpose:      Turns every confirmed swing high and swing low     |
//|               into a resistance or a support level that stays    |
//|               on the chart until a close goes through it. Each   |
//|               level ends on the bar that broke it, and that bar  |
//|               is graded: a break on surging volume, a rejection  |
//|               wick, or a weak break on quiet volume.             |
//| Failure mode: A swing is known only after its right-side bars    |
//|               close, so a level appears that many bars after its |
//|               swing point. Only the newest levels of each side   |
//|               stay live; an older one is retired unbroken. The   |
//|               bar in progress is recalculated on every tick from |
//|               the confirmed state.                               |
//| Dependencies: none (chart objects and indicator buffers)         |
//| Part of:      SwingLevelBreaks indicator                         |
//+------------------------------------------------------------------+

#property copyright "Bruno Nunes Myrrha Ribeiro"
#property link      "https://www.mql5.com/en/users/bruno_myrrha"
#property version   "1.05"
#property description "Support and resistance levels from confirmed swing points, kept live until a"
#property description "close breaks them; each break is graded by volume surge and candle wick."
#property indicator_chart_window
#property indicator_buffers 9
#property indicator_plots   9
#property indicator_type1   DRAW_ARROW
#property indicator_label1  "Break up on volume"
#property indicator_type2   DRAW_ARROW
#property indicator_label2  "Break down on volume"
#property indicator_type3   DRAW_ARROW
#property indicator_label3  "Bullish wick"
#property indicator_type4   DRAW_ARROW
#property indicator_label4  "Bearish wick"
#property indicator_type5   DRAW_ARROW
#property indicator_label5  "Weak break up"
#property indicator_type6   DRAW_ARROW
#property indicator_label6  "Weak break down"
#property indicator_type7   DRAW_NONE
#property indicator_label7  "Nearest resistance"
#property indicator_type8   DRAW_NONE
#property indicator_label8  "Nearest support"
#property indicator_type9   DRAW_NONE
#property indicator_label9  "Volume surge, %"

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Swings"
input int   InpLeft      = 15;             // bars left of a swing point
input int   InpRight     = 15;             // bars right of a swing point
input group "Breaks"
input bool  InpMarks     = true;           // mark breaks and wicks
input int   InpSurge     = 20;             // volume surge for a break, %
input int   InpKeep      = 3;              // live levels on each side, 1 to 10
input group "Look"
input color InpBullColor = C'0,150,136';   // support and bullish marks
input color InpBearColor = C'214,51,108';  // resistance and bearish marks
input group "Alerts"
input bool  InpAlert     = false;          // alert on volume breaks

//+------------------------------------------------------------------+
//| Engine constants                                                 |
//+------------------------------------------------------------------+
#define FAST_SPAN    5              // bars of the fast volume average
#define SLOW_SPAN    10             // bars of the slow volume average
#define NO_PRICE     EMPTY_VALUE    // no level
#define MAX_LIVE     10             // most live levels on one side
#define PAST_KEPT    30             // ended levels kept for drawing, per side
#define VOLUME_SCAN  100            // last bars scanned for real volume
#define SIDE_TOP     0              // resistance side
#define SIDE_BOTTOM  1              // support side
#define FATE_LIVE    0              // level still in force
#define FATE_BROKEN  1              // a close went through the level
#define FATE_RETIRED 2              // dropped unbroken for a newer level
#define MARK_NONE    0              // nothing on this side of the bar
#define MARK_BREAK   1              // close through a level on a volume surge
#define MARK_WICK    2              // close through a level with a rejecting wick
#define MARK_WEAK    3              // close through a level on quiet volume

//+------------------------------------------------------------------+
//| Settings the engine runs with                                    |
//+------------------------------------------------------------------+
struct SwingRules
  {
   int               left;          // bars left of a swing point
   int               right;         // bars right of a swing point
   double            surge;         // volume oscillator floor, percent
   bool              marks;         // grade the breaks
   int               keep;          // live levels on each side
  };

//+------------------------------------------------------------------+
//| One level from a swing point                                     |
//+------------------------------------------------------------------+
struct SwingLevel
  {
   double            price;         // level price
   int               pivot;         // bar of the swing point
   int               born;          // first bar the level is in force
   int               ended;         // bar it was broken or retired, -1 live
   int               fate;          // FATE_LIVE, FATE_BROKEN or FATE_RETIRED
  };

//+------------------------------------------------------------------+
//| What one bar produced                                            |
//+------------------------------------------------------------------+
struct SwingReport
  {
   double            surge;         // volume oscillator, NO_PRICE if not ready
   int               brokeUp;       // resistance levels broken on the bar
   int               brokeDown;     // support levels broken on the bar
   int               upMark;        // grade of the upside break
   int               downMark;      // grade of the downside break
   double            nearTop;       // lowest live resistance after the bar
   double            nearBottom;    // highest live support after the bar
   int               retired;       // levels retired unbroken on the bar
  };

//+------------------------------------------------------------------+
//| Exponential average seeded with a simple average                 |
//+------------------------------------------------------------------+
struct VolumeAverage
  {
   int               span;          // bars of the average
   int               fed;           // values received
   double            sum;           // running sum before the seed
   double            value;         // current average, NO_PRICE if not ready
  };

//+------------------------------------------------------------------+
//| Resets an average to a span                                      |
//+------------------------------------------------------------------+
void AverageReset(VolumeAverage &avg,const int span)
  {
   avg.span=span;
   avg.fed=0;
   avg.sum=0.0;
   avg.value=NO_PRICE;
  }

//+------------------------------------------------------------------+
//| Feeds one value to an average                                    |
//+------------------------------------------------------------------+
void AverageFeed(VolumeAverage &avg,const double v)
  {
   avg.fed++;
   if(avg.fed<avg.span)
     {
      avg.sum+=v;
      return;
     }
   if(avg.fed==avg.span)
     {
      avg.value=(avg.sum+v)/avg.span;
      return;
     }
   double k=2.0/(avg.span+1);
   avg.value=k*v+(1.0-k)*avg.value;
  }

//+------------------------------------------------------------------+
//| True when the symbol reports real volume on recent bars          |
//+------------------------------------------------------------------+
bool HasRealVolume(const long &real[],const int bars)
  {
   for(int i=MathMax(0,bars-VOLUME_SCAN); i<bars; i++)
      if(real[i]>0)
         return(true);
   return(false);
  }

//+------------------------------------------------------------------+
//| True when bar c is a swing high: above every bar on the left,    |
//| not below any bar on the right                                   |
//+------------------------------------------------------------------+
bool IsSwingHigh(const double &high[],const int c,const int left,const int right)
  {
   for(int j=c-left; j<c; j++)
      if(high[j]>=high[c])
         return(false);
   for(int j=c+1; j<=c+right; j++)
      if(high[j]>high[c])
         return(false);
   return(true);
  }

//+------------------------------------------------------------------+
//| True when bar c is a swing low: below every bar on the left,     |
//| not above any bar on the right                                   |
//+------------------------------------------------------------------+
bool IsSwingLow(const double &low[],const int c,const int left,const int right)
  {
   for(int j=c-left; j<c; j++)
      if(low[j]<=low[c])
         return(false);
   for(int j=c+1; j<=c+right; j++)
      if(low[j]<low[c])
         return(false);
   return(true);
  }

//+------------------------------------------------------------------+
//| Running state: volume averages, live levels and ended levels     |
//+------------------------------------------------------------------+
class CLevelBook
  {
public:
   VolumeAverage     fast;          // fast volume average
   VolumeAverage     slow;          // slow volume average
   SwingLevel        live[2][MAX_LIVE];  // live levels per side, oldest first
   int               liveCount[2];  // live levels per side
   SwingLevel        past[2][PAST_KEPT]; // ended levels per side, ring
   int               pastCount[2];  // ended levels stored per side
   int               pastNext[2];   // next ring slot per side
   //--- empties the book
   void              Clear(void);
   //--- takes a full copy of another book
   void              CopyFrom(const CLevelBook &src);
   //--- applies bar i (bars must come in order from 0)
   void              Step(const SwingRules &r,const double &open[],const double &high[],
                          const double &low[],const double &close[],const long &vol[],
                          const int i,SwingReport &out);
   //--- ended level n of a side, 0 = the most recent
   bool              Past(const int side,const int n,SwingLevel &lvl) const;
private:
   //--- moves live level k of a side to the ended ring
   void              Close(const int side,const int k,const int bar,const int fate);
   //--- adds a level, retiring the oldest when the side is full
   int               Adopt(const int side,const double price,const int pivot,const int bar,
                           const int keep);
   //--- ends the levels of a side the close went through
   int               Breaks(const int side,const double close,const int bar);
   //--- nearest live level of a side, NO_PRICE if none
   double            Nearest(const int side) const;
  };

//+------------------------------------------------------------------+
//| Resets the averages and forgets every level                      |
//+------------------------------------------------------------------+
void CLevelBook::Clear(void)
  {
   AverageReset(fast,FAST_SPAN);
   AverageReset(slow,SLOW_SPAN);
   for(int s=0; s<2; s++)
     {
      liveCount[s]=0;
      pastCount[s]=0;
      pastNext[s]=0;
     }
  }

//+------------------------------------------------------------------+
//| Copies every field of another book                               |
//+------------------------------------------------------------------+
void CLevelBook::CopyFrom(const CLevelBook &src)
  {
   fast=src.fast;
   slow=src.slow;
   for(int s=0; s<2; s++)
     {
      liveCount[s]=src.liveCount[s];
      pastCount[s]=src.pastCount[s];
      pastNext[s]=src.pastNext[s];
      for(int k=0; k<MAX_LIVE; k++)
         live[s][k]=src.live[s][k];
      for(int k=0; k<PAST_KEPT; k++)
         past[s][k]=src.past[s][k];
     }
  }

//+------------------------------------------------------------------+
//| Moves a live level to the ended ring and closes the gap          |
//+------------------------------------------------------------------+
void CLevelBook::Close(const int side,const int k,const int bar,const int fate)
  {
   SwingLevel lvl=live[side][k];
   lvl.ended=bar;
   lvl.fate=fate;
   past[side][pastNext[side]]=lvl;
   pastNext[side]=(pastNext[side]+1)%PAST_KEPT;
   if(pastCount[side]<PAST_KEPT)
      pastCount[side]++;
   for(int j=k; j<liveCount[side]-1; j++)
      live[side][j]=live[side][j+1];
   liveCount[side]--;
  }

//+------------------------------------------------------------------+
//| Adds a level unless one at the same price is live; returns the   |
//| number of levels retired to make room                            |
//+------------------------------------------------------------------+
int CLevelBook::Adopt(const int side,const double price,const int pivot,const int bar,
                      const int keep)
  {
   for(int k=0; k<liveCount[side]; k++)
      if(live[side][k].price==price)
         return(0);
   int retired=0;
   while(liveCount[side]>=keep)
     {
      Close(side,0,bar,FATE_RETIRED);
      retired++;
     }
   SwingLevel lvl;
   lvl.price=price;
   lvl.pivot=pivot;
   lvl.born=bar;
   lvl.ended=-1;
   lvl.fate=FATE_LIVE;
   live[side][liveCount[side]]=lvl;
   liveCount[side]++;
   return(retired);
  }

//+------------------------------------------------------------------+
//| Ends every level of a side that the close went through           |
//+------------------------------------------------------------------+
int CLevelBook::Breaks(const int side,const double close,const int bar)
  {
   int broken=0;
   int k=0;
   while(k<liveCount[side])
     {
      bool through=(side==SIDE_TOP) ? (close>live[side][k].price) : (close<live[side][k].price);
      if(!through)
        {
         k++;
         continue;
        }
      Close(side,k,bar,FATE_BROKEN);
      broken++;
     }
   return(broken);
  }

//+------------------------------------------------------------------+
//| Lowest live resistance or highest live support                   |
//+------------------------------------------------------------------+
double CLevelBook::Nearest(const int side) const
  {
   double best=NO_PRICE;
   for(int k=0; k<liveCount[side]; k++)
     {
      double p=live[side][k].price;
      if(best==NO_PRICE || (side==SIDE_TOP ? p<best : p>best))
         best=p;
     }
   return(best);
  }

//+------------------------------------------------------------------+
//| Reads an ended level, newest first                               |
//+------------------------------------------------------------------+
bool CLevelBook::Past(const int side,const int n,SwingLevel &lvl) const
  {
   if(n<0 || n>=pastCount[side])
      return(false);
   lvl=past[side][(pastNext[side]-1-n+PAST_KEPT)%PAST_KEPT];
   return(true);
  }

//+------------------------------------------------------------------+
//| Applies one bar: volume oscillator, swings confirmed on the      |
//| prior bar become live levels, then the close ends and grades     |
//| the levels it went through                                       |
//+------------------------------------------------------------------+
void CLevelBook::Step(const SwingRules &r,const double &open[],const double &high[],
                      const double &low[],const double &close[],const long &vol[],
                      const int i,SwingReport &out)
  {
   AverageFeed(fast,(double)vol[i]);
   AverageFeed(slow,(double)vol[i]);
   out.surge=NO_PRICE;
   if(fast.value!=NO_PRICE && slow.value!=NO_PRICE && slow.value!=0.0)
      out.surge=100.0*(fast.value-slow.value)/slow.value;
   out.retired=0;
   int c=i-1-r.right;
   if(c-r.left>=0)
     {
      if(IsSwingHigh(high,c,r.left,r.right))
         out.retired+=Adopt(SIDE_TOP,high[c],c,i,r.keep);
      if(IsSwingLow(low,c,r.left,r.right))
         out.retired+=Adopt(SIDE_BOTTOM,low[c],c,i,r.keep);
     }
   out.brokeUp=Breaks(SIDE_TOP,close[i],i);
   out.brokeDown=Breaks(SIDE_BOTTOM,close[i],i);
//--- grade: a wick against the break first, then volume
   bool surging=(out.surge!=NO_PRICE && out.surge>r.surge);
   bool lowerWick=(open[i]-low[i]>close[i]-open[i]);
   bool upperWick=(open[i]-close[i]<high[i]-open[i]);
   out.upMark=MARK_NONE;
   out.downMark=MARK_NONE;
   if(out.brokeUp>0 && r.marks)
      out.upMark=(lowerWick ? MARK_WICK : (surging ? MARK_BREAK : MARK_WEAK));
   if(out.brokeDown>0 && r.marks)
      out.downMark=(upperWick ? MARK_WICK : (surging ? MARK_BREAK : MARK_WEAK));
   out.nearTop=Nearest(SIDE_TOP);
   out.nearBottom=Nearest(SIDE_BOTTOM);
  }

//+------------------------------------------------------------------+
//| Drawing constants                                                |
//+------------------------------------------------------------------+
#define TAG          "SLB_"         // prefix of every chart object
#define LIVE_WIDTH   2              // width of a live level
#define REACH_BARS   4              // bars a live level runs past the last bar
#define TAG_SIZE     11             // font size of the price tags and legend
#define TAG_MERGE    0.5            // tags closer than this share of the bar range share one tag
#define TAG_BARS     100            // bars in the average range used for TAG_MERGE
#define RETIRED_FADE 40             // retired level opacity over the background, %
#define ARROW_GAP    10             // marks distance from the bar, px
#define CODE_UP      233            // Wingdings arrow up
#define CODE_DOWN    234            // Wingdings arrow down
#define CODE_WICK    117            // Wingdings diamond
#define CODE_WEAK    161            // Wingdings hollow circle
#define LEGEND_X     10             // legend distance from the left edge, px
#define LEGEND_Y     8              // legend distance from the top edge, px
#define LEGEND_STEP  20             // legend line spacing, px

SwingRules  g_rules;                // engine settings
CLevelBook  g_done;                 // book after the last closed bar
CLevelBook  g_view;                 // book including the bar in progress
SwingReport g_report;               // report of the bar in progress
bool        g_realVolume=false;     // real volume instead of tick volume
double      g_tagGap=0.0;           // price gap below which two tags of one side merge
int         g_doneBar=-1;           // last closed bar applied
datetime    g_doneTime=0;           // time of that bar
datetime    g_alerted=0;            // bar of the last alert
string      g_drawn[];              // objects drawn on the last render
//--- indicator buffers
double      g_upBreak[];            // break up on volume, below the bar
double      g_downBreak[];          // break down on volume, above the bar
double      g_upWick[];             // bullish wick, below the bar
double      g_downWick[];           // bearish wick, above the bar
double      g_upWeak[];             // weak break up, below the bar
double      g_downWeak[];           // weak break down, above the bar
double      g_nearTop[];            // lowest live resistance
double      g_nearBottom[];         // highest live support
double      g_surge[];              // volume oscillator, percent

//+------------------------------------------------------------------+
//| Blends a color over another (opacity in percent)                 |
//+------------------------------------------------------------------+
color Blend(const color top,const color under,const double opacity)
  {
   double a=MathMax(0,MathMin(100,opacity))/100.0;
   int    r=(int)MathRound((top&0xFF)*a+(under&0xFF)*(1-a));
   int    g=(int)MathRound(((top>>8)&0xFF)*a+((under>>8)&0xFF)*(1-a));
   int    b=(int)MathRound(((top>>16)&0xFF)*a+((under>>16)&0xFF)*(1-a));
   return((color)(r|(g<<8)|(b<<16)));
  }

//+------------------------------------------------------------------+
//| Records an object name as drawn on this render                   |
//+------------------------------------------------------------------+
void Keep(const string name)
  {
   int n=ArraySize(g_drawn);
   ArrayResize(g_drawn,n+1,64);
   g_drawn[n]=name;
  }

//+------------------------------------------------------------------+
//| Creates or moves a horizontal level segment                      |
//+------------------------------------------------------------------+
void PutLevel(const string name,const datetime t1,const datetime t2,const double price,
              const color tint,const ENUM_LINE_STYLE style,const int width,const string tip)
  {
   if(ObjectFind(0,name)<0)
     {
      ObjectCreate(0,name,OBJ_TREND,0,t1,price,t2,price);
      ObjectSetInteger(0,name,OBJPROP_RAY_RIGHT,false);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
     }
   ObjectSetInteger(0,name,OBJPROP_TIME,0,t1);
   ObjectSetDouble(0,name,OBJPROP_PRICE,0,price);
   ObjectSetInteger(0,name,OBJPROP_TIME,1,t2);
   ObjectSetDouble(0,name,OBJPROP_PRICE,1,price);
   ObjectSetInteger(0,name,OBJPROP_COLOR,tint);
   ObjectSetInteger(0,name,OBJPROP_STYLE,style);
   ObjectSetInteger(0,name,OBJPROP_WIDTH,width);
   ObjectSetString(0,name,OBJPROP_TOOLTIP,tip);
   Keep(name);
  }

//+------------------------------------------------------------------+
//| Creates or moves the price tag at the right end of a live level  |
//+------------------------------------------------------------------+
void PutTag(const string name,const datetime t,const double price,const string text,
            const color tint)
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
   ObjectSetString(0,name,OBJPROP_FONT,"Arial");
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,TAG_SIZE);
   ObjectSetInteger(0,name,OBJPROP_COLOR,tint);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,ANCHOR_LEFT);
   Keep(name);
  }

//+------------------------------------------------------------------+
//| Creates or moves one line of the legend in the top left corner   |
//+------------------------------------------------------------------+
void PutLegend(const string name,const int row,const string text,const color tint)
  {
   if(ObjectFind(0,name)<0)
     {
      ObjectCreate(0,name,OBJ_LABEL,0,0,0);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
     }
   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,LEGEND_X);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,LEGEND_Y+row*LEGEND_STEP);
   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetString(0,name,OBJPROP_FONT,"Arial");
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,TAG_SIZE);
   ObjectSetInteger(0,name,OBJPROP_COLOR,tint);
   Keep(name);
  }

//+------------------------------------------------------------------+
//| Legend of the line styles and marks, in the top left corner      |
//+------------------------------------------------------------------+
void DrawLegend(void)
  {
   color ink=(color)ChartGetInteger(0,CHART_COLOR_FOREGROUND);
   PutLegend(TAG+"G0",0,"solid line: live swing level, holds until a close goes through",ink);
   PutLegend(TAG+"G1",1,"dotted: broken at the mark; pale dotted: dropped unbroken",ink);
   PutLegend(TAG+"G2",2,"arrow: break on a volume surge; circle: weak break, low volume",ink);
   PutLegend(TAG+"G3",3,"diamond: break bar with a long rejection wick",ink);
  }

//+------------------------------------------------------------------+
//| Price gap below which two tags of one side would overlap         |
//+------------------------------------------------------------------+
double TagGap(const double &high[],const double &low[],const int last)
  {
   int    from=MathMax(0,last-TAG_BARS+1);
   double sum=0.0;
   for(int i=from; i<=last; i++)
      sum+=high[i]-low[i];
   int n=last-from+1;
   return(n>0 ? TAG_MERGE*sum/n : 0.0);
  }

//+------------------------------------------------------------------+
//| Draws the live and the recently ended levels of one side         |
//+------------------------------------------------------------------+
void DrawSide(const CLevelBook &book,const int side,const datetime &time[],const int last)
  {
   bool     top=(side==SIDE_TOP);
   color    tint=(top ? InpBearColor : InpBullColor);
   color    faded=Blend(tint,(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND),RETIRED_FADE);
   string   stem=TAG+(top ? "r" : "s");
   string   word=(top ? "resistance" : "support");
   datetime reach=time[last]+REACH_BARS*PeriodSeconds(_Period);
   int      n=book.liveCount[side];
   int      order[];
   ArrayResize(order,n);
   for(int k=0; k<n; k++)
     {
      SwingLevel lvl=book.live[side][k];
      string     id=IntegerToString((long)time[lvl.pivot]);
      string     price=DoubleToString(lvl.price,_Digits);
      PutLevel(stem+"L"+id,time[lvl.pivot],reach,lvl.price,tint,STYLE_SOLID,LIVE_WIDTH,
               "live "+word+" "+price+" since "+TimeToString(time[lvl.pivot]));
      order[k]=k;
     }
//--- tags by price, outermost first; neighbours closer than g_tagGap share one tag
   for(int a=1; a<n; a++)
      for(int b=a; b>0; b--)
        {
         double pb=book.live[side][order[b]].price,pa=book.live[side][order[b-1]].price;
         if(top ? (pb<=pa) : (pb>=pa))
            break;
         int swap=order[b];
         order[b]=order[b-1];
         order[b-1]=swap;
        }
   for(int k=0; k<n;)
     {
      SwingLevel head=book.live[side][order[k]];
      string     text=DoubleToString(head.price,_Digits);
      int        j=k+1;
      for(; j<n && MathAbs(book.live[side][order[j]].price-head.price)<g_tagGap; j++)
         text+=" / "+DoubleToString(book.live[side][order[j]].price,_Digits);
      text=(j-k>1 ? IntegerToString(j-k)+" "+word+"s " : word+" ")+text;
      PutTag(stem+"T"+IntegerToString((long)time[head.pivot]),reach,head.price,text,tint);
      k=j;
     }
   SwingLevel lvl;
   for(int n=0; book.Past(side,n,lvl); n++)
     {
      bool   broken=(lvl.fate==FATE_BROKEN);
      string price=DoubleToString(lvl.price,_Digits);
      PutLevel(stem+"E"+IntegerToString((long)time[lvl.pivot]),time[lvl.pivot],time[lvl.ended],
               lvl.price,broken ? tint : faded,STYLE_DOT,1,
               (broken ? "broken " : "retired ")+word+" "+price+" on "+TimeToString(time[lvl.ended]));
     }
  }

//+------------------------------------------------------------------+
//| Redraws levels and legend; removes the rest                      |
//+------------------------------------------------------------------+
void Render(const datetime &time[],const double &high[],const double &low[],const int last)
  {
   string before[];
   ArrayCopy(before,g_drawn);
   ArrayResize(g_drawn,0,64);
   DrawSide(g_view,SIDE_TOP,time,last);
   DrawSide(g_view,SIDE_BOTTOM,time,last);
   DrawLegend();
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
//| Deletes every object of the indicator                            |
//+------------------------------------------------------------------+
void Wipe(void)
  {
   ObjectsDeleteAll(0,TAG);
   ArrayResize(g_drawn,0);
  }

//+------------------------------------------------------------------+
//| Writes the marks and levels of bar i to the buffers              |
//+------------------------------------------------------------------+
void WriteBar(const SwingReport &rep,const int i,const double hi,const double lo)
  {
   g_upBreak[i]=(rep.upMark==MARK_BREAK ? lo : EMPTY_VALUE);
   g_upWick[i]=(rep.upMark==MARK_WICK ? lo : EMPTY_VALUE);
   g_upWeak[i]=(rep.upMark==MARK_WEAK ? lo : EMPTY_VALUE);
   g_downBreak[i]=(rep.downMark==MARK_BREAK ? hi : EMPTY_VALUE);
   g_downWick[i]=(rep.downMark==MARK_WICK ? hi : EMPTY_VALUE);
   g_downWeak[i]=(rep.downMark==MARK_WEAK ? hi : EMPTY_VALUE);
   g_nearTop[i]=rep.nearTop;
   g_nearBottom[i]=rep.nearBottom;
   g_surge[i]=rep.surge;
  }

//+------------------------------------------------------------------+
//| Sends one alert per closed bar that broke a level on volume      |
//+------------------------------------------------------------------+
void Announce(const SwingReport &rep,const datetime bar)
  {
   if(!InpAlert || bar<=g_alerted)
      return;
   bool surging=(rep.surge!=NO_PRICE && rep.surge>g_rules.surge);
   if(!surging || (rep.brokeUp==0 && rep.brokeDown==0))
      return;
   g_alerted=bar;
   string head=_Symbol+" "+StringSubstr(EnumToString(_Period),7)+" | ";
   string tail=" on a volume surge of "+DoubleToString(rep.surge,0)+"%";
   if(rep.brokeUp>0)
      Alert(head+"close above "+IntegerToString(rep.brokeUp)+" resistance level(s)"+tail);
   if(rep.brokeDown>0)
      Alert(head+"close below "+IntegerToString(rep.brokeDown)+" support level(s)"+tail);
  }

//+------------------------------------------------------------------+
//| Sets up one mark buffer                                          |
//+------------------------------------------------------------------+
void SetupMark(const int plot,double &buffer[],const int code,const bool below,const color tint)
  {
   SetIndexBuffer(plot,buffer,INDICATOR_DATA);
   PlotIndexSetDouble(plot,PLOT_EMPTY_VALUE,EMPTY_VALUE);
   PlotIndexSetInteger(plot,PLOT_ARROW,code);
   PlotIndexSetInteger(plot,PLOT_ARROW_SHIFT,below ? ARROW_GAP : -ARROW_GAP);
   PlotIndexSetInteger(plot,PLOT_LINE_COLOR,tint);
   PlotIndexSetInteger(plot,PLOT_LINE_WIDTH,1);
  }

//+------------------------------------------------------------------+
//| Sets up one value-only buffer                                    |
//+------------------------------------------------------------------+
void SetupValue(const int plot,double &buffer[])
  {
   SetIndexBuffer(plot,buffer,INDICATOR_DATA);
   PlotIndexSetDouble(plot,PLOT_EMPTY_VALUE,EMPTY_VALUE);
  }

//+------------------------------------------------------------------+
//| Clears every buffer                                              |
//+------------------------------------------------------------------+
void ClearBuffers(void)
  {
   ArrayInitialize(g_upBreak,EMPTY_VALUE);
   ArrayInitialize(g_downBreak,EMPTY_VALUE);
   ArrayInitialize(g_upWick,EMPTY_VALUE);
   ArrayInitialize(g_downWick,EMPTY_VALUE);
   ArrayInitialize(g_upWeak,EMPTY_VALUE);
   ArrayInitialize(g_downWeak,EMPTY_VALUE);
   ArrayInitialize(g_nearTop,EMPTY_VALUE);
   ArrayInitialize(g_nearBottom,EMPTY_VALUE);
   ArrayInitialize(g_surge,EMPTY_VALUE);
  }

//+------------------------------------------------------------------+
//| Indicator initialization: settings and buffers                   |
//+------------------------------------------------------------------+
int OnInit(void)
  {
   if(InpLeft<1 || InpRight<1 || InpKeep<1 || InpKeep>MAX_LIVE)
     {
      Print("the bars left and right of a swing point must be 1 or more, the live levels 1 to 10");
      return(INIT_PARAMETERS_INCORRECT);
     }
   g_rules.left=InpLeft;
   g_rules.right=InpRight;
   g_rules.surge=InpSurge;
   g_rules.marks=InpMarks;
   g_rules.keep=InpKeep;
   SetupMark(0,g_upBreak,CODE_UP,true,InpBullColor);
   SetupMark(1,g_downBreak,CODE_DOWN,false,InpBearColor);
   SetupMark(2,g_upWick,CODE_WICK,true,InpBullColor);
   SetupMark(3,g_downWick,CODE_WICK,false,InpBearColor);
   SetupMark(4,g_upWeak,CODE_WEAK,true,InpBullColor);
   SetupMark(5,g_downWeak,CODE_WEAK,false,InpBearColor);
   SetupValue(6,g_nearTop);
   SetupValue(7,g_nearBottom);
   SetupValue(8,g_surge);
   g_doneBar=-1;
   g_done.Clear();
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
//--- history changed or first run: replay from the first bar
   if(prev_calculated==0 || g_doneBar>rates_total-2 ||
      (g_doneBar>=0 && time[g_doneBar]!=g_doneTime))
     {
      Wipe();
      g_done.Clear();
      ClearBuffers();
      g_realVolume=HasRealVolume(volume,rates_total);
      g_doneBar=-1;
      g_alerted=time[rates_total-2];
     }
   SwingReport rep;
   for(int i=g_doneBar+1; i<=rates_total-2; i++)
     {
      if(g_realVolume)
         g_done.Step(g_rules,open,high,low,close,volume,i,rep);
      else
         g_done.Step(g_rules,open,high,low,close,tick_volume,i,rep);
      WriteBar(rep,i,high[i],low[i]);
      if(i==rates_total-2)
         Announce(rep,time[i]);
     }
   g_doneBar=rates_total-2;
   g_doneTime=time[g_doneBar];
//--- the bar in progress is applied to a copy, never to the confirmed book
   int last=rates_total-1;
   g_view.CopyFrom(g_done);
   if(g_realVolume)
      g_view.Step(g_rules,open,high,low,close,volume,last,g_report);
   else
      g_view.Step(g_rules,open,high,low,close,tick_volume,last,g_report);
   WriteBar(g_report,last,high[last],low[last]);
   g_tagGap=TagGap(high,low,last);
   Render(time,high,low,last);
   return(rates_total);
  }
//+------------------------------------------------------------------+

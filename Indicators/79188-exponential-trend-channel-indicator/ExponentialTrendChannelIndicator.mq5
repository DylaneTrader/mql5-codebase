//+------------------------------------------------------------------+
//|                             ExponentialTrendChannelIndicator.mq5 |
//|                                                     Bruno Myrrha |
//+------------------------------------------------------------------+
//| Purpose:      Fits a straight line to the logarithm of price over|
//|               nineteen look-back windows of closed bars, keeps   |
//|               the window with the highest correlation and draws  |
//|               it as the true exponential curve with deviation    |
//|               zones, a short projection ahead and a fit card:    |
//|               the correlation of every window, the trend pace in |
//|               calendar time and where the live price sits in     |
//|               deviations.                                        |
//| Failure mode: Only closed bars are fitted, so the channel holds  |
//|               still during a bar and moves when a bar closes. A  |
//|               window longer than the history on the chart, or    |
//|               one holding a price at or below zero, is left out. |
//| Dependencies: none (buffers and chart objects only)              |
//| Part of:      Exponential Trend Channel Indicator                |
//+------------------------------------------------------------------+

#property copyright "Bruno Nunes Myrrha Ribeiro"
#property link      "https://www.mql5.com/en/users/bruno_myrrha"
#property version   "1.06"
#property description "Searches nineteen look-back windows for the straightest trend in log"
#property description "price and draws it as a curved channel with deviation zones, a projection"
#property description "and a card with the fit of every window, the trend pace and the position."
#property indicator_chart_window
#property indicator_buffers 12
#property indicator_plots   9
#property indicator_type1   DRAW_FILLING
#property indicator_type2   DRAW_FILLING
#property indicator_type3   DRAW_FILLING
#property indicator_type4   DRAW_LINE
#property indicator_style4  STYLE_SOLID
#property indicator_width4  2
#property indicator_type5   DRAW_LINE
#property indicator_style5  STYLE_DASH
#property indicator_type6   DRAW_LINE
#property indicator_style6  STYLE_SOLID
#property indicator_width6  2
#property indicator_type7   DRAW_NONE
#property indicator_type8   DRAW_NONE
#property indicator_type9   DRAW_NONE
#property indicator_label4  "Upper edge"
#property indicator_label5  "Midline"
#property indicator_label6  "Lower edge"
#property indicator_label7  "Position, deviations"
#property indicator_label8  "Best window, bars"
#property indicator_label9  "Fit, signed"

//+------------------------------------------------------------------+
//| Option lists                                                     |
//+------------------------------------------------------------------+
enum ENUM_WINDOW_SET                // look-back windows searched
  {
   WINDOWS_SHORT,                   // short: 20 to 200 bars
   WINDOWS_LONG                     // long: 300 to 1200 bars
  };
enum ENUM_CARD_CORNER               // where the fit card sits
  {
   CARD_NONE,                       // no card
   CARD_TOP_LEFT,                   // top left
   CARD_TOP_RIGHT,                  // top right
   CARD_BOTTOM_LEFT,                // bottom left
   CARD_BOTTOM_RIGHT                // bottom right
  };

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Channel"
input ENUM_APPLIED_PRICE InpPrice     = PRICE_CLOSE;      // price fitted
input ENUM_WINDOW_SET    InpWindows   = WINDOWS_SHORT;    // windows searched
input double             InpWidth     = 2.0;              // channel width, deviations
input group "Look"
input color              InpUpColor   = C'0,137,100';     // rising trend color
input color              InpDownColor = C'214,40,72';     // falling trend color
input ENUM_CARD_CORNER   InpCard      = CARD_BOTTOM_LEFT; // fit card

//+------------------------------------------------------------------+
//| Engine constants                                                 |
//+------------------------------------------------------------------+
#define WINDOWS    19       // look-back windows searched
#define SHORT_LO   20       // shortest window of the short set
#define SHORT_STEP 10       // step of the short set
#define LONG_LO    300      // shortest window of the long set
#define LONG_STEP  50       // step of the long set

//+------------------------------------------------------------------+
//| Straight-line fit of log price over one window                   |
//+------------------------------------------------------------------+
struct LineFit
  {
   bool              ok;          // window fully inside valid history
   int               bars;        // window length
   double            slope;       // log change per bar, forward in time
   double            level;       // fitted log price at the newest bar
   double            spread;      // residual deviation (n-1 divisor)
   double            fit;         // absolute correlation, 0..1
  };

//+------------------------------------------------------------------+
//| Natural log of a price, or EMPTY_VALUE when it has none          |
//+------------------------------------------------------------------+
double LogOf(const double price)
  {
   return(price>0 ? MathLog(price) : EMPTY_VALUE);
  }

//+------------------------------------------------------------------+
//| Length of window k (0..18) of the short or the long set          |
//+------------------------------------------------------------------+
int WindowBars(const bool longSet,const int k)
  {
   return(longSet ? LONG_LO+LONG_STEP*k : SHORT_LO+SHORT_STEP*k);
  }

//+------------------------------------------------------------------+
//| Fits log price over n bars ending at index newest (oldest first) |
//+------------------------------------------------------------------+
bool FitWindow(const double &logs[],const int newest,const int n,LineFit &out)
  {
   out.ok=false;
   out.bars=n;
   out.slope=0;
   out.level=0;
   out.spread=0;
   out.fit=0;
   int first=newest-n+1;
   if(n<3 || first<0 || newest>=ArraySize(logs))
      return(false);
//--- measure from the first value and centre both axes: log prices sit near a constant,
//--- raw sums lose digits, and a flat window must give exact zeros
   double anchor=logs[first];
   double meanY=0;
   for(int j=first; j<=newest; j++)
     {
      if(logs[j]==EMPTY_VALUE)
         return(false);
      meanY+=logs[j]-anchor;
     }
   meanY/=n;
   double meanT=(n-1)*0.5;
   double ctt=0,cty=0,cyy=0;
   for(int t=0; t<n; t++)
     {
      double dt=t-meanT;
      double dy=(logs[first+t]-anchor)-meanY;
      ctt+=dt*dt;
      cty+=dt*dy;
      cyy+=dy*dy;
     }
   double b=cty/ctt;
   double rss=0;
   for(int t=0; t<n; t++)
     {
      double e=(logs[first+t]-anchor)-(meanY+b*(t-meanT));
      rss+=e*e;
     }
   out.ok=true;
   out.slope=b;
   out.level=anchor+meanY+b*(n-1-meanT);
   out.spread=MathSqrt(rss/(n-1));
   out.fit=(cty!=0 && cyy>0) ? MathAbs(cty)/MathSqrt(ctt*cyy) : 0;
   return(true);
  }

//+------------------------------------------------------------------+
//| Fits every window; returns the best one (first on a tie) or -1   |
//+------------------------------------------------------------------+
int ScanWindows(const double &logs[],const int newest,const bool longSet,LineFit &fits[])
  {
   ArrayResize(fits,WINDOWS);
   int best=-1;
   for(int k=0; k<WINDOWS; k++)
     {
      FitWindow(logs,newest,WindowBars(longSet,k),fits[k]);
      if(!fits[k].ok)
         continue;
      if(best<0 || fits[k].fit>fits[best].fit)
         best=k;
     }
   return(best);
  }

//+------------------------------------------------------------------+
//| Correlation with the sign of the trend (negative = falling)      |
//+------------------------------------------------------------------+
double SignedFit(const LineFit &f)
  {
   return(f.slope<0 ? -f.fit : f.fit);
  }

//+------------------------------------------------------------------+
//| Fit grade 0..12 from the absolute correlation                    |
//+------------------------------------------------------------------+
int FitGradeIndex(const double r)
  {
   static const double edge[12]= {0.2,0.3,0.4,0.5,0.6,0.7,0.8,0.9,0.92,0.94,0.96,0.98};
   for(int k=0; k<12; k++)
      if(r<edge[k])
         return(k);
   return(12);
  }

//+------------------------------------------------------------------+
//| Fit grade in words                                               |
//+------------------------------------------------------------------+
string FitGrade(const double r)
  {
   static const string word[13]= {"Negligible","Very poor","Poor","Low","Below average",
                                  "Fair","Moderate","Good","Very good","Strong",
                                  "Very strong","Excellent","Near perfect"
                                 };
   return(word[FitGradeIndex(r)]);
  }

//+------------------------------------------------------------------+
//| Fitted log price "ahead" bars after the newest bar (may be < 0)  |
//+------------------------------------------------------------------+
double FittedLog(const LineFit &f,const int ahead)
  {
   return(f.level+f.slope*ahead);
  }

//+------------------------------------------------------------------+
//| Distance of a log price from the midline, in deviations          |
//+------------------------------------------------------------------+
double Position(const LineFit &f,const double logPrice,const int ahead)
  {
   if(logPrice==EMPTY_VALUE || f.spread<=0)
      return(EMPTY_VALUE);
   return((logPrice-FittedLog(f,ahead))/f.spread);
  }

//+------------------------------------------------------------------+
//| Pace of the fitted trend per unit of calendar time (a day, a     |
//| month, a year), from the real time the window spans: works on    |
//| any timeframe, session and market                                |
//+------------------------------------------------------------------+
double TrendPace(const LineFit &f,const long seconds,const double unit)
  {
   if(seconds<=0 || f.bars<2 || unit<=0)
      return(EMPTY_VALUE);
   double growth=f.slope*(f.bars-1)*unit/seconds;
   if(MathAbs(growth)>700)
      return(EMPTY_VALUE);
   return(MathExp(growth)-1);
  }

//+------------------------------------------------------------------+
//| Writes the curved channel into five arrays (oldest first): from  |
//| the first bar of the window to one bar after the newest; clears  |
//| what an earlier, longer window left before it                    |
//+------------------------------------------------------------------+
void PaintCurve(const LineFit &f,const double width,const int newest,const int total,
                double &upper[],double &upperIn[],double &mid[],double &lowerIn[],
                double &lower[],int &painted)
  {
   int first=newest-f.bars+1;
   int last=MathMin(newest+1,total-1);
   for(int i=MathMax(0,painted); i<first && i<total; i++)
     {
      upper[i]=EMPTY_VALUE;
      upperIn[i]=EMPTY_VALUE;
      mid[i]=EMPTY_VALUE;
      lowerIn[i]=EMPTY_VALUE;
      lower[i]=EMPTY_VALUE;
     }
   double outer=MathExp(width*f.spread);
   double inner=MathExp(MathMin(1.0,width)*f.spread);
   for(int i=first; i<=last; i++)
     {
      double m=MathExp(FittedLog(f,i-newest));
      mid[i]=m;
      upper[i]=m*outer;
      lower[i]=m/outer;
      upperIn[i]=m*inner;
      lowerIn[i]=m/inner;
     }
   painted=first;
  }

//+------------------------------------------------------------------+
//| Drawing constants                                                |
//+------------------------------------------------------------------+
#define TAG        "ETC_"              // prefix of every chart object
#define AHEAD_MIN  6                   // shortest projection, bars
#define AHEAD_MAX  60                  // longest projection, bars
#define AHEAD_DASH 30                  // most dashes in each projected line
#define DASH_PX    10                  // projection dash plus gap, px
#define ZONE_IN    40                  // inner zone strength, percent of the limit
#define ZONE_OUT   100                 // outer zone strength, percent of the limit
#define ZONE_BLOCK 64                  // fill stays in the background's block of levels
#define CARD_PAD   10                  // card inner margin, px
#define CARD_EDGE  12                  // card distance from the chart corner, px
#define BAND_H     22                  // height of the trend band, px
#define COL_W      7                   // narrowest fit column, px
#define COL_GAP    2                   // gap between fit columns, px
#define COL_H      30                  // tallest fit column, px
#define FONT_NAME  "Segoe UI"          // card font
#define FONT_BOLD  "Segoe UI Semibold" // card font for figures and titles
#define SIZE_SMALL 8                   // captions, points
#define SIZE_TEXT  9                   // rows, points
#define SIZE_BIG   14                  // headline figures, points
#define DAY_SEC    86400               // seconds in a day
#define YEAR_SEC   31557600            // seconds in an average calendar year

//+------------------------------------------------------------------+
//| Buffers                                                          |
//+------------------------------------------------------------------+
double g_zoneHiTop[];               // upper zone: outer edge
double g_zoneHiBot[];               // upper zone: +1 deviation
double g_zoneInTop[];               // inner zone: +1 deviation
double g_zoneInBot[];               // inner zone: -1 deviation
double g_zoneLoTop[];               // lower zone: -1 deviation
double g_zoneLoBot[];               // lower zone: outer edge
double g_upper[];                   // upper edge line
double g_mid[];                     // midline
double g_lower[];                   // lower edge line
double g_position[];                // price position in deviations
double g_window[];                  // best window length, newest bars
double g_signed[];                  // signed correlation, newest bars

//+------------------------------------------------------------------+
//| Globals                                                          |
//+------------------------------------------------------------------+
double   g_doneLogs[];              // log price of every closed bar
int      g_doneBars = 0;            // closed bars held in g_doneLogs
datetime g_doneTime = 0;            // time of the newest closed bar
LineFit  g_fits[];                  // fit of every window, closed bars
int      g_best = -1;               // best window index, -1 = none
int      g_newest = -1;             // bar index of the newest closed bar
int      g_painted = -1;            // first bar holding channel values
long     g_span = 0;                // seconds from the first to the newest bar of the window
datetime g_openTime = 0;            // time of the bar in progress
double   g_live = EMPTY_VALUE;      // position of the live price
color    g_paper = clrNONE;         // chart background on the last render
long     g_scale = -1;              // chart scale on the last render
string   g_drawn[];                 // objects drawn on the last render

//+------------------------------------------------------------------+
//| Price of one bar for the chosen applied price                    |
//+------------------------------------------------------------------+
double BarPrice(const int i,const double &open[],const double &high[],
                const double &low[],const double &close[])
  {
   switch(InpPrice)
     {
      case PRICE_OPEN:
         return(open[i]);
      case PRICE_HIGH:
         return(high[i]);
      case PRICE_LOW:
         return(low[i]);
      case PRICE_MEDIAN:
         return((high[i]+low[i])/2);
      case PRICE_TYPICAL:
         return((high[i]+low[i]+close[i])/3);
      case PRICE_WEIGHTED:
         return((high[i]+low[i]+2*close[i])/4);
      default:
         return(close[i]);
     }
  }

//+------------------------------------------------------------------+
//| Mixes a color with the chart background (opacity in percent)     |
//+------------------------------------------------------------------+
color Faded(const color tint,const int opacity)
  {
   color  back=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
   double a=MathMax(0,MathMin(100,opacity))/100.0;
   int    r=(int)MathRound((tint&0xFF)*a+(back&0xFF)*(1-a));
   int    g=(int)MathRound(((tint>>8)&0xFF)*a+((back>>8)&0xFF)*(1-a));
   int    b=(int)MathRound(((tint>>16)&0xFF)*a+((back>>16)&0xFF)*(1-a));
   return((color)(r|(g<<8)|(b<<16)));
  }

//+------------------------------------------------------------------+
//| Zone fill: the trend hue at the strongest step from the chart    |
//| background that keeps candles readable. The terminal lays a      |
//| filling over the candles with XOR, so a fill that leaves the     |
//| background's block of 64 levels in any channel recolors them;    |
//| the hue is stretched up to the block edge and scaled by the      |
//| strength given                                                   |
//+------------------------------------------------------------------+
color ZoneTint(const color tint,const int strength)
  {
   color  back=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
   double b[3],d[3],v[3];
   for(int c=0; c<3; c++)
     {
      b[c]=(back>>(8*c))&0xFF;
      d[c]=((tint>>(8*c))&0xFF)-b[c];
     }
//--- drop what the three channels share (lighter or darker than the background) and keep the hue
   bool   light=(0.299*b[0]+0.587*b[1]+0.114*b[2]>127);
   double common=light ? MathMax(d[0],MathMax(d[1],d[2])) : MathMin(d[0],MathMin(d[1],d[2]));
   double top=0;
   for(int c=0; c<3; c++)
     {
      v[c]=d[c]-common;
      top=MathMax(top,MathAbs(v[c]));
     }
//--- a gray tint has no hue: plain step towards it
   if(top<1)
      for(int c=0; c<3; c++)
        {
         v[c]=d[c];
         top=MathMax(top,MathAbs(v[c]));
        }
   if(top<1)
      return(back);
//--- largest step that keeps every channel inside the block of the background
   double k=DBL_MAX;
   for(int c=0; c<3; c++)
     {
      double low=(int)b[c]/ZONE_BLOCK*ZONE_BLOCK,room=(v[c]>0) ? low+ZONE_BLOCK-1-b[c] : b[c]-low;
      if(MathAbs(v[c])>=1)
         k=MathMin(k,room/MathAbs(v[c]));
     }
//--- background at the edge of its block (mid gray): no room, plain mix as before
   if(k*top<16)
      return(Faded(tint,(int)MathRound(0.22*strength)));
   k*=MathMax(0,MathMin(100,strength))/100.0;
   int    out=0;
   for(int c=0; c<3; c++)
      out|=(int)MathMax(0,MathMin(255,MathRound(b[c]+v[c]*k)))<<(8*c);
   return((color)out);
  }

//+------------------------------------------------------------------+
//| Text color that reads on a filled color: white or near black     |
//+------------------------------------------------------------------+
color Readable(const color fill)
  {
   double light=0.299*(fill&0xFF)+0.587*((fill>>8)&0xFF)+0.114*((fill>>16)&0xFF);
   return(light>160 ? C'20,20,20' : clrWhite);
  }

//+------------------------------------------------------------------+
//| Color of the current trend                                       |
//+------------------------------------------------------------------+
color TrendColor(void)
  {
   return(g_best>=0 && g_fits[g_best].slope<0 ? InpDownColor : InpUpColor);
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
//| Creates or moves one dash of the projection                      |
//+------------------------------------------------------------------+
void PutSegment(const string name,const datetime t1,const double p1,const datetime t2,
                const double p2,const color tint,const int width)
  {
   if(ObjectFind(0,name)<0)
     {
      ObjectCreate(0,name,OBJ_TREND,0,t1,p1,t2,p2);
      ObjectSetInteger(0,name,OBJPROP_RAY_RIGHT,false);
      ObjectSetInteger(0,name,OBJPROP_STYLE,STYLE_SOLID);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
     }
   ObjectSetInteger(0,name,OBJPROP_TIME,0,t1);
   ObjectSetDouble(0,name,OBJPROP_PRICE,0,p1);
   ObjectSetInteger(0,name,OBJPROP_TIME,1,t2);
   ObjectSetDouble(0,name,OBJPROP_PRICE,1,p2);
   ObjectSetInteger(0,name,OBJPROP_COLOR,tint);
   ObjectSetInteger(0,name,OBJPROP_WIDTH,width);
   Keep(name);
  }

//+------------------------------------------------------------------+
//| Chart corner of the card                                         |
//+------------------------------------------------------------------+
ENUM_BASE_CORNER CardCorner(void)
  {
   switch(InpCard)
     {
      case CARD_TOP_RIGHT:
         return(CORNER_RIGHT_UPPER);
      case CARD_BOTTOM_LEFT:
         return(CORNER_LEFT_LOWER);
      case CARD_BOTTOM_RIGHT:
         return(CORNER_RIGHT_LOWER);
      default:
         return(CORNER_LEFT_UPPER);
     }
  }

//+------------------------------------------------------------------+
//| Moves a card object to a point given in card pixels (from the    |
//| card's top left), measured inward from the card's chart corner   |
//+------------------------------------------------------------------+
void PlaceOnCard(const string name,const int x,const int y,const int cardW,const int cardH)
  {
   bool right=(InpCard==CARD_TOP_RIGHT || InpCard==CARD_BOTTOM_RIGHT);
   bool bottom=(InpCard==CARD_BOTTOM_LEFT || InpCard==CARD_BOTTOM_RIGHT);
   ObjectSetInteger(0,name,OBJPROP_CORNER,CardCorner());
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,right ? CARD_EDGE+cardW-x : CARD_EDGE+x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,bottom ? CARD_EDGE+cardH-y : CARD_EDGE+y);
  }

//+------------------------------------------------------------------+
//| Creates or moves a flat rectangle of the card                    |
//+------------------------------------------------------------------+
void PutTile(const string name,const int x,const int y,const int w,const int h,
             const int cardW,const int cardH,const color fill,const color border)
  {
   if(ObjectFind(0,name)<0)
     {
      ObjectCreate(0,name,OBJ_RECTANGLE_LABEL,0,0,0);
      ObjectSetInteger(0,name,OBJPROP_BORDER_TYPE,BORDER_FLAT);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
     }
   PlaceOnCard(name,x,y,cardW,cardH);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,fill);
   ObjectSetInteger(0,name,OBJPROP_COLOR,border);
   Keep(name);
  }

//+------------------------------------------------------------------+
//| Creates or moves a text of the card                              |
//+------------------------------------------------------------------+
void PutWord(const string name,const int x,const int y,const int cardW,const int cardH,
             const string text,const color tint,const string face,const int size,
             const ENUM_ANCHOR_POINT anchor)
  {
   if(ObjectFind(0,name)<0)
     {
      ObjectCreate(0,name,OBJ_LABEL,0,0,0);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
     }
   PlaceOnCard(name,x,y,cardW,cardH);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,anchor);
   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetString(0,name,OBJPROP_FONT,face);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,size);
   ObjectSetInteger(0,name,OBJPROP_COLOR,tint);
   Keep(name);
  }

//+------------------------------------------------------------------+
//| Text width in pixels for a font face and size                    |
//+------------------------------------------------------------------+
int TextWide(const string text,const string face,const int size)
  {
   TextSetFont(face,-10*size);
   uint w=0,h=0;
   TextGetSize(text,w,h);
   return((int)w);
  }

//+------------------------------------------------------------------+
//| Sets the colors of the zones and lines from the trend direction  |
//+------------------------------------------------------------------+
void PaintColors(void)
  {
   color tint=TrendColor();
   color in=ZoneTint(tint,ZONE_IN),out=ZoneTint(tint,ZONE_OUT);
   for(int k=0; k<2; k++)
     {
      PlotIndexSetInteger(0,PLOT_LINE_COLOR,k,out);
      PlotIndexSetInteger(1,PLOT_LINE_COLOR,k,in);
      PlotIndexSetInteger(2,PLOT_LINE_COLOR,k,out);
     }
   PlotIndexSetInteger(3,PLOT_LINE_COLOR,tint);
   PlotIndexSetInteger(4,PLOT_LINE_COLOR,tint);
   PlotIndexSetInteger(5,PLOT_LINE_COLOR,tint);
  }

//+------------------------------------------------------------------+
//| Draws the projection of the three lines ahead of the bar in      |
//| progress as short dashes that follow the curve; the dash length  |
//| follows the bar spacing, so it reads the same at any zoom        |
//+------------------------------------------------------------------+
void DrawProjection(void)
  {
   if(g_best<0)
      return;
   LineFit f=g_fits[g_best];
   int    ahead=MathMax(AHEAD_MIN,MathMin(AHEAD_MAX,f.bars/5));
//--- bar spacing is 1 px at scale 0 and doubles at every step
   int    barPx=1<<(int)MathMax(0,MathMin(5,g_scale));
   int    step=MathMax(2,(int)MathRound((double)DASH_PX/barPx));
   step=MathMax(step,(ahead+AHEAD_DASH-1)/AHEAD_DASH);
   int    dash=MathMax(1,step/2);
   double outer=MathExp(InpWidth*f.spread);
   color  tint=TrendColor();
   long   period=PeriodSeconds(_Period);
   for(int s=0; s*step<ahead; s++)
     {
      int      a=1+s*step,b=MathMin(a+dash,1+ahead);
      datetime ta=g_openTime+(datetime)((a-1)*period),tb=g_openTime+(datetime)((b-1)*period);
      double   ma=MathExp(FittedLog(f,a)),mb=MathExp(FittedLog(f,b));
      string   k=IntegerToString(s);
      PutSegment(TAG+"PU"+k,ta,ma*outer,tb,mb*outer,tint,2);
      PutSegment(TAG+"PM"+k,ta,ma,tb,mb,tint,1);
      PutSegment(TAG+"PL"+k,ta,ma/outer,tb,mb/outer,tint,2);
     }
  }

//+------------------------------------------------------------------+
//| Draws the fit card: a band with the trend direction, the best    |
//| window and its fit grade as headline figures, the correlation of |
//| every window as columns, the trend pace in calendar time and     |
//| where the live price sits                                        |
//+------------------------------------------------------------------+
void DrawCard(void)
  {
   if(InpCard==CARD_NONE || g_best<0)
      return;
   LineFit f=g_fits[g_best];
   bool    longSet=(InpWindows==WINDOWS_LONG);
   color   tint=TrendColor();
   color   ink=(color)ChartGetInteger(0,CHART_COLOR_FOREGROUND);
   color   dim=Faded(ink,55);
//--- pace unit follows the calendar time the window spans
   double  unit=(g_span<20*DAY_SEC) ? DAY_SEC : (g_span<YEAR_SEC) ? YEAR_SEC/12.0 : YEAR_SEC;
   string  per=(unit==DAY_SEC) ? "a day" : (unit<YEAR_SEC) ? "a month" : "a year";
   double  pace=TrendPace(f,g_span,unit);
   string  trend=(f.slope<0 ? "FALLING TREND" : "RISING TREND");
   string  arrow=ShortToString((ushort)(f.slope<0 ? 0x25BC : 0x25B2));
   string  bars=StringFormat("%d bars",f.bars);
   string  grade=FitGrade(f.fit);
   string  fit=StringFormat("FIT %.3f",f.fit);
   string  paceText=(pace==EMPTY_VALUE ? "n/a" : StringFormat("%+.2f%% %s",pace*100,per));
   string  posText=(g_live==EMPTY_VALUE ? "n/a" : StringFormat("%+.2f deviations",g_live));
//--- size the card to its widest row
   int headW=TextWide(bars,FONT_BOLD,SIZE_BIG)+18+TextWide(grade,FONT_BOLD,SIZE_BIG);
   int rowW=TextWide("Price from mid",FONT_NAME,SIZE_TEXT)+18+
            MathMax(TextWide(paceText,FONT_BOLD,SIZE_TEXT),TextWide(posText,FONT_BOLD,SIZE_TEXT));
   int innerW=MathMax(WINDOWS*COL_W+(WINDOWS-1)*COL_GAP,MathMax(headW,rowW));
   int colW=(innerW-(WINDOWS-1)*COL_GAP)/WINDOWS;
   int colsW=WINDOWS*colW+(WINDOWS-1)*COL_GAP;
   int colsX=CARD_PAD+(innerW-colsW)/2;
   int cardW=innerW+2*CARD_PAD;
   int capTop=BAND_H+8;
   int bigTop=capTop+12;
   int colsTop=bigTop+31;
   int axisTop=colsTop+COL_H+3;
   int ruleTop=axisTop+17;
   int rowH=SIZE_TEXT+9;
   int rowTop=ruleTop+6;
   int cardH=rowTop+2*rowH+CARD_PAD-3;
   PutTile(TAG+"C",0,0,cardW,cardH,cardW,cardH,Faded(ink,3),Faded(ink,22));
   PutTile(TAG+"B",0,0,cardW,BAND_H,cardW,cardH,tint,tint);
   PutWord(TAG+"T0",CARD_PAD,BAND_H/2,cardW,cardH,trend,Readable(tint),FONT_BOLD,SIZE_TEXT,ANCHOR_LEFT);
   PutWord(TAG+"T1",cardW-CARD_PAD,BAND_H/2,cardW,cardH,arrow,Readable(tint),FONT_BOLD,SIZE_TEXT,
           ANCHOR_RIGHT);
   PutWord(TAG+"H0",CARD_PAD,capTop,cardW,cardH,"BEST WINDOW",dim,FONT_NAME,SIZE_SMALL,ANCHOR_LEFT_UPPER);
   PutWord(TAG+"H1",cardW-CARD_PAD,capTop,cardW,cardH,fit,dim,FONT_NAME,SIZE_SMALL,ANCHOR_RIGHT_UPPER);
   PutWord(TAG+"H2",CARD_PAD,bigTop,cardW,cardH,bars,ink,FONT_BOLD,SIZE_BIG,ANCHOR_LEFT_UPPER);
   PutWord(TAG+"H3",cardW-CARD_PAD,bigTop,cardW,cardH,grade,tint,FONT_BOLD,SIZE_BIG,ANCHOR_RIGHT_UPPER);
//--- one column per window, scaled between the weakest and the best fit
   double lo=1,hi=0;
   for(int k=0; k<WINDOWS; k++)
      if(g_fits[k].ok)
        {
         lo=MathMin(lo,g_fits[k].fit);
         hi=MathMax(hi,g_fits[k].fit);
        }
   double base=lo-0.25*(hi-lo);
   for(int k=0; k<WINDOWS; k++)
     {
      int h=1;
      if(g_fits[k].ok)
         h=(hi-base>1e-12) ? 3+(int)MathRound((COL_H-3)*(g_fits[k].fit-base)/(hi-base)) : COL_H;
      int   x=colsX+k*(colW+COL_GAP);
      color c=(k==g_best) ? tint : Faded(ink,20);
      PutTile(TAG+"K"+IntegerToString(k),x,colsTop+COL_H-h,colW,h,cardW,cardH,c,c);
     }
//--- axis: first and last window, and the winner under its column when it fits between them
   string first=IntegerToString(WindowBars(longSet,0));
   string last=IntegerToString(WindowBars(longSet,WINDOWS-1));
   int    mid=colsX+g_best*(colW+COL_GAP)+colW/2;
   string won=IntegerToString(f.bars);
   int    half=TextWide(won,FONT_BOLD,SIZE_SMALL)/2;
   bool   room=(mid-half>colsX+TextWide(first,FONT_NAME,SIZE_SMALL)+4 &&
                mid+half<colsX+colsW-TextWide(last,FONT_NAME,SIZE_SMALL)-4);
   PutWord(TAG+"A0",colsX,axisTop,cardW,cardH,first,dim,FONT_NAME,SIZE_SMALL,ANCHOR_LEFT_UPPER);
   PutWord(TAG+"A1",colsX+colsW,axisTop,cardW,cardH,last,dim,FONT_NAME,SIZE_SMALL,ANCHOR_RIGHT_UPPER);
   if(room)
      PutWord(TAG+"A2",mid,axisTop,cardW,cardH,won,tint,FONT_BOLD,SIZE_SMALL,ANCHOR_UPPER);
   PutTile(TAG+"R",CARD_PAD,ruleTop,innerW,1,cardW,cardH,Faded(ink,14),Faded(ink,14));
   PutWord(TAG+"C1",CARD_PAD,rowTop,cardW,cardH,"Trend pace",dim,FONT_NAME,SIZE_TEXT,ANCHOR_LEFT_UPPER);
   PutWord(TAG+"C2",cardW-CARD_PAD,rowTop,cardW,cardH,paceText,ink,FONT_BOLD,SIZE_TEXT,ANCHOR_RIGHT_UPPER);
   PutWord(TAG+"C3",CARD_PAD,rowTop+rowH,cardW,cardH,"Price from mid",dim,FONT_NAME,SIZE_TEXT,
           ANCHOR_LEFT_UPPER);
   PutWord(TAG+"C4",cardW-CARD_PAD,rowTop+rowH,cardW,cardH,posText,ink,FONT_BOLD,SIZE_TEXT,
           ANCHOR_RIGHT_UPPER);
  }

//+------------------------------------------------------------------+
//| Redraws the objects and removes stale ones                       |
//+------------------------------------------------------------------+
void Render(void)
  {
   string before[];
   ArrayCopy(before,g_drawn);
   ArrayResize(g_drawn,0,64);
   g_paper=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
   g_scale=ChartGetInteger(0,CHART_SCALE);
   PaintColors();
   DrawProjection();
   DrawCard();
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
//| Empties every buffer from a bar on                               |
//+------------------------------------------------------------------+
void ClearFrom(const int from,const int total)
  {
   for(int i=MathMax(0,from); i<total; i++)
     {
      g_zoneHiTop[i]=EMPTY_VALUE;
      g_zoneHiBot[i]=EMPTY_VALUE;
      g_zoneInTop[i]=EMPTY_VALUE;
      g_zoneInBot[i]=EMPTY_VALUE;
      g_zoneLoTop[i]=EMPTY_VALUE;
      g_zoneLoBot[i]=EMPTY_VALUE;
      g_upper[i]=EMPTY_VALUE;
      g_mid[i]=EMPTY_VALUE;
      g_lower[i]=EMPTY_VALUE;
      g_position[i]=EMPTY_VALUE;
      g_window[i]=EMPTY_VALUE;
      g_signed[i]=EMPTY_VALUE;
     }
  }

//+------------------------------------------------------------------+
//| Fills the buffers from the fit of the closed bars                |
//+------------------------------------------------------------------+
void FillBuffers(const int total)
  {
   if(g_best<0)
     {
      ClearFrom(0,total);
      g_painted=-1;
      return;
     }
   LineFit f=g_fits[g_best];
   int     from=g_painted;
   PaintCurve(f,InpWidth,g_newest,total,g_upper,g_zoneHiBot,g_mid,g_zoneLoTop,g_lower,g_painted);
   int first=g_painted;
   for(int i=MathMax(0,from); i<first; i++)
     {
      g_zoneHiTop[i]=EMPTY_VALUE;
      g_zoneInTop[i]=EMPTY_VALUE;
      g_zoneInBot[i]=EMPTY_VALUE;
      g_zoneLoBot[i]=EMPTY_VALUE;
      g_position[i]=EMPTY_VALUE;
      g_window[i]=EMPTY_VALUE;
      g_signed[i]=EMPTY_VALUE;
     }
   for(int i=first; i<total; i++)
     {
      g_zoneHiTop[i]=g_upper[i];
      g_zoneInTop[i]=g_zoneHiBot[i];
      g_zoneInBot[i]=g_zoneLoTop[i];
      g_zoneLoBot[i]=g_lower[i];
      g_position[i]=(i<=g_newest) ? Position(f,g_doneLogs[i],i-g_newest) : EMPTY_VALUE;
      g_window[i]=(i>=g_newest) ? f.bars : EMPTY_VALUE;
      g_signed[i]=(i>=g_newest) ? SignedFit(f) : EMPTY_VALUE;
     }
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
//| Indicator initialization: binds the buffers                      |
//+------------------------------------------------------------------+
int OnInit(void)
  {
   if(InpWidth<=0)
     {
      Print("Channel width must be above zero");
      return(INIT_PARAMETERS_INCORRECT);
     }
   SetIndexBuffer(0,g_zoneHiTop,INDICATOR_DATA);
   SetIndexBuffer(1,g_zoneHiBot,INDICATOR_DATA);
   SetIndexBuffer(2,g_zoneInTop,INDICATOR_DATA);
   SetIndexBuffer(3,g_zoneInBot,INDICATOR_DATA);
   SetIndexBuffer(4,g_zoneLoTop,INDICATOR_DATA);
   SetIndexBuffer(5,g_zoneLoBot,INDICATOR_DATA);
   SetIndexBuffer(6,g_upper,INDICATOR_DATA);
   SetIndexBuffer(7,g_mid,INDICATOR_DATA);
   SetIndexBuffer(8,g_lower,INDICATOR_DATA);
   SetIndexBuffer(9,g_position,INDICATOR_DATA);
   SetIndexBuffer(10,g_window,INDICATOR_DATA);
   SetIndexBuffer(11,g_signed,INDICATOR_DATA);
   for(int p=0; p<9; p++)
      PlotIndexSetDouble(p,PLOT_EMPTY_VALUE,EMPTY_VALUE);
//--- the zones repeat the line values: keep them out of the Data Window
   for(int p=0; p<3; p++)
      PlotIndexSetInteger(p,PLOT_SHOW_DATA,false);
   IndicatorSetString(INDICATOR_SHORTNAME,"Exponential Trend Channel Indicator");
   IndicatorSetInteger(INDICATOR_DIGITS,MathMax(_Digits,3));
   g_doneBars=0;
   g_doneTime=0;
   g_best=-1;
   g_newest=-1;
   g_painted=-1;
   g_live=EMPTY_VALUE;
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
//| Chart events: a new background recolors the zones and the card;  |
//| a new zoom resizes the projection dashes                         |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(id==CHARTEVENT_CHART_CHANGE && g_newest>=0 &&
      ((color)ChartGetInteger(0,CHART_COLOR_BACKGROUND)!=g_paper ||
       ChartGetInteger(0,CHART_SCALE)!=g_scale))
      Render();
  }

//+------------------------------------------------------------------+
//| Indicator iteration: the fit is made once per closed bar; the    |
//| live price is only measured against it                           |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
                const double &open[],const double &high[],const double &low[],
                const double &close[],const long &tick_volume[],const long &volume[],
                const int &spread[])
  {
   if(rates_total<2)
      return(0);
   int closed=rates_total-1;
//--- history changed or first run: rebuild the closed-bar logs
   if(prev_calculated==0 || g_doneBars>closed || (g_doneBars>0 && time[g_doneBars-1]!=g_doneTime))
     {
      g_doneBars=0;
      g_painted=-1;
      ClearFrom(0,rates_total);
     }
   bool fresh=(g_doneBars<closed);
   ArrayResize(g_doneLogs,closed,256);
   for(int i=g_doneBars; i<closed; i++)
      g_doneLogs[i]=LogOf(BarPrice(i,open,high,low,close));
   g_doneBars=closed;
   g_doneTime=time[closed-1];
   g_openTime=time[closed];
//--- confirmed state: refit only when a bar closes
   if(fresh)
     {
      g_newest=closed-1;
      g_best=ScanWindows(g_doneLogs,g_newest,InpWindows==WINDOWS_LONG,g_fits);
      g_span=(g_best>=0) ? (long)(time[g_newest]-time[g_newest-g_fits[g_best].bars+1]) : 0;
      if(prev_calculated>0 && rates_total>prev_calculated)
         ClearFrom(prev_calculated-1,rates_total);
      FillBuffers(rates_total);
     }
//--- the bar in progress is measured against the confirmed fit, never fitted
   g_live=EMPTY_VALUE;
   if(g_best>=0)
     {
      g_live=Position(g_fits[g_best],LogOf(BarPrice(closed,open,high,low,close)),1);
      g_position[closed]=g_live;
     }
   Render();
   return(rates_total);
  }
//+------------------------------------------------------------------+

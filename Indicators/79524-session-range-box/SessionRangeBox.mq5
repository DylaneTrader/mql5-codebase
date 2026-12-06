//+------------------------------------------------------------------+
//| SessionRangeBox.mq5                                              |
//| Session Range Box                                                |
//| Copyright 2026, Golden Sniper XAU                                |
//+------------------------------------------------------------------+
#property copyright   "Golden Sniper XAU"
#property version     "1.00"
#property description "Draws Asian, London and New York session ranges as boxes."
#property description "High and low lines, range size and session labels are shown on the chart."
#property description "An optional box marks the London / New York overlap."
#property description "This indicator does not place orders."
#property indicator_chart_window
#property indicator_plots   1
#property indicator_buffers 1
#property indicator_type1   DRAW_NONE
#property indicator_label1  "SRB"
//+------------------------------------------------------------------+
//| Defines                                                          |
//+------------------------------------------------------------------+
#define SRB_PREFIX  "SRB_"
#define SRB_SESSIONS 4
//+------------------------------------------------------------------+
//| Input parameters                                                 |
//+------------------------------------------------------------------+
input group "Time"
input bool InpUseGmt        = true; // true = session hours are GMT, false = broker server time
input int  InpDays          = 5;    // Number of past calendar days to draw (including today)

input group "Asian session"
input bool InpAsiaOn        = true; // Show the Asian session
input int  InpAsiaStartHour = 0;    // Start hour
input int  InpAsiaStartMin  = 0;    // Start minute
input int  InpAsiaEndHour   = 9;    // End hour
input int  InpAsiaEndMin    = 0;    // End minute
input color InpAsiaBox      = C'56,44,20';    // Box fill
input color InpAsiaLine     = C'201,168,74';  // High / low line

input group "London session"
input bool InpLondonOn        = true; // Show the London session
input int  InpLondonStartHour = 7;    // Start hour
input int  InpLondonStartMin  = 0;    // Start minute
input int  InpLondonEndHour   = 16;   // End hour
input int  InpLondonEndMin    = 0;    // End minute
input color InpLondonBox      = C'20,36,56';    // Box fill
input color InpLondonLine     = C'110,160,210'; // High / low line

input group "New York session"
input bool InpNyOn        = true; // Show the New York session
input int  InpNyStartHour = 12;   // Start hour
input int  InpNyStartMin  = 0;    // Start minute
input int  InpNyEndHour   = 21;   // End hour
input int  InpNyEndMin    = 0;    // End minute
input color InpNyBox      = C'16,48,40';    // Box fill
input color InpNyLine     = C'80,180,150';  // High / low line

input group "London / New York overlap"
input bool  InpOverlapOn  = true;           // Show the London / New York overlap box
input color InpOverlapBox = C'52,32,16';    // Box fill
input color InpOverlapLine= C'210,140,80';  // High / low line

input group "Display"
input bool  InpShowBox      = true;  // Fill the session rectangle
input bool  InpShowLines    = true;  // Draw high and low lines
input bool  InpShowMid      = false; // Draw the mid line of the range
input bool  InpShowLabels   = true;  // Show range labels on the boxes
input bool  InpShowPanel    = true;  // Show today's ranges in a corner panel
input int   InpCorner       = 0;     // Panel corner: 0 left-upper, 1 left-lower, 2 right-upper, 3 right-lower
input int   InpOffsetX      = 12;    // Panel X offset, pixels
input int   InpOffsetY      = 20;    // Panel Y offset, pixels
input int   InpFontSize     = 9;     // Font size
input color InpColorBack    = C'18,22,28';    // Panel background
input color InpColorBorder  = C'196,160,64';  // Panel border
input color InpColorTitle   = C'232,214,160'; // Title color
input color InpColorLabel   = C'180,186,194'; // Label color
input color InpColorValue   = clrWhite;       // Value color
//+------------------------------------------------------------------+
//| Session working data                                             |
//+------------------------------------------------------------------+
struct SrbSession
  {
   string name;
   string tag;
   bool   enabled;
   int    start_min;
   int    end_min;
   color  box_clr;
   color  line_clr;
  };
//+------------------------------------------------------------------+
//| One drawn range                                                  |
//+------------------------------------------------------------------+
struct SrbRange
  {
   bool     valid;
   bool     live;
   datetime t_from;
   datetime t_to;
   datetime t_end_plan;
   double   high;
   double   low;
  };
//+------------------------------------------------------------------+
//| Globals                                                          |
//+------------------------------------------------------------------+
SrbSession g_sess[SRB_SESSIONS];
SrbRange   g_today[SRB_SESSIONS];
int        g_digits=2;
int        g_last_bars=-1;
datetime   g_last_time=0;
double     g_last_high=0.0;
double     g_last_low=0.0;
int        g_gmt_offset=0;
datetime   g_panel_day=0;
double     g_dummy[];
int        g_vis_first=-1;
int        g_vis_bars=-1;
int        g_vis_w=0;
int        g_vis_h=0;
//+------------------------------------------------------------------+
//| Queued session label (placed after all boxes are drawn)          |
//+------------------------------------------------------------------+
#define SRB_MAX_LABELS 96
struct SrbChartLabel
  {
   string   name;
   string   text;
   string   tag;
   datetime t_from;
   datetime t_to;
   double   high;
   double   low;
   color    clr;
  };
SrbChartLabel g_clabels[SRB_MAX_LABELS];
int           g_nclabels=0;
//+------------------------------------------------------------------+
//| Minutes from midnight, clamped                                   |
//+------------------------------------------------------------------+
int PackMinutes(const int hour,const int minute)
  {
   int h=hour;
   int m=minute;
   if(h<0)
      h=0;
   if(h>23)
      h=23;
   if(m<0)
      m=0;
   if(m>59)
      m=59;
   return(h*60+m);
  }
//+------------------------------------------------------------------+
//| Broker server offset from GMT, rounded to a whole minute         |
//+------------------------------------------------------------------+
int ServerGmtOffsetSec()
  {
   const int raw=(int)(TimeTradeServer()-TimeGMT());
   return((raw/60)*60);
  }
//+------------------------------------------------------------------+
//| Convert a base-clock time to broker server time                  |
//+------------------------------------------------------------------+
datetime ToServer(const datetime base_time)
  {
   if(InpUseGmt)
      return((datetime)((long)base_time+(long)g_gmt_offset));
   return(base_time);
  }
//+------------------------------------------------------------------+
//| Convert broker server time to the base clock                     |
//+------------------------------------------------------------------+
datetime ToBase(const datetime server_time)
  {
   if(InpUseGmt)
      return((datetime)((long)server_time-(long)g_gmt_offset));
   return(server_time);
  }
//+------------------------------------------------------------------+
//| Start of the calendar day                                        |
//+------------------------------------------------------------------+
datetime DayStart(const datetime t)
  {
   MqlDateTime dt;
   TimeToStruct(t,dt);
   dt.hour=0;
   dt.min=0;
   dt.sec=0;
   return(StructToTime(dt));
  }
//+------------------------------------------------------------------+
//| Planned start and end of a session that begins on day_start      |
//+------------------------------------------------------------------+
void SessionWindow(const datetime day_start,const SrbSession &sess,
                   datetime &t_from,datetime &t_to)
  {
   const datetime start_base=day_start+(datetime)(sess.start_min*60);
   datetime end_base=day_start+(datetime)(sess.end_min*60);
   if(sess.end_min<=sess.start_min)
      end_base+=PeriodSeconds(PERIOD_D1);
   t_from=ToServer(start_base);
   t_to=ToServer(end_base);
  }
//+------------------------------------------------------------------+
//| Build the session table from inputs                              |
//+------------------------------------------------------------------+
void BuildSessionTable()
  {
   g_sess[0].name="Asia";
   g_sess[0].tag="A";
   g_sess[0].enabled=InpAsiaOn;
   g_sess[0].start_min=PackMinutes(InpAsiaStartHour,InpAsiaStartMin);
   g_sess[0].end_min=PackMinutes(InpAsiaEndHour,InpAsiaEndMin);
   g_sess[0].box_clr=InpAsiaBox;
   g_sess[0].line_clr=InpAsiaLine;

   g_sess[1].name="London";
   g_sess[1].tag="L";
   g_sess[1].enabled=InpLondonOn;
   g_sess[1].start_min=PackMinutes(InpLondonStartHour,InpLondonStartMin);
   g_sess[1].end_min=PackMinutes(InpLondonEndHour,InpLondonEndMin);
   g_sess[1].box_clr=InpLondonBox;
   g_sess[1].line_clr=InpLondonLine;

   g_sess[2].name="New York";
   g_sess[2].tag="N";
   g_sess[2].enabled=InpNyOn;
   g_sess[2].start_min=PackMinutes(InpNyStartHour,InpNyStartMin);
   g_sess[2].end_min=PackMinutes(InpNyEndHour,InpNyEndMin);
   g_sess[2].box_clr=InpNyBox;
   g_sess[2].line_clr=InpNyLine;

   g_sess[3].name="Overlap";
   g_sess[3].tag="O";
   g_sess[3].enabled=InpOverlapOn && InpLondonOn && InpNyOn;
   g_sess[3].box_clr=InpOverlapBox;
   g_sess[3].line_clr=InpOverlapLine;
//--- overlap is the intersection of London and New York, in the same clock
   const int ls=g_sess[1].start_min;
   const int le=(g_sess[1].end_min<=g_sess[1].start_min ? g_sess[1].end_min+1440 : g_sess[1].end_min);
   const int ns=g_sess[2].start_min;
   const int ne=(g_sess[2].end_min<=g_sess[2].start_min ? g_sess[2].end_min+1440 : g_sess[2].end_min);
   int os=(ls>ns ? ls : ns);
   int oe=(le<ne ? le : ne);
   if(oe<=os)
     {
      g_sess[3].enabled=false;
      g_sess[3].start_min=0;
      g_sess[3].end_min=0;
     }
   else
     {
      g_sess[3].start_min=os%1440;
      g_sess[3].end_min=oe%1440;
     }
  }
//+------------------------------------------------------------------+
//| Scan bars in [t_from, t_to) and fill a range                     |
//+------------------------------------------------------------------+
SrbRange ScanRange(const datetime t_from,const datetime t_to_plan,
                   const datetime now_srv,const int rates_total,
                   const datetime &time[],const double &high[],const double &low[])
  {
   SrbRange r;
   r.valid=false;
   r.live=(now_srv>=t_from && now_srv<t_to_plan);
   r.t_from=t_from;
   r.t_to=(r.live ? now_srv : t_to_plan);
   r.t_end_plan=t_to_plan;
   r.high=-DBL_MAX;
   r.low=DBL_MAX;

   if(rates_total<=0 || t_to_plan<=t_from)
      return(r);

   int lo=0;
   int hi=rates_total-1;
   int start=rates_total;
   while(lo<=hi)
     {
      const int mid=lo+(hi-lo)/2;
      if(time[mid]>=t_from)
        {
         start=mid;
         hi=mid-1;
        }
      else
         lo=mid+1;
     }

   for(int i=start;i<rates_total;i++)
     {
      if(time[i]>=t_to_plan)
         break;
      if(high[i]>r.high)
         r.high=high[i];
      if(low[i]<r.low)
         r.low=low[i];
      r.valid=true;
     }
//--- the box always starts at the session open and, while live, runs to the planned end
   r.t_from=t_from;
   if(r.live)
      r.t_to=t_to_plan;
   if(r.valid && r.high>=r.low)
      return(r);
   r.valid=false;
   return(r);
  }
//+------------------------------------------------------------------+
//| Delete all indicator objects                                     |
//+------------------------------------------------------------------+
void DeleteAll()
  {
   ObjectsDeleteAll(0,SRB_PREFIX);
  }
//+------------------------------------------------------------------+
//| Panel corner                                                     |
//+------------------------------------------------------------------+
ENUM_BASE_CORNER CornerFromInput()
  {
   switch(InpCorner)
     {
      case 1:  return(CORNER_LEFT_LOWER);
      case 2:  return(CORNER_RIGHT_UPPER);
      case 3:  return(CORNER_RIGHT_LOWER);
      default: return(CORNER_LEFT_UPPER);
     }
  }
//+------------------------------------------------------------------+
//| Create or update a label                                         |
//+------------------------------------------------------------------+
bool CreateLabel(const string name,const int x,const int y,const string text,
                 const color clr,const int font_size)
  {
   if(ObjectFind(0,name)<0)
     {
      if(!ObjectCreate(0,name,OBJ_LABEL,0,0,0))
         return(false);
      ObjectSetInteger(0,name,OBJPROP_CORNER,CornerFromInput());
      ObjectSetInteger(0,name,OBJPROP_ANCHOR,
                       (InpCorner==2 || InpCorner==3) ? ANCHOR_RIGHT_UPPER : ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,name,OBJPROP_BACK,false);
      ObjectSetString(0,name,OBJPROP_FONT,"Consolas");
     }
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,font_size);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clr);
   ObjectSetString(0,name,OBJPROP_TEXT,text);
   return(true);
  }
//+------------------------------------------------------------------+
//| Pixel width of a Consolas string (matches OBJ_LABEL font size)   |
//+------------------------------------------------------------------+
int TextPx(const string text,const int font_size)
  {
   // TextGetSize units differ across terminal builds (a *10 size made the
   // panel fill the chart; a pixel size made it narrower than the text).
   // Size the panel from a generous Consolas estimate instead.
   int cw=8;
   if(font_size<=8)
      cw=7;
   else
      if(font_size==10)
         cw=9;
      else
         if(font_size>=11)
            cw=font_size-1;
   return((int)StringLen(text)*cw+8);
  }
//+------------------------------------------------------------------+
//| Approximate text height in pixels                                |
//+------------------------------------------------------------------+
int TextPxH(const string text,const int font_size)
  {
   if(text=="")
      return(font_size+4);
   return(font_size+4);
  }
//+------------------------------------------------------------------+
//| Draw or update one chart object of a given type                  |
//+------------------------------------------------------------------+
bool EnsureObject(const string name,const ENUM_OBJECT type)
  {
   if(ObjectFind(0,name)<0)
     {
      if(!ObjectCreate(0,name,type,0,0,0))
         return(false);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,name,OBJPROP_RAY_LEFT,false);
      ObjectSetInteger(0,name,OBJPROP_RAY_RIGHT,false);
      ObjectSetInteger(0,name,OBJPROP_RAY,false);
     }
   return(true);
  }
//+------------------------------------------------------------------+
//| Place all queued session labels without overlap or clipping      |
//+------------------------------------------------------------------+
//| Place all queued session labels without overlap or clipping      |
//+------------------------------------------------------------------+
void PlaceChartLabels()
  {
   if(!InpShowLabels || g_nclabels<=0)
      return;

   const int first=(int)ChartGetInteger(0,CHART_FIRST_VISIBLE_BAR);
   const int vis=(int)ChartGetInteger(0,CHART_VISIBLE_BARS);
   const double pmin=ChartGetDouble(0,CHART_PRICE_MIN,0);
   const double pmax=ChartGetDouble(0,CHART_PRICE_MAX,0);
   datetime t_left=0,t_right=0;
   if(first>=0 && vis>0)
     {
      t_right=iTime(_Symbol,PERIOD_CURRENT,first);
      t_left=iTime(_Symbol,PERIOD_CURRENT,first+vis-1);
     }
   const bool have_vis=(t_left>0 && t_right>t_left);
   const bool have_pr=(pmax>pmin && pmax>0.0);
   const int ch=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS);
   const double pip_px=(have_pr && ch>40 ? (pmax-pmin)/(double)ch : 0.0);
   const double text_h=(pip_px>0.0 ? pip_px*(InpFontSize+12) : 0.0);

   for(int i=0;i<g_nclabels;i++)
     {
      const datetime t_from=g_clabels[i].t_from;
      const datetime t_to=g_clabels[i].t_to;
      if(have_vis && (t_to<=t_left || t_from>=t_right))
         continue;

      datetime t;
      double price;
      ENUM_ANCHOR_POINT anchor;
      // Fixed corners so neighbouring sessions never share an edge:
      // Asia and London at the top-left of their own box, New York at the
      // top-right, Overlap inside the box along the low (text hangs up).
      if(g_clabels[i].tag=="N")
        {
         t=t_to;
         price=g_clabels[i].high;
         anchor=ANCHOR_RIGHT_UPPER;
        }
      else
         if(g_clabels[i].tag=="O")
           {
            t=t_from;
            price=g_clabels[i].low;
            anchor=ANCHOR_LEFT_LOWER;
           }
         else
           {
            t=t_from;
            price=g_clabels[i].high;
            anchor=ANCHOR_LEFT_UPPER;
           }

      if(have_vis)
        {
         const datetime vis_a=(t_from>t_left ? t_from : t_left);
         const datetime vis_b=(t_to<t_right ? t_to : t_right);
         if(vis_b>vis_a)
           {
            if(t<vis_a)
               t=vis_a;
            if(t>vis_b)
               t=vis_b;
           }
        }

      // Do not drag labels of off-screen boxes into the visible window
      // (that stacked every caption on one price). Only lift a low-edge
      // label that would otherwise be clipped by the bottom of the chart.
      if(have_pr)
        {
         if(g_clabels[i].high<pmin || g_clabels[i].low>pmax)
            continue;
         if(anchor==ANCHOR_LEFT_LOWER || anchor==ANCHOR_RIGHT_LOWER)
           {
            if(text_h>0.0 && price<pmin+text_h)
               price=pmin+text_h;
           }
         else
           {
            if(price>pmax)
               continue;
           }
        }

      if(!EnsureObject(g_clabels[i].name,OBJ_TEXT))
         continue;
      ObjectSetInteger(0,g_clabels[i].name,OBJPROP_TIME,0,t);
      ObjectSetDouble(0,g_clabels[i].name,OBJPROP_PRICE,0,price);
      ObjectSetInteger(0,g_clabels[i].name,OBJPROP_ANCHOR,anchor);
      ObjectSetInteger(0,g_clabels[i].name,OBJPROP_COLOR,g_clabels[i].clr);
      ObjectSetInteger(0,g_clabels[i].name,OBJPROP_FONTSIZE,InpFontSize);
      ObjectSetString(0,g_clabels[i].name,OBJPROP_FONT,"Consolas");
      ObjectSetString(0,g_clabels[i].name,OBJPROP_TEXT,g_clabels[i].text);
      ObjectSetInteger(0,g_clabels[i].name,OBJPROP_BACK,false);
     }
  }
//+------------------------------------------------------------------+
//| Draw one session range                                           |
//+------------------------------------------------------------------+
void DrawRange(const SrbSession &sess,const int day_index,const SrbRange &r)
  {
   if(!sess.enabled || !r.valid)
      return;

   const string id=SRB_PREFIX+sess.tag+"_"+IntegerToString(day_index);
   const datetime t2=(r.t_to>r.t_from ? r.t_to : r.t_from+PeriodSeconds());

   if(InpShowBox)
     {
      const string box=id+"_box";
      if(EnsureObject(box,OBJ_RECTANGLE))
        {
         ObjectSetInteger(0,box,OBJPROP_TIME,0,r.t_from);
         ObjectSetInteger(0,box,OBJPROP_TIME,1,t2);
         ObjectSetDouble(0,box,OBJPROP_PRICE,0,r.high);
         ObjectSetDouble(0,box,OBJPROP_PRICE,1,r.low);
         ObjectSetInteger(0,box,OBJPROP_COLOR,sess.box_clr);
         ObjectSetInteger(0,box,OBJPROP_STYLE,STYLE_SOLID);
         ObjectSetInteger(0,box,OBJPROP_WIDTH,1);
         ObjectSetInteger(0,box,OBJPROP_FILL,true);
         ObjectSetInteger(0,box,OBJPROP_BACK,true);
        }
     }

   if(InpShowLines)
     {
      const string hi=id+"_hi";
      const string lo=id+"_lo";
      if(EnsureObject(hi,OBJ_TREND))
        {
         ObjectSetInteger(0,hi,OBJPROP_TIME,0,r.t_from);
         ObjectSetInteger(0,hi,OBJPROP_TIME,1,t2);
         ObjectSetDouble(0,hi,OBJPROP_PRICE,0,r.high);
         ObjectSetDouble(0,hi,OBJPROP_PRICE,1,r.high);
         ObjectSetInteger(0,hi,OBJPROP_COLOR,sess.line_clr);
         ObjectSetInteger(0,hi,OBJPROP_STYLE,STYLE_SOLID);
         ObjectSetInteger(0,hi,OBJPROP_WIDTH,2);
         ObjectSetInteger(0,hi,OBJPROP_RAY_RIGHT,false);
         ObjectSetInteger(0,hi,OBJPROP_BACK,false);
        }
      if(EnsureObject(lo,OBJ_TREND))
        {
         ObjectSetInteger(0,lo,OBJPROP_TIME,0,r.t_from);
         ObjectSetInteger(0,lo,OBJPROP_TIME,1,t2);
         ObjectSetDouble(0,lo,OBJPROP_PRICE,0,r.low);
         ObjectSetDouble(0,lo,OBJPROP_PRICE,1,r.low);
         ObjectSetInteger(0,lo,OBJPROP_COLOR,sess.line_clr);
         ObjectSetInteger(0,lo,OBJPROP_STYLE,STYLE_SOLID);
         ObjectSetInteger(0,lo,OBJPROP_WIDTH,2);
         ObjectSetInteger(0,lo,OBJPROP_RAY_RIGHT,false);
         ObjectSetInteger(0,lo,OBJPROP_BACK,false);
        }
     }

   if(InpShowMid)
     {
      const string mid=id+"_md";
      const double m=0.5*(r.high+r.low);
      if(EnsureObject(mid,OBJ_TREND))
        {
         ObjectSetInteger(0,mid,OBJPROP_TIME,0,r.t_from);
         ObjectSetInteger(0,mid,OBJPROP_TIME,1,t2);
         ObjectSetDouble(0,mid,OBJPROP_PRICE,0,m);
         ObjectSetDouble(0,mid,OBJPROP_PRICE,1,m);
         ObjectSetInteger(0,mid,OBJPROP_COLOR,sess.line_clr);
         ObjectSetInteger(0,mid,OBJPROP_STYLE,STYLE_DOT);
         ObjectSetInteger(0,mid,OBJPROP_WIDTH,1);
         ObjectSetInteger(0,mid,OBJPROP_RAY_RIGHT,false);
         ObjectSetInteger(0,mid,OBJPROP_BACK,false);
        }
     }

   if(InpShowLabels && g_nclabels<SRB_MAX_LABELS)
     {
      const double range=r.high-r.low;
      // Short chart caption for New York so neighbouring labels stay short
      const string cap=(sess.tag=="N" ? "NY" : sess.name);
      string text=cap+"  "+DoubleToString(range,g_digits);
      if(r.live)
         text+="  live";
      g_clabels[g_nclabels].name=id+"_lb";
      g_clabels[g_nclabels].text=text;
      g_clabels[g_nclabels].tag=sess.tag;
      g_clabels[g_nclabels].t_from=r.t_from;
      g_clabels[g_nclabels].t_to=t2;
      g_clabels[g_nclabels].high=r.high;
      g_clabels[g_nclabels].low=r.low;
      g_clabels[g_nclabels].clr=sess.line_clr;
      g_nclabels++;
     }
  }
//+------------------------------------------------------------------+
//| Today's ranges panel                                             |
//+------------------------------------------------------------------+
void DrawPanel()
  {
   if(!InpShowPanel)
      return;

   const int off_h=g_gmt_offset/3600;
   const int off_m=MathAbs((g_gmt_offset%3600)/60);
   string clock=InpUseGmt ? "GMT" : "server time";
   if(InpUseGmt)
     {
      const string sign=(g_gmt_offset>=0 ? "+" : "-");
      clock+="  (server GMT"+sign+IntegerToString((int)MathAbs((double)off_h));
      if(off_m>0)
         clock+=":"+StringFormat("%02d",off_m);
      clock+=")";
     }
   string day_txt="today";
   if(g_panel_day>0)
     {
      day_txt=TimeToString(g_panel_day,TIME_DATE);
      if(g_panel_day!=DayStart(ToBase(TimeCurrent()>0 ? TimeCurrent() : TimeTradeServer())))
         day_txt+="  (last session day)";
     }

   string row_lab[6];
   string row_val[6];
   color  row_clr[6];
   row_lab[0]="Day";
   row_val[0]=day_txt;
   row_clr[0]=InpColorValue;
   row_lab[1]="Clock";
   row_val[1]=clock;
   row_clr[1]=InpColorValue;
   for(int s=0;s<SRB_SESSIONS;s++)
     {
      row_lab[s+2]=g_sess[s].name;
      row_val[s+2]="off";
      row_clr[s+2]=InpColorLabel;
      if(g_sess[s].enabled)
        {
         if(g_today[s].valid)
           {
            const double rng=g_today[s].high-g_today[s].low;
            row_val[s+2]=DoubleToString(g_today[s].high,g_digits)+" / "+
                         DoubleToString(g_today[s].low,g_digits)+"   "+
                         DoubleToString(rng,g_digits);
            if(g_today[s].live)
               row_val[s+2]+="  live";
            row_clr[s+2]=g_sess[s].line_clr;
           }
         else
            row_val[s+2]="no bars yet";
        }
     }

   const string title="Session Range Box";
   const string foot="This indicator does not place orders.";
   const int pad=16;
   const int gap=16;
   const int rows=6;
   int label_w=0,value_w=0,line_h=InpFontSize+6;
   for(int i=0;i<rows;i++)
     {
      const int lw=TextPx(row_lab[i],InpFontSize);
      const int vw=TextPx(row_val[i],InpFontSize);
      if(lw>label_w)
         label_w=lw;
      if(vw>value_w)
         value_w=vw;
     }
   int inner=label_w+gap+value_w;
   const int title_w=TextPx(title,InpFontSize+1);
   const int foot_w=TextPx(foot,InpFontSize);
   if(title_w>inner)
      inner=title_w;
   if(foot_w>inner)
      inner=foot_w;
   int width=pad+inner+pad;
   if(width<360)
      width=360;
   const int height=12+(rows+3)*line_h;

   const string bg=SRB_PREFIX+"panel_bg";
   if(ObjectFind(0,bg)<0)
     {
      ObjectCreate(0,bg,OBJ_RECTANGLE_LABEL,0,0,0);
      ObjectSetInteger(0,bg,OBJPROP_CORNER,CornerFromInput());
      ObjectSetInteger(0,bg,OBJPROP_BGCOLOR,InpColorBack);
      ObjectSetInteger(0,bg,OBJPROP_BORDER_TYPE,BORDER_FLAT);
      ObjectSetInteger(0,bg,OBJPROP_COLOR,InpColorBorder);
      ObjectSetInteger(0,bg,OBJPROP_WIDTH,1);
      ObjectSetInteger(0,bg,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,bg,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,bg,OBJPROP_BACK,false);
      ObjectSetInteger(0,bg,OBJPROP_ZORDER,-1);
     }
   ObjectSetInteger(0,bg,OBJPROP_XDISTANCE,InpOffsetX);
   ObjectSetInteger(0,bg,OBJPROP_YDISTANCE,InpOffsetY);
   ObjectSetInteger(0,bg,OBJPROP_XSIZE,width);
   ObjectSetInteger(0,bg,OBJPROP_YSIZE,height);

   const bool right=(InpCorner==2 || InpCorner==3);
   int x_title,x_label,x_value;
   if(right)
     {
      x_title=InpOffsetX+pad;
      x_value=InpOffsetX+pad;
      x_label=InpOffsetX+pad+value_w+gap;
     }
   else
     {
      x_title=InpOffsetX+pad;
      x_label=InpOffsetX+pad;
      x_value=InpOffsetX+pad+label_w+gap;
     }
   CreateLabel(SRB_PREFIX+"panel_title",x_title,InpOffsetY+8,title,
               InpColorTitle,InpFontSize+1);

   for(int i=0;i<rows;i++)
     {
      const int y=InpOffsetY+10+(i+1)*line_h;
      CreateLabel(SRB_PREFIX+"panel_L"+IntegerToString(i),x_label,y,row_lab[i],InpColorLabel,InpFontSize);
      CreateLabel(SRB_PREFIX+"panel_V"+IntegerToString(i),x_value,y,row_val[i],row_clr[i],InpFontSize);
     }

   const int y_foot=InpOffsetY+10+(rows+2)*line_h;
   CreateLabel(SRB_PREFIX+"panel_foot",x_title,y_foot,foot,InpColorLabel,InpFontSize);
  }
//+------------------------------------------------------------------+
//| Rebuild boxes and the panel                                      |
//+------------------------------------------------------------------+
void Rebuild(const int rates_total,const datetime &time[],
             const double &high[],const double &low[])
  {
   g_gmt_offset=ServerGmtOffsetSec();
   const datetime now_srv=(TimeCurrent()>0 ? TimeCurrent() : TimeTradeServer());
   const datetime today_base=DayStart(ToBase(now_srv));
   const int days=(InpDays<1 ? 1 : (InpDays>20 ? 20 : InpDays));

   for(int s=0;s<SRB_SESSIONS;s++)
      g_today[s].valid=false;
   datetime panel_day=0;

   DeleteAll();
   g_nclabels=0;

   for(int d=0;d<days;d++)
     {
      const datetime day=today_base-(datetime)(d*PeriodSeconds(PERIOD_D1));
      bool any=false;
      for(int s=0;s<SRB_SESSIONS;s++)
        {
         if(!g_sess[s].enabled)
            continue;
         datetime t_from,t_to;
         SessionWindow(day,g_sess[s],t_from,t_to);
         if(t_from>=now_srv+PeriodSeconds())
            continue;
         const SrbRange r=ScanRange(t_from,t_to,now_srv,rates_total,time,high,low);
         if(r.valid)
            any=true;
         if(panel_day==0 && r.valid)
            g_today[s]=r;
         DrawRange(g_sess[s],d,r);
        }
      if(panel_day==0 && any)
         panel_day=day;
     }
   g_panel_day=panel_day;

   PlaceChartLabels();
   DrawPanel();
   ChartRedraw(0);
  }
//+------------------------------------------------------------------+
//| Validate a hour/minute pair                                      |
//+------------------------------------------------------------------+
bool ValidClock(const int hour,const int minute)
  {
   return(hour>=0 && hour<=23 && minute>=0 && minute<=59);
  }
//+------------------------------------------------------------------+
//| Indicator initialization                                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(!ValidClock(InpAsiaStartHour,InpAsiaStartMin) ||
      !ValidClock(InpAsiaEndHour,InpAsiaEndMin) ||
      !ValidClock(InpLondonStartHour,InpLondonStartMin) ||
      !ValidClock(InpLondonEndHour,InpLondonEndMin) ||
      !ValidClock(InpNyStartHour,InpNyStartMin) ||
      !ValidClock(InpNyEndHour,InpNyEndMin))
      return(INIT_PARAMETERS_INCORRECT);
   if(InpDays<1 || InpDays>20)
      return(INIT_PARAMETERS_INCORRECT);
   if(InpFontSize<7 || InpFontSize>16)
      return(INIT_PARAMETERS_INCORRECT);
   if(InpCorner<0 || InpCorner>3)
      return(INIT_PARAMETERS_INCORRECT);

   SetIndexBuffer(0,g_dummy,INDICATOR_DATA);
   ArraySetAsSeries(g_dummy,false);
   PlotIndexSetInteger(0,PLOT_DRAW_TYPE,DRAW_NONE);
   PlotIndexSetInteger(0,PLOT_SHOW_DATA,false);

   BuildSessionTable();
   g_digits=(int)SymbolInfoInteger(_Symbol,SYMBOL_DIGITS);
   if(g_digits<0)
      g_digits=2;
   IndicatorSetString(INDICATOR_SHORTNAME,"Session Range Box");
   g_last_bars=-1;
   g_last_time=0;
   EventSetTimer(1);
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Indicator deinitialization                                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   DeleteAll();
  }
//+------------------------------------------------------------------+
//| Rebuild from copied history (used when ticks are not arriving)   |
//+------------------------------------------------------------------+
bool RebuildFromHistory()
  {
   MqlRates rates[];
   const int n=CopyRates(_Symbol,_Period,0,20000,rates);
   if(n<2)
      return(false);
   ArraySetAsSeries(rates,true);

   datetime time[];
   double   high[];
   double   low[];
   ArrayResize(time,n);
   ArrayResize(high,n);
   ArrayResize(low,n);
   for(int i=0;i<n;i++)
     {
      const int src=n-1-i;
      time[i]=rates[src].time;
      high[i]=rates[src].high;
      low[i]=rates[src].low;
     }

   Rebuild(n,time,high,low);
   g_last_bars=n;
   g_last_time=(n>1 ? time[n-2] : time[n-1]);
   g_last_high=high[n-1];
   g_last_low=low[n-1];
   return(true);
  }
//+------------------------------------------------------------------+
//| Timer: first draw can happen when the market is closed           |
//+------------------------------------------------------------------+
void OnTimer()
  {
   const int bars=Bars(_Symbol,_Period);
   const int objects=ObjectsTotal(0,-1,-1);
   if(bars>=2 && (g_last_bars<2 || objects==0))
      RebuildFromHistory();
  }
//+------------------------------------------------------------------+
//| Indicator calculate                                              |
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
   if(rates_total<2)
      return(0);
   g_dummy[rates_total-1]=0.0;
//--- the remaining OnCalculate arrays are required by the signature
   if(prev_calculated<0 && open[0]==close[0] && tick_volume[0]==volume[0] && spread[0]<0)
      return(0);

   const datetime last_t=time[rates_total-1];
   const double last_h=high[rates_total-1];
   const double last_l=low[rates_total-1];
   const bool new_bar=(rates_total!=g_last_bars || (rates_total>1 && time[rates_total-2]!=g_last_time));
   const bool hi_lo_changed=(last_h!=g_last_high || last_l!=g_last_low);

   if(prev_calculated==0 || new_bar || hi_lo_changed)
     {
      Rebuild(rates_total,time,high,low);
      g_last_bars=rates_total;
      g_last_time=(rates_total>1 ? time[rates_total-2] : last_t);
      g_last_high=last_h;
      g_last_low=last_l;
     }
   return(rates_total);
  }
//+------------------------------------------------------------------+
//| Chart event                                                      |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(id!=CHARTEVENT_CHART_CHANGE || lparam<0 || dparam<0.0 || sparam=="~")
      return;
   const int first=(int)ChartGetInteger(0,CHART_FIRST_VISIBLE_BAR);
   const int vis=(int)ChartGetInteger(0,CHART_VISIBLE_BARS);
   const int cw=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS);
   const int ch=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS);
   if(first==g_vis_first && vis==g_vis_bars && cw==g_vis_w && ch==g_vis_h)
      return;
   g_vis_first=first;
   g_vis_bars=vis;
   g_vis_w=cw;
   g_vis_h=ch;
   RebuildFromHistory();
  }
//+------------------------------------------------------------------+

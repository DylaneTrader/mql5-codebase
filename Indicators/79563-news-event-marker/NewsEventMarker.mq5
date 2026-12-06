//+------------------------------------------------------------------+
//| NewsEventMarker.mq5                                              |
//| News Event Marker                                                |
//| Copyright 2026, Golden Sniper XAU                                |
//+------------------------------------------------------------------+
#property copyright   "Golden Sniper XAU"
#property version     "1.00"
#property description "Marks economic-calendar events on the chart with vertical lines,"
#property description "optional time windows and short labels. A corner panel lists"
#property description "recent and upcoming events, with actual and forecast values when"
#property description "the terminal has them. Uses the built-in MetaTrader 5 calendar."
#property description "This indicator does not place, modify or close orders."
#property indicator_chart_window
#property indicator_plots 0
//+------------------------------------------------------------------+
//| Defines                                                          |
//+------------------------------------------------------------------+
#define NEM_PREFIX   "NEM_"
#define NEM_MAX_EVT  256
#define NEM_MAX_CUR  16
//+------------------------------------------------------------------+
//| Panel position                                                   |
//+------------------------------------------------------------------+
enum ENUM_NEM_CORNER
  {
   NEM_LEFT_UPPER =0, // Left upper corner
   NEM_LEFT_LOWER =1, // Left lower corner
   NEM_RIGHT_UPPER=2, // Right upper corner
   NEM_RIGHT_LOWER=3  // Right lower corner
  };
//+------------------------------------------------------------------+
//| Input parameters                                                 |
//+------------------------------------------------------------------+
input group "Filters"
input string InpCurrencies = "";    // Currencies, comma separated (empty = auto from the symbol)
input bool   InpHigh       = true;  // Show high-impact events
input bool   InpMedium     = true;  // Show medium-impact events
input bool   InpLow        = false; // Show low-impact events
input bool   InpNoneImp    = false; // Show events with no importance set

input group "Horizon"
input int    InpPastDays   = 7;     // Past days to draw
input int    InpNextDays   = 7;     // Upcoming days to list and draw
input int    InpMaxChart   = 80;    // Maximum events drawn on the chart
input int    InpPanelNext  = 5;     // Upcoming rows in the panel
input int    InpPanelPast  = 4;     // Recent rows in the panel

input group "Display"
input bool   InpShowLines  = true;  // Draw a vertical line at the event time
input bool   InpShowLabels = true;  // Draw a short name above high-impact events
input bool   InpShowWindow = true;  // Shade a window around the event
input int    InpWindowMin  = 15;    // Window half-width, minutes
input bool   InpShowPanel  = true;  // Show the corner panel
input ENUM_NEM_CORNER InpCorner = NEM_LEFT_UPPER; // Panel corner
input int    InpOffsetX    = 12;    // Panel X offset, pixels
input int    InpOffsetY    = 24;    // Panel Y offset, pixels
input int    InpFontSize   = 9;     // Font size
input color  InpColorBack  = C'18,22,28';    // Panel background
input color  InpColorBorder= C'196,160,64';  // Panel border
input color  InpColorTitle = C'232,214,160'; // Title color
input color  InpColorHead  = C'180,186,194'; // Header color
input color  InpColorValue = clrWhite;       // Value color
input color  InpColorMuted = C'120,126,136'; // Footer and empty color
input color  InpColorHigh  = C'210,140,80';  // High-impact color
input color  InpColorMed   = C'110,160,210'; // Medium-impact color
input color  InpColorLow   = C'120,126,136'; // Low-impact color
input color  InpHighFill   = C'64,36,16';    // High-impact window fill
input color  InpMedFill    = C'16,32,52';    // Medium-impact window fill

input group "Alerts"
input int    InpAlertMin   = 0;     // Alert N minutes before an event (0 = off)
input bool   InpAlertPopup = true;  // Terminal alert window
input bool   InpAlertPush  = false; // Push notification (MetaQuotes ID)
//+------------------------------------------------------------------+
//| One calendar event                                               |
//+------------------------------------------------------------------+
struct NemEvent
  {
   datetime time;
   ulong    event_id;
   ulong    value_id;
   ENUM_CALENDAR_EVENT_IMPORTANCE importance;
   string   currency;
   string   name;
   string   country;
   int      digits;
   bool     has_actual;
   bool     has_forecast;
   bool     has_previous;
   double   actual;
   double   forecast;
   double   previous;
   bool     alerted;
  };
//+------------------------------------------------------------------+
//| Globals                                                          |
//+------------------------------------------------------------------+
NemEvent g_evt[NEM_MAX_EVT];
int      g_n=0;
string   g_cur[NEM_MAX_CUR];
int      g_ncur=0;
string   g_status="Loading calendar...";
datetime g_last_load=0;
datetime g_last_alert_scan=0;
int      g_digits=2;
int      g_last_vis_w=0;
int      g_last_vis_h=0;
//+------------------------------------------------------------------+
//| Importance word                                                  |
//+------------------------------------------------------------------+
string ImpText(const ENUM_CALENDAR_EVENT_IMPORTANCE imp)
  {
   if(imp==CALENDAR_IMPORTANCE_HIGH)
      return("High");
   if(imp==CALENDAR_IMPORTANCE_MODERATE)
      return("Med");
   if(imp==CALENDAR_IMPORTANCE_LOW)
      return("Low");
   return("-");
  }
//+------------------------------------------------------------------+
//| Importance color                                                 |
//+------------------------------------------------------------------+
color ImpColor(const ENUM_CALENDAR_EVENT_IMPORTANCE imp)
  {
   if(imp==CALENDAR_IMPORTANCE_HIGH)
      return(InpColorHigh);
   if(imp==CALENDAR_IMPORTANCE_MODERATE)
      return(InpColorMed);
   return(InpColorLow);
  }
//+------------------------------------------------------------------+
//| Window fill color                                                |
//+------------------------------------------------------------------+
color ImpFill(const ENUM_CALENDAR_EVENT_IMPORTANCE imp)
  {
   if(imp==CALENDAR_IMPORTANCE_HIGH)
      return(InpHighFill);
   return(InpMedFill);
  }
//+------------------------------------------------------------------+
//| True if this importance is enabled                               |
//+------------------------------------------------------------------+
bool ImpWanted(const ENUM_CALENDAR_EVENT_IMPORTANCE imp)
  {
   if(imp==CALENDAR_IMPORTANCE_HIGH)
      return(InpHigh);
   if(imp==CALENDAR_IMPORTANCE_MODERATE)
      return(InpMedium);
   if(imp==CALENDAR_IMPORTANCE_LOW)
      return(InpLow);
   return(InpNoneImp);
  }
//+------------------------------------------------------------------+
//| Approximate text width in pixels (Consolas estimate)             |
//+------------------------------------------------------------------+
int TextPx(const string text,const int font_size)
  {
   int cw=8;
   if(font_size<=8)
      cw=7;
   else
      if(font_size==10)
         cw=9;
      else
         if(font_size>=11)
            cw=font_size-1;
   return((int)StringLen(text)*cw+20);
  }
//+------------------------------------------------------------------+
ENUM_BASE_CORNER CornerFromInput()
  {
   if(InpCorner==NEM_LEFT_LOWER)
      return(CORNER_LEFT_LOWER);
   if(InpCorner==NEM_RIGHT_UPPER)
      return(CORNER_RIGHT_UPPER);
   if(InpCorner==NEM_RIGHT_LOWER)
      return(CORNER_RIGHT_LOWER);
   return(CORNER_LEFT_UPPER);
  }
//+------------------------------------------------------------------+
void DeletePrefix(const string prefix)
  {
   const int total=ObjectsTotal(0,-1,-1);
   for(int i=total-1;i>=0;i--)
     {
      const string name=ObjectName(0,i,-1,-1);
      if(StringFind(name,prefix)==0)
         ObjectDelete(0,name);
     }
  }
//+------------------------------------------------------------------+
void DeleteAll()
  {
   DeletePrefix(NEM_PREFIX);
  }
//+------------------------------------------------------------------+
void CreateLabel(const string name,const int x,const int y,const string text,
                 const color clr,const int font_size)
  {
   if(ObjectFind(0,name)<0)
     {
      ObjectCreate(0,name,OBJ_LABEL,0,0,0);
      ObjectSetInteger(0,name,OBJPROP_CORNER,CornerFromInput());
      ObjectSetInteger(0,name,OBJPROP_ANCHOR,ANCHOR_LEFT_UPPER);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,name,OBJPROP_BACK,false);
      ObjectSetString(0,name,OBJPROP_FONT,"Consolas");
     }
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,font_size);
   ObjectSetString(0,name,OBJPROP_TEXT,text);
  }
//+------------------------------------------------------------------+
//| Trim and uppercase a currency token                              |
//+------------------------------------------------------------------+
string NormCur(string s)
  {
   StringTrimLeft(s);
   StringTrimRight(s);
   StringToUpper(s);
   return(s);
  }
//+------------------------------------------------------------------+
bool IsKnownCurrency(const string s)
  {
   static const string known[]=
     {
      "USD","EUR","GBP","JPY","AUD","NZD","CAD","CHF",
      "CNY","HKD","SGD","NOK","SEK","MXN","ZAR","TRY",
      "PLN","HUF","CZK","DKK","INR","KRW","BRL","RUB"
     };
   const int n=ArraySize(known);
   for(int i=0;i<n;i++)
      if(s==known[i])
         return(true);
   return(false);
  }
//+------------------------------------------------------------------+
void AddCurrency(string s)
  {
   s=NormCur(s);
   if(StringLen(s)!=3 || !IsKnownCurrency(s))
      return;
   if(g_ncur>=NEM_MAX_CUR)
      return;
   for(int i=0;i<g_ncur;i++)
      if(g_cur[i]==s)
         return;
   g_cur[g_ncur]=s;
   g_ncur++;
  }
//+------------------------------------------------------------------+
//| Build the currency filter from the input or from the symbol      |
//+------------------------------------------------------------------+
void BuildCurrencies()
  {
   g_ncur=0;
   if(InpCurrencies!="")
     {
      string parts[];
      const int n=StringSplit(InpCurrencies,',',parts);
      for(int i=0;i<n;i++)
         AddCurrency(parts[i]);
     }
   if(g_ncur==0)
     {
      const string sym=_Symbol;
      const int len=StringLen(sym);
      for(int i=0;i<=len-3;i++)
         AddCurrency(StringSubstr(sym,i,3));
     }
   if(g_ncur==0)
      AddCurrency("USD");
  }
//+------------------------------------------------------------------+
string CurrencyListText()
  {
   string s="";
   for(int i=0;i<g_ncur;i++)
     {
      if(i>0)
         s+=",";
      s+=g_cur[i];
     }
   return(s);
  }
//+------------------------------------------------------------------+
//| Decode a calendar numeric field (LONG_MIN means "not set")       |
//+------------------------------------------------------------------+
bool DecodeValue(const long raw,double &out)
  {
   out=0.0;
   if(raw==LONG_MIN)
      return(false);
   out=(double)raw/1000000.0;
   return(true);
  }
//+------------------------------------------------------------------+
string FormatCalVal(const bool has,const double v,const int digits)
  {
   if(!has)
      return("-");
   int d=digits;
   if(d<0)
      d=0;
   if(d>5)
      d=5;
   return(DoubleToString(v,d));
  }
//+------------------------------------------------------------------+
//| Short weekday + date + time, server time                         |
//+------------------------------------------------------------------+
string WhenText(const datetime t)
  {
   static const string wd[7]={"Sun","Mon","Tue","Wed","Thu","Fri","Sat"};
   MqlDateTime dt;
   TimeToStruct(t,dt);
   const int w=dt.day_of_week;
   return(wd[(w>=0 && w<=6)?w:0]+" "+
          StringFormat("%02d.%02d %02d:%02d",dt.mon,dt.day,dt.hour,dt.min));
  }
//+------------------------------------------------------------------+
string AgoOrIn(const datetime t,const datetime now)
  {
   const long sec=(long)t-(long)now;
   const long a=(sec>=0 ? sec : -sec);
   int n;
   string unit;
   if(a<90)
     {
      n=(int)a;
      unit=" sec";
     }
   else
      if(a<7200)
        {
         n=(int)(a/60);
         unit=" min";
        }
      else
         if(a<172800)
           {
            n=(int)(a/3600);
            unit=" hr";
           }
         else
           {
            n=(int)(a/86400);
            unit=" day";
           }
   if(sec>=0)
      return("in "+IntegerToString(n)+unit);
   return(IntegerToString(n)+unit+" ago");
  }
//+------------------------------------------------------------------+
string ShortName(const string name,const int max_len)
  {
   if(StringLen(name)<=max_len)
      return(name);
   string s=StringSubstr(name,0,max_len-1);
   StringTrimRight(s);
   return(s+".");
  }
//+------------------------------------------------------------------+
int FindEvent(const ulong event_id,const datetime t)
  {
   for(int i=0;i<g_n;i++)
      if(g_evt[i].event_id==event_id && g_evt[i].time==t)
         return(i);
   return(-1);
  }
//+------------------------------------------------------------------+
void SortEvents()
  {
   for(int i=0;i<g_n;i++)
     {
      int best=i;
      for(int j=i+1;j<g_n;j++)
         if(g_evt[j].time<g_evt[best].time)
            best=j;
      if(best!=i)
        {
         NemEvent tmp=g_evt[i];
         g_evt[i]=g_evt[best];
         g_evt[best]=tmp;
        }
     }
  }
//+------------------------------------------------------------------+
//| Pull calendar values for one currency and append                 |
//+------------------------------------------------------------------+
void LoadCurrency(const string currency,const datetime from,const datetime to)
  {
   MqlCalendarValue values[];
   ResetLastError();
   const int got=CalendarValueHistory(values,from,to,NULL,currency);
   if(got<=0)
      return;
   for(int i=0;i<got;i++)
     {
      if(g_n>=NEM_MAX_EVT)
         break;
      MqlCalendarEvent ev;
      if(!CalendarEventById(values[i].event_id,ev))
         continue;
      if(!ImpWanted(ev.importance))
         continue;
      if(FindEvent(values[i].event_id,values[i].time)>=0)
         continue;
      NemEvent e;
      e.time=values[i].time;
      e.event_id=values[i].event_id;
      e.value_id=values[i].id;
      e.importance=ev.importance;
      e.currency=currency;
      e.name=ev.name;
      e.digits=(int)ev.digits;
      e.alerted=false;
      e.country="";
      MqlCalendarCountry co;
      if(CalendarCountryById(ev.country_id,co))
        {
         e.country=co.name;
         if(co.currency!="")
            e.currency=co.currency;
        }
      e.has_actual  =DecodeValue(values[i].actual_value,e.actual);
      e.has_forecast=DecodeValue(values[i].forecast_value,e.forecast);
      e.has_previous=DecodeValue(values[i].prev_value,e.previous);
      g_evt[g_n]=e;
      g_n++;
     }
  }
//+------------------------------------------------------------------+
int CalendarProbe(const datetime from,const datetime to)
  {
   MqlCalendarValue values[];
   ResetLastError();
   const int got=CalendarValueHistory(values,from,to,NULL,NULL);
   const int err=GetLastError();
   if(got>0)
      return(got);
   return(-err);
  }
//+------------------------------------------------------------------+
bool LoadEventsSafe()
  {
   BuildCurrencies();
   const datetime now=(TimeTradeServer()>0 ? TimeTradeServer() : TimeCurrent());
   const int past=MathMax(InpPastDays,0);
   const int next=MathMax(InpNextDays,0);
   const datetime from=now-(datetime)past*PeriodSeconds(PERIOD_D1);
   const datetime to  =now+(datetime)next*PeriodSeconds(PERIOD_D1)+PeriodSeconds(PERIOD_D1);

   const int old_n=g_n;
   datetime old_t[];
   ulong    old_id[];
   bool     old_al[];
   ArrayResize(old_t,old_n);
   ArrayResize(old_id,old_n);
   ArrayResize(old_al,old_n);
   for(int i=0;i<old_n;i++)
     {
      old_t[i]=g_evt[i].time;
      old_id[i]=g_evt[i].event_id;
      old_al[i]=g_evt[i].alerted;
     }

   g_n=0;
   for(int c=0;c<g_ncur;c++)
      LoadCurrency(g_cur[c],from,to);
   SortEvents();
   for(int i=0;i<g_n;i++)
     {
      for(int k=0;k<old_n;k++)
         if(old_id[k]==g_evt[i].event_id && old_t[k]==g_evt[i].time)
           {
            g_evt[i].alerted=old_al[k];
            break;
           }
     }
   g_last_load=now;
   if(g_n>0)
     {
      g_status=IntegerToString(g_n)+" events  "+CurrencyListText();
      return(true);
     }
   const int probe=CalendarProbe(from,to);
   if(probe==0)
      g_status="No calendar events in this window";
   else
      if(probe<0)
         g_status="Calendar not available (err "+IntegerToString(-probe)+")";
      else
         g_status="No events for "+CurrencyListText()+" (calendar has "+
                  IntegerToString(probe)+")";
   return(false);
  }
//+------------------------------------------------------------------+
//| Visible price used to place labels and windows                   |
//+------------------------------------------------------------------+
void VisiblePriceRange(double &pmin,double &pmax)
  {
   pmin=ChartGetDouble(0,CHART_PRICE_MIN,0);
   pmax=ChartGetDouble(0,CHART_PRICE_MAX,0);
   if(pmax<=pmin)
     {
      pmin=SymbolInfoDouble(_Symbol,SYMBOL_BID);
      pmax=pmin;
      if(pmax<=0.0)
        {
         double c[];
         ArraySetAsSeries(c,true);
         if(CopyClose(_Symbol,_Period,0,64,c)>0)
           {
            pmin=c[0];
            pmax=c[0];
           }
        }
      pmin-=100.0*_Point;
      pmax+=100.0*_Point;
     }
  }
//+------------------------------------------------------------------+
void DrawChartMarks()
  {
   DeletePrefix(NEM_PREFIX+"L_");
   DeletePrefix(NEM_PREFIX+"T_");
   DeletePrefix(NEM_PREFIX+"W_");

   if(g_n==0)
      return;

   double pmin,pmax;
   VisiblePriceRange(pmin,pmax);
   const double span=(pmax-pmin);
   const double y0=pmax-0.04*span;
   const double y_step=0.05*span;
   const int half=MathMax(InpWindowMin,0)*60;
   const int cap=(InpMaxChart<1 ? 1 : InpMaxChart);
   int drawn=0;
   datetime last_label=0;
   int stack=0;

   for(int i=0;i<g_n && drawn<cap;i++)
     {
      const string id=IntegerToString((int)(g_evt[i].event_id%100000000));
      const string tag=IntegerToString(i)+"_"+id;
      const color  clr=ImpColor(g_evt[i].importance);

      if(InpShowWindow && half>0 &&
         (g_evt[i].importance==CALENDAR_IMPORTANCE_HIGH ||
          g_evt[i].importance==CALENDAR_IMPORTANCE_MODERATE))
        {
         const string wn=NEM_PREFIX+"W_"+tag;
         const datetime t1=g_evt[i].time-(datetime)half;
         const datetime t2=g_evt[i].time+(datetime)half;
         if(ObjectCreate(0,wn,OBJ_RECTANGLE,0,t1,pmin,t2,pmax))
           {
            ObjectSetInteger(0,wn,OBJPROP_COLOR,clr);
            ObjectSetInteger(0,wn,OBJPROP_BGCOLOR,ImpFill(g_evt[i].importance));
            ObjectSetInteger(0,wn,OBJPROP_FILL,true);
            ObjectSetInteger(0,wn,OBJPROP_BACK,true);
            ObjectSetInteger(0,wn,OBJPROP_WIDTH,1);
            ObjectSetInteger(0,wn,OBJPROP_SELECTABLE,false);
            ObjectSetInteger(0,wn,OBJPROP_HIDDEN,true);
            ObjectSetInteger(0,wn,OBJPROP_RAY_LEFT,false);
            ObjectSetInteger(0,wn,OBJPROP_RAY_RIGHT,false);
           }
        }

      if(InpShowLines)
        {
         const string ln=NEM_PREFIX+"L_"+tag;
         if(ObjectCreate(0,ln,OBJ_VLINE,0,g_evt[i].time,0))
           {
            ObjectSetInteger(0,ln,OBJPROP_COLOR,clr);
            ObjectSetInteger(0,ln,OBJPROP_STYLE,
                             (g_evt[i].importance==CALENDAR_IMPORTANCE_HIGH ? STYLE_SOLID : STYLE_DOT));
            ObjectSetInteger(0,ln,OBJPROP_WIDTH,
                             (g_evt[i].importance==CALENDAR_IMPORTANCE_HIGH ? 1 : 1));
            ObjectSetInteger(0,ln,OBJPROP_BACK,true);
            ObjectSetInteger(0,ln,OBJPROP_SELECTABLE,false);
            ObjectSetInteger(0,ln,OBJPROP_HIDDEN,true);
            ObjectSetInteger(0,ln,OBJPROP_RAY,true);
           }
        }

      const bool label_this=InpShowLabels &&
                            (g_evt[i].importance==CALENDAR_IMPORTANCE_HIGH ||
                             (g_evt[i].importance==CALENDAR_IMPORTANCE_MODERATE && InpLow==false && g_n<=40));
      if(label_this)
        {
         if(last_label>0 && MathAbs((long)g_evt[i].time-(long)last_label)<PeriodSeconds(_Period)*2)
            stack++;
         else
            stack=0;
         last_label=g_evt[i].time;
         const string tn=NEM_PREFIX+"T_"+tag;
         const string txt=g_evt[i].currency+" "+ShortName(g_evt[i].name,22);
         const double yp=y0-stack*y_step;
         if(ObjectCreate(0,tn,OBJ_TEXT,0,g_evt[i].time,yp))
           {
            ObjectSetString(0,tn,OBJPROP_TEXT,txt);
            ObjectSetString(0,tn,OBJPROP_FONT,"Consolas");
            ObjectSetInteger(0,tn,OBJPROP_FONTSIZE,MathMax(InpFontSize-1,7));
            ObjectSetInteger(0,tn,OBJPROP_COLOR,clr);
            ObjectSetInteger(0,tn,OBJPROP_ANCHOR,ANCHOR_LEFT_LOWER);
            ObjectSetInteger(0,tn,OBJPROP_SELECTABLE,false);
            ObjectSetInteger(0,tn,OBJPROP_HIDDEN,true);
            ObjectSetInteger(0,tn,OBJPROP_BACK,false);
            ObjectSetDouble(0,tn,OBJPROP_ANGLE,90);
           }
        }
      drawn++;
     }
  }
//+------------------------------------------------------------------+
void DrawPanel()
  {
   if(!InpShowPanel)
     {
      DeletePrefix(NEM_PREFIX+"panel_");
      return;
     }

   const datetime now=(TimeTradeServer()>0 ? TimeTradeServer() : TimeCurrent());
   const int want_next=MathMax(InpPanelNext,0);
   const int want_past=MathMax(InpPanelPast,0);

   int next_idx[],past_idx[];
   ArrayResize(next_idx,MathMax(want_next,1));
   ArrayResize(past_idx,MathMax(want_past,1));
   int n_next=0,n_past=0;
   for(int i=0;i<g_n;i++)
     {
      if(g_evt[i].time>=now)
        {
         if(n_next<want_next)
            next_idx[n_next++]=i;
        }
     }
   for(int i=g_n-1;i>=0;i--)
     {
      if(g_evt[i].time<now)
        {
         if(n_past<want_past)
            past_idx[n_past++]=i;
        }
     }

   const int rows=1+1+n_next+1+1+n_past+1; // title, upcoming hdr, rows, recent hdr, rows, status, foot
   string line[];
   color  lclr[];
   ArrayResize(line,rows+4);
   ArrayResize(lclr,rows+4);
   int r=0;
   line[r]="News Event Marker";
   lclr[r]=InpColorTitle;
   r++;
   line[r]="Upcoming  "+CurrencyListText();
   lclr[r]=InpColorHead;
   r++;
   if(n_next==0)
     {
      line[r]="  (none in the next "+IntegerToString(MathMax(InpNextDays,0))+" days)";
      lclr[r]=InpColorMuted;
      r++;
     }
   for(int i=0;i<n_next;i++)
     {
      const int k=next_idx[i];
      line[r]=WhenText(g_evt[k].time)+"  "+ImpText(g_evt[k].importance)+"  "+
              g_evt[k].currency+"  "+ShortName(g_evt[k].name,24)+"  "+
              AgoOrIn(g_evt[k].time,now);
      lclr[r]=ImpColor(g_evt[k].importance);
      r++;
     }
   line[r]="Recent";
   lclr[r]=InpColorHead;
   r++;
   if(n_past==0)
     {
      line[r]="  (none in the past "+IntegerToString(MathMax(InpPastDays,0))+" days)";
      lclr[r]=InpColorMuted;
      r++;
     }
   for(int i=0;i<n_past;i++)
     {
      const int k=past_idx[i];
      string vals="";
      if(g_evt[k].has_actual || g_evt[k].has_forecast)
         vals="  A "+FormatCalVal(g_evt[k].has_actual,g_evt[k].actual,g_evt[k].digits)+
              "  F "+FormatCalVal(g_evt[k].has_forecast,g_evt[k].forecast,g_evt[k].digits);
      line[r]=WhenText(g_evt[k].time)+"  "+ImpText(g_evt[k].importance)+"  "+
              g_evt[k].currency+"  "+ShortName(g_evt[k].name,24)+vals;
      lclr[r]=ImpColor(g_evt[k].importance);
      r++;
     }
   line[r]=g_status;
   lclr[r]=InpColorHead;
   r++;
   line[r]="This indicator does not place orders.";
   lclr[r]=InpColorMuted;
   r++;

   const int pad=16;
   const int line_h=InpFontSize+6;
   int inner=0;
   for(int i=0;i<r;i++)
      inner=MathMax(inner,TextPx(line[i],(i==0 ? InpFontSize+1 : InpFontSize)));
   int width=pad+inner+pad+100;
   if(width<520)
      width=520;
   const int height=12+r*line_h+8;

   const string bg=NEM_PREFIX+"panel_bg";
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

   const int x0=InpOffsetX+pad;
   const int y0=InpOffsetY+8;
   // Remove leftover row labels if the row count shrank
   for(int i=0;i<40;i++)
     {
      const string nm=NEM_PREFIX+"panel_r"+IntegerToString(i);
      if(i>=r && ObjectFind(0,nm)>=0)
         ObjectDelete(0,nm);
     }
   for(int i=0;i<r;i++)
     {
      const int fs=(i==0 ? InpFontSize+1 : InpFontSize);
      CreateLabel(NEM_PREFIX+"panel_r"+IntegerToString(i),x0,y0+i*line_h,line[i],lclr[i],fs);
     }
  }
//+------------------------------------------------------------------+
void ScanAlerts()
  {
   if(InpAlertMin<=0)
      return;
   const datetime now=(TimeTradeServer()>0 ? TimeTradeServer() : TimeCurrent());
   const int lead=InpAlertMin*60;
   for(int i=0;i<g_n;i++)
     {
      if(g_evt[i].alerted)
         continue;
      if(g_evt[i].importance!=CALENDAR_IMPORTANCE_HIGH &&
         g_evt[i].importance!=CALENDAR_IMPORTANCE_MODERATE)
         continue;
      const long sec=(long)g_evt[i].time-(long)now;
      if(sec<=lead && sec>=0)
        {
         const string msg=_Symbol+" "+ImpText(g_evt[i].importance)+" "+
                          g_evt[i].currency+" "+g_evt[i].name+"  "+
                          AgoOrIn(g_evt[i].time,now);
         if(InpAlertPopup)
            Alert("News Event Marker: ",msg);
         if(InpAlertPush)
            SendNotification("News Event Marker: "+msg);
         g_evt[i].alerted=true;
        }
      if(sec<0)
         g_evt[i].alerted=true;
     }
   g_last_alert_scan=now;
  }
//+------------------------------------------------------------------+
void Rebuild(const bool reload)
  {
   if(reload || g_last_load==0)
      LoadEventsSafe();
   DrawChartMarks();
   DrawPanel();
   ChartRedraw(0);
  }
//+------------------------------------------------------------------+
int OnInit()
  {
   g_n=0;
   g_last_load=0;
   g_digits=(int)SymbolInfoInteger(_Symbol,SYMBOL_DIGITS);
   IndicatorSetString(INDICATOR_SHORTNAME,"News Event Marker");
   EventSetTimer(5);
   Rebuild(true);
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   DeleteAll();
  }
//+------------------------------------------------------------------+
void OnTimer()
  {
   const datetime now=(TimeTradeServer()>0 ? TimeTradeServer() : TimeCurrent());
   const bool reload=(g_last_load==0 || now>=g_last_load+60);
   if(reload)
      LoadEventsSafe();
   DrawChartMarks();
   DrawPanel();
   ScanAlerts();
   ChartRedraw(0);
  }
//+------------------------------------------------------------------+
void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(id==CHARTEVENT_CHART_CHANGE)
     {
      const int w=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS);
      const int h=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS);
      if(w!=g_last_vis_w || h!=g_last_vis_h)
        {
         g_last_vis_w=w;
         g_last_vis_h=h;
         DrawChartMarks();
         DrawPanel();
         ChartRedraw(0);
        }
     }
  }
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
   if(prev_calculated==0)
      Rebuild(g_last_load==0);
   return(rates_total);
  }
//+------------------------------------------------------------------+

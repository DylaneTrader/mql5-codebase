//+------------------------------------------------------------------+
//| MtfTrendDashboard.mq5                                            |
//| Multi-Timeframe Trend Dashboard                                  |
//| Copyright 2026, Golden Sniper XAU                                |
//+------------------------------------------------------------------+
#property copyright   "Golden Sniper XAU"
#property version     "1.00"
#property description "Shows the EMA trend of several timeframes in a corner panel."
#property description "A timeframe is UP when the close is above a rising EMA, DOWN when"
#property description "the close is below a falling EMA, and FLAT otherwise."
#property description "The chart-timeframe EMA can be plotted as a line."
#property description "This indicator does not place, modify or close orders."
#property indicator_chart_window
#property indicator_buffers 1
#property indicator_plots   1
#property indicator_type1   DRAW_LINE
#property indicator_color1  C'201,168,74'
#property indicator_style1  STYLE_SOLID
#property indicator_width1  1
#property indicator_label1  "EMA"
//+------------------------------------------------------------------+
//| Defines                                                          |
//+------------------------------------------------------------------+
#define MTD_PREFIX  "MTD_"
#define MTD_MAX_TF  6
//+------------------------------------------------------------------+
//| Panel position                                                   |
//+------------------------------------------------------------------+
enum ENUM_MTD_CORNER
  {
   MTD_LEFT_UPPER =0, // Left upper corner
   MTD_LEFT_LOWER =1, // Left lower corner
   MTD_RIGHT_UPPER=2, // Right upper corner
   MTD_RIGHT_LOWER=3  // Right lower corner
  };
//+------------------------------------------------------------------+
//| Trend state of one timeframe                                     |
//+------------------------------------------------------------------+
enum ENUM_MTD_STATE
  {
   MTD_NA  =0,
   MTD_FLAT=1,
   MTD_UP  =2,
   MTD_DOWN=3
  };
//+------------------------------------------------------------------+
//| Input parameters                                                 |
//+------------------------------------------------------------------+
input group "Timeframes"
input bool            InpUse1 = true;       // Use timeframe 1
input ENUM_TIMEFRAMES InpTf1  = PERIOD_M15; // Timeframe 1
input bool            InpUse2 = true;       // Use timeframe 2
input ENUM_TIMEFRAMES InpTf2  = PERIOD_H1;  // Timeframe 2
input bool            InpUse3 = true;       // Use timeframe 3
input ENUM_TIMEFRAMES InpTf3  = PERIOD_H4;  // Timeframe 3
input bool            InpUse4 = true;       // Use timeframe 4
input ENUM_TIMEFRAMES InpTf4  = PERIOD_D1;  // Timeframe 4
input bool            InpUse5 = true;       // Use timeframe 5
input ENUM_TIMEFRAMES InpTf5  = PERIOD_W1;  // Timeframe 5
input bool            InpUse6 = false;      // Use timeframe 6
input ENUM_TIMEFRAMES InpTf6  = PERIOD_MN1; // Timeframe 6

input group "Trend rule"
input int    InpEmaPeriod = 50;   // EMA period
input int    InpSlopeBars = 5;    // Bars used to measure the EMA slope
input int    InpAtrPeriod = 14;   // ATR period, used to judge a flat slope
input double InpFlatAtr   = 0.08; // Slope is flat if |EMA change| is below N x ATR
input int    InpMaxLook   = 300;  // Bars scanned to count how long the state has lasted

input group "Display"
input bool           InpShowEma   = true;           // Plot the EMA of the chart timeframe
input bool           InpShowPanel = true;           // Show the corner panel
input ENUM_MTD_CORNER InpCorner   = MTD_LEFT_UPPER; // Panel corner
input int            InpOffsetX   = 12;             // Panel X offset, pixels
input int            InpOffsetY   = 24;             // Panel Y offset, pixels
input int            InpFontSize  = 9;              // Font size
input color          InpColorBack   = C'18,22,28';    // Panel background
input color          InpColorBorder = C'196,160,64';  // Panel border
input color          InpColorTitle  = C'232,214,160'; // Title color
input color          InpColorHead   = C'180,186,194'; // Header and label color
input color          InpColorValue  = clrWhite;       // Value color
input color          InpColorUp     = C'80,180,150';  // UP color
input color          InpColorDown   = clrTomato;      // DOWN color
input color          InpColorFlat   = C'160,166,176'; // FLAT color
input color          InpColorMuted  = C'120,126,136'; // Footer and n/a color
//+------------------------------------------------------------------+
//| One timeframe slot                                               |
//+------------------------------------------------------------------+
struct MtdSlot
  {
   bool              use;
   ENUM_TIMEFRAMES   tf;
   int               ema_handle;
   int               atr_handle;
   ENUM_MTD_STATE    state;
   double            close_px;
   double            ema;
   double            atr;
   double            dist;
   double            dist_atr;
   int               bars_held;
   int               bars_got;
  };
//+------------------------------------------------------------------+
//| Globals                                                          |
//+------------------------------------------------------------------+
MtdSlot  g_slot[MTD_MAX_TF];
int      g_count=0;
int      g_chart_ema=INVALID_HANDLE;
int      g_ema_period=50;
int      g_slope_bars=5;
int      g_atr_period=14;
int      g_max_look=300;
double   g_flat_atr=0.08;
double   g_ema_buf[];
int      g_digits=2;
datetime g_last_bar=0;
int      g_last_vis_w=0;
int      g_last_vis_h=0;
//+------------------------------------------------------------------+
//| Short timeframe name                                             |
//+------------------------------------------------------------------+
string TfName(const ENUM_TIMEFRAMES tf)
  {
   switch(tf)
     {
      case PERIOD_CURRENT: return("CHART");
      case PERIOD_M1:  return("M1");
      case PERIOD_M2:  return("M2");
      case PERIOD_M3:  return("M3");
      case PERIOD_M4:  return("M4");
      case PERIOD_M5:  return("M5");
      case PERIOD_M6:  return("M6");
      case PERIOD_M10: return("M10");
      case PERIOD_M12: return("M12");
      case PERIOD_M15: return("M15");
      case PERIOD_M20: return("M20");
      case PERIOD_M30: return("M30");
      case PERIOD_H1:  return("H1");
      case PERIOD_H2:  return("H2");
      case PERIOD_H3:  return("H3");
      case PERIOD_H4:  return("H4");
      case PERIOD_H6:  return("H6");
      case PERIOD_H8:  return("H8");
      case PERIOD_H12: return("H12");
      case PERIOD_D1:  return("D1");
      case PERIOD_W1:  return("W1");
      case PERIOD_MN1: return("MN");
     }
   return(EnumToString(tf));
  }
//+------------------------------------------------------------------+
//| State word                                                       |
//+------------------------------------------------------------------+
string StateText(const ENUM_MTD_STATE st)
  {
   if(st==MTD_UP)
      return("UP");
   if(st==MTD_DOWN)
      return("DOWN");
   if(st==MTD_FLAT)
      return("FLAT");
   return("n/a");
  }
//+------------------------------------------------------------------+
//| State color                                                      |
//+------------------------------------------------------------------+
color StateColor(const ENUM_MTD_STATE st)
  {
   if(st==MTD_UP)
      return(InpColorUp);
   if(st==MTD_DOWN)
      return(InpColorDown);
   if(st==MTD_FLAT)
      return(InpColorFlat);
   return(InpColorMuted);
  }
//+------------------------------------------------------------------+
//| Signed price as text, with a leading + for positive values       |
//+------------------------------------------------------------------+
string SignedPrice(const double v)
  {
   const string s=DoubleToString(v,g_digits);
   if(v>0.0)
      return("+"+s);
   return(s);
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
   return((int)StringLen(text)*cw+8);
  }
//+------------------------------------------------------------------+
//| Chart corner from the input enum                                 |
//+------------------------------------------------------------------+
ENUM_BASE_CORNER CornerFromInput()
  {
   if(InpCorner==MTD_LEFT_LOWER)
      return(CORNER_LEFT_LOWER);
   if(InpCorner==MTD_RIGHT_UPPER)
      return(CORNER_RIGHT_UPPER);
   if(InpCorner==MTD_RIGHT_LOWER)
      return(CORNER_RIGHT_LOWER);
   return(CORNER_LEFT_UPPER);
  }
//+------------------------------------------------------------------+
//| True when the panel sits on a right corner                       |
//+------------------------------------------------------------------+
bool CornerIsRight()
  {
   return(InpCorner==MTD_RIGHT_UPPER || InpCorner==MTD_RIGHT_LOWER);
  }
//+------------------------------------------------------------------+
//| Delete every object that belongs to this indicator               |
//+------------------------------------------------------------------+
void DeleteAll()
  {
   const int total=ObjectsTotal(0,-1,-1);
   for(int i=total-1;i>=0;i--)
     {
      const string name=ObjectName(0,i,-1,-1);
      if(StringFind(name,MTD_PREFIX)==0)
         ObjectDelete(0,name);
     }
  }
//+------------------------------------------------------------------+
//| Draw or update a label                                           |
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
//| Classify one bar of a copied EMA series                          |
//+------------------------------------------------------------------+
ENUM_MTD_STATE Classify(const double close_px,const double ema_now,
                        const double ema_prev,const double atr)
  {
   if(ema_now==EMPTY_VALUE || ema_prev==EMPTY_VALUE || close_px==EMPTY_VALUE)
      return(MTD_NA);
   const double thr=((atr>0.0 && atr!=EMPTY_VALUE) ? InpFlatAtr*atr : 0.0);
   const double slope=ema_now-ema_prev;
   const bool rising =(slope>thr);
   const bool falling=(slope<-thr);
   const bool above  =(close_px>ema_now);
   const bool below  =(close_px<ema_now);
   if(rising && above)
      return(MTD_UP);
   if(falling && below)
      return(MTD_DOWN);
   return(MTD_FLAT);
  }
//+------------------------------------------------------------------+
//| Read one timeframe and fill its slot                             |
//+------------------------------------------------------------------+
void AssessSlot(MtdSlot &slot)
  {
   slot.state=MTD_NA;
   slot.close_px=0.0;
   slot.ema=0.0;
   slot.atr=0.0;
   slot.dist=0.0;
   slot.dist_atr=0.0;
   slot.bars_held=0;
   slot.bars_got=0;
   if(!slot.use)
      return;
   if(slot.ema_handle==INVALID_HANDLE)
      return;

   const int need=g_ema_period+g_slope_bars+g_max_look+5;
   double ema[];
   double atr[];
   double cls[];
   ArraySetAsSeries(ema,true);
   ArraySetAsSeries(atr,true);
   ArraySetAsSeries(cls,true);
   const int n_ema=CopyBuffer(slot.ema_handle,0,0,need,ema);
   const int n_cls=CopyClose(_Symbol,slot.tf,0,need,cls);
   int n_atr=0;
   if(slot.atr_handle!=INVALID_HANDLE)
      n_atr=CopyBuffer(slot.atr_handle,0,0,need,atr);
   slot.bars_got=n_ema;
   if(n_ema<g_ema_period+g_slope_bars+2 || n_cls<g_ema_period+g_slope_bars+2)
      return;
   if(ema[0]==EMPTY_VALUE || ema[g_slope_bars]==EMPTY_VALUE || cls[0]==EMPTY_VALUE)
      return;

   slot.close_px=cls[0];
   slot.ema=ema[0];
   slot.atr=(n_atr>0 && atr[0]!=EMPTY_VALUE ? atr[0] : 0.0);
   slot.dist=slot.close_px-slot.ema;
   slot.dist_atr=(slot.atr>0.0 ? slot.dist/slot.atr : 0.0);
   slot.state=Classify(cls[0],ema[0],ema[g_slope_bars],slot.atr);

   int held=1;
   const int last=MathMin(n_ema,n_cls)-g_slope_bars-1;
   const int cap=MathMin(last,g_max_look);
   for(int i=1;i<cap;i++)
     {
      const ENUM_MTD_STATE st=Classify(cls[i],ema[i],ema[i+g_slope_bars],
                                       (n_atr>i && atr[i]!=EMPTY_VALUE ? atr[i] : slot.atr));
      if(st!=slot.state || st==MTD_NA)
         break;
      held++;
     }
   slot.bars_held=held;
  }
//+------------------------------------------------------------------+
//| Refresh every enabled timeframe                                  |
//+------------------------------------------------------------------+
void AssessAll()
  {
   g_digits=(int)SymbolInfoInteger(_Symbol,SYMBOL_DIGITS);
   if(g_digits<0)
      g_digits=2;
   for(int i=0;i<g_count;i++)
      AssessSlot(g_slot[i]);
  }
//+------------------------------------------------------------------+
//| Build and draw the corner panel                                  |
//+------------------------------------------------------------------+
void DrawPanel()
  {
   if(!InpShowPanel)
     {
      DeleteAll();
      return;
     }

   const string title="MTF Trend Dashboard";
   const string rule="EMA("+IntegerToString(g_ema_period)+")  slope "+
                     IntegerToString(g_slope_bars)+" bars  flat "+
                     DoubleToString(g_flat_atr,2)+" x ATR";
   const string head="TF    State    Dist       ATR      Held";
   const string foot="This indicator does not place orders.";

   string row_tf[],row_st[],row_dist[],row_atr[],row_held[];
   color  row_clr[];
   ArrayResize(row_tf,g_count);
   ArrayResize(row_st,g_count);
   ArrayResize(row_dist,g_count);
   ArrayResize(row_atr,g_count);
   ArrayResize(row_held,g_count);
   ArrayResize(row_clr,g_count);

   int up=0,down=0,flat=0,ok=0;
   for(int i=0;i<g_count;i++)
     {
      row_tf[i]=TfName(g_slot[i].tf);
      row_st[i]=StateText(g_slot[i].state);
      row_clr[i]=StateColor(g_slot[i].state);
      if(g_slot[i].state==MTD_NA)
        {
         row_dist[i]="n/a";
         row_atr[i]="n/a";
         row_held[i]="n/a";
         continue;
        }
      ok++;
      if(g_slot[i].state==MTD_UP)
         up++;
      else
         if(g_slot[i].state==MTD_DOWN)
            down++;
         else
            if(g_slot[i].state==MTD_FLAT)
               flat++;
      row_dist[i]=SignedPrice(g_slot[i].dist);
      if(g_slot[i].atr>0.0)
         row_atr[i]=SignedPrice(g_slot[i].dist_atr)+" ATR";
      else
         row_atr[i]="n/a";
      row_held[i]=IntegerToString(g_slot[i].bars_held)+" bars";
     }

   string summary="No data yet";
   color  sum_clr=InpColorMuted;
   if(ok>0)
     {
      summary=IntegerToString(up)+" up   "+IntegerToString(down)+" down   "+
              IntegerToString(flat)+" flat   of "+IntegerToString(ok);
      if(up>0 && down==0 && up>=ok-1)
        {
         summary="Aligned UP    "+summary;
         sum_clr=InpColorUp;
        }
      else
         if(down>0 && up==0 && down>=ok-1)
           {
            summary="Aligned DOWN  "+summary;
            sum_clr=InpColorDown;
           }
         else
           {
            summary="Mixed         "+summary;
            sum_clr=InpColorValue;
           }
     }

   const int pad=16;
   const int gap=14;
   const int line_h=InpFontSize+6;
   int col_tf=TextPx("W1  ",InpFontSize);
   int col_st=TextPx("DOWN ",InpFontSize);
   int col_ds=TextPx("Dist    ",InpFontSize);
   int col_at=TextPx("ATR      ",InpFontSize);
   int col_hd=TextPx("Held     ",InpFontSize);
   for(int i=0;i<g_count;i++)
     {
      col_tf=MathMax(col_tf,TextPx(row_tf[i]+"  ",InpFontSize));
      col_st=MathMax(col_st,TextPx(row_st[i]+"  ",InpFontSize));
      col_ds=MathMax(col_ds,TextPx(row_dist[i]+"  ",InpFontSize));
      col_at=MathMax(col_at,TextPx(row_atr[i]+"  ",InpFontSize));
      col_hd=MathMax(col_hd,TextPx(row_held[i],InpFontSize));
     }
   int inner=col_tf+col_st+col_ds+col_at+col_hd;
   inner=MathMax(inner,TextPx(title,InpFontSize+1));
   inner=MathMax(inner,TextPx(_Symbol+"  "+rule,InpFontSize));
   inner=MathMax(inner,TextPx(head,InpFontSize));
   inner=MathMax(inner,TextPx(summary,InpFontSize));
   inner=MathMax(inner,TextPx(foot,InpFontSize));
   int width=pad+inner+pad;
   if(width<420)
      width=420;
   const int extra=4;                  // title, symbol, header, summary, footer + gap
   const int height=12+(g_count+extra)*line_h+10;

   const string bg=MTD_PREFIX+"panel_bg";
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
   CreateLabel(MTD_PREFIX+"title",x0,y0,title,InpColorTitle,InpFontSize+1);
   CreateLabel(MTD_PREFIX+"rule",x0,y0+line_h,_Symbol+"  "+rule,InpColorHead,InpFontSize);
   CreateLabel(MTD_PREFIX+"head",x0,y0+2*line_h,head,InpColorHead,InpFontSize);

   for(int i=0;i<g_count;i++)
     {
      const int y=y0+(3+i)*line_h;
      int x=x0;
      CreateLabel(MTD_PREFIX+"tf"+IntegerToString(i),x,y,row_tf[i],InpColorValue,InpFontSize);
      x+=col_tf;
      CreateLabel(MTD_PREFIX+"st"+IntegerToString(i),x,y,row_st[i],row_clr[i],InpFontSize);
      x+=col_st;
      CreateLabel(MTD_PREFIX+"ds"+IntegerToString(i),x,y,row_dist[i],InpColorValue,InpFontSize);
      x+=col_ds;
      CreateLabel(MTD_PREFIX+"at"+IntegerToString(i),x,y,row_atr[i],InpColorValue,InpFontSize);
      x+=col_at;
      CreateLabel(MTD_PREFIX+"hd"+IntegerToString(i),x,y,row_held[i],InpColorHead,InpFontSize);
     }

   const int y_sum=y0+(3+g_count)*line_h;
   CreateLabel(MTD_PREFIX+"sum",x0,y_sum,summary,sum_clr,InpFontSize);
   CreateLabel(MTD_PREFIX+"foot",x0,y_sum+line_h,foot,InpColorMuted,InpFontSize);
  }
//+------------------------------------------------------------------+
//| Release indicator handles                                        |
//+------------------------------------------------------------------+
void ReleaseHandles()
  {
   for(int i=0;i<g_count;i++)
     {
      if(g_slot[i].ema_handle!=INVALID_HANDLE)
         IndicatorRelease(g_slot[i].ema_handle);
      if(g_slot[i].atr_handle!=INVALID_HANDLE)
         IndicatorRelease(g_slot[i].atr_handle);
      g_slot[i].ema_handle=INVALID_HANDLE;
      g_slot[i].atr_handle=INVALID_HANDLE;
     }
   g_chart_ema=INVALID_HANDLE;
  }
//+------------------------------------------------------------------+
//| Add one timeframe if it is enabled and not a duplicate           |
//+------------------------------------------------------------------+
bool AddSlot(const bool use,const ENUM_TIMEFRAMES tf)
  {
   if(!use)
      return(true);
   if(g_count>=MTD_MAX_TF)
      return(false);
   for(int i=0;i<g_count;i++)
      if(g_slot[i].tf==tf)
         return(true);
   const ENUM_TIMEFRAMES use_tf=(tf==PERIOD_CURRENT ? (ENUM_TIMEFRAMES)_Period : tf);
   MtdSlot s;
   s.use=true;
   s.tf=use_tf;
   s.ema_handle=iMA(_Symbol,use_tf,g_ema_period,0,MODE_EMA,PRICE_CLOSE);
   s.atr_handle=iATR(_Symbol,use_tf,g_atr_period);
   s.state=MTD_NA;
   s.close_px=0.0;
   s.ema=0.0;
   s.atr=0.0;
   s.dist=0.0;
   s.dist_atr=0.0;
   s.bars_held=0;
   s.bars_got=0;
   if(s.ema_handle==INVALID_HANDLE)
      Print("MtfTrendDashboard: iMA failed for ",TfName(use_tf)," error ",GetLastError());
   g_slot[g_count]=s;
   if(use_tf==(ENUM_TIMEFRAMES)_Period)
      g_chart_ema=s.ema_handle;
   g_count++;
   return(s.ema_handle!=INVALID_HANDLE);
  }
//+------------------------------------------------------------------+
int OnInit()
  {
   g_ema_period=MathMax(InpEmaPeriod,2);
   g_slope_bars=MathMax(InpSlopeBars,1);
   g_atr_period=MathMax(InpAtrPeriod,1);
   g_max_look=MathMax(InpMaxLook,20);
   g_flat_atr=MathMax(InpFlatAtr,0.0);
   g_count=0;
   g_chart_ema=INVALID_HANDLE;
   g_last_bar=0;
   g_digits=(int)SymbolInfoInteger(_Symbol,SYMBOL_DIGITS);

   SetIndexBuffer(0,g_ema_buf,INDICATOR_DATA);
   ArraySetAsSeries(g_ema_buf,true);
   PlotIndexSetString(0,PLOT_LABEL,"EMA("+IntegerToString(g_ema_period)+")");
   PlotIndexSetInteger(0,PLOT_DRAW_TYPE,(InpShowEma ? DRAW_LINE : DRAW_NONE));
   IndicatorSetString(INDICATOR_SHORTNAME,"MTF Trend Dashboard");
   IndicatorSetInteger(INDICATOR_DIGITS,g_digits);

   AddSlot(InpUse1,InpTf1);
   AddSlot(InpUse2,InpTf2);
   AddSlot(InpUse3,InpTf3);
   AddSlot(InpUse4,InpTf4);
   AddSlot(InpUse5,InpTf5);
   AddSlot(InpUse6,InpTf6);
   if(g_count==0)
     {
      Print("MtfTrendDashboard: enable at least one timeframe.");
      return(INIT_FAILED);
     }
   if(g_chart_ema==INVALID_HANDLE)
      g_chart_ema=iMA(_Symbol,_Period,g_ema_period,0,MODE_EMA,PRICE_CLOSE);

   EventSetTimer(2);
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   DeleteAll();
   ReleaseHandles();
  }
//+------------------------------------------------------------------+
void OnTimer()
  {
   AssessAll();
   DrawPanel();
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
   if(rates_total<2 || g_chart_ema==INVALID_HANDLE)
      return(0);

   const int copied=CopyBuffer(g_chart_ema,0,0,rates_total,g_ema_buf);
   if(copied<=0)
      return(0);

   const datetime bar=(ArraySize(time)>0 ? time[rates_total-1] : 0);
   // time[] is not as-series in this signature (index 0 is the oldest bar)
   if(prev_calculated==0 || bar!=g_last_bar)
     {
      g_last_bar=bar;
      AssessAll();
      DrawPanel();
     }
   return(rates_total);
  }
//+------------------------------------------------------------------+

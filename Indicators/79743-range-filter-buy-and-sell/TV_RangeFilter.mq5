//+------------------------------------------------------------------+
//| This Source Code Form is subject to the terms of the Mozilla     |
//| Public License, v. 2.0 (https://mozilla.org/MPL/2.0/).           |
//| Original Pine Script(TM): "Range Filter Buy and Sell 5min"       |
//| (TradingView) by guikroth (Pine v5 update by tvenn), based on    |
//| "Range Filter" by DonovanWall; open source (MPL-2.0).            |
//| MQL5 port (c) 2026 Trung - same license (MPL-2.0).               |
//+------------------------------------------------------------------+
//| TV_RangeFilter.mq5 - line-by-line MQL5 port (same logic as the   |
//| MT4 version 1.10 on the Market):                                 |
//|  - smrng = ema(ema(|x - x[1]|, per), 2*per-1) * mult             |
//|    (Pine ta.ema: seeded with SMA of first values, alpha 2/(n+1)) |
//|  - rngfilt: moves only when price moves beyond smrng              |
//|  - upward/downward count bars with rising/falling filter          |
//|  - longCond/shortCond + CondIni -> one signal per side change     |
//| Added: statistics panel, session filter, alerts (popup / sound / |
//| push / e-mail), signals on closed bars.                          |
//+------------------------------------------------------------------+
#property copyright "Range Filter (c) DonovanWall / guikroth / tvenn, MPL-2.0 | MQL5 port 2026 Trung, MPL-2.0"
#property link      "https://www.mql5.com/en/users/pa_babyboy14288/seller"
#property version   "1.00"
#property description "MQL5 port of TradingView 'Range Filter Buy and Sell 5min' (DonovanWall / guikroth)."
#property description "Plus: signal statistics panel, optional session filter and alerts. Signals are final on the closed bar."
#property indicator_chart_window
#property indicator_buffers 19
#property indicator_plots   6

#property indicator_label1  "Range Filter"
#property indicator_type1   DRAW_COLOR_LINE
#property indicator_color1  clrWhite,C'144,191,249',clrDodgerBlue
#property indicator_width1  2
#property indicator_label2  "High Target"
#property indicator_type2   DRAW_LINE
#property indicator_style2  STYLE_DOT
#property indicator_color2  clrWhite
#property indicator_label3  "Low Target"
#property indicator_type3   DRAW_LINE
#property indicator_style3  STYLE_DOT
#property indicator_color3  clrDodgerBlue
#property indicator_label4  "Buy Signal"
#property indicator_type4   DRAW_ARROW
#property indicator_color4  clrLimeGreen
#property indicator_label5  "Sell Signal"
#property indicator_type5   DRAW_ARROW
#property indicator_color5  clrOrangeRed
#property indicator_label6  "Bar color"
#property indicator_type6   DRAW_COLOR_CANDLES
#property indicator_color6  clrWhite,clrDodgerBlue

#define PFX      "TVRF5_"
#define SS_TITLE "Range Filter"

input group "Range Filter (original inputs)"
input int    Sampling_Period  = 100;     // Sampling Period
input double Range_Multiplier = 3.0;     // Range Multiplier

input group "Display"
input color  Up_Color         = clrNONE;            // Filter rising (None = white on dark charts, black on light)
input color  Mid_Color        = C'144,191,249';     // Filter flat (midColor)
input color  Down_Color       = clrDodgerBlue;      // Filter falling (downColor)
input color  Buy_Color        = clrLimeGreen;       // Buy arrow color
input color  Sell_Color       = clrOrangeRed;       // Sell arrow color
input bool   Show_Targets     = true;    // Draw High / Low Target
input bool   Color_Bars       = true;    // Color bars (barcolor)
input int    Arrow_Size       = 2;       // Arrow size (1-5)
input bool   Closed_Bar_Only  = true;    // Show signals only when the bar has closed (no flicker)

//==================================================================
// Inlined from TVStats5.mqh (MIT License, (c) 2026 Trung)
//==================================================================
//+------------------------------------------------------------------+
//| TVStats5.mqh (c) 2026 Trung - MIT License.                        |
//| Free to use, modify and share, no warranty.                      |
//+------------------------------------------------------------------+
//| MQL5 version of TV_SignalStats.mqh (MT4): signal statistics      |
//| panel, trade marks, daily session filter and alerts, shared by   |
//| TV_UTBot / TV_RangeFilter / TV_ChandelierExit for MetaTrader 5.  |
//|                                                                  |
//| The indicator must #define PFX (object prefix) and SS_TITLE      |
//| before including this file, and pass its price arrays as         |
//| SERIES (index 0 = current bar).                                  |
//|                                                                  |
//| Trade counting rules (unchanged from the MT4 version):           |
//|  - BUY signal on closed bar s -> buy at the open of bar s-1      |
//|  - SELL signal -> sell; opposite signal -> close and reverse     |
//|  - Use_Session: open trades only inside the session;             |
//|    Close_At_Session_End -> close the trade at session end        |
//| This DESCRIBES past signals; it is not a backtest with SL/TP.    |
//+------------------------------------------------------------------+

enum ENUM_SS_CORNER
{
   SS_TOP_RIGHT    = 0, // Top right
   SS_TOP_LEFT     = 1, // Top left
   SS_BOTTOM_RIGHT = 2, // Bottom right
   SS_BOTTOM_LEFT  = 3  // Bottom left
};

input group "Alerts"
input bool   Alert_On_Signal      = false;   // Alert on a new signal (closed bar)
input bool   Alert_Popup          = true;    // - popup window
input bool   Alert_Sound          = false;   // - sound only (no popup)
input string Alert_Sound_File     = "alert.wav"; // - sound file (Sounds folder)
input bool   Alert_Push           = false;   // - push notification to the MT5 mobile app
input bool   Alert_Email          = false;   // - e-mail (set up in Tools > Options > Email)

input group "Signal statistics panel"
input bool   Show_Stats           = true;    // Show the statistics panel
input ENUM_SS_CORNER Panel_Corner = SS_TOP_RIGHT; // Panel corner
input int    Panel_X              = 12;      // Panel distance from the side (px)
input int    Panel_Y              = 28;      // Panel distance from the top / bottom (px)
input int    Stats_Font_Size      = 9;       // Panel font size
input int    Stats_Max_Bars       = 5000;    // Bars to count trades on (0 = all)
input double Stats_Lots           = 0.01;    // Lot size for the money figures
input int    Stats_Spread_Points  = -1;      // Spread per trade in points (-1 = current spread)
input double Stats_Commission_Lot = 7.0;     // Commission per lot, round turn, account currency
input bool   Show_Trade_Marks     = true;    // Mark each counted trade (hover for details)
input int    Max_Trade_Marks      = 300;     // Number of recent trades to mark

input group "Session filter (statistics only)"
input bool   Use_Session          = false;   // Count trades only inside a daily session
input string Session_Start        = "21:00"; // Session start (HH:MM, your time)
input string Session_End          = "24:00"; // Session end (HH:MM, may pass midnight)
input int    Session_TZ_Shift     = 0;       // Your time = server time + this many hours
input bool   Close_At_Session_End = true;    // Close the open trade at session end
input bool   Show_Session_Shade   = true;    // Shade the session on the chart
input int    Shade_Days           = 30;      // Days to shade
input color  Shade_Color          = clrNONE; // Session shade color (None = automatic)

struct SsTrade { datetime t1; double p1; datetime t2; double p2; int dir; double net; string why; };
SsTrade  ss_tr[];
int      ss_ntr=0;
int      ss_n=0, ss_w=0, ss_l=0, ss_maxCons=0, ss_openDir=0;
double   ss_gross=0, ss_net=0, ss_winPts=0, ss_lossPts=0, ss_ddMoney=0;
double   ss_openPts=0, ss_openEntry=0, ss_costPts=0, ss_mpp=0;
datetime ss_from=0, ss_openT=0, ss_lastBar=0, ss_alertBar=0;
int      ss_sesS=0, ss_sesE=0;
bool     ss_min=false;
int      ss_Wmax=0;          // panel width only grows between recalculations (no jitter on ticks)
string   ss_cur="";
// theme
color    ss_bg, ss_card, ss_head, ss_fg, ss_muted, ss_good, ss_bad, ss_line, ss_shade;

//+------------------------------------------------------------------+
//| Environment                                                      |
//+------------------------------------------------------------------+
// objects are skipped in the non-visual Strategy Tester (speed, and nothing can see them)
bool SS_Draw()
{
   if(MQLInfoInteger(MQL_TESTER) && !MQLInfoInteger(MQL_VISUAL_MODE)) return(false);
   return(true);
}

string SS_GvName() { return(PFX+"min_"+IntegerToString(ChartID())); }

void SS_Init()
{
   ss_cur=AccountInfoString(ACCOUNT_CURRENCY);
   if(ss_cur=="") ss_cur="USD";
   ss_min=(GlobalVariableCheck(SS_GvName()) && GlobalVariableGet(SS_GvName())>0.5);
   ss_alertBar=0; ss_lastBar=0;
}

void SS_Deinit(const int reason)
{
   ObjectsDeleteAll(0,PFX);
   if(reason==REASON_REMOVE && GlobalVariableCheck(SS_GvName())) GlobalVariableDel(SS_GvName());
   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| Colors: follow the chart (dark or light)                          |
//+------------------------------------------------------------------+
int SS_Lum(color c) { return((int)(0.299*(c&0xFF)+0.587*((c>>8)&0xFF)+0.114*((c>>16)&0xFF))); }

color SS_Mix(color a,color b,double t)       // t=0 -> a, t=1 -> b
{
   int r=(int)MathRound((1-t)*(a&0xFF)+t*(b&0xFF));
   int g=(int)MathRound((1-t)*((a>>8)&0xFF)+t*((b>>8)&0xFF));
   int bl=(int)MathRound((1-t)*((a>>16)&0xFF)+t*((b>>16)&0xFF));
   return((color)(r|(g<<8)|(bl<<16)));
}

void SS_Colors()
{
   ss_bg=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
   bool dark=(SS_Lum(ss_bg)<128);
   ss_fg   = dark ? C'230,233,238' : C'28,32,38';
   ss_card = dark ? SS_Mix(ss_bg,clrWhite,0.07) : SS_Mix(ss_bg,clrBlack,0.04);
   ss_head = dark ? SS_Mix(ss_bg,clrWhite,0.14) : SS_Mix(ss_bg,clrBlack,0.09);
   ss_line = dark ? SS_Mix(ss_bg,clrWhite,0.22) : SS_Mix(ss_bg,clrBlack,0.18);
   ss_muted= SS_Mix(ss_fg,ss_bg,0.42);
   ss_good = dark ? C'52,211,153' : C'4,120,87';
   ss_bad  = dark ? C'248,113,113' : C'185,28,28';
   ss_shade= (Shade_Color!=clrNONE) ? Shade_Color : (dark ? SS_Mix(ss_bg,C'90,110,200',0.16) : SS_Mix(ss_bg,C'90,110,200',0.10));
}

//+------------------------------------------------------------------+
//| Session helpers                                                  |
//+------------------------------------------------------------------+
int SS_HhMm(string t)
{
   StringTrimLeft(t); StringTrimRight(t);
   int c=StringFind(t,":");
   if(c<0) return((int)StringToInteger(t)*60);
   return((int)StringToInteger(StringSubstr(t,0,c))*60+(int)StringToInteger(StringSubstr(t,c+1)));
}

void SS_Session()
{
   ss_sesS=SS_HhMm(Session_Start)%1440;
   ss_sesE=SS_HhMm(Session_End)%1440;      // 24:00 = 00:00
}

bool SS_InSession(datetime t)
{
   if(!Use_Session) return(true);
   MqlDateTime d; TimeToStruct(t+Session_TZ_Shift*3600,d);
   int m=d.hour*60+d.min;
   if(ss_sesS==ss_sesE) return(true);
   if(ss_sesS<ss_sesE) return(m>=ss_sesS && m<ss_sesE);
   return(m>=ss_sesS || m<ss_sesE);
}

string SS_Pts(double v,int d=0) { return((v>0 ? "+" : "")+DoubleToString(v,d)); }
string SS_Money(double pts)
{
   double u=pts*ss_mpp*Stats_Lots;
   return((u>0 ? "+" : "")+DoubleToString(u,2)+" "+ss_cur);
}

//+------------------------------------------------------------------+
//| Count trades from the two signal buffers (series, EMPTY = none)  |
//+------------------------------------------------------------------+
void SS_Compute(const double &buy[],const double &sell[],int n,const datetime &time[],const double &open[],const double &close[])
{
   ss_n=0; ss_w=0; ss_l=0; ss_maxCons=0; ss_openDir=0;
   ss_gross=0; ss_net=0; ss_winPts=0; ss_lossPts=0; ss_ddMoney=0;
   ss_openPts=0; ss_from=0; ss_ntr=0; ss_Wmax=0;
   SS_Session();
   double tv=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_VALUE), ts=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_SIZE);
   ss_mpp=(ts>0) ? tv*_Point/ts : 0;
   double spr=(Stats_Spread_Points>=0) ? Stats_Spread_Points : (double)SymbolInfoInteger(_Symbol,SYMBOL_SPREAD);
   ss_costPts=spr+((ss_mpp>0) ? Stats_Commission_Lot/ss_mpp : 0);
   int pos=0, cons=0;
   double entry=0, eq=0, peak=0;
   datetime tIn=0;
   int top=((Stats_Max_Bars>0) ? MathMin(Stats_Max_Bars,n) : n)-1;
   for(int s=top;s>=1;s--)
   {
      datetime tx=time[s-1];
      double   px=open[s-1];
      bool     inS=SS_InSession(tx);
      int sig=(buy[s]!=EMPTY_VALUE) ? 1 : (sell[s]!=EMPTY_VALUE) ? -1 : 0;
      string why="";
      bool doClose=false;
      if(pos!=0 && Use_Session && Close_At_Session_End && !inS) { doClose=true; why="session end"; }
      if(pos!=0 && sig!=0 && sig!=pos)                          { doClose=true; why="opposite signal"; }
      if(doClose)
      {
         double g=pos*(px-entry)/_Point, net=g-ss_costPts;
         ss_n++; ss_gross+=g; ss_net+=net;
         if(net>0){ ss_w++; ss_winPts+=net; cons=0; }
         else     { ss_l++; ss_lossPts+=net; cons++; if(cons>ss_maxCons) ss_maxCons=cons; }
         eq+=net*ss_mpp*Stats_Lots;
         if(eq>peak) peak=eq;
         if(peak-eq>ss_ddMoney) ss_ddMoney=peak-eq;
         ArrayResize(ss_tr,ss_ntr+1,1024);
         ss_tr[ss_ntr].t1=tIn; ss_tr[ss_ntr].p1=entry; ss_tr[ss_ntr].t2=tx; ss_tr[ss_ntr].p2=px;
         ss_tr[ss_ntr].dir=pos; ss_tr[ss_ntr].net=net; ss_tr[ss_ntr].why=why;
         ss_ntr++;
         pos=0;
      }
      if(sig!=0 && sig!=pos && inS)
      {
         pos=sig; entry=px; tIn=tx;
         if(ss_from==0) ss_from=tx;
      }
   }
   ss_openDir=pos;
   ss_openEntry=entry;
   ss_openT=tIn;
   if(pos!=0) ss_openPts=pos*(close[0]-entry)/_Point;
}

//+------------------------------------------------------------------+
//| Chart objects                                                    |
//+------------------------------------------------------------------+
void SS_Hide(string nm)
{
   ObjectSetInteger(0,nm,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,nm,OBJPROP_HIDDEN,true);
}

void SS_DrawMarks()
{
   ObjectsDeleteAll(0,PFX+"T");
   if(!Show_Stats || !Show_Trade_Marks) return;
   int from=MathMax(0,ss_ntr-Max_Trade_Marks);
   for(int i=from;i<ss_ntr;i++)
   {
      string id=IntegerToString(i);
      color cIn=(ss_tr[i].dir>0) ? C'59,130,246' : C'249,115,22';
      color cLn=(ss_tr[i].net>0) ? ss_good : ss_bad;
      string tip=((ss_tr[i].dir>0) ? "BUY " : "SELL ")+TimeToString(ss_tr[i].t1,TIME_DATE|TIME_MINUTES)+" @ "+DoubleToString(ss_tr[i].p1,_Digits)+
                 "\nclose "+TimeToString(ss_tr[i].t2,TIME_DATE|TIME_MINUTES)+" @ "+DoubleToString(ss_tr[i].p2,_Digits)+" ("+ss_tr[i].why+")"+
                 "\nnet "+SS_Pts(ss_tr[i].net)+" pts = "+SS_Money(ss_tr[i].net);
      string a=PFX+"TA"+id, b=PFX+"TB"+id, l=PFX+"TL"+id;
      ObjectCreate(0,a,OBJ_ARROW,0,ss_tr[i].t1,ss_tr[i].p1);
      ObjectSetInteger(0,a,OBJPROP_ARROWCODE,1);
      ObjectSetInteger(0,a,OBJPROP_COLOR,cIn);
      ObjectCreate(0,b,OBJ_ARROW,0,ss_tr[i].t2,ss_tr[i].p2);
      ObjectSetInteger(0,b,OBJPROP_ARROWCODE,3);
      ObjectSetInteger(0,b,OBJPROP_COLOR,cLn);
      ObjectCreate(0,l,OBJ_TREND,0,ss_tr[i].t1,ss_tr[i].p1,ss_tr[i].t2,ss_tr[i].p2);
      ObjectSetInteger(0,l,OBJPROP_RAY_RIGHT,false);
      ObjectSetInteger(0,l,OBJPROP_STYLE,STYLE_DOT);
      ObjectSetInteger(0,l,OBJPROP_COLOR,cLn);
      string nm[3]; nm[0]=a; nm[1]=b; nm[2]=l;
      for(int k=0;k<3;k++)
      {
         SS_Hide(nm[k]);
         ObjectSetInteger(0,nm[k],OBJPROP_BACK,false);
         ObjectSetString(0,nm[k],OBJPROP_TOOLTIP,tip);
      }
   }
}

void SS_DrawShade()
{
   ObjectsDeleteAll(0,PFX+"Z");
   if(!Show_Session_Shade || !Use_Session) return;
   SS_Session();
   if(ss_sesS==ss_sesE) return;
   int durMin=(ss_sesE-ss_sesS+1440)%1440;
   datetime now=TimeCurrent();
   datetime dayLocal=((now+Session_TZ_Shift*3600)/86400)*86400;
   double hi=ChartGetDouble(0,CHART_PRICE_MAX), lo=ChartGetDouble(0,CHART_PRICE_MIN);
   double span=MathMax(hi-lo,_Point*1000);
   for(int d=0; d<=Shade_Days; d++)
   {
      datetime startServer=dayLocal-d*86400+ss_sesS*60-Session_TZ_Shift*3600;
      datetime endServer=startServer+durMin*60;
      MqlDateTime w; TimeToStruct(startServer+Session_TZ_Shift*3600,w);
      if(w.day_of_week==0 || w.day_of_week==6) continue;
      string nm=PFX+"Z"+IntegerToString(d);
      ObjectCreate(0,nm,OBJ_RECTANGLE,0,startServer,lo-50*span,endServer,hi+50*span);
      ObjectSetInteger(0,nm,OBJPROP_COLOR,ss_shade);
      ObjectSetInteger(0,nm,OBJPROP_FILL,true);
      ObjectSetInteger(0,nm,OBJPROP_BACK,true);
      SS_Hide(nm);
      ObjectSetString(0,nm,OBJPROP_TOOLTIP,"Session "+Session_Start+" - "+Session_End);
   }
}

//--- panel geometry helpers: every element is placed by its offset from the panel's top-left
bool SS_RightSide() { return(Panel_Corner==SS_TOP_RIGHT || Panel_Corner==SS_BOTTOM_RIGHT); }
bool SS_Bottom()    { return(Panel_Corner==SS_BOTTOM_RIGHT || Panel_Corner==SS_BOTTOM_LEFT); }
ENUM_BASE_CORNER SS_Corner()
{
   if(SS_RightSide()) return(SS_Bottom() ? CORNER_RIGHT_LOWER : CORNER_RIGHT_UPPER);
   return(SS_Bottom() ? CORNER_LEFT_LOWER : CORNER_LEFT_UPPER);
}
// distance of a point (dx from the panel's left edge) from the chosen side of the chart
int SS_XD(int W,int dx) { return(SS_RightSide() ? Panel_X+W-dx : Panel_X+dx); }
// distance of a point (dy below the panel's top edge) from the chosen top / bottom edge
int SS_YD(int H,int dy) { return(SS_Bottom() ? Panel_Y+H-dy : Panel_Y+dy); }

void SS_Label(string nm,int xd,int yd,string txt,color c,int fs,bool bold,bool rightAlign)
{
   if(ObjectFind(0,nm)<0)
   {
      ObjectCreate(0,nm,OBJ_LABEL,0,0,0);
      SS_Hide(nm);
   }
   ObjectSetInteger(0,nm,OBJPROP_CORNER,SS_Corner());
   ObjectSetInteger(0,nm,OBJPROP_ANCHOR,rightAlign ? ANCHOR_RIGHT_UPPER : ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0,nm,OBJPROP_XDISTANCE,xd);
   ObjectSetInteger(0,nm,OBJPROP_YDISTANCE,yd);
   ObjectSetString(0,nm,OBJPROP_FONT,bold ? "Segoe UI Semibold" : "Segoe UI");
   ObjectSetInteger(0,nm,OBJPROP_FONTSIZE,fs);
   ObjectSetString(0,nm,OBJPROP_TEXT,(txt=="") ? " " : txt);
   ObjectSetInteger(0,nm,OBJPROP_COLOR,c);
   ObjectSetInteger(0,nm,OBJPROP_BACK,false);
}

// rectangle label: positioned by its upper-left point
void SS_Box(string nm,int W,int H,int dy,int h,color bg,color border)
{
   if(ObjectFind(0,nm)<0)
   {
      ObjectCreate(0,nm,OBJ_RECTANGLE_LABEL,0,0,0);
      SS_Hide(nm);
   }
   ObjectSetInteger(0,nm,OBJPROP_CORNER,SS_Corner());
   ObjectSetInteger(0,nm,OBJPROP_XDISTANCE,SS_XD(W,0));
   ObjectSetInteger(0,nm,OBJPROP_YDISTANCE,SS_YD(H,dy));
   ObjectSetInteger(0,nm,OBJPROP_XSIZE,W);
   ObjectSetInteger(0,nm,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,nm,OBJPROP_BGCOLOR,bg);
   ObjectSetInteger(0,nm,OBJPROP_BORDER_TYPE,BORDER_FLAT);
   ObjectSetInteger(0,nm,OBJPROP_COLOR,border);
   ObjectSetInteger(0,nm,OBJPROP_BACK,false);
}

//--- width of a text in pixels, same font as the labels
int SS_TextW(string txt,int fs,bool bold)
{
   uint w=0,h=0;
   TextSetFont(bold ? "Segoe UI Semibold" : "Segoe UI",-fs*10);
   if(!TextGetSize(txt,w,h)) return((int)(StringLen(txt)*fs*0.75));
   return((int)w);
}

//--- the panel: header (click to fold) + 12 rows + footnote; width follows the text
void SS_DrawPanel()
{
   if(!SS_Draw()) return;
   if(!Show_Stats) { ObjectsDeleteAll(0,PFX+"S"); return; }
   int fs=MathMax(7,MathMin(14,Stats_Font_Size));
   int lh=fs+10, pad=10, gap=24, headH=lh+8;
   double wr=(ss_n>0) ? 100.0*ss_w/ss_n : 0;
   double pf=(ss_lossPts<0) ? ss_winPts/(-ss_lossPts) : 0;
   string pfTxt=(ss_lossPts<0) ? DoubleToString(pf,2) : "-";
   int rows=12;
   string tip="Click to fold / unfold the panel";
   string head=SS_TITLE+"  |  signal stats";
   if(ss_min) head=SS_TITLE+"  |  "+IntegerToString(ss_n)+" trades  |  PF "+pfTxt+"  |  "+SS_Money(ss_net);
   string btn=ss_min ? "[ + ]" : "[ - ]";
   string foot="Signal to opposite signal, next bar open. Not a backtest.";
   string per=(ss_from>0) ? TimeToString(ss_from,TIME_DATE)+"  ->  now" : "no closed trade yet";
   string ses=Use_Session ? Session_Start+"-"+Session_End+" (server"+(Session_TZ_Shift>=0 ? "+" : "")+IntegerToString(Session_TZ_Shift)+"h)" : "all day";
   string op=(ss_openDir>0) ? "BUY  " : (ss_openDir<0) ? "SELL  " : "none";
   string k[12], v[12]; color c[12];
   k[0]="Period";                         v[0]=per;                                                  c[0]=ss_fg;
   k[1]="Session";                        v[1]=ses;                                                  c[1]=ss_fg;
   k[2]="Trades (win / loss)";            v[2]=IntegerToString(ss_n)+"  ("+IntegerToString(ss_w)+" / "+IntegerToString(ss_l)+")"; c[2]=ss_fg;
   k[3]="Win rate";                       v[3]=DoubleToString(wr,1)+" %";                            c[3]=ss_fg;
   k[4]="Net result @ "+DoubleToString(Stats_Lots,2)+" lot"; v[4]=SS_Money(ss_net);                c[4]=(ss_net>=0) ? ss_good : ss_bad;
   k[5]="Before costs / costs";           v[5]=SS_Money(ss_gross)+"  /  "+SS_Money(ss_net-ss_gross); c[5]=ss_fg;
   k[6]="Profit factor";                  v[6]=pfTxt;                                                c[6]=(pf>=1) ? ss_good : ss_bad;
   k[7]="Average win / loss";             v[7]=SS_Money(ss_w>0 ? ss_winPts/ss_w : 0)+"  /  "+SS_Money(ss_l>0 ? ss_lossPts/ss_l : 0); c[7]=ss_fg;
   k[8]="Longest losing streak";          v[8]=IntegerToString(ss_maxCons)+" trades";               c[8]=ss_fg;
   k[9]="Max drawdown";                   v[9]="-"+DoubleToString(ss_ddMoney,2)+" "+ss_cur;         c[9]=ss_fg;
   k[10]="Open trade";                    v[10]=(ss_openDir!=0) ? op+SS_Money(ss_openPts) : op;      c[10]=(ss_openDir==0) ? ss_fg : (ss_openPts>=0 ? ss_good : ss_bad);
   k[11]="Cost per trade";                v[11]=SS_Money(-ss_costPts)+"  ("+DoubleToString(ss_costPts,0)+" pts)"; c[11]=ss_muted;
   // width: widest of header (+ button), every key + value pair, the footnote
   int W=SS_TextW(head,fs,true)+SS_TextW(btn,fs,true)+2*pad+gap;
   if(!ss_min)
   {
      for(int i=0;i<rows;i++) W=MathMax(W,SS_TextW(k[i],fs,false)+SS_TextW(v[i],fs,i==4 || i==6)+2*pad+gap);
      W=MathMax(W,SS_TextW(foot,MathMax(7,fs-1),false)+2*pad);
   }
   W=MathMax(W,ss_Wmax); ss_Wmax=W;
   int H=ss_min ? headH : headH+6+rows*lh+lh+6;
   SS_Box(PFX+"SB",W,H,0,H,ss_card,ss_line);
   SS_Box(PFX+"SH",W,H,0,headH,ss_head,ss_line);
   ObjectSetString(0,PFX+"SB",OBJPROP_TOOLTIP,tip);
   ObjectSetString(0,PFX+"SH",OBJPROP_TOOLTIP,tip);
   SS_Label(PFX+"SHT",SS_XD(W,pad),SS_YD(H,5),head,ss_fg,fs,true,false);
   SS_Label(PFX+"SHB",SS_XD(W,W-pad),SS_YD(H,5),btn,ss_muted,fs,true,true);
   ObjectSetString(0,PFX+"SHT",OBJPROP_TOOLTIP,tip);
   ObjectSetString(0,PFX+"SHB",OBJPROP_TOOLTIP,tip);
   if(ss_min)
   {
      for(int i=0;i<rows;i++) { ObjectDelete(0,PFX+"SK"+IntegerToString(i)); ObjectDelete(0,PFX+"SV"+IntegerToString(i)); }
      ObjectDelete(0,PFX+"SFN");
      return;
   }
   int dy=headH+6;
   for(int i=0;i<rows;i++)
   {
      SS_Label(PFX+"SK"+IntegerToString(i),SS_XD(W,pad),SS_YD(H,dy),k[i],ss_muted,fs,false,false);
      SS_Label(PFX+"SV"+IntegerToString(i),SS_XD(W,W-pad),SS_YD(H,dy),v[i],c[i],fs,i==4 || i==6,true);
      dy+=lh;
   }
   SS_Label(PFX+"SFN",SS_XD(W,pad),SS_YD(H,dy+2),foot,ss_muted,MathMax(7,fs-1),false,false);
}

//--- fold / unfold on click (call from OnChartEvent)
bool SS_OnClick(const int id,const string &sparam)
{
   if(id!=CHARTEVENT_OBJECT_CLICK) return(false);
   if(sparam!=PFX+"SH" && sparam!=PFX+"SHT" && sparam!=PFX+"SHB" && sparam!=PFX+"SB") return(false);
   ss_min=!ss_min;
   ss_Wmax=0;
   GlobalVariableSet(SS_GvName(),ss_min ? 1.0 : 0.0);
   ObjectsDeleteAll(0,PFX+"S");
   SS_DrawPanel();
   ChartRedraw(0);
   return(true);
}

//--- called from OnCalculate once the signal buffers are filled
void SS_Run(const double &buy[],const double &sell[],int n,bool full,const datetime &time[],const double &open[],const double &close[])
{
   if(!SS_Draw()) return;
   SS_Colors();
   if(full || time[0]!=ss_lastBar)
   {
      SS_Compute(buy,sell,n,time,open,close);
      SS_DrawMarks();
      SS_DrawShade();
      ObjectsDeleteAll(0,PFX+"S");                          // recreate the panel so it stays above the trade marks
      ss_lastBar=time[0];
   }
   else if(ss_openDir!=0) ss_openPts=ss_openDir*(close[0]-ss_openEntry)/_Point;
   SS_DrawPanel();
}

//--- alert once per closed bar (bar 1); skip the first load
void SS_Alert(const double &buy[],const double &sell[],const datetime &time[],const double &close[],int n)
{
   if(!Alert_On_Signal || n<3) return;
   if(time[0]==ss_alertBar) return;
   bool first=(ss_alertBar==0);
   ss_alertBar=time[0];
   if(first) return;
   string side="";
   if(buy[1]!=EMPTY_VALUE)  side="BUY";
   if(sell[1]!=EMPTY_VALUE) side="SELL";
   if(side=="") return;
   string tf=StringSubstr(EnumToString((ENUM_TIMEFRAMES)_Period),7);
   string msg=SS_TITLE+" "+side+"  "+_Symbol+" "+tf+"  close "+DoubleToString(close[1],_Digits)+"  ("+TimeToString(time[1],TIME_DATE|TIME_MINUTES)+")";
   if(Alert_Popup) Alert(msg);
   else if(Alert_Sound) PlaySound(Alert_Sound_File);
   if(Alert_Push)  SendNotification(msg);
   if(Alert_Email) SendMail(SS_TITLE+" "+side+" "+_Symbol+" "+tf,msg);
}
//+------------------------------------------------------------------+

//==================== end of TVStats5.mqh ====================


// plots: 0 filter (+1 color), 2 high target, 3 low target, 4 buy, 5 sell, 6-9 candles (+10 color)
double FV[],FC[],HB[],LB[],BuyA[],SellA[],CO[],CH[],CL[],CC[],CCol[];
// calculations (iCustom: 11 = filter, 12 = smoothed range)
double Filt[],Smr[],Ad[],Avr[],Upw[],Dnw[],Cond[],Rng[];

color g_up=clrNONE;

// "up" color: the original white is invisible on a light chart -> automatic white / near-black
void ApplyColors()
{
   color c=Up_Color;
   if(c==clrNONE)
   {
      color bg=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
      int lum=(int)(0.299*(bg&0xFF)+0.587*((bg>>8)&0xFF)+0.114*((bg>>16)&0xFF));
      c=(lum<128) ? clrWhite : C'38,38,38';
   }
   if(c==g_up) return;
   g_up=c;
   PlotIndexSetInteger(0,PLOT_LINE_COLOR,0,c);   // filter rising
   PlotIndexSetInteger(1,PLOT_LINE_COLOR,c);     // high target
   PlotIndexSetInteger(5,PLOT_LINE_COLOR,0,c);   // up bars
}

int OnInit()
{
   if(Sampling_Period<1 || Range_Multiplier<=0) { Print("Range Filter: Sampling Period must be >= 1 and Range Multiplier > 0"); return(INIT_PARAMETERS_INCORRECT); }
   SetIndexBuffer(0,FV,INDICATOR_DATA);
   SetIndexBuffer(1,FC,INDICATOR_COLOR_INDEX);
   SetIndexBuffer(2,HB,INDICATOR_DATA);
   SetIndexBuffer(3,LB,INDICATOR_DATA);
   SetIndexBuffer(4,BuyA,INDICATOR_DATA);
   SetIndexBuffer(5,SellA,INDICATOR_DATA);
   SetIndexBuffer(6,CO,INDICATOR_DATA);
   SetIndexBuffer(7,CH,INDICATOR_DATA);
   SetIndexBuffer(8,CL,INDICATOR_DATA);
   SetIndexBuffer(9,CC,INDICATOR_DATA);
   SetIndexBuffer(10,CCol,INDICATOR_COLOR_INDEX);
   SetIndexBuffer(11,Filt,INDICATOR_CALCULATIONS);
   SetIndexBuffer(12,Rng,INDICATOR_CALCULATIONS);
   SetIndexBuffer(13,Smr,INDICATOR_CALCULATIONS);
   SetIndexBuffer(14,Ad,INDICATOR_CALCULATIONS);
   SetIndexBuffer(15,Avr,INDICATOR_CALCULATIONS);
   SetIndexBuffer(16,Upw,INDICATOR_CALCULATIONS);
   SetIndexBuffer(17,Dnw,INDICATOR_CALCULATIONS);
   SetIndexBuffer(18,Cond,INDICATOR_CALCULATIONS);
   ArraySetAsSeries(FV,true); ArraySetAsSeries(FC,true); ArraySetAsSeries(HB,true); ArraySetAsSeries(LB,true);
   ArraySetAsSeries(BuyA,true); ArraySetAsSeries(SellA,true); ArraySetAsSeries(CO,true); ArraySetAsSeries(CH,true);
   ArraySetAsSeries(CL,true); ArraySetAsSeries(CC,true); ArraySetAsSeries(CCol,true); ArraySetAsSeries(Filt,true);
   ArraySetAsSeries(Rng,true); ArraySetAsSeries(Smr,true); ArraySetAsSeries(Ad,true); ArraySetAsSeries(Avr,true);
   ArraySetAsSeries(Upw,true); ArraySetAsSeries(Dnw,true); ArraySetAsSeries(Cond,true);
   for(int p=0;p<6;p++) PlotIndexSetDouble(p,PLOT_EMPTY_VALUE,EMPTY_VALUE);
   ApplyColors();
   PlotIndexSetInteger(0,PLOT_LINE_COLOR,1,Mid_Color);
   PlotIndexSetInteger(0,PLOT_LINE_COLOR,2,Down_Color);
   // khong doi PLOT_DRAW_TYPE sang loai it buffer hon (lech buffer giua cac plot) -> an bang cach khong ghi du lieu
   PlotIndexSetInteger(2,PLOT_LINE_COLOR,Down_Color);
   int asz=MathMax(1,MathMin(5,Arrow_Size));
   PlotIndexSetInteger(3,PLOT_ARROW,233); PlotIndexSetInteger(3,PLOT_LINE_COLOR,Buy_Color);  PlotIndexSetInteger(3,PLOT_LINE_WIDTH,asz);
   PlotIndexSetInteger(4,PLOT_ARROW,234); PlotIndexSetInteger(4,PLOT_LINE_COLOR,Sell_Color); PlotIndexSetInteger(4,PLOT_LINE_WIDTH,asz);
   PlotIndexSetInteger(3,PLOT_ARROW_SHIFT,10);
   PlotIndexSetInteger(4,PLOT_ARROW_SHIFT,-10);
   PlotIndexSetInteger(5,PLOT_LINE_COLOR,1,Down_Color);
   PlotIndexSetInteger(5,PLOT_SHOW_DATA,false);
   IndicatorSetString(INDICATOR_SHORTNAME,StringFormat("Range Filter (%d, %s)",Sampling_Period,DoubleToString(Range_Multiplier,1)));
   IndicatorSetInteger(INDICATOR_DIGITS,_Digits);
   SS_Init();
   return(INIT_SUCCEEDED);
}

void OnDeinit(const int reason) { SS_Deinit(reason); }

// Pine ta.ema: first value = SMA of the first n valid values
double EmaStep(double &out[],const double &x[],int s,int n,int len)
{
   if(x[s]==EMPTY_VALUE) return(EMPTY_VALUE);
   double p=(s+1<n) ? out[s+1] : EMPTY_VALUE;
   if(p!=EMPTY_VALUE) { double a=2.0/(len+1); return(a*x[s]+(1-a)*p); }
   // no previous value yet: seed with the SMA once len valid values exist (x[s..s+len-1])
   if(s+len-1>=n) return(EMPTY_VALUE);
   double sum=0;
   for(int i=0;i<len;i++){ if(x[s+i]==EMPTY_VALUE) return(EMPTY_VALUE); sum+=x[s+i]; }
   return(sum/len);
}

void CalcBar(int s,int n,const double &o[],const double &h[],const double &l[],const double &c[])
{
   bool hasPrev=(s+1<n);
   double x=c[s];
   Ad[s]=hasPrev ? MathAbs(x-c[s+1]) : EMPTY_VALUE;
   Avr[s]=EmaStep(Avr,Ad,s,n,Sampling_Period);
   double sm=EmaStep(Smr,Avr,s,n,Sampling_Period*2-1);       // ema(avrng, wper)
   Smr[s]=sm;
   double r=(sm==EMPTY_VALUE) ? EMPTY_VALUE : sm*Range_Multiplier;
   Rng[s]=r;
   double p=(hasPrev && Filt[s+1]!=EMPTY_VALUE) ? Filt[s+1] : 0.0;   // nz(rngfilt[1])
   double f;
   if(r==EMPTY_VALUE) f=EMPTY_VALUE;                                  // Pine: x - na = na -> filt is na (nz -> 0 on the next bar)
   else if(x>p) f=(x-r<p) ? p : x-r;
   else         f=(x+r>p) ? p : x+r;
   Filt[s]=f;
   double fp=hasPrev ? Filt[s+1] : EMPTY_VALUE;
   double up=hasPrev ? Upw[s+1] : 0, dn=hasPrev ? Dnw[s+1] : 0;
   if(fp!=EMPTY_VALUE && f!=EMPTY_VALUE)
   {
      if(f>fp) { up=up+1; dn=0; }
      else if(f<fp) { up=0; dn=dn+1; }
   }
   Upw[s]=up; Dnw[s]=dn;
   // Pine: (src > filt and src > src[1] and upward > 0) or (src > filt and src < src[1] and upward > 0) -> requires src != src[1]
   bool mv=(hasPrev && x!=c[s+1]);
   bool lc=(f!=EMPTY_VALUE && x>f && up>0 && mv), sc=(f!=EMPTY_VALUE && x<f && dn>0 && mv);
   double c1=hasPrev ? Cond[s+1] : 0;
   Cond[s]=lc ? 1 : (sc ? -1 : c1);

   FV[s]=EMPTY_VALUE; FC[s]=1; HB[s]=EMPTY_VALUE; LB[s]=EMPTY_VALUE;
   BuyA[s]=EMPTY_VALUE; SellA[s]=EMPTY_VALUE;
   CO[s]=EMPTY_VALUE; CH[s]=EMPTY_VALUE; CL[s]=EMPTY_VALUE; CC[s]=EMPTY_VALUE; CCol[s]=0;
   if(r==EMPTY_VALUE) return;                                         // still warming up: no plot, no signal
   FV[s]=f;
   FC[s]=(up>0) ? 0 : (dn>0) ? 2 : 1;                                 // up / flat / down
   if(Show_Targets) { HB[s]=f+r; LB[s]=f-r; }
   bool sigOk=!(Closed_Bar_Only && s==0);
   if(sigOk && lc && c1==-1) BuyA[s]=l[s];
   if(sigOk && sc && c1==1)  SellA[s]=h[s];
   if(!Color_Bars) {}
   else if(x>f && up>0) { CO[s]=o[s]; CH[s]=h[s]; CL[s]=l[s]; CC[s]=c[s]; CCol[s]=0; }
   else if(x<f && dn>0) { CO[s]=o[s]; CH[s]=h[s]; CL[s]=l[s]; CC[s]=c[s]; CCol[s]=1; }
}

int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
                const double &open[],const double &high[],const double &low[],const double &close[],
                const long &tick_volume[],const long &volume[],const int &spread[])
{
   int n=rates_total;
   if(n<Sampling_Period*3) return(0);
   ArraySetAsSeries(time,true); ArraySetAsSeries(open,true); ArraySetAsSeries(high,true);
   ArraySetAsSeries(low,true);  ArraySetAsSeries(close,true);
   bool full=(prev_calculated<=0 || n-prev_calculated>1);
   int start=full ? n-1 : n-prev_calculated;
   for(int s=start;s>=0;s--) CalcBar(s,n,open,high,low,close);
   SS_Alert(BuyA,SellA,time,close,n);
   SS_Run(BuyA,SellA,n,full,time,open,close);
   return(n);
}

void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
{
   if(SS_OnClick(id,sparam)) return;
   if(id==CHARTEVENT_CHART_CHANGE) { ApplyColors(); SS_Colors(); SS_DrawShade(); SS_DrawPanel(); }
}
//+------------------------------------------------------------------+

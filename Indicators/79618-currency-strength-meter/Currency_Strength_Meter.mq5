//+------------------------------------------------------------------+
//|                                       Currency_Strength_Meter.mq5 |
//|                                                       Teddy Meyn |
//+------------------------------------------------------------------+
//| Relative strength of the 8 major currencies (USD EUR GBP JPY CHF |
//| CAD AUD NZD) built from the 28 major cross pairs, with an         |
//| optional gold (XAU) line and a ranking panel.                     |
//|                                                                  |
//| The indicator only reads prices. It never opens, modifies or     |
//| closes trades. The pair hint in the panel is informational only. |
//+------------------------------------------------------------------+
#property copyright "Teddy Meyn"
#property version   "1.00"
#property description "Currency strength of USD EUR GBP JPY CHF CAD AUD NZD (+ optional XAU)"
#property description "built from the 28 major pairs, with a strongest-to-weakest ranking panel."
#property description "Reads prices only, never trades."

#property indicator_separate_window
#property indicator_buffers 18
#property indicator_plots   9
#property indicator_level1  0.0
#property indicator_levelcolor clrDimGray
#property indicator_levelstyle STYLE_DOT

//--- calculation method
enum ENUM_CSM_METHOD
  {
   CSM_PERCENT = 0, // Percent change over lookback
   CSM_ATR     = 1  // Change in ATR units over lookback
  };

//--- inputs
input group "Symbols"
input string          InpPrefix     = "";          // Symbol prefix (e.g. "m.")
input string          InpSuffix     = "";          // Symbol suffix (e.g. ".pro", "m")
input bool            InpShowXAU    = true;        // Show gold (XAU) line from XAUUSD
input string          InpGoldSymbol = "XAUUSD";    // Gold symbol name (without prefix/suffix)
input group "Calculation"
input ENUM_CSM_METHOD InpMethod     = CSM_PERCENT; // Method
input int             InpLookback   = 20;          // Lookback (bars)
input int             InpSmoothing  = 3;           // Smoothing period (1 = off)
input int             InpBars       = 500;         // Bars to calculate
input group "Lines"
input color           InpColUSD     = clrLime;         // USD colour
input color           InpColEUR     = clrDodgerBlue;   // EUR colour
input color           InpColGBP     = clrRed;          // GBP colour
input color           InpColJPY     = clrWhite;        // JPY colour
input color           InpColCHF     = clrHotPink;      // CHF colour
input color           InpColCAD     = clrOrange;       // CAD colour
input color           InpColAUD     = clrMediumOrchid; // AUD colour
input color           InpColNZD     = clrAqua;         // NZD colour
input color           InpColXAU     = clrGold;         // XAU colour
input bool            InpHighlight  = true;            // Thicker lines for the chart symbol's currencies
input int             InpWidthNorm  = 1;               // Normal line width
input int             InpWidthHigh  = 3;               // Highlighted line width
input group "Panel"
input bool            InpShowPanel  = true;            // Show ranking panel
input bool            InpPanelMain  = true;            // Panel on main chart (false = in indicator window)
input int             InpPanelX     = 10;              // Panel X offset
input int             InpPanelY     = 20;              // Panel Y offset
input int             InpPanelFont  = 8;               // Panel font size
input color           InpPanelBg    = C'20,24,32';     // Panel background
input color           InpPanelText  = C'190,196,206';  // Panel text colour

//--- constants
#define NCUR   8
#define NPLOT  9
#define NPAIR  28
#define XAU    8
#define PFX    "CSM_"

string g_cur[NPLOT] = {"USD","EUR","GBP","JPY","CHF","CAD","AUD","NZD","XAU"};

//--- the 28 major pairs: base and quote currency index into g_cur
string g_pairBase[NPAIR]  = {"EUR","GBP","AUD","NZD","USD","USD","USD",
                             "EUR","EUR","EUR","EUR","EUR","EUR",
                             "GBP","GBP","GBP","GBP","GBP",
                             "AUD","AUD","AUD","AUD",
                             "NZD","NZD","NZD",
                             "CAD","CAD","CHF"};
string g_pairQuote[NPAIR] = {"USD","USD","USD","USD","JPY","CHF","CAD",
                             "GBP","JPY","CHF","CAD","AUD","NZD",
                             "JPY","CHF","CAD","AUD","NZD",
                             "JPY","CHF","CAD","NZD",
                             "JPY","CHF","CAD",
                             "JPY","CHF","JPY"};

//--- per-symbol price storage (28 pairs + gold)
class CSeries
  {
public:
   string            name;      // full broker symbol name
   int               base;      // currency index of base
   int               quote;     // currency index of quote
   bool              available; // symbol exists at the broker
   bool              noHistory; // gave up waiting for history
   MqlRates          r[];       // rates, oldest first
  };
CSeries g_s[NPAIR+1];

//--- buffers: 9 plotted lines + 9 raw (unsmoothed) values
double g_plot0[],g_plot1[],g_plot2[],g_plot3[],g_plot4[],g_plot5[],g_plot6[],g_plot7[],g_plot8[];
double g_raw0[],g_raw1[],g_raw2[],g_raw3[],g_raw4[],g_raw5[],g_raw6[],g_raw7[],g_raw8[];

int    g_lookback, g_smooth, g_bars;
int    g_retries   = 0;       // history wait counter
bool   g_pending   = false;   // waiting for history
int    g_hlBase    = -1, g_hlQuote = -1;
long   g_panelWin  = 0;
string g_short;

//+------------------------------------------------------------------+
//| Helpers to address the buffers by index                          |
//+------------------------------------------------------------------+
double GetPlot(int c,int i)
  {
   switch(c)
     {
      case 0: return g_plot0[i]; case 1: return g_plot1[i]; case 2: return g_plot2[i];
      case 3: return g_plot3[i]; case 4: return g_plot4[i]; case 5: return g_plot5[i];
      case 6: return g_plot6[i]; case 7: return g_plot7[i];
     }
   return g_plot8[i];
  }
void SetPlot(int c,int i,double v)
  {
   switch(c)
     {
      case 0: g_plot0[i]=v; return; case 1: g_plot1[i]=v; return; case 2: g_plot2[i]=v; return;
      case 3: g_plot3[i]=v; return; case 4: g_plot4[i]=v; return; case 5: g_plot5[i]=v; return;
      case 6: g_plot6[i]=v; return; case 7: g_plot7[i]=v; return;
     }
   g_plot8[i]=v;
  }
double GetRaw(int c,int i)
  {
   switch(c)
     {
      case 0: return g_raw0[i]; case 1: return g_raw1[i]; case 2: return g_raw2[i];
      case 3: return g_raw3[i]; case 4: return g_raw4[i]; case 5: return g_raw5[i];
      case 6: return g_raw6[i]; case 7: return g_raw7[i];
     }
   return g_raw8[i];
  }
void SetRaw(int c,int i,double v)
  {
   switch(c)
     {
      case 0: g_raw0[i]=v; return; case 1: g_raw1[i]=v; return; case 2: g_raw2[i]=v; return;
      case 3: g_raw3[i]=v; return; case 4: g_raw4[i]=v; return; case 5: g_raw5[i]=v; return;
      case 6: g_raw6[i]=v; return; case 7: g_raw7[i]=v; return;
     }
   g_raw8[i]=v;
  }

int CurIndex(string c)
  {
   for(int i=0;i<NPLOT;i++) if(g_cur[i]==c) return i;
   return -1;
  }

color CurColor(int c)
  {
   switch(c)
     {
      case 0: return InpColUSD; case 1: return InpColEUR; case 2: return InpColGBP;
      case 3: return InpColJPY; case 4: return InpColCHF; case 5: return InpColCAD;
      case 6: return InpColAUD; case 7: return InpColNZD;
     }
   return InpColXAU;
  }

//+------------------------------------------------------------------+
//| Initialisation                                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
   g_lookback = MathMax(1, InpLookback);
   g_smooth   = MathMax(1, InpSmoothing);
   g_bars     = MathMax(50, InpBars);

   //--- bind buffers
   SetIndexBuffer(0,g_plot0,INDICATOR_DATA);  SetIndexBuffer(1,g_plot1,INDICATOR_DATA);
   SetIndexBuffer(2,g_plot2,INDICATOR_DATA);  SetIndexBuffer(3,g_plot3,INDICATOR_DATA);
   SetIndexBuffer(4,g_plot4,INDICATOR_DATA);  SetIndexBuffer(5,g_plot5,INDICATOR_DATA);
   SetIndexBuffer(6,g_plot6,INDICATOR_DATA);  SetIndexBuffer(7,g_plot7,INDICATOR_DATA);
   SetIndexBuffer(8,g_plot8,INDICATOR_DATA);
   SetIndexBuffer(9,g_raw0,INDICATOR_CALCULATIONS);  SetIndexBuffer(10,g_raw1,INDICATOR_CALCULATIONS);
   SetIndexBuffer(11,g_raw2,INDICATOR_CALCULATIONS); SetIndexBuffer(12,g_raw3,INDICATOR_CALCULATIONS);
   SetIndexBuffer(13,g_raw4,INDICATOR_CALCULATIONS); SetIndexBuffer(14,g_raw5,INDICATOR_CALCULATIONS);
   SetIndexBuffer(15,g_raw6,INDICATOR_CALCULATIONS); SetIndexBuffer(16,g_raw7,INDICATOR_CALCULATIONS);
   SetIndexBuffer(17,g_raw8,INDICATOR_CALCULATIONS);

   //--- currencies of the chart symbol (for highlighting)
   string s = _Symbol;
   if(StringLen(InpPrefix)>0 && StringFind(s,InpPrefix)==0) s = StringSubstr(s,StringLen(InpPrefix));
   g_hlBase  = CurIndex(StringSubstr(s,0,3));
   g_hlQuote = CurIndex(StringSubstr(s,3,3));

   //--- plot styling
   for(int c=0;c<NPLOT;c++)
     {
      bool hl = InpHighlight && (c==g_hlBase || c==g_hlQuote);
      PlotIndexSetInteger(c,PLOT_DRAW_TYPE,(c==XAU && !InpShowXAU) ? DRAW_NONE : DRAW_LINE);
      PlotIndexSetInteger(c,PLOT_LINE_COLOR,CurColor(c));
      PlotIndexSetInteger(c,PLOT_LINE_WIDTH,hl ? InpWidthHigh : InpWidthNorm);
      PlotIndexSetInteger(c,PLOT_LINE_STYLE,STYLE_SOLID);
      PlotIndexSetString(c,PLOT_LABEL,g_cur[c]);
      PlotIndexSetDouble(c,PLOT_EMPTY_VALUE,EMPTY_VALUE);
      PlotIndexSetInteger(c,PLOT_SHOW_DATA,!(c==XAU && !InpShowXAU));
     }

   //--- resolve symbols
   for(int p=0;p<NPAIR;p++)
     {
      g_s[p].name  = InpPrefix + g_pairBase[p] + g_pairQuote[p] + InpSuffix;
      g_s[p].base  = CurIndex(g_pairBase[p]);
      g_s[p].quote = CurIndex(g_pairQuote[p]);
     }
   g_s[NPAIR].name  = InpPrefix + InpGoldSymbol + InpSuffix;
   g_s[NPAIR].base  = XAU;
   g_s[NPAIR].quote = 0;
   for(int k=0;k<=NPAIR;k++)
     {
      bool custom=false;
      g_s[k].available = (k<NPAIR || InpShowXAU) && SymbolExist(g_s[k].name,custom);
      g_s[k].noHistory = false;
      if(g_s[k].available) SymbolSelect(g_s[k].name,true); // add to Market Watch so history loads
     }

   g_short = StringFormat("Currency Strength (%d, %s)", g_lookback, InpMethod==CSM_PERCENT ? "%" : "ATR");
   IndicatorSetString(INDICATOR_SHORTNAME,g_short);
   IndicatorSetInteger(INDICATOR_DIGITS,3);

   EventSetTimer(2); // used only to retry while history is still loading
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0,PFX);
  }

//+------------------------------------------------------------------+
//| Timer: force a recalculation while history is loading            |
//+------------------------------------------------------------------+
void OnTimer()
  {
   if(g_pending && g_retries<=30)
      ChartSetSymbolPeriod(0,_Symbol,_Period); // triggers a full OnCalculate
  }

//+------------------------------------------------------------------+
//| Load 'count' latest bars of series k. Returns false if history   |
//| is not ready yet (the caller then returns 0 to recalc later).    |
//+------------------------------------------------------------------+
bool LoadSeries(int k,int count)
  {
   if(!g_s[k].available || g_s[k].noHistory) return true; // skipped
   ArraySetAsSeries(g_s[k].r,false);
   int got = CopyRates(g_s[k].name,_Period,0,count,g_s[k].r);
   bool synced = (bool)SeriesInfoInteger(g_s[k].name,_Period,SERIES_SYNCHRONIZED);
   if(got > g_lookback+1 && (got>=count || synced)) return true;
   if(g_retries>30) { g_s[k].noHistory=true; ArrayFree(g_s[k].r); return true; } // give up, skip pair
   return false;
  }

//+------------------------------------------------------------------+
//| Last index in series k with time <= t (binary search), -1 if none|
//+------------------------------------------------------------------+
int FindBar(int k,datetime t)
  {
   int n = ArraySize(g_s[k].r);
   if(n==0 || g_s[k].r[0].time>t) return -1;
   int lo=0, hi=n-1;
   while(lo<hi)
     {
      int mid=(lo+hi+1)/2;
      if(g_s[k].r[mid].time<=t) lo=mid; else hi=mid-1;
     }
   return lo;
  }

//+------------------------------------------------------------------+
//| Change of series k over the lookback ending at chart time t      |
//+------------------------------------------------------------------+
bool PairChange(int k,datetime t,double &chg)
  {
   if(!g_s[k].available || g_s[k].noHistory) return false;
   int j = FindBar(k,t);
   int L = g_lookback;
   if(j<L) return false;
   double c0 = g_s[k].r[j-L].close, c1 = g_s[k].r[j].close;
   if(c0<=0.0) return false;
   if(InpMethod==CSM_PERCENT)
     {
      chg = (c1-c0)/c0*100.0;
      return true;
     }
   //--- ATR-normalised: change divided by average true range of the same L bars
   double sum=0.0;
   for(int m=j-L+1;m<=j;m++)
     {
      double pc = g_s[k].r[m-1].close;
      sum += MathMax(g_s[k].r[m].high,pc) - MathMin(g_s[k].r[m].low,pc);
     }
   double atr = sum/L;
   if(atr<=0.0) return false;
   chg = (c1-c0)/atr;
   return true;
  }

//+------------------------------------------------------------------+
//| Main calculation                                                 |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
                const double &open[],const double &high[],const double &low[],
                const double &close[],const long &tick_volume[],const long &volume[],
                const int &spread[])
  {
   if(rates_total < g_lookback+2) return 0;
   ArraySetAsSeries(time,false);

   int first = MathMax(0, rates_total - g_bars);   // oldest bar we calculate
   int start = (prev_calculated==0) ? first : MathMax(first, prev_calculated-1);

   //--- full recalculation: clear buffers
   if(prev_calculated==0)
     {
      for(int c=0;c<NPLOT;c++)
        {
         PlotIndexSetInteger(c,PLOT_DRAW_BEGIN,first+g_smooth);
         for(int i=0;i<rates_total;i++) { SetPlot(c,i,EMPTY_VALUE); SetRaw(c,i,EMPTY_VALUE); }
        }
     }

   //--- load the bars we need from every symbol (more margin than strictly required)
   int need = (rates_total-start) + g_lookback + 50;
   bool ready = true;
   for(int k=0;k<=NPAIR;k++)
      if(!LoadSeries(k,need)) ready=false;
   if(!ready)
     {
      g_pending = true; g_retries++;
      DrawPanel(rates_total,true);
      return 0;   // history not loaded yet: recalculate everything on a later call
     }
   g_pending = false;

   //--- raw strength per bar
   for(int i=start;i<rates_total;i++)
     {
      double sum[NCUR]; int cnt[NCUR];
      ArrayInitialize(sum,0.0); ArrayInitialize(cnt,0);
      for(int p=0;p<NPAIR;p++)
        {
         double chg;
         if(!PairChange(p,time[i],chg)) continue;
         sum[g_s[p].base]  += chg; cnt[g_s[p].base]++;   // base gains when the pair rises
         sum[g_s[p].quote] -= chg; cnt[g_s[p].quote]++;  // quote loses when the pair rises
        }
      for(int c=0;c<NCUR;c++) SetRaw(c,i,cnt[c]>0 ? sum[c]/cnt[c] : EMPTY_VALUE);

      //--- gold: XAUUSD change plus USD strength = gold against the currency basket
      double g;
      if(InpShowXAU && cnt[0]>0 && PairChange(NPAIR,time[i],g)) SetRaw(XAU,i,g + sum[0]/cnt[0]);
      else SetRaw(XAU,i,EMPTY_VALUE);
     }

   //--- smoothing (simple moving average of the raw values)
   for(int c=0;c<NPLOT;c++)
      for(int i=start;i<rates_total;i++)
        {
         double s=0.0; int n=0;
         for(int m=i-g_smooth+1;m<=i;m++)
           {
            if(m<first) continue;
            double v=GetRaw(c,m);
            if(v==EMPTY_VALUE) continue;
            s+=v; n++;
           }
         SetPlot(c,i,(n==g_smooth) ? s/n : EMPTY_VALUE);
        }

   //--- refresh the panel on full recalculation, new bar, or at most every 500 ms on ticks
   static uint lastPanel=0;
   if(prev_calculated==0 || rates_total!=prev_calculated || GetTickCount()-lastPanel>=500)
     {
      DrawPanel(rates_total,false);
      lastPanel=GetTickCount();
     }
   return rates_total;
  }

//+------------------------------------------------------------------+
//| Panel                                                            |
//+------------------------------------------------------------------+
void Label(string name,int x,int y,string text,color clr,string font="Consolas")
  {
   long win = g_panelWin;
   if(ObjectFind(0,name)<0)
     {
      ObjectCreate(0,name,OBJ_LABEL,(int)win,0,0);
      ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,name,OBJPROP_ANCHOR,ANCHOR_LEFT_UPPER);
     }
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,InpPanelFont);
   ObjectSetString(0,name,OBJPROP_FONT,font);
   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clr);
  }

//--- name of the pair that combines currencies a and b, if it is one of the 28 (or gold)
string PairName(int a,int b)
  {
   for(int p=0;p<NPAIR;p++)
     {
      if(g_s[p].base==a && g_s[p].quote==b) return g_pairBase[p]+g_pairQuote[p];
      if(g_s[p].base==b && g_s[p].quote==a) return g_pairBase[p]+g_pairQuote[p];
     }
   if((a==XAU && b==0) || (a==0 && b==XAU)) return InpGoldSymbol;
   return "";
  }

void DrawPanel(int rates_total,bool loading)
  {
   if(!InpShowPanel) return;
   g_panelWin = InpPanelMain ? 0 : ChartWindowFind();
   if(g_panelWin<0) g_panelWin=0;

   int fs  = InpPanelFont;
   int lh  = (int)MathRound(fs*1.9);          // line height in pixels
   int x   = InpPanelX, y = InpPanelY;
   int w   = (int)MathRound(fs*30);           // panel width
   int rows= 0;

   //--- missing pairs
   string missing=""; int nMiss=0;
   for(int p=0;p<NPAIR;p++)
      if(!g_s[p].available || g_s[p].noHistory)
        { nMiss++; if(nMiss<=4) missing += (nMiss>1?" ":"") + g_pairBase[p]+g_pairQuote[p]; }
   if(nMiss>4) missing += " ...";

   //--- rank currencies by their latest value
   int    idx[NPLOT]; double val[NPLOT]; int n=0;
   int last = rates_total-1;
   if(!loading)
      for(int c=0;c<NPLOT;c++)
        {
         if(c==XAU && !InpShowXAU) continue;
         double v=GetPlot(c,last);
         if(v==EMPTY_VALUE) continue;
         idx[n]=c; val[n]=v; n++;
        }
   for(int a=0;a<n-1;a++)                       // simple selection sort, descending
      for(int b=a+1;b<n;b++)
         if(val[b]>val[a])
           { double tv=val[a]; val[a]=val[b]; val[b]=tv; int ti=idx[a]; idx[a]=idx[b]; idx[b]=ti; }

   rows = 2 + MathMax(n,1) + 3 + (nMiss>0 ? 1 : 0);
   string bg = PFX+"bg";
   if(ObjectFind(0,bg)<0)
     {
      ObjectCreate(0,bg,OBJ_RECTANGLE_LABEL,(int)g_panelWin,0,0);
      ObjectSetInteger(0,bg,OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,bg,OBJPROP_BORDER_TYPE,BORDER_FLAT);
      ObjectSetInteger(0,bg,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,bg,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,bg,OBJPROP_BACK,false);
     }
   ObjectSetInteger(0,bg,OBJPROP_XDISTANCE,x-6);
   ObjectSetInteger(0,bg,OBJPROP_YDISTANCE,y-4);
   ObjectSetInteger(0,bg,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,bg,OBJPROP_YSIZE,rows*lh+6);
   ObjectSetInteger(0,bg,OBJPROP_BGCOLOR,InpPanelBg);
   ObjectSetInteger(0,bg,OBJPROP_COLOR,C'60,66,78');

   string tf = StringSubstr(EnumToString((ENUM_TIMEFRAMES)_Period),7);
   Label(PFX+"h1",x,y,StringFormat("CURRENCY STRENGTH  %s  %d bars",tf,g_lookback),InpPanelText);
   Label(PFX+"h2",x,y+lh,StringFormat("Method: %s",InpMethod==CSM_PERCENT ? "% change" : "ATR units"),C'120,128,140');
   int r=2;
   //--- blank all rows first; rows are updated in place (no delete/recreate, so no flicker)
   for(int c=0;c<NPLOT;c++)
     {
      if(ObjectFind(0,PFX+"r"+(string)c)>=0) ObjectSetString(0,PFX+"r"+(string)c,OBJPROP_TEXT," ");
      if(ObjectFind(0,PFX+"a"+(string)c)>=0) ObjectSetString(0,PFX+"a"+(string)c,OBJPROP_TEXT," ");
     }

   if(loading || n==0)
     {
      Label(PFX+"r0",x,y+r*lh,"Loading history ...",clrKhaki); r++;
     }
   else
     {
      for(int q=0;q<n;q++)
        {
         int c=idx[q];
         double prev=GetPlot(c,last-1);
         bool hl = (c==g_hlBase || c==g_hlQuote);
         string txt=StringFormat("%d. %s %s%+8.3f",q+1,g_cur[c],hl?"*":" ",val[q]);
         Label(PFX+"r"+(string)q,x,y+r*lh,txt,CurColor(c));
         if(prev!=EMPTY_VALUE)
           {
            bool up = val[q]>=prev;
            Label(PFX+"a"+(string)q,x+(int)MathRound(fs*17),y+r*lh,ShortToString((ushort)(up ? 0x25B2 : 0x25BC)),
                  up?C'38,166,154':C'239,83,80',"Arial");   // arrow: rising / falling vs previous bar
           }
         r++;
        }
     }

   //--- strongest vs weakest among the 8 currencies (informational only)
   string hint="-";
   int sI=-1,wI=-1;
   for(int q=0;q<n;q++) if(idx[q]!=XAU) { if(sI<0) sI=idx[q]; wI=idx[q]; }
   if(sI>=0 && wI>=0 && sI!=wI)
     {
      string pn=PairName(sI,wI);
      hint = StringFormat("%s vs %s", g_cur[sI], g_cur[wI]);
      if(pn!="") hint += "  ("+pn+")";
     }
   Label(PFX+"s1",x,y+r*lh,"Strongest vs weakest:",C'120,128,140'); r++;
   Label(PFX+"s2",x,y+r*lh,hint,InpPanelText); r++;
   Label(PFX+"s3",x,y+r*lh,"Info only - not a trade signal",C'100,106,118'); r++;
   if(nMiss>0) Label(PFX+"m1",x,y+r*lh,StringFormat("Skipped %d: %s",nMiss,missing),clrKhaki);
   else if(ObjectFind(0,PFX+"m1")>=0) ObjectSetString(0,PFX+"m1",OBJPROP_TEXT," ");
   ChartRedraw(0);
  }
//+------------------------------------------------------------------+

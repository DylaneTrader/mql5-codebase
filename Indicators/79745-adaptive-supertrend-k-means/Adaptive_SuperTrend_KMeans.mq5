//+------------------------------------------------------------------+
//| This Source Code Form is subject to the terms of the Mozilla     |
//| Public License, v. 2.0. If a copy of the MPL was not distributed |
//| with this file, You can obtain one at https://mozilla.org/MPL/2.0/|
//| Original Pine Script(TM) indicator:                               |
//|   "Machine Learning Adaptive SuperTrend [AlgoAlpha]"              |
//|   (c) AlgoAlpha, MPL-2.0 - TradingView script CLk71Qgy            |
//| MQL5 port (c) 2026 Trung - same license (MPL-2.0).                |
//+------------------------------------------------------------------+
//| Adaptive_SuperTrend_KMeans.mq5 - line-by-line MQL5 port, same    |
//| calculation as the MQL4 version 1.20 on the Market:              |
//|  - ATR = ta.atr: Wilder RMA seeded with an SMA (not iATR).       |
//|  - K-means with 3 clusters over the last Training_Data_Length    |
//|    ATR values. Points are assigned with strict "<", so a point   |
//|    at equal distance from two centroids is left out, and any     |
//|    comparison with na is false, exactly as in Pine.              |
//|  - pine_supertrend(): same trailing bands, nz() and na(atr[1])   |
//|    start rule.                                                   |
//|  - Lines break when the trend flips (plot.style_linebr).         |
//|  - Gradient fill from the line (Transparency 1) to the candle    |
//|    body (Transparency 2) with DRAW_FILLING. MT5 has no alpha:    |
//|    colors are blended with the chart background (and follow it); |
//|    the fill stops at the body edge so candle colors stay clean.  |
//|  - Trend-change arrows, cluster numbers 3/2/1, statistics table  |
//|    (keeps the original's quirk: the "3 (High)" row shows the     |
//|    size of the low-volatility cluster).                          |
//| MQL5 additions: Closed_Bar_Only (no arrow / number on the        |
//| forming bar), foldable table in any corner with chart-following  |
//| colors, alerts by popup / sound / push / e-mail.                 |
//+------------------------------------------------------------------+
#property copyright "Original Pine Script(TM) (c) AlgoAlpha, MPL-2.0 | MQL5 port (c) 2026 Trung, MPL-2.0"
#property link      "https://www.mql5.com/en/users/pa_babyboy14288/seller"
#property version   "1.00"
#property description "Port of the open-source \"Machine Learning Adaptive SuperTrend\" by AlgoAlpha (MPL-2.0)."
#property description "K-means clusters recent ATR into high, medium and low volatility; the SuperTrend band uses the ATR of the current cluster."
#property description "Arrows and cluster numbers are final on the closed bar. Alerts: popup, sound, push, e-mail."
#property indicator_chart_window
#property indicator_buffers 26
#property indicator_plots   18

//--- plots 1-9 = buffers 0-8, same numbers as the MT4 version (data for CopyBuffer and the Data Window).
//    They are not drawn themselves: MT5 paints DRAW_FILLING in XOR mode over everything drawn before it,
//    so the visible lines and arrows are copies drawn AFTER the fill (plots 15-18).
#property indicator_label1  "Up Trend"
#property indicator_type1   DRAW_NONE
#property indicator_label2  "Down Trend"
#property indicator_type2   DRAW_NONE
#property indicator_label3  "Bullish Trend"
#property indicator_type3   DRAW_NONE
#property indicator_label4  "Bearish Trend"
#property indicator_type4   DRAW_NONE
#property indicator_label5  "SuperTrend"
#property indicator_type5   DRAW_NONE
#property indicator_label6  "Direction (-1 up, 1 down)"
#property indicator_type6   DRAW_NONE
#property indicator_label7  "Cluster (0 high, 1 medium, 2 low)"
#property indicator_type7   DRAW_NONE
#property indicator_label8  "Cluster centroid (ATR)"
#property indicator_type8   DRAW_NONE
#property indicator_label9  "ATR"
#property indicator_type9   DRAW_NONE
//--- plots 10-14: gradient fill, 5 steps (buffers 9-18). DRAW_FILLING does not break at empty values,
//    so each step is ONE continuous two-color fill: color 1 where buffer A > B (line below the body = bull),
//    color 2 where A < B (line above the body = bear)
#property indicator_label10 "Fill 1"
#property indicator_type10  DRAW_FILLING
#property indicator_color10 C'0,255,187',C'255,17,0'
#property indicator_label11 "Fill 2"
#property indicator_type11  DRAW_FILLING
#property indicator_color11 C'0,255,187',C'255,17,0'
#property indicator_label12 "Fill 3"
#property indicator_type12  DRAW_FILLING
#property indicator_color12 C'0,255,187',C'255,17,0'
#property indicator_label13 "Fill 4"
#property indicator_type13  DRAW_FILLING
#property indicator_color13 C'0,255,187',C'255,17,0'
#property indicator_label14 "Fill 5"
#property indicator_type14  DRAW_FILLING
#property indicator_color14 C'0,255,187',C'255,17,0'
//--- plots 15-18: what you see (buffers 19-22 = copies of buffers 0-3)
#property indicator_label15 "Up Trend line"
#property indicator_type15  DRAW_LINE
#property indicator_color15 C'0,255,187'
#property indicator_width15 2
#property indicator_label16 "Down Trend line"
#property indicator_type16  DRAW_LINE
#property indicator_color16 C'255,17,0'
#property indicator_width16 2
#property indicator_label17 "Bullish Trend arrow"
#property indicator_type17  DRAW_ARROW
#property indicator_color17 C'0,255,187'
#property indicator_label18 "Bearish Trend arrow"
#property indicator_type18  DRAW_ARROW
#property indicator_color18 C'255,17,0'

#define NSTEP  5            // gradient steps of the fill (same as MT4)
#define PFX    "AAST5_"     // object name prefix
#define TITLE  "Adaptive SuperTrend K-Means"

enum ENUM_AAST_CORNER
{
   AAST_TOP_RIGHT    = 0, // Top right
   AAST_TOP_LEFT     = 1, // Top left
   AAST_BOTTOM_RIGHT = 2, // Bottom right
   AAST_BOTTOM_LEFT  = 3  // Bottom left
};

input group "SuperTrend Settings"
input int    ATR_Length            = 10;           // ATR Length
input double SuperTrend_Factor     = 3.0;          // SuperTrend Factor
input group "K-Means Settings"
input int    Training_Data_Length  = 100;          // Training Data Length
input double High_Vol_Guess        = 0.75;         // Initial High Volatility Percentile Guess
input double Medium_Vol_Guess      = 0.5;          // Initial Medium Volatility Percentile Guess
input double Low_Vol_Guess         = 0.25;         // Initial Low Volatility Percentile Guess
input group "Appearance"
input int    Transparency_1        = 70;           // Transparency 1 (fill near the line, 0-100)
input int    Transparency_2        = 95;           // Transparency 2 (fill near the candle, 0-100)
input color  Bullish_Color         = C'0,255,187'; // Bullish Color
input color  Bearish_Color         = C'255,17,0';  // Bearish Color
input group "Chart options"
input int    Max_Bars              = 5000;         // Bars to calculate (0 = all history)
input bool   Closed_Bar_Only       = true;         // Arrows and cluster numbers only on closed bars (no repaint)
input bool   Line_Use_Transparency = false;        // Apply Transparency 1 to the line (like the original, fainter)
input int    Line_Width            = 2;            // Line width (1-5)
input bool   Show_Fill             = true;         // Show gradient fill (behind candles)
input int    Fill_Bars             = 1000;         // Bars with fill
input bool   Dark_Boost            = true;         // Stronger fill and label colors on dark charts
input bool   Show_Trend_Arrows     = true;         // Show trend-change arrows
input int    Arrow_Size            = 2;            // Arrow size (1-5)
input bool   Show_Cluster_Labels   = true;         // Show cluster numbers 3/2/1
input int    Max_Labels            = 500;          // Maximum cluster labels (original: 500)
input int    Label_Font_Size       = 8;            // Cluster label font size
input group "Statistics table"
input bool   Show_Table            = true;         // Show statistics table (click its title to fold)
input int    Table_Font_Size       = 9;            // Table font size
input ENUM_AAST_CORNER Table_Corner= AAST_TOP_RIGHT; // Table corner
input int    Table_X               = 12;           // Table distance from the side (px)
input int    Table_Y               = 28;           // Table distance from the top / bottom (px)
input group "Alerts (on the closed bar)"
input bool   Alert_Trend_Shift     = false;        // Alert on bullish/bearish trend shift
input bool   Alert_Volatility      = false;        // Alert on high/medium/low volatility
input bool   Alert_Popup           = true;         // - popup window
input bool   Alert_Sound           = false;        // - sound only (no popup)
input string Alert_Sound_File      = "alert.wav";  // - sound file (Sounds folder)
input bool   Alert_Push            = false;        // - push notification to the MT5 mobile app
input bool   Alert_Email           = false;        // - e-mail (set up in Tools > Options > Email)
input group "EA use"
input bool   Draw_Objects          = true;         // Draw cluster numbers and table (false when called from an EA)

//--- buffers 0-8 (plots 1-9, same numbers as MT4): 0 up line, 1 down line, 2 bullish arrow, 3 bearish arrow,
//    4 SuperTrend, 5 direction (1 = down, -1 = up), 6 cluster (0 high, 1 medium, 2 low, -1 n/a),
//    7 assigned centroid (the ATR used by the band), 8 ATR(ATR_Length)
double UpL[],DnL[],BuA[],BeA[],STb[],DirB[],ClB[],CenB[],ATRb[];
//--- buffers 9-18: fill, step k (0 = next to the line): A = 9+2k (body side), B = 10+2k (line side)
double F0a[],F0b[],F1a[],F1b[],F2a[],F2b[],F3a[],F3b[],F4a[],F4b[];
//--- buffers 19-22: drawn copies of 0-3 (plots 15-18)
double UpV[],DnV[],BuV[],BeV[];
//--- calculation buffers 23-25
double LBb[],UBb[],ATR7b[];

//--- state of bar 0 for the table
double g_a,g_b,g_c,g_vol;
bool   g_an,g_bn,g_cn,g_voln;
int    g_sa,g_sb,g_sc,g_cl,g_dir;
bool   g_haveTable=false;

color    g_bg=clrBlack;
bool     g_draw=true;        // chart objects on/off (off in non-visual testing and when Draw_Objects = false)
bool     g_min=false;        // table folded
int      g_n=0;              // rates_total of the last calculation
datetime g_alertBar=0, g_tableBar=0;
string   g_tableSig="";
// table theme
color    t_bg,t_card,t_head,t_fg,t_muted,t_line;

//+------------------------------------------------------------------+
double NZ(double v){ return(v==EMPTY_VALUE ? 0.0 : v); }
bool GT(double x,double y){ return(x!=EMPTY_VALUE && y!=EMPTY_VALUE && x>y); }
bool LT(double x,double y){ return(x!=EMPTY_VALUE && y!=EMPTY_VALUE && x<y); }
bool EQ(double x,double y){ return(x!=EMPTY_VALUE && y!=EMPTY_VALUE && x==y); }

int  Lum(color c){ return((int)(0.299*(c&0xFF)+0.587*((c>>8)&0xFF)+0.114*((c>>16)&0xFF))); }
bool IsDark(color c){ return(0.299*(c&0xFF)+0.587*((c>>8)&0xFF)+0.114*((c>>16)&0xFF)<128); }

color Mix(color a,color b,double t)          // t=0 -> a, t=1 -> b
{
   int r=(int)MathRound((1-t)*(a&0xFF)+t*(b&0xFF));
   int g=(int)MathRound((1-t)*((a>>8)&0xFF)+t*((b>>8)&0xFF));
   int bl=(int)MathRound((1-t)*((a>>16)&0xFF)+t*((b>>16)&0xFF));
   return((color)(r|(g<<8)|(bl<<16)));
}

//--- blend a color with the chart background: transparency 0..100 (Pine color.new), same as MT4
color Blend(color c,double transp)
{
   double al=1.0-transp/100.0;
   if(Dark_Boost && IsDark(g_bg)) al*=1.8;          // dark background: blending with black looks too dim -> boost
   if(al<0) al=0;
   if(al>1) al=1;
   int r1=(int)(c&0xFF),g1=(int)((c>>8)&0xFF),b1=(int)((c>>16)&0xFF);
   int r0=(int)(g_bg&0xFF),g0=(int)((g_bg>>8)&0xFF),b0=(int)((g_bg>>16)&0xFF);
   int r=(int)MathRound(al*r1+(1-al)*r0);
   int g=(int)MathRound(al*g1+(1-al)*g0);
   int b=(int)MathRound(al*b1+(1-al)*b0);
   return((color)(r|(g<<8)|(b<<16)));
}

//--- plot colors that depend on the chart background (lines with transparency, fill steps)
void ApplyColors()
{
   g_bg=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
   double lt=Line_Use_Transparency ? Transparency_1 : 0;
   PlotIndexSetInteger(14,PLOT_LINE_COLOR,Blend(Bullish_Color,lt));
   PlotIndexSetInteger(15,PLOT_LINE_COLOR,Blend(Bearish_Color,lt));
   //--- wanted color of gradient step k: k = 0 next to the line (Transparency 1), k = NSTEP-1 next to the body (Transparency 2)
   color du[NSTEP],dd[NSTEP];
   for(int k=0;k<NSTEP;k++)
   {
      double tr=Transparency_1+(Transparency_2-Transparency_1)*(k+0.5)/NSTEP;
      du[k]=Blend(Bullish_Color,tr);
      dd[k]=Blend(Bearish_Color,tr);
   }
   //--- MT5 paints DRAW_FILLING as canvas XOR (color XOR background). Fill k covers line .. step k+1, so step j is
   //    covered by fills j..NSTEP-1 and shows bg ^ X_j ^ ... ^ X_last. Solving for "step j shows d[j]":
   //    color_k = d[k] ^ d[k+1] ^ bg, color_last = d[last]. Nested fills have no double-painted seams.
   for(int k=0;k<NSTEP;k++)
   {
      color cu=(k<NSTEP-1) ? (color)(du[k]^du[k+1]^g_bg) : du[k];
      color cd=(k<NSTEP-1) ? (color)(dd[k]^dd[k+1]^g_bg) : dd[k];
      PlotIndexSetInteger(9+k,PLOT_LINE_COLOR,0,cu);   // A > B: line below the body (bull)
      PlotIndexSetInteger(9+k,PLOT_LINE_COLOR,1,cd);   // A < B: line above the body (bear)
   }
}

string GvName(){ return(PFX+"min_"+IntegerToString(ChartID())); }

//+------------------------------------------------------------------+
int OnInit()
{
   //--- reject inputs that would break the calculation
   if(ATR_Length<1 || SuperTrend_Factor<=0 || Training_Data_Length<1 ||
      High_Vol_Guess<0 || High_Vol_Guess>1 || Medium_Vol_Guess<0 || Medium_Vol_Guess>1 ||
      Low_Vol_Guess<0 || Low_Vol_Guess>1 ||
      Transparency_1<0 || Transparency_1>100 || Transparency_2<0 || Transparency_2>100 ||
      Max_Bars<0 || Fill_Bars<0 || Max_Labels<0 || Line_Width<1 || Line_Width>5 ||
      Arrow_Size<1 || Arrow_Size>5 || Label_Font_Size<4 || Table_Font_Size<4 || Table_X<0 || Table_Y<0)
   {
      Print("Adaptive SuperTrend K-Means: wrong inputs. Use ATR Length >= 1, factor > 0, training length >= 1, ",
            "guesses 0..1, transparency 0..100, bar counts >= 0, line width and arrow size 1..5, font sizes >= 4, table offsets >= 0.");
      return(INIT_PARAMETERS_INCORRECT);
   }
   //--- chart objects are useless in non-visual testing (and when an EA calls iCustom)
   g_draw=Draw_Objects && !(MQLInfoInteger(MQL_TESTER) && !MQLInfoInteger(MQL_VISUAL_MODE));

   SetIndexBuffer(0,UpL,INDICATOR_DATA);
   SetIndexBuffer(1,DnL,INDICATOR_DATA);
   SetIndexBuffer(2,BuA,INDICATOR_DATA);
   SetIndexBuffer(3,BeA,INDICATOR_DATA);
   SetIndexBuffer(4,STb,INDICATOR_DATA);
   SetIndexBuffer(5,DirB,INDICATOR_DATA);
   SetIndexBuffer(6,ClB,INDICATOR_DATA);
   SetIndexBuffer(7,CenB,INDICATOR_DATA);
   SetIndexBuffer(8,ATRb,INDICATOR_DATA);
   SetIndexBuffer(9,F0a,INDICATOR_DATA);  SetIndexBuffer(10,F0b,INDICATOR_DATA);
   SetIndexBuffer(11,F1a,INDICATOR_DATA); SetIndexBuffer(12,F1b,INDICATOR_DATA);
   SetIndexBuffer(13,F2a,INDICATOR_DATA); SetIndexBuffer(14,F2b,INDICATOR_DATA);
   SetIndexBuffer(15,F3a,INDICATOR_DATA); SetIndexBuffer(16,F3b,INDICATOR_DATA);
   SetIndexBuffer(17,F4a,INDICATOR_DATA); SetIndexBuffer(18,F4b,INDICATOR_DATA);
   SetIndexBuffer(19,UpV,INDICATOR_DATA);
   SetIndexBuffer(20,DnV,INDICATOR_DATA);
   SetIndexBuffer(21,BuV,INDICATOR_DATA);
   SetIndexBuffer(22,BeV,INDICATOR_DATA);
   SetIndexBuffer(23,LBb,INDICATOR_CALCULATIONS);
   SetIndexBuffer(24,UBb,INDICATOR_CALCULATIONS);
   SetIndexBuffer(25,ATR7b,INDICATOR_CALCULATIONS);
   //--- every buffer is a series (index 0 = current bar), like MT4
   ArraySetAsSeries(UpL,true);  ArraySetAsSeries(DnL,true);  ArraySetAsSeries(BuA,true);  ArraySetAsSeries(BeA,true);
   ArraySetAsSeries(STb,true);  ArraySetAsSeries(DirB,true); ArraySetAsSeries(ClB,true);  ArraySetAsSeries(CenB,true);
   ArraySetAsSeries(ATRb,true);
   ArraySetAsSeries(F0a,true);  ArraySetAsSeries(F0b,true);  ArraySetAsSeries(F1a,true);  ArraySetAsSeries(F1b,true);
   ArraySetAsSeries(F2a,true);  ArraySetAsSeries(F2b,true);  ArraySetAsSeries(F3a,true);  ArraySetAsSeries(F3b,true);
   ArraySetAsSeries(F4a,true);  ArraySetAsSeries(F4b,true);
   ArraySetAsSeries(UpV,true);  ArraySetAsSeries(DnV,true);  ArraySetAsSeries(BuV,true);  ArraySetAsSeries(BeV,true);
   ArraySetAsSeries(LBb,true);  ArraySetAsSeries(UBb,true);  ArraySetAsSeries(ATR7b,true);

   for(int p=0;p<18;p++) PlotIndexSetDouble(p,PLOT_EMPTY_VALUE,EMPTY_VALUE);
   PlotIndexSetInteger(14,PLOT_LINE_WIDTH,Line_Width);
   PlotIndexSetInteger(15,PLOT_LINE_WIDTH,Line_Width);
   //--- arrows: same number of buffers for DRAW_ARROW and DRAW_NONE, so hiding them is safe
   PlotIndexSetInteger(16,PLOT_DRAW_TYPE,Show_Trend_Arrows ? DRAW_ARROW : DRAW_NONE);
   PlotIndexSetInteger(17,PLOT_DRAW_TYPE,Show_Trend_Arrows ? DRAW_ARROW : DRAW_NONE);
   PlotIndexSetInteger(16,PLOT_ARROW,233);
   PlotIndexSetInteger(17,PLOT_ARROW,234);
   PlotIndexSetInteger(16,PLOT_LINE_COLOR,Bullish_Color);
   PlotIndexSetInteger(17,PLOT_LINE_COLOR,Bearish_Color);
   PlotIndexSetInteger(16,PLOT_LINE_WIDTH,Arrow_Size);
   PlotIndexSetInteger(17,PLOT_LINE_WIDTH,Arrow_Size);
   PlotIndexSetInteger(16,PLOT_ARROW_SHIFT,8+2*Arrow_Size);      // labelup: below the line
   PlotIndexSetInteger(17,PLOT_ARROW_SHIFT,-(8+2*Arrow_Size));   // labeldown: above the line
   //--- the drawn copies are not repeated in the Data Window (buffers 0-3 are)
   for(int p=14;p<18;p++) PlotIndexSetInteger(p,PLOT_SHOW_DATA,false);
   //--- fill plots: hidden from the Data Window (the fill is switched off by empty values, never by the draw type)
   for(int k=0;k<NSTEP;k++)
   {
      PlotIndexSetInteger(9+k,PLOT_SHOW_DATA,false);
      PlotIndexSetString(9+k,PLOT_LABEL,"Fill "+IntegerToString(k+1));
   }
   ApplyColors();
   IndicatorSetString(INDICATOR_SHORTNAME,StringFormat("Adaptive SuperTrend K-Means (%d, %s, %d)",
                      ATR_Length,DoubleToString(SuperTrend_Factor,1),Training_Data_Length));
   IndicatorSetInteger(INDICATOR_DIGITS,_Digits);
   g_min=(GlobalVariableCheck(GvName()) && GlobalVariableGet(GvName())>0.5);
   g_alertBar=0; g_tableBar=0; g_tableSig=""; g_haveTable=false;
   return(INIT_SUCCEEDED);
}

void OnDeinit(const int reason)
{
   ObjectsDeleteAll(0,PFX);
   if(reason==REASON_REMOVE && GlobalVariableCheck(GvName())) GlobalVariableDel(GvName());
   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| ta.tr(true) + ta.rma -> ta.atr                                    |
//+------------------------------------------------------------------+
double TrueRange(int s,int n,const double &h[],const double &l[],const double &c[])
{
   if(s>=n-1) return(h[s]-l[s]);
   double c1=c[s+1];
   return(MathMax(MathMax(h[s]-l[s],MathAbs(h[s]-c1)),MathAbs(l[s]-c1)));
}

double RmaAtr(const double &buf[],int s,int n,int len,const double &h[],const double &l[],const double &c[])
{
   int idx=n-1-s;
   if(idx<len-1) return(EMPTY_VALUE);
   if(idx==len-1)
   {
      double sum=0;
      for(int i=len-1;i>=0;i--) sum+=TrueRange(s+i,n,h,l,c);   // add in time order
      return(sum/len);
   }
   double p=buf[s+1];
   if(p==EMPTY_VALUE) return(EMPTY_VALUE);
   double alpha=1.0/len;
   return(alpha*TrueRange(s,n,h,l,c)+(1.0-alpha)*p);
}

//+------------------------------------------------------------------+
//| K-means with 3 clusters, exactly as in the Pine code              |
//+------------------------------------------------------------------+
void KMeans(int s,int n,
            double &a,double &b,double &c,bool &an,bool &bn,bool &cn,
            int &sa,int &sb,int &sc)
{
   int P=Training_Data_Length;
   int idx=n-1-s;
   sa=0; sb=0; sc=0;
   an=true; bn=true; cn=true; a=0; b=0; c=0;
   if(P<1 || idx<P-1) return;           // ta.highest has too few bars -> na

   // ta.highest / ta.lowest (na values skipped)
   double up=-DBL_MAX,lo=DBL_MAX; bool any=false;
   for(int i=0;i<P && s+i<n;i++)
   {
      double v=ATRb[s+i];
      if(v==EMPTY_VALUE) continue;
      any=true;
      if(v>up) up=v;
      if(v<lo) lo=v;
   }
   if(!any) return;
   a=lo+(up-lo)*High_Vol_Guess;   an=false;
   b=lo+(up-lo)*Medium_Vol_Guess; bn=false;
   c=lo+(up-lo)*Low_Vol_Guess;    cn=false;

   double vol=ATRb[s];
   if(!(NZ(vol)>0)) return;             // idx >= P-1 is guaranteed above

   bool run=true;
   int  it=0;
   while(run && it<1000)
   {
      double sumA=0,sumB=0,sumC=0;
      int    nA=0,nB=0,nC=0;
      // Pine loops i = P-1..0 with unshift -> array order i = 0..P-1; averages add in that order
      for(int i=0;i<P;i++)
      {
         if(s+i>=n) break;
         double v=ATRb[s+i];
         if(v==EMPTY_VALUE) continue;   // abs(na - x) = na -> every comparison is false
         double d1=an ? EMPTY_VALUE : MathAbs(v-a);
         double d2=bn ? EMPTY_VALUE : MathAbs(v-b);
         double d3=cn ? EMPTY_VALUE : MathAbs(v-c);
         if(LT(d1,d2) && LT(d1,d3)) { sumA+=v; nA++; }
         if(LT(d2,d1) && LT(d2,d3)) { sumB+=v; nB++; }
         if(LT(d3,d1) && LT(d3,d2)) { sumC+=v; nC++; }
      }
      double na_=0,nb_=0,nc_=0;
      bool   naN=(nA==0),nbN=(nB==0),ncN=(nC==0);   // array.avg of an empty array = na
      if(!naN) na_=sumA/nA;
      if(!nbN) nb_=sumB/nB;
      if(!ncN) nc_=sumC/nC;
      // amean.first() != amean.get(1): false when either side is na
      bool chA=(!naN && !an && na_!=a);
      bool chB=(!nbN && !bn && nb_!=b);
      bool chC=(!ncN && !cn && nc_!=c);
      a=na_; an=naN; b=nb_; bn=nbN; c=nc_; cn=ncN;
      sa=nA; sb=nB; sc=nC;
      run=(chA || chB || chC);
      it++;
   }
}

//+------------------------------------------------------------------+
//| Calculate one bar (shift s) - same code as MT4 CalcBar            |
//+------------------------------------------------------------------+
void CalcBar(int s,int n,int limitK,const double &h[],const double &l[],const double &cl_[])
{
   ATRb[s]=RmaAtr(ATRb,s,n,ATR_Length,h,l,cl_);
   ATR7b[s]=RmaAtr(ATR7b,s,n,7,h,l,cl_);

   //--- cluster + centroid
   double a=0,b=0,c=0; bool an=true,bn=true,cn=true; int sa=0,sb=0,sc=0;
   int cl=-1; double cen=EMPTY_VALUE;
   double vol=ATRb[s];
   if(s<limitK)
   {
      KMeans(s,n,a,b,c,an,bn,cn,sa,sb,sc);
      if(vol!=EMPTY_VALUE)
      {
         double d[3]; bool dn[3]; double cc[3];
         d[0]=an?0:MathAbs(vol-a); dn[0]=an; cc[0]=a;
         d[1]=bn?0:MathAbs(vol-b); dn[1]=bn; cc[1]=b;
         d[2]=cn?0:MathAbs(vol-c); dn[2]=cn; cc[2]=c;
         double mn=DBL_MAX; bool ok=false;
         for(int k=0;k<3;k++) if(!dn[k] && d[k]<mn){ mn=d[k]; ok=true; }
         if(ok) for(int k=0;k<3;k++) if(!dn[k] && d[k]==mn){ cl=k; break; }   // indexof = first position
         if(cl>=0) cen=cc[cl];
      }
   }
   ClB[s]=cl;
   CenB[s]=cen;

   //--- pine_supertrend(fact, assigned_centroid)
   bool   hasPrev=(s+1<n);
   double src=(h[s]+l[s])/2.0;
   double ub=(cen==EMPTY_VALUE) ? EMPTY_VALUE : src+SuperTrend_Factor*cen;
   double lb=(cen==EMPTY_VALUE) ? EMPTY_VALUE : src-SuperTrend_Factor*cen;
   double pLB=hasPrev ? NZ(LBb[s+1]) : 0.0;
   double pUB=hasPrev ? NZ(UBb[s+1]) : 0.0;
   double c1 =hasPrev ? cl_[s+1] : EMPTY_VALUE;
   LBb[s]=(GT(lb,pLB) || LT(c1,pLB)) ? lb : pLB;
   UBb[s]=(LT(ub,pUB) || GT(c1,pUB)) ? ub : pUB;
   double pST=hasPrev ? STb[s+1] : EMPTY_VALUE;
   bool   pCN=(!hasPrev || CenB[s+1]==EMPTY_VALUE);
   int dir;
   if(pCN)                 dir=1;
   else if(EQ(pST,pUB))    dir=GT(cl_[s],UBb[s]) ? -1 : 1;
   else                    dir=LT(cl_[s],LBb[s]) ? 1 : -1;
   double st=(dir==-1) ? LBb[s] : UBb[s];
   STb[s]=st;
   DirB[s]=dir;

   //--- plot
   UpL[s]=(st!=EMPTY_VALUE && cl_[s]>st) ? st : EMPTY_VALUE;
   DnL[s]=(st!=EMPTY_VALUE && cl_[s]<st) ? st : EMPTY_VALUE;

   //--- plotshape crossunder / crossover(dir, 0); none on the forming bar when Closed_Bar_Only
   BuA[s]=EMPTY_VALUE; BeA[s]=EMPTY_VALUE;
   if(hasPrev && st!=EMPTY_VALUE && !(Closed_Bar_Only && s==0))
   {
      double d1=DirB[s+1];
      if(dir<0 && d1>=0) BuA[s]=st;
      if(dir>0 && d1<=0) BeA[s]=st;
   }

   //--- drawn copies (painted after the XOR fill)
   UpV[s]=UpL[s]; DnV[s]=DnL[s]; BuV[s]=BuA[s]; BeV[s]=BeA[s];

   //--- state for the table (current bar)
   if(s==0)
   {
      g_a=a; g_b=b; g_c=c; g_an=an; g_bn=bn; g_cn=cn;
      g_sa=sa; g_sb=sb; g_sc=sc; g_cl=cl; g_dir=dir;
      g_vol=vol; g_voln=(vol==EMPTY_VALUE);
      g_haveTable=true;
   }
}

//+------------------------------------------------------------------+
//| Gradient fill (fill(bodyMiddle, up/downTrend, ...)): NSTEP bands  |
//| from the line (Transparency 1) to (open+close)/2 (Transparency 2) |
//+------------------------------------------------------------------+
void SetFill(int k,int s,double va,double vb)
{
   switch(k)
   {
      case 0: F0a[s]=va; F0b[s]=vb; break;
      case 1: F1a[s]=va; F1b[s]=vb; break;
      case 2: F2a[s]=va; F2b[s]=vb; break;
      case 3: F3a[s]=va; F3b[s]=vb; break;
      default: F4a[s]=va; F4b[s]=vb; break;
   }
}

void ClearFill(int s)
{
   for(int k=0;k<NSTEP;k++) SetFill(k,s,EMPTY_VALUE,EMPTY_VALUE);
}

// one two-color fill per step, nested: A = step k+1 edge, B = the line. Up trend: A > B -> bullish color;
// down trend: A < B -> bearish color. At a flip the band crosses over one bar (Pine leaves that gap empty).
// The fill ends at the body edge (Pine: body middle) because MT5 paints DRAW_FILLING in XOR mode and would
// tint the candle bodies; if the body is on the wrong side of the line the bar gets no area (no wrong color).
void FillBar(int s,int n,const double &o[],const double &c[])
{
   double st=STb[s];
   // barstate.isfirst -> bodyMiddle is na
   if(!Show_Fill || s>=Fill_Bars || s>=n-1 || st==EMPTY_VALUE) { ClearFill(s); return; }
   bool up=(UpL[s]!=EMPTY_VALUE), dn=(DnL[s]!=EMPTY_VALUE);
   double tgt=up ? MathMin(o[s],c[s]) : MathMax(o[s],c[s]);
   if((!up && !dn) || (up && tgt<=st) || (dn && tgt>=st))   // no trend plot / body across the line: no area
   {
      for(int k=0;k<NSTEP;k++) SetFill(k,s,st,st);
      return;
   }
   for(int k=0;k<NSTEP;k++) SetFill(k,s,st+(tgt-st)*(k+1)/NSTEP,st);   // nested: line .. step k+1
}

//+------------------------------------------------------------------+
//| Cluster number label (label.new with style_none)                  |
//+------------------------------------------------------------------+
color LabelColor(int cl,int dir)
{
   // color.from_gradient(cluster+1, 1, 3, transp 30, transp 90)
   double tr=30.0+((cl+1)-1)*(90.0-30.0)/2.0;
   return(Blend(dir>0 ? Bearish_Color : Bullish_Color,tr));
}

// fresh = the label surely does not exist yet (after a full calculation): skip the synchronous ObjectFind
void DrawLabel(int s,datetime t,bool fresh)
{
   string nm=PFX+"L"+IntegerToString((long)t);
   int cl=(int)ClB[s];
   double st=STb[s],a7=ATR7b[s];
   if(cl<0 || st==EMPTY_VALUE || a7==EMPTY_VALUE || (Closed_Bar_Only && s==0))
   {
      if(!fresh && ObjectFind(0,nm)>=0) ObjectDelete(0,nm);
      return;
   }
   int dir=(int)DirB[s];
   double y=(dir>0) ? st+a7 : st-a7;
   if(fresh || ObjectFind(0,nm)<0)
   {
      ObjectCreate(0,nm,OBJ_TEXT,0,t,y);
      ObjectSetInteger(0,nm,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,nm,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,nm,OBJPROP_BACK,false);
      ObjectSetInteger(0,nm,OBJPROP_ANCHOR,ANCHOR_CENTER);
      ObjectSetString(0,nm,OBJPROP_FONT,"Arial");
      ObjectSetInteger(0,nm,OBJPROP_FONTSIZE,Label_Font_Size);
   }
   else ObjectMove(0,nm,0,t,y);
   ObjectSetString(0,nm,OBJPROP_TEXT,IntegerToString(4-(cl+1)));
   ObjectSetInteger(0,nm,OBJPROP_COLOR,LabelColor(cl,dir));
   string lvl=(cl==0) ? "high" : (cl==1) ? "medium" : "low";
   ObjectSetString(0,nm,OBJPROP_TOOLTIP,"Volatility cluster "+IntegerToString(4-(cl+1))+" ("+lvl+"), band ATR "+Fmt(CenB[s],false));
}

// label colors follow the chart background
void RecolorLabels()
{
   if(!g_draw || !Show_Cluster_Labels || g_n<=0) return;
   if(Bars(_Symbol,_Period)!=g_n) return;          // a new bar is pending: OnCalculate redraws soon
   int cnt=MathMin(Max_Labels,g_n);
   datetime t[];
   ArraySetAsSeries(t,true);
   if(CopyTime(_Symbol,_Period,0,cnt,t)!=cnt) return;
   for(int s=0;s<cnt;s++)
   {
      int cl=(int)ClB[s];
      if(cl<0) continue;
      ObjectSetInteger(0,PFX+"L"+IntegerToString((long)t[s]),OBJPROP_COLOR,LabelColor(cl,(int)DirB[s]));
   }
}

//+------------------------------------------------------------------+
//| Statistics table (table.new top_right), foldable, chart colors    |
//+------------------------------------------------------------------+
string Fmt(double v,bool isNa)            // str.format "{0,number,#.##}"; more decimals below 1 (forex ATR)
{
   if(isNa) return("NaN");
   int d=2;
   if(MathAbs(v)<1.0) d=MathMax(2,MathMin(8,_Digits));
   string t=DoubleToString(v,d);
   int L=StringLen(t);
   while(L>0 && StringGetCharacter(t,L-1)=='0') { t=StringSubstr(t,0,L-1); L--; }
   if(L>0 && StringGetCharacter(t,L-1)=='.') t=StringSubstr(t,0,L-1);
   if(t=="-0") t="0";
   return(t);
}

void T_Colors()
{
   t_bg=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
   bool dark=(Lum(t_bg)<128);
   t_fg   = dark ? C'230,233,238' : C'28,32,38';
   t_card = dark ? Mix(t_bg,clrWhite,0.07) : Mix(t_bg,clrBlack,0.04);
   t_head = dark ? Mix(t_bg,clrWhite,0.14) : Mix(t_bg,clrBlack,0.09);
   t_line = dark ? Mix(t_bg,clrWhite,0.22) : Mix(t_bg,clrBlack,0.18);
   t_muted= Mix(t_fg,t_bg,0.42);
}

bool T_Right()  { return(Table_Corner==AAST_TOP_RIGHT || Table_Corner==AAST_BOTTOM_RIGHT); }
bool T_Bottom() { return(Table_Corner==AAST_BOTTOM_RIGHT || Table_Corner==AAST_BOTTOM_LEFT); }
ENUM_BASE_CORNER T_Corner()
{
   if(T_Right()) return(T_Bottom() ? CORNER_RIGHT_LOWER : CORNER_RIGHT_UPPER);
   return(T_Bottom() ? CORNER_LEFT_LOWER : CORNER_LEFT_UPPER);
}
// distance of a point (dx right of the table's left edge / dy below its top edge) from the chosen chart corner
int T_XD(int W,int dx) { return(T_Right() ? Table_X+W-dx : Table_X+dx); }
int T_YD(int H,int dy) { return(T_Bottom() ? Table_Y+H-dy : Table_Y+dy); }

void T_Hide(string nm)
{
   ObjectSetInteger(0,nm,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,nm,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,nm,OBJPROP_BACK,false);
}

// align: 0 left, 1 right, 2 center (of the point dx)
void T_Label(string nm,int W,int H,int dx,int dy,string txt,color c,int fs,bool bold,int align,string tip)
{
   ObjectCreate(0,nm,OBJ_LABEL,0,0,0);          // the table is always rebuilt from scratch (z-order)
   T_Hide(nm);
   ObjectSetInteger(0,nm,OBJPROP_CORNER,T_Corner());
   ObjectSetInteger(0,nm,OBJPROP_ANCHOR,align==1 ? ANCHOR_RIGHT_UPPER : (align==2 ? ANCHOR_UPPER : ANCHOR_LEFT_UPPER));
   ObjectSetInteger(0,nm,OBJPROP_XDISTANCE,T_XD(W,dx));
   ObjectSetInteger(0,nm,OBJPROP_YDISTANCE,T_YD(H,dy));
   ObjectSetString(0,nm,OBJPROP_FONT,bold ? "Segoe UI Semibold" : "Segoe UI");
   ObjectSetInteger(0,nm,OBJPROP_FONTSIZE,fs);
   ObjectSetString(0,nm,OBJPROP_TEXT,(txt=="") ? " " : txt);
   ObjectSetInteger(0,nm,OBJPROP_COLOR,c);
   ObjectSetString(0,nm,OBJPROP_TOOLTIP,(tip=="") ? "\n" : tip);   // "\n" = no tooltip
}

// rectangle label positioned by its upper-left point
void T_Box(string nm,int W,int H,int dx,int dy,int w,int h,color bg,color border,string tip)
{
   ObjectCreate(0,nm,OBJ_RECTANGLE_LABEL,0,0,0);
   T_Hide(nm);
   ObjectSetInteger(0,nm,OBJPROP_BORDER_TYPE,BORDER_FLAT);
   ObjectSetInteger(0,nm,OBJPROP_CORNER,T_Corner());
   ObjectSetInteger(0,nm,OBJPROP_XDISTANCE,T_XD(W,dx));
   ObjectSetInteger(0,nm,OBJPROP_YDISTANCE,T_YD(H,dy));
   ObjectSetInteger(0,nm,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,nm,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,nm,OBJPROP_BGCOLOR,bg);
   ObjectSetInteger(0,nm,OBJPROP_COLOR,border);
   ObjectSetString(0,nm,OBJPROP_TOOLTIP,(tip=="") ? "\n" : tip);   // "\n" = no tooltip
}

int TextW(string s,int &h)
{
   uint w=0,hh=0;
   TextGetSize(s,w,hh);
   h=(int)hh;
   return((int)w);
}

void DrawTable()
{
   if(!g_draw) return;
   if(!Show_Table) { ObjectsDeleteAll(0,PFX+"T"); return; }
   if(!g_haveTable) return;
   T_Colors();
   int fs=MathMax(6,MathMin(16,Table_Font_Size));
   string lvl[3]={"HIGH","MEDIUM","LOW"};
   string av=Fmt(g_vol,g_voln);
   string cur=(g_cl>=0) ? lvl[g_cl]+" (ATR: "+av+")" : "n/a (ATR: "+av+")";
   string tip="Click to fold / unfold the table";

   //--- signature: skip the redraw when nothing visible changed
   string sig=(g_min ? "1" : "0")+"|"+IntegerToString(t_bg)+"|"+cur+"|"+Fmt(g_a,g_an)+"|"+Fmt(g_b,g_bn)+"|"+Fmt(g_c,g_cn)+"|"+
              IntegerToString(g_sa)+"|"+IntegerToString(g_sb)+"|"+IntegerToString(g_sc)+"|"+IntegerToString(fs);
   if(sig==g_tableSig && ObjectFind(0,PFX+"TB")>=0) return;
   g_tableSig=sig;
   ObjectsDeleteAll(0,PFX+"T");                  // rebuild: band and badge must stay below the texts

   int th=0, tmp=0;
   TextSetFont("Segoe UI",-fs*10);
   int pad=10, gap=18;
   int lh=MathMax(fs+10,0);
   string toggle=g_min ? "[ + ]" : "[ - ]";
   TextSetFont("Segoe UI Semibold",-fs*10);
   int toggleW=TextW(toggle,tmp);

   if(g_min)
   {
      string head="Adaptive SuperTrend  |  "+((g_cl>=0) ? lvl[g_cl]+" volatility" : "volatility n/a")+"  |  ATR "+av;   // <= 63 chars
      int hw=TextW(head,th);
      lh=MathMax(lh,th+6);
      int headH=lh+8;
      int W=pad+hw+gap+toggleW+pad, H=headH;
      T_Box(PFX+"TB",W,H,0,0,W,H,t_card,t_line,tip);
      T_Box(PFX+"TH",W,H,0,0,W,headH,t_head,t_line,tip);
      T_Label(PFX+"THT",W,H,pad,(headH-th)/2,head,t_fg,fs,true,0,tip);
      T_Label(PFX+"THB",W,H,W-pad,(headH-th)/2,toggle,t_muted,fs,true,1,tip);
      return;
   }

   //--- cells: the original 4 x 4 table (short column titles, full titles as tooltips)
   string hd[4]={"Cluster (volatility)","Centroid (ATR)","Size","Current volatility"};
   string full[4]={"Cluster Number (Volatility Level)","Cluster Centroid (ATR)",
                   "Cluster Size (No. of Data Points in Each Cluster). As in the original, the High row shows the size of the low cluster and the Low row the size of the high cluster.",
                   "Current Volatility"};
   string t[3][3];
   t[0][0]="3 (High)"; t[1][0]="2 (Medium)"; t[2][0]="1 (Low)";
   t[0][1]=Fmt(g_a,g_an); t[1][1]=Fmt(g_b,g_bn); t[2][1]=Fmt(g_c,g_cn);
   // kept as in the original: the High row shows size_c, the Low row shows size_a
   t[0][2]=IntegerToString(g_sc); t[1][2]=IntegerToString(g_sb); t[2][2]=IntegerToString(g_sa);

   TextSetFont("Segoe UI",-fs*10);
   int cw[4]={0,0,0,0};
   for(int c=0;c<4;c++) { int w=TextW(hd[c],tmp); if(w>cw[c]) cw[c]=w; if(tmp>th) th=tmp; }
   for(int r=0;r<3;r++)
      for(int c=0;c<3;c++) { int w=TextW(t[r][c],tmp); if(w>cw[c]) cw[c]=w; if(tmp>th) th=tmp; }
   TextSetFont("Segoe UI Semibold",-fs*10);
   int bw=TextW("MEDIUM (ATR: "+av+")",tmp)+14;                 // badge width (widest level name)
   if(bw>cw[3]) cw[3]=bw;
   int titleW=TextW(TITLE,tmp);
   int fs2=MathMax(6,fs-1);
   // OBJ_LABEL shows at most 63 characters
   string fn="Last "+IntegerToString(Training_Data_Length)+" ATR("+IntegerToString(ATR_Length)+
             ") values  |  band = hl2 -/+ "+DoubleToString(SuperTrend_Factor,1)+" x centroid";
   TextSetFont("Segoe UI",-fs2*10);
   int fnW=TextW(fn,tmp);
   lh=MathMax(lh,th+7);
   int headH=lh+8;
   int x[4];
   x[0]=pad; x[1]=x[0]+cw[0]+gap; x[2]=x[1]+cw[1]+gap; x[3]=x[2]+cw[2]+gap;
   int need=MathMax(pad+titleW+gap+toggleW+pad,pad+fnW+pad);
   if(x[3]+cw[3]+pad<need) cw[3]=need-pad-x[3];                // the last column takes the spare width
   int W=x[3]+cw[3]+pad;
   int dyHdr=headH+6;
   int dyFoot=dyHdr+4*lh+4;
   int H=dyFoot+lh+2;
   int ty=(lh-th)/2;

   T_Box(PFX+"TB",W,H,0,0,W,H,t_card,t_line,tip);
   T_Box(PFX+"TH",W,H,0,0,W,headH,t_head,t_line,tip);
   T_Label(PFX+"THT",W,H,pad,(headH-th)/2,TITLE,t_fg,fs,true,0,tip);
   T_Label(PFX+"THB",W,H,W-pad,(headH-th)/2,toggle,t_muted,fs,true,1,tip);

   //--- column titles + separator
   for(int c=0;c<4;c++)
   {
      int ax=(c==1 || c==2) ? x[c]+cw[c] : x[c];
      T_Label(PFX+"TC0_"+IntegerToString(c),W,H,ax,dyHdr+ty,hd[c],t_muted,fs,false,(c==1 || c==2) ? 1 : 0,full[c]);
   }
   T_Box(PFX+"TSP",W,H,pad,dyHdr+lh,W-2*pad,1,t_line,t_line,"");

   //--- current cluster: row band + badge (original: chart.fg_color cell with chart.bg_color text)
   if(g_cl>=0)
   {
      int ry=dyHdr+lh*(g_cl+1)+2;
      T_Box(PFX+"TRB",W,H,1,ry,W-2,lh,t_head,t_head,"");
      T_Box(PFX+"TBG",W,H,x[3],ry+2,bw,lh-4,t_fg,t_fg,"Current volatility cluster of the latest bar");
   }

   for(int r=0;r<3;r++)
   {
      int ry=dyHdr+lh*(r+1)+2+ty;
      T_Label(PFX+"TC"+IntegerToString(r+1)+"_0",W,H,x[0],ry,t[r][0],t_fg,fs,false,0,full[0]);
      T_Label(PFX+"TC"+IntegerToString(r+1)+"_1",W,H,x[1]+cw[1],ry,t[r][1],t_fg,fs,false,1,full[1]);
      T_Label(PFX+"TC"+IntegerToString(r+1)+"_2",W,H,x[2]+cw[2],ry,t[r][2],t_fg,fs,false,1,full[2]);
      if(g_cl==r) T_Label(PFX+"TC"+IntegerToString(r+1)+"_3",W,H,x[3]+bw/2,ry,cur,t_card,fs,true,2,full[3]);
   }
   T_Label(PFX+"TFN",W,H,pad,dyFoot+2,fn,t_muted,fs2,false,0,"");
}

//+------------------------------------------------------------------+
//| Alerts on the bar that just closed (barstate.isconfirmed)         |
//+------------------------------------------------------------------+
void DoAlerts(const datetime &time[],const double &close[],int n)
{
   if(!(Alert_Trend_Shift || Alert_Volatility) || n<4) return;
   if(time[0]==g_alertBar) return;
   bool first=(g_alertBar==0);
   g_alertBar=time[0];
   if(first) return;                                  // no alert for history on the first load
   string ev="";
   if(Alert_Trend_Shift)
   {
      if(DirB[1]<0 && DirB[2]>=0) ev="Bullish Trend Shift";
      if(DirB[1]>0 && DirB[2]<=0) ev="Bearish Trend Shift";
   }
   if(Alert_Volatility)
   {
      int c1=(int)ClB[1],c2=(int)ClB[2];
      string v="";
      if(c1==0 && c2!=0) v="High Volatility";
      if(c1==1 && c2!=1) v="Medium Volatility";
      if(c1==2 && c2!=2) v="Low Volatility";
      if(v!="") ev+=(ev=="" ? "" : ", ")+v;
   }
   if(ev=="") return;
   string tf=StringSubstr(EnumToString((ENUM_TIMEFRAMES)_Period),7);
   string msg="Adaptive SuperTrend: "+ev+"  "+_Symbol+" "+tf+"  close "+DoubleToString(close[1],_Digits)+
              "  ("+TimeToString(time[1],TIME_DATE|TIME_MINUTES)+")";
   if(Alert_Popup) Alert(msg);
   else if(Alert_Sound) PlaySound(Alert_Sound_File);
   if(Alert_Push)  SendNotification(msg);
   if(Alert_Email) SendMail("Adaptive SuperTrend "+_Symbol+" "+tf+": "+ev,msg);
}

//+------------------------------------------------------------------+
void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
{
   if(id==CHARTEVENT_OBJECT_CLICK)
   {
      if(!g_draw || !Show_Table) return;
      if(sparam!=PFX+"TH" && sparam!=PFX+"THT" && sparam!=PFX+"THB" && sparam!=PFX+"TB") return;
      g_min=!g_min;
      GlobalVariableSet(GvName(),g_min ? 1.0 : 0.0);
      ObjectsDeleteAll(0,PFX+"T");
      g_tableSig="";
      DrawTable();
      ChartRedraw(0);
      return;
   }
   if(id!=CHARTEVENT_CHART_CHANGE) return;
   color bg=(color)ChartGetInteger(0,CHART_COLOR_BACKGROUND);
   if(bg!=g_bg)
   {
      ApplyColors();          // fill and line colors are blended with the background
      RecolorLabels();
   }
   DrawTable();
   ChartRedraw(0);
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
   int n=rates_total;
   if(n<2) return(0);
   ArraySetAsSeries(time,true); ArraySetAsSeries(open,true); ArraySetAsSeries(high,true);
   ArraySetAsSeries(low,true);  ArraySetAsSeries(close,true);
   int limitK=(Max_Bars>0) ? MathMin(Max_Bars,n) : n;
   bool full=(prev_calculated<=0 || n-prev_calculated>1);
   int start=full ? n-1 : n-prev_calculated;       // full: whole history (the RMA needs it); else 0 (tick) or 1 (new bar)
   if(full)
   {
      if(g_draw) ObjectsDeleteAll(0,PFX+"L");
      if(MQLInfoInteger(MQL_TESTER))
         PrintFormat("Adaptive SuperTrend K-Means: full calculation, %d bars, K-means from bar %d (%s)",
                     n,n-limitK,TimeToString(time[limitK-1],TIME_DATE|TIME_MINUTES));
   }

   bool lab=g_draw && Show_Cluster_Labels;
   for(int s=start;s>=0;s--)
   {
      CalcBar(s,n,limitK,high,low,close);
      FillBar(s,n,open,close);
      if(lab && s<Max_Labels) DrawLabel(s,time[s],full);
   }
   if(!full && start>=1)
   {
      if(Fill_Bars<n) ClearFill(Fill_Bars);                 // fill stays on the last Fill_Bars bars
      if(lab && Max_Labels<n)                                // keep only the last Max_Labels labels
      {
         string old=PFX+"L"+IntegerToString((long)time[Max_Labels]);
         if(ObjectFind(0,old)>=0) ObjectDelete(0,old);
      }
   }
   g_n=n;

   DoAlerts(time,close,n);

   if(g_draw)
   {
      if(full || time[0]!=g_tableBar)                        // recreate the table so it stays above new labels
      {
         ObjectsDeleteAll(0,PFX+"T");
         g_tableSig="";
         g_tableBar=time[0];
      }
      DrawTable();
   }
   return(n);
}
//+------------------------------------------------------------------+

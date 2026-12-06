//+------------------------------------------------------------------+
//|                                             MTF_Trend_Matrix.mq5 |
//|  Multi-symbol, multi-timeframe trend dashboard.                   |
//|  Each cell shows the EMA trend state and ADX strength for one     |
//|  symbol on one timeframe. Click a symbol name to open it.         |
//|  The indicator only reads data and draws a panel. It never trades.|
//+------------------------------------------------------------------+
#property copyright   "Teddy Meyn"
#property link        "https://www.mql5.com/en/users/teddymeyn"
#property version     "1.00"
#property description "Trend matrix: EMA direction + ADX strength for several symbols across several timeframes."
#property description "Click a symbol name to switch the chart. Reads data only, never trades."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//--- corner choice for the panel
enum ENUM_PANEL_CORNER
  {
   PANEL_TOP_LEFT     = 0, // Top left
   PANEL_TOP_RIGHT    = 1, // Top right
   PANEL_BOTTOM_LEFT  = 2, // Bottom left
   PANEL_BOTTOM_RIGHT = 3  // Bottom right
  };

//--- inputs
input group "Symbols and timeframes"
input string            InpSymbols     = "CURRENT,XAUUSD,EURUSD,GBPUSD,USDJPY,AUDUSD"; // Symbols (comma separated, CURRENT = chart symbol)
input string            InpTimeframes  = "M5,M15,H1,H4,D1";  // Timeframes (comma separated)
input group "Trend rules"
input int               InpFastEMA     = 20;    // Fast EMA period
input int               InpSlowEMA     = 50;    // Slow EMA period
input int               InpADXPeriod   = 14;    // ADX period
input double            InpADXMin      = 20.0;  // ADX below this = ranging
input bool              InpUseClosedBar= true;  // Use last closed bar (no flicker)
input group "Panel"
input ENUM_PANEL_CORNER InpCorner      = PANEL_TOP_LEFT; // Panel corner
input int               InpX           = 10;    // X offset (pixels)
input int               InpY           = 25;    // Y offset (pixels)
input int               InpFontSize    = 9;     // Font size
input int               InpRefreshSec  = 2;     // Refresh interval (seconds)
input color             InpBgColor     = C'22,27,34';   // Background
input color             InpTextColor   = C'201,209,217';// Text
input color             InpStrongUp    = C'35,134,54';  // Strong up cell
input color             InpWeakUp      = C'26,74,46';   // Weak up cell
input color             InpStrongDn    = C'176,42,55';  // Strong down cell
input color             InpWeakDn      = C'92,33,40';   // Weak down cell
input color             InpRangeCol    = C'48,54,61';   // Ranging / no data cell

//--- internal state
#define PFX "MTFTM_"
#define MAX_SYM 12
#define MAX_TF  9

string           g_sym[];       // resolved symbol names
ENUM_TIMEFRAMES  g_tf[];        // resolved timeframes
string           g_tfName[];    // timeframe labels
int              g_hFast[];     // EMA fast handles  [s*MAX_TF+t]
int              g_hSlow[];     // EMA slow handles
int              g_hAdx[];      // ADX handles
int              g_nSym = 0;
int              g_nTf  = 0;
int              g_cellW = 0, g_cellH = 0, g_symW = 0;

//+------------------------------------------------------------------+
//| Convert a text like "H4" into a timeframe                        |
//+------------------------------------------------------------------+
bool ParseTf(string s, ENUM_TIMEFRAMES &tf)
  {
   StringToUpper(s);
   StringTrimLeft(s);
   StringTrimRight(s);
   if(s=="M1")  { tf=PERIOD_M1;  return true; }
   if(s=="M5")  { tf=PERIOD_M5;  return true; }
   if(s=="M15") { tf=PERIOD_M15; return true; }
   if(s=="M30") { tf=PERIOD_M30; return true; }
   if(s=="H1")  { tf=PERIOD_H1;  return true; }
   if(s=="H4")  { tf=PERIOD_H4;  return true; }
   if(s=="D1")  { tf=PERIOD_D1;  return true; }
   if(s=="W1")  { tf=PERIOD_W1;  return true; }
   if(s=="MN1" || s=="MN") { tf=PERIOD_MN1; return true; }
   return false;
  }

//+------------------------------------------------------------------+
//| Find a symbol on this broker, trying common suffix variants      |
//+------------------------------------------------------------------+
string ResolveSymbol(string s)
  {
   StringTrimLeft(s);
   StringTrimRight(s);
   if(s=="") return "";
   string up=s;
   StringToUpper(up);
   if(up=="CURRENT") return _Symbol;
   bool custom=false;
   if(SymbolExist(s,custom)) return s;
   //--- try the chart symbol's suffix, e.g. "EURUSD.m" -> "XAUUSD.m"
   string base=_Symbol;
   if(StringLen(base)>6)
     {
      string suffix=StringSubstr(base,6);
      if(SymbolExist(s+suffix,custom)) return s+suffix;
     }
   return "";
  }

//+------------------------------------------------------------------+
//| Indicator initialisation                                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpFastEMA<1 || InpSlowEMA<=InpFastEMA || InpADXPeriod<1)
     {
      Print("MTF Trend Matrix: Slow EMA must be greater than Fast EMA, periods must be positive.");
      return INIT_PARAMETERS_INCORRECT;
     }
   //--- symbols
   string parts[];
   int n=StringSplit(InpSymbols,',',parts);
   ArrayResize(g_sym,0);
   for(int i=0;i<n && g_nSym<MAX_SYM;i++)
     {
      string r=ResolveSymbol(parts[i]);
      if(r=="")
        {
         PrintFormat("MTF Trend Matrix: symbol '%s' not found on this broker, skipped.",parts[i]);
         continue;
        }
      bool dup=false;
      for(int k=0;k<g_nSym;k++) if(g_sym[k]==r) dup=true;
      if(dup) continue;
      SymbolSelect(r,true);
      ArrayResize(g_sym,g_nSym+1);
      g_sym[g_nSym++]=r;
     }
   //--- timeframes
   n=StringSplit(InpTimeframes,',',parts);
   for(int i=0;i<n && g_nTf<MAX_TF;i++)
     {
      ENUM_TIMEFRAMES tf;
      if(!ParseTf(parts[i],tf))
        {
         PrintFormat("MTF Trend Matrix: timeframe '%s' not recognised, skipped.",parts[i]);
         continue;
        }
      ArrayResize(g_tf,g_nTf+1);
      ArrayResize(g_tfName,g_nTf+1);
      g_tf[g_nTf]=tf;
      string nm=parts[i];
      StringTrimLeft(nm);
      StringTrimRight(nm);
      StringToUpper(nm);
      g_tfName[g_nTf]=nm;
      g_nTf++;
     }
   if(g_nSym==0 || g_nTf==0)
     {
      Print("MTF Trend Matrix: no valid symbols or timeframes.");
      return INIT_PARAMETERS_INCORRECT;
     }
   //--- create indicator handles once
   int total=MAX_SYM*MAX_TF;
   ArrayResize(g_hFast,total);
   ArrayResize(g_hSlow,total);
   ArrayResize(g_hAdx,total);
   ArrayInitialize(g_hFast,INVALID_HANDLE);
   ArrayInitialize(g_hSlow,INVALID_HANDLE);
   ArrayInitialize(g_hAdx,INVALID_HANDLE);
   for(int s=0;s<g_nSym;s++)
      for(int t=0;t<g_nTf;t++)
        {
         int idx=s*MAX_TF+t;
         g_hFast[idx]=iMA(g_sym[s],g_tf[t],InpFastEMA,0,MODE_EMA,PRICE_CLOSE);
         g_hSlow[idx]=iMA(g_sym[s],g_tf[t],InpSlowEMA,0,MODE_EMA,PRICE_CLOSE);
         g_hAdx[idx] =iADX(g_sym[s],g_tf[t],InpADXPeriod);
        }
   //--- layout sizes scale with font size
   g_cellW=InpFontSize*7;
   g_cellH=InpFontSize*2+6;
   g_symW =InpFontSize*10;
   BuildPanel();
   EventSetTimer(MathMax(1,InpRefreshSec));
   UpdatePanel();
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
//| Clean up                                                         |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   for(int i=0;i<ArraySize(g_hFast);i++)
     {
      if(g_hFast[i]!=INVALID_HANDLE) IndicatorRelease(g_hFast[i]);
      if(g_hSlow[i]!=INVALID_HANDLE) IndicatorRelease(g_hSlow[i]);
      if(g_hAdx[i] !=INVALID_HANDLE) IndicatorRelease(g_hAdx[i]);
     }
   ObjectsDeleteAll(0,PFX);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Nothing is plotted; the panel refreshes on the timer             |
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
   return rates_total;
  }

void OnTimer()
  {
   UpdatePanel();
  }

//+------------------------------------------------------------------+
//| Click a symbol name to switch the chart to it                     |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(id!=CHARTEVENT_OBJECT_CLICK) return;
   if(StringFind(sparam,PFX+"sym_")!=0) return;
   int s=(int)StringToInteger(StringSubstr(sparam,StringLen(PFX+"sym_")));
   if(s>=0 && s<g_nSym && g_sym[s]!=_Symbol)
      ChartSetSymbolPeriod(0,g_sym[s],_Period);
  }

//+------------------------------------------------------------------+
//| Helpers to place objects relative to the chosen corner           |
//+------------------------------------------------------------------+
ENUM_BASE_CORNER BaseCorner()
  {
   switch(InpCorner)
     {
      case PANEL_TOP_RIGHT:    return CORNER_RIGHT_UPPER;
      case PANEL_BOTTOM_LEFT:  return CORNER_LEFT_LOWER;
      case PANEL_BOTTOM_RIGHT: return CORNER_RIGHT_LOWER;
      default:                 return CORNER_LEFT_UPPER;
     }
  }

int PanelW() { return g_symW + g_nTf*g_cellW + g_cellW + 8; }
int PanelH() { return (g_nSym+2)*g_cellH + 22; }

//--- convert panel-local coordinates (top-left origin) to corner coordinates
void ToCorner(int lx,int ly,int w,int h,int &x,int &y)
  {
   bool right =(InpCorner==PANEL_TOP_RIGHT || InpCorner==PANEL_BOTTOM_RIGHT);
   bool bottom=(InpCorner==PANEL_BOTTOM_LEFT || InpCorner==PANEL_BOTTOM_RIGHT);
   x = right  ? InpX + PanelW() - lx      : InpX + lx;
   y = bottom ? InpY + PanelH() - ly      : InpY + ly;
   if(right)  x -= 0;
   if(bottom) y -= 0;
  }

void Rect(string name,int lx,int ly,int w,int h,color bg,color border)
  {
   int x,y;
   ToCorner(lx,ly,w,h,x,y);
   bool right =(InpCorner==PANEL_TOP_RIGHT || InpCorner==PANEL_BOTTOM_RIGHT);
   bool bottom=(InpCorner==PANEL_BOTTOM_LEFT || InpCorner==PANEL_BOTTOM_RIGHT);
   if(ObjectFind(0,name)<0) ObjectCreate(0,name,OBJ_RECTANGLE_LABEL,0,0,0);
   ObjectSetInteger(0,name,OBJPROP_CORNER,BaseCorner());
   //--- rectangle labels anchor at their top-left, so shift for right/bottom corners
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,h);
   if(right)  ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   if(bottom) ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,bg);
   ObjectSetInteger(0,name,OBJPROP_BORDER_TYPE,BORDER_FLAT);
   ObjectSetInteger(0,name,OBJPROP_COLOR,border);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
  }

void Text(string name,int lx,int ly,string txt,color clr,bool bold=false,bool center=true)
  {
   int x,y;
   ToCorner(lx,ly,0,0,x,y);
   if(ObjectFind(0,name)<0) ObjectCreate(0,name,OBJ_LABEL,0,0,0);
   ObjectSetInteger(0,name,OBJPROP_CORNER,BaseCorner());
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,center ? ANCHOR_CENTER : ANCHOR_LEFT);
   ObjectSetString(0,name,OBJPROP_TEXT,txt);
   ObjectSetString(0,name,OBJPROP_FONT,bold ? "Arial Bold" : "Arial");
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,InpFontSize);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
  }

//+------------------------------------------------------------------+
//| Draw the static parts of the panel                               |
//+------------------------------------------------------------------+
void BuildPanel()
  {
   ObjectsDeleteAll(0,PFX);
   bool right =(InpCorner==PANEL_TOP_RIGHT || InpCorner==PANEL_BOTTOM_RIGHT);
   bool bottom=(InpCorner==PANEL_BOTTOM_LEFT || InpCorner==PANEL_BOTTOM_RIGHT);
   //--- background: for right/bottom corners, distances are measured to the object's far edge
   int bx = right  ? InpX + PanelW() : InpX;
   int by = bottom ? InpY + PanelH() : InpY;
   string bg=PFX+"bg";
   ObjectCreate(0,bg,OBJ_RECTANGLE_LABEL,0,0,0);
   ObjectSetInteger(0,bg,OBJPROP_CORNER,BaseCorner());
   ObjectSetInteger(0,bg,OBJPROP_XDISTANCE,bx);
   ObjectSetInteger(0,bg,OBJPROP_YDISTANCE,by);
   ObjectSetInteger(0,bg,OBJPROP_XSIZE,PanelW());
   ObjectSetInteger(0,bg,OBJPROP_YSIZE,PanelH());
   ObjectSetInteger(0,bg,OBJPROP_BGCOLOR,InpBgColor);
   ObjectSetInteger(0,bg,OBJPROP_BORDER_TYPE,BORDER_FLAT);
   ObjectSetInteger(0,bg,OBJPROP_COLOR,C'60,66,74');
   ObjectSetInteger(0,bg,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,bg,OBJPROP_HIDDEN,true);

   int y0=4;
   Text(PFX+"title",8,y0+g_cellH/2,"MTF Trend Matrix  EMA "+IntegerToString(InpFastEMA)+"/"+
        IntegerToString(InpSlowEMA)+"  ADX "+IntegerToString(InpADXPeriod),InpTextColor,true,false);
   int yh=y0+g_cellH;
   Text(PFX+"hdr_sym",8,yh+g_cellH/2,"Symbol",C'139,148,158',true,false);
   for(int t=0;t<g_nTf;t++)
      Text(PFX+"hdr_tf"+IntegerToString(t),g_symW+t*g_cellW+g_cellW/2,yh+g_cellH/2,g_tfName[t],C'139,148,158',true);
   Text(PFX+"hdr_sc",g_symW+g_nTf*g_cellW+g_cellW/2,yh+g_cellH/2,"Bias",C'139,148,158',true);
   for(int s=0;s<g_nSym;s++)
     {
      int yr=yh+(s+1)*g_cellH;
      Text(PFX+"sym_"+IntegerToString(s),8,yr+g_cellH/2,g_sym[s],
           g_sym[s]==_Symbol ? clrGold : InpTextColor,g_sym[s]==_Symbol,false);
      ObjectSetInteger(0,PFX+"sym_"+IntegerToString(s),OBJPROP_SELECTABLE,true); // clickable
     }
   Text(PFX+"foot",8,yh+(g_nSym+1)*g_cellH+10,"Bright = strong, dim = weak, grey = ranging",
        C'110,118,129',false,false);
   ObjectSetInteger(0,PFX+"foot",OBJPROP_FONTSIZE,MathMax(6,InpFontSize-2));
  }

//+------------------------------------------------------------------+
//| Read one value from an indicator buffer                           |
//+------------------------------------------------------------------+
bool ReadVal(int handle,int buffer,int shift,double &val)
  {
   if(handle==INVALID_HANDLE) return false;
   double b[1];
   if(CopyBuffer(handle,buffer,shift,1,b)!=1) return false;
   val=b[0];
   return (val!=EMPTY_VALUE);
  }

//+------------------------------------------------------------------+
//| Evaluate one cell. Returns +2 strong up, +1 weak up, 0 range,    |
//| -1 weak down, -2 strong down, 99 = no data yet                   |
//+------------------------------------------------------------------+
int Evaluate(int s,int t,double &adx)
  {
   int idx=s*MAX_TF+t;
   int shift=InpUseClosedBar ? 1 : 0;
   double fast,slow,close[1];
   adx=0.0;
   if(!ReadVal(g_hFast[idx],0,shift,fast)) return 99;
   if(!ReadVal(g_hSlow[idx],0,shift,slow)) return 99;
   if(!ReadVal(g_hAdx[idx],0,shift,adx))   return 99;
   if(CopyClose(g_sym[s],g_tf[t],shift,1,close)!=1) return 99;
   int dir = fast>slow ? 1 : (fast<slow ? -1 : 0);
   if(dir==0 || adx<InpADXMin) return 0;
   //--- strong when price is also on the trend side of the fast EMA
   bool withPrice = (dir>0 && close[0]>fast) || (dir<0 && close[0]<fast);
   return withPrice ? 2*dir : dir;
  }

//+------------------------------------------------------------------+
//| Refresh all cells                                                |
//+------------------------------------------------------------------+
void UpdatePanel()
  {
   int yh=4+g_cellH;
   for(int s=0;s<g_nSym;s++)
     {
      int yr=yh+(s+1)*g_cellH;
      int score=0, valid=0;
      for(int t=0;t<g_nTf;t++)
        {
         double adx;
         int st=Evaluate(s,t,adx);
         color bg=InpRangeCol;
         string txt="...";
         if(st!=99)
           {
            valid++;
            score+= st>0 ? 1 : (st<0 ? -1 : 0);
            if(st==2)       bg=InpStrongUp;
            else if(st==1)  bg=InpWeakUp;
            else if(st==-1) bg=InpWeakDn;
            else if(st==-2) bg=InpStrongDn;
            string arrow = st>0 ? "Up" : (st<0 ? "Dn" : "Rng");
            txt=arrow+" "+IntegerToString((int)MathRound(adx));
           }
         string id=IntegerToString(s)+"_"+IntegerToString(t);
         int lx=g_symW+t*g_cellW;
         int x,y;
         //--- cell rectangle (drawn 1px inside the grid)
         bool right =(InpCorner==PANEL_TOP_RIGHT || InpCorner==PANEL_BOTTOM_RIGHT);
         bool bottom=(InpCorner==PANEL_BOTTOM_LEFT || InpCorner==PANEL_BOTTOM_RIGHT);
         ToCorner(right ? lx+1 : lx+1, bottom ? yr+1 : yr+1,0,0,x,y);
         string rn=PFX+"cell_"+id;
         if(ObjectFind(0,rn)<0)
           {
            ObjectCreate(0,rn,OBJ_RECTANGLE_LABEL,0,0,0);
            ObjectSetInteger(0,rn,OBJPROP_CORNER,BaseCorner());
            ObjectSetInteger(0,rn,OBJPROP_XSIZE,g_cellW-2);
            ObjectSetInteger(0,rn,OBJPROP_YSIZE,g_cellH-2);
            ObjectSetInteger(0,rn,OBJPROP_BORDER_TYPE,BORDER_FLAT);
            ObjectSetInteger(0,rn,OBJPROP_SELECTABLE,false);
            ObjectSetInteger(0,rn,OBJPROP_HIDDEN,true);
           }
         ObjectSetInteger(0,rn,OBJPROP_XDISTANCE,x);
         ObjectSetInteger(0,rn,OBJPROP_YDISTANCE,y);
         ObjectSetInteger(0,rn,OBJPROP_BGCOLOR,bg);
         ObjectSetInteger(0,rn,OBJPROP_COLOR,bg);
         Text(PFX+"txt_"+id,lx+g_cellW/2,yr+g_cellH/2,txt,clrWhite,MathAbs(st)==2);
        }
      //--- bias column: how many timeframes agree
      string sc="...";
      color  scc=InpTextColor;
      if(valid>0)
        {
         sc=(score>0 ? "+" : "")+IntegerToString(score)+"/"+IntegerToString(valid);
         scc= score>=valid-1 && score>0 ? C'63,185,80' :
              (score<=-(valid-1) && score<0 ? C'248,81,73' : InpTextColor);
        }
      Text(PFX+"sc_"+IntegerToString(s),g_symW+g_nTf*g_cellW+g_cellW/2,yr+g_cellH/2,sc,scc,true);
     }
   ChartRedraw();
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//|                                           FXEA_MTF_Dashboard.mq5 |
//|                                                        FXEA365   |
//|         Multi-timeframe EMA trend dashboard                      |
//+------------------------------------------------------------------+
#property copyright "FXEA365"
#property link      "https://www.mql5.com/en/users/app.develop.sk"
#property version   "1.10"
#property description "Multi-timeframe trend dashboard."
#property description "Compares a fast and a slow EMA on M5, M15, M30, H1, H4 and D1"
#property description "and shows the trend direction of each timeframe in one panel."
#property indicator_chart_window
#property indicator_plots   0
#property indicator_buffers 0

input int              InpEmaFast   = 20;                // Fast EMA period
input int              InpEmaSlow   = 50;                // Slow EMA period
input ENUM_BASE_CORNER InpCorner    = CORNER_LEFT_UPPER; // Panel corner
input int              InpX         = 20;                // X offset from the corner (px at 96 dpi)
input int              InpY         = 30;                // Y offset from the corner (px at 96 dpi)
input int              InpFontSize  = 10;                // Font size
input color            InpUpColor   = clrLimeGreen;      // Uptrend colour
input color            InpDownColor = clrTomato;         // Downtrend colour
input color            InpFlatColor = clrSilver;         // Neutral colour
input color            InpTextColor = clrWhiteSmoke;     // Label colour
input color            InpBgColor   = clrBlack;          // Panel background colour

string          g_prefix   = "FXEA_MTFD_";
ENUM_TIMEFRAMES g_tf[]     = {PERIOD_M5,PERIOD_M15,PERIOD_M30,PERIOD_H1,PERIOD_H4,PERIOD_D1};
string          g_tfname[] = {"M5","M15","M30","H1","H4","D1"};
int             g_hfast[];
int             g_hslow[];
int             g_rows     = 6;

double g_k = 1.0;   // DPI scale (1.0 at 96 dpi)
int    g_w = 0;     // panel width in pixels
int    g_h = 0;     // panel height in pixels
//+------------------------------------------------------------------+
//| Scale a 96-dpi pixel value to the screen DPI                     |
//+------------------------------------------------------------------+
int S(int v)
  {
   return((int)MathRound(v*g_k));
  }
//+------------------------------------------------------------------+
//| Panel-local X coordinate -> distance from the selected corner    |
//+------------------------------------------------------------------+
int PX(int lx)
  {
   bool right = (InpCorner==CORNER_RIGHT_UPPER || InpCorner==CORNER_RIGHT_LOWER);
   return(right ? S(InpX)+g_w-lx : S(InpX)+lx);
  }
//+------------------------------------------------------------------+
//| Panel-local Y coordinate -> distance from the selected corner    |
//+------------------------------------------------------------------+
int PY(int ly)
  {
   bool lower = (InpCorner==CORNER_LEFT_LOWER || InpCorner==CORNER_RIGHT_LOWER);
   return(lower ? S(InpY)+g_h-ly : S(InpY)+ly);
  }
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   ArrayResize(g_hfast,g_rows);
   ArrayResize(g_hslow,g_rows);
   ArrayInitialize(g_hfast,INVALID_HANDLE);
   ArrayInitialize(g_hslow,INVALID_HANDLE);
//--- one pair of EMA handles per timeframe
   for(int i=0; i<g_rows; i++)
     {
      g_hfast[i] = iMA(_Symbol,g_tf[i],InpEmaFast,0,MODE_EMA,PRICE_CLOSE);
      g_hslow[i] = iMA(_Symbol,g_tf[i],InpEmaSlow,0,MODE_EMA,PRICE_CLOSE);
      if(g_hfast[i]==INVALID_HANDLE || g_hslow[i]==INVALID_HANDLE)
        {
         Print("FXEA MTF Dashboard: failed to create indicator handles");
         return(INIT_FAILED);
        }
     }
   IndicatorSetString(INDICATOR_SHORTNAME,"FXEA MTF Dashboard");
   BuildPanel();
   EventSetTimer(5);
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   for(int i=0; i<ArraySize(g_hfast); i++)
     {
      if(g_hfast[i]!=INVALID_HANDLE)
         IndicatorRelease(g_hfast[i]);
      if(g_hslow[i]!=INVALID_HANDLE)
         IndicatorRelease(g_hslow[i]);
     }
   ObjectsDeleteAll(0,g_prefix);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,const int prev_calculated,
                const datetime &time[],const double &open[],
                const double &high[],const double &low[],
                const double &close[],const long &tick_volume[],
                const long &volume[],const int &spread[])
  {
   RefreshPanel();
   return(rates_total);
  }
//+------------------------------------------------------------------+
//| Timer: refresh the values when no ticks arrive                   |
//+------------------------------------------------------------------+
void OnTimer()
  {
   RefreshPanel();
  }
//+------------------------------------------------------------------+
//| Create the background, the title and one label pair per timeframe|
//+------------------------------------------------------------------+
void BuildPanel()
  {
   g_k = TerminalInfoInteger(TERMINAL_SCREEN_DPI)/96.0;
   int pad  = S(10);
   int rowH = S(InpFontSize+12);
   g_w = S(170);
   g_h = rowH*(g_rows+1)+S(16);
   RectLabel(g_prefix+"BG",PX(0),PY(0),g_w,g_h,InpBgColor);
   TextLabel(g_prefix+"TITLE",PX(pad),PY(pad),"MTF Trend",InpTextColor);
   for(int i=0; i<g_rows; i++)
     {
      int y = pad+rowH*(i+1);
      TextLabel(g_prefix+"TF"+(string)i,PX(pad),PY(y),g_tfname[i],InpTextColor);
      TextLabel(g_prefix+"ST"+(string)i,PX(pad+S(78)),PY(y),"...",InpFlatColor);
     }
   RefreshPanel();
  }
//+------------------------------------------------------------------+
//| Compare the EMAs of the last closed bar on each timeframe        |
//+------------------------------------------------------------------+
void RefreshPanel()
  {
   for(int i=0; i<g_rows; i++)
     {
      double f[1],s[1];
      string txt = "...";
      color  c   = InpFlatColor;
      if(CopyBuffer(g_hfast[i],0,1,1,f)==1 && CopyBuffer(g_hslow[i],0,1,1,s)==1)
        {
         if(f[0]>s[0])
           {
            txt = "UP";
            c   = InpUpColor;
           }
         else
            if(f[0]<s[0])
              {
               txt = "DOWN";
               c   = InpDownColor;
              }
            else
              {
               txt = "FLAT";
               c   = InpFlatColor;
              }
        }
      string name = g_prefix+"ST"+(string)i;
      ObjectSetString(0,name,OBJPROP_TEXT,txt);
      ObjectSetInteger(0,name,OBJPROP_COLOR,c);
     }
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//| Create or update a text label                                    |
//+------------------------------------------------------------------+
void TextLabel(string name,int x,int y,string text,color clr)
  {
   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_LABEL,0,0,0);
   ObjectSetInteger(0,name,OBJPROP_CORNER,InpCorner);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,InpFontSize);
   ObjectSetString(0,name,OBJPROP_FONT,"Arial");
   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
  }
//+------------------------------------------------------------------+
//| Create or update the background rectangle                        |
//+------------------------------------------------------------------+
void RectLabel(string name,int x,int y,int w,int h,color bg)
  {
   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_RECTANGLE_LABEL,0,0,0);
   ObjectSetInteger(0,name,OBJPROP_CORNER,InpCorner);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,bg);
   ObjectSetInteger(0,name,OBJPROP_BORDER_TYPE,BORDER_FLAT);
   ObjectSetInteger(0,name,OBJPROP_COLOR,bg);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
  }
//+------------------------------------------------------------------+

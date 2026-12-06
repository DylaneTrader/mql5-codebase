//+------------------------------------------------------------------+
//|                                           FXEA_ATR_Lot_Panel.mq5 |
//|                                                        FXEA365   |
//|         ATR volatility and position size calculator panel        |
//+------------------------------------------------------------------+
#property copyright "FXEA365"
#property link      "https://www.mql5.com/en/users/app.develop.sk"
#property version   "1.20"
#property description "ATR volatility and position-size calculator panel."
#property description "Suggests a stop-loss distance from the ATR and a lot size from the risk %."
#property description "The values are informational only. The indicator does not trade."
#property indicator_chart_window
#property indicator_plots   0
#property indicator_buffers 0

input int              InpAtrPeriod   = 14;                 // ATR period
input double           InpRiskPercent = 1.0;                // Risk per trade (% of balance)
input double           InpAtrSlMult   = 1.5;                // Suggested stop loss = ATR x this multiple
input ENUM_BASE_CORNER InpCorner      = CORNER_RIGHT_UPPER; // Panel corner
input int              InpX           = 20;                 // X offset from the corner (px at 96 dpi)
input int              InpY           = 30;                 // Y offset from the corner (px at 96 dpi)
input int              InpFontSize    = 10;                 // Font size
input color            InpTextColor   = clrWhiteSmoke;      // Label colour
input color            InpValueColor  = clrGold;            // Value colour
input color            InpBgColor     = clrBlack;           // Panel background colour

string g_prefix   = "FXEA_ATRP_";
int    g_hatr     = INVALID_HANDLE;
string g_labels[] = {"ATR","ATR (pips)","Suggested SL (pips)","Risk amount","Suggested lot"};
int    g_rows     = 5;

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
   g_hatr = iATR(_Symbol,PERIOD_CURRENT,InpAtrPeriod);
   if(g_hatr==INVALID_HANDLE)
     {
      Print("FXEA ATR Lot Panel: failed to create the ATR handle");
      return(INIT_FAILED);
     }
   IndicatorSetString(INDICATOR_SHORTNAME,"FXEA ATR Lot Panel");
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
   if(g_hatr!=INVALID_HANDLE)
      IndicatorRelease(g_hatr);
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
//| Create the background, the title and one label pair per row      |
//+------------------------------------------------------------------+
void BuildPanel()
  {
   g_k = TerminalInfoInteger(TERMINAL_SCREEN_DPI)/96.0;
   int pad  = S(10);
   int rowH = S(InpFontSize+12);
   g_w = S(230);
   g_h = rowH*(g_rows+1)+S(16);
   RectLabel(g_prefix+"BG",PX(0),PY(0),g_w,g_h,InpBgColor);
   TextLabel(g_prefix+"TITLE",PX(pad),PY(pad),"ATR / Lot Calculator",InpTextColor);
   for(int i=0; i<g_rows; i++)
     {
      int y = pad+rowH*(i+1);
      TextLabel(g_prefix+"L"+(string)i,PX(pad),PY(y),g_labels[i],InpTextColor);
      TextLabel(g_prefix+"V"+(string)i,PX(pad+S(138)),PY(y),"-",InpValueColor);
     }
   RefreshPanel();
  }
//+------------------------------------------------------------------+
//| Compute ATR, stop distance, risk amount and lot, then update the labels|
//+------------------------------------------------------------------+
void RefreshPanel()
  {
   double atr[1];
   string vals[];
   ArrayResize(vals,g_rows);
   for(int i=0; i<g_rows; i++)
      vals[i] = "-";
//--- ATR of the last closed bar
   if(CopyBuffer(g_hatr,0,1,1,atr)==1 && atr[0]>0)
     {
      double pip     = (_Digits==3 || _Digits==5) ? _Point*10.0 : _Point;
      double atrPx   = atr[0];
      double slPx    = atrPx*InpAtrSlMult;
      double balance = AccountInfoDouble(ACCOUNT_BALANCE);
      double riskAmt = balance*InpRiskPercent/100.0;
      double tickVal = SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_VALUE);
      double tickSz  = SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_SIZE);
      double lot     = 0.0;
      if(tickSz>0 && tickVal>0)
        {
         double lossPerLot = slPx/tickSz*tickVal;
         if(lossPerLot>0)
            lot = riskAmt/lossPerLot;
        }
      //--- round down to the volume step and keep inside the symbol limits
      double step = SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
      double minl = SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN);
      double maxl = SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MAX);
      if(step>0)
         lot = MathFloor(lot/step)*step;
      if(lot<minl)
         lot = minl;
      if(lot>maxl)
         lot = maxl;

      string cur = AccountInfoString(ACCOUNT_CURRENCY);
      vals[0] = DoubleToString(atrPx,_Digits);
      vals[1] = DoubleToString(atrPx/pip,1);
      vals[2] = DoubleToString(slPx/pip,1);
      vals[3] = DoubleToString(riskAmt,2)+" "+cur;
      vals[4] = DoubleToString(lot,2);
     }
   for(int i=0; i<g_rows; i++)
      ObjectSetString(0,g_prefix+"V"+(string)i,OBJPROP_TEXT,vals[i]);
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

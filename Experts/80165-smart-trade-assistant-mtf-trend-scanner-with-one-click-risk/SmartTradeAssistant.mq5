//+------------------------------------------------------------------+
//|                                          SmartTradeAssistant.mq5 |
//|                 Copyright 2026, Blessing Samuel Olasunkanmi      |
//|          https://www.mql5.com/en/users/samuelolasunkan/seller    |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Blessing Samuel Olasunkanmi"
#property link        "https://www.mql5.com/en/users/samuelolasunkan/seller"
#property version     "1.10"
#property description "Smart Trade Assistant: multi-timeframe trend scanner (M5-D1), market bias,"
#property description "volatility, session and previous-day levels in one clean panel, plus"
#property description "one-click BUY / SELL / CLOSE ALL with risk-based lot size, ATR stop loss and R:R take profit."
#property description "The EA never trades by itself: every trade is started by the user."

#include <Trade\Trade.mqh>

//--- lot modes
enum ENUM_STA_LOT
  {
   STA_LOT_RISK  = 0,   // Risk % of balance (automatic lot)
   STA_LOT_FIXED = 1    // Fixed lot (editable on the panel)
  };

//--- inputs
input group "=== Analysis ==="
input int    InpFastEMA     = 50;      // Fast EMA (trend)
input int    InpSlowEMA     = 200;     // Slow EMA (trend)
input int    InpRSIPeriod   = 14;      // RSI period
input int    InpATRPeriod   = 14;      // ATR period (current timeframe)
input int    InpATRAvgBars  = 50;      // Bars for average ATR (volatility)
input bool   InpDrawLevels  = true;    // Draw previous-day high / low
input group "=== One-click trading ==="
input ENUM_STA_LOT InpLotMode = STA_LOT_RISK; // Lot mode (can be switched on the panel)
input double InpRiskPct     = 1.0;     // Risk per trade (% of balance)
input double InpFixedLot    = 0.01;    // Fixed lot (can be changed on the panel)
input double InpSL_ATR      = 1.5;     // Stop loss = ATR x this
input double InpRR          = 2.0;     // Take profit = stop loss x this
input double InpMaxLot      = 1.0;     // Maximum lot per trade
input bool   InpAllowMinLot = false;   // Allow minimum lot if it risks more than planned
input bool   InpConfirm     = true;    // Ask for confirmation before each trade
input long   InpMagic       = 770501;  // Magic number
input int    InpSlippage    = 30;      // Max slippage (points)
input group "=== Panel ==="
input int    InpX           = 20;      // Panel X position (pixels)
input int    InpY           = 30;      // Panel Y position (pixels)
input int    InpWidth       = 300;     // Panel width (pixels)
input bool   InpStyleChart  = true;    // Dark chart style (restored on removal)

//--- colours
#define C_BG      C'17,19,24'
#define C_CARD    C'24,27,34'
#define C_HEAD    C'30,34,43'
#define C_LINE    C'48,54,66'
#define C_TRACK   C'40,45,56'
#define C_GOLD    C'212,175,105'
#define C_TEXT    C'230,232,236'
#define C_MUTED   C'140,147,160'
#define C_BUY     C'38,166,154'
#define C_SELL    C'239,83,80'
#define C_WARN    C'230,150,80'
#define FONT      "Segoe UI"
#define FONT_B    "Segoe UI Semibold"
#define PFX       "STA_"

//--- timeframes scanned
ENUM_TIMEFRAMES g_tfs[5]={PERIOD_M5,PERIOD_M15,PERIOD_H1,PERIOD_H4,PERIOD_D1};
string          g_tfNames[5]={"M5","M15","H1","H4","D1"};
int             hFast[5],hSlow[5],hRSI[5];
int             hATR=INVALID_HANDLE;

CTrade trade;

//--- lot selection state (changed from the panel)
bool   g_fixed   =false;
double g_fixedLot=0.01;

//--- panel geometry
double g_k=1.0;
int    g_x,g_y,g_w,g_pad,g_cur;

//--- chart style backup
const ENUM_CHART_PROPERTY_INTEGER g_props[9]=
  {
   CHART_COLOR_BACKGROUND,CHART_COLOR_FOREGROUND,CHART_COLOR_GRID,
   CHART_COLOR_CHART_UP,CHART_COLOR_CHART_DOWN,CHART_COLOR_CANDLE_BULL,
   CHART_COLOR_CANDLE_BEAR,CHART_COLOR_CHART_LINE,CHART_SHOW_GRID
  };
long g_saved[9];
bool g_styled=false;

//+------------------------------------------------------------------+
//| Drawing helpers                                                  |
//+------------------------------------------------------------------+
int S(const int v) { return((int)MathRound(v*g_k)); }

void MakeRect(const string key,int x,int y,int w,int h,color bg,color border)
  {
   string n=PFX+key;
   if(ObjectFind(0,n)<0)
      ObjectCreate(0,n,OBJ_RECTANGLE_LABEL,0,0,0);
   ObjectSetInteger(0,n,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,n,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,n,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,n,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,n,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,n,OBJPROP_BGCOLOR,bg);
   ObjectSetInteger(0,n,OBJPROP_BORDER_TYPE,BORDER_FLAT);
   ObjectSetInteger(0,n,OBJPROP_COLOR,border);
   ObjectSetInteger(0,n,OBJPROP_BACK,false);
   ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,n,OBJPROP_HIDDEN,true);
  }

void MakeText(const string key,int x,int y,string text,color clr,int size,
              const string font,ENUM_ANCHOR_POINT anchor)
  {
   string n=PFX+key;
   if(ObjectFind(0,n)<0)
      ObjectCreate(0,n,OBJ_LABEL,0,0,0);
   if(text=="")
      text=" ";
   ObjectSetInteger(0,n,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,n,OBJPROP_ANCHOR,anchor);
   ObjectSetInteger(0,n,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,n,OBJPROP_YDISTANCE,y);
   ObjectSetString(0,n,OBJPROP_TEXT,text);
   ObjectSetString(0,n,OBJPROP_FONT,font);
   ObjectSetInteger(0,n,OBJPROP_FONTSIZE,size);
   ObjectSetInteger(0,n,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,n,OBJPROP_BACK,false);
   ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,n,OBJPROP_HIDDEN,true);
  }

void MakeButton(const string key,int x,int y,int w,int h,const string text,color bg)
  {
   string n=PFX+key;
   if(ObjectFind(0,n)<0)
      ObjectCreate(0,n,OBJ_BUTTON,0,0,0);
   ObjectSetInteger(0,n,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,n,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,n,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,n,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,n,OBJPROP_YSIZE,h);
   ObjectSetString(0,n,OBJPROP_TEXT,text);
   ObjectSetString(0,n,OBJPROP_FONT,FONT_B);
   ObjectSetInteger(0,n,OBJPROP_FONTSIZE,10);
   ObjectSetInteger(0,n,OBJPROP_COLOR,clrWhite);
   ObjectSetInteger(0,n,OBJPROP_BGCOLOR,bg);
   ObjectSetInteger(0,n,OBJPROP_BORDER_COLOR,bg);
   ObjectSetInteger(0,n,OBJPROP_STATE,false);
   ObjectSetInteger(0,n,OBJPROP_BACK,false);
   ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,n,OBJPROP_HIDDEN,true);
  }

void MakeEdit(const string key,int x,int y,int w,int h,const string text)
  {
   string n=PFX+key;
   if(ObjectFind(0,n)<0)
      ObjectCreate(0,n,OBJ_EDIT,0,0,0);
   ObjectSetInteger(0,n,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,n,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,n,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,n,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,n,OBJPROP_YSIZE,h);
   ObjectSetString(0,n,OBJPROP_TEXT,text);
   ObjectSetString(0,n,OBJPROP_FONT,FONT_B);
   ObjectSetInteger(0,n,OBJPROP_FONTSIZE,9);
   ObjectSetInteger(0,n,OBJPROP_COLOR,C_GOLD);
   ObjectSetInteger(0,n,OBJPROP_BGCOLOR,C_HEAD);
   ObjectSetInteger(0,n,OBJPROP_BORDER_COLOR,C_LINE);
   ObjectSetInteger(0,n,OBJPROP_ALIGN,ALIGN_CENTER);
   ObjectSetInteger(0,n,OBJPROP_READONLY,false);
   ObjectSetInteger(0,n,OBJPROP_BACK,false);
   ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,n,OBJPROP_HIDDEN,true);
  }

//--- write only if changed
void SetText(const string key,string text,color clr)
  {
   string n=PFX+key;
   if(text=="")
      text=" ";
   if(ObjectGetString(0,n,OBJPROP_TEXT)!=text)
      ObjectSetString(0,n,OBJPROP_TEXT,text);
   if((color)ObjectGetInteger(0,n,OBJPROP_COLOR)!=clr)
      ObjectSetInteger(0,n,OBJPROP_COLOR,clr);
  }

void SetRectColor(const string key,color clr)
  {
   string n=PFX+key;
   if((color)ObjectGetInteger(0,n,OBJPROP_BGCOLOR)!=clr)
     {
      ObjectSetInteger(0,n,OBJPROP_BGCOLOR,clr);
      ObjectSetInteger(0,n,OBJPROP_COLOR,clr);
     }
  }

//--- layout pieces (use the vertical cursor g_cur)
void Section(const string key,const string title)
  {
   string t=title;
   StringToUpper(t);
   g_cur+=S(6);
   MakeText("sec_"+key,g_x+g_pad,g_cur,t,C_GOLD,8,FONT_B,ANCHOR_LEFT_UPPER);
   MakeRect("secl_"+key,g_x+g_pad,g_cur+S(19),g_w-2*g_pad,1,C_LINE,C_LINE);
   g_cur+=S(28);
  }

void Row(const string key,const string label)
  {
   MakeText("lbl_"+key,g_x+g_pad,g_cur,label,C_MUTED,9,FONT,ANCHOR_LEFT_UPPER);
   MakeText("val_"+key,g_x+g_w-g_pad,g_cur,"-",C_TEXT,9,FONT_B,ANCHOR_RIGHT_UPPER);
   g_cur+=S(21);
  }

//+------------------------------------------------------------------+
//| Build the panel                                                  |
//+------------------------------------------------------------------+
void BuildPanel(void)
  {
   g_k  =MathMax(1.0,TerminalInfoInteger(TERMINAL_SCREEN_DPI)/96.0);
   g_x  =S(InpX);
   g_y  =S(InpY);
   g_w  =S(InpWidth);
   g_pad=S(14);
   g_cur=g_y;

   MakeRect("card",g_x,g_y,g_w,S(10),C_CARD,C_LINE);
   int hh=S(52);
   MakeRect("hdr",g_x+1,g_y+1,g_w-2,hh,C_HEAD,C_HEAD);
   MakeRect("hdr_bar",g_x+1,g_y+1,S(4),hh,C_GOLD,C_GOLD);
   MakeText("hdr_t",g_x+g_pad+S(4),g_y+S(9),"SMART TRADE ASSISTANT",C_TEXT,12,FONT_B,ANCHOR_LEFT_UPPER);
   string tf=StringSubstr(EnumToString(_Period),7);
   MakeText("hdr_s",g_x+g_pad+S(4),g_y+S(31),_Symbol+"  |  "+tf+"  |  multi-timeframe scan",C_MUTED,8,FONT,ANCHOR_LEFT_UPPER);
   g_cur+=hh+S(8);

//--- bias
   Section("bias","Market bias");
   int ph=S(30);
   MakeRect("pill",g_x+g_pad,g_cur,g_w-2*g_pad,ph,C_LINE,C_LINE);
   MakeText("pill_t",g_x+g_w/2,g_cur+ph/2,"SCANNING...",clrWhite,11,FONT_B,ANCHOR_CENTER);
   g_cur+=ph+S(6);
   MakeText("score",g_x+g_pad,g_cur,"Score: -",C_MUTED,8,FONT,ANCHOR_LEFT_UPPER);
   g_cur+=S(18);

//--- trend table
   Section("tf","Trend by timeframe");
   for(int i=0; i<5; i++)
      Row("tf"+IntegerToString(i),g_tfNames[i]);

//--- conditions
   Section("cond","Conditions");
   Row("vol","Volatility");
   MakeRect("vol_trk",g_x+g_pad,g_cur,g_w-2*g_pad,S(6),C_TRACK,C_TRACK);
   MakeRect("vol_fil",g_x+g_pad,g_cur,1,S(6),C_GOLD,C_GOLD);
   g_cur+=S(14);
   Row("sess","Session (GMT)");
   Row("spread","Spread (points)");
   Row("pdh","Previous day high");
   Row("pdl","Previous day low");

//--- trading
   Section("trade","One-click trade");
   Row("risk","Risk per trade");
   Row("sltp","Stop loss / take profit");
//--- lot selector:  Lot size   [-] [ 0.01 ] [+] [RISK %]
   int lh   =S(22);
   int modeW=S(58), pmW=S(24), edW=S(62), gap=S(4);
   int modeX=g_x+g_w-g_pad-modeW;
   int plusX=modeX-S(8)-pmW;
   int edX  =plusX-gap-edW;
   int minX =edX-gap-pmW;
   MakeText("lbl_lot",g_x+g_pad,g_cur+S(3),"Lot size",C_MUTED,9,FONT,ANCHOR_LEFT_UPPER);
   MakeButton("btn_minus",minX,g_cur,pmW,lh,"-",C_LINE);
   MakeEdit("lot_edit",edX,g_cur,edW,lh,DoubleToString(g_fixedLot,LotDigits()));
   MakeButton("btn_plus",plusX,g_cur,pmW,lh,"+",C_LINE);
   MakeButton("btn_mode",modeX,g_cur,modeW,lh,"RISK %",C_LINE);
   ObjectSetInteger(0,PFX+"btn_mode",OBJPROP_FONTSIZE,8);
   g_cur+=lh+S(8);
   Row("open","Open trades (this EA)");
   int bw=(g_w-2*g_pad-S(8))/2;
   int bh=S(32);
   MakeButton("btn_buy",g_x+g_pad,g_cur+S(4),bw,bh,"BUY",C_BUY);
   MakeButton("btn_sell",g_x+g_pad+bw+S(8),g_cur+S(4),bw,bh,"SELL",C_SELL);
   g_cur+=bh+S(10);
   MakeButton("btn_close",g_x+g_pad,g_cur,g_w-2*g_pad,S(26),"CLOSE ALL (this EA)",C_LINE);
   g_cur+=S(34);
   MakeText("note",g_x+g_pad,g_cur,"Bias is information, not a guarantee.",C_MUTED,7,FONT,ANCHOR_LEFT_UPPER);
   g_cur+=S(20);

   ObjectSetInteger(0,PFX+"card",OBJPROP_YSIZE,g_cur-g_y);
  }

//+------------------------------------------------------------------+
//| Chart style save / apply / restore                               |
//+------------------------------------------------------------------+
void StyleChart(void)
  {
   long v[9];
   v[0]=(long)C_BG;   v[1]=(long)C_MUTED; v[2]=(long)C_LINE;
   v[3]=(long)C_BUY;  v[4]=(long)C_SELL;  v[5]=(long)C_BUY;
   v[6]=(long)C_SELL; v[7]=(long)C_TEXT;  v[8]=0;
   for(int i=0; i<9; i++)
     {
      g_saved[i]=ChartGetInteger(0,g_props[i]);
      ChartSetInteger(0,g_props[i],v[i]);
     }
   g_styled=true;
  }

void RestoreChart(void)
  {
   if(!g_styled)
      return;
   for(int i=0; i<9; i++)
      ChartSetInteger(0,g_props[i],g_saved[i]);
   g_styled=false;
  }

//+------------------------------------------------------------------+
//| Risk helpers                                                     |
//+------------------------------------------------------------------+
double CurrentATR(void)
  {
   double a[1];
   if(CopyBuffer(hATR,0,1,1,a)<1)
      return(0.0);
   return(a[0]);
  }

//--- stop loss distance in price, respecting the broker stops level
double SLDistance(void)
  {
   double atr=CurrentATR();
   if(atr<=0.0)
      return(0.0);
   double dist  =atr*InpSL_ATR;
   double stops =(double)SymbolInfoInteger(_Symbol,SYMBOL_TRADE_STOPS_LEVEL)*_Point;
   double spread=SymbolInfoDouble(_Symbol,SYMBOL_ASK)-SymbolInfoDouble(_Symbol,SYMBOL_BID);
   return(MathMax(dist,stops+spread));
  }

int LotDigits(void)
  {
   double step=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   if(step<=0.0)
      return(2);
   return((int)MathMax(0,MathCeil(-MathLog10(step)-1e-9)));
  }

//--- money lost by 1.0 lot if the stop loss is hit (0 = cannot calculate)
double LossPerLot(const bool isBuy,const double slDist)
  {
   if(slDist<=0.0)
      return(0.0);
   double price=isBuy ? SymbolInfoDouble(_Symbol,SYMBOL_ASK) : SymbolInfoDouble(_Symbol,SYMBOL_BID);
   double sl   =isBuy ? price-slDist : price+slDist;
   double pl   =0.0;
   if(!OrderCalcProfit(isBuy ? ORDER_TYPE_BUY : ORDER_TYPE_SELL,_Symbol,1.0,price,sl,pl))
      return(0.0);
   return(MathAbs(pl));
  }

//--- clamp a lot to the broker limits and the volume step (rounded down)
double NormalizeLot(double lot)
  {
   double minLot=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN);
   double maxLot=MathMin(SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MAX),InpMaxLot);
   double step  =SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   if(step<=0.0)
      step=0.01;
   lot=MathFloor(lot/step+1e-9)*step;
   lot=MathMax(lot,minLot);
   lot=MathMin(lot,maxLot);
   return(NormalizeDouble(lot,LotDigits()));
  }

//--- lot to trade: fixed lot from the panel, or calculated from risk %
//--- returns 0 if risk mode gives a lot below the broker minimum (and that is not allowed)
double GetLot(const bool isBuy,const double slDist,double &riskMoney,double &realRisk)
  {
   riskMoney=AccountInfoDouble(ACCOUNT_BALANCE)*InpRiskPct/100.0;
   realRisk =0.0;
   double lossPerLot=LossPerLot(isBuy,slDist);

   if(g_fixed)
     {
      double lot=NormalizeLot(g_fixedLot);
      realRisk=lossPerLot*lot;
      return(lot);
     }

   if(lossPerLot<=0.0)
      return(0.0);
   double minLot=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN);
   double step  =SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   if(step<=0.0)
      step=0.01;
   double raw=MathFloor(riskMoney/lossPerLot/step+1e-9)*step;   // round down
   if(raw<minLot && !InpAllowMinLot)
      return(0.0);
   double lot=NormalizeLot(raw);
   realRisk=lossPerLot*lot;
   return(lot);
  }

int CountMine(double &profit)
  {
   int n=0;
   profit=0.0;
   for(int i=PositionsTotal()-1; i>=0; i--)
     {
      ulong t=PositionGetTicket(i);
      if(t==0)
         continue;
      if(PositionGetString(POSITION_SYMBOL)!=_Symbol || PositionGetInteger(POSITION_MAGIC)!=InpMagic)
         continue;
      n++;
      profit+=PositionGetDouble(POSITION_PROFIT)+PositionGetDouble(POSITION_SWAP);
     }
   return(n);
  }

void DrawLevel(const string key,double price,color clr,const string text)
  {
   string n=PFX+key;
   if(ObjectFind(0,n)<0)
     {
      ObjectCreate(0,n,OBJ_HLINE,0,0,price);
      ObjectSetInteger(0,n,OBJPROP_STYLE,STYLE_DOT);
      ObjectSetInteger(0,n,OBJPROP_WIDTH,1);
      ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,n,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,n,OBJPROP_BACK,true);
      ObjectSetString(0,n,OBJPROP_TOOLTIP,text);
     }
   ObjectSetInteger(0,n,OBJPROP_COLOR,clr);
   if(MathAbs(ObjectGetDouble(0,n,OBJPROP_PRICE,0)-price)>_Point/2.0)
      ObjectSetDouble(0,n,OBJPROP_PRICE,0,price);
  }

//+------------------------------------------------------------------+
//| Lot selector display                                             |
//+------------------------------------------------------------------+
void UpdateLotControls(const double lot)
  {
   string ed  =PFX+"lot_edit";
   string mode=PFX+"btn_mode";
   if(g_fixed)
     {
      //--- fixed: the user types in the box, we do not overwrite it here
      ObjectSetInteger(0,ed,OBJPROP_READONLY,false);
      ObjectSetInteger(0,ed,OBJPROP_COLOR,C_GOLD);
      ObjectSetString(0,mode,OBJPROP_TEXT,"FIXED");
      ObjectSetInteger(0,mode,OBJPROP_BGCOLOR,C_GOLD);
      ObjectSetInteger(0,mode,OBJPROP_BORDER_COLOR,C_GOLD);
     }
   else
     {
      //--- risk: the box shows the calculated lot and cannot be edited
      string t=(lot>0.0) ? DoubleToString(lot,LotDigits()) : "-";
      if(ObjectGetString(0,ed,OBJPROP_TEXT)!=t)
         ObjectSetString(0,ed,OBJPROP_TEXT,t);
      ObjectSetInteger(0,ed,OBJPROP_READONLY,true);
      ObjectSetInteger(0,ed,OBJPROP_COLOR,lot>0.0 ? C_TEXT : C_WARN);
      ObjectSetString(0,mode,OBJPROP_TEXT,"RISK %");
      ObjectSetInteger(0,mode,OBJPROP_BGCOLOR,C_LINE);
      ObjectSetInteger(0,mode,OBJPROP_BORDER_COLOR,C_LINE);
     }
  }

//--- set the fixed lot and show it in the box
void SetFixedLot(double lot)
  {
   g_fixedLot=NormalizeLot(lot);
   g_fixed   =true;
   ObjectSetString(0,PFX+"lot_edit",OBJPROP_TEXT,DoubleToString(g_fixedLot,LotDigits()));
  }

//+------------------------------------------------------------------+
//| Analysis + panel update                                          |
//+------------------------------------------------------------------+
void Refresh(void)
  {
//--- 1. trend per timeframe (closed bar 1, so it does not flicker)
   int score=0;
   for(int i=0; i<5; i++)
     {
      double f[1],s[1],r[1];
      string key="val_tf"+IntegerToString(i);
      if(CopyBuffer(hFast[i],0,1,1,f)<1 || CopyBuffer(hSlow[i],0,1,1,s)<1 || CopyBuffer(hRSI[i],0,1,1,r)<1)
        {
         SetText(key,"loading...",C_MUTED);
         continue;
        }
      double c=iClose(_Symbol,g_tfs[i],1);
      string rsi="  |  RSI "+DoubleToString(r[0],0);
      if(c>f[0] && f[0]>s[0])
        {
         score++;
         SetText(key,"UP"+rsi,C_BUY);
        }
      else
         if(c<f[0] && f[0]<s[0])
           {
            score--;
            SetText(key,"DOWN"+rsi,C_SELL);
           }
         else
            SetText(key,"FLAT"+rsi,C_MUTED);
     }

//--- 2. bias pill
   string bias="MIXED  |  NO CLEAR BIAS";
   color  bc  =C_LINE;
   if(score>=4)      { bias="STRONG BULLISH BIAS"; bc=C_BUY;  }
   else if(score>=2) { bias="BULLISH BIAS";        bc=C_BUY;  }
   else if(score<=-4){ bias="STRONG BEARISH BIAS"; bc=C_SELL; }
   else if(score<=-2){ bias="BEARISH BIAS";        bc=C_SELL; }
   SetRectColor("pill",bc);
   SetText("pill_t",bias,clrWhite);
   SetText("score",StringFormat("Score: %+d of 5 timeframes aligned",score),C_MUTED);

//--- 3. volatility
   int    n=MathMax(5,InpATRAvgBars);
   double atrs[];
   if(CopyBuffer(hATR,0,1,n,atrs)==n)
     {
      double sum=0.0;
      for(int i=0; i<n; i++)
         sum+=atrs[i];
      double avg  =sum/n;
      double now  =atrs[n-1];                       // most recent closed bar
      double ratio=(avg>0.0) ? now/avg : 1.0;
      string txt;
      color  vc;
      if(ratio<0.8)      { txt="LOW";    vc=C_MUTED; }
      else if(ratio>1.3) { txt="HIGH";   vc=C_WARN;  }
      else               { txt="NORMAL"; vc=C_BUY;   }
      SetText("val_vol",txt+"  ("+DoubleToString(ratio,2)+"x)",vc);
      int tw=g_w-2*g_pad;
      int fw=(int)MathMax(1,MathMin(tw,MathRound(tw*ratio/2.0)));   // 2x average = full bar
      string fn=PFX+"vol_fil";
      if((int)ObjectGetInteger(0,fn,OBJPROP_XSIZE)!=fw)
         ObjectSetInteger(0,fn,OBJPROP_XSIZE,fw);
      SetRectColor("vol_fil",vc);
     }

//--- 4. session (GMT hours)
   MqlDateTime g;
   TimeToStruct(TimeGMT(),g);
   string sess="Off hours";
   bool asia=(g.hour<8), london=(g.hour>=7 && g.hour<16), ny=(g.hour>=12 && g.hour<21);
   if(london && ny)    sess="London + New York";
   else if(london)     sess="London";
   else if(ny)         sess="New York";
   else if(asia)       sess="Asia";
   if(g.day_of_week==0 || g.day_of_week==6)
      sess="Weekend";
   SetText("val_sess",sess,(london||ny) ? C_GOLD : C_MUTED);

//--- 5. spread and previous-day levels
   SetText("val_spread",IntegerToString(SymbolInfoInteger(_Symbol,SYMBOL_SPREAD)),C_TEXT);
   double pdh=iHigh(_Symbol,PERIOD_D1,1);
   double pdl=iLow(_Symbol,PERIOD_D1,1);
   SetText("val_pdh",DoubleToString(pdh,_Digits),C_SELL);
   SetText("val_pdl",DoubleToString(pdl,_Digits),C_BUY);
   if(InpDrawLevels && pdh>0.0 && pdl>0.0)
     {
      DrawLevel("lvl_pdh",pdh,C_SELL,"Previous day high");
      DrawLevel("lvl_pdl",pdl,C_BUY,"Previous day low");
     }

//--- 6. trade preview
   double slDist=SLDistance();
   double riskMoney=0.0,realRisk=0.0;
   double lot=GetLot(score>=0,slDist,riskMoney,realRisk);
   string cur=AccountInfoString(ACCOUNT_CURRENCY);
   if(g_fixed)
      SetText("val_risk","Fixed lot: risk "+DoubleToString(realRisk,2)+" "+cur,
              realRisk>riskMoney*1.01 ? C_WARN : C_TEXT);
   else
      if(lot>0.0)
         SetText("val_risk",DoubleToString(InpRiskPct,2)+"% = "+DoubleToString(riskMoney,2)+" "+cur,C_TEXT);
      else
         SetText("val_risk","Lot below broker minimum",C_WARN);
   SetText("val_sltp",StringFormat("%.0f pts  /  1:%.1f",slDist/_Point,InpRR),C_TEXT);
   UpdateLotControls(lot);
   double pl=0.0;
   int    open=CountMine(pl);
   SetText("val_open",IntegerToString(open)+((open>0) ? "  ("+(pl>=0 ? "+" : "")+DoubleToString(pl,2)+" "+cur+")" : ""),
           open==0 ? C_MUTED : (pl>=0 ? C_BUY : C_SELL));

   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Trading actions (only from button clicks)                        |
//+------------------------------------------------------------------+
void OpenTrade(const bool isBuy)
  {
   double slDist=SLDistance();
   double riskMoney=0.0,realRisk=0.0;
   double lot=GetLot(isBuy,slDist,riskMoney,realRisk);
   if(lot<=0.0)
     {
      MessageBox("The lot for this risk is smaller than the broker minimum lot.\n"
                 "Switch to FIXED lot on the panel, increase the risk %,\n"
                 "or enable 'Allow minimum lot'.","Smart Trade Assistant",MB_ICONWARNING);
      return;
     }
   double price=isBuy ? SymbolInfoDouble(_Symbol,SYMBOL_ASK) : SymbolInfoDouble(_Symbol,SYMBOL_BID);
   double sl   =NormalizeDouble(isBuy ? price-slDist : price+slDist,_Digits);
   double tp   =NormalizeDouble(isBuy ? price+slDist*InpRR : price-slDist*InpRR,_Digits);
   string cur  =AccountInfoString(ACCOUNT_CURRENCY);

   if(InpConfirm)
     {
      string msg=StringFormat("%s %s %s\n\nLot: %s\nStop loss: %s\nTake profit: %s\nRisk: %.2f %s\n\nOpen this trade?",
                              isBuy ? "BUY" : "SELL",_Symbol,"at market",
                              DoubleToString(lot,LotDigits()),DoubleToString(sl,_Digits),
                              DoubleToString(tp,_Digits),realRisk,cur);
      if(MessageBox(msg,"Smart Trade Assistant",MB_YESNO|MB_ICONQUESTION)!=IDYES)
         return;
     }

   bool ok=isBuy ? trade.Buy(lot,_Symbol,0.0,sl,tp,"Smart Trade Assistant")
                 : trade.Sell(lot,_Symbol,0.0,sl,tp,"Smart Trade Assistant");
   if(!ok || (trade.ResultRetcode()!=TRADE_RETCODE_DONE && trade.ResultRetcode()!=TRADE_RETCODE_PLACED))
      Print("Smart Trade Assistant: order failed, retcode ",trade.ResultRetcode()," ",trade.ResultRetcodeDescription());
   else
      Print("Smart Trade Assistant: ",isBuy ? "BUY " : "SELL ",DoubleToString(lot,LotDigits())," ",_Symbol,
            " SL ",DoubleToString(sl,_Digits)," TP ",DoubleToString(tp,_Digits));
  }

void CloseAll(void)
  {
   double pl=0.0;
   if(CountMine(pl)==0)
      return;
   if(InpConfirm && MessageBox("Close all trades of this EA on "+_Symbol+"?","Smart Trade Assistant",
                               MB_YESNO|MB_ICONQUESTION)!=IDYES)
      return;
   for(int i=PositionsTotal()-1; i>=0; i--)
     {
      ulong t=PositionGetTicket(i);
      if(t==0)
         continue;
      if(PositionGetString(POSITION_SYMBOL)!=_Symbol || PositionGetInteger(POSITION_MAGIC)!=InpMagic)
         continue;
      if(!trade.PositionClose(t))
         Print("Smart Trade Assistant: close failed for #",t,", retcode ",trade.ResultRetcode());
     }
  }

//+------------------------------------------------------------------+
//| Expert initialization                                            |
//+------------------------------------------------------------------+
int OnInit()
  {
   for(int i=0; i<5; i++)
     {
      hFast[i]=iMA(_Symbol,g_tfs[i],InpFastEMA,0,MODE_EMA,PRICE_CLOSE);
      hSlow[i]=iMA(_Symbol,g_tfs[i],InpSlowEMA,0,MODE_EMA,PRICE_CLOSE);
      hRSI[i] =iRSI(_Symbol,g_tfs[i],InpRSIPeriod,PRICE_CLOSE);
      if(hFast[i]==INVALID_HANDLE || hSlow[i]==INVALID_HANDLE || hRSI[i]==INVALID_HANDLE)
        {
         Print("Smart Trade Assistant: indicator handle error ",GetLastError());
         return(INIT_FAILED);
        }
     }
   hATR=iATR(_Symbol,_Period,InpATRPeriod);
   if(hATR==INVALID_HANDLE)
      return(INIT_FAILED);

   trade.SetExpertMagicNumber(InpMagic);
   trade.SetDeviationInPoints(InpSlippage);
   trade.SetTypeFillingBySymbol(_Symbol);

   g_fixed   =(InpLotMode==STA_LOT_FIXED);
   g_fixedLot=NormalizeLot(InpFixedLot);

   ObjectsDeleteAll(0,PFX);
   if(InpStyleChart)
      StyleChart();
   BuildPanel();
   EventSetTimer(1);
   Refresh();
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0,PFX);
   RestoreChart();
   for(int i=0; i<5; i++)
     {
      if(hFast[i]!=INVALID_HANDLE) IndicatorRelease(hFast[i]);
      if(hSlow[i]!=INVALID_HANDLE) IndicatorRelease(hSlow[i]);
      if(hRSI[i] !=INVALID_HANDLE) IndicatorRelease(hRSI[i]);
     }
   if(hATR!=INVALID_HANDLE)
      IndicatorRelease(hATR);
   ChartRedraw();
  }

void OnTick()
  {
   Refresh();
  }

void OnTimer()
  {
   Refresh();
  }

void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
//--- lot typed in the box
   if(id==CHARTEVENT_OBJECT_ENDEDIT && sparam==PFX+"lot_edit")
     {
      string t=ObjectGetString(0,sparam,OBJPROP_TEXT);
      StringReplace(t,",",".");
      double v=StringToDouble(t);
      if(v>0.0)
         SetFixedLot(v);
      else
         SetFixedLot(g_fixedLot);                  // invalid input: show the last good lot
      Refresh();
      return;
     }
   if(id!=CHARTEVENT_OBJECT_CLICK || StringFind(sparam,PFX+"btn_")!=0)
      return;

   ObjectSetInteger(0,sparam,OBJPROP_STATE,false);  // un-press the button
   ChartRedraw();
   double step=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   if(step<=0.0)
      step=0.01;

   if(sparam==PFX+"btn_buy")
      OpenTrade(true);
   else if(sparam==PFX+"btn_sell")
      OpenTrade(false);
   else if(sparam==PFX+"btn_close")
      CloseAll();
   else if(sparam==PFX+"btn_plus")
      SetFixedLot((g_fixed ? g_fixedLot : StringToDouble(ObjectGetString(0,PFX+"lot_edit",OBJPROP_TEXT)))+step);
   else if(sparam==PFX+"btn_minus")
      SetFixedLot((g_fixed ? g_fixedLot : StringToDouble(ObjectGetString(0,PFX+"lot_edit",OBJPROP_TEXT)))-step);
   else if(sparam==PFX+"btn_mode")
     {
      if(g_fixed)
         g_fixed=false;
      else
         SetFixedLot(g_fixedLot);
     }
   Refresh();
  }
//+------------------------------------------------------------------+
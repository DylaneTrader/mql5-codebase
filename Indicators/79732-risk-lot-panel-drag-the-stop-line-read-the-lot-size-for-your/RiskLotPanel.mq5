//+------------------------------------------------------------------+
//|                                                 RiskLotPanel.mq5 |
//|   On-chart position-size panel: drag the stop line, read the lot |
//|   size for your risk %. Gold, indices, crypto and FX.            |
//|                          https://www.mql5.com/en/users/sgupta30  |
//+------------------------------------------------------------------+
#property copyright   "Shipra Gupta (SGupta30)"
#property link        "https://www.mql5.com/en/users/sgupta30"
#property version     "1.00"
#property description "Drag the red STOP line (and optional green TARGET line)."
#property description "The panel shows the lot size for your risk %, money at risk and reward:risk."
#property description "Uses OrderCalcProfit: correct for any contract size and account currency."
#property indicator_chart_window
#property indicator_plots 0

enum ENUM_RLP_BASE
  {
   RLP_EQUITY=0,  // Equity
   RLP_BALANCE=1  // Balance
  };

input double          InpRisk     = 0.50;        // Risk per trade, %
input ENUM_RLP_BASE   InpBase     = RLP_EQUITY;  // Risk base
input double          InpATRMult  = 3.0;         // Initial stop distance, ATR x
input ENUM_TIMEFRAMES InpATRTF    = PERIOD_H1;   // ATR timeframe
input bool            InpShowTP   = true;        // Show target line
input double          InpTP_R     = 2.0;         // Initial target, R
input int             InpX        = 14;          // Panel X offset
input int             InpY        = 24;          // Panel Y offset
input color           InpPanelBg  = C'18,24,32'; // Panel background
input color           InpText     = clrWhiteSmoke;// Text colour

#define PFX  "RLP_"
#define LSL  "RLP_SL"
#define LTP  "RLP_TP"
int hATR=INVALID_HANDLE;

//+------------------------------------------------------------------+
double LossPerLot(const ENUM_ORDER_TYPE t,const double e,const double s)
  {
   double p=0.0;
   if(e<=0 || s<=0 || e==s) return(0.0);
   if(!OrderCalcProfit(t,_Symbol,1.0,e,s,p))
     {
      double tv=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_VALUE),ts=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_SIZE);
      return(ts>0?MathAbs(e-s)/ts*tv:0.0);
     }
   return(MathAbs(p));
  }

double NormLots(double l)
  {
   double mn=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN),mx=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MAX),st=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   if(st<=0) st=0.01;
   l=MathFloor(l/st+1e-9)*st;
   if(l<mn-1e-12) return(0.0);
   return(MathMin(l,mx));
  }

void Label(const string n,const int row,const string txt,const color c,const int size=9,const bool bold=false)
  {
   string name=PFX+n;
   if(ObjectFind(0,name)<0)
     {
      ObjectCreate(0,name,OBJ_LABEL,0,0,0);
      ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
     }
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,InpX+10);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,InpY+8+row*18);
   ObjectSetString(0,name,OBJPROP_TEXT,txt);
   ObjectSetString(0,name,OBJPROP_FONT,bold?"Arial Bold":"Consolas");
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,size);
   ObjectSetInteger(0,name,OBJPROP_COLOR,c);
  }

void HLine(const string name,const double price,const color c)
  {
   if(ObjectFind(0,name)>=0) return;
   ObjectCreate(0,name,OBJ_HLINE,0,0,price);
   ObjectSetInteger(0,name,OBJPROP_COLOR,c);
   ObjectSetInteger(0,name,OBJPROP_WIDTH,2);
   ObjectSetInteger(0,name,OBJPROP_STYLE,STYLE_DASH);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,true);
   ObjectSetInteger(0,name,OBJPROP_SELECTED,true);
  }

//+------------------------------------------------------------------+
void Place()
  {
   double atr[];
   double bid=SymbolInfoDouble(_Symbol,SYMBOL_BID);
   double d=(CopyBuffer(hATR,0,1,1,atr)==1 && atr[0]>0)?InpATRMult*atr[0]:bid*0.01;
   HLine(LSL,bid-d,clrTomato);
   if(InpShowTP) HLine(LTP,bid+d*InpTP_R,clrMediumSeaGreen);
  }

void Update()
  {
   if(ObjectFind(0,LSL)<0) Place();
   double sl=ObjectGetDouble(0,LSL,OBJPROP_PRICE);
   double bid=SymbolInfoDouble(_Symbol,SYMBOL_BID),ask=SymbolInfoDouble(_Symbol,SYMBOL_ASK);
   bool   buy=(sl<bid);
   double entry=buy?ask:bid;
   ENUM_ORDER_TYPE t=buy?ORDER_TYPE_BUY:ORDER_TYPE_SELL;
   double base=(InpBase==RLP_BALANCE)?AccountInfoDouble(ACCOUNT_BALANCE):AccountInfoDouble(ACCOUNT_EQUITY);
   double money=base*InpRisk/100.0;
   double l1=LossPerLot(t,entry,sl);
   double raw=(l1>0)?money/l1:0.0;
   double lots=NormLots(raw);
   double real=lots*l1;
   string ccy=AccountInfoString(ACCOUNT_CURRENCY);
   string rr="-";
   if(InpShowTP && ObjectFind(0,LTP)>=0)
     {
      double tp=ObjectGetDouble(0,LTP,OBJPROP_PRICE);
      double dist=MathAbs(entry-sl);
      if(dist>0) rr=StringFormat("%.2f R",(buy?tp-entry:entry-tp)/dist);
     }
   string bg="RLP_BG";
   if(ObjectFind(0,bg)<0)
     {
      ObjectCreate(0,bg,OBJ_RECTANGLE_LABEL,0,0,0);
      ObjectSetInteger(0,bg,OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,bg,OBJPROP_BORDER_TYPE,BORDER_FLAT);
      ObjectSetInteger(0,bg,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,bg,OBJPROP_HIDDEN,true);
     }
   ObjectSetInteger(0,bg,OBJPROP_XDISTANCE,InpX);
   ObjectSetInteger(0,bg,OBJPROP_YDISTANCE,InpY);
   ObjectSetInteger(0,bg,OBJPROP_XSIZE,250);
   ObjectSetInteger(0,bg,OBJPROP_YSIZE,8*18+16);
   ObjectSetInteger(0,bg,OBJPROP_BGCOLOR,InpPanelBg);
   ObjectSetInteger(0,bg,OBJPROP_COLOR,clrDimGray);

   Label("t0",0,StringFormat("RISK LOT PANEL  %s %s",_Symbol,buy?"BUY":"SELL"),clrGold,9,true);
   Label("t1",1,StringFormat("Risk      %.2f%% = %.2f %s",InpRisk,money,ccy),InpText);
   Label("t2",2,StringFormat("Entry     %s",DoubleToString(entry,_Digits)),InpText);
   Label("t3",3,StringFormat("Stop      %s  (%d pts)",DoubleToString(sl,_Digits),(int)MathRound(MathAbs(entry-sl)/_Point)),clrTomato);
   Label("t4",4,StringFormat("1 lot loses %.2f %s",l1,ccy),InpText);
   Label("t5",5,StringFormat("LOTS      %.2f  (raw %.4f)",lots,raw),lots>0?clrLime:clrOrangeRed,10,true);
   Label("t6",6,StringFormat("At risk   %.2f %s = %.3f%%",real,ccy,base>0?real/base*100:0),InpText);
   Label("t7",7,StringFormat("Target    %s",rr),clrMediumSeaGreen);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpRisk<=0 || InpRisk>20 || InpATRMult<=0 || InpTP_R<=0)
      return(INIT_PARAMETERS_INCORRECT);
   hATR=iATR(_Symbol,InpATRTF,14);
   if(hATR==INVALID_HANDLE) return(INIT_FAILED);
   EventSetTimer(1);
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0,PFX);
   if(hATR!=INVALID_HANDLE) IndicatorRelease(hATR);
   ChartRedraw();
  }

void OnTimer() { Update(); }

void OnChartEvent(const int id,const long &lp,const double &dp,const string &sp)
  {
   if(id==CHARTEVENT_OBJECT_DRAG || id==CHARTEVENT_OBJECT_ENDEDIT) Update();
  }

int OnCalculate(const int rates_total,const int prev_calculated,const int begin,const double &price[])
  {
   if(prev_calculated==0) Update();
   return(rates_total);
  }
//+------------------------------------------------------------------+

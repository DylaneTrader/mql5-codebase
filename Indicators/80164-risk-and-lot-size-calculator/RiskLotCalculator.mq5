//+------------------------------------------------------------------+
//|                                            RiskLotCalculator.mq5 |
//|                 Copyright 2026, Blessing Samuel Olasunkanmi      |
//|          https://www.mql5.com/en/users/samuelolasunkan/seller    |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Blessing Samuel Olasunkanmi"
#property link        "https://www.mql5.com/en/users/samuelolasunkan/seller"
#property version     "1.00"
#property description "Drag the Entry, Stop Loss and Take Profit lines on the chart."
#property description "The panel shows the lot size for your risk, R:R, money at risk,"
#property description "potential profit and required margin. Calculator only - it never trades."
#property description "Keys: R = reset lines, H = hide/show panel."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//--- risk modes
enum ENUM_RISK_MODE
  {
   RISK_PCT_BALANCE = 0,   // % of balance
   RISK_PCT_EQUITY  = 1,   // % of equity
   RISK_MONEY       = 2    // Fixed money amount
  };

//--- inputs
input group "=== Risk ==="
input ENUM_RISK_MODE InpRiskMode   = RISK_PCT_BALANCE; // Risk mode
input double         InpRiskValue  = 1.0;              // Risk value (% or money)
input group "=== Lines ==="
input bool           InpEntryAtMkt = true;             // Entry line follows market price
input int            InpDefSLPts   = 0;                // Default SL distance in points (0 = automatic)
input double         InpDefRR      = 2.0;              // Default take profit (x SL distance)
input group "=== Panel ==="
input int            InpX          = 20;               // Panel X position (pixels)
input int            InpY          = 30;               // Panel Y position (pixels)
input int            InpWidth      = 270;              // Panel width (pixels)

//--- colours
#define C_CARD    C'24,27,34'
#define C_HEAD    C'30,34,43'
#define C_LINE    C'48,54,66'
#define C_GOLD    C'212,175,105'
#define C_TEXT    C'230,232,236'
#define C_MUTED   C'140,147,160'
#define C_BUY     C'38,166,154'
#define C_SELL    C'239,83,80'
#define C_WARN    C'230,150,80'

#define PFX       "RLC_"
#define L_ENTRY   "RLC_line_entry"
#define L_SL      "RLC_line_sl"
#define L_TP      "RLC_line_tp"

//--- panel geometry
double g_k=1.0;              // DPI scale
int    g_x,g_y,g_w,g_pad,g_rowH,g_hdrH;
bool   g_visible=true;

//--- row keys (order = order on the panel)
string g_rows[]  ={"dir","entry","sl","tp","rr","risk","lot","real","profit","margin"};
string g_labels[]={"Direction","Entry","Stop loss","Take profit","Reward : risk",
                   "Risk target","Lot size","Real risk at this lot","Profit at TP","Margin needed"};

//+------------------------------------------------------------------+
//| Helpers                                                          |
//+------------------------------------------------------------------+
int S(const int v) { return((int)MathRound(v*g_k)); }

void MakeRect(const string name,int x,int y,int w,int h,color bg,color border)
  {
   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_RECTANGLE_LABEL,0,0,0);
   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,bg);
   ObjectSetInteger(0,name,OBJPROP_BORDER_TYPE,BORDER_FLAT);
   ObjectSetInteger(0,name,OBJPROP_COLOR,border);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
  }

void MakeText(const string name,int x,int y,string text,color clr,int size,
              const string font,ENUM_ANCHOR_POINT anchor)
  {
   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_LABEL,0,0,0);
   if(text=="")
      text=" ";
   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,anchor);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetString(0,name,OBJPROP_FONT,font);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,size);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
  }

//--- write only if changed
void SetVal(const string key,string text,color clr)
  {
   string n=PFX+"val_"+key;
   if(text=="")
      text=" ";
   if(ObjectGetString(0,n,OBJPROP_TEXT)!=text)
      ObjectSetString(0,n,OBJPROP_TEXT,text);
   if((color)ObjectGetInteger(0,n,OBJPROP_COLOR)!=clr)
      ObjectSetInteger(0,n,OBJPROP_COLOR,clr);
  }

void MakeLine(const string name,double price,color clr,const string label)
  {
   if(ObjectFind(0,name)<0)
     {
      ObjectCreate(0,name,OBJ_HLINE,0,0,price);
      ObjectSetInteger(0,name,OBJPROP_SELECTED,true);   // ready to drag
     }
   ObjectSetInteger(0,name,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,name,OBJPROP_STYLE,STYLE_SOLID);
   ObjectSetInteger(0,name,OBJPROP_WIDTH,2);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,true);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetString(0,name,OBJPROP_TEXT,label);
   ObjectSetString(0,name,OBJPROP_TOOLTIP,label+" - drag me");
  }

double LinePrice(const string name)
  {
   return(ObjectGetDouble(0,name,OBJPROP_PRICE,0));
  }

void SetLinePrice(const string name,double price)
  {
   ObjectSetDouble(0,name,OBJPROP_PRICE,0,NormalizeDouble(price,_Digits));
  }

string Money(double v)
  {
   return(DoubleToString(v,2)+" "+AccountInfoString(ACCOUNT_CURRENCY));
  }

//+------------------------------------------------------------------+
//| Place the three lines at default distances                       |
//+------------------------------------------------------------------+
void ResetLines(void)
  {
   double bid=SymbolInfoDouble(_Symbol,SYMBOL_BID);
   double ask=SymbolInfoDouble(_Symbol,SYMBOL_ASK);
   double slDist;
   if(InpDefSLPts>0)
      slDist=InpDefSLPts*_Point;
   else
     {
      //--- automatic: 15% of the visible chart height, at least 10 spreads
      double hi=ChartGetDouble(0,CHART_PRICE_MAX);
      double lo=ChartGetDouble(0,CHART_PRICE_MIN);
      slDist=MathMax((hi-lo)*0.15,10.0*(ask-bid));
      if(slDist<=0.0)
         slDist=100*_Point;
     }
   MakeLine(L_ENTRY,ask,C_GOLD,"Entry");
   MakeLine(L_SL,ask-slDist,C_SELL,"Stop loss");
   MakeLine(L_TP,ask+slDist*InpDefRR,C_BUY,"Take profit");
   SetLinePrice(L_ENTRY,ask);
   SetLinePrice(L_SL,ask-slDist);
   SetLinePrice(L_TP,ask+slDist*InpDefRR);
  }

//+------------------------------------------------------------------+
//| Build the panel                                                  |
//+------------------------------------------------------------------+
void BuildPanel(void)
  {
   g_k   =MathMax(1.0,TerminalInfoInteger(TERMINAL_SCREEN_DPI)/96.0);
   g_x   =S(InpX);
   g_y   =S(InpY);
   g_w   =S(InpWidth);
   g_pad =S(14);
   g_rowH=S(22);
   g_hdrH=S(52);
   int rows=ArraySize(g_rows);
   int h   =g_hdrH+S(10)+rows*g_rowH+S(40);

   MakeRect(PFX+"card",g_x,g_y,g_w,h,C_CARD,C_LINE);
   MakeRect(PFX+"hdr",g_x+1,g_y+1,g_w-2,g_hdrH,C_HEAD,C_HEAD);
   MakeRect(PFX+"bar",g_x+1,g_y+1,S(4),g_hdrH,C_GOLD,C_GOLD);
   MakeText(PFX+"t",g_x+g_pad+S(4),g_y+S(9),"RISK & LOT CALCULATOR",C_TEXT,12,"Segoe UI Semibold",ANCHOR_LEFT_UPPER);
   MakeText(PFX+"s",g_x+g_pad+S(4),g_y+S(31),_Symbol+"  |  drag the lines on the chart",C_MUTED,8,"Segoe UI",ANCHOR_LEFT_UPPER);

   int y=g_y+g_hdrH+S(12);
   for(int i=0; i<rows; i++)
     {
      MakeText(PFX+"lbl_"+g_rows[i],g_x+g_pad,y,g_labels[i],C_MUTED,9,"Segoe UI",ANCHOR_LEFT_UPPER);
      MakeText(PFX+"val_"+g_rows[i],g_x+g_w-g_pad,y,"-",C_TEXT,9,"Segoe UI Semibold",ANCHOR_RIGHT_UPPER);
      y+=g_rowH;
     }
   MakeRect(PFX+"div",g_x+g_pad,y+S(4),g_w-2*g_pad,1,C_LINE,C_LINE);
   MakeText(PFX+"note",g_x+g_pad,y+S(12),"R = reset lines  |  H = hide  |  calculator only",C_MUTED,7,"Segoe UI",ANCHOR_LEFT_UPPER);
  }

void SetPanelVisible(const bool v)
  {
   g_visible=v;
   long tf=v ? OBJ_ALL_PERIODS : OBJ_NO_PERIODS;
   int total=ObjectsTotal(0,-1,-1);
   for(int i=total-1; i>=0; i--)
     {
      string n=ObjectName(0,i,-1,-1);
      if(StringFind(n,PFX)==0 && StringFind(n,"RLC_line_")!=0)
         ObjectSetInteger(0,n,OBJPROP_TIMEFRAMES,tf);
     }
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Loss (or profit) of 1.0 lot between two prices                   |
//+------------------------------------------------------------------+
double ValuePerLot(const bool isBuy,const double from,const double to)
  {
   double pl=0.0;
   ENUM_ORDER_TYPE type=isBuy ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
   if(OrderCalcProfit(type,_Symbol,1.0,from,to,pl))
      return(MathAbs(pl));
//--- fallback: tick value
   double tickSize =SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_SIZE);
   double tickValue=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_VALUE);
   if(tickSize<=0.0)
      return(0.0);
   return(MathAbs(to-from)/tickSize*tickValue);
  }

//+------------------------------------------------------------------+
//| Main calculation                                                 |
//+------------------------------------------------------------------+
void Calculate(void)
  {
   double entry=LinePrice(L_ENTRY);
   double sl   =LinePrice(L_SL);
   double tp   =LinePrice(L_TP);
   if(entry<=0.0 || sl<=0.0 || tp<=0.0)
      return;

   bool isBuy=(sl<entry);
   bool valid=isBuy ? (tp>entry) : (tp<entry && sl>entry);

//--- direction
   if(!valid)
     {
      SetVal("dir","CHECK LINES",C_WARN);
      SetVal("rr","TP and SL on wrong sides",C_WARN);
     }
   else
      SetVal("dir",isBuy ? "BUY" : "SELL",isBuy ? C_BUY : C_SELL);

   double slPts=MathAbs(entry-sl)/_Point;
   double tpPts=MathAbs(tp-entry)/_Point;
   SetVal("entry",DoubleToString(entry,_Digits),C_GOLD);
   SetVal("sl",DoubleToString(sl,_Digits)+"  ("+DoubleToString(slPts,0)+" pts)",C_SELL);
   SetVal("tp",DoubleToString(tp,_Digits)+"  ("+DoubleToString(tpPts,0)+" pts)",C_BUY);
   if(valid && slPts>0.0)
      SetVal("rr","1 : "+DoubleToString(tpPts/slPts,2),C_TEXT);

//--- risk money
   double riskMoney=InpRiskValue;
   if(InpRiskMode==RISK_PCT_BALANCE)
      riskMoney=AccountInfoDouble(ACCOUNT_BALANCE)*InpRiskValue/100.0;
   if(InpRiskMode==RISK_PCT_EQUITY)
      riskMoney=AccountInfoDouble(ACCOUNT_EQUITY)*InpRiskValue/100.0;
   string riskTxt=Money(riskMoney);
   if(InpRiskMode!=RISK_MONEY)
      riskTxt+="  ("+DoubleToString(InpRiskValue,2)+"%)";
   SetVal("risk",riskTxt,C_TEXT);

//--- lot size
   double lossPerLot=ValuePerLot(isBuy,entry,sl);
   if(lossPerLot<=0.0 || !valid)
     {
      SetVal("lot","-",C_MUTED);
      SetVal("real","-",C_MUTED);
      SetVal("profit","-",C_MUTED);
      SetVal("margin","-",C_MUTED);
      ChartRedraw();
      return;
     }
   double minLot=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN);
   double maxLot=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MAX);
   double step  =SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   if(step<=0.0)
      step=0.01;
   int lotDigits=(int)MathMax(0,MathCeil(-MathLog10(step)));

   double rawLot=riskMoney/lossPerLot;
   double lot   =MathFloor(rawLot/step+1e-9)*step;     // round DOWN: never risk more than planned
   bool   forcedMin=false;
   if(lot<minLot)
     {
      lot=minLot;
      forcedMin=true;
     }
   if(lot>maxLot)
      lot=maxLot;
   lot=NormalizeDouble(lot,lotDigits);

   double realRisk=lossPerLot*lot;
   double profit  =ValuePerLot(isBuy,entry,tp)*lot;

   SetVal("lot",DoubleToString(lot,lotDigits),forcedMin ? C_WARN : C_GOLD);
   color realClr=(realRisk>riskMoney*1.01) ? C_WARN : C_TEXT;
   string realTxt=Money(realRisk);
   if(forcedMin)
      realTxt+="  (min lot!)";
   SetVal("real",realTxt,realClr);
   SetVal("profit",Money(profit),C_BUY);

   double margin=0.0;
   if(OrderCalcMargin(isBuy ? ORDER_TYPE_BUY : ORDER_TYPE_SELL,_Symbol,lot,entry,margin))
     {
      color mc=(margin>AccountInfoDouble(ACCOUNT_MARGIN_FREE)) ? C_WARN : C_TEXT;
      SetVal("margin",Money(margin),mc);
     }
   else
      SetVal("margin","n/a",C_MUTED);

   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Keep the entry line on the market price (optional)               |
//+------------------------------------------------------------------+
void FollowMarket(void)
  {
   if(!InpEntryAtMkt)
      return;
   double entry=LinePrice(L_ENTRY);
   double sl   =LinePrice(L_SL);
   bool   isBuy=(sl<entry);
   double mkt  =isBuy ? SymbolInfoDouble(_Symbol,SYMBOL_ASK) : SymbolInfoDouble(_Symbol,SYMBOL_BID);
   if(mkt>0.0 && MathAbs(mkt-entry)>=_Point/2.0)
      SetLinePrice(L_ENTRY,mkt);
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   BuildPanel();
//--- keep lines from a previous run (e.g. after a timeframe change)
   if(ObjectFind(0,L_ENTRY)<0 || ObjectFind(0,L_SL)<0 || ObjectFind(0,L_TP)<0)
      ResetLines();
   FollowMarket();
   Calculate();
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//--- keep the lines when only the timeframe or the inputs change
   bool keepLines=(reason==REASON_CHARTCHANGE || reason==REASON_PARAMETERS);
   for(int i=ObjectsTotal(0,-1,-1)-1; i>=0; i--)
     {
      string n=ObjectName(0,i,-1,-1);
      if(StringFind(n,PFX)!=0)
         continue;
      if(keepLines && StringFind(n,"RLC_line_")==0)
         continue;
      ObjectDelete(0,n);
     }
   ChartRedraw();
  }

//+------------------------------------------------------------------+
void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(id==CHARTEVENT_OBJECT_DRAG && StringFind(sparam,"RLC_line_")==0)
     {
      Calculate();
      return;
     }
   if(id==CHARTEVENT_KEYDOWN)
     {
      if(lparam=='R')
        {
         ResetLines();
         Calculate();
        }
      if(lparam=='H')
         SetPanelVisible(!g_visible);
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
   FollowMarket();
   Calculate();
   return(rates_total);
  }
//+------------------------------------------------------------------+
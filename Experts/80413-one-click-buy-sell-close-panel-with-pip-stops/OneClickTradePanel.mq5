//+------------------------------------------------------------------+
//|                                           OneClickTradePanel.mq5 |
//|                                                   app.develop.sk |
//+------------------------------------------------------------------+
#property copyright "app.develop.sk"
#property version   "1.00"
#property description "Chart panel with BUY, SELL and CLOSE buttons. Orders are sent at market"
#property description "with a fixed lot and stop loss / take profit set in pips."
#include <Trade/Trade.mqh>

//--- input parameters
input double InpLot       = 0.10;   // Lot size
input double InpSLPips    = 30.0;   // Stop loss in pips (0 = none)
input double InpTPPips    = 60.0;   // Take profit in pips (0 = none)
input long   InpMagic     = 990011; // Magic number of panel trades
input int    InpDeviation = 20;     // Maximum price deviation (points)
input int    InpX         = 20;     // Panel X offset from the left edge (pixels)
input int    InpY         = 30;     // Panel Y offset from the top edge (pixels)

#define PREFIX "OCTP_"

CTrade ExtTrade;
double ExtScale = 1.0; // screen DPI scale (1.0 at 96 dpi)
//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- check the input parameters
   if(InpLot<=0.0 || InpSLPips<0.0 || InpTPPips<0.0 || InpDeviation<0)
     {
      Print("Invalid input parameters");
      return(INIT_PARAMETERS_INCORRECT);
     }
   ExtTrade.SetExpertMagicNumber((ulong)InpMagic);
   ExtTrade.SetDeviationInPoints(InpDeviation);
   ExtTrade.SetTypeFillingBySymbol(_Symbol);
//--- scale the panel for high DPI screens
   ExtScale=MathMax(TerminalInfoInteger(TERMINAL_SCREEN_DPI),96)/96.0;
//--- create the panel
   CreateButton("BUY",0,"BUY",clrSeaGreen);
   CreateButton("SELL",1,"SELL",clrFireBrick);
   CreateButton("CLOSE",2,"CLOSE",clrDimGray);
   CreateLabel("INFO",InpY+Px(34));
   UpdateInfo();
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0,PREFIX);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
   UpdateInfo();
  }
//+------------------------------------------------------------------+
//| Button clicks                                                    |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
  {
   if(id!=CHARTEVENT_OBJECT_CLICK || StringFind(sparam,PREFIX)!=0)
      return;
//--- release the button and run its action
   ObjectSetInteger(0,sparam,OBJPROP_STATE,false);
   if(sparam==PREFIX+"BUY")
      OpenPosition(ORDER_TYPE_BUY);
   if(sparam==PREFIX+"SELL")
      OpenPosition(ORDER_TYPE_SELL);
   if(sparam==PREFIX+"CLOSE")
      ClosePositions();
   UpdateInfo();
  }
//+------------------------------------------------------------------+
//| Pixels scaled by the screen DPI                                  |
//+------------------------------------------------------------------+
int Px(const int value)
  {
   return((int)MathRound(value*ExtScale));
  }
//+------------------------------------------------------------------+
//| Create one button of the panel                                   |
//+------------------------------------------------------------------+
void CreateButton(const string name,const int column,const string text,const color back)
  {
   string obj=PREFIX+name;
   ObjectCreate(0,obj,OBJ_BUTTON,0,0,0);
   ObjectSetInteger(0,obj,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,obj,OBJPROP_XDISTANCE,InpX+Px(column*90));
   ObjectSetInteger(0,obj,OBJPROP_YDISTANCE,InpY);
   ObjectSetInteger(0,obj,OBJPROP_XSIZE,Px(84));
   ObjectSetInteger(0,obj,OBJPROP_YSIZE,Px(28));
   ObjectSetInteger(0,obj,OBJPROP_BGCOLOR,back);
   ObjectSetInteger(0,obj,OBJPROP_COLOR,clrWhite);
   ObjectSetInteger(0,obj,OBJPROP_FONTSIZE,10);
   ObjectSetInteger(0,obj,OBJPROP_SELECTABLE,false);
   ObjectSetString(0,obj,OBJPROP_TEXT,text);
  }
//+------------------------------------------------------------------+
//| Create the information line under the buttons                    |
//+------------------------------------------------------------------+
void CreateLabel(const string name,const int y)
  {
   string obj=PREFIX+name;
   ObjectCreate(0,obj,OBJ_LABEL,0,0,0);
   ObjectSetInteger(0,obj,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,obj,OBJPROP_XDISTANCE,InpX);
   ObjectSetInteger(0,obj,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,obj,OBJPROP_COLOR,clrGray);
   ObjectSetInteger(0,obj,OBJPROP_FONTSIZE,9);
   ObjectSetInteger(0,obj,OBJPROP_SELECTABLE,false);
  }
//+------------------------------------------------------------------+
//| Pip size of the chart symbol (10 points on 3 and 5 digit quotes) |
//+------------------------------------------------------------------+
double PipSize()
  {
   return((_Digits==3 || _Digits==5) ? _Point*10.0 : _Point);
  }
//+------------------------------------------------------------------+
//| Lot rounded to the symbol volume step and limits                 |
//+------------------------------------------------------------------+
double NormalizeLot(const double lot)
  {
   double step=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   double vmin=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN);
   double vmax=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MAX);
   double v=(step>0.0) ? MathFloor(lot/step)*step : lot;
   return(MathMin(MathMax(v,vmin),vmax));
  }
//+------------------------------------------------------------------+
//| Send a market order with stop loss and take profit               |
//+------------------------------------------------------------------+
void OpenPosition(const ENUM_ORDER_TYPE type)
  {
   double lot=NormalizeLot(InpLot);
   double pip=PipSize();
   double price=(type==ORDER_TYPE_BUY) ? SymbolInfoDouble(_Symbol,SYMBOL_ASK) : SymbolInfoDouble(_Symbol,SYMBOL_BID);
   double sl=0.0,tp=0.0;
//--- stop loss and take profit in price
   if(InpSLPips>0.0)
      sl=(type==ORDER_TYPE_BUY) ? price-InpSLPips*pip : price+InpSLPips*pip;
   if(InpTPPips>0.0)
      tp=(type==ORDER_TYPE_BUY) ? price+InpTPPips*pip : price-InpTPPips*pip;
   sl=NormalizeDouble(sl,_Digits);
   tp=NormalizeDouble(tp,_Digits);
//--- check the free margin before sending
   double margin=0.0;
   if(!OrderCalcMargin(type,_Symbol,lot,price,margin) || margin>AccountInfoDouble(ACCOUNT_MARGIN_FREE))
     {
      Print("Not enough free margin for ",DoubleToString(lot,2)," lot");
      return;
     }
   if(!ExtTrade.PositionOpen(_Symbol,type,lot,price,sl,tp,"panel"))
      Print("Order failed: ",ExtTrade.ResultRetcodeDescription());
  }
//+------------------------------------------------------------------+
//| Close the panel positions of the chart symbol                    |
//+------------------------------------------------------------------+
void ClosePositions()
  {
   for(int i=PositionsTotal()-1; i>=0; i--)
     {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0)
         continue;
      if(PositionGetString(POSITION_SYMBOL)!=_Symbol || PositionGetInteger(POSITION_MAGIC)!=InpMagic)
         continue;
      if(!ExtTrade.PositionClose(ticket))
         Print("Close failed: ",ExtTrade.ResultRetcodeDescription());
     }
  }
//+------------------------------------------------------------------+
//| Show lot, stops and floating profit of the panel positions       |
//+------------------------------------------------------------------+
void UpdateInfo()
  {
   int    count=0;
   double profit=0.0;
   for(int i=PositionsTotal()-1; i>=0; i--)
     {
      if(PositionGetTicket(i)==0)
         continue;
      if(PositionGetString(POSITION_SYMBOL)!=_Symbol || PositionGetInteger(POSITION_MAGIC)!=InpMagic)
         continue;
      count++;
      profit+=PositionGetDouble(POSITION_PROFIT)+PositionGetDouble(POSITION_SWAP);
     }
   string text=StringFormat("Lot %.2f  SL %.0f  TP %.0f pips  |  Open: %d  P/L: %.2f %s",
                            NormalizeLot(InpLot),InpSLPips,InpTPPips,count,profit,AccountInfoString(ACCOUNT_CURRENCY));
   ObjectSetString(0,PREFIX+"INFO",OBJPROP_TEXT,text);
   ChartRedraw();
  }
//+------------------------------------------------------------------+

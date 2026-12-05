//+------------------------------------------------------------------+
//|                     MQLXpert_Symbol_Trading_Conditions_Inspector |
//|                                         Copyright 2026, MQLXpert |
//|                                             https://mqlxpert.com |
//+------------------------------------------------------------------+
#property copyright "MQLXpert"
#property link      "https://mqlxpert.com/"
#property version   "1.02"
#property description "Displays live symbol specifications, broker trading conditions, account information and estimated margin."
#property indicator_chart_window
#property indicator_plots 0

input group "Inspector Settings"
input int RefreshSeconds=1;
input double SpreadWarningPoints=50.0;

input group "Dashboard Settings"
input bool ShowDashboard=true;
input bool KeepDashboardOnTop=true;
input int DashboardX=15;
input int DashboardY=25;

string g_prefix="MQLXpert_STCI_";
bool g_chartForegroundStored=false;
bool g_chartForegroundWasEnabled=false;

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
int OnInit()
  {
   g_chartForegroundWasEnabled=(bool)ChartGetInteger(0,CHART_FOREGROUND,0);
   g_chartForegroundStored=true;

   if(ShowDashboard && KeepDashboardOnTop && g_chartForegroundWasEnabled)
      ChartSetInteger(0,CHART_FOREGROUND,false);

   EventSetTimer(MathMax(1,RefreshSeconds));
   DrawDashboard();
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   DeleteObjects();

   if(g_chartForegroundStored && KeepDashboardOnTop)
      ChartSetInteger(0,CHART_FOREGROUND,g_chartForegroundWasEnabled);

   ChartRedraw();
  }

//+------------------------------------------------------------------+
//|                                                                  |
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
   return(rates_total);
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void OnTimer()
  {
   if(ShowDashboard)
      DrawDashboard();
   else
      DeleteObjects();
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void DrawDashboard()
  {
   if(!ShowDashboard)
      return;

   CreateBackground();

   MqlTick tick;
   SymbolInfoTick(_Symbol,tick);

   double point=SymbolInfoDouble(_Symbol,SYMBOL_POINT);
   int digits=(int)SymbolInfoInteger(_Symbol,SYMBOL_DIGITS);
   double tickSize=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_SIZE);
   double tickValue=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_VALUE);
   double contractSize=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_CONTRACT_SIZE);
   double minLot=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN);
   double maxLot=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MAX);
   double lotStep=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   int stopsLevel=(int)SymbolInfoInteger(_Symbol,SYMBOL_TRADE_STOPS_LEVEL);
   int freezeLevel=(int)SymbolInfoInteger(_Symbol,SYMBOL_TRADE_FREEZE_LEVEL);

   double spreadPoints=0.0;
   if(point>0.0)
      spreadPoints=(tick.ask-tick.bid)/point;

   bool sessionOpen=IsTradeSessionOpen();
   bool accountTradeAllowed=(bool)AccountInfoInteger(ACCOUNT_TRADE_ALLOWED);
   bool terminalTradeAllowed=(bool)TerminalInfoInteger(TERMINAL_TRADE_ALLOWED);
   ENUM_SYMBOL_TRADE_MODE tradeMode=(ENUM_SYMBOL_TRADE_MODE)SymbolInfoInteger(_Symbol,SYMBOL_TRADE_MODE);
   bool symbolTradeAllowed=(tradeMode!=SYMBOL_TRADE_MODE_DISABLED);
   bool tradingAllowed=accountTradeAllowed && terminalTradeAllowed && symbolTradeAllowed && sessionOpen;

   string currency=AccountInfoString(ACCOUNT_CURRENCY);
   string marginCurrency=SymbolInfoString(_Symbol,SYMBOL_CURRENCY_MARGIN);
   ENUM_SYMBOL_CALC_MODE calcMode=(ENUM_SYMBOL_CALC_MODE)SymbolInfoInteger(_Symbol,SYMBOL_TRADE_CALC_MODE);
   double initialMargin=SymbolInfoDouble(_Symbol,SYMBOL_MARGIN_INITIAL);
   double maintenanceMargin=SymbolInfoDouble(_Symbol,SYMBOL_MARGIN_MAINTENANCE);

   color spreadColor=(SpreadWarningPoints>0.0 && spreadPoints>=SpreadWarningPoints ? clrTomato : clrLimeGreen);
   color allowedColor=(tradingAllowed ? clrLimeGreen : clrTomato);
   color sessionColor=(sessionOpen ? clrLimeGreen : clrTomato);

   int row=0;
   DrawLabel("TITLE","Symbol & Trading Conditions Inspector",row++,clrWhite,10,true);
   DrawLabel("SYMBOL","Symbol: "+_Symbol,row++,clrDeepSkyBlue,9,false);
   DrawLabel("BROKER","Broker: "+AccountInfoString(ACCOUNT_COMPANY),row++,clrWhite,9,false);
   DrawLabel("SERVER","Server: "+AccountInfoString(ACCOUNT_SERVER),row++,clrSilver,8,false);
   DrawLabel("ACCOUNT","Account type: "+AccountModeText(),row++,clrWhite,9,false);
   DrawLabel("LEVERAGE","Leverage: 1:"+IntegerToString((int)AccountInfoInteger(ACCOUNT_LEVERAGE)),row++,clrWhite,9,false);

   DrawLabel("BID","Bid: "+DoubleToString(tick.bid,digits),row++,clrWhite,9,false);
   DrawLabel("ASK","Ask: "+DoubleToString(tick.ask,digits),row++,clrWhite,9,false);
   DrawLabel("SPREAD","Spread: "+DoubleToString(spreadPoints,1)+" pts",row++,spreadColor,9,false);

   DrawLabel("DIGITS","Digits: "+IntegerToString(digits),row++,clrWhite,9,false);
   DrawLabel("POINT","Point: "+DoubleToString(point,digits),row++,clrWhite,9,false);
   DrawLabel("TICKSIZE","Tick size: "+DoubleToString(tickSize,digits),row++,clrWhite,9,false);
   DrawLabel("TICKVALUE","Tick value: "+DoubleToString(tickValue,4)+" "+currency,row++,clrWhite,9,false);
   DrawLabel("CONTRACT","Contract size: "+DoubleToString(contractSize,2),row++,clrWhite,9,false);

   DrawLabel("MINLOT","Min lot: "+DoubleToString(minLot,VolumeDigits(lotStep)),row++,clrWhite,9,false);
   DrawLabel("MAXLOT","Max lot: "+DoubleToString(maxLot,VolumeDigits(lotStep)),row++,clrWhite,9,false);
   DrawLabel("LOTSTEP","Lot step: "+DoubleToString(lotStep,VolumeDigits(lotStep)),row++,clrWhite,9,false);

   DrawLabel("STOPS","Stops level: "+IntegerToString(stopsLevel)+" pts",row++,clrWhite,9,false);
   DrawLabel("FREEZE","Freeze level: "+IntegerToString(freezeLevel)+" pts",row++,clrWhite,9,false);
   DrawLabel("MODE","Trade mode: "+TradeModeText(tradeMode),row++,clrWhite,9,false);
   DrawLabel("SESSION","Trading session: "+(sessionOpen ? "OPEN" : "CLOSED"),row++,sessionColor,9,true);
   DrawLabel("ALLOWED","Trading allowed now: "+(tradingAllowed ? "YES" : "NO"),row++,allowedColor,9,true);
   DrawLabel("CALCMODE","Margin mode: "+CalcModeText(calcMode),row++,clrDeepSkyBlue,9,false);
   DrawLabel("MARGINCURRENCY","Margin currency: "+(marginCurrency=="" ? "N/A" : marginCurrency),row++,clrWhite,9,false);
   DrawLabel("INITIALMARGIN","Initial margin: "+DoubleToString(initialMargin,2),row++,clrWhite,9,false);
   DrawLabel("MAINTMARGIN","Maintenance margin: "+DoubleToString(maintenanceMargin,2),row++,clrWhite,9,false);

   ChartRedraw();
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void CreateBackground()
  {
   string name=g_prefix+"BG";

   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_RECTANGLE_LABEL,0,0,0);

   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,DashboardX);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,DashboardY);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,455);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,600);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,C'8,22,36');
   ObjectSetInteger(0,name,OBJPROP_COLOR,C'37,155,205');
   ObjectSetInteger(0,name,OBJPROP_BORDER_TYPE,BORDER_FLAT);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,0);
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void DrawLabel(const string id,const string text,const int row,const color textColor,const int fontSize,const bool bold)
  {
   string name=g_prefix+id;

   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_LABEL,0,0,0);

   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,DashboardX+14);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,DashboardY+12+(row*22));
   ObjectSetInteger(0,name,OBJPROP_COLOR,textColor);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,fontSize);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,1);
   ObjectSetString(0,name,OBJPROP_FONT,(bold ? "Arial Bold" : "Arial"));
   ObjectSetString(0,name,OBJPROP_TEXT,text);
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
double NormalizeVolume(double volume,const double minLot,const double maxLot,const double lotStep)
  {
   if(lotStep<=0.0)
      return(volume);

   volume=MathMax(minLot,MathMin(maxLot,volume));
   volume=minLot+MathRound((volume-minLot)/lotStep)*lotStep;
   volume=MathMax(minLot,MathMin(maxLot,volume));

   return(NormalizeDouble(volume,VolumeDigits(lotStep)));
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
int VolumeDigits(const double step)
  {
   if(step>=1.0)
      return(0);
   if(step>=0.1)
      return(1);
   if(step>=0.01)
      return(2);
   if(step>=0.001)
      return(3);

   return(4);
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
string AccountModeText()
  {
   ENUM_ACCOUNT_MARGIN_MODE mode=(ENUM_ACCOUNT_MARGIN_MODE)AccountInfoInteger(ACCOUNT_MARGIN_MODE);

   if(mode==ACCOUNT_MARGIN_MODE_RETAIL_HEDGING)
      return("Hedging");

   if(mode==ACCOUNT_MARGIN_MODE_RETAIL_NETTING)
      return("Netting");

   if(mode==ACCOUNT_MARGIN_MODE_EXCHANGE)
      return("Exchange");

   return("Unknown");
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
string TradeModeText(const ENUM_SYMBOL_TRADE_MODE mode)
  {
   if(mode==SYMBOL_TRADE_MODE_DISABLED)
      return("Disabled");

   if(mode==SYMBOL_TRADE_MODE_LONGONLY)
      return("Long only");

   if(mode==SYMBOL_TRADE_MODE_SHORTONLY)
      return("Short only");

   if(mode==SYMBOL_TRADE_MODE_CLOSEONLY)
      return("Close only");

   if(mode==SYMBOL_TRADE_MODE_FULL)
      return("Full");

   return("Unknown");
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
string CalcModeText(const ENUM_SYMBOL_CALC_MODE mode)
  {
   if(mode==SYMBOL_CALC_MODE_FOREX)
      return("Forex");

   if(mode==SYMBOL_CALC_MODE_FOREX_NO_LEVERAGE)
      return("Forex no leverage");

   if(mode==SYMBOL_CALC_MODE_FUTURES)
      return("Futures");

   if(mode==SYMBOL_CALC_MODE_CFD)
      return("CFD");

   if(mode==SYMBOL_CALC_MODE_CFDINDEX)
      return("CFD index");

   if(mode==SYMBOL_CALC_MODE_CFDLEVERAGE)
      return("CFD leverage");

   if(mode==SYMBOL_CALC_MODE_EXCH_STOCKS)
      return("Exchange stocks");

   if(mode==SYMBOL_CALC_MODE_EXCH_FUTURES)
      return("Exchange futures");

   if(mode==SYMBOL_CALC_MODE_EXCH_FUTURES_FORTS)
      return("FORTS futures");

   if(mode==SYMBOL_CALC_MODE_EXCH_BONDS)
      return("Exchange bonds");

   if(mode==SYMBOL_CALC_MODE_EXCH_STOCKS_MOEX)
      return("MOEX stocks");

   if(mode==SYMBOL_CALC_MODE_EXCH_BONDS_MOEX)
      return("MOEX bonds");

   if(mode==SYMBOL_CALC_MODE_SERV_COLLATERAL)
      return("Collateral");

   return("Unknown");
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
bool IsTradeSessionOpen()
  {
   datetime now=TimeTradeServer();
   if(now<=0)
      now=TimeCurrent();

   MqlDateTime nowStruct;
   TimeToStruct(now,nowStruct);

   ENUM_DAY_OF_WEEK day=(ENUM_DAY_OF_WEEK)nowStruct.day_of_week;
   int nowSeconds=nowStruct.hour*3600+nowStruct.min*60+nowStruct.sec;

   for(uint i=0; i<20; i++)
     {
      datetime fromTime=0;
      datetime toTime=0;

      if(!SymbolInfoSessionTrade(_Symbol,day,i,fromTime,toTime))
         break;

      MqlDateTime fromStruct;
      MqlDateTime toStruct;
      TimeToStruct(fromTime,fromStruct);
      TimeToStruct(toTime,toStruct);

      int fromSeconds=fromStruct.hour*3600+fromStruct.min*60+fromStruct.sec;
      int toSeconds=toStruct.hour*3600+toStruct.min*60+toStruct.sec;

      if(fromSeconds==toSeconds)
         return(true);

      if(fromSeconds<toSeconds)
        {
         if(nowSeconds>=fromSeconds && nowSeconds<=toSeconds)
            return(true);
        }
      else
        {
         if(nowSeconds>=fromSeconds || nowSeconds<=toSeconds)
            return(true);
        }
     }

   return(false);
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void DeleteObjects()
  {
   int total=ObjectsTotal(0,0,-1);

   for(int i=total-1; i>=0; i--)
     {
      string name=ObjectName(0,i,0,-1);

      if(StringFind(name,g_prefix)==0)
         ObjectDelete(0,name);
     }
  }
//+------------------------------------------------------------------+

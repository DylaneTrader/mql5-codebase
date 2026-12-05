#property copyright "MQLXpert"
#property link      "https://mqlxpert.com/"
#property version   "1.01"
#property description "Account-wide prop firm risk headroom monitor for daily loss, maximum loss and stop-loss exposure."
#property indicator_chart_window
#property indicator_plots 0

input group "Prop Firm Limits"
input double InitialAccountBalance=100000.0;      // Initial account balance
input double DailyLossPercent=5.0;                // Daily loss limit (%)
input double MaximumLossPercent=10.0;             // Maximum loss limit (%)
input int DailyResetHour=0;                       // Broker-server reset hour

input group "Risk Calculation"
input bool IncludePendingOrders=true;              // Include pending-order SL risk
input bool IncludeCommissionSwap=true;             // Include commission, swap and fees
input double WarningThresholdPercent=80.0;         // Warning when projected limit usage reaches (%)

input group "Alerts"
input bool EnablePopupAlert=true;                  // Popup alert on status change
input bool EnablePushNotification=false;           // Push notification on status change

input group "Dashboard"
input bool ShowDashboard=true;                     // Show risk dashboard
input bool KeepDashboardOnTop=true;                // Keep dashboard above chart objects
input int DashboardX=15;                           // Horizontal position
input int DashboardY=25;                           // Vertical position
input int RefreshSeconds=1;                        // Refresh interval (seconds)

string g_prefix="MQLXpert_PFRHM_";
string g_lastStatus="";
bool g_chartForegroundStored=false;
bool g_chartForegroundWasEnabled=false;

int OnInit()
{
   g_chartForegroundWasEnabled=(bool)ChartGetInteger(0,CHART_FOREGROUND,0);
   g_chartForegroundStored=true;

   if(ShowDashboard && KeepDashboardOnTop && g_chartForegroundWasEnabled)
      ChartSetInteger(0,CHART_FOREGROUND,false);

   EventSetTimer(MathMax(1,RefreshSeconds));
   UpdateMonitor();

   return(INIT_SUCCEEDED);
}

void OnDeinit(const int reason)
{
   EventKillTimer();
   DeleteObjects();

   if(g_chartForegroundStored && KeepDashboardOnTop)
      ChartSetInteger(0,CHART_FOREGROUND,g_chartForegroundWasEnabled);

   ChartRedraw();
}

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

void OnTimer()
{
   UpdateMonitor();
}

void UpdateMonitor()
{
   if(!ShowDashboard)
   {
      DeleteObjects();
      return;
   }

   double equity=AccountInfoDouble(ACCOUNT_EQUITY);
   double balance=AccountInfoDouble(ACCOUNT_BALANCE);
   string currency=AccountInfoString(ACCOUNT_CURRENCY);

   datetime now=TimeTradeServer();
   if(now<=0)
      now=TimeCurrent();

   datetime resetTime=GetDailyResetTime(now);

   double closedPL=GetClosedPL(resetTime,now);
   double floatingPL=GetFloatingPL();

   double dailyLimit=MathMax(0.0,InitialAccountBalance*(DailyLossPercent/100.0));
   double maxLimit=MathMax(0.0,InitialAccountBalance*(MaximumLossPercent/100.0));

   double dailyNet=closedPL+floatingPL;
   double dailyLossUsed=MathMax(0.0,-dailyNet);
   double maxLossUsed=MathMax(0.0,InitialAccountBalance-equity);

   double dailyRemaining=MathMax(0.0,dailyLimit-dailyLossUsed);
   double maxRemaining=MathMax(0.0,maxLimit-maxLossUsed);

   double openSLRisk=0.0;
   double pendingSLRisk=0.0;
   int openNoSL=0;
   int pendingNoSL=0;

   CalculateOpenPositionRisk(openSLRisk,openNoSL);

   if(IncludePendingOrders)
      CalculatePendingOrderRisk(pendingSLRisk,pendingNoSL);

   double totalSLRisk=openSLRisk+pendingSLRisk;
   bool hasUnboundedRisk=(openNoSL>0 || (IncludePendingOrders && pendingNoSL>0));

   double projectedEquity=equity-totalSLRisk;
   double projectedDailyHeadroom=dailyRemaining-totalSLRisk;
   double projectedMaxHeadroom=maxRemaining-totalSLRisk;
   double safeRiskCapacity=MathMin(projectedDailyHeadroom,projectedMaxHeadroom);

   double projectedDailyUsage=0.0;
   double projectedMaxUsage=0.0;

   if(dailyLimit>0.0)
      projectedDailyUsage=((dailyLossUsed+totalSLRisk)/dailyLimit)*100.0;

   if(maxLimit>0.0)
      projectedMaxUsage=((maxLossUsed+totalSLRisk)/maxLimit)*100.0;

   string status=DetermineStatus(dailyLossUsed,
                                 dailyLimit,
                                 maxLossUsed,
                                 maxLimit,
                                 projectedDailyHeadroom,
                                 projectedMaxHeadroom,
                                 projectedDailyUsage,
                                 projectedMaxUsage,
                                 openNoSL,
                                 pendingNoSL);

   DrawDashboard(balance,
                 equity,
                 currency,
                 resetTime,
                 closedPL,
                 floatingPL,
                 dailyLimit,
                 dailyLossUsed,
                 dailyRemaining,
                 maxLimit,
                 maxLossUsed,
                 maxRemaining,
                 openSLRisk,
                 pendingSLRisk,
                 openNoSL,
                 pendingNoSL,
                 projectedEquity,
                 projectedDailyHeadroom,
                 projectedMaxHeadroom,
                 safeRiskCapacity,
                 hasUnboundedRisk,
                 status);

   HandleAlerts(status,
                currency,
                projectedDailyHeadroom,
                projectedMaxHeadroom,
                openNoSL,
                pendingNoSL);

   ChartRedraw();
}

datetime GetDailyResetTime(const datetime now)
{
   MqlDateTime dt;
   TimeToStruct(now,dt);

   int resetHour=MathMax(0,MathMin(23,DailyResetHour));

   MqlDateTime reset=dt;
   reset.hour=resetHour;
   reset.min=0;
   reset.sec=0;

   datetime resetTime=StructToTime(reset);

   if(now<resetTime)
      resetTime-=86400;

   return(resetTime);
}

double GetClosedPL(const datetime fromTime,const datetime toTime)
{
   if(!HistorySelect(fromTime,toTime))
      return(0.0);

   double total=0.0;
   int deals=HistoryDealsTotal();

   for(int i=0; i<deals; i++)
   {
      ulong ticket=HistoryDealGetTicket(i);
      if(ticket==0)
         continue;

      ENUM_DEAL_TYPE type=(ENUM_DEAL_TYPE)HistoryDealGetInteger(ticket,DEAL_TYPE);

      if(type!=DEAL_TYPE_BUY && type!=DEAL_TYPE_SELL)
         continue;

      total+=HistoryDealGetDouble(ticket,DEAL_PROFIT);

      if(IncludeCommissionSwap)
      {
         total+=HistoryDealGetDouble(ticket,DEAL_COMMISSION);
         total+=HistoryDealGetDouble(ticket,DEAL_SWAP);
         total+=HistoryDealGetDouble(ticket,DEAL_FEE);
      }
   }

   return(total);
}

double GetFloatingPL()
{
   double total=0.0;
   int positions=PositionsTotal();

   for(int i=0; i<positions; i++)
   {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0)
         continue;

      total+=PositionGetDouble(POSITION_PROFIT);

      if(IncludeCommissionSwap)
         total+=PositionGetDouble(POSITION_SWAP);
   }

   return(total);
}

void CalculateOpenPositionRisk(double &risk,int &noSL)
{
   risk=0.0;
   noSL=0;

   int positions=PositionsTotal();

   for(int i=0; i<positions; i++)
   {
      ulong ticket=PositionGetTicket(i);
      if(ticket==0)
         continue;

      string symbol=PositionGetString(POSITION_SYMBOL);
      double volume=PositionGetDouble(POSITION_VOLUME);
      double sl=PositionGetDouble(POSITION_SL);
      ENUM_POSITION_TYPE type=(ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);

      if(sl<=0.0)
      {
         noSL++;
         continue;
      }

      MqlTick tick;
      if(!SymbolInfoTick(symbol,tick))
         continue;

      double currentPrice=(type==POSITION_TYPE_BUY ? tick.bid : tick.ask);

      if(currentPrice<=0.0)
         continue;

      risk+=PriceDistanceToMoney(symbol,MathAbs(currentPrice-sl),volume);
   }
}

void CalculatePendingOrderRisk(double &risk,int &noSL)
{
   risk=0.0;
   noSL=0;

   int orders=OrdersTotal();

   for(int i=0; i<orders; i++)
   {
      ulong ticket=OrderGetTicket(i);
      if(ticket==0)
         continue;

      ENUM_ORDER_TYPE type=(ENUM_ORDER_TYPE)OrderGetInteger(ORDER_TYPE);

      if(!IsPendingOrder(type))
         continue;

      string symbol=OrderGetString(ORDER_SYMBOL);
      double volume=OrderGetDouble(ORDER_VOLUME_CURRENT);
      double openPrice=OrderGetDouble(ORDER_PRICE_OPEN);
      double sl=OrderGetDouble(ORDER_SL);

      if(sl<=0.0)
      {
         noSL++;
         continue;
      }

      if(openPrice<=0.0 || volume<=0.0)
         continue;

      risk+=PriceDistanceToMoney(symbol,MathAbs(openPrice-sl),volume);
   }
}

bool IsPendingOrder(const ENUM_ORDER_TYPE type)
{
   return(type==ORDER_TYPE_BUY_LIMIT ||
          type==ORDER_TYPE_SELL_LIMIT ||
          type==ORDER_TYPE_BUY_STOP ||
          type==ORDER_TYPE_SELL_STOP ||
          type==ORDER_TYPE_BUY_STOP_LIMIT ||
          type==ORDER_TYPE_SELL_STOP_LIMIT);
}

double PriceDistanceToMoney(const string symbol,const double distance,const double volume)
{
   if(distance<=0.0 || volume<=0.0)
      return(0.0);

   double tickSize=SymbolInfoDouble(symbol,SYMBOL_TRADE_TICK_SIZE);
   double tickValue=SymbolInfoDouble(symbol,SYMBOL_TRADE_TICK_VALUE_LOSS);

   if(tickValue<=0.0)
      tickValue=SymbolInfoDouble(symbol,SYMBOL_TRADE_TICK_VALUE);

   if(tickSize<=0.0 || tickValue<=0.0)
      return(0.0);

   return((distance/tickSize)*tickValue*volume);
}

string DetermineStatus(const double dailyLossUsed,
                       const double dailyLimit,
                       const double maxLossUsed,
                       const double maxLimit,
                       const double projectedDailyHeadroom,
                       const double projectedMaxHeadroom,
                       const double projectedDailyUsage,
                       const double projectedMaxUsage,
                       const int openNoSL,
                       const int pendingNoSL)
{
   if((dailyLimit>0.0 && dailyLossUsed>=dailyLimit) ||
      (maxLimit>0.0 && maxLossUsed>=maxLimit))
      return("LIMIT BREACHED");

   if(projectedDailyHeadroom<=0.0 || projectedMaxHeadroom<=0.0)
      return("OVEREXPOSED");

   if(openNoSL>0 || (IncludePendingOrders && pendingNoSL>0))
      return("WARNING");

   if(projectedDailyUsage>=WarningThresholdPercent ||
      projectedMaxUsage>=WarningThresholdPercent)
      return("WARNING");

   return("SAFE");
}

void DrawDashboard(const double balance,
                   const double equity,
                   const string currency,
                   const datetime resetTime,
                   const double closedPL,
                   const double floatingPL,
                   const double dailyLimit,
                   const double dailyLossUsed,
                   const double dailyRemaining,
                   const double maxLimit,
                   const double maxLossUsed,
                   const double maxRemaining,
                   const double openSLRisk,
                   const double pendingSLRisk,
                   const int openNoSL,
                   const int pendingNoSL,
                   const double projectedEquity,
                   const double projectedDailyHeadroom,
                   const double projectedMaxHeadroom,
                   const double safeRiskCapacity,
                   const bool hasUnboundedRisk,
                   const string status)
{
   CreateBackground();

   color statusColor=clrLimeGreen;

   if(status=="WARNING")
      statusColor=clrOrange;
   else if(status=="OVEREXPOSED" || status=="LIMIT BREACHED")
      statusColor=clrTomato;

   int row=0;

   DrawLabel("TITLE","Prop Firm Risk Headroom Monitor",row++,clrWhite,10,true);
   DrawLabel("STATUS","Status: "+status,row++,statusColor,10,true);

   DrawLabel("BALANCE","Balance: "+Money(balance,currency),row++,clrWhite,9,false);
   DrawLabel("EQUITY","Equity: "+Money(equity,currency),row++,clrWhite,9,false);
   DrawLabel("INITIAL","Initial balance: "+Money(InitialAccountBalance,currency),row++,clrSilver,9,false);
   DrawLabel("RESET","Daily reset: "+TimeToString(resetTime,TIME_DATE|TIME_MINUTES),row++,clrSilver,8,false);

   DrawLabel("CLOSED","Today's closed P/L: "+SignedMoney(closedPL,currency),row++,PLColor(closedPL),9,false);
   DrawLabel("FLOATING","Floating P/L: "+SignedMoney(floatingPL,currency),row++,PLColor(floatingPL),9,false);

   DrawLabel("DAILYLIMIT","Daily loss limit: "+Money(dailyLimit,currency),row++,clrWhite,9,false);
   DrawLabel("DAILYUSED","Daily loss used: "+Money(dailyLossUsed,currency),row++,RiskColor(dailyLossUsed,dailyLimit),9,false);
   DrawLabel("DAILYREM","Daily loss remaining: "+Money(dailyRemaining,currency),row++,clrDeepSkyBlue,9,true);

   DrawLabel("MAXLIMIT","Maximum loss limit: "+Money(maxLimit,currency),row++,clrWhite,9,false);
   DrawLabel("MAXUSED","Maximum loss used: "+Money(maxLossUsed,currency),row++,RiskColor(maxLossUsed,maxLimit),9,false);
   DrawLabel("MAXREM","Maximum loss remaining: "+Money(maxRemaining,currency),row++,clrDeepSkyBlue,9,true);

   DrawLabel("OPENRISK","Open-position SL risk: "+Money(openSLRisk,currency),row++,clrWhite,9,false);
   DrawLabel("PENDINGRISK","Pending-order SL risk: "+Money(pendingSLRisk,currency),row++,clrWhite,9,false);
   DrawLabel("NOSL","No-SL positions / pending: "+IntegerToString(openNoSL)+" / "+IntegerToString(pendingNoSL),row++,
             ((openNoSL>0 || pendingNoSL>0) ? clrOrange : clrLimeGreen),9,false);

   if(hasUnboundedRisk)
   {
      DrawLabel("PROJEQUITY","Projected equity at all SLs: UNKNOWN",row++,clrOrange,9,true);
      DrawLabel("PROJDAILY","Projected daily headroom: UNKNOWN",row++,clrOrange,9,true);
      DrawLabel("PROJMAX","Projected max-loss headroom: UNKNOWN",row++,clrOrange,9,true);
      DrawLabel("CAPACITY","Safe remaining risk capacity: UNKNOWN",row++,clrOrange,9,true);
   }
   else
   {
      DrawLabel("PROJEQUITY","Projected equity at all SLs: "+Money(projectedEquity,currency),row++,clrWhite,9,false);
      DrawLabel("PROJDAILY","Projected daily headroom: "+SignedMoney(projectedDailyHeadroom,currency),row++,
                (projectedDailyHeadroom>0.0 ? clrLimeGreen : clrTomato),9,true);
      DrawLabel("PROJMAX","Projected max-loss headroom: "+SignedMoney(projectedMaxHeadroom,currency),row++,
                (projectedMaxHeadroom>0.0 ? clrLimeGreen : clrTomato),9,true);
      DrawLabel("CAPACITY","Safe remaining risk capacity: "+SignedMoney(safeRiskCapacity,currency),row++,
                (safeRiskCapacity>0.0 ? clrDeepSkyBlue : clrTomato),9,true);
   }
}

void CreateBackground()
{
   string name=g_prefix+"BG";

   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_RECTANGLE_LABEL,0,0,0);

   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,DashboardX);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,DashboardY);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,470);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,500);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,C'8,22,36');
   ObjectSetInteger(0,name,OBJPROP_COLOR,C'37,155,205');
   ObjectSetInteger(0,name,OBJPROP_BORDER_TYPE,BORDER_FLAT);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,0);
}

void DrawLabel(const string id,
               const string text,
               const int row,
               const color textColor,
               const int fontSize,
               const bool bold)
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

color PLColor(const double value)
{
   if(value>0.0)
      return(clrLimeGreen);

   if(value<0.0)
      return(clrTomato);

   return(clrWhite);
}

color RiskColor(const double used,const double limit)
{
   if(limit<=0.0)
      return(clrWhite);

   double usage=(used/limit)*100.0;

   if(usage>=100.0)
      return(clrTomato);

   if(usage>=WarningThresholdPercent)
      return(clrOrange);

   return(clrWhite);
}

string Money(const double value,const string currency)
{
   return(DoubleToString(value,2)+" "+currency);
}

string SignedMoney(const double value,const string currency)
{
   string prefix=(value>0.0 ? "+" : "");
   return(prefix+DoubleToString(value,2)+" "+currency);
}

void HandleAlerts(const string status,
                  const string currency,
                  const double projectedDailyHeadroom,
                  const double projectedMaxHeadroom,
                  const int openNoSL,
                  const int pendingNoSL)
{
   if(status==g_lastStatus)
      return;

   if(g_lastStatus=="")
   {
      g_lastStatus=status;
      return;
   }

   g_lastStatus=status;

   if(status=="SAFE")
      return;

   string message="Prop Firm Risk Monitor: "+status+
                  " | Daily headroom "+SignedMoney(projectedDailyHeadroom,currency)+
                  " | Max headroom "+SignedMoney(projectedMaxHeadroom,currency)+
                  " | No-SL "+IntegerToString(openNoSL+pendingNoSL);

   if(EnablePopupAlert)
      Alert(message);

   if(EnablePushNotification)
      SendNotification(message);
}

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

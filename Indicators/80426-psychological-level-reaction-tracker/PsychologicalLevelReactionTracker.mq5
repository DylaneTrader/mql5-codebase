//+------------------------------------------------------------------+
//|                     PsychologicalLevelReactionTracker.mq5        |
//|                     Developed by MQLXpert                        |
//|                     Code for Traders. By Traders.                 |
//+------------------------------------------------------------------+
#property copyright "MQLXpert"
#property link      "https://www.mqlxpert.com"
#property version   "1.01"
#property description "Psychological level reaction tracker for MetaTrader 5."
#property indicator_chart_window
#property indicator_plots 0
#property indicator_buffers 0

input group "Level Settings"
input bool   AutoMajorStep             = true;      // Automatically choose the major level spacing
input double ManualMajorStep           = 100.0;     // Major level spacing in price units
input int    LevelsAboveBelow          = 8;         // Quarter levels shown above/below current price
input bool   ShowLevelLabels           = true;      // Show 00/25/50/75 labels

input group "Historical Statistics"
input int    HistoryBars               = 1500;      // Bars used for historical statistics
input int    ConfirmationBars          = 3;         // Bars used to classify the reaction
input int    TouchTolerancePoints      = 20;        // Distance from a level counted as a touch
input int    SweepPenetrationPoints    = 10;        // Minimum penetration before sweep classification
input bool   UseSessionFilter          = false;     // Restrict statistics to a broker-time session
input int    SessionStartHour          = 7;         // Session start hour
input int    SessionEndHour            = 17;        // Session end hour

input group "Alerts"
input bool   EnableAlerts              = true;      // Alert when price reaches a psychological level
input int    AlertDistancePoints       = 20;        // Alert distance from a level in points
input bool   PopupAlert                = true;      // Terminal popup alert
input bool   PushNotification          = false;     // MetaQuotes push notification

input group "Display"
input color  MajorLevelColor           = clrDeepSkyBlue;
input color  MidLevelColor             = clrRed;
input color  QuarterLevelColor         = clrBlack;
input ENUM_LINE_STYLE MajorLineStyle   = STYLE_SOLID;
input ENUM_LINE_STYLE MinorLineStyle   = STYLE_DOT;
input int    MajorLineWidth            = 2;
input int    MinorLineWidth            = 1;
input bool   ShowDashboard             = true;
input ENUM_BASE_CORNER DashboardCorner = CORNER_LEFT_UPPER;
input int    DashboardX                = 12;
input int    DashboardY                = 28;

string   g_linePrefix  = "MQLX_PSY_LINE_";
string   g_panelPrefix = "MQLX_PSY_PANEL_";

int      g_touches     = 0;
int      g_rejections  = 0;
int      g_breaks      = 0;
int      g_sweeps      = 0;
double   g_avgReaction = 0.0;

datetime g_lastBarTime = 0;
datetime g_lastAlertBar = 0;
double   g_lastAlertLevel = 0.0;

//+------------------------------------------------------------------+
//| Delete objects by prefix                                         |
//+------------------------------------------------------------------+
void DeleteByPrefix(const string prefix)
{
   for(int i=ObjectsTotal(0)-1; i>=0; i--)
   {
      string name=ObjectName(0,i);

      if(StringFind(name,prefix)==0)
         ObjectDelete(0,name);
   }
}

//+------------------------------------------------------------------+
//| Return an automatic major psychological level step               |
//+------------------------------------------------------------------+
double GetAutoMajorStep()
{
   double point=SymbolInfoDouble(_Symbol,SYMBOL_POINT);
   int digits=(int)SymbolInfoInteger(_Symbol,SYMBOL_DIGITS);
   ENUM_SYMBOL_CALC_MODE calc_mode=(ENUM_SYMBOL_CALC_MODE)SymbolInfoInteger(_Symbol,SYMBOL_TRADE_CALC_MODE);

   if(calc_mode==SYMBOL_CALC_MODE_FOREX || calc_mode==SYMBOL_CALC_MODE_FOREX_NO_LEVERAGE)
   {
      double pip=point;

      if(digits==3 || digits==5)
         pip=point*10.0;

      return(pip*100.0);
   }

   double price=SymbolInfoDouble(_Symbol,SYMBOL_BID);

   if(price>=10000.0)
      return(1000.0);

   if(price>=1000.0)
      return(100.0);

   if(price>=100.0)
      return(10.0);

   if(price>=10.0)
      return(1.0);

   if(price>=1.0)
      return(0.1);

   if(price>=0.1)
      return(0.01);

   if(price>=0.01)
      return(0.001);

   return(MathMax(point*100.0,point));
}

//+------------------------------------------------------------------+
//| Return configured major step                                     |
//+------------------------------------------------------------------+
double GetMajorStep()
{
   double step=(AutoMajorStep ? GetAutoMajorStep() : ManualMajorStep);
   double tick_size=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_SIZE);

   if(tick_size<=0.0)
      tick_size=SymbolInfoDouble(_Symbol,SYMBOL_POINT);

   if(step<tick_size)
      step=tick_size;

   return(step);
}

//+------------------------------------------------------------------+
//| Normalize price to the symbol tick size                          |
//+------------------------------------------------------------------+
double NormalizeToTick(const double price)
{
   double tick_size=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_SIZE);

   if(tick_size<=0.0)
      return(NormalizeDouble(price,_Digits));

   return(NormalizeDouble(MathRound(price/tick_size)*tick_size,_Digits));
}

//+------------------------------------------------------------------+
//| Return quarter type                                              |
//+------------------------------------------------------------------+
string GetLevelType(const double level,const double quarter_step)
{
   if(quarter_step<=0.0)
      return("");

   long index=(long)MathRound(level/quarter_step);
   int slot=(int)(index%4);

   if(slot<0)
      slot+=4;

   if(slot==0)
      return("00");

   if(slot==1)
      return("25");

   if(slot==2)
      return("50");

   return("75");
}

//+------------------------------------------------------------------+
//| Return line colour                                               |
//+------------------------------------------------------------------+
color GetLevelColor(const string type)
{
   if(type=="00")
      return(MajorLevelColor);

   if(type=="50")
      return(MidLevelColor);

   return(QuarterLevelColor);
}

//+------------------------------------------------------------------+
//| Draw one psychological level                                     |
//+------------------------------------------------------------------+
void DrawLevel(const double level,const double quarter_step,const int sequence)
{
   string type=GetLevelType(level,quarter_step);
   string name=g_linePrefix+"H_"+IntegerToString(sequence);

   if(!ObjectCreate(0,name,OBJ_HLINE,0,0,level))
      return;

   bool major=(type=="00");

   ObjectSetInteger(0,name,OBJPROP_COLOR,GetLevelColor(type));
   ObjectSetInteger(0,name,OBJPROP_STYLE,(major ? MajorLineStyle : MinorLineStyle));
   ObjectSetInteger(0,name,OBJPROP_WIDTH,(major ? MajorLineWidth : MinorLineWidth));
   ObjectSetInteger(0,name,OBJPROP_BACK,true);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetString(0,name,OBJPROP_TOOLTIP,type+"  "+DoubleToString(level,_Digits));

   if(!ShowLevelLabels)
      return;

   string text_name=g_linePrefix+"T_"+IntegerToString(sequence);
   int period_seconds=PeriodSeconds(_Period);

   if(period_seconds<=0)
      period_seconds=60;

   datetime label_time=TimeCurrent()+(datetime)(period_seconds*3);

   if(ObjectCreate(0,text_name,OBJ_TEXT,0,label_time,level))
   {
      ObjectSetString(0,text_name,OBJPROP_TEXT,type+"  "+DoubleToString(level,_Digits));
      ObjectSetInteger(0,text_name,OBJPROP_COLOR,GetLevelColor(type));
      ObjectSetInteger(0,text_name,OBJPROP_FONTSIZE,8);
      ObjectSetInteger(0,text_name,OBJPROP_ANCHOR,ANCHOR_LEFT_LOWER);
      ObjectSetInteger(0,text_name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,text_name,OBJPROP_HIDDEN,true);
   }
}

//+------------------------------------------------------------------+
//| Draw visible levels                                              |
//+------------------------------------------------------------------+
void DrawLevels()
{
   DeleteByPrefix(g_linePrefix);

   double bid=SymbolInfoDouble(_Symbol,SYMBOL_BID);
   double major_step=GetMajorStep();
   double quarter_step=major_step/4.0;

   if(bid<=0.0 || quarter_step<=0.0)
      return;

   long center=(long)MathRound(bid/quarter_step);
   int sequence=0;

   for(int offset=-LevelsAboveBelow; offset<=LevelsAboveBelow; offset++)
   {
      double level=NormalizeToTick((center+offset)*quarter_step);
      DrawLevel(level,quarter_step,sequence);
      sequence++;
   }

   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| Check session filter                                             |
//+------------------------------------------------------------------+
bool IsInsideSession(const datetime bar_time)
{
   if(!UseSessionFilter)
      return(true);

   MqlDateTime dt;
   TimeToStruct(bar_time,dt);

   int hour=dt.hour;

   if(SessionStartHour==SessionEndHour)
      return(true);

   if(SessionStartHour<SessionEndHour)
      return(hour>=SessionStartHour && hour<SessionEndHour);

   return(hour>=SessionStartHour || hour<SessionEndHour);
}

//+------------------------------------------------------------------+
//| Calculate historical reaction statistics                         |
//+------------------------------------------------------------------+
void CalculateStatistics()
{
   g_touches=0;
   g_rejections=0;
   g_breaks=0;
   g_sweeps=0;
   g_avgReaction=0.0;

   int confirm=MathMax(1,ConfirmationBars);
   int requested=MathMax(100,HistoryBars)+confirm+10;

   MqlRates rates[];
   ArraySetAsSeries(rates,true);

   int copied=CopyRates(_Symbol,_Period,0,requested,rates);

   if(copied<=confirm+5)
      return;

   double major_step=GetMajorStep();
   double quarter_step=major_step/4.0;
   double point=SymbolInfoDouble(_Symbol,SYMBOL_POINT);

   if(quarter_step<=0.0 || point<=0.0)
      return;

   double tolerance=MathMax(0,TouchTolerancePoints)*point;
   double sweep_penetration=MathMax(0,SweepPenetrationPoints)*point;

   int max_index=MathMin(HistoryBars,copied-confirm-2);
   double reaction_sum_points=0.0;

   for(int i=max_index; i>=confirm+1; i--)
   {
      if(!IsInsideSession(rates[i].time))
         continue;

      long first_index=(long)MathFloor((rates[i].low-tolerance)/quarter_step);
      long last_index=(long)MathCeil((rates[i].high+tolerance)/quarter_step);

      if(last_index-first_index>12)
         continue;

      for(long level_index=first_index; level_index<=last_index; level_index++)
      {
         double level=level_index*quarter_step;

         bool touched=(rates[i].low<=level+tolerance && rates[i].high>=level-tolerance);

         if(!touched)
            continue;

         bool previous_touch=(rates[i+1].low<=level+tolerance &&
                              rates[i+1].high>=level-tolerance);

         if(previous_touch)
            continue;

         int approach=0;

         if(rates[i+1].close<level)
            approach=-1;
         else if(rates[i+1].close>level)
            approach=1;
         else if(rates[i].open<level)
            approach=-1;
         else if(rates[i].open>level)
            approach=1;

         if(approach==0)
            continue;

         double max_above=0.0;
         double max_below=0.0;

         for(int j=i; j>=i-confirm; j--)
         {
            max_above=MathMax(max_above,rates[j].high-level);
            max_below=MathMax(max_below,level-rates[j].low);
         }

         double final_close=rates[i-confirm].close;
         bool sweep=false;
         bool breakout=false;

         if(approach<0)
         {
            sweep=(max_above>=sweep_penetration && final_close<level-tolerance);

            if(!sweep)
               breakout=(final_close>level+tolerance);
         }
         else
         {
            sweep=(max_below>=sweep_penetration && final_close>level+tolerance);

            if(!sweep)
               breakout=(final_close<level-tolerance);
         }

         g_touches++;

         if(sweep)
            g_sweeps++;
         else if(breakout)
            g_breaks++;
         else
            g_rejections++;

         reaction_sum_points+=MathMax(max_above,max_below)/point;
      }
   }

   if(g_touches>0)
      g_avgReaction=reaction_sum_points/g_touches;
}

//+------------------------------------------------------------------+
//| Create/update dashboard background                               |
//+------------------------------------------------------------------+
void UpdatePanelBackground()
{
   string name=g_panelPrefix+"BG";

   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_RECTANGLE_LABEL,0,0,0);

   ObjectSetInteger(0,name,OBJPROP_CORNER,DashboardCorner);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,DashboardX);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,DashboardY);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,340);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,154);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,C'15,23,32');
   ObjectSetInteger(0,name,OBJPROP_BORDER_COLOR,C'48,174,214');
   ObjectSetInteger(0,name,OBJPROP_BORDER_TYPE,BORDER_FLAT);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTED,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,1000);
}

//+------------------------------------------------------------------+
//| Create/update dashboard label                                    |
//+------------------------------------------------------------------+
void UpdatePanelLabel(const string key,const string text,const int y,const color text_color,const int size=9)
{
   string name=g_panelPrefix+key;

   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_LABEL,0,0,0);

   ObjectSetInteger(0,name,OBJPROP_CORNER,DashboardCorner);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,DashboardX+12);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,DashboardY+y);
   ObjectSetInteger(0,name,OBJPROP_COLOR,text_color);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,size);
   ObjectSetString(0,name,OBJPROP_FONT,"Arial");
   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
}

//+------------------------------------------------------------------+
//| Update dashboard                                                 |
//+------------------------------------------------------------------+
void UpdateDashboard()
{
   if(!ShowDashboard)
   {
      DeleteByPrefix(g_panelPrefix);
      return;
   }

   double bid=SymbolInfoDouble(_Symbol,SYMBOL_BID);
   double major_step=GetMajorStep();
   double quarter_step=major_step/4.0;
   double point=SymbolInfoDouble(_Symbol,SYMBOL_POINT);

   if(quarter_step<=0.0 || point<=0.0)
      return;

   double nearest=NormalizeToTick(MathRound(bid/quarter_step)*quarter_step);
   double distance_points=MathAbs(bid-nearest)/point;
   string nearest_type=GetLevelType(nearest,quarter_step);

   double rejection_pct=(g_touches>0 ? 100.0*g_rejections/g_touches : 0.0);
   double break_pct=(g_touches>0 ? 100.0*g_breaks/g_touches : 0.0);
   double sweep_pct=(g_touches>0 ? 100.0*g_sweeps/g_touches : 0.0);

   UpdatePanelBackground();

   UpdatePanelLabel("TITLE","Psychological Level Reaction Tracker",10,clrWhite,10);
   UpdatePanelLabel("STEP",
                    "Major: "+DoubleToString(major_step,_Digits)+
                    "   Quarter: "+DoubleToString(quarter_step,_Digits),
                    34,C'170,205,220');
   UpdatePanelLabel("NEAREST",
                    "Nearest: "+nearest_type+"  "+DoubleToString(nearest,_Digits)+
                    "   Distance: "+DoubleToString(distance_points,1)+" pts",
                    54,C'170,205,220');
   UpdatePanelLabel("TOUCHES","Touches: "+IntegerToString(g_touches),76,clrWhite);
   UpdatePanelLabel("REJECT",
                    "Rejections: "+IntegerToString(g_rejections)+
                    " ("+DoubleToString(rejection_pct,1)+"%)",
                    96,C'120,220,170');
   UpdatePanelLabel("BREAK",
                    "Breaks: "+IntegerToString(g_breaks)+
                    " ("+DoubleToString(break_pct,1)+"%)",
                    114,C'255,190,95');
   UpdatePanelLabel("SWEEP",
                    "Sweeps: "+IntegerToString(g_sweeps)+
                    " ("+DoubleToString(sweep_pct,1)+"%)   Avg reaction: "+
                    DoubleToString(g_avgReaction,1)+" pts",
                    132,C'115,195,240');
}

//+------------------------------------------------------------------+
//| Alert when current price reaches nearest level                   |
//+------------------------------------------------------------------+
void CheckLevelAlert()
{
   if(!EnableAlerts)
      return;

   double bid=SymbolInfoDouble(_Symbol,SYMBOL_BID);
   double point=SymbolInfoDouble(_Symbol,SYMBOL_POINT);
   double major_step=GetMajorStep();
   double quarter_step=major_step/4.0;

   if(bid<=0.0 || point<=0.0 || quarter_step<=0.0)
      return;

   double nearest=NormalizeToTick(MathRound(bid/quarter_step)*quarter_step);
   double distance_points=MathAbs(bid-nearest)/point;

   if(distance_points>AlertDistancePoints)
      return;

   datetime current_bar=iTime(_Symbol,_Period,0);

   if(current_bar==g_lastAlertBar && MathAbs(nearest-g_lastAlertLevel)<point)
      return;

   string type=GetLevelType(nearest,quarter_step);

   string timeframe=EnumToString(_Period);
   StringReplace(timeframe,"PERIOD_","");
   
   string message=_Symbol+" "+timeframe+
                  " reached psychological level "+type+
                  " at "+DoubleToString(nearest,_Digits);

   if(PopupAlert)
      Alert(message);

   if(PushNotification)
      SendNotification(message);

   g_lastAlertBar=current_bar;
   g_lastAlertLevel=nearest;
}

//+------------------------------------------------------------------+
//| Initialization                                                   |
//+------------------------------------------------------------------+
int OnInit()
{
   IndicatorSetString(INDICATOR_SHORTNAME,"Psychological Level Reaction Tracker");

   if(LevelsAboveBelow<1 || HistoryBars<100 || ConfirmationBars<1)
      return(INIT_PARAMETERS_INCORRECT);

   if(!AutoMajorStep && ManualMajorStep<=0.0)
      return(INIT_PARAMETERS_INCORRECT);

   if(SessionStartHour<0 || SessionStartHour>23 ||
      SessionEndHour<0 || SessionEndHour>23)
      return(INIT_PARAMETERS_INCORRECT);

   CalculateStatistics();
   DrawLevels();
   UpdateDashboard();

   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Deinitialization                                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   DeleteByPrefix(g_linePrefix);
   DeleteByPrefix(g_panelPrefix);
   ChartRedraw(0);
}

//+------------------------------------------------------------------+
//| Indicator calculation                                            |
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
   datetime current_bar=iTime(_Symbol,_Period,0);

   if(current_bar!=g_lastBarTime)
   {
      g_lastBarTime=current_bar;
      CalculateStatistics();
      DrawLevels();
   }

   UpdateDashboard();
   CheckLevelAlert();

   return(rates_total);
}

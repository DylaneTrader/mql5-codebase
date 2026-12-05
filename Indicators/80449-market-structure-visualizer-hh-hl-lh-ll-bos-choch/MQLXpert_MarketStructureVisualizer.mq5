//+------------------------------------------------------------------+
//|                        MQLXpert_MarketStructureVisualizer.mq5    |
//|                                        Developed by MQLXpert     |
//|                                    Code for Traders. By Traders. |
//+------------------------------------------------------------------+
#property copyright "MQLXpert"
#property link      "https://www.mqlxpert.com"
#property version   "1.02"
#property indicator_chart_window
#property indicator_plots 0

enum ENUM_BREAK_CONFIRMATION
{
   BREAK_CONFIRM_CLOSE=0,
   BREAK_CONFIRM_WICK=1
};

input group "Swing Settings"
input int                        SwingStrength=12;
input int                        MaxBars=2000;
input ENUM_BREAK_CONFIRMATION    BreakConfirmation=BREAK_CONFIRM_CLOSE;
input int                        MinimumLabelOffsetPoints=20;

input group "Display Settings"
input bool                       ShowSwingLabels=true;
input bool                       ShowStructureBreaks=true;
input bool                       ShowDashboard=true;
input bool                       KeepDashboardOnTop=true;
input color                      BullishColor=clrDeepSkyBlue;
input color                      BearishColor=clrTomato;
input color                      NeutralColor=clrSilver;
input int                        StructureLineWidth=2;
input int                        DashboardX=15;
input int                        DashboardY=25;

input group "Alert Settings"
input bool                       EnableAlerts=false;
input bool                       AlertOnBOS=true;
input bool                       AlertOnCHoCH=true;
input bool                       PopupAlert=true;
input bool                       PushNotification=false;

string   g_prefix="MQLXpert_MS_";
datetime g_lastBarTime=0;
datetime g_lastAlertTime=0;
bool     g_alertsReady=false;
bool     g_chartForegroundStored=false;
bool     g_chartForegroundWasEnabled=false;

int      g_currentBias=0;
string   g_lastEventText="None";
datetime g_lastEventTime=0;
double   g_lastSwingHigh=0.0;
double   g_lastSwingLow=0.0;

int OnInit()
{
   IndicatorSetString(INDICATOR_SHORTNAME,"MQLXpert Market Structure Visualizer");

   if(SwingStrength<1 || MaxBars<100 || MinimumLabelOffsetPoints<0 || StructureLineWidth<1)
      return(INIT_PARAMETERS_INCORRECT);

   g_chartForegroundWasEnabled=(bool)ChartGetInteger(0,CHART_FOREGROUND,0);
   g_chartForegroundStored=true;

   if(ShowDashboard && KeepDashboardOnTop && g_chartForegroundWasEnabled)
      ChartSetInteger(0,CHART_FOREGROUND,false);

   DeleteObjects();
   BuildStructure(false);
   g_alertsReady=true;
   ChartRedraw(0);

   return(INIT_SUCCEEDED);
}

void OnDeinit(const int reason)
{
   DeleteObjects();

   if(g_chartForegroundStored && ShowDashboard && KeepDashboardOnTop)
      ChartSetInteger(0,CHART_FOREGROUND,g_chartForegroundWasEnabled);

   ChartRedraw(0);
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
   datetime currentBar=iTime(_Symbol,_Period,0);

   if(currentBar==0)
      return(rates_total);

   if(currentBar!=g_lastBarTime)
   {
      g_lastBarTime=currentBar;
      BuildStructure(g_alertsReady);
      g_alertsReady=true;
   }

   return(rates_total);
}

void BuildStructure(const bool allowAlert)
{
   int totalBars=Bars(_Symbol,_Period);

   if(totalBars<(SwingStrength*2+20))
      return;

   int barsToCopy=MaxBars+(SwingStrength*2)+20;

   if(barsToCopy>totalBars)
      barsToCopy=totalBars;

   MqlRates rates[];
   ArraySetAsSeries(rates,false);

   int copied=CopyRates(_Symbol,_Period,0,barsToCopy,rates);

   if(copied<(SwingStrength*2+10))
      return;

   int lastClosed=copied-2;

   if(lastClosed<=(SwingStrength*2))
      return;

   DeleteObjects();

   double previousHigh=0.0;
   double previousLow=0.0;
   double activeHigh=0.0;
   double activeLow=0.0;
   datetime activeHighTime=0;
   datetime activeLowTime=0;
   bool highBroken=true;
   bool lowBroken=true;
   int bias=0;

   string latestEvent="None";
   datetime latestEventTime=0;

   for(int j=SwingStrength*2; j<=lastClosed; j++)
   {
      int pivotIndex=j-SwingStrength;

      bool swingHigh=IsSwingHigh(rates,pivotIndex,SwingStrength);
      bool swingLow=IsSwingLow(rates,pivotIndex,SwingStrength);

      if(swingHigh)
      {
         string swingType=(previousHigh==0.0 ? "H" : (rates[pivotIndex].high>previousHigh ? "HH" : "LH"));

         if(ShowSwingLabels)
            DrawSwingLabel(rates,pivotIndex,swingType,true);

         previousHigh=rates[pivotIndex].high;
         activeHigh=rates[pivotIndex].high;
         activeHighTime=rates[pivotIndex].time;
         highBroken=false;
      }

      if(swingLow)
      {
         string swingType=(previousLow==0.0 ? "L" : (rates[pivotIndex].low>previousLow ? "HL" : "LL"));

         if(ShowSwingLabels)
            DrawSwingLabel(rates,pivotIndex,swingType,false);

         previousLow=rates[pivotIndex].low;
         activeLow=rates[pivotIndex].low;
         activeLowTime=rates[pivotIndex].time;
         lowBroken=false;
      }

      bool breakUp=false;
      bool breakDown=false;

      if(activeHigh>0.0 && !highBroken)
      {
         if(BreakConfirmation==BREAK_CONFIRM_CLOSE)
            breakUp=(rates[j].close>activeHigh);
         else
            breakUp=(rates[j].high>activeHigh);
      }

      if(activeLow>0.0 && !lowBroken)
      {
         if(BreakConfirmation==BREAK_CONFIRM_CLOSE)
            breakDown=(rates[j].close<activeLow);
         else
            breakDown=(rates[j].low<activeLow);
      }

      if(breakUp && breakDown)
      {
         double midpoint=(activeHigh+activeLow)*0.5;

         if(rates[j].close>=midpoint)
            breakDown=false;
         else
            breakUp=false;
      }

      if(breakUp)
      {
         string eventType=(bias==-1 ? "CHoCH" : "BOS");
         bias=1;
         highBroken=true;

         if(ShowStructureBreaks)
            DrawStructureBreak(activeHighTime,rates[j].time,activeHigh,eventType,true);

         latestEvent=eventType+" UP";
         latestEventTime=rates[j].time;
      }
      else if(breakDown)
      {
         string eventType=(bias==1 ? "CHoCH" : "BOS");
         bias=-1;
         lowBroken=true;

         if(ShowStructureBreaks)
            DrawStructureBreak(activeLowTime,rates[j].time,activeLow,eventType,false);

         latestEvent=eventType+" DOWN";
         latestEventTime=rates[j].time;
      }
   }

   g_currentBias=bias;
   g_lastEventText=latestEvent;
   g_lastEventTime=latestEventTime;
   g_lastSwingHigh=activeHigh;
   g_lastSwingLow=activeLow;

   if(ShowDashboard)
      DrawDashboard();

   if(allowAlert && EnableAlerts && latestEventTime==rates[lastClosed].time && latestEventTime!=g_lastAlertTime)
   {
      bool isCHoCH=(StringFind(latestEvent,"CHoCH")==0);
      bool shouldAlert=(isCHoCH ? AlertOnCHoCH : AlertOnBOS);

      if(shouldAlert)
      {
         string message=_Symbol+" "+TimeframeToText((ENUM_TIMEFRAMES)_Period)+" "+latestEvent+" confirmed";

         if(PopupAlert)
            Alert(message);

         if(PushNotification)
            SendNotification(message);
      }

      g_lastAlertTime=latestEventTime;
   }

   ChartRedraw(0);
}

bool IsSwingHigh(const MqlRates &rates[],const int index,const int strength)
{
   int total=ArraySize(rates);

   if(index-strength<0 || index+strength>=total)
      return(false);

   double price=rates[index].high;

   for(int i=1; i<=strength; i++)
   {
      if(price<=rates[index-i].high || price<=rates[index+i].high)
         return(false);
   }

   return(true);
}

bool IsSwingLow(const MqlRates &rates[],const int index,const int strength)
{
   int total=ArraySize(rates);

   if(index-strength<0 || index+strength>=total)
      return(false);

   double price=rates[index].low;

   for(int i=1; i<=strength; i++)
   {
      if(price>=rates[index-i].low || price>=rates[index+i].low)
         return(false);
   }

   return(true);
}

void DrawSwingLabel(const MqlRates &rates[],const int index,const string text,const bool isHigh)
{
   double offset=LabelOffset(rates,index);
   double price=(isHigh ? rates[index].high+offset : rates[index].low-offset);
   color textColor=(text=="HH" || text=="HL" ? BullishColor :
                    text=="LH" || text=="LL" ? BearishColor : NeutralColor);

   string name=g_prefix+"SW_"+IntegerToString((long)rates[index].time)+"_"+text;

   if(!ObjectCreate(0,name,OBJ_TEXT,0,rates[index].time,price))
      return;

   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetString(0,name,OBJPROP_FONT,"Arial");
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,9);
   ObjectSetInteger(0,name,OBJPROP_COLOR,textColor);
   ObjectSetInteger(0,name,OBJPROP_ANCHOR,(isHigh ? ANCHOR_LOWER : ANCHOR_UPPER));
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTED,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,10);
}

void DrawStructureBreak(const datetime swingTime,
                        const datetime breakTime,
                        const double level,
                        const string eventType,
                        const bool bullish)
{
   color eventColor=(bullish ? BullishColor : BearishColor);
   string direction=(bullish ? "UP" : "DOWN");
   string base=g_prefix+"BR_"+IntegerToString((long)breakTime)+"_"+eventType+"_"+direction;
   string lineName=base+"_LINE";
   string textName=base+"_TEXT";

   if(ObjectCreate(0,lineName,OBJ_TREND,0,swingTime,level,breakTime,level))
   {
      ObjectSetInteger(0,lineName,OBJPROP_COLOR,eventColor);
      ObjectSetInteger(0,lineName,OBJPROP_STYLE,STYLE_SOLID);
      ObjectSetInteger(0,lineName,OBJPROP_WIDTH,StructureLineWidth);
      ObjectSetInteger(0,lineName,OBJPROP_RAY_RIGHT,false);
      ObjectSetInteger(0,lineName,OBJPROP_BACK,false);
      ObjectSetInteger(0,lineName,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,lineName,OBJPROP_SELECTED,false);
      ObjectSetInteger(0,lineName,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,lineName,OBJPROP_ZORDER,8);
   }

   double offset=MathMax(_Point*MinimumLabelOffsetPoints,MathAbs(level)*0.00002);
   double labelPrice=(bullish ? level+offset : level-offset);
   datetime labelTime=(datetime)(((long)swingTime+(long)breakTime)/2);

   if(ObjectCreate(0,textName,OBJ_TEXT,0,labelTime,labelPrice))
   {
      ObjectSetString(0,textName,OBJPROP_TEXT,eventType);
      ObjectSetString(0,textName,OBJPROP_FONT,"Arial");
      ObjectSetInteger(0,textName,OBJPROP_FONTSIZE,9);
      ObjectSetInteger(0,textName,OBJPROP_COLOR,eventColor);
      ObjectSetInteger(0,textName,OBJPROP_ANCHOR,(bullish ? ANCHOR_LOWER : ANCHOR_UPPER));
      ObjectSetInteger(0,textName,OBJPROP_BACK,false);
      ObjectSetInteger(0,textName,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,textName,OBJPROP_SELECTED,false);
      ObjectSetInteger(0,textName,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,textName,OBJPROP_ZORDER,11);
   }
}

double LabelOffset(const MqlRates &rates[],const int index)
{
   int start=index-20;

   if(start<0)
      start=0;

   double totalRange=0.0;
   int count=0;

   for(int i=start; i<=index; i++)
   {
      totalRange+=(rates[i].high-rates[i].low);
      count++;
   }

   double averageRange=(count>0 ? totalRange/count : 0.0);
   double minimumOffset=_Point*MinimumLabelOffsetPoints;

   return(MathMax(minimumOffset,averageRange*0.15));
}

void DrawDashboard()
{
   int panelWidth=335;
   int panelHeight=150;
   string bg=g_prefix+"DB_BG";

   if(ObjectCreate(0,bg,OBJ_RECTANGLE_LABEL,0,0,0))
   {
      ObjectSetInteger(0,bg,OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,bg,OBJPROP_XDISTANCE,DashboardX);
      ObjectSetInteger(0,bg,OBJPROP_YDISTANCE,DashboardY);
      ObjectSetInteger(0,bg,OBJPROP_XSIZE,panelWidth);
      ObjectSetInteger(0,bg,OBJPROP_YSIZE,panelHeight);
      ObjectSetInteger(0,bg,OBJPROP_BGCOLOR,C'10,24,38');
      ObjectSetInteger(0,bg,OBJPROP_COLOR,C'52,115,150');
      ObjectSetInteger(0,bg,OBJPROP_BORDER_TYPE,BORDER_FLAT);
      ObjectSetInteger(0,bg,OBJPROP_BACK,false);
      ObjectSetInteger(0,bg,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,bg,OBJPROP_SELECTED,false);
      ObjectSetInteger(0,bg,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,bg,OBJPROP_ZORDER,1000);
   }

   string biasText=(g_currentBias>0 ? "Bullish" : g_currentBias<0 ? "Bearish" : "Neutral");
   color biasColor=(g_currentBias>0 ? BullishColor : g_currentBias<0 ? BearishColor : NeutralColor);

   DrawDashboardLabel("TITLE","Market Structure Visualizer",12,10,clrWhite,10);
   DrawDashboardLabel("BIAS","Structure: "+biasText,12,38,biasColor,9);
   DrawDashboardLabel("EVENT","Last event: "+g_lastEventText,12,61,clrWhite,9);

   string highText=(g_lastSwingHigh>0.0 ? DoubleToString(g_lastSwingHigh,_Digits) : "N/A");
   string lowText=(g_lastSwingLow>0.0 ? DoubleToString(g_lastSwingLow,_Digits) : "N/A");

   DrawDashboardLabel("HIGH","Last swing high: "+highText,12,84,clrWhite,9);
   DrawDashboardLabel("LOW","Last swing low: "+lowText,12,107,clrWhite,9);

   string modeText=(BreakConfirmation==BREAK_CONFIRM_CLOSE ? "Close" : "Wick");
   DrawDashboardLabel("MODE","Break confirmation: "+modeText,12,130,clrSilver,8);
}

void DrawDashboardLabel(const string suffix,
                        const string text,
                        const int x,
                        const int y,
                        const color textColor,
                        const int fontSize)
{
   string name=g_prefix+"DB_"+suffix;

   if(!ObjectCreate(0,name,OBJ_LABEL,0,0,0))
      return;

   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,DashboardX+x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,DashboardY+y);
   ObjectSetInteger(0,name,OBJPROP_COLOR,textColor);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,fontSize);
   ObjectSetString(0,name,OBJPROP_FONT,"Arial");
   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTED,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,1001);
}

string TimeframeToText(const ENUM_TIMEFRAMES timeframe)
{
   string text=EnumToString(timeframe);
   StringReplace(text,"PERIOD_","");
   return(text);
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

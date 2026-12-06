//+------------------------------------------------------------------+
//|                                                FXEA_SR_Lines.mq5 |
//|                                                        FXEA365   |
//|         Previous day and week levels with round numbers          |
//+------------------------------------------------------------------+
#property copyright "FXEA365"
#property link      "https://www.mql5.com/en/users/app.develop.sk"
#property version   "1.10"
#property description "Previous day and previous week levels with round numbers."
#property description "Draws the high and low of the previous day and the previous week"
#property description "plus round-number levels around the current price as horizontal lines."
#property indicator_chart_window
#property indicator_plots   0
#property indicator_buffers 0

input bool   InpShowPrevDay  = true;            // Show the previous day high and low
input color  InpDayColor     = clrDodgerBlue;   // Previous-day line colour
input bool   InpShowPrevWeek = true;            // Show the previous week high and low
input color  InpWeekColor    = clrMediumPurple; // Previous-week line colour
input bool   InpShowRound    = true;            // Show round-number levels
input double InpRoundStep    = 0;               // Round-number spacing (0 = automatic)
input int    InpRoundCount   = 5;               // Round-number lines to draw (each side)
input color  InpRoundColor   = clrDimGray;      // Round-number line colour
input int    InpLineWidth    = 1;               // Line width

string g_prefix = "FXEA_SRL_";
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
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
//--- redraw only when a new bar appears
   static datetime lastbar = 0;
   if(prev_calculated>0 && time[rates_total-1]==lastbar)
      return(rates_total);
   lastbar = time[rates_total-1];
   DrawAll();
   return(rates_total);
  }
//+------------------------------------------------------------------+
//| Redraw all level lines                                           |
//+------------------------------------------------------------------+
void DrawAll()
  {
   ObjectsDeleteAll(0,g_prefix);
//--- previous day high and low
   if(InpShowPrevDay)
     {
      double dh = iHigh(_Symbol,PERIOD_D1,1);
      double dl = iLow(_Symbol,PERIOD_D1,1);
      if(dh>0)
         HLine(g_prefix+"DH","Prev day high "+DoubleToString(dh,_Digits),dh,InpDayColor,STYLE_SOLID);
      if(dl>0)
         HLine(g_prefix+"DL","Prev day low "+DoubleToString(dl,_Digits),dl,InpDayColor,STYLE_SOLID);
     }
//--- previous week high and low
   if(InpShowPrevWeek)
     {
      double wh = iHigh(_Symbol,PERIOD_W1,1);
      double wl = iLow(_Symbol,PERIOD_W1,1);
      if(wh>0)
         HLine(g_prefix+"WH","Prev week high "+DoubleToString(wh,_Digits),wh,InpWeekColor,STYLE_DASH);
      if(wl>0)
         HLine(g_prefix+"WL","Prev week low "+DoubleToString(wl,_Digits),wl,InpWeekColor,STYLE_DASH);
     }
//--- round-number levels around the current price
   if(InpShowRound)
     {
      double step = InpRoundStep;
      if(step<=0)
        {
         //--- automatic spacing chosen from the number of digits
         if(_Digits>=5)
            step = 0.0050;
         else
            if(_Digits>=3)
               step = 0.50;
            else
               step = 10.0;
        }
      double price = iClose(_Symbol,PERIOD_CURRENT,0);
      if(price>0 && step>0)
        {
         double base = MathFloor(price/step)*step;
         for(int k=-InpRoundCount; k<=InpRoundCount; k++)
           {
            double lvl = base + k*step;
            if(lvl<=0)
               continue;
            HLine(g_prefix+"R"+(string)(k+InpRoundCount),
                  "Round number "+DoubleToString(lvl,_Digits),lvl,InpRoundColor,STYLE_DOT);
           }
        }
     }
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//| Create or update one horizontal line                             |
//+------------------------------------------------------------------+
void HLine(string name,string tip,double price,color clr,ENUM_LINE_STYLE style)
  {
   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_HLINE,0,0,0);
   ObjectSetDouble(0,name,OBJPROP_PRICE,0,price);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,name,OBJPROP_STYLE,style);
   ObjectSetInteger(0,name,OBJPROP_WIDTH,InpLineWidth);
   ObjectSetString(0,name,OBJPROP_TOOLTIP,tip);
   ObjectSetInteger(0,name,OBJPROP_BACK,true);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
  }
//+------------------------------------------------------------------+

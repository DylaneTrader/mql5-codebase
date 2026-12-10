//+------------------------------------------------------------------+
//|                                            SessionSpreadMeter.mq5 |
//|                        Copyright 2026, Dhashan Naidoo             |
//|                     https://www.mql5.com/en/users/dhashan         |
//+------------------------------------------------------------------+
//  Draws the Asia, London and New York session ranges on the chart
//  and shows the live spread next to a limit you choose.
//
//  The sessions use server time. Change the strings if your broker
//  uses a different offset. "24:00" is accepted as the end of day.
//
//  The rectangles are redrawn for the last N days, and today's box
//  grows while the session is open.
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Dhashan Naidoo"
#property link      "https://www.mql5.com/en/users/dhashan"
#property version   "1.00"
#property strict
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input group           "Sessions (server time)"
input string InpAsiaStart   ="00:00";    // Asia start
input string InpAsiaEnd     ="07:00";    // Asia end
input string InpLondonStart ="08:00";    // London start
input string InpLondonEnd   ="12:00";    // London end
input string InpNYStart     ="14:30";    // New York start
input string InpNYEnd       ="21:00";    // New York end
input int    InpDays        =3;          // Days to draw (1-20)
input bool   InpShowLabels  =true;       // Show session names

input group           "Spread meter"
input bool   InpShowSpread  =true;       // Show spread
input int    InpSpreadLimit =30;         // Max spread, points

input group           "Appearance"
input color  InpAsiaColor   =clrDodgerBlue;
input color  InpLondonColor =clrOrange;
input color  InpNYColor     =clrMediumPurple;
input bool   InpFillBoxes   =false;      // Fill the boxes
input int    InpFontSize    =9;          // Label font size
input int    InpLabelX      =12;         // Spread label X
input int    InpLabelY      =24;         // Spread label Y

#define SSM_PREFIX "SSM_"

datetime g_lastDay      =0;
datetime g_lastSession  =0;
datetime g_lastSpread   =0;

//+------------------------------------------------------------------+
//| "HH:MM" to minutes, -1 when the string is not valid              |
//+------------------------------------------------------------------+
int StrToMinutes(const string s)
  {
   string parts[];
   if(StringSplit(s,':',parts)!=2)
      return(-1);
   int h=(int)StringToInteger(parts[0]);
   int m=(int)StringToInteger(parts[1]);
   if(h<0 || h>24 || m<0 || m>59)
      return(-1);
   if(h==24 && m>0)
      return(-1);
   return(h*60+m);
  }

//+------------------------------------------------------------------+
//| Remove every object this indicator created                       |
//+------------------------------------------------------------------+
void DeleteAll()
  {
   ObjectsDeleteAll(0,SSM_PREFIX);
  }

//+------------------------------------------------------------------+
//| Draw one session box, its high/low lines and its label           |
//+------------------------------------------------------------------+
void DrawSession(const datetime dayStart,const string name,const int startMin,const int endMin,
                 const color clr,const bool fill,const bool labels)
  {
   if(startMin<0 || endMin<0)
      return;

   datetime s=dayStart+(datetime)(startMin*60);
   datetime e=dayStart+(datetime)(endMin*60);
   if(e<=s)
      e+=(datetime)86400;

   datetime now=TimeCurrent();
   datetime drawEnd=(e>now)? now : e;
   if(drawEnd<=s)
      return;

   MqlRates r[];
   int copied=CopyRates(_Symbol,PERIOD_M1,s,drawEnd,r);
   if(copied<=0)
      return;

   double hi=r[0].high;
   double lo=r[0].low;
   for(int i=1;i<copied;i++)
     {
      if(r[i].high>hi) hi=r[i].high;
      if(r[i].low<lo)  lo=r[i].low;
     }

   string stamp=TimeToString(dayStart,TIME_DATE|TIME_MINUTES);
   StringReplace(stamp,".","");
   StringReplace(stamp,":","");
   StringReplace(stamp," ","_");

   string base=SSM_PREFIX+name+"_"+stamp;
   string box=base+"_box";
   string top=base+"_hi";
   string bot=base+"_lo";

   if(ObjectFind(0,box)<0)
      ObjectCreate(0,box,OBJ_RECTANGLE,0,s,hi,drawEnd,lo);
   ObjectSetInteger(0,box,OBJPROP_TIME,0,s);
   ObjectSetDouble (0,box,OBJPROP_PRICE,0,hi);
   ObjectSetInteger(0,box,OBJPROP_TIME,1,drawEnd);
   ObjectSetDouble (0,box,OBJPROP_PRICE,1,lo);
   ObjectSetInteger(0,box,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,box,OBJPROP_FILL,fill);
   ObjectSetInteger(0,box,OBJPROP_BACK,true);
   ObjectSetInteger(0,box,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,box,OBJPROP_HIDDEN,true);

   //--- high and low lines, extended to the right edge
   if(ObjectFind(0,top)<0)
      ObjectCreate(0,top,OBJ_TREND,0,s,hi,drawEnd,hi);
   ObjectSetInteger(0,top,OBJPROP_TIME,0,s);
   ObjectSetDouble (0,top,OBJPROP_PRICE,0,hi);
   ObjectSetInteger(0,top,OBJPROP_TIME,1,drawEnd);
   ObjectSetDouble (0,top,OBJPROP_PRICE,1,hi);
   ObjectSetInteger(0,top,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,top,OBJPROP_STYLE,STYLE_DOT);
   ObjectSetInteger(0,top,OBJPROP_RAY_RIGHT,true);
   ObjectSetInteger(0,top,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,top,OBJPROP_HIDDEN,true);

   if(ObjectFind(0,bot)<0)
      ObjectCreate(0,bot,OBJ_TREND,0,s,lo,drawEnd,lo);
   ObjectSetInteger(0,bot,OBJPROP_TIME,0,s);
   ObjectSetDouble (0,bot,OBJPROP_PRICE,0,lo);
   ObjectSetInteger(0,bot,OBJPROP_TIME,1,drawEnd);
   ObjectSetDouble (0,bot,OBJPROP_PRICE,1,lo);
   ObjectSetInteger(0,bot,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,bot,OBJPROP_STYLE,STYLE_DOT);
   ObjectSetInteger(0,bot,OBJPROP_RAY_RIGHT,true);
   ObjectSetInteger(0,bot,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,bot,OBJPROP_HIDDEN,true);

   if(!labels)
      return;

   string lbl=base+"_txt";
   if(ObjectFind(0,lbl)<0)
      ObjectCreate(0,lbl,OBJ_TEXT,0,s,hi);
   ObjectSetInteger(0,lbl,OBJPROP_TIME,0,s);
   ObjectSetDouble (0,lbl,OBJPROP_PRICE,0,hi);
   ObjectSetString (0,lbl,OBJPROP_TEXT,name+" "+DoubleToString(hi,_Digits));
   ObjectSetInteger(0,lbl,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,lbl,OBJPROP_FONTSIZE,InpFontSize);
   ObjectSetInteger(0,lbl,OBJPROP_ANCHOR,ANCHOR_LEFT_LOWER);
   ObjectSetInteger(0,lbl,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,lbl,OBJPROP_HIDDEN,true);
  }

//+------------------------------------------------------------------+
//| Rebuild every day that should be on the chart                    |
//+------------------------------------------------------------------+
void Rebuild(const int days)
  {
   DeleteAll();

   int limit=days;
   if(limit<1)  limit=1;
   if(limit>20) limit=20;

   for(int d=0;d<limit;d++)
     {
      datetime dayStart=iTime(_Symbol,PERIOD_D1,d);
      if(dayStart<=0)
         continue;
      DrawSession(dayStart,"Asia",   StrToMinutes(InpAsiaStart),  StrToMinutes(InpAsiaEnd),  InpAsiaColor,  InpFillBoxes,InpShowLabels);
      DrawSession(dayStart,"London", StrToMinutes(InpLondonStart),StrToMinutes(InpLondonEnd),InpLondonColor,InpFillBoxes,InpShowLabels);
      DrawSession(dayStart,"NewYork",StrToMinutes(InpNYStart),    StrToMinutes(InpNYEnd),    InpNYColor,    InpFillBoxes,InpShowLabels);
     }
  }

//+------------------------------------------------------------------+
//| Spread label                                                     |
//+------------------------------------------------------------------+
void ShowSpread(const int limitPoints)
  {
   string name=SSM_PREFIX+"spread";
   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_LABEL,0,0,0);

   double spread=(SymbolInfoDouble(_Symbol,SYMBOL_ASK)-SymbolInfoDouble(_Symbol,SYMBOL_BID))/_Point;
   string text=StringFormat("Spread %d pts",(int)MathRound(spread));
   if(limitPoints>0)
      text+=StringFormat("  (max %d)",limitPoints);

   ObjectSetInteger(0,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,InpLabelX);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,InpLabelY);
   ObjectSetString (0,name,OBJPROP_TEXT,text);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,InpFontSize+1);
   ObjectSetInteger(0,name,OBJPROP_COLOR,(limitPoints>0 && spread>limitPoints)?clrTomato:clrLimeGreen);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   if(StrToMinutes(InpAsiaStart)<0   || StrToMinutes(InpAsiaEnd)<0 ||
      StrToMinutes(InpLondonStart)<0 || StrToMinutes(InpLondonEnd)<0 ||
      StrToMinutes(InpNYStart)<0     || StrToMinutes(InpNYEnd)<0)
     {
      Print("SessionSpreadMeter: a session time is not in HH:MM format");
      return(INIT_PARAMETERS_INCORRECT);
     }

   Rebuild(InpDays);
   ChartRedraw(0);
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   DeleteAll();
   ChartRedraw(0);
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
   datetime now=TimeCurrent();

   //--- a new day: rebuild everything once
   datetime today=iTime(_Symbol,PERIOD_D1,0);
   if(today!=g_lastDay)
     {
      g_lastDay=today;
      Rebuild(InpDays);
      ChartRedraw(0);
     }
   else
     {
      //--- today's open sessions change while they run: refresh once a second
      if(now-g_lastSession>=1)
        {
         g_lastSession=now;
         DrawSession(today,"Asia",   StrToMinutes(InpAsiaStart),  StrToMinutes(InpAsiaEnd),  InpAsiaColor,  InpFillBoxes,InpShowLabels);
         DrawSession(today,"London", StrToMinutes(InpLondonStart),StrToMinutes(InpLondonEnd),InpLondonColor,InpFillBoxes,InpShowLabels);
         DrawSession(today,"NewYork",StrToMinutes(InpNYStart),    StrToMinutes(InpNYEnd),    InpNYColor,    InpFillBoxes,InpShowLabels);
        }
     }

   //--- spread once a second
   if(InpShowSpread && now-g_lastSpread>=1)
     {
      g_lastSpread=now;
      ShowSpread(InpSpreadLimit);
      ChartRedraw(0);
     }

   return(rates_total);
  }
//+------------------------------------------------------------------+

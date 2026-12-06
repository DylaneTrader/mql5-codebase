//+------------------------------------------------------------------+
//| Spread Monitor Alert                              XPro by Xander |
//| Version 1.0  |  2026-12-05  |  MetaTrader 5                      |
//| Developer: Cristhian Gaibor (Xander)                             |
//| Profile:   https://www.mql5.com/en/users/09151993a               |
//+------------------------------------------------------------------+
// XPro by Xander. Tested code, compiles clean and runs on demo and
// live accounts as it is. Built from more than 10 years of trading
// and coding experience, so you can use it today or take it as the
// base for your own EA or indicator. You will find more tools like
// this one on my profile. If something is not clear, ask in the
// comments and I will answer. Results depend on your settings, your
// broker and your risk management, so test your configuration first.
// Provided as is, use at your own risk.
// Updates and new tools first on my MQL5 channel:
// https://www.mql5.com/en/channels/xander
//+------------------------------------------------------------------+
// CHANGELOG
// v1.0 - 2026-12-05 - Initial release
//                     Spread now, average of the last samples and
//                     highest of the day in a plain panel
//                     Alert when the spread opens above a limit
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Cristhian Gaibor (Xander)"
#property link        "https://www.mql5.com/en/users/09151993a"
#property version     "1.00"
#property description "XPro by Xander. Tested code, compiles clean, ready for demo and live accounts."
#property description "Spread now, its average and the highest of the day in a small panel, with an alert when the spread opens above your limit."
#property description "More tools on my profile. Updates first on my MQL5 channel: mql5.com/en/channels/xander"

#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

//+------------------------------------------------------------------+
//| INPUTS                                                           |
//+------------------------------------------------------------------+
input string sep0               = "★ Spread Monitor Alert";            // ══ XPro by Xander ══
input string sep1               = "══════ SPREAD LIMIT ══════";        // ─────────────────────
input int    InpMaxSpread       = 0;         // Fixed limit (points, 0 = use the average x factor)
input double InpWideFactor      = 2.0;       // Wide when the spread is above the average x this
input int    InpSamples         = 300;       // Samples in the average (one per tick or second)

input string sep2               = "══════ PANEL ══════";               // ─────────────────────
input int    InpX               = 15;        // Distance from the left edge (pixels)
input int    InpY               = 25;        // Distance from the top edge (pixels)
input int    InpFontSize        = 9;         // Font size
input color  InpBgColor         = C'25,25,30';     // Background colour
input color  InpTextColor       = clrSilver;       // Text colour
input color  InpOkColor         = C'60,150,90';    // Normal colour
input color  InpWideColor       = clrTomato;       // Wide colour

input string sep3               = "══════ ALERTS ══════";              // ─────────────────────
input bool   InpAlertWide       = false;     // Alert when the spread opens above the limit
input int    InpAlertPause      = 60;        // Seconds before the same alert can fire again
input bool   InpAlertPopup      = true;      // Popup alert
input bool   InpAlertPush       = false;     // Push notification to the phone
input bool   InpAlertSound      = false;     // Play a sound
input string InpAlertSoundFile  = "alert.wav";   // Sound file

input string sep4               = "══════ INDICATOR SETTINGS ══════";  // ─────────────────────
input string InpPrefix          = "XP_SPR_"; // Object prefix (change it to run two copies)

//+------------------------------------------------------------------+
//| GLOBALS                                                          |
//+------------------------------------------------------------------+
#define XP_NAME "Spread Monitor Alert"

int      XP_buf[];                // ring of the last spreads (points)
int      XP_count      = 0;
double   XP_sum        = 0.0;     // sum of the samples in the ring
int      XP_pos        = 0;
int      XP_dayMax     = 0;
datetime XP_dayMaxTime = 0;
int      XP_day        = -1;
bool     XP_wasWide    = false;
datetime XP_lastAlert  = 0;
int      XP_rowH       = 18;
uint     XP_lastDraw   = 0;       // last panel update (milliseconds)

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpMaxSpread<0 || InpWideFactor<=1.0 || InpSamples<10 || InpAlertPause<0)
     {
      Print("[",XP_NAME,"] Limit 0 or more, factor above 1, at least 10 samples, pause 0 or more.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   ArrayResize(XP_buf,InpSamples);
   ArrayInitialize(XP_buf,0);
   XP_rowH=(int)MathRound(InpFontSize*2.0);
   XP_CreatePanel();
//--- the timer only matters on a live chart, the tester has ticks
   if(!MQLInfoInteger(MQL_TESTER))
      EventSetTimer(1);
   IndicatorSetString(INDICATOR_SHORTNAME,XP_NAME);
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ObjectsDeleteAll(0,InpPrefix);
   ChartRedraw();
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
   XP_Sample();
   return(rates_total);
  }

//+------------------------------------------------------------------+
void OnTimer()
  {
   XP_Sample();
  }

//+------------------------------------------------------------------+
//| Reads the spread, updates the average, the day high and alerts   |
//+------------------------------------------------------------------+
void XP_Sample()
  {
   int sp=(int)SymbolInfoInteger(_Symbol,SYMBOL_SPREAD);
   if(sp<=0)
     {
      double ask=SymbolInfoDouble(_Symbol,SYMBOL_ASK);
      double bid=SymbolInfoDouble(_Symbol,SYMBOL_BID);
      if(ask<=0.0 || bid<=0.0)
         return;
      sp=(int)MathRound((ask-bid)/_Point);
     }

//--- highest spread of the server day
   MqlDateTime dt;
   datetime now=TimeCurrent();
   TimeToStruct(now,dt);
   if(dt.day_of_year!=XP_day)
     {
      XP_day=dt.day_of_year;
      XP_dayMax=0;
      XP_dayMaxTime=0;
     }
   if(sp>XP_dayMax)
     {
      XP_dayMax=sp;
      XP_dayMaxTime=now;
     }

//--- average of the samples taken before this one
   double avg=XP_Average();
   double limit=XP_Limit(avg);

   if(XP_count==InpSamples)
      XP_sum-=XP_buf[XP_pos];
   XP_buf[XP_pos]=sp;
   XP_sum+=sp;
   XP_pos=(XP_pos+1)%InpSamples;
   if(XP_count<InpSamples)
      XP_count++;

   bool wide=(limit>0.0 && sp>limit);
   if(wide && !XP_wasWide && InpAlertWide && now-XP_lastAlert>=InpAlertPause)
     {
      XP_Alert(StringFormat("spread %d points, limit %.0f",sp,limit));
      XP_lastAlert=now;
     }
//--- redraw the panel at most 4 times per second, or at once on a change of state
   uint ms=GetTickCount();
   if(wide!=XP_wasWide || ms-XP_lastDraw>=250)
     {
      XP_lastDraw=ms;
      XP_UpdatePanel(sp,avg,limit,wide);
     }
   XP_wasWide=wide;
  }

//+------------------------------------------------------------------+
double XP_Average()
  {
   if(XP_count==0)
      return(0.0);
   return(XP_sum/XP_count);
  }

//+------------------------------------------------------------------+
//| Fixed limit, or the average times the factor once there are      |
//| enough samples (a tenth of InpSamples)                           |
//+------------------------------------------------------------------+
double XP_Limit(const double avg)
  {
   if(InpMaxSpread>0)
      return((double)InpMaxSpread);
   if(XP_count<InpSamples/10 || avg<=0.0)
      return(0.0);
   return(avg*InpWideFactor);
  }

//+------------------------------------------------------------------+
//| Panel: flat background and plain labels, no canvas               |
//+------------------------------------------------------------------+
void XP_CreatePanel()
  {
   ObjectsDeleteAll(0,InpPrefix);
   string bg=InpPrefix+"BG";
   if(ObjectCreate(0,bg,OBJ_RECTANGLE_LABEL,0,0,0))
     {
      ObjectSetInteger(0,bg,OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,bg,OBJPROP_XDISTANCE,InpX);
      ObjectSetInteger(0,bg,OBJPROP_YDISTANCE,InpY);
      ObjectSetInteger(0,bg,OBJPROP_XSIZE,InpFontSize*22);
      ObjectSetInteger(0,bg,OBJPROP_YSIZE,XP_rowH*5+10);
      ObjectSetInteger(0,bg,OBJPROP_BGCOLOR,InpBgColor);
      ObjectSetInteger(0,bg,OBJPROP_BORDER_TYPE,BORDER_FLAT);
      ObjectSetInteger(0,bg,OBJPROP_COLOR,InpBgColor);
      ObjectSetInteger(0,bg,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,bg,OBJPROP_HIDDEN,true);
     }
   int x=InpX+8,y=InpY+6;
   XP_Label("L0",x,y,"Spread "+_Symbol,InpTextColor);
   XP_Label("L1",x,y+XP_rowH,"Now: ...",InpTextColor);
   XP_Label("L2",x,y+XP_rowH*2,"Average: ...",InpTextColor);
   XP_Label("L3",x,y+XP_rowH*3,"Highest today: ...",InpTextColor);
   XP_Label("L4",x,y+XP_rowH*4,"Collecting samples...",InpTextColor);
  }

//+------------------------------------------------------------------+
void XP_UpdatePanel(const int sp,const double avg,const double limit,const bool wide)
  {
   XP_SetText("L1","Now: "+IntegerToString(sp)+" pts",wide ? InpWideColor : InpTextColor);
   XP_SetText("L2",StringFormat("Average: %.1f pts (%d samples)",avg,XP_count),InpTextColor);
   string hi="Highest today: "+IntegerToString(XP_dayMax)+" pts";
   if(XP_dayMaxTime>0)
      hi+=" at "+TimeToString(XP_dayMaxTime,TIME_MINUTES);
   XP_SetText("L3",hi,InpTextColor);
   if(limit<=0.0)
      XP_SetText("L4","Collecting samples...",InpTextColor);
   else
      XP_SetText("L4",(wide ? "WIDE" : "NORMAL")+StringFormat("  limit %.0f pts",limit),wide ? InpWideColor : InpOkColor);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
void XP_Label(const string key,const int x,const int y,const string text,const color clr)
  {
   string id=InpPrefix+key;
   if(ObjectFind(0,id)<0)
      ObjectCreate(0,id,OBJ_LABEL,0,0,0);
   ObjectSetInteger(0,id,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,id,OBJPROP_ANCHOR,ANCHOR_LEFT_UPPER);
   ObjectSetInteger(0,id,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,id,OBJPROP_YDISTANCE,y);
   ObjectSetString(0,id,OBJPROP_FONT,"Arial");
   ObjectSetInteger(0,id,OBJPROP_FONTSIZE,InpFontSize);
   ObjectSetString(0,id,OBJPROP_TEXT,text);
   ObjectSetInteger(0,id,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,id,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,id,OBJPROP_HIDDEN,true);
  }

//+------------------------------------------------------------------+
void XP_SetText(const string key,const string text,const color clr)
  {
   string id=InpPrefix+key;
   if(ObjectFind(0,id)<0)
      return;
   ObjectSetString(0,id,OBJPROP_TEXT,text);
   ObjectSetInteger(0,id,OBJPROP_COLOR,clr);
  }

//+------------------------------------------------------------------+
void XP_Alert(const string what)
  {
   string msg=StringFormat("[%s] %s: %s",XP_NAME,_Symbol,what);
   if(InpAlertPopup)
      Alert(msg);
   if(InpAlertPush)
      SendNotification(msg);
   if(InpAlertSound)
      PlaySound(InpAlertSoundFile);
  }
//+------------------------------------------------------------------+

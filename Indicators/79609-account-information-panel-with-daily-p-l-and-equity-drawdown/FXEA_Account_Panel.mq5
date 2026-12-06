//+------------------------------------------------------------------+
//|                                           FXEA_Account_Panel.mq5 |
//|                                                        FXEA365   |
//|         Account information panel                                |
//+------------------------------------------------------------------+
#property copyright "FXEA365"
#property link      "https://www.mql5.com/en/users/app.develop.sk"
#property version   "1.10"
#property description "Account information panel."
#property description "Shows balance, equity, margin, margin level, floating P/L,"
#property description "today's closed P/L and drawdown from the equity peak."
#property indicator_chart_window
#property indicator_plots   0
#property indicator_buffers 0

input ENUM_BASE_CORNER InpCorner      = CORNER_LEFT_LOWER; // Panel corner
input int              InpX           = 20;                // X offset from the corner (px at 96 dpi)
input int              InpY           = 20;                // Y offset from the corner (px at 96 dpi)
input int              InpFontSize    = 10;                // Font size
input color            InpTextColor   = clrWhiteSmoke;     // Label colour
input color            InpValueColor  = clrGold;           // Value colour
input color            InpProfitColor = clrLimeGreen;      // Profit colour
input color            InpLossColor   = clrTomato;         // Loss colour
input color            InpBgColor     = clrBlack;          // Panel background colour
input double           InpDDWarn      = 10.0;              // Drawdown % shown in the loss colour

string g_prefix     = "FXEA_ACC_";
string g_labels[]   = {"Balance","Equity","Margin","Margin level","Floating P/L","Today's P/L","Drawdown"};
int    g_rows       = 7;
double g_peakEquity = 0.0;

double g_k = 1.0;   // DPI scale (1.0 at 96 dpi)
int    g_w = 0;     // panel width in pixels
int    g_h = 0;     // panel height in pixels
//+------------------------------------------------------------------+
//| Scale a 96-dpi pixel value to the screen DPI                     |
//+------------------------------------------------------------------+
int S(int v)
  {
   return((int)MathRound(v*g_k));
  }
//+------------------------------------------------------------------+
//| Panel-local X coordinate -> distance from the selected corner    |
//+------------------------------------------------------------------+
int PX(int lx)
  {
   bool right = (InpCorner==CORNER_RIGHT_UPPER || InpCorner==CORNER_RIGHT_LOWER);
   return(right ? S(InpX)+g_w-lx : S(InpX)+lx);
  }
//+------------------------------------------------------------------+
//| Panel-local Y coordinate -> distance from the selected corner    |
//+------------------------------------------------------------------+
int PY(int ly)
  {
   bool lower = (InpCorner==CORNER_LEFT_LOWER || InpCorner==CORNER_RIGHT_LOWER);
   return(lower ? S(InpY)+g_h-ly : S(InpY)+ly);
  }
//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   g_peakEquity = AccountInfoDouble(ACCOUNT_EQUITY);
   IndicatorSetString(INDICATOR_SHORTNAME,"FXEA Account Panel");
   BuildPanel();
   EventSetTimer(3);
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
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
   RefreshPanel();
   return(rates_total);
  }
//+------------------------------------------------------------------+
//| Timer: refresh the values when no ticks arrive                   |
//+------------------------------------------------------------------+
void OnTimer()
  {
   RefreshPanel();
  }
//+------------------------------------------------------------------+
//| Create the background, the title and one label pair per row      |
//+------------------------------------------------------------------+
void BuildPanel()
  {
   g_k = TerminalInfoInteger(TERMINAL_SCREEN_DPI)/96.0;
   int pad  = S(10);
   int rowH = S(InpFontSize+12);
   g_w = S(240);
   g_h = rowH*(g_rows+1)+S(16);
   RectLabel(g_prefix+"BG",PX(0),PY(0),g_w,g_h,InpBgColor);
   TextLabel(g_prefix+"TITLE",PX(pad),PY(pad),"Account",InpTextColor);
   for(int i=0; i<g_rows; i++)
     {
      int y = pad+rowH*(i+1);
      TextLabel(g_prefix+"L"+(string)i,PX(pad),PY(y),g_labels[i],InpTextColor);
      TextLabel(g_prefix+"V"+(string)i,PX(pad+S(130)),PY(y),"-",InpValueColor);
     }
   RefreshPanel();
  }
//+------------------------------------------------------------------+
//| Read the account values and update the value labels              |
//+------------------------------------------------------------------+
void RefreshPanel()
  {
   double bal = AccountInfoDouble(ACCOUNT_BALANCE);
   double eq  = AccountInfoDouble(ACCOUNT_EQUITY);
   double mar = AccountInfoDouble(ACCOUNT_MARGIN);
   double ml  = AccountInfoDouble(ACCOUNT_MARGIN_LEVEL);
   double fl  = AccountInfoDouble(ACCOUNT_PROFIT);
   string cur = AccountInfoString(ACCOUNT_CURRENCY);
//--- drawdown from the highest equity seen since the panel was attached
   if(eq>g_peakEquity)
      g_peakEquity = eq;
   double dd    = (g_peakEquity>0) ? (g_peakEquity-eq)/g_peakEquity*100.0 : 0.0;
   double today = TodayProfit();

   SetValue(0,DoubleToString(bal,2)+" "+cur,InpValueColor);
   SetValue(1,DoubleToString(eq,2)+" "+cur,InpValueColor);
   SetValue(2,DoubleToString(mar,2)+" "+cur,InpValueColor);
   if(mar>0)
      SetValue(3,DoubleToString(ml,1)+" %",InpValueColor);
   else
      SetValue(3,"-",InpValueColor);
   SetValue(4,DoubleToString(fl,2)+" "+cur,fl>=0 ? InpProfitColor : InpLossColor);
   SetValue(5,DoubleToString(today,2)+" "+cur,today>=0 ? InpProfitColor : InpLossColor);
   SetValue(6,DoubleToString(dd,2)+" %",dd<InpDDWarn ? InpValueColor : InpLossColor);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
//| Sum of profit, swap and commission of deals closed since 00:00 server time|
//+------------------------------------------------------------------+
double TodayProfit()
  {
   datetime dayStart = (datetime)((TimeCurrent()/86400)*86400);
   if(!HistorySelect(dayStart,TimeCurrent()))
      return(0.0);
   double sum   = 0.0;
   int    deals = HistoryDealsTotal();
   for(int i=0; i<deals; i++)
     {
      ulong ticket = HistoryDealGetTicket(i);
      if(ticket==0)
         continue;
      long dtype = HistoryDealGetInteger(ticket,DEAL_TYPE);
      if(dtype!=DEAL_TYPE_BUY && dtype!=DEAL_TYPE_SELL)
         continue;
      sum += HistoryDealGetDouble(ticket,DEAL_PROFIT)
             +HistoryDealGetDouble(ticket,DEAL_SWAP)
             +HistoryDealGetDouble(ticket,DEAL_COMMISSION);
     }
   return(sum);
  }
//+------------------------------------------------------------------+
//| Set the text and colour of one value label                       |
//+------------------------------------------------------------------+
void SetValue(int row,string text,color clr)
  {
   string name = g_prefix+"V"+(string)row;
   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clr);
  }
//+------------------------------------------------------------------+
//| Create or update a text label                                    |
//+------------------------------------------------------------------+
void TextLabel(string name,int x,int y,string text,color clr)
  {
   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_LABEL,0,0,0);
   ObjectSetInteger(0,name,OBJPROP_CORNER,InpCorner);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,name,OBJPROP_FONTSIZE,InpFontSize);
   ObjectSetString(0,name,OBJPROP_FONT,"Arial");
   ObjectSetString(0,name,OBJPROP_TEXT,text);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
  }
//+------------------------------------------------------------------+
//| Create or update the background rectangle                        |
//+------------------------------------------------------------------+
void RectLabel(string name,int x,int y,int w,int h,color bg)
  {
   if(ObjectFind(0,name)<0)
      ObjectCreate(0,name,OBJ_RECTANGLE_LABEL,0,0,0);
   ObjectSetInteger(0,name,OBJPROP_CORNER,InpCorner);
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,name,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,name,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,name,OBJPROP_BGCOLOR,bg);
   ObjectSetInteger(0,name,OBJPROP_BORDER_TYPE,BORDER_FLAT);
   ObjectSetInteger(0,name,OBJPROP_COLOR,bg);
   ObjectSetInteger(0,name,OBJPROP_BACK,false);
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
  }
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//|                                                SwapCostPanel.mq5 |
//|   On-chart panel: tonight's swap for every open position,        |
//|   triple-swap day, hop cost and a hold/hop verdict               |
//|                          https://www.mql5.com/en/users/sgupta30  |
//+------------------------------------------------------------------+
#property copyright   "Shipra Gupta (SGupta30)"
#property link        "https://www.mql5.com/en/users/sgupta30"
#property version     "1.00"
#property description "Estimates tonight's swap for each open position in account currency,"
#property description "marks the triple-swap day and compares it with the spread cost of"
#property description "closing before rollover and re-opening after it."
#property indicator_chart_window
#property indicator_plots 0

input double InpCommission = 0.0;          // Round-trip commission per lot
input int    InpX          = 12;           // X offset
input int    InpY          = 40;           // Y offset (from top)
input color  InpBg         = C'16,22,30';  // Background
input int    InpMaxRows    = 12;           // Max rows

#define PFX "SWCP_"

//+------------------------------------------------------------------+
double PointValue(const string s)
  {
   double tv=SymbolInfoDouble(s,SYMBOL_TRADE_TICK_VALUE),ts=SymbolInfoDouble(s,SYMBOL_TRADE_TICK_SIZE),pt=SymbolInfoDouble(s,SYMBOL_POINT);
   return(ts>0?tv*pt/ts:0.0);
  }

double NightSwap(const string s,const bool buy,const double lots,bool &ok)
  {
   ok=true;
   double rate=buy?SymbolInfoDouble(s,SYMBOL_SWAP_LONG):SymbolInfoDouble(s,SYMBOL_SWAP_SHORT);
   switch((ENUM_SYMBOL_SWAP_MODE)SymbolInfoInteger(s,SYMBOL_SWAP_MODE))
     {
      case SYMBOL_SWAP_MODE_DISABLED:         return(0.0);
      case SYMBOL_SWAP_MODE_POINTS:           return(rate*PointValue(s)*lots);
      case SYMBOL_SWAP_MODE_CURRENCY_DEPOSIT: return(rate*lots);
      case SYMBOL_SWAP_MODE_INTEREST_CURRENT:
      case SYMBOL_SWAP_MODE_INTEREST_OPEN:
        {
         double px=SymbolInfoDouble(s,SYMBOL_BID),p1=0;
         if(!OrderCalcProfit(ORDER_TYPE_BUY,s,lots,px,px*1.01,p1)) { ok=false; return(0.0); }
         return(MathAbs(p1)*100.0*rate/100.0/360.0);
        }
      default: ok=false; return(0.0);
     }
  }

double HopCost(const string s,const double lots)
  {
   double b=SymbolInfoDouble(s,SYMBOL_BID),a=SymbolInfoDouble(s,SYMBOL_ASK),p=0;
   if(!OrderCalcProfit(ORDER_TYPE_BUY,s,lots,a,b,p)) return(0.0);
   return(MathAbs(p)+InpCommission*lots);
  }

void Row(const int r,const string txt,const color c,const bool bold=false)
  {
   string n=PFX+"r"+(string)r;
   if(ObjectFind(0,n)<0)
     {
      ObjectCreate(0,n,OBJ_LABEL,0,0,0);
      ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,n,OBJPROP_HIDDEN,true);
     }
   ObjectSetInteger(0,n,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,n,OBJPROP_XDISTANCE,InpX+8);
   ObjectSetInteger(0,n,OBJPROP_YDISTANCE,InpY+6+r*17);
   ObjectSetString(0,n,OBJPROP_TEXT,txt);
   ObjectSetString(0,n,OBJPROP_FONT,bold?"Arial Bold":"Consolas");
   ObjectSetInteger(0,n,OBJPROP_FONTSIZE,9);
   ObjectSetInteger(0,n,OBJPROP_COLOR,c);
  }

void Draw()
  {
   //--- background first, so the labels are drawn on top of it
   string bg=PFX+"bg";
   if(ObjectFind(0,bg)<0)
     {
      ObjectCreate(0,bg,OBJ_RECTANGLE_LABEL,0,0,0);
      ObjectSetInteger(0,bg,OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,bg,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,bg,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,bg,OBJPROP_BORDER_TYPE,BORDER_FLAT);
      ObjectSetInteger(0,bg,OBJPROP_BGCOLOR,InpBg);
      ObjectSetInteger(0,bg,OBJPROP_COLOR,clrDimGray);
     }
   string ccy=AccountInfoString(ACCOUNT_CURRENCY);
   MqlDateTime now; TimeToStruct(TimeTradeServer(),now);
   int r=0; double total=0;
   Row(r++,StringFormat("SWAP COST PANEL  tonight, %s",ccy),clrGold,true);
   int n=PositionsTotal();
   for(int i=0;i<n && r<=InpMaxRows;i++)
     {
      ulong tk=PositionGetTicket(i);
      if(tk==0) continue;
      string s=PositionGetString(POSITION_SYMBOL);
      bool b=(PositionGetInteger(POSITION_TYPE)==POSITION_TYPE_BUY);
      double v=PositionGetDouble(POSITION_VOLUME);
      bool ok; double one=NightSwap(s,b,v,ok);
      int mult=(now.day_of_week==(int)SymbolInfoInteger(s,SYMBOL_SWAP_ROLLOVER3DAYS))?3:1;
      double t=one*mult,hop=HopCost(s,v);
      total+=t;
      string verdict=!ok?"n/a":((t<0 && -t>hop)?StringFormat("HOP +%.2f",-t-hop):"hold");
      Row(r++,StringFormat("%-9s %s %5.2f  %+8.2f%s  hop %6.2f  %s",s,b?"B":"S",v,t,mult==3?" x3":"   ",hop,verdict),
          t<0?(verdict!="hold" && ok?clrOrange:clrTomato):clrLimeGreen);
     }
   if(n==0) Row(r++,"no open positions",clrSilver);
   Row(r++,StringFormat("TOTAL %+.2f %s",total,ccy),total<0?clrTomato:clrLimeGreen,true);
   for(int k=r;k<=InpMaxRows+1;k++) ObjectDelete(0,PFX+"r"+(string)k);

   int h=r*17+12;
   ObjectSetInteger(0,bg,OBJPROP_XDISTANCE,InpX);
   ObjectSetInteger(0,bg,OBJPROP_YDISTANCE,InpY);
   ObjectSetInteger(0,bg,OBJPROP_XSIZE,430);
   ObjectSetInteger(0,bg,OBJPROP_YSIZE,h);
   //--- keep text above the background
   for(int k=0;k<r;k++) ObjectSetInteger(0,PFX+"r"+(string)k,OBJPROP_ZORDER,1);
   ChartRedraw();
  }

int OnInit()
  {
   if(InpMaxRows<1 || InpMaxRows>40 || InpCommission<0) return(INIT_PARAMETERS_INCORRECT);
   EventSetTimer(5);
   return(INIT_SUCCEEDED);
  }
void OnDeinit(const int reason) { EventKillTimer(); ObjectsDeleteAll(0,PFX); ChartRedraw(); }
void OnTimer() { Draw(); }
int  OnCalculate(const int rates_total,const int prev_calculated,const int begin,const double &price[])
  {
   if(prev_calculated==0) Draw();
   return(rates_total);
  }
//+------------------------------------------------------------------+

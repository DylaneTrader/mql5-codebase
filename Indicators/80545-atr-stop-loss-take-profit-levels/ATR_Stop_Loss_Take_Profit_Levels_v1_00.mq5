//+------------------------------------------------------------------+
//| ATR Stop Loss Take Profit Levels                  XPro by Xander |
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
//                     Stop loss and two targets from the ATR of the
//                     last closed bar, for a buy and a sell now
//                     Lot size for a risk in percent of the balance
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Cristhian Gaibor (Xander)"
#property link        "https://www.mql5.com/en/users/09151993a"
#property version     "1.00"
#property description "XPro by Xander. Tested code, compiles clean, ready for demo and live accounts."
#property description "Stop loss and take profit levels from the ATR, for a buy at the ask and a sell at the bid, with the lot for your risk."
#property description "More tools on my profile. Updates first on my MQL5 channel: mql5.com/en/channels/xander"

#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots   2

#property indicator_label1  "ATR stop for buys"
#property indicator_type1   DRAW_LINE
#property indicator_color1  C'40,110,160'
#property indicator_style1  STYLE_DOT
#property indicator_width1  1

#property indicator_label2  "ATR stop for sells"
#property indicator_type2   DRAW_LINE
#property indicator_color2  C'160,70,50'
#property indicator_style2  STYLE_DOT
#property indicator_width2  1

//--- which side gets levels
enum ENUM_XP_SIDE
  {
   XP_SIDE_BOTH = 0,   // Buy and sell
   XP_SIDE_BUY  = 1,   // Buy only
   XP_SIDE_SELL = 2    // Sell only
  };

//+------------------------------------------------------------------+
//| INPUTS                                                           |
//+------------------------------------------------------------------+
input string sep0               = "★ ATR Stop Loss Take Profit Levels"; // ══ XPro by Xander ══
input string sep1               = "══════ ATR LEVELS ══════";          // ─────────────────────
input int    InpATRPeriod       = 14;        // ATR period
input double InpSLMult          = 1.5;       // Stop loss distance (x ATR)
input double InpTP1Mult         = 2.0;       // Take profit 1 distance (x ATR, 0 = off)
input double InpTP2Mult         = 3.0;       // Take profit 2 distance (x ATR, 0 = off)
input ENUM_XP_SIDE InpSide      = XP_SIDE_BOTH;    // Levels for

input string sep2               = "══════ RISK ══════";                // ─────────────────────
input double InpRiskPercent     = 1.0;       // Risk per trade (% of balance, 0 = no lot shown)

input string sep3               = "══════ DISPLAY ══════";             // ─────────────────────
input bool   InpShowBands       = true;      // ATR stop lines on past bars
input int    InpLineBars        = 8;         // Length of the level lines (bars to the right)
input color  InpBuyColor        = C'40,110,160';   // Buy levels colour
input color  InpSellColor       = C'160,70,50';    // Sell levels colour
input color  InpTextColor       = clrSilver;       // Text colour
input int    InpFontSize        = 8;         // Font size
input int    InpMaxBars         = 1000;      // Bars for the ATR stop lines (0 = all)

input string sep4               = "══════ INDICATOR SETTINGS ══════";  // ─────────────────────
input string InpPrefix          = "XP_ATRL_";// Object prefix (change it to run two copies)

//+------------------------------------------------------------------+
//| GLOBALS                                                          |
//+------------------------------------------------------------------+
#define XP_NAME "ATR Stop Loss Take Profit Levels"

double   XP_buyStop[];
double   XP_sellStop[];
int      XP_atrHandle = INVALID_HANDLE;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpATRPeriod<1 || InpSLMult<=0.0 || InpTP1Mult<0.0 || InpTP2Mult<0.0 || InpRiskPercent<0.0)
     {
      Print("[",XP_NAME,"] ATR period must be 1 or more, stop multiplier above 0, the rest 0 or more.");
      return(INIT_PARAMETERS_INCORRECT);
     }
   SetIndexBuffer(0,XP_buyStop,INDICATOR_DATA);
   SetIndexBuffer(1,XP_sellStop,INDICATOR_DATA);
   ArraySetAsSeries(XP_buyStop,false);
   ArraySetAsSeries(XP_sellStop,false);
   PlotIndexSetDouble(0,PLOT_EMPTY_VALUE,EMPTY_VALUE);
   PlotIndexSetDouble(1,PLOT_EMPTY_VALUE,EMPTY_VALUE);
   PlotIndexSetInteger(0,PLOT_LINE_COLOR,InpBuyColor);
   PlotIndexSetInteger(1,PLOT_LINE_COLOR,InpSellColor);

   XP_atrHandle=iATR(_Symbol,_Period,InpATRPeriod);
   if(XP_atrHandle==INVALID_HANDLE)
     {
      Print("[",XP_NAME,"] Could not create the ATR handle, error ",GetLastError());
      return(INIT_FAILED);
     }
   IndicatorSetString(INDICATOR_SHORTNAME,XP_NAME+" ("+IntegerToString(InpATRPeriod)+")");
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0,InpPrefix);
   if(XP_atrHandle!=INVALID_HANDLE)
      IndicatorRelease(XP_atrHandle);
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
   if(rates_total<InpATRPeriod+2)
      return(0);
   ArraySetAsSeries(time,false);
   ArraySetAsSeries(close,false);

   if(BarsCalculated(XP_atrHandle)<rates_total)
      return(prev_calculated);
   double atr[];
   ArraySetAsSeries(atr,false);
   if(CopyBuffer(XP_atrHandle,0,0,rates_total,atr)!=rates_total)
      return(prev_calculated);

//--- ATR stop lines on closed bars: close minus / plus ATR x multiplier
   int first;
   if(prev_calculated==0)
     {
      ArrayInitialize(XP_buyStop,EMPTY_VALUE);
      ArrayInitialize(XP_sellStop,EMPTY_VALUE);
      first=InpATRPeriod;
      if(InpMaxBars>0 && rates_total-1-InpMaxBars>first)
         first=rates_total-1-InpMaxBars;
     }
   else
      first=MathMax(InpATRPeriod,prev_calculated-2);

   for(int i=first;i<rates_total;i++)
     {
      if(!InpShowBands || i==rates_total-1)
        {
         XP_buyStop[i]=EMPTY_VALUE;
         XP_sellStop[i]=EMPTY_VALUE;
         continue;
        }
      XP_buyStop[i] =close[i]-atr[i]*InpSLMult;
      XP_sellStop[i]=close[i]+atr[i]*InpSLMult;
     }

//--- live levels from the ATR of the last closed bar
   XP_DrawLevels(atr[rates_total-2],time[rates_total-1]);
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Stop and targets for a buy at the ask and a sell at the bid      |
//+------------------------------------------------------------------+
void XP_DrawLevels(const double atrValue,const datetime nowTime)
  {
   double ask=SymbolInfoDouble(_Symbol,SYMBOL_ASK);
   double bid=SymbolInfoDouble(_Symbol,SYMBOL_BID);
   if(ask<=0.0 || bid<=0.0 || atrValue<=0.0)
      return;

   double slDist=atrValue*InpSLMult;
   string lotText=XP_LotText(slDist);
   datetime t2=nowTime+PeriodSeconds(_Period)*InpLineBars;

   if(InpSide!=XP_SIDE_SELL)
     {
      XP_Level("B_SL","BUY SL",ask-slDist,ask,nowTime,t2,InpBuyColor,lotText);
      XP_Level("B_TP1","BUY TP1",ask+atrValue*InpTP1Mult,ask,nowTime,t2,InpBuyColor,"",InpTP1Mult>0.0);
      XP_Level("B_TP2","BUY TP2",ask+atrValue*InpTP2Mult,ask,nowTime,t2,InpBuyColor,"",InpTP2Mult>0.0);
     }
   if(InpSide!=XP_SIDE_BUY)
     {
      XP_Level("S_SL","SELL SL",bid+slDist,bid,nowTime,t2,InpSellColor,lotText);
      XP_Level("S_TP1","SELL TP1",bid-atrValue*InpTP1Mult,bid,nowTime,t2,InpSellColor,"",InpTP1Mult>0.0);
      XP_Level("S_TP2","SELL TP2",bid-atrValue*InpTP2Mult,bid,nowTime,t2,InpSellColor,"",InpTP2Mult>0.0);
     }
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| One level: short horizontal segment and a text at its right end  |
//+------------------------------------------------------------------+
void XP_Level(const string key,const string name,const double price,const double entry,
              const datetime t1,const datetime t2,const color clr,const string extra,
              const bool show=true)
  {
   string id=InpPrefix+key;
   string lb=InpPrefix+key+"_T";
   if(!show)
     {
      ObjectDelete(0,id);
      ObjectDelete(0,lb);
      return;
     }
   double lv=NormalizeDouble(price,_Digits);
   if(ObjectFind(0,id)<0)
     {
      ObjectCreate(0,id,OBJ_TREND,0,t1,lv,t2,lv);
      ObjectSetInteger(0,id,OBJPROP_RAY_RIGHT,false);
      ObjectSetInteger(0,id,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,id,OBJPROP_HIDDEN,true);
     }
   ObjectMove(0,id,0,t1,lv);
   ObjectMove(0,id,1,t2,lv);
   ObjectSetInteger(0,id,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,id,OBJPROP_WIDTH,1);

   long pts=(long)MathRound(MathAbs(price-entry)/_Point);
   string text=" "+name+" "+DoubleToString(lv,_Digits)+" ("+IntegerToString(pts)+" pts)";
   if(StringLen(extra)>0)
      text+=" "+extra;
   if(ObjectFind(0,lb)<0)
     {
      ObjectCreate(0,lb,OBJ_TEXT,0,t2,lv);
      ObjectSetString(0,lb,OBJPROP_FONT,"Arial");
      ObjectSetInteger(0,lb,OBJPROP_ANCHOR,ANCHOR_LEFT);
      ObjectSetInteger(0,lb,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,lb,OBJPROP_HIDDEN,true);
     }
   ObjectMove(0,lb,0,t2,lv);
   ObjectSetString(0,lb,OBJPROP_TEXT,text);
   ObjectSetInteger(0,lb,OBJPROP_FONTSIZE,InpFontSize);
   ObjectSetInteger(0,lb,OBJPROP_COLOR,InpTextColor);
  }

//+------------------------------------------------------------------+
//| Lot that loses InpRiskPercent of the balance at the stop         |
//+------------------------------------------------------------------+
string XP_LotText(const double slDist)
  {
   if(InpRiskPercent<=0.0)
      return("");
   double lot=XP_RiskLot(slDist);
   if(lot<=0.0)
      return("");
   return("| lot "+DoubleToString(lot,2)+" for "+DoubleToString(InpRiskPercent,1)+"%");
  }

//+------------------------------------------------------------------+
double XP_RiskLot(const double slDist)
  {
   double tickValue=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_VALUE);
   double tickSize =SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_SIZE);
   double step     =SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   double minLot   =SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN);
   double maxLot   =SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MAX);
   if(tickValue<=0.0 || tickSize<=0.0 || step<=0.0 || slDist<=0.0)
      return(0.0);

   double money=AccountInfoDouble(ACCOUNT_BALANCE)*InpRiskPercent/100.0;
   double lossPerLot=slDist/tickSize*tickValue;
   double lot=MathFloor(money/lossPerLot/step)*step;
   if(lot<minLot)
      return(0.0);
   return(MathMin(lot,maxLot));
  }
//+------------------------------------------------------------------+

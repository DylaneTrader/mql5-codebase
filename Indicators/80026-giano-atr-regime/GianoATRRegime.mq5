//+------------------------------------------------------------------+
//| GianoATRRegime.mq5 - closed-bar ATR regime                       |
//| GianoAtr and MichelangeloRegime copied from giano_regole 1.010.   |
//+------------------------------------------------------------------+
#property copyright "Giano"
#property version "1.00"
#property description "Descriptive tool: no trading signals, no edge is claimed."
#property indicator_separate_window
#property indicator_buffers 3
#property indicator_plots 2
#property indicator_label2 "Regime code"
#property indicator_type2 DRAW_NONE
#property indicator_label1 "ATR ratio"
#property indicator_type1 DRAW_COLOR_HISTOGRAM
#property indicator_color1 clrOrange,clrGray,clrDodgerBlue
#property indicator_width1 2
#property indicator_minimum 0
#property indicator_level1 0.7
#property indicator_level2 1.5
#property indicator_levelcolor clrSlateGray
#property indicator_levelstyle STYLE_DOT

input bool InpAlertOnChange = false; // Alert when the closed-bar regime changes
input bool InpShowLabel = true; // Show the latest closed-bar reading

double Ratio[], ColorIndex[], RegimeCode[];
MqlRates ClosedBars[];
double Atr[];
datetime LastClosed = 0;
string LabelName;
string LatestLabel = "ATR Regime: Unmeasured";
color LatestInk = clrGray;
int LabelRetries = 0;
const string ShortName = "Giano ATR Regime";

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void GianoAtr(const MqlRates &b[], const int n, double &atr[])
  {
   ArrayResize(atr,n);
   ArrayInitialize(atr,0.0);
   if(n<14)
      return;
   double tr[];
   ArrayResize(tr,n);
   ArrayInitialize(tr,0.0);
   tr[0]=b[0].high-b[0].low;
   for(int i=1;i<n;i++)
      tr[i]=MathMax(b[i].high,b[i-1].close)-MathMin(b[i].low,b[i-1].close);
   double somma=0;
   for(int i=0;i<14;i++)
      somma+=tr[i];
   atr[13]=somma/14;
   for(int i=14;i<n;i++)
      atr[i]=atr[i-1]+(tr[i]-tr[i-14])/14;
  }
//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
bool MichelangeloRegime(const double &atr[], const int ultima, double &rapporto,
                        double &stop_mult, double &rischio_mult, string &nome)
  {
   rapporto=0;
   stop_mult=1;
   rischio_mult=1;
   nome="NON_MISURATO";
   if(ultima<99 || ultima>=ArraySize(atr))
      return false;
   double somma=0;
// C5 Regime(): atr[1]...atr[100], con atr[1] = ultima chiusa.
   for(int j=0;j<100;j++)
     {
      double a=atr[ultima-j];
      if(!MathIsValidNumber(a) || a<=0)
         return false;
      somma+=a;
     }
   rapporto=atr[ultima]/(somma/100);
   nome="NEUTRAL";
   if(rapporto>1.5)
     {
      stop_mult=1.5;
      rischio_mult=1.25;
      nome="FEAR";
     }
   else
      if(rapporto<0.7)
        {
         stop_mult=0.8;
         rischio_mult=0.5;
         nome="COMPLACENCY";
        }
   return true;
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
int OnInit()
  {
   if(!SetIndexBuffer(0,Ratio,INDICATOR_DATA) ||
      !SetIndexBuffer(1,ColorIndex,INDICATOR_COLOR_INDEX) ||
      !SetIndexBuffer(2,RegimeCode,INDICATOR_DATA))
      return INIT_FAILED;

   IndicatorSetString(INDICATOR_SHORTNAME,ShortName);
   IndicatorSetInteger(INDICATOR_DIGITS,2);
   PlotIndexSetDouble(0,PLOT_EMPTY_VALUE,EMPTY_VALUE);
   LabelName = ShortName + " " + IntegerToString(GetMicrosecondCount());
   LastClosed = 0;
   if(InpShowLabel)
      EventSetTimer(1);
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   if(LabelName != "")
      ObjectDelete(0,LabelName);
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void UpdateLabel(const string value, const color ink)
  {
   if(!InpShowLabel)
      return;
   int window = ChartWindowFind();
   if(window < 1)
      return;
   if(ObjectFind(0,LabelName) < 0)
     {
      if(!ObjectCreate(0,LabelName,OBJ_LABEL,window,0,0))
         return;
      ObjectSetInteger(0,LabelName,OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,LabelName,OBJPROP_XDISTANCE,8);
      ObjectSetInteger(0,LabelName,OBJPROP_YDISTANCE,17);
      ObjectSetInteger(0,LabelName,OBJPROP_FONTSIZE,9);
      ObjectSetInteger(0,LabelName,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,LabelName,OBJPROP_HIDDEN,true);
     }
   ObjectSetString(0,LabelName,OBJPROP_TEXT,value);
   ObjectSetInteger(0,LabelName,OBJPROP_COLOR,ink);
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void OnTimer()
  {
   UpdateLabel(LatestLabel,LatestInk);
   if(ObjectFind(0,LabelName) >= 0 || ++LabelRetries >= 15)
      EventKillTimer();
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[],
                const double &high[], const double &low[], const double &close[],
                const long &tick_volume[], const long &volume[], const int &spread[])
  {
   if(rates_total < 1)
      return 0;

   ArraySetAsSeries(time,false);
   ArraySetAsSeries(high,false);
   ArraySetAsSeries(low,false);
   ArraySetAsSeries(close,false);
   int closed = rates_total-1;
   Ratio[closed] = EMPTY_VALUE;
   ColorIndex[closed] = EMPTY_VALUE;
   RegimeCode[closed] = EMPTY_VALUE;
   if(closed == 0)
     {
      UpdateLabel("ATR Regime: Unmeasured",clrGray);
      return rates_total;
     }

   bool reset = prev_calculated == 0 || prev_calculated > rates_total ||
                LastClosed == 0;
   int first = 0;
   if(!reset)
     {
      int previous = closed-1;
      while(previous >= 0 && time[previous] > LastClosed)
         previous--;
      reset = previous < 0 || time[previous] != LastClosed;
      if(!reset)
         first = previous+1;
     }
   if(first == closed)
      return rates_total;

   if(ArrayResize(ClosedBars,closed,1024) != closed)
      return 0;
   for(int i=0; i<closed; i++)
     {
      ClosedBars[i].high = high[i];
      ClosedBars[i].low = low[i];
      ClosedBars[i].close = close[i];
     }
   GianoAtr(ClosedBars,closed,Atr);

   double previousCode = first > 0 ? RegimeCode[first-1] : EMPTY_VALUE;
   string label = "ATR Regime: Unmeasured";
   color ink = clrGray;
   for(int i=first; i<closed; i++)
     {
      double ratio,stopMultiplier,riskMultiplier;
      string name;
      bool measured = MichelangeloRegime(Atr,i,ratio,stopMultiplier,riskMultiplier,name);
      Ratio[i] = EMPTY_VALUE;
      ColorIndex[i] = EMPTY_VALUE;
      RegimeCode[i] = EMPTY_VALUE;
      if(!measured)
         continue;

      int code = name == "FEAR" ? 1 : (name == "COMPLACENCY" ? -1 : 0);
      Ratio[i] = ratio;
      ColorIndex[i] = code > 0 ? 0 : (code < 0 ? 2 : 1);
      RegimeCode[i] = code;
      if(i == closed-1)
        {
         label = StringFormat("ATR Regime: %s | %.2f",name,ratio);
         ink = code > 0 ? clrOrange : (code < 0 ? clrDodgerBlue : clrGray);
        }
     }
   if(InpAlertOnChange && !reset && RegimeCode[closed-1] != EMPTY_VALUE &&
      previousCode != EMPTY_VALUE && previousCode != RegimeCode[closed-1])
      Alert(_Symbol," ",EnumToString(_Period)," ",label);
   LatestLabel = label;
   LatestInk = ink;
   UpdateLabel(LatestLabel,LatestInk);
   LastClosed = time[closed-1];
   return rates_total;
  }
//+------------------------------------------------------------------+

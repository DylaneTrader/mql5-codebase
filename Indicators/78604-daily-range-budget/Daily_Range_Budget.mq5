//+------------------------------------------------------------------+
//|                                              DailyRangeBudget.mq5 |
//|  Shows how much of the average daily range has already been used. |
//+------------------------------------------------------------------+
#property copyright   "Aleksei Labuzin"
#property version     "1.02"
#property description "Daily Range Budget: compares today's high-low range with the average daily range (ADR)."
#property description "Draws two lines: the highest price and the lowest price that today's range can reach"
#property description "if the day ends with an average range. This is statistics, not a trading signal."
#property indicator_chart_window
#property indicator_buffers 2
#property indicator_plots   2
#property indicator_label1  "Ceiling"
#property indicator_type1   DRAW_LINE
#property indicator_style1  STYLE_DASH
#property indicator_width1  1
#property indicator_color1  clrDodgerBlue
#property indicator_label2  "Floor"
#property indicator_type2   DRAW_LINE
#property indicator_style2  STYLE_DASH
#property indicator_width2  1
#property indicator_color2  clrOrange

input int              InpAdrDays      = 14;           // Days used for average range (ADR)
input bool             InpShowLines    = true;         // Draw ceiling and floor lines
input bool             InpShowPanel    = true;         // Show information panel
input ENUM_BASE_CORNER InpCorner       = CORNER_LEFT_UPPER; // Panel corner
input int              InpX            = 12;           // Panel X offset
input int              InpY            = 24;           // Panel Y offset
input int              InpFontSize     = 10;           // Panel font size
input double           InpWarnLevel    = 0.60;         // Share of ADR where colour turns yellow
input color            InpColorLow     = clrLimeGreen; // Colour: budget mostly unused
input color            InpColorMid     = clrGold;      // Colour: budget partly used
input color            InpColorHigh    = clrTomato;    // Colour: budget spent
input color            InpLineCeiling  = clrDodgerBlue;// Ceiling line colour
input color            InpLineFloor    = clrOrange;    // Floor line colour

double CeilBuf[];
double FloorBuf[];

const string PREFIX = "DRB_";
const int    BAR_LEN = 10;

//+------------------------------------------------------------------+
int OnInit()
  {
   if(InpAdrDays < 2)
     {
      Print("DailyRangeBudget: InpAdrDays must be at least 2");
      return(INIT_PARAMETERS_INCORRECT);
     }
   SetIndexBuffer(0, CeilBuf, INDICATOR_DATA);
   SetIndexBuffer(1, FloorBuf, INDICATOR_DATA);
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetDouble(1, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   PlotIndexSetInteger(0, PLOT_LINE_COLOR, 0, InpLineCeiling);
   PlotIndexSetInteger(1, PLOT_LINE_COLOR, 0, InpLineFloor);
   IndicatorSetString(INDICATOR_SHORTNAME, "Daily Range Budget");
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, PREFIX);
   ChartRedraw();
  }
//+------------------------------------------------------------------+
void PutLabel(const string name, const string text, const int row, const color clr)
  {
   string obj = PREFIX + name;
   if(ObjectFind(0, obj) < 0)
     {
      ObjectCreate(0, obj, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, obj, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, obj, OBJPROP_HIDDEN, true);
      ObjectSetString(0, obj, OBJPROP_FONT, "Consolas");
     }
   ObjectSetInteger(0, obj, OBJPROP_CORNER, InpCorner);
   ObjectSetInteger(0, obj, OBJPROP_XDISTANCE, InpX);
   ObjectSetInteger(0, obj, OBJPROP_YDISTANCE, InpY + row * (InpFontSize + 8));
   ObjectSetInteger(0, obj, OBJPROP_FONTSIZE, InpFontSize);
   ObjectSetInteger(0, obj, OBJPROP_COLOR, clr);
   ObjectSetString(0, obj, OBJPROP_TEXT, text);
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
   MqlRates d1[];
   ArraySetAsSeries(d1, true);
   int need = InpAdrDays + 1;
   int got  = CopyRates(_Symbol, PERIOD_D1, 0, need, d1);
   if(got < 3)
      return(rates_total);

   // average range of completed days (index 1 .. got-1)
   double sum = 0.0;
   int    cnt = 0;
   for(int i = 1; i < got; i++)
     {
      double r = d1[i].high - d1[i].low;
      if(r > 0.0)
        {
         sum += r;
         cnt++;
        }
     }
   if(cnt == 0)
      return(rates_total);
   double adr = sum / cnt;

   double dayHigh  = d1[0].high;
   double dayLow   = d1[0].low;
   double dayRange = dayHigh - dayLow;
   double used     = (adr > 0.0) ? dayRange / adr : 0.0;

   double ceilingPrice = dayLow + adr;   // highest price if the day ends with an average range
   double floorPrice   = dayHigh - adr;  // lowest price if the day ends with an average range
   double bid          = SymbolInfoDouble(_Symbol, SYMBOL_BID);

   color clr = InpColorLow;
   if(used >= 1.0)
      clr = InpColorHigh;
   else if(used >= InpWarnLevel)
      clr = InpColorMid;

   if(prev_calculated == 0)
     {
      ArrayInitialize(CeilBuf, EMPTY_VALUE);
      ArrayInitialize(FloorBuf, EMPTY_VALUE);
     }
   // the lines are indicator buffers, so the price scale of the chart includes them
   bool drawLines = (InpShowLines && used < 1.0);
   for(int i = rates_total - 1; i >= 0 && time[i] >= d1[0].time; i--)
     {
      CeilBuf[i]  = drawLines ? ceilingPrice : EMPTY_VALUE;
      FloorBuf[i] = drawLines ? floorPrice   : EMPTY_VALUE;
     }

   if(InpShowPanel)
     {
      string bg = PREFIX + "bg";
      if(ObjectFind(0, bg) < 0)
        {
         ObjectCreate(0, bg, OBJ_RECTANGLE_LABEL, 0, 0, 0);
         ObjectSetInteger(0, bg, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, bg, OBJPROP_HIDDEN, true);
         ObjectSetInteger(0, bg, OBJPROP_BORDER_TYPE, BORDER_FLAT);
         ObjectSetInteger(0, bg, OBJPROP_BGCOLOR, C'20,24,32');
         ObjectSetInteger(0, bg, OBJPROP_COLOR, C'70,76,90');
        }
      int rowH = InpFontSize + 8;
      ObjectSetInteger(0, bg, OBJPROP_CORNER, InpCorner);
      ObjectSetInteger(0, bg, OBJPROP_XDISTANCE, InpX - 6);
      ObjectSetInteger(0, bg, OBJPROP_YDISTANCE, InpY - 6);
      ObjectSetInteger(0, bg, OBJPROP_XSIZE, InpFontSize * 20 + 12);
      ObjectSetInteger(0, bg, OBJPROP_YSIZE, rowH * 6 + 8);

      int filled = (int)MathMin((double)BAR_LEN, MathFloor(used * BAR_LEN + 0.5));
      string bar = "";
      for(int k = 0; k < BAR_LEN; k++)
         bar += (k < filled) ? "#" : "-";

      PutLabel("t0", "Daily Range Budget (" + IntegerToString(cnt) + "d ADR)", 0, clrSilver);
      PutLabel("t1", "[" + bar + "] " + DoubleToString(used * 100.0, 0) + "%", 1, clr);
      PutLabel("t2", "ADR    " + DoubleToString(adr, _Digits), 2, clrSilver);
      PutLabel("t3", "Today  " + DoubleToString(dayRange, _Digits), 3, clrSilver);
      if(used < 1.0)
        {
         PutLabel("t4", "Up room   " + DoubleToString(MathMax(0.0, ceilingPrice - bid), _Digits), 4, InpLineCeiling);
         PutLabel("t5", "Down room " + DoubleToString(MathMax(0.0, bid - floorPrice), _Digits), 5, InpLineFloor);
        }
      else
        {
         PutLabel("t4", "Average range already used", 4, clr);
         PutLabel("t5", "", 5, clr);
        }
     }
   else
     {
      ObjectsDeleteAll(0, PREFIX + "t");
      ObjectDelete(0, PREFIX + "bg");
     }

   ChartRedraw();
   return(rates_total);
  }
//+------------------------------------------------------------------+

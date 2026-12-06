//+------------------------------------------------------------------+
//|                                       ICT_Sessions_Killzones.mq5 |
//|                                  Copyright 2026, chimaster (MQL5) |
//|                               https://www.mql5.com/en/users/chimaster |
//+------------------------------------------------------------------+
#property copyright   "chimaster"
#property link        "https://www.mql5.com/en/users/chimaster"
#property version     "1.04"
#property description "ICT Sessions and Killzones Box Indicator for MetaTrader 5."
#property description "Visualizes Asian Range, London Open Killzone, New York Open Killzone, and London Close."
#property description "Calculates session high/lows, pip ranges, and automated GMT offset."
#property indicator_chart_window
#property indicator_plots 0

//--- Self-contained for the CodeBase entry: SessionManager.mqh v1.00 is
//--- inlined below, with the one define from Common.mqh that it uses.

#define BRAND_PREFIX       "chimaster_"

//+------------------------------------------------------------------+
//| Include/chimaster/SessionManager.mqh v1.00, lines 12-320          |
//+------------------------------------------------------------------+
//+------------------------------------------------------------------+
//| The unit a session range is printed in                           |
//|                                                                  |
//| The product decides it once, from the symbol: pips on an FX      |
//| quote, the price range and its currency on everything else.      |
//| A range printed as "7249.0 pips" on a two-digit gold quote was   |
//| the defect this structure exists to remove.                      |
//+------------------------------------------------------------------+
struct SLabelUnit
{
   bool              isPips;        // true: print the range in pips
   double            pipSize;       // the pip size, when isPips
   int               digits;        // price decimals, when not isPips
   string            unit;          // profit currency, when not isPips (may be empty)
};

//+------------------------------------------------------------------+
//| Session Definition Structure                                     |
//+------------------------------------------------------------------+
struct SSessionConfig
{
   bool              enabled;          // Enable this session
   string            name;             // Session display name
   int               startHour;        // Start Hour (GMT)
   int               startMin;         // Start Minute (GMT)
   int               endHour;          // End Hour (GMT)
   int               endMin;           // End Minute (GMT)
   color             boxColor;         // Box Border Color
   color             fillColor;        // Box Background Fill Color
   ENUM_LINE_STYLE   lineStyle;        // Border Line Style
   int               lineWidth;        // Border Width
   bool              showHighLow;      // Draw Session High & Low Lines
   color             highLowColor;     // High/Low Lines Color
   bool              showLabel;        // Show Session Text Label
};

//+------------------------------------------------------------------+
//| Class: CSessionManager                                           |
//| Handles GMT time shifts, session boxes, and chart drawing        |
//+------------------------------------------------------------------+
class CSessionManager
{
private:
   int               m_gmtOffsetHours;
   bool              m_autoGmt;
   string            m_symbol;
   long              m_chartId;

public:
   CSessionManager() : m_gmtOffsetHours(2), m_autoGmt(true), m_symbol(_Symbol), m_chartId(0) {}
   ~CSessionManager() {}

   //--- Initialization
   void Init(const string symbol, long chartId, bool autoGmt, int manualGmt)
   {
      m_symbol  = symbol;
      m_chartId = chartId;
      m_autoGmt = autoGmt;
      
      // During Strategy Tester, use manualGmt to avoid erratic TimeGMT() simulator discrepancies
      if(m_autoGmt && !MQLInfoInteger(MQL_TESTER))
      {
         datetime serverTime = TimeTradeServer();
         datetime gmtTime    = TimeGMT();
         
         if(serverTime > 0 && gmtTime > 0)
         {
            int diffSeconds = (int)(serverTime - gmtTime);
            // Round to nearest integer hour
            m_gmtOffsetHours = (int)MathRound((double)diffSeconds / 3600.0);

            //--- No real broker sits outside UTC-12..+14, so a larger reading
            //--- means the two clocks are not comparable rather than a real
            //--- offset. Left unclamped it drives the caller's hour modulo
            //--- negative, which silently holds every session flag off for the
            //--- life of the process, so the value is pinned to the real range.
            if(m_gmtOffsetHours < -14) m_gmtOffsetHours = -14;
            if(m_gmtOffsetHours >  14) m_gmtOffsetHours =  14;
         }
         else
         {
            m_gmtOffsetHours = manualGmt;
         }
      }
      else
      {
         m_gmtOffsetHours = manualGmt;
      }
   }

   //--- Get effective GMT offset in hours
   int GetGmtOffset() const { return m_gmtOffsetHours; }

   //--- Convert GMT hour/minute to Broker Server Time for a specific base date
   datetime GmtToBrokerTime(datetime baseDate, int gmtHour, int gmtMinute)
   {
      MqlDateTime dt;
      TimeToStruct(baseDate, dt);

      dt.hour = 0;
      dt.min  = 0;
      dt.sec  = 0;

      datetime midnight = StructToTime(dt);
      int totalGmtSeconds = (gmtHour * 3600) + (gmtMinute * 60);
      int offsetSeconds   = m_gmtOffsetHours * 3600;

      return midnight + totalGmtSeconds + offsetSeconds;
   }

   //--- Draw a session box on the chart
   bool DrawSessionBox(const string id, 
                       datetime startTime, 
                       datetime endTime, 
                       double highPrice, 
                       double lowPrice, 
                       const SSessionConfig &cfg,
                       const SLabelUnit &unit,
                       const int bars,
                       const bool allowLabel)
   {
      if(startTime >= endTime || highPrice <= lowPrice) return false;

      string boxName = BRAND_PREFIX + id + "_box";

      //--- A fill colour of None means outline only: the candles stay visible.
      //--- A filled box is drawn behind the candles; an outline is drawn in
      //--- front of them, because a 1 px line hidden behind a candle reads as a
      //--- broken box.
      const bool filled = (cfg.fillColor != clrNONE);

      // Create or update rectangle
      if(ObjectFind(m_chartId, boxName) < 0)
      {
         ObjectCreate(m_chartId, boxName, OBJ_RECTANGLE, 0, startTime, highPrice, endTime, lowPrice);
      }
      else
      {
         ObjectMove(m_chartId, boxName, 0, startTime, highPrice);
         ObjectMove(m_chartId, boxName, 1, endTime, lowPrice);
      }

      ObjectSetInteger(m_chartId, boxName, OBJPROP_COLOR, cfg.boxColor);
      ObjectSetInteger(m_chartId, boxName, OBJPROP_STYLE, cfg.lineStyle);
      ObjectSetInteger(m_chartId, boxName, OBJPROP_WIDTH, cfg.lineWidth);
      ObjectSetInteger(m_chartId, boxName, OBJPROP_BACK, filled);
      ObjectSetInteger(m_chartId, boxName, OBJPROP_FILL, filled);
      if(filled)
         ObjectSetInteger(m_chartId, boxName, OBJPROP_BGCOLOR, cfg.fillColor);
      ObjectSetInteger(m_chartId, boxName, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(m_chartId, boxName, OBJPROP_HIDDEN, true);

      // Session High & Low Lines if enabled
      if(cfg.showHighLow)
      {
         string highLineName = BRAND_PREFIX + id + "_high";
         string lowLineName  = BRAND_PREFIX + id + "_low";

         // High Line
         if(ObjectFind(m_chartId, highLineName) < 0)
            ObjectCreate(m_chartId, highLineName, OBJ_TREND, 0, startTime, highPrice, endTime, highPrice);
         else
         {
            ObjectMove(m_chartId, highLineName, 0, startTime, highPrice);
            ObjectMove(m_chartId, highLineName, 1, endTime, highPrice);
         }
         ObjectSetInteger(m_chartId, highLineName, OBJPROP_COLOR, cfg.highLowColor);
         ObjectSetInteger(m_chartId, highLineName, OBJPROP_STYLE, STYLE_DASH);
         ObjectSetInteger(m_chartId, highLineName, OBJPROP_RAY_RIGHT, false);
         ObjectSetInteger(m_chartId, highLineName, OBJPROP_BACK, true);
         ObjectSetInteger(m_chartId, highLineName, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(m_chartId, highLineName, OBJPROP_HIDDEN, true);

         // Low Line
         if(ObjectFind(m_chartId, lowLineName) < 0)
            ObjectCreate(m_chartId, lowLineName, OBJ_TREND, 0, startTime, lowPrice, endTime, lowPrice);
         else
         {
            ObjectMove(m_chartId, lowLineName, 0, startTime, lowPrice);
            ObjectMove(m_chartId, lowLineName, 1, endTime, lowPrice);
         }
         ObjectSetInteger(m_chartId, lowLineName, OBJPROP_COLOR, cfg.highLowColor);
         ObjectSetInteger(m_chartId, lowLineName, OBJPROP_STYLE, STYLE_DASH);
         ObjectSetInteger(m_chartId, lowLineName, OBJPROP_RAY_RIGHT, false);
         ObjectSetInteger(m_chartId, lowLineName, OBJPROP_BACK, true);
         ObjectSetInteger(m_chartId, lowLineName, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(m_chartId, lowLineName, OBJPROP_HIDDEN, true);
      }

      // Session Label if enabled, on this session's most recent box only
      string nameName  = BRAND_PREFIX + id + "_label_name";
      string rangeName = BRAND_PREFIX + id + "_label_range";
      if(cfg.showLabel && allowLabel)
      {

         //--- Two lines, so a killzone's name and its range fit inside a box
         //--- that is only a few hours wide: one line would need about twice
         //--- the width and would be dropped on M15.
         string nameLine  = cfg.name;
         string rangeLine;
         if(unit.isPips && unit.pipSize > 0.0)
            rangeLine = StringFormat("%.1f pips", (highPrice - lowPrice) / unit.pipSize);
         else if(unit.unit != "")
            rangeLine = StringFormat("%s %s", DoubleToString(highPrice - lowPrice, unit.digits), unit.unit);
         else
            rangeLine = DoubleToString(highPrice - lowPrice, unit.digits);

         //--- A box too short for its text carries no label. The test is in
         //--- bars against characters, not pixels: the chart's pixel width
         //--- while an indicator draws is not the width of the image that is
         //--- captured, so a pixel test says "it fits" and the label then
         //--- overflows the box in the picture (measured 2026-11-13). One bar
         //--- per character is the conservative rule at the default scale.
         if(bars < StringLen(nameLine) || bars < StringLen(rangeLine))
         {
            ObjectDelete(m_chartId, nameName);
            ObjectDelete(m_chartId, rangeName);
            return true;
         }

         //--- The label hangs from the box's top, but never from a price above
         //--- the visible chart: a session high that is scrolled off the top
         //--- would take its label with it, which is the defect this fixes.
         double topPrice = highPrice;
         double pmax = 0.0, pmin = 0.0;
         if(ChartGetDouble(m_chartId, CHART_PRICE_MAX, 0, pmax) && pmax > 0.0 && pmax < topPrice)
            topPrice = pmax;
         if(topPrice <= lowPrice)
         {
            //--- the whole box is above the visible window: no label
            ObjectDelete(m_chartId, nameName);
            ObjectDelete(m_chartId, rangeName);
            return true;
         }

         //--- Two text lines need room: a box shorter than about an eighth of
         //--- the visible price range carries no label, so the two lines can
         //--- never be drawn over each other. The test is proportional, so it
         //--- holds at any chart size or zoom.
         if(ChartGetDouble(m_chartId, CHART_PRICE_MIN, 0, pmin) && pmax > pmin &&
            (topPrice - lowPrice) < (pmax - pmin) * 0.12)
         {
            ObjectDelete(m_chartId, nameName);
            ObjectDelete(m_chartId, rangeName);
            return true;
         }

         //--- Both lines are anchored by price, never by a pixel offset: the
         //--- chart's pixel space while the script draws is not the capture's,
         //--- measured 2026-11-13, so a pixel shift lands in the wrong place.
         //--- The name hangs down from the box top; the range sits up from the
         //--- box bottom. Both are inside the box at every zoom. The width test
         //--- above already refused a label whose box starts off the plot, so
         //--- the anchor is safe to use as it is.
         if(ObjectFind(m_chartId, nameName) < 0)
            ObjectCreate(m_chartId, nameName, OBJ_TEXT, 0, startTime, topPrice);
         else
            ObjectMove(m_chartId, nameName, 0, startTime, topPrice);

         if(ObjectFind(m_chartId, rangeName) < 0)
            ObjectCreate(m_chartId, rangeName, OBJ_TEXT, 0, startTime, lowPrice);
         else
            ObjectMove(m_chartId, rangeName, 0, startTime, lowPrice);

         ObjectSetString(m_chartId, nameName, OBJPROP_TEXT, nameLine);
         ObjectSetString(m_chartId, rangeName, OBJPROP_TEXT, rangeLine);

         for(int pass = 0; pass < 2; pass++)
         {
            const string obj = (pass == 0 ? nameName : rangeName);
            ObjectSetInteger(m_chartId, obj, OBJPROP_COLOR, cfg.boxColor);
            ObjectSetString(m_chartId, obj, OBJPROP_FONT, "Segoe UI");
            ObjectSetInteger(m_chartId, obj, OBJPROP_FONTSIZE, 8);
            //--- The name hangs DOWN from the box top; the range sits UP from
            //--- the box bottom. Both anchors are the box's own prices, so
            //--- neither line can leave the box or the chart's top edge.
            ObjectSetInteger(m_chartId, obj, OBJPROP_ANCHOR,
                             (pass == 0 ? ANCHOR_LEFT_UPPER : ANCHOR_LEFT_LOWER));
            ObjectSetInteger(m_chartId, obj, OBJPROP_BACK, false);
            ObjectSetInteger(m_chartId, obj, OBJPROP_SELECTABLE, false);
            ObjectSetInteger(m_chartId, obj, OBJPROP_HIDDEN, true);
         }
      }
      else
      {
         //--- No label on this box: remove any label left on it by an earlier
         //--- pass, so only the session's newest box stays labelled when a day
         //--- rolls over (measured defect, 2026-11-14 review).
         ObjectDelete(m_chartId, nameName);
         ObjectDelete(m_chartId, rangeName);
      }

      return true;
   }

   //--- Clean up all objects created by this indicator
   void CleanAllObjects()
   {
      int total = ObjectsTotal(m_chartId, 0, -1);
      for(int i = total - 1; i >= 0; i--)
      {
         string name = ObjectName(m_chartId, i, 0, -1);
         if(StringFind(name, BRAND_PREFIX) == 0)
         {
            ObjectDelete(m_chartId, name);
         }
      }
   }
};

//+------------------------------------------------------------------+
//| Indicators/chimaster/ICT_Sessions_Killzones.mq5 continues, line 18 |
//+------------------------------------------------------------------+
//--- General Settings
input group "=== General Settings ==="
input int             InpDaysLookback      = 5;          // Days to display
input bool            InpAutoGMTOffset     = true;       // Auto Detect Broker GMT Offset
input int             InpManualGMTOffset   = 2;          // Manual GMT Offset (if Auto is false)
input bool            InpShowPipRange      = true;       // Show Session Range in Pips

//--- Asian Session
input group "=== Asian Range (Default 00:00 - 08:00 GMT) ==="
input bool            InpAsiaEnabled       = true;       // Enable Asian Range
input int             InpAsiaStartH        = 0;          // Start Hour (GMT)
input int             InpAsiaStartM        = 0;          // Start Minute (GMT)
input int             InpAsiaEndH          = 8;          // End Hour (GMT)
input int             InpAsiaEndM          = 0;          // End Minute (GMT)
input color           InpAsiaBoxColor      = clrSteelBlue;      // Border Color
input color           InpAsiaFillColor     = clrNONE;           // Fill Color
input bool            InpAsiaHighLow       = true;       // Draw High/Low Lines
input color           InpAsiaHLColor       = clrDodgerBlue;     // High/Low Line Color

//--- London Open Killzone
input group "=== London Open Killzone (Default 06:00 - 09:00 GMT) ==="
input bool            InpLondonEnabled     = true;       // Enable London Killzone
input int             InpLondonStartH      = 6;          // Start Hour (GMT)
input int             InpLondonStartM      = 0;          // Start Minute (GMT)
input int             InpLondonEndH        = 9;          // End Hour (GMT)
input int             InpLondonEndM        = 0;          // End Minute (GMT)
input color           InpLondonBoxColor    = clrMediumSeaGreen; // Border Color
input color           InpLondonFillColor   = clrNONE;           // Fill Color
input bool            InpLondonHighLow     = true;       // Draw High/Low Lines
input color           InpLondonHLColor     = clrSeaGreen;       // High/Low Line Color

//--- New York Open Killzone
input group "=== New York Open Killzone (Default 11:00 - 14:00 GMT) ==="
input bool            InpNYEnabled         = true;       // Enable NY Killzone
input int             InpNYStartH          = 11;         // Start Hour (GMT)
input int             InpNYStartM          = 0;          // Start Minute (GMT)
input int             InpNYEndH            = 14;         // End Hour (GMT)
input int             InpNYEndM            = 0;          // End Minute (GMT)
input color           InpNYBoxColor        = clrIndianRed;      // Border Color
input color           InpNYFillColor       = clrNONE;           // Fill Color
input bool            InpNYHighLow         = true;       // Draw High/Low Lines
input color           InpNYHLColor         = clrFireBrick;      // High/Low Line Color

//--- London Close Killzone
input group "=== London Close Killzone (Default 15:00 - 17:00 GMT) ==="
input bool            InpLondonCloseEnable = true;       // Enable London Close
input int             InpLondonCloseStartH = 15;         // Start Hour (GMT)
input int             InpLondonCloseStartM = 0;          // Start Minute (GMT)
input int             InpLondonCloseEndH   = 17;         // End Hour (GMT)
input int             InpLondonCloseEndM   = 0;          // End Minute (GMT)
input color           InpLondonCloseBoxCol = clrMediumPurple;   // Border Color
input color           InpLondonCloseFill   = clrNONE;           // Fill Color
input bool            InpLondonCloseHighLow= true;       // Draw High/Low Lines
input color           InpLondonCloseHLCol  = clrPurple;         // High/Low Line Color

//--- Global Variables
CSessionManager       g_sessionMgr;
SSessionConfig        g_asiaCfg;
SSessionConfig        g_londonCfg;
SSessionConfig        g_nyCfg;
SSessionConfig        g_londonCloseCfg;
SLabelUnit            g_labelUnit;
datetime              g_lastCalcTime = 0;

//+------------------------------------------------------------------+
//| Helper: is this code an ISO currency?                            |
//|                                                                  |
//| Used only to keep a metal, an index or crypto out of the pip     |
//| branch. XAU, BTC and US500 are not currencies; USD and EUR are.  |
//+------------------------------------------------------------------+
bool IsCurrencyCode(const string code)
{
   if(StringLen(code) != 3) return false;
   const string list = " USD EUR GBP JPY CHF CAD AUD NZD CNY HKD SGD SEK NOK DKK PLN HUF CZK TRY ZAR MXN BRL INR RUB THB IDR KRW ILS CLP PHP AED SAR ";
   return(StringFind(list, " " + code + " ") >= 0);
}

//+------------------------------------------------------------------+
//| Helper: decide the range unit for this symbol                    |
//|                                                                  |
//| FX (Forex calculation mode, both sides a currency, 2-5 digits)   |
//| prints pips: ten points on three and five digit quotes, the      |
//| point on two and four digit quotes. Everything else prints the   |
//| range in price with the symbol's digits and its profit currency, |
//| because "7249.0 pips" on a two-digit gold quote was wrong by two |
//| orders of magnitude.                                             |
//+------------------------------------------------------------------+
void BuildLabelUnit(const string symbol, SLabelUnit &unit)
{
   const int    digits   = (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS);
   const double point    = SymbolInfoDouble(symbol, SYMBOL_POINT);
   const long   calcMode = (long)SymbolInfoInteger(symbol, SYMBOL_TRADE_CALC_MODE);
   const string base     = SymbolInfoString(symbol, SYMBOL_CURRENCY_BASE);
   const string profit   = SymbolInfoString(symbol, SYMBOL_CURRENCY_PROFIT);

   unit.isPips = false;
   unit.pipSize = 0.0;
   unit.digits = digits;
   unit.unit = profit;

   const bool fx = (calcMode == SYMBOL_CALC_MODE_FOREX ||
                    calcMode == SYMBOL_CALC_MODE_FOREX_NO_LEVERAGE);
   if(fx && IsCurrencyCode(base) && IsCurrencyCode(profit) && digits >= 2 && digits <= 5 && point > 0.0)
   {
      unit.isPips = true;
      unit.pipSize = ((digits == 3 || digits == 5) ? point * 10.0 : point);
      unit.unit = "";
   }
}

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
   // Initialize session manager
   g_sessionMgr.Init(_Symbol, ChartID(), InpAutoGMTOffset, InpManualGMTOffset);
   BuildLabelUnit(_Symbol, g_labelUnit);
   PrintFormat("%s: digits=%d, point=%s, calc mode=%d, base=%s, profit=%s -> range in %s",
               _Symbol,
               (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS),
               DoubleToString(SymbolInfoDouble(_Symbol, SYMBOL_POINT), 8),
               (int)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_CALC_MODE),
               SymbolInfoString(_Symbol, SYMBOL_CURRENCY_BASE),
               SymbolInfoString(_Symbol, SYMBOL_CURRENCY_PROFIT),
               (g_labelUnit.isPips ? "pips" : ("price (" + g_labelUnit.unit + ")")));

   // Configure Asian Session
   g_asiaCfg.enabled      = InpAsiaEnabled;
   g_asiaCfg.name         = "Asian Range";
   g_asiaCfg.startHour    = InpAsiaStartH;
   g_asiaCfg.startMin     = InpAsiaStartM;
   g_asiaCfg.endHour      = InpAsiaEndH;
   g_asiaCfg.endMin       = InpAsiaEndM;
   g_asiaCfg.boxColor     = InpAsiaBoxColor;
   g_asiaCfg.fillColor    = InpAsiaFillColor;
   g_asiaCfg.lineStyle    = STYLE_SOLID;
   g_asiaCfg.lineWidth    = 1;
   g_asiaCfg.showHighLow  = InpAsiaHighLow;
   g_asiaCfg.highLowColor = InpAsiaHLColor;
   g_asiaCfg.showLabel    = InpShowPipRange;

   // Configure London Open Killzone
   g_londonCfg.enabled      = InpLondonEnabled;
   g_londonCfg.name         = "London KZ";
   g_londonCfg.startHour    = InpLondonStartH;
   g_londonCfg.startMin     = InpLondonStartM;
   g_londonCfg.endHour      = InpLondonEndH;
   g_londonCfg.endMin       = InpLondonEndM;
   g_londonCfg.boxColor     = InpLondonBoxColor;
   g_londonCfg.fillColor    = InpLondonFillColor;
   g_londonCfg.lineStyle    = STYLE_SOLID;
   g_londonCfg.lineWidth    = 1;
   g_londonCfg.showHighLow  = InpLondonHighLow;
   g_londonCfg.highLowColor = InpLondonHLColor;
   g_londonCfg.showLabel    = InpShowPipRange;

   // Configure NY Open Killzone
   g_nyCfg.enabled      = InpNYEnabled;
   g_nyCfg.name         = "NY Open KZ";
   g_nyCfg.startHour    = InpNYStartH;
   g_nyCfg.startMin     = InpNYStartM;
   g_nyCfg.endHour      = InpNYEndH;
   g_nyCfg.endMin       = InpNYEndM;
   g_nyCfg.boxColor     = InpNYBoxColor;
   g_nyCfg.fillColor    = InpNYFillColor;
   g_nyCfg.lineStyle    = STYLE_SOLID;
   g_nyCfg.lineWidth    = 1;
   g_nyCfg.showHighLow  = InpNYHighLow;
   g_nyCfg.highLowColor = InpNYHLColor;
   g_nyCfg.showLabel    = InpShowPipRange;

   // Configure London Close Killzone
   g_londonCloseCfg.enabled      = InpLondonCloseEnable;
   g_londonCloseCfg.name         = "London Close KZ";
   g_londonCloseCfg.startHour    = InpLondonCloseStartH;
   g_londonCloseCfg.startMin     = InpLondonCloseStartM;
   g_londonCloseCfg.endHour      = InpLondonCloseEndH;
   g_londonCloseCfg.endMin       = InpLondonCloseEndM;
   g_londonCloseCfg.boxColor     = InpLondonCloseBoxCol;
   g_londonCloseCfg.fillColor    = InpLondonCloseFill;
   g_londonCloseCfg.lineStyle    = STYLE_SOLID;
   g_londonCloseCfg.lineWidth    = 1;
   g_londonCloseCfg.showHighLow  = InpLondonCloseHighLow;
   g_londonCloseCfg.highLowColor = InpLondonCloseHLCol;
   g_londonCloseCfg.showLabel    = InpShowPipRange;

   // Redraw chart
   ChartRedraw();
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   g_sessionMgr.CleanAllObjects();
   ChartRedraw();
}

//+------------------------------------------------------------------+
//| Process single session box calculation and drawing               |
//+------------------------------------------------------------------+
void ProcessSession(datetime dayStart, const SSessionConfig &cfg, const string sessionPrefix, bool &labelDone)
{
   if(!cfg.enabled) return;

   datetime startTime = g_sessionMgr.GmtToBrokerTime(dayStart, cfg.startHour, cfg.startMin);
   datetime endTime   = g_sessionMgr.GmtToBrokerTime(dayStart, cfg.endHour, cfg.endMin);

   if(startTime >= endTime)
      endTime += 86400; // Handles crossing midnight if applicable

   datetime currentTime = TimeCurrent();
   if(startTime > currentTime) return; // Haven't reached this session yet

   datetime effectiveEnd = (endTime > currentTime) ? currentTime : endTime;

   //--- The start edge is the bar that contains it: exact=true finds a bar that
   //--- opens at the start, and an edge that misses on H4 and above falls back
   //--- to exact=false, the bar that contains the start.
   //--- The end edge is never the bar that opens AT the end: that bar starts at
   //--- the window end and lies wholly after the window, so the end is always
   //--- resolved with exact=false, the last bar whose open is before the end.
   int startBar = iBarShift(_Symbol, _Period, startTime, true);
   int endBar   = iBarShift(_Symbol, _Period, effectiveEnd, false);

   if(startBar < 0)
      startBar = iBarShift(_Symbol, _Period, startTime, false);

   //--- A running window ends at TimeCurrent(), which equals bar 0's open in
   //--- the instant a new bar opens; exact=false returns index 1 there. The
   //--- running window is drawn to the current bar at every instant.
   if(endTime > currentTime && endBar > 0)
      endBar = 0;

   if(startBar < 0 || endBar < 0) return;

   if(startBar < endBar)
   {
      int temp = startBar;
      startBar = endBar;
      endBar = temp;
   }

   if(iTime(_Symbol, _Period, endBar) + PeriodSeconds(_Period) <= startTime) return; // no bar reaches the window

   int count = startBar - endBar + 1;
   if(count <= 0) return;

   int highestIndex = iHighest(_Symbol, _Period, MODE_HIGH, count, endBar);
   int lowestIndex  = iLowest(_Symbol, _Period, MODE_LOW, count, endBar);

   if(highestIndex < 0 || lowestIndex < 0) return;

   double highPrice = iHigh(_Symbol, _Period, highestIndex);
   double lowPrice  = iLow(_Symbol, _Period, lowestIndex);

   MqlDateTime dt;
   TimeToStruct(dayStart, dt);
   string boxId = StringFormat("%s_%04d%02d%02d", sessionPrefix, dt.year, dt.mon, dt.day);

   if(g_sessionMgr.DrawSessionBox(boxId, startTime, endTime, highPrice, lowPrice, cfg, g_labelUnit, count, !labelDone))
      labelDone = true;
}

//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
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
   if(rates_total < 2) return 0;

   // Throttle calculation: once per new bar or at most every 5 seconds on current bar
   datetime currentBarTime = iTime(_Symbol, _Period, 0);
   if(prev_calculated > 0 && currentBarTime == g_lastCalcTime && (TimeCurrent() % 5 != 0))
      return rates_total;

   g_lastCalcTime = currentBarTime;

   // Process for past N days
   datetime todayMidnight = g_sessionMgr.GmtToBrokerTime(TimeCurrent(), 0, 0) - (g_sessionMgr.GetGmtOffset() * 3600);

   //--- One label per session: the newest box that draws carries it, older
   //--- days' boxes do not. On a Saturday the newest day draws nothing, so the
   //--- label lands on Friday's box without a special case.
   bool labelled[4] = {false, false, false, false};

   for(int d = 0; d < InpDaysLookback; d++)
   {
      datetime targetDay = todayMidnight - (d * 86400);

      ProcessSession(targetDay, g_asiaCfg, "asia", labelled[0]);
      ProcessSession(targetDay, g_londonCfg, "london", labelled[1]);
      ProcessSession(targetDay, g_nyCfg, "ny", labelled[2]);
      ProcessSession(targetDay, g_londonCloseCfg, "londonclose", labelled[3]);
   }

   ChartRedraw();
   return(rates_total);
}
//+------------------------------------------------------------------+

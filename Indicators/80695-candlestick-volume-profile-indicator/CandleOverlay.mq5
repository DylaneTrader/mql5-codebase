//+------------------------------------------------------------------+
//|                                                CandleOverlay.mq5 |
//|                                                            Johan |
//+------------------------------------------------------------------+
//| Candlestick Volume Profile: a volume profile inside every candle |
//|                                                                  |
//| For each closed candle the tick volume of its M1 bars is spread  |
//| over price rows. The candle is then drawn in its own shape with  |
//| a colour gradient per pixel row: light = low volume, dark = high |
//| volume (blue for bullish, red for bearish candles). Each candle  |
//| shows its own POC (yellow) and value area high/low (white).      |
//| Hover the mouse over a candle to see its details.                |
//|                                                                  |
//| When the chart is zoomed in far enough (Minimum zoom level), the |
//| chart's own candles are hidden and all visible candles are drawn |
//| by the indicator; they are restored when zooming out or when the |
//| indicator is removed. Works on H1 and higher timeframes.         |
//+------------------------------------------------------------------+
#property copyright   "Johan"
#property version     "1.00"
#property description "Candlestick Volume Profile: per-candle tick volume profile drawn in the shape of the candle."
#property description "Blue gradient for bullish, red gradient for bearish candles. Active on H1 and higher."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

#include <Canvas\Canvas.mqh>
#include <Arrays\ArrayObj.mqh>

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Profile calculation"
input int    gRowSizePoints       = 5;      // Row size in points
input int    gMaxLookbackCandles  = 100;    // Number of closed candles to calculate
input double gValueAreaPercent    = 70.0;   // Value area (% of candle volume)
input double gPocTiePercent       = 0.1;    // Rows within this % of the POC count as a tie

input group "Display"
input int    gMinChartScale       = 4;      // Minimum zoom level to draw (0 = far out, 5 = close in)
input int    gWickWidthPixels     = 2;      // Wick width in pixels
input bool   gPocFullWidthInWick  = true;   // POC/VAH/VAL in a wick: draw across the body width (else wick width)
input bool   gShowValueAreaLevels = true;   // Show VAH and VAL lines on the candle
input bool   gShowValueAreaLine   = false;  // Also show the vertical value area line next to the body

input group "Colours"
input color  gColourBullLow       = C'189,189,255'; // Bullish, lowest volume (#BDBDFF)
input color  gColourBullHigh      = C'0,0,255';     // Bullish, highest volume (#0000FF)
input color  gColourBearLow       = C'255,185,185'; // Bearish, lowest volume (#FFB9B9)
input color  gColourBearHigh      = C'255,0,0';     // Bearish, highest volume (#FF0000)
input color  gColourPoc           = clrYellow;      // POC colour
input color  gColourValueAreaLevels = clrWhite;    // VAH / VAL colour (#FFFFFF)
input color  gColourValueArea     = clrDimGray;     // Vertical value area line colour

input group "Data loading"
input int    gRetrySeconds        = 3;      // Seconds between retries when M1 data is missing
input int    gMaxDataRetries      = 40;     // Retries before a candle without M1 data is skipped

//+------------------------------------------------------------------+
//| Constants                                                        |
//+------------------------------------------------------------------+
const string gCanvasName          = "CandleOverlay_Canvas";
const int    gMaxRowsPerCandle    = 1000;   // Above this, rows are merged automatically
const int    gPocLineHeight       = 2;      // POC line height in pixels
const int    gLevelLineHeight     = 2;      // VAH / VAL line height in pixels
const uint   gMinRedrawIntervalMs = 250;    // Redraw at most 4 times per second on ticks
const int    gBodyWidths[6]       = {1, 1, 3, 5, 11, 23}; // Body width in pixels per zoom level (bar spacing 1,2,4,8,16,32)

//+------------------------------------------------------------------+
//| Volume profile of one closed candle                              |
//+------------------------------------------------------------------+
class CCandleProfile : public CObject
  {
public:
   datetime          m_openTime;          // Open time of the candle (server time)
   double            m_candleOpen;        // Candle open
   double            m_candleHigh;        // Candle high
   double            m_candleLow;         // Candle low
   double            m_candleClose;       // Candle close
   bool              m_isBullish;         // True when close >= open
   double            m_gridLow;           // Price at the bottom of row 0
   double            m_rowSize;           // Height of one row in price
   double            m_rowVolumes[];      // Tick volume per row
   double            m_maxVolume;         // Volume of the POC row
   double            m_totalVolume;       // Total tick volume of the candle
   int               m_pocRows[];         // Row index(es) of the POC (more than one on a tie)
   int               m_valueAreaLowRow;   // Lowest row of the value area
   int               m_valueAreaHighRow;  // Highest row of the value area
   bool              m_isEmpty;           // True when no M1 data was available

   //+---------------------------------------------------------------+
   //| Constructor: sets all members to an empty state               |
   //+---------------------------------------------------------------+
                     CCandleProfile(void)
     {
      m_openTime         = 0;
      m_candleOpen       = 0.0;
      m_candleHigh       = 0.0;
      m_candleLow        = 0.0;
      m_candleClose      = 0.0;
      m_isBullish        = true;
      m_gridLow          = 0.0;
      m_rowSize          = 0.0;
      m_maxVolume        = 0.0;
      m_totalVolume      = 0.0;
      m_valueAreaLowRow  = 0;
      m_valueAreaHighRow = 0;
      m_isEmpty          = false;
     }

   //+---------------------------------------------------------------+
   //| Number of price rows in this profile                          |
   //+---------------------------------------------------------------+
   int               RowCount(void) const
     {
      return(ArraySize(m_rowVolumes));
     }

   //+---------------------------------------------------------------+
   //| Convert a price into a row index (clamped)                    |
   //+---------------------------------------------------------------+
   int               PriceToRow(const double lPrice) const
     {
      int lRowCount = ArraySize(m_rowVolumes);
      if(m_rowSize <= 0.0 || lRowCount == 0)
         return(0);
      int lRow = (int)MathFloor((lPrice - m_gridLow) / m_rowSize + 1e-8);
      if(lRow < 0)
         lRow = 0;
      if(lRow > lRowCount - 1)
         lRow = lRowCount - 1;
      return(lRow);
     }

   //+---------------------------------------------------------------+
   //| Price in the middle of a row                                  |
   //+---------------------------------------------------------------+
   double            RowMiddlePrice(const int lRow) const
     {
      return(m_gridLow + (lRow + 0.5) * m_rowSize);
     }

   //+---------------------------------------------------------------+
   //| Top of the value area (VAH), not above the high               |
   //+---------------------------------------------------------------+
   double            ValueAreaHighPrice(void) const
     {
      double lPrice = m_gridLow + (m_valueAreaHighRow + 1) * m_rowSize;
      return((lPrice > m_candleHigh) ? m_candleHigh : lPrice);
     }

   //+---------------------------------------------------------------+
   //| Bottom of the value area (VAL), not below the low             |
   //+---------------------------------------------------------------+
   double            ValueAreaLowPrice(void) const
     {
      double lPrice = m_gridLow + m_valueAreaLowRow * m_rowSize;
      return((lPrice < m_candleLow) ? m_candleLow : lPrice);
     }
  };

//+------------------------------------------------------------------+
//| Global variables                                                 |
//+------------------------------------------------------------------+
CCanvas    gCanvas;                       // The transparent drawing layer
CArrayObj  gProfiles;                     // Cache of calculated candle profiles
bool       gIsTimeframeSupported = false; // True on H1 and higher
bool       gIsDataPending        = false; // True while some candles wait for M1 data
bool       gIsRedrawPending      = false; // True when a tick redraw was postponed
uint       gLastRedrawMs         = 0;     // GetTickCount() of the last redraw
datetime   gLastBarTime          = 0;     // Open time of the current bar at last check
datetime   gHoverOpenTime        = 0;     // Candle under the mouse (0 = none)
bool       gPreviousMouseMove    = false; // Chart's mouse-move setting before we started
double     gPriceMax             = 0.0;   // Highest price visible on the chart
double     gPriceMin             = 0.0;   // Lowest price visible on the chart
double     gYAtPriceMax          = 0.0;   // Pixel Y of gPriceMax
double     gYAtPriceMin          = 0.0;   // Pixel Y of gPriceMin

//--- MT5's own candle colours, remembered so they can be restored
bool       gNativeCandlesHidden  = false; // True while MT5's candles are hidden
color      gNativeColourUp       = clrLime;   // Bullish wick/border (CHART_COLOR_CHART_UP)
color      gNativeColourDown     = clrRed;    // Bearish wick/border (CHART_COLOR_CHART_DOWN)
color      gNativeColourBullBody = clrGreen;  // Bullish body (CHART_COLOR_CANDLE_BULL)
color      gNativeColourBearBody = clrRed;    // Bearish body (CHART_COLOR_CANDLE_BEAR)
color      gNativeColourLine     = clrSilver; // Doji / line colour (CHART_COLOR_CHART_LINE)

int        cntDataRetries        = 0;     // Counter: retries while M1 data is missing
int        cntTimerSeconds       = 0;     // Counter: seconds since the last data retry

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit(void)
  {
   if(gRowSizePoints < 1 || gMaxLookbackCandles < 1 || gValueAreaPercent <= 0.0 ||
      gValueAreaPercent > 100.0 || gMinChartScale < 0 || gMinChartScale > 5 ||
      gRetrySeconds < 1 || gPocTiePercent < 0.0 || gWickWidthPixels < 1)
     {
      Print("CandleOverlay: one or more inputs are out of range.");
      return(INIT_PARAMETERS_INCORRECT);
     }

   gIsTimeframeSupported = (PeriodSeconds(_Period) >= PeriodSeconds(PERIOD_H1));
   if(!gIsTimeframeSupported)
      Print("CandleOverlay: only active on H1 and higher timeframes.");

   RememberNativeColours();

   int lChartWidth  = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS, 0);
   int lChartHeight = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS, 0);
   if(lChartWidth < 1)
      lChartWidth = 1;
   if(lChartHeight < 1)
      lChartHeight = 1;

   ObjectDelete(0, gCanvasName);
   if(!gCanvas.CreateBitmapLabel(0, 0, gCanvasName, 0, 0, lChartWidth, lChartHeight, COLOR_FORMAT_ARGB_NORMALIZE))
     {
      Print("CandleOverlay: could not create the canvas. Error ", GetLastError());
      return(INIT_FAILED);
     }
   ObjectSetInteger(0, gCanvasName, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, gCanvasName, OBJPROP_HIDDEN, true);
   ObjectSetInteger(0, gCanvasName, OBJPROP_BACK, false);
   gCanvas.FontSet("Segoe UI", -90);

   gPreviousMouseMove = (bool)ChartGetInteger(0, CHART_EVENT_MOUSE_MOVE);
   ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, true);

   gProfiles.FreeMode(true);
   EventSetTimer(1);
   IndicatorSetString(INDICATOR_SHORTNAME, "CandleOverlay");

   RedrawCanvas();
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int lReason)
  {
   EventKillTimer();
   SetNativeCandlesVisible(true);
   gCanvas.Destroy();
   gProfiles.Clear();
   ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, gPreviousMouseMove);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(const int lRatesTotal,
                const int lPrevCalculated,
                const datetime &lTime[],
                const double &lOpen[],
                const double &lHigh[],
                const double &lLow[],
                const double &lClose[],
                const long &lTickVolume[],
                const long &lVolume[],
                const int &lSpread[])
  {
   if(lRatesTotal < 2)
      return(0);
   if(!gIsTimeframeSupported)
      return(lRatesTotal);

//--- History reloaded or first run: start from scratch
   if(lPrevCalculated == 0)
     {
      gProfiles.Clear();
      gLastBarTime   = 0;
      cntDataRetries = 0;
     }

//--- New bar opened, so the previous candle has closed
   datetime lCurrentBarTime = iTime(_Symbol, _Period, 0);
   if(lCurrentBarTime != gLastBarTime)
     {
      gLastBarTime   = lCurrentBarTime;
      cntDataRetries = 0;
      UpdateProfiles();
      RedrawCanvas();
      return(lRatesTotal);
     }

//--- Same bar: refresh the drawing, but not more than 4 times per second
   RequestRedraw();
   return(lRatesTotal);
  }

//+------------------------------------------------------------------+
//| Timer function: postponed redraws and data retries               |
//+------------------------------------------------------------------+
void OnTimer(void)
  {
   if(!gIsTimeframeSupported)
      return;

   cntTimerSeconds++;
   if(gIsDataPending && cntTimerSeconds >= gRetrySeconds)
     {
      cntTimerSeconds = 0;
      UpdateProfiles();
      RedrawCanvas();
      return;
     }

   if(gIsRedrawPending)
      RedrawCanvas();
  }

//+------------------------------------------------------------------+
//| ChartEvent function: chart changes and mouse moves               |
//+------------------------------------------------------------------+
void OnChartEvent(const int lEventId,
                  const long &lLongParam,
                  const double &lDoubleParam,
                  const string &lStringParam)
  {
   if(lEventId == CHARTEVENT_CHART_CHANGE)
     {
      RedrawCanvas();
      return;
     }
   if(lEventId == CHARTEVENT_MOUSE_MOVE)
      HandleMouseMove((int)lLongParam, (int)lDoubleParam);
  }

//+------------------------------------------------------------------+
//| Store the chart's own candle colours                             |
//+------------------------------------------------------------------+
void RememberNativeColours(void)
  {
   color lUp       = (color)ChartGetInteger(0, CHART_COLOR_CHART_UP);
   color lDown     = (color)ChartGetInteger(0, CHART_COLOR_CHART_DOWN);
   color lBullBody = (color)ChartGetInteger(0, CHART_COLOR_CANDLE_BULL);
   color lBearBody = (color)ChartGetInteger(0, CHART_COLOR_CANDLE_BEAR);
   color lLine     = (color)ChartGetInteger(0, CHART_COLOR_CHART_LINE);

   if(lUp == clrNONE && lDown == clrNONE && lBullBody == clrNONE && lBearBody == clrNONE)
     {
      Print("CandleOverlay: chart candles were already hidden; default colours will be restored.");
      return;
     }

   gNativeColourUp       = lUp;
   gNativeColourDown     = lDown;
   gNativeColourBullBody = lBullBody;
   gNativeColourBearBody = lBearBody;
   gNativeColourLine     = lLine;
  }

//+------------------------------------------------------------------+
//| Show or hide the chart's own candles                             |
//+------------------------------------------------------------------+
void SetNativeCandlesVisible(const bool lVisible)
  {
   if(lVisible != gNativeCandlesHidden)
      return;

   if(lVisible)
     {
      ChartSetInteger(0, CHART_COLOR_CHART_UP,    gNativeColourUp);
      ChartSetInteger(0, CHART_COLOR_CHART_DOWN,  gNativeColourDown);
      ChartSetInteger(0, CHART_COLOR_CANDLE_BULL, gNativeColourBullBody);
      ChartSetInteger(0, CHART_COLOR_CANDLE_BEAR, gNativeColourBearBody);
      ChartSetInteger(0, CHART_COLOR_CHART_LINE,  gNativeColourLine);
     }
   else
     {
      ChartSetInteger(0, CHART_COLOR_CHART_UP,    clrNONE);
      ChartSetInteger(0, CHART_COLOR_CHART_DOWN,  clrNONE);
      ChartSetInteger(0, CHART_COLOR_CANDLE_BULL, clrNONE);
      ChartSetInteger(0, CHART_COLOR_CANDLE_BEAR, clrNONE);
      ChartSetInteger(0, CHART_COLOR_CHART_LINE,  clrNONE);
     }
   gNativeCandlesHidden = !lVisible;
  }

//+------------------------------------------------------------------+
//| Redraw now, or later if the last redraw was too recent           |
//+------------------------------------------------------------------+
void RequestRedraw(void)
  {
   if(GetTickCount() - gLastRedrawMs >= gMinRedrawIntervalMs)
      RedrawCanvas();
   else
      gIsRedrawPending = true;
  }

//+------------------------------------------------------------------+
//| Calculate the profiles of the closed candles in the lookback     |
//+------------------------------------------------------------------+
void UpdateProfiles(void)
  {
   int lAvailableBars = Bars(_Symbol, _Period);
   int lOldestShift   = gMaxLookbackCandles;
   if(lOldestShift > lAvailableBars - 1)
      lOldestShift = lAvailableBars - 1;
   if(lOldestShift < 1)
     {
      gIsDataPending = true;
      return;
     }

//--- Remove candles that are now older than the lookback
   datetime lOldestTime = iTime(_Symbol, _Period, lOldestShift);
   for(int i = gProfiles.Total() - 1; i >= 0; i--)
     {
      CCandleProfile *lProfile = (CCandleProfile *)gProfiles.At(i);
      if(lProfile == NULL || lProfile.m_openTime < lOldestTime)
         gProfiles.Delete(i);
     }

//--- After too many retries, candles without M1 data are stored as empty
   bool lAllowEmpty  = (cntDataRetries >= gMaxDataRetries);
   bool lAllComplete = true;

   for(int i = 1; i <= lOldestShift; i++)
     {
      datetime lOpenTime = iTime(_Symbol, _Period, i);
      if(lOpenTime == 0)
        {
         lAllComplete = false;
         continue;
        }
      if(FindProfile(lOpenTime) != NULL)
         continue;

      CCandleProfile *lProfile = new CCandleProfile();
      if(BuildProfile(i, lProfile, lAllowEmpty))
         gProfiles.Add(lProfile);
      else
        {
         delete lProfile;
         lAllComplete = false;
        }
     }

   if(lAllComplete)
     {
      gIsDataPending = false;
      cntDataRetries = 0;
     }
   else
     {
      gIsDataPending = true;
      cntDataRetries++;
      if(cntDataRetries == gMaxDataRetries)
         Print("CandleOverlay: M1 data still missing for some candles. They will be drawn plain.");
     }
  }

//+------------------------------------------------------------------+
//| Find the cached profile of a candle by its open time             |
//+------------------------------------------------------------------+
CCandleProfile *FindProfile(const datetime lOpenTime)
  {
   for(int i = 0; i < gProfiles.Total(); i++)
     {
      CCandleProfile *lProfile = (CCandleProfile *)gProfiles.At(i);
      if(lProfile != NULL && lProfile.m_openTime == lOpenTime)
         return(lProfile);
     }
   return(NULL);
  }

//+------------------------------------------------------------------+
//| Build the volume profile of one closed candle from M1 bars       |
//+------------------------------------------------------------------+
bool BuildProfile(const int lShift, CCandleProfile *lProfile, const bool lAllowEmpty)
  {
   datetime lOpenTime     = iTime(_Symbol, _Period, lShift);
   datetime lNextOpenTime = iTime(_Symbol, _Period, lShift - 1);
   double   lCandleOpen   = iOpen(_Symbol, _Period, lShift);
   double   lCandleHigh   = iHigh(_Symbol, _Period, lShift);
   double   lCandleLow    = iLow(_Symbol, _Period, lShift);
   double   lCandleClose  = iClose(_Symbol, _Period, lShift);
   if(lOpenTime == 0 || lNextOpenTime == 0 || lCandleHigh <= 0.0 || lCandleLow <= 0.0)
      return(false);

   lProfile.m_openTime    = lOpenTime;
   lProfile.m_candleOpen  = lCandleOpen;
   lProfile.m_candleHigh  = lCandleHigh;
   lProfile.m_candleLow   = lCandleLow;
   lProfile.m_candleClose = lCandleClose;
   lProfile.m_isBullish   = (lCandleClose >= lCandleOpen);

//--- 1. M1 bars from the candle open up to just before the next candle
   MqlRates lM1Rates[];
   ResetLastError();
   int lCopiedBars = CopyRates(_Symbol, PERIOD_M1, lOpenTime, lNextOpenTime - 1, lM1Rates);
   if(lCopiedBars <= 0)
     {
      if(lAllowEmpty)
        {
         lProfile.m_isEmpty = true;
         return(true);
        }
      return(false);
     }

//--- 2. Row grid, aligned to whole multiples of the row size
   double lRowSize = gRowSizePoints * _Point;
   if(lRowSize <= 0.0)
      lRowSize = _Point;
   double lGridLow  = MathFloor(lCandleLow / lRowSize + 1e-8) * lRowSize;
   int    lRowCount = (int)MathFloor((lCandleHigh - lGridLow) / lRowSize + 1e-8) + 1;
   if(lRowCount > gMaxRowsPerCandle)
     {
      int lMergeFactor = (int)MathCeil((double)lRowCount / gMaxRowsPerCandle);
      lRowSize  = lRowSize * lMergeFactor;
      lGridLow  = MathFloor(lCandleLow / lRowSize + 1e-8) * lRowSize;
      lRowCount = (int)MathFloor((lCandleHigh - lGridLow) / lRowSize + 1e-8) + 1;
     }
   if(lRowCount < 1)
      lRowCount = 1;

   lProfile.m_gridLow = lGridLow;
   lProfile.m_rowSize = lRowSize;
   ArrayResize(lProfile.m_rowVolumes, lRowCount);
   ArrayInitialize(lProfile.m_rowVolumes, 0.0);
   lProfile.m_totalVolume = 0.0;

//--- 3. Spread every M1 bar's tick volume evenly over the rows it covers
   for(int i = 0; i < lCopiedBars; i++)
     {
      int    lRowFrom      = lProfile.PriceToRow(lM1Rates[i].low);
      int    lRowTo        = lProfile.PriceToRow(lM1Rates[i].high);
      double lVolumePerRow = (double)lM1Rates[i].tick_volume / (lRowTo - lRowFrom + 1);
      for(int j = lRowFrom; j <= lRowTo; j++)
         lProfile.m_rowVolumes[j] += lVolumePerRow;
      lProfile.m_totalVolume += (double)lM1Rates[i].tick_volume;
     }

//--- 4. POC and value area
   FindPocAndValueArea(lProfile);
   return(true);
  }

//+------------------------------------------------------------------+
//| Find the POC row(s) and the value area of a profile              |
//+------------------------------------------------------------------+
void FindPocAndValueArea(CCandleProfile *lProfile)
  {
   int lRowCount = lProfile.RowCount();
   ArrayResize(lProfile.m_pocRows, 0);
   lProfile.m_maxVolume = 0.0;
   if(lRowCount == 0)
     {
      lProfile.m_isEmpty = true;
      return;
     }

//--- Highest row volume
   for(int i = 0; i < lRowCount; i++)
      if(lProfile.m_rowVolumes[i] > lProfile.m_maxVolume)
         lProfile.m_maxVolume = lProfile.m_rowVolumes[i];
   if(lProfile.m_maxVolume <= 0.0)
     {
      lProfile.m_isEmpty = true;
      return;
     }

//--- All rows that tie with the POC
   double lTieThreshold = lProfile.m_maxVolume * (1.0 - gPocTiePercent / 100.0);
   for(int i = 0; i < lRowCount; i++)
     {
      if(lProfile.m_rowVolumes[i] >= lTieThreshold)
        {
         int lPocCount = ArraySize(lProfile.m_pocRows);
         ArrayResize(lProfile.m_pocRows, lPocCount + 1);
         lProfile.m_pocRows[lPocCount] = i;
        }
     }

//--- Reference POC for the value area: the tied row closest to the candle middle
   int lMiddleRow    = lProfile.PriceToRow((lProfile.m_candleHigh + lProfile.m_candleLow) / 2.0);
   int lReferenceRow = lProfile.m_pocRows[0];
   for(int i = 1; i < ArraySize(lProfile.m_pocRows); i++)
      if(MathAbs(lProfile.m_pocRows[i] - lMiddleRow) < MathAbs(lReferenceRow - lMiddleRow))
         lReferenceRow = lProfile.m_pocRows[i];

//--- Grow the value area outwards from the reference POC
   double lRowTotal = 0.0;
   for(int i = 0; i < lRowCount; i++)
      lRowTotal += lProfile.m_rowVolumes[i];
   double lTargetVolume = lRowTotal * gValueAreaPercent / 100.0;
   double lAreaVolume   = lProfile.m_rowVolumes[lReferenceRow];
   int    lAreaLowRow   = lReferenceRow;
   int    lAreaHighRow  = lReferenceRow;

   while(lAreaVolume < lTargetVolume && (lAreaLowRow > 0 || lAreaHighRow < lRowCount - 1))
     {
      double lVolumeBelow = (lAreaLowRow > 0) ? lProfile.m_rowVolumes[lAreaLowRow - 1] : -1.0;
      double lVolumeAbove = (lAreaHighRow < lRowCount - 1) ? lProfile.m_rowVolumes[lAreaHighRow + 1] : -1.0;
      if(lVolumeAbove >= lVolumeBelow)
        {
         lAreaHighRow++;
         lAreaVolume += lVolumeAbove;
        }
      else
        {
         lAreaLowRow--;
         lAreaVolume += lVolumeBelow;
        }
     }

   lProfile.m_valueAreaLowRow  = lAreaLowRow;
   lProfile.m_valueAreaHighRow = lAreaHighRow;
  }

//+------------------------------------------------------------------+
//| Redraw all visible candles on the canvas                         |
//+------------------------------------------------------------------+
void RedrawCanvas(void)
  {
   gLastRedrawMs    = GetTickCount();
   gIsRedrawPending = false;

   ResizeCanvasIfNeeded();
   gCanvas.Erase(0x00000000);

   if(!gIsTimeframeSupported)
     {
      SetNativeCandlesVisible(true);
      DrawStatusMessage("CandleOverlay: only active on H1 and higher");
      gCanvas.Update(true);
      return;
     }

   int lScale = (int)ChartGetInteger(0, CHART_SCALE, 0);
   if(lScale < gMinChartScale)
     {
      SetNativeCandlesVisible(true);
      DrawStatusMessage("CandleOverlay: zoom in to see the overlays");
      gCanvas.Update(true);
      return;
     }
   if(lScale > 5)
      lScale = 5;

   SetNativeCandlesVisible(false);
   UpdateChartGeometry();

//--- Visible bars, as a series (index 0 = current bar)
   int lAvailableBars = Bars(_Symbol, _Period);
   int lFirstShift    = (int)ChartGetInteger(0, CHART_FIRST_VISIBLE_BAR, 0) + 1;
   int lVisibleBars   = (int)ChartGetInteger(0, CHART_VISIBLE_BARS, 0);
   if(lFirstShift > lAvailableBars - 1)
      lFirstShift = lAvailableBars - 1;
   int lLastShift = lFirstShift - lVisibleBars - 2;
   if(lLastShift < 0)
      lLastShift = 0;

   MqlRates lRates[];
   ArraySetAsSeries(lRates, true);
   int lCopiedBars = CopyRates(_Symbol, _Period, 0, lFirstShift + 1, lRates);
   if(lCopiedBars <= 0)
     {
      gIsRedrawPending = true;
      gCanvas.Update(true);
      return;
     }

   int lBodyWidth = gBodyWidths[lScale];
   CCandleProfile *lHoveredProfile = NULL;
   int lHoveredRightX = 0;

   for(int i = lFirstShift; i >= lLastShift; i--)
     {
      if(i >= lCopiedBars)
         continue;
      int lBarX = 0, lBarY = 0;
      if(!ChartTimePriceToXY(0, 0, lRates[i].time, lRates[i].close, lBarX, lBarY))
         continue;
      if(lBarX < -lBodyWidth || lBarX > gCanvas.Width() + lBodyWidth)
         continue;

      CCandleProfile *lProfile = NULL;
      if(i >= 1)
         lProfile = FindProfile(lRates[i].time);
      if(lProfile != NULL && !lProfile.m_isEmpty)
        {
         int lRightX = DrawProfileCandle(lProfile, lBarX, lBodyWidth, lScale);
         if(lProfile.m_openTime == gHoverOpenTime)
           {
            lHoveredProfile = lProfile;
            lHoveredRightX  = lRightX;
           }
        }
      else
         DrawPlainCandle(lRates[i], lBarX, lBodyWidth);
     }

   if(lHoveredProfile != NULL)
      DrawTooltip(lHoveredProfile, lHoveredRightX);

   gCanvas.Update(true);
  }

//+------------------------------------------------------------------+
//| Keep the canvas the same size as the chart                       |
//+------------------------------------------------------------------+
void ResizeCanvasIfNeeded(void)
  {
   int lChartWidth  = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS, 0);
   int lChartHeight = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS, 0);
   if(lChartWidth < 1 || lChartHeight < 1)
      return;
   if(lChartWidth != gCanvas.Width() || lChartHeight != gCanvas.Height())
      gCanvas.Resize(lChartWidth, lChartHeight);
  }

//+------------------------------------------------------------------+
//| Read the visible price range and its pixel positions             |
//+------------------------------------------------------------------+
void UpdateChartGeometry(void)
  {
   gPriceMax = ChartGetDouble(0, CHART_PRICE_MAX, 0);
   gPriceMin = ChartGetDouble(0, CHART_PRICE_MIN, 0);

   datetime lReferenceTime = iTime(_Symbol, _Period, 0);
   int lX = 0, lYMax = 0, lYMin = 0;
   if(ChartTimePriceToXY(0, 0, lReferenceTime, gPriceMax, lX, lYMax) &&
      ChartTimePriceToXY(0, 0, lReferenceTime, gPriceMin, lX, lYMin))
     {
      gYAtPriceMax = lYMax;
      gYAtPriceMin = lYMin;
     }
   else
     {
      gYAtPriceMax = 0.0;
      gYAtPriceMin = gCanvas.Height();
     }
  }

//+------------------------------------------------------------------+
//| Convert a price to a pixel Y coordinate                          |
//+------------------------------------------------------------------+
double PriceToY(const double lPrice)
  {
   double lPriceRange = gPriceMax - gPriceMin;
   if(lPriceRange <= 0.0)
      return(0.0);
   return(gYAtPriceMax + (gPriceMax - lPrice) / lPriceRange * (gYAtPriceMin - gYAtPriceMax));
  }

//+------------------------------------------------------------------+
//| Convert a pixel Y coordinate to a price                          |
//+------------------------------------------------------------------+
double YToPrice(const double lY)
  {
   double lPixelRange = gYAtPriceMin - gYAtPriceMax;
   if(lPixelRange == 0.0)
      return(gPriceMax);
   return(gPriceMax - (lY - gYAtPriceMax) / lPixelRange * (gPriceMax - gPriceMin));
  }

//+------------------------------------------------------------------+
//| Draw a candle without profile in the chart colours               |
//+------------------------------------------------------------------+
void DrawPlainCandle(const MqlRates &lRate, const int lBarX, const int lBodyWidth)
  {
   bool  lIsDoji       = (lRate.close == lRate.open);
   bool  lIsBullish    = (lRate.close > lRate.open);
   color lBorderColour = lIsDoji ? gNativeColourLine : (lIsBullish ? gNativeColourUp : gNativeColourDown);
   color lBodyColour   = lIsBullish ? gNativeColourBullBody : gNativeColourBearBody;

   int lHighY      = (int)MathRound(PriceToY(lRate.high));
   int lLowY       = (int)MathRound(PriceToY(lRate.low));
   int lBodyTopY   = (int)MathRound(PriceToY(MathMax(lRate.open, lRate.close)));
   int lBodyBotY   = (int)MathRound(PriceToY(MathMin(lRate.open, lRate.close)));
   int lBodyLeftX  = lBarX - lBodyWidth / 2;
   int lBodyRightX = lBarX + lBodyWidth / 2;
   int lWickLeftX  = lBarX - (gWickWidthPixels - 1) / 2;
   int lWickRightX = lWickLeftX + gWickWidthPixels - 1;

   uint lBorderArgb = ColorToARGB(lBorderColour, 255);
   gCanvas.FillRectangle(lWickLeftX, lHighY, lWickRightX, lLowY, lBorderArgb);

   if(lIsDoji || lBodyWidth < 3)
     {
      gCanvas.LineHorizontal(lBodyLeftX, lBodyRightX, lBodyTopY, lBorderArgb);
      return;
     }
   gCanvas.FillRectangle(lBodyLeftX, lBodyTopY, lBodyRightX, lBodyBotY, ColorToARGB(lBodyColour, 255));
   gCanvas.Rectangle(lBodyLeftX, lBodyTopY, lBodyRightX, lBodyBotY, lBorderArgb);
  }

//+------------------------------------------------------------------+
//| Draw a candle with its volume gradient, POC, VAH, VAL            |
//+------------------------------------------------------------------+
int DrawProfileCandle(CCandleProfile *lProfile, const int lBarX, const int lBodyWidth, const int lScale)
  {
   int lRowCount = lProfile.RowCount();
   int lBodyLeftX  = lBarX - lBodyWidth / 2;
   int lBodyRightX = lBarX + lBodyWidth / 2;
   int lWickLeftX  = lBarX - (gWickWidthPixels - 1) / 2;
   int lWickRightX = lWickLeftX + gWickWidthPixels - 1;
   if(lRowCount == 0 || lProfile.m_maxVolume <= 0.0)
      return(lBodyRightX);

   color lLowColour  = lProfile.m_isBullish ? gColourBullLow  : gColourBearLow;
   color lHighColour = lProfile.m_isBullish ? gColourBullHigh : gColourBearHigh;

   int lHighY    = (int)MathRound(PriceToY(lProfile.m_candleHigh));
   int lLowY     = (int)MathRound(PriceToY(lProfile.m_candleLow));
   int lBodyTopY = (int)MathRound(PriceToY(MathMax(lProfile.m_candleOpen, lProfile.m_candleClose)));
   int lBodyBotY = (int)MathRound(PriceToY(MathMin(lProfile.m_candleOpen, lProfile.m_candleClose)));

//--- Gradient, one pixel row at a time
   int lFromY = (lHighY < 0) ? 0 : lHighY;
   int lToY   = (lLowY > gCanvas.Height() - 1) ? gCanvas.Height() - 1 : lLowY;
   for(int i = lFromY; i <= lToY; i++)
     {
      int lRowFrom = lProfile.PriceToRow(YToPrice(i + 0.5));
      int lRowTo   = lProfile.PriceToRow(YToPrice(i - 0.5));
      double lPixelVolume = 0.0;
      for(int j = lRowFrom; j <= lRowTo; j++)
         if(lProfile.m_rowVolumes[j] > lPixelVolume)
            lPixelVolume = lProfile.m_rowVolumes[j];

      uint lShade = GetGradientColour(lPixelVolume / lProfile.m_maxVolume, lLowColour, lHighColour);
      if(i >= lBodyTopY && i <= lBodyBotY)
         gCanvas.LineHorizontal(lBodyLeftX, lBodyRightX, i, lShade);
      else
         gCanvas.LineHorizontal(lWickLeftX, lWickRightX, i, lShade);
     }

//--- VAH and VAL: white, gLevelLineHeight pixels high, drawn just inside the value area
   if(gShowValueAreaLevels)
     {
      uint lLevelColour = ColorToARGB(gColourValueAreaLevels, 255);
      int  lVahY = (int)MathRound(PriceToY(lProfile.ValueAreaHighPrice()));
      int  lValY = (int)MathRound(PriceToY(lProfile.ValueAreaLowPrice()));
      DrawLevelLine(lVahY, lVahY + gLevelLineHeight - 1, lLevelColour,
                    lBodyTopY, lBodyBotY, lBodyLeftX, lBodyRightX, lWickLeftX, lWickRightX);
      DrawLevelLine(lValY - gLevelLineHeight + 1, lValY, lLevelColour,
                    lBodyTopY, lBodyBotY, lBodyLeftX, lBodyRightX, lWickLeftX, lWickRightX);
     }

//--- POC line(s): yellow, gPocLineHeight pixels high, drawn last so they stay on top
   uint lPocColour = ColorToARGB(gColourPoc, 255);
   for(int i = 0; i < ArraySize(lProfile.m_pocRows); i++)
     {
      int lPocY    = (int)MathRound(PriceToY(lProfile.RowMiddlePrice(lProfile.m_pocRows[i])));
      int lPocTopY = lPocY - gPocLineHeight / 2;
      DrawLevelLine(lPocTopY, lPocTopY + gPocLineHeight - 1, lPocColour,
                    lBodyTopY, lBodyBotY, lBodyLeftX, lBodyRightX, lWickLeftX, lWickRightX);
     }

//--- Value area line just right of the body, in the gap between candles
   int lRightMostX = lBodyRightX;
   int lGapPixels  = (1 << lScale) - lBodyWidth;
   if(gShowValueAreaLine && lGapPixels >= 3)
     {
      int lLineX = lBodyRightX + 2;
      gCanvas.LineVertical(lLineX, (int)MathRound(PriceToY(lProfile.ValueAreaHighPrice())),
                           (int)MathRound(PriceToY(lProfile.ValueAreaLowPrice())),
                           ColorToARGB(gColourValueArea, 255));
      lRightMostX = lLineX;
     }
   return(lRightMostX);
  }

//+------------------------------------------------------------------+
//| Draw a level line (POC, VAH or VAL) on a candle                  |
//+------------------------------------------------------------------+
void DrawLevelLine(const int lTopY, const int lBottomY, const uint lColour,
                   const int lBodyTopY, const int lBodyBotY,
                   const int lBodyLeftX, const int lBodyRightX,
                   const int lWickLeftX, const int lWickRightX)
  {
   int  lMiddleY  = (lTopY + lBottomY) / 2;
   bool lIsInBody = (lMiddleY >= lBodyTopY && lMiddleY <= lBodyBotY);
   if(lIsInBody || gPocFullWidthInWick)
      gCanvas.FillRectangle(lBodyLeftX, lTopY, lBodyRightX, lBottomY, lColour);
   else
      gCanvas.FillRectangle(lWickLeftX, lTopY, lWickRightX, lBottomY, lColour);
  }

//+------------------------------------------------------------------+
//| Mix the low and high volume colours                              |
//+------------------------------------------------------------------+
uint GetGradientColour(const double lRatio, const color lLowColour, const color lHighColour)
  {
   double lMix = lRatio;
   if(lMix < 0.0)
      lMix = 0.0;
   if(lMix > 1.0)
      lMix = 1.0;

//--- MQL5 colours are stored as 0x00BBGGRR
   uint lLow  = (uint)lLowColour;
   uint lHigh = (uint)lHighColour;
   int lRed   = (int)MathRound((lLow & 0xFF)         + (((int)(lHigh & 0xFF))         - (int)(lLow & 0xFF))         * lMix);
   int lGreen = (int)MathRound(((lLow >> 8) & 0xFF)  + (((int)((lHigh >> 8) & 0xFF))  - (int)((lLow >> 8) & 0xFF))  * lMix);
   int lBlue  = (int)MathRound(((lLow >> 16) & 0xFF) + (((int)((lHigh >> 16) & 0xFF)) - (int)((lLow >> 16) & 0xFF)) * lMix);

   color lMixedColour = (color)(lRed | (lGreen << 8) | (lBlue << 16));
   return(ColorToARGB(lMixedColour, 255));
  }

//+------------------------------------------------------------------+
//| Find the candle under the mouse; redraw if it changed            |
//+------------------------------------------------------------------+
void HandleMouseMove(const int lMouseX, const int lMouseY)
  {
   datetime lHoverTime = 0;
   int lScale = (int)ChartGetInteger(0, CHART_SCALE, 0);

   if(gIsTimeframeSupported && lScale >= gMinChartScale)
     {
      if(lScale > 5)
         lScale = 5;
      int lHalfWidth = gBodyWidths[lScale] / 2 + 3;  // body plus the value area line
      UpdateChartGeometry();
      for(int i = 0; i < gProfiles.Total(); i++)
        {
         CCandleProfile *lProfile = (CCandleProfile *)gProfiles.At(i);
         if(lProfile == NULL || lProfile.m_isEmpty)
            continue;
         int lBarX = 0, lBarY = 0;
         if(!ChartTimePriceToXY(0, 0, lProfile.m_openTime, lProfile.m_candleHigh, lBarX, lBarY))
            continue;
         int lTopY    = (int)MathRound(PriceToY(lProfile.m_candleHigh)) - 1;
         int lBottomY = (int)MathRound(PriceToY(lProfile.m_candleLow)) + 1;
         if(lMouseX >= lBarX - lHalfWidth && lMouseX <= lBarX + lHalfWidth &&
            lMouseY >= lTopY && lMouseY <= lBottomY)
           {
            lHoverTime = lProfile.m_openTime;
            break;
           }
        }
     }

   if(lHoverTime != gHoverOpenTime)
     {
      gHoverOpenTime = lHoverTime;
      RedrawCanvas();
     }
  }

//+------------------------------------------------------------------+
//| Draw the information box of the hovered candle                   |
//+------------------------------------------------------------------+
void DrawTooltip(CCandleProfile *lProfile, const int lCandleRightX)
  {
   string lLines[5];

   lLines[0] = "Time: " + TimeToString(ServerToLocal(lProfile.m_openTime), TIME_DATE | TIME_MINUTES) + " (local time)";
   lLines[1] = "Candle: " + (lProfile.m_isBullish ? "bullish" : "bearish");

   string lPocText  = "";
   int    lPocCount = ArraySize(lProfile.m_pocRows);
   for(int i = 0; i < lPocCount && i < 3; i++)
     {
      if(i > 0)
         lPocText += " / ";
      lPocText += DoubleToString(lProfile.RowMiddlePrice(lProfile.m_pocRows[i]), _Digits);
     }
   if(lPocCount > 3)
      lPocText += " (+" + IntegerToString(lPocCount - 3) + " more)";
   lLines[2] = "POC: " + lPocText;

   lLines[3] = "Volume: " + IntegerToString((long)MathRound(lProfile.m_totalVolume)) + " ticks";

   lLines[4] = "VAH: " + DoubleToString(lProfile.ValueAreaHighPrice(), _Digits) +
               "   VAL: " + DoubleToString(lProfile.ValueAreaLowPrice(), _Digits) +
               "   (" + DoubleToString(gValueAreaPercent, 0) + "%)";

//--- Box size
   int lLineCount  = ArraySize(lLines);
   int lPadding    = 6;
   int lLineHeight = gCanvas.TextHeight("Ag") + 2;
   int lBoxWidth   = 0;
   for(int i = 0; i < lLineCount; i++)
     {
      int lTextWidth = gCanvas.TextWidth(lLines[i]);
      if(lTextWidth > lBoxWidth)
         lBoxWidth = lTextWidth;
     }
   lBoxWidth += 2 * lPadding;
   int lBoxHeight = lLineCount * lLineHeight + 2 * lPadding;

//--- Box position: right of the candle, level with the candle high, kept on screen
   int lBoxX = lCandleRightX + 8;
   int lBoxY = (int)MathRound(PriceToY(lProfile.m_candleHigh));
   if(lBoxX + lBoxWidth > gCanvas.Width() - 1)
      lBoxX = gCanvas.Width() - 1 - lBoxWidth;
   if(lBoxX < 0)
      lBoxX = 0;
   if(lBoxY + lBoxHeight > gCanvas.Height() - 1)
      lBoxY = gCanvas.Height() - 1 - lBoxHeight;
   if(lBoxY < 0)
      lBoxY = 0;

   color lBorderColour = lProfile.m_isBullish ? gColourBullHigh : gColourBearHigh;
   gCanvas.FillRectangle(lBoxX, lBoxY, lBoxX + lBoxWidth, lBoxY + lBoxHeight, ColorToARGB(clrWhite, 240));
   gCanvas.Rectangle(lBoxX, lBoxY, lBoxX + lBoxWidth, lBoxY + lBoxHeight, ColorToARGB(lBorderColour, 255));
   for(int i = 0; i < lLineCount; i++)
      gCanvas.TextOut(lBoxX + lPadding, lBoxY + lPadding + i * lLineHeight, lLines[i], ColorToARGB(clrBlack, 255), TA_LEFT | TA_TOP);
  }

//+------------------------------------------------------------------+
//| Write a short status message in the top-right corner             |
//+------------------------------------------------------------------+
void DrawStatusMessage(const string lMessage)
  {
   gCanvas.TextOut(gCanvas.Width() - 10, 8, lMessage, ColorToARGB(clrGray, 255), TA_RIGHT | TA_TOP);
  }

//+------------------------------------------------------------------+
//| Convert trade server time to the computer's local time           |
//+------------------------------------------------------------------+
datetime ServerToLocal(const datetime lServerTime)
  {
//--- difference between the computer clock and the trade server, rounded to 30 minutes
   long lOffsetSeconds = (long)(TimeLocal() - TimeTradeServer());
   lOffsetSeconds = (long)MathRound(lOffsetSeconds / 1800.0) * 1800;
   return((datetime)(lServerTime + lOffsetSeconds));
  }
//+------------------------------------------------------------------+
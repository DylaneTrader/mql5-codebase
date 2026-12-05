//+------------------------------------------------------------------+
//|                                        Carry_Rollover_Cost.mq5   |
//|                                  Copyright 2026, chimaster (MQL5) |
//|                               https://www.mql5.com/en/users/chimaster |
//+------------------------------------------------------------------+
#property copyright   "chimaster"
#property link        "https://www.mql5.com/en/users/chimaster"
#property version     "1.01"
#property description "For every open position: the swap your terminal has already recorded, and the charge your symbol's swap specification implies for the next rollover."
#property description "The triple-swap weekday is read from the symbol, and the weekday and the factor used are printed beside the cells they produced."
#property description "A figure that cannot be computed shows a dash and the reason, never a zero."
#property indicator_chart_window
#property indicator_plots 0

//--- Self-contained for the CodeBase entry: the two headers the source
//--- included, Common.mqh and Brand.mqh, both version 1.00, are inlined
//--- below in the order it included them.
//+------------------------------------------------------------------+
//| Include/chimaster/Common.mqh v1.00, lines 1-138                    |
//| Lines 6-8 are its three property lines, removed here; this         |
//| header has no include guard. Every other line is byte for byte.    |
//+------------------------------------------------------------------+
//+------------------------------------------------------------------+
//|                                                       Common.mqh |
//|                                  Copyright 2026, chimaster (MQL5) |
//|                               https://www.mql5.com/en/users/chimaster |
//+------------------------------------------------------------------+

//--- Brand prefix for all graphical objects and chart comments
#define BRAND_PREFIX       "chimaster_"
#define BRAND_NAME         "chimaster"
#define BRAND_URL          "https://www.mql5.com/en/users/chimaster"

//--- Session Enums
enum ENUM_ICT_SESSION
{
   SESSION_ASIA,          // Asian Range (00:00 - 08:00 GMT)
   SESSION_LONDON_KZ,     // London Open Killzone (06:00 - 09:00 GMT)
   SESSION_NY_KZ,         // New York Open Killzone (11:00 - 14:00 GMT)
   SESSION_LONDON_CLOSE,  // London Close Killzone (15:00 - 17:00 GMT)
   SESSION_CUSTOM         // Custom User Defined
};

//--- Risk Calculation Modes
enum ENUM_RISK_MODE
{
   RISK_PERCENT_BALANCE,  // Percentage of Balance (% Risk)
   RISK_PERCENT_EQUITY,   // Percentage of Equity (% Risk)
   RISK_FIXED_AMOUNT,     // Fixed Money Amount ($ Risk)
   RISK_FIXED_LOT         // Fixed Lot Size
};

//+------------------------------------------------------------------+
//| Helper Class: Common Utility Functions                           |
//+------------------------------------------------------------------+
class CCommonUtils
{
public:
   //--- Normalize volume according to symbol specification
   static double NormalizeLots(const string symbol, double volume)
   {
      double minLot  = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MIN);
      double maxLot  = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MAX);
      double stepLot = SymbolInfoDouble(symbol, SYMBOL_VOLUME_STEP);

      if(stepLot <= 0.0) return volume;

      // Round down to closest lot step
      double normalized = MathFloor(volume / stepLot) * stepLot;

      if(normalized < minLot) normalized = minLot;
      if(normalized > maxLot) normalized = maxLot;

      // The number of decimals comes from the symbol's own step, so a step
      // of 0.001 keeps three decimals instead of being rounded to whole lots
      int digits = VolumeStepDigits(stepLot);

      double result = NormalizeDouble(normalized, digits);

      // The broker's minimum volume is never rounded away: a symbol whose
      // minimum is 0.001 must not be handed a size of zero
      if(result < minLot) result = minLot;

      return result;
   }

   //--- Decimal places the symbol's volume step is written with
   //
   // Derived from the step itself, so every step is handled: 0.001 gives
   // three decimals, 0.01 gives two, 0.1 gives one and 1 gives none.
   static int VolumeStepDigits(const double stepLot)
   {
      if(stepLot <= 0.0) return(0);

      int digits = 0;
      double scaled = stepLot;
      while(digits < 8 && MathAbs(scaled - MathRound(scaled)) > 1e-12)
      {
         scaled *= 10.0;
         digits++;
      }
      return(digits);
   }

   //--- Normalize price to symbol digits and tick size
   static double NormalizePrice(const string symbol, double price)
   {
      double tickSize = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_SIZE);
      int digits = (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS);

      if(tickSize > 0.0)
      {
         return NormalizeDouble(MathRound(price / tickSize) * tickSize, digits);
      }
      return NormalizeDouble(price, digits);
   }

   //--- Translate MQL5 trade result return codes to human readable text
   static string RetcodeDescription(const uint retcode)
   {
      switch(retcode)
      {
         case 10004: return "Requote";
         case 10006: return "Request rejected";
         case 10007: return "Request canceled by trader";
         case 10008: return "Order placed successfully";
         case 10009: return "Request executed successfully";
         case 10010: return "Request executed partially";
         case 10011: return "Request processing error";
         case 10012: return "Request timed out";
         case 10013: return "Invalid request";
         case 10014: return "Invalid volume";
         case 10015: return "Invalid price";
         case 10016: return "Invalid stops (SL/TP)";
         case 10017: return "Trade is disabled";
         case 10018: return "Market is closed";
         case 10019: return "Not enough money to complete request";
         case 10020: return "Prices changed";
         case 10021: return "No quotes to process request";
         case 10022: return "Invalid order expiration date";
         case 10023: return "Order state changed";
         case 10024: return "Too frequent requests";
         case 10025: return "No changes in request";
         case 10026: return "Autotrading disabled by client terminal";
         case 10027: return "Autotrading disabled by server";
         case 10028: return "Request locked for processing";
         case 10029: return "Order or position frozen";
         case 10030: return "Unsupported filling mode";
         case 10031: return "No connection with trade server";
         case 10032: return "Operation allowed only for live accounts";
         case 10033: return "Maximum allowed pending orders reached";
         case 10034: return "Volume limit reached for symbol";
         default:    return StringFormat("Unknown code (%u)", retcode);
      }
   }
};
//+------------------------------------------------------------------+
//+------------------------------------------------------------------+
//| Include/chimaster/Brand.mqh v1.00, lines 1-100                     |
//| Lines 17-19 are its three property lines, and lines 21, 22         |
//| and 99 its include guard, removed here. Every other line is        |
//| byte for byte.                                                     |
//+------------------------------------------------------------------+
//+------------------------------------------------------------------+
//|                                                        Brand.mqh |
//|                                  Copyright 2026, chimaster (MQL5) |
//|                               https://www.mql5.com/en/users/chimaster |
//+------------------------------------------------------------------+
//| One palette, one grid and one screen scale for every chimaster    |
//| surface: the chart panel, the gallery and the icon read the same  |
//| numbers. The brand system is Docs/Assets/BRAND.md, which audits   |
//| this file token by token in its section 9. The geometry that uses |
//| the metrics is Docs/WORK/203338_V12_UI_BRIEF_2026-10-24.md        |
//| section 3.                                                        |
//|                                                                   |
//| This header includes nothing and defines no global state, so any  |
//| product may include it. It does not redefine BRAND_PREFIX,        |
//| BRAND_NAME or BRAND_URL: those live in Common.mqh.                |
//+------------------------------------------------------------------+


//--- Surfaces
#define CM_BG_PANEL      C'20,23,28'      // #14171C  the panel body
#define CM_BG_HEADER     C'27,31,38'      // #1B1F26  the header band
#define CM_BG_RULE       C'42,47,56'      // #2A2F38  the hairline under the header
#define CM_BG_FIELD      C'34,38,46'      // #22262E  a text field's fill
#define CM_BG_BUTTON     C'43,49,59'      // #2B313B  a quiet button's fill
#define CM_BORDER        C'58,65,76'      // #3A414C  the panel and field edge

//--- Text
#define CM_TEXT_HI       C'230,234,240'   // #E6EAF0  the title and a value
#define CM_TEXT          C'194,201,212'   // #C2C9D4  a row's main text
#define CM_TEXT_DIM      C'135,145,160'   // #8791A0  a hint or a label
#define CM_TEXT_OFF      C'92,100,112'    // #5C6470  a disabled button

//--- Meaning
#define CM_ACCENT        C'242,163,60'    // #F2A33C  the brand accent, a warning
#define CM_BUY           C'46,189,133'    // #2EBD85  the buy side, a success
#define CM_SELL          C'229,84,75'     // #E5544B  the sell side only
#define CM_CHART_BG      C'19,23,34'      // #131722  gallery and icon only

//--- The three semantic roles a panel uses instead of a colour name
#define CM_OK            CM_BUY           // good: an order placed, a stop moved
#define CM_WARN          CM_ACCENT        // warn: a refusal or a blocked state
#define CM_ERROR         CM_ACCENT        // error is the accent and never
                                          // CM_SELL: a red sell button must
                                          // not read as an error

//--- Metrics. The grid is 4 logical pixels; CM_FIELD_H is 22 and is the
//--- one value off it, because the fixed geometry puts a 22-px field in
//--- a 24-px row (build brief, section 3).
#define CM_GRID          4      // the spacing unit
#define CM_PAD           12     // the panel's inner padding
#define CM_ROW           20     // one preview, position or status line
#define CM_FIELD_H       22     // a text field's height
#define CM_BTN_H         32     // the two entry buttons
#define CM_BTN_H_SMALL   28     // a management button
#define CM_FONT_TITLE    10     // the title and the entry buttons, points
#define CM_FONT_BODY     8      // a row, a label or a button, points
#define CM_FONT_SMALL    8      // a hint and the status line: the same size
                                 // as the body, kept as a role of its own
#define CM_PANEL_W       344    // the panel width at 96 DPI, logical pixels
#define CM_PANEL_H       424    // the panel height at 96 DPI, logical pixels
#define CM_HEADER_H      44     // the header band, and the collapsed height

//+------------------------------------------------------------------+
//| Brand metrics: the one place where the screen scale lives         |
//+------------------------------------------------------------------+
class CBrand
{
public:
   //--- The screen scale. 96 DPI is 1.0, the range is clamped to
   //--- [1.0, 3.0], and a DPI the terminal does not report counts as 96.
   static double Scale()
   {
      long dpi = TerminalInfoInteger(TERMINAL_SCREEN_DPI);
      if(dpi <= 0) dpi = 96;

      double scale = (double)dpi / 96.0;
      if(scale < 1.0) scale = 1.0;
      if(scale > 3.0) scale = 3.0;
      return(scale);
   }

   //--- A logical length in device pixels. A font size must NOT go
   //--- through this call: OBJPROP_FONTSIZE is in points, and the terminal
   //--- already draws a point at the screen's DPI, so Px() would scale it a
   //--- second time. Measured 2026-11-16 at 144 dpi: Px(8) = 12 drew
   //--- 12-point text where 8 points was meant. Pass the CM_FONT_* values
   //--- as they are; offsets, sizes and row pitches stay on Px().
   static int Px(const int logical)
   {
      return((int)MathRound((double)logical * Scale()));
   }
};

//+------------------------------------------------------------------+
//+------------------------------------------------------------------+
//| Carry_Rollover_Cost.mq5 lines 17-1757: the indicator's own         |
//| program, byte for byte. Its two include lines, 15 and 16, are      |
//| the ones inlined above; nothing else of the source is missing.     |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| INERTNESS - at the shipped default this file reads properties and |
//| draws labels. Each guard below is provable by reading the code,    |
//| not by trusting this comment (RULES.md 10.5, MECHANICS.md 4.3):    |
//|                                                                   |
//|  1. No trade call exists anywhere: there is no order function, no  |
//|     trade class and no trade header in this file. The indicator    |
//|     type makes the property structural, not a promise.             |
//|  2. No deal history: the file cannot say anything about a closed   |
//|     trade because it never asks for one.                           |
//|  3. No file, no terminal global variable, no network, no DLL: the  |
//|     only sink in the file is a chart object.                       |
//|  4. No bar series and no indicator handle: OnCalculate measures    |
//|     the delivered arrays, never reads a price, and returns         |
//|     rates_total without computing a bar.                           |
//|  5. No message leaves the terminal: no alert, no push, no sound,   |
//|     no e-mail. The only Print() calls are the input clamp notices, |
//|     which go to the Experts log and nowhere else.                  |
//|  6. Every symbol read is a getter on a name already known; the     |
//|     file never selects a symbol and never writes a chart property. |
//|  7. The object namespace is exclusive: every created name starts   |
//|     chimaster_crc_, and OnDeinit deletes that prefix only.         |
//|  8. At the shipped default the timer draws once a second and the   |
//|     OnCalculate throttle can only reduce that rate, never raise it.|
//|  9. There is no chart-event handler and no control object, so       |
//|     nothing on the panel can be clicked, typed into or dragged.    |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| WHAT THE TABLE IS                                                 |
//|                                                                   |
//| A table, not a card: one column per quantity, one row per open     |
//| position. Rows, top to bottom:                                     |
//|                                                                   |
//|   H1  title and the chart symbol                                   |
//|   H2  server stamp, deposit currency, triple day, tonight's factor |
//|   H3  the swap mode, in MetaQuotes' own words                      |
//|   H4  the column header                                            |
//|   P1  preview, long side of the chart symbol                       |
//|   P2  preview, short side of the chart symbol                      |
//|   R*  one row per open position, sorted by symbol then ticket      |
//|   R0  NO OPEN POSITIONS, only when the account holds none          |
//|   F1  what the horizon is                                          |
//|   F2  +N MORE POSITIONS, only when the row cap was hit             |
//|                                                                   |
//| The columns are SYMBOL, SIDE, VOL, SWAP SO FAR, TONIGHT, NORMAL,   |
//| NIGHTS, HORIZON. The left two grow right from their left edge;     |
//| the six money and count columns grow left from their right edge,   |
//| so a column stays aligned whatever font the terminal resolves.     |
//|                                                                   |
//| A figure that cannot be computed is a dash, and the reason is      |
//| printed once, in the HORIZON cell. Never a zero for an unknown.    |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| The cell kinds. A cell carries one of the seven forms of the      |
//| build specification's section 3.4, and the kind is what the        |
//| horizon and the multiplier branches read.                          |
//+------------------------------------------------------------------+
enum ENUM_CRC_CELL_KIND
{
   CRC_CELL_EXACT,   // computed from published values, deposit currency
   CRC_CELL_EST,     // one of our assumptions is inside the number
   CRC_CELL_RAW,     // a rate in a currency that is not the deposit one
   CRC_CELL_MODE,    // a mode with no money amount at all
   CRC_CELL_NONE     // unknown; the refusal says why
};

//+------------------------------------------------------------------+
//| One symbol's specification, read once per run of equal symbols.   |
//+------------------------------------------------------------------+
struct CrcSwapSpec
{
   bool                  spec_ok;      // all four swap reads returned true
   ENUM_SYMBOL_SWAP_MODE mode;
   double                swap_long;    // signed points, or a rate, or a currency amount
   double                swap_short;
   int                   triple_wd;    // 0..6, or -1 when the read failed
   double                point;
   double                tick_size;
   double                tick_value;
   double                contract;
   string                ccy_base;
   string                ccy_margin;
   bool                  ccy_base_ok;    // SYMBOL_CURRENCY_BASE read with its flag
   bool                  ccy_margin_ok;  // SYMBOL_CURRENCY_MARGIN read with its flag
   double                bid;
   double                ask;
   bool                  spread_ok;    // SYMBOL_SPREAD read with its return flag
   int                   spread;       // integer points

   void Clear()
   {
      spec_ok    = false;
      mode       = SYMBOL_SWAP_MODE_DISABLED;
      swap_long  = 0.0;
      swap_short = 0.0;
      triple_wd  = -1;
      point      = 0.0;
      tick_size  = 0.0;
      tick_value = 0.0;
      contract   = 0.0;
      ccy_base   = "";
      ccy_margin = "";
      ccy_base_ok = false;
      ccy_margin_ok = false;
      bid        = 0.0;
      ask        = 0.0;
      spread_ok  = false;
      spread     = 0;
   }
};

//+------------------------------------------------------------------+
//| One cell's worth of a night's charge.                             |
//|                                                                   |
//| head + body + suffix is the text the cell shows; the parts exist   |
//| because the multiplier has to rebuild the text around a rounded    |
//| number ("-9.45 EST x3", not "-9.45 x3 EST"). value is the          |
//| UNROUNDED night in the deposit currency, and has_value is false    |
//| for a mode that has no money amount at all.                        |
//+------------------------------------------------------------------+
struct CrcCell
{
   string            head;       // "" or "RAW " or "-3.2%/yr "
   string            body;       // the number as printed
   string            suffix;     // "" or " EST"
   string            text;       // the whole cell
   double            value;      // unrounded money per night, deposit currency
   bool              has_value;  // false when the mode has no money amount
   ENUM_CRC_CELL_KIND kind;
   string            refusal;    // "" or the reason the cell shows a dash

   void Clear()
   {
      head      = "";
      body      = "-";
      suffix    = "";
      text      = "-";
      value     = 0.0;
      has_value = false;
      kind      = CRC_CELL_NONE;
      refusal   = "";
   }
};

//+------------------------------------------------------------------+
//| Inputs - eleven, all English, grouped, each with a human comment. |
//+------------------------------------------------------------------+
input group "=== Refresh ==="
input int                InpRefreshMs        = 1000;              // Redraw interval, milliseconds (200-5000)

input group "=== Swap schedule ==="
input int                InpTripleMultiplier = 3;                 // Triple-swap factor (1-5, 1 disables it)
input int                InpDayCount         = 360;               // Interest day count (360 or 365)
input double             InpRoundTurnCost    = 0.0;               // Commission per volume unit, both sides (0-100000)

input group "=== Rows and preview ==="
input double             InpPreviewVolume    = 0.10;              // Example volume for the two preview rows (0.01-10000)
input int                InpMaxRows          = 8;                 // Position rows drawn (1-20)
input bool               InpShowPreview      = true;              // Show the two preview rows

input group "=== Placement ==="
input ENUM_BASE_CORNER   InpCorner           = CORNER_RIGHT_LOWER; // Screen corner
input int                InpInsetX           = 10;                // Inset from the side edge, pixels (0-2000)
input int                InpInsetY           = 10;                // Inset from the top or bottom edge, pixels (0-2000)
input int                InpFontSize         = 8;                 // Font size, logical points (6-12)

//+------------------------------------------------------------------+
//| Module state. These are file-scope variables of this program, not |
//| terminal global variables: nothing is stored, nothing is shared   |
//| between charts and nothing survives the chart.                    |
//+------------------------------------------------------------------+
int               g_refreshMs     = 1000;
int               g_tripleMult    = 3;
int               g_dayCount      = 360;
double            g_roundTurnCost = 0.0;
double            g_previewVolume = 0.10;
int               g_maxRows       = 8;
ENUM_BASE_CORNER  g_corner        = CORNER_RIGHT_LOWER;
int               g_insetX        = 10;
int               g_insetY        = 10;
int               g_fontSize      = 8;
bool              g_showPreview   = true;

ulong             g_lastDrawMs    = 0;   // the OnCalculate throttle's clock

int               g_chartW        = 0;
int               g_chartH        = 0;
int               g_panelLeft     = 0;
int               g_panelTop      = 0;
int               g_panelW        = 0;
int               g_panelH        = 0;

//--- The object prefix. Every name this file creates starts with it, and
//--- OnDeinit deletes that same literal, so no other product's object can
//--- be touched and none of ours is left behind.
const string CRC_PREFIX = "chimaster_crc_";

//--- The column grid. Each number is that column's width in logical pixels
//--- at FONT_REF points, measured with Segoe UI at 96 DPI through
//--- System.Drawing's GenericTypographic, plus an 8-px gutter and rounded
//--- up. The grid is scaled by InpFontSize / FONT_REF when the table is
//--- drawn, so the same strings fit at 6 and at 12 points as well as at 8:
//---   SYMBOL   116 = "PREVIEW XAUUSD.raw"                     105.6 + 8
//---   SIDE      32 = "SELL"                                    21.1 + 8
//---   VOL       52 = "10000.00"                                42.6 + 8
//---   SWAP      76 = "SWAP SO FAR"                             66.5 + 8
//---   TONIGHT  110 = "-3.2%/yr -0.94 EST x3"                   99.7 + 8
//---   NORMAL    96 = "-3.2%/yr -0.94 EST"                      86.2 + 8
//---   NIGHTS    46 = "NIGHTS"                                  37.0 + 8
//---   HORIZON  252 = "ROUND TURN UNKNOWN - SPREAD UNREADABLE" 241.4 + 8
const int  COL_COUNT   = 8;
const int  FONT_REF    = 8;
int        COL_W[8]    = { 116, 32, 52, 76, 110, 96, 46, 252 };
bool       COL_RIGHT[8] = { false, false, true, true, true, true, true, true };

//--- Where each column is anchored, in logical pixels from the panel's left
//--- edge at the current font size. Filled by LayoutColumns().
int        g_colX[8];

//--- The panel's vertical geometry: 24 + 16 * rows logical pixels, the top
//--- padding of the first row, and the side padding of the column layout.
const int  ROW_H_LOGICAL    = 16;
const int  PAD_TOP_LOGICAL  = 12;
const int  PAD_SPARE        = 24;
const int  PAD_SIDE_LOGICAL = 12;

//--- Rows the panel can ever draw: 4 header + 2 preview + 20 positions +
//--- 1 "no positions" + 2 footer. Used only to retire labels a shorter
//--- table no longer needs.
const int  MAX_TABLE_ROWS  = 32;

//--- MetaQuotes' own weekday names. The header prints the first three
//--- letters, upper case, of the day the symbol publishes; nothing in this
//--- file assumes which day that is.
string DAY_NAMES[7] =
  {
   "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"
  };

//+------------------------------------------------------------------+
//| Custom indicator initialization function                          |
//+------------------------------------------------------------------+
int OnInit()
{
   ValidateInputs();

   EventSetMillisecondTimer(g_refreshMs);

   DrawTable();

   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                        |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   EventKillTimer();

   ObjectsDeleteAll(0, "chimaster_crc_");

   ChartRedraw();

   //--- Every object goes whatever the reason is, so the reason itself
   //--- decides nothing here; the parameter is the platform's signature.
}

//+------------------------------------------------------------------+
//| Timer: one redraw per InpRefreshMs.                               |
//+------------------------------------------------------------------+
void OnTimer()
{
   //--- The timer and OnCalculate share one clock, so a tick that has just
   //--- drawn is not drawn again by the timer (N6).
   if(GetTickCount64() - g_lastDrawMs < (ulong)g_refreshMs)
      return;

   DrawTable();
}

//+------------------------------------------------------------------+
//| Custom indicator iteration function                               |
//|                                                                   |
//| The panel is a table of properties, so no price array is read as   |
//| data. The ten parameters of the platform signature are still all    |
//| consumed: the two counters and the eight arrays are measured here   |
//| only to know whether the terminal has built its series yet, and     |
//| the throttle below is what limits the redraw rate.                  |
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
   const int series_size = ArraySize(time);

   const bool series_ready = (rates_total > 0 &&
                              series_size == rates_total &&
                              ArraySize(open) == series_size &&
                              ArraySize(high) == series_size &&
                              ArraySize(low) == series_size &&
                              ArraySize(close) == series_size &&
                              ArraySize(tick_volume) == series_size &&
                              ArraySize(volume) == series_size &&
                              ArraySize(spread) == series_size);

   if(!series_ready)
      return(rates_total);

   //--- prev_calculated is zero only on the first calculation, which draws
   //--- at once; afterwards a tick burst gives one redraw per interval.
   const ulong now_ms = GetTickCount64();

   if(prev_calculated != 0 && now_ms - g_lastDrawMs < (ulong)g_refreshMs)
      return(rates_total);

   DrawTable();

   return(rates_total);
}

//+------------------------------------------------------------------+
//| Input validation.                                                 |
//|                                                                   |
//| There is no init refusal: an indicator that refuses to load leaves |
//| a blank chart and no explanation, and every one of these inputs    |
//| has a safe fallback. Each coercion prints exactly one line naming  |
//| the input, the value given and the value used.                     |
//+------------------------------------------------------------------+
void ValidateInputs()
{
   g_refreshMs     = ClampInt("InpRefreshMs", InpRefreshMs, 200, 5000);
   g_tripleMult    = ClampInt("InpTripleMultiplier", InpTripleMultiplier, 1, 5);
   g_maxRows       = ClampInt("InpMaxRows", InpMaxRows, 1, 20);
   g_insetX        = ClampInt("InpInsetX", InpInsetX, 0, 2000);
   g_insetY        = ClampInt("InpInsetY", InpInsetY, 0, 2000);
   g_fontSize      = ClampInt("InpFontSize", InpFontSize, 6, 12);

   g_roundTurnCost = ClampDouble("InpRoundTurnCost", InpRoundTurnCost, 0.0, 100000.0);
   g_previewVolume = ClampDouble("InpPreviewVolume", InpPreviewVolume, 0.01, 10000.0);

   g_showPreview   = InpShowPreview;

   //--- The day count is a choice between two conventions, not a range:
   //--- anything else becomes 360, which is the money-market default.
   g_dayCount = InpDayCount;
   if(g_dayCount != 360 && g_dayCount != 365)
   {
      PrintFormat("Carry_Rollover_Cost: InpDayCount=%d is neither 360 nor 365; using 360",
                  InpDayCount);
      g_dayCount = 360;
   }

   //--- An invalid corner is the only layout value that is not a number, so
   //--- it falls back to the shipped default rather than being clamped.
   g_corner = InpCorner;
   const int corner_value = (int)InpCorner;
   if(corner_value < 0 || corner_value > 3)
   {
      PrintFormat("Carry_Rollover_Cost: InpCorner=%d is not a screen corner; using CORNER_RIGHT_LOWER",
                  corner_value);
      g_corner = CORNER_RIGHT_LOWER;
   }
}

//+------------------------------------------------------------------+
//| Clamp an integer input and print the one line that says so.       |
//+------------------------------------------------------------------+
int ClampInt(const string name, const int given, const int lo, const int hi)
{
   if(given >= lo && given <= hi)
      return(given);

   int used = given;
   if(used < lo)
      used = lo;
   if(used > hi)
      used = hi;

   PrintFormat("Carry_Rollover_Cost: %s=%d is outside %d-%d; using %d",
               name, given, lo, hi, used);

   return(used);
}

//+------------------------------------------------------------------+
//| Clamp a double input and print the one line that says so.         |
//+------------------------------------------------------------------+
double ClampDouble(const string name, const double given, const double lo,
                   const double hi)
{
   if(given >= lo && given <= hi)
      return(given);

   double used = given;
   if(used < lo)
      used = lo;
   if(used > hi)
      used = hi;

   PrintFormat("Carry_Rollover_Cost: %s=%.4f is outside %.4f-%.4f; using %.4f",
               name, given, lo, hi, used);

   return(used);
}

//+------------------------------------------------------------------+
//| Display of a money amount in the deposit currency.                |
//|                                                                   |
//| 0.00 only for an exact zero; a nonzero value below half a cent is  |
//| <0.01 or >-0.01; everything else is two decimals, rounded half     |
//| away from zero by NormalizeDouble. The last line cannot print      |
//| -0.00: it is reached only when |x| >= 0.005, so |normalised| is at |
//| least 0.01, and a value that rounds to zero took the branch above. |
//+------------------------------------------------------------------+
void DispMoney(const double x, string &text)
{
   if(x == 0.0)
   {
      text = "0.00";
      return;
   }

   if(MathAbs(x) < 0.005)
   {
      if(x > 0.0)
         text = "<0.01";
      else
         text = ">-0.01";
      return;
   }

   const double normalised = NormalizeDouble(x, 2);
   text = DoubleToString(normalised, 2);
}

//+------------------------------------------------------------------+
//| A raw rate as the shortest decimal that needs no exponent:        |
//| -3.15, -0.4, 0, 0.36. Trailing zeros and a trailing dot go.        |
//|                                                                   |
//| Eight decimals is more than any published swap rate needs. A       |
//| nonzero value that would print as zero at eight decimals is        |
//| retried at twelve, so the floor is 5e-13 rather than 5e-9; a rate  |
//| below that still prints as 0, which no published rate is.          |
//+------------------------------------------------------------------+
string ShortNumber(const double x)
{
   string s = TrimZeros(DoubleToString(x, 8));

   if(x != 0.0 && (s == "0" || s == "-0"))
      s = TrimZeros(StringFormat("%.12f", x));

   return(s);
}

//+------------------------------------------------------------------+
//| Strip trailing zeros, then a trailing dot, from a decimal string. |
//+------------------------------------------------------------------+
string TrimZeros(const string src)
{
   string s = src;
   const int dot = StringFind(s, ".");

   if(dot >= 0)
   {
      int len = StringLen(s);
      while(len > dot + 1 && StringGetCharacter(s, len - 1) == '0')
      {
         s = StringSubstr(s, 0, len - 1);
         len = StringLen(s);
      }
      if(StringLen(s) > 0 && StringGetCharacter(s, StringLen(s) - 1) == '.')
         s = StringSubstr(s, 0, StringLen(s) - 1);
   }

   if(s == "-0")
      s = "0";

   return(s);
}

//+------------------------------------------------------------------+
//| A volume as the trader types it: two decimals when the value is    |
//| exact at two, the shortest decimal otherwise, so a 0.001-step      |
//| instrument can never show a volume of 0.00.                        |
//+------------------------------------------------------------------+
string VolumeText(const double v)
{
   if(v == NormalizeDouble(v, 2))
      return(DoubleToString(v, 2));

   return(ShortNumber(v));
}

//+------------------------------------------------------------------+
//| A state or reason string, cut at 48 characters with a trailing ..  |
//| so it can never push a cell past its column.                       |
//+------------------------------------------------------------------+
string Reason(const string s)
{
   if(StringLen(s) <= 48)
      return(s);

   return(StringSubstr(s, 0, 48) + "..");
}

//+------------------------------------------------------------------+
//| The swap mode in MetaQuotes' own words. A mode this build does not |
//| know prints a dash: no name is invented for an unknown.            |
//+------------------------------------------------------------------+
string ModeText(const ENUM_SYMBOL_SWAP_MODE mode)
{
   switch(mode)
   {
      case SYMBOL_SWAP_MODE_DISABLED:
         return("No swaps");
      case SYMBOL_SWAP_MODE_POINTS:
         return("Swaps are calculated in points");
      case SYMBOL_SWAP_MODE_CURRENCY_SYMBOL:
         return("Swaps are calculated in base currency");
      case SYMBOL_SWAP_MODE_CURRENCY_MARGIN:
         return("Swaps are calculated in margin currency");
      case SYMBOL_SWAP_MODE_CURRENCY_DEPOSIT:
         return("Swaps are calculated in deposit currency");
      case SYMBOL_SWAP_MODE_INTEREST_CURRENT:
         return("Swaps are calculated as annual interest using the current price");
      case SYMBOL_SWAP_MODE_INTEREST_OPEN:
         return("Swaps are calculated as annual interest using the open price");
      case SYMBOL_SWAP_MODE_REOPEN_CURRENT:
         return("Swaps are charged by reopening positions at the close price");
      case SYMBOL_SWAP_MODE_REOPEN_BID:
         return("Swaps are charged by reopening positions at the Bid price");
   }

   return("-");
}

//+------------------------------------------------------------------+
//| The three-letter form of a weekday: SUN to SAT, or a dash when the |
//| symbol did not publish one.                                        |
//+------------------------------------------------------------------+
string DayAbbrev(const int w)
{
   if(w < 0 || w > 6)
      return("-");

   string head = StringSubstr(DAY_NAMES[w], 0, 3);
   StringToUpper(head);

   return(head);
}

//+------------------------------------------------------------------+
//| Read one symbol's swap specification, its money scale, its two     |
//| currencies, its quote and its spread.                              |
//|                                                                   |
//| The four swap properties are read with their return flags: any one |
//| of them failing makes the whole specification unreadable, and every |
//| cell of every row on that symbol then refuses. That is the whole    |
//| point of the product - a rate that could not be read is not a zero. |
//+------------------------------------------------------------------+
void LoadSpec(const string symbol, CrcSwapSpec &s)
{
   s.Clear();

   bool ok = true;
   long iv = 0;
   double dv = 0.0;

   if(SymbolInfoInteger(symbol, SYMBOL_SWAP_MODE, iv))
      s.mode = (ENUM_SYMBOL_SWAP_MODE)iv;
   else
      ok = false;

   if(SymbolInfoDouble(symbol, SYMBOL_SWAP_LONG, dv))
      s.swap_long = dv;
   else
      ok = false;

   if(SymbolInfoDouble(symbol, SYMBOL_SWAP_SHORT, dv))
      s.swap_short = dv;
   else
      ok = false;

   iv = -1;
   if(SymbolInfoInteger(symbol, SYMBOL_SWAP_ROLLOVER3DAYS, iv))
   {
      //--- The property is the broker's triple-swap weekday, cast to the
      //--- day enumeration. It is never compared with a fixed day: the
      //--- test is "today equals the day this symbol published".
      const ENUM_DAY_OF_WEEK wd = (ENUM_DAY_OF_WEEK)iv;
      s.triple_wd = (int)wd;
   }
   else
   {
      //--- A failed read leaves the DAY unknown, not the specification: the
      //--- charge is still computed from the mode and the rate, and only the
      //--- multiplier is withheld - the header prints TRIPLE - and no cell
      //--- carries a suffix (Formula B, state row 16, harness case B7).
      s.triple_wd = -1;
   }

   s.spec_ok = ok;

   //--- The money scale. A zero is treated as unreadable by every formula
   //--- that needs it, so no value is invented for a missing one.
   s.point      = SymbolInfoDouble(symbol, SYMBOL_POINT);
   s.tick_size  = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_SIZE);
   s.tick_value = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_VALUE);
   s.contract   = SymbolInfoDouble(symbol, SYMBOL_TRADE_CONTRACT_SIZE);

   //--- The currency a raw cell names, and the deposit currency it is
   //--- compared with. No rate is read to convert between them.
   //--- S1: both are read with their return flags. A failed read leaves an
   //--- empty string, and an empty currency must never be compared with the
   //--- deposit currency or printed as the unit of a raw rate.
   s.ccy_base_ok   = SymbolInfoString(symbol, SYMBOL_CURRENCY_BASE, s.ccy_base);
   s.ccy_margin_ok = SymbolInfoString(symbol, SYMBOL_CURRENCY_MARGIN, s.ccy_margin);

   //--- The quote an interest-at-the-current-price mode needs, and the
   //--- spread the round turn needs. A zero quote refuses with NO PRICE;
   //--- a failed spread read refuses only the horizon.
   s.bid = SymbolInfoDouble(symbol, SYMBOL_BID);
   s.ask = SymbolInfoDouble(symbol, SYMBOL_ASK);

   long sp = 0;
   if(SymbolInfoInteger(symbol, SYMBOL_SPREAD, sp))
   {
      s.spread_ok = true;
      s.spread    = (int)sp;
   }
   else
   {
      s.spread_ok = false;
      s.spread    = 0;
   }
}

//+------------------------------------------------------------------+
//| Formula A, and the seven cell forms built on it.                  |
//|                                                                   |
//| The order of operations in the points branch is pinned: distance,  |
//| then the tick count, then the money, then the volume, with no      |
//| normalisation in between. A tick wider than the point is handled   |
//| by the division itself, not by a special case.                     |
//|                                                                   |
//| Every refusal is a string; no branch returns a zero for an         |
//| unreadable property.                                               |
//+------------------------------------------------------------------+
void Charge(const CrcSwapSpec &s, const bool is_buy, const double volume,
            const int basis, const string account_ccy,
            const double open_price, const double quote, CrcCell &c)
{
   c.Clear();

   if(!s.spec_ok)
   {
      c.refusal = "SWAP SPEC UNREADABLE";
      return;
   }

   double rate = s.swap_short;
   if(is_buy)
      rate = s.swap_long;

   //--- Swaps disabled: the specification says zero, so the cell says zero.
   if(s.mode == SYMBOL_SWAP_MODE_DISABLED)
   {
      c.head      = "";
      c.body      = "0.00";
      c.suffix    = "";
      c.text      = "0.00";
      c.value     = 0.0;
      c.has_value = true;
      c.kind      = CRC_CELL_EXACT;
      return;
   }

   //--- Points: the one form the horizon is built on, because the tick
   //--- value already converts to the deposit currency.
   if(s.mode == SYMBOL_SWAP_MODE_POINTS)
   {
      if(s.point <= 0.0 || s.tick_size <= 0.0 || s.tick_value <= 0.0)
      {
         c.refusal = "MONEY SCALE UNREADABLE";
         return;
      }
      if(volume <= 0.0)
      {
         c.refusal = "VOLUME ZERO";
         return;
      }

      const double ticks = rate * s.point / s.tick_size;
      const double v     = ticks * s.tick_value * volume;

      string body = "";
      DispMoney(v, body);

      c.head      = "";
      c.body      = body;
      c.suffix    = "";
      c.text      = body;
      c.value     = v;
      c.has_value = true;
      c.kind      = CRC_CELL_EXACT;
      return;
   }

   //--- A currency mode: converted only when its own currency is the
   //--- deposit currency, otherwise shown raw with the currency it is in.
   if(s.mode == SYMBOL_SWAP_MODE_CURRENCY_SYMBOL ||
      s.mode == SYMBOL_SWAP_MODE_CURRENCY_MARGIN ||
      s.mode == SYMBOL_SWAP_MODE_CURRENCY_DEPOSIT)
   {
      string ccy = account_ccy;
      if(s.mode == SYMBOL_SWAP_MODE_CURRENCY_SYMBOL)
         ccy = s.ccy_base;
      if(s.mode == SYMBOL_SWAP_MODE_CURRENCY_MARGIN)
         ccy = s.ccy_margin;

      if(volume <= 0.0)
      {
         c.refusal = "VOLUME ZERO";
         return;
      }

      //--- S1: a currency that could not be read is not a currency. Without
      //--- this guard an empty base or margin currency equals nothing, so a
      //--- rate of unknown currency would be converted as if it were the
      //--- deposit currency (3.12 case 2), or printed as RAW with no unit.
      //--- The deposit mode needs the account currency for the same reason.
      bool ccy_known = (ccy != "");
      if(s.mode == SYMBOL_SWAP_MODE_CURRENCY_SYMBOL && !s.ccy_base_ok)
         ccy_known = false;
      if(s.mode == SYMBOL_SWAP_MODE_CURRENCY_MARGIN && !s.ccy_margin_ok)
         ccy_known = false;
      if(!ccy_known)
      {
         c.refusal = "MONEY SCALE UNREADABLE";
         return;
      }

      if(ccy != account_ccy)
      {
         const string body = ShortNumber(rate) + " " + ccy;

         c.head      = "RAW ";
         c.body      = body;
         c.suffix    = "";
         c.text      = "RAW " + body;
         c.value     = 0.0;
         c.has_value = false;
         c.kind      = CRC_CELL_RAW;
         return;
      }

      if(rate == 0.0)
      {
         c.head      = "";
         c.body      = "0.00";
         c.suffix    = "";
         c.text      = "0.00";
         c.value     = 0.0;
         c.has_value = true;
         c.kind      = CRC_CELL_EXACT;
         return;
      }

      //--- The rate is multiplied by the volume, and the result carries the
      //--- EST marker: "per volume unit" is our reading of the property, not
      //--- a formula the platform publishes.
      const double v = rate * volume;

      string body = "";
      DispMoney(v, body);

      c.head      = "";
      c.body      = body;
      c.suffix    = " EST";
      c.text      = body + " EST";
      c.value     = v;
      c.has_value = true;
      c.kind      = CRC_CELL_EST;
      return;
   }

   //--- An interest mode: the published annual rate, then a daily amount on
   //--- the notional at the day count the trader chose.
   if(s.mode == SYMBOL_SWAP_MODE_INTEREST_CURRENT ||
      s.mode == SYMBOL_SWAP_MODE_INTEREST_OPEN)
   {
      if(s.contract <= 0.0)
      {
         c.refusal = "MONEY SCALE UNREADABLE";
         return;
      }

      double price = quote;
      if(s.mode == SYMBOL_SWAP_MODE_INTEREST_OPEN)
      {
         price = open_price;
         if(price <= 0.0)
         {
            c.refusal = "NO OPEN PRICE";
            return;
         }
      }
      else
      {
         if(price <= 0.0)
         {
            c.refusal = "NO PRICE";
            return;
         }
      }

      if(volume <= 0.0)
      {
         c.refusal = "VOLUME ZERO";
         return;
      }

      const string head = ShortNumber(rate) + "%/yr ";

      if(rate == 0.0)
      {
         c.head      = head;
         c.body      = "0.00";
         c.suffix    = "";
         c.text      = head + "0.00";
         c.value     = 0.0;
         c.has_value = true;
         c.kind      = CRC_CELL_EXACT;
         return;
      }

      const double notional = price * s.contract * volume;
      const double v        = notional * (rate / 100.0) / (double)basis;

      string body = "";
      DispMoney(v, body);

      c.head      = head;
      c.body      = body;
      c.suffix    = " EST";
      c.text      = head + body + " EST";
      c.value     = v;
      c.has_value = true;
      c.kind      = CRC_CELL_EST;
      return;
   }

   //--- A reopen mode has no money amount at all: the raw value, and
   //--- MetaQuotes' own description on the mode row.
   if(s.mode == SYMBOL_SWAP_MODE_REOPEN_CURRENT ||
      s.mode == SYMBOL_SWAP_MODE_REOPEN_BID)
   {
      const string body = ShortNumber(rate);

      c.head      = "RAW ";
      c.body      = body;
      c.suffix    = "";
      c.text      = "RAW " + body;
      c.value     = 0.0;
      c.has_value = false;
      c.kind      = CRC_CELL_MODE;
      return;
   }

   c.refusal = "SWAP SPEC UNREADABLE";
}

//+------------------------------------------------------------------+
//| Formula B: tonight against a normal night.                        |
//|                                                                   |
//| The multiplier is applied to the UNROUNDED night and the product  |
//| is rounded once, at display, so the two cells are two readings of  |
//| the same value rather than two roundings of it. A zero takes no    |
//| suffix, a raw cell takes the suffix after its own text, and the    |
//| multiplier applies only when today equals the day the symbol       |
//| published - never a fixed weekday.                                 |
//+------------------------------------------------------------------+
void Tonight(const CrcCell &c, const int today_wd, const int triple_wd,
             const int multiplier, string &text)
{
   text = c.text;

   if(c.refusal != "")
      return;
   if(c.kind == CRC_CELL_MODE)
      return;
   if(triple_wd < 0)
      return;
   if(c.has_value && c.value == 0.0)
      return;
   if(multiplier <= 1)
      return;
   if(today_wd != triple_wd)
      return;

   const string suffix = " x" + IntegerToString(multiplier);

   if(c.kind == CRC_CELL_RAW)
   {
      text = c.head + c.body + suffix;
      return;
   }

   const double v = c.value * (double)multiplier;

   string body = "";
   DispMoney(v, body);

   text = c.head + body + c.suffix + suffix;
}

//+------------------------------------------------------------------+
//| Formula E's numerator: the round turn at today's spread plus the   |
//| commission the trader typed. The spread is read with its return    |
//| flag, so a failed read refuses the horizon and nothing else.       |
//+------------------------------------------------------------------+
bool RoundTurn(const CrcSwapSpec &s, const double volume,
               const double commission_per_unit, double &value,
               string &refusal)
{
   value   = 0.0;
   refusal = "";

   if(!s.spread_ok)
   {
      refusal = "ROUND TURN UNKNOWN - SPREAD UNREADABLE";
      return(false);
   }

   if(s.point <= 0.0 || s.tick_size <= 0.0 || s.tick_value <= 0.0)
   {
      refusal = "MONEY SCALE UNREADABLE";
      return(false);
   }

   if(volume <= 0.0)
   {
      refusal = "VOLUME ZERO";
      return(false);
   }

   const double ticks       = (double)s.spread * s.point / s.tick_size;
   const double spread_cost = ticks * s.tick_value * volume;

   value = spread_cost + commission_per_unit * volume;

   return(true);
}

//+------------------------------------------------------------------+
//| Formula E: the horizon in normal nights.                          |
//|                                                                   |
//| The divisor is the night the row DISPLAYS, already normalised, so  |
//| a trader can reproduce the count from the two numbers on screen.   |
//| The epsilon is one part in a billion of a night: a quotient of two |
//| exact decimals can land a few units in the last place above an     |
//| integer, and an unguarded ceiling would print one night too many.  |
//|                                                                   |
//| The precedence is fixed, because a row can fail more than one test |
//| and the cell can print only one reason: the round turn, then the   |
//| night itself, then the night's currency or estimate, then a carry  |
//| that is not positive, then a night below the display floor.        |
//+------------------------------------------------------------------+
bool HorizonNights(const double round_turn, const bool round_turn_ok,
                   const string round_turn_refusal, const CrcCell &c,
                   const string account_ccy, int &nights, string &refusal)
{
   nights  = 0;
   refusal = "";

   if(!round_turn_ok)
   {
      refusal = round_turn_refusal;
      return(false);
   }

   if(c.refusal != "")
   {
      refusal = c.refusal;
      return(false);
   }

   if(c.kind == CRC_CELL_MODE)
   {
      refusal = "NO HORIZON - MODE HAS NO MONEY";
      return(false);
   }

   if(c.kind == CRC_CELL_RAW)
   {
      //--- The reason names the deposit currency; when the terminal did not
      //--- give one, a dash stands in for it rather than a trailing space.
      string ccy_name = account_ccy;
      if(ccy_name == "")
         ccy_name = "-";

      refusal = "NO HORIZON - NOT IN " + ccy_name;
      return(false);
   }

   if(c.kind == CRC_CELL_EST)
   {
      refusal = "NO HORIZON - EST NIGHT";
      return(false);
   }

   if(!c.has_value || c.value <= 0.0)
   {
      refusal = "NO HORIZON - CARRY <= 0";
      return(false);
   }

   if(MathAbs(c.value) < 0.005)
   {
      refusal = "NO HORIZON - NIGHT BELOW 0.01";
      return(false);
   }

   //--- Reached only when the night is at least half a cent, so the
   //--- normalised divisor is at least 0.01 and cannot be zero.
   const double shown = NormalizeDouble(c.value, 2);

   nights = (int)MathCeil(round_turn / shown - 1e-9);

   return(true);
}

//+------------------------------------------------------------------+
//| Formula C: the server date boundaries a position has lived        |
//| through. Integer division counts boundaries, not charging events,  |
//| and the result is an estimate: the terminal does not publish how   |
//| many times a position was charged.                                |
//|                                                                   |
//| POSITION_TIME reads 0 when the read fails, and 0 / 86400 is 0, so  |
//| without the guard a failed read would print about 20,750 nights -  |
//| a number for an unknown.                                          |
//+------------------------------------------------------------------+
bool NightsCrossed(const datetime now, const datetime opened, int &nights,
                   string &refusal)
{
   nights  = 0;
   refusal = "";

   if(opened <= 0)
   {
      refusal = "NO OPEN TIME";
      return(false);
   }

   if(opened > now)
   {
      refusal = "CLOCK SKEW";
      return(false);
   }

   const long now_day  = (long)now / 86400;
   const long open_day = (long)opened / 86400;

   nights = (int)(now_day - open_day);

   return(true);
}

//+------------------------------------------------------------------+
//| Row order: POSITION_SYMBOL ascending, then POSITION_TICKET         |
//| ascending, so a trader who reads the table twice reads the same    |
//| order. True means row A belongs after row B.                      |
//+------------------------------------------------------------------+
bool LaterRow(const string sym_a, const long ticket_a, const string sym_b,
              const long ticket_b)
{
   if(sym_a > sym_b)
      return(true);
   if(sym_a < sym_b)
      return(false);

   return(ticket_a > ticket_b);
}

//+------------------------------------------------------------------+
//| Blank every cell of a row and give it the body colour.            |
//+------------------------------------------------------------------+
void ClearCells(string &cells[], color &clr[])
{
   for(int c = 0; c < COL_COUNT; c++)
   {
      cells[c] = "";
      clr[c]   = CM_TEXT;
   }
}

//+------------------------------------------------------------------+
//| A width measured at FONT_REF points, at the current font size.    |
//+------------------------------------------------------------------+
int FontScaled(const int w_ref)
{
   return((w_ref * g_fontSize + FONT_REF / 2) / FONT_REF);
}

//+------------------------------------------------------------------+
//| Place the columns for the current font size, return the width.    |
//| Width in logical pixels: the columns and both side paddings.       |
//+------------------------------------------------------------------+
int LayoutColumns()
{
   int cursor = PAD_SIDE_LOGICAL;

   for(int c = 0; c < COL_COUNT; c++)
   {
      const int w = FontScaled(COL_W[c]);

      g_colX[c] = cursor;
      if(COL_RIGHT[c])
         g_colX[c] = cursor + w;

      cursor += w;
   }

   return(cursor + PAD_SIDE_LOGICAL);
}

//+------------------------------------------------------------------+
//| An absolute chart pixel as distances from the trader's corner.    |
//| The panel and every cell go through this one conversion, so the   |
//| text and its background are always measured from the same edges.  |
//+------------------------------------------------------------------+
void CornerDistance(const int x_abs, const int y_abs, int &dx, int &dy)
{
   dx = x_abs;
   dy = y_abs;
   if(g_corner == CORNER_RIGHT_UPPER || g_corner == CORNER_RIGHT_LOWER)
      dx = g_chartW - x_abs;
   if(g_corner == CORNER_LEFT_LOWER || g_corner == CORNER_RIGHT_LOWER)
      dy = g_chartH - y_abs;
}

//+------------------------------------------------------------------+
//| The panel background. One rectangle label, its box computed in     |
//| absolute chart pixels from InpCorner, then placed in the trader's  |
//| corner frame by CornerDistance(), exactly as the cells are.        |
//|                                                                   |
//| A CORNER_RIGHT_LOWER rectangle label is placed by its UPPER-LEFT   |
//| corner, XDISTANCE left of the right edge and YDISTANCE above the   |
//| bottom, and grows right and down from there (measured 2026-11-15,  |
//| WORK/runs/q54_probe_objects.mq5), so the distances given are those |
//| of the box's upper-left pixel. The two other non-default corners   |
//| use the same rule on each axis; they were not measured.            |
//|                                                                   |
//| Version 1.00 placed this box in the upper-left frame and the cells |
//| in the trader's corner. The two frames agree only when the         |
//| corner's right and bottom edges lie exactly at the chart width and |
//| height read in DrawTable(). In a 1460x783 capture (2026-11-16) the |
//| price scale and the time axis were drawn inside that size, and the |
//| cells sat about 80 px left of and 30 px above their place on the   |
//| box.                                                               |
//+------------------------------------------------------------------+
void DrawBackground()
{
   const string name = CRC_PREFIX + "bg";

   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      ObjectSetInteger(0, name, OBJPROP_ZORDER, 0);
      ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, name, OBJPROP_STYLE, STYLE_SOLID);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
   }

   int dx = 0;
   int dy = 0;
   CornerDistance(g_panelLeft, g_panelTop, dx, dy);

   ObjectSetInteger(0, name, OBJPROP_CORNER, g_corner);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, dx);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, dy);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, g_panelW);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, g_panelH);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, CM_BG_PANEL);
   ObjectSetInteger(0, name, OBJPROP_COLOR, CM_BORDER);
}

//+------------------------------------------------------------------+
//| One row of the table: eight cells, each its own label at a fixed   |
//| x offset, so the columns stay aligned whatever font the terminal   |
//| resolves. A label that already exists is updated in place, never   |
//| created twice; a cell with no text has no label at all.            |
//+------------------------------------------------------------------+
void DrawRow(const int row, string &cells[], color &clr[])
{
   const int y_abs = g_panelTop + CBrand::Px(PAD_TOP_LOGICAL + ROW_H_LOGICAL * (row + 1));

   for(int c = 0; c < COL_COUNT; c++)
   {
      const string name = CRC_PREFIX + StringFormat("r%02d_c%d", row, c);

      //--- An OBJ_LABEL whose text is set to "" keeps its default text and
      //--- prints the word "Label": version 1.00 showed it in the seven empty
      //--- cells of the three header lines, the no-positions line and the
      //--- footer (seen 2026-11-16 at 144 dpi; nothing in it depends on the
      //--- DPI). An empty cell's label is therefore deleted, and a later draw
      //--- that gives the cell a text creates it again below.
      if(cells[c] == "")
      {
         if(ObjectFind(0, name) >= 0)
            ObjectDelete(0, name);
         continue;
      }

      if(ObjectFind(0, name) < 0)
      {
         ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
         ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
         ObjectSetInteger(0, name, OBJPROP_BACK, false);
         ObjectSetInteger(0, name, OBJPROP_ZORDER, 1);
         ObjectSetString(0, name, OBJPROP_FONT, "Segoe UI");
      }

      const int x_abs = g_panelLeft + CBrand::Px(g_colX[c]);

      //--- The label keeps the corner the trader chose, so the panel is
      //--- anchored where the input says; the distance is the corner frame's
      //--- own measure of the same absolute pixel, as for the background.
      int dx = 0;
      int dy = 0;
      CornerDistance(x_abs, y_abs, dx, dy);

      ObjectSetInteger(0, name, OBJPROP_CORNER, g_corner);
      ObjectSetInteger(0, name, OBJPROP_XDISTANCE, dx);
      ObjectSetInteger(0, name, OBJPROP_YDISTANCE, dy);
      ObjectSetInteger(0, name, OBJPROP_ANCHOR,
                       COL_RIGHT[c] ? ANCHOR_RIGHT_LOWER : ANCHOR_LEFT_LOWER);

      //--- OBJPROP_FONTSIZE takes points, and the terminal already draws a
      //--- point at the screen's DPI, so the font size is the one length
      //--- that does not go through CBrand::Px(). Version 1.00 passed
      //--- CBrand::Px(g_fontSize): at 144 dpi an 8-point input became 12
      //--- points (read back 2026-11-16), text 1.5 times the size the column
      //--- grid allows, and neighbouring cells overlapped. The offsets and the
      //--- row pitch are pixel lengths and stay on CBrand::Px().
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, (long)g_fontSize);
      ObjectSetInteger(0, name, OBJPROP_COLOR, clr[c]);
      ObjectSetString(0, name, OBJPROP_TEXT, cells[c]);
   }
}

//+------------------------------------------------------------------+
//| Build and draw the whole table. One call is one redraw: read the   |
//| properties, rebuild the cells, return. It sends nothing.           |
//+------------------------------------------------------------------+
void DrawTable()
{
   g_lastDrawMs = GetTickCount64();

   const long chart_w = (long)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS, 0);
   const long chart_h = (long)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS, 0);
   if(chart_w <= 0 || chart_h <= 0)
      return;

   g_chartW = (int)chart_w;
   g_chartH = (int)chart_h;

   //--- The server clock. A zero is a failed read, and it prints a dash
   //--- rather than a 1970 stamp, and it makes the triple test fail, so
   //--- no multiplier is claimed on an unknown day.
   const datetime now = TimeTradeServer();

   int    today_wd = -1;
   string stamp    = "-";

   if(now > 0)
   {
      //--- The weekday comes from the server time's own structure: 0 is
      //--- Sunday and 6 is Saturday, which is the day the triple test
      //--- compares with the day the symbol publishes.
      MqlDateTime srv;
      TimeToStruct(now, srv);

      today_wd = srv.day_of_week;
      stamp    = TimeToString(now, TIME_DATE | TIME_MINUTES);
   }

   const string account_ccy = AccountInfoString(ACCOUNT_CURRENCY);

   string ccy_field = "-";
   if(account_ccy != "")
      ccy_field = account_ccy;

   //--- The chart symbol's specification drives the header and the two
   //--- preview rows.
   CrcSwapSpec chart_spec;
   LoadSpec(_Symbol, chart_spec);

   int hdr_t3 = -1;
   if(chart_spec.spec_ok)
      hdr_t3 = chart_spec.triple_wd;

   //--- Tonight's factor for the header. It has to be the factor a cell
   //--- actually carries: a zero charge takes no suffix (3.4 rule 1, B10 and
   //--- B11) and a mode with no money amount takes none either, so the
   //--- header says X1 in both cases instead of claiming a triple (N5).
   CrcCell chart_cell;
   Charge(chart_spec, true, g_previewVolume, g_dayCount, account_ccy, 0.0,
          chart_spec.bid, chart_cell);

   int applied = 1;
   if(hdr_t3 >= 0 && g_tripleMult > 1 && today_wd == hdr_t3 &&
      chart_cell.refusal == "" && chart_cell.kind != CRC_CELL_MODE &&
      !(chart_cell.has_value && chart_cell.value == 0.0))
      applied = g_tripleMult;

   //--- Collect every open position, whatever its symbol: the trader's
   //--- whole book is the question, and no magic number filters it.
   const int total = PositionsTotal();

   string   pos_sym[];
   long     pos_ticket[];
   int      pos_side[];     // 0 long, 1 short
   double   pos_vol[];
   double   pos_swap[];
   datetime pos_time[];
   double   pos_open[];

   ArrayResize(pos_sym, total);
   ArrayResize(pos_ticket, total);
   ArrayResize(pos_side, total);
   ArrayResize(pos_vol, total);
   ArrayResize(pos_swap, total);
   ArrayResize(pos_time, total);
   ArrayResize(pos_open, total);

   int n = 0;

   for(int i = 0; i < total; i++)
   {
      //--- A ticket number cannot exceed the long range, so this narrowing
      //--- is value-preserving.
      const long ticket = (long)PositionGetTicket(i);
      if(ticket <= 0)
         continue;

      const string sym = PositionGetString(POSITION_SYMBOL);
      if(sym == "")
         continue;

      const int ptype = (int)PositionGetInteger(POSITION_TYPE);

      pos_sym[n]    = sym;
      pos_ticket[n] = ticket;
      pos_side[n]   = 0;
      if(ptype != (int)POSITION_TYPE_BUY)
         pos_side[n] = 1;
      pos_vol[n]  = PositionGetDouble(POSITION_VOLUME);
      pos_swap[n] = PositionGetDouble(POSITION_SWAP);
      pos_time[n] = (datetime)PositionGetInteger(POSITION_TIME);
      pos_open[n] = PositionGetDouble(POSITION_PRICE_OPEN);

      n++;
   }

   //--- Insertion sort on symbol then ticket. The table is small and the
   //--- order must be deterministic, so no library sort over one array.
   for(int i = 1; i < n; i++)
   {
      int j = i;
      while(j > 0 && LaterRow(pos_sym[j - 1], pos_ticket[j - 1],
                              pos_sym[j], pos_ticket[j]))
      {
         //--- Every field is saved before the shift, because a swap that
         //--- overwrote first and restored second loses the value it was
         //--- carrying - including the recorded swap, which is the one
         //--- column that must reach the screen untouched.
         const string   save_sym    = pos_sym[j];
         const long     save_ticket = pos_ticket[j];
         const int      save_side   = pos_side[j];
         const double   save_vol    = pos_vol[j];
         const double   save_swap   = pos_swap[j];
         const datetime save_time   = pos_time[j];
         const double   save_open   = pos_open[j];

         pos_sym[j]    = pos_sym[j - 1];
         pos_ticket[j] = pos_ticket[j - 1];
         pos_side[j]   = pos_side[j - 1];
         pos_vol[j]    = pos_vol[j - 1];
         pos_swap[j]   = pos_swap[j - 1];
         pos_time[j]   = pos_time[j - 1];
         pos_open[j]   = pos_open[j - 1];

         pos_sym[j - 1]    = save_sym;
         pos_ticket[j - 1] = save_ticket;
         pos_side[j - 1]   = save_side;
         pos_vol[j - 1]    = save_vol;
         pos_swap[j - 1]   = save_swap;
         pos_time[j - 1]   = save_time;
         pos_open[j - 1]   = save_open;

         j--;
      }
   }

   //--- The row budget, and how many positions the cap leaves out.
   int shown = n;
   if(shown > g_maxRows)
      shown = g_maxRows;

   const int hidden = n - shown;

   int rows = 4;                        // H1 to H4
   if(g_showPreview)
      rows += 2;                        // P1 and P2
   if(n == 0)
      rows += 1;                        // NO OPEN POSITIONS
   rows += shown;                       // one row per position drawn
   rows += 1;                           // F1
   if(hidden > 0)
      rows += 1;                        // F2

   //--- The panel box: the width the column layout needs, and 24 + 16 * rows.
   g_panelW = CBrand::Px(LayoutColumns());
   g_panelH = CBrand::Px(PAD_SPARE + ROW_H_LOGICAL * rows);

   //--- A chart smaller than the panel cannot hold it, and the corner frame
   //--- would turn the right-hand columns into negative distances (N7), so
   //--- the table is not drawn at all rather than drawn off the edge.
   if(g_chartW < g_panelW || g_chartH < g_panelH)
      return;

   const int inset_x = CBrand::Px(g_insetX);
   const int inset_y = CBrand::Px(g_insetY);

   int left = inset_x;
   int top  = inset_y;

   switch(g_corner)
   {
      case CORNER_LEFT_UPPER:
         left = inset_x;
         top  = inset_y;
         break;
      case CORNER_LEFT_LOWER:
         left = inset_x;
         top  = g_chartH - inset_y - g_panelH;
         break;
      case CORNER_RIGHT_UPPER:
         left = g_chartW - inset_x - g_panelW;
         top  = inset_y;
         break;
      default:                          // CORNER_RIGHT_LOWER
         left = g_chartW - inset_x - g_panelW;
         top  = g_chartH - inset_y - g_panelH;
         break;
   }

   if(left < 0)
      left = 0;
   if(top < 0)
      top = 0;

   g_panelLeft = left;
   g_panelTop  = top;

   DrawBackground();

   string cells[8];
   color  clr[8];
   int    row = 0;

   //--- H1: title and the chart symbol.
   ClearCells(cells, clr);
   cells[0] = "SWAP COST PER POSITION  " + _Symbol;
   clr[0]   = CM_TEXT_HI;
   DrawRow(row, cells, clr);
   row++;

   //--- H2: server stamp, deposit currency, the triple day the symbol
   //--- publishes and the factor this table applies tonight.
   string triple_field = "TRIPLE " + DayAbbrev(hdr_t3);
   if(hdr_t3 >= 0)
      triple_field = triple_field + " x" + IntegerToString(g_tripleMult);

   ClearCells(cells, clr);
   cells[0] = "SERVER " + stamp + "  DEPOSIT " + ccy_field + "  " +
              triple_field + "  TONIGHT X" + IntegerToString(applied);
   clr[0]   = CM_TEXT_DIM;
   DrawRow(row, cells, clr);
   row++;

   //--- H3: the mode in MetaQuotes' own words, or a dash when the four
   //--- reads failed and no mode can be named.
   string mode_field = "-";
   if(chart_spec.spec_ok)
      mode_field = ModeText(chart_spec.mode);

   ClearCells(cells, clr);
   cells[0] = "MODE  " + mode_field;
   clr[0]   = CM_TEXT_DIM;
   DrawRow(row, cells, clr);
   row++;

   //--- H4: the column header.
   ClearCells(cells, clr);
   cells[0] = "SYMBOL";
   cells[1] = "SIDE";
   cells[2] = "VOL";
   cells[3] = "SWAP SO FAR";
   cells[4] = "TONIGHT";
   cells[5] = "NORMAL";
   cells[6] = "NIGHTS";
   cells[7] = "HORIZON";
   for(int c = 0; c < COL_COUNT; c++)
      clr[c] = CM_TEXT_DIM;
   DrawRow(row, cells, clr);
   row++;

   //--- P1 and P2: the chart symbol's schedule at the example volume, long
   //--- side then short side. There is no position, so the recorded column
   //--- is a dash and the night count is zero.
   if(g_showPreview)
   {
      for(int side = 0; side < 2; side++)
      {
         const bool is_buy = (side == 0);

         CrcCell cell;
         Charge(chart_spec, is_buy, g_previewVolume, g_dayCount, account_ccy,
                0.0, is_buy ? chart_spec.bid : chart_spec.ask, cell);

         string tonight_text = "";
         Tonight(cell, today_wd, hdr_t3, g_tripleMult, tonight_text);

         double rt      = 0.0;
         string rt_ref  = "";
         const bool rt_ok = RoundTurn(chart_spec, g_previewVolume,
                                      g_roundTurnCost, rt, rt_ref);

         ClearCells(cells, clr);
         cells[0] = "PREVIEW " + _Symbol;
         cells[1] = is_buy ? "BUY" : "SELL";
         cells[2] = VolumeText(g_previewVolume);
         clr[0]   = CM_TEXT_DIM;
         clr[1]   = is_buy ? CM_BUY : CM_SELL;

         if(cell.refusal != "")
         {
            cells[3] = "-";
            cells[4] = "-";
            cells[5] = "-";
            cells[6] = "-";
            cells[7] = Reason(cell.refusal);
            clr[7]   = CM_WARN;
         }
         else
         {
            int    nights = 0;
            string hz     = "";

            const bool hz_ok = HorizonNights(rt, rt_ok, rt_ref, cell,
                                             account_ccy, nights, hz);

            cells[3] = "-";
            cells[4] = tonight_text;
            cells[5] = cell.text;
            cells[6] = "0";

            if(hz_ok)
            {
               cells[7] = IntegerToString(nights);
            }
            else
            {
               cells[7] = Reason(hz);
               clr[7]   = CM_WARN;
            }
         }

         DrawRow(row, cells, clr);
         row++;
      }
   }

   //--- The position rows, or the one line that says there are none.
   if(n == 0)
   {
      ClearCells(cells, clr);
      cells[0] = "NO OPEN POSITIONS";
      clr[0]   = CM_TEXT_DIM;
      DrawRow(row, cells, clr);
      row++;
   }
   else
   {
      //--- Rows are sorted by symbol, so one read of the specification
      //--- serves a run of equal symbols.
      string     prev_symbol = "";
      bool       have_spec   = false;
      CrcSwapSpec spec;

      for(int k = 0; k < shown; k++)
      {
         const string sym = pos_sym[k];

         if(!have_spec || sym != prev_symbol)
         {
            LoadSpec(sym, spec);
            prev_symbol = sym;
            have_spec   = true;
         }

         const bool is_buy = (pos_side[k] == 0);
         const double vol  = pos_vol[k];

         int row_t3 = -1;
         if(spec.spec_ok)
            row_t3 = spec.triple_wd;

         CrcCell cell;
         Charge(spec, is_buy, vol, g_dayCount, account_ccy, pos_open[k],
                is_buy ? spec.bid : spec.ask, cell);

         string tonight_text = "";
         Tonight(cell, today_wd, row_t3, g_tripleMult, tonight_text);

         double rt       = 0.0;
         string rt_ref   = "";
         const bool rt_ok = RoundTurn(spec, vol, g_roundTurnCost, rt, rt_ref);

         ClearCells(cells, clr);
         cells[0] = sym;
         cells[1] = is_buy ? "BUY" : "SELL";
         cells[2] = VolumeText(vol);
         clr[1]   = is_buy ? CM_BUY : CM_SELL;

         if(cell.refusal != "")
         {
            cells[3] = "-";
            cells[4] = "-";
            cells[5] = "-";
            cells[6] = "-";
            cells[7] = Reason(cell.refusal);
            clr[7]   = CM_WARN;
         }
         else
         {
            //--- Without a server time the date boundaries cannot be counted,
            //--- and "clock skew" would name the wrong cause: the header's
            //--- SERVER dash is the reason, so the count is simply absent (N8).
            int    nights  = 0;
            string night_reason = "";
            bool   night_ok = false;
            if(now > 0)
               night_ok = NightsCrossed(now, pos_time[k], nights, night_reason);

            int    hz_nights = 0;
            string hz        = "";
            const bool hz_ok = HorizonNights(rt, rt_ok, rt_ref, cell,
                                             account_ccy, hz_nights, hz);

            string so_far = "";
            DispMoney(pos_swap[k], so_far);

            cells[3] = so_far;
            cells[4] = tonight_text;
            cells[5] = cell.text;

            if(night_ok)
               cells[6] = IntegerToString(nights);
            else
               cells[6] = "-";

            //--- One reason per row, in the HORIZON cell. The horizon's own
            //--- refusal comes first because it is about the money the row
            //--- cannot show; a night count that could not be read comes
            //--- next, and a computed horizon only stands when neither did.
            if(!hz_ok)
            {
               cells[7] = Reason(hz);
               clr[7]   = CM_WARN;
            }
            else if(now > 0 && !night_ok)
            {
               cells[7] = Reason(night_reason);
               clr[7]   = CM_WARN;
            }
            else
            {
               cells[7] = IntegerToString(hz_nights);
            }
         }

         DrawRow(row, cells, clr);
         row++;
      }
   }

   //--- F1: what the horizon is, and the warning that the rates move.
   ClearCells(cells, clr);
   cells[0] = "HORIZON = ROUND TURN / NORMAL NIGHT, IN NIGHTS, ESTIMATE. SWAP RATES CHANGE.";
   clr[0]   = CM_TEXT_DIM;
   DrawRow(row, cells, clr);
   row++;

   //--- F2: the rows the cap left out, counted and never dropped silently.
   if(hidden > 0)
   {
      ClearCells(cells, clr);
      cells[0] = "+" + IntegerToString(hidden) + " MORE POSITIONS";
      clr[0] = CM_TEXT_DIM;
      DrawRow(row, cells, clr);
      row++;
   }

   //--- Retire the labels of a longer table than this one.
   for(int r = row; r < MAX_TABLE_ROWS; r++)
   {
      for(int c = 0; c < COL_COUNT; c++)
         ObjectDelete(0, CRC_PREFIX + StringFormat("r%02d_c%d", r, c));
   }

   ChartRedraw();
}
//+------------------------------------------------------------------+

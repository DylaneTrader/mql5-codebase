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
#property copyright "chimaster"
#property link      "https://www.mql5.com/en/users/chimaster"
#property version   "1.00"

#ifndef CHIMASTER_BRAND_MQH
#define CHIMASTER_BRAND_MQH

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

#endif // CHIMASTER_BRAND_MQH
//+------------------------------------------------------------------+

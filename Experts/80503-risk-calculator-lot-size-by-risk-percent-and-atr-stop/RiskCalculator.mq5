//+------------------------------------------------------------------+
//| RiskCalculator.mq5                                               |
//| Risk Calculator                                                  |
//|                                                                  |
//| On-chart panel (Expert Advisor that never trades): lot size from |
//| risk % and a stop in points or ATR, with symbol, spread and      |
//| margin checks. It never opens, modifies or closes trades.        |
//|                                                                  |
//| Layout of this file                                              |
//|   1. inputs, constants, state                                    |
//|   2. text      : messages and hints (English / Chinese)          |
//|   3. panel     : rows -> chart objects, sized by DPI and text    |
//|   4. refresh   : calculate -> rows -> draw -> stop line -> log   |
//|   5. events    : OnInit, OnDeinit, OnTick, OnTimer, OnChartEvent |
//|                                                                  |
//| Copyright 2026, Langjue                                          |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Langjue"
#property version   "1.10"      // keep in sync with RC_VERSION
#property description "Lot size from risk % and a stop in points or ATR, with symbol, spread and margin checks."
#property description "Calculation only. It never opens, modifies or closes trades."

#include <RiskGuard/RiskGuard.mqh>   // MQL5/Include/RiskGuard/RiskGuard.mqh

#define RC_VERSION "1.10"

//+------------------------------------------------------------------+
//| 1. Inputs, constants, state                                      |
//+------------------------------------------------------------------+
enum ENUM_PANEL_LANG
  {
   LANG_EN = 0, // English
   LANG_ZH = 1  // 中文
  };

input double            RiskPercent      = 0.5;            // Risk per trade, % (0.1 - 2.0)
input ENUM_RG_RISK_BASE RiskBase         = RG_BASE_EQUITY; // Risk base
input ENUM_RG_STOP_MODE StopMode         = RG_STOP_ATR;    // Stop mode
input double            StopPoints       = 500;            // Fixed stop, points (when Stop mode = Fixed points)
input int               ATRPeriod        = 14;             // ATR period (2 - 100)
input ENUM_TIMEFRAMES   ATRTimeframe     = PERIOD_CURRENT; // ATR timeframe
input double            ATRMultiplier    = 1.5;            // Stop = ATR x multiplier (0.5 - 5.0)
input double            MaxSpreadPctOfSL = 10;             // Max spread, % of stop (1 - 50)
input bool              ShowStopLine     = true;           // Draw the stop price on the chart
input color             StopLineColor    = clrTomato;      // Stop line colour
input ENUM_PANEL_LANG   PanelLanguage    = LANG_EN;        // Panel language
input int               PanelX           = 10;             // Panel X offset, px
input int               PanelY           = 30;             // Panel Y offset, px
input double            PanelScale       = 0;              // Panel scale (0 = auto from screen DPI; 0.5 - 3.0 to override)
input bool              WriteCsvLog      = false;          // Also write CSV log (MQL5/Files)

//--- object names start with this prefix, so OnDeinit can remove them all
#define PFX          "RC_"
//--- sizes in logical px (multiplied by the DPI scale) and fonts in pt
#define PANEL_MIN_W  240
#define FONT_N       9
#define FONT_BIG     12
//--- colours
#define C_BG         C'25,27,32'
#define C_LINE       clrDimGray
#define C_KEY        clrSilver
#define C_VAL        clrWhite
#define C_HINT       C'150,170,200'
//--- row kinds
#define ROW_PAIR     0   // label + value
#define ROW_WIDE     1   // one text across the panel
#define ROW_SEP      2   // separator line

CRiskGuard g_guard;
bool       g_isBuy     = true;    // kept when the symbol or timeframe changes
bool       g_collapsed = false;   // kept when the symbol or timeframe changes

//--- screen
int        g_dpi       = 96;      // used for font-based sizes
double     g_scale     = 1.0;     // used for pixel sizes

//--- rows of the current frame (parallel arrays) and what was drawn before
int        g_n         = 0;
int        g_kind[];
string     g_key[];
string     g_val[];
color      g_keyClr[];
color      g_valClr[];
int        g_font[];
int        g_drawn     = 0;
string     g_headLots  = "-";     // header text when folded
color      g_headClr   = C_VAL;
int        g_widthOpen = 0;       // widths only grow, so the panel
int        g_widthFold = 0;       // does not jump as numbers change

//--- throttling and logging
uint       g_lastCalcMs = 0;
string     g_lastSig    = "";
datetime   g_lastLotLog = 0;
double     g_lastLots   = -1;

//+------------------------------------------------------------------+
//| 2. Text                                                          |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Text in the panel language: English or Chinese                   |
//+------------------------------------------------------------------+
string T(const string en, const string zh)
  {
   return(PanelLanguage==LANG_ZH ? zh : en);
  }

//+------------------------------------------------------------------+
//| Lots as text, with the decimals of the volume step               |
//+------------------------------------------------------------------+
string LotsText(const double lots)
  {
   return DoubleToString(lots, RG_VolumeDigits(SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP)));
  }

//+------------------------------------------------------------------+
//| Text of a message code                                           |
//+------------------------------------------------------------------+
string MsgText(const int code, const STradeCalc &r)
  {
   switch(code)
     {
      case RG_MSG_NO_QUOTE:            return T("No valid quote (market closed?)", "沒有有效報價（休市？）");
      case RG_MSG_ATR_NOT_READY:       return T("ATR data not ready", "ATR 資料尚未就緒");
      case RG_MSG_TRADE_DISABLED:      return T("Symbol trading disabled or close-only", "商品不可交易或只能平倉");
      case RG_MSG_DIRECTION_DISABLED:  return T("This direction is not allowed", "此商品不允許這個方向");
      case RG_MSG_ACCOUNT_NO_TRADE:    return T("Account cannot trade", "帳戶無法交易");
      case RG_MSG_CALC_FAILED:         return T("Symbol or account data unusable", "商品或帳戶資料無法計算");
      case RG_MSG_MIN_LOT_TOO_RISKY:
         return StringFormat(T("Min lot %s risks %.2f%%, above your %.2f%%", "最小手數 %s 的風險是 %.2f%%，超過設定 %.2f%%"),
                             LotsText(SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN)), r.minLotRiskPct, RiskPercent);
      case RG_MSG_MARGIN_INSUFFICIENT: return T("Not enough free margin", "可用保證金不足");
      case RG_MSG_STOP_WIDENED:        return T("Stop widened past spread / broker minimum", "停損已放大到點差與券商最小距離之外");
      case RG_MSG_LOTS_CAPPED:         return T("Lots capped at symbol maximum", "手數已限制在商品上限");
      case RG_MSG_SPREAD_HIGH:         return StringFormat(T("Spread is %.1f%% of stop (limit %.0f%%)", "點差占停損 %.1f%%（上限 %.0f%%）"),
                                                           r.spreadPctOfSL, MaxSpreadPctOfSL);
      case RG_MSG_MARGIN_UNKNOWN:      return T("Margin could not be calculated", "無法計算保證金");
      case RG_MSG_TICKVALUE_FALLBACK:  return T("Tick value method used", "改用跳動價值計算");
      case RG_MSG_TICKVALUE_MISMATCH:  return T("Tick value and OrderCalcProfit differ >1%", "跳動價值與 OrderCalcProfit 差異超過 1%");
     }
   return StringFormat(T("Notice %d", "提醒 %d"), code);
  }

//+------------------------------------------------------------------+
//| What the user can do about a message; "" when there is nothing   |
//| to suggest                                                       |
//+------------------------------------------------------------------+
string HintText(const int code, const STradeCalc &r)
  {
   switch(code)
     {
      case RG_MSG_NO_QUOTE:            return T("Wait for prices", "等有報價再看");
      case RG_MSG_ATR_NOT_READY:       return T("Wait for chart history to load", "等圖表歷史資料載入");
      case RG_MSG_MIN_LOT_TOO_RISKY:
        {
         double need=MathCeil(r.minLotRiskPct*100.0)/100.0;
         if(need>2.0)
            return T("Above the 2% maximum: use a tighter stop", "超過 2% 上限：只能縮小停損");
         return StringFormat(T("Set risk to %.2f%% or more, or tighten the stop", "風險調到 %.2f%% 以上，或縮小停損"), need);
        }
      case RG_MSG_MARGIN_INSUFFICIENT: return T("Lower the risk % to reduce lots", "調低風險 % 以減少手數");
      case RG_MSG_STOP_WIDENED:        return T("Lots use the widened stop", "手數已依放大後的停損計算");
      case RG_MSG_SPREAD_HIGH:         return T("Wait for a lower spread or widen the stop", "等點差變小，或放大停損");
     }
   return "";
  }

//+------------------------------------------------------------------+
//| Text of the status                                               |
//+------------------------------------------------------------------+
string StatusText(const ENUM_RG_STATUS s)
  {
   if(s==RG_BLOCKED) return T("NOT TRADABLE - no lot size", "不可交易：不給手數");
   if(s==RG_WARNING) return T("WARNING - read the notes", "警告：請看下方提醒");
   return T("OK", "可交易");
  }

//+------------------------------------------------------------------+
//| Colour of the status                                             |
//+------------------------------------------------------------------+
color StatusColor(const ENUM_RG_STATUS s)
  {
   if(s==RG_BLOCKED) return clrTomato;
   if(s==RG_WARNING) return clrOrange;
   return clrLimeGreen;
  }

//+------------------------------------------------------------------+
//| Message lines: red, orange, or grey for info (info does not mean |
//| "OK")                                                            |
//+------------------------------------------------------------------+
color MsgColor(const int code)
  {
   ENUM_RG_STATUS s=RG_Severity(code);
   return(s==RG_OK ? clrSilver : StatusColor(s));
  }

//+------------------------------------------------------------------+
//| 3. Panel                                                         |
//|                                                                  |
//| Chart objects are placed in physical pixels, but font sizes are  |
//| in points and grow with the screen DPI. So every pixel size is   |
//| scaled by DPI, and widths and row heights come from the text     |
//| itself: measured by the terminal (TextGetSize) and estimated     |
//| from the DPI, whichever is larger, so a substitute font that is  |
//| wider never overflows the panel. With a manual PanelScale only   |
//| the estimate is used.                                            |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Logical pixels to screen pixels                                  |
//+------------------------------------------------------------------+
int Px(const double logicalPx)
  {
   return (int)MathRound(logicalPx*g_scale);
  }

//+------------------------------------------------------------------+
//| Panel font: Consolas, or Microsoft JhengHei for Chinese          |
//+------------------------------------------------------------------+
string FontName(void)
  {
   return(PanelLanguage==LANG_ZH ? "Microsoft JhengHei" : "Consolas");
  }

//+------------------------------------------------------------------+
//| Text size measured by the terminal; false with a manual          |
//| PanelScale or when measuring fails                               |
//+------------------------------------------------------------------+
bool MeasureText(const string s, const int fontPt, int &w, int &h)
  {
   w=0;
   h=0;
   if(PanelScale>0 || !TextSetFont(FontName(), -fontPt*10))   // negative = tenths of a point, follows OS scaling
      return false;
   uint tw=0, th=0;
   if(!TextGetSize(s, tw, th))
      return false;
   w=(int)tw;
   h=(int)th;
   return true;
  }

//+------------------------------------------------------------------+
//| Text width in pixels: the larger of the measured and the         |
//| estimated width                                                  |
//+------------------------------------------------------------------+
int TextW(const string s, const int fontPt)
  {
   double em=fontPt*g_dpi/72.0;
   double est=0;
   for(int i=0; i<StringLen(s); i++)
      est+=(StringGetCharacter(s, i)>=0x2E80 ? 1.0 : 0.62)*em;   // CJK: 1 em, Latin: about 0.6 em
   int w=0, h=0;
   MeasureText(s, fontPt, w, h);
   return MathMax(w, (int)MathCeil(est));
  }

//+------------------------------------------------------------------+
//| Row height in pixels for a font size                             |
//+------------------------------------------------------------------+
int RowH(const int fontPt)
  {
   int lh=(int)MathRound(fontPt*g_dpi/72.0*1.45);
   int w=0, h=0;
   if(MeasureText("Ag", fontPt, w, h))
      lh=MathMax(lh, (int)MathRound(h*1.3));
   return lh;
  }

//+------------------------------------------------------------------+
//| Rows of one frame: start an empty frame                          |
//+------------------------------------------------------------------+
void ClearRows(void)
  {
   g_n=0;
  }

//+------------------------------------------------------------------+
//| Add one row to this frame                                        |
//+------------------------------------------------------------------+
void PushRow(const int kind, const string key, const string val, const color kc, const color vc, const int font)
  {
   int i=g_n++;
   ArrayResize(g_kind, g_n, 32);
   ArrayResize(g_key, g_n, 32);
   ArrayResize(g_val, g_n, 32);
   ArrayResize(g_keyClr, g_n, 32);
   ArrayResize(g_valClr, g_n, 32);
   ArrayResize(g_font, g_n, 32);
   g_kind[i]=kind;
   g_key[i]=key;
   g_val[i]=val;
   g_keyClr[i]=kc;
   g_valClr[i]=vc;
   g_font[i]=font;
  }

//+------------------------------------------------------------------+
//| Add a row with a key and a value                                 |
//+------------------------------------------------------------------+
void AddRow(const string key, const string val, const color vc) { PushRow(ROW_PAIR, key, val, C_KEY, vc, FONT_N); }
//+------------------------------------------------------------------+
//| Add a row of text across the panel                               |
//+------------------------------------------------------------------+
void AddWide(const string text, const color c)                   { PushRow(ROW_WIDE, text, "", c, c, FONT_N); }
//+------------------------------------------------------------------+
//| Add a separator line                                             |
//+------------------------------------------------------------------+
void AddSep(void)                                                { PushRow(ROW_SEP, "", "", C_LINE, C_LINE, FONT_N); }

//+------------------------------------------------------------------+
//| Text label: created on first use, updated every frame            |
//+------------------------------------------------------------------+
void SetLabel(const string n, const int x, const int y, const string text, const color clr, const int font)
  {
   if(ObjectFind(0, n)<0)
     {
      ObjectCreate(0, n, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, n, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, n, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      ObjectSetString(0, n, OBJPROP_FONT, FontName());
      ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, n, OBJPROP_FONTSIZE, font);
   ObjectSetInteger(0, n, OBJPROP_COLOR, clr);
   ObjectSetString(0, n, OBJPROP_TEXT, (text=="" ? " " : text));
  }

//+------------------------------------------------------------------+
//| Background box: created on first use, updated every frame        |
//+------------------------------------------------------------------+
void SetBox(const string n, const int x, const int y, const int w, const int h, const color bg)
  {
   if(ObjectFind(0, n)<0)
     {
      ObjectCreate(0, n, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, n, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, n, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, n, OBJPROP_COLOR, C_LINE);
      ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, n, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, n, OBJPROP_YSIZE, h);
   ObjectSetInteger(0, n, OBJPROP_BGCOLOR, bg);
  }

//+------------------------------------------------------------------+
//| Button: created on first use, updated every frame                |
//+------------------------------------------------------------------+
void SetButton(const string n, const int x, const int y, const int w, const int h)
  {
   if(ObjectFind(0, n)<0)
     {
      ObjectCreate(0, n, OBJ_BUTTON, 0, 0, 0);
      ObjectSetInteger(0, n, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, n, OBJPROP_FONTSIZE, FONT_N);
      ObjectSetInteger(0, n, OBJPROP_COLOR, clrWhite);
      ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
     }
   ObjectSetInteger(0, n, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, n, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, n, OBJPROP_XSIZE, w);
   ObjectSetInteger(0, n, OBJPROP_YSIZE, h);
  }

//+------------------------------------------------------------------+
//| Button texts and colours follow the state; a clicked button is   |
//| released                                                         |
//+------------------------------------------------------------------+
void UpdateButtons(void)
  {
   string dir=PFX+"dir";
   ObjectSetString(0, dir, OBJPROP_TEXT, g_isBuy ? T("BUY", "買") : T("SELL", "賣"));
   ObjectSetInteger(0, dir, OBJPROP_BGCOLOR, g_isBuy ? C'0,110,190' : C'190,45,45');
   ObjectSetInteger(0, dir, OBJPROP_STATE, false);
   string fold=PFX+"fold";
   ObjectSetString(0, fold, OBJPROP_TEXT, g_collapsed ? "+" : "-");
   ObjectSetInteger(0, fold, OBJPROP_BGCOLOR, C'60,63,70');
   ObjectSetInteger(0, fold, OBJPROP_STATE, false);
  }

//+------------------------------------------------------------------+
//| Background and buttons first, so the labels created later are    |
//| drawn on top                                                     |
//+------------------------------------------------------------------+
void CreatePanel(void)
  {
   SetBox(PFX+"bg", Px(PanelX), Px(PanelY), Px(PANEL_MIN_W), Px(40), C_BG);
   SetButton(PFX+"dir", 0, 0, 1, 1);
   SetButton(PFX+"fold", 0, 0, 1, 1);
   UpdateButtons();
  }

//+------------------------------------------------------------------+
//| Row i is drawn with up to three objects: label k, value v,       |
//| separator s                                                      |
//+------------------------------------------------------------------+
void DeleteRowObjects(const int i, const bool label, const bool value, const bool sep)
  {
   string id=IntegerToString(i);
   if(label) ObjectDelete(0, PFX+"k"+id);
   if(value) ObjectDelete(0, PFX+"v"+id);
   if(sep)   ObjectDelete(0, PFX+"s"+id);
  }

//+------------------------------------------------------------------+
//| Draw the rows of this frame; the panel size follows the text     |
//+------------------------------------------------------------------+
void Render(void)
  {
   int x0  =Px(PanelX);
   int y0  =Px(PanelY);
   int pad =Px(10);
   int gap =Px(14);
   int rowH=RowH(FONT_N);
   int btnH=rowH+Px(2);
   int dirW=MathMax(TextW(T("BUY", "買"), FONT_N), TextW(T("SELL", "賣"), FONT_N))+Px(18);
   int foldW=btnH;
   int rows=(g_collapsed ? 0 : g_n);

   //--- header: title when open; symbol and lots in the status colour when folded
   string title   =(g_collapsed ? _Symbol+"  "+T("LOTS ", "手數 ")+g_headLots : T("RISK CALCULATOR  ", "風控計算  ")+_Symbol);
   color  titleClr=(g_collapsed ? g_headClr : C_VAL);

   //--- widths: two columns for label/value rows, full width for wide rows
   int keyW=0, valW=0, wideW=0;
   for(int i=0; i<rows; i++)
     {
      if(g_kind[i]==ROW_PAIR)
        {
         keyW=MathMax(keyW, TextW(g_key[i], g_font[i]));
         valW=MathMax(valW, TextW(g_val[i], g_font[i]));
        }
      else if(g_kind[i]==ROW_WIDE)
         wideW=MathMax(wideW, TextW(g_key[i], g_font[i]));
     }
   int w=MathMax(pad+TextW(title, FONT_N)+gap+dirW+Px(4)+foldW+pad, Px(PANEL_MIN_W));
   if(g_collapsed)
     {
      g_widthFold=MathMax(g_widthFold, w);
      w=g_widthFold;
     }
   else
     {
      w=MathMax(w, MathMax(pad+keyW+gap+valW+pad, pad+wideW+pad));
      g_widthOpen=MathMax(g_widthOpen, w);
      w=g_widthOpen;
     }

   //--- header line
   int y=y0+Px(5);
   SetLabel(PFX+"title", x0+pad, y+(btnH-rowH)/2+Px(1), title, titleClr, FONT_N);
   SetButton(PFX+"dir", x0+w-pad-foldW-Px(4)-dirW, y, dirW, btnH);
   SetButton(PFX+"fold", x0+w-pad-foldW, y, foldW, btnH);
   y+=btnH+Px(6);

   //--- rows; an index that changed kind since the last frame loses its old objects
   int valX=x0+pad+keyW+gap;
   for(int i=0; i<rows; i++)
     {
      string id=IntegerToString(i);
      if(g_kind[i]==ROW_SEP)
        {
         DeleteRowObjects(i, true, true, false);
         SetBox(PFX+"s"+id, x0+pad, y+Px(4), w-2*pad, 1, C_LINE);
         y+=Px(10);
         continue;
        }
      SetLabel(PFX+"k"+id, x0+pad, y, g_key[i], g_keyClr[i], g_font[i]);
      if(g_kind[i]==ROW_PAIR)
        {
         SetLabel(PFX+"v"+id, valX, y, g_val[i], g_valClr[i], g_font[i]);
         DeleteRowObjects(i, false, false, true);
        }
      else
         DeleteRowObjects(i, false, true, true);
      y+=RowH(g_font[i]);
     }
   for(int i=rows; i<g_drawn; i++)          // rows left over from a longer frame
      DeleteRowObjects(i, true, true, true);
   g_drawn=rows;

   SetBox(PFX+"bg", x0, y0, w, (g_collapsed ? y-y0 : y-y0+Px(8)), C_BG);
  }

//+------------------------------------------------------------------+
//| Dashed line at the stop price; display only, dragging it changes |
//| nothing                                                          |
//+------------------------------------------------------------------+
void UpdateStopLine(const STradeCalc &r)
  {
   string n=PFX+"stop";
   if(!ShowStopLine || r.stop<=0)
     {
      ObjectDelete(0, n);
      return;
     }
   if(ObjectFind(0, n)<0)
     {
      ObjectCreate(0, n, OBJ_HLINE, 0, 0, r.stop);
      ObjectSetInteger(0, n, OBJPROP_STYLE, STYLE_DASH);
      ObjectSetInteger(0, n, OBJPROP_WIDTH, 1);
      ObjectSetInteger(0, n, OBJPROP_COLOR, StopLineColor);
      ObjectSetInteger(0, n, OBJPROP_BACK, true);
      ObjectSetInteger(0, n, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, n, OBJPROP_HIDDEN, true);
     }
   ObjectMove(0, n, 0, 0, r.stop);
   string txt=StringFormat("%s %s %s", T("Risk Calculator stop", "風控計算停損"),
                           (r.isBuy ? "BUY" : "SELL"), DoubleToString(r.stop, _Digits));
   ObjectSetString(0, n, OBJPROP_TEXT, txt);
   ObjectSetString(0, n, OBJPROP_TOOLTIP, txt);
  }

//+------------------------------------------------------------------+
//| 4. Refresh                                                       |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Panel content in three parts: result, notes with hints, details  |
//+------------------------------------------------------------------+
void BuildRows(const STradeCalc &r)
  {
   string cur=AccountInfoString(ACCOUNT_CURRENCY);
   string na ="-";
   color  sc =StatusColor(r.status);
   ClearRows();

   //--- 1. result
   g_headLots=(r.lots>0 ? LotsText(r.lots) : na);
   g_headClr =sc;
   PushRow(ROW_PAIR, T("LOTS", "手數"), g_headLots, C_VAL, sc, FONT_BIG);
   AddRow(T("Status", "狀態"), StatusText(r.status), sc);
   AddRow(T("Actual risk", "實際風險"),
          (r.lots>0 ? StringFormat("%.2f%% = %.2f %s", r.actualRiskPct, r.actualRisk, cur) : na), C_VAL);

   //--- 2. notes and what to do about them
   int n=ArraySize(r.codes);
   if(n>0)
      AddSep();
   for(int i=0; i<n; i++)
     {
      AddWide("- "+MsgText(r.codes[i], r), MsgColor(r.codes[i]));
      string hint=HintText(r.codes[i], r);
      if(hint!="")
         AddWide("  -> "+hint, C_HINT);
     }

   //--- 3. how the figures were reached
   string basis;
   if(StopMode==RG_STOP_ATR)
     {
      string tf=StringSubstr(EnumToString(ATRTimeframe==PERIOD_CURRENT ? (ENUM_TIMEFRAMES)_Period : ATRTimeframe), 7);
      basis=StringFormat("ATR(%d, %s) %s x %.2f", ATRPeriod, tf, (r.atr>0 ? DoubleToString(r.atr, _Digits) : na), ATRMultiplier);
     }
   else
      basis=StringFormat(T("Fixed %.0f pts", "固定 %.0f 點"), StopPoints);

   AddSep();
   AddRow(T("Target risk", "設定風險"),
          (r.riskMoney>0 ? StringFormat("%.2f%% = %.2f %s", RiskPercent, r.riskMoney, cur) : StringFormat("%.2f%%", RiskPercent)), C_VAL);
   AddRow(T("Loss / 1 lot", "每 1 手虧損"),
          (r.lossPerLot>0 ? StringFormat("%.2f %s", r.lossPerLot, cur) : na), C_VAL);
   AddRow(T("Entry", "進場價"),
          (r.entry>0 ? DoubleToString(r.entry, _Digits)+(r.isBuy ? " (Ask)" : " (Bid)") : na), C_VAL);
   AddRow(T("Stop", "停損價"),
          (r.stop>0 ? StringFormat(T("%s  (%s = %.0f pts)", "%s（%s = %.0f 點）"), DoubleToString(r.stop, _Digits),
                                   DoubleToString(r.stopDistance, _Digits), r.stopPoints) : na), C_VAL);
   AddRow(T("Stop basis", "停損依據"), basis, C_VAL);
   AddRow(T("Spread", "點差"),
          (r.stop>0 ? StringFormat(T("%.0f pts = %.1f%% of stop", "%.0f 點 = 停損的 %.1f%%"), r.spreadPoints, r.spreadPctOfSL) : na), C_VAL);
   AddRow(T("Margin", "保證金"),
          (r.margin>0 ? StringFormat(T("%.2f %s (free %.2f)", "%.2f %s（可用 %.2f）"), r.margin, cur, r.freeMargin) : na), C_VAL);
  }

//+------------------------------------------------------------------+
//| Log when side, status or notes change; a change of lots alone at |
//| most once a minute                                               |
//+------------------------------------------------------------------+
void LogState(const STradeCalc &r)
  {
   string codes=RG_CodesToString(r);
   string sig=(r.isBuy ? "B" : "S")+":"+IntegerToString((int)r.status)+":"+codes;
   datetime now=TimeLocal();
   bool changed  =(sig!=g_lastSig);
   bool lotsMoved=(MathAbs(r.lots-g_lastLots)>1e-10 && now-g_lastLotLog>=60);
   if(!changed && !lotsMoved)
      return;
   g_lastSig=sig;
   g_lastLots=r.lots;
   g_lastLotLog=now;

   string side=(r.isBuy ? "BUY" : "SELL");
   PrintFormat("%s %s status=%d lots=%s lossPerLot=%.2f risk=%.2f%s(%.2f%%) stop=%s dist=%.1fpts spread=%.1fpts atr=%s margin=%.2f codes=[%s]",
               _Symbol, side, (int)r.status, LotsText(r.lots), r.lossPerLot, r.actualRisk,
               AccountInfoString(ACCOUNT_CURRENCY), r.actualRiskPct, DoubleToString(r.stop, _Digits),
               r.stopPoints, r.spreadPoints, DoubleToString(r.atr, _Digits), r.margin, codes);
   if(!WriteCsvLog)
      return;

   int h=FileOpen("RiskCalculator_log.csv", FILE_READ|FILE_WRITE|FILE_CSV|FILE_ANSI|FILE_SHARE_READ, ',');
   if(h==INVALID_HANDLE)
     {
      Print("CSV log could not be opened, error ", GetLastError());
      return;
     }
   if(FileSize(h)==0)
      FileWrite(h, "time", "symbol", "side", "status", "lots", "loss_per_lot", "actual_risk", "actual_risk_pct",
                "stop", "stop_pts", "spread_pts", "atr", "margin", "codes");
   FileSeek(h, 0, SEEK_END);
   FileWrite(h, TimeToString(TimeTradeServer(), TIME_DATE|TIME_SECONDS), _Symbol, side, (int)r.status,
             LotsText(r.lots), DoubleToString(r.lossPerLot, 2), DoubleToString(r.actualRisk, 2),
             DoubleToString(r.actualRiskPct, 2), DoubleToString(r.stop, _Digits), DoubleToString(r.stopPoints, 1),
             DoubleToString(r.spreadPoints, 1), DoubleToString(r.atr, _Digits), DoubleToString(r.margin, 2), codes);
   FileClose(h);
  }

//+------------------------------------------------------------------+
//| Recalculate, then redraw the panel and the stop line, and log    |
//+------------------------------------------------------------------+
void Refresh(void)
  {
   STradeCalc r;
   g_guard.CalcTrade(g_isBuy, r);
   BuildRows(r);
   Render();
   UpdateStopLine(r);
   ChartRedraw(0);
   LogState(r);
  }

//+------------------------------------------------------------------+
//| 5. Events                                                        |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Expert initialization: check the inputs, set the scale, draw the |
//| panel                                                            |
//+------------------------------------------------------------------+
int OnInit(void)
  {
   SRiskSettings set;
   set.riskPercent     =RiskPercent;
   set.riskBase        =RiskBase;
   set.stopMode        =StopMode;
   set.fixedStopPoints =StopPoints;
   set.atrPeriod       =ATRPeriod;
   set.atrTimeframe    =ATRTimeframe;
   set.atrMultiplier   =ATRMultiplier;
   set.maxSpreadPctOfSL=MaxSpreadPctOfSL;

   string err="";
   if(PanelScale!=0 && (PanelScale<0.5 || PanelScale>3.0))
      err="PanelScale must be 0 (auto) or 0.5 to 3.0";
   if(err!="" || !CRiskGuard::ValidateSettings(set, err))
     {
      Print("Invalid input: ", err);
      return(INIT_PARAMETERS_INCORRECT);
     }
   if(!g_guard.Init(_Symbol, set))
     {
      Print("ATR could not be created, error ", GetLastError());
      return(INIT_FAILED);
     }

   if(PanelScale>0)
     {
      g_scale=PanelScale;
      g_dpi  =(int)MathRound(96*PanelScale);
     }
   else
     {
      g_dpi  =(int)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
      if(g_dpi<=0)
         g_dpi=96;
      g_scale=MathMax(1.0, g_dpi/96.0);
     }
   //--- a new symbol or timeframe starts with a fresh panel and log
   g_drawn=0;
   g_widthOpen=0;
   g_widthFold=0;
   g_lastSig="";
   g_lastLots=-1;

   CreatePanel();
   Refresh();
   EventSetTimer(1);
   PrintFormat("Risk Calculator %s started on %s (screen DPI %d, panel scale x%.2f)", RC_VERSION, _Symbol, g_dpi, g_scale);
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Expert deinitialization: stop the timer, delete the panel        |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   g_guard.Deinit();
   ObjectsDeleteAll(0, PFX);
   ChartRedraw(0);
  }

//+------------------------------------------------------------------+
//| Ticks recalculate at most every 500 ms; the 1-second timer       |
//| covers quiet markets                                             |
//+------------------------------------------------------------------+
void OnTick(void)
  {
   uint now=GetTickCount();
   if(now-g_lastCalcMs<500)
      return;
   g_lastCalcMs=now;
   Refresh();
  }

//+------------------------------------------------------------------+
//| Timer: recalculate once a second, also when no ticks arrive      |
//+------------------------------------------------------------------+
void OnTimer(void)
  {
   g_lastCalcMs=GetTickCount();
   Refresh();
  }

//+------------------------------------------------------------------+
//| Chart events: the BUY / SELL and fold buttons                    |
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id!=CHARTEVENT_OBJECT_CLICK)
      return;
   if(sparam==PFX+"dir")
      g_isBuy=!g_isBuy;
   else if(sparam==PFX+"fold")
      g_collapsed=!g_collapsed;
   else
      return;
   UpdateButtons();
   Refresh();
  }
//+------------------------------------------------------------------+

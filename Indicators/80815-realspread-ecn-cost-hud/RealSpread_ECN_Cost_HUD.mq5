//+------------------------------------------------------------------+
//|                                       RealSpread_ECN_Cost_HUD.mq5|
//|                                                Copyright by AIPID|
//+------------------------------------------------------------------+
#property copyright "Copyright by AIPID"
#property version   "1.00"
#property indicator_chart_window
#property indicator_plots   0
#property indicator_buffers 0

input double           InpLotSize                 = 0.01;               // Lot size to evaluate (1e-6 to 100000)
input double           InpEcnCommPerLotRT         = 7.00;               // ECN round-turn commission per 1.00 lot
input bool             InpModelTwoDealCentRound   = true;               // Model per-deal account-ccy rounding (entry + exit)
input ENUM_BASE_CORNER InpCorner                  = CORNER_RIGHT_UPPER; // HUD chart corner
input int              InpOffsetX                 = 16;                 // Horizontal margin (pixels, 0 to 4000)
input int              InpOffsetY                 = 24;                 // Vertical margin (pixels, 0 to 4000)
input int              InpFontSize                = 9;                  // Font size (6 to 16)
input bool             InpDarkTheme               = true;               // Dark HUD palette (false = Light)

#define HUD_ROWS 7
#define HUD_MAX_LABEL_LEN 63

string g_prefix          = "";
string g_last_digest     = "";
bool   g_headless_tester = false;

int ScalePx(const int base_px)
{
   int dpi = (int)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   if(dpi <= 0)
      dpi = 96;
   double scaled = MathRound((double)base_px * (double)dpi / 96.0);
   if(!MathIsValidNumber(scaled) || scaled < 0.0)
      return 0;
   if(scaled > 10000.0)
      return 10000;
   return (int)scaled;
}

string ClampLabelText(const string text, const int max_len = HUD_MAX_LABEL_LEN)
{
   if(max_len <= 3)
      return StringSubstr(text, 0, MathMax(0, max_len));
   if(StringLen(text) <= max_len)
      return text;
   return StringSubstr(text, 0, max_len - 3) + "...";
}

string FormatLot(const double lot)
{
   if(!MathIsValidNumber(lot))
      return "0.00";
   string s = DoubleToString(lot, 6);
   int dot = StringFind(s, ".");
   if(dot >= 0)
   {
      int len = StringLen(s);
      while(len > dot + 3 && StringGetCharacter(s, len - 1) == '0')
         len--;
      s = StringSubstr(s, 0, len);
   }
   return s;
}

string FormatMoney(const string ccy, const double val, const int decimals)
{
   if(!MathIsValidNumber(val))
      return "N/A";
   int d = MathMax(0, MathMin(8, decimals));
   double half_ulp = 0.5 * MathPow(10.0, -(double)d);
   bool neg = (val <= -half_ulp);
   double abs_val = (MathAbs(val) < half_ulp) ? 0.0 : MathAbs(val);
   string sign = neg ? "-" : "";
   string num = DoubleToString(abs_val, d);
   if(ccy == "USD")
      return sign + "$" + num;
   return sign + ccy + " " + num;
}

string FormatDistance(const double pts,
                      const bool is_forex,
                      const double pip_pts,
                      const double tick_pts,
                      const double point,
                      const int digits)
{
   if(!MathIsValidNumber(pts))
      return "N/A";
   if(is_forex)
      return StringFormat("%.1f pts (%.2f pips)", pts, (pip_pts > 0.0 ? pts / pip_pts : pts));
   if(tick_pts > 1.0001)
      return StringFormat("%.1f pts (%.2f ticks)", pts, pts / tick_pts);
   int d = MathMax(0, MathMin(8, digits));
   double px_delta = (MathIsValidNumber(point) && point > 0.0) ? (pts * point) : 0.0;
   return StringFormat("%.1f pts (%s px)", pts, DoubleToString(px_delta, d));
}

string BuildUniquePrefix()
{
   string base = "RSEC_HUD_" + IntegerToString(ChartID()) + "_" + IntegerToString((long)GetMicrosecondCount()) + "_";
   for(int seq = 0; seq < 10000; seq++)
   {
      string cand = base + IntegerToString(seq) + "_";
      if(ObjectFind(0, cand + "BG") < 0 && ObjectFind(0, cand + "R0") < 0)
         return cand;
   }
   return base + "99999_";
}

void GetPanelDimensions(const string &rows[],
                        int &out_w,
                        int &out_h,
                        int &out_row_h,
                        int &out_pad_x,
                        int &out_pad_y)
{
   double font_scale = (double)InpFontSize / 9.0;
   out_pad_x = ScalePx(10);
   out_pad_y = ScalePx(8);
   out_row_h = (int)MathRound((double)ScalePx(17) * font_scale);
   if(out_row_h < 14)
      out_row_h = 14;

   int max_text_w = 0;
   int max_text_h = 0;
   int max_chars  = 0;

   bool font_ok = TextSetFont("Consolas", -InpFontSize * 10, FW_NORMAL);
   for(int i = 0; i < HUD_ROWS; i++)
   {
      int slen = StringLen(rows[i]);
      if(slen > max_chars)
         max_chars = slen;

      if(font_ok)
      {
         uint tw = 0, th = 0;
         if(TextGetSize(rows[i], tw, th))
         {
            if((int)tw > max_text_w)
               max_text_w = (int)tw;
            if((int)th > max_text_h)
               max_text_h = (int)th;
         }
      }
   }

   if(max_text_h > 0)
   {
      int measured_row_h = max_text_h + ScalePx(4);
      if(measured_row_h > out_row_h)
         out_row_h = measured_row_h;
   }

   int est_char_w = (int)MathCeil((double)ScalePx(8) * font_scale);
   int est_text_w = max_chars * MathMax(5, est_char_w);
   int content_w  = (max_text_w > 0) ? (max_text_w + ScalePx(8)) : est_text_w;
   int min_w      = (int)MathRound((double)ScalePx(240) * font_scale);

   out_w = MathMax(min_w, content_w + out_pad_x * 2);
   out_h = out_pad_y * 2 + HUD_ROWS * out_row_h + ScalePx(4);
}

void ComputeTopLeft(const int panel_w, const int panel_h, int &out_x, int &out_y)
{
   int chart_w = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
   int chart_h = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);
   if(chart_w <= 0) chart_w = 800;
   if(chart_h <= 0) chart_h = 600;

   int mx = ScalePx(InpOffsetX);
   int my = ScalePx(InpOffsetY);

   switch(InpCorner)
   {
      case CORNER_RIGHT_UPPER:
         out_x = chart_w - panel_w - mx;
         out_y = my;
         break;
      case CORNER_LEFT_LOWER:
         out_x = mx;
         out_y = chart_h - panel_h - my;
         break;
      case CORNER_RIGHT_LOWER:
         out_x = chart_w - panel_w - mx;
         out_y = chart_h - panel_h - my;
         break;
      default:
         out_x = mx;
         out_y = my;
         break;
   }

   int max_x = MathMax(4, chart_w - panel_w - 4);
   int max_y = MathMax(4, chart_h - panel_h - 4);
   out_x = MathMin(MathMax(4, out_x), max_x);
   out_y = MathMin(MathMax(4, out_y), max_y);
}

bool EnsureObjectsCreated()
{
   bool recreated = false;

   string bg_name = g_prefix + "BG";
   if(ObjectFind(0, bg_name) < 0)
   {
      ObjectsDeleteAll(0, g_prefix);
      if(ObjectCreate(0, bg_name, OBJ_RECTANGLE_LABEL, 0, 0, 0))
      {
         ObjectSetInteger(0, bg_name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
         ObjectSetInteger(0, bg_name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
         ObjectSetInteger(0, bg_name, OBJPROP_BACK, false);
         ObjectSetInteger(0, bg_name, OBJPROP_SELECTABLE, false);
         ObjectSetInteger(0, bg_name, OBJPROP_SELECTED, false);
         ObjectSetInteger(0, bg_name, OBJPROP_HIDDEN, true);
         ObjectSetInteger(0, bg_name, OBJPROP_ZORDER, 10);
         recreated = true;
      }
   }

   for(int i = 0; i < HUD_ROWS; i++)
   {
      string lbl = g_prefix + "R" + IntegerToString(i);
      if(ObjectFind(0, lbl) < 0)
      {
         if(ObjectCreate(0, lbl, OBJ_LABEL, 0, 0, 0))
         {
            ObjectSetInteger(0, lbl, OBJPROP_CORNER, CORNER_LEFT_UPPER);
            ObjectSetInteger(0, lbl, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
            ObjectSetString(0, lbl, OBJPROP_FONT, "Consolas");
            ObjectSetInteger(0, lbl, OBJPROP_FONTSIZE, InpFontSize);
            ObjectSetInteger(0, lbl, OBJPROP_BACK, false);
            ObjectSetInteger(0, lbl, OBJPROP_SELECTABLE, false);
            ObjectSetInteger(0, lbl, OBJPROP_SELECTED, false);
            ObjectSetInteger(0, lbl, OBJPROP_HIDDEN, true);
            ObjectSetInteger(0, lbl, OBJPROP_ZORDER, 11);
            recreated = true;
         }
      }
   }

   return recreated;
}

void LayoutAndPaintHUD(const string &rows[], const color &row_colors[], const bool force_redraw)
{
   int panel_w = 0, panel_h = 0, row_h = 0, pad_x = 0, pad_y = 0;
   GetPanelDimensions(rows, panel_w, panel_h, row_h, pad_x, pad_y);

   int x0 = 0, y0 = 0;
   ComputeTopLeft(panel_w, panel_h, x0, y0);

   color bg_clr     = InpDarkTheme ? C'18,22,28'    : C'246,248,250';
   color border_clr = InpDarkTheme ? C'58,68,82'    : C'192,200,212';

   bool recreated = EnsureObjectsCreated();

   string digest = IntegerToString(x0) + "|" + IntegerToString(y0) + "|" +
                   IntegerToString(panel_w) + "|" + IntegerToString(panel_h) + "|" +
                   IntegerToString((long)bg_clr) + "|";
   for(int i = 0; i < HUD_ROWS; i++)
      digest += rows[i] + ":" + IntegerToString((long)row_colors[i]) + "|";

   if(!recreated && !force_redraw && digest == g_last_digest)
      return;

   string bg_name = g_prefix + "BG";
   ObjectSetInteger(0, bg_name, OBJPROP_XDISTANCE, x0);
   ObjectSetInteger(0, bg_name, OBJPROP_YDISTANCE, y0);
   ObjectSetInteger(0, bg_name, OBJPROP_XSIZE, panel_w);
   ObjectSetInteger(0, bg_name, OBJPROP_YSIZE, panel_h);
   ObjectSetInteger(0, bg_name, OBJPROP_BGCOLOR, bg_clr);
   ObjectSetInteger(0, bg_name, OBJPROP_COLOR, border_clr);

   for(int i = 0; i < HUD_ROWS; i++)
   {
      string lbl = g_prefix + "R" + IntegerToString(i);
      int ry = y0 + pad_y + i * row_h + (i > 0 ? ScalePx(3) : 0);
      ObjectSetInteger(0, lbl, OBJPROP_XDISTANCE, x0 + pad_x);
      ObjectSetInteger(0, lbl, OBJPROP_YDISTANCE, ry);
      ObjectSetString(0, lbl, OBJPROP_TEXT, rows[i]);
      ObjectSetInteger(0, lbl, OBJPROP_COLOR, row_colors[i]);
   }

   g_last_digest = digest;
   ChartRedraw(0);
}

void UpdateHUD(const bool force_redraw)
{
   if(g_headless_tester)
      return;

   double point  = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   int    digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);

   ENUM_SYMBOL_CALC_MODE calc_mode = (ENUM_SYMBOL_CALC_MODE)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_CALC_MODE);
   ENUM_SYMBOL_SECTOR    sector    = (ENUM_SYMBOL_SECTOR)SymbolInfoInteger(_Symbol, SYMBOL_SECTOR);
   bool   is_forex = (calc_mode == SYMBOL_CALC_MODE_FOREX || calc_mode == SYMBOL_CALC_MODE_FOREX_NO_LEVERAGE);
   if(sector != SECTOR_UNDEFINED && sector != SECTOR_CURRENCY)
      is_forex = false;
   if(is_forex)
   {
      string base_up = SymbolInfoString(_Symbol, SYMBOL_CURRENCY_BASE);
      StringToUpper(base_up);
      if(base_up == "XAU" || base_up == "XAG" || base_up == "XPT" || base_up == "XPD" ||
         base_up == "BTC" || base_up == "ETH" || base_up == "LTC" || base_up == "XRP" ||
         base_up == "SOL" || base_up == "DOGE")
         is_forex = false;
   }
   double pip_pts  = (is_forex && (digits == 3 || digits == 5)) ? 10.0 : 1.0;

   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   long   raw_spread_i = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);

   bool   has_quote  = false;
   double spread_pts = 0.0;
   if(point > 0.0 && MathIsValidNumber(point) && MathIsValidNumber(ask) && MathIsValidNumber(bid) && ask > 0.0 && bid > 0.0)
   {
      has_quote  = true;
      spread_pts = (ask >= bid) ? ((ask - bid) / point) : 0.0;
   }
   else if(raw_spread_i > 0)
   {
      has_quote  = true;
      spread_pts = (double)raw_spread_i;
   }
   if(!MathIsValidNumber(spread_pts) || spread_pts < 0.0)
   {
      spread_pts = 0.0;
      has_quote  = false;
   }

   double tick_size = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double tick_pts  = (point > 0.0 && MathIsValidNumber(point) && tick_size > 0.0 && MathIsValidNumber(tick_size))
                      ? (tick_size / point)
                      : 1.0;
   if(!MathIsValidNumber(tick_pts) || tick_pts <= 0.0)
      tick_pts = 1.0;

   double tv_base = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double tv_loss = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE_LOSS);
   double tv_prof = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE_PROFIT);
   if(!MathIsValidNumber(tv_base) || tv_base <= 0.0) tv_base = 0.0;
   if(!MathIsValidNumber(tv_loss) || tv_loss <= 0.0) tv_loss = tv_base;
   if(!MathIsValidNumber(tv_prof) || tv_prof <= 0.0) tv_prof = tv_base;
   if(tv_loss <= 0.0) tv_loss = tv_prof;
   if(tv_prof <= 0.0) tv_prof = tv_loss;

   double pt_val_loss_lot = (point > 0.0 && MathIsValidNumber(point) && tick_size > 0.0 && MathIsValidNumber(tick_size) && tv_loss > 0.0)
                            ? (tv_loss * (point / tick_size))
                            : 0.0;
   double pt_val_prof_lot = (point > 0.0 && MathIsValidNumber(point) && tick_size > 0.0 && MathIsValidNumber(tick_size) && tv_prof > 0.0)
                            ? (tv_prof * (point / tick_size))
                            : 0.0;
   if(!MathIsValidNumber(pt_val_loss_lot) || pt_val_loss_lot <= 0.0) pt_val_loss_lot = 0.0;
   if(!MathIsValidNumber(pt_val_prof_lot) || pt_val_prof_lot <= 0.0) pt_val_prof_lot = 0.0;

   string ccy = AccountInfoString(ACCOUNT_CURRENCY);
   int    ccy_digits = 2;
   if(ccy == "")
   {
      ccy        = "USD";
      ccy_digits = 2;
   }
   else
   {
      ccy_digits = (int)MathMax(0, MathMin(8, (int)AccountInfoInteger(ACCOUNT_CURRENCY_DIGITS)));
   }
   int exact_digits = MathMin(8, ccy_digits + 1);
   double ccy_scale = MathPow(10.0, (double)ccy_digits);

   double comm_exact = InpEcnCommPerLotRT * InpLotSize;
   if(!MathIsValidNumber(comm_exact) || comm_exact < 0.0)
      comm_exact = 0.0;

   double comm_rt = comm_exact;
   if(InpModelTwoDealCentRound && comm_exact > 0.0 && MathIsValidNumber(ccy_scale) && ccy_scale > 0.0)
   {
      double half_side    = 0.5 * comm_exact;
      double side_rounded = MathRound(half_side * ccy_scale + 1e-9) / ccy_scale;
      if(MathIsValidNumber(side_rounded) && side_rounded >= 0.0)
         comm_rt = 2.0 * side_rounded;
   }

   double eff_rate_lot = (InpLotSize > 0.0) ? (comm_rt / InpLotSize) : 0.0;
   double round_pct    = (comm_exact > DBL_MIN) ? (((comm_rt - comm_exact) / comm_exact) * 100.0) : 0.0;
   if(!MathIsValidNumber(eff_rate_lot)) eff_rate_lot = 0.0;
   if(!MathIsValidNumber(round_pct))    round_pct    = 0.0;

   bool round_distorted = (InpModelTwoDealCentRound &&
                           (MathAbs(round_pct) > 0.5 || (comm_exact > DBL_MIN && comm_rt <= 0.0)));
   if(MathAbs(round_pct) < 0.05)
      round_pct = 0.0;

   double val_per_pt_loss = pt_val_loss_lot * InpLotSize;
   double val_per_pt_prof = pt_val_prof_lot * InpLotSize;
   bool   has_loss_val    = (MathIsValidNumber(val_per_pt_loss) && val_per_pt_loss > DBL_MIN);
   bool   has_prof_val    = (MathIsValidNumber(val_per_pt_prof) && val_per_pt_prof > DBL_MIN);

   double spread_cost = (has_quote && has_loss_val) ? (spread_pts * val_per_pt_loss) : 0.0;
   double total_cost  = spread_cost + comm_rt;
   if(!MathIsValidNumber(spread_cost) || !MathIsValidNumber(total_cost))
   {
      has_loss_val = false;
      spread_cost  = 0.0;
      total_cost   = comm_rt;
   }

   double comm_be_pts  = (val_per_pt_prof > 0.0 && val_per_pt_prof > DBL_MIN && MathIsValidNumber(val_per_pt_prof))
                         ? (comm_rt / val_per_pt_prof)
                         : 0.0;
   double total_be_pts = (has_quote && has_prof_val) ? (spread_pts + comm_be_pts) : 0.0;
   if(!MathIsValidNumber(comm_be_pts) || comm_be_pts < 0.0 || !MathIsValidNumber(total_be_pts) || total_be_pts < 0.0)
   {
      has_prof_val = false;
      comm_be_pts  = 0.0;
      total_be_pts = 0.0;
   }

   color hdr_clr  = InpDarkTheme ? C'245,190,82'  : C'24,64,128';
   color txt_clr  = InpDarkTheme ? C'224,230,238' : C'24,30,38';
   color warn_clr = InpDarkTheme ? C'255,148,92'  : C'180,68,12';
   color ok_clr   = InpDarkTheme ? C'108,214,154' : C'22,128,68';

   string rows[HUD_ROWS];
   color  clrs[HUD_ROWS];

   rows[0] = ClampLabelText(StringFormat("ECN COST HUD | %s | %sL", _Symbol, FormatLot(InpLotSize)));
   clrs[0] = hdr_clr;

   if(!has_quote)
      rows[1] = ClampLabelText("Spread: waiting quote");
   else
      rows[1] = ClampLabelText(StringFormat("Spread: %s | %s",
                                            FormatDistance(spread_pts, is_forex, pip_pts, tick_pts, point, digits),
                                            has_loss_val ? FormatMoney(ccy, spread_cost, ccy_digits) : "N/A"));
   clrs[1] = txt_clr;

   if(InpModelTwoDealCentRound)
   {
      rows[2] = ClampLabelText(StringFormat("ECN RT: %s (Exact %s)",
                                            FormatMoney(ccy, comm_rt, ccy_digits),
                                            FormatMoney(ccy, comm_exact, exact_digits)));
      rows[3] = ClampLabelText(StringFormat("Eff/Lot: %s/L (%+.1f%% round)",
                                            FormatMoney(ccy, eff_rate_lot, ccy_digits), round_pct));
   }
   else
   {
      rows[2] = ClampLabelText(StringFormat("ECN RT: %s (exact mode)",
                                            FormatMoney(ccy, comm_exact, exact_digits)));
      rows[3] = ClampLabelText(StringFormat("Eff/Lot: %s/L (no round)",
                                            FormatMoney(ccy, eff_rate_lot, ccy_digits)));
   }
   clrs[2] = round_distorted ? warn_clr : ok_clr;
   clrs[3] = round_distorted ? warn_clr : txt_clr;

   rows[4] = ClampLabelText(StringFormat("Total Cost: %s (Sprd+ECN)",
                                         (has_quote && has_loss_val) ? FormatMoney(ccy, total_cost, ccy_digits) : "N/A"));
   clrs[4] = txt_clr;

   rows[5] = ClampLabelText(has_prof_val
                            ? ("Comm BE: " + FormatDistance(comm_be_pts, is_forex, pip_pts, tick_pts, point, digits))
                            : "Comm BE: waiting tick value");
   clrs[5] = ok_clr;

   if(!has_quote)
      rows[6] = ClampLabelText("Full BE: waiting quote");
   else if(!has_prof_val)
      rows[6] = ClampLabelText("Full BE: waiting tick value");
   else
      rows[6] = ClampLabelText("Full BE: " + FormatDistance(total_be_pts, is_forex, pip_pts, tick_pts, point, digits));
   clrs[6] = hdr_clr;

   LayoutAndPaintHUD(rows, clrs, force_redraw);
}

int OnInit()
{
   if(!MathIsValidNumber(InpLotSize) || InpLotSize < 1e-6 || InpLotSize > 100000.0)
   {
      Print("[RealSpread_ECN_Cost_HUD] Invalid InpLotSize: allowed range 1e-6..100000.");
      return INIT_PARAMETERS_INCORRECT;
   }
   if(!MathIsValidNumber(InpEcnCommPerLotRT) || InpEcnCommPerLotRT < 0.0 || InpEcnCommPerLotRT > 1000000.0)
   {
      Print("[RealSpread_ECN_Cost_HUD] Invalid InpEcnCommPerLotRT: allowed range 0..1000000.");
      return INIT_PARAMETERS_INCORRECT;
   }
   if(InpFontSize < 6 || InpFontSize > 16)
   {
      Print("[RealSpread_ECN_Cost_HUD] Invalid InpFontSize: allowed range 6..16.");
      return INIT_PARAMETERS_INCORRECT;
   }
   if(InpOffsetX < 0 || InpOffsetX > 4000 || InpOffsetY < 0 || InpOffsetY > 4000)
   {
      Print("[RealSpread_ECN_Cost_HUD] Invalid offsets: allowed range 0..4000.");
      return INIT_PARAMETERS_INCORRECT;
   }

   g_headless_tester = (bool)(MQLInfoInteger(MQL_OPTIMIZATION) ||
                              (MQLInfoInteger(MQL_TESTER) && !MQLInfoInteger(MQL_VISUAL_MODE)));
   g_last_digest     = "";
   g_prefix          = "";

   if(!g_headless_tester)
   {
      g_prefix = BuildUniquePrefix();
      EventSetTimer(1);
      UpdateHUD(true);
   }

   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   if(!g_headless_tester)
   {
      EventKillTimer();
      if(g_prefix != "")
         ObjectsDeleteAll(0, g_prefix);
      g_last_digest = "";
      ChartRedraw(0);
   }
}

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
   if(!g_headless_tester)
      UpdateHUD(false);
   return rates_total;
}

void OnTimer()
{
   if(!g_headless_tester)
      UpdateHUD(false);
}

void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
{
   if(!g_headless_tester && id == CHARTEVENT_CHART_CHANGE)
      UpdateHUD(false);
}
//+------------------------------------------------------------------+

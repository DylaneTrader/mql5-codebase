#property copyright   "by Ultimate Trading"
#property version     "1.00"
#property description "Position size calculator with draggable entry, stop loss and take profit lines."
#property description "Shows the exact lot for your risk, the risk/reward ratio, money at risk and the margin needed."
#property indicator_chart_window
#property indicator_plots 0

#include <Canvas\Canvas.mqh>

enum RiskType
  {
   RISK_BALANCE,   // % of balance
   RISK_EQUITY,    // % of equity
   RISK_MONEY      // Fixed money
  };

enum PanelSide
  {
   SIDE_LEFT,      // Left
   SIDE_RIGHT      // Right
  };

input group "Risk"
input RiskType RiskMode       = RISK_BALANCE;     // Risk based on
input double   RiskPercent    = 1.0;              // Risk %
input double   RiskMoney      = 50.0;             // Fixed money risk
input double   RiskStep       = 0.25;             // Step of the - / + buttons (% or 10% of the money)
input double   Commission     = 0.0;              // Commission per lot, round turn (account currency)

input group "Lines"
input double   StartSL        = 1.5;              // First stop distance (x ATR)
input double   StartRR        = 2.0;              // First take profit (x stop distance)
input color    EntryColor     = C'160,170,190';   // Entry line
input color    StopColor      = C'255,77,106';    // Stop loss line
input color    TargetColor    = C'0,214,143';     // Take profit line
input bool     ShowLineLabels = false;            // Text next to the lines

input group "Panel"
input PanelSide Side          = SIDE_RIGHT;       // Panel side
input int      OffsetX        = 12;               // Distance from the side (px)
input int      OffsetY        = 30;               // Distance from the top (px)
input double   PanelScale     = 1.0;              // Panel size

#define PW   300.0
#define HDR  50.0
#define PH   500.0

#define C_BG      C'12,16,24'
#define C_BORDER  C'38,46,64'
#define C_CARD    C'19,25,37'
#define C_CARD2   C'29,36,52'
#define C_TRACK   C'38,46,63'
#define C_TEXT    C'229,234,242'
#define C_MUTED   C'122,136,158'
#define C_DIM     C'88,102,124'
#define C_AMBER   C'251,191,36'
#define C_GOLD    C'255,200,80'
#define C_TEAL    C'45,212,191'
#define C_CYAN    C'34,211,238'

#define AL_LC   (TA_LEFT | TA_VCENTER)
#define AL_RC   (TA_RIGHT | TA_VCENTER)
#define AL_CC   (TA_CENTER | TA_VCENTER)

string   pre = "PSC_";
string   lnEntry, lnStop, lnTarget, panelName;
bool     followMarket = true;   // entry sticks to the market price until you drag it
bool     needReset = false;
int      atrHandle = INVALID_HANDLE;
datetime lastBarTime = 0;
double   riskPct, riskCash;

// panel
CCanvas  cv;
bool     cvOk = false, minimized = false, dragging = false, blocking = false, moved = false;
double   sc = 1.0;
int      px = 0, py = 0, dx = 0, dy = 0, prevMouse = 0;
long     savedScroll = 1;
uint     lastDraw = 0;

// last calculation, shown by the panel
int      rDir = 1;
double   rEntry = 0, rStop = 0, rTarget = 0, rLot = 0, rRisk = 0, rLoss = 0, rProfit = 0, rRR = 0, rMargin = 0;
string   rWarn = "";

int OnInit()
  {
   lnEntry   = pre + "Entry";
   lnStop    = pre + "Stop";
   lnTarget  = pre + "Target";
   panelName = pre + "Panel";

   if(RiskMode != RISK_MONEY && RiskPercent <= 0)
     {
      Print("Position Size Calculator: risk % must be above zero");
      return INIT_PARAMETERS_INCORRECT;
     }
   riskPct  = RiskPercent;
   riskCash = RiskMoney;

   atrHandle = iATR(_Symbol, _Period, 14);

   // the lines stay when you only change the timeframe or the inputs
   if(ObjectFind(0, lnEntry) < 0 || ObjectFind(0, lnStop) < 0 || ObjectFind(0, lnTarget) < 0)
      needReset = true;
   else
      followMarket = (StringFind(ObjectGetString(0, lnEntry, OBJPROP_TEXT), "market") >= 0);

   double dpi = (double)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   sc = MathMax(0.6, PanelScale) * MathMax(1.0, dpi / 96.0);
   ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, true);
   PanelCreate();

   IndicatorSetString(INDICATOR_SHORTNAME, "Position Size Calculator");
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   if(cvOk)
      cv.Destroy();
   ObjectsDeleteAll(0, pre + "T_");
   if(reason != REASON_CHARTCHANGE && reason != REASON_PARAMETERS && reason != REASON_RECOMPILE)
     {
      ObjectDelete(0, lnEntry);
      ObjectDelete(0, lnStop);
      ObjectDelete(0, lnTarget);
     }
   if(blocking)
      ChartSetInteger(0, CHART_MOUSE_SCROLL, savedScroll);
   if(atrHandle != INVALID_HANDLE)
      IndicatorRelease(atrHandle);
   ChartRedraw();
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
   if(rates_total < 20)
      return 0;
   lastBarTime = time[rates_total - 1];

   if(needReset)
     {
      if(BarsCalculated(atrHandle) < 2)
         return 0;
      ResetLines();
      needReset = false;
     }

   Calculate();
   PanelDraw(false);
   return rates_total;
  }

void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   if(id == CHARTEVENT_OBJECT_DRAG || id == CHARTEVENT_OBJECT_CHANGE)
     {
      if(sparam != lnEntry && sparam != lnStop && sparam != lnTarget)
         return;
      // moving the entry line by hand turns it into a pending price
      if(sparam == lnEntry && followMarket)
        {
         followMarket = false;
         ObjectSetString(0, lnEntry, OBJPROP_TEXT, "Entry (pending)");
        }
      Calculate();
      PanelDraw(true);
      return;
     }

   if(id == CHARTEVENT_CHART_CHANGE)
     {
      PanelPlace();
      Calculate();
      PanelDraw(true);
      return;
     }

   if(id == CHARTEVENT_MOUSE_MOVE && cvOk)
      Mouse((int)lparam, (int)dparam, (int)StringToInteger(sparam));
  }

// ---------- lines and calculation ----------

void ResetLines()
  {
   double atr[1];
   double dist = 200 * _Point;
   if(CopyBuffer(atrHandle, 0, 1, 1, atr) == 1 && atr[0] > 0)
      dist = atr[0] * StartSL;

   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   followMarket = true;
   MakeLine(lnEntry, ask, EntryColor, STYLE_SOLID, "Entry (market)");
   MakeLine(lnStop, ask - dist, StopColor, STYLE_DASH, "Stop loss");
   MakeLine(lnTarget, ask + dist * StartRR, TargetColor, STYLE_DASH, "Take profit");

   // objects created after the panel are drawn over it, so bring the panel back on top
   PanelCreate();
  }

// puts the stop and the target on the other side of the entry
void FlipSide()
  {
   double entry  = ObjectGetDouble(0, lnEntry, OBJPROP_PRICE);
   double stop   = ObjectGetDouble(0, lnStop, OBJPROP_PRICE);
   double target = ObjectGetDouble(0, lnTarget, OBJPROP_PRICE);
   ObjectSetDouble(0, lnStop, OBJPROP_PRICE, 2 * entry - stop);
   ObjectSetDouble(0, lnTarget, OBJPROP_PRICE, 2 * entry - target);
  }

void Calculate()
  {
   if(ObjectFind(0, lnEntry) < 0 || ObjectFind(0, lnStop) < 0 || ObjectFind(0, lnTarget) < 0)
      ResetLines();

   double entry  = ObjectGetDouble(0, lnEntry, OBJPROP_PRICE);
   double stop   = ObjectGetDouble(0, lnStop, OBJPROP_PRICE);
   double target = ObjectGetDouble(0, lnTarget, OBJPROP_PRICE);

   // stop below the entry means a buy, above means a sell
   int dir = (stop < entry) ? 1 : -1;
   if(followMarket)
     {
      entry = (dir > 0) ? SymbolInfoDouble(_Symbol, SYMBOL_ASK) : SymbolInfoDouble(_Symbol, SYMBOL_BID);
      ObjectSetDouble(0, lnEntry, OBJPROP_PRICE, entry);
      dir = (stop < entry) ? 1 : -1;
     }

   ENUM_ORDER_TYPE type = (dir > 0) ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
   double minLot  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double maxLot  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   double lotStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   if(lotStep <= 0)
      lotStep = 0.01;

   rDir = dir;
   rEntry = entry;
   rStop = stop;
   rTarget = target;
   rRisk = RiskAmount();
   rLot = 0;
   rLoss = 0;
   rProfit = 0;
   rRR = 0;
   rMargin = 0;
   rWarn = "";

   double p = 0, lossPerLot = 0;
   if(MathAbs(entry - stop) >= _Point && OrderCalcProfit(type, _Symbol, 1.0, entry, stop, p) && p < 0)
      lossPerLot = -p + Commission;

   if(lossPerLot <= 0)
      rWarn = "Move the stop loss away from the entry";
   else
     {
      double lot = MathFloor(rRisk / lossPerLot / lotStep + 1e-9) * lotStep;
      if(lot < minLot)
        {
         lot = minLot;
         rWarn = "Below the minimum lot: the real risk is higher";
        }
      if(lot > maxLot)
         lot = maxLot;
      rLot  = NormalizeDouble(lot, LotDigits());
      rLoss = rLot * lossPerLot;

      if((target - entry) * dir > 0)
        {
         if(OrderCalcProfit(type, _Symbol, rLot, entry, target, p))
            rProfit = p - Commission * rLot;
         rRR = MathAbs(target - entry) / MathAbs(entry - stop);
        }
      else if(rWarn == "")
         rWarn = "The take profit is on the wrong side";

      if(!OrderCalcMargin(type, _Symbol, rLot, entry, rMargin))
         rMargin = 0;
      else if(rWarn == "" && rMargin > AccountInfoDouble(ACCOUNT_MARGIN_FREE))
         rWarn = "Not enough free margin for this lot";
     }

   if(ShowLineLabels)
     {
      datetime t = lastBarTime + 3 * PeriodSeconds();
      Tag("T_stop", t, stop, "SL  " + Pips(MathAbs(entry - stop)) + "   -" + Num(rLoss), StopColor);
      Tag("T_target", t, target, "TP  " + Pips(MathAbs(target - entry)) + "   +" + Num(rProfit), TargetColor);
      Tag("T_entry", t, entry, (dir > 0 ? "BUY  " : "SELL  ") + DoubleToString(rLot, LotDigits()), EntryColor);
     }
  }

double RiskAmount()
  {
   if(RiskMode == RISK_MONEY)
      return riskCash;
   double base = (RiskMode == RISK_EQUITY) ? AccountInfoDouble(ACCOUNT_EQUITY) : AccountInfoDouble(ACCOUNT_BALANCE);
   return base * riskPct / 100.0;
  }

void ChangeRisk(int sign)
  {
   if(RiskMode == RISK_MONEY)
     {
      double step = MathMax(1.0, RiskMoney * 0.1);
      riskCash = MathMax(step, riskCash + sign * step);
     }
   else
     {
      double step = MathMax(0.01, RiskStep);
      riskPct = MathMin(20.0, MathMax(step, riskPct + sign * step));
     }
  }

// ---------- panel ----------

void PanelCreate()
  {
   if(cvOk)
     {
      cv.Destroy();
      cvOk = false;
     }
   ObjectDelete(0, panelName);
   int w = (int)MathRound(PW * sc), h = (int)MathRound((minimized ? HDR : PH) * sc);
   if(!cv.CreateBitmapLabel(0, 0, panelName, px, py, w, h, COLOR_FORMAT_ARGB_NORMALIZE))
     {
      Print("Position Size Calculator: could not create the panel, error ", GetLastError());
      return;
     }
   cvOk = true;
   ObjectSetInteger(0, panelName, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, panelName, OBJPROP_HIDDEN, true);
   ObjectSetString(0, panelName, OBJPROP_TOOLTIP, "\n");
   PanelPlace();
   PanelDraw(true);
  }

void PanelPlace()
  {
   if(!cvOk)
      return;
   int cw = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
   int ch = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);
   int w = cv.Width(), h = cv.Height();
   if(!moved)
     {
      px = (Side == SIDE_RIGHT) ? cw - w - (int)(OffsetX * sc) : (int)(OffsetX * sc);
      py = (int)(OffsetY * sc);
     }
   px = MathMax(0, MathMin(px, cw - w));
   py = MathMax(0, MathMin(py, ch - h));
   ObjectSetInteger(0, panelName, OBJPROP_XDISTANCE, px);
   ObjectSetInteger(0, panelName, OBJPROP_YDISTANCE, py);
  }

void PanelDraw(bool force)
  {
   if(!cvOk)
      return;
   uint now = GetTickCount();
   if(!force && now - lastDraw < 250)
      return;
   lastDraw = now;

   cv.Erase(0);
   double H = minimized ? HDR : PH;
   color dc = (rDir > 0) ? TargetColor : StopColor;
   string cur = AccountInfoString(ACCOUNT_CURRENCY);

   RR(0, 0, PW, H, 14, Ac(C_BG, 246));
   RRS(0, 0, PW, H, 14, Ac(C_BORDER), 1.0);

   // header
   RRG(14, 13, 24, 24, 7, Ac(C_TEAL), Ac(C_CYAN), 1);
   Txt(26, 25, "%", 12, Ac(clrWhite), AL_CC, FW_BOLD);
   Txt(46, 18, "POSITION", 13, Ac(C_TEXT), AL_LC, FW_BOLD);
   Txt(46 + TxtW("POSITION", 13, FW_BOLD) + 5, 18, "SIZE", 13, Ac(C_TEAL), AL_LC, FW_BOLD);
   Txt(46, 36, _Symbol + "  |  " + StringSubstr(EnumToString(_Period), 7), 9, Ac(C_MUTED), AL_LC);
   string pill = (rDir > 0 ? "BUY" : "SELL");
   if(minimized)
      pill += "  " + DoubleToString(rLot, LotDigits());
   PillR(PW - 42, 25, pill, 9, Ac(dc, 50), Ac(dc));
   RR(PW - 34, 14, 22, 22, 7, Ac(C_CARD2));
   Txt(PW - 23, 25, minimized ? "+" : "-", 13, Ac(C_TEXT), AL_CC, FW_BOLD);
   if(minimized)
     {
      cv.Update(true);
      return;
     }
   RRG(14, HDR - 1.5, PW - 28, 1.5, 0.75, Ac(C_TEAL, 230), Ac(C_CYAN, 25), 1);

   // lot size and risk
   double y = 58;
   RR(12, y, PW - 24, 86, 12, Ac(C_CARD));
   Txt(24, y + 16, "LOT SIZE", 9, Ac(C_MUTED), AL_LC, FW_SEMIBOLD);
   string lot = DoubleToString(rLot, LotDigits());
   Txt(23, y + 48, lot, 28, Ac(C_GOLD), AL_LC, FW_BOLD);
   Txt(24 + TxtW(lot, 28, FW_BOLD) + 6, y + 54, "lots", 11, Ac(C_MUTED), AL_LC);
   Txt(24, y + 74, "min " + DoubleToString(SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN), LotDigits()) +
       "  |  step " + DoubleToString(SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP), LotDigits()), 8.5, Ac(C_DIM), AL_LC);

   double cx = PW - 77;
   Txt(cx, y + 16, "RISK", 9, Ac(C_MUTED), AL_CC, FW_SEMIBOLD);
   RR(PW - 132, y + 33, 22, 22, 7, Ac(C_CARD2));
   Txt(PW - 121, y + 44, "-", 13, Ac(C_TEXT), AL_CC, FW_BOLD);
   RR(PW - 44, y + 33, 22, 22, 7, Ac(C_CARD2));
   Txt(PW - 33, y + 44, "+", 13, Ac(C_TEXT), AL_CC, FW_BOLD);
   string rv = (RiskMode == RISK_MONEY) ? DoubleToString(riskCash, 0) : DoubleToString(riskPct, 2) + "%";
   Txt(cx, y + 44, rv, 14, Ac(C_TEXT), AL_CC, FW_BOLD);
   Txt(cx, y + 70, Num(rRisk) + " " + cur, 9, Ac(C_MUTED), AL_CC);

   // risk / reward bar
   y = 152;
   RR(12, y, PW - 24, 52, 12, Ac(C_CARD));
   Txt(24, y + 15, "RISK : REWARD", 9, Ac(C_MUTED), AL_LC, FW_SEMIBOLD);
   Txt(PW - 24, y + 15, rRR > 0 ? "1 : " + DoubleToString(rRR, 2) : "-", 11, Ac(C_TEXT), AL_RC, FW_BOLD);
   double bx = 24, bw = PW - 48, by = y + 32;
   if(rRR > 0)
     {
      double split = MathMax(6.0, MathMin(bw - 6.0, bw / (1.0 + rRR)));
      RR(bx, by, split - 1.5, 8, 4, Ac(StopColor, 225));
      RR(bx + split + 1.5, by, bw - split - 1.5, 8, 4, Ac(TargetColor, 225));
     }
   else
      RR(bx, by, bw, 8, 4, Ac(C_TRACK));

   // levels
   y = 212;
   RR(12, y, PW - 24, 96, 12, Ac(C_CARD));
   Txt(24, y + 15, "LEVELS", 9, Ac(C_MUTED), AL_LC, FW_SEMIBOLD);
   PillR(PW - 24, y + 15, followMarket ? "MARKET" : "PENDING", 7.5, Ac(C_CYAN, 40), Ac(C_CYAN));
   LevelRow(y + 38, "Entry", rEntry, "", EntryColor);
   LevelRow(y + 60, "Stop loss", rStop, Pips(MathAbs(rEntry - rStop)), StopColor);
   LevelRow(y + 82, "Take profit", rTarget, Pips(MathAbs(rTarget - rEntry)), TargetColor);

   // money
   double tw = (PW - 32) / 2.0;
   y = 316;
   Tile(12, y, tw, 46, "LOSS AT STOP", "-" + Num(rLoss), StopColor, cur);
   Tile(20 + tw, y, tw, 46, "PROFIT AT TARGET", (rProfit > 0 ? "+" : "") + Num(rProfit), TargetColor, cur);
   y = 370;
   double freeM = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
   Tile(12, y, tw, 46, "MARGIN", Num(rMargin), C_TEXT,
        freeM > 0 ? DoubleToString(rMargin / freeM * 100.0, 1) + "% free" : cur);
   Tile(20 + tw, y, tw, 46, "SPREAD", IntegerToString(SymbolInfoInteger(_Symbol, SYMBOL_SPREAD)), C_TEXT, "points");

   // status line
   y = 424;
   if(rWarn != "")
     {
      RR(12, y, PW - 24, 24, 8, Ac(C_AMBER, 38));
      Txt(PW / 2, y + 12, rWarn, 8.5, Ac(C_AMBER), AL_CC, FW_SEMIBOLD);
     }
   else
      Txt(PW / 2, y + 12, "Drag the lines on the chart to plan your trade", 8.5, Ac(C_DIM), AL_CC);

   // buttons
   y = 456;
   color fc = (rDir > 0) ? StopColor : TargetColor;
   RR(12, y, tw, 32, 9, Ac(C_CARD2));
   Txt(12 + tw / 2, y + 16, "RESET LINES", 9.5, Ac(C_TEXT), AL_CC, FW_BOLD);
   RR(20 + tw, y, tw, 32, 9, Ac(fc, 45));
   Txt(20 + tw + tw / 2, y + 16, rDir > 0 ? "FLIP TO SELL" : "FLIP TO BUY", 9.5, Ac(fc), AL_CC, FW_BOLD);

   cv.Update(true);
  }

void LevelRow(double y, string name, double price, string dist, color clr)
  {
   Dot(30, y, 4, Ac(clr));
   Txt(42, y, name, 10, Ac(C_TEXT), AL_LC);
   Txt(PW - 96, y, DoubleToString(price, _Digits), 10, Ac(C_TEXT), AL_RC, FW_SEMIBOLD);
   if(dist != "")
      Txt(PW - 24, y, dist, 9, Ac(C_DIM), AL_RC);
  }

void Tile(double x, double y, double w, double h, string label, string value, color clr, string sub)
  {
   RR(x, y, w, h, 10, Ac(C_CARD));
   Txt(x + 12, y + 14, label, 8.5, Ac(C_MUTED), AL_LC, FW_SEMIBOLD);
   double subW = (sub != "") ? TxtW(sub, 9) + 8.0 : 0.0;
   double size = 13;
   while(size > 9 && TxtW(value, size, FW_BOLD) + subW > w - 24)
      size -= 1;
   Txt(x + 12, y + 32, value, size, Ac(clr), AL_LC, FW_BOLD);
   if(sub != "")
      Txt(x + w - 12, y + 32, sub, 9, Ac(C_DIM), AL_RC);
  }

// drag the panel by its header, buttons react on mouse press
void Mouse(int mx, int my, int state)
  {
   bool down = ((state & 1) == 1);
   bool pressed = (down && (prevMouse & 1) == 0);
   prevMouse = state;

   int w = cv.Width(), h = cv.Height();
   bool inside = (mx >= px && mx < px + w && my >= py && my < py + h);
   double lx = (mx - px) / sc, ly = (my - py) / sc;

   if(pressed && inside)
     {
      savedScroll = ChartGetInteger(0, CHART_MOUSE_SCROLL);
      ChartSetInteger(0, CHART_MOUSE_SCROLL, false);
      blocking = true;

      double tw = (PW - 32) / 2.0;
      if(Hit(lx, ly, PW - 34, 14, 22, 22))
        {
         minimized = !minimized;
         PanelCreate();
        }
      else if(ly < HDR)
        {
         dragging = true;
         dx = mx - px;
         dy = my - py;
        }
      else if(!minimized && Hit(lx, ly, PW - 132, 91, 22, 22))
        {
         ChangeRisk(-1);
         Calculate();
         PanelDraw(true);
        }
      else if(!minimized && Hit(lx, ly, PW - 44, 91, 22, 22))
        {
         ChangeRisk(1);
         Calculate();
         PanelDraw(true);
        }
      else if(!minimized && Hit(lx, ly, 12, 456, tw, 32))
        {
         ResetLines();
         Calculate();
         PanelDraw(true);
        }
      else if(!minimized && Hit(lx, ly, 20 + tw, 456, tw, 32))
        {
         FlipSide();
         Calculate();
         PanelDraw(true);
        }
      ChartRedraw();
      return;
     }

   if(dragging && down)
     {
      px = mx - dx;
      py = my - dy;
      moved = true;
      PanelPlace();
      ChartRedraw();
      return;
     }

   if(!down && (dragging || blocking))
     {
      dragging = false;
      blocking = false;
      ChartSetInteger(0, CHART_MOUSE_SCROLL, savedScroll);
     }
  }

bool Hit(double x, double y, double bx, double by, double bw, double bh)
  {
   return (x >= bx && x <= bx + bw && y >= by && y <= by + bh);
  }

// ---------- drawing helpers (antialiased rounded shapes) ----------

uint Ac(color c, int alpha = 255)
  {
   return ColorToARGB(c, (uchar)alpha);
  }

uint LerpARGB(uint a, uint b, double t)
  {
   t = MathMax(0.0, MathMin(1.0, t));
   uint out = 0;
   for(int sh = 0; sh <= 24; sh += 8)
     {
      double ca = (double)((a >> sh) & 0xFF), cb = (double)((b >> sh) & 0xFF);
      uint c = (uint)MathRound(ca + (cb - ca) * t);
      out |= ((c & 0xFF) << sh);
     }
   return out;
  }

void BlendPx(int x, int y, uint src, double cov)
  {
   double sa = ((src >> 24) & 0xFF) / 255.0 * cov;
   if(sa <= 0.002)
      return;
   if(sa >= 0.998)
     {
      cv.PixelSet(x, y, src | (uint)0xFF000000);
      return;
     }
   uint dst = cv.PixelGet(x, y);
   uint da8 = (dst >> 24) & 0xFF;
   if(da8 == 0)
     {
      cv.PixelSet(x, y, (((uint)MathRound(sa * 255.0)) << 24) | (src & 0x00FFFFFF));
      return;
     }
   double da = da8 / 255.0;
   double f  = da * (1.0 - sa);
   double oa = sa + f;
   double r  = (((src >> 16) & 0xFF) * sa + ((dst >> 16) & 0xFF) * f) / oa;
   double g  = (((src >> 8) & 0xFF) * sa + ((dst >> 8) & 0xFF) * f) / oa;
   double b  = ((src & 0xFF) * sa + (dst & 0xFF) * f) / oa;
   cv.PixelSet(x, y, (((uint)MathRound(oa * 255.0)) << 24) | (((uint)MathRound(r)) << 16) |
               (((uint)MathRound(g)) << 8) | ((uint)MathRound(b)));
  }

// rounded rectangle in real pixels: plain, gradient (1 = horizontal, 2 = vertical) or outline
void Shape(double x, double y, double w, double h, double r, uint c1, uint c2, int grad, double stroke)
  {
   if(w <= 0 || h <= 0)
      return;
   r = MathMax(0.0, MathMin(r, MathMin(w, h) * 0.5));
   int W = cv.Width(), H = cv.Height();
   int x0 = (int)MathMax(0.0, MathFloor(x)), y0 = (int)MathMax(0.0, MathFloor(y));
   int x1 = (int)MathMin((double)W, MathCeil(x + w)), y1 = (int)MathMin((double)H, MathCeil(y + h));
   double cx = x + w * 0.5, cy = y + h * 0.5, hw = w * 0.5 - r, hh = h * 0.5 - r;
   for(int yy = y0; yy < y1; yy++)
     {
      double qy = MathAbs(yy + 0.5 - cy) - hh;
      for(int xx = x0; xx < x1; xx++)
        {
         double qx = MathAbs(xx + 0.5 - cx) - hw;
         double ox = MathMax(qx, 0.0), oy = MathMax(qy, 0.0);
         double sd = MathSqrt(ox * ox + oy * oy) + MathMin(MathMax(qx, qy), 0.0) - r;
         double cov = MathMax(0.0, MathMin(1.0, 0.5 - sd));
         if(stroke > 0)
            cov *= MathMax(0.0, MathMin(1.0, sd + stroke + 0.5));
         if(cov <= 0)
            continue;
         uint col = c1;
         if(grad == 1)
            col = LerpARGB(c1, c2, (xx + 0.5 - x) / w);
         else if(grad == 2)
            col = LerpARGB(c1, c2, (yy + 0.5 - y) / h);
         BlendPx(xx, yy, col, cov);
        }
     }
  }

void RR(double x, double y, double w, double h, double r, uint c)
  {
   Shape(x * sc, y * sc, w * sc, h * sc, r * sc, c, c, 0, 0);
  }

void RRG(double x, double y, double w, double h, double r, uint c1, uint c2, int grad)
  {
   Shape(x * sc, y * sc, w * sc, h * sc, r * sc, c1, c2, grad, 0);
  }

void RRS(double x, double y, double w, double h, double r, uint c, double t)
  {
   Shape(x * sc, y * sc, w * sc, h * sc, r * sc, c, c, 0, t * sc);
  }

void Dot(double x, double y, double r, uint c)
  {
   RR(x - r, y - r, 2 * r, 2 * r, r, c);
  }

void Txt(double x, double y, string s, double size, uint c, uint align = AL_LC, int weight = FW_NORMAL)
  {
   cv.FontSet("Segoe UI", (int)MathMax(6.0, MathRound(size * sc)), (uint)weight);
   cv.TextOut((int)MathRound(x * sc), (int)MathRound(y * sc), s, c, align);
  }

double TxtW(string s, double size, int weight = FW_NORMAL)
  {
   cv.FontSet("Segoe UI", (int)MathMax(6.0, MathRound(size * sc)), (uint)weight);
   return cv.TextWidth(s) / sc;
  }

double PillR(double xr, double cy, string s, double size, uint bg, uint fg)
  {
   double w = TxtW(s, size, FW_BOLD) + 14, h = size + 9;
   RR(xr - w, cy - h / 2, w, h, h / 2, bg);
   Txt(xr - w / 2, cy, s, size, fg, AL_CC, FW_BOLD);
   return w;
  }

// ---------- chart objects and text ----------

void MakeLine(string name, double price, color clr, ENUM_LINE_STYLE style, string text)
  {
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_HLINE, 0, 0, price);
   ObjectSetDouble(0, name, OBJPROP_PRICE, price);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_STYLE, style);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
   ObjectSetInteger(0, name, OBJPROP_BACK, false);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, true);
   ObjectSetInteger(0, name, OBJPROP_SELECTED, true);   // selected so you can drag it right away
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetString(0, name, OBJPROP_TOOLTIP, text + " - drag to move");
  }

void Tag(string key, datetime t, double price, string text, color clr)
  {
   string name = pre + key;
   if(ObjectFind(0, name) < 0)
      ObjectCreate(0, name, OBJ_TEXT, 0, t, price);
   ObjectSetInteger(0, name, OBJPROP_TIME, t);
   ObjectSetDouble(0, name, OBJPROP_PRICE, price);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetString(0, name, OBJPROP_FONT, "Segoe UI Semibold");
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 8);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_LOWER);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
  }

string Pips(double distance)
  {
   if(_Digits == 3 || _Digits == 5)
      return DoubleToString(distance / (_Point * 10), 1) + " pips";
   return DoubleToString(distance / _Point, 0) + " pts";
  }

string Num(double value)
  {
   return DoubleToString(value, 2);
  }

int LotDigits()
  {
   double step = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   int d = 0;
   while(d < 8 && MathAbs(step * MathPow(10, d) - MathRound(step * MathPow(10, d))) > 1e-8)
      d++;
   return d;
  }

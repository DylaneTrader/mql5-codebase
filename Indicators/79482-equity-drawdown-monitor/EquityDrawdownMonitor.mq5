//+------------------------------------------------------------------+
//|                                        EquityDrawdownMonitor.mq5 |
//|                                                       Eudora Lab |
//|                                            https://eudora-ea.com |
//+------------------------------------------------------------------+
#property copyright "Eudora Lab"
#property link      "https://eudora-ea.com"
#property version   "1.01"
#property description "Equity drawdown, live, for the whole account and for every Expert Advisor on it."
#property description "An animated gauge for the drawdown from the equity peak, the live equity line,"
#property description "the closed result of the day, week and month, and one line per magic number."
#property indicator_chart_window
#property indicator_plots 0

//--- scripted control: EventChartCustom(chart, 9, 0, 0, "EUDORA") arrives
//--- here as CHARTEVENT_CUSTOM + 9 and collapses or expands the panel.
//--- The text "EUDORA" is required, events without it are ignored.

#include <Canvas\Canvas.mqh>

input group "Panel"
input int    InpX          = 12;               // Distance from the left edge, pixels
input int    InpY          = 24;               // Distance from the top edge, pixels
input int    InpScale      = 100;              // Panel size, percent
input int    InpMaxRows    = 6;                // Lines in the magic number table
input color  InpAccent     = C'77,163,255';    // Accent color
input bool   InpCollapsed  = false;            // Start collapsed
input group "Drawdown"
input double InpGaugeMax   = 0.0;              // Full scale of the gauge, % (0 = automatic)
input double InpAlertDD    = 0.0;              // Alert when drawdown from peak reaches, % (0 = off)
input bool   InpResetPeak  = false;            // Restart the peak from the current equity (set back to false after)
input group "First look"
input bool   InpPreview    = false;            // Preview with sample data

//--- palette, ARGB
#define C_TOP    0xFF141D36
#define C_BOT    0xFF0A1020
#define C_EDGE   0xFF2B3B66
#define C_TILE   0xFF18233F
#define C_TRACK  0xFF1D2A4A
#define C_INK    0xFFEEF3FF
#define C_DIM    0xFF8D9DC2
#define C_UP     0xFF3DDC97
#define C_MID    0xFFF5B94A
#define C_DOWN   0xFFFF6B6B

//--- end of every history selection: never bounded by the server time
#define FAR_END  D'2100.01.01'
#define HOUR_MS  3600000
#define TITLE    "EQUITY DRAWDOWN MONITOR"

//+------------------------------------------------------------------+
//| Canvas with alpha blending and antialiased primitives            |
//+------------------------------------------------------------------+
class CPanel : public CCanvas
  {
public:
   void              Save(uint &dst[])       { ArrayResize(dst, ArraySize(m_pixels)); ArrayCopy(dst, m_pixels); }
   void              Load(const uint &src[]) { if(ArraySize(src) == ArraySize(m_pixels)) ArrayCopy(m_pixels, src); }

   //--- blend a color over an opaque pixel; transparent pixels (outside the panel) stay untouched
   void              Bl(const int x, const int y, const uint rgb, double a)
     {
      if(x < 0 || y < 0 || x >= m_width || y >= m_height || a <= 0.0)
         return;
      int  i = y * m_width + x;
      uint d = m_pixels[i];
      if((d >> 24) == 0)
         return;
      if(a > 1.0)
         a = 1.0;
      int k  = (int)(a * 256.0);
      int dr = (int)((d >> 16) & 255), dg = (int)((d >> 8) & 255), db = (int)(d & 255);
      int sr = (int)((rgb >> 16) & 255), sg = (int)((rgb >> 8) & 255), sb = (int)(rgb & 255);
      dr = (dr * (256 - k) + sr * k) >> 8;
      dg = (dg * (256 - k) + sg * k) >> 8;
      db = (db * (256 - k) + sb * k) >> 8;
      m_pixels[i] = (d & 0xFF000000) | ((uint)dr << 16) | ((uint)dg << 8) | (uint)db;
     }

   //--- signed distance to a rounded rectangle
   static double     Sd(const double px, const double py, const double cx, const double cy, const double hw, const double hh, const double r)
     {
      double qx = MathAbs(px - cx) - (hw - r), qy = MathAbs(py - cy) - (hh - r);
      double ox = MathMax(qx, 0.0), oy = MathMax(qy, 0.0);
      return(MathSqrt(ox * ox + oy * oy) + MathMin(MathMax(qx, qy), 0.0) - r);
     }

   //--- panel background: rounded, vertical gradient over gradH pixels, soft accent light from the top left, thin edge
   void              Background(const double r, const uint cTop, const uint cBot, const uint cEdge, const uint accent, const int gradH = 0)
     {
      double hw = m_width / 2.0, hh = m_height / 2.0;
      int    gh = gradH > 0 ? gradH : m_height;
      for(int y = 0; y < m_height; y++)
        {
         double t = (double)y / MathMax(gh - 1, 1);
         for(int x = 0; x < m_width; x++)
           {
            int    i = y * m_width + x;
            double d = Sd(x + 0.5, y + 0.5, hw, hh, hw, hh, r);
            double cov = d <= -0.5 ? 1.0 : (d < 0.5 ? 0.5 - d : 0.0);
            if(cov <= 0.0)
              {
               m_pixels[i] = 0;
               continue;
              }
            m_pixels[i] = Mix(cTop, cBot, t);
            double lx = x - m_width * 0.18, ly = (double)y;
            double g = 1.0 - MathSqrt(lx * lx + ly * ly) / (m_width * 0.95);
            if(g > 0)
               Bl(x, y, accent, 0.16 * g * g);
            if(d > -1.6)
               Bl(x, y, cEdge, MathMin(1.0, (d + 1.6) / 1.1));
            m_pixels[i] = (m_pixels[i] & 0x00FFFFFF) | ((uint)(cov * 255.0) << 24);
           }
        }
     }

   static uint       Mix(const uint a, const uint b, double t)
     {
      if(t < 0)
         t = 0;
      if(t > 1)
         t = 1;
      int ar = (int)((a >> 16) & 255), ag = (int)((a >> 8) & 255), ab = (int)(a & 255);
      int br = (int)((b >> 16) & 255), bg = (int)((b >> 8) & 255), bb = (int)(b & 255);
      return(0xFF000000 | ((uint)(ar + (br - ar) * t) << 16) | ((uint)(ag + (bg - ag) * t) << 8) | (uint)(ab + (bb - ab) * t));
     }

   void              RRect(const double x, const double y, const double w, const double h, const double r, const uint rgb, const double alpha)
     {
      double cx = x + w / 2.0, cy = y + h / 2.0;
      for(int yy = (int)MathFloor(y); yy <= (int)MathCeil(y + h); yy++)
         for(int xx = (int)MathFloor(x); xx <= (int)MathCeil(x + w); xx++)
           {
            double d = Sd(xx + 0.5, yy + 0.5, cx, cy, w / 2.0, h / 2.0, r);
            if(d < 0.5)
               Bl(xx, yy, rgb, alpha * (d <= -0.5 ? 1.0 : 0.5 - d));
           }
     }

   //--- disc with an optional soft halo
   void              Disc(const double cx, const double cy, const double r, const uint rgb, const double alpha, const double glow = 0.0)
     {
      double R = r + glow + 1.5;
      for(int y = (int)MathFloor(cy - R); y <= (int)MathCeil(cy + R); y++)
         for(int x = (int)MathFloor(cx - R); x <= (int)MathCeil(cx + R); x++)
           {
            double dx = x + 0.5 - cx, dy = y + 0.5 - cy;
            double e = MathSqrt(dx * dx + dy * dy) - r;
            double cov = e <= -0.5 ? 1.0 : (e < 0.5 ? 0.5 - e : 0.0);
            if(glow > 0 && e > -0.5 && e < glow)
               cov = MathMax(cov, 0.5 * (1.0 - e / glow) * (1.0 - e / glow));
            if(cov > 0)
               Bl(x, y, rgb, cov * alpha);
           }
     }

   //--- arc with round ends; angles in degrees, clockwise on screen, 0 = right
   void              Arc(const double cx, const double cy, const double r, const double th, const double a0, const double sweep,
                         const uint rgb, const double alpha, const double glow = 0.0)
     {
      if(sweep <= 0.0)
         return;
      double R  = r + th / 2.0 + glow + 1.5;
      double r0 = a0 * M_PI / 180.0, r1 = (a0 + sweep) * M_PI / 180.0;
      double p0x = cx + r * MathCos(r0), p0y = cy + r * MathSin(r0);
      double p1x = cx + r * MathCos(r1), p1y = cy + r * MathSin(r1);
      for(int y = (int)MathFloor(cy - R); y <= (int)MathCeil(cy + R); y++)
         for(int x = (int)MathFloor(cx - R); x <= (int)MathCeil(cx + R); x++)
           {
            double dx = x + 0.5 - cx, dy = y + 0.5 - cy;
            double e = MathAbs(MathSqrt(dx * dx + dy * dy) - r) - th / 2.0;
            double t = MathArctan2(dy, dx) * 180.0 / M_PI - a0;
            while(t < 0.0)
               t += 360.0;
            while(t >= 360.0)
               t -= 360.0;
            if(t > sweep)
              {
               double ax = x + 0.5 - p0x, ay = y + 0.5 - p0y, bx = x + 0.5 - p1x, by = y + 0.5 - p1y;
               e = MathSqrt(MathMin(ax * ax + ay * ay, bx * bx + by * by)) - th / 2.0;
              }
            if(e > glow + 0.5)
               continue;
            double cov = e <= -0.5 ? 1.0 : (e < 0.5 ? 0.5 - e : 0.0);
            if(glow > 0 && e > -0.5 && e < glow)
               cov = MathMax(cov, 0.45 * (1.0 - e / glow) * (1.0 - e / glow));
            if(cov > 0)
               Bl(x, y, rgb, cov * alpha);
           }
     }

   void              Line(const double x1, const double y1, const double x2, const double y2, const double th, const uint rgb, const double alpha)
     {
      double R = th / 2.0 + 1.5;
      double vx = x2 - x1, vy = y2 - y1, len2 = vx * vx + vy * vy;
      for(int y = (int)MathFloor(MathMin(y1, y2) - R); y <= (int)MathCeil(MathMax(y1, y2) + R); y++)
         for(int x = (int)MathFloor(MathMin(x1, x2) - R); x <= (int)MathCeil(MathMax(x1, x2) + R); x++)
           {
            double px = x + 0.5 - x1, py = y + 0.5 - y1;
            double u = len2 > 0 ? (px * vx + py * vy) / len2 : 0.0;
            u = MathMax(0.0, MathMin(1.0, u));
            double dx = px - u * vx, dy = py - u * vy;
            double e = MathSqrt(dx * dx + dy * dy) - th / 2.0;
            if(e < 0.5)
               Bl(x, y, rgb, alpha * (e <= -0.5 ? 1.0 : 0.5 - e));
           }
     }

   //--- column that fades towards the bottom, for the area under a line
   void              Fade(const int x, const double yTop, const double yBot, const uint rgb, const double alpha)
     {
      double h = yBot - yTop;
      if(h <= 0)
         return;
      for(int y = (int)MathCeil(yTop); y <= (int)yBot; y++)
         Bl(x, y, rgb, alpha * (1.0 - (y - yTop) / h));
     }

   void              Text(const int x, const int y, const string s, const uint argb, const int px, const bool bold, const uint align)
     {
      FontSet("Segoe UI", px, bold ? FW_BOLD : FW_NORMAL);
      TextOut(x, y, s, argb, align);
     }

   //--- width of a text in pixels with the font Text() would use
   int               TextW(const string s, const int px, const bool bold)
     {
      FontSet("Segoe UI", px, bold ? FW_BOLD : FW_NORMAL);
      return(TextWidth(s));
     }
  };

struct MagicRow
  {
   long              magic;
   int               pos;
   double            lots;
   double            floating;
   double            month;
  };

const string PFX = "EDM_";
CPanel   g_cv;
uint     g_bg[];
MagicRow g_rows[];
string   g_key = "", g_uiKey = "", g_cur = "", g_obj = "";
long     g_login = 0;
double   g_s = 1.0;
int      g_w = 0, g_h = 0, g_hFull = 0, g_hBar = 0;
bool     g_ready = false;
uint     g_accent = 0xFF4DA3FF;
ulong    g_lastData = 0;
int      g_tick = 0;

//--- account state; the drawdown works on the net equity, equity minus credit
double   g_peak = 0, g_maxDD = 0, g_maxDDp = 0, g_rst = 0;
ulong    g_wm = 0;                 // highest deal ticket already contained in the peak
datetime g_wmt = 0;                // time of that deal
ulong    g_seen = 0;               // highest deal ticket seen so far, any type, memory only
double   g_prevBal = 0;            // balance at the last refresh the history explained
int      g_wait = 0, g_initTries = 0;
double   g_lastDD = 0, g_lastDDp = 0;
ulong    g_saveMs = 0, g_uiSaveMs = 0, g_flushMs = 0;
bool     g_flushDue = false;

//--- collapse animation (1 = expanded), hover and press of the collapse button
double   g_open = 1.0, g_tHov = 0, g_tPrs = 0;
bool     g_wantOpen = true, g_tHover = false, g_tDown = false;

//--- mouse and position
bool     g_lmb = false, g_drag = false, g_capture = false, g_scrollWas = true, g_mouseWas = false;
int      g_px = 0, g_py = 0, g_dx = 0, g_dy = 0;

//--- targets (index: 0 equity, 1 balance, 2 floating, 3 dd, 4 dd %, 5 deepest, 6 deepest %, 7 day, 8 week, 9 month, 10 gauge scale) and what is on screen
double   g_to[11], g_on[11];

//--- live equity samples
#define SAMPLES 150
double   g_eq[];

//+------------------------------------------------------------------+
//| Scales a size to the screen DPI and to the panel size input      |
//+------------------------------------------------------------------+
int S(const double v) { return((int)MathRound(v * g_s)); }

//+------------------------------------------------------------------+
//| Same scaling, without rounding, for antialiased shapes           |
//+------------------------------------------------------------------+
double Sf(const double v) { return(v * g_s); }

//+------------------------------------------------------------------+
//| Indicator initialization                                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   g_login  = 0;
   g_key    = "";
   g_uiKey  = "";
   g_cur    = AccountInfoString(ACCOUNT_CURRENCY);
   g_s      = TerminalInfoInteger(TERMINAL_SCREEN_DPI) / 96.0 * MathMax(50, MathMin(300, InpScale)) / 100.0;
//--- never wider than 4000 pixels, never more than three times the design size
   g_s      = MathMin(g_s, MathMin(3.0, 4000.0 / 372.0));
   g_accent = ColorToARGB(InpAccent, 255);
   g_w      = S(372);
   g_hBar   = S(44);
   g_h      = 0;
   g_hFull  = 0;
   g_ready  = false;
   g_tick   = 0;
   g_obj    = FreeName();
   ArrayInitialize(g_to, 0.0);
   ArrayInitialize(g_on, 0.0);
   ArrayResize(g_eq, 0);

//--- account state is read when the terminal is connected
   g_wait      = 0;
   g_initTries = 0;
   g_lastDD    = 0;
   g_lastDDp   = 0;
   g_flushDue  = false;

//--- position and collapsed state: the inputs, then what is saved for this account
   g_tHov     = 0;
   g_tPrs     = 0;
   g_tHover   = false;
   g_tDown    = false;
   g_lmb      = false;
   g_drag     = false;
   g_capture  = false;
   g_px       = InpX;
   g_py       = InpY;
   g_wantOpen = !InpCollapsed;
   g_open     = g_wantOpen ? 1.0 : 0.0;
   UiState();
   ClampPosition();

   g_mouseWas = (bool)ChartGetInteger(0, CHART_EVENT_MOUSE_MOVE);
   ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, true);

   EventSetMillisecondTimer(60);
   Refresh();
   Render();
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Indicator deinitialization                                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   ReleaseMouse();
   ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, g_mouseWas);
   if(g_key != "")
      SaveState();
   else
      SaveUi();
   g_cv.Destroy();
   if(g_obj != "" && ObjectFind(0, g_obj) >= 0)
      ObjectDelete(0, g_obj);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| The panel is driven by the timer, nothing is calculated on bars  |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const int begin, const double &price[])
  {
   return(rates_total);
  }

//+------------------------------------------------------------------+
//| Reads the account once a second and draws the next frame         |
//+------------------------------------------------------------------+
void OnTimer()
  {
   ulong ms = GetTickCount64();
   if(ms - g_lastData >= 1000)
      Refresh();
   g_tick++;
//--- while the numbers move every frame is drawn; at rest every second one is enough for the pulse
   bool moving = false;
   for(int i = 0; i < 11; i++)
     {
      double diff = g_to[i] - g_on[i];
      if(MathAbs(diff) < MathMax(0.004, MathAbs(g_to[i]) * 0.0002))
         g_on[i] = g_to[i];
      else
        {
         g_on[i] += diff * 0.16;
         moving = true;
        }
     }
   double want = (g_tHover && !g_drag) ? 1.0 : 0.0;
   if(MathAbs(want - g_tHov) < 0.01)
      g_tHov = want;
   else
     {
      g_tHov += (want - g_tHov) * 0.25;
      moving = true;
     }
   if(g_tPrs > 0.01)
     {
      g_tPrs *= 0.80;
      moving = true;
     }
   else
      g_tPrs = 0.0;
   double target = g_wantOpen ? 1.0 : 0.0;
   if(MathAbs(target - g_open) < 0.004)
      g_open = target;
   else
     {
      g_open += (target - g_open) * 0.24;
      moving = true;
     }
   if(moving || (g_tick % 2) == 0)
      Render();
  }

//+------------------------------------------------------------------+
//| Mouse: collapse button, drag by the header, scripted collapse    |
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
//--- scripted control: CHARTEVENT_CUSTOM + 9 signed "EUDORA" collapses or expands the panel
   if(id == CHARTEVENT_CUSTOM + 9)
     {
      if(sparam == "EUDORA")
         Toggle();
      return;
     }
   if(id == CHARTEVENT_CHART_CHANGE)
     {
      ClampPosition();
      MovePanel();
      return;
     }
   if(id != CHARTEVENT_MOUSE_MOVE)
      return;

   int  mx  = (int)lparam, my = (int)dparam;
   bool lmb = ((int)StringToInteger(sparam) & 1) == 1;
   int  lx  = mx - g_px, ly = my - g_py;
   bool inside = g_ready && lx >= 0 && ly >= 0 && lx < g_w && ly < g_h;

//--- dragging the panel by its header
   if(g_drag)
     {
      if(lmb)
        {
         g_px = mx - g_dx;
         g_py = my - g_dy;
         ClampPosition();
         MovePanel();
        }
      else
        {
         g_drag = false;
         ReleaseMouse();
         SaveUi();
        }
      g_lmb = lmb;
      return;
     }

   bool onToggle = inside && InToggle(lx, ly);
   g_tHover = onToggle;
   if(lmb && !g_lmb)
     {
      //--- press: the chart must not scroll under the panel
      if(inside)
        {
         CaptureMouse();
         if(onToggle)
           {
            g_tDown = true;
            g_tPrs  = 1.0;
           }
         else
            if(ly < g_hBar)
              {
               g_drag = true;
               g_dx   = mx - g_px;
               g_dy   = my - g_py;
              }
        }
     }
   else
      if(!lmb && g_lmb)
        {
         //--- release over the collapse button = click
         if(g_tDown && onToggle)
            Toggle();
         g_tDown = false;
         ReleaseMouse();
        }
   g_lmb = lmb;
  }

//+------------------------------------------------------------------+
//| Stops the chart from scrolling while the mouse works the panel   |
//+------------------------------------------------------------------+
void CaptureMouse()
  {
   if(g_capture)
      return;
   g_scrollWas = (bool)ChartGetInteger(0, CHART_MOUSE_SCROLL);
   ChartSetInteger(0, CHART_MOUSE_SCROLL, false);
   g_capture = true;
  }

//+------------------------------------------------------------------+
//| Gives the chart scroll back as it was                            |
//+------------------------------------------------------------------+
void ReleaseMouse()
  {
   if(!g_capture)
      return;
   ChartSetInteger(0, CHART_MOUSE_SCROLL, g_scrollWas);
   g_capture = false;
  }

//+------------------------------------------------------------------+
//| Collapses or expands the panel and remembers it                  |
//+------------------------------------------------------------------+
void Toggle()
  {
   g_tPrs     = 1.0;
   g_wantOpen = !g_wantOpen;
   SaveUi();
  }

//+------------------------------------------------------------------+
//| Rectangle of the collapse button inside the panel                |
//+------------------------------------------------------------------+
void ToggleRect(int &x, int &y, int &w, int &h)
  {
   x = S(330);
   y = S(10);
   w = S(24);
   h = S(24);
  }

//+------------------------------------------------------------------+
//| True when a point of the panel is on the collapse button         |
//+------------------------------------------------------------------+
bool InToggle(const int lx, const int ly)
  {
   int x = 0, y = 0, w = 0, h = 0;
   ToggleRect(x, y, w, h);
   return(lx >= x && lx < x + w && ly >= y && ly < y + h);
  }

//+------------------------------------------------------------------+
//| Keeps the panel header inside the chart                          |
//+------------------------------------------------------------------+
void ClampPosition()
  {
   int cw = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
   int ch = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);
   if(cw > 0)
      g_px = MathMax(0, MathMin(g_px, cw - g_w));
   if(ch > 0)
      g_py = MathMax(0, MathMin(g_py, ch - g_hBar));
   g_px = MathMax(0, g_px);
   g_py = MathMax(0, g_py);
  }

//+------------------------------------------------------------------+
//| Moves the panel object to the current position                   |
//+------------------------------------------------------------------+
void MovePanel()
  {
   if(!g_ready)
      return;
   ObjectSetInteger(0, g_obj, OBJPROP_XDISTANCE, g_px);
   ObjectSetInteger(0, g_obj, OBJPROP_YDISTANCE, g_py);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| First chart object name of the form EDM_<n> free on this chart   |
//+------------------------------------------------------------------+
string FreeName()
  {
   for(int n = 1; n < 1000; n++)
     {
      string name = PFX + IntegerToString(n);
      if(ObjectFind(0, name) < 0)
         return(name);
     }
   return(PFX + IntegerToString((long)GetTickCount64()));
  }

//+------------------------------------------------------------------+
//| Short hash of the trade server name, FNV-1a 32 bit, hexadecimal  |
//+------------------------------------------------------------------+
string ServerHash(const string server)
  {
   uint h = 0x811C9DC5;
   int  n = StringLen(server);
   for(int i = 0; i < n; i++)
     {
      h ^= (uint)StringGetCharacter(server, i);
      h *= 0x01000193;
     }
   return(StringFormat("%08X", h));
  }

//+------------------------------------------------------------------+
//| Global variable prefix of this account: login and server hash    |
//+------------------------------------------------------------------+
string AccountKey()
  {
   long   login  = AccountInfoInteger(ACCOUNT_LOGIN);
   string server = AccountInfoString(ACCOUNT_SERVER);
   if(login == 0 || server == "")
      return("");
   return(PFX + IntegerToString(login) + "_" + ServerHash(server) + "_");
  }

//+------------------------------------------------------------------+
//| Loads position and collapsed state once the account is known     |
//+------------------------------------------------------------------+
void UiState()
  {
   string key = AccountKey();
   if(key == "" || key == g_uiKey)
      return;
   g_uiKey = key;
   if(GlobalVariableCheck(key + "X"))
      g_px = (int)GlobalVariableGet(key + "X");
   if(GlobalVariableCheck(key + "Y"))
      g_py = (int)GlobalVariableGet(key + "Y");
   if(GlobalVariableCheck(key + "COL"))
     {
      g_wantOpen = GlobalVariableGet(key + "COL") < 0.5;
      g_open     = g_wantOpen ? 1.0 : 0.0;
     }
   g_uiSaveMs = GetTickCount64();
   ClampPosition();
   MovePanel();
  }

//+------------------------------------------------------------------+
//| Stores position and collapsed state for this account             |
//+------------------------------------------------------------------+
void SaveUi()
  {
   if(g_uiKey == "")
      return;
   GlobalVariableSet(g_uiKey + "X", g_px);
   GlobalVariableSet(g_uiKey + "Y", g_py);
   GlobalVariableSet(g_uiKey + "COL", g_wantOpen ? 0.0 : 1.0);
   g_uiSaveMs = GetTickCount64();
   g_flushDue = true;
  }

//+------------------------------------------------------------------+
//| Writes the global variables to disk, at most once a minute       |
//+------------------------------------------------------------------+
void FlushState(const ulong ms)
  {
   if(!g_flushDue || ms - g_flushMs < 60000)
      return;
   GlobalVariablesFlush();
   g_flushMs  = ms;
   g_flushDue = false;
  }

//+------------------------------------------------------------------+
//| Peak after a transfer, same drawdown percentage before and after |
//+------------------------------------------------------------------+
double PeakAfterTransfer(const double peak, const double equityNow, const double amount)
  {
//--- amount > 0 deposit, < 0 withdrawal; equityNow already contains it;
//--- nothing left after the transfer, or nothing before it: the peak restarts
   double before = equityNow - amount;
   if(equityNow > 0.0 && before > 0.0)
      return(peak * equityNow / before);
   return(equityNow);
  }

//+------------------------------------------------------------------+
//| Deal types that move money in or out of the account              |
//+------------------------------------------------------------------+
bool IsTransfer(const long type)
  {
   return(type == DEAL_TYPE_BALANCE || type == DEAL_TYPE_CORRECTION || type == DEAL_TYPE_BONUS);
  }

//+------------------------------------------------------------------+
//| Deal types of fees, interest, dividends and taxes                |
//+------------------------------------------------------------------+
bool IsCharge(const long type)
  {
   return(type == DEAL_TYPE_CHARGE || type == DEAL_TYPE_COMMISSION || type == DEAL_TYPE_COMMISSION_DAILY ||
          type == DEAL_TYPE_COMMISSION_MONTHLY || type == DEAL_TYPE_COMMISSION_AGENT_DAILY ||
          type == DEAL_TYPE_COMMISSION_AGENT_MONTHLY || type == DEAL_TYPE_INTEREST || type == DEAL_DIVIDEND ||
          type == DEAL_DIVIDEND_FRANKED || type == DEAL_TAX);
  }

//+------------------------------------------------------------------+
//| Reads the saved state of an account, false = retry later         |
//+------------------------------------------------------------------+
bool LoadState(const string key, const long login, const double balance, const double net)
  {
//--- the highest ticket of any deal: what is in the history is already in the equity
   if(!HistorySelect(0, FAR_END))
      return(false);
   int total = HistoryDealsTotal();
//--- a funded account has at least one deal: an empty history is not loaded yet
   if(total == 0 && MathAbs(balance) > 0.001 && g_initTries < 10)
     {
      g_initTries++;
      return(false);
     }
   ulong    hi  = 0;
   datetime hiT = 0;
   for(int i = 0; i < total; i++)
     {
      ulong tk = HistoryDealGetTicket(i);
      if(tk > hi)
        {
         hi  = tk;
         hiT = (datetime)HistoryDealGetInteger(tk, DEAL_TIME);
        }
     }
   g_initTries = 0;
   g_key   = key;
   g_login = login;
   g_cur   = AccountInfoString(ACCOUNT_CURRENCY);

   bool fresh = false;
   if(GlobalVariableCheck(key + "peak"))
     {
      g_peak   = GlobalVariableGet(key + "peak");
      g_maxDD  = GlobalVariableGet(key + "maxdd");
      g_maxDDp = GlobalVariableGet(key + "maxddp");
      if(GlobalVariableCheck(key + "tk"))
        {
         g_wm  = (ulong)GlobalVariableGet(key + "tk");
         g_wmt = (datetime)GlobalVariableGet(key + "tkt");
        }
      else
        {
         g_wm  = hi;
         g_wmt = hiT;
        }
     }
   else
     {
      //--- state of version 1.00, saved under the login alone
      string old = PFX + IntegerToString(login) + "_";
      if(GlobalVariableCheck(old + "peak"))
        {
         g_peak   = GlobalVariableGet(old + "peak");
         g_maxDD  = GlobalVariableGet(old + "maxdd");
         g_maxDDp = GlobalVariableGet(old + "maxddp");
         g_wm     = hi;
         g_wmt    = hiT;
        }
      else
         fresh = true;
     }

//--- the reset input acts once: the flag stays at 1 until the input goes back to false
   g_rst = GlobalVariableCheck(key + "rst") ? GlobalVariableGet(key + "rst") : 0.0;
   if(!InpResetPeak)
      g_rst = 0.0;
   else
      if(g_rst < 0.5)
        {
         fresh = true;
         g_rst = 1.0;
        }
   if(fresh)
     {
      g_peak   = net;
      g_maxDD  = 0;
      g_maxDDp = 0;
      g_wm     = hi;
      g_wmt    = hiT;
      GlobalVariableSet(key + "alr", 0.0);
     }
   else
      if(!GlobalVariableCheck(key + "alr"))
         GlobalVariableSet(key + "alr", 0.0);

   g_seen    = hi > g_wm ? hi : g_wm;
   g_prevBal = balance;
   g_wait    = 0;
   g_lastDD  = g_peak > 0 ? MathMax(0.0, g_peak - net) : 0.0;
   g_lastDDp = g_peak > 0 ? g_lastDD / g_peak * 100.0 : 0.0;
   SaveState();
   return(true);
  }

//+------------------------------------------------------------------+
//| Stores the peak, the deepest drawdown and the ticket watermark   |
//+------------------------------------------------------------------+
void SaveState()
  {
   if(g_key == "")
      return;
   GlobalVariableSet(g_key + "peak", g_peak);
   GlobalVariableSet(g_key + "maxdd", g_maxDD);
   GlobalVariableSet(g_key + "maxddp", g_maxDDp);
   GlobalVariableSet(g_key + "tk", (double)g_wm);
   GlobalVariableSet(g_key + "tkt", (double)g_wmt);
   GlobalVariableSet(g_key + "rst", g_rst);
//--- the alert flag is shared with other charts: touched without changing it
   string an = g_key + "alr";
   if(GlobalVariableCheck(an))
     {
      double v = GlobalVariableGet(an);
      GlobalVariableSetOnCondition(an, v, v);
     }
   else
      GlobalVariableSet(an, 0.0);
   SaveUi();
   g_saveMs   = GetTickCount64();
   g_flushDue = true;
  }

//+------------------------------------------------------------------+
//| Index of the table line of a magic number, added when new        |
//+------------------------------------------------------------------+
int RowOf(const long magic)
  {
   int n = ArraySize(g_rows);
   for(int i = 0; i < n; i++)
      if(g_rows[i].magic == magic)
         return(i);
   ArrayResize(g_rows, n + 1);
   g_rows[n].magic    = magic;
   g_rows[n].pos      = 0;
   g_rows[n].lots     = 0;
   g_rows[n].floating = 0;
   g_rows[n].month    = 0;
   return(n);
  }

//+------------------------------------------------------------------+
//| Table order: |floating| down, then |month| down, then magic      |
//+------------------------------------------------------------------+
bool RowBefore(const MagicRow &a, const MagicRow &b)
  {
   double fa = MathRound(MathAbs(a.floating) * 100.0), fb = MathRound(MathAbs(b.floating) * 100.0);
   if(fa != fb)
      return(fa > fb);
   double ma = MathRound(MathAbs(a.month) * 100.0), mb = MathRound(MathAbs(b.month) * 100.0);
   if(ma != mb)
      return(ma > mb);
   return(a.magic < b.magic);
  }

//+------------------------------------------------------------------+
//| Sorts the table lines                                            |
//+------------------------------------------------------------------+
void SortRows()
  {
   int n = ArraySize(g_rows);
   for(int i = 1; i < n; i++)
     {
      MagicRow r = g_rows[i];
      int j = i - 1;
      while(j >= 0 && RowBefore(r, g_rows[j]))
        {
         g_rows[j + 1] = g_rows[j];
         j--;
        }
      g_rows[j + 1] = r;
     }
  }

//+------------------------------------------------------------------+
//| Sorts position ids with their magic, stable, nearly sorted input |
//+------------------------------------------------------------------+
void SortPairs(long &ids[], long &mgs[], const int n)
  {
   for(int i = 1; i < n; i++)
     {
      long id = ids[i], mg = mgs[i];
      int  j  = i - 1;
      while(j >= 0 && ids[j] > id)
        {
         ids[j + 1] = ids[j];
         mgs[j + 1] = mgs[j];
         j--;
        }
      ids[j + 1] = id;
      mgs[j + 1] = mg;
     }
  }

//+------------------------------------------------------------------+
//| First index of a position id in the sorted list, -1 = absent     |
//+------------------------------------------------------------------+
int FindPair(const long &ids[], const int n, const long id)
  {
   int lo = 0, hi = n;
   while(lo < hi)
     {
      int mid = (lo + hi) / 2;
      if(ids[mid] < id)
         lo = mid + 1;
      else
         hi = mid;
     }
   return((lo < n && ids[lo] == id) ? lo : -1);
  }

//+------------------------------------------------------------------+
//| 1234567.8 -> "1,234,567.80", with a plus sign on request         |
//+------------------------------------------------------------------+
string Num(const double v, const bool sign = false)
  {
   if(MathAbs(v) < 0.005)
      return("0.00");
   string s = DoubleToString(MathAbs(v), 2);
   int dot = StringFind(s, ".");
   string ip = StringSubstr(s, 0, dot), out = "";
   int n = StringLen(ip);
   for(int i = 0; i < n; i++)
     {
      out += StringSubstr(ip, i, 1);
      int rem = n - 1 - i;
      if(rem > 0 && rem % 3 == 0)
         out += ",";
     }
   out += StringSubstr(s, dot);
   if(v < 0)
      return("-" + out);
   return(sign ? "+" + out : out);
  }

//+------------------------------------------------------------------+
//| Green for a gain, red for a loss, white for zero (as Num)        |
//+------------------------------------------------------------------+
uint Tone(const double v)
  {
   if(v >= 0.005)
      return(C_UP);
   if(v <= -0.005)
      return(C_DOWN);
   return(C_INK);
  }

//+------------------------------------------------------------------+
//| Sample data, to see the panel at work before the first trade     |
//+------------------------------------------------------------------+
void Preview()
  {
   double ph = (double)GetTickCount64() / 1000.0;
   double fl = -430.0 - 250.0 * MathSin(ph / 6.0) + 55.0 * MathSin(ph / 1.1);
   long   mg[3] = {1001, 1002, 0};
   int    ps[3] = {4, 2, 1};
   double lt[3] = {0.24, 0.10, 0.05};
   double sh[3] = {0.62, 0.30, 0.08};
   double mo[3] = {812.40, 396.15, 55.55};
   ArrayResize(g_rows, 3);
   for(int i = 0; i < 3; i++)
     {
      g_rows[i].magic    = mg[i];
      g_rows[i].pos      = ps[i];
      g_rows[i].lots     = lt[i];
      g_rows[i].floating = fl * sh[i];
      g_rows[i].month    = mo[i];
     }
   SortRows();
   g_to[0] = 10000.0 + fl;
   g_to[1] = 10000.0;
   g_to[2] = fl;
   g_to[3] = 10180.0 - g_to[0];
   g_to[4] = g_to[3] / 10180.0 * 100.0;
   g_to[5] = 912.40;
   g_to[6] = 8.96;
   g_to[7] = 84.20;
   g_to[8] = 312.75;
   g_to[9] = 1264.10;
   g_to[10] = InpGaugeMax > 0 ? InpGaugeMax : 20.0;
   int n = ArraySize(g_eq);
   if(n >= SAMPLES)
     {
      ArrayCopy(g_eq, g_eq, 0, 1, SAMPLES - 1);
      g_eq[SAMPLES - 1] = g_to[0];
     }
   else
     {
      ArrayResize(g_eq, n + 1);
      g_eq[n] = g_to[0];
     }
  }

//+------------------------------------------------------------------+
//| Reads the account: closed result, open positions, drawdown       |
//+------------------------------------------------------------------+
void Refresh()
  {
   ulong ms = GetTickCount64();
   g_lastData = ms;
   UiState();
   if(g_uiKey != "" && ms - g_uiSaveMs >= HOUR_MS)
      SaveUi();
   FlushState(ms);
   if(InpPreview)
     {
      Preview();
      return;
     }
   double balance = AccountInfoDouble(ACCOUNT_BALANCE);
   double equity  = AccountInfoDouble(ACCOUNT_EQUITY);
   double profit  = AccountInfoDouble(ACCOUNT_PROFIT);
//--- the drawdown works on the net equity: credit is not the trader's money
   double net     = equity - AccountInfoDouble(ACCOUNT_CREDIT);
   datetime now   = TimeCurrent();

//--- the account figures count only once the terminal is connected and logged in
   long login = AccountInfoInteger(ACCOUNT_LOGIN);
   if(login == 0 || now == 0 || !TerminalInfoInteger(TERMINAL_CONNECTED))
      return;
   string key = AccountKey();
   if(key == "")
      return;
   if(key != g_key && !LoadState(key, login, balance, net))
      return;
   bool changed = false;

//--- deposits and withdrawals: every deal with a ticket above the watermark is new
   bool     hold  = false;
   double   moved = 0, fresh = 0;
   ulong    top   = g_wm, seen = g_seen;
   datetime topT  = g_wmt;
   datetime from  = 0;
   if(g_wmt > 86400)
      from = g_wmt - 86400;
   if(HistorySelect(from, FAR_END))
     {
      int total = HistoryDealsTotal();
      for(int i = 0; i < total; i++)
        {
         ulong tk = HistoryDealGetTicket(i);
         if(tk == 0)
            continue;
         if(tk > seen)
            seen = tk;
         if(tk <= g_wm)
            continue;
         if(tk > top)
           {
            top  = tk;
            topT = (datetime)HistoryDealGetInteger(tk, DEAL_TIME);
           }
         if(!IsTransfer(HistoryDealGetInteger(tk, DEAL_TYPE)))
            continue;
         double p = HistoryDealGetDouble(tk, DEAL_PROFIT);
         moved += p;
         if(tk > g_seen)
            fresh += p;
        }
     }
   else
      hold = true;

//--- the balance and the history may arrive one after the other: wait up to 10 refreshes
   if(!hold)
     {
      bool balMoved    = MathAbs(balance - g_prevBal) > 0.001;
      bool unexplained = balMoved && seen <= g_seen;
      bool early       = !balMoved && MathAbs(fresh) > 0.001;
      if((unexplained || early) && g_wait < 10)
        {
         g_wait++;
         hold = true;
        }
      else
        {
         if(top > g_wm)
           {
            if(moved != 0.0)
               g_peak = PeakAfterTransfer(g_peak, net, moved);
            g_wm    = top;
            g_wmt   = topT;
            changed = true;
           }
         g_seen    = seen;
         g_prevBal = balance;
         g_wait    = 0;
        }
     }

//--- drawdown from the peak of the net equity; an empty account keeps the peak and the deepest
   if(!hold)
     {
      if(net > 0)
        {
         if(g_peak <= 0 || net > g_peak)
           {
            g_peak  = net;
            changed = true;
           }
         double d  = g_peak - net;
         double dp = d / g_peak * 100.0;
         if(dp > g_maxDDp)
           {
            g_maxDDp = dp;
            changed  = true;
           }
         if(d > g_maxDD)
           {
            g_maxDD = d;
            changed = true;
           }
        }
      g_lastDD  = g_peak > 0 ? MathMax(0.0, g_peak - net) : 0.0;
      g_lastDDp = g_peak > 0 ? g_lastDD / g_peak * 100.0 : 0.0;
     }
   double dd  = g_lastDD;
   double ddp = g_lastDDp;
   if(changed || ms - g_saveMs >= HOUR_MS)
      SaveState();

//--- one alert per account: the flag is shared by every chart and survives a restart
   if(InpAlertDD > 0 && !hold)
     {
      string an = g_key + "alr";
      if(!GlobalVariableCheck(an))
         GlobalVariableSet(an, 0.0);
      if(ddp >= InpAlertDD)
        {
         if(GlobalVariableSetOnCondition(an, 1.0, 0.0))
            Alert(StringFormat("Equity drawdown from peak %.2f%% (%s %s), account %I64d", ddp, Num(dd), g_cur, login));
        }
      else
         if(ddp < InpAlertDD * 0.8 && GlobalVariableGet(an) > 0.5)
            GlobalVariableSet(an, 0.0);
     }

//--- start of the day, of the week (Monday) and of the month, server time
   MqlDateTime t;
   TimeToStruct(now, t);
   datetime dayStart   = now - (now % 86400);
   datetime weekStart  = dayStart - ((t.day_of_week + 6) % 7) * 86400;
   datetime monthStart = dayStart - (t.day - 1) * 86400;

//--- closed result from the deal history
   ArrayResize(g_rows, 0);
   double dDay = 0, dWeek = 0, dMonth = 0;
   if(HistorySelect(MathMin(weekStart, monthStart), FAR_END))
     {
      int total = HistoryDealsTotal();
      //--- position id -> magic of its entry deal, when the entry is in the window
      long ids[], mgs[];
      int  m = 0;
      ArrayResize(ids, total);
      ArrayResize(mgs, total);
      for(int i = 0; i < total; i++)
        {
         ulong tk = HistoryDealGetTicket(i);
         if(tk == 0)
            continue;
         long type = HistoryDealGetInteger(tk, DEAL_TYPE);
         if(type != DEAL_TYPE_BUY && type != DEAL_TYPE_SELL)
            continue;
         if(HistoryDealGetInteger(tk, DEAL_ENTRY) != DEAL_ENTRY_IN)
            continue;
         ids[m] = HistoryDealGetInteger(tk, DEAL_POSITION_ID);
         mgs[m] = HistoryDealGetInteger(tk, DEAL_MAGIC);
         m++;
        }
      SortPairs(ids, mgs, m);
      for(int i = 0; i < total; i++)
        {
         ulong tk = HistoryDealGetTicket(i);
         if(tk == 0)
            continue;
         long     type = HistoryDealGetInteger(tk, DEAL_TYPE);
         datetime when = (datetime)HistoryDealGetInteger(tk, DEAL_TIME);
         double   p    = HistoryDealGetDouble(tk, DEAL_PROFIT);
         //--- fees, interest, dividends and taxes count in the totals, not in a magic line
         if(IsCharge(type))
           {
            if(when >= dayStart)
               dDay += p;
            if(when >= weekStart)
               dWeek += p;
            if(when >= monthStart)
               dMonth += p;
            continue;
           }
         if(type != DEAL_TYPE_BUY && type != DEAL_TYPE_SELL)
            continue;
         p += HistoryDealGetDouble(tk, DEAL_SWAP) + HistoryDealGetDouble(tk, DEAL_COMMISSION) + HistoryDealGetDouble(tk, DEAL_FEE);
         if(when >= dayStart)
            dDay += p;
         if(when >= weekStart)
            dWeek += p;
         if(when >= monthStart)
           {
            dMonth += p;
            long magic = HistoryDealGetInteger(tk, DEAL_MAGIC);
            int  at    = FindPair(ids, m, HistoryDealGetInteger(tk, DEAL_POSITION_ID));
            if(at >= 0)
               magic = mgs[at];
            g_rows[RowOf(magic)].month += p;
           }
        }
     }

//--- open positions
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong tk = PositionGetTicket(i);
      if(tk == 0)
         continue;
      int r = RowOf(PositionGetInteger(POSITION_MAGIC));
      g_rows[r].pos++;
      g_rows[r].lots     += PositionGetDouble(POSITION_VOLUME);
      g_rows[r].floating += PositionGetDouble(POSITION_PROFIT) + PositionGetDouble(POSITION_SWAP);
     }
   SortRows();

//--- full scale of the gauge: the input, or a round value above the deepest drawdown seen
   double scale = InpGaugeMax;
   if(scale <= 0)
     {
      double need = MathMax(MathMax(g_maxDDp, InpAlertDD), ddp) * 1.25;
      scale = 5;
      if(need > 5)
         scale = 10;
      if(need > 10)
         scale = 20;
      if(need > 20)
         scale = 30;
      if(need > 30)
         scale = 50;
      if(need > 50)
         scale = 100;
     }

   g_to[0] = equity;
   g_to[1] = balance;
   g_to[2] = profit;
   g_to[3] = dd;
   g_to[4] = ddp;
   g_to[5] = g_maxDD;
   g_to[6] = g_maxDDp;
   g_to[7] = dDay;
   g_to[8] = dWeek;
   g_to[9] = dMonth;
   g_to[10] = scale;

//--- one equity sample per second for the live line
   int n = ArraySize(g_eq);
   if(n >= SAMPLES)
     {
      ArrayCopy(g_eq, g_eq, 0, 1, SAMPLES - 1);
      g_eq[SAMPLES - 1] = equity;
     }
   else
     {
      ArrayResize(g_eq, n + 1);
      g_eq[n] = equity;
     }
  }

//+------------------------------------------------------------------+
//| Creates or resizes the canvas and paints the static background   |
//+------------------------------------------------------------------+
bool Prepare(const int h, const int full)
  {
   if(g_ready && h == g_h && full == g_hFull)
      return(true);
   if(!g_ready)
     {
      if(!g_cv.CreateBitmapLabel(0, 0, g_obj, g_px, g_py, g_w, h, COLOR_FORMAT_ARGB_NORMALIZE))
         return(false);
      ObjectSetInteger(0, g_obj, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, g_obj, OBJPROP_HIDDEN, true);
      g_ready = true;
     }
   else
      if(h != g_h)
         g_cv.Resize(g_w, h);
   g_h     = h;
   g_hFull = full;
   g_cv.Background(S(14), C_TOP, C_BOT, C_EDGE, g_accent, full);
   g_cv.Save(g_bg);
   return(true);
  }

//+------------------------------------------------------------------+
//| Round collapse button, the chevron turns with the animation      |
//+------------------------------------------------------------------+
void DrawToggle(const double f)
  {
   int x = 0, y = 0, w = 0, h = 0;
   ToggleRect(x, y, w, h);
   double cx = x + w / 2.0, cy = y + h / 2.0, r = w / 2.0;
   double hv = g_tHov, pr = g_tPrs;
   if(hv > 0.01)
      g_cv.Disc(cx, cy, r, g_accent, 0.30 * hv, Sf(7));
   g_cv.Disc(cx, cy, r - Sf(1.5) * pr, CPanel::Mix(C_TILE, g_accent, 0.10 + 0.22 * hv + 0.35 * pr), 1.0);
   g_cv.Arc(cx, cy, r - Sf(1.5) * pr - 0.5, 1.0, 0.0, 360.0, C_EDGE, 1.0);
//--- "^" when expanded (click to collapse), "v" when collapsed
   double a = M_PI * (1.0 - f), ca = MathCos(a), sa = MathSin(a);
   double px[3], py[3];
   px[0] = -Sf(4.5);
   py[0] = Sf(2.2);
   px[1] = 0.0;
   py[1] = -Sf(2.3);
   px[2] = Sf(4.5);
   py[2] = Sf(2.2);
   double qx[3], qy[3];
   for(int i = 0; i < 3; i++)
     {
      qx[i] = cx + px[i] * ca - py[i] * sa;
      qy[i] = cy + px[i] * sa + py[i] * ca;
     }
   g_cv.Line(qx[0], qy[0], qx[1], qy[1], Sf(1.8), C_INK, 1.0);
   g_cv.Line(qx[1], qy[1], qx[2], qy[2], Sf(1.8), C_INK, 1.0);
  }

//+------------------------------------------------------------------+
//| Collapsed bar: drawdown from peak and floating result            |
//+------------------------------------------------------------------+
void DrawBarFigures(const int left, const int right, const uint ddCol, const double a)
  {
   int    sz[4] = {13, 12, 11, 10};
   string dds   = StringFormat("DD %.2f%%", g_on[4]);
   string fl    = Num(g_on[2], true);
   string txt   = fl;
   int    px    = S(10);
   int    gap   = S(10);
//--- the largest size that fits beside the title; the currency goes first
   for(int k = 0; k < 8; k++)
     {
      px  = S(sz[k / 2]);
      txt = (k % 2 == 0) ? fl + " " + g_cur : fl;
      if(right - g_cv.TextW(dds, px, true) - gap - g_cv.TextW(txt, px, true) >= left)
         break;
     }
   int wf = g_cv.TextW(txt, px, true);
   g_cv.Text(right, S(21), txt, CPanel::Mix(C_TOP, Tone(g_on[2]), a), px, true, TA_RIGHT | TA_VCENTER);
   g_cv.Text(right - wf - gap, S(21), dds, CPanel::Mix(C_TOP, ddCol, a), px, true, TA_RIGHT | TA_VCENTER);
  }

//+------------------------------------------------------------------+
//| One frame                                                        |
//+------------------------------------------------------------------+
void Render()
  {
   int    n     = ArraySize(g_rows);
   int    shown = MathMin(n, MathMax(InpMaxRows, 1));
   int    lines = MathMax(1, shown + (n > shown ? 1 : 0));
   int    full  = S(322) + lines * S(22) + S(34);
   double f     = g_open * g_open * (3.0 - 2.0 * g_open);
   int    h     = g_hBar + (int)MathRound((full - g_hBar) * f);
   if(!Prepare(h, full))
      return;
   g_cv.Load(g_bg);

   ulong  ms  = GetTickCount64();
   double pul = (double)(ms % 1600) / 1600.0;
   int    xl  = S(18), xr = g_w - S(18);

//--- light running along the top edge
   double sx = (double)(ms % 5200) / 5200.0 * (g_w + S(240)) - S(120);
   for(int x = (int)(sx - S(110)); x <= (int)(sx + S(110)); x++)
     {
      double k = 1.0 - MathAbs(x - sx) / S(110);
      g_cv.Bl(x, 1, g_accent, 0.9 * k * k);
      g_cv.Bl(x, 2, g_accent, 0.35 * k * k);
     }

//--- color of the drawdown on the gauge scale
   double scale = MathMax(g_on[10], 0.5);
   double frac  = MathMax(0.0, MathMin(1.0, g_on[4] / scale));
   uint   gcol  = frac < 0.5 ? CPanel::Mix(C_UP, C_MID, frac * 2.0) : CPanel::Mix(C_MID, C_DOWN, frac * 2.0 - 1.0);

//--- header: title, live dot, mode or the collapsed figures, collapse button
   g_cv.Text(xl, S(14), TITLE, C_DIM, S(11), true, TA_LEFT | TA_TOP);
   DrawToggle(f);
   bool   online = InpPreview || (g_login != 0 && TerminalInfoInteger(TERMINAL_CONNECTED));
   double dx     = g_w - S(56);
   if(online)
      g_cv.Disc(dx, S(21), S(3) + S(7) * pul, C_UP, 0.35 * (1.0 - pul));
   g_cv.Disc(dx, S(21), S(3), online ? C_UP : C_DIM, 1.0);
   if(f > 0.02)
      g_cv.Text((int)dx - S(10), S(14), InpPreview ? "PREVIEW" : (online ? "LIVE" : "CONNECTING"), CPanel::Mix(C_TOP, C_DIM, f), S(11), true, TA_RIGHT | TA_TOP);
   if(f < 0.98)
      DrawBarFigures(xl + g_cv.TextW(TITLE, S(11), true) + S(12), (int)dx - S(10), gcol, 1.0 - f);

   if(h > g_hBar + 1)
     {
      //--- gauge: drawdown from the equity peak
      double gx = xl + S(58), gy = S(46) + S(58), gr = S(50), gt = S(9);
      g_cv.Arc(gx, gy, gr, gt, 135.0, 270.0, C_TRACK, 1.0);
      if(frac > 0.003)
         g_cv.Arc(gx, gy, gr, gt, 135.0, 270.0 * frac, gcol, 1.0, S(8));
      else
         g_cv.Disc(gx + gr * MathCos(135.0 * M_PI / 180.0), gy + gr * MathSin(135.0 * M_PI / 180.0), gt / 2.0, gcol, 1.0, S(6) * (0.6 + 0.4 * pul));
      double fm = MathMax(0.0, MathMin(1.0, g_on[6] / scale));
      double am = (135.0 + 270.0 * fm) * M_PI / 180.0;
      g_cv.Disc(gx + (gr + gt / 2.0 + S(6)) * MathCos(am), gy + (gr + gt / 2.0 + S(6)) * MathSin(am), S(2.4), C_INK, 1.0);
      g_cv.Text((int)gx, (int)gy - S(7), StringFormat("%.2f%%", g_on[4]), C_INK, S(23), true, TA_CENTER | TA_VCENTER);
      g_cv.Text((int)gx, (int)gy + S(15), "FROM PEAK", C_DIM, S(9), true, TA_CENTER | TA_VCENTER);
      g_cv.Text((int)gx, (int)gy + S(44), StringFormat("scale %g%%", g_to[10]), C_DIM, S(9), false, TA_CENTER | TA_VCENTER);

      //--- account figures
      int cx = xl + S(136);
      g_cv.Text(cx, S(46), "EQUITY", C_DIM, S(9), true, TA_LEFT | TA_TOP);
      g_cv.Text(cx, S(57), Num(g_on[0]), C_INK, S(24), true, TA_LEFT | TA_TOP);
      g_cv.Text(xr, S(68), g_cur, C_DIM, S(11), true, TA_RIGHT | TA_TOP);
      int ry = S(98);
      g_cv.Text(cx, ry, "Balance", C_DIM, S(12), false, TA_LEFT | TA_TOP);
      g_cv.Text(xr, ry, Num(g_on[1]), C_INK, S(12), true, TA_RIGHT | TA_TOP);
      ry += S(21);
      double flp = g_on[1] > 0 ? g_on[2] / g_on[1] * 100.0 : 0.0;
      string fps = MathAbs(flp) < 0.005 ? "0.00%" : StringFormat("%+.2f%%", flp);
      g_cv.Text(cx, ry, "Floating", C_DIM, S(12), false, TA_LEFT | TA_TOP);
      g_cv.Text(xr, ry, Num(g_on[2], true) + "   " + fps, Tone(g_on[2]), S(12), true, TA_RIGHT | TA_TOP);
      ry += S(21);
      g_cv.Text(cx, ry, "Deepest", C_DIM, S(12), false, TA_LEFT | TA_TOP);
      g_cv.Text(xr, ry, Num(-g_on[5]) + StringFormat("   %.2f%%", g_on[6]), Tone(-g_on[5]), S(12), true, TA_RIGHT | TA_TOP);

      //--- closed result: today, week, month
      string names[3] = {"TODAY", "WEEK", "MONTH"};
      int ty = S(174), th = S(50), gap = S(8);
      int tw = (g_w - 2 * xl - 2 * gap) / 3;
      for(int k = 0; k < 3; k++)
        {
         int tx = xl + k * (tw + gap);
         double v = g_on[7 + k];
         g_cv.RRect(tx, ty, tw, th, S(9), C_TILE, 1.0);
         g_cv.RRect(tx + S(10), ty + th - S(5), tw - S(20), S(2), S(1), Tone(v) == C_INK ? C_DIM : Tone(v), 0.85);
         g_cv.Text(tx + S(10), ty + S(8), names[k], C_DIM, S(9), true, TA_LEFT | TA_TOP);
         g_cv.Text(tx + S(10), ty + S(21), Num(v, true), Tone(v), S(15), true, TA_LEFT | TA_TOP);
        }

      //--- live equity line
      int ly0 = S(236), ly1 = S(252), ly2 = S(294);
      g_cv.Text(xl, ly0, "LIVE EQUITY", C_DIM, S(9), true, TA_LEFT | TA_TOP);
      int cnt = ArraySize(g_eq);
      if(cnt > 1)
        {
         double lo = g_eq[ArrayMinimum(g_eq)], hi = g_eq[ArrayMaximum(g_eq)];
         double span = MathMax(hi - lo, MathMax(hi, 1.0) * 0.0002);
         double mid = (hi + lo) / 2.0;
         lo = mid - span * 0.6;
         hi = mid + span * 0.6;
         uint lc = g_eq[cnt - 1] >= g_eq[0] ? C_UP : C_DOWN;
         if(g_eq[cnt - 1] == g_eq[0])
            lc = g_accent;
         double step = (double)(xr - xl) / (SAMPLES - 1);
         double x0 = xr - (cnt - 1) * step;
         for(int x = (int)MathCeil(x0); x <= xr; x++)
           {
            double fx = (x - x0) / step;
            int i = (int)MathMin(MathFloor(fx), cnt - 2);
            double v = g_eq[i] + (g_eq[i + 1] - g_eq[i]) * (fx - i);
            g_cv.Fade(x, ly2 - (v - lo) / (hi - lo) * (ly2 - ly1), ly2, lc, 0.28);
           }
         double px = x0, py = ly2 - (g_eq[0] - lo) / (hi - lo) * (ly2 - ly1);
         for(int i = 1; i < cnt; i++)
           {
            double qx = x0 + i * step, qy = ly2 - (g_eq[i] - lo) / (hi - lo) * (ly2 - ly1);
            g_cv.Line(px, py, qx, qy, S(1.6), lc, 1.0);
            px = qx;
            py = qy;
           }
         g_cv.Disc(px, py, S(2.6) + S(7) * pul, lc, 0.4 * (1.0 - pul));
         g_cv.Disc(px, py, S(2.6), C_INK, 1.0);
         g_cv.Text(xr, ly0, StringFormat("%d s", cnt), C_DIM, S(9), false, TA_RIGHT | TA_TOP);
        }

      //--- one line per magic number; the bar scale covers every line, shown or not
      int hy = S(306);
      int c1 = xl + S(118), c2 = xl + S(170), c3 = xl + S(254);
      g_cv.Text(xl, hy, "MAGIC", C_DIM, S(9), true, TA_LEFT | TA_TOP);
      g_cv.Text(c1, hy, "POS", C_DIM, S(9), true, TA_RIGHT | TA_TOP);
      g_cv.Text(c2, hy, "LOTS", C_DIM, S(9), true, TA_RIGHT | TA_TOP);
      g_cv.Text(c3, hy, "FLOATING", C_DIM, S(9), true, TA_RIGHT | TA_TOP);
      g_cv.Text(xr, hy, "MONTH", C_DIM, S(9), true, TA_RIGHT | TA_TOP);
      double big = 0;
      for(int i = 0; i < n; i++)
         big = MathMax(big, MathMax(MathAbs(g_rows[i].floating), MathAbs(g_rows[i].month)));
      int y = S(322);
      for(int i = 0; i < shown; i++)
        {
         double lead = g_rows[i].floating != 0 ? g_rows[i].floating : g_rows[i].month;
         g_cv.Text(xl, y, g_rows[i].magic == 0 ? "manual" : IntegerToString(g_rows[i].magic), C_INK, S(12), true, TA_LEFT | TA_TOP);
         g_cv.Text(c1, y, IntegerToString(g_rows[i].pos), C_INK, S(12), false, TA_RIGHT | TA_TOP);
         g_cv.Text(c2, y, DoubleToString(g_rows[i].lots, 2), C_INK, S(12), false, TA_RIGHT | TA_TOP);
         g_cv.Text(c3, y, Num(g_rows[i].floating, true), Tone(g_rows[i].floating), S(12), true, TA_RIGHT | TA_TOP);
         g_cv.Text(xr, y, Num(g_rows[i].month, true), Tone(g_rows[i].month), S(12), true, TA_RIGHT | TA_TOP);
         g_cv.RRect(xl, y + S(17), xr - xl, S(2), S(1), C_TRACK, 1.0);
         if(big > 0)
            g_cv.RRect(xl, y + S(17), MathMax(S(3), (xr - xl) * MathAbs(lead) / big), S(2), S(1), Tone(lead) == C_INK ? g_accent : Tone(lead), 1.0);
         y += S(22);
        }
      if(n == 0)
         g_cv.Text(xl, y, "waiting for the first trade of the month", C_DIM, S(11), false, TA_LEFT | TA_TOP);
      else
         if(n > shown)
            g_cv.Text(xl, y, StringFormat("+ %d more", n - shown), C_DIM, S(11), false, TA_LEFT | TA_TOP);

      //--- signature
      g_cv.RRect(xl, g_hFull - S(31), xr - xl, 1, 0, C_TRACK, 1.0);
      g_cv.Text(g_w / 2, g_hFull - S(24), "E U D O R A   L A B", C_DIM, S(9), true, TA_CENTER | TA_TOP);
     }

   g_cv.Update();
  }
//+------------------------------------------------------------------+

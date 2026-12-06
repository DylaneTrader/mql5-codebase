//+------------------------------------------------------------------+
//|                                                 SessionClock.mq5 |
//|                                                       Eudora Lab |
//|                                            https://eudora-ea.com |
//+------------------------------------------------------------------+
#property copyright "Eudora Lab"
#property link      "https://eudora-ea.com"
#property version   "1.00"
#property description "A 24 hour GMT dial with the Sydney, Tokyo, London and New York sessions,"
#property description "the countdown to the close of the current candle, the live spread against"
#property description "its average and the day range against the 14 day average."
#property description "Drag the panel by its header; the round button collapses it."
#property indicator_chart_window
#property indicator_plots 0

//--- uncomment to print, every 5 seconds, the frames drawn and the Render() time
//#define ESC_PROFILE

#include <Canvas\Canvas.mqh>

//--- session hours are the GMT opening hours in northern winter and every session lasts 9 hours
//--- with the automatic daylight saving London and New York open one hour earlier during their
//--- summer time and Sydney one hour later during its winter time; Tokyo never moves
//--- scripted control: EventChartCustom(chart_id, 9, 0, 0, "EUDORA") clicks the collapse toggle
input group "Panel"
input int    InpX          = 12;               // Distance from the left edge, pixels
input int    InpY          = 24;               // Distance from the top edge, pixels
input int    InpScale      = 100;              // Panel size, percent
input color  InpAccent     = C'77,163,255';    // Accent color
input bool   InpCollapsed  = false;            // Start collapsed
input group "Sessions"
input int    InpSydney     = 21;               // Sydney opens at, hour GMT
input int    InpTokyo      = 0;                // Tokyo opens at, hour GMT
input int    InpLondon     = 8;                // London opens at, hour GMT
input int    InpNewYork    = 13;               // New York opens at, hour GMT
input bool   InpAutoDst    = true;             // Adjust the sessions for daylight saving time automatically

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
//--- session colors
#define C_SYD    0xFF2EC4B6
#define C_TYO    0xFFFF7AA2
#define C_NYC    0xFFF5B94A

//+------------------------------------------------------------------+
//| Canvas with alpha blending and antialiased primitives            |
//+------------------------------------------------------------------+
class CClockCanvas : public CCanvas
  {
public:
   //+------------------------------------------------------------------+
   //| Copies the pixels into a buffer                                  |
   //+------------------------------------------------------------------+
   void              Save(uint &dst[])       { ArrayResize(dst, ArraySize(m_pixels)); ArrayCopy(dst, m_pixels); }

   //+------------------------------------------------------------------+
   //| Restores the pixels from a buffer of the same size               |
   //+------------------------------------------------------------------+
   void              Load(const uint &src[]) { if(ArraySize(src) == ArraySize(m_pixels)) ArrayCopy(m_pixels, src); }

   //+------------------------------------------------------------------+
   //| Blends a color over an opaque pixel, leaves transparent ones     |
   //+------------------------------------------------------------------+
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

   //+------------------------------------------------------------------+
   //| Signed distance to a rounded rectangle                           |
   //+------------------------------------------------------------------+
   static double     Sd(const double px, const double py, const double cx, const double cy, const double hw, const double hh, const double r)
     {
      double qx = MathAbs(px - cx) - (hw - r), qy = MathAbs(py - cy) - (hh - r);
      double ox = MathMax(qx, 0.0), oy = MathMax(qy, 0.0);
      return(MathSqrt(ox * ox + oy * oy) + MathMin(MathMax(qx, qy), 0.0) - r);
     }

   //+------------------------------------------------------------------+
   //| Panel background: rounded, gradient, accent light, thin edge     |
   //+------------------------------------------------------------------+
   void              Background(const double r, const uint cTop, const uint cBot, const uint cEdge, const uint accent)
     {
      double hw = m_width / 2.0, hh = m_height / 2.0;
      for(int y = 0; y < m_height; y++)
        {
         double t = (double)y / MathMax(m_height - 1, 1);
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

   //+------------------------------------------------------------------+
   //| Linear mix of two colors, t from 0 to 1                          |
   //+------------------------------------------------------------------+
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

   //+------------------------------------------------------------------+
   //| Antialiased rounded rectangle                                    |
   //+------------------------------------------------------------------+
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

   //+------------------------------------------------------------------+
   //| Disc with an optional soft halo                                  |
   //+------------------------------------------------------------------+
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

   //+------------------------------------------------------------------+
   //| Full ring, cheaper than a 360 degree arc                         |
   //+------------------------------------------------------------------+
   void              Ring(const double cx, const double cy, const double r, const double th, const uint rgb, const double alpha)
     {
      double R = r + th / 2.0 + 1.5;
      for(int y = (int)MathFloor(cy - R); y <= (int)MathCeil(cy + R); y++)
         for(int x = (int)MathFloor(cx - R); x <= (int)MathCeil(cx + R); x++)
           {
            double dx = x + 0.5 - cx, dy = y + 0.5 - cy;
            double e = MathAbs(MathSqrt(dx * dx + dy * dy) - r) - th / 2.0;
            if(e < 0.5)
               Bl(x, y, rgb, alpha * (e <= -0.5 ? 1.0 : 0.5 - e));
           }
     }

   //+------------------------------------------------------------------+
   //| Arc with round ends; degrees, clockwise on screen, 0 = right     |
   //+------------------------------------------------------------------+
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
            if(e > glow + 0.5)
               continue;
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

   //+------------------------------------------------------------------+
   //| Antialiased line with round ends                                 |
   //+------------------------------------------------------------------+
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

   //+------------------------------------------------------------------+
   //| Text in Segoe UI at the given pixel size                         |
   //+------------------------------------------------------------------+
   void              Text(const int x, const int y, const string s, const uint argb, const int px, const bool bold, const uint align)
     {
      FontSet("Segoe UI", px, bold ? FW_BOLD : FW_NORMAL);
      TextOut(x, y, s, argb, align);
     }
  };

#define SESSIONS      4
#define SESSION_HOURS 9
#define VALUES        5

const string PFX = "ESC_";
CClockCanvas g_cv;
uint     g_bg[], g_bgArc[];
string   g_arcKey = "";
double   g_s = 1.0, g_cx = 0, g_cy = 0;
int      g_w = 0, g_h = 0, g_he = 0, g_hc = 0, g_px = 0, g_py = 0;
bool     g_ready = false, g_expanded = true, g_initOk = false, g_shown = true;
double   g_hOn = 0, g_hTo = 0, g_sweep = 0;
uint     g_accent = 0xFF4DA3FF;
ulong    g_lastData = 0, g_gmtMs = 0, g_lastDraw = 0;
datetime g_gmt = 0;
string   g_tf = "";

//--- sessions: base hour as entered, start hour of the current or next session after daylight saving
string   g_sesName[SESSIONS]  = {"SYDNEY", "TOKYO", "LONDON", "NEW YORK"};
string   g_sesShort[SESSIONS] = {"SYD", "TYO", "LON", "NY"};
int      g_sesBase[SESSIONS];
int      g_sesStart[SESSIONS];
uint     g_sesCol[SESSIONS];
bool     g_sesOpen[SESSIONS];
long     g_sesLeft[SESSIONS];

//--- market: status 0 live, 1 closed, 2 offline; next open in server time, 0 when unknown
int      g_status = 0, g_spN = 0;
double   g_spSum = 0;
bool     g_haveRange = false;
long     g_rem = 0;
datetime g_openAt = 0;

//--- targets (index: 0 spread, 1 average spread, 2 day range %, 3 candle progress, 4 day range points) and what is on screen
double   g_to[VALUES], g_on[VALUES];

//--- mouse
bool     g_press = false, g_drag = false, g_moved = false, g_pressBtn = false, g_hoverBtn = false;
bool     g_locked = false, g_scrollWas = true, g_levelsWas = true;
int      g_offX = 0, g_offY = 0, g_downX = 0, g_downY = 0, g_btnPrev = 0;

#ifdef ESC_PROFILE
ulong    g_pfN = 0, g_pfSum = 0, g_pfMax = 0, g_pfAt = 0;
#endif

//+------------------------------------------------------------------+
//| Scales a size to the screen DPI and to the panel size input      |
//+------------------------------------------------------------------+
int S(const double v) { return((int)MathRound(v * g_s)); }

//+------------------------------------------------------------------+
//| Same scaling, kept fractional for antialiased shapes             |
//+------------------------------------------------------------------+
double SF(const double v) { return(v * g_s); }

//+------------------------------------------------------------------+
//| Indicator initialization                                         |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- one panel per chart: a second copy leaves the first one and the chart as they are
   g_initOk = false;
   if(ObjectFind(0, PFX + "panel") >= 0)
     {
      Print("Session Clock is already running on this chart: this second copy is not started.");
      return(INIT_FAILED);
     }
   g_initOk = true;

   g_s      = TerminalInfoInteger(TERMINAL_SCREEN_DPI) / 96.0 * MathMax(50, MathMin(300, InpScale)) / 100.0;
   g_s      = MathMax(0.25, MathMin(g_s, MathMin(3.0, 4000.0 / 392.0)));
   g_accent = ColorToARGB(InpAccent, 255);
   g_w      = S(392);
   g_he     = S(366);
   g_hc     = S(44);
   g_cx     = SF(118);
   g_cy     = SF(150);
   g_ready  = false;
   g_arcKey = "";
   g_tf     = StringSubstr(EnumToString((ENUM_TIMEFRAMES)_Period), 7);

   g_sesBase[0] = InpSydney;
   g_sesBase[1] = InpTokyo;
   g_sesBase[2] = InpLondon;
   g_sesBase[3] = InpNewYork;
   for(int i = 0; i < SESSIONS; i++)
     {
      g_sesBase[i]  = ((g_sesBase[i] % 24) + 24) % 24;
      g_sesStart[i] = g_sesBase[i];
     }
   g_sesCol[0] = C_SYD;
   g_sesCol[1] = C_TYO;
   g_sesCol[2] = g_accent;
   g_sesCol[3] = C_NYC;

   ArrayInitialize(g_to, 0.0);
   ArrayInitialize(g_on, 0.0);
   g_spSum = 0;
   g_spN   = 0;

   LoadState();
   ClampPos();
   g_hTo   = g_expanded ? g_he : g_hc;
   g_hOn   = g_hTo;
   g_sweep = 0;

   g_locked = false;
   ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, true);

   g_gmt   = TimeGMT();
   g_gmtMs = GetTickCount64();
#ifdef ESC_PROFILE
   g_pfAt  = g_gmtMs;
#endif
   EventSetMillisecondTimer(60);
   Sessions(g_gmt);
   Refresh();
   UpdateCandle();
   Render();
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Indicator deinitialization                                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//--- a refused second copy owns nothing on the chart
   if(!g_initOk)
      return;
   EventKillTimer();
   if(reason == REASON_REMOVE || reason == REASON_CHARTCLOSE)
      DeleteState();
   else
      SaveState();
   Lock(false);
   g_cv.Destroy();
   ObjectDelete(0, PFX + "panel");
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
//| Reads the market once a second and draws the next frame          |
//+------------------------------------------------------------------+
void OnTimer()
  {
   ulong    ms  = GetTickCount64();
   datetime gm  = TimeGMT();
   bool     sec = gm != g_gmt;
//--- the session countdowns follow the GMT clock second by second
   if(sec)
     {
      g_gmt   = gm;
      g_gmtMs = ms;
      Sessions(gm);
     }
   if(ms - g_lastData >= 1000)
      Refresh();
   UpdateCandle();
#ifdef ESC_PROFILE
   if(ms - g_pfAt >= 5000)
     {
      PrintFormat("Session Clock profile: %I64u frames in %.1f s, Render() average %I64u us, maximum %I64u us",
                  g_pfN, (ms - g_pfAt) / 1000.0, g_pfN > 0 ? g_pfSum / g_pfN : (ulong)0, g_pfMax);
      g_pfN   = 0;
      g_pfSum = 0;
      g_pfMax = 0;
      g_pfAt  = ms;
     }
#endif
//--- height of the panel, eased towards the collapsed or the expanded size
   bool   moving = g_press && g_moved;
   double dh = g_hTo - g_hOn;
   if(MathAbs(dh) < 0.6)
      g_hOn = g_hTo;
   else
     {
      g_hOn += dh * 0.24;
      moving = true;
     }
//--- the arcs draw themselves in once the panel is mostly open
   double p = (g_hOn - g_hc) / MathMax(1.0, (double)(g_he - g_hc));
   if(g_expanded && g_sweep < 1.0 && p > 0.6)
     {
      g_sweep = MathMin(1.0, g_sweep + 0.04);
      moving  = true;
     }
//--- bars and the ring ease while the body is on screen and snap once within 0.5% of their range
   bool body = g_hOn > g_hc + 2;
   for(int i = 0; i < VALUES; i++)
     {
      double diff = g_to[i] - g_on[i];
      if(!body || MathAbs(diff) <= Settle(i))
         g_on[i] = g_to[i];
      else
        {
         g_on[i] += diff * 0.16;
         if(i != 4 && (i != 3 || MathAbs(diff) > 0.02))
            moving = true;
        }
     }
//--- nothing is drawn while the chart cannot be seen
   if(!ChartShown())
     {
      g_shown = false;
      return;
     }
   bool wake = !g_shown;
   g_shown = true;
//--- every frame while something moves; at rest 4 frames a second expanded, 1 collapsed
   ulong gap = g_expanded ? 250 : 1000;
   if(moving || wake || (sec && !g_expanded) || ms - g_lastDraw >= gap)
      Render();
  }

//+------------------------------------------------------------------+
//| Mouse: drag by the header, click the toggle; scripted toggle     |
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
//--- a script can press the toggle with EventChartCustom(chart_id, 9, 0, 0, "EUDORA")
   if(id == CHARTEVENT_CUSTOM + 9)
     {
      if(sparam == "EUDORA")
         Toggle();
      return;
     }
   if(id == CHARTEVENT_CHART_CHANGE)
     {
      if(ClampPos())
         Move();
      return;
     }
   if(id != CHARTEVENT_MOUSE_MOVE)
      return;
   int    mx  = (int)lparam, my = (int)dparam;
   int    btn = (int)StringToInteger(sparam) & 1;
   int    lx  = mx - g_px, ly = my - g_py;
   double ddx = lx - BtnX(), ddy = ly - SF(21);
   bool   onBtn   = MathSqrt(ddx * ddx + ddy * ddy) <= SF(12);
   bool   onHead  = lx >= 0 && lx < g_w && ly >= 0 && ly < S(42);
   bool   onPanel = lx >= 0 && lx < g_w && ly >= 0 && ly < MathMax(g_h, g_hc);
   if(onBtn != g_hoverBtn)
     {
      g_hoverBtn = onBtn;
      Render();
     }
   if(btn == 1 && g_btnPrev == 0 && onPanel)
     {
      g_press    = true;
      g_drag     = onHead;
      g_moved    = false;
      g_pressBtn = onBtn;
      g_offX     = lx;
      g_offY     = ly;
      g_downX    = mx;
      g_downY    = my;
      Lock(true);
     }
   else
      if(btn == 1 && g_press)
        {
         if(g_drag && !g_moved && (MathAbs(mx - g_downX) > 3 || MathAbs(my - g_downY) > 3))
            g_moved = true;
         if(g_moved)
           {
            g_px = mx - g_offX;
            g_py = my - g_offY;
            ClampPos();
            Move();
           }
        }
      else
         if(btn == 0 && g_press)
           {
            g_press = false;
            if(g_moved)
               SaveState();
            else
               if(g_pressBtn)
                  Toggle();
            g_moved = false;
           }
//--- released: the chart gets scroll and trade level dragging back once the pointer leaves the panel
   if(!g_press && btn == 0)
      Lock(onPanel);
   g_btnPrev = btn;
  }

//+------------------------------------------------------------------+
//| Collapses or expands the panel                                   |
//+------------------------------------------------------------------+
void Toggle()
  {
   g_expanded = !g_expanded;
   g_hTo      = g_expanded ? g_he : g_hc;
   if(g_expanded)
      g_sweep = 0;
   if(ClampPos())
      Move();
   SaveState();
  }

//+------------------------------------------------------------------+
//| Cubic ease out, 0..1 -> 0..1                                     |
//+------------------------------------------------------------------+
double Ease(const double t)
  {
   double u = 1.0 - MathMax(0.0, MathMin(1.0, t));
   return(1.0 - u * u * u);
  }

//+------------------------------------------------------------------+
//| Snap distance of an eased value, 0.5% of the range it fills      |
//+------------------------------------------------------------------+
double Settle(const int i)
  {
//--- the spread bar is full at twice (average + 5)
   if(i <= 1)
      return(0.01 * (MathMax(g_to[1], 0.0) + 5.0));
//--- the day range bar is full at 150%
   if(i == 2)
      return(0.75);
   if(i == 3)
      return(0.005);
   return(0.005 * MathMax(MathAbs(g_to[4]), 1.0));
  }

//+------------------------------------------------------------------+
//| Midnight GMT of a calendar day                                   |
//+------------------------------------------------------------------+
datetime DayStart(const int year, const int mon, const int day)
  {
   MqlDateTime t;
   ZeroMemory(t);
   t.year = year;
   t.mon  = mon;
   t.day  = day;
   return(StructToTime(t));
  }

//+------------------------------------------------------------------+
//| Midnight GMT of the n-th Sunday of a month                       |
//+------------------------------------------------------------------+
datetime NthSunday(const int year, const int mon, const int n)
  {
   datetime d = DayStart(year, mon, 1);
   MqlDateTime t;
   TimeToStruct(d, t);
   return(d + ((7 - t.day_of_week) % 7 + 7 * (n - 1)) * 86400);
  }

//+------------------------------------------------------------------+
//| Midnight GMT of the last Sunday of a month                       |
//+------------------------------------------------------------------+
datetime LastSunday(const int year, const int mon)
  {
   datetime d = (mon == 12 ? DayStart(year + 1, 1, 1) : DayStart(year, mon + 1, 1)) - 86400;
   MqlDateTime t;
   TimeToStruct(d, t);
   return(d - t.day_of_week * 86400);
  }

//+------------------------------------------------------------------+
//| True while summer time is on in London                           |
//+------------------------------------------------------------------+
bool EuDst(const datetime gmt)
  {
//--- last Sunday of March 01:00 GMT to last Sunday of October 01:00 GMT
   MqlDateTime t;
   TimeToStruct(gmt, t);
   return(gmt >= LastSunday(t.year, 3) + 3600 && gmt < LastSunday(t.year, 10) + 3600);
  }

//+------------------------------------------------------------------+
//| True while daylight saving time is on in New York                |
//+------------------------------------------------------------------+
bool UsDst(const datetime gmt)
  {
//--- second Sunday of March 07:00 GMT to first Sunday of November 06:00 GMT
   MqlDateTime t;
   TimeToStruct(gmt, t);
   return(gmt >= NthSunday(t.year, 3, 2) + 7 * 3600 && gmt < NthSunday(t.year, 11, 1) + 6 * 3600);
  }

//+------------------------------------------------------------------+
//| True while daylight saving time is on in Sydney                  |
//+------------------------------------------------------------------+
bool AuDst(const datetime gmt)
  {
//--- from the Saturday before the first Sunday of October 16:00 GMT
//--- to the Saturday before the first Sunday of April 16:00 GMT
   MqlDateTime t;
   TimeToStruct(gmt, t);
   return(gmt >= NthSunday(t.year, 10, 1) - 8 * 3600 || gmt < NthSunday(t.year, 4, 1) - 8 * 3600);
  }

//+------------------------------------------------------------------+
//| Opening hour GMT of a session on the day that starts at d        |
//+------------------------------------------------------------------+
int StartHour(const int i, const datetime d)
  {
   int base = g_sesBase[i];
   if(!InpAutoDst)
      return(base);
//--- the daylight saving state is read at the winter opening time
   datetime at = d + base * 3600;
   if(i == 0)
      return(AuDst(at) ? base : base + 1);
   if(i == 2)
      return(EuDst(at) ? base - 1 : base);
   if(i == 3)
      return(UsDst(at) ? base - 1 : base);
   return(base);
  }

//+------------------------------------------------------------------+
//| Fingerprint of the inputs the stored state belongs to            |
//+------------------------------------------------------------------+
double Fingerprint()
  {
   return(InpX * 100000.0 + InpY * 10.0 + (InpCollapsed ? 1.0 : 0.0));
  }

//+------------------------------------------------------------------+
//| Name of a terminal global variable of this chart                 |
//+------------------------------------------------------------------+
string GvName(const string key)
  {
   return(PFX + IntegerToString(ChartID()) + "_" + key);
  }

//+------------------------------------------------------------------+
//| Position and collapsed state from the terminal global variables  |
//+------------------------------------------------------------------+
void LoadState()
  {
   g_px       = InpX;
   g_py       = InpY;
   g_expanded = !InpCollapsed;
//--- the stored state counts only while the position inputs are the ones it was saved with
   if(GlobalVariableCheck(GvName("Inputs")) && GlobalVariableGet(GvName("Inputs")) == Fingerprint() &&
      GlobalVariableCheck(GvName("X")) && GlobalVariableCheck(GvName("Y")) && GlobalVariableCheck(GvName("Collapsed")))
     {
      g_px       = (int)GlobalVariableGet(GvName("X"));
      g_py       = (int)GlobalVariableGet(GvName("Y"));
      g_expanded = GlobalVariableGet(GvName("Collapsed")) == 0.0;
     }
   else
      SaveState();
  }

//+------------------------------------------------------------------+
//| Stores position and collapsed state in global variables          |
//+------------------------------------------------------------------+
void SaveState()
  {
   GlobalVariableSet(GvName("X"), g_px);
   GlobalVariableSet(GvName("Y"), g_py);
   GlobalVariableSet(GvName("Collapsed"), g_expanded ? 0.0 : 1.0);
   GlobalVariableSet(GvName("Inputs"), Fingerprint());
  }

//+------------------------------------------------------------------+
//| Removes the stored state of this chart                           |
//+------------------------------------------------------------------+
void DeleteState()
  {
   GlobalVariableDel(GvName("X"));
   GlobalVariableDel(GvName("Y"));
   GlobalVariableDel(GvName("Collapsed"));
   GlobalVariableDel(GvName("Inputs"));
  }

//+------------------------------------------------------------------+
//| Keeps the panel inside the chart, true when it had to move       |
//+------------------------------------------------------------------+
bool ClampPos()
  {
   int cw = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
   int ch = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);
   int ox = g_px, oy = g_py;
   int hh = g_expanded ? g_he : g_hc;
//--- on a chart narrower than the panel the right edge, with the toggle, stays inside
   if(cw > 0)
      g_px = cw >= g_w ? MathMax(0, MathMin(g_px, cw - g_w)) : cw - g_w;
   if(ch > 0)
      g_py = MathMax(0, MathMin(g_py, ch - hh));
   return(ox != g_px || oy != g_py);
  }

//+------------------------------------------------------------------+
//| Moves the chart object to the current position                   |
//+------------------------------------------------------------------+
void Move()
  {
   if(!g_ready)
      return;
   ObjectSetInteger(0, PFX + "panel", OBJPROP_XDISTANCE, g_px);
   ObjectSetInteger(0, PFX + "panel", OBJPROP_YDISTANCE, g_py);
   ChartRedraw();
  }

//+------------------------------------------------------------------+
//| Chart scroll and trade level dragging off over the panel         |
//+------------------------------------------------------------------+
void Lock(const bool on)
  {
   if(on == g_locked)
      return;
   if(on)
     {
      g_scrollWas = (bool)ChartGetInteger(0, CHART_MOUSE_SCROLL);
      g_levelsWas = (bool)ChartGetInteger(0, CHART_DRAG_TRADE_LEVELS);
      ChartSetInteger(0, CHART_MOUSE_SCROLL, false);
      ChartSetInteger(0, CHART_DRAG_TRADE_LEVELS, false);
     }
   else
     {
      ChartSetInteger(0, CHART_MOUSE_SCROLL, g_scrollWas);
      ChartSetInteger(0, CHART_DRAG_TRADE_LEVELS, g_levelsWas);
     }
   g_locked = on;
  }

//+------------------------------------------------------------------+
//| False when the chart window cannot be seen                       |
//+------------------------------------------------------------------+
bool ChartShown()
  {
   long v = 0;
   if(ChartGetInteger(0, CHART_IS_MINIMIZED, 0, v) && v != 0)
      return(false);
   if(ChartGetInteger(0, CHART_WINDOW_IS_VISIBLE, 0, v) && v == 0)
      return(false);
   return(true);
  }

//+------------------------------------------------------------------+
//| Horizontal center of the collapse toggle                         |
//+------------------------------------------------------------------+
double BtnX()
  {
   return(g_w - S(18) - SF(10));
  }

//+------------------------------------------------------------------+
//| True when a session that starts at t belongs to a trading day    |
//+------------------------------------------------------------------+
bool TradingDay(const datetime t)
  {
//--- six hours later the Sydney open of Sunday evening is already Monday, the one of Friday is Saturday
   MqlDateTime s;
   TimeToStruct(t + 6 * 3600, s);
   return(s.day_of_week >= 1 && s.day_of_week <= 5);
  }

//+------------------------------------------------------------------+
//| Open or closed, and seconds to the close or to the next open     |
//+------------------------------------------------------------------+
void SessionState(const int i, const datetime now)
  {
   datetime day0 = now - now % 86400;
   g_sesOpen[i] = false;
   g_sesLeft[i] = 0;
//--- a shifted start can fall on the previous or the next calendar day
   for(int k = -2; k <= 1; k++)
     {
      datetime d  = day0 + k * 86400;
      int      h  = StartHour(i, d);
      datetime t0 = d + h * 3600;
      datetime t1 = t0 + SESSION_HOURS * 3600;
      if(now >= t0 && now < t1 && TradingDay(t0))
        {
         g_sesOpen[i]  = true;
         g_sesLeft[i]  = (long)(t1 - now);
         g_sesStart[i] = ((h % 24) + 24) % 24;
         return;
        }
     }
   for(int k = -1; k <= 8; k++)
     {
      datetime d  = day0 + k * 86400;
      int      h  = StartHour(i, d);
      datetime t0 = d + h * 3600;
      if(t0 > now && TradingDay(t0))
        {
         g_sesLeft[i]  = (long)(t0 - now);
         g_sesStart[i] = ((h % 24) + 24) % 24;
         return;
        }
     }
  }

//+------------------------------------------------------------------+
//| Open or closed state of the four sessions                        |
//+------------------------------------------------------------------+
void Sessions(const datetime now)
  {
   for(int i = 0; i < SESSIONS; i++)
      SessionState(i, now);
  }

//+------------------------------------------------------------------+
//| True when the symbol publishes trade sessions on any day         |
//+------------------------------------------------------------------+
bool HasSessions()
  {
   datetime from = 0, to = 0;
   for(int d = 0; d < 7; d++)
      if(SymbolInfoSessionTrade(_Symbol, (ENUM_DAY_OF_WEEK)d, 0, from, to))
         return(true);
   return(false);
  }

//+------------------------------------------------------------------+
//| True when the symbol trades at least 12 hours on a day           |
//+------------------------------------------------------------------+
bool FullDay(const int dow)
  {
   datetime from = 0, to = 0;
   long     sum  = 0;
   for(uint i = 0; i < 16 && SymbolInfoSessionTrade(_Symbol, (ENUM_DAY_OF_WEEK)dow, i, from, to); i++)
     {
      long f = (long)from, e = (long)to;
      sum += e > f ? e - f : e + 86400 - f;
     }
   return(sum >= 12 * 3600);
  }

//+------------------------------------------------------------------+
//| Symbol trade session now, with a stale quote check               |
//+------------------------------------------------------------------+
bool SymbolOpen(const datetime srv)
  {
   MqlDateTime t;
   TimeToStruct(srv, t);
   uint     secs = (uint)(t.hour * 3600 + t.min * 60 + t.sec);
   datetime from = 0, to = 0;
   bool     any = false, inside = false;
   for(uint i = 0; i < 16 && SymbolInfoSessionTrade(_Symbol, (ENUM_DAY_OF_WEEK)t.day_of_week, i, from, to); i++)
     {
      any = true;
      uint f = (uint)from, e = (uint)to;
      if(e > f ? (secs >= f && secs < e) : (secs >= f || secs < e))
         inside = true;
     }
   long age = (long)(srv - (datetime)SymbolInfoInteger(_Symbol, SYMBOL_TIME));
   if(any)
      return(inside && age < 7200);
//--- a symbol that publishes its week and has no session today is closed, whatever its last quote
   if(HasSessions())
      return(false);
   return(age < 900);
  }

//+------------------------------------------------------------------+
//| Server time of the next trade session open, 0 when unknown       |
//+------------------------------------------------------------------+
datetime NextOpen(const datetime srv)
  {
   datetime day0 = srv - srv % 86400, best = 0;
   MqlDateTime t;
   TimeToStruct(day0, t);
   for(int d = 0; d <= 7; d++)
     {
      datetime from = 0, to = 0;
      int      dow  = (t.day_of_week + d) % 7;
      for(uint i = 0; i < 16 && SymbolInfoSessionTrade(_Symbol, (ENUM_DAY_OF_WEEK)dow, i, from, to); i++)
        {
         datetime st = day0 + d * 86400 + (datetime)((long)from % 86400);
         if(st > srv && (best == 0 || st < best))
            best = st;
        }
     }
   return(best);
  }

//+------------------------------------------------------------------+
//| Today's range against the 14 day average                         |
//+------------------------------------------------------------------+
void ReadRange()
  {
   g_haveRange = false;
   MqlRates r[];
   int n = CopyRates(_Symbol, PERIOD_D1, 0, 30, r);
   if(n < 2 || _Point <= 0)
      return;
//--- weekend bars count only on a symbol that trades the weekend day for at least 12 hours
   bool sat = FullDay(SATURDAY), sun = FullDay(SUNDAY);
   double hi = r[n - 1].high, lo = r[n - 1].low;
   double sum = 0;
   int    cnt = 0;
   for(int i = n - 2; i >= 0 && cnt < 14; i--)
     {
      MqlDateTime t;
      TimeToStruct(r[i].time, t);
      if((t.day_of_week == 6 && !sat) || (t.day_of_week == 0 && !sun))
         continue;
      if(r[i].high > 0 && r[i].low > 0 && r[i].high >= r[i].low)
        {
         sum += r[i].high - r[i].low;
         cnt++;
        }
     }
   g_haveRange = hi > 0 && lo > 0 && hi >= lo && cnt > 0 && sum > 0;
   if(g_haveRange)
     {
      double pts = (hi - lo) / _Point;
      double adr = sum / cnt / _Point;
      g_to[4] = pts;
      g_to[2] = pts / adr * 100.0;
     }
  }

//+------------------------------------------------------------------+
//| Reads status, spread and day range once a second                 |
//+------------------------------------------------------------------+
void Refresh()
  {
   g_lastData = GetTickCount64();
   datetime srv = TimeTradeServer();
   if(!TerminalInfoInteger(TERMINAL_CONNECTED))
      g_status = 2;
   else
      g_status = SymbolOpen(srv) ? 0 : 1;
   g_openAt = g_status == 1 ? NextOpen(srv) : 0;

//--- spread in points; the average counts only the seconds with the market open
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK), bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double sp  = (ask > 0 && bid > 0 && _Point > 0) ? MathRound((ask - bid) / _Point) : (double)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   if(g_status == 0)
     {
      g_spSum += sp;
      g_spN++;
     }
   g_to[0] = sp;
   g_to[1] = g_spN > 0 ? g_spSum / g_spN : sp;
   ReadRange();
  }

//+------------------------------------------------------------------+
//| Bounds of the current candle from the trade server clock         |
//+------------------------------------------------------------------+
void UpdateCandle()
  {
   datetime srv = TimeTradeServer();
   int      ps  = PeriodSeconds(_Period);
   datetime st, en;
   MqlDateTime t;
   TimeToStruct(srv, t);
   if(_Period == PERIOD_MN1)
     {
      t.day  = 1;
      t.hour = 0;
      t.min  = 0;
      t.sec  = 0;
      st = StructToTime(t);
      t.mon++;
      if(t.mon > 12)
        {
         t.mon = 1;
         t.year++;
        }
      en = StructToTime(t);
     }
   else
      if(_Period == PERIOD_W1)
        {
         st = srv - srv % 86400 - t.day_of_week * 86400;
         en = st + 7 * 86400;
        }
      else
        {
         st = srv - srv % MathMax(ps, 1);
         en = st + ps;
        }
   g_rem   = (long)(en - srv);
//--- the progress ring stays empty while the market is not live
   g_to[3] = (g_status == 0 && en > st) ? (double)(srv - st) / (double)(en - st) : 0.0;
  }

//+------------------------------------------------------------------+
//| Time to the candle close: mm:ss, hh:mm:ss or days                |
//+------------------------------------------------------------------+
string Countdown()
  {
   long r = MathMax(g_rem, 0);
   if(r >= 86400)
      return(StringFormat("%dd %02d:%02d", (int)(r / 86400), (int)((r % 86400) / 3600), (int)((r % 3600) / 60)));
   if(PeriodSeconds(_Period) > 3600)
      return(StringFormat("%02d:%02d:%02d", (int)(r / 3600), (int)((r % 3600) / 60), (int)(r % 60)));
   return(StringFormat("%02d:%02d", (int)(r / 60), (int)(r % 60)));
  }

//+------------------------------------------------------------------+
//| A duration as 2h 14m, 5m 02s or 1d 21h                           |
//+------------------------------------------------------------------+
string Dur(const long s)
  {
   if(s >= 86400)
      return(StringFormat("%dd %02dh", (int)(s / 86400), (int)((s % 86400) / 3600)));
   if(s >= 3600)
      return(StringFormat("%dh %02dm", (int)(s / 3600), (int)((s % 3600) / 60)));
   return(StringFormat("%dm %02ds", (int)(s / 60), (int)(s % 60)));
  }

//+------------------------------------------------------------------+
//| Seconds to the next symbol open, -1 when unknown                 |
//+------------------------------------------------------------------+
long OpenLeft()
  {
   if(g_status != 1 || g_openAt == 0)
      return(-1);
   long left = (long)(g_openAt - TimeTradeServer());
   return(left > 0 ? left : 0);
  }

//+------------------------------------------------------------------+
//| Largest font size up to px whose text fits a width               |
//+------------------------------------------------------------------+
int FitFont(const string s, int px, const int maxw)
  {
   g_cv.FontSet("Segoe UI", px, FW_BOLD);
   while(px > S(7) && g_cv.TextWidth(s) > maxw)
     {
      px--;
      g_cv.FontSet("Segoe UI", px, FW_BOLD);
     }
   return(px);
  }

//+------------------------------------------------------------------+
//| Position and size of one of the three tiles                      |
//+------------------------------------------------------------------+
void Tile(const int k, int &tx, int &ty, int &tw, int &th)
  {
   int xl = S(18), gap = S(8);
   ty = S(270);
   th = S(50);
   tw = (g_w - 2 * xl - 2 * gap) / 3;
   tx = xl + k * (tw + gap);
  }

//+------------------------------------------------------------------+
//| Creates or resizes the canvas and paints the static layer        |
//+------------------------------------------------------------------+
bool Prepare(const int h)
  {
   if(g_ready && h == g_h)
      return(true);
   if(!g_ready)
     {
      if(!g_cv.CreateBitmapLabel(0, 0, PFX + "panel", g_px, g_py, g_w, h, COLOR_FORMAT_ARGB_NORMALIZE))
         return(false);
      ObjectSetInteger(0, PFX + "panel", OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, PFX + "panel", OBJPROP_HIDDEN, true);
      g_ready = true;
     }
   else
     {
      if(!g_cv.Resize(g_w, h))
         return(false);
      ObjectSetInteger(0, PFX + "panel", OBJPROP_XSIZE, g_w);
      ObjectSetInteger(0, PFX + "panel", OBJPROP_YSIZE, h);
     }
   g_h      = h;
   g_arcKey = "";
   g_cv.Background(S(14), C_TOP, C_BOT, C_EDGE, g_accent);
   g_cv.Text(S(18), S(14), "SESSION CLOCK", C_DIM, S(11), true, TA_LEFT | TA_TOP);
   if(h > g_hc + 2)
      BakeDial();
//--- signature, once the panel is almost fully open
   if((double)(h - g_hc) / MathMax(1.0, (double)(g_he - g_hc)) > 0.97)
     {
      g_cv.RRect(S(18), h - S(31), g_w - 2 * S(18), 1, 0, C_TRACK, 1.0);
      g_cv.Text(g_w / 2, h - S(24), "E U D O R A   L A B", C_DIM, S(9), true, TA_CENTER | TA_TOP);
     }
   g_cv.Save(g_bg);
   return(true);
  }

//+------------------------------------------------------------------+
//| Static part of the dial: tracks, hour ticks and labels           |
//+------------------------------------------------------------------+
void BakeDial()
  {
   double cx = g_cx, cy = g_cy;
   for(int i = 0; i < SESSIONS; i++)
      g_cv.Ring(cx, cy, SF(80) - i * SF(9), SF(6), C_TRACK, 0.8);
   g_cv.Ring(cx, cy, SF(42), SF(3), C_TRACK, 1.0);
   for(int hr = 0; hr < 24; hr++)
     {
      double a = (-90.0 + hr * 15.0) * M_PI / 180.0;
      bool   major = (hr % 6) == 0;
      double r0 = SF(86), r1 = major ? SF(93) : SF(89.5);
      g_cv.Line(cx + r0 * MathCos(a), cy + r0 * MathSin(a), cx + r1 * MathCos(a), cy + r1 * MathSin(a),
                major ? SF(1.6) : SF(1.0), major ? C_INK : C_DIM, major ? 0.75 : 0.5);
     }
   g_cv.Text((int)cx, (int)(cy - SF(102)), "0", C_DIM, S(9), true, TA_CENTER | TA_VCENTER);
   g_cv.Text((int)(cx + SF(102)), (int)cy, "6", C_DIM, S(9), true, TA_CENTER | TA_VCENTER);
   g_cv.Text((int)cx, (int)(cy + SF(102)), "12", C_DIM, S(9), true, TA_CENTER | TA_VCENTER);
   g_cv.Text((int)(cx - SF(102)), (int)cy, "18", C_DIM, S(9), true, TA_CENTER | TA_VCENTER);
   g_cv.Text(S(18), (int)(cy + SF(98)), "GMT", C_DIM, S(9), true, TA_LEFT | TA_VCENTER);
//--- tile plates and their titles
   string names[3] = {"SPREAD", "DAY RANGE", "GMT / SERVER"};
   for(int k = 0; k < 3; k++)
     {
      int tx, ty, tw, th;
      Tile(k, tx, ty, tw, th);
      g_cv.RRect(tx, ty, tw, th, SF(9), C_TILE, 1.0);
      g_cv.Text(tx + S(10), ty + S(8), names[k], C_DIM, S(9), true, TA_LEFT | TA_TOP);
     }
  }

//+------------------------------------------------------------------+
//| Key of the cached dim arcs: height, hours, open sessions         |
//+------------------------------------------------------------------+
string ArcKey()
  {
   string key = IntegerToString(g_h);
   for(int i = 0; i < SESSIONS; i++)
      key += StringFormat("|%d%s", g_sesStart[i], g_sesOpen[i] ? "o" : "c");
   return(key);
  }

//+------------------------------------------------------------------+
//| Dim arcs of the closed sessions, cached while at rest            |
//+------------------------------------------------------------------+
void DimArcs()
  {
   for(int i = 0; i < SESSIONS; i++)
      if(!g_sesOpen[i])
         g_cv.Arc(g_cx, g_cy, SF(80) - i * SF(9), SF(6), -90.0 + g_sesStart[i] * 15.0, 15.0 * SESSION_HOURS, g_sesCol[i], 0.28);
  }

//+------------------------------------------------------------------+
//| Thin bar with a track and a mark for the reference               |
//+------------------------------------------------------------------+
void Bar(const int x, const int y, const int w, const double frac, const uint rgb, const double mark)
  {
   g_cv.RRect(x, y, w, SF(3), SF(1.5), C_TRACK, 1.0);
   double f = MathMax(0.0, MathMin(1.0, frac));
   if(f > 0.0)
      g_cv.RRect(x, y, MathMax(SF(3), w * f), SF(3), SF(1.5), rgb, 1.0);
   g_cv.RRect(x + w * mark - SF(0.75), y - SF(2), SF(1.5), SF(7), SF(0.75), C_INK, 0.55);
  }

//+------------------------------------------------------------------+
//| Collapsed bar: open sessions and the candle countdown            |
//+------------------------------------------------------------------+
void DrawBar(const int xl, const int right, const double br)
  {
//--- with the market not live the candle countdown gives way to the time to the next open
   long   ol = OpenLeft();
   string cd = g_status == 0 ? Countdown() : (ol >= 0 ? "opens " + Dur(ol) : "--");
   g_cv.Text(right, S(21), cd, C_INK, S(12), true, TA_RIGHT | TA_VCENTER);
   int cw = g_cv.TextWidth(cd);
   g_cv.FontSet("Segoe UI", S(11), FW_BOLD);
   int x = xl + g_cv.TextWidth("SESSION CLOCK") + S(16);
   int avail = right - cw - S(12) - x;
//--- full names when they fit, short ones otherwise
   g_cv.FontSet("Segoe UI", S(10), FW_BOLD);
   int full = 0, n = 0;
   for(int i = 0; i < SESSIONS; i++)
      if(g_sesOpen[i])
        {
         full += S(20) + g_cv.TextWidth(g_sesName[i]);
         n++;
        }
   if(n == 0)
     {
      g_cv.Text(x, S(21), g_status == 1 ? "market closed" : "no session open", C_DIM, S(10), false, TA_LEFT | TA_VCENTER);
      return;
     }
   bool shrt = full > avail;
   for(int i = 0; i < SESSIONS; i++)
     {
      if(!g_sesOpen[i])
         continue;
      string s = shrt ? g_sesShort[i] : g_sesName[i];
      g_cv.Disc(x + SF(3), SF(21), SF(3), g_sesCol[i], 1.0, SF(2) + SF(2) * br);
      g_cv.Text(x + S(10), S(21), s, C_INK, S(10), true, TA_LEFT | TA_VCENTER);
      x += S(20) + g_cv.TextWidth(s);
     }
  }

//+------------------------------------------------------------------+
//| Expanded body: dial, legend and tiles                            |
//+------------------------------------------------------------------+
void DrawBody(const int xl, const int xr, const ulong ms, const double pul, const double br, const bool cached)
  {
   double cx = g_cx, cy = g_cy;
   double e  = Ease(g_sweep);

//--- session arcs, outer to inner, each one sweeping in a little after the previous; the dim ones may be cached
   for(int i = 0; i < SESSIONS; i++)
     {
      double si = (g_sweep - i * 0.08) / 0.76;
      double sw = 15.0 * SESSION_HOURS * Ease(si);
      double a0 = -90.0 + g_sesStart[i] * 15.0;
      double rr = SF(80) - i * SF(9);
      if(g_sesOpen[i])
         g_cv.Arc(cx, cy, rr, SF(6), a0, sw, g_sesCol[i], 1.0, SF(4) + SF(3) * br);
      else
         if(!cached)
            g_cv.Arc(cx, cy, rr, SF(6), a0, sw, g_sesCol[i], 0.28);
     }

//--- candle progress ring, empty while the market is not live
   double prog = MathMax(0.0, MathMin(1.0, g_on[3])) * e;
   if(g_status == 0 && prog > 0.002)
      g_cv.Arc(cx, cy, SF(42), SF(3), -90.0, 360.0 * prog, g_accent, 1.0, SF(4));

//--- hand on the current GMT time, smooth between the seconds
   double frac = MathMin(0.999, (double)(ms - g_gmtMs) / 1000.0);
   double hh   = ((double)((long)g_gmt % 86400) + frac) / 3600.0;
   double ang  = (-90.0 + hh * 15.0 * e) * M_PI / 180.0;
   double ca   = MathCos(ang), sa = MathSin(ang);
   g_cv.Line(cx + SF(47) * ca, cy + SF(47) * sa, cx + SF(85) * ca, cy + SF(85) * sa, SF(1.3), C_INK, 0.8);
   double hx = cx + SF(88.5) * ca, hy = cy + SF(88.5) * sa;
   g_cv.Disc(hx, hy, SF(3.2) + SF(7) * pul, g_accent, 0.4 * (1.0 - pul));
   g_cv.Disc(hx, hy, SF(3.2), C_INK, 1.0);

//--- center: the candle countdown while live, otherwise the market state and the time to the next open
   if(g_status == 0)
     {
      string cd = Countdown();
      int    len = StringLen(cd);
      int    fs  = len <= 5 ? S(22) : (len <= 8 ? S(17) : S(14));
      g_cv.Text((int)cx, (int)(cy - SF(21)), "CLOSES IN", C_DIM, S(8), true, TA_CENTER | TA_VCENTER);
      g_cv.Text((int)cx, (int)cy, cd, C_INK, fs, true, TA_CENTER | TA_VCENTER);
      g_cv.Text((int)cx, (int)(cy + SF(20)), g_tf, C_DIM, S(9), true, TA_CENTER | TA_VCENTER);
     }
   else
     {
      string head = g_status == 1 ? "MARKET CLOSED" : "OFFLINE";
      long   ol   = OpenLeft();
      if(ol >= 0)
        {
         string d = Dur(ol);
         g_cv.Text((int)cx, (int)(cy - SF(12)), head, C_INK, FitFont(head, S(11), S(68)), true, TA_CENTER | TA_VCENTER);
         g_cv.Text((int)cx, (int)(cy + SF(6)), "OPENS IN", C_DIM, S(8), true, TA_CENTER | TA_VCENTER);
         g_cv.Text((int)cx, (int)(cy + SF(20)), d, C_INK, FitFont(d, S(13), S(60)), true, TA_CENTER | TA_VCENTER);
        }
      else
         g_cv.Text((int)cx, (int)cy, head, C_INK, FitFont(head, S(11), S(70)), true, TA_CENTER | TA_VCENTER);
     }

//--- legend, one line per session
   int lx0 = (int)(cx + SF(104)), lw = xr - lx0;
   for(int i = 0; i < SESSIONS; i++)
     {
      int  y  = S(62) + i * S(44), eh = S(40);
      bool op = g_sesOpen[i];
      uint col = g_sesCol[i];
      if(op)
        {
         g_cv.RRect(lx0, y, lw, eh, SF(9), C_TILE, 1.0);
         g_cv.RRect(lx0 + SF(1), y + SF(10), SF(3), eh - SF(20), SF(1.5), col, 1.0);
        }
      g_cv.Disc(lx0 + SF(14), y + SF(14), SF(3.5), col, op ? 1.0 : 0.45, op ? SF(3) + SF(3) * br : 0.0);
      g_cv.Text(lx0 + S(24), y + S(14), g_sesName[i], op ? C_INK : C_DIM, S(11), true, TA_LEFT | TA_VCENTER);
      g_cv.Text(xr - S(8), y + S(14), StringFormat("%02d-%02d", g_sesStart[i], (g_sesStart[i] + SESSION_HOURS) % 24), C_DIM, S(9), false, TA_RIGHT | TA_VCENTER);
      string st = op ? "open, closes in " + Dur(g_sesLeft[i]) : "opens in " + Dur(g_sesLeft[i]);
      g_cv.Text(lx0 + S(24), y + S(29), st, op ? CClockCanvas::Mix(C_DIM, C_INK, 0.6) : C_DIM, S(10), false, TA_LEFT | TA_VCENTER);
     }

//--- tiles: spread, day range, clocks; the texts show the values read, the bars ease
   for(int k = 0; k < 3; k++)
     {
      int tx, ty, tw, th;
      Tile(k, tx, ty, tw, th);
      int bx = tx + S(10), bw = tw - S(20), by = ty + th - S(8);
      if(k == 0)
        {
         if(g_status == 0)
           {
            double rt = (g_to[0] + 5.0) / (MathMax(g_to[1], 0.0) + 5.0);
            double rb = (g_on[0] + 5.0) / (MathMax(g_on[1], 0.0) + 5.0);
            uint   c  = rt <= 1.15 ? C_UP : (rt <= 1.6 ? C_MID : C_DOWN);
            g_cv.Text(tx + S(10), ty + S(20), StringFormat("%.0f pt", g_to[0]), C_INK, S(15), true, TA_LEFT | TA_TOP);
            g_cv.Text(tx + tw - S(10), ty + S(25), StringFormat("avg %.1f", g_to[1]), C_DIM, S(10), false, TA_RIGHT | TA_TOP);
            Bar(bx, by, bw, rb / 2.0, c, 0.5);
           }
         else
           {
            g_cv.Text(tx + S(10), ty + S(20), "--", C_INK, S(15), true, TA_LEFT | TA_TOP);
            if(g_spN > 0)
               g_cv.Text(tx + tw - S(10), ty + S(25), StringFormat("avg %.1f", g_to[1]), C_DIM, S(10), false, TA_RIGHT | TA_TOP);
           }
        }
      if(k == 1)
        {
         if(g_haveRange)
           {
            g_cv.Text(tx + S(10), ty + S(20), StringFormat("%.0f%%", g_to[2]), C_INK, S(15), true, TA_LEFT | TA_TOP);
            g_cv.Text(tx + tw - S(10), ty + S(25), StringFormat("%.0f pt", g_to[4]), C_DIM, S(10), false, TA_RIGHT | TA_TOP);
            Bar(bx, by, bw, g_on[2] / 150.0, g_to[2] <= 100.0 ? g_accent : C_MID, 100.0 / 150.0);
           }
         else
           {
            g_cv.Text(tx + S(10), ty + S(20), "--", C_INK, S(15), true, TA_LEFT | TA_TOP);
            g_cv.Text(tx + tw - S(10), ty + S(25), "loading", C_DIM, S(10), false, TA_RIGHT | TA_TOP);
           }
        }
      if(k == 2)
        {
         g_cv.Text(tx + S(10), ty + S(19), TimeToString(g_gmt, TIME_SECONDS), C_INK, S(14), true, TA_LEFT | TA_TOP);
         g_cv.Text(tx + S(10), ty + S(35), "server " + TimeToString(TimeTradeServer(), TIME_SECONDS), C_DIM, S(9), false, TA_LEFT | TA_TOP);
        }
     }
  }

//+------------------------------------------------------------------+
//| One frame, timed when ESC_PROFILE is defined                     |
//+------------------------------------------------------------------+
void Render()
  {
#ifdef ESC_PROFILE
   ulong t0 = GetMicrosecondCount();
#endif
   if(!Prepare((int)MathRound(g_hOn)))
      return;
   g_lastDraw = GetTickCount64();
//--- static layer, with the dim arcs of the closed sessions once the sweep is over
   bool body   = g_h > g_hc + 2;
   bool cached = body && g_sweep >= 1.0;
   if(cached)
     {
      string key = ArcKey();
      if(key != g_arcKey)
        {
         g_cv.Load(g_bg);
         DimArcs();
         g_cv.Save(g_bgArc);
         g_arcKey = key;
        }
      else
         g_cv.Load(g_bgArc);
     }
   else
      g_cv.Load(g_bg);

   ulong  ms  = g_lastDraw;
   double pul = (double)(ms % 1600) / 1600.0;
   double br  = 0.5 + 0.5 * MathSin((double)(ms % 2400) / 2400.0 * 2.0 * M_PI);
   int    xl  = S(18), xr = g_w - S(18);
   double p   = MathMax(0.0, MathMin(1.0, (g_hOn - g_hc) / MathMax(1.0, (double)(g_he - g_hc))));

//--- light running along the top edge
   double sx = (double)(ms % 5200) / 5200.0 * (g_w + S(240)) - S(120);
   for(int x = (int)(sx - S(110)); x <= (int)(sx + S(110)); x++)
     {
      double k = 1.0 - MathAbs(x - sx) / S(110);
      g_cv.Bl(x, 1, g_accent, 0.9 * k * k);
      g_cv.Bl(x, 2, g_accent, 0.35 * k * k);
     }

//--- round toggle; the chevron turns over while the panel opens or closes
   double bx = BtnX(), by = SF(21);
   g_cv.Disc(bx, by, SF(10), g_hoverBtn ? CClockCanvas::Mix(C_TILE, g_accent, 0.3) : C_TILE, 1.0);
   g_cv.Ring(bx, by, SF(10), SF(1), g_hoverBtn ? g_accent : C_EDGE, 1.0);
   double cv = (2.0 * p - 1.0) * SF(2.2), cw = SF(4);
   g_cv.Line(bx - cw, by + cv, bx, by - cv, SF(1.6), C_INK, 0.9);
   g_cv.Line(bx, by - cv, bx + cw, by + cv, SF(1.6), C_INK, 0.9);

//--- live dot
   double dx = bx - SF(22), dy = SF(21);
   if(g_status == 0)
      g_cv.Disc(dx, dy, SF(3) + SF(7) * pul, C_UP, 0.35 * (1.0 - pul));
   g_cv.Disc(dx, dy, SF(3), g_status == 0 ? C_UP : C_DIM, 1.0);
   int tx = (int)(dx - SF(10));
   if(p >= 0.5)
      g_cv.Text(tx, S(14), g_status == 0 ? "LIVE" : (g_status == 1 ? "CLOSED" : "OFFLINE"), C_DIM, S(11), true, TA_RIGHT | TA_TOP);
   else
      DrawBar(xl, tx, br);

//--- dial, legend and tiles
   if(body)
      DrawBody(xl, xr, ms, pul, br, cached);

   g_cv.Update();
#ifdef ESC_PROFILE
   ulong us = GetMicrosecondCount() - t0;
   g_pfN++;
   g_pfSum += us;
   if(us > g_pfMax)
      g_pfMax = us;
#endif
  }
//+------------------------------------------------------------------+

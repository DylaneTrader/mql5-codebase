//+------------------------------------------------------------------+
//|                                      Thanos_Level_Strength.mq5   |
//|                                       Copyright 2026, Thanos AI  |
//+------------------------------------------------------------------+
//| Draws the unbroken swing highs and lows of a chosen timeframe    |
//| (H1 by default) and shades each one by its strength, scored from |
//| two things: how old the level is and how many times price came   |
//| back to it and was turned away (a "hold").                       |
//|                                                                  |
//| Swing    : a bar whose high (low) is the extreme of the bars on  |
//|            both sides (Swing bars each side, default 5).         |
//| Test     : a later closed bar whose extreme comes within 0.1 ATR |
//|            of the level from the inside.                         |
//| Hold     : after a test, price closes 0.7 ATR away from the      |
//|            level within 12 bars before it closes 0.3 ATR beyond. |
//| Broken   : a close 0.3 ATR beyond during a test, or 0.5 ATR      |
//|            beyond at any other time. Broken levels are removed.  |
//| Strength : 1 + age points (1 day+: 1, 7 days+: 2)                |
//|              + hold points (1 hold: 1, 2+ holds: 2) -> 1..5.     |
//|                                                                  |
//| Only closed bars of the level timeframe are used, so a drawn     |
//| level never changes because of the bar that is still forming.    |
//|                                                                  |
//| 2.00: new look, drawn on canvases (standard library Canvas.mqh): |
//| a glow band or a plain line per level (brighter = stronger), a   |
//| price tag with a 5-step strength meter, and a panel listing the  |
//| nearest levels. Double-click the panel to fold it into a strip;  |
//| the three dots switch the colour theme. It never trades.         |
//+------------------------------------------------------------------+
#property copyright   "Copyright 2026, Effiong Lolang"
#property version     "2.02"
#property description "Thanos AI Level Strength: unbroken swing highs and lows, shaded by age and by the number of times price was turned away (holds)."
#property description "Strength 1 (faint) to 5 (bright). Uses closed bars only. Double-click the panel to fold it. Free tool from the developer of Thanos AI."
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

#include <Canvas\Canvas.mqh>

//--- input choices
enum ENUM_TLS_THEME
  {
   TLS_AURUM = 0,   // Aurum
   TLS_EMBER = 1,   // Ember
   TLS_ICE   = 2    // Ice
  };
enum ENUM_TLS_LINES
  {
   TLS_GLOW  = 0,   // Glow
   TLS_SOLID = 1,   // Solid
   TLS_DASH  = 2,   // Dashed
   TLS_DOT   = 3    // Dotted
  };
enum ENUM_TLS_CORNER
  {
   TLS_BL = 0,      // Bottom left
   TLS_TL = 1       // Top left
  };

//--- inputs (labels kept short: MT5 truncates long ones)
input ENUM_TIMEFRAMES Level_TF     = PERIOD_H1;   // Level timeframe
input int             Swing_Bars   = 5;           // Swing bars each side
input int             History_Bars = 2000;        // History bars
input int             Max_Levels   = 5;           // Levels per side
input int             Min_Strength = 1;           // Min strength (1-5)
input ENUM_TLS_THEME  Theme        = TLS_ICE;     // Theme
input ENUM_TLS_LINES  Line_Style   = TLS_GLOW;    // Line style
input bool            Show_Panel   = true;        // Show panel
input ENUM_TLS_CORNER Panel_Corner = TLS_BL;      // Panel corner
input bool            Show_Labels  = true;        // Show labels
input bool            Make_Room    = true;        // Make room for labels

//--- fixed rules (from the research behind the tool; not tuning knobs)
#define ATR_N     14        // ATR length (simple mean of true range)
#define TOUCH     0.10      // a test comes within this x ATR of the level
#define AWAY      0.70      // a hold closes this x ATR away
#define THRU      0.30      // a break during a test closes this x ATR beyond
#define BREAK_X   0.50      // a break at any other time closes this x ATR beyond
#define RACE      12        // bars a test has to resolve
#define GAP       6         // bars after confirmation before the first test counts
#define MERGE     0.35      // same-side levels closer than this x ATR are merged

//--- panel footer text (empty = the strength legend)
#define TLS_FOOT  ""

string PFX = "TLS_";                // per copy: "TLS_" for the first copy on a chart, "TLS1_", "TLS2_" ... for more (OnInit)

struct TLevel
  {
   double            price;
   int               side;      // +1 resistance (swing high), -1 support (swing low)
   datetime          born;      // time of the swing bar
   int               holds;
   int               strength;
  };

TLevel   g_lv[];
int      g_nLv     = 0;
int      g_sel[];                // the levels on show (indices into g_lv): merged, filtered, nearest per side
int      g_nSel    = 0;
double   g_atr     = 0;          // latest ATR of the level timeframe
datetime g_tfBar   = 0;          // last closed level-timeframe bar used
datetime g_chBar   = 0;          // last chart bar drawn
bool     g_need    = true;
long     g_cid     = 0;          // this indicator's chart
double   g_sc      = 1.0;        // screen scale (DPI / 96)
//--- the settings in use: each starts from its input; a change made on the panel is saved for this chart while the inputs stay the same
ENUM_TIMEFRAMES g_tf = PERIOD_H1;
int      g_swing = 5, g_hist = 2000, g_maxLv = 5, g_minStr = 1, g_corner = 0, g_iconKind = 1;   // icon: 0 mark, 1 tile, 2 pill
bool     g_labels = true, g_room = true;
ENUM_TIMEFRAMES TFS[8] = {PERIOD_M1, PERIOD_M5, PERIOD_M15, PERIOD_M30, PERIOD_H1, PERIOD_H4, PERIOD_D1, PERIOD_W1};
int      HSTEPS[7] = {500, 1000, 2000, 3000, 5000, 10000, 20000};

//+------------------------------------------------------------------+
//| Colours: Aurum = the website's tokens; Ember / Ice = the EA      |
//| dashboard themes                                                 |
//+------------------------------------------------------------------+
#define RGB(r, g, b) ((uint)(((r) << 16) | ((g) << 8) | (b)))
struct TTheme
  {
   uint              base, base2, acc, hi, fg, soft, mute, res, sup;
  };
TTheme   T;
int      g_theme   = 0;

void SetTheme(int t)
  {
   g_theme = t;
   if(t == 2)
     {
      T.base = RGB(5, 9, 18);    T.base2 = RGB(10, 18, 34);   T.acc = RGB(95, 212, 255);  T.hi = RGB(143, 230, 255);
      T.fg = RGB(230, 237, 247); T.soft = RGB(200, 212, 230); T.mute = RGB(138, 154, 181); T.res = RGB(255, 138, 154); T.sup = RGB(126, 224, 181);
     }
   else
      if(t == 1)
        {
         T.base = RGB(14, 13, 13);  T.base2 = RGB(24, 21, 18);   T.acc = RGB(233, 179, 95);  T.hi = RGB(255, 213, 144);
         T.fg = RGB(239, 233, 223); T.soft = RGB(210, 201, 188); T.mute = RGB(143, 135, 122); T.res = RGB(232, 144, 126); T.sup = RGB(143, 212, 182);
        }
      else
        {
         T.base = RGB(11, 16, 32);  T.base2 = RGB(17, 23, 42);   T.acc = RGB(214, 170, 88);  T.hi = RGB(243, 212, 143);
         T.fg = RGB(242, 236, 224); T.soft = RGB(217, 221, 230); T.mute = RGB(151, 160, 179); T.res = RGB(227, 129, 138); T.sup = RGB(112, 190, 158);
        }
  }
uint DotColour(int t) { return (t == 2) ? RGB(95, 212, 255) : (t == 1) ? RGB(233, 140, 58) : RGB(214, 170, 88); }
uint Lerp(uint a, uint b, double t)
  {
   t = MathMax(0.0, MathMin(1.0, t));
   int r = (int)MathRound(((a >> 16) & 0xFF) + ((double)((b >> 16) & 0xFF) - ((a >> 16) & 0xFF)) * t);
   int g = (int)MathRound(((a >> 8) & 0xFF) + ((double)((b >> 8) & 0xFF) - ((a >> 8) & 0xFF)) * t);
   int l = (int)MathRound((a & 0xFF) + ((double)(b & 0xFF) - (a & 0xFF)) * t);
   return RGB(r, g, l);
  }
uint Argb(uint rgb, double a) { return ((uint)MathRound(MathMax(0.0, MathMin(1.0, a)) * 255.0) << 24) | (rgb & 0xFFFFFF); }
uint SideCol(int side) { return (side > 0) ? T.res : T.sup; }
//--- the lines sit on the chart itself: on a light background they take deeper shades of the same colours, so faint levels stay visible
bool g_light = false;
uint LineCol(int side)
  {
   if(!g_light) return SideCol(side);
   if(g_theme == 2) return (side > 0) ? RGB(204, 52, 84) : RGB(16, 134, 118);
   if(g_theme == 1) return (side > 0) ? RGB(196, 84, 52) : RGB(30, 132, 98);
   return (side > 0) ? RGB(192, 64, 74) : RGB(22, 128, 96);
  }
bool ChartIsLight(long cid)
  {
   uint bg = (uint)ChartGetInteger(cid, CHART_COLOR_BACKGROUND);   // MQL colour = 0x00BBGGRR
   return (0.30 * (bg & 0xFF) + 0.59 * ((bg >> 8) & 0xFF) + 0.11 * ((bg >> 16) & 0xFF)) > 140;
  }
const int ALPHA_ZONE[5] = {26, 46, 72, 100, 132};
const int ALPHA_LINE[5] = {110, 150, 190, 225, 255};

//+------------------------------------------------------------------+
//| Canvas with direct pixel blending                                |
//+------------------------------------------------------------------+
class CPix : public CCanvas
  {
public:
   int               W(void) { return m_width; }
   int               H(void) { return m_height; }
   void              Wipe(void) { ArrayInitialize(m_pixels, 0); }
   //--- "over" blend of colour rgb at opacity a (0..1) into pixel x,y (straight alpha)
   void              Mix(const int x, const int y, const uint rgb, double a)
     {
      if(a <= 0.002 || x < 0 || y < 0 || x >= m_width || y >= m_height) return;
      if(a > 1.0) a = 1.0;
      int    i  = y * m_width + x;
      uint   d  = m_pixels[i];
      if((d >> 24) == 0) { m_pixels[i] = ((uint)MathRound(a * 255.0) << 24) | (rgb & 0xFFFFFF); return; }   // empty pixel: no blending needed
      double da = (double)(d >> 24) / 255.0;
      double k  = da * (1.0 - a);
      double oa = a + k;
      if(oa <= 0.0) return;
      double r = (((rgb >> 16) & 0xFF) * a + ((d >> 16) & 0xFF) * k) / oa;
      double g = (((rgb >> 8) & 0xFF) * a + ((d >> 8) & 0xFF) * k) / oa;
      double b = ((rgb & 0xFF) * a + (d & 0xFF) * k) / oa;
      m_pixels[i] = ((uint)MathRound(oa * 255.0) << 24) | ((uint)MathRound(r) << 16) | ((uint)MathRound(g) << 8) | (uint)MathRound(b);
     }
  };

CPix     g_bk;                   // levels: bands and lines (behind the candles)
CPix     g_tg;                   // price tags (a column at the right edge)
CPix     g_pn;                   // panel or folded strip
CPix     g_ms;                   // never created: only measures text
bool     g_bkOn = false, g_tgOn = false, g_pnOn = false, g_tgNew = false;

//+------------------------------------------------------------------+
//| Small geometry helpers (signed distances, 1 px anti-aliasing)    |
//+------------------------------------------------------------------+
double Cov(double sd) { return MathMax(0.0, MathMin(1.0, 0.5 - sd)); }
double SdRR(double px, double py, double x0, double y0, double x1, double y1, double r)
  {
   double hw = (x1 - x0) / 2.0, hh = (y1 - y0) / 2.0;
   r = MathMin(r, MathMin(hw, hh));
   double qx = MathAbs(px - (x0 + hw)) - (hw - r), qy = MathAbs(py - (y0 + hh)) - (hh - r);
   double ox = MathMax(qx, 0.0), oy = MathMax(qy, 0.0);
   return MathSqrt(ox * ox + oy * oy) + MathMin(MathMax(qx, qy), 0.0) - r;
  }
//--- convex triangle (any winding): max of the three edge distances (exact inside, close enough outside)
double SdTri(double px, double py, double ax, double ay, double bx, double by, double cx, double cy)
  {
   double xs[3], ys[3];
   xs[0] = ax; ys[0] = ay; xs[1] = bx; ys[1] = by; xs[2] = cx; ys[2] = cy;
   double gx = (ax + bx + cx) / 3.0, gy = (ay + by + cy) / 3.0, sd = -DBL_MAX;
   for(int i = 0; i < 3; i++)
     {
      int    j = (i + 1) % 3;
      double ex = xs[j] - xs[i], ey = ys[j] - ys[i], len = MathSqrt(ex * ex + ey * ey);
      if(len <= 0) continue;
      double nx = ey / len, ny = -ex / len;
      if((gx - xs[i]) * nx + (gy - ys[i]) * ny > 0) { nx = -nx; ny = -ny; }   // normal pointing out
      sd = MathMax(sd, (px - xs[i]) * nx + (py - ys[i]) * ny);
     }
   return sd;
  }
//--- price tag: rounded body with a chevron point on the left (the level line ends at the tip x0 - p)
double SdTag(double px, double py, double x0, double x1, double yc, double h, double r, double p)
  {
   double y0 = yc - h / 2.0, y1 = yc + h / 2.0, bx = x0 + r + 1.0;
   return MathMin(SdRR(px, py, x0, y0, x1, y1, r), SdTri(px, py, x0 - p, yc, bx, y0, bx, y1));
  }
void FillRR(CPix &c, double x0, double y0, double x1, double y1, double r, uint rgb, double a)
  {
   for(int y = (int)MathFloor(y0) - 1; y <= (int)MathCeil(y1) + 1; y++)
      for(int x = (int)MathFloor(x0) - 1; x <= (int)MathCeil(x1) + 1; x++)
         c.Mix(x, y, rgb, a * Cov(SdRR(x + 0.5, y + 0.5, x0, y0, x1, y1, r)));
  }
void GradRR(CPix &c, double x0, double y0, double x1, double y1, double r, uint top, uint bot, double a0, double a1)
  {
   for(int y = (int)MathFloor(y0) - 1; y <= (int)MathCeil(y1) + 1; y++)
     {
      double t = (y + 0.5 - y0) / MathMax(1.0, y1 - y0);
      uint   col = Lerp(top, bot, t);
      double a = a0 + (a1 - a0) * MathMax(0.0, MathMin(1.0, t));
      bool   mid = (y > y0 + r + 1 && y < y1 - r - 1);         // away from the rounded corners only the side edges need anti-aliasing
      for(int x = (int)MathFloor(x0) - 1; x <= (int)MathCeil(x1) + 1; x++)
        {
         if(mid && x > x0 + 1 && x < x1 - 2) { c.Mix(x, y, col, a); continue; }
         c.Mix(x, y, col, a * Cov(SdRR(x + 0.5, y + 0.5, x0, y0, x1, y1, r)));
        }
     }
  }
//--- a 1 px outline: only the band along the edge is visited
void StrokeRR(CPix &c, double x0, double y0, double x1, double y1, double r, uint rgb, double a)
  {
   int xa = (int)MathFloor(x0) - 1, xb = (int)MathCeil(x1) + 1, band = (int)MathCeil(r) + 2;
   for(int y = (int)MathFloor(y0) - 1; y <= (int)MathCeil(y1) + 1; y++)
     {
      bool mid = (y > y0 + r + 1 && y < y1 - r - 1);
      for(int x = xa; x <= xb; x++)
        {
         if(mid && x > xa + 3 && x < xb - 3) { x = xb - 4; continue; }   // mid rows: only the two side edges
         if(!mid && y > y0 + 2 && y < y1 - 2 && x > xa + band && x < xb - band) { x = xb - band - 1; continue; }   // corner rows: skip the flat middle
         double sd = SdRR(x + 0.5, y + 0.5, x0, y0, x1, y1, r);
         c.Mix(x, y, rgb, a * (Cov(sd) - Cov(sd + 1.0)));
        }
     }
  }
void Tri(CPix &c, double cx, double cy, double r, bool up, uint rgb, double a)
  {
   double ax = cx - r, bx = cx + r, ay = up ? cy + r * 0.6 : cy - r * 0.6, ty = up ? cy - r * 0.9 : cy + r * 0.9;
   for(int y = (int)(cy - r) - 1; y <= (int)(cy + r) + 1; y++)
      for(int x = (int)(cx - r) - 1; x <= (int)(cx + r) + 1; x++)
         c.Mix(x, y, rgb, a * Cov(SdTri(x + 0.5, y + 0.5, ax, ay, bx, ay, cx, ty)));
  }
void Disc(CPix &c, double cx, double cy, double r, uint rgb, double a, bool ring = false)
  {
   for(int y = (int)(cy - r) - 2; y <= (int)(cy + r) + 2; y++)
      for(int x = (int)(cx - r) - 2; x <= (int)(cx + r) + 2; x++)
        {
         double sd = MathSqrt((x + 0.5 - cx) * (x + 0.5 - cx) + (y + 0.5 - cy) * (y + 0.5 - cy)) - r;
         c.Mix(x, y, rgb, a * (ring ? Cov(sd) - Cov(sd + 1.0) : Cov(sd)));
        }
  }
//--- a horizontal hairline that fades out at both ends
void Hair(CPix &c, double x0, double x1, int y, uint rgb, double peak)
  {
   for(int x = (int)x0; x <= (int)x1; x++)
     {
      double t = (x - x0) / MathMax(1.0, x1 - x0);
      c.Mix(x, y, rgb, peak * MathMin(1.0, MathMin(4.0 * t, 4.0 * (1.0 - t))));
     }
  }
//--- anti-aliased line (Xiaolin Wu), used for the short elbow to a nudged tag
void LineAA(CPix &c, double x0, double y0, double x1, double y1, uint rgb, double a)
  {
   bool steep = MathAbs(y1 - y0) > MathAbs(x1 - x0);
   double t;
   if(steep) { t = x0; x0 = y0; y0 = t; t = x1; x1 = y1; y1 = t; }
   if(x0 > x1) { t = x0; x0 = x1; x1 = t; t = y0; y0 = y1; y1 = t; }
   double gr = (x1 - x0) == 0 ? 1.0 : (y1 - y0) / (x1 - x0), y = y0;
   for(int x = (int)MathRound(x0); x <= (int)MathRound(x1); x++)
     {
      int    yi = (int)MathFloor(y);
      double f = y - yi;
      if(steep) { c.Mix(yi, x, rgb, a * (1.0 - f)); c.Mix(yi + 1, x, rgb, a * f); }
      else      { c.Mix(x, yi, rgb, a * (1.0 - f)); c.Mix(x, yi + 1, rgb, a * f); }
      y += gr;
     }
  }

//+------------------------------------------------------------------+
//| Text: Segoe UI, the website's own fallback for Inter             |
//+------------------------------------------------------------------+
#define F_REG   0
#define F_SEMI  1
#define F_LIGHT 2
void Font(CPix &c, int kind, double em)
  {
   string face = (kind == F_SEMI) ? "Segoe UI Semibold" : (kind == F_LIGHT) ? "Segoe UI Light" : "Segoe UI";
   c.FontSet(face, (int)MathRound(em * 1.3301 * g_sc));   // MT5 sizes a font by its cell: em x the face's cell ratio
  }
int TextW(CPix &c, string s) { return c.TextWidth(s); }
//--- letter-spaced text (sp in design pixels); align = TA_LEFT / TA_CENTER / TA_RIGHT plus a vertical flag; returns the width
int SpacedW(CPix &c, string s, double sp)
  {
   int n = StringLen(s), tw = 0;
   for(int i = 0; i < n; i++) tw += c.TextWidth(StringSubstr(s, i, 1));
   return tw + (int)MathRound(sp * g_sc * MathMax(0, n - 1));
  }
int Spaced(CPix &c, int x, int y, string s, uint argb, double sp, uint align)
  {
   int    tw = SpacedW(c, s, sp), n = StringLen(s);
   double cx = ((align & TA_RIGHT) == TA_RIGHT) ? x - tw : ((align & TA_CENTER) == TA_CENTER) ? x - tw / 2.0 : x;
   uint   va = align & (TA_TOP | TA_VCENTER | TA_BOTTOM);
   for(int i = 0; i < n; i++)
     {
      string ch = StringSubstr(s, i, 1);
      c.TextOut((int)MathRound(cx), y, ch, argb, TA_LEFT | va);
      cx += c.TextWidth(ch) + sp * g_sc;
     }
   return tw;
  }

//+------------------------------------------------------------------+
//| Brand art from the R6S logo (decoded once, drawn with area       |
//| sampling): the mark (ARGB) and the wordmark (alpha mask + its    |
//| own brushed-gold colour per row)                                 |
//+------------------------------------------------------------------+
//--- LOGO BEGIN (generated by design\make_logo_array.py: the Thanos AI mark and wordmark from the R6S logo)
#define LOGO_W 48
#define LOGO_H 39
const string LOGO_B64 =
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAf///wH//wAZ////Gv///wH//wAB////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA////wAAAACr7t++r/DhwQAAAAAD////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADqqqqAAAAAEHr05z/2ryM/9y+jUbw4a4AAAAAA6qq" +
   "qgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAH///8C/39/" +
   "B////9PIqXz/xqR2/sWleNfMroII////An9/fwH///8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAP/qqoAAAAAfNnBmv+zjmH7vZ91+7ydcf+4j2OF582oAAAAAAP/qqoAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAv//fwEAAAAn/+vK9b2cc/ydek79u51v/bqaa/yeeU38za2ALf/zxg" +
   "AAAAADqqqqAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA6qqqgABAgK40rKL/6" +
   "+KXfude1T+tJNk/rOTYvucelL/sIxcvdm6jwACAwQDqqqqAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAD//+qAAAAAFru16//0K1/+6iIW/6ce1L+tZln/rWZZv6ce0/7sJBf/925hmD02awAAAAAA///qgAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAJ/f38Cf39/E//x1uXfwJH9x6Vx/LORZP6qjmH9k29D/ZVuQP6wkmL8vpxr/daze+jp" +
   "yJMW//PFAv9/fwL/f38AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/qqoAAAAAl+zTpf/pyI/7x6d0/r+e" +
   "b/6ykmL/YzAO/3A3D/66lGH+zKt3+9e2gf/11Zqb8NCkAAAAAAP/qqoAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "A6qqqgAAAAA42rGN/O7Nmfvdvoj80bF+/c+xe/1pSSzvOxgF70UgCf1uSSj92bmC/d/Bi/vpzJT+89KePdWjhQAAAAAD/6qqAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAACf39/A/+qqgOqqqoEv7+/BczMmQv/5+fT+Nuw///io//ox4//6ciO/p+CWP8mEglkIRYRYR8XFf8pFAv7qIZa//PSlv3y0p" +
   "b//+6v0v3esw3/xMQF/8zMBL+/vwOqqqoD/6qqAn9/fwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFa9jmfixqN45Jl3St58XTnab1M19kwxHr" +
   "IiFA4AAAAAAAAAALomFxH/TTMf8GNIK/ZvUjD7iWlD/rWSZ12yg1cAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAf//AAAAAAB8so97nuPMwJnNxM2byr27mt" +
   "XKzrvBsrXVn4mD3IBmWtBwTj7SaEQw7GlGLa+kelGfo4FonreRcMCbb0n/XDsn8GJBM/Z0U0P9hmdY9KWOf8nYyLmf+OjdouLOyZ/b0NOk6djT" +
   "idC7rgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAA6qqqgAAAABproVt/86ljf+yoqT/4NLR/+XX2f/c0dj/49fa/9/R0v/dy8n/0bmx/7CViP+fgGv/mXtn/6aFbP+5lnP+z7GU//rgxv//9+L+" +
   "///v////9P//8On/9+bj/+bY2v++q6v/2LKbabiZiAAAAAADqlVVAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAJ/AAAAAwQDvKB6YPx8WkP4joGE+pOMl/uDeYH8fnd+/YV+hvyIg4z8ioeS/ZiSnPyr" +
   "o6r6v7Cu+uDIuvzk0sL+3My9/ca4rf68raP+saKc/piLjPyNgYj7nZWe+JKCg/x5Vj+5mm9VAAEAAAJ/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOqVVUAAAAAMreZift2ZF/8XE1O/YBw" +
   "af1tXlj9ZFhX/VpPUf1eU1X9bGBh/pGCfv6+pZb+yKuX/rCVhv60lIP+s5aH/YVzbf1mW1r9W1FT/WVaW/1xY2D8fnJu/Ec5O/prV1gwlH96AA" +
   "AAAAOqVVUAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAEf39/AAEBAZyokYn/oIuG/8Sfef//3a3/9NGo/9++mv/hxJ7/7dKr/7aYhP6YeGb+iHl4/qSPh/69lnv/r5B4/+zQqv/gv5v/37" +
   "yY//LPpP/93Kr/xKGA/39oZJqdhn8AAgIBBH9/fwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAC//9/AAAAABCfr7/e07ef5tGzmuL78Nnj9OHG7eHOte/ezLXv4dG5+7Wah/6ggW" +
   "/+mIeE/r2gkf60i3H6spqG7tvMtu7axq7s28at4e/aveP3583m1bqk18mokw+7u7sAAAAAAv9/fwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAH///8BAAAALtjCpjDkxKpV27eTV//wyl" +
   "HWsIpSaU0+HU9GVxZcUWgUcmaMur6jkv/Door7s5uQ+72ejf+3lHu6r5KDE11deBVIPFUbSzhLU25WQ1LZtIhX/+S1TdOsgTPcuZsw37+fAQAA" +
   "AAH//wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/" +
   "+qqgAAAABwr41m//fZnv7z2aX9/eew/dCzg/9LMR/DIxcOAQAAAAAAAAAAAAAAta2Vi/+si3T7uJuK+6qQgv+ti3K10bCWAAAAAAABAAABAAAA" +
   "vyUZEf9MMh790bF8//3fof/w0pn/8tCTcqN9VwAAAAAD/6qqAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAACf39/Af///yGLZE3y2LZ+/vDSkP3x1Jv+8tWY+1tAJ/gYDQkwJR8aAAEBAQZ/VVUB////t499ef+nhWr7" +
   "uJuJ+66Rg//Lo4S4rZeJAf///wZ/VVUAAAAALSIcFvgYDgn8YkQq/fHSlfzqzIv+5cWE8smmcCJ/WkMB////An9/fwAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/6qqAAAAALO5l2z/6siJ+uHDhv7115j6nntS/ygWD4Ip" +
   "HRUAAAAAA1UAAAJ/f38AAAAAtZF+ev+hgGj7spSG+9u0mf+7lnq3gnJwAAAAAAJ/f38DVQAAAAAAAIMmGxP/LBkO+qJ/VP7qy4v61rV8/926fr" +
   "SshlkAAAAAA6qqVQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOqqlUAAAAAVZ9+" +
   "YP/Rrnj707N5/uTGiPvPrHP/SC0Z1yQYEQk4HBwDVQAAAQAAAAOqqlUDVVVVtYx7d/+gfWb7yKSP++7Or/+jhGm4cF9fAn9/fwOqqlUBAAAAAg" +
   "AAAAozMxnYJhgQ/1IzG/zKpW7+1bV7+8embv/BnWdUkW1LAAAAAAOqqlUAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAf//AAJ/f38PiGZE4bGSY/7HpW38za10/tm6fvt6VzL/LhsPRSgdFgAAAAAEPwAAA/+qqgAAAAAAAAAAs5WEff+Uc1z74s" +
   "Ck+76qmf+YeWC5bF1dAAAAAAAAAAAD/6qqA1UAAAAAAABELR4W/zUeD/uEXTX+zaxy/L6dZ/65l2HgoYFWDm1ISAL/f38B//8AAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA6qqVQAAAACSm31V/7mXYPq3lWH/zK1z+6OAUP9FKRKgKRsRAAAAAAdtSC" +
   "QAAAEBAAAAABKqf1VPl3dTtauPev+efGL7zLKh+56Ohf+de2G7a1pYUJVyTw+ZZjMAAAAAAAABAQdtSCQAAAAAoC4eE/9PLxX7o31N/7qaZPqo" +
   "h1X/qIdVjI5vTAAAAAADqqpVAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADqlVVAAAAADaXeln8oIFS/KSDUf" +
   "2zkl78tZJf/XBJJOsxHQ4aOicdAAAAAAAAAAALFwAAaMuhaei/nGxzVj4sotexhP+feFr7ZFZU+11QSf+ngV6ojWtbbF5GMea/nGtoyZ9mCwAA" +
   "AAAAAAAAAAEAGEo1Kug5IA/9dk0m/KiFVf2hgU/8k3VG+o9wRzCPb08AAAAAA1VVVQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAEAAAADVVVVBL+/v8qPcEr/lHRF+518Tf6oiFf7jGQ5/1QwFGMeFAwAAAAADD8AAGqlekrXxJ5q/+3IitR4XD8AAAAArr6Rav+gc1H7Niwu" +
   "+0g8OP+5i125j2dLAAAAANd2XUH/8MuN18OcaGqjeEgNJwAAAAAAAFwpGBD/XDUY+4tjN/6XeUr7jG1B/4ZnP8SLaUID//+qA1VVVQEAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAR/fz8AAAAAbotsSv+CYDr7gGE4/pV3R/uPbkX/e0wiqDMZDAS/Pz9rpHdF2KyEUv/Cnmj/" +
   "2rh+/5p7Uz4YBAAAAQEBsZdwU/+ZbUf7OC4u+zUsLP+cb0a/fllCAAEBAT4MAAD/m3xW/967gP/CnmfapH5OcJptPwe2SCSnOiAQ/31QJfuFZT" +
   "z+hWc9+3ZYM/95WTZsiGVCAAAAAAOqVVUAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAn9/fwEAAAAeqpBm73NWNv1nSir9eFkz/oFjPP57" +
   "UirvfkYZe3pQK86feEf/qodV/7GQXv+yj1z/k3FGgFE3IQAAAAAAAAAAr41mTf+bb0T7NSsp+zIqKf+OZUC5elZAAAAAAAAAAAB/TDIg/pBuRf" +
   "+wjFn/r49c/6WCUNSWb0CBek8p7H1IHP56Uin+els2/W1OLP1aQCXvak0uHbiVYAEAAAACf39/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA6pV" +
   "VQAAAAGreFo9/2FFJvtgRif+aE0u/nRTLv5tPxr6cUUg/4RjOv+TdUj/l3dI/45rQrVvTS4+JQwIAAAAAAWZZjMAAAAAsIxlTP+hc0b7Nywo+z" +
   "kvK/+WbEW5elZAAAAAAAS/fz8AAAAAORoIBLJqSiz/imk//5V1Rf+PcUT/hGE4+GxAH/5uQRr+dVMt/mBFJvtWOyD/VDogqnBVNgABAQEDVVVV" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAADVVVVAAAAAE2OcEz/X0Mp+1I4Hv5ZPyP+Z0ss/nFGIfxkOBr9ZEUn/4NkPP+CYjq0b08tQD8jEwAAAAAAAA" +
   "AAAn9/fwOqVVUAAAAAr45rUP+oe0v7OCwo+0E0L/+keEu5fVlCAAAAAAL/f38Cf39/AAAAAAAAAABBNh8Pu2dIKv+CYDn/hmc+/WdJKfxeNhj+" +
   "cEYg/mJGJ/5RNx/7Ri8Z/1I6Ik2OaUUAAAAAA1VVVQAAAAAAAAAAAAAAAAH//wACfwAAC//Qot1tTzL+Ujce/FA2H/5VOyP8a0cm+289Gf9qQy" +
   "L/a00tunBPLUNXOR4AAAAAAAAAAAL//38DVQAAAAAAAAOqqlUAAAAAr5RzVP+xhFP7PjAs+0I1MP+qf1G6g19FAAAAAAL/f38AAAAAAn8AAAL/" +
   "/38AAAAAAAAAAE1IKxrEakoq/3RTMv9pRSf8ZTcW/GxHJf5PNx/8RjAa/ksxG91mRy0M1L+UAn8AAAH/AAAAAAAAAAAAAANVVVUAAAAAiHhbPf" +
   "9gRSb6VDof/U41HvtoSSn/TS0Y/3tNJ8hoRydQWTwmAAAAAAAAAAAC/39/A1VVAAAAAAAAAAAAAAAAAAOqqlUAAAAAr5p4Xf+5j177STk1+0g4" +
   "M/+yiFm6i2lPAAAAAAL//38AAAAAAAAAAAAAAAADVVUAAf///wAAAAAAAAAAUlM0H8ZtSyv/dEkk/0krF/tiRSb9SjAb+k80Hf9dQCSMdlc4AA" +
   "AAAANVVVUAAAAAA6pVVQAAAAAxnHxY+W5QMfpbQSP6Zkkp/4BeNf9WOSHRLRoSWWRKLQIAAAAAAAAAAn9/fwNVVQAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAOqqlUAAAAAsJZ5Yv/FnWz7Y1BD+1VCNv+9lme4jW5UAAAAAAL//38AAAAAAAAAAAAAAAAAAAAAAAAAAANVVQAB////AAAAAAAAAABRa0" +
   "sszCsZEP9PNR7/e1kx+mBEJvpWPSH6akstMo5rTAAAAAADVVVVA1VVVQAAAQHBdls7/H9fNP98XDT/ZUor3T0oGWseEA4IAAAAAAAAAAABAAAD" +
   "VVUAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAL//38AAAAAsa6Vhf7DnXf6w66W+sa2qP68lnO3pIx6AAAAAAL//38AAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAA1VVAAH//wAAAAAABgAAAGgYDAzaOCYX/2RIKP97WzP8elkyw3NVNQH///8DVVVVAAAAAGKCZUj/hWQ7/2xPLeY+" +
   "Khl2FQgGDwAAAAAAAAAAAAAAA1VVVQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOqVVUAAAAAsM25rf/Booj94cOg/evSr/" +
   "+5mYC2xK+jAAAAAAL/f38AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADVVVVAAAAAAAAAAANAAAAcxMLCOQ+Khn/b1As/4pm" +
   "OmWAYkEAAAAAHqp/Xd50VTThQSsafRQICBQAAAAAAAAAAAAAAAMAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAH///8AAAAAw6+Revq9pJDz3L6g89zBo/q0l4fAoIBrAAAAAAH///8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AQAAAAMAAAAAAAAAAAAAABIAAAB7FgoI4UQtGuN6WDUhqntVFH9ZPzEuFA8TAAAAAAAAAAAAAAAEAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAAAALs2xmzG7ppYr////K////zG7oZEsxaiQAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
   "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAAAABAAAAAAAAAAAAAAAEwAAADQsEw4Wf1E5";
#define WM_W 320
#define WM_H 29
const string WM_B64 =
   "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";
const uint WM_ROW[29] = {0xE5DDB7, 0xE1CB9B, 0xD1AE78, 0xD0AF7A, 0xCFAC77, 0xC7A472, 0xC7A572, 0xC5A370, 0xC29F6D, 0xBD9B69, 0xB99666, 0xB79769, 0xB39365, 0xA8865A, 0xA38256, 0xA07E53, 0x9B784F, 0x9E7E56, 0x997A53, 0x8B6A45, 0x8C6B46, 0x906D48, 0x91704B, 0x957550, 0x906E49, 0x896441, 0x896541, 0x946C46, 0xA17650};
//--- LOGO END
uint  g_logo[];
uchar g_wm[];
bool  g_logoOk = false, g_wmOk = false;
void ArtLoad()
  {
   uchar src[], key[], out[];
   ArrayResize(key, 0);
   StringToCharArray(LOGO_B64, src, 0, StringLen(LOGO_B64));
   if(CryptDecode(CRYPT_BASE64, src, key, out) >= LOGO_W * LOGO_H * 4)
     {
      ArrayResize(g_logo, LOGO_W * LOGO_H);
      for(int i = 0; i < LOGO_W * LOGO_H; i++)
         g_logo[i] = ((uint)out[4 * i] << 24) | ((uint)out[4 * i + 1] << 16) | ((uint)out[4 * i + 2] << 8) | (uint)out[4 * i + 3];
      g_logoOk = true;
     }
   StringToCharArray(WM_B64, src, 0, StringLen(WM_B64));
   if(CryptDecode(CRYPT_BASE64, src, key, g_wm) >= WM_W * WM_H) g_wmOk = true;
  }
//--- the mark's three points (apex, bottom-left tip, bottom-right tip) and the circle through them, in logo pixels:
//--- the round icon centres that circle, so all three points sit the same distance from the ring
//--- the smallest circle holding every visible pixel of the mark: its points then sit as evenly as they can inside the ring
double g_lcX = 0, g_lcY = 0, g_lcR = 0;
bool LogoCircle(double &ux, double &uy, double &ru)
  {
   if(!g_logoOk) return false;
   if(g_lcR <= 0)
     {
      double px[], py[];
      int n = 0;
      for(int y = 0; y < LOGO_H; y++)
         for(int x = 0; x < LOGO_W; x++)
           {
            if((g_logo[y * LOGO_W + x] >> 24) < 128) continue;
            bool edge = (x == 0 || y == 0 || x == LOGO_W - 1 || y == LOGO_H - 1 || (g_logo[y * LOGO_W + x - 1] >> 24) < 128 || (g_logo[y * LOGO_W + x + 1] >> 24) < 128
                         || (g_logo[(y - 1) * LOGO_W + x] >> 24) < 128 || (g_logo[(y + 1) * LOGO_W + x] >> 24) < 128);
            if(!edge) continue;
            ArrayResize(px, n + 1, 256); ArrayResize(py, n + 1, 256);
            px[n] = x + 0.5; py[n] = y + 0.5; n++;
           }
      if(n == 0) return false;
      double bx = 0, by = 0, br = DBL_MAX;
      for(int pass = 0; pass < 2; pass++)
        {
         double x0 = pass == 0 ? 0 : bx - 0.6, x1 = pass == 0 ? LOGO_W : bx + 0.6, y0 = pass == 0 ? 0 : by - 0.6, y1 = pass == 0 ? LOGO_H : by + 0.6, st = pass == 0 ? 0.5 : 0.05;
         for(double cy = y0; cy <= y1; cy += st)
            for(double cx = x0; cx <= x1; cx += st)
              {
               double m = 0;
               for(int i = 0; i < n && m < br; i++) m = MathMax(m, (px[i] - cx) * (px[i] - cx) + (py[i] - cy) * (py[i] - cy));
               if(m < br) { br = m; bx = cx; by = cy; }
              }
        }
      g_lcX = bx; g_lcY = by; g_lcR = MathSqrt(br) + 0.5;     // + half a pixel: to the pixel's edge, not its centre
     }
   ux = g_lcX; uy = g_lcY; ru = g_lcR;
   return true;
  }

//--- text centred on its INK (the visible letters), not on the font's box: measured once per string, then cached
CPix     g_tx;
bool     g_txOn = false;
string   g_inkK[];
double   g_inkX[], g_inkY[];
void InkOffset(int kind, double em, string s, double &ox, double &oy)
  {
   string k = IntegerToString(kind) + "|" + DoubleToString(em, 2) + "|" + DoubleToString(g_sc, 2) + "|" + s;
   int n = ArraySize(g_inkK);
   for(int i = 0; i < n; i++) if(g_inkK[i] == k) { ox = g_inkX[i]; oy = g_inkY[i]; return; }
   ox = 0; oy = 0;
   if(!g_txOn) { if(!g_tx.Create(PFX + "ink" + IntegerToString(g_cid), 600, 120, COLOR_FORMAT_ARGB_NORMALIZE)) return; g_txOn = true; }
   g_tx.Erase(0);
   Font(g_tx, kind, em);
   g_tx.TextOut(20, 20, s, 0xFFFFFFFF, TA_LEFT | TA_TOP);
   int x0 = 9999, y0 = 9999, x1 = -1, y1 = -1;
   for(int y = 0; y < 120; y++)
      for(int x = 0; x < 600; x++)
         if((g_tx.PixelGet(x, y) >> 24) >= 110) { if(x < x0) x0 = x; if(x > x1) x1 = x; if(y < y0) y0 = y; if(y > y1) y1 = y; }
   if(x1 < 0) return;
   ox = (x0 + x1 + 1) / 2.0 - 20; oy = (y0 + y1 + 1) / 2.0 - 20;
   ArrayResize(g_inkK, n + 1); ArrayResize(g_inkX, n + 1); ArrayResize(g_inkY, n + 1);
   g_inkK[n] = k; g_inkX[n] = ox; g_inkY[n] = oy;
  }
void TextInk(CPix &c, double cx, double cy, string s, uint argb, int kind, double em)
  {
   double ox, oy;
   InkOffset(kind, em, s, ox, oy);
   Font(c, kind, em);
   c.TextOut((int)MathRound(cx - ox), (int)MathRound(cy - oy), s, argb, TA_LEFT | TA_TOP);
  }
//--- left-aligned, vertically centred on its ink
void TextInkV(CPix &c, double x, double cy, string s, uint argb, int kind, double em)
  {
   double ox, oy;
   InkOffset(kind, em, s, ox, oy);
   Font(c, kind, em);
   c.TextOut((int)MathRound(x), (int)MathRound(cy - oy), s, argb, TA_LEFT | TA_TOP);
  }
//--- the mark, w pixels wide at x,y; returns its height
int Mark(CPix &c, int x, int y, int w)
  {
   int h = (int)MathRound((double)w * LOGO_H / LOGO_W);
   if(!g_logoOk) return h;
   double f = (double)LOGO_W / w;
   int    ns = 4;
   for(int ty = 0; ty < h; ty++)
      for(int tx = 0; tx < w; tx++)
        {
         double sa = 0, sr = 0, sg = 0, sb = 0;
         for(int j = 0; j < ns; j++)
            for(int i = 0; i < ns; i++)
              {
               int  sx = (int)MathMin(LOGO_W - 1, (tx + (i + 0.5) / ns) * f), sy = (int)MathMin(LOGO_H - 1, (ty + (j + 0.5) / ns) * f);
               uint p = g_logo[sy * LOGO_W + sx];
               double a = (double)(p >> 24) / 255.0;
               sa += a; sr += ((p >> 16) & 0xFF) * a; sg += ((p >> 8) & 0xFF) * a; sb += (p & 0xFF) * a;
              }
         if(sa <= 0) continue;
         c.Mix(x + tx, y + ty, RGB((int)(sr / sa), (int)(sg / sa), (int)(sb / sa)), sa / (ns * ns));
        }
   return h;
  }
//--- the wordmark, w pixels wide at x,y (Ice re-tints the gold to its own metal); returns its height
int Wordmark(CPix &c, int x, int y, int w)
  {
   int h = (int)MathRound((double)w * WM_H / WM_W);
   if(!g_wmOk) return h;
   double f = (double)WM_W / w;
   int    ns = 4;
   for(int ty = 0; ty < h; ty++)
     {
      int  sr = (int)MathMin(WM_H - 1, (ty + 0.5) * f);
      uint col = WM_ROW[sr];
      if(g_theme == 2)
        {
         double lum = (0.30 * ((col >> 16) & 0xFF) + 0.59 * ((col >> 8) & 0xFF) + 0.11 * (col & 0xFF)) / 255.0;
         col = Lerp(RGB(96, 150, 196), RGB(236, 248, 255), (lum - 0.35) / 0.5);
        }
      for(int tx = 0; tx < w; tx++)
        {
         double sa = 0;
         for(int j = 0; j < ns; j++)
            for(int i = 0; i < ns; i++)
              {
               int sx = (int)MathMin(WM_W - 1, (tx + (i + 0.5) / ns) * f), sy = (int)MathMin(WM_H - 1, (ty + (j + 0.5) / ns) * f);
               sa += g_wm[sy * WM_W + sx];
              }
         if(sa > 0) c.Mix(x + tx, y + ty, col, sa / (255.0 * ns * ns));
        }
     }
   return h;
  }

//+------------------------------------------------------------------+
//| Number formats                                                   |
//+------------------------------------------------------------------+
string Fmt(double v, int dg)
  {
   string s = DoubleToString(MathAbs(v), dg);
   int dot = StringFind(s, ".");
   string ip = (dot < 0) ? s : StringSubstr(s, 0, dot), fp = (dot < 0) ? "" : StringSubstr(s, dot);
   string o = "";
   int n = StringLen(ip);
   for(int i = 0; i < n; i++)
     {
      o += StringSubstr(ip, i, 1);
      if((n - 1 - i) % 3 == 0 && i < n - 1) o += ",";
     }
   return o + fp;
  }
string Signed(double v, int dg) { return (v >= 0 ? "+" : ShortToString(0x2013)) + Fmt(v, dg); }
string Dot(void) { return ShortToString(0x00B7); }
string AgeText(long sec)
  {
   long h = sec / 3600;
   if(h < 48) return IntegerToString(h) + "h";
   return IntegerToString(h / 24) + "d";
  }
string TfShort(ENUM_TIMEFRAMES tf)
  {
   if(tf == PERIOD_CURRENT) tf = (ENUM_TIMEFRAMES)_Period;
   return StringSubstr(EnumToString(tf), 7);
  }
string TfName(void) { return TfShort(g_tf); }

//+------------------------------------------------------------------+
//| State: picked level, fold, theme, layout                         |
//+------------------------------------------------------------------+
int      g_pick    = -1;          // level (index into g_lv) picked by clicking its tag, -1 none (the panel shows the strongest nearby)
double   g_pickPx  = 0;           // its price, so the pick survives a rebuild of the levels
int      g_pickSide = 0;
bool     g_fold    = false;       // panel folded into the strip (double-click, or the minimize button)
bool     g_autoFold = false;      // folded because the chart is too small for the panel
bool     g_icon    = false;       // shown as an icon (strip's minimize, or Settings > Show as); double-click it for the strip
bool     g_settings = false;      // the panel shows its settings page (the gear)
bool     g_tfOpen  = false;       // the timeframe list under the header chip is open
bool     g_dragArm = false;       // the left button went down on a grip: a drag starts once the mouse moves
int      g_pressX = 0, g_pressY = 0;
//--- the clickable controls drawn on the panel this frame, relative to the panel's top-left (so they move with it)
double   g_hx0[], g_hy0[], g_hx1[], g_hy1[];
int      g_ha[], g_hv[];
int      g_hN = 0;
double   g_hOX = 0, g_hOY = 0;    // canvas position of the panel's top-left while drawing
#define A_GEAR   1
#define A_MIN    2
#define A_MAX    3
#define A_CHIP   4
#define A_TF     5
#define A_SWING  6
#define A_HIST   7
#define A_LEVELS 8
#define A_MINSTR 9
#define A_THEME  10
#define A_STYLE  11
#define A_LABELS 12
#define A_ROOM   13
#define A_CORNER 14
#define A_SHOW   15
#define A_ICON   16
#define A_RESET  17
#define A_DONE   18
#define A_EDIT   19
//--- typed values: a click on a stepper's number opens a small edit box over it (1 swing bars, 2 history bars, 3 levels per side)
double   g_edX[4], g_edY[4], g_edW = 0, g_edH = 0;
int      g_edWhich = 0;
uint     g_lastClick = 0;
int      g_lastCx = 0, g_lastCy = 0;
uint     g_lastPanel = 0;
double   g_lastBid = 0;
//--- layout of the drawn levels (rebuilt on every render)
int      g_vis[];                 // visible selected levels (indices into g_lv)
double   g_ly[];                  // their line y
double   g_ty[];                  // their tag centre y (pushed apart)
double   g_tx0[];                 // tag body left x (chart coordinates)
double   g_lx0[];                 // line start x (the swing bar)
bool     g_hasTag[];              // this level shows a tag (when too many for the height, the nearest to price win)
int      g_nVis = 0;
int      g_colX = 0;              // tag column left edge (chart coordinates)
//--- panel / strip rectangle on the chart (content, not the shadow margin)
int      g_pnX = 0, g_pnY = 0, g_pnW = 0, g_pnH = 0;
//--- dock / undock: the grip drags the panel (or strip) anywhere; the dock button snaps it back to its corner
bool     g_undock = false;        // moved by hand: it sits at g_ux, g_uy (top-left, chart pixels) instead of its corner
int      g_ux = 0, g_uy = 0;
bool     g_btnDown = false, g_drag = false, g_mouseSet = false, g_scrollWas = true;
int      g_dragDx = 0, g_dragDy = 0;
uint     g_dragEnd = 0;
double   g_gpX0 = 0, g_gpY0 = 0, g_gpX1 = 0, g_gpY1 = 0;  // grip (chart coordinates), 0 = not shown
double   g_dkX0 = 0, g_dkY0 = 0, g_dkX1 = 0, g_dkY1 = 0;  // dock button (chart coordinates), 0 = not shown
double   g_dotX0 = 0, g_dotY = 0; // first theme dot centre (chart coordinates), 0 = none shown
int      g_style = 0;             // line style in use (the input, or the last pick on the panel's line button)
double   g_lsX0 = 0, g_lsY0 = 0, g_lsX1 = 0, g_lsY1 = 0;   // line-style button (chart coordinates), 0 = not shown
//--- chart settings we change (restored on removal)
bool     g_shiftSaved = false, g_shiftWas = false;
double   g_shiftSizeWas = 0, g_shiftSet = 0;
//--- redraw scheduling: chart changes mark the picture dirty; a 50 ms timer draws it
bool     g_dirty = false;
bool     g_built = false;         // levels have been built at least once
uint     g_lastRetry = 0;
double   g_vMax = 0, g_vMin = 0;  // the view the picture was drawn for
long     g_vFirst = -1, g_vW = 0, g_vH = 0;
string   g_panelSig = "";
bool     g_xyFail = false;        // the last layout could not convert a price to a pixel
int      g_failStreak = 0;

string Key(string k) { return PFX + IntegerToString(g_cid) + "_" + k; }

//+------------------------------------------------------------------+
int OnInit()
  {
   if(Swing_Bars < 1 || Swing_Bars > 50)          { Print("Swing bars each side must be 1-50");  return INIT_PARAMETERS_INCORRECT; }
   if(History_Bars < 200 || History_Bars > 20000) { Print("History bars must be 200-20000");     return INIT_PARAMETERS_INCORRECT; }
   if(Max_Levels < 1 || Max_Levels > 30)          { Print("Levels per side must be 1-30");       return INIT_PARAMETERS_INCORRECT; }
   if(Min_Strength < 1 || Min_Strength > 5)       { Print("Min strength must be 1-5");           return INIT_PARAMETERS_INCORRECT; }
   g_cid = ChartID();
   //--- a second copy on the same chart (e.g. H1 and H4 levels) gets its own names and saved settings: the first free slot wins
   for(int k = 0; k < 10; k++)
     {
      string p = (k == 0) ? "TLS_" : "TLS" + IntegerToString(k) + "_";
      if(ObjectFind(g_cid, p + "slot") >= 0) continue;
      PFX = p;
      if(ObjectCreate(g_cid, PFX + "slot", OBJ_LABEL, 0, 0, 0))
        {
         ObjectSetString(g_cid, PFX + "slot", OBJPROP_TEXT, " ");
         ObjectSetInteger(g_cid, PFX + "slot", OBJPROP_HIDDEN, true);
         ObjectSetInteger(g_cid, PFX + "slot", OBJPROP_SELECTABLE, false);
         ObjectSetInteger(g_cid, PFX + "slot", OBJPROP_XDISTANCE, -100);
        }
      break;
     }
   g_sc  =MathMax(1.0, MathMin(3.0, TerminalInfoInteger(TERMINAL_SCREEN_DPI) / 96.0));
   IndicatorSetString(INDICATOR_SHORTNAME, "Thanos AI Level Strength");
   //--- a theme picked on the chart holds while the Theme input is unchanged; a fold holds until the indicator is removed
   g_style = (int)Line_Style;                             // a line style picked on the panel holds while the input is unchanged, as the theme does
   if(GlobalVariableCheck(Key("ls")) && GlobalVariableCheck(Key("lsin")) && (int)GlobalVariableGet(Key("lsin")) == (int)Line_Style)
      g_style = (int)MathMax(0, MathMin(3, GlobalVariableGet(Key("ls"))));
   int t = (int)Theme;
   if(GlobalVariableCheck(Key("th")) && GlobalVariableCheck(Key("thin")) && (int)GlobalVariableGet(Key("thin")) == (int)Theme)
      t = (int)MathMax(0, MathMin(2, GlobalVariableGet(Key("th"))));
   SetTheme(t);
   //--- the size (panel, strip, icon) and a hand-made position hold only while the inputs are unchanged, like every other setting
   bool same = GlobalVariableCheck(Key("s_sig")) && GlobalVariableGet(Key("s_sig")) == InputSig();
   g_fold = same && GlobalVariableCheck(Key("fold")) && GlobalVariableGet(Key("fold")) > 0.5;
   g_icon = (same && GlobalVariableCheck(Key("icn"))) ? GlobalVariableGet(Key("icn")) > 0.5 : !Show_Panel;   // "Show panel" off starts as the icon
   LoadSettings();
   g_undock = same && GlobalVariableCheck(Key("ud")) && GlobalVariableGet(Key("ud")) > 0.5;   // a position moved by hand holds until the indicator is removed
   if(g_undock) { g_ux = (int)GlobalVariableGet(Key("ux")); g_uy = (int)GlobalVariableGet(Key("uy")); }
   if(GlobalVariableCheck(Key("sh0")) && GlobalVariableCheck(Key("shs0")))   // the last run widened the shift and never gave it back (crash)
     {
      g_shiftSaved = true;
      g_shiftWas = GlobalVariableGet(Key("sh0")) > 0.5;
      g_shiftSizeWas = GlobalVariableGet(Key("shs0"));
      g_shiftSet = ChartGetDouble(g_cid, CHART_SHIFT_SIZE);
     }
   ArtLoad();
   //--- mouse-move events are used ONLY to drag the panel by its grip (nothing on the chart reacts to hovering)
   if(!(bool)ChartGetInteger(g_cid, CHART_EVENT_MOUSE_MOVE)) { ChartSetInteger(g_cid, CHART_EVENT_MOUSE_MOVE, true); g_mouseSet = true; }
   EventSetMillisecondTimer(50);                         // retries a picture the chart could not place yet; retries the history every 2 s
   g_need = true;
   return INIT_SUCCEEDED;
  }
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   EventKillTimer();
   if(g_bkOn) g_bk.Destroy();
   if(g_tgOn) g_tg.Destroy();
   if(g_pnOn) g_pn.Destroy();
   if(g_txOn) g_tx.Destroy();
   g_bkOn = g_tgOn = g_pnOn = g_txOn = false;
   ObjectsDeleteAll(g_cid, PFX);
   if(g_drag || g_dragArm) ChartSetInteger(g_cid, CHART_MOUSE_SCROLL, g_scrollWas);   // removed mid-drag: give the chart its scrolling back
   if(g_mouseSet) ChartSetInteger(g_cid, CHART_EVENT_MOUSE_MOVE, false);
   if(g_shiftSaved)
     {
      //--- give the chart shift back, unless the user has changed it since we widened it
      if((bool)ChartGetInteger(g_cid, CHART_SHIFT) && MathAbs(ChartGetDouble(g_cid, CHART_SHIFT_SIZE) - g_shiftSet) < 1.0)
        {
         ChartSetInteger(g_cid, CHART_SHIFT, g_shiftWas);
         ChartSetDouble(g_cid, CHART_SHIFT_SIZE, g_shiftSizeWas);
        }
      if(reason != REASON_CLOSE)                          // terminal closing: keep the user's setting in case the profile was saved first
        {
         GlobalVariableDel(Key("sh0"));
         GlobalVariableDel(Key("shs0"));
        }
     }
   if(reason == REASON_REMOVE || reason == REASON_CHARTCLOSE)
     {
      GlobalVariableDel(Key("th"));
      GlobalVariableDel(Key("thin"));
      GlobalVariableDel(Key("fold"));
      GlobalVariableDel(Key("ls"));
      GlobalVariableDel(Key("lsin"));
      GlobalVariableDel(Key("ud"));
      GlobalVariableDel(Key("ux"));
      GlobalVariableDel(Key("uy"));
      GlobalVariableDel(Key("icn"));
      DelSettings();
     }
   ChartRedraw(g_cid);
  }
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[],
                const double &open[], const double &high[], const double &low[], const double &close[],
                const long &tick_volume[], const long &volume[], const int &spread[])
  {
   if(rates_total < 2) return 0;
   datetime tf = iTime(_Symbol, g_tf, 1);
   datetime ch = time[rates_total - 1];
   if(prev_calculated == 0 || tf != g_tfBar || ch != g_chBar) g_need = true;
   if(g_need) Refresh();
   else
     {
      if(g_dirty || ViewChanged()) Render();              // a tick can rescale the price axis without a chart event
      else
         if(GetTickCount() - g_lastPanel >= 1000 && PanelSig() != g_panelSig) { DrawPanel(); ChartRedraw(g_cid); }   // the panel's numbers follow price, once a second at most
     }
   return rates_total;
  }
//+------------------------------------------------------------------+
void OnTimer()
  {
   if(g_need && GetTickCount() - g_lastRetry >= 2000) { g_lastRetry = GetTickCount(); Refresh(); }
   if(g_dirty) Render();
  }
//+------------------------------------------------------------------+
//--- the chart's price range, scroll position or size differs from the one last drawn
bool ViewChanged(void)
  {
   return ChartGetDouble(g_cid, CHART_PRICE_MAX, 0) != g_vMax || ChartGetDouble(g_cid, CHART_PRICE_MIN, 0) != g_vMin
          || ChartGetInteger(g_cid, CHART_FIRST_VISIBLE_BAR) != g_vFirst
          || ChartGetInteger(g_cid, CHART_WIDTH_IN_PIXELS) != g_vW || ChartGetInteger(g_cid, CHART_HEIGHT_IN_PIXELS, 0) != g_vH;
  }
//--- what the panel shows that moves with price (a redraw is only needed when this text changes)
string PanelSig(void) { return Fmt(Bid(), _Digits) + "|" + IntegerToString(g_pick) + "|" + IntegerToString((long)TimeCurrent() / 3600); }
bool InRect(int x, int y, double x0, double y0, double x1, double y1, double pad)
  {
   return x1 > 0 && x >= x0 - pad && x <= x1 + pad && y >= y0 - pad && y <= y1 + pad;
  }
void SaveDock(void)
  {
   GlobalVariableSet(Key("s_sig"), InputSig());
   GlobalVariableSet(Key("ud"), g_undock ? 1 : 0);
   GlobalVariableSet(Key("ux"), g_ux);
   GlobalVariableSet(Key("uy"), g_uy);
  }
//--- an undocked box stays whole on the chart
void ClampBox(int &x, int &y, int w, int h)
  {
   int W = (int)ChartGetInteger(g_cid, CHART_WIDTH_IN_PIXELS), H = (int)ChartGetInteger(g_cid, CHART_HEIGHT_IN_PIXELS, 0);
   x = (int)MathMax(0, MathMin(x, W - w));
   y = (int)MathMax(0, MathMin(y, H - h));
  }
//--- while dragging: only the panel object moves (no redraw), and every hit area moves with it
void MoveBox(int x, int y)
  {
   ClampBox(x, y, g_pnW, g_pnH);
   CloseEdit();
   int dx = x - g_pnX, dy = y - g_pnY;
   if(dx == 0 && dy == 0) return;
   g_ux = x; g_uy = y;
   g_pnX = x; g_pnY = y;
   int M = (int)MathRound(18 * g_sc);
   ObjectSetInteger(g_cid, PFX + "panel", OBJPROP_XDISTANCE, x - M);
   ObjectSetInteger(g_cid, PFX + "panel", OBJPROP_YDISTANCE, y - M);
   if(g_dotX0 > 0) { g_dotX0 += dx; g_dotY += dy; }
   if(g_lsX1 > 0)  { g_lsX0 += dx; g_lsX1 += dx; g_lsY0 += dy; g_lsY1 += dy; }
   if(g_gpX1 > 0)  { g_gpX0 += dx; g_gpX1 += dx; g_gpY0 += dy; g_gpY1 += dy; }
   if(g_dkX1 > 0)  { g_dkX0 += dx; g_dkX1 += dx; g_dkY0 += dy; g_dkY1 += dy; }
   ChartRedraw(g_cid);
  }
//--- the grip (six dots) and the dock button, drawn on the panel or strip; their chart rectangles are kept for clicks and drags
void DockControls(double X0, double Y0, double gx, double gy, double bx, double by)
  {
   double s = g_sc;
   for(int i = -1; i <= 1; i += 2)
      for(int j = -1; j <= 1; j++)
         Disc(g_pn, gx + i * 2.6 * s, gy + j * 5.0 * s, 1.5 * s, T.mute, 0.95);
   g_gpX0 = g_pnX + (gx - 9 * s - X0); g_gpX1 = g_pnX + (gx + 9 * s - X0);
   g_gpY0 = g_pnY + (gy - 11 * s - Y0); g_gpY1 = g_pnY + (gy + 11 * s - Y0);
   double r = 11 * s;
   FillRR(g_pn, bx - r, by - r, bx + r, by + r, 6 * s, T.base2, 1.0);
   StrokeRR(g_pn, bx - r, by - r, bx + r, by + r, 6 * s, g_undock ? T.mute : T.acc, 0.95);
   if(!g_undock)
      FillRR(g_pn, bx - 7.5 * s, by + 0.5 * s, bx - 0.5 * s, by + 7.5 * s, 1.5 * s, T.acc, 1.0);   // docked: a block in its corner
   else
      for(int w = 0; w < 2; w++)                                                                     // undocked: an arrow into the corner
        {
         double o = w * 0.5;
         LineAA(g_pn, bx + 5 * s + o, by - 5 * s, bx - 4 * s + o, by + 4 * s, T.fg, 0.95);
         LineAA(g_pn, bx - 5 * s + o, by - 1 * s, bx - 5 * s + o, by + 5 * s, T.fg, 0.95);
         LineAA(g_pn, bx - 5 * s, by + 5 * s - o, bx + 1 * s, by + 5 * s - o, T.fg, 0.95);
        }
   g_dkX0 = g_pnX + (bx - r - X0); g_dkX1 = g_pnX + (bx + r - X0);
   g_dkY0 = g_pnY + (by - r - Y0); g_dkY1 = g_pnY + (by + r - Y0);
  }
//+------------------------------------------------------------------+
//| Settings made on the panel: kept per chart while the inputs stay |
//| the same (change an input and the inputs win again)               |
//+------------------------------------------------------------------+
double InputSig(void)
  {
   double v = (double)Level_TF;
   v = v * 61 + Swing_Bars;   v = v * 20011 + History_Bars; v = v * 31 + Max_Levels; v = v * 7 + Min_Strength;
   v = v * 2 + (Show_Panel ? 1 : 0); v = v * 2 + (int)Panel_Corner; v = v * 2 + (Show_Labels ? 1 : 0); v = v * 2 + (Make_Room ? 1 : 0);
   return v;
  }
void LoadDefaults(void)
  {
   g_tf = Level_TF; g_swing = Swing_Bars; g_hist = History_Bars; g_maxLv = Max_Levels; g_minStr = Min_Strength;
   g_corner = (int)Panel_Corner; g_labels = Show_Labels; g_room = Make_Room; g_iconKind = 1;
  }
double GvOr(string k, double d) { return GlobalVariableCheck(Key(k)) ? GlobalVariableGet(Key(k)) : d; }
void LoadSettings(void)
  {
   LoadDefaults();
   if(!GlobalVariableCheck(Key("s_sig")) || GlobalVariableGet(Key("s_sig")) != InputSig()) return;
   g_tf     = (ENUM_TIMEFRAMES)(int)GvOr("s_tf", g_tf);
   g_swing  = (int)MathMax(1, MathMin(50, GvOr("s_sw", g_swing)));
   g_hist   = (int)MathMax(200, MathMin(20000, GvOr("s_hb", g_hist)));
   g_maxLv  = (int)MathMax(1, MathMin(30, GvOr("s_ml", g_maxLv)));
   g_minStr = (int)MathMax(1, MathMin(5, GvOr("s_ms", g_minStr)));
   g_corner = (int)MathMax(0, MathMin(1, GvOr("s_cn", g_corner)));
   g_labels = GvOr("s_lb", g_labels ? 1 : 0) > 0.5;
   g_room   = GvOr("s_rm", g_room ? 1 : 0) > 0.5;
   g_iconKind = (int)MathMax(0, MathMin(2, GvOr("s_ic", g_iconKind)));
  }
void SaveSettings(void)
  {
   GlobalVariableSet(Key("s_sig"), InputSig());
   GlobalVariableSet(Key("s_tf"), (int)g_tf);   GlobalVariableSet(Key("s_sw"), g_swing);  GlobalVariableSet(Key("s_hb"), g_hist);
   GlobalVariableSet(Key("s_ml"), g_maxLv);     GlobalVariableSet(Key("s_ms"), g_minStr); GlobalVariableSet(Key("s_cn"), g_corner);
   GlobalVariableSet(Key("s_lb"), g_labels ? 1 : 0); GlobalVariableSet(Key("s_rm"), g_room ? 1 : 0); GlobalVariableSet(Key("s_ic"), g_iconKind);
  }
void DelSettings(void)
  {
   string k[10] = {"s_sig", "s_tf", "s_sw", "s_hb", "s_ml", "s_ms", "s_cn", "s_lb", "s_rm", "s_ic"};
   for(int i = 0; i < 10; i++) GlobalVariableDel(Key(k[i]));
  }
void SaveView(void)
  {
   GlobalVariableSet(Key("s_sig"), InputSig());
   GlobalVariableSet(Key("fold"), g_fold ? 1 : 0);
   GlobalVariableSet(Key("icn"), g_icon ? 1 : 0);
  }
//--- the chart shift we widened goes back to the user's own (labels or "room for tags" switched off)
void RestoreShift(void)
  {
   if(!g_shiftSaved) return;
   if((bool)ChartGetInteger(g_cid, CHART_SHIFT) && MathAbs(ChartGetDouble(g_cid, CHART_SHIFT_SIZE) - g_shiftSet) < 1.0)
     {
      ChartSetInteger(g_cid, CHART_SHIFT, g_shiftWas);
      ChartSetDouble(g_cid, CHART_SHIFT_SIZE, g_shiftSizeWas);
     }
   g_shiftSaved = false;
   g_shiftSet = 0;
   GlobalVariableDel(Key("sh0"));
   GlobalVariableDel(Key("shs0"));
  }
//--- a level setting changed: rebuild from scratch (the panel says "Waiting for levels" until the history is there)
void ApplyLevels(void)
  {
   SaveSettings();
   g_pick = -1;
   g_nLv = 0; g_nSel = 0; g_nVis = 0;
   g_built = false;
   g_need = true;
   g_tfBar = 0;
   Refresh();
   if(g_need) Render();
  }
void ResetToInputs(void)
  {
   DelSettings();
   string k[9] = {"th", "thin", "ls", "lsin", "fold", "icn", "ud", "ux", "uy"};
   for(int i = 0; i < 9; i++) GlobalVariableDel(Key(k[i]));
   LoadDefaults();
   SetTheme((int)Theme);
   g_style = (int)Line_Style;
   g_fold = false; g_icon = !Show_Panel; g_undock = false; g_settings = false; g_tfOpen = false;
   if(!g_labels || !g_room) RestoreShift();
   ApplyLevels();
  }

//--- clickable controls: registered while the panel is drawn, tested on a click (topmost first)
void HitClear(void) { g_hN = 0; }
void HitAdd(double x0, double y0, double x1, double y1, int act, int val)
  {
   if(g_hN >= ArraySize(g_ha))
     {
      int n = g_hN + 32;
      ArrayResize(g_hx0, n); ArrayResize(g_hy0, n); ArrayResize(g_hx1, n); ArrayResize(g_hy1, n); ArrayResize(g_ha, n); ArrayResize(g_hv, n);
     }
   g_hx0[g_hN] = x0 - g_hOX; g_hy0[g_hN] = y0 - g_hOY; g_hx1[g_hN] = x1 - g_hOX; g_hy1[g_hN] = y1 - g_hOY;
   g_ha[g_hN] = act; g_hv[g_hN] = val; g_hN++;
  }
int HitFind(int x, int y, int &val)
  {
   double rx = x - g_pnX, ry = y - g_pnY, p = 2 * g_sc;
   for(int i = g_hN - 1; i >= 0; i--)
      if(rx >= g_hx0[i] - p && rx <= g_hx1[i] + p && ry >= g_hy0[i] - p && ry <= g_hy1[i] + p) { val = g_hv[i]; return g_ha[i]; }
   return 0;
  }

//--- small square buttons in the panel and strip corners: the gear, minimize, maximize
#define B_GEAR 0
#define B_MIN  1
#define B_MAX  2
void SqBtn(double cx, double cy, int kind, bool active, int act)
  {
   double s = g_sc, r = 11 * s;
   FillRR(g_pn, cx - r, cy - r, cx + r, cy + r, 6 * s, active ? T.acc : T.base2, active ? 0.22 : 1.0);
   StrokeRR(g_pn, cx - r, cy - r, cx + r, cy + r, 6 * s, active ? T.acc : T.mute, 0.95);
   uint ink = active ? T.hi : T.fg;
   if(kind == B_GEAR)
     {
      for(int k = 0; k < 8; k++) Disc(g_pn, cx + 6.0 * s * MathCos(k * M_PI / 4), cy + 6.0 * s * MathSin(k * M_PI / 4), 1.7 * s, ink, 1.0);
      Disc(g_pn, cx, cy, 4.8 * s, ink, 1.0);
      Disc(g_pn, cx, cy, 2.0 * s, active ? Lerp(T.base2, T.acc, 0.22) : T.base2, 1.0);
     }
   else if(kind == B_MIN) FillRR(g_pn, cx - 5 * s, cy - 0.8 * s, cx + 5 * s, cy + 0.8 * s, 0.8 * s, ink, 1.0);
   else StrokeRR(g_pn, cx - 4.5 * s, cy - 4.5 * s, cx + 4.5 * s, cy + 4.5 * s, 1.5 * s, ink, 1.0);
   HitAdd(cx - r, cy - r, cx + r, cy + r, act, 0);
  }

//--- the level the panel puts first: the clicked one, else the strongest listed (nearest wins a tie)
int FocusLevel(int &above[], int &below[], double bid)
  {
   if(g_pick >= 0) return g_pick;
   int focus = -1, bs = -1;
   double bd = DBL_MAX;
   for(int pass = 0; pass < 2; pass++)
      for(int i = 0; i < (pass == 0 ? ArraySize(above) : ArraySize(below)); i++)
        {
         int k = (pass == 0) ? above[i] : below[i];
         double d = MathAbs(g_lv[k].price - bid);
         if(g_lv[k].strength > bs || (g_lv[k].strength == bs && d < bd)) { bs = g_lv[k].strength; bd = d; focus = k; }
        }
   return focus;
  }

//--- the header subtitle "LEVEL STRENGTH · H1", the timeframe as a chip that opens the timeframe list
void HeaderTitle(double CX, double y)
  {
   double s = g_sc;
   string a = "LEVEL STRENGTH  " + Dot() + "  ", tf = TfName();
   Font(g_pn, F_SEMI, 11);
   double wa = SpacedW(g_pn, a, 2.4), wt = SpacedW(g_pn, tf, 2.4), cw = wt + 30 * s, x0 = CX - (wa + 6 * s + cw) / 2.0;
   Spaced(g_pn, (int)MathRound(x0), (int)y, a, Argb(T.acc, 1), 2.4, TA_LEFT | TA_TOP);
   int tw = 0, th = 0;
   g_pn.TextSize("H", tw, th);
   double cy = y + th * 0.52, cx0 = x0 + wa + 6 * s, cx1 = cx0 + cw;
   FillRR(g_pn, cx0, cy - 10 * s, cx1, cy + 10 * s, 10 * s, T.acc, g_tfOpen ? 0.22 : 0.12);
   StrokeRR(g_pn, cx0, cy - 10 * s, cx1, cy + 10 * s, 10 * s, T.acc, 0.85);
   Spaced(g_pn, (int)MathRound(cx0 + 10 * s), (int)y, tf, Argb(T.hi, 1), 2.4, TA_LEFT | TA_TOP);
   Tri(g_pn, cx1 - 10 * s, cy, 3.4 * s, g_tfOpen, T.hi, 1.0);
   HitAdd(cx0, cy - 10 * s, cx1, cy + 10 * s, A_CHIP, 0);
   g_chipX = (cx0 + cx1) / 2.0; g_chipY = cy + 10 * s;
  }
double g_chipX = 0, g_chipY = 0;
//--- the timeframe list under the chip (drawn last, over the panel)
void TfList(void)
  {
   double s = g_sc, ih = 22 * s, w = 76 * s, x0 = g_chipX - w / 2, y0 = g_chipY + 6 * s, y1 = y0 + 8 * ih + 8 * s;
   FillRR(g_pn, x0 + 2 * s, y0 + 4 * s, x0 + w + 2 * s, y1 + 6 * s, 10 * s, 0, 0.35);
   FillRR(g_pn, x0, y0, x0 + w, y1, 10 * s, T.base2, 1.0);
   StrokeRR(g_pn, x0, y0, x0 + w, y1, 10 * s, T.acc, 0.60);
   Font(g_pn, F_SEMI, 12);
   for(int i = 0; i < 8; i++)
     {
      double cy = y0 + 4 * s + ih * i + ih / 2;
      bool sel = (TFS[i] == g_tf);
      if(sel) { FillRR(g_pn, x0 + 5 * s, cy - 10 * s, x0 + w - 5 * s, cy + 10 * s, 7 * s, T.acc, 0.16); Disc(g_pn, x0 + 15 * s, cy, 2.8 * s, T.acc, 1.0); }
      TextInkV(g_pn, x0 + 28 * s, cy, TfShort(TFS[i]), Argb(sel ? T.hi : T.fg, 1), F_SEMI, 12);
      HitAdd(x0, cy - ih / 2, x0 + w, cy + ih / 2, A_TF, i);
     }
  }

//+------------------------------------------------------------------+
//| Settings page (the gear): every input, applied at once            |
//+------------------------------------------------------------------+
#define SET_ROWS 12
double SetRowH(int H) { return MathMax(26.0, MathMin(34.0, ((H - 40 * g_sc) / g_sc - 182 - 64) / SET_ROWS)); }
int    SettingsH(int H) { return (int)MathRound((182 + SetRowH(H) * SET_ROWS + 64) * g_sc); }
//--- right-aligned pills: returns their left edge
double SegCtl(string &items[], int n, int sel, double R, double cy, double w, int act)
  {
   double s = g_sc, gap = 4 * s, x = R - n * w - (n - 1) * gap, em = (w < 40 * s) ? 10.5 : 11.5;
   for(int i = 0; i < n; i++)
     {
      double x0 = x + i * (w + gap);
      FillRR(g_pn, x0, cy - 10.5 * s, x0 + w, cy + 10.5 * s, 7 * s, i == sel ? T.acc : T.fg, i == sel ? 0.20 : 0.035);
      StrokeRR(g_pn, x0, cy - 10.5 * s, x0 + w, cy + 10.5 * s, 7 * s, i == sel ? T.acc : T.mute, i == sel ? 0.90 : 0.40);
      TextInk(g_pn, x0 + w / 2, cy, items[i], Argb(i == sel ? T.hi : T.fg, 1), F_SEMI, em);
      HitAdd(x0, cy - 10.5 * s, x0 + w, cy + 10.5 * s, act, i);
     }
   return x;
  }
void StepCtl(string val, double R, double cy, int act)
  {
   double s = g_sc, b = 22 * s, vw = 58 * s, x1 = R, x0 = R - b - vw - b;
   for(int k = 0; k < 2; k++)
     {
      double bx = (k == 0) ? x0 : x1 - b;
      FillRR(g_pn, bx, cy - b / 2, bx + b, cy + b / 2, 6 * s, T.fg, 0.045);
      StrokeRR(g_pn, bx, cy - b / 2, bx + b, cy + b / 2, 6 * s, T.mute, 0.50);
      FillRR(g_pn, bx + 6 * s, cy - 0.8 * s, bx + b - 6 * s, cy + 0.8 * s, 0.8 * s, T.fg, 1.0);
      if(k == 1) FillRR(g_pn, bx + b / 2 - 0.8 * s, cy - 5 * s, bx + b / 2 + 0.8 * s, cy + 5 * s, 0.8 * s, T.fg, 1.0);
      HitAdd(bx, cy - b / 2, bx + b, cy + b / 2, act, k == 0 ? -1 : 1);
     }
   TextInk(g_pn, x0 + b + vw / 2, cy, val, Argb(T.fg, 1), F_SEMI, 13);
   int which = (act == A_SWING) ? 1 : (act == A_HIST) ? 2 : 3;
   g_edX[which] = x0 + b + 3 * s - g_hOX; g_edY[which] = cy - b / 2 - g_hOY; g_edW = vw - 6 * s; g_edH = b;
   HitAdd(x0 + b + 2 * s, cy - b / 2, x0 + b + vw - 2 * s, cy + b / 2, A_EDIT, which);
  }
color Clr(uint rgb) { return (color)(((rgb & 0xFF) << 16) | (rgb & 0xFF00) | ((rgb >> 16) & 0xFF)); }
//--- the edit box over a stepper's number (Enter applies; the range is clamped)
void OpenEdit(int which)
  {
   string nm = PFX + "edit";
   CloseEdit(true);                                       // a box already open (another number): apply it first
   if(!ObjectCreate(g_cid, nm, OBJ_EDIT, 0, 0, 0)) return;
   g_edWhich = which;
   int v = (which == 1) ? g_swing : (which == 2) ? g_hist : g_maxLv;
   ObjectSetInteger(g_cid, nm, OBJPROP_XDISTANCE, (int)MathRound(g_pnX + g_edX[which]));
   ObjectSetInteger(g_cid, nm, OBJPROP_YDISTANCE, (int)MathRound(g_pnY + g_edY[which]));
   ObjectSetInteger(g_cid, nm, OBJPROP_XSIZE, (int)MathRound(g_edW));
   ObjectSetInteger(g_cid, nm, OBJPROP_YSIZE, (int)MathRound(g_edH));
   ObjectSetString(g_cid, nm, OBJPROP_TEXT, IntegerToString(v));
   ObjectSetString(g_cid, nm, OBJPROP_FONT, "Segoe UI Semibold");
   ObjectSetInteger(g_cid, nm, OBJPROP_FONTSIZE, 10);
   ObjectSetInteger(g_cid, nm, OBJPROP_ALIGN, ALIGN_CENTER);
   ObjectSetInteger(g_cid, nm, OBJPROP_COLOR, Clr(T.fg));
   ObjectSetInteger(g_cid, nm, OBJPROP_BGCOLOR, Clr(T.base2));
   ObjectSetInteger(g_cid, nm, OBJPROP_BORDER_COLOR, Clr(T.acc));
   ObjectSetInteger(g_cid, nm, OBJPROP_READONLY, false);
   ObjectSetInteger(g_cid, nm, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(g_cid, nm, OBJPROP_HIDDEN, true);
   ObjectSetInteger(g_cid, nm, OBJPROP_ZORDER, 10);
   ObjectSetString(g_cid, nm, OBJPROP_TOOLTIP, which == 1 ? "1 to 50, then Enter" : which == 2 ? "200 to 20000, then Enter" : "1 to 30, then Enter");
   ChartRedraw(g_cid);
  }
//--- close the edit box; what was typed is applied (Enter, a click elsewhere, any other control). Digits only: "20,000" reads 20000
void CloseEdit(bool apply = true)
  {
   string nm = PFX + "edit";
   int which = g_edWhich;
   g_edWhich = 0;
   if(ObjectFind(g_cid, nm) < 0) return;
   string txt = ObjectGetString(g_cid, nm, OBJPROP_TEXT), d = "";
   ObjectDelete(g_cid, nm);
   for(int i = 0; i < StringLen(txt); i++) { ushort c = StringGetCharacter(txt, i); if(c >= '0' && c <= '9') d += ShortToString(c); else if(c != ',' && c != ' ' && c != '.') { d = ""; break; } }
   if(!apply || which == 0 || d == "" || StringLen(d) > 6) return;
   long v = StringToInteger(d);
   if(v < 1) return;
   if(which == 1)      { int n = (int)MathMin(50, v);                      if(n != g_swing) { g_swing = n; ApplyLevels(); return; } }
   else if(which == 2) { int n = (int)MathMax(200, MathMin(20000, v));     if(n != g_hist)  { g_hist  = n; ApplyLevels(); return; } }
   else if(which == 3) { int n = (int)MathMin(30, v);                      if(n != g_maxLv) { g_maxLv = n; ApplyLevels(); return; } }
  }
void ToggleCtl(bool on, double R, double cy, int act)
  {
   double s = g_sc, w = 36 * s, h = 20 * s, x = R - w;
   FillRR(g_pn, x, cy - h / 2, x + w, cy + h / 2, h / 2, on ? T.acc : T.fg, on ? 0.55 : 0.10);
   StrokeRR(g_pn, x, cy - h / 2, x + w, cy + h / 2, h / 2, on ? T.acc : T.mute, 0.80);
   Disc(g_pn, on ? x + w - h / 2 : x + h / 2, cy, 7 * s, T.fg, 1.0);
   HitAdd(x, cy - h / 2, x + w, cy + h / 2, act, 0);
  }
void DrawSettings(double X0, double Y0, double L, double R, int H)
  {
   double s = g_sc, rh = SetRowH(H) * s, top = Y0 + 182 * s;
   Font(g_pn, F_SEMI, 11);
   Spaced(g_pn, (int)L, (int)MathRound(Y0 + 160 * s), "SETTINGS", Argb(T.acc, 1), 2.0, TA_LEFT | TA_VCENTER);
   Font(g_pn, F_REG, 11);
   g_pn.TextOut((int)R, (int)MathRound(Y0 + 160 * s), "Saved for this chart", Argb(T.mute, 1), TA_RIGHT | TA_VCENTER);
   Hair(g_pn, L, R, (int)(Y0 + 172 * s), T.acc, 0.45);
   string labs[SET_ROWS] = {"TIMEFRAME", "SWING BARS", "HISTORY BARS", "LEVELS PER SIDE", "MIN STRENGTH", "THEME", "LINE STYLE",
                            "PRICE TAGS", "ROOM FOR TAGS", "DOCK CORNER", "SHOW AS", "ICON STYLE"};
   for(int i = 0; i < SET_ROWS; i++)
     {
      double cy = top + rh * i + rh / 2;
      Font(g_pn, F_SEMI, 10.5);
      Spaced(g_pn, (int)L, (int)MathRound(cy), labs[i], Argb(T.mute, 1), 1.6, TA_LEFT | TA_VCENTER);
      if(i == 0)
        {
         string it[8];
         int sel = -1;
         for(int k = 0; k < 8; k++) { it[k] = TfShort(TFS[k]); if(TFS[k] == g_tf) sel = k; }
         SegCtl(it, 8, sel, R, cy, 26 * s, A_TF);
        }
      else if(i == 1) StepCtl(IntegerToString(g_swing), R, cy, A_SWING);
      else if(i == 2) StepCtl(Fmt(g_hist, 0), R, cy, A_HIST);
      else if(i == 3) StepCtl(IntegerToString(g_maxLv), R, cy, A_LEVELS);
      else if(i == 4)
         for(int k = 0; k < 5; k++)
           {
            double x0 = R - (5 - k) * 16 * s + 4 * s;
            bool on = k < g_minStr;
            if(on) FillRR(g_pn, x0, cy - 6 * s, x0 + 12 * s, cy + 6 * s, 2 * s, T.sup, 1.0);
            else   StrokeRR(g_pn, x0, cy - 6 * s, x0 + 12 * s, cy + 6 * s, 2 * s, T.mute, 0.6);
            HitAdd(x0 - 2 * s, cy - 9 * s, x0 + 14 * s, cy + 9 * s, A_MINSTR, k + 1);
           }
      else if(i == 5)
         for(int t = 0; t < 3; t++)
           {
            double cx = R - 9.5 * s - (2 - t) * 24 * s;              // the selected ring (r 9.5) ends on the right edge
            Disc(g_pn, cx, cy, 6 * s, DotColour(t), t == g_theme ? 1.0 : 0.40);
            if(t == g_theme) Disc(g_pn, cx, cy, 9.5 * s, DotColour(t), 0.80, true);
            HitAdd(cx - 10 * s, cy - 10 * s, cx + 10 * s, cy + 10 * s, A_THEME, t);
           }
      else if(i == 6)
        {
         double w = 34 * s, gap = 4 * s, x = R - 4 * w - 3 * gap;
         for(int k = 0; k < 4; k++)
           {
            double x0 = x + k * (w + gap);
            bool sel = (k == g_style);
            FillRR(g_pn, x0, cy - 10.5 * s, x0 + w, cy + 10.5 * s, 7 * s, sel ? T.acc : T.fg, sel ? 0.20 : 0.035);
            StrokeRR(g_pn, x0, cy - 10.5 * s, x0 + w, cy + 10.5 * s, 7 * s, sel ? T.acc : T.mute, sel ? 0.90 : 0.40);
            int lx0 = (int)(x0 + 8 * s), lx1 = (int)(x0 + w - 8 * s), ly = (int)MathRound(cy);
            for(int px = lx0; px <= lx1; px++)
              {
               int q = px - lx0;
               if(k == TLS_DASH && (q % (int)MathMax(1, MathRound(6 * s))) >= (int)MathRound(4 * s)) continue;
               if(k == TLS_DOT && (q % (int)MathMax(1, MathRound(3.5 * s))) >= (int)MathRound(1.5 * s)) continue;
               if(k == TLS_GLOW) for(int dy = -3; dy <= 3; dy++) if(dy != 0) g_pn.Mix(px, ly + dy, T.hi, 0.28 * MathExp(-0.5 * dy * dy / 2.0));
               g_pn.Mix(px, ly, T.hi, 1.0);
              }
            HitAdd(x0, cy - 10.5 * s, x0 + w, cy + 10.5 * s, A_STYLE, k);
           }
        }
      else if(i == 7) ToggleCtl(g_labels, R, cy, A_LABELS);
      else if(i == 8) ToggleCtl(g_room, R, cy, A_ROOM);
      else if(i == 9)  { string it[2] = {"Bottom left", "Top left"}; SegCtl(it, 2, g_corner, R, cy, 80 * s, A_CORNER); }
      else if(i == 10) { string it[3] = {"Panel", "Strip", "Icon"};  SegCtl(it, 3, g_icon ? 2 : (g_fold ? 1 : 0), R, cy, 54 * s, A_SHOW); }
      else if(i == 11) { string it[3] = {"Mark", "Tile", "Pill"};    SegCtl(it, 3, g_iconKind, R, cy, 54 * s, A_ICON); }
      if(i < SET_ROWS - 1) Hair(g_pn, L, R, (int)MathRound(top + rh * (i + 1)), T.fg, 0.07);
     }
   double fy = top + rh * SET_ROWS + 32 * s;
   Hair(g_pn, L, R, (int)MathRound(fy - 28 * s), T.acc, 0.35);
   Font(g_pn, F_REG, 12);
   string rs = "Reset to inputs";
   int tw = 0, th = 0;
   g_pn.TextSize(rs, tw, th);
   TextInkV(g_pn, L, fy, rs, Argb(T.mute, 1), F_REG, 12);
   HitAdd(L - 4 * s, fy - 12 * s, L + tw + 4 * s, fy + 12 * s, A_RESET, 0);
   double dx0 = R - 72 * s;
   FillRR(g_pn, dx0, fy - 13 * s, R, fy + 13 * s, 13 * s, T.acc, 0.22);
   StrokeRR(g_pn, dx0, fy - 13 * s, R, fy + 13 * s, 13 * s, T.acc, 0.95);
   TextInk(g_pn, (dx0 + R) / 2, fy, "Done", Argb(T.hi, 1), F_SEMI, 12.5);
   HitAdd(dx0, fy - 13 * s, R, fy + 13 * s, A_DONE, 0);
  }

//+------------------------------------------------------------------+
//| Icon: the smallest view (Mark, Tile or Pill). No buttons: drag it |
//| to move it, double-click it for the strip                         |
//+------------------------------------------------------------------+
void IconMeter(double x, double base, int n, uint col, double w, double gap, double h0, double dh)
  {
   double s = g_sc;
   for(int k = 0; k < 5; k++)
     {
      double bh = (h0 + dh * k) * s, bx = x + k * (w + gap) * s;
      FillRR(g_pn, bx, base - bh, bx + w * s, base, 0.7 * s, k < n ? col : T.mute, k < n ? 1.0 : 0.30);
     }
  }
void DrawIcon(int W, int H, double bid, int &above[], int &below[])
  {
   double s = g_sc;
   int focus = FocusLevel(above, below, bid);
   uint col = focus >= 0 ? SideCol(g_lv[focus].side) : T.mute;
   int st = focus >= 0 ? g_lv[focus].strength : 0;
   double w = 42 * s, h = 42 * s, r = 21 * s, mwM = 0, tfw = 0, pw = 0;
   string tf = TfName(), ps = focus >= 0 ? Fmt(g_lv[focus].price, _Digits) : "";
   if(g_iconKind == 1) { w = 48 * s; h = 48 * s; r = 12 * s; }
   if(g_iconKind == 2)
     {
      h = 34 * s; r = 17 * s;
      mwM = MathRound(18 * s * LOGO_W / LOGO_H);
      Font(g_ms, F_SEMI, 11); tfw = SpacedW(g_ms, tf, 1.2);
      Font(g_ms, F_SEMI, 13); pw = g_ms.TextWidth(ps);
      w = 13 * s + mwM + 9 * s + tfw + 10 * s + 1 * s + 11 * s + (focus >= 0 ? 12 * s + pw + 10 * s + (5 * 2.2 + 4 * 1.3) * s : 0) + 14 * s;
     }
   int M = (int)MathRound(18 * s), x = (int)MathRound(13 * s);
   int y = (g_corner == TLS_TL) ? (int)MathRound(30 * s) : H - (int)MathRound(16 * s) - (int)MathCeil(h);
   if(g_undock) { x = g_ux; y = g_uy; ClampBox(x, y, (int)MathCeil(w), (int)MathCeil(h)); }
   g_pnX = x; g_pnY = y; g_pnW = (int)MathCeil(w); g_pnH = (int)MathCeil(h);
   if(!EnsureCanvas(g_pn, g_pnOn, "panel", x - M, y - M, g_pnW + 2 * M, g_pnH + 2 * M, false, "Double-click to open. Drag to move")) return;
   double X0 = M, Y0 = M, cx = X0 + w / 2, cy = Y0 + h / 2;
   g_hOX = X0; g_hOY = Y0;
   Glass(g_pn, X0, Y0, X0 + w, Y0 + h, r);
   StrokeRR(g_pn, X0, Y0, X0 + w, Y0 + h, r, T.acc, 0.85);
   if(g_iconKind == 0)
     {
      double ux = 0, uy = 0, ru = 0;
      if(LogoCircle(ux, uy, ru))
        {
         int    mw = (int)MathRound(LOGO_W * 15.0 * s / ru);          // every point inside a 15 px circle: a clear gap to the 21 px ring
         double f  = (double)mw / LOGO_W;
         Mark(g_pn, (int)MathRound(cx - ux * f), (int)MathRound(cy - uy * f), mw);
        }
      else
        {
         int mw = (int)MathRound(26 * s * LOGO_W / LOGO_H), mh = (int)MathRound(26 * s);
         Mark(g_pn, (int)MathRound(cx - mw / 2.0), (int)MathRound(cy - mh / 2.0), mw);
        }
     }
   else if(g_iconKind == 1)
     {
      int mw = (int)MathRound(20 * s * LOGO_W / LOGO_H);
      Mark(g_pn, (int)MathRound(cx - mw / 2.0), (int)MathRound(Y0 + 7 * s), mw);
      IconMeter(cx - (5 * 2.6 + 4 * 1.6) * s / 2, Y0 + h - 8 * s, st, col, 2.6, 1.6, 3.0, 1.6);
     }
   else
     {
      double xx = X0 + 13 * s;
      Mark(g_pn, (int)MathRound(xx), (int)MathRound(cy - 9 * s), (int)mwM);
      xx += mwM + 9 * s;
      Font(g_pn, F_SEMI, 11);
      Spaced(g_pn, (int)MathRound(xx), (int)MathRound(cy), tf, Argb(T.acc, 1), 1.2, TA_LEFT | TA_VCENTER);
      xx += tfw + 10 * s;
      FillRR(g_pn, xx, cy - 8 * s, xx + 1 * s, cy + 8 * s, 0, T.acc, 0.35);
      xx += 1 * s + 11 * s;
      if(focus >= 0)
        {
         Tri(g_pn, xx + 4 * s, cy, 4 * s, g_lv[focus].side > 0, col, 1.0);
         xx += 12 * s;
         Font(g_pn, F_SEMI, 13);
         g_pn.TextOut((int)MathRound(xx), (int)MathRound(cy), ps, Argb(T.fg, 1), TA_LEFT | TA_VCENTER);
         xx += pw + 10 * s;
         IconMeter(xx, cy + 5.5 * s, st, col, 2.2, 1.3, 2.6, 1.4);
        }
     }
   //--- the whole icon is the grip; it has no dock button, theme dots or line button
   g_gpX0 = g_pnX; g_gpY0 = g_pnY; g_gpX1 = g_pnX + g_pnW; g_gpY1 = g_pnY + g_pnH;
   g_dkX1 = 0; g_dotX0 = 0; g_lsX1 = 0;
   g_pn.Update(false);
  }

//--- one action from a panel control
void DoAction(int a, int v)
  {
   if(a != A_EDIT) CloseEdit();                           // any other control closes an open edit box
   if(a == A_GEAR)        { g_settings = !g_settings; if(g_settings) { g_fold = false; g_icon = false; SaveView(); } g_tfOpen = false; Render(); return; }
   if(a == A_MIN)
     {
      g_tfOpen = false;
      if(g_settings) g_settings = false;
      if(!g_fold && !g_autoFold) g_fold = true;          // panel -> strip
      else g_icon = true;                                // strip -> icon
      SaveView(); Render(); return;
     }
   if(a == A_MAX)         { g_icon = false; g_fold = false; SaveView(); Render(); return; }
   if(a == A_CHIP)        { g_tfOpen = !g_tfOpen; Render(); return; }
   if(a == A_TF)          { g_tfOpen = false; if(v >= 0 && v < 8 && TFS[v] != g_tf) { g_tf = TFS[v]; ApplyLevels(); } else Render(); return; }
   if(a == A_SWING)       { int n = (int)MathMax(1, MathMin(50, g_swing + v)); if(n != g_swing) { g_swing = n; ApplyLevels(); } return; }
   if(a == A_LEVELS)      { int n = (int)MathMax(1, MathMin(30, g_maxLv + v)); if(n != g_maxLv) { g_maxLv = n; ApplyLevels(); } return; }
   if(a == A_HIST)
     {
      int n = g_hist;
      if(v > 0) { for(int i = 0; i < 7; i++) if(HSTEPS[i] > g_hist) { n = HSTEPS[i]; break; } }
      else      { for(int i = 6; i >= 0; i--) if(HSTEPS[i] < g_hist) { n = HSTEPS[i]; break; } }
      if(n != g_hist) { g_hist = n; ApplyLevels(); }
      return;
     }
   if(a == A_MINSTR)      { if(v != g_minStr) { g_minStr = v; ApplyLevels(); } return; }
   if(a == A_THEME)       { SetTheme(v); GlobalVariableSet(Key("th"), v); GlobalVariableSet(Key("thin"), (int)Theme); Render(); return; }
   if(a == A_STYLE)       { g_style = v; GlobalVariableSet(Key("ls"), v); GlobalVariableSet(Key("lsin"), (int)Line_Style); Render(); return; }
   if(a == A_LABELS)      { g_labels = !g_labels; if(!g_labels) { RestoreShift(); g_pick = -1; } SaveSettings(); Render(); return; }
   if(a == A_ROOM)        { g_room = !g_room; if(!g_room) RestoreShift(); SaveSettings(); Render(); return; }
   if(a == A_CORNER)      { g_corner = v; g_undock = false; SaveDock(); SaveSettings(); Render(); return; }
   if(a == A_SHOW)
     {
      if(v == 0)      { g_icon = false; g_fold = false; }
      else if(v == 1) { g_settings = false; g_icon = false; g_fold = true; }
      else            { g_settings = false; g_icon = true; }
      SaveView(); Render(); return;
     }
   if(a == A_ICON)        { g_iconKind = v; SaveSettings(); Render(); return; }
   if(a == A_RESET)       { CloseEdit(); ResetToInputs(); return; }
   if(a == A_DONE)        { CloseEdit(); g_settings = false; g_tfOpen = false; Render(); return; }
   if(a == A_EDIT)        { OpenEdit(v); return; }
  }
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
  {
   //--- chart changes redraw at once (a timer alone is not relied on: it does not always fire); a pending retry rides along
   if(id == CHARTEVENT_CHART_CHANGE) { Render(); return; }   // an open edit box follows the panel (DrawPanel moves it)
   if(id == CHARTEVENT_OBJECT_ENDEDIT && sparam == PFX + "edit")   // a typed value: Enter (or leaving the box) applies it
     {
      if(g_edWhich == 0) return;                          // already applied by a click on another control
      int keep = g_swing + g_hist + g_maxLv;
      CloseEdit(true);
      if(g_swing + g_hist + g_maxLv == keep) Render();    // nothing changed: just redraw (a change rebuilt and redrew already)
      return;
     }
   if(id == CHARTEVENT_MOUSE_MOVE)                        // used only for dragging by the grip: plain hovering changes nothing
     {
      int  mx = (int)lparam, my = (int)dparam;
      bool down = (StringToInteger(sparam) & 1) != 0;
      if(down && !g_btnDown)                              // the left button went down
        {
         g_btnDown = true;
         if(g_pnOn && InRect(mx, my, g_gpX0, g_gpY0, g_gpX1, g_gpY1, 4 * g_sc))
           {
            g_dragArm = true;                             // a drag starts once the mouse moves; a plain click stays a click (double-click the icon)
            g_pressX = mx; g_pressY = my;
            g_dragDx = mx - g_pnX;
            g_dragDy = my - g_pnY;
            g_scrollWas = (bool)ChartGetInteger(g_cid, CHART_MOUSE_SCROLL);
            ChartSetInteger(g_cid, CHART_MOUSE_SCROLL, false);   // the chart stays still while the panel moves
           }
        }
      else if(!down && g_btnDown)                         // released
        {
         g_btnDown = false;
         if(g_dragArm || g_drag) ChartSetInteger(g_cid, CHART_MOUSE_SCROLL, g_scrollWas);
         g_dragArm = false;
         if(g_drag)
           {
            g_drag = false;
            g_dragEnd = GetTickCount();
            SaveDock();
            DrawPanel();
            ChartRedraw(g_cid);
           }
        }
      if(g_dragArm && down && !g_drag && (MathAbs(mx - g_pressX) > 3 * g_sc || MathAbs(my - g_pressY) > 3 * g_sc))
        {
         g_drag = true;
         if(!g_undock) { g_undock = true; g_ux = g_pnX; g_uy = g_pnY; DrawPanel(); }   // the dock button turns into "dock back"
        }
      if(g_drag && down) MoveBox(mx - g_dragDx, my - g_dragDy);
      return;
     }
   if(id != CHARTEVENT_CLICK) return;                     // one click also arrives as an object click: only the chart click is used
   if(g_drag || GetTickCount() - g_dragEnd < 300) return; // the click that ends a drag is not a click
   int x = (int)lparam, y = (int)dparam;
   if(g_edWhich > 0)                                      // an edit box is open: clicks inside it are typing; outside, it closes (MT5 then reports the end of the edit)
     {
      double ex = g_pnX + g_edX[g_edWhich], ey = g_pnY + g_edY[g_edWhich];
      if(x >= ex && x <= ex + g_edW && y >= ey && y <= ey + g_edH) return;
     }
   if(g_tfOpen)                                          // an open timeframe list takes the next click: a timeframe, or anywhere to close it
     {
      int v = -1, a = HitFind(x, y, v);
      g_lastClick = 0;
      if(a == A_TF) DoAction(A_TF, v);
      else { g_tfOpen = false; Render(); }
      return;
     }
   int h = HitTag(x, y);                                  // a tag: show that level in the panel (click it again for the strongest nearby)
   if(h >= 0)
     {
      g_pick = (h == g_pick) ? -1 : h;
      if(g_pick >= 0) { g_pickPx = g_lv[g_pick].price; g_pickSide = g_lv[g_pick].side; }
      g_lastClick = 0;
      Render();
      return;
     }
   if(!g_pnOn || x < g_pnX || x >= g_pnX + g_pnW || y < g_pnY || y >= g_pnY + g_pnH) return;
   if(InRect(x, y, g_dkX0, g_dkY0, g_dkX1, g_dkY1, 3 * g_sc))   // the dock button: once moved, a click docks it back; docked, it only shows the state
     {
      g_lastClick = 0;
      if(!g_undock) return;
      g_undock = false;
      SaveDock();
      Render();
      return;
     }
   if(!g_icon && InRect(x, y, g_gpX0, g_gpY0, g_gpX1, g_gpY1, 4 * g_sc)) { g_lastClick = 0; return; }   // the grip only drags (the icon: all of it drags, and a double-click opens it)
   int hv = 0, ha = HitFind(x, y, hv);                    // the gear, minimize, maximize, the chip, every settings control
   if(ha > 0) { g_lastClick = 0; DoAction(ha, hv); return; }
   if(g_lsX1 > 0 && x >= g_lsX0 - 3 * g_sc && x <= g_lsX1 + 3 * g_sc && y >= g_lsY0 - 3 * g_sc && y <= g_lsY1 + 3 * g_sc)   // the line-style button: next style
     {
      g_style = (g_style + 1) % 4;
      GlobalVariableSet(Key("ls"), g_style);
      GlobalVariableSet(Key("lsin"), (int)Line_Style);
      g_lastClick = 0;
      Render();
      return;
     }
   if(g_dotX0 > 0)                                        // a theme dot?
      for(int t = 0; t < 3; t++)
        {
         double dx = x - (g_dotX0 + t * 18 * g_sc), dy = y - g_dotY;
         if(dx * dx + dy * dy <= (9 * g_sc) * (9 * g_sc))
           {
            if(t != g_theme)
              {
               SetTheme(t);
               GlobalVariableSet(Key("th"), t);
               GlobalVariableSet(Key("thin"), (int)Theme);
               Render();
              }
            g_lastClick = 0;
            return;
           }
        }
   uint now = GetTickCount();
   if(g_lastClick != 0 && now - g_lastClick <= 450 && MathAbs(x - g_lastCx) <= 6 * g_sc && MathAbs(y - g_lastCy) <= 6 * g_sc)
     {
      g_lastClick = 0;
      if(g_icon) { g_icon = false; g_fold = true; }       // icon -> strip (the next size up)
      else if(g_settings) return;                          // the settings page never folds by accident
      else if(g_fold || g_autoFold)
        {
         if(g_autoFold) return;                            // the chart is too small for the panel: it stays a strip
         g_fold = false;                                   // strip -> panel
        }
      else g_fold = true;                                  // panel -> strip
      SaveView();
      Render();
      return;
     }
   g_lastClick = now;
   g_lastCx = x;
   g_lastCy = y;
  }
//+------------------------------------------------------------------+
double Bid(void)
  {
   double px = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   if(px <= 0) px = iClose(_Symbol, _Period, 0);
   return px;
  }
//+------------------------------------------------------------------+
void Refresh()
  {
   if(!Build()) return;                                   // history not ready: the timer tries again
   Select();
   g_need  = false;
   g_built = true;
   g_tfBar = iTime(_Symbol, g_tf, 1);
   g_chBar = iTime(_Symbol, _Period, 0);
   //--- the levels were rebuilt: keep a picked level if it still stands (same price and side)
   int keep = -1;
   if(g_pick >= 0)
      for(int k = 0; k < g_nLv; k++)
         if(g_lv[k].side == g_pickSide && MathAbs(g_lv[k].price - g_pickPx) < _Point * 0.5) { keep = k; break; }
   g_pick = keep;
   g_nVis  = 0;                                           // the old layout points into the old levels: never reuse it
   Render();
  }
//+------------------------------------------------------------------+
//| Finds every swing on the level timeframe and replays it bar by   |
//| bar to count holds and drop broken levels.                       |
//+------------------------------------------------------------------+
bool Build()
  {
   MqlRates r[];
   ArraySetAsSeries(r, false);
   int n = CopyRates(_Symbol, g_tf, 1, g_hist, r);                    // closed bars only, oldest first
   int K = g_swing;
   if(n < 2 * K + ATR_N + GAP + 20) return false;

   double atr[];
   ArrayResize(atr, n);
   double sum = 0;
   double tr[];
   ArrayResize(tr, n);
   for(int j = 0; j < n; j++)
     {
      double pc = (j > 0) ? r[j - 1].close : r[j].close;
      tr[j] = MathMax(r[j].high - r[j].low, MathMax(MathAbs(r[j].high - pc), MathAbs(r[j].low - pc)));
      atr[j] = (j >= ATR_N) ? sum / ATR_N : 0;                        // mean of the 14 bars before this one
      sum += tr[j];
      if(j >= ATR_N) sum -= tr[j - ATR_N];
     }
   g_atr = atr[n - 1];
   if(g_atr <= 0) return false;

   datetime now = TimeCurrent();
   g_nLv = 0;
   ArrayResize(g_lv, 0, 256);
   for(int i = K; i < n - K; i++)
     {
      for(int side = 1; side >= -1; side -= 2)
        {
         double v = (side > 0) ? r[i].high : r[i].low;
         bool ok = true;
         for(int j = 1; j <= K && ok; j++)
           {
            double lft = (side > 0) ? r[i - j].high : r[i - j].low;
            double rgt = (side > 0) ? r[i + j].high : r[i + j].low;
            if(side * (lft - v) >= 0) ok = false;                     // strictly the extreme on the left (no duplicate ties)
            if(side * (rgt - v) > 0)  ok = false;                     // not exceeded on the right
           }
         if(!ok) continue;
         int holds = 0;
         if(!Replay(r, atr, n, i, v, side, holds)) continue;          // broken since
         int k = g_nLv++;
         ArrayResize(g_lv, g_nLv, 256);
         g_lv[k].price    = v;
         g_lv[k].side     = side;
         g_lv[k].born     = r[i].time;
         g_lv[k].holds    = holds;
         g_lv[k].strength = Strength(now - r[i].time, holds);
        }
     }
   return true;
  }
//+------------------------------------------------------------------+
//| true = still unbroken at the last closed bar; holds = its count. |
//+------------------------------------------------------------------+
bool Replay(const MqlRates &r[], const double &atr[], int n, int i, double lvl, int side, int &holds)
  {
   holds = 0;
   int    next = i + g_swing + GAP;
   bool   inTest = false;
   int    hit = 0;
   double ha = 0;
   for(int j = next; j < n; j++)
     {
      double a = atr[j];
      if(a <= 0) continue;
      double beyondC = side * (r[j].close - lvl);                     // > 0: the close is beyond the level
      if(!inTest)
        {
         if(j < next) continue;
         if(beyondC >= BREAK_X * a) return false;
         double ext = (side > 0) ? r[j].high : r[j].low;
         if(side * (ext - lvl) >= -TOUCH * a) { inTest = true; hit = j; ha = a; }
        }
      if(inTest)
        {
         if(beyondC >= THRU * ha) return false;                       // closed through: broken
         if(beyondC <= -AWAY * ha)                                    // turned away: a hold
           {
            holds++;
            inTest = false;
            next = MathMax(j + 1, hit + 3);
           }
         else if(j - hit >= RACE)                                     // undecided: neither a hold nor a break
           {
            inTest = false;
            next = j + 1;
           }
        }
     }
   return true;
  }
//+------------------------------------------------------------------+
int Strength(long ageSec, int holds)
  {
   int s = 1;
   if(ageSec >= 86400)     s++;
   if(ageSec >= 7 * 86400) s++;
   s += MathMin(holds, 2);
   return MathMin(s, 5);
  }
//+------------------------------------------------------------------+
//| Picks the nearest Max_Levels per side (after merging near        |
//| duplicates and the Min strength filter).                         |
//+------------------------------------------------------------------+
void Select()
  {
   double px = Bid();
   //--- merge near-duplicates on the same side: keep the stronger (then the older)
   bool drop[];
   ArrayResize(drop, g_nLv);
   ArrayInitialize(drop, false);
   for(int a = 0; a < g_nLv; a++)
      for(int b = a + 1; b < g_nLv && !drop[a]; b++)
        {
         if(drop[b] || g_lv[a].side != g_lv[b].side) continue;
         if(MathAbs(g_lv[a].price - g_lv[b].price) >= MERGE * g_atr) continue;
         bool keepA = (g_lv[a].strength > g_lv[b].strength) || (g_lv[a].strength == g_lv[b].strength && g_lv[a].born <= g_lv[b].born);
         if(keepA) drop[b] = true;
         else      drop[a] = true;
        }
   g_nSel = 0;
   ArrayResize(g_sel, 0, 64);
   for(int side = 1; side >= -1; side -= 2)
     {
      bool used[];
      ArrayResize(used, g_nLv);
      ArrayInitialize(used, false);
      for(int shown = 0; shown < g_maxLv; shown++)
        {
         int best = -1;
         double bd = DBL_MAX;
         for(int k = 0; k < g_nLv; k++)
           {
            if(used[k] || drop[k] || g_lv[k].side != side || g_lv[k].strength < g_minStr) continue;
            double d = MathAbs(g_lv[k].price - px);
            if(d < bd) { bd = d; best = k; }
           }
         if(best < 0) break;
         used[best] = true;
         ArrayResize(g_sel, g_nSel + 1, 64);
         g_sel[g_nSel++] = best;
        }
     }
  }

//+------------------------------------------------------------------+
//| Layout and drawing                                               |
//+------------------------------------------------------------------+
double TagH(void) { return 26 * g_sc; }
double TagP(void) { return 9 * g_sc; }
string TagDetail(int k) { return AgeText((long)TimeCurrent() - (long)g_lv[k].born) + "  " + Dot() + "  " + IntegerToString(g_lv[k].holds); }
double TagW(int k)
  {
   Font(g_ms, F_SEMI, 12);
   int pw = TextW(g_ms, Fmt(g_lv[k].price, _Digits));
   Font(g_ms, F_REG, 11);
   int dw = TextW(g_ms, TagDetail(k));
   return (10 + 27 + 10) * g_sc + pw + 12 * g_sc + dw + 12 * g_sc;
  }
bool EnsureCanvas(CPix &c, bool &on, string name, int x, int y, int w, int h, bool back, string tip)
  {
   w = MathMax(1, w);
   h = MathMax(1, h);
   if(!on)
     {
      if(!c.CreateBitmapLabel(g_cid, 0, PFX + name, x, y, w, h, COLOR_FORMAT_ARGB_NORMALIZE)) return false;
      if(name == "tags") g_tgNew = true;                  // created after the panel: the panel must be re-created to stay on top
      on = true;
      ObjectSetInteger(g_cid, PFX + name, OBJPROP_BACK, back);
      ObjectSetInteger(g_cid, PFX + name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(g_cid, PFX + name, OBJPROP_HIDDEN, true);
     }
   else
     {
      if(c.W() != w || c.H() != h)
        {
         c.Resize(w, h);
         ObjectSetInteger(g_cid, PFX + name, OBJPROP_XSIZE, w);
         ObjectSetInteger(g_cid, PFX + name, OBJPROP_YSIZE, h);
        }
      ObjectSetInteger(g_cid, PFX + name, OBJPROP_XDISTANCE, x);
      ObjectSetInteger(g_cid, PFX + name, OBJPROP_YDISTANCE, y);
     }
   ObjectSetString(g_cid, PFX + name, OBJPROP_TOOLTIP, tip);
   c.Wipe();
   return true;
  }
void Drop(CPix &c, bool &on) { if(on) { c.Destroy(); on = false; } }

//--- the whole picture: layout, levels, tags, panel
void Render()
  {
   g_dirty = false;
   int W = (int)ChartGetInteger(g_cid, CHART_WIDTH_IN_PIXELS), H = (int)ChartGetInteger(g_cid, CHART_HEIGHT_IN_PIXELS, 0);
   if(W < 40 || H < 40) { g_nVis = 0; return; }
   if(g_pick >= g_nLv) g_pick = -1;
   g_light = ChartIsLight(g_cid);
   Layout(W, H);
   DrawLevels(W, H);
   DrawTags(W, H);
   if(g_tgNew && g_pnOn) Drop(g_pn, g_pnOn);             // objects draw in the order made: a new tag canvas would cover a panel moved over it
   g_tgNew = false;
   DrawPanel();
   g_vMax = ChartGetDouble(g_cid, CHART_PRICE_MAX, 0);    // the view this picture belongs to (MakeRoom may have changed it: the next tick redraws)
   g_vMin = ChartGetDouble(g_cid, CHART_PRICE_MIN, 0);
   g_vFirst = ChartGetInteger(g_cid, CHART_FIRST_VISIBLE_BAR);
   g_vW = W;
   g_vH = H;
   //--- the chart could not place a price yet (just attached, still drawing): try again shortly, for a few seconds at most
   if(g_xyFail && g_failStreak < 100) { g_failStreak++; g_dirty = true; }
   else if(!g_xyFail) g_failStreak = 0;
   ChartRedraw(g_cid);
  }

void Layout(int W, int H)
  {
   g_xyFail = false;
   g_nVis = 0;
   ArrayResize(g_vis, g_nSel);
   ArrayResize(g_ly, g_nSel);
   ArrayResize(g_ty, g_nSel);
   ArrayResize(g_tx0, g_nSel);
   ArrayResize(g_lx0, g_nSel);
   double maxW = 0;
   for(int i = 0; i < g_nSel; i++)
     {
      int k = g_sel[i], x = 0, y = 0;
      if(!ChartTimePriceToXY(g_cid, 0, g_lv[k].born, g_lv[k].price, x, y))
        {
         //--- the swing bar is older than this chart's history (a low timeframe): the height comes from the price alone, the line from the left edge
         if(!ChartTimePriceToXY(g_cid, 0, iTime(_Symbol, _Period, 0), g_lv[k].price, x, y)) { g_xyFail = true; continue; }
         x = -100000;
        }
      if(y < -2 || y > H + 2) continue;                   // off the visible price range
      if(x > W) continue;                                 // chart scrolled back: this swing comes after the visible bars
      g_vis[g_nVis] = k;
      g_ly[g_nVis] = y;
      g_ty[g_nVis] = y;
      g_lx0[g_nVis] = x;
      g_nVis++;
     }
   //--- tags: as many as the height holds (the nearest to price win), right-aligned at the right edge, pushed apart so none overlap
   ArrayResize(g_hasTag, MathMax(1, g_nVis));
   int ntag = 0;
   double h = TagH(), gap = 5 * g_sc;
   if(g_labels)
     {
      int cap = (int)MathFloor((H - 8 * g_sc + gap) / (h + gap));
      double bid = Bid();
      for(int i = 0; i < g_nVis; i++) g_hasTag[i] = (g_nVis <= cap);
      for(int n = 0; g_nVis > cap && n < cap; n++)
        {
         int best = -1;
         double bd = DBL_MAX;
         for(int i = 0; i < g_nVis; i++)
            if(!g_hasTag[i] && MathAbs(g_lv[g_vis[i]].price - bid) < bd) { bd = MathAbs(g_lv[g_vis[i]].price - bid); best = i; }
         if(best >= 0) g_hasTag[best] = true;
        }
      for(int i = 0; i < g_nVis; i++) if(g_hasTag[i]) { ntag++; maxW = MathMax(maxW, TagW(g_vis[i])); }
     }
   else
      for(int i = 0; i < g_nVis; i++) g_hasTag[i] = false;
   double right = W - 8 * g_sc;
   g_colX = (int)MathFloor(right - maxW - TagP() - 4 * g_sc);
   if(ntag > 0)
     {
      int ord[];
      ArrayResize(ord, ntag);
      int m = 0;
      for(int i = 0; i < g_nVis; i++) if(g_hasTag[i]) ord[m++] = i;
      for(int i = 1; i < ntag; i++)                         // sort by y
         for(int j = i; j > 0 && g_ly[ord[j]] < g_ly[ord[j - 1]]; j--) { int t = ord[j]; ord[j] = ord[j - 1]; ord[j - 1] = t; }
      double top = 4 * g_sc + h / 2, bot = H - 4 * g_sc - h / 2;
      for(int it = 0; it < 200; it++)
        {
         bool moved = false;
         for(int j = 1; j < ntag; j++)
           {
            double need = h + gap, d = g_ty[ord[j]] - g_ty[ord[j - 1]];
            if(d < need) { double p = (need - d) / 2; g_ty[ord[j - 1]] -= p; g_ty[ord[j]] += p; moved = true; }
           }
         for(int j = 0; j < ntag; j++) g_ty[ord[j]] = MathMax(top, MathMin(bot, g_ty[ord[j]]));
         if(!moved) break;
        }
      MakeRoom(W, maxW);
     }
   for(int i = 0; i < g_nVis; i++) g_tx0[i] = g_hasTag[i] ? right - TagW(g_vis[i]) : g_colX + TagP();   // no tag: the line stops at the tag column
  }
//--- where a level's line ends: its tag's point, the tag column (no tag), or the right edge (labels off)
double LineEnd(int i, int W) { return !g_labels ? W : g_tx0[i] - TagP(); }

//--- with the chart scrolled to the end, widen the chart shift so the tags never sit on the newest candles (restored on removal)
void MakeRoom(int W, double maxW)
  {
   if(!g_room || maxW <= 0) return;
   int x = 0, y = 0;
   if(!ChartTimePriceToXY(g_cid, 0, iTime(_Symbol, _Period, 0), Bid(), x, y)) return;
   if(x < 0 || x > W) return;                             // scrolled back: leave the chart alone
   double need = maxW + TagP() + 22 * g_sc;
   if(W - x >= need) return;
   double pct = MathMin(50.0, MathMax(10.0, 100.0 * (need + 10 * g_sc) / W));
   bool   on  = (bool)ChartGetInteger(g_cid, CHART_SHIFT);
   double cur = ChartGetDouble(g_cid, CHART_SHIFT_SIZE);
   if(on && cur >= pct - 1.0) return;                     // already wide enough (1 % slack: the terminal may round)
   if(on && g_shiftSet >= pct - 1.0 && MathAbs(cur - g_shiftSet) < 1.0) return;   // asked for already: no redraw loop
   if(!g_shiftSaved)
     {
      //--- the user's own setting, kept in a global variable too, so even a crash cannot lose it
      g_shiftSaved = true;
      g_shiftWas = on;
      g_shiftSizeWas = cur;
      GlobalVariableSet(Key("sh0"), on ? 1 : 0);
      GlobalVariableSet(Key("shs0"), cur);
      GlobalVariablesFlush();                              // to disk now: a crash must not lose the user's own shift
     }
   ChartSetInteger(g_cid, CHART_SHIFT, true);
   g_shiftSet = MathMax(cur, pct);
   if(cur < pct) ChartSetDouble(g_cid, CHART_SHIFT_SIZE, pct);
  }

//--- one horizontal row of a level: opacity a, faded in from the swing bar and out (to nothing) at xe
void Row(CPix &c, int y, double xa, double xe, uint rgb, double a, double x0, double fin, double fout)
  {
   if(y < 0 || y >= c.H() || a <= 0.002) return;
   int from = (int)MathMax(0, MathFloor(xa)), to = (int)MathMin(c.W() - 1, MathCeil(xe));
   for(int x = from; x <= to; x++)
     {
      double r = MathMin(1.0, MathMax(0.0, (x - x0) / MathMax(1.0, fin)));
      if(fout > 0) r *= MathMin(1.0, MathMax(0.0, (xe - x) / fout));
      c.Mix(x, y, rgb, a * r);
     }
  }

void DrawLevels(int W, int H)
  {
   if(!EnsureCanvas(g_bk, g_bkOn, "levels", 0, 0, W, H, true, "\n")) return;
   double s = g_sc;
   for(int i = 0; i < g_nVis; i++)
     {
      int    k = g_vis[i], st = g_lv[k].strength;
      uint   col = LineCol(g_lv[k].side);
      double y = g_ly[i], x0 = g_lx0[i];
      double tip = LineEnd(i, W);                                    // the line runs into the tag's point (or stops at the tag column)
      bool   tag = g_labels && g_hasTag[i];
      const double dim = 1.0, boost = 1.0;                         // no hover or pick emphasis on the chart (user, 18 Nov)
      double xe = tip;
      if(x0 >= tip - 2) { if(tag) LineAA(g_bk, x0, y, tip + 1, g_ty[i], col, ALPHA_LINE[st - 1] / 255.0 * dim); continue; }   // swing bar under the tags: a short link only
      if(tag && MathAbs(g_ty[i] - y) > 1)                            // tag nudged: the line bends to it in the last stretch
        {
         xe = MathMax(x0, tip - 16 * s);
         LineAA(g_bk, xe, y, tip + 1, g_ty[i], col, ALPHA_LINE[st - 1] / 255.0 * dim);
        }
      if(g_style == TLS_GLOW)
        {
         //--- soft band and glow fade to nothing before the tag, so only the crisp line meets its point
         double half = (5 + 2 * st) * s, za = ALPHA_ZONE[st - 1] / 255.0 * dim;
         for(int dy = -(int)half; dy <= (int)half; dy++)
            Row(g_bk, (int)y + dy, x0, xe - 16 * s, col, za * MathExp(-MathPow(dy / (half * 0.62), 2)), x0, 80 * s, 90 * s);
         double sg = (3 + 0.6 * st) * s, ga = (40 + 30 * st) / 255.0 * dim * boost;
         for(int dy = -(int)(3 * sg); dy <= (int)(3 * sg); dy++)
            if(dy != 0) Row(g_bk, (int)y + dy, x0, xe - 4 * s, col, MathMin(1.0, ga * 0.6 * MathExp(-0.5 * MathPow(dy / sg, 2))), x0, 60 * s, 70 * s);
         double la = ALPHA_LINE[st - 1] / 255.0 * dim;
         int    wd = (st < 3) ? 2 : (st < 4) ? 3 : 4;             // half-pixels: 1, 1.5, 2 px
         int    end = (int)MathMin(W - 1, (tag && xe == tip) ? tip + 2 : xe);
         for(int x = (int)MathMax(0, x0); x <= end; x++)
           {
            double r = 0.25 + 0.75 * MathMin(1.0, MathMax(0.0, (x - x0) / (60 * s)));
            g_bk.Mix(x, (int)y, col, la * r);
            if(wd >= 3) g_bk.Mix(x, (int)y + 1, col, la * r * (wd == 3 ? 0.5 : 1.0));
           }
        }
      else
        {
         double la = MathMin(1.0, ALPHA_LINE[st - 1] / 255.0 * dim * boost);
         int    on = (int)MathRound(((g_style == TLS_DASH) ? 6 : 2) * s), off = (int)MathRound(((g_style == TLS_DASH) ? 4 : 3) * s);
         bool   thick = (st >= 4);
         int    end = (int)MathMin(W - 1, (tag && xe == tip) ? tip + 2 : xe);
         for(int x = (int)MathMax(0, x0); x <= end; x++)
           {
            if(g_style != TLS_SOLID && x < xe - 3 * s && ((x - (int)x0) % (on + off)) >= on) continue;   // the last pixels run solid into the point
            g_bk.Mix(x, (int)y, col, la);
            if(thick) g_bk.Mix(x, (int)y + 1, col, la);
           }
        }
      //--- a small diamond marks the swing bar
      double rr = 3.2 * s;
      for(int yy = (int)(y - rr) - 1; yy <= (int)(y + rr) + 1; yy++)
         for(int xx = (int)(x0 - rr) - 1; xx <= (int)(x0 + rr) + 1; xx++)
            g_bk.Mix(xx, yy, col, 0.9 * dim * Cov((MathAbs(xx + 0.5 - x0) + MathAbs(yy + 0.5 - y) - rr) / 1.4142));
     }
   g_bk.Update(false);
  }

void DrawTags(int W, int H)
  {
   int ntag = 0;
   for(int i = 0; i < g_nVis; i++) if(g_hasTag[i]) ntag++;
   if(!g_labels || ntag == 0) { Drop(g_tg, g_tgOn); return; }
   int cw = W - g_colX;
   if(!EnsureCanvas(g_tg, g_tgOn, "tags", g_colX, 0, cw, H, false, "\n")) return;
   double s = g_sc, h = TagH(), p = TagP(), r = 7 * s, x1 = W - 8 * s - g_colX;
   for(int i = 0; i < g_nVis; i++)
     {
      if(!g_hasTag[i]) continue;
      int    k = g_vis[i], st = g_lv[k].strength;
      uint   col = SideCol(g_lv[k].side);
      double x0 = g_tx0[i] - g_colX, yc = g_ty[i];
      const double dim = 1.0;
      double out = MathMin(1.0, (120 + 25 * st) / 255.0);
      bool   picked = (k == g_pick);                               // the picked tag: its own outline turns blue-aquamarine, with a soft glow
      uint   oc = picked ? (g_light ? RGB(0, 150, 215) : RGB(64, 214, 255)) : col;
      if(picked)
        {
         double gr = 6 * s;
         for(int y = (int)(yc - h / 2 - gr) - 1; y <= (int)(yc + h / 2 + gr) + 1; y++)
            for(int x = (int)(x0 - p - gr) - 1; x <= (int)(x1 + gr) + 1; x++)
              {
               if(x < 0 || x >= cw) continue;
               double sd = SdTag(x + 0.5, y + 0.5, x0, x1, yc, h, r, p);
               sd = MathMax(sd, SdRR(x + 0.5, y + 0.5, x0 - p, yc - h / 2, x1, yc + h / 2, r));   // true distance outside the tag's box: no streaks off the point
               if(sd <= 0 || sd > gr) continue;
               g_tg.Mix(x, y, oc, (g_light ? 0.30 : 0.38) * MathExp(-sd / (1.8 * s)));
              }
         out = 1.0;
        }
      for(int y = (int)(yc - h / 2) - 1; y <= (int)(yc + h / 2) + 1; y++)
         for(int x = (int)(x0 - p) - 1; x <= (int)x1 + 1; x++)
           {
            double sd = SdTag(x + 0.5, y + 0.5, x0, x1, yc, h, r, p);
            double cv = Cov(sd);
            if(cv <= 0) continue;
            g_tg.Mix(x, y, Lerp(T.base2, T.base, (y - (yc - h / 2)) / h), 0.95 * cv);
            if(st >= 4) g_tg.Mix(x, y, col, 0.10 * cv);          // strong levels: a tinted tag
            g_tg.Mix(x, y, oc, out * (cv - Cov(sd + (picked ? 1.5 * s : 1.0))));
           }
      //--- strength meter: five rising bars
      for(int b = 0; b < 5; b++)
        {
         double bh = (4 + 2 * b) * s, bx = x0 + 10 * s + b * 6 * s, by = yc + 6 * s;
         bool   lit = b < st;
         uint   bc = lit ? Lerp(T.mute, col, 0.35 + 0.65 * (b + 1) / 5.0) : T.mute;
         FillRR(g_tg, bx, by - bh, bx + 3 * s, by, 0.8 * s, bc, (lit ? 1.0 : 0.20) * dim);
        }
      Font(g_tg, F_SEMI, 12);
      g_tg.TextOut((int)(x0 + 47 * s), (int)MathRound(yc), Fmt(g_lv[k].price, _Digits), Argb(T.fg, (st >= 3 ? 1.0 : 0.88) * dim), TA_LEFT | TA_VCENTER);
      Font(g_tg, F_REG, 11);
      g_tg.TextOut((int)(x1 - 12 * s), (int)MathRound(yc), TagDetail(k), Argb(T.mute, dim), TA_RIGHT | TA_VCENTER);
     }
   g_tg.Update(false);
  }

//--- a click on a price tag -> that level (lines themselves are not clickable)
int HitTag(int x, int y)
  {
   if(!g_labels) return -1;
   if(g_pnOn && x >= g_pnX && x < g_pnX + g_pnW && y >= g_pnY && y < g_pnY + g_pnH) return -1;
   for(int i = 0; i < g_nVis; i++)
      if(g_hasTag[i] && x >= g_tx0[i] - TagP() && MathAbs(y - g_ty[i]) <= TagH() / 2) return g_vis[i];
   return -1;
  }

//+------------------------------------------------------------------+
//| Panel                                                            |
//+------------------------------------------------------------------+
void Rows(int &above[], int &below[], double bid)
  {
   ArrayResize(above, 0);
   ArrayResize(below, 0);
   //--- nearest 3 above (shown farthest first) and nearest 3 below
   for(int pass = 0; pass < 2; pass++)
     {
      bool used[];
      ArrayResize(used, g_nSel);
      ArrayInitialize(used, false);
      for(int n = 0; n < 3; n++)
        {
         int best = -1;
         double bd = DBL_MAX;
         for(int i = 0; i < g_nSel; i++)
           {
            int k = g_sel[i];
            bool up = g_lv[k].price > bid;
            if(used[i] || (pass == 0) != up) continue;
            double d = MathAbs(g_lv[k].price - bid);
            if(d < bd) { bd = d; best = i; }
           }
         if(best < 0) break;
         used[best] = true;
         if(pass == 0) { int m = ArraySize(above); ArrayResize(above, m + 1); above[m] = g_sel[best]; }
         else          { int m = ArraySize(below); ArrayResize(below, m + 1); below[m] = g_sel[best]; }
        }
     }
   ArrayReverse(above);
  }

void Pips(CPix &c, double x, double y, int st, uint col, double w, double gap)
  {
   for(int i = 0; i < 5; i++)
     {
      bool lit = i < st;
      uint bc = lit ? Lerp(T.mute, col, 0.35 + 0.65 * (i + 1) / 5.0) : T.mute;
      double bx = x + i * (w + gap) * g_sc;
      if(lit) FillRR(c, bx, y, bx + w * g_sc, y + w * g_sc, 1.5 * g_sc, bc, 1.0);
      else    StrokeRR(c, bx, y, bx + w * g_sc, y + w * g_sc, 1.5 * g_sc, bc, 0.35);
     }
  }
double PipsW(double w, double gap) { return (5 * w + 4 * gap) * g_sc; }

void Glass(CPix &c, double x0, double y0, double x1, double y1, double r)
  {
   //--- soft shadow, then the smoked-glass body, a gold hairline edge and a lit top
   double sh = 12 * g_sc;
   for(int y = (int)(y0 - sh); y <= (int)(y1 + sh + 6 * g_sc); y++)
      for(int x = (int)(x0 - sh); x <= (int)(x1 + sh); x++)
        {
         if(y > y0 + r && y < y1 - r && x > x0 + 2 && x < x1 - 2) { x = (int)MathCeil(x1 - 2) - 1; continue; }   // under the body, clear of the rounded corners: hidden anyway
         double sd = SdRR(x + 0.5, y + 0.5, x0 + 2 * g_sc, y0 + 6 * g_sc, x1 + 2 * g_sc, y1 + 6 * g_sc, r);
         if(sd > -sh) c.Mix(x, y, 0, 0.45 * MathMax(0.0, MathMin(1.0, (sh - sd) / (2 * sh))));
        }
   GradRR(c, x0, y0, x1, y1, r, T.base2, T.base, 0.975, 0.985);
   StrokeRR(c, x0, y0, x1, y1, r, T.acc, 0.24);
   Hair(c, x0 + 22 * g_sc, x1 - 22 * g_sc, (int)y0 + 1, T.hi, 0.40);
  }

//--- panel geometry (design pixels; x g_sc on use)
#define P_W      384
#define P_PAD    24
#define P_ROW    26
#define P_NOW    34
int PanelH(int na, int nb) { return (int)MathRound((314 + P_ROW * na + P_NOW + P_ROW * nb + 16 + 46) * g_sc); }   // rows start 314 below the top; 16 gap + 46 footer

void DrawPanel()
  {
   g_lastPanel = GetTickCount();
   g_lastBid = Bid();
   HitClear();
   int W = (int)ChartGetInteger(g_cid, CHART_WIDTH_IN_PIXELS), H = (int)ChartGetInteger(g_cid, CHART_HEIGHT_IN_PIXELS, 0);
   if(W < 40 || H < 40) return;
   double bid = g_lastBid, s = g_sc;
   int above[], below[];
   Rows(above, below, bid);
   //--- a shorter chart first shows fewer rows per side (3, 2, 1); only when even one row does not fit does the panel fold.
   //--- decided on the full 3 + 3 rows, so price crossing a level never flips the panel between open and folded
   int keep = 3;
   while(keep > 1 && H < PanelH(keep, keep) + 140 * s) keep--;
   if(ArraySize(above) > keep) ArrayRemove(above, 0, ArraySize(above) - keep);   // above is listed farthest first: drop the far ones
   if(ArraySize(below) > keep) ArrayResize(below, keep);                          // below is listed nearest first
   //--- list columns: each as wide as its widest text (the panel widens rather than let two touch)
   string hd[5] = {"PRICE", "AWAY", "STRENGTH", "HOLDS", "AGE"};
   double cw[5];
   Font(g_ms, F_SEMI, 11);
   for(int j = 0; j < 5; j++) cw[j] = SpacedW(g_ms, hd[j], 1.4);
   cw[2] = MathMax(cw[2], PipsW(8, 3));
   for(int pass = 0; pass < 2; pass++)
      for(int i = 0; i < (pass == 0 ? ArraySize(above) : ArraySize(below)); i++)
        {
         int k = (pass == 0) ? above[i] : below[i];
         Font(g_ms, F_SEMI, 13);
         cw[0] = MathMax(cw[0], g_ms.TextWidth(Fmt(g_lv[k].price, _Digits)));
         Font(g_ms, F_REG, 12);
         cw[1] = MathMax(cw[1], g_ms.TextWidth(Signed(g_lv[k].price - bid, _Digits)));
         cw[3] = MathMax(cw[3], g_ms.TextWidth(IntegerToString(g_lv[k].holds)));
         cw[4] = MathMax(cw[4], g_ms.TextWidth(AgeText((long)TimeCurrent() - (long)g_lv[k].born)));
        }
   double used = cw[0] + cw[1] + cw[2] + cw[3] + cw[4];
   int pw = (int)MathRound(MathMax(P_W * s, 2 * P_PAD * s + 10 * s + used + 4 * 14 * s));
   int ph = PanelH(ArraySize(above), ArraySize(below)), M = (int)MathRound(18 * s);
   int room = g_labels ? (W - g_colX) : 0;
   g_autoFold = (H < PanelH(keep, keep) + 140 * s) || (W < P_W * s + room + 220 * s);   // fixed width here, so a price move never flips it   // a small chart keeps the strip: the panel would cover too much
   g_panelSig = PanelSig();
   if(g_icon) { g_settings = false; g_tfOpen = false; DrawIcon(W, H, bid, above, below); return; }
   if(!g_settings && (g_fold || g_autoFold)) { g_tfOpen = false; DrawStrip(W, H, bid, above, below); return; }
   if(g_settings) { ph = SettingsH(H); pw = (int)MathMax(pw, MathRound(P_W * s)); }
   int x = (int)MathRound(13 * s), y = (g_corner == TLS_TL) ? (int)MathRound(30 * s) : H - (int)MathRound(16 * s) - ph;
   y = (int)MathMax(0, y);
   if(g_undock) { x = g_ux; y = g_uy; ClampBox(x, y, pw, ph); }
   g_pnX = x; g_pnY = y; g_pnW = pw; g_pnH = ph;
   if(!EnsureCanvas(g_pn, g_pnOn, "panel", x - M, y - M, pw + 2 * M, ph + 2 * M, false, "Grip: drag to move. Double-click to fold")) return;
   double X0 = M, Y0 = M, X1 = M + pw, CX = (X0 + X1) / 2.0, L = X0 + P_PAD * s, R = X1 - P_PAD * s;
   g_hOX = X0; g_hOY = Y0;
   Glass(g_pn, X0, Y0, X1, Y0 + ph, 16 * s);
   //--- top corners: the grip (left); gear, minimize and dock (right), one size, one centre line, one pitch
   double by = Y0 + 25 * s, pitch = 30 * s, bx = X1 - 26 * s;
   DockControls(X0, Y0, X0 + 24 * s, by, bx, by);
   SqBtn(bx - pitch, by, B_MIN, false, A_MIN);
   SqBtn(bx - 2 * pitch, by, B_GEAR, g_settings, A_GEAR);
   //--- header, centred: the mark, the wordmark, then the tool's name with the timeframe chip
   int mw = (int)MathRound(34 * s * LOGO_W / LOGO_H);
   Mark(g_pn, (int)MathRound(CX - mw / 2.0), (int)(Y0 + 20 * s), mw);
   int ww = (int)MathRound(150 * s);
   Wordmark(g_pn, (int)MathRound(CX - ww / 2.0), (int)(Y0 + 66 * s), ww);
   HeaderTitle(CX, Y0 + 90 * s);
   if(g_settings)
     {
      Font(g_pn, F_REG, 11);
      g_pn.TextOut((int)CX, (int)(Y0 + 112 * s), "by Effiong Lolang", Argb(T.mute, 1), TA_CENTER | TA_TOP);
      Hair(g_pn, L, R, (int)(Y0 + 142 * s), T.acc, 0.55);
      g_dotX0 = 0; g_lsX1 = 0;                           // the theme dots and line button live on the settings page now
      DrawSettings(X0, Y0, L, R, H);
      if(g_edWhich > 0 && ObjectFind(g_cid, PFX + "edit") >= 0)   // an open edit box follows the panel (chart resized, panel re-docked)
        {
         ObjectSetInteger(g_cid, PFX + "edit", OBJPROP_XDISTANCE, (int)MathRound(g_pnX + g_edX[g_edWhich]));
         ObjectSetInteger(g_cid, PFX + "edit", OBJPROP_YDISTANCE, (int)MathRound(g_pnY + g_edY[g_edWhich]));
        }
      if(g_tfOpen) TfList();
      g_pn.Update(false);
      return;
     }
   Font(g_pn, F_REG, 11);
   g_pn.TextOut((int)CX, (int)(Y0 + 112 * s), "by Effiong Lolang", Argb(T.mute, 1), TA_CENTER | TA_TOP);
   Hair(g_pn, L, R, (int)(Y0 + 142 * s), T.acc, 0.55);
   //--- focus card: the level whose tag was clicked, else the strongest listed (nearest wins a tie)
   int focus = FocusLevel(above, below, bid);
   bool hov = (g_pick >= 0);
   double fy = Y0 + 160 * s, fh = 96 * s;
   FillRR(g_pn, X0 + 14 * s, fy, X1 - 14 * s, fy + fh, 12 * s, T.base, 0.55);
   StrokeRR(g_pn, X0 + 14 * s, fy, X1 - 14 * s, fy + fh, 12 * s, T.acc, 0.16);
   Font(g_pn, F_SEMI, 11);
   Spaced(g_pn, (int)L, (int)(fy + 16 * s), hov ? "SELECTED LEVEL" : "STRONGEST NEARBY", Argb(T.mute, 1), 1.8, TA_LEFT | TA_TOP);
   if(focus >= 0)
     {
      uint col = SideCol(g_lv[focus].side);
      Spaced(g_pn, (int)R, (int)(fy + 16 * s), g_lv[focus].side > 0 ? "RESISTANCE" : "SUPPORT", Argb(col, 1), 1.8, TA_RIGHT | TA_TOP);
      Font(g_pn, F_LIGHT, 28);
      g_pn.TextOut((int)L - (int)(1 * s), (int)(fy + 32 * s), Fmt(g_lv[focus].price, _Digits), Argb(T.fg, 1), TA_LEFT | TA_TOP);
      Pips(g_pn, R - PipsW(10, 4), fy + 46 * s, g_lv[focus].strength, col, 10, 4);
      double dist = g_lv[focus].price - bid;
      string sep = "    " + Dot() + "    ";
      string facts = AgeText((long)TimeCurrent() - (long)g_lv[focus].born) + " old" + sep + IntegerToString(g_lv[focus].holds) + (g_lv[focus].holds == 1 ? " hold" : " holds")
                     + sep + Fmt(dist, _Digits) + (dist < 0 ? " below" : " above");
      Font(g_pn, F_REG, 12);
      g_pn.TextOut((int)L, (int)(fy + 74 * s), facts, Argb(T.soft, 0.85), TA_LEFT | TA_TOP);
     }
   else
     {
      Font(g_pn, F_REG, 13);
      g_pn.TextOut((int)L, (int)(fy + 44 * s), g_built ? "No levels to show" : "Waiting for levels", Argb(T.soft, 0.85), TA_LEFT | TA_TOP);
     }
   //--- list: the spare width shared out as equal gaps between the measured columns
   double c0 = L + 10 * s, gp = MathMax(14 * s, (R - c0 - used) / 4.0);
   double c1 = c0 + cw[0] + gp, c2 = c1 + cw[1] + gp, c3 = c2 + cw[2] + gp + cw[3], c4 = R;   // c3 and c4 are right edges
   double y0 = fy + fh + 26 * s;
   uint   hc = Argb(T.acc, 0.85);
   Spaced(g_pn, (int)c0, (int)y0, "PRICE", hc, 1.4, TA_LEFT | TA_TOP);
   Spaced(g_pn, (int)c1, (int)y0, "AWAY", hc, 1.4, TA_LEFT | TA_TOP);
   Spaced(g_pn, (int)c2, (int)y0, "STRENGTH", hc, 1.4, TA_LEFT | TA_TOP);
   Spaced(g_pn, (int)c3, (int)y0, "HOLDS", hc, 1.4, TA_RIGHT | TA_TOP);
   Spaced(g_pn, (int)c4, (int)y0, "AGE", hc, 1.4, TA_RIGHT | TA_TOP);
   Hair(g_pn, L, R, (int)(y0 + 24 * s), T.fg, 0.10);
   double yy = y0 + 32 * s;
   for(int pass = 0; pass < 2; pass++)
     {
      if(pass == 1)                                        // the current price sits between the two sides
        {
         double py0 = yy + 3 * s, py1 = yy + P_NOW * s - 5 * s, pc = (py0 + py1) / 2;
         FillRR(g_pn, X0 + 14 * s, py0, X1 - 14 * s, py1, 13 * s, T.acc, 0.10);
         StrokeRR(g_pn, X0 + 14 * s, py0, X1 - 14 * s, py1, 13 * s, T.acc, 0.42);
         Font(g_pn, F_SEMI, 11);
         Spaced(g_pn, (int)c0, (int)pc, _Symbol + "  " + Dot() + "  NOW", Argb(T.hi, 1), 1.6, TA_LEFT | TA_VCENTER);
         Font(g_pn, F_SEMI, 14);
         g_pn.TextOut((int)c4, (int)pc, Fmt(bid, _Digits), Argb(T.hi, 1), TA_RIGHT | TA_VCENTER);
         yy += P_NOW * s;
        }
      int n = (pass == 0) ? ArraySize(above) : ArraySize(below);
      for(int i = 0; i < n; i++)
        {
         int    k = (pass == 0) ? above[i] : below[i];
         uint   col = SideCol(g_lv[k].side);
         bool   strong = (k == focus);
         double rc = yy + P_ROW * s / 2.0;
         if(strong)
           {
            FillRR(g_pn, X0 + 14 * s, rc - 12 * s, X1 - 14 * s, rc + 12 * s, 8 * s, col, 0.09);
            StrokeRR(g_pn, X0 + 14 * s, rc - 12 * s, X1 - 14 * s, rc + 12 * s, 8 * s, col, 0.34);
           }
         FillRR(g_pn, L - 2 * s, rc - 5 * s, L, rc + 5 * s, 1 * s, col, 0.95);
         Font(g_pn, strong ? F_SEMI : F_REG, 13);
         g_pn.TextOut((int)c0, (int)rc, Fmt(g_lv[k].price, _Digits), Argb(T.fg, 1), TA_LEFT | TA_VCENTER);
         Font(g_pn, F_REG, 12);
         g_pn.TextOut((int)c1, (int)rc, Signed(g_lv[k].price - bid, _Digits), Argb(T.soft, 0.75), TA_LEFT | TA_VCENTER);
         Pips(g_pn, c2, rc - 4 * s, g_lv[k].strength, col, 8, 3);
         g_pn.TextOut((int)c3, (int)rc, IntegerToString(g_lv[k].holds), Argb(T.soft, 0.75), TA_RIGHT | TA_VCENTER);
         g_pn.TextOut((int)c4, (int)rc, AgeText((long)TimeCurrent() - (long)g_lv[k].born), Argb(T.soft, 0.75), TA_RIGHT | TA_VCENTER);
         yy += P_ROW * s;
        }
     }
   //--- footer: legend (or the footer text) and the theme dots
   double Y1 = Y0 + ph, fc = Y1 - 23 * s;
   Hair(g_pn, L, R, (int)(Y1 - 46 * s), T.acc, 0.30);
   Font(g_pn, F_REG, 11);
   g_pn.TextOut((int)L, (int)fc, TLS_FOOT == "" ? "Older + more holds = stronger" : TLS_FOOT, Argb(TLS_FOOT == "" ? T.mute : T.acc, 1), TA_LEFT | TA_VCENTER);
   double d0 = R - 2 * 18 * s - 4 * s;
   for(int t = 0; t < 3; t++)
     {
      double dx = d0 + t * 18 * s;
      Disc(g_pn, dx, fc, 5 * s, DotColour(t), t == g_theme ? 1.0 : 0.40);
      if(t == g_theme) Disc(g_pn, dx, fc, 8.5 * s, DotColour(t), 0.75, true);
     }
   g_dotX0 = g_pnX + (d0 - X0);
   g_dotY = g_pnY + (fc - Y0);
   //--- line-style button left of the dots: a small pill holding a sample of the style in use; a click shows the next style
   double bx1 = d0 - 18 * s, bx0 = bx1 - 40 * s, by0 = fc - 9 * s, by1 = fc + 9 * s;
   FillRR(g_pn, bx0, by0, bx1, by1, 9 * s, T.acc, 0.10);
   StrokeRR(g_pn, bx0, by0, bx1, by1, 9 * s, T.acc, 0.45);
   int lx0 = (int)(bx0 + 9 * s), lx1 = (int)(bx1 - 9 * s), ly = (int)MathRound(fc);
   for(int x = lx0; x <= lx1; x++)
     {
      int k = x - lx0;
      if(g_style == TLS_DASH && (k % (int)MathMax(1, MathRound(8 * s))) >= (int)MathRound(5 * s)) continue;
      if(g_style == TLS_DOT && (k % (int)MathMax(1, MathRound(4 * s))) >= (int)MathRound(2 * s)) continue;
      if(g_style == TLS_GLOW)
         for(int dy = -3; dy <= 3; dy++) if(dy != 0) g_pn.Mix(x, ly + dy, T.hi, 0.30 * MathExp(-0.5 * dy * dy / 2.0));
      g_pn.Mix(x, ly, T.hi, 1.0);
      if(g_style == TLS_SOLID || g_style == TLS_GLOW) g_pn.Mix(x, ly + 1, T.hi, 0.45);
     }
   g_lsX0 = g_pnX + (bx0 - X0); g_lsX1 = g_pnX + (bx1 - X0);
   g_lsY0 = g_pnY + (by0 - Y0); g_lsY1 = g_pnY + (by1 - Y0);
   if(g_tfOpen) TfList();
   g_pn.Update(false);
  }

//--- folded: one slim strip with the brand and the nearest level above and below
void DrawStrip(int W, int H, double bid, int &above[], int &below[])
  {
   g_dotX0 = 0;
   g_lsX1 = 0;
   double s = g_sc, h = 46 * s;
   int na = ArraySize(above), nb = ArraySize(below);
   int lv[2];
   lv[0] = (na > 0) ? above[na - 1] : -1;                   // nearest above
   lv[1] = (nb > 0) ? below[0] : -1;                        // nearest below
   //--- measure
   int    mw = (int)MathRound(26 * s * LOGO_W / LOGO_H), ww = (int)MathRound(96 * s);
   string lab = "LEVEL STRENGTH  " + Dot() + "  " + TfName();
   Font(g_ms, F_SEMI, 11);
   double lw = SpacedW(g_ms, lab, 1.8);
   double gL = 20 * s, gR = 124 * s;                        // room for the grip (left end); gear, minimize, maximize and dock (right end)
   double head = gL + 16 * s + mw + 12 * s + MathMax((double)ww, lw);
   double part[2];
   for(int j = 0; j < 2; j++)
     {
      part[j] = 0;
      if(lv[j] < 0) continue;
      Font(g_ms, F_SEMI, 13);
      double w1 = g_ms.TextWidth(Fmt(g_lv[lv[j]].price, _Digits));
      Font(g_ms, F_REG, 12);
      double w3 = g_ms.TextWidth(Signed(g_lv[lv[j]].price - bid, _Digits));
      part[j] = 16 * s + w1 + 10 * s + PipsW(6, 2.5) + 10 * s + w3 + 22 * s;
     }
   bool   levels = (lv[0] >= 0 || lv[1] >= 0);
   double pw = head + 22 * s + (levels ? 22 * s + part[0] + part[1] : 0) + gR;
   int    room = g_labels ? (W - g_colX) : 0;
   if(pw > W - room - 30 * s) { levels = false; pw = head + 22 * s + gR; }   // too narrow: brand only
   int M = (int)MathRound(18 * s), x = (int)MathRound(13 * s);
   int y = (g_corner == TLS_TL) ? (int)MathRound(30 * s) : H - (int)MathRound(16 * s) - (int)h;
   if(g_undock) { x = g_ux; y = g_uy; ClampBox(x, y, (int)MathCeil(pw), (int)h); }
   g_pnX = x; g_pnY = y; g_pnW = (int)MathCeil(pw); g_pnH = (int)h;
   if(!EnsureCanvas(g_pn, g_pnOn, "panel", x - M, y - M, g_pnW + 2 * M, g_pnH + 2 * M, false, (g_autoFold && !g_fold) ? "Grip: drag to move" : "Grip: drag to move. Double-click to open")) return;
   double X0 = M, Y0 = M, yc = Y0 + h / 2;
   g_hOX = X0; g_hOY = Y0;
   Glass(g_pn, X0, Y0, X0 + g_pnW, Y0 + h, 12 * s);
   double bx = X0 + g_pnW - 23 * s, pitch = 30 * s;           // the four buttons share the strip's centre line and one pitch
   DockControls(X0, Y0, X0 + 15 * s, yc, bx, yc);
   SqBtn(bx - pitch, yc, B_MAX, false, A_MAX);
   SqBtn(bx - 2 * pitch, yc, B_MIN, false, A_MIN);
   SqBtn(bx - 3 * pitch, yc, B_GEAR, false, A_GEAR);
   int mh = (int)MathRound(26 * s);
   Mark(g_pn, (int)(X0 + gL + 16 * s), (int)MathRound(yc - mh / 2.0), mw);
   double tx = X0 + gL + 16 * s + mw + 12 * s;
   int wh = (int)MathRound(ww * (double)WM_H / WM_W);
   Wordmark(g_pn, (int)tx, (int)MathRound(yc - 3 * s - wh), ww);
   Font(g_pn, F_SEMI, 11);
   Spaced(g_pn, (int)tx, (int)(yc + 3 * s), lab, Argb(T.acc, 1), 1.8, TA_LEFT | TA_TOP);
   if(!levels) { g_pn.Update(false); return; }
   double xs = X0 + head + 22 * s;
   FillRR(g_pn, xs - 1 * s, Y0 + 11 * s, xs, Y0 + h - 11 * s, 0, T.acc, 0.30);
   xs += 22 * s;
   for(int j = 0; j < 2; j++)
     {
      if(lv[j] < 0) continue;
      int  k = lv[j];
      uint col = SideCol(g_lv[k].side);
      Tri(g_pn, xs + 4 * s, yc, 4 * s, j == 0, col, 1.0);
      Font(g_pn, F_SEMI, 13);
      string ps = Fmt(g_lv[k].price, _Digits);
      g_pn.TextOut((int)(xs + 16 * s), (int)yc, ps, Argb(T.fg, 1), TA_LEFT | TA_VCENTER);
      double w1 = g_pn.TextWidth(ps);
      Pips(g_pn, xs + 26 * s + w1, yc - 3 * s, g_lv[k].strength, col, 6, 2.5);
      Font(g_pn, F_REG, 12);
      g_pn.TextOut((int)(xs + 36 * s + w1 + PipsW(6, 2.5)), (int)yc, Signed(g_lv[k].price - bid, _Digits), Argb(T.soft, 0.75), TA_LEFT | TA_VCENTER);
      xs += part[j];
     }
   g_pn.Update(false);
  }
//+------------------------------------------------------------------+

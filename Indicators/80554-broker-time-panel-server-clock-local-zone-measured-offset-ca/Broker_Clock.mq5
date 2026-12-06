//+------------------------------------------------------------------+
//|                                                   Broker_Clock.mq5 |
//|                                  Copyright 2026, chimaster (MQL5) |
//|                               https://www.mql5.com/en/users/chimaster |
//+------------------------------------------------------------------+
//| The broker's server clock beside the local clock, the measured    |
//| offset between them, and how long this chart's candle has left.   |
//|                                                                   |
//| Time base: TimeTradeServer() is the terminal's calculated server   |
//| time, which advances between ticks, and it drives the broker row,  |
//| the offset row and the countdown. TimeCurrent() is the last tick's |
//| time and is read only for the ten-minute market-closed test. The   |
//| local clock is TimeLocal() and its zone is the difference          |
//| TimeLocal() - TimeGMT(), the terminal's own idea of the zone; no   |
//| other GMT offset is detected or applied.                           |
//|                                                                   |
//| Reading: the broker clock is the largest text on the panel, the    |
//| local clock next, and the offset and the countdown are the base    |
//| size. Font sizes are points and never go through CBrand::Px(),     |
//| which is a device-pixel call for offsets, widths and heights.      |
//|                                                                   |
//| Spec: Docs/WORK/SPEC_BROKER_CLOCK_2026-11-27.md section 0 to 5.    |
//+------------------------------------------------------------------+
#property copyright   "chimaster"
#property link        "https://www.mql5.com/en/users/chimaster"
#property version     "1.00"
#property description "Broker server clock, local clock with its zone, and the offset between them."
#property description "One candle countdown for the chart's own timeframe, with an optional alert before the close."
#property indicator_chart_window
#property indicator_plots 0

#include <chimaster\Common.mqh>
#include <chimaster\Brand.mqh>

//--- Panel
input group "=== Panel ==="
input ENUM_BASE_CORNER InpCorner   = CORNER_RIGHT_UPPER;  // Panel corner
input int              InpFontSize = 9;                   // Base font size in points (8-16)

//--- Alert
input group "=== Alert ==="
input int  InpAlertLeadSec = 0;     // Alert this many seconds before the chart candle closes (0 = off)
input bool InpAlertPopup   = true;  // Popup alert
input bool InpAlertPush    = false; // Push notification
input bool InpAlertEmail   = false; // Email
input bool InpAlertSound   = false; // Sound

//--- The panel's numbers at the base font: 200 x 128 logical pixels, which
//--- is 12 + 176 + 12 across and 24 header + 8 gap + 4 rows of 20 + 16 below.
#define Q72_MARGIN_X   60             // the panel's inset from the chosen side, logical px
#define Q72_MARGIN_Y   10             // and from the chosen top or bottom edge
#define Q72_BASE_FONT  9              // the base font the geometry below is measured at
#define Q72_BASE_W     200
#define Q72_BASE_BAND  24             // the header band
#define Q72_BOTTOM_PAD 16             // CM_PAD + CM_GRID under the last row
#define Q72_GROW_W     14             // panel width added per point of base font
#define Q72_GROW_ROW   2              // band and row height added per point

//--- The eight objects, in creation order: a rectangle label draws in creation
//--- order, so the body comes before the band and the labels.
#define Q72_BODY    0
#define Q72_BAND    1
#define Q72_TITLE   2
#define Q72_ALERT   3
#define Q72_BROKER  4
#define Q72_LOCAL   5
#define Q72_OFFSET  6
#define Q72_CANDLE  7
#define Q72_OBJECTS 8

//--- State
string           g_pfx      = "";                       // chimaster_q72_
string           g_name[Q72_OBJECTS];
ENUM_BASE_CORNER g_corner   = CORNER_RIGHT_UPPER;
bool             g_left     = false;                    // the chosen corner is a left one
bool             g_upper    = true;                     // and an upper one
int              g_ix       = 60;                       // the panel's inset, device px
int              g_iy       = 10;
int              g_wDev     = 200;
int              g_hDev     = 128;
int              g_base     = Q72_BASE_FONT;            // clamped InpFontSize
int              g_fBand    = 9;                        // header and alert, points
int              g_fBroker  = 11;                       // base + 2, points
int              g_fLocal   = 10;                       // base + 1, points
int              g_panelW   = Q72_BASE_W;               // logical px
int              g_panelH   = 128;
int              g_bandH    = Q72_BASE_BAND;
int              g_rowH     = 20;
int              g_lead     = 0;                        // clamped InpAlertLeadSec
datetime         g_alertBar = 0;                        // the chart bar last announced

//+------------------------------------------------------------------+
//| Helpers                                                           |
//+------------------------------------------------------------------+
int ClampInt(const int v, const int lo, const int hi)
{
   if(v < lo) return(lo);
   if(v > hi) return(hi);
   return(v);
}

//--- Seconds to whole minutes, rounded rather than truncated, so a zone or an
//--- offset that carries a stray second still prints the minute the trader
//--- reads on the clock. Truncation alone would turn +5:59:59 into +5:59.
int Mins(const long secs)
{
   long m = secs / 60;
   const long r = secs % 60;
   if(r >= 30)        m++;
   else if(r <= -30)  m--;
   return((int)m);
}

string Hhmmss(const datetime t)
{
   MqlDateTime st;
   TimeToStruct(t, st);
   return(StringFormat("%02d:%02d:%02d", st.hour, st.min, st.sec));
}

//--- The terminal's zone as the trader reads it: GMT+0, GMT+7, GMT-5,
//--- GMT+5:30.
string ZoneText(const long secs)
{
   const int  m  = Mins(secs);
   const int  am = (m < 0 ? -m : m);
   const int  h  = am / 60;
   const int  mm = am % 60;
   string     zone = "GMT" + (m < 0 ? "-" : "+");

   if(h > 0 || mm > 0)
   {
      zone += IntegerToString(h);
      if(mm > 0)
         zone += ":" + StringFormat("%02d", mm);
   }
   else
      zone += "0";
   return(zone);
}

//--- Broker minus local, to the minute: +7h 00m, -2h 30m.
string OffsetText(const long secs)
{
   const int m  = Mins(secs);
   const int am = (m < 0 ? -m : m);
   return(StringFormat("%s%dh %02dm", (m < 0 ? "-" : "+"), am / 60, am % 60));
}

//--- MM:SS under an hour, H:MM:SS above it, and 00:00 at the close second.
string Countdown(const int secs)
{
   if(secs < 3600)
      return(StringFormat("%02d:%02d", secs / 60, secs % 60));
   return(StringFormat("%d:%02d:%02d", secs / 3600, (secs % 3600) / 60, secs % 60));
}

//--- The chart's own timeframe, as the trader sees it on the chart tab.
string TfShort(const ENUM_TIMEFRAMES tf)
{
   return(StringSubstr(EnumToString(tf), 7));
}

//--- The rows are one line each and a label never clips, so the empty slot
//--- above and below a glyph line is split evenly: a point is four thirds of a
//--- pixel at 96 DPI, the terminal draws a point at the screen's DPI, and the
//--- leftover is the box minus that line.
int TextInset(const int boxH, const int fontPt)
{
   const int em = fontPt * 4 / 3;
   const int inset = (boxH - em) / 2;
   return(inset < 0 ? 0 : inset);
}

//+------------------------------------------------------------------+
//| Objects                                                           |
//+------------------------------------------------------------------+
void StyleObject(const string name)
{
   //--- ours, not the user's: never selectable, never in the object list
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_SELECTED, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   ObjectSetInteger(0, name, OBJPROP_BACK, false);
}

void CreateRect(const string name, const color fill, const color edge)
{
   if(ObjectFind(0, name) < 0)
   {
      if(!ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0)) return;
      StyleObject(name);
      ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   }
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, (long)fill);
   ObjectSetInteger(0, name, OBJPROP_BORDER_COLOR, (long)edge);
}

void CreateLabel(const string name)
{
   if(ObjectFind(0, name) >= 0) return;
   if(!ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0)) return;
   StyleObject(name);
   ObjectSetString(0, name, OBJPROP_FONT, "Segoe UI");
}

//--- Every object, in creation order. The timer repaints them; nothing here
//--- reads a price.
void CreateObjects()
{
   CreateRect(g_name[Q72_BODY], CM_BG_PANEL,  CM_BORDER);
   CreateRect(g_name[Q72_BAND], CM_BG_HEADER, CM_BG_HEADER);
   for(int i = Q72_TITLE; i < Q72_OBJECTS; i++)
      CreateLabel(g_name[i]);
}

//--- A row with nothing to say is removed, never blanked: an OBJ_LABEL told to
//--- show "" prints the terminal's default word "Label" instead (defect D2 of
//--- the Q68 legend, 2026-11-26). No state of this panel is empty today; the
//--- rule is here so a later state cannot reintroduce it.
void SetText(const int idx, const string text, const int fontPt, const color ink)
{
   const string name = g_name[idx];
   if(text == "")
   {
      if(ObjectFind(0, name) >= 0) ObjectDelete(0, name);
      return;
   }
   CreateLabel(name);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   //--- points, and the terminal already scales a point by its DPI
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, (long)fontPt);
   ObjectSetInteger(0, name, OBJPROP_COLOR, (long)ink);
}

//+------------------------------------------------------------------+
//| Geometry                                                          |
//|                                                                   |
//| Every object sits in the input corner's own frame and is placed    |
//| from its upper-left point: a rectangle label is anchored at its    |
//| upper-left corner in a right or lower corner too and grows right   |
//| and down (measured for the lower-right corner on 2026-11-15, and   |
//| the rule Experts/chimaster/One_Click_Panel.mq5 ships on). So the   |
//| horizontal distance is measured from the left edge on a left       |
//| corner and from the right edge on a right one, and the vertical    |
//| distance from the top on an upper corner and from the bottom on a  |
//| lower one. A point lx from the panel's left edge is therefore at   |
//| ix + lx on a left corner and at ix + W - lx on a right one, and a  |
//| point ly from the panel's top edge at iy + ly on an upper corner   |
//| and at iy + H - ly on a lower one.                                 |
//+------------------------------------------------------------------+
void PlaceRect(const int idx, const int lx, const int ly, const int lw, const int lh)
{
   const string name = g_name[idx];
   if(ObjectFind(0, name) < 0) return;

   ObjectSetInteger(0, name, OBJPROP_CORNER, (long)g_corner);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE,
                    g_left ? g_ix + CBrand::Px(lx) : g_ix + g_wDev - CBrand::Px(lx));
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE,
                    g_upper ? g_iy + CBrand::Px(ly) : g_iy + g_hDev - CBrand::Px(ly));
   ObjectSetInteger(0, name, OBJPROP_XSIZE, CBrand::Px(lw));
   ObjectSetInteger(0, name, OBJPROP_YSIZE, CBrand::Px(lh));
}

//--- lx is the anchor's own distance from the panel's left edge: the text's
//--- left edge for ANCHOR_LEFT_UPPER and its right edge for ANCHOR_RIGHT_UPPER.
void PlaceLabel(const int idx, const int lx, const int ly, const ENUM_ANCHOR_POINT anchor)
{
   const string name = g_name[idx];
   if(ObjectFind(0, name) < 0) return;

   ObjectSetInteger(0, name, OBJPROP_CORNER, (long)g_corner);
   ObjectSetInteger(0, name, OBJPROP_ANCHOR, (long)anchor);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE,
                    g_left ? g_ix + CBrand::Px(lx) : g_ix + g_wDev - CBrand::Px(lx));
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE,
                    g_upper ? g_iy + CBrand::Px(ly) : g_iy + g_hDev - CBrand::Px(ly));
}

void Layout()
{
   g_left  = (g_corner == CORNER_LEFT_UPPER || g_corner == CORNER_LEFT_LOWER);
   g_upper = (g_corner == CORNER_LEFT_UPPER || g_corner == CORNER_RIGHT_UPPER);

   g_ix   = CBrand::Px(Q72_MARGIN_X);
   g_iy   = CBrand::Px(Q72_MARGIN_Y);
   g_wDev = CBrand::Px(g_panelW);
   g_hDev = CBrand::Px(g_panelH);

   //--- the body first: a rectangle label draws in creation order
   PlaceRect(Q72_BODY, 0, 0, g_panelW, g_panelH);
   PlaceRect(Q72_BAND, 0, 0, g_panelW, g_bandH);

   //--- the header line and the alert state, each inset by the panel padding
   const int bandText = TextInset(g_bandH, g_fBand);
   PlaceLabel(Q72_TITLE, CM_PAD, bandText, ANCHOR_LEFT_UPPER);
   PlaceLabel(Q72_ALERT, g_panelW - CM_PAD, bandText, ANCHOR_RIGHT_UPPER);

   //--- four rows, one pitch each, below the header's gap
   const int rowTop = g_bandH + CM_GRID * 2;
   PlaceLabel(Q72_BROKER, CM_PAD, rowTop + 0 * g_rowH + TextInset(g_rowH, g_fBroker), ANCHOR_LEFT_UPPER);
   PlaceLabel(Q72_LOCAL,  CM_PAD, rowTop + 1 * g_rowH + TextInset(g_rowH, g_fLocal),  ANCHOR_LEFT_UPPER);
   PlaceLabel(Q72_OFFSET, CM_PAD, rowTop + 2 * g_rowH + TextInset(g_rowH, g_fBand),   ANCHOR_LEFT_UPPER);
   PlaceLabel(Q72_CANDLE, CM_PAD, rowTop + 3 * g_rowH + TextInset(g_rowH, g_fBand),   ANCHOR_LEFT_UPPER);
}

//+------------------------------------------------------------------+
//| The candle row                                                    |
//+------------------------------------------------------------------+
string CandleText(const datetime srv, const datetime last, const datetime bar)
{
   const string tf = TfShort(_Period);

   if(srv <= 0)  return("Waiting for the first tick");
   if(bar <= 0)  return(tf + " no data yet");

   const long rem = (long)bar + (long)PeriodSeconds(_Period) - (long)srv;
   if(rem >= 0)  return(tf + " closes in " + Countdown((int)rem));

   //--- the close has passed and the new bar has not arrived: a live market
   //--- gets there on its next tick, a closed one leaves the last tick behind
   if((long)srv - (long)last > 600) return("Market closed");
   return(tf + " closed");
}

//+------------------------------------------------------------------+
//| The four rows and the header                                      |
//+------------------------------------------------------------------+
void PaintRows(const datetime srv, const datetime local, const datetime gmt,
               const datetime last, const datetime bar)
{
   //--- the header: the product's name, and the state the alert is in
   SetText(Q72_TITLE, "Broker Clock", g_fBand, CM_TEXT_HI);
   SetText(Q72_ALERT, (g_lead > 0 ? "alert " + IntegerToString(g_lead) + "s" : "alert off"),
           g_fBand, CM_TEXT_DIM);

   //--- the broker's server clock, the largest text on the panel
   SetText(Q72_BROKER, (srv > 0 ? "Broker " + Hhmmss(srv) : "Broker --:--:--"),
           g_fBroker, CM_TEXT_HI);

   //--- the local clock and its zone: printed even when the server is missing
   SetText(Q72_LOCAL, "Local  " + Hhmmss(local) + " " + ZoneText((long)local - (long)gmt),
           g_fLocal, CM_TEXT);

   //--- broker minus local, to the minute
   SetText(Q72_OFFSET,
           (srv > 0 ? "Offset Broker " + OffsetText((long)srv - (long)local) : "Offset --"),
           g_fBand, CM_TEXT_DIM);

   //--- how long this chart's candle has left
   SetText(Q72_CANDLE, CandleText(srv, last, bar), g_fBand, CM_TEXT);
}

//+------------------------------------------------------------------+
//| Alerts: one per chart bar, and inert at the shipped lead of 0      |
//+------------------------------------------------------------------+
bool AlertChannelsOn()
{
   return(InpAlertPopup || InpAlertPush || InpAlertEmail || InpAlertSound);
}

void AlertPass(const datetime srv, const datetime bar)
{
   //--- the shipped default: nothing below this line runs while the lead is 0
   if(g_lead <= 0) return;
   if(!AlertChannelsOn()) return;
   if(srv <= 0 || bar <= 0) return;

   //--- the bar in progress when the indicator attaches, or after a timeframe
   //--- or symbol change, is recorded as already announced, so the first alert
   //--- is the next candle (spec section 4)
   if(g_alertBar == 0)
   {
      g_alertBar = bar;
      return;
   }
   if(g_alertBar == bar) return;                    // one alert per chart bar

   const long rem = (long)bar + (long)PeriodSeconds(_Period) - (long)srv;
   if(rem <= 0 || rem > (long)g_lead) return;       // only inside the lead window

   const double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   if(bid <= 0.0) return;                           // no quote, no price to print
   g_alertBar = bar;

   const int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   const string msg = "Broker Clock: " + _Symbol + " " + TfShort(_Period) +
                      " closes in " + IntegerToString((int)rem) + "s at " +
                      DoubleToString(bid, digits);

   if(InpAlertPopup) Alert(msg);
   if(InpAlertPush)  SendNotification(msg);
   if(InpAlertEmail) SendMail("Broker Clock", msg);
   if(InpAlertSound) PlaySound("alert.wav");
}

//+------------------------------------------------------------------+
//| One pass: the clocks are read once each, so the rows agree         |
//+------------------------------------------------------------------+
void Pass()
{
   const datetime srv   = TimeTradeServer();
   const datetime local = TimeLocal();
   const datetime gmt   = TimeGMT();
   const datetime last  = TimeCurrent();      // the last tick, never the clock
   const datetime bar   = iTime(_Symbol, _Period, 0);

   PaintRows(srv, local, gmt, last, bar);
   Layout();
   ChartRedraw();
   AlertPass(srv, bar);
}

//+------------------------------------------------------------------+
//| Initialisation                                                    |
//+------------------------------------------------------------------+
int OnInit()
{
   //--- a corner input is one of the four; anything else falls back to the
   //--- shipped default rather than placing the panel off the chart
   g_corner = (InpCorner == CORNER_LEFT_UPPER || InpCorner == CORNER_LEFT_LOWER ||
               InpCorner == CORNER_RIGHT_LOWER || InpCorner == CORNER_RIGHT_UPPER)
              ? InpCorner : CORNER_RIGHT_UPPER;

   g_base = ClampInt(InpFontSize, 8, 16);
   g_lead = ClampInt(InpAlertLeadSec, 0, 3600);

   //--- base sizes rise together: broker two points above the base, the local
   //--- clock one, and the header, the state, the offset and the countdown at it
   g_fBand   = g_base;
   g_fBroker = g_base + 2;
   g_fLocal  = g_base + 1;

   //--- the panel grows with the base font, so a point added here never
   //--- squeezes a row; at the shipped 9 it is 200 wide and 128 tall
   const int grow = g_base - Q72_BASE_FONT;
   g_panelW = Q72_BASE_W + grow * Q72_GROW_W;
   g_bandH  = Q72_BASE_BAND + grow * Q72_GROW_ROW;
   g_rowH   = CM_ROW + grow * Q72_GROW_ROW;
   g_panelH = g_bandH + CM_GRID * 2 + 4 * g_rowH + Q72_BOTTOM_PAD;

   g_pfx = BRAND_PREFIX + "q72_";
   const string leaf[Q72_OBJECTS] = {"body", "hdr", "title", "alert",
                                     "broker", "local", "offset", "candle"};
   for(int i = 0; i < Q72_OBJECTS; i++)
      g_name[i] = g_pfx + leaf[i];

   g_alertBar = 0;

   ObjectsDeleteAll(0, g_pfx);
   CreateObjects();
   Pass();                 // the first paint, and the attach bar is recorded
   EventSetTimer(1);
   return(INIT_SUCCEEDED);
}

void OnDeinit(const int reason)
{
   EventKillTimer();
   ObjectsDeleteAll(0, g_pfx);
   ChartRedraw();
}

//+------------------------------------------------------------------+
//| The panel runs on the timer, not on a price series                 |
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
   return(rates_total);
}

void OnTimer()
{
   Pass();
}

//--- A resized chart or a new DPI re-lays the panel out and repaints the
//--- header and its alert state (spec section 3, the panel-body row). The pass
//--- is the timer's own, so the rows agree to the second on this path too.
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
{
   if(id == CHARTEVENT_CHART_CHANGE)
      Pass();
}
//+------------------------------------------------------------------+

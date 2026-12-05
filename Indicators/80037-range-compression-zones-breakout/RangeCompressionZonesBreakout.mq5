#property copyright "© 2026 tsh_m"
#property link "https://www.mql5.com/en/users/protimetrader"
#property version "1.00"
#property description "Draws range compression zones and marks breakouts that pass a higher-timeframe high/low filter and a volume filter."
#property description "Inspired by the range compression idea in Domenico D'Errico's Accumulation/Distribution study (TASC, August 2018)."
#property description "Independent implementation, not a literal port of the published study."

#property indicator_chart_window
#property indicator_buffers 5
#property indicator_plots 5

#property indicator_label1 "RangeRatio"
#property indicator_type1 DRAW_NONE
#property indicator_label2 "Compression"
#property indicator_type2 DRAW_NONE
#property indicator_label3 "Range"
#property indicator_type3 DRAW_NONE
#property indicator_label4 "BuySignal"
#property indicator_type4 DRAW_NONE
#property indicator_label5 "SellSignal"
#property indicator_type5 DRAW_NONE

//+------------------------------------------------------------------+
//| Enumerations                                                     |
//+------------------------------------------------------------------+
enum ENUM_RC_MODE {
    RC_MODE_HIGH_LOW = 0, // High-Low Range
    RC_MODE_ATR = 1       // ATR (Wilder Smoothing)
};

enum ENUM_RC_REF_TF {
    RC_REF_H1 = PERIOD_H1, // H1
    RC_REF_D1 = PERIOD_D1, // D1
    RC_REF_W1 = PERIOD_W1  // W1
};

enum ENUM_RC_OUTCOME {
    ZONE_OPEN = 0,         // Active Compression
    ZONE_EXIT = 1,         // Unconfirmed Exit
    ZONE_BUY = 2,          // Confirmed Buy
    ZONE_SELL = 3,         // Confirmed Sell
    ZONE_BUY_REJECTED = 4, // Filtered Buy
    ZONE_SELL_REJECTED = 5 // Filtered Sell
};

enum ENUM_RC_OVERLAY_CORNER {
   OVERLAY_TOP_LEFT     = CORNER_LEFT_UPPER,  // Top Left
   OVERLAY_TOP_RIGHT    = CORNER_RIGHT_UPPER, // Top Right
   OVERLAY_BOTTOM_LEFT  = CORNER_LEFT_LOWER,  // Bottom Left
   OVERLAY_BOTTOM_RIGHT = CORNER_RIGHT_LOWER  // Bottom Right
  };

// The single active compression zone (one at a time)
struct SZone {
    bool armed;
    double high;
    double low;
    int start; // first bar of the length-bar window that defined it
    int arm;   // bar that armed (or last re-armed) the zone
    int end;   // bar where the zone ended, -1 while active
    ENUM_RC_OUTCOME outcome;
};

//+------------------------------------------------------------------+
//| Inputs                                                           |
//+------------------------------------------------------------------+
input group "Range Compression";
input int InpLength = 4;                       // Range Length / Offset
input double InpFactor = 75.0;                 // Compression Threshold (%)
input ENUM_RC_MODE InpMode = RC_MODE_HIGH_LOW; // Calculation Mode

input group "Volume Confirmation";
input double InpVolRatio = 1.0;                        // Minimum Volume Ratio
input int InpVolAvgLength = 4;                         // Volume Average Length
input int InpVolDelay = 4;                             // Volume Average Delay
input ENUM_APPLIED_VOLUME InpVolumeType = VOLUME_TICK; // Volume Source

input group "Higher-Timeframe Filter";
input bool InpUseReferenceFilter = true;         // Enable High/Low Filter
input ENUM_RC_REF_TF InpReferenceTf = RC_REF_D1; // Reference Timeframe
input int InpReferenceLookback = 12;             // Lookback Bars on Reference Timeframe

input group "Risk and Targets";
input double InpRewardRisk = 2.0; // Reward-to-Risk Ratio (1:R)

input group "Display";
input int InpDisplayBars = 1500;             // Max History Bars to Render
input color InpZoneColor = clrDodgerBlue;    // Active Zone Color
input color InpBullColor = clrSpringGreen;   // Buy Signal and Target Color
input color InpBearColor = clrCrimson;       // Sell Signal and Stop Color
input color InpRejectedColor = clrSlateGray; // Filtered Cross Color
input bool InpFillZones = true;              // Fill Zone Boxes
input bool InpShowLabels = true;             // Show Zone and Price Tags
input bool InpShowTradeLevels = true;        // Show Entry / SL / TP Lines
input int InpTradeBars = 12;                 // Trade Line Length (Bars)
input bool InpShowRejected = true;           // Show Filtered-Out Crosses
input bool InpShowReference = true;          // Show Reference High/Low Lines
input bool InpShowOverlay = true;            // Show Status Overlay
input ENUM_RC_OVERLAY_CORNER InpOverlayCorner     = OVERLAY_TOP_LEFT;  // Overlay Corner

input group "Alerts";
input bool InpAlertPopup = true;               // Pop-Up Alert on Signal
input bool InpAlertPush = false;               // Mobile Push Notification
input bool InpAlertSound = false;              // Play Sound on Signal
input string InpAlertSoundFile = "alert2.wav"; // Alert Sound File

//+------------------------------------------------------------------+
//| Globals                                                          |
//+------------------------------------------------------------------+
int g_length;
double g_factor;
ENUM_RC_MODE g_mode;
SZone g_zone;      // the single active zone
SZone g_zones[];   // finished zones, oldest first
string g_prefix;   // object name prefix for this instance
int g_lastZoneBar; // last CLOSED bar already run through the zone logic
int g_ratesTotal;  // rates_total of the current calculation
int g_volAvgLength;
int g_volDelay;
int g_refLookback;
int g_passedBuys;
int g_passedSells;
int g_rejectedSignals;
int g_lastSignalDir;       // +1 last passed buy, -1 last passed sell, 0 none
datetime g_lastSignalTime; // time of that signal bar
datetime g_lastAlertBarTime;
const int RC_PANEL_ROWS = 8; // rows in the overlay (bottom corners stack upward)

double BufRatio[];       // 0: recent-to-past range, percent
double BufCompression[]; // 1: 1 compressed, 0 not, EMPTY_VALUE unavailable
double BufRange[];       // 2: High-Low width or Wilder ATR, price units
double BufBuy[];         // 3: close of the signal bar for a passed buy, else EMPTY_VALUE
double BufSell[];        // 4: close of the signal bar for a passed sell, else EMPTY_VALUE

//+------------------------------------------------------------------+
//| Validation and math helpers                                      |
//+------------------------------------------------------------------+
// A usable buffer value (not EMPTY_VALUE, finite)
bool RC_IsValid(const double v) {
    return (v != EMPTY_VALUE && MathIsValidNumber(v));
}

//+------------------------------------------------------------------+
// Finite and positive
bool RC_ValidPrice(const double v) {
    return (MathIsValidNumber(v) && v > 0.0);
}

//+------------------------------------------------------------------+
// True range of bar i (needs i >= 1)
double RC_TrueRange(
    const double& high[],
    const double& low[],
    const double& close[],
    const int i) {
    return (MathMax(high[i], close[i - 1]) - MathMin(low[i], close[i - 1]));
}

//+------------------------------------------------------------------+
// High-Low width or Wilder ATR for bar i; EMPTY_VALUE during warmup
double RC_CalcRange(
    const int i,
    const double& high[],
    const double& low[],
    const double& close[]) {
    if (g_mode == RC_MODE_HIGH_LOW) {
        if (i < g_length - 1)
            return (EMPTY_VALUE);
        const int first = i - g_length + 1;
        return (high[ArrayMaximum(high, first, g_length)] -
                low[ArrayMinimum(low, first, g_length)]);
    }

    if (i < g_length)
        return (EMPTY_VALUE);

    if (i == g_length) {
        double sum = 0.0;
        for (int j = 1; j <= g_length; ++j)
            sum += RC_TrueRange(high, low, close, j);
        return (sum / g_length);
    }

    const double prev = BufRange[i - 1];
    if (!RC_IsValid(prev))
        return (EMPTY_VALUE);
    return ((prev * (g_length - 1) + RC_TrueRange(high, low, close, i)) / g_length);
}

//+------------------------------------------------------------------+
// Recent-to-past range in percent and the compression flag (strictly below)
void RC_CalcRatio(const int i) {
    if (i < g_length)
        return;

    const double past = BufRange[i - g_length];
    const double current = BufRange[i];
    if (!RC_IsValid(past) || past <= 0.0 || !RC_IsValid(current) || current < 0.0)
        return;

    const double ratio = 100.0 * (current / past);
    if (!MathIsValidNumber(ratio))
        return;

    BufRatio[i] = ratio;
    BufCompression[i] = (ratio < g_factor) ? 1.0 : 0.0;
}

//+------------------------------------------------------------------+
//| Strategy filters and trade levels                                |
//+------------------------------------------------------------------+
// True once the reference timeframe series is loaded
bool RC_ReferenceReady() {
    const ENUM_TIMEFRAMES tf = (ENUM_TIMEFRAMES)InpReferenceTf;
    return (Bars(_Symbol, tf) > 0 &&
            (bool)SeriesInfoInteger(_Symbol, tf, SERIES_SYNCHRONIZED));
}

//+------------------------------------------------------------------+
// Latest reference bar already completed at time asOf, -1 if none
int RC_LatestRefShift(const datetime asOf) {
    const ENUM_TIMEFRAMES tf = (ENUM_TIMEFRAMES)InpReferenceTf;
    const int k = iBarShift(_Symbol, tf, asOf - 1, false);
    if (k < 0)
        return (-1);
    const datetime t = iTime(_Symbol, tf, k);
    if (t == 0)
        return (-1);
    return ((t + PeriodSeconds(tf) <= asOf) ? k : k + 1);
}

//+------------------------------------------------------------------+
// Buy: higher reference low. Sell: lower reference high
bool RC_ReferenceConfirms(
    const bool buy,
    const datetime asOf) {
    if (!InpUseReferenceFilter)
        return (true);

    const ENUM_TIMEFRAMES tf = (ENUM_TIMEFRAMES)InpReferenceTf;
    const int latest = RC_LatestRefShift(asOf);
    if (latest < 0)
        return (false);

    const int older = latest + g_refLookback;
    const double recent = buy ? iLow(_Symbol, tf, latest) : iHigh(_Symbol, tf, latest);
    const double past = buy ? iLow(_Symbol, tf, older) : iHigh(_Symbol, tf, older);
    if (!RC_ValidPrice(recent) || !RC_ValidPrice(past))
        return (false);

    return (buy ? recent > past : recent < past);
}

//+------------------------------------------------------------------+
// Volume of bar j for the selected source
double RC_Vol(
    const int j,
    const long& tick[],
    const long& real[]) {
    return ((InpVolumeType == VOLUME_REAL) ? (double)real[j] : (double)tick[j]);
}

//+------------------------------------------------------------------+
// Recent volume sum (ending g_volDelay bars ago) vs the sum one average length earlier
bool RC_RisingVolume(
    const int i,
    const long& tick[],
    const long& real[]) {
    if (!MathIsValidNumber(InpVolRatio) || InpVolRatio < 0.0 ||
        i + 1 < g_volDelay + 2 * g_volAvgLength)
        return (false);

    const int recentEnd = i + 1 - g_volDelay;
    double recent = 0.0, past = 0.0;
    for (int j = recentEnd - g_volAvgLength; j < recentEnd; ++j) {
        const double v1 = RC_Vol(j, tick, real);
        const double v0 = RC_Vol(j - g_volAvgLength, tick, real);
        if (v1 < 0.0 || v0 < 0.0)
            return (false);
        recent += v1;
        past += v0;
    }
    return (past > 0.0 && recent > past * InpVolRatio);
}

//+------------------------------------------------------------------+
// Stop at the opposite zone edge, target at reward:risk beyond the entry
bool RC_BuildLevels(
    const bool buy,
    const double entry,
    const SZone& z,
    double& stop,
    double& target) {
    stop = NormalizeDouble(buy ? z.low : z.high, _Digits);
    const double risk = buy ? entry - stop : stop - entry;
    if (!RC_ValidPrice(stop) || !RC_ValidPrice(entry) || risk <= 0.0 ||
        !MathIsValidNumber(InpRewardRisk) || InpRewardRisk <= 0.0)
        return (false);

    target = NormalizeDouble(entry + (buy ? 1.0 : -1.0) * risk * InpRewardRisk, _Digits);
    return (RC_ValidPrice(target));
}

//+------------------------------------------------------------------+
//| Zone, signal and reference drawing                               |
//+------------------------------------------------------------------+
// Text appended to the zone tag for each outcome
string RC_OutcomeSuffix(const ENUM_RC_OUTCOME outcome) {
    switch (outcome) {
    case ZONE_BUY:
        return ("  " + ShortToString(0x25B2) + " BUY");
    case ZONE_SELL:
        return ("  " + ShortToString(0x25BC) + " SELL");
    case ZONE_BUY_REJECTED:
    case ZONE_SELL_REJECTED:
        return ("  [FILTERED]");
    default:
        break;
    }
    return ("  [COMPRESSED]");
}

//+------------------------------------------------------------------+
// Zone colour for each outcome
color RC_OutcomeColor(const ENUM_RC_OUTCOME outcome) {
    switch (outcome) {
    case ZONE_BUY:
        return (InpBullColor);
    case ZONE_SELL:
        return (InpBearColor);
    case ZONE_BUY_REJECTED:
    case ZONE_SELL_REJECTED:
        return (InpRejectedColor);
    default:
        break;
    }
    return (InpZoneColor);
}

//+------------------------------------------------------------------+
// Zone tag: mode, ratio at the arming bar, threshold, outcome
string RC_ZoneLabel(const SZone& z) {
    const string mode = (g_mode == RC_MODE_ATR) ? "ATR" : "HL";
    if (z.arm < 0 || !RC_IsValid(BufRatio[z.arm]))
        return ("RC " + mode + RC_OutcomeSuffix(z.outcome));
    return (StringFormat("RC %s %.1f%% (<%.0f%%)", mode, BufRatio[z.arm], g_factor) +
            RC_OutcomeSuffix(z.outcome));
}

//+------------------------------------------------------------------+
// Delete a zone box and its label
void RC_DeleteZoneObjects(const string name) {
    ObjectDelete(0, name);
    ObjectDelete(0, name + "_T");
}

//+------------------------------------------------------------------+
// Delete every object created by this instance
void RC_DeleteObjects() {
    ObjectsDeleteAll(0, g_prefix);
}

//+------------------------------------------------------------------+
// Create or move a zone box and its label
void RC_DrawZone(
    const SZone& z,
    const string name,
    const datetime t1,
    const datetime t2,
    const color clr,
    const bool isActive = false) {
    if (ObjectFind(0, name) < 0) {
        ObjectCreate(0, name, OBJ_RECTANGLE, 0, t1, z.high, t2, z.low);
        ObjectSetInteger(0, name, OBJPROP_BACK, true);
        ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
        ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
    }

    ObjectMove(0, name, 0, t1, z.high);
    ObjectMove(0, name, 1, t2, z.low);
    ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
    ObjectSetInteger(0, name, OBJPROP_FILL, InpFillZones);
    ObjectSetInteger(0, name, OBJPROP_STYLE, isActive ? STYLE_DASH : STYLE_SOLID);
    ObjectSetInteger(0, name, OBJPROP_WIDTH, isActive ? 2 : 1);

    if (!InpShowLabels)
        return;

    const string label = name + "_T";
    if (ObjectFind(0, label) < 0) {
        ObjectCreate(0, label, OBJ_TEXT, 0, t1, z.high);
        ObjectSetInteger(0, label, OBJPROP_FONTSIZE, 8);
        ObjectSetInteger(0, label, OBJPROP_ANCHOR, ANCHOR_LEFT_LOWER);
        ObjectSetInteger(0, label, OBJPROP_SELECTABLE, false);
        ObjectSetInteger(0, label, OBJPROP_HIDDEN, true);
    }

    ObjectMove(0, label, 0, t1, z.high);
    ObjectSetInteger(0, label, OBJPROP_COLOR, clr);
    ObjectSetString(0, label, OBJPROP_TEXT, RC_ZoneLabel(z));
}

//+------------------------------------------------------------------+
// Draw the active zone up to the live bar
void RC_DrawActive(
    const datetime& time[],
    const int rates_total) {
    const string name = g_prefix + "ACTIVE";
    if (!g_zone.armed) {
        RC_DeleteZoneObjects(name);
        return;
    }
    RC_DrawZone(g_zone, name, time[g_zone.start], time[rates_total - 1], InpZoneColor, true);
}

//+------------------------------------------------------------------+
// Arrow marker on a bar
void RC_DrawArrow(
    const string name,
    const datetime t,
    const double price,
    const int code,
    const color clr,
    const ENUM_ARROW_ANCHOR anchor,
    const int width = 2) {
    if (ObjectFind(0, name) < 0)
        ObjectCreate(0, name, OBJ_ARROW, 0, t, price);

    ObjectSetInteger(0, name, OBJPROP_ARROWCODE, code);
    ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
    ObjectSetInteger(0, name, OBJPROP_ANCHOR, anchor);
    ObjectSetInteger(0, name, OBJPROP_WIDTH, width);
    ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
    ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
}

//+------------------------------------------------------------------+
// Short horizontal segment (entry, SL, TP)
void RC_DrawLevel(
    const string name,
    const datetime t1,
    const datetime t2,
    const double price,
    const color clr,
    const ENUM_LINE_STYLE style,
    const int width = 1) {
    if (ObjectFind(0, name) < 0)
        ObjectCreate(0, name, OBJ_TREND, 0, t1, price, t2, price);

    ObjectMove(0, name, 0, t1, price);
    ObjectMove(0, name, 1, t2, price);
    ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
    ObjectSetInteger(0, name, OBJPROP_STYLE, style);
    ObjectSetInteger(0, name, OBJPROP_WIDTH, width);
    ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
    ObjectSetInteger(0, name, OBJPROP_BACK, true);
    ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
    ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
}

//+------------------------------------------------------------------+
// Price tag at the end of a level segment
void RC_DrawLevelTag(
    const string name,
    const datetime t,
    const double price,
    const string text,
    const color clr) {
    if (!InpShowLabels)
        return;

    if (ObjectFind(0, name) < 0) {
        ObjectCreate(0, name, OBJ_TEXT, 0, t, price);
        ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 7);
        ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT_LOWER);
        ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
        ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
    }

    ObjectMove(0, name, 0, t, price);
    ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
    ObjectSetString(0, name, OBJPROP_TEXT, text);
}

//+------------------------------------------------------------------+
// Signal arrow and trade levels, or a cross for a filtered signal
void RC_DrawSignal(
    const int i,
    const datetime& time[],
    const double& high[],
    const double& low[],
    const bool buy,
    const bool passed,
    const double entry,
    const double stop,
    const double target) {
    if (i < g_ratesTotal - InpDisplayBars)
        return;

    const string key = g_prefix + "S" + IntegerToString((long)time[i]);

    if (!passed) {
        if (!InpShowRejected)
            return;
        const double pad = MathMax(_Point * 15, (high[i] - low[i]) * 0.15);
        RC_DrawArrow(key, time[i], buy ? low[i] - pad : high[i] + pad,
                     251, InpRejectedColor, buy ? ANCHOR_TOP : ANCHOR_BOTTOM, 1);
        return;
    }

    const double arrowPad = MathMax(_Point * 25, (high[i] - low[i]) * 0.25);
    const double arrowPrice = buy ? low[i] - arrowPad : high[i] + arrowPad;

    RC_DrawArrow(key,
                 time[i],
                 arrowPrice,
                 buy ? 233 : 234,
                 buy ? InpBullColor : InpBearColor,
                 buy ? ANCHOR_TOP : ANCHOR_BOTTOM, 3);

    if (!InpShowTradeLevels)
        return;

    const datetime t1 = time[i + 1];
    const datetime t2 = t1 + (datetime)(MathMax(1, InpTradeBars) * PeriodSeconds());

    RC_DrawLevel(key + "_E", t1, t2, entry, InpZoneColor, STYLE_DOT, 1);
    RC_DrawLevel(key + "_SL", t1, t2, stop, InpBearColor, STYLE_SOLID, 2);
    RC_DrawLevel(key + "_TP", t1, t2, target, InpBullColor, STYLE_SOLID, 2);

    RC_DrawLevelTag(key + "_ET", t2, entry, " E " + DoubleToString(entry, _Digits), InpZoneColor);
    RC_DrawLevelTag(key + "_SLT", t2, stop, " SL " + DoubleToString(stop, _Digits), InpBearColor);
    RC_DrawLevelTag(key + "_TPT", t2, target,
                    StringFormat(" TP (1:%.1f) ", InpRewardRisk) + DoubleToString(target, _Digits),
                    InpBullColor);
}

//+------------------------------------------------------------------+
// One reference high/low line with its tag
void RC_DrawRefLine(
    const string suffix,
    const int shift,
    const int index,
    const bool isHigh,
    const datetime tLast) {
    const ENUM_TIMEFRAMES tf = (ENUM_TIMEFRAMES)InpReferenceTf;
    const string name = g_prefix + "REF_" + suffix;
    const string label = name + "_T";
    const double price = isHigh ? iHigh(_Symbol, tf, shift) : iLow(_Symbol, tf, shift);

    if (!RC_ValidPrice(price)) {
        RC_DeleteZoneObjects(name);
        return;
    }

    const color clr = isHigh ? InpBearColor : InpBullColor;
    if (ObjectFind(0, name) < 0) {
        ObjectCreate(0, name, OBJ_HLINE, 0, 0, price);
        ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
        ObjectSetInteger(0, name, OBJPROP_BACK, true);
        ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
        ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
    }

    ObjectSetDouble(0, name, OBJPROP_PRICE, price);
    ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
    ObjectSetInteger(0, name, OBJPROP_STYLE, index == 0 ? STYLE_SOLID : STYLE_DOT);

    if (!InpShowLabels) {
        ObjectDelete(0, label);
        return;
    }

    if (ObjectFind(0, label) < 0) {
        ObjectCreate(0, label, OBJ_TEXT, 0, tLast, price);
        ObjectSetInteger(0, label, OBJPROP_FONTSIZE, 8);
        ObjectSetInteger(0, label, OBJPROP_ANCHOR, ANCHOR_RIGHT_LOWER);
        ObjectSetInteger(0, label, OBJPROP_SELECTABLE, false);
        ObjectSetInteger(0, label, OBJPROP_HIDDEN, true);
    }

    ObjectMove(0, label, 0, tLast, price);
    ObjectSetInteger(0, label, OBJPROP_COLOR, clr);
    ObjectSetString(0, label, OBJPROP_TEXT,
                    StringSubstr(EnumToString(tf), 7) + (isHigh ? " High [" : " Low [") +
                        IntegerToString(index) + "] " + DoubleToString(price, _Digits) + "  ");
}

//+------------------------------------------------------------------+
// Latest and lookback reference highs and lows as of now
void RC_DrawReference(
    const datetime& time[],
    const int rates_total) {
    if (!InpShowReference || !InpUseReferenceFilter)
        return;

    const int latest = RC_LatestRefShift(TimeCurrent());
    if (latest < 0)
        return;

    const int older = latest + g_refLookback;
    RC_DrawRefLine("LL", latest, 0, false, time[rates_total - 1]);
    RC_DrawRefLine("LH", latest, 0, true, time[rates_total - 1]);
    RC_DrawRefLine("OL", older, g_refLookback, false, time[rates_total - 1]);
    RC_DrawRefLine("OH", older, g_refLookback, true, time[rates_total - 1]);
}

//+------------------------------------------------------------------+
//| Status overlay                                                   |
//+------------------------------------------------------------------+
// One text row of the overlay; row 0 is the top row for every corner
void RC_PutLabel(
    const string name,
    const int row,
    const string text,
    const color clr) {
    const string obj = g_prefix + "P_" + name;
    const bool right = (InpOverlayCorner == OVERLAY_TOP_RIGHT ||
                        InpOverlayCorner == OVERLAY_BOTTOM_RIGHT);
    const bool bottom = (InpOverlayCorner == OVERLAY_BOTTOM_LEFT ||
                         InpOverlayCorner == OVERLAY_BOTTOM_RIGHT);

    if (ObjectFind(0, obj) < 0) {
        ObjectCreate(0, obj, OBJ_LABEL, 0, 0, 0);
        ObjectSetInteger(0, obj, OBJPROP_SELECTABLE, false);
        ObjectSetInteger(0, obj, OBJPROP_HIDDEN, true);
        ObjectSetString(0, obj, OBJPROP_FONT, "Consolas");
        ObjectSetInteger(0, obj, OBJPROP_FONTSIZE, 9);
    }

    ENUM_ANCHOR_POINT anchor = ANCHOR_LEFT_UPPER;
    if (right && bottom)
        anchor = ANCHOR_RIGHT_LOWER;
    else if (right)
        anchor = ANCHOR_RIGHT_UPPER;
    else if (bottom)
        anchor = ANCHOR_LEFT_LOWER;

    const int rowH = 16;
    const int y = 12 + (bottom ? (RC_PANEL_ROWS - 1 - row) : row) * rowH;

    ObjectSetInteger(0, obj, OBJPROP_CORNER, (ENUM_BASE_CORNER)InpOverlayCorner);
    ObjectSetInteger(0, obj, OBJPROP_ANCHOR, anchor);
    ObjectSetInteger(0, obj, OBJPROP_XDISTANCE, 12);
    ObjectSetInteger(0, obj, OBJPROP_YDISTANCE, y);
    ObjectSetInteger(0, obj, OBJPROP_COLOR, clr);
    ObjectSetString(0, obj, OBJPROP_TEXT, text);
}

//+------------------------------------------------------------------+
// Status overlay: settings, live compression state, zone, filters, signals
void RC_DrawOverlay(
    const int rates_total,
    const long& tick[],
    const long& real[]) {
    if (!InpShowOverlay) {
        ObjectsDeleteAll(0, g_prefix + "P_");
        return;
    }

    const int last = rates_total - 2; // last closed bar
    const string tfName = StringSubstr(EnumToString((ENUM_TIMEFRAMES)InpReferenceTf), 7);

    // Rows 0-1: title and settings
    RC_PutLabel("title", 0, "Range Compression Zones Breakout", clrWhite);
    RC_PutLabel("mode", 1,
                StringFormat("Mode: %s  Len %d  Thr <%.0f%%",
                             g_mode == RC_MODE_ATR ? "ATR" : "High-Low", g_length, g_factor),
                clrSilver);

    // Row 2: compression state of the last closed bar
    const bool haveRatio = (last >= 0 && RC_IsValid(BufRatio[last]));
    const bool squeezed = haveRatio && BufRatio[last] < g_factor;
    RC_PutLabel("ratio", 2,
                haveRatio ? StringFormat("Ratio: %.1f%%  %s", BufRatio[last],
                                         squeezed ? "COMPRESSED" : "normal")
                          : "Ratio: -",
                squeezed ? InpZoneColor : clrSilver);

    // Row 3: active zone
    RC_PutLabel("zone", 3,
                g_zone.armed ? "Zone:  ARMED  " + DoubleToString(g_zone.low, _Digits) +
                                   " - " + DoubleToString(g_zone.high, _Digits)
                             : "Zone:  none",
                g_zone.armed ? InpZoneColor : clrSilver);

    // Row 4: reference filter as of now
    if (InpUseReferenceFilter) {
        const bool buyOk = RC_ReferenceConfirms(true, TimeCurrent());
        const bool sellOk = RC_ReferenceConfirms(false, TimeCurrent());
        RC_PutLabel("ref", 4,
                    StringFormat("Ref %s [%d]: buy %s / sell %s", tfName, g_refLookback,
                                 buyOk ? "ok" : "no", sellOk ? "ok" : "no"),
                    buyOk ? InpBullColor : (sellOk ? InpBearColor : clrSilver));
    } else
        RC_PutLabel("ref", 4, "Ref filter: off", clrSilver);

    // Row 5: volume filter on the last closed bar
    const bool volOk = (last >= 0) && RC_RisingVolume(last, tick, real);
    RC_PutLabel("vol", 5,
                StringFormat("Volume: %s (min %.1fx)", volOk ? "rising" : "not rising", InpVolRatio),
                volOk ? InpBullColor : clrSilver);

    // Rows 6-7: signal counts and the latest signal
    RC_PutLabel("count", 6,
                StringFormat("Signals: %d buy / %d sell / %d filtered",
                             g_passedBuys, g_passedSells, g_rejectedSignals),
                clrSilver);
    if (g_lastSignalDir == 0)
        RC_PutLabel("last", 7, "Last:  none", clrSilver);
    else
        RC_PutLabel("last", 7,
                    StringFormat("Last:  %s  %s", g_lastSignalDir > 0 ? "BUY" : "SELL",
                                 TimeToString(g_lastSignalTime, TIME_DATE | TIME_MINUTES)),
                    g_lastSignalDir > 0 ? InpBullColor : InpBearColor);
}

//+------------------------------------------------------------------+
//| Alerts                                                           |
//+------------------------------------------------------------------+
// One alert per signal bar; history before start-up never alerts
void RC_NotifySignal(
    const bool buy,
    const datetime barTime,
    const double entry,
    const double stop,
    const double target) {
    if (barTime <= g_lastAlertBarTime)
        return;

    g_lastAlertBarTime = barTime;

    const string dir = buy ? "BUY" : "SELL";
    const string msg =
        StringFormat("RangeCompressionZonesBreakout [%s %s] %s | Entry: %s | SL: %s | TP: %s",
                     _Symbol, StringSubstr(EnumToString(Period()), 7), dir,
                     DoubleToString(entry, _Digits),
                     DoubleToString(stop, _Digits),
                     DoubleToString(target, _Digits));

    if (InpAlertPopup)
        Alert(msg);

    if (InpAlertPush)
        SendNotification(msg);

    if (InpAlertSound && InpAlertSoundFile != "")
        PlaySound(InpAlertSoundFile);
}

//+------------------------------------------------------------------+
//| Zone setup and bar processing                                    |
//+------------------------------------------------------------------+
// Clear the active zone
void RC_ResetZone() {
    g_zone.armed = false;
    g_zone.high = 0.0;
    g_zone.low = 0.0;
    g_zone.start = -1;
    g_zone.arm = -1;
    g_zone.end = -1;
    g_zone.outcome = ZONE_OPEN;
}

//+------------------------------------------------------------------+
// Store the active zone, draw its final box, clear it
void RC_FinishZone(
    const int i,
    const datetime& time[],
    const ENUM_RC_OUTCOME outcome) {
    g_zone.end = i;
    g_zone.outcome = outcome;
    const int n = ArraySize(g_zones);
    ArrayResize(g_zones, n + 1);
    g_zones[n] = g_zone;

    RC_DeleteZoneObjects(g_prefix + "ACTIVE");
    if (i >= g_ratesTotal - InpDisplayBars)
        RC_DrawZone(g_zone, g_prefix + "Z" + IntegerToString((long)time[g_zone.start]),
                    time[g_zone.start], time[i], RC_OutcomeColor(outcome), false);
    RC_ResetZone();
}

//+------------------------------------------------------------------+
// Full restart: zone history, active zone, counters and objects
void RC_ResetState() {
    ArrayResize(g_zones, 0);
    RC_ResetZone();
    g_lastZoneBar = -1;
    g_passedBuys = 0;
    g_passedSells = 0;
    g_rejectedSignals = 0;
    g_lastSignalDir = 0;
    g_lastSignalTime = 0;
    RC_DeleteObjects();
}

//+------------------------------------------------------------------+
// Invalidate or arm the zone on a closed bar
void RC_UpdateSetup(
    const int i,
    const double& high[],
    const double& low[],
    const double& close[],
    const datetime& time[]) {
    if (g_zone.armed && (close[i] > g_zone.high || close[i] < g_zone.low))
        RC_FinishZone(i, time, ZONE_EXIT);

    if (i + 1 < g_length || BufCompression[i] != 1.0)
        return;

    const int first = i + 1 - g_length;
    const double zoneHigh = high[ArrayMaximum(high, first, g_length)];
    const double zoneLow = low[ArrayMinimum(low, first, g_length)];

    if (RC_ValidPrice(zoneHigh) && RC_ValidPrice(zoneLow) && zoneHigh > zoneLow) {
        g_zone.armed = true;
        g_zone.high = zoneHigh;
        g_zone.low = zoneLow;
        g_zone.start = first;
        g_zone.arm = i;
    }
}

//+------------------------------------------------------------------+
// Cross check, filters and signal for one closed bar.
// The zone is consumed even when a filter rejects the cross. A passed
// signal returns without re-arming on that bar. Entry is the next bar's open.
void RC_ProcessBar(
    const int i,
    const datetime& time[],
    const double& open[],
    const double& high[],
    const double& low[],
    const double& close[],
    const long& tick[],
    const long& real[]) {
    if (g_zone.armed && i > 0) {
        const bool buy = close[i - 1] <= g_zone.high && close[i] > g_zone.high;
        const bool sell = close[i - 1] >= g_zone.low && close[i] < g_zone.low;

        if (buy || sell) {
            const SZone zone = g_zone;
            const double entry = open[i + 1];
            double stop = 0.0, target = 0.0;

            const bool passed = RC_ReferenceConfirms(buy, time[i] + PeriodSeconds()) &&
                                RC_RisingVolume(i, tick, real) &&
                                RC_BuildLevels(buy, entry, zone, stop, target);

            RC_FinishZone(i, time, passed ? (buy ? ZONE_BUY : ZONE_SELL) : (buy ? ZONE_BUY_REJECTED : ZONE_SELL_REJECTED));
            RC_DrawSignal(i, time, high, low, buy, passed, entry, stop, target);

            if (passed) {
                if (buy) {
                    BufBuy[i] = close[i];
                    g_passedBuys++;
                } else {
                    BufSell[i] = close[i];
                    g_passedSells++;
                }

                g_lastSignalDir = buy ? 1 : -1;
                g_lastSignalTime = time[i];
                RC_NotifySignal(buy, time[i], entry, stop, target);
                return;
            }
            g_rejectedSignals++;
        }
    }

    RC_UpdateSetup(i, high, low, close, time);
}

//+------------------------------------------------------------------+
//| Indicator lifecycle                                              |
//+------------------------------------------------------------------+
int OnInit() {
    g_length = (int)MathMax(1, MathMin(10000, InpLength));
    g_factor = MathMax(0.0, MathMin(1000.0, InpFactor));
    g_mode = InpMode;
    g_volAvgLength = (int)MathMax(1, MathMin(10000, InpVolAvgLength));
    g_volDelay = (int)MathMax(0, MathMin(10000, InpVolDelay));
    g_refLookback = (int)MathMax(1, MathMin(10000, InpReferenceLookback));
    g_prefix = StringFormat("RCZB_%s_%d_%d_", _Symbol, (int)Period(), g_length);
    g_ratesTotal = 0;
    g_lastAlertBarTime = 0;
    RC_ResetState();

    SetIndexBuffer(0, BufRatio, INDICATOR_DATA);
    SetIndexBuffer(1, BufCompression, INDICATOR_DATA);
    SetIndexBuffer(2, BufRange, INDICATOR_DATA);
    SetIndexBuffer(3, BufBuy, INDICATOR_DATA);
    SetIndexBuffer(4, BufSell, INDICATOR_DATA);

    for (int p = 0; p < 5; ++p)
        PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);

    IndicatorSetString(INDICATOR_SHORTNAME, "RangeCompressionZonesBreakout");
    return (INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
// Remove this instance's objects
void OnDeinit(const int reason) {
    RC_DeleteObjects();
}

//+------------------------------------------------------------------+
// Buffers, closed-bar zone logic, drawing
int OnCalculate(
    const int rates_total,
    const int prev_calculated,
    const datetime& time[],
    const double& open[],
    const double& high[],
    const double& low[],
    const double& close[],
    const long& tick_volume[],
    const long& volume[],
    const int& spread[]) {
    if (rates_total < 1)
        return (0);

    // Returning 0 makes the terminal call again once the reference series is loaded
    if (InpUseReferenceFilter && !RC_ReferenceReady())
        return (0);

    g_ratesTotal = rates_total;

    // History never alerts: only signals on bars that close after start-up do
    if (g_lastAlertBarTime == 0 && rates_total >= 2)
        g_lastAlertBarTime = time[rates_total - 2];

    // Revisit the live bar; full recalculation on first run or history change
    const bool reset = (prev_calculated <= 0 || prev_calculated > rates_total);
    const int start = reset ? 0 : MathMax(0, prev_calculated - 1);
    if (reset)
        RC_ResetState();

    for (int i = start; i < rates_total; ++i) {
        BufRatio[i] = EMPTY_VALUE;
        BufCompression[i] = EMPTY_VALUE;
        BufBuy[i] = EMPTY_VALUE;
        BufSell[i] = EMPTY_VALUE;
        BufRange[i] = RC_CalcRange(i, high, low, close);
        RC_CalcRatio(i);
    }

    // Zone and signal logic runs on CLOSED bars only; the last bar is still forming
    for (int i = g_lastZoneBar + 1; i <= rates_total - 2; ++i) {
        RC_ProcessBar(i, time, open, high, low, close, tick_volume, volume);
        g_lastZoneBar = i;
    }

    RC_DrawActive(time, rates_total);
    RC_DrawReference(time, rates_total);
    RC_DrawOverlay(rates_total, tick_volume, volume);
    ChartRedraw(0);

    return (rates_total);
}
//+------------------------------------------------------------------+

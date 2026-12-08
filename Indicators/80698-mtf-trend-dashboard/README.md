# MTF Trend Dashboard

- **Catégorie** : Indicators
- **Auteur** : [Deepak](https://www.mql5.com/en/users/deepak89kumar)
- **Publié** : 2026-12-07T15:38Z
- **Mis à jour** : 2026-12-07T15:54Z
- **Source** : https://www.mql5.com/en/code/80698
- **Fichiers** : `MTF_Trend_Dashboard_Trend.mq5`

> MTF Trend Dashboard is a lightweight multi-timeframe trend scanner for MetaTrader 5 that displays market direction across six key timeframes (M5, M15, M30, H1, H4, and D1) in one compact on-chart table. For each timeframe, the dashboard evaluates three trend factors: Fast/Slow EMA alignment (UP / DOWN) Current price position vs. Slow EMA (ABOVE / BELOW) RSI momentum value (bullish at 55+, bearish at 45-) These three factors combine into an individual timeframe signal (BUY, SELL, or FLAT) and an aggregated Overall Bias (STRONG BUY, BUY, MIXED, SELL, or STRONG SELL) at the bottom of the panel. Built with lightweight, handle-free calculations and zero chart buffers, it updates automatically on incoming ticks and via an internal timer. Fully customizable corner anchoring, X/Y offsets, font size, and color scheme.

## Description

### [MTF Trend Dashboard](https://c.mql5.com/18/563/9e12f854-3150-4b8d-b935-9e5c95931c5e__1.png "https://c.mql5.com/18/563/9e12f854-3150-4b8d-b935-9e5c95931c5e__1.png")

**MTF Trend Dashboard** is a lightweight multi-timeframe trend scanner for MetaTrader 5 that displays market direction across six key timeframes (**M5, M15, M30, H1, H4, and D1**) in a single compact on-chart table.

By combining **EMA trend alignment**, **price position relative to the slow EMA**, and **RSI momentum**, the indicator evaluates each timeframe individually and calculates an aggregated **Overall Market Bias** ( STRONG BUY , BUY , MIXED , SELL , or STRONG SELL ) so you can gauge higher- and lower-timeframe confluence at a glance without switching charts.

### Key Features

* **6-Timeframe Confluence Table:** Tracks **M5, M15, M30, H1, H4, and D1** simultaneously on your current chart.
* **Three-Factor Trend Scoring:** Evaluates Fast/Slow EMA direction, current close vs. Slow EMA, and RSI momentum for every timeframe.
* **Overall Trend Summary:** Combines signals from all six timeframes into a clear actionable bias ( STRONG BUY to STRONG SELL ).
* **Lightweight & Handle-Free Calculation:** Computes EMAs and Wilder's RSI directly from bar close history ( iClose ) without creating multiple heavy multi-timeframe indicator handles or using chart buffers.
* **Dual-Mode Refresh:** Updates every **2 seconds** during active market ticks and every **5 seconds** via an internal timer so values stay current even during slow sessions.
* **Fully Customizable Layout:** Configure chart corner anchoring, X/Y pixel offsets, font size, and bullish/bearish/neutral color schemes.

### Dashboard Columns Explained

| **Column** | **Description** |
| --- | --- |
| **TF** | Timeframe being analyzed ( M5 , M15 , M30 , H1 , H4 , D1 ). |
| **EMA** | Displays **UP**  (bullish) when Fast EMA is above Slow EMA, and **DOWN**  (bearish) when Fast EMA is below or equal to Slow EMA. |
| **Price** | Displays **ABOVE**  when the current close price is above the Slow EMA, and **BELOW**  when it is below or equal to the Slow EMA. |
| **RSI** | Displays the rounded RSI value — colored bullish at **55 or above**, bearish at **45 or below**, and neutral between **46 and 54**. |
| **Trend** | Net signal for that specific timeframe (**BUY** , **SELL** , or **FLAT** ) based on the 3-factor score. |

### How the Scoring Logic Works

#### 1. Per-Timeframe Signal ( BUY / SELL / FLAT )

Each timeframe is scored from **-3 to +3** using three criteria:

* **EMA Direction:** +1 if Fast EMA > Slow EMA , otherwise -1
* **Price vs. Slow EMA:** +1 if Close > Slow EMA , otherwise -1
* **RSI Momentum:** +1 if RSI >= 55 , -1 if RSI <= 45 , and 0 if between 46 and 54

Based on the combined score for that timeframe:

* **Score +2 or +3:** **BUY**  (adds +1 to the overall dashboard score)
* **Score -2 or -3:** **SELL**  (subtracts 1 from the overall dashboard score)
* **Score -1 to +1:** **FLAT**  ( 0 impact on the overall dashboard score)

#### 2. Overall Summary ( -6 to +6 )

The signals from all six timeframes are summed to produce the bottom summary row:

* **+4 to +6:** OVERALL: STRONG BUY
* **+2 to +3:** OVERALL: BUY
* **-1 to +1:** OVERALL: MIXED
* **-2 to -3:** OVERALL: SELL
* **-4 to -6:** OVERALL: STRONG SELL

### Input Parameters

* **FastEMA** *(default: 20 )* — Period for the fast Exponential Moving Average.
* **SlowEMA** *(default: 50 )* — Period for the slow Exponential Moving Average.
* **RsiPeriod** *(default: 14 )* — Period for the Relative Strength Index (Wilder's smoothing).
* **Corner** *(default: CORNER\_RIGHT\_UPPER )* — Chart corner where the dashboard is anchored.
* **XOffset** *(default: 10 )* — Horizontal distance in pixels from the selected chart corner.
* **YOffset** *(default: 20 )* — Vertical distance in pixels from the selected chart corner.
* **FontSize** *(default: 9 )* — Font size for the table text (automatically scales row height and column width).
* **BgColor** *(default: C'25,25,30' )* — Background color of the dashboard panel.
* **TextColor** *(default: clrWhiteSmoke )* — Color for column headers and timeframe labels.
* **UpColor** *(default: clrLimeGreen )* — Color for bullish readings and buy signals.
* **DnColor** *(default: clrTomato )* — Color for bearish readings and sell signals.
* **FlatColor** *(default: clrGray )* — Color for neutral RSI, flat signals, and panel border.

### Usage Notes

* When attaching the indicator to a newly opened symbol, allow MetaTrader 5 a few seconds to synchronize historical bars across all six timeframes ( M5 through D1 ). If data for a timeframe is still loading, cells will briefly display ... until history is ready.
* Best used as a **trend and confluence filter** alongside your primary price-action, support/resistance, or entry strategy rather than as a standalone signal generator.

Your coordinate math for the four chart corners ( CORNER\_RIGHT\_UPPER , CORNER\_LEFT\_LOWER , CORNER\_RIGHT\_LOWER , CORNER\_LEFT\_UPPER ) and ANCHOR\_LEFT\_UPPER / ANCHOR\_LEFT\_LOWER switching is solid. However, there are several subtle **calculation bugs**, **High-DPI layout issues**, and **MQL5 CodeBase packaging traps** worth fixing before publishing.

  

### 1. Calculation & Runtime Edge Cases

* **Crash Risk on Invalid Inputs ( RsiPeriod <= 0 ):**OnInit() does not validate input parameters. If a user sets RsiPeriod = 0 , RsiTf() hits (g\*(period-1)+up)/period and terminates with a **zero-divide critical error**. Similarly, FastEMA >= SlowEMA or FontSize < 5 should be rejected via INIT\_PARAMETERS\_INCORRECT .
* **False Bearish Bias on Flat Prices ( ef == es and c0 == es ):** In Draw() :

  Code snippet

  bool emaUp=(ef>es), pxUp=(c0>es);

  If ef == es or c0 == es (common on illiquid symbols, weekend/holiday sessions, or newly listed instruments with flat closes), both evaluate to false and assign **DOWN ( -1 )** and **BELOW ( -1 )**, pushing the dashboard into a false **SELL**  signal instead of neutral.
* **Unchecked iClose == 0 & Unsynced MTF History:** In EmaTf() , you check if(e==0) return false; , but iClose(\_Symbol,tf,s) inside the loop—and both iClose calls in RsiTf() —are unchecked. When MT5 is still downloading historical bars for a non-active timeframe ( M5 through D1 ), iClose() can return 0 , causing ch = iClose(...,s) - iClose(...,s+1) to simulate a sudden crash to zero and output a false 0 or 100 RSI for one timer cycle. Check SeriesInfoInteger(\_Symbol, tf, SERIES\_SYNCHRONIZED) and guard c <= 0 inside both loops.
* **Single-Bar RSI Seed on Short History:** In RsiTf() , if(s==depth) { g=up; l=dn; } seeds Wilder's smoothing with a single bar instead of the standard period -bar SMA. With full history ( depth = 190 for RSI 14), the error decays away, but on symbols with limited history ( depth near period + 2 ), RSI will be noticeably skewed. Seeding with the average of the first period bars fixes this cleanly.

### 2. UI Alignment & MQL5 CodeBase Edge Cases

* **High-DPI / 4K Text Overflow:** In MetaTrader 5, OBJPROP\_FONTSIZE scales automatically with Windows display scaling (125%, 150%, 200%), while OBJPROP\_XSIZE , OBJPROP\_YSIZE , and pixel offsets do not. Because rowH = FontSize\*2+4 and colW = FontSize\*7 are unscaled, text on 4K/laptop screens with >100% scaling will grow larger than the background rectangle and overlap columns ( "BELOW" colliding with the RSI column). Scale box dimensions and offsets by TerminalInfoInteger(TERMINAL\_SCREEN\_DPI) / 96.0 .
* **Missing #property icon on CodeBase Downloads:** When users download an indicator from MQL5 CodeBase, they usually download only the .mq5 source file. Keeping #property icon "DFXT-Icon-64x64px.ico" without bundling it via #resource causes a **compilation error** ( cannot open icon file ) for users who don't manually place the .ico in MQL5\Images\ . Remove #property icon before uploading to CodeBase (it is only needed for MQL5 Market .ex5 products).
* **Duplicate #property link & Explicit Z-Order:** MQL5 only displays one #property link in the indicator's *About* tab (the second overwrites the first)—put your YouTube link inside #property description if you want both visible. Also explicitly set OBJPROP\_BACK to false on both bg and text labels so bg never covers text after chart template reloads.

### 3. Recommended Drop-In Fixes

#### Input Validation ( OnInit )

Code snippet

int OnInit() { if(FastEMA < 1 || SlowEMA < 1 || FastEMA >= SlowEMA || RsiPeriod < 1 || FontSize < 5) { Print("Invalid input parameters: ensure 0 < FastEMA < SlowEMA, RsiPeriod >= 1, FontSize >= 5."); return(INIT\_PARAMETERS\_INCORRECT); } IndicatorSetString(INDICATOR\_SHORTNAME,"MTF Trend Dashboard"); EventSetTimer(5); Draw(); return(INIT\_SUCCEEDED); }

#### Safer MTF Calculation ( EmaTf & RsiTf )

Code snippet

bool EmaTf(ENUM\_TIMEFRAMES tf,int period,int shift,double &out) { if(!SeriesInfoInteger(\_Symbol,tf,SERIES\_SYNCHRONIZED)) return false; int bars=iBars(\_Symbol,tf); int depth=period\*5+50; if(bars<depth+shift+2) depth=bars-shift-2; if(depth<period+2) return false; double k=2.0/(period+1.0); double e=iClose(\_Symbol,tf,shift+depth-1); if(e<=0) return false; for(int s=shift+depth-2;s>=shift;s--) { double c=iClose(\_Symbol,tf,s); if(c<=0) return false; e+=k\*(c-e); } out=e; return true; } bool RsiTf(ENUM\_TIMEFRAMES tf,int period,double &out) { if(!SeriesInfoInteger(\_Symbol,tf,SERIES\_SYNCHRONIZED)) return false; int bars=iBars(\_Symbol,tf); int depth=period\*10+50; if(bars<depth+2) depth=bars-2; if(depth<period+2) return false; double g=0,l=0; int seedStart=depth; int seedEnd=depth-period+1; for(int s=seedStart;s>=seedEnd;s--) { double c0=iClose(\_Symbol,tf,s),c1=iClose(\_Symbol,tf,s+1); if(c0<=0 || c1<=0) return false; double ch=c0-c1; g+=MathMax(ch,0.0); l+=MathMax(-ch,0.0); } g/=period; l/=period; for(int s=seedEnd-1;s>=0;s--) { double c0=iClose(\_Symbol,tf,s),c1=iClose(\_Symbol,tf,s+1); if(c0<=0 || c1<=0) return false; double ch=c0-c1; g=(g\*(period-1)+MathMax(ch,0.0))/period; l=(l\*(period-1)+MathMax(-ch,0.0))/period; } out=(l==0)?((g==0)?50.0:100.0):100.0-100.0/(1.0+g/l); return true; }

#### DPI-Aware Sizing & Neutral Equality Handling ( Draw )

Code snippet

double dpi=MathMax(1.0,(double)TerminalInfoInteger(TERMINAL\_SCREEN\_DPI)/96.0); int rowH=(int)MathRound((FontSize\*2+4)\*dpi); int colW=(int)MathRound((FontSize\*7.5)\*dpi); int padX=(int)MathRound(10\*dpi); int padY=(int)MathRound(5\*dpi); int xOff=(int)MathRound(XOffset\*dpi); int yOff=(int)MathRound(YOffset\*dpi);

And inside the row loop, treat equal values as neutral ( FLAT ) instead of bearish:

Code snippet

int emaDir=(ef>es)?1:((ef<es)?-1:0); int pxDir =(c0>es)?1:((c0<es)?-1:0); int rsiDir=(rsi>=55)?1:((rsi<=45)?-1:0); s1=(emaDir>0)?"UP":((emaDir<0)?"DOWN":"FLAT"); k1=(emaDir>0)?UpColor:((emaDir<0)?DnColor:FlatColor); s2=(pxDir>0)?"ABOVE":((pxDir<0)?"BELOW":"AT EMA"); k2=(pxDir>0)?UpColor:((pxDir<0)?DnColor:FlatColor); s3=DoubleToString(rsi,0); k3=(rsiDir>0)?UpColor:((rsiDir<0)?DnColor:FlatColor); int sc=emaDir+pxDir+rsiDir;

# Session Liquidity Sweeps

- **Catégorie** : Indicators
- **Auteur** : [Alban Haxha](https://www.mql5.com/en/users/albtradesforex)
- **Publié** : 2026-11-14T08:53Z
- **Mis à jour** : 2026-12-06T01:15Z
- **Source** : https://www.mql5.com/en/code/79520
- **Fichiers** : `AlgoFX_SessionLiquiditySweeps.mq5`

> Marks previous day, Asian and London session highs and lows from chart bars and flags closed-bar, ATR-filtered liquidity sweeps. Non-repainting, with EA-readable buy/sell buffers and an on-chart display panel.

## Description

**Session Liquidity Sweeps** draws the liquidity levels most intraday traders watch and marks the candle that sweeps one of them: price trades through the level, then closes back on the other side.

![Today view with levels, sweep arrows and panel](https://c.mql5.com/18/561/02_today_bw__1.png "Today view with levels, sweep arrows and panel")

### Levels

* **PDH / PDL**: previous trading day high and low.
* **AS H / AS L**: Asian session high and low (default 00:00 to 08:00 server time).
* **LDN H / LDN L**: London session high and low (default 08:00 to 12:00 server time).

All ranges are built from chart OHLC and broker server dates. Sessions use [start,end) membership by bar open time and support midnight crossing. A level becomes active only after its session has closed. A partial first loaded day or session is skipped.

### Sweep rule

* **Sell sweep**: a closed candle's high exceeds *level + InpMinPenetrationATR x ATR* and the candle closes below the level.
* **Buy sweep**: the symmetric rule for low levels.
* A close beyond the level consumes it as a **break** (no signal, line turns dashed).
* Each level produces one event only. The forming candle is never evaluated, so arrows do not repaint.

![Sweep vs break](https://c.mql5.com/18/561/04_sweep_vs_break__1.png "Sweep vs break")

### Display panel

The on-chart panel switches between **Today** (default), **ND** (today plus N earlier days, shown as **3D** by default), **All** and **Off**, and toggles **Lines**, **Arrows** and **Labels**. Earlier days are drawn muted and dotted. Panel state is saved per chart and survives timeframe changes and terminal restarts. Display changes never affect calculations or alerts.

![3D view with muted earlier days](https://c.mql5.com/18/561/03_last_days_bw__1.png "3D view with muted earlier days")

### Use in an Expert Advisor

Read buffer **2** (BuySignal) and buffer **3** (SellSignal) at shift 1 with CopyBuffer on an iCustom handle. The value is the swept level price, or EMPTY\_VALUE when there is no signal. Buffers 0/1 are display only and should not be used for decisions.

### Main inputs

* **InpDisplayMode**, **InpLastNDays**, **InpPastStyle**: initial view and how earlier days are drawn.
* **InpShowPrevDay**, **InpShowAsia**, **InpShowLondon**: enable each level group.
* **InpAsiaStart/End**, **InpLondonStart/End**: session times in HH:MM server time.
* **InpMinPenetrationATR** (0.10), **InpATRPeriod** (14): sweep filter.
* **InpMaxLevelAgeBars**: 0 keeps a level for its activation day and the next trading day; a positive value limits it to N bars.
* **InpHideConsumedLevels**, **InpShowPanel**, **InpPanelCorner**: hide swept/broken levels, show the panel and choose its chart corner.
* **InpApplyChartTheme**: applies the chart colors and restores your original colors on removal.
* **Visuals** and **Panel palette** groups: level and arrow colors, widths, styles, arrow codes and panel colors are all adjustable.
* **InpAlertPopup**, **InpAlertSound**, **InpAlertPush**: alerts on the latest closed candle only, once per swept level.

### Notes

* Timeframes M1 to H1 show all levels. Higher intraday periods show previous day levels only. D1 and above are disabled.
* Use one instance per chart.
* No DLLs, no web requests, no file I/O.

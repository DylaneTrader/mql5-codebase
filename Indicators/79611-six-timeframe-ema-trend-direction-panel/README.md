# Six-Timeframe EMA Trend Direction Panel

- **Catégorie** : Indicators
- **Auteur** : [Kenichiro Sakamoto](https://www.mql5.com/en/users/app.develop.sk)
- **Publié** : 2026-11-16T08:14Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79611
- **Fichiers** : `FXEA_MTF_Dashboard.mq5`

> Compares a fast and a slow EMA on M5, M15, M30, H1, H4 and D1 and shows UP, DOWN or FLAT for each timeframe in one panel on the chart.

## Description

The indicator shows the trend direction of six timeframes of the chart symbol in one panel. For each of M5, M15, M30, H1, H4 and D1 it compares a fast EMA with a slow EMA, both calculated on close prices. The panel works the same way on any chart timeframe.

A timeframe is shown as UP in the uptrend colour when the fast EMA is above the slow EMA, as DOWN in the downtrend colour when it is below, and as FLAT when both are equal. The comparison uses the last closed bar of each timeframe, so the state does not change back and forth while a bar is still forming. Three dots are shown while the history of a timeframe is still loading.

The twelve EMA handles are created once at start and released when the indicator is removed. The panel is refreshed on every tick and every five seconds by a timer. The panel size and the offsets are scaled by the screen DPI, and the panel can be placed in any of the four chart corners.

**Input parameters**

* **InpEmaFast** - period of the fast EMA (default 20).
* **InpEmaSlow** - period of the slow EMA (default 50).
* **InpCorner** - chart corner the panel is anchored to (default upper left).
* **InpX** - horizontal offset from the corner in pixels at 96 dpi (default 20).
* **InpY** - vertical offset from the corner in pixels at 96 dpi (default 30).
* **InpFontSize** - font size of all labels (default 10).
* **InpUpColor** - colour of UP (default LimeGreen).
* **InpDownColor** - colour of DOWN (default Tomato).
* **InpFlatColor** - colour of FLAT and of the loading state (default Silver).
* **InpTextColor** - colour of the title and the timeframe names (default WhiteSmoke).
* **InpBgColor** - panel background colour (default Black).

The indicator only draws objects and has no buffers. It does not place or manage trades.

![](https://c.mql5.com/18/561/mtf_dashboard.png)

Six-timeframe EMA trend panel on EURUSD H1

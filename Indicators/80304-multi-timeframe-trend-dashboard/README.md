# Multi Timeframe Trend Dashboard

- **Catégorie** : Indicators
- **Auteur** : [Cristhian Alexander Gaibor Cuasquer](https://www.mql5.com/en/users/09151993a)
- **Publié** : 2026-11-30T18:15Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80304
- **Fichiers** : `Multi_Timeframe_Trend_Dashboard_v1_00.mq5`

> Multi timeframe trend dashboard for Gold (XAUUSD) and any symbol on MT5. Shows up, down or flat for up to 6 timeframes from a fast and slow EMA on the last closed bar, with the distance in points and an alert when all line up. Open source code.

## Description

On Gold (XAUUSD) the M5 can say up while the H4 says down, and switching charts to check costs time. This indicator puts up to six timeframes in one small panel. For each one it reads the last closed bar: up when the close is above the slow EMA and the fast EMA is above the slow one, down when both are below, flat for anything in between.

Next to each state it shows how far the close is from the slow EMA in points. The last line says ALL UP, ALL DOWN or how many timeframes are up, down and flat, and an optional alert fires when all of them line up the same way. The panel refreshes on a timer, five seconds by default.

The panel tells you the direction of two moving averages, not where to enter. Higher timeframes move slowly, so an ALL UP can hold for a long time while the lower ones pull back.

![Multi Timeframe Trend Dashboard on a XAUUSD H1 chart in MetaTrader 5: panel with the trend of M5, M15, H1, H4, D1 and W1 next to the 20 and 50 EMA](https://c.mql5.com/18/562/xpro_multi_timeframe_trend_dashboard.png)

### Settings

* **Timeframe 1 to 6**: default M5, M15, H1, H4, D1 and W1. Current means the chart timeframe. **Timeframes shown**: 1 to 6, taken from the top of the list.
* **Fast EMA** 20 and **slow EMA** 50, the fast one must be shorter. **Applied price**: close.
* **Flat zone around the slow EMA**: in points, default 0. With a value, a close that is that close to the slow EMA counts as flat.
* **Panel**: distance from the left and top edge in pixels, font size, background, text, up, down and flat colours, and **refresh every** 5 seconds.
* **Alerts**: when all shown timeframes point the same way, off by default. Popup, push and sound. It fires when the alignment starts, not on every refresh.
* **Object prefix**: change it to run two copies on the same chart.

### What it needs

Any symbol. It creates two built-in EMAs per timeframe and reads them on bar 1 of each one. While the terminal is still loading the history of a timeframe the row shows three dots, and it fills in on the next refresh. The panel is a flat rectangle with plain text labels in the upper left corner, it has no buffers and it never trades. Push notifications need your MetaQuotes ID in the terminal options.

### Make it yours

Run it on XAUUSD, XAGUSD, EURUSD, GBPUSD, US30 or NAS100 and change the pair of EMAs to the ones you already trade with, 9 and 21 or 50 and 200. A common use is to trade the lower timeframe only in the direction the higher ones agree on, next to Smart Money Concepts structure or support and resistance. XP\_Trend holds the whole rule in one function and returns up, down, flat or wait, so it is easy to copy into an EA as a trend filter.

### About this code

Open source. Use it as it is, adapt it, build your own version on top of it. Questions, suggestions and your own tests are welcome in the comments below. Provided as is, use at your own risk.

Related: [Supertrend Gold Signals](https://www.mql5.com/en/code/79429 "https://www.mql5.com/en/code/79429"), [Smart Money Concepts BOS CHoCH](https://www.mql5.com/en/code/78847 "https://www.mql5.com/en/code/78847"), [Moving Average Crossover EA Gold](https://www.mql5.com/en/code/79234 "https://www.mql5.com/en/code/79234"), [Forex Session Boxes](https://www.mql5.com/en/code/79219 "https://www.mql5.com/en/code/79219").

### Changelog

v1.0 (2026-11-30): initial release.

# MTF Trend Matrix

- **Catégorie** : Indicators
- **Auteur** : [Winston Teddy Meyn](https://www.mql5.com/en/users/teddymeyn)
- **Publié** : 2026-11-09T08:28Z
- **Mis à jour** : 2026-11-09T09:38Z
- **Source** : https://www.mql5.com/en/code/79072
- **Fichiers** : `MTF_Trend_Matrix.mq5`

> A compact dashboard that shows the EMA trend direction and ADX strength of several symbols across several timeframes at once.

## Description

**MTF Trend Matrix** puts the trend picture of your whole watchlist in one small table, so you can see at a glance which symbols are trending, on which timeframes, and which ones are just ranging.

![](https://c.mql5.com/18/560/MTFTM_XAUUSD_H1__1.png)

Each row is a symbol and each column is a timeframe. Every cell shows the trend direction and the current ADX value, coloured by how strong the trend is. By default it watches XAUUSD, EURUSD, GBPUSD, USDJPY and AUDUSD on M5, M15, H1, H4 and D1, and you can add oil (for example UKOIL, USOIL, XBRUSD or XTIUSD, depending on your broker) or any other symbol.

### How each cell is decided

* **Direction:** fast EMA (20) above the slow EMA (50) is Up, below is Down.
* **Strong (bright colour):** the closing price is also on the trend side of the fast EMA.
* **Weak (dim colour):** the EMAs point one way but price has pulled back across the fast EMA.
* **Ranging (grey, "Rng"):** ADX is below the threshold (20 by default), so the EMA direction is not trusted.
* **"..."** means the history for that symbol and timeframe is still loading.

The **Bias** column counts how many timeframes agree, from +N (all up) to -N (all down). It turns green or red when all or all but one timeframe agree.

### Features

* Any list of symbols (up to 12) and timeframes (up to 9), typed as comma-separated text.
* CURRENT always means the chart's own symbol, which is highlighted in gold.
* Broker suffixes are handled: if your chart is EURUSD.m, the indicator also tries XAUUSD.m.
* **Click a symbol name** to switch the chart to that symbol.
* Uses the last closed bar by default, so cells don't flicker during a candle.
* Panel can sit in any chart corner; colours, font size and refresh rate are adjustable.
* Indicator handles are created once at start-up, so it stays light even with many cells.

The indicator only reads prices and draws a panel. It never opens, changes or closes trades, and it is a reading aid, not a signal service.

### Inputs

* Symbols (default CURRENT,XAUUSD,EURUSD,GBPUSD,USDJPY,AUDUSD): comma-separated symbols; missing ones are skipped.
* Timeframes (default M5,M15,H1,H4,D1): any of M1, M5, M15, M30, H1, H4, D1, W1, MN1.
* Fast EMA period (default 20): fast trend line.
* Slow EMA period (default 50): slow trend line, must be greater than fast.
* ADX period (default 14): trend strength period.
* ADX below this = ranging (default 20): threshold for grey cells.
* Use last closed bar (default true): false = live, current bar.
* Panel corner (default Top left): where the table sits.
* X / Y offset (default 10 / 25): distance from the corner in pixels.
* Font size (default 9): the table scales with it.
* Refresh interval (default 2 s): how often cells update.
* Colours (default dark theme): background, text and the five cell colours.

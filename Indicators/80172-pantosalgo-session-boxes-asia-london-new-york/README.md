# PantosAlgo Session Boxes (Asia / London / New York)

- **Catégorie** : Indicators
- **Auteur** : [Panteleimon Prantsidis](https://www.mql5.com/en/users/502247508)
- **Publié** : 2026-11-28T09:05Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80172
- **Fichiers** : `PantosAlgo_SessionBoxes.mq5`

> Draws the Asia, London and New York session ranges (high/low boxes) on the chart, so you can instantly see each session's range, breakouts and retests.

## Description

### Description

PantosAlgo Session Boxes draws the high/low range of the three main trading sessions (Asia, London and New York) directly on the chart. Each session is shown as a colored rectangle from the session open to the session close, with the session name above it.

The idea is simple: most intraday price action is built around session ranges. The Asian session often forms a tight range, London frequently breaks it, and New York either continues the move or reverses it. Having the boxes on the chart lets you see this structure immediately, without drawing anything by hand.

![PantosAlgo Session Boxes on XAUUSD H1](https://c.mql5.com/18/562/session_boxes__1.jpg "PantosAlgo Session Boxes on XAUUSD H1")

### How to read the boxes

* **Box top / bottom** - the highest high and lowest low of the session.
* **Asia range breakout** - a candle closing outside the Asia box during London can signal the direction of the day.
* **Liquidity sweeps** - price briefly taking out a previous session high or low and returning inside the box.
* **Retests** - previous session highs and lows often act as support and resistance later in the day.
* **Overlap** - the London / New York overlap is usually the most volatile part of the day.

### Input parameters

* **InpDaysBack** - number of days to draw (default 10).
* **InpAsiaStart / InpAsiaEnd** - Asia session time, broker server time, format HH:MM (default 00:00 - 08:00).
* **InpLondonStart / InpLondonEnd** - London session time (default 08:00 - 16:00).
* **InpNYStart / InpNYEnd** - New York session time (default 13:00 - 21:00).
* **InpAsiaColor / InpLondonColor / InpNYColor** - box color of each session.
* **InpFill** - draw filled boxes (true) or outlines only (false).
* **InpShowLabels** - show the session name above each box.

### Notes

* All times are in your broker's server time. Check the server time in Market Watch and adjust the inputs if your broker uses a different offset.
* If a session end time is earlier than its start time, the session is treated as crossing midnight.
* The indicator works on M1 to H1. On higher timeframes nothing is drawn, because the session ranges cannot be measured accurately.
* The current session box is updated live every few seconds and on every new bar.
* Objects are drawn in the background, are not selectable, and are removed when the indicator is deleted from the chart.
* The indicator does not repaint closed sessions and does not use any buffers, so it is light on resources.

Recommended use: XAUUSD, major forex pairs and indices on M5 - M30, together with your own entry rules. The indicator does not generate trade signals by itself; it only shows the session structure.

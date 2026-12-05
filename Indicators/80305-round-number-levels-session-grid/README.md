# Round Number Levels Session Grid

- **Catégorie** : Indicators
- **Auteur** : [Cristhian Alexander Gaibor Cuasquer](https://www.mql5.com/en/users/09151993a)
- **Publié** : 2026-11-30T18:15Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80305
- **Fichiers** : `Round_Number_Levels_Session_Grid_v1_00.mq5`

> Round number levels for Gold (XAUUSD) and any symbol on MT5. Draws major and minor round levels around price plus Asia, London and New York session open lines, with an optional alert when a candle closes across a major level. Open source code.

## Description

On Gold (XAUUSD) price keeps reacting at round numbers, and the move often starts at a session open. This indicator draws both on the same chart. Major round levels every 1000 points by default, which is 10.00 on a two digit gold symbol and 100 pips on a five digit EURUSD, with minor levels halfway between them, five majors above and five below price.

On top of the levels it draws a dotted vertical line at each session open for the last five days, Asia, London and New York by default, with the session name at the open price of that bar. An optional alert fires when a candle closes across a major level. Everything is redrawn once per new bar.

A round number is a place to watch, not a signal. The session times are server time, so check them against your broker before you trust the lines.

![Round Number Levels Session Grid on a XAUUSD M30 chart in MetaTrader 5: major and minor round levels with Asia, London and New York session open lines](https://c.mql5.com/18/562/xpro_round_number_levels_session_grid.png)

### Settings

* **Major step**: in points, default 1000. **Minor step**: default 500, 0 turns the minor levels off, it has to be smaller than the major step.
* **Major levels above and below price**: default 5. Colour, style and width for major levels, colour and style for minor levels.
* **Price label** to the right of each major level, on by default.
* **Session grid**: on, **days** 5, and three sessions with an open time in server time (HH:MM) and a name: 01:00 Asia, 10:00 London, 16:30 New York. Leave a time empty to hide that session.
* **Alerts**: when a candle closes across a major level, off by default. Popup, push and sound.
* **Object prefix**: change it to run two copies on the same chart.

### What it needs

Any symbol and any timeframe. The steps are in points, so adjust them to the symbol: on a three digit symbol 1000 points is 1.000. It uses horizontal lines, vertical lines and text objects only, it has no buffers and it never trades. Push notifications need your MetaQuotes ID in the terminal options.

### Make it yours

Run it on XAUUSD, XAGUSD, EURUSD, GBPUSD, US30 or NAS100 with the step that fits each one and watch how often the London or New York open reaches the nearest major level. It works well next to support and resistance tools and Smart Money Concepts liquidity levels, since equal highs and lows often sit near round numbers. XP\_DrawLevels and XP\_ParseHHMM are small functions you can lift into your own EA, and a level touch alert can be added in XP\_CheckCross.

### About this code

Open source. Use it as it is, adapt it, build your own version on top of it. Questions, suggestions and your own tests are welcome in the comments below. Provided as is, use at your own risk.

Related: [Forex Session Boxes](https://www.mql5.com/en/code/79219 "https://www.mql5.com/en/code/79219"), [Opening Range Breakout Box](https://www.mql5.com/en/code/79471 "https://www.mql5.com/en/code/79471"), [PDH PDL Sweep Levels](https://www.mql5.com/en/code/79827 "https://www.mql5.com/en/code/79827"), [Auto Fibonacci Retracement](https://www.mql5.com/en/code/79228 "https://www.mql5.com/en/code/79228").

### Changelog

v1.0 (2026-11-30): initial release.

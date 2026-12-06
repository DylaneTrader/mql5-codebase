# Spread Monitor Alert

- **Catégorie** : Indicators
- **Auteur** : [Cristhian Alexander Gaibor Cuasquer](https://www.mql5.com/en/users/09151993a)
- **Publié** : 2026-12-05T15:16Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80547
- **Fichiers** : `Spread_Monitor_Alert_v1_00.mq5`

> Spread monitor for Gold (XAUUSD) and any symbol on MT5. Shows the spread now, its average and the highest of the day in a small panel and alerts when the spread opens above your limit or above twice the average. Open source code.

## Description

On Gold (XAUUSD) the spread can jump from 15 to 50 points around news or the daily rollover, and an order sent at that moment starts far behind. This indicator reads the spread of the symbol on every tick and once per second and shows it in a small panel: the spread now, the average of the last 300 samples and the highest spread of the server day with the time it happened.

The last line says NORMAL or WIDE. Wide means above your fixed limit in points, or, when you leave the limit at 0, above twice the average once enough samples are in. An optional alert fires the moment the spread opens above the limit, with a pause so it does not repeat on every tick.

The indicator only measures, it does not block any order. The average starts again every time you load it, so give it a few minutes before you trust the automatic limit.

![Spread Monitor Alert on a XAUUSD M5 chart in MetaTrader 5: panel with the spread now, the average, the highest of the day and the normal or wide status](https://c.mql5.com/18/563/xpro_spread_monitor_alert.png)

### Settings

* **Fixed limit**: in points, default 0, which means the automatic limit.
* **Wide factor**: 2.0, the automatic limit is the average times this, and it starts after a tenth of the samples are in.
* **Samples in the average**: 300, one per tick or per second.
* **Panel**: distance from the left and top edge in pixels, font size, background, text, normal and wide colours.
* **Alerts**: when the spread opens above the limit, off by default, with a **pause** of 60 seconds before it can fire again. Popup, push and sound.
* **Object prefix**: change it to run two copies on the same chart.

### What it needs

Any symbol and any timeframe. It reads the spread the terminal reports for the symbol, or ask minus bid when that is 0. The panel is a flat rectangle with plain text labels in the upper left corner, it has no buffers and it never trades. Push notifications need your MetaQuotes ID in the terminal options.

### Make it yours

Run it on XAUUSD, XAGUSD, EURUSD, GBPUSD, US30 or NAS100 and write down the spread at the London and New York opens and at the rollover for a week, it tells you when your broker is expensive. The same check is the first filter many EAs need before they send an order next to Smart Money Concepts or support and resistance entries. XP\_Sample and XP\_Limit are short functions you can copy into your EA as a spread filter.

### About this code

Open source. Use it as it is, adapt it, build your own version on top of it. Questions, suggestions and your own tests are welcome in the comments below. Provided as is, use at your own risk.

Related: [News Straddle EA Economic Calendar](https://www.mql5.com/en/code/79828 "https://www.mql5.com/en/code/79828"), [Daily Loss and Profit Lock](https://www.mql5.com/en/code/79825 "https://www.mql5.com/en/code/79825"), [Candle Timer Countdown](https://www.mql5.com/en/code/78884 "https://www.mql5.com/en/code/78884"), [Multi Timeframe Trend Dashboard](https://www.mql5.com/en/code/80304 "https://www.mql5.com/en/code/80304").

### Changelog

v1.0 (2026-12-05): initial release.

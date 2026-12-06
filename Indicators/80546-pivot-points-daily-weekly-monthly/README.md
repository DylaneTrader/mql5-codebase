# Pivot Points Daily Weekly Monthly

- **Catégorie** : Indicators
- **Auteur** : [Cristhian Alexander Gaibor Cuasquer](https://www.mql5.com/en/users/09151993a)
- **Publié** : 2026-12-05T15:07Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80546
- **Fichiers** : `Pivot_Points_Daily_Weekly_Monthly_v1_00.mq5`

> Pivot points for Gold (XAUUSD) and any symbol on MT5. Classic or Fibonacci P, R1 to R3 and S1 to S3 from the previous day, week or month, one set per period, with an optional alert when a candle closes across a level. Open source code.

## Description

On Gold (XAUUSD) many traders watch the same pivot levels, so price often reacts there. This indicator takes the high, low and close of the previous day, week or month and draws the pivot P with R1, R2, R3 above and S1, S2, S3 below, one set for each period, so you also see the levels that price respected on the days before.

Classic formula by default, or Fibonacci with the range at 0.382, 0.618 and 1.0 from P. Each line starts where its period starts and carries its name and price. An optional alert fires when a candle closes across any level of the current period.

A pivot is a reference, not an entry by itself. The levels come from your broker daily, weekly and monthly bars, so a broker with a short Sunday candle or a different server time will give slightly different numbers.

![Pivot Points Daily Weekly Monthly on a XAUUSD H1 chart in MetaTrader 5: classic daily pivot, resistance and support levels for three days](https://c.mql5.com/18/563/xpro_pivot_points_daily_weekly_monthly.png)

### Settings

* **Pivot period**: daily (default), weekly or monthly. Use a chart timeframe lower than the pivot period.
* **Formula**: Classic (P = high + low + close / 3, R1 = 2P - low, S1 = 2P - high, R2 and S2 at P plus and minus the range, R3 and S3 one range beyond R1 and S1) or Fibonacci.
* **Periods to draw**: 5, the current one included. **Draw R3 and S3**: on.
* Colours for P, resistance and support, line style, and the **name and price** at the start of each line.
* **Alerts**: when a candle closes across a level of the current period, off by default. Popup, push and sound.
* **Object prefix**: change it to run two copies on the same chart, for example one daily and one weekly.

### What it needs

Any symbol. It reads the D1, W1 or MN1 bars of the symbol and draws trend line segments and text objects only. It has no buffers, it is redrawn once per new bar and it never trades. Push notifications need your MetaQuotes ID in the terminal options.

### Make it yours

Run it on XAUUSD, XAGUSD, EURUSD, GBPUSD, US30 or NAS100, put a daily and a weekly copy together and see where the levels line up. Compare how often price turns at P against R1 and S1, and combine the pivots with Smart Money Concepts liquidity or support and resistance zones. XP\_Calc holds both formulas in one function, so it is easy to add Camarilla or Woodie or to use the levels in an EA.

### About this code

Open source. Use it as it is, adapt it, build your own version on top of it. Questions, suggestions and your own tests are welcome in the comments below. Provided as is, use at your own risk.

Related: [PDH PDL Sweep Levels](https://www.mql5.com/en/code/79827 "https://www.mql5.com/en/code/79827"), [Round Number Levels Session Grid](https://www.mql5.com/en/code/80305 "https://www.mql5.com/en/code/80305"), [Auto Fibonacci Retracement](https://www.mql5.com/en/code/79228 "https://www.mql5.com/en/code/79228"), [Opening Range Breakout Box](https://www.mql5.com/en/code/79471 "https://www.mql5.com/en/code/79471").

### Changelog

v1.0 (2026-12-05): initial release.

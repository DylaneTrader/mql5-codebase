# DAX RSI Level

- **Catégorie** : Experts
- **Auteur** : [Augusto Martin D'anna](https://www.mql5.com/en/users/augustodanna)
- **Publié** : 2026-12-09T21:21Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80802
- **Fichiers** : `DaxRsiLevel.mq5`

> Long-only DAX H1 Expert Advisor: buys when RSI(10) is above 70 and price is above the SMA(100), entries 17:00-19:59 Madrid time, target and stop 1.5 x ATR(14), time exit after 12 hours. Experimental: the edge in our backtests is small and not statistically significant.

## Description

Long-only H1 momentum Expert Advisor for the DAX index CFD. It replicates a simple idea shown in an Instagram video: buy the DAX in the European late afternoon when the hourly RSI is strong and price is above its 100-hour average. The video gives the entry and the target only; the stop loss, the 12-hour time exit and the exact entry hours are our own choices.

This is an experimental / educational tool. It is not financial advice, and the results below do not show a statistically significant edge.

### Rules

* Timeframe H1 (the EA always reads H1 data, whatever chart timeframe it is attached to). Long only, one position at a time.
* Signal on the last closed H1 bar: RSI(10) > 70 and close > SMA(100).
* Entry: market buy at the first tick of the new H1 bar, only if that bar opens between 17:00 and 19:59 Madrid time (Europe/Madrid, with EU daylight saving time).
* Target: entry + 1.5 x ATR(14) of the closed bar. Stop: entry - 1.5 x ATR(14).
* Time exit: if neither is hit, the position is closed 12 hours after it was opened.
* ATR is Wilder's ATR, calculated inside the EA. The built-in iATR of MetaTrader 5 is a simple average of the true range and gives values about 10% different, so it is not used. RSI (iRSI) and SMA (iMA) are the built-in indicators.

### Inputs

* RsiPeriod = 10, RsiLevel = 70, SmaPeriod = 100, AtrPeriod = 14
* TpAtrMult = 1.5, StopAtrMult = 1.5 (the stop is not in the original video)
* StartHourMadrid = 17, EndHourMadrid = 20 (entries before 20:00 Madrid time)
* MaxHoldHours = 12 (0 = off)
* SizeMode: risk % of balance at the stop (RiskPercent = 0.5) or fixed lot (FixedLot)
* ServerClock: how to convert the broker's server time to UTC. Automatic uses TimeGMT() on a live chart. In the Strategy Tester TimeGMT() is not the real UTC time, so Automatic assumes the most common server clock (New York + 7, i.e. GMT+2 in winter and GMT+3 in summer); choose another option if your broker is different.
* MagicNumber, OrderComment

The DAX symbol name depends on the broker (GER40, DE40, DAX40, GER30...). The EA does not hard-code it: attach it to the chart of your broker's DAX symbol. It will run on any symbol, but the rules were only tested on the DAX.

### Our backtest

GER40 from Pepperstone, 1-minute data, broker costs included, stop 1.5 ATR. R = the amount risked per trade.

![Cumulative net result in R, GER40 Pepperstone backtest](https://c.mql5.com/18/564/dax_rsi_level_equity__1.png "Cumulative net result in R, GER40 Pepperstone backtest")

* 2015-2021: 159 trades, net +0.079 R per trade, t-stat 1.46, profit factor 1.32. Note: the 1-minute history we have is sparse before 2019, so most of these trades are from 2019-2021.
* 2022-2023: 88 trades, net +0.091 R per trade, t-stat 1.15, profit factor 1.34.
* 2024 - October 2026 (held-out period, opened only once after the rules were fixed): 145 trades, net +0.080 R per trade, t-stat 1.31, profit factor 1.30, total +11.6 R, worst drawdown -10.1 R.

**Important:** the edge is small and it is not statistically significant in any period (all t-stats are below the 1.64 threshold we require). 2026 so far is negative: -0.275 R per trade over 30 trades. A positive average of this size can easily come from chance. Test it yourself on your broker's data and on a demo account before considering anything else.

We also checked the EA against the Python backtest on the same MetaQuotes-Demo DE40 H1 bars: every EA entry in 2026 matched a Python signal at the same hour, and the ATR used for the stop and target matched to 0.01%.

Not financial advice. Trading CFDs involves a high risk of losing money.

# RSI Pullback Zones Above Rising SMA

- **Catégorie** : Indicators
- **Auteur** : [Kenichiro Sakamoto](https://www.mql5.com/en/users/app.develop.sk)
- **Publié** : 2026-11-16T01:54Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79606
- **Fichiers** : `FXEA_Dip_Buyer_Zones.mq5`

> Plots a long-period SMA and marks bars where the RSI has pulled back to a set level while the price is still above the rising SMA.

## Description

The indicator plots a long-period simple moving average and marks pullbacks inside an uptrend. A mark is drawn when three conditions are true at the same time: the previous bar closed above the SMA, the RSI of the previous bar is at or below RSI\_BuyLevel, and the SMA is higher than it was one bar earlier. The third condition can be switched off with RequireRising.

Marks are up arrows placed 0.1 percent below the low of the bar. The price and RSI conditions are read from the previous, already closed bar, so a mark does not appear and disappear because of price changes inside the current bar. Consecutive bars that meet the conditions are all marked, which shows the pullback as a zone and not as a single point.

The indicator looks at the upward direction only; there is no mirrored condition for downtrends. The default RSI level of 40 is higher than the classic level of 30 because the RSI of a market that stays above its long-term average seldom falls that far. The indicator needs at least TrendSMA + RSI\_Period + 3 bars of history before it starts to draw.

**Input parameters**

* **TrendSMA** - period of the trend SMA (default 200).
* **RSI\_Period** - RSI period (default 14).
* **RSI\_BuyLevel** - RSI level; a pullback is an RSI value at or below it (default 40.0).
* **RequireRising** - mark pullbacks only while the SMA is rising (default true).

Buffers: 0 - trend SMA, 1 - pullback marks (0 where there is no mark). The indicator only displays information. It does not place or manage trades.

![](https://c.mql5.com/18/561/dip_buyer_zones.png)

RSI pullback marks above the rising trend SMA on EURUSD H1

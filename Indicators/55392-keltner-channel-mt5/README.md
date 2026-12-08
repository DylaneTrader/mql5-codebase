# Keltner Channel MT5

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2025-01-30T05:54Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/55392
- **Fichiers** : `Keltner_Channel.mq5`

> Keltner Channel (MetaTrader indicator) is a classical technical analysis indicator developed by Chester W. Keltner in 1960. The indicator is somewhat similar to the Bollinger Bands and Envelopes. It uses three plot lines: the middle line is the 10-day simple moving average applied to the typical price ((high + low + close) / 3), the upper and the lower bands are produced by adding and subtracting the moving average of the daily price range (High and Low difference) from the middle line. This way, a volatility-based channel is built. In this version of the indicator you can modify all the parameters of the MA. The indicator is available both for MT4 and MT5 versions of the platform.

## Description

**Keltner Channel (MetaTrader indicator)** — is a classical technical analysis indicator developed by Chester W. Keltner in 1960. The indicator is somewhat similar to the Bollinger Bands and Envelopes. It uses three plot lines: the middle line is the 10-day simple moving averag applied to the typical price ((high + low + close) / 3), the upper and the lower bands are produced by adding and subtracting the moving average of the daily price range (High and Low difference) from the middle line. This way, a volatility-based channel is built. In this version of the indicator you can modify all the parameters of the MA. The indicator is available both for MT4 and MT5 versions of the platform.

## Input parameters

* **MA\_Period** (default = 10) — the period of the moving average (middle line).
* **Mode\_MA** (default = MODE\_SMA) — the mode of the moving average (middle line).
* **Price\_Type** (default = PRICE\_TYPICAL) — the applied price of the moving average (middle line).

## Example and strategy

[![](https://c.mql5.com/18/158/Keltner_Channel__5.png)](https://c.mql5.com/18/158/Keltner_Channel__4.png "https://c.mql5.com/18/158/Keltner_Channel__4.png") [![](https://c.mql5.com/18/158/Keltner_Channel__7.png)](https://c.mql5.com/18/158/Keltner_Channel__6.png "https://c.mql5.com/18/158/Keltner_Channel__6.png")

The classical strategy with this indicator is to go long when the price closes above the upper band and to go short when it closes below the lower band. It seems to be a rather viable entry system. The exits can be based on three components: a very conservative stop-loss (as you see on the chart, false signals are not uncommon), some rather distant take-profit, and a cross with the middle line. Some traders also suggest using other indicators for confirmation.

Mathematically, the channel represents the bands weighted more heavily towards the upper side during uptrends and towards the lower side during the downtrends. This means that the upper line is less likely to be broken in an already established rising trend. The vice versa is true for an already established downtrend.

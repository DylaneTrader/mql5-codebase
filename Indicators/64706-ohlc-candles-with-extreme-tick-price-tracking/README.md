# OHLC Candles with extreme tick price tracking

- **Catégorie** : Indicators
- **Auteur** : [Conor Mcnamara](https://www.mql5.com/en/users/phade)
- **Publié** : 2025-10-10T14:00Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/64706
- **Fichiers** : `OHLC_Candles_with_extreme_tick_tracking_v2.mq5`, `OHLC_Candles_with_max_tick_tracking.mq5`

> This is an OHLC candlestick chart which records the highest ask and lowest bid on each new bar

## Description

This is another OHLC candlestick chart which finds the highest ask price and lowest bid price on each bar. It uses the high price of the candle to record the highest ask price in that bar (top wick) and uses the low of the candle to record the lowest bid price in that bar (bottom wick).

This way you will see the real tick volatility that is somewhat unapparent on lower timeframes. It could provide insight for where a tight stop loss really needs to be, and where it should not be.

Normal candlestick chart:

![Normal OHLC chart](https://c.mql5.com/18/169/1__2.png "Normal OHLC chart")

OHLC candlestick chart with the highest/lowest tick tracked on each bar

![OHLC chart with highest/lowest tick on each bar](https://c.mql5.com/18/169/2.png "OHLC chart with highest/lowest tick on each bar")

Edit:

v2 uploaded which is an optimized version whereby CopyTicksRange is called outside the loop so that there's less frequent function calls and less CPU load

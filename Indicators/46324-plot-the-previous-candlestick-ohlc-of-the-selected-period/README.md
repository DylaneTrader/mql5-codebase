# Plot the previous candlestick OHLC of the selected period

- **Catégorie** : Indicators
- **Auteur** : [Conor Mcnamara](https://www.mql5.com/en/users/phade)
- **Publié** : 2023-09-10T15:14Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/46324
- **Fichiers** : `Plot_Previous_OHLC.mq5`

> It will automatically plot a colored horizontal line on the previous open/highs/lows/close of the selected period, and it will make the lines consistent on this price when switching timeframes.

## Description

This indicator plots highs and lows as well as the open and close for the candle of the selected period. It is a multi-timeframe indicator which plot plot specific OHLC levels on the timeframe of your choice.

[![](https://c.mql5.com/18/160/5258024170698__1.png)](https://c.mql5.com/18/160/5258024170698.png "https://c.mql5.com/18/151/5258024170698.png")

A shift input is included in the latest revision. A shift of 0 means the current bar OHLC, a shift of 1 means one bar back before the current (previous).

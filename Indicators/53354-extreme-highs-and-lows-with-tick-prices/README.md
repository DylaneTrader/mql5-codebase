# Extreme highs and lows with tick prices

- **Catégorie** : Indicators
- **Auteur** : [Conor Mcnamara](https://www.mql5.com/en/users/phade)
- **Publié** : 2024-11-08T20:25Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/53354
- **Fichiers** : `Extremes_with_tick_prices.mq5`, `Extremes_with_tick_prices_v2.mq5`

> Marking the extreme highs and lows (OHLC) together with the extreme bid and ask prices

## Description

An indicator to mark extremums with lines. A period input is used to determine highest highs and lowest lows for that period. In this indicator, it's not only highs and lows (OHLC) which are used in the analysis, but also bid and ask prices from each bar. A lookback figure is used to limit the processing to a specific number of bars.

Another feature in this indicator is to not paint on break of structure areas (breaking of the current perceived higher high or lower low) by forcing sections of the lines to vanish during those periods. This way it will only display lines on actual support and resistance areas. That feature is controlled by an input, so if you prefer, it will display lines on the extreme prices as well as display sloping of the lines when the market is trending up or down.

[![](https://c.mql5.com/18/197/2655284920480__3.png)](https://c.mql5.com/18/197/2655284920480__2.png "https://c.mql5.com/18/157/2655284920480.png")

----------------------------------------------------

What's new in version 2.0

- It uses an optimization where only the ticks from the current bar will be accounted for, and this will mean that the indicator can run seamlessly on higher timeframes

- Removed unneeded buffers

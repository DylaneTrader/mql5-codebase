# Engulfing Stochastic

- **Catégorie** : Indicators
- **Auteur** : [John Davis](https://www.mql5.com/en/users/johnthe)
- **Publié** : 2019-02-14T16:20Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/24645
- **Fichiers** : `EngulfingStochastic.mq5`

> Detect bullish and bearish engulfing candles when entering the overbought or oversold territory. We have all seen a currency pair enter the overbought or oversold territory and stay there for long periods of time. What this indicator does is gives you the emphasis. So if you are looking for reversals then you may want to take notice when oversold territory is entered into with a bullish engulfing candle or if the trend is your thing then check for bearish engulfing candles while entering oversold.

## Description

We have all seen a currency pair enter the overbought or oversold territory and stay there for long periods of time. What this indicator does is gives you the emphasis. So if you are looking for reversals then you may want to take notice when oversold territory is entered into with a bullish engulfing candle or if the trend is your thing then check for bearish engulfing candles while entering oversold.

This indicator will show a downward arrow when it detects a bearish engulfing candle while crossing over an overbought or oversold line. It will show an upward arrow if it detects a bullish candle while crossing the overbought or oversold line. A cross of the overbought or oversold line is made when the signal line of the stochastic crosses the line. If in the case of an overbought cross the signal line of stochastic was below the overbought and then crosses above it that is a valid cross, crosses in the other direction are ignored. It is similar, but opposite, for the oversold, the signal line must cross from above to below the oversold level.

**Interesting Inputs:**

* OverSold level for defining the oversold level
* OverBought level for defining overbought
* symbol enter a symbol name here if you don't want to use the symbol that the chart is attached to.
* The timeframe is used to select periods that are possibly different from the one that the chart is attached to base the indicator on.

![](https://c.mql5.com/18/292/eurusd-h1-tw-corps1r__1.png)

![Bearish Engulfing Oversold](https://c.mql5.com/18/292/usdcad-h1-tw-corp-bearish-engulfing-oversoldz1l__1.png "Bearish Engulfing Oversold")

![Bearish Engulfing Candles](https://c.mql5.com/18/292/audusd-h1-tw-corp-bearish-engulfing-candlesw14__1.png "Bearish Engulfing Candles")

More info on blog post at [https://www.mql5.com/en/blogs/post/724674](/en/blogs/post/724674)

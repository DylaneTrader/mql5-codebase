# Trend trigger factor - discontinued signal line(s)

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-12-07T19:15Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23566
- **Fichiers** : `Trend_trigger_factor_hof_averagesaodsl3.mq5`

> Trend trigger factor - with an addition of discontinued signal line(s)

## Description

**Theory :**

Trend Trigger Factor was described by M.H. Pee in the Technical Analysis of Stocks and Commodities magazine in December, 2004. Usually the indicator is added some sort of smoothing in order to filter out the false break results.

**This version :**

It is using averages filter out prices prior to being used in calculation. That way the lag added is smaller then when the smoothing is used on the calculated result. The averages that can be used are the following :

> > * simple moving average (SMA)
> > * exponential moving average (EMA)
> > * smoothed moving average (SMMA)
> > * linear weighted moving average (LWMA)

Als, unlike the original which uses levels +100 and -100 as significant levels for signal triggering, this version is using discontinued signal lines for trend filtering. That way it makes it a bit more responsive to market conditions

**Usage :**

You can use the color change for signals

![](https://c.mql5.com/18/291/cb__21.png)

**PS:**

Usual "big picture example" with slightly different settings (visible from the example) - as usual, some experimenting with parameters advised before using it in real trading

[![](https://c.mql5.com/18/291/example__9.png)](https://c.mql5.com/18/291/example__8.png "https://c.mql5.com/18/78/example__4.png")

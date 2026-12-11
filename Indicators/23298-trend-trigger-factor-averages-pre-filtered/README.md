# Trend trigger factor (averages pre-filtered)

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-11-19T13:53Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23298
- **Fichiers** : `Trend_trigger_factor_hof_averagesc.mq5`

> Trend trigger factor (averages pre-filtered)

## Description

**Theory:**

Trend Trigger Factor was described by M.H. Pee in the Technical Analysis of Stocks and Commodities magazine in December, 2004. Usually the indicator is added some sort of smoothing in order to filter out the false break results.

**This version:**

It is using averages filter out prices prior to being used in calculation. That way the lag added is smaller then when the smoothing is used on the calculated result. The averages that can be used are the following:

> > * simple moving average (SMA)
> > * exponential moving average (EMA)
> > * smoothed moving average (SMMA)
> > * linear weighted moving average (LWMA)

**Usage:**

You can use the color change for signals.

![](https://c.mql5.com/18/290/cb__45.png)

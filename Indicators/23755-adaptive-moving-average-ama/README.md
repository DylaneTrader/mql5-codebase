# Adaptive Moving Average - AMA

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-12-20T09:20Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23755
- **Fichiers** : `AMA.mq5`

> Adaptive Moving Average - AMA - as described by Vitali Apirine

## Description

Theory :

> > In “Adaptive Moving Averages” in this issue, author Vitali Apirine introduces an adaptive moving average (AMA) technique based on Perry Kaufman’s KAMA (Kaufman adaptive moving average). His update to the original KAMA allows the new method to account for the location of the close relative to the high–low range. The author describes a trading system that combines the AMA and KAMA, suggesting that the combination may reduce the number of whipsaws relative to using either moving average by itself.

The indicator is coded exactly as it is described by Vitali Apirine (including the usage of high and low prices for adapting)

Usage :

It can be used as any regular moving average (or, for the users of KAMA - Perry Kaufman's AMA, as a "faster" substitute of KAMA)

![](https://c.mql5.com/18/291/cb__45.png)

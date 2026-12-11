# Range weighted average

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-11-11T18:27Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23186
- **Fichiers** : `Range_weighted_average.mq5`

> Range weighted average - average that uuse the current volatility for weighted average calculation

## Description

**Theory :**

Almost all averages can be made as an average with a generalized formula that could be simply written down as : sum of price\**(something)* / sum of *(something)*. The usual averages that we have are simple moving average (SMA, where the *(something)* is always equal to 1), linear weighted moving average (LWMA, where the *(something)* depends on the calculation length), volume weighted average (where the *(something)* depends on the current volume) and some more ...

**This version :**

This version is using the range (high-low) of the bar it is calculated for as the *weight.* That way the bars with higher volatility are getting more emphasized and the response to price changes at those bars is accelerated. Basically, as almost all weighted averages, it is similar to simple moving average with an important difference at the times of high ranges where this indicator is much "faster" than the SMA

**Usage :**

You can use the color changes of this indicators as signals

![](https://c.mql5.com/18/290/cb__21.png)

# Adaptive deviation

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-08-15T19:08Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/26384
- **Fichiers** : `Adaptive_deviation.mq5`

> Adaptive (ema) deviation

## Description

By definition, the **Standard Deviation** (**SD**, also represented by the Greek letter sigma **σ** or the Latin letter s) is a measure that is used to quantify the amount of variation or dispersion of a set of data values. In technical analysis we usually use it to measure the level of current volatility.

Standard Deviation is based on Simple Moving Average calculation for mean value. The built-in MetaTrader 5 Standard Deviation can change that and can use one of the 4 basic types of averages for calculations. This version is not doing that. It is, instead, using the properties of EMA to calculate what can be called a new type of deviation, and since it is based on EMA, we shall call it EMA deviation. And added to that, Perry Kaufman's efficiency ratio is used to make it adaptive (since all EMA type calculations are nearly perfect for adapting)

The difference when compared to standard is significant - not just because of ema usage, but the efficiency ratio is making it a "bit more logical"  in very volatile market coditions

![](https://c.mql5.com/18/292/cb__95.png)

[![](https://c.mql5.com/18/292/example__192.png)](https://c.mql5.com/18/292/example__191.png "https://c.mql5.com/18/84/example__2.PNG")

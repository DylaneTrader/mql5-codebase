# Adaptive efficiency ratio EMA

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-12-25T14:04Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23857
- **Fichiers** : `Adaptive_ER_EMA.mq5`

> Adaptive efficiency ratio EMA

## Description

**Theory :**

Efficiency ratio was invented by Perry Kaufman as a measure of volatility and as a way of making some calculations adaptive. In his adaptive moving average he uses 3 periods for calculation which makes it a bit "cryptic" and, by all means, not so simple to use. This version is simplifying the whole thing without an intention to clone the KAMA indicator - but with an intention to use the efficiency ratio for adapting the average calculations and to use only two parameters for that :

* period
* price

No other parameters needed

**Usage :**

It can be used as any other moving average type indicator

![](https://c.mql5.com/18/291/cb__79.png)

**PS:**

This type of adapting tends to produce smoother slopes than the EMA. The interesting is that the reaction to high volatility is very fast and after that the produced results remains smooth. At the example bellow, the colored line is this one and the gray line is the "classical" ema using same price and period

[![](https://c.mql5.com/18/291/example__31.png)](https://c.mql5.com/18/291/example__30.png "https://c.mql5.com/18/79/example.png")

# Normalized RSI

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-12-29T15:10Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23941
- **Fichiers** : `RSI_qnormalized0.mq5`

> Normalized RSI

## Description

**Theory :**

RSI (Relative Strength Index) is already normalized. Hence, making a normalized RSI seems like a nonsense ... if it was not for the "flattening" property of RSI. The RSI tends to be flatter and flatter as we increase the calculating period - to the extent that it becomes unusable for levels trading if we increase calculating periods anywhere over the broadly recommended period 8 for RSI. In order to make that (calculating period) have less impact to significant levels usage of RSI trading style in this version a sort of a "raw stochastic" (min/max) normalization is applied

**Usage :**

As any other RSI - with an exception that it is more responsive to the fixed levels usage

![](https://c.mql5.com/18/291/cb__89.png)

**PS:**

The "big picture" example comparing the normalized RSI (upper, colored line) and regular RSI (lower gray line), bot using same parameters and period 32

[![](https://c.mql5.com/18/291/example__43.png)](https://c.mql5.com/18/291/example__42.png "https://c.mql5.com/18/79/example__6.png")

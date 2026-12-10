# Dual differentiator adaptive EMA

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-01-19T12:25Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/24221
- **Fichiers** : `DD_adaptive_EMA.mq5`

> Dual differentiator adaptive EMA

## Description

**Theory :**

This is an EMA (Exponential Moving Average) that is using Dual Differentiator (published here : [Dual Differentiator](/en/code/24220)) for adapting.

**Usage :**

It can be used as normal EMA, with a twist : the dual differentiator is a sort of "hard coded" to certain periods, hence changing the filter does not change the value of the dual differentiator too much. The mode that produces better results is using the minimal change value for adjusting (see the lower example). In any case some experimenting is strongly advised

![](https://c.mql5.com/18/291/cb__159.png)

The comparison of the dual differentiator and dual differentiator adaptive ema when minimal change parameter is adjusted :

[![](https://c.mql5.com/18/291/example__87.png)](https://c.mql5.com/18/291/example__86.png "https://c.mql5.com/18/79/example__28.png")

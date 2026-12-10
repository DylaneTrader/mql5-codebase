# MACD with on-chart SR levels

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-01-19T10:54Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/24219
- **Fichiers** : `MACD_6srn.mq5`

> MACD with on-chart SR levels

## Description

**Theory :**

This is the MACD indicator with an addition of on chart support resistance levels. Three choices of color (and SR levels) change are available :

* color change on zero cross
* color change on macd slope change
* color change on macd to signal line cross

**Usage** :

It can be used in any mode usual to MACD

![](https://c.mql5.com/18/291/cb__155.png)

**PS:**

The SR lines are using close price of the bar where the signal happens. That largely coincides to sell signals and, if you add the spread, to buy signals, hence it is probably helpful to see those as a possible order entries in a quick way

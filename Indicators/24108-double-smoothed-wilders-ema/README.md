# Double smoothed Wilders EMA

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-01-10T19:35Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/24108
- **Fichiers** : `Double_smoothed_Wilders_EMA.mq5`

> Double smoothed Wilders EMA

## Description

**Theory :**

Welles Wilder was frequently using one "special" case of EMA (Exponential Moving Average) that is due to that fact (that he used it) sometimes called Wilder's EMA. The difference from EMA is the following :

> > EMA formula = price today \* K + EMA yesterday \* (1-K) where K = 2 / (N+1)
> >
> > Wilder EMA formula = price today \* K + EMA yesterday (1-K) where K =1/N
> >
> > Where N = the number of periods.

  

One more property that is not visible from the above formulas is that the Wilder's EMA is equal (value wise) to Smoothed Moving Average (SMMA) even though the calculation is different.This version is adding double smoothing to Wilder's EMA in order to make it "faster" (it is more responsive to market prices than the original) and is still keeping very smooth values

**Usage :**

It can be used as any regular moving average

![](https://c.mql5.com/18/291/cb__127.png)

**PS:**

A comparison of DS Wilder's EMA (colored line) and SMMA (gray line)

[![](https://c.mql5.com/18/291/example__59.png)](https://c.mql5.com/18/291/example__58.png "https://c.mql5.com/18/79/example__14.png")

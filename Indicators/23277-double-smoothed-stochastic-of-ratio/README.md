# Double smoothed stochastic of ratio

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-11-18T15:38Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23277
- **Fichiers** : `DSS_ratio.mq5`

> Double smoothed stochastic of ratio

## Description

**Theory:**

Unlike the double smoothed stochastic itself (that was originally published here : [Double Smoothed Stochastic](/en/forum/290483/unread#unread)), the "ratio" part of this version can be traced back to Walter Bressert - he uses it as an oscillator, but since that way of calculating (EMA(short)/EMA(long)) is known for long time before that, only the ratio is added to the indicator name.

**This version:**

Instead of using "raw" price, it is using the ratio of fast EMA / slow EMA of the price. The difference may seem small, but the results are quite different in some cases than when using "raw" prices, hence some experimenting with the ratio is advised.

**Usage:**

You can use the change of the color as signals.

![](https://c.mql5.com/18/290/cb__41.png)

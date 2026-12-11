# Range weighted EMA

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-11-12T12:35Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23197
- **Fichiers** : `Range_weighted_EMA.mq5`

> Range weighted exponential moving average (EMA)

## Description

**Theory:**

Range weighted exponential moving average (EMA) is, unlike the "regular" range weighted average (originally published here : [Range Weighted Average](/en/code/23186)) calculated in a different way. Even though the basis - the range weighting - is the same, the way how it is calculated is completely different. By definition this type of EMA is calculated as a ratio of EMA of price\*weight / EMA of weight. And the results are very different and the two should be considered as completely different types of averages. The higher than EMA to price changes responsiveness when the ranges increase remains in this EMA too and in those cases this EMA is clearly leading the "regular" EMA.

**Usage:**

You can use it as any other average (including the usage of the color change as signals).

![](https://c.mql5.com/18/290/cb__25.png)

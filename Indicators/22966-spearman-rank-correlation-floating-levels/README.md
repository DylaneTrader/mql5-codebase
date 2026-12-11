# Spearman rank correlation - floating levels

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-10-28T21:33Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22966
- **Fichiers** : `Spearman_rank_fl.mq5`

> Spearman rank correlation - with floating levels

## Description

Usually when Spearman rank is used, it is coupled with some fixed levels that, once when crossed, should indicate high "strength" of correlation (positive or negative, does not matter). This version is a Spearman rank correlation with an addition of floating levels to be used instead of using fixed level as a measure of high or low correlation ratio.

![](https://c.mql5.com/18/289/cb__165.png)

**Theory:**

A nonparametric (distribution-free) rank statistic proposed by Spearman in 1904 as a measure of the strength of the associations between two variables (Lehmann and D'Abrera 1998). The Spearman rank correlation coefficient can be used to give an [R-estimate](http://mathworld.wolfram.com/R-Estimate.html "http://mathworld.wolfram.com/R-Estimate.html"), and is a measure of monotone association that is used when the distribution of the data make Pearson's correlation coefficient undesirable or misleading.

The Spearman rank correlation coefficient is defined by

![](https://c.mql5.com/18/289/cb__1.gif)

where is the difference in statistical rank of corresponding variables, and is an approximation to the exact correlation coefficient.

**Usage:**

You can use the color change as a signal.

PS: the "big picture" example that can show why it seems that floating levels are adding to the estimation when Spearman rank is used.

[![](https://c.mql5.com/18/289/cb__167.png)](https://c.mql5.com/18/289/cb__166.png "https://c.mql5.com/18/76/cb__58.png")

|  |
| --- |
|  |

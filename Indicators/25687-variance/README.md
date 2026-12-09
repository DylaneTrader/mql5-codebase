# Variance

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-05-30T15:04Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/25687
- **Fichiers** : `Variance_aWelfordz.mq5`

> Variance (Welfords method for computing)

## Description

> The standard deviation is a measure of how much a dataset differs from its mean; it tells us how dispersed the data are. A dataset that’s pretty much clumped around a single point would have a small standard deviation, while a dataset that’s all over the map would have a large standard deviation.
>
> Given a sample the standard deviation is defined as the square root of the ***variance***

Here you can find a Welford’s method for computing (single pass method) that avoids errors in some cases (if the variance is small compared to the square of the mean, and computing the difference leads *catastrophic cancellation* where significant leading digits are eliminated and the result has a large relative error)

![](https://c.mql5.com/18/292/cb__83.png)

[![](https://c.mql5.com/18/292/example__168.png)](https://c.mql5.com/18/292/example__167.png "https://c.mql5.com/18/83/example__12.png")

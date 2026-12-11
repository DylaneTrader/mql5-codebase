# Volume weighted moving average

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-11-05T15:18Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23075
- **Fichiers** : `Volume_weighted_MA.mq5`

> Volume weighted moving average

## Description

**Theory:**

Volume weighted moving average is similar to some other weighted averages, except that it is using the  volumes for weighting the prices. That way the price when the volume (tick volume or real volume) is high is more emphasized than the price where the volume is low.

**Usage:**

Chose the volume type which you wish to use for volumes.You can chose:

* tick volumes
* real volumes

If your broker does not have real volumes, the indicator will assume that the volume is equal to 1 and in that case the average will be the same as SMA (Simple Moving Average). In all the other cases, it will depend on the underlying volumes.

![](https://c.mql5.com/18/290/cb__80.png)

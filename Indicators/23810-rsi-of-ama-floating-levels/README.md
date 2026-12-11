# RSI of AMA - floating levels

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-12-22T09:39Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23810
- **Fichiers** : `RSI_of_AMA_2flg.mq5`

> RSI of AMA - floating levels

## Description

**Theory :**

The usage of RSI (Relative Strength Index) started for, mainly, two reason :

* to filter out insignificant price changes
* to emphasize the RSI values (to eliminate, if possible, the "flattening" property of RSI when longer calculation periods are used)

This version is using the Adaptive Moving Average by Vitali Apirine for that purpose. But, in order to make it more usable (since the color change of the slope change or some fixed level cross tend to be "not-so-usable" signals) this version adds floating levels to the indicator.

**Usage :**

It can be used in a same way as any Ris(oma) indicator or as any Rsi itself. Or you can use color changes as signals

![](https://c.mql5.com/18/291/cb__67.png)

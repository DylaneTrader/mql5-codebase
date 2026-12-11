# AMA smoothed RSI - floating levels

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-12-22T09:40Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23811
- **Fichiers** : `AMA_smoothed_RSI_xfl8.mq5`

> AMA smoothed RSI - floating levels

## Description

**Theory :**

Some might think that using smoothing prior to rsi calculation is the same as smoothing the rsi value. As a vivid example, you can compare this version (when the RSI is smoothed after the calculation) to the version that uses (smoothed prices (originally published here : [RSI of AMA](/en/code/23808) ). As you can see they are quite different in a lot of ways. And it also shows why a "generalized" AMA was needed (now it can calculate smoothed value of any other value, not just of price).. But, in order to make it more usable (since the color change of the slope change or some fixed level cross tend to be "not-so-usable" signals) this version adds floating levels to the indicator.

**Usage :**

It can be used in a same way as any Ris(oma) indicator or as any Rsi itself. Or you can use color changes as signals

![](https://c.mql5.com/18/291/cb__69.png)

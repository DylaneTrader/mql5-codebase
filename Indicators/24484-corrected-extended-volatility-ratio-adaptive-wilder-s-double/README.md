# Corrected extended (volatility ratio adaptive) Wilder's double smoothed ema - multi time frame version

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2019-02-04T21:50Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/24484
- **Fichiers** : `Corr_Wilder_EMA_gflwpvraytmtfn.mq5`

> Corrected extended (volatility ratio adaptive) Wilder's double smoothed ema - multi time frame version

## Description

**Theory :**

The original (with detailed description) was posted here : [Corrected Extended Wilder's Double Smoothed EMA](/en/code/24434). As it is described in the post, is is using volatility ratio for adapting the double smoothed Wilder's EMA. Adapting is making it more responsive to market changes and thus producing signals sooner (on average). This version is adding multi time frame to the indicator. Multi time frames are having, apart from all the standard multi time frames that can be used in metatrader 5, 3 additional "time frames" :

> > * first higher time frame (first time frame higher than the current chart time frame)
> > * second higher time frame (second time frame higher than the current chart time frame)
> > * third higher time frame (third time frame higher than the current chart time frame)

**Usage :**

You can use color changes as signals

![](https://c.mql5.com/18/291/cb__229.png)

[![](https://c.mql5.com/18/291/example__183.png)](https://c.mql5.com/18/291/example__182.png "https://c.mql5.com/18/80/example__46.png")

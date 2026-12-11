# MACD slope divergence

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-11-21T17:49Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23340
- **Fichiers** : `MACD_slope_divergence.mq5`

> MACD slope divergence

## Description

**Theory :**

The idea for this type of divergence checking was explained here : [RSI Slope Divergence](/en/code/23339) . More information can be found at the original post

**This indicator :**

It is using the linear regression channel on MACD in this case. Even though the MACD tends to "mimic" the price changes better than some other indicators, using longer periods for linear regression channel seems to produce usable results, hence the default period for linear regression channel in this indicator is set to 100. Some experimenting is advised though

**Usage :**

The same way as any divergence seeking indicator - as soon as you see the changed color of the channel middle line, you can take any action you usually do when there is a divergence.

![](https://c.mql5.com/18/290/cb__53.png)

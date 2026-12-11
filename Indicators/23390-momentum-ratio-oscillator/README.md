# Momentum ratio oscillator

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-11-26T18:30Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23390
- **Fichiers** : `Momentum_ratio_oscillator.mq5`

> Momentum ratio oscillator

## Description

**Theory :**

The indicator is calculating a smoother value of momentum ratio (current value compare to previous value) using a series of ema calculations for smoothing. The result is a bit similar to some already existing indicators (like the volume zone or price zone oscillators), but that comes from the usage of the ema for smoothing (ema produces that "smooth step like" results when the values change suddenly) - the math used for those is completely different.

**Usage :**

In this version you can use either color changes or levels crosses (since the indicator is bound to 0 to 1 range) as signals

![](https://c.mql5.com/18/290/cb__89.png)

**The "big picture" example :**

[![](https://c.mql5.com/18/290/example__27.png)](https://c.mql5.com/18/290/example__26.png "https://c.mql5.com/18/77/example__12.png")

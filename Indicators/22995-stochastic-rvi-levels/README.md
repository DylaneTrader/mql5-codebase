# Stochastic RVI - levels

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-10-30T20:07Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22995
- **Fichiers** : `Stochastic_RVI_lvl.mq5`

> Stochastic RVI - levels

## Description

**Theory:**

Stochastic RVI was originally described by John Ehlers. in order to provide some signaling capabilities other than some fixed levels crossing, he used what is called a stochastic RVI trigger. That trigger is actually an "ema in disguise" - but which we can not control. Also, that trigger line tends to work OK for short tern but will produce far too much signals for an attempt to use the stochastic RVI in a longer term estimate.

**This version:**

Instead of using self adjusting levels instead of that trigger line. That introduces "neutral" state too and should help in filtering out some of the false signals.

**Usage:**

You can use the color change as a signal.

![](https://c.mql5.com/18/289/cb__177.png)

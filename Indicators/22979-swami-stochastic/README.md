# Swami stochastic

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-10-29T20:33Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22979
- **Fichiers** : `Swami_stochastic.mq5`

> Swami stochastic

## Description

**Theory:**

In the March 2012 issue of TASC John Ehlers was describing the swami charts (indicators) again.

**This version:**

In addition to drawing colored zones, this indicator has what the original does not have : the "generic" stochastic (that is a type of average of all the stochastics calculated to display the "swami" zones). Without that generic stochastic it is virtually impossible to use any value as a criteria for some trend assessment (unless we consider the color as that, but with swami charts that can be quite difficult sometimes).

**Usage:**

Ehlers advises to use colors, but I strongly advise that you use the values of the "generic" stochastic for trend estimation.

![](https://c.mql5.com/18/289/cb__171.png)

**PS:** Swami charts are not "CPU friendly". Take care of the settings for that reason.

# Stochastic of average(s)

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-11-15T19:43Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23244
- **Fichiers** : `Stochastic_of_average.mq5`

> Stochastic of average(s)

## Description

**Theory:**

Stochastic oscillator is usually used on prices. But sometimes that produces much noise. Some filtering methods can be used (like this: [Stochastic of Filtered Price](/en/code/23243)).

**This version:**

This version adds an option to use averages for that purpose instead. The averages types that can be used:

> > * simple moving average(SMA)
> > * exponential moving average (EMA)
> > * smoothed moving average (SMMA)
> > * linear weighted moving average (LWMA)

**Usage:**

You can use the color change or some custom level crosses as signals.

![](https://c.mql5.com/18/290/cb__33.png)

# Stochastic of average (on chart)

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-12-28T12:05Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23922
- **Fichiers** : `Stochastic_of_average_xon_chartb.mq5`

> Stochastic of average (on chart)

## Description

**Theory :**

Stochastic oscillator is usually used on prices. But sometimes that produces much noise. Some filtering methods can be used (like this : [Stochastic of Filtered Price](/en/code/23243)).

**This version :**

This version adds an option to use averages for that purpose instead. The averages types that can be used :

> > * simple moving average(SMA)
> > * exponential moving average (EMA)
> > * smoothed moving average (SMMA)
> > * linear weighted moving average (LWMA)

Also, this version is made to be displayed directly on the main chart, instead of being displayed in its own sub-window

**Usage :**

You can use the color change as signals (there are 3 color change modes added for that purpose)

![](https://c.mql5.com/18/291/cb__87.png)

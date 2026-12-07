# AIS Central Axis

- **Catégorie** : Indicators
- **Auteur** : [Aleksej Poljakov](https://www.mql5.com/en/users/aleksej1966)
- **Publié** : 2025-12-15T13:39Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/66029
- **Fichiers** : `AIS_Central_Axis.mq5`

> The indicator implements one of the non-linear smoothing algorithms

## Description

This indicator implements the nonlinear smoothing algorithm of HiLo type. Its main difference from the classical algorithm is that it processes extrema of the initial time series. An example of the indicator operation is shown in the figure.

[![](https://c.mql5.com/18/171/EURUSDH1__1.png)](https://c.mql5.com/18/171/EURUSDH1.png "https://c.mql5.com/18/171/EURUSDH1.png")

The indicator has only one parameter:

***iPeriod*** - period of the indicator.

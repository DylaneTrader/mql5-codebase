# Vortex_Trend

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-11-20T12:49Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23007
- **Fichiers** : `Vortex_Trend.mq5`

> Vortex Trend indicator

## Description

Vortex Trend signal indicator. The indicator is based on [Vortex](/en/code/21115) indicator. It displays the colored diagram of the trend direction in a separate chart window.

There are five inputs:

* **Vortex period** - Vortex indicator calculation period
* **Upper limit of the filtering range**
* **Lower limit of the filtering range**
* **Use Vortex smoothing** - use smoothing of Vortex lines (Yes/No)
* **Smoothing** - Vortex indicator lines smoothing period

* Bullish trend (green signal pointers)  
  When the line +VI of Vortex indicator exceeds**Upper limit of the filtering range** (default is 110) and  
  When the line -VI of Vortex indicator is less than**Lower limit of the filtering range** (default is 90)

* Bearish trend (red signal pointers)  
  When the line -VI of Vortex indicator exceeds **Upper limit of the filtering range** (default is 110) and  
  When the line +VI of Vortex indicator is less than **Lower limit of the filtering range** (default is 90)

* In any other cases, it is considered that there is no trend (gray warning pointers)

*If smoothing is enabled (****Use Vortex smoothing** = Yes), the indicator's smoothed SMA lines with 'Smoothing' period are taken into account.*

![](https://c.mql5.com/18/289/Vortex_Trend__1.png)

Fig. 1. Vortex Trend

![](https://c.mql5.com/18/289/Vortex_Trend1__1.png)

Fig. 2. Vortex Trend + Vortex

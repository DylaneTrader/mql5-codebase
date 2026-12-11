# Smoothed_Momentum

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-18T19:09Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22610
- **Fichiers** : `Smoothed_Momentum.mq5`

> Smoothed Momentum indicator

## Description

Smoothed Momentum indicator is a smoothed momentum.

There are five inputs:

* **Momentum period** - calculation period
* **Use smoothing** (Yes/No)
* **Smoothing period**
* **Smoothing method**
* **Applied price** - Momentum calculation price

Calculation:

* If Use smoothing = Yes  
  Momentum = MA(Mom, Smoothing period, Smoothing method)

* otherwise  
  Momentum = Mom

where:

Mom = 100.0 \* MA / PMA

MA - SMA(Applied price, 1)

PMA - SMA(Applied price) Momentum period back

![](https://c.mql5.com/18/289/Smoothed_Momentum_y__1.png)

Fig. 1. Smoothed Momentum, Use smoothing = Yes

![](https://c.mql5.com/18/289/Smoothed_Momentum_n__1.png)

Fig. 2. Smoothed Momentum, Use smoothing = No

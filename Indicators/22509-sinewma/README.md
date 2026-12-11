# SineWMA

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-18T19:15Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22509
- **Fichiers** : `SineWMA.mq5`

> Sine Weighted MA indicator

## Description

Sine Weighted Moving Average indicator is a sine-weighted moving average.

It has two configurable parameters:

* **Period** - calculation period
* **Applied price**

Calculation:

SineWMA = Sum / Weight

where:

Sum= Price[i-N+1] \* Sin(PI\*(N)/(N+1)) + Price[i-N+2] \* Sin(PI\*(N-1)/(N+1)) + … + Price[i] \* Sin(PI\*1/(N+1))  
Weight = Sin(PI\*(N)/(N+1)) + Sin(PI\*(N-1)/(N+1)) + … + Sin(PI\*1/(N+1))

![](https://c.mql5.com/18/288/SineWMA__1.png)

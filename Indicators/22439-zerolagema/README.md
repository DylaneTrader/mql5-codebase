# ZeroLagEMA

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-18T19:20Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22439
- **Fichiers** : `ZeroLagEMA.mq5`

> Zero-Lag EMA indicator

## Description

Zero-Lag Exponential Moving Average indicator is an exponential moving average with the minimum delay.

It has two configurable parameters:

* **Period** - calculation period
* **Applied price**

Calculation:

ZeroLagEMA = Alpha \* (2.0\*AppliedPrice-LagAppliedPrice) + (1.0-Alpha) \* PrevZeroLagEMA

where:

Alpha = 2.0 / (Period+1)  
Lag = Ceil((Period-1)/2.0)  
LagAppliedPrice - AppliedPrice on Lag bar

![](https://c.mql5.com/18/288/ZeroLagEMA__1.png)

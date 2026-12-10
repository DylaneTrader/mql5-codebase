# Price_Momentum_Oscillator

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-28T13:09Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22709
- **Fichiers** : `Price_Momentum_Oscillator.mq5`

> Indicator Price Momentum Oscillator

## Description

Indicator Price Momentum Oscillator. It is based on the double-smoothed rate of change (ROC).

It has three adjustable parameters:

* **Period one** - primary smoothing period
* **Period two** - secondary smoothing period
* **Signal period** - signal line smoothing period

Calculations:

PMO = Smoothing2

Signal = AvgPMO

where:

Smoothing1 = (Raw1 - PrevSmoothing1) \* sm1+PrevSmoothing1  
Smoothing2 = (Raw2 - PrevSmoothing2) \* sm2+PrevSmoothing2

Raw1 = (((Close / PrevClose) \* 100.0) - 100.0)  
Raw2 = 10.0 \* Smoothing1

sm1 =2.0/Period one  
sm2 = 2.0/Period two

AvgPMO = EMA(PMO, Signal period)

![](https://c.mql5.com/18/289/Price_Momentum_Oscillator__1.png)

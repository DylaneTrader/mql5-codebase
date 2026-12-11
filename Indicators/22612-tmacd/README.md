# TMACD

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-18T19:09Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22612
- **Fichiers** : `TMACD.mq5`

> TMACD indicator

## Description

Triangular Moving Average Convergence/Divergence oscillator - MACD based on [TriMA](/en/code/20437).

It has four inputs:

* **Fast TriMA period** - fast TriMA period
* **Slow TriMA period** - slow TriMA period
* **Signal period** - signal line period
* **Applied price**

Calculation:

TMACD = SMA(FastMA, PeriodFast) - SMA(SlowMA, PeriodSlow))

Signal = SMA(TMACD, Signal period)

where:

FastMA = SMA(Applied price, PeriodFast)

SlowMA = SMA(Applied price, PeriodSlow)

PeriodFast = Floor(Fast TriMA period/2)+1

PeriodSlow = Floor(Slow TriMA period/2)+1

![](https://c.mql5.com/18/289/TMACD__1.png)

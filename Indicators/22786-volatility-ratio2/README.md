# Volatility_Ratio2

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-28T12:59Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22786
- **Fichiers** : `Volatility_Ratio2.mq5`

> Indicator Volatility Ratio2

## Description

Oscillator Volatility Ratio2 is the second version of indicator [Volatility Ratio](/en/code/20868).

If the values exceed 2, the current trend reversal probability is high.

It has three adjustable parameters:

* **Period** - calculation period
* **Threshold** - the threshold level
* **Show alerts** - show data on exceeding the threshold level

Calculations:

VR = TR / EMATR

where:

TR = Max(Max(High-Low, Abs(High-PrevClose)), Abs(PrevClose-Low))

EMATR = EMA(TR, Period)

![](https://c.mql5.com/18/289/Volatility_Ratio2__1.png)

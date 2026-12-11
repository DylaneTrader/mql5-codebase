# Volatility2Step

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-11-20T12:51Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22963
- **Fichiers** : `Volatility2Step.mq5`

> A simple indicator that calculates rounded volatility of a financial asset. Volatility is calculated in points based on the maximum and minimum prices

## Description

**Real author:**

Eva Ruft

A simple indicator that calculates rounded volatility of a financial asset. Volatility is calculated in points based on the maximum and minimum prices.

The volatility is calculated using a simple MA as the sum of the maximum prices for the averaging period minus the sum of minimal prices for the same period. The resulting value is converted into points and rounded according to the coordinate grid step defined by the ***StartLevel*** and ***LevelsStep*** input values.

**Inputs:**

```
//+-----------------------------------+
//|   INDICATOR INPUT PARAMETERS      |
//+-----------------------------------+
input  ENUM_MA_METHOD   MAType=MODE_SMA;           // smoothing method
input uint              VolatilityPeriod=5;        // indicator period
input int               Shift=0;                   // horizontal indicator shift in bars
input uint              LevelsTotal=20;            // number of levels
input uint              StartLevel=100;            // initial level
input uint              LevelsStep=100;            // distance between levels
input color             LevelsColor=clrDarkOrange; // color of levels
```

![Fig. 1. Volatility2Step indicator](https://c.mql5.com/18/289/picture__95.png "Fig. 1. Volatility2Step indicator")

**Fig. 1.** **Volatility2Step** indicator

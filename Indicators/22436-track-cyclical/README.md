# Track_Cyclical

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-18T19:21Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22436
- **Fichiers** : `Track_Cyclical.mq5`

> Track Cyclical indicator

## Description

Track Cyclical oscillator displays percentage price change relative to its moving average.

The indicator has nine adjustable parameters:

* **Period** - calculation period
* **Method** - calculation method
* **Applied price**
* **Exceptional overbought** - overbought area in the area of exceptional fluctuations
* **Abnormal overbought** - overbought area in the area of abnormal fluctuations
* **Normal overbought** - overbought area in the area of normal fluctuations
* **Normal oversold** - oversold area in the area of normal fluctuations
* **Abnormal oversold** - oversold area in the area of abnormal fluctuations
* **Exceptional oversold** - oversold area in the area of exceptional fluctuations

Calculation:

TC = 100.0 \* (Applied price-MA) / MA

where:

MA - SMA(Applied price,Period,Method)

![](https://c.mql5.com/18/288/Track_Cyclical__1.png)

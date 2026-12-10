# RSI_Oscillator_Histo

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-28T12:58Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22801
- **Fichiers** : `RSI_Oscillator_Histo.mq5`

> RSI Histogram Oscillator

## Description

RSI Histogram Oscillator displays a smoothed difference of two different-period RSIs as a colored histogram.

It has three adjustable parameters:

* **Fast RSI period**
* **Slow RSI period**
* **Smoothing** - period of smoothing the difference between two RSIs

Calculations:

OscRSI = SMA(RAW, Smoothing)

where:

RAW = FastRSI - SlowRSI

FastRSI = RSI(Fast RSI period)  
SlowRSI = RSI(Slow RSI period)

![](https://c.mql5.com/18/289/RSI_Oscillator_Histo__1.png)

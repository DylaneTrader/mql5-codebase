# Pivot_Fibs_Custom_Arr

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-12-28T13:04Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22758
- **Fichiers** : `Pivot_Fibs_Custom_Arr.mq5`

> A set of Fibo levels (pivot points), based on candles of a timeframe specified in the inputs, made in the form of labels

## Description

**Real author:**

Archer Trading, LLC

A set of Fibo levels (pivot points), based on candles of a timeframe specified in the inputs, made in the form of labels.

```
//+----------------------------------------------+
//|  INDICATOR INPUT PARAMETERS                  |
//+----------------------------------------------+
input ENUM_TIMEFRAMES TimeFrame=PERIOD_H12;           // Chart period
input double FiboRatio1=0.99;
input double FiboRatio2=0.382;
input double FiboRatio3=0.618;
input int Shift=0;                                    // Horizontal indicator shift in bars
```

This indicator was first implemented in MQL4 and published in the [Code Base at mql4.com](/en/code/7284) on November 30, 2007.

![Fig.1. Indicator Pivot_Fibs_Custom_Arr](https://c.mql5.com/18/289/picture__7.png "Fig.1. Indicator Pivot_Fibs_Custom_Arr")  

Fig.1. Indicator Pivot\_Fibs\_Custom\_Arr

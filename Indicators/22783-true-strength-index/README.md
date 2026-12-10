# True_Strength_Index

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-28T13:00Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22783
- **Fichiers** : `True_Strength_Index.mq5`

> Indicator True Strength Index

## Description

True Strength Index oscillator.

It has four adjustable parameters:

* **First smoothing period** - primary smoothing period
* **Second smoothing period** - secondary smoothing period
* **Overbought** - overbought level
* **Oversold** - oversold level

Calculations:

TSI = 100.0 \* UDM2 / ADM2

where:

UDM2 = EMA(UDM1, Second smoothing period)  
ADM2 = EMA(ADM1, Second smoothing period)

UDM1 = EMA(UDM, First smoothing period)  
ADM1 = EMA(ADM, First smoothing period)

UDM = Close - PrevClose  
ADM = ABS(UDM)

![](https://c.mql5.com/18/289/True_Strength_Index__1.png)

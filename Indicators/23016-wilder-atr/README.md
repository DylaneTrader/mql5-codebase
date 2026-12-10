# Wilder_ATR

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:29Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23016
- **Fichiers** : `Wilder_ATR.mq5`

> Indicator Wilder ATR

## Description

Wilder ATR is an average true range by J. Welles Wilder

It has two adjustable parameters:

* **Period** - calculation period
* **Method** - the method of smoothing

Calculations:

Wilder ATR = MA(TR, Period, Method)

where:

TR (True Range) = Maximum(HL, HC, LC)  
HL = High-Low  
HC = Abs(High-PrevClose)  
LC = Abs(Low-PrevClose)

![](https://c.mql5.com/18/290/Wilder_ATR__1.png)

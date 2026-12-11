# DSS

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-18T19:16Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22501
- **Fichiers** : `DSS.mq5`

> Double Smoothed Stochastic indicator

## Description

Double Smoothed Stochastic is a stochastic smoothed twice.

There are five inputs:

* **Period** - calculation period
* **EMA period** - ЕМА ratio calculation period
* **Signal period** - signal line period
* **Overbought** - overbought level
* **Oversold** - oversold level

Calculation:

DSS = coeff \* Mit+(1.0-Coeff) \* PrevDSS

Signal = EMA(DSS, Signal period)

where:

Coeff = 2.0 / (1.0+EMA period)  
Mit = Delta \* 100.0 / (MaxRAW-MinRAW)  
Delta = RAW - Min  
MaxRAW, MinRAW - maximum and minimum RAW values in the Period range  
RAW = Coeff \* MitHL+(1.0-Coeff) \* PrevRAW  
MitHL = DeltaCL \* 100.0 / (MaxH-MinL)  
DeltaCL = Close - MinL  
MaxH, MinL - High and Low prices in the Period range

![](https://c.mql5.com/18/288/DSS__1.png)

# MACD_Osmax

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-02-07T09:00Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23536
- **Fichiers** : `MACD_Osmax.mq5`

> Indicator MACD OsmaX

## Description

Oscillating indicator MACD OsmaX is a modification of the classical MACD.

It has five adjustable parameters:

* **Fast EMA period** - fast EMA calculation period
* **Slow EMA period** - slow EMA calculation period
* **Signal period** - signal line calculation period
* **OsmaX** - OsMA factor
* **Applied price** - calculation price

Calculations:

MACD   = FastMA - SlowMA  
Signal = AvgMACD  
OsMA   =(MACD - Signal) \* OsmaX

where:

FastMA - EMA(Applied price, Fast EMA period)  
SlowMA - EMA(Applied price, Slow EMA period)  
AvgMACD- EMA(MACD ,Signal period)

![](https://c.mql5.com/18/291/MACD_Osmax__1.png)

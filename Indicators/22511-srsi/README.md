# SRSI

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-18T19:15Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22511
- **Fichiers** : `SRSI.mq5`

> Slow RSI indicator

## Description

Slow Relative Strength Index was described in Stock&Commodities (July 2015).

It has six input parameters:

* **Period** - calculation period
* **Smoothing** - smoothing period
* **Applied price**
* **Overbought** - overbought level
* **Middle level** - middle level
* **Oversold** - oversold level

Calculation:

SRSI = 50.0 \* (1.0+ChgRatio)

where:

ChgRatio =NetChgAvg / TotChgAvg  
TotChgAvg = PrevTotChgAvg + SF \* (Abs(Change) - PrevTotChgAvg)  
NetChgAvg = PrevNetChgAvg + SF \* (Change - PrevNetChgAvg)  
Change= MA - PrevMA  
SF = 1.0 / Period

MA - EMA(Applied price, Smoothing)

![](https://c.mql5.com/18/288/SRSI__1.png)

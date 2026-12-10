# On_Screen_MACD

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:29Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23005
- **Fichiers** : `On_Screen_MACD.mq5`

> Indicator On screen MACD

## Description

The On screen MACD indicator is drawn on the main price chart. Slow ЕМА is used as the zero line.

It has four adjustable parameters:

* **Fast EMA period**
* **Slow EMA period**
* **Signal period** - signal line calculation period
* **Applied price** - price used for calculation

Calculations:

MACD = EMA(Applied price, Fast EMA period)  
Zero = EMA(Applied price, Slow EMA period)  
Signal = Zero + SMA(RAW, Signal period)  
Histogram = Zero + MACD - Signal

where:

RAW = MACD - Zero

![](https://c.mql5.com/18/289/On_Screen_MACD__1.png)

![](https://c.mql5.com/18/289/On_Screen_MACD1__1.png)

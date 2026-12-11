# ADX_Trend

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-18T19:11Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22592
- **Fichiers** : `ADX_Trend.mq5`

> ADX Trend indicator

## Description

ADX Trend signal indicator analyzes the values of three ADX indicators and sets signal pointers.

There are seven configurable parameters:

* **First ADX period** - first ADX calculation period
* **Second ADX period** - second ADX calculation period
* **Third ADX period** - third ADX calculation period
* **Lelel 1** - first ADX threshold level
* **Level 2** - second ADX threshold level
* **Applied price**
* **Signal point anchor** - signal pointers' anchor point

+ **High/Low** - by High/Low signal levels
+ **Open** - by Open prices of signal colors

Signal pointers are set if:

ADX1\_1 < ADX1\_0 и ADX2\_1 < ADX2\_0 и ADX3\_1 < ADX3\_0 и ADX1\_0 > Lelel 1 и ADX2\_0 > Level 2

* If DMI > 0, bearish (red) signal pointer is set

* If DMI < 0, bullish (green) signal pointer is set

where:

ADX1\_1, ADX1\_0 - ADX(First ADX period, MAIN\_LINE)  on bar 1 and 0  
ADX2\_1, ADX2\_0 - ADX(Second ADX period, MAIN\_LINE) on bar 1 and 0  
ADX3\_1, ADX3\_0 - ADX(Third ADX period, MAIN\_LINE) on bar 1 and 0

DMI = PDI - MDI  
PDI = ADX(First ADX period, PLUSDI\_LINE)  
MDI = ADX(First ADX period, MINUSDI\_LINE)

![](https://c.mql5.com/18/288/ADX_Trend_hl__1.png)

Fig. 1. ADX Trend, pointers to High/Low

![](https://c.mql5.com/18/288/ADX_Trend_op__1.png)

Fig. 2. ADX Trend, pointers to Open

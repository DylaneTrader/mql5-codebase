# MACD_Flat_Trend

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-18T19:16Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22507
- **Fichiers** : `MACD_Flat_Trend.mq5`

> MACD Flat Trend indicator

## Description

MACD Flat Trend indicator is a signal indicator based on MACD.

It has four inputs:

* **MACD fast EMA period** - fast EMA MACD calculation period
* **MACD slow EMA period** - slow EMA MACD calculation period
* **MACD signal period** - MACD signal line calculation period
* **Applied price** - MACD calculation price

Calculation:

* If the signal line is below MACD and MACD is above zero, the **green** label is set
* If the signal line is above MACD and MACD is below zero, the **red** label is set
* Otherwise, the **gray** label is used

![](https://c.mql5.com/18/288/MACD_Flat_Trend_2__1.png)

![](https://c.mql5.com/18/288/MACD_Flat_Trend_3__1.png)

![](https://c.mql5.com/18/288/MACD_Flat_Trend_4__1.png)

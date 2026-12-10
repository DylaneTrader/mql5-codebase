# Mirror_RSI

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-28T13:10Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22686
- **Fichiers** : `Mirror_RSI.mq5`

> Indicator Mirror RSI

## Description

Oscillating indicator Mirror RSI displays the forward and reverse difference of two RSIs and the signal line.

It has six adjustable parameters:

* **First RSI period** - first RSI calculation period
* **First RSI applied price** - first RSI applied price
* **Second RSI period** - second RSI calculation period
* **Second RSI applied price** - second RSI applied price
* **Signal period** - signal line calculation period
* **Signal method** - signal line calculation method

Calculations:

Ascending = RSI1 - RSI2  
Descending = RSI2 - RSI1  
Signal = AvgRSI

where:

RSI1 = RSI(First RSI applied price, First RSI period)  
RSI2 = RSI(Second RSI applied price, Second RSI period)  
AvgRSI = MA(RSI1, Signal period, Signal method)

![](https://c.mql5.com/18/289/Mirror_RSI_1__1.png)

![](https://c.mql5.com/18/289/Mirror_RSI_2__1.png)

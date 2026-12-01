# Area MACD

- **Catégorie** : Experts
- **Auteur** : [Vladimir Karputov](https://www.mql5.com/en/users/barabashkakvn)
- **Publié** : 2018-07-13T15:11Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/21124
- **Fichiers** : `Area_MACD.mq5`

> An unorthodox approach to indicator MACD: The EA calculates the indicator's area displayed above and below zero line.

## Description

An unorthodox approach to indicator MACD: The EA calculates the indicator's area displayed above and below zero line.

Depending on parameter "Reverse signal", either BUY or SELL positions will be opened.

Inputs:

* Stop Loss (in pips) - stop loss value
* Take Profit (in pips) - take profit value
* Trailing Stop (in pips) - trailing
* Trailing Step (in pips) - trailing step
* Lots (or "Lots">0 and "Risk"==0 or "Lots"==0 and "Risk">0) - lot size is set manually
* Risk (or "Lots">0 and "Risk"==0 or "Lots"==0 and "Risk">0) - lot size is calculated dynamically
* Number of bars to search for the area of the indicators - amount of bars, on which the indicator's area is calculated
* Reverse signal

//--- MACD parameters

* period for Fast average calculation
* period for Slow average calculation
* period for their difference averaging
* type of price

Lot size calculation method impact: Whether the lot size is constant or dynamic

![Area MACD Lot](https://c.mql5.com/18/285/Area_MACD_Lot__1.png "Area MACD Lot")

Fig. 1. Constant lot size

![Area MACD Risk](https://c.mql5.com/18/285/Area_MACD_Risk__1.png "Area MACD Risk")

Fig. 2. Dynamic lot size

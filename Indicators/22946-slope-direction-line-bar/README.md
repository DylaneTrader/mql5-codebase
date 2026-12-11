# Slope_Direction_Line_Bar

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-11-20T12:53Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22946
- **Fichiers** : `Slope_Direction_Line_Bar.mq5`

> Slope Direction Line / Moving Average confirmation bars indicator

## Description

Trend-following Slope Direction Line / Moving Average confirmation bars signal indicator is an equivalent of [Slope Direction Line / Moving Average confirmation candles](/en/code/22945) indicator. It compares direction of two moving averages: [Moving Average](https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/ma "https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/ma") and [Slope Direction Line](/en/code/21674) and displays colored signal pointers in a separate window. Their colors correspond to the match/mismatch of Slope Direction Line and Moving Average lines direction.

It has six input parameters:

* **MA period** - Moving Average calculation period
* **MA method** - Moving Average calculation method
* **MA applied price** - Moving Average calculation price
* **SDL period** - Slope Direction Line calculation period
* **SDL method - Slope Direction Line calculation method**
* **SDL applied price** - Slope Direction Line calculation price

* If Moving Average and Slope Direction Line are directed upwards:

+ the green signal pointer is set

* If Moving Average and Slope Direction Line are directed downwards:

+ the red signal pointer is set

* In any other case, the gray signal pointer is placed.

*[Slope Direction Line](/en/code/21674) indicator is not required - it is calculated by the indicator independently.*

![](https://c.mql5.com/18/289/Slope_Direction_Line_Bar__1.png)

Fig. 1. Slope Direction Line / Moving Average  confirmation bars

![](https://c.mql5.com/18/289/Slope_Direction_Line_Bar2__1.png)

Fig. 2. Slope Direction Line / Moving Average  confirmation bars + Slope Direction Line / Moving Average confirmation candles

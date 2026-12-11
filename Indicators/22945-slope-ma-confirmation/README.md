# Slope_MA_Confirmation

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-11-20T12:53Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22945
- **Fichiers** : `Slope_MA_Confirmation.mq5`

> Slope Direction Line / Moving Average confirmation candles indicator

## Description

Trend indicator. The indicator displays the lines and compares direction of two moving averages: [Moving Average](https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/ma "https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/ma") and [Slope Direction Line.](/en/code/21674) If the indicator lines coincide, the price chart displays colored candles.

It has six input parameters:

* **MA period** - Moving Average calculation period
* **MA method** - Moving Average calculation method
* **MA applied price** - Moving Average calculation price
* **SDL period** - Slope Direction Line calculation period
* **SDL method - Slope Direction Line calculation method**
* **SDL applied price** - Slope Direction Line calculation price

* If Moving Average and Slope Direction Line are directed upwards:

+ If the candle is bullish, it is colored in green.
+ If the candle is bearish, it is colored in light-green

* If Moving Average and Slope Direction Line are directed downwards:

+ If the candle is bearish, it is colored in red.
+ If the candle is bullish, it is colored in light-red

* In any other case, colored candles are not drawn.

*[Slope Direction Line](/en/code/21674) indicator is not required - it is calculated by the indicator independently.*

![](https://c.mql5.com/18/289/Slope_MA_Confirmation__1.png)

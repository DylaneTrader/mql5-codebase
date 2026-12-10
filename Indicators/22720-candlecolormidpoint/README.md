# CandleColorMidPoint

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-28T13:05Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22720
- **Fichiers** : `CandleColorMidPoint.mq5`

> Indicator Colored Middle Point of Candles

## Description

Indicator Colored Middle Point of Candle, like indicator [Candle's Middle Point](/en/code/22719), displays the middle point of the candle, but it colors the middle point of each candle depending on the candle type, bullish or bearish.

It has two adjustable parameters:

* **Middle point for** - display the middle point for

+ **Candle** - candles
+ **Body** - candle body

* **Dots type** - the candle middle point dots type:

+ **Smallest Dot** - the smallest dot
+ **Small Dot** - cmall dot
+ **Big Dot** - big dot
+ **Small Square** - small square
+ **Big Square** - big square
+ **Small Diamond** - small diamond
+ **Big Diamond** - big diamond
+ **Cross** - cross

Calculations:

* For the middle point of a candle:  
  Point = (High + Low) / 2.0

* For the middle point of the candle body:  
  Point = (Open + Close) / 2.0

If the candle is bullish, its middle point is blue. If it is bearish, its middle point is red

![](https://c.mql5.com/18/289/CandleColorMidPoint_hl__1.png)

Fig.1. Middle point for = Candle

![](https://c.mql5.com/18/289/CandleColorMidPoint_oc__1.png)

Fig. 2. Middle point for = Body

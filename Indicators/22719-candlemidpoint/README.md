# CandleMidPoint

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-28T13:05Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22719
- **Fichiers** : `CandleMidPoint.mq5`

> Indicator Candle's Middle Point

## Description

Indicator Candle's Middle Point displays the middle point of a candle.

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

![](https://c.mql5.com/18/289/CandleMidPoint_hl__1.png)

Fig.1. Middle point for = Candle

![](https://c.mql5.com/18/289/CandleMidPoint_oc__1.png)

Fig. 2. Middle point for = Body

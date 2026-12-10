# ComparePrices

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-28T12:59Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22797
- **Fichiers** : `ComparePrices.mq5`

> Indicator Compare Prices

## Description

Indicator Compare Prices uses a non-standard price with a logarithmic calculation.

It displays two lines: the initial Close price (green) and the one calculated based on the algorithm (red).

It has one input parameter:

* **Prices shift** - price shift for logarithm calculation.

Calculations:

MainPrice = Close  
LogPrice = Close / (1.0+LOG10(ShiftClose / Close)

where:

LOG10 - logarithm to base 10  
ShiftClose - Close Prices shift bars back

![](https://c.mql5.com/18/289/ComparePrices1__1.png)

Fig1. Compare Price, Prices shift = 1

![](https://c.mql5.com/18/289/ComparePrices5__1.png)

Fig. 2. Compare Price, Prices shift = 5

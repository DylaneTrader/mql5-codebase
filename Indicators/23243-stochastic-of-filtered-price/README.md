# Stochastic of filtered price

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-11-15T19:37Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23243
- **Fichiers** : `Stochastic_of_filtered_price.mq5`

> Stochastic of filtered price

## Description

**Theory:**

In technical analysis, the **stochastic oscillator** is a momentum indicator that uses support and resistance levels. [Dr. George Lane](https://en.wikipedia.org/wiki/George_Lane_(technical_analysis) "George Lane (technical analysis)") developed this indicator in the late 1950s. The term *stochastic* refers to the point of a current price in relation to its price range over a period of time. This method attempts to predict price turning points by comparing the closing price of a security to its price range.

**This version:**

It is adding an option to use filtered price (originally published and described here : [Filtered price](/en/code/23175)). The result is a bit surprising taking into account the nature of the stochastic oscillator calculation. One would expect to have serious issues since the filtered price produces prolonged periods of same prices to which the stochastic calculation usually does not respond well. But after seeing the results, it seems to be usable and here it is.

**Usage:**

All the usual : you can use it in any mode as the regular stochastic (setting the filter to 0 produces stochastic (main) line of close/close price, all the others can not be reproduced with the regular stochastic oscillator). Also you can use the color changes as signals.

![](https://c.mql5.com/18/290/cb__31.png)

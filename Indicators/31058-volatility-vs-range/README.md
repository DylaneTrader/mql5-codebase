# Volatility vs Range

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2020-09-16T08:19Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/31058
- **Fichiers** : `Volatility_x_Range.mq5`

> This indicator shows the amount of price movement within a certain time, compared to the actual price movement range. Good to detect consolidation areas, as well as new trends being formed

## Description

This Indicator is the Price Range Divided by the Sum of ALL candles within a certain amount of periods defined by user.  
  
It has only has 2 inputs:

* The amount of candles to be considered
* Weather it should show the range in effect (Blue Horizontal Lines) to the screen or not .

[![](https://c.mql5.com/18/294/1836319777380__3.png)](https://c.mql5.com/18/294/1836319777380__2.png "https://c.mql5.com/18/93/1836319777380.png")

Its main output on the separate scree, shows the main calculation:

* Lower numbers, closer to 0 indicate consolidation zones, where price keeps moving up and down, within a range. (Better for scalping EA, Grid EA or any EA that needs price to go back and forth without getting out of that range)
* Higher numbers, closer to 1, mean price movement is increasing the movement range, when defining a new trend, for example.

[![](https://c.mql5.com/18/294/938933217382__4.png)](https://c.mql5.com/18/294/938933217382__3.png "https://c.mql5.com/18/93/938933217382.png")

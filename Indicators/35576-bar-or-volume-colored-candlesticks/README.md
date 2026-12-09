# Bar or Volume Colored Candlesticks

- **Catégorie** : Indicators
- **Auteur** : [Mateus Matucuma Teixeira](https://www.mql5.com/en/users/brmateus2)
- **Publié** : 2021-07-08T20:55Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/35576
- **Fichiers** : `Volume_Candles.mq5`

> Volume Colored Candlestick with Bollinger Bands as the Standard Deviation

## Description

Volume Colored Candlestick with Bollinger Bands as the Standard Deviation

Changelog

v1.02b: Hotfix for static int chartBars, where it would be forever the first call value of Bars(Symbol(), PERIOD\_CURRENT) and would not update thereafter (guarantees that invalid candles are not visible)

v1.02a:

Guarantee that Invalid Bars don't have Invalid Chart Data (hide uncalculable Bars), also check for Minimum Bars

Fix Gradients not showing from Bar 0 until iPeriod

[![](https://c.mql5.com/18/295/Volume_Candles__3.png)](https://c.mql5.com/18/295/Volume_Candles__2.png "https://c.mql5.com/18/98/Volume_Candles.png")

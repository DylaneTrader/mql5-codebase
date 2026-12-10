# TMS_Arrows

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-28T13:00Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22779
- **Fichiers** : `TMS_Arrows.mq5`

> TMS Arrows indicator

## Description

TMS Arrows signal indicator. It is based on three indicators: Heiken Ashi, Stochastic and [Traders Dynamic Index](/en/code/22777).

The indicator has eight configurable parameters:

* **TDI RSI period**
* **TDI RSI applied price**
* **TDI Volatility band period**
* **TDI RSI smoothing period**
* **TDI RSI smoothing method**
* **TDI Signal smoothing period**
* **TDI Signal smoothing method**
* **Signal point anchor**:

+ **High/Low** - on High and Low prices
+ **Open** - on Open price

*The green bullish label is set if:*

1. The green TDI line crosses the red signal TDI line upwards
2. Stochastic moves upwards
3. 1 st or 2 nd  Heiken Ashi candle is bullish

The red *bearish* *signal label is placed if:*

1. The green TDI line crosses the red signal TDI line downwards
2. Stochastic moves downwards
3. 1 st or 2 nd Heiken Ashi candle is bearish

![](https://c.mql5.com/18/289/TMS_Arrows__1.png)

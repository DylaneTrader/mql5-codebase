# RSI_Of_MA

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-18T19:10Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22603
- **Fichiers** : `RSI_Of_MA.mq5`

> RSI of MA indicator

## Description

RSI of MA is an exponentially smoothed RSI based on exponential moving average data.

It has six input parameters:

* **Source EMA period** - initial EMA calculation period
* **Source applied price** - initial EMA calculation price
* **RSI period** - RSI calculation period
* **EMA of RSI period** - smoothing EMA period
* **Overbought** - overbought level
* **Oversold** - oversold level

Calculation:

RSIofMA = EMA(RSI, EMA of RSI period)

where:

RSI - RSI(SrcMA, RSI period)

SrcMA - EMA(Source applied price, Source EMA period)

![](https://c.mql5.com/18/289/RSI_Of_MA__1.png)

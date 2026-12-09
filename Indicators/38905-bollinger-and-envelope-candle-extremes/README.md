# Bollinger and Envelope candle extremes

- **Catégorie** : Indicators
- **Auteur** : [Paul Conrad Carlson](https://www.mql5.com/en/users/paultraderone)
- **Publié** : 2022-04-07T11:50Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/38905
- **Fichiers** : `bb_envelope_indicator.mq5`

> Candle close above/below BB & Envelopes

## Description

**Mt5 indicator alerts for bollinger band and envelope extremes occurring at the same time.**

* **Buy signal alerts occur when**

1. A bullish candle has formed below both the lower bollinger band and the lower envelope
2. Bar must open and close below both these indicators.

* **Sell signal occur when**

1. A bear bar is formed above the upper bollinger band and upper envelope
2. Bar must open and close above these indicators.

**Inputs variable.**

* Bollinger band period and deviation
* Envelope period and deviation

**Full alerts**

* Push
* audible
* email

This indicator draws arrows only buy and sell,

does not draw bollinger and envelope onto the chart.

![a](https://c.mql5.com/18/295/Screenshot_4__1.png "a") ![a](https://c.mql5.com/18/295/Screenshot_1__9.png "a") ![a](https://c.mql5.com/18/295/Screenshot_6__1.png "a")

![a](https://c.mql5.com/18/295/Photo_1649303670951_copy_200x200__1.jpg "a")                 [https://www.mql5.com/en/users/paultraderone/seller](/en/users/paultraderone/seller)

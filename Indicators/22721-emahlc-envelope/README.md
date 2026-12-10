# EMAHLC_Envelope

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-28T13:05Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22721
- **Fichiers** : `EMAHLC_Envelope.mq5`

> Indicator EMA HLC Envelope

## Description

Indicator EMA HLC Envelope. The indicator displays an exponential moving average calculated at the Close price with two envelopes — the top and the bottom ones calculated as EMA at the High and Low prices, respectively, and signal indicators showing the envelopes breakthrough by the price.

The indicator has one adjustable parameter:

* **Period** - calculation period

*If the candle Close price breaks through the upper envelope, the blue signal pointer is placed on the High price of the candle.   
If the candle Close price breaks through the lower envelope, the red signal pointer is placed on the Low price of the candle.*

![](https://c.mql5.com/18/289/EMAHLC_Envelope__1.png)

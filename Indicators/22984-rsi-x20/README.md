# RSI_X20

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-11-20T12:49Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22984
- **Fichiers** : `RSI_X20.mq5`

> Twenty RSI indicators in a single window.

## Description

**Real author:**

Ivan Kornilov

Twenty [RSI](https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/oscillators/relative_strength_index "https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/oscillators/relative_strength_index") indicators in a single window.

```
//+-----------------------------------+
//| Indicator inputs                  |
//+-----------------------------------+
input uint StartRSIPeriod=5;                          // initial period
input uint  step = 1;                                 // period step
input ENUM_APPLIED_PRICE   RSIPrice=PRICE_CLOSE;      // price
```

![Fig. 1. RSI_X20 indicator](https://c.mql5.com/18/289/picture__101.png "Fig. 1. RSI_X20 indicator")

Fig. 1. RSI\_X20 indicator

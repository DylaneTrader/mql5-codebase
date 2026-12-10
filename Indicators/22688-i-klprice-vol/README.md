# i-KlPrice_Vol

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-12-28T13:10Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22688
- **Fichiers** : `i-KlPrice_Vol.mq5`, `SmoothAlgorithms.mqh`

> Oscillator i-KlPrice using volumes

## Description

Oscillator [i-KlPrice](/en/code/1352 "MetaTrader 5 Help → Price Charts, Technical and Fundamental Analysis → Technical Indicators → Oscillators → Relative Strength Index") using volumes.

Calculation formula:

KlPrice\_Vol = KlPrice  \* Volume

Since the smoothing of the final indicator is already in the indicator, multiplying by volume is performed before such smoothing.

Understandably, the overbought/oversold levels must be recalculated in such a modified oscillator by the same formula, considering this additional smoothing, which has been done. In the final version, these levels are not permanent anymore. We used two levels of each, their breakthrough being indicated accordingly.

```
input int                 HighLevel2=+150;          //overbought level 2
input int                 HighLevel1=+20;           //overbought level 1
input int                 LowLevel1=-20;            //oversold level 1
input int                 LowLevel2=-150;           //oversold level 2
```

In the indicator inputs, these levels are represented as the levels of the initial indicator, while multiplying by volumes and smoothing take place at each tick of the indicator.

The indicator uses the classes of library SmoothAlgorithms.mqh (to be copied to terminal\_data\_catalog\MQL5\Include), working with which was described in details in article [Averaging Price Series for Intermediate Calculations without Using Additional Buffers.](/en/articles/180).

![Fig.1. Indicator i-KlPrice_Vol](https://c.mql5.com/18/289/picture__47.png "Fig.1. Indicator i-KlPrice_Vol")

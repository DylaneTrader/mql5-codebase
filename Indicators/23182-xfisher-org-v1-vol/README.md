# XFisher_org_v1_Vol

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2019-01-02T14:33Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23182
- **Fichiers** : `SmoothAlgorithms.mqh`, `XFisher_org_v1_Vol.mq5`

> The XFisher_org_v1 oscillator implemented as a color histogram, using volumes

## Description

The [XFisher\_org\_v1](/en/code/22819 "MetaTrader 5 Reference → Price Charts, Technical and Fundamental Analysis → Use of Technical Indicators → Oscillators → Relative Strength Index") oscillator implemented as a color histogram, using volumes

Calculation formula:

XFisher\_org\_v1\_Vol = MovingAverage( 100 \* Fisher \* Volume )

For quite understandable reasons, the recalculation of overbought and oversold levels in such a modified oscillator should be performed using the same formula. In the final version, these levels are no longer permanent.

```
input int HighLevel=+150;                         // Overbought level
input int LowLevel1=-150;                         // Oversold level
```

In the indicator input parameters, these levels are represented as levels of the source Fisher\_org\_v1 indicator multiplied by 100, and then these levels are multiplied at each indicator tick by volumes smoothed according to the same formula.

The indicator uses SmoothAlgorithms.mqh library classes (copy it to <terminal\_data\_folder>\MQL5\Include). The use of the classes is described in details in the article ["Averaging Price Series for Intermediate Calculations Without Using Additional Buffers"](/en/articles/180).

![Fig.1. The XFisher_org_v1_Vol indicator](https://c.mql5.com/18/290/picture__25.png "Fig.1. The XFisher_org_v1_Vol indicator")   

Fig.1. The XFisher\_org\_v1\_Vol indicator

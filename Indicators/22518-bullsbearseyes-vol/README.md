# BullsBearsEyes_Vol

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-12-18T19:15Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22518
- **Fichiers** : `BullsBearsEyes_Vol.mq5`

> BullsBearsEyes oscillator displayed as a color histogram, using volumes

## Description

[BullsBearsEyes](/en/code/776 "MetaTrader 5 Reference → Price Charts, Technical and Fundamental Analysis → Use of Technical Indicators → Oscillators → Relative Strength Index") oscillator displayed as a color histogram, using volumes.

Calculation formula:

BullsBearsEyes Vol = ( BullsBearsEyes \* 100 - 50) \* Volume

For quite understandable reasons, the recalculation of overbought and oversold levels in such a modified oscillator should be performed using the same formula. In the final version, these levels are no longer permanent. Two levels with the appropriate breakout indication were used.

```
input int    HighLevel2=+25;                        // overbought level 2
input int    HighLevel1=+10;                        // overbought level 1
input int    LowLevel1=-10;                         // oversold level 1
input int    LowLevel2=-25;                         // oversold level 2
```

In the indicator input parameters, these levels are additionally multiplied by 100 and shifted by the levels of 50 of the source BullsBearsEyes, and then multiplied by volumes at each indicator tick.

![Fig. 1. BullsBearsEyes_Vol indicator](https://c.mql5.com/18/288/picture__55.png "Fig. 1. BullsBearsEyes_Vol indicator")  

Fig. 1. BullsBearsEyes\_Vol indicator

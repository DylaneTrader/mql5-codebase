# TRiX candles with Keltner channel

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-11-06T21:56Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23096
- **Fichiers** : `TRIX_candles_with_Keltner_channel.mq5`

> TRiX candles with Keltner channel

## Description

**Theory:**

The indicator is using 4 TRiX ( Triple Exponential Moving Averages Oscillator) values: of open, close, high and low to construct candles of this indicator. That produces quite a smooth result (which is not a surprise since the TRix itself is smooth) that seems to be usable in trading. To further help in trend estimation, an additional Keltner channel (calculated from TRiX candles, not from symbol prices) is calculated and drawn on the same chart.

**Usage:**

You can use the color change as signals and you can use the Keltner channel values to possibly filter out some false signals.

![](https://c.mql5.com/18/290/cb__5.png)

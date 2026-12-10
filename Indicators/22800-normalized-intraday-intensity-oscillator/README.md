# Normalized_Intraday_Intensity_Oscillator

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-28T12:58Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22800
- **Fichiers** : `Normalized_Intraday_Intensity_Oscillator.mq5`

> Indicator Normalized Intraday Intensity Oscillator

## Description

John Bollinger's Normalized Intraday Intensity Oscillator.

It has one input parameter:

* **Period** - calculation period

Calculations:

NII = SMA(SUMM, Period) / AvgVOL \* 100.0

where:

AvgVOL = SMA(VOL, Period)  
SUMM = (2.0 \* Close-High-Low) / (High-Low) \* VOL

VOL - tick volume

![](https://c.mql5.com/18/289/Normalized_Intraday_Intensity_Oscillator__1.png)

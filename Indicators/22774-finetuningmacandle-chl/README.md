# FineTuningMACandle_Chl

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-12-28T13:01Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22774
- **Fichiers** : `FineTuningMACandle_Chl.mq5`, `SmoothAlgorithms.mqh`

> Indicator FineTuningMACandle with two colored channels based on standard deviations from the High and Low of the indicator candles

## Description

[FineTuningMACandle](/en/code/22685) indicator with two colored channels based on standard deviations from High and Low of the indicator candles. For a normal display of the indicator, check the "Chart on foreground" checkbox in the chart properties.

```
//+----------------------------------------------+
//|  INDICATOR INPUT PARAMETERS                  |
//+----------------------------------------------+
input uint   FTMA=10;
input double rank1=2;
input double rank2=2;
input double rank3=2;
input double Shift1=1;
input double Shift2=1;
input double Shift3=1;
input int PriceShift=0; // vertical shift of the indicator in points
input uint Gap=10;                                     //unconsidered gap in points
input uint BBLength=10;                                // Bollinger period                                                   
input double BandsDeviation=1.0;                       // deviation
```

The indicator uses the classes of library SmoothAlgorithms.mqh (to be copied to the <terminal\_data\_directory>\MQL5\Include folder). The use of the classes was described in detail in article [Averaging Price Series for Intermediate Calculations without Using Additional Buffers](/en/articles/180).

![Fig1. FineTuningMACandle_Chl indicator](https://c.mql5.com/18/289/picture__21.png "Fig1. FineTuningMACandle_Chl indicator")

Fig1. FineTuningMACandle\_Chl indicator

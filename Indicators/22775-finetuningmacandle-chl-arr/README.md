# FineTuningMACandle_Chl_Arr

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-12-28T13:01Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22775
- **Fichiers** : `FineTuningMACandle_Chl_Arr.mq5`, `SmoothAlgorithms.mqh`

> FineTuningMACandle_Chl indicator replaces signal candles with signal flags, which are visually more convenient in most cases

## Description

[FineTuningMACandle\_Chl](/en/code/22685) indicator replaces signal candles with signal flags, which are visually more convenient in most cases.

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
input uint ArraySymb=108;                              // Symbol for signal labels
```

To replace the values of the last input, use the [Wingdings font symbols](/en/docs/constants/objectconstants/wingdings) table.

The indicator uses the classes of library SmoothAlgorithms.mqh (to be copied to the <terminal\_data\_directory>\MQL5\Include folder). The use of the classes was described in detail in article [Averaging Price Series for Intermediate Calculations without Using Additional Buffers](/en/articles/180).

![Fig1. FineTuningMACandle_Chl_Arr indicator](https://c.mql5.com/18/289/picture__23.png "Fig1. FineTuningMACandle_Chl_Arr indicator")

Fig1. FineTuningMACandle\_Chl\_Arr indicator

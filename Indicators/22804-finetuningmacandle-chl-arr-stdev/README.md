# FineTuningMACandle_Chl_Arr_StDev

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-12-28T12:58Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22804
- **Fichiers** : `FineTuningMACandle_Chl_Arr_StDev.mq5`, `SmoothAlgorithms.mqh`

> Indicator FineTuningMACandle_Chl_Arr that additionally indicates the trend strength with colored dots, based on the standard deviation algorithm

## Description

Indicator [FineTuningMACandle\_Chl\_Arr](/en/code/22775) that additionally indicates the trend strength with colored dots, based on the standard deviation algorithm.

If the standard deviation of the FineTuningMACandle\_Chl\_Arr centerline is between the values of parameters dK1 and dK2, then a small colored dot appears on the moving average. Its color is relevant to the current trend direction.

```
input double dK1=1.5;  // Square-law filter coefficient 1
input double dK2=2.5;  // Square-law filter coefficient 2
```

If the standard deviation becomes higher than the value of input dK2, then the dot increases in size. Thus, we get three levels of trend strength indicated.

1. Weak — no dots;
2. Medium — small colored dots;
3. Strong — big colored dots.

The initial indicator candle color is passed by the signal line color.

The indicator uses the classes of library SmoothAlgorithms.mqh (to be copied to <terminal\_data\_directory>\MQL5\Include). The use of the classes was thoroughly described in article [Averaging Price Series for Intermediate Calculations without Using Additional Buffers](/en/articles/180).

![Fig1. Indicator FineTuningMACandle_Chl_Arr_StDev](https://c.mql5.com/18/289/picture__27.png "Fig1. Indicator FineTuningMACandle_Chl_Arr_StDev")

Fig1. Indicator FineTuningMACandle\_Chl\_Arr\_StDev

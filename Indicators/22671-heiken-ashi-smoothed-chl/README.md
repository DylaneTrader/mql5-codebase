# Heiken_Ashi_Smoothed_Chl

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-12-28T13:11Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22671
- **Fichiers** : `Heiken_Ashi_Smoothed_Chl.mq5`, `SmoothAlgorithms.mqh`

> Indicator Heiken_Ashi_Smoothed with two color-filled channels built on mean-square deviations from the High and the Low of the indicator candles

## Description

Indicator [Heiken\_Ashi\_Smoothed](/en/code/481) with two color-filled channels built on mean-square deviations from the High and the Low of the indicator candles. For the indicator to be displayed correctly, you should check the Chart on Top checkbox in the chart properties.

```
input Smooth_Method HMA_Method=MODE_JJMA;              //Averaging method
input int HLength=30;                                  //depth of averaging                    
input int HPhase=15;                                   //averaging parameter,
//---- for a JJMA ranging within -100 ... +100, it affects the quality of the transition process;
//---- For VIDIA, it is the CMO period, while for AMA it is the slow moving average period
input uint BBLength=10;                                //Bollinger period                                                   
input double BandsDeviation=1.0;                       //deviation
```

The indicator uses the classes of library SmoothAlgorithms.mqh (to be copied to terminal\_data\_catalog\MQL5\Include), working with which was described in details in article [Averaging Price Series for Intermediate Calculations without Using Additional Buffers](/en/articles/180).

![Fig.1. Indicator Heiken_Ashi_Smoothed_Chl](https://c.mql5.com/18/289/picture__41.png "Fig.1. Indicator Heiken_Ashi_Smoothed_Chl")

Fig.1. Indicator Heiken\_Ashi\_Smoothed\_Chl

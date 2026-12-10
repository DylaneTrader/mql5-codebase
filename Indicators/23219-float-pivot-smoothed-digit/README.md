# Float_Pivot_Smoothed_Digit

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2019-01-02T14:35Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23219
- **Fichiers** : `Float_Pivot_Smoothed_Digit.mq5`, `SmoothAlgorithms.mqh`

> The Float_Pivot_Digit indicator with the smoothing of input timeseries used in calculations. The timeseries smoothing parameters are determined by the indicator input variables

## Description

**Original author:**

Nick A. Zhilin

The [Float\_Pivot\_Digit](/en/code/23217 "https://www.metatrader5.com/en/terminal/help/indicators/trend_indicators/bb") indicator with the smoothing of input timeseries used in calculations. The timeseries smoothing parameters are determined by the indicator input variables

```
input Smooth_Method     HMA_Method=MODE_SMA_;      //Smoothing method
input uint              HLength=12;                //Smoothing depth
input int               HPhase=100;                //Smoothing parameter
//---- for JJMA within the range of -100 ... +100, it influences the quality of the transition process;
//---- for VIDIA it is a CMO period, for AMA it is a slow average period
```

The indicator uses SmoothAlgorithms.mqh library classes (copy it to terminal\_data\_folder\MQL5\Include). The use of the classes was thoroughly described in the article ["Averaging Price Series for Intermediate Calculations Without Using Additional Buffers"](/en/articles/180).

![Fig.1. The Float_Pivot_Smoothed_Digit indicator](https://c.mql5.com/18/290/picture__41.png "Fig.1. The Float_Pivot_Smoothed_Digit indicator")

Fig.1. The Float\_Pivot\_Smoothed\_Digit indicator

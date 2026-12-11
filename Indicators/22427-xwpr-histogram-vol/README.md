# XWPR_Histogram_Vol

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-12-18T19:22Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22427
- **Fichiers** : `SmoothAlgorithms.mqh`, `XWPR_Histogram_Vol.mq5`

> WPR_Histogram_Vol indicator with additional averaging of the resulting histogram

## Description

[WPR\_Histogram\_Vol](/en/code/22393/202259#!tab=code) indicator with additional averaging of the resulting histogram. A similar averaging is applied to dynamic overbought/oversold levels as well.

```
//+-----------------------------------------+
//|  INDICATOR INPUTS                       |
//+-----------------------------------------+
input uint                WPRPeriod=14;             // indicator period
input ENUM_APPLIED_VOLUME VolumeType=VOLUME_TICK;   // volume 
input int                 HighLevel2=+20;           // overbought level 2
input int                 HighLevel1=+15;           // overbought level 1
input int                 LowLevel1=-15;            // oversold level 1
input int                 LowLevel2=-20;            // oversold level 2
input Smooth_Method       MA_SMethod=MODE_SMA_;     // Averaging method
input uint                MA_Length=12;             // Smoothing depth                    
input int                 MA_Phase=15;              // first smoothing parameter,
//---- for JJMA, changing within -100 ... +100, affects the transient process quality;
//---- for VIDIA this is CMO period, for AMA this is a slow average
input int                 Shift=0;                  // Indicator horizontal shift in bars
```

The indicator uses SmoothAlgorithms.mqh library classes (copy it to <terminal\_data\_folder>\MQL5\Include). The use of the classes was thoroughly described in the article ["Averaging Price Series for Intermediate Calculations Without Using Additional Buffers"](/en/articles/180).

![Fig. 1. XWPR_Histogram_Vol indicator](https://c.mql5.com/18/288/picture__41.png "Fig. 1. XWPR_Histogram_Vol indicator")

Fig. 1. XWPR\_Histogram\_Vol indicator

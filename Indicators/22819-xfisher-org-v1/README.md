# XFisher_org_v1

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-12-28T12:57Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22819
- **Fichiers** : `SmoothAlgorithms.mqh`, `XFisher_org_v1.mq5`

> Fisher indicator with an additional smoothing to eliminate the false intersections of the main and signal lines.

## Description

**Real author:**

TrendLaboratory Ltd.

[Fisher](/en/code/15857) indicator with an additional smoothing for eliminating false intersection of the main and signal lines.

```
//+----------------------------------------------+
//| Indicator input parameters                   |
//+----------------------------------------------+
input uint FLength=7;                             // depth of averaging
input Smooth_Method MA_SMethod=MODE_JJMA;         // Smoothing method
input uint MA_Length=5;                           // Depth of smoothing                    
input int MA_Phase=15;                            // smoothing parameter,
3//---- for JJMA within the range of -100 ... +100 it influences the quality of the transition process;
//---- for VIDIA it is a CMO period, for AMA it is a slow average period                  
input ENUM_APPLIED_PRICE_ IPC=PRICE_CLOSE_;       // price constant
input int Shift=0;                                // Horizontal shift of the indicator in bars
```

The indicator uses the classes of library SmoothAlgorithms.mqh (to be copied to <terminal\_data\_directory>\MQL5\Include). The use of the classes was thoroughly described in article [Averaging Price Series for Intermediate Calculations without Using Additional Buffers](/en/articles/180).

![Fig1. Indicator XFisher_org_v1](https://c.mql5.com/18/289/picture__59.png "Fig1. Indicator XFisher_org_v1")

Fig1. Indicator XFisher\_org\_v1

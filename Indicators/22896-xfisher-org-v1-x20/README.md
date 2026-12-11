# XFisher_org_v1_X20

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-12-28T12:52Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22896
- **Fichiers** : `SmoothAlgorithms.mqh`, `XFisher_org_v1.mq5`, `XFisher_org_v1_X20.mq5`

> Twenty Fisher indicators with extra smoothing in a single window

## Description

Twenty [Fisher indicators with extra smoothing](/en/code/22819) in a single window.

```
//+----------------------------------------------+
//| Indicator input parameters                   |
//+----------------------------------------------+
input uint FLength=3;                             // initial depth of averaging
input uint  step = 1;                             // change step of the averaging depth
input Smooth_Method MA_SMethod=MODE_JJMA;         // Smoothing method
input uint MA_Length=3;                           //Smoothing depth                    
input int MA_Phase=15;                            // smoothing parameter,
3//---- for JJMA within the range of -100 ... +100 it influences the quality of the transition process;
//---- for VIDIA it is a CMO period, for AMA it is a slow average period                  
input ENUM_APPLIED_PRICE_ IPC=PRICE_CLOSE_;       // price constant
```

The indicator uses the classes of library SmoothAlgorithms.mqh (to be copied to <terminal\_data\_directory>\MQL5\Include). The use of the classes was thoroughly described in article [Averaging Price Series for Intermediate Calculations without Using Additional Buffers](/en/articles/180).

For the indicator to work, the **XFisher\_org\_1.ex5** indicator must be added to the <terminal\_data\_directory>\MQL5\Indicators folder.

![Fig1. Indicator XFisher_org_v1_X20](https://c.mql5.com/18/289/picture__83.png "Fig1. Indicator XFisher_org_v1_X20")

Fig1. Indicator XFisher\_org\_v1\_X20

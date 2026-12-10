# Heiken_Ashi_Smoothed_Volatility_Volume

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2019-02-07T08:45Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23372
- **Fichiers** : `Heiken_Ashi_Smoothed_Volatility_Volume.mq5`, `SmoothAlgorithms.mqh`

> Indicator Heiken_Ashi_Smoothed_VolatilityStep without rounding, multiplied by the averaged volumes

## Description

**Real author:**

Eva Ruft

Indicator [Heiken\_Ashi\_Smoothed\_VolatilityStep](/en/code/23205) without rounding, multiplied by the averaged volumes.

```
//+----------------------------------------------+
//|  INDICATOR INPUT PARAMETERS                  |
//+----------------------------------------------+
input Smooth_Method     HMA_Method=MODE_T3;        // Smoothing method
input uint              HLength=12;                // Depth of averaging                    
input int               HPhase=100;                // Parameter of averaging,
3//---- for JJMA within the range of -100 ... +100 it influences the quality of the transition process;
//---- for VIDIA it is a CMO period, for AMA it is a slow average period
input ENUM_APPLIED_VOLUME VolumeType=VOLUME_TICK;  // volume 
input int               Shift=0;                   // horizontal indicator shift in bars
```

The indicator uses SmoothAlgorithms.mqh library classes (copy it to <terminal\_data\_folder>\MQL5\Include). The use of the classes was described in detail in the article ["Averaging Price Series for Intermediate Calculations Without Using Additional Buffers"](/en/articles/180).

![Fig. 1. Indicator Heiken_Ashi_Smoothed_Volatility_Volume](https://c.mql5.com/18/290/picture__92.png "Fig. 1. Indicator Heiken_Ashi_Smoothed_Volatility_Volume")

**Fig.1. In****dicator Heiken\_Ashi\_Smoothed\_Volatility\_Volume**

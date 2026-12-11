# Standard_Deviation_Channels_x3_Cloud

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-12-28T12:52Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22895
- **Fichiers** : `Standard_Deviation_Channels_x3_Cloud.mq5`

> Three standard deviation channels using indicator buffers based on the number of bars defined in the indicator inputs with the channels' background filling.

## Description

**Real author:** Stajer59

Three standard deviation channels using indicator buffers based on the number of bars defined in the indicator inputs with the channels' background filling.

```
//+--------------------------------------------+
//|  INDICATOR INPUT PARAMETERS                |
//+--------------------------------------------+
input uint N_=240;        // number of candles for analysis
input double StdDev1=1.0; // first channel deviation
input double StdDev2=1.5; // second channel deviation
input double StdDev3=2.0; // third channel deviation
input int Shift=0;        // horizontal shift of the indicator in bars
input int PriceShift=0;   // vertical shift of the indicator in points
```

![Fig1. Indicator Standard_Deviation_Channels_x3_Cloud](https://c.mql5.com/18/289/picture__81.png "Fig1. Indicator Standard_Deviation_Channels_x3_Cloud")

Fig1. Indicator Standard\_Deviation\_Channels\_x3\_Cloud

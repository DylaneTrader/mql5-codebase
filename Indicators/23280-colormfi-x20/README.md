# ColorMFI_X20

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2019-01-02T14:40Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23280
- **Fichiers** : `ColorMFI_X20.mq5`

> Twenty MFI indicators displayed in one window. Each line can be colored depending on its position relative to overbought and oversold areas

## Description

**Original author:**

Ivan Kornilov

Twenty [MFI](https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/volume_indicators/money_flow_index "https://www.metatrader5.com/en/mobile-trading/iphone/help/chart/indicators/oscillators/relative_strength_index") indicators displayed in one window. Each line can be colored depending on its position relative to overbought and oversold areas. When launching the indicator, you can change the style and color of only the first indicator line, while the remaining lines will have a similar look.

```
//+-----------------------------------+
//| Indicator input parameters        |
//+-----------------------------------+
input uint StartMFIPeriod=5;                       // initial period
input uint  step = 1;                              // period step
input ENUM_APPLIED_VOLUME VolumeType=VOLUME_TICK;  // volume 
input uint                 HighLevel=60;           // overbought level
input uint                 MidLevel=50;            // middle level
input uint                 LowLevel=40;            // oversold level
```

![Fig.1. The ColorMFI_X20 indicator](https://c.mql5.com/18/290/picture__62.png "Fig.1. The ColorMFI_X20 indicator")

Fig.1. The ColorMFI\_X20 indicator

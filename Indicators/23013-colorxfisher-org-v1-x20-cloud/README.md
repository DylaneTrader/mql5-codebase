# ColorXFisher_org_v1_X20_Cloud

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2018-11-20T12:48Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23013
- **Fichiers** : `ColorXFisher_org_v1_X20_Cloud.mq5`, `SmoothAlgorithms.mqh`, `XFisher_org_v1.mq5`

> XColorFisher_org_v1_X20 indicator featuring background filling in overbought/oversold areas

## Description

[ColorXFisher\_org\_v1\_X20](/en/code/23012) indicator featuring background filling in overbought/oversold areas. Filling size and position are adjustable by inputs

```
input double              HighLevelM=+2.30001;      // maximum overbought level
input double              HighLevel=+1.0001;      // overbought level
input double               MidLevel=0.0;          // middle level
input double               LowLevel=-1.0001;      // oversold level
input double               LowLevelM=-2.3001;      // minimum overbought level
```

When launching the indicator, you can change the style and color of only the first indicator line coming second in the ***indicator inputs*** color tab, while the remaining lines will have a similar look.

The indicator uses SmoothAlgorithms.mqh library classes (copy it to <terminal\_data\_folder>\MQL5\Include). The use of the classes was thoroughly described in the article ["Averaging Price Series for Intermediate Calculations Without Using Additional Buffers"](/en/articles/180).

To provide correct operation of the indicator, place the compiled **XFisher\_org\_v1.ex5** indicator file in terminal\_data\_folder\MQL5\Indicators.

![Fig. 1. ColorXFisher_org_v1_X20_Cloud indicator](https://c.mql5.com/18/290/picture__49.png "Fig. 1. ColorXFisher_org_v1_X20_Cloud indicator")

Fig. 1. ColorXFisher\_org\_v1\_X20\_Cloud indicator

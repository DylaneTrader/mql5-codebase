# ColorPEMA_Digit

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2019-02-07T08:48Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23426
- **Fichiers** : `ColorPEMA_Digit.mq5`, `SmoothAlgorithms.mqh`

> A five-fold exponential moving average that displays the most recent value as a price label with the possibility to round the indicator levels to the required number of orders

## Description

[A five-fold exponential moving average](/en/code/945) that displays the most recent value as a price label with the possibility to round the indicator levels to the required number of orders The number of digits to round is set in the input variable *Digit:*

```
input uint Digit=3; //Number of digits to round to
```

The indicator uses the classes of library SmoothAlgorithms.mqh (to be copied to <terminal\_data\_folder>\MQL5\Include). The use of the classes is described in details in article [Averaging Price Series for Intermediate Calculations without Using Additional Buffers](/en/articles/180).

![Fig. 1. Indicator ColorPEMA_Digit](https://c.mql5.com/18/290/picture__110.png "Fig. 1. Indicator ColorPEMA_Digit")

Fig. 1. Indicator ColorPEMA\_Digit

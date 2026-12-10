# ColorPEMA_Digit_r_HTF

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2019-02-07T08:50Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23437
- **Fichiers** : `ColorPEMA_Digit_r_HTF.mq5`, `SmoothAlgorithms.mqh`, `ColorPEMA_Digit_r.mq5`

> Indicator ColorPEMA_Digit_r with the timeframe selection option in its input parameters, limiting the computer resources used in its calculations within the entire chart and on the current bar

## Description

Indicator [ColorPEMA\_Digit\_r](/en/code/23428) with the timeframe selection option in its input parameters, limiting the computer resources used in its calculations within the entire chart and on the current bar New variables have been added into the indicator's inputs block to optimize the calculations:

```
input ENUM_RECOUNT_MODE RecountMode=FULL_RECOUNT;    // A method to limit the indicator calculations
input uint CountBars=500;                            // number of bars to calculate the indicator
input uint ReCountTime=60;                           // time in seconds between the indicator's calculations
```

Three options are available to limit the calculations:

1. Limiting only the number of bars, on which the indicator is calculated;
2. Limiting in time only the number of recalculations of the indicator's value on the current bar; or
3. Both limitations simultaneously.

It should be taken into consideration that indicator ColorPEMA\_Digit\_r used in receiving trading signals is, in turn, optimized to limit the computer resurces in an absolutely similar manner.

For the indicator to operate, indicator **ColorPEMA\_Digit\_r.ex5** should be added to the **<terminal\_data\_directory>\MQL5\Indicators** folder.

![Fig. 1. Indicator ColorPEMA_Digit_r_HTF](https://c.mql5.com/18/290/picture__116.png "Fig. 1. Indicator ColorPEMA_Digit_r_HTF")

Fig. 1. Indicator ColorPEMA\_Digit\_r\_HTF

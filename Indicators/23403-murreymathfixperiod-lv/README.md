# MurreyMathFixPeriod_Lv

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2019-02-07T08:47Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23403
- **Fichiers** : `GetFontName.mqh`, `Murrey_Math_Lv.mq5`, `MurreyMathFixPeriod_Lv.mq5`

> Indicator of Murrey levels in indicator buffers with the added visual text information on those levels, calculating the levels on a timeframe specified in the inputs

## Description

Indicator of Murrey levels in indicator buffers with the added visual text information on those levels, calculating the levels on a timeframe specified in the inputs.

```
//+----------------------------------------------+ 
//|  INDICATOR INPUT PARAMETERS                  |
//+----------------------------------------------+ 
input ENUM_TIMEFRAMES Timeframe=PERIOD_D1;   //Indicator timeframe for calculating the levels
input int CalculationPeriod=64;              //P calculation period
input int StepBack=0;
input int    FontSize=8;                     //font size
input type_font FontType=Font7;              //font type
input string  LableSirname="Murrey_Math_Lv"; //First part of the graphical objects names
```

The indicator uses the class of library [GetFontName.mqh](/en/code/644) (to be copied to the terminal\_data\_folder\MQL5\Include).

For the indicator to operate, indicator **Murrey\_Math\_Lv.ex5** should be in the **terminal\_directory\MQL5\Indicators** folder .

![Fig. 1. Indicator MurreyMathFixPeriod_Lv](https://c.mql5.com/18/290/picture__104.png "Fig. 1. Indicator MurreyMathFixPeriod_Lv")

Fig. 1. Indicator MurreyMathFixPeriod\_Lv

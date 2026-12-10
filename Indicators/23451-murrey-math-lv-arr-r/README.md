# Murrey_Math_Lv_Arr_r

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2019-02-07T08:54Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23451
- **Fichiers** : `GetFontName.mqh`, `Murrey_Math_Lv_Arr_r.mq5`

> Indicator Murrey_Math_Lv_Arr limiting the computer resources used in calculating and displaying the indicator on the chart

## Description

Indicator [Murrey\_Math\_Lv\_Arr](/en/code/23444) limiting the computer resources used in calculating and displaying the indicator on the chart. The new input variable, CountBars, has been added into the block of the indicator's inputs to optimize the calculations:

```
//+----------------------------------------------+
//|  INDICATOR INPUT PARAMETERS                  |
//+----------------------------------------------+
input int CalculationPeriod=64;              //P calculation period
input int StepBack=0;
input bool ViewFlag=false;
input int    FontSize=8;                     //font size
input type_font FontType=Font7;              //font type
input string  LableSirname="Murrey_Math_Lv"; //First part of the graphical objects names
input PLOT_DRAW_TYPE_ DrawType=DRAW_ARROW_;  //Option of displaying Murrey levels
input uint Arrow=160;                        //Symbol for Murrey levels
input uint ArrowSize=1;                      //Symbol size for Murrey levels
input uint CountBars=500;                    //number of bars to calculate the indicator
input uint ForwardBars=3;                    //number of bars to the right of the chart (maximum CalculationPeriod)
```

To replace the values of characters, use table [Winglings Characters](/en/docs/constants/objectconstants/wingdings).

The indicator uses the class of library [GetFontName.mqh](/en/code/644) (should be copied to the terminal\_data\_folder\MQL5\Include).

The indicator can be displayed both as symbols, with default settings:

![Fig. 1. Indicator Murrey_Math_Lv_Arr_r with the selected option of drawing it with symbols](https://c.mql5.com/18/290/picture_1__15.png "Fig. 1. Indicator Murrey_Math_Lv_Arr_r with the selected option of drawing it with symbols")

Fig. 1. Indicator Murrey\_Math\_Lv\_Arr\_r with the selected option of drawing it with symbols

And as traditional lines at the relevant value of input parameter  **DrawType**:

![Fig. 2. Indicator Murrey_Math_Lv_Arr_r with the selected option of drawing it with lines](https://c.mql5.com/18/290/picture_2__9.png "Fig. 2. Indicator Murrey_Math_Lv_Arr_r with the selected option of drawing it with lines")

Fig. 2. Indicator Murrey\_Math\_Lv\_Arr\_r with the selected option of drawing it with lines

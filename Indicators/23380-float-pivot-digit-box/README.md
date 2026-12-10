# Float_Pivot_Digit_Box

- **Catégorie** : Indicators
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2019-02-07T08:46Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23380
- **Fichiers** : `Float_Pivot_Digit_Box.mq5`, `Float_Pivot_Digit.mq5`

> Displaying the latest closed values of indicator Float_Pivot_Digit with colored rectangles and background filling

## Description

Displaying the latest closed values of indicator Float\_Pivot\_Digit with colored rectangles and background filling.

```
//+----------------------------------------------+
//| Indicator input parameters                   |
//+----------------------------------------------+
input string SirName="Float_Pivot_Digit_Box";       //Object name
input ENUM_TIMEFRAMES Timeframe=PERIOD_D1;          //Indicator timeframe for calculating the indicator
input uint   NumberofBar=1;                         //Bar number to calculate the indicator
input int IPeriod=100;                              //Extremums searching period
input ENUM_APPLIED_PRICE_ IPC=PRICE_MEDIAN_;        //price constant
input uint Digit=2;                                 //number of digits to round to
input bool ShowPrice=true;                          //show price labels
input color Upper_color=clrTeal;                    //Color of the upper price label
input color Middle_color=clrBlue;                   //Color of the middle price label
input color Lower_color=clrMagenta;                 //Color of the lower price label
input uint   BarsTotal=30;                          //number of bars of rectangles
input uint   RightTail=5;                           //shifting the rectangles beyond the zeroth bar to the right in the current chart bars
input color  Color_Res=C'202,255,202';              //Color of the upper box
input color  Color_Sup=C'255,176,255';              //Color of the lower box
```

For the indicator to operate, the **Float\_Pivot\_Digit.ex5** indicator should be added to the <terminal\_data\_directory>\MQL5\Indicators folder.

![Fig. 1. Indicator Float_Pivot_Digit_Box](https://c.mql5.com/18/290/picture__96.png "Fig. 1. Indicator Float_Pivot_Digit_Box")

Fig. 1. Indicator Float\_Pivot\_Digit\_Box

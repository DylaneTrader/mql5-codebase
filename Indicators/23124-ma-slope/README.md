# MA_Slope

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:30Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23124
- **Fichiers** : `MA_Slope.mq5`

> The MA Slope indicator

## Description

MA slope presents the slope of a Moving Average line. The indicator displays a colored Moving Average, the color of which depends on the point value of the MA slope between two key points of the Moving Average.

It has five input parameters:

* **Period** - calculation period
* **Method** - calculation method
* **Applied price** - price used for calculations
* **Slope** - the threshold slope value in points, after which the MA color changes
* **Slope length** - shift in bars of the first key point from the current bar, used to determine the slope value (difference between these points)

Calculation:

MA = MovingAverage(Applied price, Period, Method)

Diff = MA - PrevMA

PrevMA - MovingAverage(Applied price, Period, Method) Slope length bars ago

* If Diff is greater than Slope  
  The MA color is green
* If Diff is less than -Slope  
  The MA color is red
* Otherwise  
  MA is gray

![](https://c.mql5.com/18/290/MA_Slope__1.png)

# Advanced_Fractal_Envelopes

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-02-07T08:48Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23425
- **Fichiers** : `Advanced_Fractal_Envelopes.mq5`

> Indicator Advanced Fractal Envelopes

## Description

Indicator Advanced Fractal Envelopes builds two envelopes on the mean prices of the pre-defined number of upper and lower fractals and the central line.

It has three adjustable parameters:

* **Average** - number of fractals to build a moving average on their prices
* **Show central line** - show the central line
* **Show fractals** - show the fractals

Calculations:

Top     = AvgFractUp  
Bottom  = AvgFractDn  
Central = (AvgFractUp + AvgFractDn) / 2.0

where:

AvgFractUp = SMA(SumAvgUp, Average)  
AvgFractDn = SMA(SumAvgDn, Average)

SumAvgUp - sum of the prices of upper fractals within the Average number  
SumAvgDn - sum of the prices of lower fractals within the Average number

![](https://c.mql5.com/18/290/Advanced_Fractal_Envelopes__1.png)

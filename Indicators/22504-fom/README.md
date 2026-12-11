# FoM

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-18T19:16Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22504
- **Fichiers** : `FoM.mq5`

> Freedom of Movement indicator

## Description

Freedom of Movement oscillator is a price movement indicator with the trend component excluded from its chart.

It has two configurable parameters:

* **Period** - calculation period
* **Method** - calculation method

Calculation:

FoM = (vByM - avF) / sdF

where:

sdF - StdDev(vByM, Period)  
avF - MA(vByM, Period, Method)  
vByM = Vol / Move  
Vol = 1 + 9\*(RV-MinV) / Abs(denomV)  
denomV = MaxV - MinV  
MaxV, MinV - maximum and minimum RV values in the Period range  
Move = 1 + 9\*(aMove-MinM) / Abs(denomM)  
denomM = MaxM-MinM,  
MaxM, MinM - maximum and minimum aMove values in the Period range  
aMove = Abs(Close-PrevClose) / PrevClose  
RV = (Volume-av) / sd  
sd - StdDev(Volume, Period)  
av - MA(Volume, Period, Method)

![](https://c.mql5.com/18/288/FoM__1.png)

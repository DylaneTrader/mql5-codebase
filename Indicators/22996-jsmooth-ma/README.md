# JSmooth_MA

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:29Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22996
- **Fichiers** : `JSmooth_MA.mq5`

> Indicator JSmooth MA

## Description

JSmooth MA is a Moving Average by Mark Jurik.

It has two adjustable parameters:

* **Period** - calculation period
* **Applied price** - calculation price

Calculations:

JSM = PrevJSM + A4

where:

A4 = (A3 - PrevJSM) \* Alpha12 + Alpha2 \* PrevA4  
A3 = A1 + A2  
A2 = (1-Alpha) \* (Applied price - A1) + Alpha \* PrevA2  
A1 = (1-Alpha) \* Applied price + Alpha \* PrevA1

Alpha = 0.45\*(Period-1) / (0.45\*(Period-1)+2)  
Apha2 = Alpha \* Alpha  
Alpha12 = (1-Alpha) \* (1-Alpha)

![](https://c.mql5.com/18/289/JSmooth_MA__1.png)

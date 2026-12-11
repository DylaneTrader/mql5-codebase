# Internal_Strength

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-18T19:21Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22431
- **Fichiers** : `Internal_Strength.mq5`

> Internal Strength indicator

## Description

Internal Strength indicator.

The indicator has three input parameters:

* **RSI period** - RSI calculation period
* **Calculating method** - calculation method

+ **Price** - calculation at High/Low/Close prices
+ **RSI on price** - RSI at High/Low/Close prices

* **Drawing type** - display type

+ **Line** - line
+ **Bars** - bars

Calculation:

IS = Data

where:

* If Calculating method = Price  
   Data = Raw

* If Calculating method = RSI on price  
   Data = RSI(Raw,RSI period)

Raw = (Close-Low)/(High-Low)

![](https://c.mql5.com/18/288/Internal_Strength_rsil__1.png)

Fig. 1. Internal Strength, RSI on price, Line

![](https://c.mql5.com/18/288/Internal_Strength_rsib__1.png)

Fig. 2. Internal Strength, RSI on price, Bars

![](https://c.mql5.com/18/288/Internal_Strength_prl__1.png)

Fig. 3. Internal Strength, Price, Line

![](https://c.mql5.com/18/288/Internal_Strength_prb__1.png)

Fig. 4. Internal Strength, Price, Bars

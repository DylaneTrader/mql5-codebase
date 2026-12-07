# ZigZag WaveSize

- **Catégorie** : Indicators
- **Auteur** : [Ivan Butko](https://www.mql5.com/en/users/capitalplus)
- **Publié** : 2025-08-31T12:41Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/62147
- **Fichiers** : `ZigZag_WaveSize.mq5`

> Modified standard ZigZag indicator with the addition of information about wavelength in pips, levels and different alerts logic

## Description

Development of the previous version of [ZigZag WaveSize MT4](/en/code/49992) indicator  

![](https://c.mql5.com/18/166/GBPAUDH1__1.png)

[![](https://c.mql5.com/18/166/USDJPYM15__1.png)](https://c.mql5.com/18/166/USDJPYM15.png "https://c.mql5.com/18/166/USDJPYM15.png")

[![](https://c.mql5.com/18/166/4661740965241__1.png)](https://c.mql5.com/18/166/4661740965241.png "https://c.mql5.com/18/166/4661740965241.png")

#### **Overall Improvements:**

* Code adaptation for MetaTrader 5
* Optimised work with graphical objects

#### **New:**

* Horizontal levels on extrema
* Selecting the type of levels: horizon/beams/sections
* Liquid levels filter (not broken by price)
* Breakout buffer: setting sensitivity to false breakouts
* Labels customisation and functionality: number, appearance, deleting old labels
* Structure breakdown alerts (BoS)
* Change of motion pattern alerts (ChoCH)

#### **Optimisation:**

* Fix extremum update logic
* Dynamic update of new objects
* Load reduction when bars appear
* Centralised label system

#### **Fixes:**

* Fixed array overruns
* Correct positioning of labels
* Removed duplicate parameters

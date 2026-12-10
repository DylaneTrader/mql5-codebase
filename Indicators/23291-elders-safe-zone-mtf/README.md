# Elders_Safe_Zone_MTF

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:41Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23291
- **Fichiers** : `Elders_Safe_Zone_MTF.mq5`

> The Multi timeframe Elder's Safe Zone indicator

## Description

Multi-timeframe version of [Elder's Safe Zone](/en/code/22929) indicator. Displays Alexander Elder's Safe Zones calculated for three specified timeframes. Elder's Safe Zone calculates the minimum stop loss so that to keep it not far from the price, to protect profit, and not too close to the price, to avoid stop loss activation from noise movements.

It has seven input parameters:

* **ESZ Period** - Safe Zone calculation period
* **Stop factor** - Safe Zone line shift from the price
* **EMA period** - EMA calculation period for defining the price direction
* **Drawing mode** - line drawing mode

+ **Steps** - by steps
+ **Slope** - inclined lines, which connect the values of neighboring bars of specified timeframes

* **First ESZ timeframe** - the timeframe of the first displayed Elder's Safe Zone
* **Second ESZ timeframe** - the timeframe of the second displayed Elder's Safe Zone
* **Third ESZ timeframe** - the timeframe of the third displayed Elder's Safe Zone

![](https://c.mql5.com/18/290/Elders_Safe_Zone_MTF_step__1.png)

Fig.1. Multi timeframe Elder's Safe Zone, Drawing mode = Steps

![](https://c.mql5.com/18/290/Elders_Safe_Zone_MTF_slope__1.png)

Fig.2. Multi timeframe Elder's Safe Zone, Drawing mode = Slope

# Elders_Safe_Zone

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-11-20T12:52Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22929
- **Fichiers** : `Elders_Safe_Zone.mq5`

> Elder's Safe Zone indicator

## Description

Elder's Safe Zone indicator is Alexander Elder's safe zone. The indicator calculates the minimum stop loss size, so that it is not far from the price for maintaining profit, and not too close to the price, so that the noise does not prematurely interferes with stop positions.

The indicator has three input parameters:

* **ESZ Period** - Safe Zone calculation period
* **Stop factor** - Safe Zone line shift from the price
* **EMA period** - EMA calculation period for defining the price direction

![](https://c.mql5.com/18/289/Elders_Safe_Zone__1.png)

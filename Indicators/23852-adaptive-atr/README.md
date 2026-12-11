# Adaptive ATR

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-12-25T12:18Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23852
- **Fichiers** : `Adaptive_ATR.mq5`

> Adaptive ATR

## Description

**Theory :**

Average True Range (ATR) is widely used indicator in many occasions. It is calculated as SMA (Simple Moving Average) of true range (which is calculated as the greatest of the following: current high less the current low, the absolute value of the current high less the previous close and the absolute value of the current low less the previous close).

This version is adding a "twist" to it : it is using Perry Kaufman's Efficiency Ratio to calculate adaptive true range

**Usage :**

It can be used the same way as the usual ATR is used

![](https://c.mql5.com/18/291/cb__73.png)

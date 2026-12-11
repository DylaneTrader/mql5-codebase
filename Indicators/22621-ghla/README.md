# GHLA

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-18T19:08Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22621
- **Fichiers** : `GHLA.mq5`

> GHLA indicator

## Description

Gann HiLo Activator indicator is a simple trend indicator with a colored line.

It has one configurable parameter:

* **Period** - calculation period

Calculation:

* If Direction < 0  
  GHLA = AvgH  
  Line color - red

* otherwise  
  GHLA = AvgL  
  Lien color - green

where:

* If SW = 0  
  Direction = PrevDirection

* otherwise  
  Direction = SW

* If Close > AvgH  
  SW = 1

* If Close < AvgL  
  SW =-1

* otherwise  
  SW = 0

AvgH = SMA(High, Period)

AvgL = SMA(Low, Period)

![](https://c.mql5.com/18/289/GHLA__1.png)

# POGO

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-28T13:10Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22694
- **Fichiers** : `POGO.mq5`

> Indicator POGO

## Description

Oscillating indiator POGO displays the mean bar size over a given period.

It has two adjustable parameters:

* **Period** - calculation period
* **Method** - calculation method

Calculations:

POGO = AvgRAW

where:

RAW = Open - Close

AvgRAW = MA(RAW, Period, Method)

![](https://c.mql5.com/18/289/POGO__1.png)

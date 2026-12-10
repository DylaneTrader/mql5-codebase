# Average_Change

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:28Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22989
- **Fichiers** : `Average_Change.mq5`

> The Average change indicator

## Description

"Average change price" displays the average change in the price value.

It has three input parameters:

* **Period** - calculation period
* **Method** - calculation method
* **Applied price** - price used for calculations

Calculation:

Average change = AvgAC  
AC = Price - PrevPrice

Price - Applied price

AvgAC - MA(AC, Period, Method)

![](https://c.mql5.com/18/289/Average_Change__1.png)

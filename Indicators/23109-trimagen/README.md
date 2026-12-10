# TriMAgen

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:30Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23109
- **Fichiers** : `TriMAgen.mq5`

> The TriMAgen indicator

## Description

TriMAgen is a Triangular Moving Average generalized by J.Ehlers.

It has two input parameters:

* **Period** - calculation period
* **Applied price** - price used for calculations

Calculation:

TriMAgen = SUM / Len2

where:

SUM = sum of SMA(Applied price, Len1) within the Len2 range

Len1 = Floor((Period+1.0)/2)

Len2 = Ceil((Period+1.0)/2)

![](https://c.mql5.com/18/290/TriMAgen__1.png)

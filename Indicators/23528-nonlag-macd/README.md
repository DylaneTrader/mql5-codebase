# NonLag_MACD

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-02-07T08:59Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23528
- **Fichiers** : `NonLag_MACD.mq5`

> Indicator Non lag MACD

## Description

Oscillating indicator Non lag MACD is an MACD built using the moving average named [Non lag average](/en/code/23527).

The indicator has nine adjustable parameters:

* **Fast NonLag period** - fast Non lag average calculation period
* **Slow NonLag period** - slow Non lag average calculation period
* **Signal period** - signal line period
* **Fast NonLag method** -fast Non lag average calculation method
* **Slow NonLag method** - slow Non lag average calculation method
* **Signal method** - signal line calculation period
* **Applied price** - price used for calculation
* **Filter** - Non lag average noise filter
* **Deviation (price)** - deviation, i.e., shifting the Non lag average upwards/downwards from the price

[Non lag average](/en/code/23527) is not required to be available in the terminal, since it is calculated by the indicator independently.

![](https://c.mql5.com/18/291/NonLag_MACD__1.png)

Fig. 1. Non lag MACD

![](https://c.mql5.com/18/291/NonLag_MACD100__1.png)

Fig. 2. Non lag MACD, Filter = 100

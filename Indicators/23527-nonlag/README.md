# NonLag

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-02-07T08:59Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23527
- **Fichiers** : `NonLag.mq5`

> Indicator Non lag average

## Description

Indicator Non lag average is a non-lagging moving average.

It has five adjustable parameters:

* **Period** - calculation period
* **Method** - calculation method
* **Applied price** - calculation price
* **Filter** - noise filter
* **Deviation (price)** - deviation, i.e., shifting from price upwards/downwards

Deviation (price) - vertical shift of the indicator line. the parameter is set in the values of price. The parameter allows building channel indicators.

![](https://c.mql5.com/18/291/NonLag0__1.png)

Fig. 1. Non lag average, Period = 5

![](https://c.mql5.com/18/291/NonLag100__1.png)

Fig. 2. Non lag average, Period = 5, Filter= 100

![](https://c.mql5.com/18/291/NonLag2__1.png)

Fig. 3. Two indicators Non lag average, Period = 5, Filter= 100,  
Deviation (price) of the first one = 0.1, Deviation (price) of the second one = -0.1

# AO Lightning

- **Catégorie** : Experts
- **Auteur** : [Evgeniy Kravchenko](https://www.mql5.com/en/users/evgen333)
- **Publié** : 2018-06-16T10:41Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20672
- **Fichiers** : `AO_Lightning.mq5`

> The EA uses indicator Awesome Oscillator.

## Description

The EA uses indicator Awesome Oscillator. Orders are opened at each bar and cloased by group by the opposite signal. The indicator is calculated within the code to be able to change the periods for optimization.

**Buy signals**: Where the histogram moves down and changes to red, and the second column is higher than the first one.

**Sell signal**: Where the histogram moves up and changes to green, and the second column is lower than the first one.

### Inputs

* **LotFixed** - lot size;
* **LotFromPercent** - percent size to calculat the lot of free margin (if it is 0, it is disabled);
* **Period\_sma\_slow** - slow moving average period for calculating the AO indicator;
* **Period\_sma\_fast** - fast moving average period for calculating the AO indicator;
* **Orders** - the maximum number of orders to be placed.

![](https://c.mql5.com/18/284/ao_lightning_test__1.png)

Testing on EURUSD, H1.

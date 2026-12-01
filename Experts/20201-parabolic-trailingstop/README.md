# Parabolic_TrailingStop

- **Catégorie** : Experts
- **Auteur** : [Almat Kaldybay](https://www.mql5.com/en/users/almat)
- **Publié** : 2018-04-18T17:18Z
- **Mis à jour** : 2026-09-15T12:56Z
- **Source** : https://www.mql5.com/en/code/20201
- **Fichiers** : `Parabolic_TrailingStop.mq5`

> A utility for applying trailing stop based on the "Parabolic SAR" indicator.

## Description

The Stop Loss value of an open position changes when the following conditions are met:

1. The value of Parabolic SAR at index 1 is greater/less than the open price (for buy and sell trades respectively);
2. The value of Parabolic SAR at index 1 is less/greater than the Low/High of bar with index 1 (for buy and sell trades respectively);
3. Parabolic SAR on index 1 is formed after the position open time.

The inputs of the utility are:

* **base\_tf** - the timeframe for the Parabolic SAR indicator to be used for trailing Stop Loss;
* **SAR\_step** - price change step (the parameter of "Parabolic SAR", default is 0.1);
* **maximum\_step** - maximum price change (the parameter of "Parabolic SAR", default is 0.11);

![Input Parameters](https://c.mql5.com/18/193/input_parameters__6.png "Input Parameters")

![Trailing of Stop Loss of an open position](https://c.mql5.com/18/193/example__6.png "Trailing of Stop Loss of an open position")

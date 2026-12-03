# Artificial Intelligence

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2017-01-19T16:53Z
- **Mis à jour** : 2026-09-15T12:55Z
- **Source** : https://www.mql5.com/en/code/16727
- **Fichiers** : `Artificial_Intelligence.mq5`

> The Expert Advisor using artificial intelligence - a single-layer neural network. The "Perceptron" is used for identification of the quotes movement direction. Both iAC indicator and CopyTime calls are used.

## Description

The Expert Advisor using artificial intelligence - a single-layer neural network. The "Perceptron" is used for identification of the quotes movement direction. The code implements access to the iAC indicator and history bars Open time data (CopyTime function).

Testing on M30, initial deposit - 10 000, start data 2016.01.01, end data 2016.10.31, other parameter values remain default:

![AI netting](https://c.mql5.com/18/279/AI_netting_tester__2.png "AI netting")

![AI hedge](https://c.mql5.com/18/279/AI_hedge_tester__2.png "AI hedge")

Optimization was performed on a netting trade account ("1 minute OHLC" mode), while a single test was carried out in the "Every tick based on real ticks" mode.

Parameter range during optimization:

![AI inputs tester](https://c.mql5.com/18/279/AI_inputs_tester__1.png "AI inputs tester")

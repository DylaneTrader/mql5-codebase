# Hurst_Difference

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-28T12:59Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22798
- **Fichiers** : `Hurst_Difference.mq5`

> Indicator Hurst Difference

## Description

Indicator Hurst Difference calculates the Hurst exponent from the fractal dimension. It is based on the fractal model, indicator [FGDI (Fractal Graph Dimension Indicator) is based on.](/en/code/21826)

It has two adjustable parameters:

* **Period** - calculation period
* **Applied price** - calculation price

If we assume that price changes follow the multifractal model, then changes in the Hurst index can be viewed as a prediction of the change in volatility, which gives time for a market entry decision (with a positive oscillator value) for profiting on a high-volatility period.

*The indicator only predicts the upcoming increased volatility. The direction indicator should be used to define the deal direction.*

Sudden strong bursts of the oscillator line in the positive range of the indicator values are warning signals.

.![](https://c.mql5.com/18/289/Hurst_Difference__1.png)

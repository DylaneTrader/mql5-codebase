# StepMVA

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:28Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22947
- **Fichiers** : `StepMVA.mq5`

> The Moving Average with step indicator

## Description

The Moving Average with step indicator.

It has two input parameters:

* **Period** - calculation period
* **Step** - step size

The calculation is similar to a Simple Moving Average. However, some prices are excluded from the calculations in accordance with the step size.

If parameters are set to Period = 4 and Step = 2, the calculation will be as follows:

StepMA = (Close[i] + Close[i+2] + Close[i+4] + Close[i+6]) / 4.0

*If Step = 1, the indicator is identical to a simple moving average.*

![](https://c.mql5.com/18/289/StepMVA__1.png)

Moving Average with step. Period = 4, Step = 2

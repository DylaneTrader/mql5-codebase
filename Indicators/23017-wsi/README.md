# WSI

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:29Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23017
- **Fichiers** : `WSI.mq5`

> Indicator WSI

## Description

The Wave Segregation Index (WSI) oscillator is based on the ratio of two indicators: ADX and CCI. It is displayed as a colored histogram.

It has two adjustable parameters:

* **CCI period** - CCI calculation period
* **ADX period** - ADX calculation period

Calculations:

WSI = (CCI \* PriceTypical \* ADX) / 1000.0

where:

CCI = CCI(PRICE\_TYPICAL, CCI period)

ADX = ADX(ADX period)

PriceTypical = (High+Low+Close)/3

![](https://c.mql5.com/18/290/WSI__1.png)

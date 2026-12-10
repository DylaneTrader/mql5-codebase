# MA_Of_CCI

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-28T13:10Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22692
- **Fichiers** : `MA_Of_CCI.mq5`

> Indicator MA of CCI

## Description

Oscillating indicator MA of CCI is standard oscillator Commodity Channel Index (CCI), and signal line is Moving Average built on the CCI data

It has four adjustable parameters:

* **CCI period** - CCI calculation period
* **CCI applied price** - CCI applied price
* **MA period** - smoothin MA calculation period
* **MA method** - smoothing MA calculation method

Calculations:

CCI = CCI(CCI applied price, CCI period)

MA = MA(CCI, MA period, MA method)

![](https://c.mql5.com/18/289/MA_Of_CCI__1.png)

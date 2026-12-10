# BB_ATR_Oscillator

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-01-02T14:28Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22990
- **Fichiers** : `BB_ATR_Oscillator.mq5`

> Indicator BB ATR oscillator

## Description

The BB ATR oscillator indicator shows an average true range based on Bollinger Bands

It has four adjustable parameters:

* **ATR period** - ATR calculation period
* **ATR multiplier** - ATR multiplier value
* **BB period** - Bollinger Bands calculation period
* **BB deviation** - Bollinger Bands deviation

Calculations:

BBATR = UpperBB - LowerBB - ATR \* ATR Multiplier

where:

UpperBB = BollingerBands(UPPER\_BAND, BB period, BB deviation)

LowerBB = BollingerBands(LOWER\_BAND, BB period, BB deviation)

ATR - AverageTrueRange(ATR period)

![](https://c.mql5.com/18/289/BB_ATR_Oscillator__1.png)

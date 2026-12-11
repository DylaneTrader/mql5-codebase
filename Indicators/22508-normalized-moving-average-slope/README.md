# Normalized_Moving_Average_Slope

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-18T19:15Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22508
- **Fichiers** : `Normalized_Moving_Average_Slope.mq5`

> Normalized Moving Average Slope indicator

## Description

Normalized Moving Average Slope oscillator calculates the slope of the moving average in % of ATR.

It has four inputs:

* **MA period** - MA calculation period
* **ATR period** - ATR calculation period
* **Method** - MA calculation method
* **Applied price** - MA calculation price

Calculation:

NMAS = 100.0 \* (MA-PrevMA) / ATR

where:

MA - MA(Applied price, MA period, Method)  
ATR - ATR(ATR period)

![](https://c.mql5.com/18/288/Normalized_Moving_Average_Slope__1.png)

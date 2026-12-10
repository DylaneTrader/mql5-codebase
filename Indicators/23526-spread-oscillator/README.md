# Spread_Oscillator

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2019-02-07T08:59Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23526
- **Fichiers** : `Spread_Oscillator.mq5`

> Indicator Spread Oscillator

## Description

Spread Oscillator displays the spread of values between the two symbols selected

It has four configurable parameters:

* **First symbol** - first symbol name
* **Second symbol** - second symbol name
* **Fast MA period** - fast MA calculation period
* **Slow MA period** - slow MA calculation period

Calculations:

Spread Oscillator = SlowMA - FastMA

where:

SlowMA = EMA(Ratio, Slow MA period)  
FastMA = EMA(Ratio, Fast MA period)  
Ratio = (Close(First symbol) / Close(Second symbol))\*100.0

![](https://c.mql5.com/18/291/Spread_Oscillator0__1.png)

![](https://c.mql5.com/18/291/Spread_Oscillator1__1.png)

![](https://c.mql5.com/18/291/Spread_Oscillator2__1.png)

![](https://c.mql5.com/18/291/Spread_Oscillator3__1.png)

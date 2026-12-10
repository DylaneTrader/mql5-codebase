# Rubicons_CCI_Cross

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-12-28T12:59Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22795
- **Fichiers** : `Rubicons_CCI_Cross.mq5`

> Indicator Rubicons CCI Cross

## Description

Rubicons CCI Cross signal oscillator. This is a standard CCI with a signal line - three-period exponential moving average.

It has four adjustable parameters:

* **CCI period** - CCI calculation period
* **EMA period** - signal EMA calculation period
* **Overbought** - overbought level
* **Oversold** - oversold level.

*Signals:*

* If CCI line crosses the oversold level upwards and CCI line is above the signal EMA line, the buy label is placed.

* If CCI line crosses the overbought level downwards and CCI line is below the signal EMA line, the sell label is placed.

![](https://c.mql5.com/18/289/Rubicons_CCI_Cross__1.png)

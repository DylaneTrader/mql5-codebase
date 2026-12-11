# Ehlers_CG

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-11-20T12:52Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22928
- **Fichiers** : `Ehlers_CG.mq5`

> Ehler's Center of Gravity indicator

## Description

Ehler's Center of Gravity indicator is FIRfilter by John Ehlers applied to a price. It is  the result of Ehlers' analysis of adaptive filters. "Gravity center" has zero lag that enables accurate detection of reversal points.

It has one configurable parameter:

* **Period** - calculation period

Interpretation:

**Intersection of the main and signal lines.**

**Crossing at overbought/oversold level.**   
*Since the indicator has no fixed levels, search for the new overbought level is reduced to observing the previous peak: if the indicator has formed a new peak that is higher than the previous one, we can assume that the asset is overbought, and it is time to sell at the downward intersection of the indicator lines.   
Search for the new oversold level is reduced to observing the previous bottom: if the indicator has formed a new bottom that is lower than the previous one, we can assume that the asset is oversold, and it is time to buy at the upward intersection of the indicator lines.*

**Divergences.**

![](https://c.mql5.com/18/289/Ehlers_CG__1.png)

Along with a simple signal detection method (intersection of the main and signal lines), the indicator also works by divergence signals.

![](https://c.mql5.com/18/289/Ehlers_CGdiv__1.png)

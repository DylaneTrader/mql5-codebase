# ADX_Fractal_Signals

- **Catégorie** : Indicators
- **Auteur** : [Scriptor](https://www.mql5.com/en/users/scriptor)
- **Publié** : 2018-11-20T12:53Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/22924
- **Fichiers** : `ADX_Fractal_Signals.mq5`

> ADX Fractal Signals indicator

## Description

ADX Fractal Signals indicator is based on readings of four indicators: ADX, DMI, CCI and Fractals.

There are five inputs:

* **ADX period** - ADX and DMI calculation period
* **CCI period** - CCI calculation period
* **CCI bullish signal level** - CCI level for a bullish signal
* **CCI bearish signal level** - CCI level for a bearish signal
* **Use alerts** - use alerts when a signal appears (Yes/No)

Signal activation conditions:

* Buy signal:

1. ADX grows two bars in a row
2. DMI Plus exceeds DMI Minus
3. CCI exceeds CCI bullish level for three bars in a row
4. A new lower fractal appears (support)

* Sell signal:

1. ADX falls two bars in a row
2. DMI Plus is less than DMI Minus
3. CCI is less than CCI bearish level for three bars in a row
4. A new upper fractal appears (resistance)

![](https://c.mql5.com/18/289/ADX_Fractal_Signals__1.png)

![](https://c.mql5.com/18/289/ADX_Fractal_Signals_H1_alert__1.png)

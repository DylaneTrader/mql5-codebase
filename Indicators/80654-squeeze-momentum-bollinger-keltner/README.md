# Squeeze Momentum (Bollinger-Keltner)

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2026-12-07T09:27Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80654
- **Fichiers** : `Squeeze_Momentum.mq5`

> Bollinger-in-Keltner squeeze dots plus linear-regression momentum histogram.

## Description

![Squeeze Momentum on XAUUSD M15](https://c.mql5.com/18/563/Squeeze_Momentum.png "Squeeze Momentum on XAUUSD M15")

Squeeze Momentum shows when volatility is compressed and in which direction momentum is building.

* When the Bollinger Bands move inside the Keltner Channel, volatility is compressed. These bars get an orange-red dot on the zero line.
* When the squeeze releases, the dot turns gray.
* The histogram shows momentum as a linear regression of price around its mid-range. Bright green and red mean momentum is growing, and dark green and maroon mean it is fading.

Inputs: Bollinger length and multiplier, Keltner length and multiplier, Use True Range, alert on release.

Written from scratch in MQL5 (an MQL4 version is published separately). Signals are calculated on closed bars; alerts fire once per bar. Screenshot: XAUUSD M15.

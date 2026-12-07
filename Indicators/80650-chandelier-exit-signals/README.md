# Chandelier Exit Signals

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2026-12-07T09:27Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80650
- **Fichiers** : `Chandelier_Exit.mq5`

> ATR trailing stops for long and short positions with direction arrows.

## Description

![Chandelier Exit Signals on XAUUSD M15](https://c.mql5.com/18/563/Chandelier_Exit.png "Chandelier Exit Signals on XAUUSD M15")

Chandelier Exit hangs a stop at ATR x Multiplier below the highest high (for longs) and above the lowest low (for shorts) of the last N bars. When price closes beyond the opposite stop, the direction flips and an arrow is drawn.

Inputs:

* ATR period (22)
* Multiplier (3.0)
* Use close price for extremums
* Alerts and push

Written from scratch in MQL5 (an MQL4 version is published separately). Signals are calculated on closed bars; alerts fire once per bar. Screenshot: XAUUSD M15.

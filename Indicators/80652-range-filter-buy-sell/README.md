# Range Filter Buy Sell

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2026-12-07T09:27Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80652
- **Fichiers** : `Range_Filter.mq5`

> Smoothed range filter that ignores noise, with bands and Buy/Sell arrows.

## Description

![Range Filter Buy Sell on XAUUSD M15](https://c.mql5.com/18/563/Range_Filter.png "Range Filter Buy Sell on XAUUSD M15")

Range Filter moves only when price travels more than a smoothed average range. The result is a stepped trend line (green or red) with optional high and low bands. A Buy or Sell arrow appears on the first candle of a new direction.

Inputs: Sampling period, Range multiplier, Show bands, alerts, push.

Written from scratch in MQL5 (an MQL4 version is published separately). Signals are calculated on closed bars; alerts fire once per bar. Screenshot: XAUUSD M15.

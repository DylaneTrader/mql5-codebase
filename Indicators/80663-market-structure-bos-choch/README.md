# Market Structure BOS CHoCH

- **Catégorie** : Indicators
- **Auteur** : [Deian Ivanov](https://www.mql5.com/en/users/deianivanov)
- **Publié** : 2026-12-07T09:27Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80663
- **Fichiers** : `Market_Structure_BOS_CHoCH.mq5`

> Swing labels (HH/HL/LH/LL) with BOS and CHoCH lines and alerts.

## Description

![Market Structure BOS CHoCH on XAUUSD M15](https://c.mql5.com/18/563/Market_Structure_BOS_CHoCH.png "Market Structure BOS CHoCH on XAUUSD M15")

Finds confirmed swing highs and lows and labels them HH, HL, LH or LL. When a candle closes beyond the last swing, a line is drawn:

* BOS (break of structure, dashed) when the break is in the direction of the current trend
* CHoCH (change of character, solid) when the trend flips

An alert fires on each new break.

Inputs: Swing length, bars to analyse, show swings, BOS and CHoCH, colors, alerts.

Written from scratch in MQL5 (an MQL4 version is published separately). Signals are calculated on closed bars; alerts fire once per bar. Screenshot: XAUUSD M15.

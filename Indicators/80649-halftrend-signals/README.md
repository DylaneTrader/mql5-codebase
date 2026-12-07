# HalfTrend Signals

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2026-12-07T09:27Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80649
- **Fichiers** : `HalfTrend_Signals.mq5`

> HalfTrend line that flips only after a confirmed swing, with arrows.

## Description

![HalfTrend Signals on XAUUSD M15](https://c.mql5.com/18/563/HalfTrend_Signals.png "HalfTrend Signals on XAUUSD M15")

HalfTrend compares short moving averages of highs and lows with the latest swing extremes. The line changes direction only after price confirms a new swing, which removes many of the small whipsaws of ordinary moving averages. Blue means the trend is up and red means it is down. Arrows and alerts mark each change.

Inputs: Amplitude, alerts, push.

Written from scratch in MQL5 (an MQL4 version is published separately). Signals are calculated on closed bars; alerts fire once per bar. Screenshot: XAUUSD M15.

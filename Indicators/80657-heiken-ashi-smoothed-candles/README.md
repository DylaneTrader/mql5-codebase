# Heiken Ashi Smoothed Candles

- **Catégorie** : Indicators
- **Auteur** : [Deian Ivanov](https://www.mql5.com/en/users/deianivanov)
- **Publié** : 2026-12-07T09:27Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80657
- **Fichiers** : `Heiken_Ashi_Smoothed.mq5`

> Double-smoothed Heiken Ashi candles over price, with color-change arrows.

## Description

![Heiken Ashi Smoothed Candles on XAUUSD M15](https://c.mql5.com/18/563/Heiken_Ashi_Smoothed.png "Heiken Ashi Smoothed Candles on XAUUSD M15")

OHLC is smoothed with an EMA, converted to Heiken Ashi and then smoothed again. The candles drawn over the chart show the trend clearly: blue is bullish and orange is bearish. An optional arrow marks each color change.

Inputs: First and second smoothing, arrows, alerts.

Written from scratch in MQL5 (an MQL4 version is published separately). Signals are calculated on closed bars; alerts fire once per bar. Screenshot: XAUUSD M15.

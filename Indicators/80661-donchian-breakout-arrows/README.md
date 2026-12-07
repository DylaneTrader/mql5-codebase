# Donchian Breakout Arrows

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2026-12-07T09:27Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80661
- **Fichiers** : `Donchian_Breakout.mq5`

> Donchian channel with arrows on closes beyond the previous N-bar high/low.

## Description

![Donchian Breakout Arrows on XAUUSD M15](https://c.mql5.com/18/563/Donchian_Breakout.png "Donchian Breakout Arrows on XAUUSD M15")

Shows the upper, lower and middle Donchian channel. A Buy arrow appears when a candle closes above the highest high of the previous N bars, and a Sell arrow when it closes below the lowest low. Optionally, only the first breakout in each direction is marked.

Inputs: Channel period, First breakout only, alerts, push.

Written from scratch in MQL5 (an MQL4 version is published separately). Signals are calculated on closed bars; alerts fire once per bar. Screenshot: XAUUSD M15.

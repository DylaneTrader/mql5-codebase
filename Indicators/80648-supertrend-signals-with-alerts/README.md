# SuperTrend Signals with Alerts

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2026-12-07T09:27Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80648
- **Fichiers** : `SuperTrend_Signals.mq5`

> Classic SuperTrend line with trend-change arrows and alerts.

## Description

![SuperTrend Signals on XAUUSD M15](https://c.mql5.com/18/563/SuperTrend_Signals.png "SuperTrend Signals on XAUUSD M15")

SuperTrend draws an ATR-based line under price in an uptrend (green) and above price in a downtrend (red). An arrow marks every trend change.

Inputs: ATR period, Multiplier, alerts and push.

You can use it as a trend filter, as a trailing stop, or as an entry signal together with another confirmation.

Written from scratch in MQL5 (an MQL4 version is published separately). Signals are calculated on closed bars; alerts fire once per bar. Screenshot: XAUUSD M15.

# QQE MOD Momentum Columns

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2026-12-07T09:27Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80656
- **Fichiers** : `QQE_MOD.mq5`

> Two QQE lines plus a Bollinger filter: blue/red/gray momentum columns.

## Description

![QQE MOD Momentum Columns on XAUUSD M15](https://c.mql5.com/18/563/QQE_MOD.png "QQE MOD Momentum Columns on XAUUSD M15")

QQE MOD combines two QQE (smoothed RSI with a dynamic band) calculations:

* Columns are blue when both QQEs are clearly bullish and red when both are clearly bearish. Otherwise they are gray, which means no clear direction.
* The white line is the QQE trailing level.
* An arrow marks the first blue or red column.

Inputs: RSI period, smoothing and QQE factor for both lines, threshold, Bollinger length and multiplier, arrows, alerts.

Written from scratch in MQL5 (an MQL4 version is published separately). Signals are calculated on closed bars; alerts fire once per bar. Screenshot: XAUUSD M15.

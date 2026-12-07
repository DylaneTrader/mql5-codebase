# Previous Day Week Month High Low

- **Catégorie** : Indicators
- **Auteur** : [Deian Ivanov](https://www.mql5.com/en/users/deianivanov)
- **Publié** : 2026-12-07T09:27Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80659
- **Fichiers** : `Previous_High_Low.mq5`

> Previous Day/Week/Month High, Low and Close levels with break alerts.

## Description

![Previous Day Week Month High Low on XAUUSD M15](https://c.mql5.com/18/563/Previous_High_Low.png "Previous Day Week Month High Low on XAUUSD M15")

Draws PDH/PDL (previous day), PWH/PWL (previous week) and optionally PMH/PML (previous month) and the previous close. An alert can fire once when price breaks one of these levels.

Inputs: which periods to show, days of history, colors, alerts.

Written from scratch in MQL5 (an MQL4 version is published separately). Signals are calculated on closed bars; alerts fire once per bar. Screenshot: XAUUSD M15.

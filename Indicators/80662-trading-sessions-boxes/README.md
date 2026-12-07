# Trading Sessions Boxes

- **Catégorie** : Indicators
- **Auteur** : [Deian Ivanov](https://www.mql5.com/en/users/deianivanov)
- **Publié** : 2026-12-07T09:27Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80662
- **Fichiers** : `Trading_Sessions.mq5`

> Asia, London and New York session boxes with high/low and range in points.

## Description

![Trading Sessions Boxes on XAUUSD M15](https://c.mql5.com/18/563/Trading_Sessions.png "Trading Sessions Boxes on XAUUSD M15")

Draws a box for each session that covers its high and low, labeled with the range in points. Session times use broker (server) time and can be changed for any broker. It works on M1 to H1 charts.

Inputs:

* Days to draw
* Start and end time and color for each session
* Filled boxes, labels

Written from scratch in MQL5 (an MQL4 version is published separately). Signals are calculated on closed bars; alerts fire once per bar. Screenshot: XAUUSD M15.

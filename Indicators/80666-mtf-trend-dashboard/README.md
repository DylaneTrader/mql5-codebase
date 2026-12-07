# MTF Trend Dashboard

- **Catégorie** : Indicators
- **Auteur** : [Deian Ivanov](https://www.mql5.com/en/users/deianivanov)
- **Publié** : 2026-12-07T09:39Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80666
- **Fichiers** : `MTF_Trend_Dashboard.mq5`

> One panel with the trend on M5-D1: EMA, price vs EMA, RSI and summary.

## Description

![MTF Trend Dashboard on XAUUSD M15](https://c.mql5.com/18/563/MTF_Trend_Dashboard.png "MTF Trend Dashboard on XAUUSD M15")

A compact table for the current symbol. For M5, M15, M30, H1, H4 and D1 it shows:

* The fast/slow EMA direction
* Whether price is above or below the slow EMA
* RSI
* A BUY, SELL or FLAT verdict

The bottom line gives an overall summary from STRONG BUY to STRONG SELL. The panel refreshes every few seconds.

Inputs: Fast and slow EMA, RSI period, corner, offsets, font size, colors.

Written from scratch in MQL5 (an MQL4 version is published separately). Signals are calculated on closed bars; alerts fire once per bar. Screenshot: XAUUSD M15.

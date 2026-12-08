# Order Blocks Zones

- **Catégorie** : Indicators
- **Auteur** : [Deian Ivanov](https://www.mql5.com/en/users/deianivanov)
- **Publié** : 2026-12-07T13:16Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80665
- **Fichiers** : `Order_Blocks.mq5`

> Order block zones from structure breaks; removed when price closes through.

## Description

![Order Blocks Zones on XAUUSD M15](https://c.mql5.com/18/563/Order_Blocks.png "Order Blocks Zones on XAUUSD M15")

When price closes above a swing high, the last bearish candle before the move is marked as a bullish order block. When price closes below a swing low, the last bullish candle is marked as a bearish order block. Blocks extend right until price closes through them.

Inputs:

* Swing length, maximum active blocks per side
* Wicks or bodies for the zone
* Colors, show broken blocks
* Alert when price enters a block

Written from scratch in MQL5 (an MQL4 version is published separately). Signals are calculated on closed bars; alerts fire once per bar. Screenshot: XAUUSD M15.

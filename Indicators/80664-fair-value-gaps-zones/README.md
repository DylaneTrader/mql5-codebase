# Fair Value Gaps Zones

- **Catégorie** : Indicators
- **Auteur** : [Deian Ivanov](https://www.mql5.com/en/users/deianivanov)
- **Publié** : 2026-12-07T09:27Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80664
- **Fichiers** : `Fair_Value_Gaps.mq5`

> 3-candle FVG / imbalance zones that extend until price fills them.

## Description

![Fair Value Gaps Zones on XAUUSD M15](https://c.mql5.com/18/563/Fair_Value_Gaps.png "Fair Value Gaps Zones on XAUUSD M15")

A bullish FVG is a gap where candle 3's low is above candle 1's high, and a bearish FVG is the opposite. Each zone extends to the right until price fills it. Filled gaps can be hidden or shown faded. A minimum size (in points or as a fraction of ATR) filters out tiny gaps.

Inputs:

* Lookback, minimum size, maximum active zones per side
* Colors, show filled gaps
* Alert on new FVG

Written from scratch in MQL5 (an MQL4 version is published separately). Signals are calculated on closed bars; alerts fire once per bar. Screenshot: XAUUSD M15.

# VWAP Bands (Day Week Month)

- **Catégorie** : Indicators
- **Auteur** : [Deian Ivanov](https://www.mql5.com/en/users/deianivanov)
- **Publié** : 2026-12-07T09:27Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80660
- **Fichiers** : `VWAP_Bands.mq5`

> Daily/Weekly/Monthly anchored VWAP with two standard deviation bands.

## Description

![VWAP Bands on XAUUSD M15](https://c.mql5.com/18/563/VWAP_Bands.png "VWAP Bands on XAUUSD M15")

VWAP (Volume Weighted Average Price) resets at the start of each day, week or month. It is drawn with two bands of volume-weighted standard deviation. It uses tick volume, or real volume when the broker provides it.

Inputs: Anchor period, Band 1 and Band 2 multipliers, Use real volume.

Written from scratch in MQL5 (an MQL4 version is published separately). Signals are calculated on closed bars; alerts fire once per bar. Screenshot: XAUUSD M15.

# GDS Renko SuperTrend Demo EA

- **Catégorie** : Experts
- **Auteur** : [Andrey Goida](https://www.mql5.com/en/users/gavaav)
- **Publié** : 2026-09-01T08:47Z
- **Mis à jour** : 2026-11-09T18:11Z
- **Source** : https://www.mql5.com/en/code/76811
- **Fichiers** : `GDS_Renko_SuperTrend_Demo_EA_v1_11.mq5`

> A small educational Expert Advisor for MetaTrader 5 showing one simple way to combine classic fixed-size Renko bricks with a SuperTrend-style trend state.

## Description

[![GDS Renko SuperTrend Demo EA](https://c.mql5.com/18/183/Screenshot_1__7.jpg "GDS Renko SuperTrend Demo EA")](https://c.mql5.com/18/183/Screenshot_1__6.jpg "https://c.mql5.com/18/183/Screenshot_1__6.jpg")

[![GDS Renko SuperTrend Demo EA2](https://c.mql5.com/18/183/Screenshot_2__5.jpg "GDS Renko SuperTrend Demo EA2")](https://c.mql5.com/18/183/Screenshot_2__4.jpg "https://c.mql5.com/18/183/Screenshot_2__4.jpg")

How it works

- Classic fixed-size Renko is built internally from BID ticks.

- Reversal uses the classic two-brick rule.

- SuperTrend ATR and bands are calculated from completed Renko bricks, not time candles.

- A trade is allowed when the completed Renko brick direction agrees with the Renko

SuperTrend direction.

- Positions close by price target, stop, SuperTrend flip, or maximum holding time.

- A short Renko cooldown can be used before re-entry.

- Only one position on the symbol is allowed.

The EA is standalone. No external indicator, DLL, custom symbol or offline chart is required.

This Expert Advisor is an educational historical demonstration. Default settings are not

a recommendation, proof of a persistent edge, or a promise of future profitability.

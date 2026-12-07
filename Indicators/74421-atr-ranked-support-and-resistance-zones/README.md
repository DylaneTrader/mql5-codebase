# ATR Ranked Support and Resistance Zones

- **Catégorie** : Indicators
- **Auteur** : [Talal N Z Aljarusha](https://www.mql5.com/en/users/talaleissa)
- **Publié** : 2026-06-27T11:59Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/74421
- **Fichiers** : `Adaptive_Support_Resistance_Zones.mq5`

> An educational MT5 indicator that builds support and resistance as price zones from confirmed pivots. Nearby reactions are merged using ATR-based distance, then ranked by repeated tests, rejection strength and recency. Only the strongest zones are displayed to keep the chart readable.

## Description

This indicator is an example of building support and resistance as price areas rather than exact horizontal lines.

It starts with confirmed pivot highs and lows. Nearby pivots are then merged using a distance based on ATR, so the same logic can adjust to different symbols and timeframes.

Each area receives a score from three parts:

- how many reactions were grouped inside it

- how far price moved after those reactions

- how recently the area was tested

Only the highest-ranked areas are drawn. Zones below the current price are shown as support and zones above it as resistance.

The code is mainly intended as a starting point for developers who want to experiment with level clustering without using a fixed number of clusters.

One limitation is worth noting: support and resistance are classified from their position relative to the current price. A more advanced version could wait for a confirmed break and retest before changing the role of a zone.

[![](https://c.mql5.com/18/180/Screenshot_2026-06-27_155120__1.jpg)](https://c.mql5.com/18/180/Screenshot_2026-06-27_155120.jpg "https://c.mql5.com/18/180/Screenshot_2026-06-27_155120.jpg")

This code is shared for educational purposes. It is intended to demonstrate confirmed pivot detection, ATR-based zone merging and simple level scoring in MQL5. The displayed strength value is an internal ranking score, not a probability of a successful trade or a trading signal.

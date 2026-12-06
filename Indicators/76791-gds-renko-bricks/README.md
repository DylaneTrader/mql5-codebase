# GDS Renko Bricks

- **Catégorie** : Indicators
- **Auteur** : [Andrey Goida](https://www.mql5.com/en/users/gavaav)
- **Publié** : 2026-08-31T17:46Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/76791
- **Fichiers** : `GDS_Renko_Bricks_v1_05.mq5`

> A simple real-time classic Renko chart for MetaTrader 5. Set the brick size and the indicator builds equal-width Renko bricks directly from tick data. No offline charts, custom symbols or external libraries are required.

## Description

![GDS Renko Bricks ](https://c.mql5.com/18/183/Renko.jpg "GDS Renko Bricks ")

GDS Renko Bricks builds a classic fixed-size Renko chart directly inside a regular MetaTrader 5 chart.

The indicator uses tick data to create completed Renko bricks in real time. All bricks have equal visual width, and the standard time scale is hidden because Renko is based on price movement rather than time.

**Features:**

* classic fixed-size Renko;
* two-brick reversal logic;
* real-time updates from ticks;
* equal-width bricks;
* no offline charts;
* no custom symbols;
* no DLLs or external libraries;
* only one input: Brick Size .

The selected MT5 timeframe is used only as a host for the indicator and does not determine the Renko construction.

Example: for XAUUSD, Brick Size = 1.00 creates $1 price bricks.

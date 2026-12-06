# GDS Renko Canvas + Bollinger

- **Catégorie** : Indicators
- **Auteur** : [Andrey Goida](https://www.mql5.com/en/users/gavaav)
- **Publié** : 2026-09-11T08:31Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/77240
- **Fichiers** : `GDS_Renko_Canvas_Bollinger_v0_11.mq5`

> A compact educational indicator for MetaTrader 5 that renders classic fixed-size Renko bricks on a single CCanvas bitmap layer and overlays Bollinger Bands calculated directly from completed Renko closes. The horizontal axis represents Renko sequence rather than time. The internal Renko builder uses incoming BID ticks and the classic two-brick reversal rule. Bollinger Bands are calculated only from completed Renko bricks; the forming brick is never used in the band calculation.

## Description

[![GDS Renko Canvas + Bollinger](https://c.mql5.com/18/186/Screenshot_2__9.png "GDS Renko Canvas + Bollinger")](https://c.mql5.com/18/186/Screenshot_2__8.png "https://c.mql5.com/18/186/Screenshot_2__8.png")

Inputs:

- Brick Size — Renko brick size in price units.

- BB Period — Bollinger lookback in completed Renko bricks.

- BB Deviation — standard-deviation multiplier.

Visual design:

- cyan up bricks and red down bricks;

- blue outer Bollinger bands;

- gold middle band;

- square Renko bricks with automatic scaling;

- one Canvas bitmap layer instead of hundreds of rectangle objects;

- automatic redraw when the chart is resized.

The indicator does not require DLLs, custom symbols, offline charts or external indicators.

This is an educational CodeBase example intended to demonstrate custom Renko rendering with a causal Bollinger overlay. It does not provide trading signals or make claims about future performance.

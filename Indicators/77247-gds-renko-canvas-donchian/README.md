# GDS Renko Canvas + Donchian

- **Catégorie** : Indicators
- **Auteur** : [Andrey Goida](https://www.mql5.com/en/users/gavaav)
- **Publié** : 2026-09-11T12:10Z
- **Mis à jour** : 2026-10-26T15:40Z
- **Source** : https://www.mql5.com/en/code/77247
- **Fichiers** : `GDS_Renko_Canvas_Donchian_v0_10.mq5`

> GDS Renko Canvas + Donchian is a compact educational indicator for MetaTrader 5. It renders classic fixed-size Renko bricks on a single CCanvas bitmap layer and overlays a Donchian Channel calculated directly from completed Renko bricks. The horizontal axis represents Renko sequence rather than time. The internal builder uses incoming BID ticks and the classic two-brick reversal rule. The Donchian Channel is causal: for each newly completed brick, the channel is calculated from the previous N completed Renko bricks only. The current brick is excluded from its own channel calculation.

## Description

[![GDS Renko Canvas + Donchian](https://c.mql5.com/18/198/Screenshot_2__1.png "GDS Renko Canvas + Donchian")](https://c.mql5.com/18/198/Screenshot_2.png "https://c.mql5.com/18/198/Screenshot_2.png")

The horizontal axis represents Renko sequence rather than time. The internal builder uses incoming BID ticks and the classic two-brick reversal rule. The Donchian Channel is causal: for each newly completed brick, the channel is calculated from the previous N completed Renko bricks only. The current brick is excluded from its own channel calculation.

Inputs:

- Brick Size — fixed Renko brick size in price units.

- Donchian Period — number of previous completed Renko bricks used for the channel.

Features:

- classic fixed-size Renko built internally from ticks;

- one CCanvas bitmap layer instead of hundreds of chart objects;

- square Renko bricks;

- stepped upper/lower Donchian boundaries plus channel midpoint;

- no offline chart;

- no custom symbol;

- no DLL;

- no external indicator dependency.

This is an educational visualization example, not a trading system or a recommendation to trade Donchian breakouts.

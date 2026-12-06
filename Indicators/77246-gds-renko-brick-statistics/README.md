# GDS Renko Brick Statistics

- **Catégorie** : Indicators
- **Auteur** : [Andrey Goida](https://www.mql5.com/en/users/gavaav)
- **Publié** : 2026-09-11T12:08Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/77246
- **Fichiers** : `GDS_Renko_Brick_Statistics_v0_10.mq5`

> GDS Renko Brick Statistics is a compact educational indicator for MetaTrader 5 that builds classic fixed-size Renko internally from BID ticks and summarizes the behavior of the most recent completed Renko bricks.

## Description

![GDS Renko Brick Statistics](https://c.mql5.com/18/198/Screenshot_1.png "GDS Renko Brick Statistics")

The panel shows:

- up/down brick counts and percentages;

- directional balance;

- reversal rate;

- average run length;

- maximum run length;

- current run direction and length;

- bricks formed per hour;

- average minutes per completed brick.

Inputs:

- Brick Size — fixed Renko brick size in price units.

- Lookback Bricks — number of recent completed bricks used for statistics.

The indicator uses the classic two-brick reversal rule and only completed Renko bricks. It does not create offline charts or custom symbols and requires no DLL or external indicator.

This is an educational/statistical tool. It does not generate BUY/SELL signals and does not claim predictive value or future profitability.

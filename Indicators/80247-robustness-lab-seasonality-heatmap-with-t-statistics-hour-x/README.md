# Robustness Lab: Seasonality heatmap with t-statistics (hour x weekday)

- **Catégorie** : Indicators
- **Auteur** : [Panagiotis Paterakis](https://www.mql5.com/en/users/paterakis_dev)
- **Publié** : 2026-11-29T21:27Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80247
- **Fichiers** : `RL_Seasonality.mq5`, `RL_Common.mqh`

> Shows how a symbol has behaved in every hour of every weekday, as a heatmap on the chart. Colour the cells by t-statistic, mean return, hit rate or average range. Cells that pass a significance threshold get a gold frame, and the panel tells you how many cells would pass that threshold by chance alone, so a single lucky hour is not mistaken for an edge. Hover any cell for its full numbers. Part of the free Robustness Lab set.

## Description

Most "best hour to trade" tables show averages without asking whether they differ from zero. This indicator adds the test and warns you about the multiple-testing trap.

![Seasonality heatmap, XAUUSD H1](https://c.mql5.com/18/562/seasonality_xauusd__1.png "Seasonality heatmap, XAUUSD H1")

### How it works

* It reads the bars of the chosen timeframe (M5 to H1) over the lookback period and puts the return of each bar, (close - open) / open, into a weekday x hour cell. Server time is used, with an optional shift in hours.
* For every cell it calculates the mean return, the t-statistic of that mean (mean divided by standard deviation / square root of n), the hit rate (share of rising bars) and the average range in points.
* Cells with at least the minimum number of bars and |t| at or above the threshold get a gold frame.
* With about 120 cells, roughly 5 will reach |t| >= 2 by pure luck. The note under the table shows the framed count next to the number expected by chance. It turns green only when the framed count is clearly above chance.

### Inputs

* Bars used for the statistics: M5 to H1 (higher timeframes have no intraday hours).
* Lookback in calendar days (default 730).
* Colour by: t-statistic, mean return %, hit rate or mean range.
* Shift from server time in hours, |t| threshold, minimum bars per cell, show weekend, panel position, cell size and font size.

### Notes

* The table is recalculated once per day, so it costs nothing on every tick.
* Requires RL\_Common.mqh in MQL5\Include\RobustnessLab (included in this package).
* Statistics describe past data only. A framed cell is a reason to look closer, not a trading signal.

The screenshot shows XAUUSD H1 on a MetaQuotes demo account, 730 days.

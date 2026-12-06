# Multi-Timeframe Trend Dashboard

- **Catégorie** : Indicators
- **Auteur** : [Pavel Polikarpov](https://www.mql5.com/en/users/krechet233)
- **Publié** : 2026-11-15T08:36Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79562
- **Fichiers** : `MtfTrendDashboard.mq5`

> A compact dashboard that classifies EMA trends across multiple timeframes and displays slope, ATR distance, duration and an alignment summary.

## Description

Multi-Timeframe Trend Dashboard

Multi-Timeframe Trend Dashboard is a MetaTrader 5 chart indicator. It reads a simple EMA trend on several timeframes and shows the result in a corner panel. The EMA of the chart timeframe can also be plotted as a line. The indicator does not place, modify or close orders.

What it shows

For each enabled timeframe the panel prints:

The timeframe name (M15, H1, H4, D1, W1, and an optional sixth slot).

The state: UP, DOWN or FLAT.

The distance from the last close to the EMA, in price units of the symbol and in ATR.

How many bars the current state has lasted, up to a scan limit.

A summary line counts how many timeframes are up, down or flat, and marks the picture as “Aligned UP”, “Aligned DOWN” or “Mixed”.

If you attach the indicator on a weekend, the panel uses the last available bar of each timeframe, not a live quote.

How the state is decided

The rule is the same on every timeframe and uses only closed and current bars of that timeframe:

Compute an EMA of the close, with the period given in the inputs (default 50).

Measure the slope of that EMA over a short lookback (default 5 bars).

Measure ATR on the same timeframe (default 14) to judge whether the slope is meaningful.

UP: the close is above the EMA, and the EMA has risen by more than N × ATR (default N = 0.08).

DOWN: the close is below the EMA, and the EMA has fallen by more than N × ATR.

FLAT: any other case, including a close on the opposite side of a sloping EMA, or a slope that is smaller than the threshold.

This is a compact description of the local trend, not a trade signal and not a forecast.

Inputs

Timeframes

Six optional slots. By default the first five are M15, H1, H4, D1 and W1. A duplicate timeframe is ignored.

Trend rule

EMA period, slope lookback, ATR period, flat threshold in ATR units, and the maximum number of bars scanned for the “held” count.

Display

Plot the chart-timeframe EMA, show or hide the panel, panel corner, offsets, font size and colours.

Requirements

Platform: MetaTrader 5.

Works on any symbol that has enough bars on the chosen timeframes.

No DLL calls, no WebRequest and no internet connection.

Objects are removed when the indicator is removed from the chart.

About the author

Author of Golden Sniper XAU: https://www.mql5.com/en/market/product/207995

Author of the free indicator Swing Structure ATR: https://www.mql5.com/en/market/product/208384![](https://c.mql5.com/18/561/screenshot_750x500__5.png)

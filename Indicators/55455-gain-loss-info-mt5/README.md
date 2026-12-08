# Gain/Loss Info MT5

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2025-01-31T08:00Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/55455
- **Fichiers** : `GainLossInfo.mq5`

> Gain/Loss Info MetaTrader indicator displays the gains and losses for all candles where the given threshold is surpassed. The values are calculated in points and percentage. The indicator can calculate gain/loss in two modes: plain candlestick Close and Open difference, and as difference between current Close and previous Close. You can set minimum change limits (for pips and percentage), change modes, and you can also control font color of the output numbers. The indicator is available for both MT4 and MT5.

## Description

**Gain/Loss Info MetaTrader indicator** — displays the gains and losses for all candles where the given threshold is surpassed. The values are calculated in points and percentage. The indicator can calculate gain/loss in two modes: plain candlestick Close and Open difference, and as difference between current Close and previous Close. You can set minimum change limits (for pips and percentage), change modes, and you can also control font color of the output numbers. The indicator is available for both MT4 and MT5.

## Input parameters

* **PercentageLimit** (default = 1.0) — minimum threshold for the change to be displayed; in percentage points.
* **PointsLimit** (default = 1000) — minimum threshold for the change to be displayed; in points.
* **CloseToClose** (default = true) — if *true*, the indicator will compare current Close to previous Close; if *false*, it will compare current Close to current Open.
* **DisplayLossColor** (default = clrRed) — color of the negative price change display.
* **DisplayGainColor** (default = clrGreen) — color of the positive price change display.
* **MaxBars** (default = 100) — maximum number of bars to calculate the indicator on. The higher is the number the more lagging indicator becomes.
* **FontFace** (default = "Verdana") — the font face to use for display.
* **FontSize** (default = 10) — the font size to use for display.
* **ObjectPrefix** (default = "GLI-") — prefix for chart objects for compatibility with other indicators.

[![](https://c.mql5.com/18/158/Gain-Loss-Info__7.png)](https://c.mql5.com/18/158/Gain-Loss-Info__6.png "https://c.mql5.com/18/158/Gain-Loss-Info__6.png")

The chart above shows the example usage of the Gain/Loss Info indicator on GBP/USD @ W1. The percentage limit was set to 1.0% and pips limit was set to 1,500 pips. The calculation mode was set to "Close vs. previous Close." Points count for period is displayed below candles. Percentage change — above candles.

Obviously, it is nearly impossible to use this indicator to generate trading signals. Its main purpose is to simplify the analysis of the market situation and to make it easier to find some bullish and bearish patterns. Of course, you can still use the data about abnormally big changes as some sort of entry or exit signals.

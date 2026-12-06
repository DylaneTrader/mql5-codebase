# Smart Liquidity Hunter — Confirmed Swing Sweeps for MT5

- **Catégorie** : Indicators
- **Auteur** : [Sondang Manik](https://www.mql5.com/en/users/fxliner)
- **Publié** : 2026-11-14T21:08Z
- **Mis à jour** : 2026-11-24T11:24Z
- **Source** : https://www.mql5.com/en/code/79546
- **Fichiers** : `Smart_Liquidity_Hunter_MT5.mq5`

> Closed-bar sweeps of confirmed swing levels, with wick, volatility and freshness filters, liquidity lines, a dashboard and optional alerts.

## Description

### Overview

Smart Liquidity Hunter v1.11 is a MetaTrader 5 indicator for identifying price sweeps around previously confirmed swing highs and lows. It uses OHLC prices as a liquidity proxy: it does not read actual resting orders or stop-loss locations, and it does not execute trades.

### Signal rules

A bullish signal requires a closed candle to sweep below an eligible swing low and close back above it. A bearish signal requires a sweep above an eligible swing high followed by a close back below it.

The penetration must exceed the larger of the fixed points threshold and the volatility threshold. Volatility is calculated as the simple mean of true ranges from candles preceding the signal candle. The configured wick, closing-position, freshness and optional candle-direction filters must also pass.

Only swings already confirmed before the signal candle are eligible. A candle qualifying in both directions is skipped. The unfinished candle does not receive a signal arrow.

### Inputs and defaults

* **SwingStrength = 3**: Candles required on each side of a swing point.
* **MaxSwingAge = 100**: Maximum distance in bars from the signal candle to an eligible swing.
* **MaxBarsToScan = 1000**: Maximum number of closed historical candles calculated.
* **MinSweepPoints = 12**: Fixed sweep threshold in symbol points.
* **VolatilityPeriod = 14**: Lookback for the simple mean of preceding true ranges.
* **MinSweepVolRatio = 0.10**: Mean true range multiplier for the volatility-based sweep threshold.
* **MinWickPercent = 25.0**: Minimum rejection wick as a percentage of candle range: lower wick for bullish setups, upper wick for bearish setups.
* **MinCloseLocationPct = 60.0**: Minimum closing position measured from the low for bullish setups and from the high for bearish setups. At the default 60, bullish closes must lie within the upper 40% of the range and bearish closes within the lower 40%.
* **RequireFreshLevel = true**: Exclude levels previously pierced by an intervening candle.
* **RequireCandleColor = false**: When enabled, require close above open for bullish setups and close below open for bearish setups.
* **ShowLiquidityLevels = true**: Display eligible swing-high and swing-low levels.
* **ShowDashboard = true**: Display the chart information panel.
* **ArrowPaddingPoints = 8**: Minimum arrow offset from the candle high or low, in symbol points.
* **ArrowOffsetVolRatio = 0.18**: Mean true range multiplier for arrow spacing. The greater of this offset and ArrowPaddingPoints is used.
* **DashboardInstanceId = A**: Identifier of 1-40 characters. Each indicator instance on the same chart must use a different ID.
* **DashboardTextColor = clrDodgerBlue**: Dashboard text color.
* **AlertPopup = false**: Enable popup alerts for new closed-bar signals.
* **AlertSound = false**: Play alert.wav for new closed-bar signals.
* **AlertPush = false**: Enable push alerts; configure the terminal notification settings before use.
* **DashboardX = 15**: Dashboard distance from the chart's left edge, in pixels.
* **DashboardY = 30**: Dashboard distance from the chart's top edge, in pixels.

### Chart examples

Green arrows mark bullish sweeps below the qualifying closed candle. Red arrows mark bearish sweeps above the qualifying closed candle. Dotted lines show eligible swing-high and swing-low levels.

The dashboard shows the latest eligible levels and most recent signal in the scanned history. A historical screenshot may therefore show an earlier signal than the dashboard's last-signal timestamp.

![MT5 EURUSD H1 — bullish sweep example](https://c.mql5.com/18/561/SLH_QA_MT5_bullish.png "MT5 EURUSD H1 — bullish sweep example")

Figure 1. MT5, EURUSD H1: a historical bullish sweep signal.

![MT5 EURUSD H1 — bearish sweep example](https://c.mql5.com/18/561/SLH_QA_MT5_bearish.png "MT5 EURUSD H1 — bearish sweep example")

Figure 2. MT5, EURUSD H1: a historical bearish sweep signal.

### Usage notes

Start with the default inputs. Swing confirmation requires subsequent candles, so a swing is not available immediately when its high or low forms. Historical output depends on inputs, available price history and the calculation window.

Alerts are disabled by default. Initial attachment, history resets and catch-up batches do not trigger historical alerts. For multiple instances, use distinct DashboardInstanceId values, such as A and B, and different DashboardY positions.

### Version 1.11

Dashboard object names now remain stable across profile reloads, preventing duplicate labels. Signal calculations are unchanged. A marked sweep does not establish that a reversal will follow.

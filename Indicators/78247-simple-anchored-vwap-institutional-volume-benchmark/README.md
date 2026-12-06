# Simple Anchored VWAP - Institutional Volume Benchmark

- **Catégorie** : Indicators
- **Auteur** : [Maksim Ermolin](https://www.mql5.com/en/users/ermolin81)
- **Publié** : 2026-10-10T16:13Z
- **Mis à jour** : 2026-10-22T10:29Z
- **Source** : https://www.mql5.com/en/code/78247
- **Fichiers** : `Simple_Anchored_VWAP.mq5`

> Clean and efficient Anchored VWAP (AVWAP) indicator for MetaTrader 5. Calculates volume-weighted average price from a user-defined anchor date with optional volatility standard deviation bands.

## Description

### Simple Anchored VWAP for MetaTrader 5

**Anchored VWAP (AVWAP)** calculates the volume-weighted average price (fair value benchmark) starting from a specific, user-defined point in time rather than an arbitrary midnight session reset.

Popularized by Brian Shannon, Anchored VWAP enables traders to track the true break-even benchmark price of institutional participants from key market catalysts:

* Major economic news releases (CPI, Non-Farm Payrolls, Rate Decisions)
* Key swing highs and swing lows
* Session opens (London, New York, Tokyo)
* Weekly and Monthly opens

### Features

* **Custom Anchor Date/Time:** Anchor calculation to any historical date/time.
* **Auto Volume Detection:** Automatically detects whether your broker provides Tick Volume (Forex) or Real Volume (Futures, Indices, Stocks, Crypto).
* **Applied Price Flexibility:** Calculate based on Typical Price (H+L+C)/3, Close, Median, or Weighted price.
* **Standard Deviation Bands:** Optional Upper and Lower volatility bands (+/- 1 SD or custom multiplier) to identify statistical overbought/oversold extremes.
* **Zero Memory Leaks:** Fully optimized OnCalculate routine suitable for backtesting and multi-timeframe analysis.

### Input Parameters

* **InpAnchorTime:** Anchor Date and Time (e.g. 2026.10.01 00:00).
* **InpAppliedPrice:** Price source (Default: PRICE\_TYPICAL).
* **InpVolumeType:** VOL\_AUTO (auto-detect), VOL\_TICK, or VOL\_REAL.
* **InpShowBands:** Enable/Disable volatility standard deviation bands.
* **InpBandMultiplier:** Standard deviation multiplier (Default: 1.0).

  

![Simple Anchored VWAP Indicator](https://c.mql5.com/18/559/Simple_AVWAP_Chart__1.jpg)

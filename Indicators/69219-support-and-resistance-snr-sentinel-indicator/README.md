# Support and Resistance(SNR) Sentinel  Indicator

- **Catégorie** : Indicators
- **Auteur** : [Chukwubuikem Okeke](https://www.mql5.com/en/users/bikeen)
- **Publié** : 2026-02-09T10:22Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/69219
- **Fichiers** : `SNR_SENTINEL.mq5`

> Adaptive Support & Resistance indicator that automatically detects, tracks, and updates the nearest valid S/R levels using configurable confirmation bars. Levels dynamically shift after confirmed breakouts and extend forward in real time.

## Description

**SNR Sentinel** — Adaptive Support & Resistance Engine for MT5

SNR Sentinel is an advanced, self-adjusting Support & Resistance indicator designed to track only the most relevant price levels in real time. Instead of cluttering the chart with outdated lines, SNR Sentinel continuously detects, validates, monitors, and replaces support and resistance levels based on confirmed price structure and breakout behavior. Built around strict left-right bar confirmation logic, the indicator identifies statistically valid swing highs and lows, projects them forward, and automatically shifts to the next meaningful level after a confirmed breakout.

This makes SNR Sentinel an ideal companion for:

> * Price-action traders
> * Breakout and retest strategies
> * Market structure and S/R-based decision systems

### **Core Features**

1. **Adaptive Nearest-Level Tracking**

* Always displays the closest valid support and resistance relative to current price.
* Automatically updates when newer, more relevant levels appear

2. **Confirmation-Based S/R Detection**

* Levels are validated using configurable left/right confirmation bars, filtering out weak or noisy swings.
* Ensures only structurally meaningful highs and lows are considered.

3. **Intelligent Breakout Handling**

* A level is considered broken only after a candle close beyond it.
* Broken levels are visually marked and queued for replacement.
* The engine then scans historically for the next logical level price is likely to react to.

4. **Dynamic Forward Projection**

* Active levels are continuously extended into the future.
* No ray objects — clean, controlled projections that update per bar.

5. **Minimalist & Chart-Friendly**

* Exactly one support and one resistance at any time.
* No repainting, no clutter, no redundant levels.

### **Best Use Cases**

* Entry confluence for breakouts and pullbacks
* Identifying reaction zones for scalping and swing trading
* Market structure validation (HH / LL environments)
* Clean S/R framework for EAs and discretionary trading

[![SNR Sentinel Inputs](https://c.mql5.com/18/176/ME-SNR_-1__1.png "SNR Sentinel Inputs")](https://c.mql5.com/18/176/ME-SNR_-1.png "https://c.mql5.com/18/176/ME-SNR_-1.png") [![SNR Sentinel on the Chart 1](https://c.mql5.com/18/176/ME-SNR_2A__1.png "SNR Sentinel on the Chart 1")](https://c.mql5.com/18/176/ME-SNR_2A.png "https://c.mql5.com/18/176/ME-SNR_2A.png") [![SNR Sentinel on the Chart 2](https://c.mql5.com/18/176/ME-SNR_2__1.png "SNR Sentinel on the Chart 2")](https://c.mql5.com/18/176/ME-SNR_2.png "https://c.mql5.com/18/176/ME-SNR_2.png")

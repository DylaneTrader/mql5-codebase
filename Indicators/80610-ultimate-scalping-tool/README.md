# Ultimate Scalping Tool

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2026-12-11T06:44Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80610
- **Fichiers** : `UltimateScalpingTool.mq5`

> Composite scalping oscillator: ADX/DI trend, RSI momentum, ATR volatility and Chaikin Money Flow in one line, Quantum Flux candles, HTF EMA filter and a dashboard. MQL5 port of the TradingView script by BullByte.

## Description

Composite scalping oscillator drawn in a separate window.

![Ultimate Scalping Tool](https://c.mql5.com/18/563/UltimateScalpingTool__1.png "Ultimate Scalping Tool")

### Components

* **Trend:** ADX and DI+/DI- (Wilder smoothing).
* **Momentum:** RSI.
* **Volatility:** ATR normalised by the close.
* **Volume pressure:** Chaikin Money Flow on tick volume.

Optional adaptive weights, dynamic thresholds, a DI reversal filter and early signals. Market-mode presets: Crypto, Stocks, Options, Forex, Custom.

### What it draws

* The oscillator, its Flux MA and the +/-25 levels.
* **Quantum Flux candles:** yellow = confirmed Strong Buy, purple = confirmed Strong Sell.
* A dashboard with trend, momentum, signals, HTF filter, ADX and volatility regime.

A confirmed signal needs the basic and advanced signals to agree plus a higher-timeframe EMA 9 / 21 filter (M15 by default). The HTF value is used only after the HTF bar has closed, so there is no look-ahead.

Signals are evaluated on closed bars only (no repainting). Popup and push alerts are optional. A matching Expert Advisor is published separately.

**Credit:** MQL5 port of the open-source TradingView script "Ultimate Scalping Tool" by **BullByte**. All credit for the idea goes to the original author.

Test on a demo account first. Past results do not guarantee future results.

# Scalping Entry Exit DiGet

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2026-12-11T06:45Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80611
- **Fichiers** : `ScalpingEntryExitDiGet.mq5`

> Candlestick-pattern scalper: hammer, engulfing, morning/evening star, shooting star and head & shoulders signals with ATR stop loss and risk-reward take profit drawn on the chart. MQL5 port of the TradingView script by DiGet.

## Description

Candlestick-pattern entry / exit indicator for scalping.

![Scalping Entry Exit DiGet](https://c.mql5.com/18/563/ScalpingEntryExitDiGet__1.png "Scalping Entry Exit DiGet")

### Signals

* **BUY:** bullish hammer, bullish engulfing or morning star.
* **SELL:** shooting star, bearish engulfing, evening star, or a head & shoulders shape over the lookback (optional).

### Levels

* Stop loss = 1 ATR from the close.
* Take profit = risk-reward ratio x ATR (2 by default).

Every signal gets an arrow, a label with the pattern names and its SL / TP drawn as dotted lines, like the original.

Signals are evaluated on closed bars only (no repainting). Popup and push alerts (with the SL / TP prices) are optional. A matching Expert Advisor is published separately.

**Credit:** MQL5 port of the open-source TradingView script "Scalping Entry/Exit Indicator by DiGet" (published by **mikailhs**). All credit for the idea goes to the original author.

Test on a demo account first. Past results do not guarantee future results.

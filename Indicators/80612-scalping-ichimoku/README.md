# Scalping Ichimoku

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2026-12-11T06:45Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80612
- **Fichiers** : `ScalpingIchimoku.mq5`

> Ichimoku scalper built from the Donchian midpoint of the close: cloud breakout plus conversion/base cross gives alternating Long/Short arrows. MQL5 port of the TradingView script by ThiagoSchmitz.

## Description

Scalping signals from an Ichimoku cloud built on the **close** (Donchian midpoint of the close).

![Scalping Ichimoku](https://c.mql5.com/18/563/ScalpingIchimoku__1.png "Scalping Ichimoku")

### Settings

* Conversion 9, base 26, leading span B 52, displacement 26.
* Draws the conversion line, base line, lagging span and the cloud.

### Signals

* **Long:** the close crosses above the cloud and the conversion line is above the base line.
* **Short:** the close crosses below the cloud.
* Long and short signals alternate like the original.

**Note:** in the original script the short condition is latched by a *bullish* conversion / base cross. This is kept by default; the input "Fix short latch" uses a bearish cross instead.

Signals are evaluated on closed bars only (no repainting). Popup and push alerts are optional. A matching Expert Advisor is published separately.

**Credit:** MQL5 port of the open-source TradingView script "Scalping Ichimoku" by **ThiagoSchmitz**. All credit for the idea goes to the original author.

Test on a demo account first. Past results do not guarantee future results.

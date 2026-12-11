# Scalping PullBack Tool

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2026-12-11T06:42Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80606
- **Fichiers** : `ScalpingPullBackTool.mq5`

> Trend-pullback scalping tool for M1-M15: PAC channel (EMA 34 of Heikin Ashi high/low), EMA 89/200 ribbon, coloured bars, fractals and Buy/Sell arrows with alerts. MQL5 port of the TradingView script by JustUncleL.

## Description

Trend-pullback scalping tool for M1, M5 and M15 charts. All calculations use Heikin Ashi candles (switchable), like the original.

![Scalping PullBack Tool on XAUUSD M5](https://c.mql5.com/18/563/ScalpingPullBackTool__1.png "Scalping PullBack Tool on XAUUSD M5")

**What it draws**

* **PAC channel**: EMA 34 of the Heikin Ashi high and low (grey band) with a red centre line on the HA close.
* **EMA ribbon**: EMA 89 (green), EMA 200 (blue) and an optional EMA 600.
* **Bar colours**: blue when the HA close is above the PAC, red below it, grey inside.
* **Fractals**: Bill Williams fractals (optionally the "ideal" fractals only).
* **Buy / Sell arrows** with popup and push alerts.

**Signal logic**

Up-trend = EMA 89 above EMA 200 and the PAC channel above EMA 200. A Buy appears when, in an up-trend, a Heikin Ashi candle opens inside the PAC and closes above it within 3 bars of a dip below the PAC centre (a pullback that resumes the trend). The Sell signal is the mirror image. A new signal is only allowed after the previous one is cancelled by the HA close crossing back over the PAC centre.

Signals are evaluated on closed bars only, so arrows do not repaint. A matching Expert Advisor is published separately.

**Credit**: MQL5 port of the open-source TradingView script "Scalping PullBack Tool R1.1" by **JustUncleL**. All credit for the idea goes to the original author.

Test on a demo account first. Past results do not guarantee future results.

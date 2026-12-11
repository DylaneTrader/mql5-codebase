# Scalping Support Resistance

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2026-12-11T06:43Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80608
- **Fichiers** : `ScalpingSupportResistance.mq5`

> Support / resistance stop-entry scalper: level = lowest HLC3 of 10 bars taken 5 bars back, buy/sell stop at the level, TP/SL as % of the level, trades replayed on the chart. MQL5 port of the TradingView script by HPotter.

## Description

Scalping support / resistance strategy indicator, replayed on the chart bar by bar.

![Scalping Support Resistance](https://c.mql5.com/18/563/ScalpingSupportResistance__1.png "Scalping Support Resistance")

### How it works

* **Level** = the lowest HLC3 of the last 10 bars, taken 5 bars back. It is drawn green when price is below it and red when price is above it.
* While flat, a **buy stop** waits at the level when price is below it, and a **sell stop** when price is above it.
* Take profit and stop loss are **1%** of the level (inputs).
* The indicator shows the fills, the TP / SL lines during a trade, the exits (x) and colours the bars by position.

Signals are evaluated on closed bars only (no repainting). Popup and push alerts are optional. A matching Expert Advisor is published separately.

**Credit:** MQL5 port of the open-source TradingView script "Scalping Support Resistance Strategy" by **HPotter**. All credit for the idea goes to the original author.

Test on a demo account first. Past results do not guarantee future results.

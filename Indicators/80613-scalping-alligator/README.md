# Scalping Alligator

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2026-12-11T06:46Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80613
- **Fichiers** : `ScalpingAlligator.mq5`

> Bill Williams Alligator scalper on Heikin Ashi hl2 with selectable average: long when HA candles are bullish and the alligator opens upward, exit when the order breaks. MQL5 port of the TradingView script by 03.freeman.

## Description

Scalping with the Bill Williams Alligator, calculated on Heikin Ashi hl2 (switchable).

![Scalping Alligator](https://c.mql5.com/18/563/ScalpingAlligator__1.png "Scalping Alligator")

### Lines

* Jaw 13 / teeth 8 / lips 5 with offsets 8 / 5 / 3, in the original colours.
* Selectable average: SMA, EMA, WMA, linear regression or VWMA (tick volume).

### Signals

* **Long:** the last two Heikin Ashi candles are bullish and jaw < teeth < lips. The long is closed when that order breaks.
* **Short:** mirrored.
* Entry arrows and exit marks (x) are drawn on the chart.

Signals are evaluated on closed bars only (no repainting). Popup and push alerts are optional. A matching Expert Advisor is published separately.

**Credit:** MQL5 port of the open-source TradingView script "Scalping with Bill Williams Alligator" by **03.freeman**. All credit for the idea goes to the original author.

Test on a demo account first. Past results do not guarantee future results.

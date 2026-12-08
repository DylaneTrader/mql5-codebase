# Spread indicator MT5

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2025-02-03T01:30Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/55513
- **Fichiers** : `Spread.mq5`

> Spread MetaTrader indicator displays current spread in the main window of the chart. You can modify the font parameters, indicator's position and the normalization of the spread value. The spread is redrawn after each tick, ensuring the most current and active spread value. This can be useful for brokers with variable spreads or with spreads that are widened often. You can also enable a spread label to be shown near the current Bid line. The indicator is available for both MT4 and MT5.

## Description

**Spread MetaTrader indicator** — displays current spread in the main window of the chart. You can modify the font parameters, indicator's position and the normalization of the spread value. The spread is redrawn after each tick, ensuring the most current and active spread value. This can be useful for brokers with variable spreads or with spreads that are widened often. You can also enable a spread label to be shown near the current Bid line. The indicator is available for both MT4 and MT5.

## Input parameters

* **UseCustomPipSize** (default = false) — if *true*, the pip size will be based on **DecimalPlaces** input parameter, otherwise, the broker's default pip size will be used.
* **DecimalPlaces** (default = 0) — the number of decimal places in a pip. E.g. "4", if the pip looks like "0.0001".
* **AlertIfSpreadAbove** (default = 0) — if above zero, then one or more of the defined alerts will be issued if spread goes above given value.
* **AlertNative** (default = true) — if *true*, then a native popup alert will be used.
* **AlertSound** (default = false) — if *true*, then a sound alert will be played.
* **AlertEmail** (default = false) — if *true*, alerts will be sent via email. Email should be properly configured in MetaTrader via *Tools->Options->Email*.
* **AlertNotification** (default = false) — if *true*, alerts will be sent via push notifications to your mobile device. Notifications should be properly configured in MetaTrader via *Tools->Options->Notifications*.
* **DrawLabel** (default = false) — if *true*, a small text label with the current spread value will be drawn near the Bid line.
* **font\_color** (default = Red) — color of the spread indicator.
* **font\_size** (default = 14) — size of the spread indicator.
* **font\_face** (default = "Arial") — font of the spread indicator.
* **corner** (default = ANCHOR\_LEFT\_UPPER) — location for the spread indicator on the chart.
* **spread\_distance\_x** (default = 10) — horizontal distance from the corner to indicator.
* **spread\_distance\_y** (default = 130) — vertical distance from the corner to indicator.
* **DrawTextAsBackground** (default = false) — if *true*, the text label with the spread value will be drawn as background. It can be useful if you want to prevent the indicator from obscuring the chart.
* **label\_font\_color** (default = Red) — color of the spread label.
* **label\_font\_size** (default = 13) — size of the spread label.
* **label\_font\_face** (default = "Courier") — font of the spread label.

![](https://c.mql5.com/18/158/Spread__2.png) ![](https://c.mql5.com/18/158/Spread__3.png)

# Support and Resistance MT5

- **Catégorie** : Indicators
- **Auteur** : ?
- **Publié** : 2025-02-03T03:03Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/55515
- **Fichiers** : `Support_and_Resistance.mq5`

> Support and Resistance MetaTrader indicator as the name of this indicator suggests, it displays the support and resistance levels. It shows them directly on the chart, providing an easy help when you want to set stop-loss or take-profit level, or when you want to see the next market target. This indicator uses the standard MetaTrader Fractals indicator (by Bill Williams' method) and has no changeable input parameters. This indicator is available for MetaTrader version 4 and 5.

## Description

**Support and Resistance MetaTrader indicator** — as the name of this indicator suggests, it displays the support and resistance levels. It shows them directly on the chart, providing an easy help when you want to set stop-loss or take-profit level, or when you want to see the next market target. This indicator uses the standard MetaTrader Fractals indicator (by Bill Williams' method) and has no changeable input parameters. This indicator is available for MetaTrader version 4 and 5.

## Input parameters

* **EnableNativeAlerts** (default = false) — if *true*, a native MetaTrader popup alert will be used when price closes above or below the support or resistance level.
* **EnableEmailAlerts** (default = false) — if *true*, an email message will be sent when price closes above or below the support or resistance level. Email should be properly configured in MetaTrader via *Tools->Options->Email*.
* **EnablePushAlerts** (default = false) — if *true*, an email message will be sent when price closes above or below the support or resistance level. Notifications should be properly configured in MetaTrader via *Tools->Options->Notifications*.
* **TriggerCandle** (default = Previous) — the candle to issue alerts on: *Previous* — the most recently closed candle or *Current* — the yet unfinished candle.

[![](https://c.mql5.com/18/158/Support_and_Resistance__3.png)](https://c.mql5.com/18/158/Support_and_Resistance__2.png "https://c.mql5.com/18/158/Support_and_Resistance__2.png")

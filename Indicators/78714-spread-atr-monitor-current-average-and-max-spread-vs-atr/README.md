# Spread ATR Monitor - current, average and max spread vs ATR

- **Catégorie** : Indicators
- **Auteur** : [Jefry Francisco Rodriguez Campos](https://www.mql5.com/en/users/jefryrodriguez)
- **Publié** : 2026-11-02T04:08Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/78714
- **Fichiers** : `SpreadATRMonitor.mq5`

> Shows the current spread next to its recent average and maximum and compares it with ATR, so you can see at a glance when trading costs are too high relative to the symbol's normal movement.

## Description

Spread ATR Monitor shows how expensive it is to trade right now compared with the normal movement of the symbol. A spread of 20 points is nothing on gold and a lot on EURUSD; comparing it with ATR puts it in context.

* Current spread, plus the average and maximum spread over the last N ticks.
* ATR of the last closed bar, in points.
* Spread as a percentage of ATR, with a warning colour when it is above a configurable threshold (10% by default).

Useful before manual entries, around session opens and news, and to choose a sensible maximum-spread filter for an Expert Advisor. The indicator does not trade: it only reads prices and draws labels.

**Inputs**

* Ticks used for the average and maximum spread.
* ATR period (current timeframe).
* Warning threshold: spread as % of ATR.
* Panel corner, X/Y offsets, normal and warning colours.

Example (screenshot): XAUUSD M15, spread 20 points against an ATR of 761 points, 2.6%.

![Spread ATR Monitor on XAUUSD M15](https://c.mql5.com/18/560/SpreadATRMonitor.png "Spread ATR Monitor on XAUUSD M15")

# Pacific Clock - US Pacific time on the chart (PST/PDT)

- **Catégorie** : Indicators
- **Auteur** : [Archie Stuart Clarke](https://www.mql5.com/en/users/actrades83)
- **Publié** : 2026-11-25T15:33Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80046
- **Fichiers** : `PacificClock.mq5`

> Shows US Pacific time on the chart, with the broker's time beside it, and the Pacific time of any candle under the mouse.

## Description

Pacific Clock is an indicator for MetaTrader 5 that shows the current US Pacific time on a line just above the chart's time scale. It updates every second and shows PST or PDT beside the time. It is for traders who think in Pacific time but use a broker whose server runs in another time zone. It can show the broker's time on the same line, so the two can be compared at a glance. Move the mouse over a candle and it shows the Pacific day and time of that candle.

It follows US daylight saving by itself: second Sunday of March to first Sunday of November. That rule was checked against the official time-zone records for 2020 to 2030 with no mismatches. It can be used on any symbol and any timeframe. The candle time is most useful on charts of one day or less per candle. It was looked at on EURUSD H1.

What it does not do: it gives no trading signals, and apart from its two text labels it draws nothing on the chart. It relies on the computer's own clock being right. The candle time is worked out from the gap between the broker's time and UTC at this moment. If the broker moves its own server clock for summer time, candles from before its last change show one hour out. It was looked at on one broker, whose server runs on UTC, so a broker in another time zone has not been seen on a chart.

Testing: a test script tried every mouse position across the chart at five zoom levels, about 6,400 positions. The label picked the nearest candle every time. The picture shows the clock line at the bottom left and the label for the candle under the mouse above it.

Inputs (defaults):

* Text before the time: Pacific
* Show seconds on the clock: on / off
* Also show the broker (server) time on the clock line: on / off
* Show the Pacific time of the candle under the mouse: on / off
* Font size: 9
* Font: Arial
* Text colour: DodgerBlue
* Clock, distance from the left edge (pixels): 6
* Distance above the time scale (pixels): 3![](https://c.mql5.com/18/562/PacificClock-on-chart__1.png)

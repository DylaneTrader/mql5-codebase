# History Gaps: find missing bars before you backtest

- **Catégorie** : Indicators
- **Auteur** : [Bayram Erhan Partal](https://www.mql5.com/en/users/eropar)
- **Publié** : 2026-12-01T09:14Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80328
- **Fichiers** : `HistoryGaps.mq5`

> Checks the chart's history against the symbol's trading sessions and separates real holes from holiday short sessions and days without bars. Marks the holes on the chart, shows coverage and the largest hole, warns when the history stops short of now, and can write a CSV report.

## Description

A backtest is only as good as the bars under it. MetaTrader 5 does not warn you when the history has holes: the chart simply draws the next bar, and an Expert Advisor tested over the gap never sees the move that happened inside it. The usual check, counting bars or looking for time jumps, flags every weekend and every daily break, so the real holes are lost in the noise.

This indicator reads the symbol's trading sessions from the symbol specification and expects a bar only when the market was open. Every missing bar is then sorted into one of three kinds, so you can tell a data problem from a holiday.

![](https://c.mql5.com/18/563/5418132789066.png)

XAUUSD M15 since November 2023: one real hole of 2 bars, 42 short sessions around holidays, 4 days without bars

**The three kinds**

* **Hole**: bars are missing while the session was open on both sides. This is the one that can change a backtest. Marked with a red line.
* **Short session**: the market opened late or closed early, as on Thanksgiving, Christmas Eve or US bank holidays. On such a day, thin-trading gaps count here too. Usually not a data problem.
* **Day with no bars**: a trading day by the session table, but not a single bar (Good Friday, 25 December, 1 January on many feeds).

**What the panel shows**

* The first date checked. If it is later than you asked for, the terminal holds fewer bars: raise "Max bars in chart" in the terminal settings.
* Coverage: the share of session bars present, with short sessions and empty days left out
* Number of holes, bars missing in them, and the largest one with its time
* Number of short sessions and of days with no bars
* Whether the history reaches the current server time, or how many bars it stops short

Hover a line on the chart to see the kind, the start and end time, and the number of bars.

**Input parameters**

* **Days to check**: counted back from the last bar.
* **Mark gaps on the chart**: draw a vertical line after each hole.
* **Also mark short sessions and empty days**: dotted grey lines for those as well.
* **Write a CSV report**: every gap with kind, start, end and bars, saved to MQL5\Files\HistoryGaps\_<symbol>\_<timeframe>.csv.
* **Colours, font size**: for dark and light charts.

**Notes**

It checks the timeframe of the chart it is on, from M1 to D1. Each new day it checks again. The session table is the broker's: if it lists hours the market never trades, those show up as holes, which is worth knowing too. A short session is a guess from where the gap sits; the CSV lets you check any of them. The indicator draws objects only and has no buffers.

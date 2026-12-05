# Range Expansion Clock: When the Day's Range Actually Gets Made.

- **Catégorie** : Indicators
- **Auteur** : [Victor Oluwasomidotun Akindipe](https://www.mql5.com/en/users/theredeemed16)
- **Publié** : 2026-11-26T23:36Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80116
- **Fichiers** : `RangeExpansionClock.mq5`

> A per-hour profile of when the day's range actually gets built, plus a live readout of whether today is running ahead of or behind its usual pace

## Description

Range Expansion Clock

**Category: Indicators.**

### The idea behind it

"Range expands during London/NY overlap" is something every trader has heard, but almost nobody has actually looked at their own chart's history to check which hours, specifically, build the range on the pairs and sessions they trade. This indicator does that check for you, continuously. It walks back over a chosen lookback window, buckets every hour of the day by how much of that day's eventual high-low range got added during that hour, and keeps a running average per hour. The result is a small histogram sitting on your chart showing, hour by hour, roughly what share of a typical day's range shows up there.

The live half of the panel takes that same profile and compares it to today. It tracks today's range so far against the average full-day range and compares that to what the historical profile says you should typically have built by the current hour. Running ahead of the typical pace suggests an expansion day; running behind it suggests compression — useful context before deciding whether a breakout is likely to hold or a range is likely to keep holding.

### How to interpret it

* Each bar in the mini histogram is one hour of the day (broker/server time); taller bars are hours that historically contribute more to the day's total range.
* The current hour's bar is highlighted so you can see at a glance where "now" sits on the historical profile.
* The "Today built" figure is today's running range as a percentage of the average full-day range over the lookback window — it can exceed 100% on an unusually volatile day.
* The "Typical by now" figure is the historical average of how much of the day's range is normally in place by this hour — compare the two directly.
* A backfill runs once on attach, so the histogram is populated immediately rather than needing weeks to fill in from scratch.

### External variables (inputs)

| Input | Default | Purpose |
| --- | --- | --- |
| InpWorkTimeframe | PERIOD\_H1 | Timeframe the hourly buckets are measured on. Keep at H1 for a true hour-by-hour profile. |
| InpLookbackDays | 40 | How many days of history the one-time backfill walks to seed the averages. |
| InpCorner | CORNER\_LEFT\_UPPER | Chart corner the panel is anchored to. |
| InpCornerX | 20 | Panel X offset in pixels. |
| InpCornerY | 20 | Panel Y offset in pixels. |
| InpBarWidth | 10 | Width in pixels of each hourly histogram bar. |
| InpBarMaxH | 80 | Maximum height in pixels for the tallest histogram bar. |

### Recommended use

* Attach once per symbol — the hour-of-day profile is specific to that symbol's own session behavior and won't transfer cleanly to a different instrument.
* Most useful on symbols with a clear session structure (FX majors, indices); a near-24-hour, session-flat market like some crypto pairs will show a much flatter histogram, which is itself informative.
* Treat it as context, not a signal — it tells you how typical today's pace is, not which direction the remaining range will run.
* Re-attaching resets the backfill from current history; the live averages improve further the longer the indicator stays running going forward.
* Pure visualization — it places no orders and holds no position.

![](https://c.mql5.com/18/562/fig1_range_expansion_clock__2.png)

*Fig. 1. Range Expansion Clock panel — hourly contribution histogram with the current hour highlighted, and the live today-vs-typical readout (shown in black & white per Code Base image guidelines).*

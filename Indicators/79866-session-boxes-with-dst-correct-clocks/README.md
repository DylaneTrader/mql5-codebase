# Session Boxes with DST-correct clocks

- **Catégorie** : Indicators
- **Auteur** : [Bayram Erhan Partal](https://www.mql5.com/en/users/eropar)
- **Publié** : 2026-11-21T15:50Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79866
- **Fichiers** : `SessionBoxes.mq5`

> Tokyo, London and New York session boxes with high-low range, kept on the right hours through every clock change, plus a live clock panel.

## Description

Most session indicators shift every session by one fixed offset from the server time. The United States and Europe change their clocks on different weekends, so for a few weeks every spring and autumn those boxes sit one hour away from the real London or New York session.

This indicator starts from each city's local session hours, converts them to UTC through that city's own daylight saving calendar, and then to your broker's server time. The boxes stay on the right hours through every clock change, and the history drawn for past days uses the rules that were valid on those days.

![Session Boxes](https://c.mql5.com/18/562/sessionboxes_codebase.png "Session Boxes")

XAUUSD M20: Tokyo, London and New York boxes with their ranges, and the clock panel

**Sessions**

* Tokyo 09:00-18:00 JST (Japan has no daylight saving time)
* London 08:00-17:00 local time (UK daylight saving: last Sunday of March to last Sunday of October)
* New York 08:00-17:00 local time (US daylight saving: second Sunday of March to first Sunday of November)

**How to read it**

Each box spans the session from its open to its close and from its high to its low. The label shows the session hours in local time and the range (high minus low) in price units. A session that is still running grows with every new bar. The London label sits below its box and the other labels above, so overlapping sessions stay readable.

The clock panel shows the live time on the server, in UTC, London, New York and Tokyo, each with its current offset or zone name (GMT/BST, EST/EDT). It updates every second, also when no new quotes arrive, and takes its colors from the chart's color scheme.

**Input parameters**

* **Broker server clock**: "New York + 7h" means the server runs at GMT+2 in winter and GMT+3 in summer, switching with US daylight saving time. Most MT5 brokers use this clock. "Fixed" applies today's server offset to all history; use it when your broker's server keeps another rule.
* **Days to draw**: how many days of sessions are drawn, counted back from today.
* **Tokyo / London / New York**: show or hide each session.
* **Tokyo / London / New York box color**: color of each session's box and label.
* **Clock panel**: show or hide the clock panel.

**Notes**

In "Fixed" mode today's boxes are always right, but boxes on past days can be one hour off around the clock changes if your broker's offset changed then. The indicator draws objects only and has no buffers. Intraday timeframes (M5 to H1) show the session edges best. Tested on XAUUSD M15 and M20.

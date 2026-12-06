# Previous Day High/Low with First Touch Marker

- **Catégorie** : Indicators
- **Auteur** : [Saad Ferdi](https://www.mql5.com/en/users/saadbig02)
- **Publié** : 2026-11-16T07:24Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79585
- **Fichiers** : `PrevDay_FirstTouch.mq5`

> Draws the previous day's high and low over each day and marks the first touch of each level, with an optional alert.

## Description

![](https://c.mql5.com/18/561/prevday_firsttouch_xauusd_h4.png)

The indicator draws the **previous day's high (PDH)** and **previous day's low (PDL)** over each of the last N days and marks the **first touch** of each level during the day with an arrow. It is meant for traders who watch yesterday's extremes as intraday reference levels and want to see, on history and live, when price reaches them for the first time.

### How it works

* For every day, PDH and PDL are taken from the previous D1 bar of the symbol, so days follow the broker's server time.
* Each pair of levels is drawn only over the day it belongs to (red = PDH, blue = PDL), not as endless lines.
* A touch only counts after price has been at least *MinDist %* away from the level. A day that opens on top of a level does not produce a touch until price has moved away and come back.
* Only the first touch of each level per day is marked (gold arrow), so the chart stays readable.
* Optional alert when today's first touch happens on the current bar (one alert per level per day).

### Inputs

* **InpDays** (10) - number of days to draw.
* **InpMinDistPct** (0.075) - distance from the level, in % of price, that must be reached before a touch counts.
* **InpAlert** (true) - alert on today's first touch.
* **InpHighColor / InpLowColor / InpTouchColor** - colours of PDH, PDL and the first-touch arrows.

### Notes

* Attach it to an intraday chart (H4 or lower). On D1 and above it loads but draws nothing, because there is no intraday first touch to mark.
* The indicator only draws objects (prefix PDFT\_), it has no buffers, and it removes its objects when deleted.
* If D1 history is not loaded yet (for example when the market is closed), it retries every second until the data is available.
* A first touch is a reference point, not a signal. In my own test on gold (2010-2026, 3,637 first touches), trading the break of the level at the first touch won about 50% of the time, and fading it was worse, so use it together with your own rules.

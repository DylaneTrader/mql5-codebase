# Visible Range Volume Profile - up and down volume by price at the chart's right edge

- **Catégorie** : Indicators
- **Auteur** : [Dennis Muchiri Miano](https://www.mql5.com/en/users/mt4egm)
- **Publié** : 2026-12-11T09:54Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80892
- **Fichiers** : `VolumeProfile.mq5`

> A volume profile at the right edge of the chart, as on TradingView: one bar per price row, split into up and down volume, with the point of control and the value area. It covers the visible bars and follows scrolling and zoom, or the last N bars, or today.

## Description

A volume profile shows at which prices the market traded the most. This one draws it at the right edge of the chart the way TradingView's visible range profile does: one horizontal bar per price row, long where the most volume traded, split into up volume and down volume. It marks the point of control, the busiest row, and shades the value area, the rows around it that hold 70 percent of the volume.

![Visible Range Volume Profile on XAUUSD M15: up and down volume per row, point of control in orange](https://c.mql5.com/18/564/volume_profile.png "Visible Range Volume Profile on XAUUSD M15: up and down volume per row, point of control in orange")

**What it covers**

* **The visible bars** (default): the profile follows the chart as you scroll and zoom.
* **The last N bars**, or **today** since the server day began.

**How it is built**

* The price range of the covered bars is cut into equal rows. Each bar's volume is spread evenly over the rows its high-low range covers.
* For a finer split it reads a lower timeframe: the lowest one, from M1 up, whose bar count for the range stays within "Lower-timeframe bars". While that history is still loading it uses the chart's own bars and tries again a second later.
* Up volume comes from bars that closed at or above their open, down volume from the others.
* The value area grows from the point of control one row at a time, always to the side with more volume, until it holds the chosen share.
* It rebuilds at most once a second, and when the visible range changes.

Tick volume is the default. On forex and CFD symbols that is the number of price changes, not traded contracts. Real volume can be chosen where the symbol has it.

It only draws. It has no buffers, places no orders and reads no account data. Its objects are named TVP\_ and are removed with it.

**Inputs**

* **Instance number**: leave it at 0. A script that adds the indicator to several charts sets it.
* **Bars the profile covers**: visible bars, last N bars or today. **N**: 10 to 5000 (default 300).
* **Rows**: 10 to 200 price levels (default 24).
* **Value area**: 50 to 95 percent of the volume (default 70).
* **Volume**: tick or real.
* **Lower-timeframe bars read for detail**: default 20000, 0 uses the chart's bars only.
* **Profile width**: 5 to 60 percent of the chart (default 25).
* **Split each row into up and down volume**, the two colours, and the strength inside and outside the value area.
* **Point of control line** and its colour; **value area high and low lines** (off by default) and their colour.

**Adding it from a script**

A copy that a script puts on another chart with iCustom and ChartIndicatorAdd gets the script's chart from ChartID(). Each copy therefore names itself with a number no other copy has and draws on the chart whose indicator list shows that name. Pass a different first parameter (the instance number) for each chart: for the same symbol, timeframe and inputs iCustom returns the copy it already has.

Questions and ideas: post in the comments.

# Clock (Spread)

- **Catégorie** : Indicators
- **Auteur** : [Marian Beceanu](https://www.mql5.com/en/users/zorbacc)
- **Publié** : 2026-07-29T09:12Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/75452
- **Fichiers** : `Clock_jSpread2.mq5`

> What this indicator does Clock (Spread).mq5 is a MetaTrader 5 chart indicator that displays a small text label in the corner of the chart showing: Countdown timer until the current candle closes (in HH:MM:SS or MM:SS format, depending on timeframe) Current spread (Ask − Bid, in points), shown in parentheses next to the timer. Changelog: Version 2.20: - Spread now colors dynamically based on direction (green = increasing, red = decreasing) - Added configurable inputs for the spread colors

## Description

[![Clock (Spread)](https://c.mql5.com/18/181/Screenshot_from_2026-07-29_12-02-37__1.png "Clock (Spread)")](https://c.mql5.com/18/181/Screenshot_from_2026-07-29_12-02-37.png "https://c.mql5.com/18/181/Screenshot_from_2026-07-29_12-02-37.png")

### What this indicator does

**Clock (Spread).mq5** is a MetaTrader 5 chart indicator that displays a small text label in the corner of the chart showing:

* **Countdown timer** until the current candle closes (in HH:MM:SS or MM:SS format, depending on timeframe)
* **Current spread** (Ask − Bid, in points), shown in parentheses next to the timer

It updates every second via a timer ( EventSetTimer(1) ), so the countdown keeps ticking smoothly even when the market is closed or there's no new price tick. It also refreshes on every new tick ( OnCalculate ).

Example display: < 04:32 (12) — meaning 4 minutes 32 seconds left until candle close, spread is 12 points.

The indicator draws nothing on the price chart itself ( indicator\_plots 0 ); it just places a text label object ( OBJ\_LABEL ) in the corner, and it's built to run safely on many charts at once (it builds a unique object name per chart/symbol/timeframe so instances don't collide).

### Inputs

**Visual settings:**

| Input | Default | Description |
| --- | --- | --- |
| InpFontName | "Trebuchet MS" | Font used for the label text |
| InpFontSize | 12 | Font size |
| InpFontColor | Aqua | Text color, chosen from a dropdown (Aqua, Navy, Teal, Maroon, Lime, Salmon, White, Yellow) |

**Positioning settings:**

| Input | Default | Description |
| --- | --- | --- |
| InpXDistance | 20 | Horizontal offset (pixels) from the top-left corner of the chart |
| InpYDistance | 20 | Vertical offset (pixels) from the top-left corner of the chart |
| InpObjPrefix | "CLK\_" | Prefix used to build a unique internal object name, avoiding conflicts when the indicator runs on multiple charts simultaneously |

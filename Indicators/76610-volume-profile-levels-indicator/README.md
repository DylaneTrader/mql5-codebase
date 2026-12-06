# Volume Profile Levels Indicator

- **Catégorie** : Indicators
- **Auteur** : [Olamide Daniel Adebayo](https://www.mql5.com/en/users/stridz_z)
- **Publié** : 2026-08-26T20:41Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/76610
- **Fichiers** : `VolumeProfileLevels.mq5`

> Builds a horizontal volume histogram over a recent lookback window and marks the Point of Control and Value Area using the standard TPO/volume value-area expansion algorithm not just POC ± a fixed offset. Refreshed once per new bar, drawn as a sidebar next to price.

## Description

Volume Profile Levels

### The idea behind it

A normal chart shows you where price went; a volume profile shows you where the market actually did business. This indicator slices a recent lookback window into equal price rows, tallies how much volume traded at each row, and draws the result as a horizontal histogram sitting beside the price action — the taller the row, the more volume changed hands at that price. From that histogram it derives two of the most widely used reference levels in volume analysis: the **Point of Control** (the single price level with the most volume) and the **Value Area** (the price band containing a chosen percentage of total volume, built outward from the POC using the same row-by-row expansion algorithm used in traditional TPO/volume profile analysis, not a naive fixed-percentage-of-range shortcut).

Each histogram row is also split by whether its volume came from up-closing or down-closing bars, so rows are colored by which side dominated — a quick visual cue for whether the acceptance at that price was more buy-driven or sell-driven, on top of the level itself.

### How to interpret it

* **Histogram rows** — length is proportional to volume at that price row relative to the single busiest row; color shows whether up-closing or down-closing bars contributed more volume to that row.
* **POC line** (default white, solid) — the price row with the single largest volume over the lookback window; often acts as a magnet or a pivot the market returns to.
* **VAH / VAL lines** (default silver, dotted) — the top and bottom of the Value Area; together they bound the price range where **InpValueAreaPercent** of all volume traded. Price trading outside this band is, by definition, in a comparatively low-volume, less "agreed-upon" area.
* **The sidebar's position** — always anchored at the most recent bar, extending to the right; POC/VAH/VAL lines span from the start of the lookback window through the sidebar, so you can see how current price sits relative to them at a glance.
* **Refresh timing** — with **InpUpdateOnNewBarOnly** enabled (default), the whole profile rebuilds once per new bar of the chart it's attached to.

### External variables (inputs)

| Input | Default | Purpose |
| --- | --- | --- |
| InpLookbackBars | 200 | How many of the most recent bars are included in the profile. |
| InpNumRows | 24 | Number of equal-height price rows (histogram buckets) the lookback range is divided into. |
| InpVolumeType | Tick Volume | Which volume series feeds the histogram: Tick Volume or Real Volume (where the broker supplies it). |
| InpValueAreaPercent | 70.0 | Percentage of total volume the Value Area (VAH to VAL) is built to contain, expanded outward from the POC. |
| InpUpdateOnNewBarOnly | true | When true, rebuilds once per new chart bar; when false, rebuilds on every tick. |
| InpShowProfile | true | Draws the histogram rows (the sidebar itself). |
| InpShowPOC | true | Draws the Point of Control line. |
| InpShowValueArea | true | Draws the Value Area High/Low lines. |
| InpProfileMaxWidthBars | 30 | Sidebar width, in bars-equivalent, for the single busiest row; every other row scales proportionally to it. |
| InpBuyDominantColor / InpSellDominantColor | Lime / Red | Row color depending on whether up-closing or down-closing bars contributed more volume to that row. |
| InpPOCColor | White | Color of the Point of Control line. |
| InpValueAreaColor | Silver | Color of the Value Area High/Low lines. |

### Recommended use

Works on any symbol and any timeframe. On symbols with real reported volume, set **InpVolumeType** to Real Volume for a textbook profile; on most retail forex/metals symbols where brokers only report tick volume, the default Tick Volume approximates trading activity reasonably well but is not literally traded size — the same caveat that applies to any volume-based indicator on these symbols.

This indicator makes one deliberate simplification worth knowing: each bar's entire volume is assigned to a single price row using that bar's typical price (H+L+C)/3, rather than spread across every row the bar's high-low range touches. This keeps the rebuild cost bounded and predictable (proportional to **InpLookbackBars**, never the chart's full history), at the cost of slightly less granularity than a full range-weighted profile — a reasonable trade-off for a chart-window overlay refreshed every bar rather than a dedicated profile-only sub-window.

This indicator only reads price and volume data and never places, modifies, or closes any order, so it is safe to run on any account type. All chart objects are created under a single internal name prefix and are fully removed via ObjectsDeleteAll() in OnDeinit() when the indicator is detached, so it leaves nothing behind on the chart.

![](https://c.mql5.com/18/183/VolumeProfile_screenshot.png)  

*Fig. 1. The volume profile sidebar with POC and Value Area on XAUUSD M15. Rendered in black and white per the Code Base image guidelines (750×500 px).*

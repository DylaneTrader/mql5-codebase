# Range compression percentile

- **Catégorie** : Indicators
- **Auteur** : [Adesewa Tolulope Gbadebo](https://www.mql5.com/en/users/adewumi01)
- **Publié** : 2026-09-09T17:39Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/77161
- **Fichiers** : `RangeCompressionPercentile.mq5`

> Ranks the current period's range-so-far against the full historical distribution of past ranges a true percentile, not just a comparison to the average like ADR% and flags statistical compression or expansion on a compact live panel with a percentile gauge.

## Description

### The idea behind it

The usual way to gauge "is today quiet or wild" is Average Daily Range percent — today's range divided by the average of the last N days. That's useful, but it only compares against the mean, which hides the shape of the distribution: a market that's mostly calm with occasional huge spike days will have an inflated average that makes ordinary compressed days look less extreme than they actually are. This indicator answers a sharper question instead: out of the last N completed periods, what percentage had a smaller range than today's range so far? That's a genuine percentile rank, built directly from the empirical distribution of historical ranges rather than a single average figure — the same idea used in statistics to describe where an observation falls within its own distribution, applied here to volatility.

Tight statistical compression (a low percentile) often precedes range expansion, which is why compression readings are commonly watched ahead of breakout setups; conversely a very high percentile flags a day that has already moved further than nearly all of its historical peers, which changes how much room may realistically be left.

### How to interpret it

* **Percentile value** — the percentage of the last **InpLookbackPeriods** completed periods whose full range was smaller than the current period's range so far. 12% means today's range so far is smaller than 88% of the last 100 days.
* **COMPRESSED** (default blue) — percentile at or below **InpCompressionPercentile**; the current period is unusually quiet relative to its own history.
* **EXPANDED** (default red) — percentile at or above **InpExpansionPercentile**; the current period has already moved further than most of its historical peers.
* **NORMAL** (default silver) — anywhere between the two thresholds — an ordinary, unremarkable range so far.
* **The gauge bar** — a simple visual scale from 0 to 100; the marker's position along the track is the percentile itself, so compression and expansion are visible at a glance without reading the exact number.

### External variables (inputs)

| Input | Default | Purpose |
| --- | --- | --- |
| InpRangePeriod | D1 | Which timeframe defines one "range" — Daily is typical, but Weekly or H4 work the same way. |
| InpLookbackPeriods | 100 | How many completed historical periods make up the distribution the current range is ranked against. |
| InpCompressionPercentile | 20.0 | Percentile at or below which the status reads "COMPRESSED." |
| InpExpansionPercentile | 80.0 | Percentile at or above which the status reads "EXPANDED." |
| InpUpdateOnNewBarOnly | true | When true, refreshes once per new chart bar; when false, refreshes on every tick. |
| InpPanelCorner | Left Upper | Chart corner the panel is anchored to. |
| InpPanelXDistance / InpPanelYDistance | 12 / 18 | Panel offset from the chosen corner, in pixels. |
| InpFontSize | 9 | Font size used for every row. |
| InpGaugeWidth / InpGaugeHeight | 160 / 10 | Pixel dimensions of the percentile gauge track. |
| InpCompressedColor / InpNormalColor / InpExpandedColor | DeepSkyBlue / Silver / Red | Color used for the Status row and the gauge marker in each of the three states. |
| InpPanelTextColor / InpPanelBgColor | White / Dark Gray | Static text color and panel background color. |

### Recommended use

Works on any symbol; the percentile is calculated purely from that symbol's own historical range distribution, so it self-calibrates to whatever volatility regime the instrument is currently in without needing manual recalibration. **InpRangePeriod** does not need to match the chart's own timeframe — a Daily range percentile can be read from an M15 chart just as easily as from a D1 chart, since the calculation pulls its own data directly via CopyRates() .

A percentile is a description of where today sits relative to its own history, not a prediction — a COMPRESSED reading raises the odds of expansion but does not guarantee it, and an EXPANDED reading does not mean the move is finished. This indicator only reads price data and never places, modifies, or closes any order, so it is safe to run on any account type.

This indicator draws only through its own panel objects and creates no per-bar chart clutter, so it is safe to run alongside any number of other overlays. All chart objects are created under a single internal name prefix and are fully removed via ObjectsDeleteAll() in OnDeinit() when the indicator is detached, so it leaves nothing behind on the chat

![](https://c.mql5.com/18/184/cod.jpeg)

*Fig. 1. The compression panel and percentile gauge on XAUUSD H1, flagging a compressed range. Rendered in black and white per the Code Base image guidelines*

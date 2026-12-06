# Support/Resistance and Fair Value Gap Zones

- **Catégorie** : Indicators
- **Auteur** : [Saad Ferdi](https://www.mql5.com/en/users/saadbig02)
- **Publié** : 2026-11-15T07:07Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79538
- **Fichiers** : `SR_FVG_Zones.mq5`

> Draws support and resistance levels from confirmed swing highs and lows, and the fair value gaps (3-candle gaps) that price has not filled yet. Rule-based, merges nearby levels by ATR, removes a gap as soon as price trades back through it.

## Description

The indicator draws two kinds of objects on the main chart, both from fixed rules so that the result is the same for every trader and can be tested.

![](https://c.mql5.com/18/561/sr_fvg_zones_xauusd_h1.png)

**Support and resistance.** A level is a confirmed swing high or swing low: the bar's high (or low) must be the extreme of the InpPivotLen bars on each side. A pivot is therefore confirmed only InpPivotLen bars after it formed and never moves afterwards. The scan starts from the most recent pivot and goes back in time; a new level is skipped if it lies closer than InpMergeATR × ATR to a level already kept, so clusters of nearby swings become one line. Levels above the current price are drawn in the resistance colour, levels below in the support colour, and the colour is updated on every tick.

**Fair value gaps.** A bullish gap exists when the low of a bar is above the high of the bar two positions earlier; a bearish gap when the high of a bar is below the low of the bar two positions earlier. Gaps smaller than InpMinGapATR × ATR are ignored. A gap is drawn as a rectangle from its first bar to the right edge of the chart and is removed as soon as any later bar trades back into the far side of the gap (low at or below the gap bottom for a bullish gap, high at or above the gap top for a bearish gap). Only the newest InpMaxGaps open gaps are shown.

Everything is recalculated once per new bar, so the indicator is light even on M1 charts. It has no buffers and creates only chart objects with the prefix SRFVG\_, which are deleted when the indicator is removed.

### Inputs

* **InpPivotLen** (10) – bars on each side that a swing high/low must dominate. Larger values keep only the major levels.
* **InpMaxLevels** (8) – number of support/resistance lines.
* **InpMergeATR** (0.5) – levels closer than this multiple of ATR are merged into one.
* **InpMinGapATR** (0.1) – minimum gap size as a multiple of ATR.
* **InpMaxGaps** (15) – maximum number of open gaps drawn.
* **InpLookback** (1500) – number of bars scanned.
* **InpAtrPeriod** (14) – ATR period used for merging and for the minimum gap size.
* **Colours** – resistance, support, bullish gap and bearish gap.

The levels and gaps are a description of past price structure, not trading signals. A practical use is to export them into an Expert Advisor's logic and measure in the Strategy Tester whether reactions at these zones are better than at random prices on your symbol and timeframe.

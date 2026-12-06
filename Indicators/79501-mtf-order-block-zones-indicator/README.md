# MTF Order Block Zones Indicator

- **Catégorie** : Indicators
- **Auteur** : [Bruno Nunes Myrrha Ribeiro](https://www.mql5.com/en/users/bruno_myrrha)
- **Publié** : 2026-11-13T11:55Z
- **Mis à jour** : 2026-11-13T12:13Z
- **Source** : https://www.mql5.com/en/code/79501
- **Fichiers** : `OrderBlockZonesIndicator.mq5`

> MTF order blocks from the chart timeframe or a higher one, shaded on the chart and followed bar by bar: fresh until price comes back, tested after that with every return counted, broken once a close goes through. Sizes are measured in average ranges, so the defaults fit any symbol, and a new zone absorbs the ones it overlaps, so zones never stack.

## Description

An order block is worth watching only while it holds. Price may have come back to it three times already, or closed straight through it last week, and a plain box tells you neither. This indicator draws order blocks from the chart timeframe or a higher one and follows every zone bar by bar, so the chart shows which zones are untouched, which ones price has visited and how often, and where the latest ones gave way.

![AUDUSD H1: seven live zones, price sitting in a demand zone it has entered twice](https://c.mql5.com/18/561/obz_audusd_h1.png "AUDUSD H1: seven live zones, price sitting in a demand zone it has entered twice")

AUDUSD H1, default settings: seven live zones, price sitting in a demand zone it has entered twice, and the last broken supply left faint.

### Fresh, tested, broken

Every zone starts fresh, in the stronger tone of its color. The first time a candle reaches back into it, the zone turns tested and its fill gets lighter, and each new visit adds to the count. A visit is one entry, not one bar: ten candles inside a zone count as one test. A demand zone breaks when a candle closes below its bottom, a supply zone when a candle closes above its top; a wick through the far edge is not enough. A short tag to the right of the last bar names each zone, for example H1 demand | fresh or H1 supply | 2 tests. Broken zones leave the chart, except the most recent one on each side, which stays as a faint box ending at the bar that broke it.

### What counts as a block

A demand block is a down candle followed by a run of up candles, five by default; a supply block is the mirror image. The run has to carry price far enough from the block candle, the block candle needs a real body, and a near-doji inside the run does not cancel it. The zone price comes from the first candle of the run, from the wick to the body, or optionally from the full high-to-low range or the deepest wick near the block candle.

Every size is measured in average ranges of the block timeframe, so one setting fits any symbol. Across gold, EURUSD, US500, US30 and USTEC on H1, H4 and D1, the defaults found 21.7 to 32.6 blocks per 1,000 bars on all 15 charts, while the same rule written in fixed percentages found 26.7 on gold H1 and only 2.0 on EURUSD H1.

![USDJPY H4: four fresh demand zones stepping up a V-shaped recovery](https://c.mql5.com/18/561/obz_usdjpy_h4.png "USDJPY H4: four fresh demand zones stepping up a V-shaped recovery")

USDJPY H4, default settings: a V-shaped recovery that left four fresh demand zones in steps, never revisited.

### Zones never stack

Order blocks often form on top of each other, and stacked boxes turn a chart into a wall of color. Here a new zone takes over the price it covers: live zones of the same side that overlap it merge into it, keeping the widest edges, and overlapping zones of the other side are retired. At any moment no two live zones share a price. The limit of four zones per side, adjustable up to 20, counts live zones only, so a broken zone frees its place at once.

### MTF: higher-timeframe blocks, chart-timeframe timing

Set the block timeframe to H4 on an H1 chart and the blocks come from closed H4 candles while their life is followed on H1: a test counts when an H1 candle reaches into the zone, and a break when an H1 candle closes through it, without waiting for the H4 candle to finish. The tags carry the block timeframe, and each copy's objects carry a code built from its settings, so an H1 copy and an H4 copy can share one chart.

![US500 H1 with H4 blocks: price back in an H4 supply zone for the second time](https://c.mql5.com/18/561/obz_us500_h1_h4blocks.png "US500 H1 with H4 blocks: price back in an H4 supply zone for the second time")

US500 H1 with H4 blocks: three fresh demand zones under the climb and price back in an H4 supply for the second time.

### Alerts and Expert Advisors

Closed bars write the history; the bar in progress is applied to a copy, so the tags react on every tick without rewriting the past. The optional alert fires on closed bars when a new block appears and when price returns to a fresh zone for the first time, and stays quiet when the indicator is attached. Four buffers, readable with iCustom and CopyBuffer, hold the top and bottom of the nearest live demand zone (buffers 0 and 1) and of the nearest live supply zone (buffers 2 and 3), or EMPTY\_VALUE when a side has none.

### Inputs

* **Blocks:** block timeframe (chart); candles in the run, 1 to 20 (5); least move of the run (0.85 average ranges); least body of the block candle (0.15); run candle body that counts either way (0.03).
* **Zones:** live zones per side (4); zone price (wick to body); candle that sets the price (1); candles searched for the deepest wick (2); hide distant zones, in average ranges (0, off).
* **Colors:** demand (blue) and supply (amber), blended with the chart background and drawn behind the candles.
* **Alerts:** new blocks and first returns (off).

![Inputs window: thirteen settings in four groups](https://c.mql5.com/18/561/obz_inputs.png "Inputs window: thirteen settings in four groups")

Works on any symbol and timeframe, and removing the indicator deletes everything it drew.

Educational content, not financial advice. Trading involves risk of loss.

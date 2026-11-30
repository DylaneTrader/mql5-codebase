# Spread and Slippage Tracker

- **Catégorie** : Experts
- **Auteur** : [Omowumi Deborah Adebayo](https://www.mql5.com/en/users/omowumi_adebayo)
- **Publié** : 2026-11-15T05:26Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79555
- **Fichiers** : `SpreadSlippageTracker.mq5`

> Live spread stats plus real fill-vs-requested slippage logging, account-wide because "my broker widens spreads at news time" and "my fills are always bad" deserve numbers, not a feeling.

## Description

Spread & Slippage Tracker

### The idea behind it

Two different complaints get lumped together as "broker trouble": a wide spread at the moment you traded, and a fill that landed somewhere other than the price you actually requested. They're not the same thing, and conflating them makes it hard to tell which one is actually costing you. This tool keeps them separate and measures both from real data instead of a hunch.

Spread tracking is the easy half — it samples SYMBOL\_SPREAD every tick and keeps a running minimum, maximum, and average, reset once per day so a quiet Tuesday doesn't get buried under last Friday's NFP spike. Slippage is the harder half: it only exists as data the moment a real deal executes, via OnTradeTransaction . That's also the reason this ships as an Expert Advisor rather than an indicator — indicators never receive trade events, so there's no other way to see the gap between the price an order requested and the price it actually filled at. It places no trades of its own; it only watches the ones that happen.

### How to interpret it

* The panel's top line is the spread block: current spread in points, plus the day's min/avg/max so far.
* The panel's second line is the slippage block: how many deals have been tracked since the EA was attached, the average slippage across them, and the single worst (most adverse) slippage seen.
* Slippage is signed so that a positive number always means "cost you something" — filled higher than requested on a buy, or lower than requested on a sell — regardless of trade direction.
* With file logging on, every tracked deal gets one row in a CSV: timestamp, symbol, deal ticket, side, requested price, filled price, and slippage in points — the raw material for your own spreadsheet if you want to slice it by time of day, symbol, or broker.
* With the alert threshold set above zero, a single deal slipping past that many points fires a one-time Experts-log entry and terminal alert right when it happens, instead of only showing up later in the averages.

### External variables (inputs)

| Input | Default | Purpose |
| --- | --- | --- |
| InpResetStatsDaily | true | Reset the min/avg/max spread stats at the start of each new trading day so old sessions don't skew today's reading. |
| InpTrackAllSymbols | false | Track slippage on every symbol traded on the account, not just the chart's own symbol. |
| InpSlippageAlertPoints | 0 | A single deal's adverse slippage, in points, that triggers an immediate alert. 0 disables the alert. |
| InpLogToFile | true | Append every tracked deal's details to a CSV log under MQL5\Files\SpreadSlippageTracker\. |
| InpCorner | CORNER\_LEFT\_UPPER | Chart corner the readout panel is anchored to. |
| InpCornerX | 20 | Panel X offset, in pixels, from the chosen corner. |
| InpCornerY | 20 | Panel Y offset, in pixels, from the chosen corner. |

### Recommended use

* Attach to any chart on the account you want to monitor — with InpTrackAllSymbols on, one instance covers every symbol you trade, not just the chart it's sitting on.
* Spread stats are naturally per-symbol-of-the-chart; if you trade several symbols and want separate spread stats for each, run one instance per symbol's chart.
* Places no orders and holds no position itself, so it carries none of its own margin or stop-out risk — it only ever reads trade history that already happened.
* Slippage figures only reflect deals that occur while this EA is attached and running; it doesn't back-read trade history from before it was started.
* Works identically on any account type, though the slippage you'll actually see varies a lot by execution model — a market-execution account can show real, nonzero slippage in both directions, while some instant-execution setups will show consistently near-zero slippage simply because of how fills are matched. That difference is itself useful information, not a sign the tool is broken.

![](https://c.mql5.com/18/561/fig1_spread_slippage_tracker.png)

*Fig. 1. Spread & Slippage Tracker panel on a GBPUSD chart (shown in black & white per Code Base image guidelines).*

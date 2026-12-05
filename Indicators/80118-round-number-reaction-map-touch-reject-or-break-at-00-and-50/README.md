# Round Number Reaction Map: Touch, Reject or Break at 00 and 50 Levels

- **Catégorie** : Indicators
- **Auteur** : [Victor Oluwasomidotun Akindipe](https://www.mql5.com/en/users/theredeemed16)
- **Publié** : 2026-11-26T23:42Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80118
- **Fichiers** : `RoundNumberReactionMap.mq5`

> Tracks every touch of a round "00" or "50" level and keeps a running scorecard of how often price rejects versus breaks through then maps that history onto the levels nearest to current price.

## Description

### Round Number Reaction Map

**Category: Indicators.**

### The idea behind it

Everyone treats round numbers as support/resistance on instinct, but "round numbers matter" is a belief, not a measurement, until you've actually counted what happens there. This indicator counts it. Every time price touches a level that's a multiple of the instrument's auto-scaled "00" or "50" unit, it opens a short evaluation window and watches what happens next: does price snap back away from the level (a reject), or does it close through by a meaningful margin (a break)? Each outcome gets tallied, both in aggregate (all "00" levels vs all "50" levels) and per individual level price, so the same 1.1050 you keep seeing tested builds its own track record over time.

The auto-scaling is the same logarithmic step-sizing used across this account's other round-number tools, so it adapts sensibly whether you're watching a 4-digit FX pair, a 2-digit index, or something priced in the thousands — "00" and "50" always mean the locally-relevant round levels for that instrument's price scale, not a fixed pip count.

### How to interpret it

* The summary panel shows reject% and break% separately for "00" levels and "50" levels, with a sample size (n) attached — more reliable with a larger n.
* Below InpMinSample touches, a level or level-type shows "n/a" rather than a misleadingly precise percentage from a handful of samples.
* The map on the right lists the nearest levels to current price: solid lines are "00" levels, dotted lines are "50" levels, each annotated with its own reject/break record where enough history exists.
* A level with a high reject rate has acted as a wall historically; a high break rate means price has tended to run straight through it — read that as a prior, not a guarantee.
* Touches still being evaluated (price just arrived, outcome not yet decided) don't count toward either bucket until the evaluation window closes.

### External variables (inputs)

| Input | Default | Purpose |
| --- | --- | --- |
| InpWorkTimeframe | PERIOD\_H1 | Timeframe the touch/reject/break logic runs on. |
| InpVisibleLevels | 4 | How many levels above and below current price are drawn on the map. |
| InpEvalBars | 3 | Bars allowed for a touch to resolve into reject or break before it's scored as a reject by default. |
| InpBreakBufferFrac | 0.15 | Fraction of a half-step beyond the level that counts as a confirmed break (filters out noise sitting right on the line). |
| InpMinSample | 10 | Minimum touches required before a level's stats are shown instead of "n/a". |
| InpLookbackBars | 3000 | Bars walked once on attach to seed the statistics. |
| InpCorner | CORNER\_LEFT\_UPPER | Corner the summary panel is anchored to. |
| InpCornerX | 20 | Summary panel X offset in pixels. |
| InpCornerY | 20 | Summary panel Y offset in pixels. |

### Recommended use

* Attach per symbol — reaction rates at round levels are a property of that instrument's own order flow and won't carry over to another one.
* Let InpLookbackBars run deep enough (a few thousand H1 bars) before trusting the percentages; a fresh attach on a thinly-traded symbol may sit at "n/a" for a while.
* Works alongside the Round-Number / Psychological Level Magnet from the same shelf — the Magnet shows you where the nearest levels are; this shows you what has historically happened when price gets there.
* A level with a strong reject record isn't a buy/sell signal by itself — it's one input to weigh against the broader trend and structure.
* Pure visualization — it places no orders and holds no position.

![](https://c.mql5.com/18/562/fig1_round_number_reaction_map.png)

*Fig. 1. Round Number Reaction Map — summary scorecard plus the nearby level map with each level's reject/break record (shown in black & white per Code Base image guidelines).*

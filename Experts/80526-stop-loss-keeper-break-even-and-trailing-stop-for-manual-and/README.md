# Stop Loss Keeper - break-even and trailing stop for manual and EA trades

- **Catégorie** : Experts
- **Auteur** : [Taiki Tsuruta](https://www.mql5.com/en/users/fiddich)
- **Publié** : 2026-12-09T03:18Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80526
- **Fichiers** : `StopLossKeeper.mq5`

> Utility Expert Advisor that moves the stop loss of open positions to break-even and then trails it, by a fixed distance in points or by a multiple of ATR. It manages manual trades and trades of other EAs, filtered by symbol and magic number, respects the broker's stops and freeze levels, and never opens trades on real or demo accounts.

## Description

Stop Loss Keeper is a trade-management utility. It does not decide entries. Attach it to any chart and it looks after the stop loss of positions that are already open: your manual trades, or trades opened by other Expert Advisors. You choose which positions it manages with two filters, the symbol and the magic number.

For every matching position it does two things. First, once the position is a given number of points in profit, the stop loss is moved to the open price plus a small offset (break-even), so that the offset can cover the spread and the commission. Second, once the profit reaches the trailing start, the stop loss follows the price at a fixed distance in points, or at a multiple of ATR.

The stop loss is only ever tightened, never loosened. A trailing modification is sent only when the new stop is better than the current one by at least the step you set, which keeps the number of requests to the trade server low. A position without a stop loss gets one as soon as break-even or trailing applies.

### Checks before each modification

* The new stop is rounded to the symbol's tick size.
* If the new stop would be closer to the price than the broker's stops level allows, it is placed at the nearest allowed distance instead.
* While the stop loss or the take profit is inside the broker's freeze level, the position is not modified.
* If a modification fails, the EA waits for a few seconds (see "Wait after a failed modification") before it tries that position again, instead of retrying on every tick.
* The take profit of the position is kept as it is.

On real and demo accounts the EA never opens or closes positions by itself. It only changes the stop loss of existing positions. Every change is written to the Experts journal, for example: [SLK][EURUSD][MODIFY] reason=Trail ticket=... oldSL=... newSL=...

### Input parameters

| Parameter | Default | Description |
| --- | --- | --- |
| Symbols | Chart symbol only | Manage the positions of the chart symbol only, or of all symbols. |
| Magic number | -1 | -1 = all positions, 0 = manual trades only, any other value = only the trades of the EA that uses this magic number. |
| Use break-even | true | Turns the break-even step on or off. |
| Profit in points that triggers break-even | 200 | Break-even is applied when the position is this many points in profit. |
| Points beyond the open price to lock in | 20 | The break-even stop is placed this many points on the profit side of the open price. |
| Trailing mode | Fixed distance in points | Off, fixed distance in points, or ATR x multiplier. |
| Profit in points before trailing starts | 300 | Trailing starts when the position is this many points in profit (both trailing modes). |
| Distance from price in points | 200 | Distance between the price and the stop in the fixed mode. |
| ATR timeframe / ATR period / ATR multiplier | H1 / 14 / 2.0 | Distance in the ATR mode = ATR of the last closed bar x multiplier. |
| Minimum improvement in points per modification | 20 | The trailing stop is moved only when it improves by at least this many points. |
| Also check every N seconds | 1 | Positions are also checked on a timer, so positions of other symbols are managed even when the chart symbol has no ticks. 0 = on ticks only. |
| Wait after a failed modification (seconds) | 10 | Pause before the next attempt on a position whose modification failed. |
| Show status on the chart | true | Shows the settings, the number of managed positions and the last change in the chart corner. |
| Open demo trades in the tester | true | Strategy Tester only, see below. Ignored on real and demo accounts. |
| Demo trade volume / Demo trade initial stop loss in points | 0.01 / 500 | Volume and initial stop of the demo trades in the tester (0 = no stop). |

Distances are in points, the smallest price step of the symbol. On a 5-digit EURUSD, 10 points are 1 pip, so the defaults mean break-even at +20 pips and a trailing stop 20 pips behind the price. Adjust them to the volatility of your symbol, or use the ATR mode.

### How to use

1. Attach Stop Loss Keeper to a chart. Any symbol and any timeframe can be used: the EA manages positions that already exist, so the chart timeframe does not change its behavior.
2. Choose the positions to manage. To manage the trades of another EA, set "Magic number" to the magic number of that EA. To manage several symbols from one chart, set "Symbols" to all symbols.
3. Set the break-even and trailing distances, and allow algorithmic trading.

Do not run two stop-loss managers on the same positions at the same time. They would move the same stop loss against each other.

### Watching it in the Strategy Tester

There are no manual trades in the Strategy Tester. With "Open demo trades in the tester" = true, the EA opens one small demo trade at a time, buy and sell in turn, so that you can watch the stop loss being moved in visual mode. These demo trades are not a trading strategy and their result has no meaning. The option is ignored on real and demo accounts.

The picture shows a test on EURUSD M15 in November 2023: a demo sell trade, the stop loss moved to break-even, then trailed 200 points behind the price in 20-point steps until the trade was closed by the stop loss.

![Stop Loss Keeper in the Strategy Tester: break-even and trailing stop on EURUSD M15](https://c.mql5.com/18/563/stop_loss_keeper_trailing__1.png "Stop Loss Keeper in the Strategy Tester: break-even and trailing stop on EURUSD M15")

# Opening Range Breakout with Statistics Dashboard

- **Catégorie** : Indicators
- **Auteur** : [Vira Ohloblia](https://www.mql5.com/en/users/gepabene)
- **Publié** : 2026-11-03T11:45Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79125
- **Fichiers** : `OpeningRangeBreakout.mq5`

> Draws the daily opening range and its breakout levels, with a dashboard showing how the range resolved over your lookback: broken up, down, both ways or not at all, and how often a breakout hit its target before the opposite side.

## Description

![ORB-Stats](https://c.mql5.com/18/560/ORB-Stats-Poster-750x500.png "ORB-Stats")

Most ORB tools draw the box and stop there. This one also shows how the range has behaved on the symbol you're looking at.

You set the range window in server time, e.g. 00:00–01:00 or your session open. Each day gets a box with its high and low lines. A breakout counts only on a candle close beyond the range, so nothing repaints.

The dashboard covers the lookback period (60 days by default):

* days counted
* share of days broken up, down, both ways, or not at all
* share of breakouts that reached the target (a multiple of the range) before touching the other side
* average range size in points

Stats are recalculated once per new day, so the load on the terminal stays low. Results can differ a lot between symbols and range windows, so it's worth trying a few.

**Notes:** today's range is drawn but left out of the stats until the day is complete. Only trading days with bars in history are counted, so holidays and short sessions can make 'days counted' lower than the lookback. A breakout is confirmed by a candle close, while the target is checked against bar highs and lows. If one bar hits the target and also closes beyond the opposite side, it counts as a miss, so the results lean conservative.

Range start and end must line up with the chart timeframe (08:15 won't work on M30). Ranges that cross midnight aren't supported, and timeframes from H4 up aren't either. You can run several copies on one chart with different settings.

**Inputs:** range start and end, lookback days, target multiple, colors.

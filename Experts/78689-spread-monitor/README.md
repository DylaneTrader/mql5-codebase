# Spread Monitor

- **Catégorie** : Experts
- **Auteur** : ?
- **Publié** : 2026-10-22T10:55Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/78689
- **Fichiers** : `SpreadMonitor.mq5`

> Spread Monitor is an MQL5 Expert Advisor that draws a colour-coded panel on the chart. The panel shows the current spread of the attached symbol in points, along with the average, minimum, and maximum over a rolling history. It also counts how many stored samples exceeded a warning level, and turns the status row red when the current spread is above that level. The utility does not place orders. Inputs control the warning level, the history size, the refresh interval, and the panel position. Panel objects are removed when the EA is detached.

## Description

Spread Monitor is a single-file MQL5 Expert Advisor that shows the trading spread of the attached symbol on a colour-coded panel in the chart corner. Spread is the difference between the ask and bid price, and MetaTrader 5 reports it as an integer number of points through SYMBOL\_SPREAD. The utility reads this value on each refresh, stores it in a fixed-size rolling buffer, and recalculates four statistics on that history: the current spread, the average, the minimum, and the maximum. It also counts how many stored samples exceed the warning level, so the trader can see how often the spread is high on this symbol and not only at one moment. The status row turns red when the current spread is above the warning level and green otherwise.

The refresh is throttled to a configurable interval, so the panel does not rebuild on every tick. The history is kept in memory and resets when the EA is removed, the symbol is changed, or the terminal restarts. The panel objects carry a fixed name prefix, so the EA removes only its own objects on exit and leaves other chart objects alone.

The utility does not place, modify, or close any order, and it does not block trading by other programs. Its inputs are the warning level in points, the number of samples kept, the refresh interval in seconds, the panel corner, and the horizontal and vertical offsets. It is intended for traders who want to see spread behaviour during the session, before deciding when to trade.

![](https://c.mql5.com/18/560/Screenshot_2026-10-22_150949.png)

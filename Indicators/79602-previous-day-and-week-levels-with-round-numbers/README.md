# Previous Day and Week Levels with Round Numbers

- **Catégorie** : Indicators
- **Auteur** : [Kenichiro Sakamoto](https://www.mql5.com/en/users/app.develop.sk)
- **Publié** : 2026-11-16T01:53Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79602
- **Fichiers** : `FXEA_SR_Lines.mq5`

> Draws the high and low of the previous day and the previous week plus round-number levels around the current price as horizontal lines.

## Description

The indicator draws reference levels as horizontal lines on the chart. It takes the high and the low of the previous daily bar and of the previous weekly bar and adds a set of round-number levels above and below the current price. The daily levels are solid lines, the weekly levels are dashed lines and the round numbers are dotted lines.

The round-number spacing can be entered in price units in InpRoundStep. When it is left at 0, the spacing is chosen from the number of digits of the symbol: 0.0050 for 5-digit quotes, 0.50 for 3- and 4-digit quotes and 10.0 for quotes with fewer digits. The grid is anchored to the round level at or just below the current price, and InpRoundCount more lines are drawn on each side of it.

The lines are rebuilt once per new bar, so the load on the terminal is small. Each line has a tooltip with its name and price. The daily and weekly values come from the D1 and W1 history of the chart symbol, and a level is skipped while that history is not available yet. All objects are removed when the indicator is deleted from the chart.

**Input parameters**

* **InpShowPrevDay** - show the high and low of the previous day (default true).
* **InpDayColor** - colour of the previous-day lines (default DodgerBlue).
* **InpShowPrevWeek** - show the high and low of the previous week (default true).
* **InpWeekColor** - colour of the previous-week lines (default MediumPurple).
* **InpShowRound** - show the round-number levels (default true).
* **InpRoundStep** - spacing of the round-number levels in price units; 0 selects it automatically (default 0).
* **InpRoundCount** - number of round-number lines on each side of the current price (default 5).
* **InpRoundColor** - colour of the round-number lines (default DimGray).
* **InpLineWidth** - width of all lines (default 1).

The indicator only draws objects and has no buffers. It does not place or manage trades.

![](https://c.mql5.com/18/561/sr_lines.png)

Previous day and week levels with round numbers on EURUSD H1

# Daily Range Budget

- **Catégorie** : Indicators
- **Auteur** : [Aleksei Labuzin](https://www.mql5.com/en/users/leshii)
- **Publié** : 2026-11-19T11:17Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/78604
- **Fichiers** : `Daily_Range_Budget.mq5`

> Shows how much of the average daily range (ADR) has already been used today, and plots the two prices that todays high and low could still reach if the day ends with an average range. Shows how much of the average daily range (ADR) has already been used today, and draws the two prices that todays high and low can still reach if the day ends with an average range.

## Description

[![Daily Range Budget](https://c.mql5.com/18/560/sie8pn_34gpaf_2026-10-20_151015.png "Daily Range Budget")](https://c.mql5.com/18/560/gldps5_zrt71o_2026-10-20_151015.png "https://c.mql5.com/18/560/gldps5_zrt71o_2026-10-20_151015.png")

How it works

The indicator takes the range (high minus low) of the last N completed daily bars (14 by default) and calculates the average. It then compares this with today’s range. Two dotted lines are plotted on the chart: the upper limit (today’s low + ADR) and the lower limit (today’s high – ADR). In the corner is a panel showing a filled bar with a percentage, the ADR value, today’s range, and the upside and downside headroom from the current price. The colour changes from green to yellow and red as the range is used up. Once the average range has been used up, the lines disappear.

Settings

Number of days for ADR, show or hide lines, show or hide the panel, panel corner and position, font size, warning level, colours.

Notes

This is a statistical guide, not a trading signal: many days end with a range significantly greater or less than the average. Works on any symbol and timeframe. No alerts, no trading, no external libraries.

How it works

The indicator calculates the high-low range of the last N completed daily bars (default 14) and averages it. It then compares today’s range so far with that average. Two dotted lines are drawn: the ceiling (today’s low + ADR) and the floor (today’s high – ADR). A small panel displays a progress bar showing the percentage used, the ADR, today’s range, and the remaining room above and below the current price. The colour changes from green to yellow to red as the budget is used up. When the average range has already been used, the lines are hidden.

Inputs

Number of days for ADR, show or hide lines, show or hide the panel, panel corner and position, font size, warning level, colours.

Notes

This is a statistical reference, not a trading signal: many days end with a range much larger or smaller than the average. Works on any symbol and any timeframe. No alerts, no trading, no external libraries.

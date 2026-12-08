# Volume weighted line chart with smoothing

- **Catégorie** : Indicators
- **Auteur** : [Conor Mcnamara](https://www.mql5.com/en/users/phade)
- **Publié** : 2024-11-13T16:02Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/53468
- **Fichiers** : `Volume-weighted_line_chart.mq5`

> A smoother line chart which cuts out a lot of the market noise and uses volume in the formula

## Description

A simple indicator to make a smoother line chart while also using tick volume to determine the market direction.

The basic idea is to give you the true direction of where the market is moving.

When compared to the line chart, you can see that it is ignoring short noisy market movements. Smoothing can be adjusted in the input.

[![](https://c.mql5.com/18/299/2794561705545__4.png)](https://c.mql5.com/18/299/2794561705545__3.png "https://c.mql5.com/18/157/2794561705545.png")

Some graphical elements are added to emphasize the direction of the market.

[![](https://c.mql5.com/18/299/1528231583578__3.png)](https://c.mql5.com/18/299/1528231583578__2.png)

It's not a great idea to be placing trades when the line goes horizontal.

# Easy Range Breakout EA - MT5

- **Catégorie** : Experts
- **Auteur** : [Osmar Sandoval Espinosa](https://www.mql5.com/en/users/osmarsandovalespinosa)
- **Publié** : 2026-04-21T11:56Z
- **Mis à jour** : 2026-09-11T10:07Z
- **Source** : https://www.mql5.com/en/code/68764
- **Fichiers** : `Range_BreakOut_EA_1_02.mq5`

> This EA implements a range breakout trading strategy. It calculates a price range between start and end times defined by the user, draws a visual rectangle on the chart to mark the high and low of that range, and then monitors price action after the range closes. If the market breaks above the range high, it opens a buy trade; if it breaks below the range low, it opens a sell trade.

## Description

The EA continuously manages the trading session by calculating the start, end, and closing times each day, resetting its variables, and preparing the range for breakout detection. During the defined range period, it collects minute‑based highs and lows, determines the maximum and minimum values, and updates a rectangle object on the chart to visually represent the consolidation zone.

Once the range period ends, it checks the close of the most recent candle (different from the range end time) against the calculated boundaries, and if a breakout is detected, it automatically places a buy or sell order with a take‑profit equal to the size of the range and a stop at the opposite boundary.

This code is inspired by a tutorial from Rene Balke on YouTube!

**Example**

[![Range Breakout Examples](https://c.mql5.com/18/175/imagen_2026-01-28_234329025__2.png "Range Breakout Examples")](https://c.mql5.com/18/175/imagen_2026-01-28_234329025__1.png "https://c.mql5.com/18/175/imagen_2026-01-28_234329025__1.png")

**Parameters**

![Parameters](https://c.mql5.com/18/175/imagen_2026-01-28_234441058.png "Parameters")

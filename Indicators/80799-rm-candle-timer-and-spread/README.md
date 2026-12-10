# RM Candle Timer and Spread

- **Catégorie** : Indicators
- **Auteur** : [Mohammadreza Mahdi Mavaddat](https://www.mql5.com/en/users/rmtradinglab)
- **Publié** : 2026-12-09T17:41Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80799
- **Fichiers** : `RM_Spread_Candle_Timer.mq5`

> Shows the current spread and the time left until the bar closes in a corner of the chart, with a warning color when the spread is too wide.

## Description

A small information indicator for every chart. It answers two questions a trader asks before every entry: **how wide is the spread now** and **how long until this candle closes**.

**Spread**

* Calculated from the live Bid and Ask, so it is correct on floating-spread accounts.
* Shown in points or pips (Auto: pips on 3 / 5 digit symbols, points on all other symbols).
* Optional limit: when the spread is wider, the line turns to the warning color.

**Bar countdown**

* Works on every timeframe from M1 to MN1 (calendar months included).
* Follows the trade server clock, not the PC clock: the offset is measured on every new tick, so the countdown matches the bar change even when the computer clock is a few seconds off.
* A one-second timer keeps it counting between ticks.
* Shows "no connection" when the terminal is disconnected, and "waiting for ticks" when the market is closed or the next bar has not started yet.

**Display**

* Any chart corner, offsets in pixels, font and size; the line height follows the screen DPI.
* Text color "None" follows the chart foreground color, so it fits dark and light charts.
* Labels are hidden from the object list and cannot be selected by mistake; if they are deleted they come back at the next update. Everything is removed with the indicator.

**Inputs**

| Input | Default | Meaning |
| --- | --- | --- |
| Show the spread | true | Spread line on / off |
| Show the time left of the bar | true | Countdown line on / off |
| Spread unit | Auto | Auto, Points or Pips |
| Warning above this spread, in points | 0 | 0 = no warning |
| Warning color | OrangeRed | Color of the spread line above the limit |
| Chart corner | Right lower | Where the lines are drawn |
| Horizontal / Vertical offset | 10 / 20 | Pixels from the corner |
| Font / Font size | Consolas / 10 | Text style |
| Text color | None | None = chart foreground color |

**Screenshots**

![RM Spread Candle Timer on a EURUSD chart: spread and bar countdown in the lower right corner](https://c.mql5.com/18/564/01_Spread_Candle_Timer__1.png "RM Spread Candle Timer on a EURUSD chart: spread and bar countdown in the lower right corner")

![Light chart, top-left corner, spread in points](https://c.mql5.com/18/564/02_Light_chart__1.png "Light chart, top-left corner, spread in points")

![Spread warning: the spread line in the warning color](https://c.mql5.com/18/564/03_Spread_warning__1.png "Spread warning: the spread line in the warning color")

![Inputs of RM Spread Candle Timer](https://c.mql5.com/18/564/04_Inputs__1.png "Inputs of RM Spread Candle Timer")

**For developers**

The code is one class ( CSpreadTimer ) with thin event handlers, a text cache so the chart is redrawn only when a value changes, and a server clock built from TimeLocal() plus the offset measured on each new tick: unlike TimeCurrent() it does not stop between ticks, and unlike TimeTradeServer() it does not carry the PC clock error.

More tools for MetaTrader 5 by RM Trading Lab: [https://www.mql5.com/en/users/rmtradinglab/seller](/en/users/rmtradinglab/seller)

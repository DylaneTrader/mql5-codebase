# Candle Timer and Spread

- **Catégorie** : Indicators
- **Auteur** : [Rishabh Trivedi](https://www.mql5.com/en/users/rish9295)
- **Publié** : 2026-11-25T14:39Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/80034
- **Fichiers** : `CandleTimerSpread.mq5`

> Shows the time left until the current candle closes and the live spread in any chart corner. Keeps counting every second, even when no ticks arrive.

## Description

Candle Timer and Spread is a small chart indicator that shows how much time is left until the current candle closes, together with the current spread in points. It is useful for traders who enter on the candle close and want to see the countdown and the cost of entry at a glance.

The timer is based on TimeTradeServer(), so it keeps counting every second, even in quiet markets when no new ticks arrive. In the last 10% of the candle the text changes to a warning colour. When the bar time has passed but the broker has not opened the new bar yet, the indicator shows "waiting for tick" instead of a negative time.

![Candle timer and spread on the chart](https://c.mql5.com/18/562/candletimer_chart.png "Candle timer and spread on the chart")

Countdown and spread in the chart corner

**Input parameters**

* **Corner** - chart corner for the label (default: right lower).
* **X offset / Y offset** - distance from the corner in pixels.
* **Text colour** - normal colour of the label.
* **Colour in the last 10% of the candle** - warning colour near the candle close.
* **Font size / Font** - label font settings.
* **Show spread** - show or hide the current spread.

![Input parameters](https://c.mql5.com/18/562/candletimer_inputs.png "Input parameters")

Input parameters

The indicator works on any symbol and any timeframe from M1 to MN1. It uses one label object and no indicator buffers, and the label is removed when the indicator is deleted from the chart.

# Bollinger Keltner Squeeze Release Arrows

- **Catégorie** : Indicators
- **Auteur** : [Kenichiro Sakamoto](https://www.mql5.com/en/users/app.develop.sk)
- **Publié** : 2026-11-16T01:54Z
- **Mis à jour** : -
- **Source** : https://www.mql5.com/en/code/79605
- **Fichiers** : `FXEA_Volatility_Squeeze.mq5`

> Shows Bollinger bands and a Keltner channel on the chart, marks bars where the bands are inside the channel and draws an arrow when that squeeze ends.

## Description

The indicator plots Bollinger bands and a Keltner channel in the chart window and marks the periods when the Bollinger bands lie completely inside the Keltner channel. This condition is commonly called a volatility squeeze. An orange dot is drawn at the Bollinger middle line on every bar where the squeeze is on.

When the squeeze was on at the previous bar and is off at the current one, the indicator draws a release arrow. The direction is taken from momentum: the last closed bar's close is compared with the close MomLookback bars before it. A higher close gives an up arrow below the bar, a lower close gives a down arrow above the bar, and no arrow is drawn when the two closes are equal.

All values on a bar are calculated from the bars before it, so the lines, dots and arrow direction of the current bar do not change while it is forming. The Bollinger bands use a simple moving average and the population standard deviation of closes. The Keltner middle line is an EMA of closes and its width is a multiple of a Wilder-smoothed ATR. Both are calculated inside the indicator and may differ slightly from the built-in indicators at the start of the history.

**Input parameters**

* **BBPeriod** - Bollinger bands period (default 20).
* **BBDev** - Bollinger bands deviation multiplier (default 2.0).
* **KCPeriod** - period of the Keltner middle line EMA (default 20).
* **KCMultATR** - Keltner channel half-width as a multiple of the ATR (default 1.5).
* **ATRPeriod** - ATR period (default 14).
* **MomLookback** - number of bars used for the momentum comparison that sets the arrow direction (default 4).
* **ShowArrows** - show the release arrows (default true).

Buffers: 0 and 1 - Bollinger upper and lower, 2 and 3 - Keltner upper and lower, 4 - squeeze dots, 5 - release up, 6 - release down. The empty value of the plots is 0. The indicator does not place or manage trades.

![](https://c.mql5.com/18/561/volatility_squeeze.png)

Bollinger and Keltner squeeze dots with release arrows on EURUSD H1

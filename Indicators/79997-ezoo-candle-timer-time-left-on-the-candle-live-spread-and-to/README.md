# EzoO Candle Timer - time left on the candle, live spread and today's range

- **Catégorie** : Indicators
- **Auteur** : [Vinay Saini](https://www.mql5.com/en/users/ezoobots)
- **Publié** : 2026-11-24T12:39Z
- **Mis à jour** : 2026-11-24T14:32Z
- **Source** : https://www.mql5.com/en/code/79997
- **Fichiers** : `EzoO_Candle_Timer.mq5`

> Shows the time left on the current candle, the live spread and today's range next to the price or in a chart corner. Works on every timeframe.

## Description

![](https://c.mql5.com/18/562/prev_levels_timer.png)

EzoO Candle Timer shows how much time is left before the current candle closes. The text sits on the right edge of the chart at the height of the current price, so you can read it without looking away from price. It can also be placed in any chart corner.

Next to the countdown it shows the live spread in points and today's range (daily high minus daily low) in points. When fewer than the chosen number of seconds are left, the text changes to a warning colour.

The countdown uses the trade server time, so it keeps running between ticks. It works on every timeframe from M1 to MN1 and shows "closed" when the market is closed.

Inputs:

- Position: next to the current price or a fixed chart corner (with corner selection).

- Show spread, show today's range.

- Warning seconds, text colour (None = automatic dark or light text depending on the chart background), warning colour, font and font size.

The indicator only draws one text label. It does not use buffers and does not trade.
